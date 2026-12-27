extends RefCounted

const Beast=preload("res://mounts/beast.gd")
const Ship=preload("res://mounts/ship.gd")
const Salon=preload("res://mounts/salon.gd")
# Indices 0..2 are the land selection, 3..5 are hulls. Rank -1 = not owned.
const NAMES:=["Пешком","Гнедой конь","Лунный олень","Рыбацкая лодка","Шлюп «Бриз»","Драккар «Змей»"]
const COST:=[0,10,110,0,85,195]
const PACE:=[0,24,36,0,12,22]
const WATER_SPEED:=7.2
const ROAD_SPEED:=5.35
const MODES:=["Прогулка","Поход","Галоп"]
const SCALES:=[.8,1.,1.1]
var pace_mode:=1
var heading:=Vector2.ZERO
const BURST:=[0,7,10,0,6,9]
const PARTS:=[[],[2,0],[2,4],[1,0],[1,3],[1,4]]
const INITIAL:=[0,-1,-1,0,-1,-1]
const GEAR:=[["Седельные сумки","Парадная сбруя"],["Обшивка","Носовая фигура"]]
var g
var saddle:=0
var preferred:=0
var ship:=0
var levels:=INITIAL.duplicate()
var selected:=1
var notice:=""
var error:=false
var salon:=Salon.new()
var steed
var footprints
var model_id:=-1
var model_tier:=-1
var cooldown:=0.
var previous:=Vector2.ZERO
var momentum:=0.
var last_mode:=-1
var transfer:=preload("res://mounts/transfer.gd").new()

func setup(game):g=game

func fresh():
	transfer.clear()
	salon.close()
	if is_instance_valid(footprints):footprints.queue_free()
	footprints=null
	if steed and is_instance_valid(steed.mount):steed.mount.queue_free()
	steed=null
	saddle=0
	preferred=0
	ship=0
	selected=1
	levels=INITIAL.duplicate()
	cooldown=0.
	momentum=0.
	last_mode=-1
	pace_mode=1
	heading=Vector2.ZERO

func read_save(cfg):
	fresh()
	for i in range(1,6):
		var value=int(cfg.get_value("transport","rank%d"%i,INITIAL[i]))
		if value>=INITIAL[i] and value<=2:levels[i]=value
	pace_mode=clampi(int(cfg.get_value("transport","pace",1)),0,2)
	var land:=int(cfg.get_value("transport","saddle",0))
	var water:=int(cfg.get_value("transport","ship",0))
	if land in [1,2] and levels[land]>=0:saddle=land
	if water in [1,2] and levels[water+3]>=0:ship=water
	var last:=int(cfg.get_value("transport","preferred",saddle))
	if last in [1,2] and levels[last]>=0:preferred=last

func write(cfg):
	cfg.set_value("transport","pace",pace_mode)
	cfg.set_value("transport","saddle",saddle)
	cfg.set_value("transport","preferred",preferred)
	cfg.set_value("transport","ship",ship)
	for i in range(1,6):cfg.set_value("transport","rank%d"%i,levels[i])

func ship_name()->String:return NAMES[ship+3]
func ship_kind()->String:return ["Лодка","Шлюп","Драккар"][ship]
func toggle_label()->String:return "Транспорт"
func equipped(i:int)->bool:return i==saddle or i==3+ship
func bonus(i:int)->int:return PACE[i]+maxi(0,levels[i])*7

func favorite()->int:
	for id in [saddle,preferred,2,1]:
		if id in [1,2] and levels[id]>=0:return id
	return 0

func quick_ride():
	var ride:=favorite()
	if ride==0:return
	if g.wild.danger() or g.state not in ["idle","run"] or cooldown>0.:
		g.note("Дождись окончания боя",1.4)
		return
	preferred=ride
	saddle=ride if saddle==0 else 0
	tick(0.)
	g.note(NAMES[saddle],1.4)
	g.save_game()

func is_mounted()->bool:
	return saddle!=0 and g.wild.active and not g.wild.sail() and cooldown<=0. and g.hp>0. and g.state in ["idle","run"] and not g.wild.danger()

func adjust_speed(speed:float)->float:
	var id:int=3+ship if g.wild.sail() else (saddle if is_mounted() else 0)
	if id==0:return speed
	return speed*(1.+.01*(bonus(id)+BURST[id]*momentum))

# Keep the distinction between upgraded equipment without letting the
# product of all the bonuses push the rider out of the camera in one second.
func ground_speed(base:float)->float:
	var n:float=base*g.build.pace()*(1.+g.gear.speed())*(1.+g.crafting.speed())
	var excess:=maxf(0.,n-base)
	return (base+excess/(1.+excess/2.25))*SCALES[pace_mode]

# Sample across roughly one stride so triangle seams never trip the rider.
# Only the component along travel costs effort. Downhill braking is reserved
# for steep descents and neither direction can create extra momentum.
func incline(at:Vector2,direction:Vector2)->float:
	if direction.is_zero_approx():return 0.
	var offset:=direction*.72
	return (g.floor_pos(at+offset).y-g.floor_pos(at-offset).y)/1.44

func footing(grade:float,mounted:bool)->float:
	var climb:=smoothstep(.018,.36,grade)
	var descent:=smoothstep(.19,.50,-grade)
	return 1.-climb*(.115 if mounted else .085)-descent*(.061 if mounted else .04)

func cruising(axis:Vector2)->float:
	var w=g.wild
	var sea:bool=w.sail()
	var p:Vector2=w.pos()
	var speed:float=WATER_SPEED*(1.+g.gear.sailing())*SCALES[pace_mode] if sea else ground_speed(ROAD_SPEED)
	var d:=axis.normalized()
	speed=adjust_speed(speed)
	var mounted:=is_mounted()
	if not sea and not d.is_zero_approx():speed*=footing(incline(p,d),mounted)
	if (sea or mounted) and not d.is_zero_approx():
		var corner:=smoothstep(.32,.96,heading.dot(d)) if not heading.is_zero_approx() else 1.
		var riding:float=g.estate17.lessons[saddle] if mounted else 0.
		speed*=lerpf(.73+.035*riding,1.,corner)
		if sea:
			# Look ahead along the course, not sideways when sailing by a cliff.
			if w.data.land(p+d*3.8):speed*=.86
			if w.data.land(p+d*1.6):speed*=.84
		else:
			var gap:float=p.distance_to(w.center(w.region(p)))
			speed*=lerpf(.78,1.,smoothstep(7.,17.,gap))
	if w.travel_target!=null:
		var left:float=p.distance_to(w.travel_target)-(1.9 if w.auto_interact!="" else .35)
		speed*=lerpf(.54,1.,smoothstep(.2,3.8,left))
	return speed

# Pose is queried before the new shoreline is committed. Leave the actual
# seat transform to tick(), immediately after the boat's waterline update.
func pose(_dt:float)->bool:
	if g.state not in ["idle","run"]:cooldown=1.1
	return g.wild.sail() or is_mounted() or (g.state=="run" and not g.wild.data.land(g.wild.pos()))

# The actor's stride clock follows the solved displacement. Sample the
# planted ankle after IK, including sidesteps, instead of stamping a trail
# at a fixed interval under the body, even when blocked at a tree.
func _steps(dt:float,id:int,distance:float):
	if is_instance_valid(footprints) and footprints.get_parent()!=g.wild.root:footprints=null
	if g.detail_quality()>=2:
		# Climate uses the planted boot on High and Ultra. Don't double the dust.
		if is_instance_valid(footprints):
			footprints.hide()
			footprints.queue_free()
			footprints=null
		return
	if is_instance_valid(footprints):footprints.advance(dt)
	var h=g.hero
	if id!=0 or dt<=0. or distance<=.0001 or h._seated or not h.stepped or h._legs.size()<2:return
	var leg:PackedInt32Array=h._legs[0 if h._stride_phase<.5 else 1]
	var ankle:Vector3=h._rig.global_transform*h._rig.get_bone_global_pose(leg[2]).origin
	var p:Vector2=g.xz(ankle)
	if not g.wild.data.land(p):return
	if not is_instance_valid(footprints):
		footprints=preload("res://mounts/prints.gd").new()
		footprints.setup(g.wild.root,1)
	var wet:float=g.wild.climate._wet
	var snow:float=g.wild.climate._snow
	for pool in g.elements.pools:
		if pool.kind=="water" and g.elements._inside(pool.p,p,pool.r):wet=1.
	var forward:Vector2=g.xz(-h.basis.z)
	var right:Vector2=g.xz(h.basis.x)
	var slope:=Basis.from_euler(Vector3(atan(incline(p,forward)),0.,atan(incline(p,right))))
	var sole:=Transform3D(h.basis*slope,g.floor_pos(p,.022))
	var strength:=minf(8.,distance/dt)*(.38 if h.sneaking else 1.)
	footprints.strike(sole,strength,wet,snow)

func tick(dt:float):
	if not g.wild.active:return
	if dt==0.:cooldown=0.
	elif saddle and g.wild.danger():cooldown=1.6
	else:cooldown=maxf(0.,cooldown-dt)
	var here:Vector2=g.wild.pos()
	var id:int=3+ship if g.wild.sail() else (saddle if is_mounted() else 0)
	var distance:=previous.distance_to(here)
	var rebase:=dt<=0. or distance>maxf(.65,25.*dt)
	var reset:bool=rebase or id!=last_mode
	var riding:=id in [1,2]
	var changed:bool=(riding and last_mode>=3) or (id>=3 and last_mode in [1,2])
	# A map entry, gear swap, combat dismount or ordinary walk starts a
	# clean pose. A continuous crossing alone releases the current grip.
	var snap:bool=rebase or id==0 or (reset and not changed)
	transfer.advance(dt,riding,snap)
	if reset:
		momentum=0.
		heading=Vector2.ZERO
		distance=0.
	elif g.state=="run" and distance>.0001:
		var d:=previous.direction_to(here)
		if not heading.is_zero_approx():
			# Integrate tight turns by angle, independent of touch sample rate.
			var scrub:=maxf(0.,absf(heading.angle_to(d))-2.8*dt)
			momentum*=exp(-.62*scrub)
		heading=d
		var stride:=22. if id>=3 else 14.
		if id in [1,2]:
			g.estate17.ride(id,distance)
			stride-=g.estate17.lessons[id]
		momentum=minf(1.,momentum+distance/stride)
	else:
		momentum=maxf(0.,momentum-2.2*dt)
		if momentum==0.:heading=Vector2.ZERO
	previous=here
	last_mode=id
	_steps(0. if reset else dt,id,distance)
	if steed and (not is_instance_valid(steed.mount) or steed.mount.get_parent()!=g.wild.root):
		steed=null
	# The previous vehicle waits at the last valid shore position during
	# push-off. Only one is rendered. Navigation already uses the new mode.
	var show_mount:=transfer.show_saddle()
	var sea=g.wild.sea
	if is_instance_valid(sea.boat):
		sea.boat.visible=id!=0 and not show_mount
	if not riding:
		if steed:steed.mount.visible=show_mount
		if id==0:
			if g.hero._seated:g.hero.pose(0.,"idle",0.)
		elif g.wild.sea.needs_pose:
			transfer.pose(g.hero,dt)
			g.wild.sea.needs_pose=false
		return
	if not steed or model_id!=id or model_tier!=levels[id]:
		if steed:
			steed.mount.hide()
			steed.mount.queue_free()
		steed=Beast.new()
		model_id=id
		model_tier=levels[id]
		steed.ground=g.wild.scenery.elevation
		steed.dry_land=g.wild.data.land
		steed.build(g.wild.root,id,model_tier)
	steed.mount.visible=show_mount
	steed.mount.transform=g.hero.transform.translated_local(transfer.approach())
	if transfer.moving():here=g.xz(steed.mount.position)
	# Resolve grade in the steed's current heading, including across a hill.
	var forward:Vector2=g.xz(-g.hero.transform.basis.z)
	var right:Vector2=g.xz(g.hero.transform.basis.x)
	var grade:=Vector2(incline(here,forward),incline(here,right))
	var seat:Transform3D=steed.motion(0. if reset else dt,distance,grade,g.wild.climate._wet,g.wild.climate._snow)
	var sway:float=clampf(steed.bend-(steed.body.rotation.x-steed.lean.x)*12.,-1.2,1.2)
	transfer.hold_reins(seat,sway,steed)
	transfer.pose(g.hero,dt)

func open():
	if g.page!="" or not g.has_save:return
	if g.wild.active:g.wild.stop_walk()
	selected=3+ship if g.wild.sail() else maxi(1,saddle)
	notice=""
	g.panel("stable")
	salon.show_item(self)

func back():
	salon.close()
	g.panel("")
	if g.wild.active:
		# Apply new gear to the current vehicle without a scene reload.
		if g.wild.sail():g.wild.sea.update(g,g.wild.pos(),true,0.)
		tick(0.)

func _choose():
	if levels[selected]<0:
		if g.town.data.silver<COST[selected]:
			error=true
			notice="Не хватает серебра   ·   Нужно ещё %d"%(COST[selected]-g.town.data.silver)
			return
		g.town.data.silver-=COST[selected]
		levels[selected]=0
	if selected<3:
		saddle=selected
		if saddle>0:preferred=saddle
	else:ship=selected-3
	notice="Выбрано   ·   "+NAMES[selected]
	g.save_game()

func _upgrade():
	var tier:int=levels[selected]
	if selected==0 or tier<0 or tier>=2:return
	var part:int=PARTS[selected][tier]
	var cost:=3+tier*2
	if g.gear.materials[part]<cost:
		error=true
		notice="%s   ·   Не хватает %d ед."%[g.gear.MATERIALS[part],cost-g.gear.materials[part]]
		return
	g.gear.materials[part]-=cost
	levels[selected]+=1
	notice="Установлено   ·   "+GEAR[int(selected>=3)][tier]
	g.save_game()
	salon.show_item(self)

func command(cmd:String)->bool:
	if g.page!="stable" or not cmd.begins_with("stable_"):return false
	notice=""
	error=false
	match cmd:
		"stable_back":back()
		"stable_pace":
			pace_mode=(pace_mode+1)%3
			notice="Темп вне боя   ·   "+MODES[pace_mode]+"   ·   %d%%"%roundi(SCALES[pace_mode]*100.)
			g.save_game()
		"stable_use":_choose()
		"stable_upgrade":_upgrade()
		"stable_rotate":salon.rotate()
		"stable_land","stable_water","stable_0","stable_1","stable_2","stable_3","stable_4","stable_5":
			if cmd=="stable_land":selected=maxi(1,saddle)
			elif cmd=="stable_water":selected=3+ship
			else:selected=int(cmd.right(1))
			salon.show_item(self)
	g.hud.queue_redraw()
	return true

func draw(h):salon.draw(h,self)
