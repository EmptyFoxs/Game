extends RefCounted

# One live fight per loaded courtyard. The world owns hero combat and enemy
# weapon sweeps. This controller handles the siege objectives and other units.
const Parapet159=preload("res://sieges/parapet159.gd")
var para159:=Parapet159.new()
const Gate69=preload("res://saga/gate69.gd")
var gate69:=Gate69.new()
const Ward139=preload("res://saga/ward139.gd")
var ward139:=Ward139.new()
const Ladder146=preload("res://saga/ladder146.gd")
var ladder146:=Ladder146.new()
const Reserve=preload("res://lands21/intervention.gd")
var reserve21:=-1
var catapult:=false
var tower_time:=-1.
const Fortress=preload("res://sieges/fortress.gd")
const Overlay=preload("res://sieges/orders.gd")
const GREEN=Color("78e4c2")
const RED=Color("ff7554")
const AMBER=Color("ffc671")
const CAPTURE=3.12
const PHASE_TIME=23.
const HOLD=6.
var g
var active:=false
var region:=0
var defending:=false
var phase:=0
var won:=false
var lost:=false
var power:=1
var home:=""
var invader:=""
var gate_hp:=0.
var gate_max:=0.
var claim:=0.
var progress:=0.
var elapsed:=0.
var stage_time:=0.
var ram_wait:=0.
var fire_wait:=0.
var gate_impact:=.0
var barrage_wait:=.0
var count:=0
var kills:=0
var squad:Array[Dictionary]=[]
var following:=true
var shots:Array[Dictionary]=[]
const Tide=preload("res://legends/markets_water.gd")
var tide:=Tide.new()
var support=preload("res://sieges/support.gd").new()
var fort:Fortress
var overlay:=Overlay.new()
var captain:Dictionary={}
var contested:=false
var welcome:=""
var _reinforced:=false
var _late:=false
var _ended:=false
var _team_bonus:=0
var _staff:=0
var _scale:=1.

func setup(game):
	g=game
func build(root:Node3D,i:int,defend:bool)->Dictionary:
	unload()
	active=true
	para159=Parapet159.new()
	gate69=Gate69.new()
	ward139=Ward139.new()
	ladder146=Ladder146.new()
	tide=Tide.new()
	region=i
	defending=defend
	var lord:int=g.politics.owner(i)
	var attacker:int=g.politics.attacker(i) if defend or g.politics.member<0 else g.politics.member
	home=g.politics.clan(lord)
	invader=g.politics.clan(attacker)
	power=clampi(g.politics.power(i),1,5)
	_team_bonus=int(defending and g.politics.allied(i))
	_staff=g.politics.rank(g.politics.member,0)
	fort=Fortress.new()
	var personal:bool=defend and g.domain.home==i
	var info:=fort.build(root,i,defend,g.domain.tint() if personal else g.politics.color(lord),g.politics.color(attacker),power)
	phase=0
	won=false
	lost=false
	_ended=false
	claim=.0
	progress=.0
	count=0
	kills=0
	elapsed=.0
	stage_time=.0
	ram_wait=.0
	fire_wait=.0
	gate_impact=.0
	barrage_wait=6.9
	contested=false
	_reinforced=false
	_late=false
	following=true
	var extra:=18. if fort.style in ["keep","clock","ice"] else .0
	gate_max=111.+power*16.+extra+g.lands21.walls(i)+g.politics.arsenal.walls(g.politics,i)+g.trail.forge32.wall_bonus(i)+(30.*g.domain.ranks[0] if personal else 0.)
	gate_hp=gate_max
	if not defend and g.lands21.resistance(i)==g.lands21.CELL_GATE:
		gate_hp=maxf(1.,gate_max-24.)
		fort.hit(gate_hp/gate_max)
	# Progression increases resistance, with a ceiling for low-level story
	# protagonists. Guard strength always matters, even at matching levels.
	_scale=1.+.037*g.town.Growth.rank(mini(g.wild.level(i),g.town.level()+4))
	return info
func start():
	if not active:return
	var p:=hero_pos()
	_ally(p+Vector2(-1.48,.46))
	if defending and g.domain.home==region and g.domain.ranks[0]>=2:_ally(p+Vector2(0,-1.8))
	if _team_bonus>0 or _staff>=1:_ally(p+Vector2(1.48,.54))
	if defending:
		_spawn("guard",Vector2(-1.55,5.1),true)
		_spawn("worker",Vector2(1.13,5.74),true)
		_spawn("scout",Vector2(-6.34,-3.96))
		_spawn("stalker",Vector2(6.82,-3.2))
		welcome="Защити ворота. Баллиста бьёт через стену"
	else:
		if g.lands21.resistance(region)==g.lands21.CELL_WATCH:_ally(p+Vector2(-.22,1.92))
		_spawn("guard",Vector2(-2.2,3.54))
		_spawn("scout",Vector2(2.94,4.87))
		if power>=4:_spawn("archer",Vector2(-4.78,2.38))
		welcome="Разбей ворота тараном или баллистой"
	g.realm.deploy(self)
	g.watch.deploy(self)
	g.note(welcome,3.8)
	g.sound.play("boss")
	fort.tick(.0,p,.0,.0)
	support.deploy(self)
	g.lands21.deploy(self)
	gate69.mount(self)
	ladder146.mount(self)
	para159.mount(self)
	g.saga.witness.progress.erase(g.saga.witness.Rain85.KEY)
	g.saga.witness.Rain85.place(self)
	g.saga.witness.Wedge96.deploy(self)
	g.saga.fittings.Tuzik108.deploy(self)
	g.saga.witness.progress.erase(g.saga.witness.Wall124.LOG)
	g.saga.witness.Wall124.place(self)
	if region==19 and defending:g.saga.field.wing.deploy(self)
func unload():
	reserve21=-1
	catapult=false
	tower_time=-1.
	active=false
	for ally in squad:
		ally.target={}
		if is_instance_valid(ally.node):ally.node.queue_free()
	squad.clear()
	shots.clear()
	captain={}
	fort=null
func finish(victory:bool):
	if _ended or not active:return
	_ended=true
	won=victory
	if victory:
		gate69.keep(self)
		g.saga.witness.Rain85.finish(self)
	elif defending and region==g.saga.witness.Rain85.REGION:
		g.saga.witness.progress.erase(g.saga.witness.Rain85.KEY)
	g.saga.witness.Wedge96.finish(self,victory)
	g.saga.fittings.Tuzik108.finish(self,victory)
	g.saga.witness.Wall124.finish(self,victory)
	ward139.finish(self,victory)
	ladder146.finish(self,victory)
	lost=not victory
	g.locals.stop()
	g.grace=2.
	g.invulnerable=2.
	g.finish_siege(victory)
func hero_pos()->Vector2:
	return g.xz(g.hero.position)
func _pos(unit:Dictionary)->Vector2:
	return g.xz(unit.node.position)
func _ally(p:Vector2):
	if not g.locals.valid(p,.35):p=hero_pos()+Vector2(-.87,.0)
	var unit=g.make_actor("guard",p)
	unit.outfit(1 if squad.size()%2 else 0,0,2)
	unit.scale=Vector3.ONE*.94
	var reserves:float=10.*g.realm.ranks[4] if defending and g.domain.home==region else 0.
	if g.realm.officer==0:reserves+=26.
	var health:=roundf((106.+reserves+_staff*11.+power*5.*int(defending))*_scale)
	squad.append({"node":unit,"hp":health,"maximum":health,"cool":.35,"dead":false,
		"wind":.0,"delay":.0,"age":.0,"target":{},"slot":squad.size()})
	g.ring(p,1.14,GREEN,.64)
func _spawn(role:String,p:Vector2,sapper:=false)->Dictionary:
	# Dynamic waves are capped. This also keeps path finding and skeletal
	# animation bounded when the player chooses a long-range strategy.
	if g.alive_count()>=6:return {}
	var boss:=role=="warden"
	var size:=.605 if boss else .35
	# The second sapper wave runs into a prepared flood. Other units
	# keep the normal dry spawn search. The tide resolves before AI.
	if not (sapper and tide.remain>0. and tide.lane.has_point(p)) and not g.locals.valid(p,size):
		for n in 12:
			var q:=p+Vector2.from_angle(n*TAU/12.)*1.72
			if g.locals.valid(q,size):
				p=q
				break
	count+=1
	var kind:="boss" if boss else ("archer" if role in ["archer","shaman"] else "knight")
	var f:Dictionary=g.spawn_enemy(kind,p.x,p.y)
	f.local_key="siege"+str(count)
	f.role=role
	f.sapper=sapper
	f.active=true
	f.assault_clock=.0
	f.assault_cool=.0
	f.assault_kind=""
	f.assault_target=-1
	f.cool=.66+.16*(count%3)
	f.level=clampi(g.wild.level(region),1,g.town.level()+4)
	var zone:int=g.wild.biome(region)
	g.trail.ai.configure(f,role,zone)
	var vigor:float={"worker":62.,"guard":87.,"archer":57.,"shaman":72.,"scout":68.,"stalker":71.,"warden":277.}[role]
	var strength:=1.+.065*((5-power) if defending else (power-1))
	f.maximum=roundf(vigor*strength*_scale)
	f.hp=f.maximum
	f.mult=(.68+.047*((5-power) if defending else power))*sqrt(_scale)
	if sapper:f.title="Сапёр"
	elif boss:f.title="Предводитель штурма" if defending else "Комендант"
	g.ring(p,1.39,RED,.83)
	return f
func kill(f:Dictionary):
	if not active or not f.get("local_key","").begins_with("siege") or f.get("counted",false):return
	f.counted=true
	kills+=1
	# Never grant open-world drops here. The owner resolves rewards once
	# after the standard is secured, rather than on every farmable wave.
	if f.kind=="boss":
		g.sound.play("loot")
		g.ring(fort.flag,CAPTURE,AMBER,1.2)
func _wound(f:Dictionary,amount:float):
	if f.dead:return
	f.hp=maxf(.0,f.hp-roundf(amount))
	var p:=_pos(f)
	g.sparks(p,AMBER)
	if f.hp<=.0:
		f.dead=true
		f.clock=.0
		f.wind=.0
		kill(f)
	else:
		f.node.react_to_hit(false)

func _ally_tick(a:Dictionary,dt:float):
	a.age+=dt
	if a.dead:
		a.node.pose(dt,"dead",minf(a.age,1.))
		if a.age>1.91:a.node.hide()
		return
	var p:=_pos(a)
	var hero:=hero_pos()
	var side:=1. if a.slot%2 else -1.
	var anchor:=hero if following else (fort.control if phase==0 else fort.flag)
	var home_point:=anchor+Vector2(side*(1.17+.43*a.slot),.84)
	if not g.locals.valid(home_point,.345):home_point=anchor
	a.cool=maxf(.0,a.cool-dt)
	if a.wind>.0:
		var old:float=a.wind
		a.wind=maxf(.0,a.wind-dt)
		a.node.pose(dt,"attack",1.-a.wind/.69,0)
		if a.wind<=.32 and old>.32 and not a.target.is_empty() and not a.target.dead:
			if p.distance_to(_pos(a.target))<2.1 and g.clear_path(p,_pos(a.target)):
				_wound(a.target,(16.+_staff*2.+g.realm.ranks[2]*3.)*_scale)
		if a.wind==.0:a.target={}
		return
	var target:Dictionary={}
	var closest:=6.4
	for f in g.foes:
		if f.dead:continue
		var point:=_pos(f)
		if anchor.distance_to(point)>(6.6 if following else 4.8):continue
		if gate_hp>0 and point.y*p.y<0.:continue
		var d:=p.distance_to(point)
		if d<closest:
			target=f
			closest=d
	var goal:=home_point
	if not target.is_empty():
		goal=_pos(target)
		if closest<1.53 and g.clear_path(p,goal):
			g.aim(a.node,p.direction_to(goal))
			if a.cool<=0:
				a.cool=1.36 if g.realm.officer==1 else 1.68
				a.wind=.69
				a.target=target
			a.node.pose(dt,"idle",0)
			return
	var dir:=Vector2.ZERO
	if p.distance_squared_to(goal)>.44:
		dir=g.direction_to(p,goal)
	for mate in squad:
		if mate.slot==a.slot or mate.dead:continue
		var d:=p-_pos(mate)
		if d.length()<1.04:dir+=d.normalized()*(1.04-d.length())
	if p.distance_to(hero)<.95:dir+=hero.direction_to(p)*1.48
	if dir.length_squared()>.013:
		g.move_unit(a.node,dir.limit_length(1.)*dt*4.12)
		g.aim(a.node,dir)
		a.node.pose(dt,"run",.0)
	else:a.node.pose(dt,"idle",.0)

# Return true only if world.gd should run the normal weapon/AI this frame.
# Attackers outside the closed gate never ask A* to walk through a wall.
func engage(f:Dictionary,dt:float)->bool:
	if f.dead:return true
	if _ended:return false
	if f.wind>0 or f.stun>0 or f.shove.length_squared()>.001:return true
	var p:=_pos(f)
	var hero:=hero_pos()
	var outside:=defending and gate_hp>.0 and p.y>.0
	if g.grace>0 and not outside:return true
	f.assault_cool=maxf(.0,f.assault_cool-dt)
	if f.assault_clock>.0:
		var last:float=f.assault_clock
		f.assault_clock=maxf(.0,f.assault_clock-dt)
		f.node.pose(dt,"attack",1.-f.assault_clock/.86)
		if last>.31 and f.assault_clock<=.31:
			if f.assault_kind=="gate" and outside:
				_gate_hit(8.7 if f.role=="worker" else 10.1)
			elif f.assault_kind=="ally":
				var a:Dictionary=squad[f.assault_target]
				if not a.is_empty() and not a.dead and _pos(a).distance_to(p)<2.13 and g.clear_path(p,_pos(a)):
					a.hp=maxf(.0,a.hp-(30. if f.kind=="boss" else 13.)*_scale)
					a.node.react_to_hit(false)
					g.sparks(_pos(a),RED)
					if a.hp<=0:
						a.dead=true
						a.age=.0
						a.target={}
		if f.assault_clock<=0:f.assault_target=-1
		return false
	var mode:=""
	var target:=hero
	var victim:={}
	if outside:
		mode="gate"
		target=tide.route(Vector2(clampf(p.x,-fort.width+.52,fort.width-.52),1.01))
	else:
		var dist:=hero.distance_to(p)
		if f.kind=="archer":return true
		if defending and not f.sapper and dist>4.25:
			mode="flag"
			target=fort.flag
		if dist>1.94:
			for a in squad:
				if a.dead:continue
				var d:=p.distance_to(_pos(a))
				if d<minf(dist-.28,3.1) and g.clear_path(p,_pos(a)):
					victim=a
					mode="ally"
					target=_pos(a)
					dist=d
	if mode=="":return true
	var stop_distance:=1.32 if mode=="ally" else (.54 if mode=="gate" else 1.82)
	if p.distance_to(target)>stop_distance:
		var dir:Vector2=g.direction_to(p,target,g.body_radius(f.node))
		g.move_unit(f.node,dir*f.speed*dt)
		g.aim(f.node,dir)
		f.node.pose(dt,"run",.0)
	else:
		g.aim(f.node,Vector2.UP if mode=="gate" else p.direction_to(target))
		if f.assault_cool<=.0 and mode!="flag":
			f.assault_clock=.86
			f.assault_kind=mode
			f.assault_target=victim.get("slot",-1)
			f.assault_cool=2.08
		f.node.pose(dt,"idle",.0)
	return false

func _gate_hit(amount:float):
	if gate_hp<=0:return
	gate_hp=maxf(.0,gate_hp-para159.absorb(self,amount))
	fort.hit(gate_hp/gate_max)
	g.sparks(Vector2(.0,.73),AMBER)
	g.sound.play("heavy")
	g.shake=.14
	if gate_hp==0:
		g.locals.nav.walls.erase(fort.gate)
		g.locals.nav.grids.clear()
		gate69.support_breach(self)
		g.locals.stop()
		g.ring(Vector2.ZERO,3.6,AMBER,.74)
		g.shake=.3
		gate_impact=.0
func _strike_gate():
	if defending or gate_hp<=.0 or g.state!="attack" or g.phase<.49 or g.hero_hit.has("gate"):return
	g.hero_hit.gate=true
	var p:=hero_pos()
	if p.y<.0 or p.y>(6.8 if g.cast else 2.64) or g.face.y>-.36:return
	var impact:Vector2=p+g.face*(-p.y/g.face.y)
	if absf(impact.x)>fort.width:return
	if not g.clear_path(p,p.lerp(impact,maxf(.0,1.-.72/p.y))):return
	_gate_hit((9. if g.combo!=2 else 15.)*(1.+_staff*.08))
func use_catapult():
	catapult=true
	fort.fit_catapult()

func launch_tower()->bool:
	if defending or phase!=0 or not is_instance_valid(fort.siege_tower):
		g.note("Башню подводят к стене до пролома ворот.")
		return false
	var access:Vector2=g.xz(fort.siege_tower.position)+Vector2(0,1.66)
	if hero_pos().distance_to(access)>2.:
		g.locals.walk(access)
		g.note("Подойди к башне, затем отдай приказ.")
		return false
	tower_time=0.
	return true

func _tower_tick(dt:float):
	if tower_time<0.:return
	tower_time+=dt
	var tower:=fort.siege_tower
	tower.position.z=lerpf(6.25,1.79,smoothstep(.0,2.6,tower_time))
	if tower_time<2.6:return
	tower_time=-1.
	var landing:=Vector2(tower.position.x,-2.99)
	_ally(landing)
	_gate_hit(36.)
	g.note("Отряд спустился во двор с осадной башни.",2.5)

func _shot(origin:Vector3,target:Vector2,enemy:bool,gate_shot:=false,heavy:=false):
	var shell:=fort._piece(fort.shell,g.xz(origin),"Снаряд")
	shell.position=origin
	var radius:=4.35 if heavy else (2.03 if enemy else 3.14)
	var mark:MeshInstance3D
	if enemy:
		mark=fort._piece(fort.explosion,target,"Обстрел")
		mark.scale=Vector3(radius,1,radius)
	var end:Vector3=g.floor_pos(target,1.62 if gate_shot else .09)
	shots.append({"node":shell,"start":origin,"end":end,"target":target,"enemy":enemy,"gate":gate_shot,
		"marker":mark,"time":.0,"duration":1.53 if heavy else (1.93 if enemy else .91),"radius":radius,"heavy":heavy})
	if heavy:shell.scale=Vector3.ONE*1.43
func _shots_tick(dt:float):
	for i in range(shots.size()-1,-1,-1):
		var shot:Dictionary=shots[i]
		shot.time+=dt
		var t:=clampf(shot.time/shot.duration,.0,1.)
		var height:=8.2 if shot.heavy else (6.1 if shot.enemy else 4.62)
		shot.node.position=shot.start.lerp(shot.end,t)+Vector3.UP*(4.*height*t*(1.-t))
		shot.node.rotate_x(dt*9.)
		if shot.enemy:
			shot.marker.rotate_y(dt*1.6)
			shot.marker.scale.y=1.+t*2.
		if region==19 and defending and shot.enemy and t>=.78 and g.saga.field.wing.rebound(self,shot):continue
		if shot.enemy and t>=.8 and ward139.intercept(self,shot):
			shot.marker.queue_free()
			shot.node.queue_free()
			shots.remove_at(i)
			continue
		if t<1.:continue
		var p:Vector2=shot.target
		g.ring(p,shot.radius,RED if shot.enemy else AMBER,.48)
		g.sparks(p,AMBER)
		g.sound.play("heavy")
		if shot.enemy:
			shot.marker.queue_free()
			if p.distance_to(hero_pos())<shot.radius:g.take_hit(17.*sqrt(_scale),null,true)
		elif shot.gate:_gate_hit((94. if shot.heavy else 68.)+_staff*6.)
		else:
			for f in g.foes:
				if not f.dead and p.distance_to(_pos(f))<shot.radius:
					_wound(f,shot.get("watchtower",(102. if shot.heavy else 86.)*_scale))
					f.stun=.82
					f.wind=.0
		shot.node.queue_free()
		shots.remove_at(i)

func _breach():
	phase=1
	stage_time=.0
	g.sound.play("boss")
	if defending and gate_hp>0:
		# Surviving the artillery phase forces an infiltrating squad to
		# teleport behind the wall. The outside wave never crosses the gate.
		for f in g.foes:
			if not f.dead and _pos(f).y>0:
				f.dead=true
				f.clock=.0
				f.wind=.0
		g.note("Ворота устояли. Шо идёт по лестницам!" if ladder146.live(self) else "Ворота устояли. Враг открыл портал во дворе!",3.)
	else:
		g.note("Пролом! К знаменосцу идёт подмога" if defending else "Ворота разбиты! Победи коменданта",3.)
	var entry:=Vector2(12.7 if region%2 else -12.7,-10.9)
	if not defending:entry=Vector2(.0,-5.77)
	# Guarantee the captain slot even if an earlier wave was bypassed.
	captain=_spawn("warden",entry)
	if captain.is_empty():
		for f in g.foes:
			if not f.dead and f.kind!="boss":
				f.dead=true
				f.clock=.0
				break
		captain=_spawn("warden",entry)
	if defending:
		if not ladder146.breach(self):_spawn("scout",Vector2(-entry.x,-10.9))
	else:
		_spawn("guard" if power<4 else "shaman",Vector2(-2.15,-7.41))
	if power>=3 and (not defending or gate_hp<=.0):_spawn("stalker",Vector2(2.43,-7.76))
	if squad.size()<3:
		var spawn_at:=Vector2(.0,-2.16) if defending else Vector2(-1.34,4.18)
		_ally(spawn_at)
func _standard():
	phase=2
	stage_time=.0
	following=false
	g.note("Встань в золотой круг и не подпускай врагов",3.)
	g.ring(fort.flag,CAPTURE,GREEN,.88)
func _banner(dt:float):
	contested=false
	for f in g.foes:
		if not f.dead and _pos(f).distance_to(fort.flag)<=CAPTURE:
			contested=true
			break
	var present:=hero_pos().distance_to(fort.flag)<=CAPTURE
	if defending and phase>=1:
		if contested and not present:claim=minf(1.,claim+dt/10.)
		elif present:claim=maxf(.0,claim-dt*.24)
		if claim>=1.:
			finish(false)
			return
	if phase!=2:return
	if present and not contested:
		progress=minf(1.,progress+dt/HOLD)
	elif contested:
		progress=maxf(.0,progress-.065*dt)
	if not defending:claim=progress
	if not _late and progress>=.33:
		_late=true
		var side:=1. if fort.flag.x<=.0 else -1.
		_spawn("scout",Vector2(-side*12.7,-10.9))
		if power>=3 or defending:_spawn("guard",Vector2(side*12.7,-10.9))
		g.note("Последний натиск. Не отдавай круг!",2.3)
	if progress>=1. and (not defending or claim<=.0):finish(true)

func tick(dt:float):
	if _ended or not active or g.hp<=0:return
	elapsed+=dt
	gate69.tick(dt)
	if not support.plan.is_empty():g.castbook.tick(dt,hero_pos())
	stage_time+=dt
	ram_wait=maxf(.0,ram_wait-dt)
	fire_wait=maxf(.0,fire_wait-dt)
	if gate_impact>0:
		gate_impact=maxf(.0,gate_impact-dt)
		if gate_impact<=0:_gate_hit(41.+5.*_staff)
	_strike_gate()
	_tower_tick(dt)
	_shots_tick(dt)
	if g.hp<=0:return
	if phase==0:
		if defending and not _reinforced and stage_time>=9.:
			_reinforced=true
			_spawn("worker",Vector2(-2.35,6.52),true)
			_spawn("guard",Vector2(2.74,5.18),true)
			g.note("Подошли сапёры. Бей по ним баллистой",2.4)
		elif not defending and not _reinforced and stage_time>=17.:
			_reinforced=true
			_spawn("stalker",Vector2(9.23,1.98))
			_spawn("worker",Vector2(-9.45,2.18))
			g.note("Вылазка с флангов!",2.2)
		if gate_hp<=.0 or (defending and stage_time>=PHASE_TIME):_breach()
	elif phase==1 and not captain.is_empty() and captain.dead:_standard()
	tide.tick(self,dt)
	g.realm.siege_tick(self,dt)
	barrage_wait-=dt
	if barrage_wait<=.0 and phase<2:
		var p:=hero_pos()
		var from:Vector3=g.floor_pos(Vector2(8.16 if int(elapsed)%2==0 else -8.16,11.2 if defending else .0),4.48)
		_shot(from,p,true)
		barrage_wait=6.3 if fort.style=="fire" else 9.7
	for a in squad:_ally_tick(a,dt)
	if region==15 and defending:g.saga.witness.Wedge96.tick(self)
	if region==19 and defending:g.saga.field.wing.tick(self,dt)
	_banner(dt)
	if _ended or not active:return
	fort.tick(dt,hero_pos(),claim,elapsed)

func usable(key:String)->bool:
	if not active or _ended:return false
	if key in g.saga.witness.Wall124.POSTS:return g.saga.witness.Wall124.usable(self,key)
	if key in g.saga.fittings.Tuzik108.SITES:return g.saga.fittings.Tuzik108.available(self,key)
	if key in g.saga.witness.Wedge96.SITES:return g.saga.witness.Wedge96.usable(self,key)
	if key in g.saga.witness.Rain85.SITES:return g.saga.witness.Rain85.usable(self,key)
	match key:
		"exit","engine":return true
		"tower69":return gate69.ready(self)
		"ram":return phase==0 and gate_hp>0
		"flag":return phase>=1 or defending
	return false
func use(key:String):
	if not usable(key) or g.page!="" or not g.locals.near(key):return
	if key in g.saga.witness.Wall124.POSTS:
		g.saga.witness.Wall124.work(self,key)
		return
	if key in g.saga.fittings.Tuzik108.SITES:
		g.saga.fittings.Tuzik108.use(self,key)
		return
	if key in g.saga.witness.Wedge96.SITES:
		g.saga.witness.Wedge96.work(self,key)
		return
	if key in g.saga.witness.Rain85.SITES:
		g.saga.witness.Rain85.use(self,key)
		return
	match key:
		"tower69":gate69.turn(self)
		"ram":
			if ram_wait>0:return
			if defending:
				ram_wait=7.
				gate_hp=minf(gate_max,gate_hp+26.+_staff*5.)
				fort.hit(gate_hp/gate_max)
				g.ring(fort.control,1.92,GREEN,.71)
				for f in g.foes:
					if not f.dead and _pos(f).distance_to(Vector2(0,1.25))<3.36:
						_wound(f,41.*_scale)
						f.stun=.72
				g.note("Ворота укреплены. На сапёров вылита смола",2.3)
			else:
				ram_wait=2.39
				fort.stroke=.62
				gate_impact=.31
				g.sound.play("swing")
		"engine":
			if fire_wait>.0:return
			var gate_shot:=not defending and gate_hp>.0
			var aim:=Vector2.ZERO
			if not gate_shot:
				var minimum:=INF
				for f in g.foes:
					if f.dead:continue
					var p:=_pos(f)
					var priority:=p.distance_to(fort.flag)
					if f.sapper and phase==0:priority=p.distance_to(Vector2.ZERO)-15.
					if f.kind=="boss":priority-=7.
					if priority<minimum:
						minimum=priority
						aim=p
				if minimum==INF:
					g.note("Нет цели для выстрела")
					return
			fire_wait=maxf(3.1,(6.3 if catapult else 5.1)-_staff*.32)
			fort.fire(aim)
			g.sound.play("arrow")
			_shot(g.floor_pos(fort.engine,2.45 if catapult else 1.69),aim,false,gate_shot,catapult)
			para159.crossfire(self,aim)
		"flag":
			g.ring(fort.flag,CAPTURE,GREEN,.57)
			if phase==1:g.note("Сначала победи предводителя" if defending else "Сначала победи коменданта")
			elif phase==2:g.note("Удерживай круг. Уничтожь врагов внутри")
func command(cmd:String)->bool:
	if not active or g.page!="" or not cmd.begins_with("siege_"):return false
	if _ended:return true
	var key:=cmd.substr(6)
	if key=="divert85":
		g.saga.witness.Rain85.divert(self)
		return true
	if key in Ladder146.POSTS:
		ladder146.order(self,Ladder146.POSTS.find(key))
		return true
	if key in Ward139.POSTS:
		ward139.plant(self,Ward139.POSTS.find(key))
		return true
	if key=="wing56" and region==19 and defending:
		g.saga.field.wing.order(self)
		return true
	if tide.command(self,key):return true
	if key=="relief159":para159.relief(self)
	elif key=="splint159":para159.splint(self)
	elif key=="reserve21":Reserve.use(self)
	elif key=="support":support.use(self)
	elif key=="order":
		following=not following
		g.note("Отряд следует за героем" if following else ("Отряд у ворот" if phase==0 else "Отряд защищает знамя"),1.7)
	elif key=="focus" and phase==1 and not captain.is_empty() and not captain.dead:
		g.locals.walk(_pos(captain))
	else:
		if key=="focus":key="ram" if phase==0 else "flag"
		if usable(key):
			if key!="exit" and g.locals.near(key):use(key)
			else:g.locals._approach(key)
	return true
func hud(h):
	if active:
		overlay.paint(self,h)
		support.paint(self,h)
		tide.paint(self,h)
		g.saga.witness.Rain85.tabs(self,h)
		g.saga.witness.Wall124.tabs(self,h)
		ward139.tabs(self,h)
		ladder146.tabs(self,h)
		para159.tabs(self,h)
		if region==30 and not defending:g.saga.fittings.Tuzik108.tabs(self,h)
		if region==15 and defending:g.saga.witness.Wedge96.tabs(self,h)
		if region==19 and defending:g.saga.field.wing.paint(self,h)
