extends RefCounted

# The two expeditions share the ordinary hero, combat, inventory and navmesh.
# A run is voluntary. Keep the last safe district as its checkpoint, including
# on Android suspend. Only complete, claimed outcomes travel between devices.
const Bounds=Rect2(-9.,-14.,18.,28.)
const DOME=Vector2(0,5.55)
const SEALS=[Vector2(-5.4,5.4),Vector2(5.4,5.4)]
const BELLS=[Vector2(-2.6,1.),Vector2(2.3,-4.6),Vector2(0,-10.4)]
const TOWERS=[Vector2(6.35,.4),Vector2(-6.4,-4.3),Vector2(6.4,-9.8)]
const PYLONS=[Vector2(-6.4,5.),Vector2(6.4,-5.2)]
const REMOTE=Vector2(0,-10.45)
const DAY=60./7.
const JADE=Color("88fce2")
const ORANGE=Color("ff9963")
const VIOLET=Color("c3afff")
const GOLD=Color("ffc45a")
const Art=preload("res://expedition/art.gd")
var ui=preload("res://expedition/pages.gd").new()
var nav=preload("res://journey/navigation.gd").new()
var g
var active:=false
var rescued:=false
var record:=0
var beacon:=false
var cache:=false
var origin:=""
var source_page:=""
var origin_health:=1.
var origin_energy:=1.
var origin_flasks:=3
var page_hint:=""
var is_time:=false
var art
var phase:=""
var age:=0.
var step_id:=0
var notice:=""
var reward:=""
var alarm:=false
var seals:=0
var exposed:=0.
var integrity:=3
var broken:=false
var flight:=0.
var from:=Vector2.ZERO
var pulse:=0.
var guard_hits:=0
var stealth_bonus:=false
var bell_ringing:=false
var floor_id:=1
var charge:=0
var lane:=0
var replacements:=0
var ticks:=0
var shocks:=0.
var impact:=Vector2.ZERO
var countdown:=0.
var escorts:=[]
var summons:=false
var passage:=0.
var strike:=Vector2.ZERO
var approach:=Vector2.ZERO

func setup(game):g=game

func fresh():
	enter()
	rescued=false
	record=0
	beacon=false
	cache=false

func _read(cfg,key:String,hi:int)->int:
	var value=cfg.get_value("exp15",key,0)
	return clampi(value,0,hi) if value is int else 0

func read_save(cfg):
	fresh()
	rescued=_read(cfg,"rescued",1)==1
	record=_read(cfg,"record",3)
	beacon=_read(cfg,"beacon",1)==1
	cache=_read(cfg,"cache",1)==1

func write(cfg):
	if rescued:cfg.set_value("exp15","rescued",1)
	if record>0:cfg.set_value("exp15","record",record)
	if beacon:cfg.set_value("exp15","beacon",1)
	if cache:cfg.set_value("exp15","cache",1)

func enter():
	active=false
	phase=""
	passage=0.
	summons=false
	escorts.clear()
	nav.grids.clear()
	if art and is_instance_valid(art.root) and not art.root.is_queued_for_deletion():
		art.root.hide()
		art.root.queue_free()
	art=null

func event(_kind:String,_region:int,_detail:String=""):
	pass

func valid(p:Vector2,r:float)->bool:return nav.valid(p,r)
func clear_path(a:Vector2,b:Vector2,r:float)->bool:return nav.clear(a,b,r)
func slide(p:Vector2,delta:Vector2,r:float)->Vector2:return nav.slide(p,delta,r)
func towards(p:Vector2,to:Vector2,r:float)->Vector2:return nav.towards(p,to,r)
func pos()->Vector2:return g.xz(g.hero.position)
func near(p:Vector2)->bool:return pos().distance_to(p)<1.63 and nav.clear(pos(),p,.08)
func _safe()->bool:
	if not g.has_save or g.hp<=0 or g.siege.active or g.arena14.active or g.hunts14.active or active:return false
	if g.in_city:return true
	if g.locals.active:return not g.locals.hostile() and not g.folio.walking()
	return g.wild.active and not g.wild.sail() and not g.wild.danger()

func command(cmd:String)->bool:
	if active:
		if cmd=="title":
			g.save_game()
			return false
		if cmd=="retry" and g.page=="dead":
			_start(true)
			return true
		if cmd=="home" and g.page in ["pause","dead"]:
			_return()
			return true
	if not cmd.begins_with("exp15"):return false
	if cmd=="exp15_sky":
		if g.page=="" and g.siege.active and rescued and not summons:_summon()
		return true
	if not active:
		if cmd in ["exp15","exp15_dragon","exp15_time"] and g.has_save:
			if not g.page.begins_with("exp15"):source_page=g.page
			is_time=cmd=="exp15_time"
			page_hint=""
			g.panel("exp15")
		elif cmd=="exp15_go" and g.page=="exp15":
			if _safe():_start()
			else:page_hint="Для похода нужна безопасная стоянка на суше."
		elif cmd=="exp15_back" and g.page=="exp15":back()
		return true
	if cmd=="exp15_back" or cmd=="exp15_exit":
		back()
	elif g.page=="exp15_exit" and cmd=="exp15_leave":_return()
	elif g.page=="exp15_result" and cmd=="exp15_return":_return()
	elif g.page=="exp15_decide":
		if cmd=="exp15_beacon":_signal()
		elif cmd=="exp15_lower" and floor_id<3:
			floor_id+=1
			_station()
		elif cmd=="exp15_cache" and floor_id==3:_extract("cache")
	elif g.page=="" and g.hp>0:
		if cmd=="exp15_act":_use(false)
		elif cmd=="exp15_alt":_use(true)
	return true

func back()->bool:
	if not active:
		g.panel(source_page if source_page in ["saga","legends14","adventure","atlas15"] else ("atlas15" if g.in_city else ""))
	elif g.page=="exp15_result":_return()
	elif g.page in ["exp15_exit","exp15_decide"]:g.panel("")
	elif g.page=="":g.panel("exp15_exit")
	return true

func _start(retry:=false):
	if not retry:
		origin="field" if g.wild.active else ("local" if g.locals.active else "city")
		origin_health=g.hp/g.max_hp
		origin_energy=g.mana/g.max_mana
		origin_flasks=g.potions
		g.save_game()
	g.spawn_stage(1,false,false,true)
	active=true
	art=Art.new()
	art.build(g,self,is_time)
	age=0.
	if not retry:
		g.hp=maxf(1.,g.max_hp*origin_health)
		g.mana=g.max_mana*origin_energy
		g.potions=origin_flasks
	notice=""
	reward=""
	step_id=0
	if is_time:
		floor_id=1
		ticks=0
		_station()
		return
	seals=0
	alarm=false
	stealth_bonus=false
	exposed=0.
	integrity=3
	broken=false
	bell_ringing=false
	guard_hits=0
	phase="seal"
	art.animate_dragon(0.,DOME,false)
	nav.setup({"bounds":Bounds,"walls":[Rect2(-9.,2.34,18.,.42),Rect2(-1.75,4.,3.5,3.)]})
	_place()
	g.note("Держись подальше от янтарного света",3.)

func _place():
	g.hero.position=g.floor_pos(Vector2(0.,11.36))
	g.camera_target=g.hero.position
	g.panel("")
	g.update_camera(1.)
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.grace=.73
	g.sound.play("signal")

func _return():
	var text:=notice if notice!="" else "Возвращение к месту старта"
	if origin=="local":
		g.locals.enter(g.locals.region,g.locals.kind,g.locals.level,"",true,g.locals.vault)
	elif origin=="field":g.wild.enter(g.wild.loc,true)
	else:
		g.spawn_stage(g.checkpoint,true)
		g.hp=maxf(1.,g.max_hp*origin_health)
		g.mana=g.max_mana*origin_energy
		g.potions=origin_flasks
		g.panel("")
		g.update_camera(1.)
		g.save_game()
	g.note(text,3.4)

func _end(text:String,detail:String,silver:=0,xp:=0,loot:=[]):
	if phase=="result":return
	phase="result"
	notice=text
	g.sound.play("win" if detail!="" else "death")
	# Mark the durable result before the first save. Never issue repeat loot.
	if detail!="":
		g.emit_event("expedition",0,detail)
		if silver>0:g.wild.gain(xp,silver,loot)
		else:g.save_game()
	g.panel("exp15_result")

func _spawn(at:Vector2,ranged:bool,title:String,vigor:float,droid:=false)->Dictionary:
	var f:Dictionary=g.spawn_enemy("archer" if ranged else "knight",at.x,at.y)
	var level:=minf(40.,g.town.level()-1.)
	f.maximum=roundi(vigor*(1.+.063*level))
	f.hp=f.maximum
	f.mult=.69+.015*level+.07*(floor_id-1 if droid else 0.)
	f.active=true
	f.title=title
	f.speed=2.42+.11*(floor_id-1 if droid else 0.)
	f.cool=.68
	if droid:
		f.rig15=art.droid(f.node,ranged,floor_id==3 and not ranged)
		art.animate_droid(f,age)
	g.ring(at,1.15,ORANGE,.48)
	return f

func _use(alt:bool):
	if phase in ["flight","escort","result"]:return
	var dest:=target(alt)
	if not near(dest):
		g.destination=dest
		g.ring(dest,1.16,GOLD,.58)
		return
	g.destination=null
	g.motion.stop()
	match phase:
		"seal":
			var i:=1 if dest==SEALS[1] else 0
			if seals&(1<<i):return
			seals|=1<<i
			art.seals[i].hide()
			g.sparks(dest,JADE)
			g.sound.play("crystal")
			if seals==3:
				art.dome.hide()
				art.fence.hide()
				art.cone.hide()
				nav.setup({"bounds":Bounds,"walls":[]})
				g.ring(DOME,2.18,JADE,.9)
				phase="bell"
				g.note("Купол пал. Драконица слышит колокола.",3.)
				stealth_bonus=not alarm
		"bell":
			if alt:
				if broken:return
				art.towers[step_id].rotation.z=.86
				broken=true
				g.sparks(dest,GOLD)
				g.sound.play("heavy")
				g.note("Тетива перерезана. Путь свободен.")
			else:_ring()
		"relay":
			art.relays[charge].hide()
			charge+=1
			g.sparks(dest,VIOLET)
			g.sound.play("crystal")
			if charge>=floor_id-1:phase="console"
			if floor_id==3 and charge==1:
				_flip()
				g.note("Заслон сдвинулся. Доберись до правого реле.")
		"console":
			if g.alive_count()>0:
				g.note("Сначала останови Дроидов у щита.")
				return
			record=maxi(record,floor_id)
			g.sound.play("rune")
			g.save_game()
			g.panel("exp15_decide")

func target(alt:=false)->Vector2:
	match phase:
		"seal":
			if seals==1:return SEALS[1]
			if seals==2:return SEALS[0]
			if near(SEALS[1]):return SEALS[1]
			if near(SEALS[0]):return SEALS[0]
			return SEALS[1] if alt else SEALS[0]
		"bell","flight":return TOWERS[step_id] if alt else BELLS[step_id]
		"relay":return PYLONS[charge]
	return REMOTE

func _ring():
	phase="flight"
	from=DOME if step_id==0 else BELLS[step_id-1]
	flight=0.
	pulse=0.
	bell_ringing=false
	g.sound.play("chime")
	g.ring(BELLS[step_id],1.9,JADE,.71)
	if broken:return
	var source:Vector2=TOWERS[step_id]
	art.aim_tower(step_id,source,BELLS[step_id])
	g.note("Закрой колокол щитом или прими удар на себя!",2.7)
	g.ring(BELLS[step_id],1.85,ORANGE,2.35)
	if g.alive_count()<4:
		_spawn(source+Vector2.DOWN*1.45,step_id==1,"Стрелок зверинца" if step_id==1 else "Дозорный",57.)

func _deliver():
	if step_id==2:
		var award:=not rescued
		rescued=true
		reward="Зов драконицы доступен при осаде."
		if award:
			reward+="   +%d серебра"% (90 if stealth_bonus else 70)
		else:reward+="   Награда уже получена."
		_end("Птенцы узнали мать","dragon",(90 if stealth_bonus else 70) if award else 0,112,[0,0,0,0,2,0])
		return
	step_id+=1
	phase="bell"
	broken=false
	g.note("Осталось колоколов — %d"%(3-step_id))

func _dragon(dt:float):
	var point:=pos()
	if phase=="seal":
		var angle:=sin(age*1.07)*1.3
		art.cone.rotation.y=angle
		var delta:=point-Vector2(0.,7.)
		var lit:bool=delta.length()<7.25 and absf(Vector2.DOWN.rotated(-angle).angle_to(delta))<.36
		if not alarm:
			exposed=clampf(exposed+(dt if lit else -2.*dt),0.,.48)
			if exposed>=.48:
				alarm=true
				art.cone.hide()
				_spawn(Vector2(-3.36,3.83),false,"Служитель Светлоликого",72.)
				_spawn(Vector2(3.36,3.83),true,"Стрелок зверинца",61.)
				g.sound.play("boss")
				g.note("Тревога! Поднялась стража зверинца.")
	var destination:Vector2=DOME if step_id==0 else BELLS[step_id-1]
	if phase=="flight":
		flight+=dt
		var stop:Vector2=BELLS[step_id]
		var t:=smoothstep(0.,2.68,flight)
		destination=from.lerp(stop,t)
		art.look(from,stop)
		pulse-=dt
		if pulse<=0. and flight<2.6:
			pulse=.56
			g.ring(stop,1.4+.6*t,JADE,.61)
			g.sparks(destination.lerp(stop,.38),JADE)
		if not broken and flight>.95 and not bell_ringing:
			var u:=clampf((flight-.95)/1.4,0.,1.)
			var src:Vector2=TOWERS[step_id]
			var bolt:Vector2=src.lerp(stop,u)
			if not art.bolt.visible:g.sound.play("arrow")
			art.fire(bolt,src,stop,u)
			var shield:bool=g.state=="block"
			# Resolve exactly once. A roll through the bolt spares the hero,
			# but leaves the approaching dragon exposed.
			var covering:bool=shield and u>.88 and point.distance_to(stop)<1.68
			if covering or (point.distance_to(bolt)<(.99 if shield else .65) and g.state!="dodge"):
				bell_ringing=true
				if shield:
					guard_hits+=1
					g.sound.play("parry")
					g.note("Щит выдержал. Драконица в безопасности.")
				else:g.take_hit(18.,null,false,point.direction_to(src))
				g.sparks(bolt,GOLD)
			elif u>=1.:
				bell_ringing=true
				integrity-=1
				g.sparks(stop,ORANGE)
				g.note("Болт пробил крыло! Прочность — %d/3"%integrity)
			if bell_ringing:art.bolt.hide()
		if integrity<=0:
			reward="Подрежь тетиву до звона или встань на пути болта."
			_end("Драконица вернулась под защиту купола","")
			return
		if flight>2.85 and g.hp>0:
			if step_id==2:
				if not art.dragon.eyes.visible:
					art.dragon.eyes.show()
					g.ring(stop,3.1,JADE,.95)
					g.sound.play("reply")
					g.note("— Вижу… И сына, и дочку.",2.)
				# Spread the family along the camera's horizontal axis so the
				# large ribcage cannot hide the hatchlings on a phone.
				g.invulnerable=maxf(g.invulnerable,.38)
				var reunion:=smoothstep(2.85,3.86,flight)
				destination+=Vector2(-2.6,1.19)*reunion
				art.dragon.body.rotation.y=lerp_angle(art.dragon.body.rotation.y,-1.19,reunion)
				art.bells[2].position.y=-2.64*reunion
				for i in 2:
					var child=art.young[i]
					var aim:Vector3=g.floor_pos(stop+(Vector2(1.59,-1.79) if i==0 else Vector2(2.74,.42)))
					child.body.position=child.body.position.move_toward(aim,dt*2.91)
					child.body.rotation.y=lerp_angle(child.body.rotation.y,1.86,dt*4.1)
				if flight>5.28:_deliver()
			else:_deliver()
	art.animate_dragon(age,destination,phase=="flight")

func _station():
	g.dismiss()
	for f in g.foes:
		f.node.hide()
		f.node.queue_free()
	g.foes.clear()
	g.arrows.clear()
	g.bolts.clear()
	g.history.clear()
	g.reset_combat()
	g.state="idle"
	g.cast=false
	g.phase=0.
	g.hero_hit.clear()
	g.hp=minf(g.max_hp,g.hp+(.17*g.max_hp if floor_id>1 else 0.))
	charge=0
	phase="console" if floor_id==1 else "relay"
	for i in 2:art.relays[i].visible=i<floor_id-1
	art.place_batteries(battery_sites())
	lane=floor_id%2
	shocks=0.
	replacements=0
	_apply_lane()
	_place()
	var boost:float=minf(1.48,1.+.05*ticks)*[1.12,1.40,1.78][floor_id-1]
	_spawn(Vector2(-2.7,6.55),false,"Дроид-Работник",boost*(48.+9.*floor_id),true)
	_spawn(Vector2(3.1,-5.7),true,"Дроид-Мастер",boost*(53.+8.*floor_id),true)
	if floor_id>=2:_spawn(Vector2(-2.1,-7.8),false,"Дроид-Стражник",boost*(61.+12.*floor_id),true)
	if floor_id==3:_spawn(Vector2(3.2,7.9),true,"Дроид-Мастер",boost*74.,true)
	g.note("Станция %d   ·   Путь открыт %s"%[floor_id,"слева" if lane else "справа"],2.8)

# Give the second station flanking cover. The third has two offset rows
# of power banks, so the direct approach to the console is exposed.
func battery_sites()->Array:
	match floor_id:
		2:return [Vector2(1.3,4.45),Vector2(-1.3,-4.45)]
		3:return [Vector2(-3.55,3.35),Vector2(3.55,3.35),Vector2(-1.1,-4.1),Vector2(1.1,-4.1)]
	return []

func _apply_lane():
	var wall:=Rect2(-3.2 if lane else -9.,-.67,12.2,1.34)
	var walls:=[wall]
	for at in battery_sites():walls.append(Rect2(at-Vector2(.86,.78),Vector2(1.72,1.56)))
	nav.setup({"bounds":Bounds,"walls":walls})
	art.barrier.position.x=wall.get_center().x

func _flip():
	# A shifting wall must never swallow an actor, including a summoned echo.
	var next:=Rect2(-9. if lane else -3.2,-.67,12.2,1.34)
	if next.grow(.53).has_point(pos()):return
	if is_instance_valid(g.ghost) and next.grow(.51).has_point(g.xz(g.ghost.position)):return
	for f in g.foes:
		if not f.dead and next.grow(.51).has_point(g.xz(f.node.position)):return
	lane=1-lane
	_apply_lane()
	g.sound.play("heavy")
	g.ring(Vector2(-6.04 if lane else 6.04,0.),1.63,VIOLET,.88)

func _signal():
	phase="escort"
	countdown=12.
	shocks=0.
	g.panel("")
	g.ring(REMOTE,2.75,VIOLET,.85)
	g.sound.play("echo")
	g.note("Удерживай круг. Маяк позовёт бойцов.",2.75)
	art.portal.show()
	_spawn(REMOTE+Vector2(5.,1.53),false,"Дроид-Стражник",82.+floor_id*12.,true)
	_spawn(REMOTE+Vector2(-5.,1.53),true,"Дроид-Мастер",71.+floor_id*12.,true)

func _reinforce():
	for side in [-1.,1.]:
		var guard=g.make_actor("guard",REMOTE+Vector2(side*1.79,.44))
		guard.outfit(0,0,2)
		escorts.append({"node":guard,"wait":0.,"point":Vector2.ZERO})
		g.ring(g.xz(guard.position),.92,JADE,.75)
	g.sound.play("reply")
	g.note("Ветераны прошли сквозь портал. Держи круг!")

func _extract(detail:String):
	var award:=false
	if detail=="beacon":
		award=not beacon
		beacon=true
		reward="Маяк синхронизирован. Ветераны забрали детали."
		if award:reward+="   +64 серебра"
	else:
		award=not cache
		cache=true
		reward="Из тайника Мастера вынесены кристаллы."
		if award:reward+="   +125 серебра"
	if not award:reward+="   Награда уже получена."
	_end("Обратный портал открыт" if detail=="beacon" else "Хранилище Станции 3",detail,(64 if detail=="beacon" else 125) if award else 0,98 if detail=="beacon" else 165,[2,0,0,0,0,2] if detail=="beacon" else [3,0,0,0,4,0])

func _time(dt:float):
	var today:=floori(age/DAY)
	if today>ticks:
		ticks=today
		_flip()
		var strength:=1.+.05*minf(10,ticks)
		for f in g.foes:
			if not f.dead:
				f.speed=minf(3.72,f.speed+.14)
				f.mult=minf(1.55,f.mult+.045)
				f.hp=minf(f.maximum,f.hp+roundf(f.maximum*.06))
		if phase!="escort" and g.alive_count()>0 and g.alive_count()<4 and ticks%2==0 and replacements<2:
			replacements+=1
			var p:=Vector2(-5.1 if lane else 5.1,-3.35 if pos().y>0 else 3.35)
			_spawn(p,false,"Сменный Дроид",46.*strength,true)
			g.note("Пришла новая смена. Проход "+("слева" if lane else "справа"))
		elif phase!="escort":g.note("Новые сутки. Проход "+("слева" if lane else "справа"))
	art.cog.rotation.y=age*.86
	art.dial.rotation.z=age*TAU/DAY
	for f in g.foes:
		if not f.has("rig15"):continue
		if not f.dead:art.animate_droid(f,age)
		else:
			f.rig15.rotation.x=1.57*smoothstep(0.,.56,f.clock)
			f.rig15.position.y=.54+.47*(1.-smoothstep(0.,.56,f.clock))
	if phase=="escort":
		art.portal.rotation.y=age*1.86
		if pos().distance_to(REMOTE)<2.75:countdown-=dt
		if countdown<=6. and escorts.is_empty():_reinforce()
		for ally in escorts:
			ally.wait-=dt
			var a:Vector2=g.xz(ally.node.position)
			var target_f=null
			var closest:=9.
			for f in g.foes:
				if f.dead:continue
				var d:=a.distance_to(g.xz(f.node.position))
				if d<closest and nav.clear(a,g.xz(f.node.position),.1):
					closest=d
					target_f=f
			if target_f and ally.wait<=0.:
				g.aim(ally.node,a.direction_to(g.xz(target_f.node.position)))
				g.ring(a,.84,JADE,.42)
				ally.point=g.xz(target_f.node.position)
				g.damage_foe(target_f,22.,a.direction_to(g.xz(target_f.node.position)))
				ally.wait=1.1
			ally.node.pose(dt,"attack" if ally.wait>.62 else "idle",clampf((1.1-ally.wait)/.48,0.,1.))
		if countdown<=0.:_extract("beacon")
	elif floor_id==3 and g.alive_count()>0:
		shocks-=dt
		if shocks<=0.:
			shocks=4.65
			impact=pos()
			g.ring(impact,1.86,ORANGE,1.35)
			g.sound.play("crystal")
		elif shocks<=3.3 and shocks+dt>3.3:
			g.sparks(impact,ORANGE)
			g.ring(impact,1.86,ORANGE,.34)
			if pos().distance_to(impact)<1.86:g.take_hit(19.,null,true)

func _summon():
	var victim=g.nearest(24.)
	if victim==null:
		g.note("Дождись появления противника.")
		return
	summons=true
	art=Art.new()
	art.flyby(g)
	strike=g.xz(victim.node.position)
	approach=pos().direction_to(strike)
	if approach.is_zero_approx():approach=g.face
	passage=2.35
	g.ring(strike,3.96,JADE,1.16)
	g.sound.play("signal")
	g.note("Зов услышан. Драконица идёт на помощь.")

func _fly(dt:float):
	var before:=passage
	passage=maxf(0.,passage-dt)
	var p:=strike+approach*(1.15-passage)*10.
	art.look(strike,strike+approach)
	art.animate_dragon(2.35-passage,p,true,2.56+absf(passage-1.15)*1.46)
	if before>1.15 and passage<=1.15:
		g.ring(strike,3.96,JADE,.8)
		g.sound.play("heavy")
		g.shake=.16
		for f in g.foes:
			if f.dead:continue
			var enemy_at:Vector2=g.xz(f.node.position)
			if strike.distance_to(enemy_at)<3.96:
				g.sparks(enemy_at,JADE)
				g.damage_foe(f,43.+minf(20.,g.town.level()*1.2),approach,true)
	if passage<=0.:
		art.root.hide()
		art.root.queue_free()
		art=null

func step(dt:float):
	if g.hp<=0 or g.page!="":return
	if g.siege.active and passage>0.:
		_fly(dt)
		return
	if not active or phase=="result":return
	if g.destination!=null and pos().distance_to(g.destination)<1.04 and not g.destination in BELLS:
		g.destination=null
		g.motion.stop()
	age+=dt
	if is_time:_time(dt)
	else:_dragon(dt)

func draw(h):ui.draw(self,h)
func hud(h):
	if g.siege.active:
		if rescued and not summons and not g.siege._ended:
			h.button("exp15_sky","Зов драконицы",Vector2(h.size.x-124.,274.),204.,false,48.)
	elif active:ui.hud(self,h)
