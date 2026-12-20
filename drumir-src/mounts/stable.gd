extends RefCounted

const Beast=preload("res://mounts/beast.gd")
const Ship=preload("res://mounts/ship.gd")
const Salon=preload("res://mounts/salon.gd")
# Indices 0..2 are the land selection, 3..5 are hulls. Rank -1 = not owned.
const NAMES:=["Пешком","Гнедой конь","Лунный олень","Рыбацкая лодка","Шлюп «Бриз»","Драккар «Змей»"]
const COST:=[0,10,110,0,85,195]
const PACE:=[0,36,51,0,18,30]
const BURST:=[0,12,17,0,12,18]
const PARTS:=[[],[2,0],[2,4],[1,0],[1,3],[1,4]]
const INITIAL:=[0,-1,-1,0,-1,-1]
const GEAR:=[["Седельные сумки","Парадная сбруя"],["Обшивка","Носовая фигура"]]
var g
var saddle:=0
var ship:=0
var levels:=INITIAL.duplicate()
var selected:=1
var notice:=""
var error:=false
var salon:=Salon.new()
var steed
var model_id:=-1
var model_tier:=-1
var cooldown:=0.
var previous:=Vector2.ZERO
var momentum:=0.
var last_mode:=-1

func setup(game):g=game

func fresh():
	salon.close()
	if steed and is_instance_valid(steed.mount):steed.mount.queue_free()
	steed=null
	saddle=0
	ship=0
	selected=1
	levels=INITIAL.duplicate()
	cooldown=0.
	momentum=0.
	last_mode=-1

func read_save(cfg):
	fresh()
	for i in range(1,6):
		var value=int(cfg.get_value("transport","rank%d"%i,INITIAL[i]))
		if value>=INITIAL[i] and value<=2:levels[i]=value
	var land:=int(cfg.get_value("transport","saddle",0))
	var water:=int(cfg.get_value("transport","ship",0))
	if land in [1,2] and levels[land]>=0:saddle=land
	if water in [1,2] and levels[water+3]>=0:ship=water

func write(cfg):
	cfg.set_value("transport","saddle",saddle)
	cfg.set_value("transport","ship",ship)
	for i in range(1,6):cfg.set_value("transport","rank%d"%i,levels[i])

func ship_name()->String:return NAMES[ship+3]
func ship_kind()->String:return ["Лодка","Шлюп","Драккар"][ship]
func toggle_label()->String:return "Транспорт"
func equipped(i:int)->bool:return i==saddle or i==3+ship
func bonus(i:int)->int:return PACE[i]+maxi(0,levels[i])*7

func is_mounted()->bool:
	return saddle!=0 and g.wild.active and not g.wild.sail() and cooldown<=0. and g.hp>0. and g.state in ["idle","run"] and not g.wild.danger()

func adjust_speed(speed:float)->float:
	var id:int=3+ship if g.wild.sail() else (saddle if is_mounted() else 0)
	if id==0:return speed
	return speed*(1.+.01*(bonus(id)+BURST[id]*momentum))

# Pose is queried before the new shoreline is committed. Leave the actual
# seat transform to tick(), immediately after the boat's waterline update.
func pose(_dt:float)->bool:
	if g.state not in ["idle","run"]:cooldown=1.1
	return g.wild.sail() or is_mounted() or (g.state=="run" and not g.wild.data.land(g.wild.pos()))

func tick(dt:float):
	if not g.wild.active:return
	if dt==0.:cooldown=0.
	elif saddle and g.wild.danger():cooldown=1.6
	else:cooldown=maxf(0.,cooldown-dt)
	var here:Vector2=g.wild.pos()
	var id:int=3+ship if g.wild.sail() else (saddle if is_mounted() else 0)
	var distance:=previous.distance_to(here)
	if dt==0. or id!=last_mode or distance>maxf(.65,25.*dt):
		momentum=0.
		distance=0.
	elif g.state=="run" and distance>.0001:
		momentum=minf(1.,momentum+distance/(22. if id>=3 else 14.))
	else:momentum=maxf(0.,momentum-2.2*dt)
	previous=here
	last_mode=id
	if steed and (not is_instance_valid(steed.mount) or steed.mount.get_parent()!=g.wild.root):
		steed=null
	if id==0 or id>=3:
		if steed:steed.mount.hide()
		if id==0 and g.hero._seated:g.hero.pose(0.,"idle",0.)
		return
	if not steed or model_id!=id or model_tier!=levels[id]:
		if steed:
			steed.mount.hide()
			steed.mount.queue_free()
		steed=Beast.new()
		model_id=id
		model_tier=levels[id]
		steed.build(g.wild.root,id,model_tier)
	steed.mount.visible=true
	steed.mount.transform=g.hero.transform
	var seat:Transform3D=steed.motion(dt,distance)
	g.hero.sit(dt,seat,true,-steed.body.rotation.x*20.,steed.weight)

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
	if selected<3:saddle=selected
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
