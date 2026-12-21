extends RefCounted
# Isolated side hunts, entered from a safe location. The originating scene's
# saved location remains authoritative. No enemy handles or transient shields
# are serialized. The three distinct trophies are persistent per hero.
const Art=preload("res://legends/hunts_art.gd")
const PIER=Vector2(-1.74,8.35)
const SPRING=Vector2(0.,-9.55)
const DEN=Vector2(0.,-17.8)
const AMBER=Color("ffbb64")
const RUSH=Color("ff7655")
const JADE=Color("83f7d8")
const INK=Color("0b161eea")
const RECORDS=["Корона Арха","Клык песчаного червя","Кристалл миража"]
const REWARDS=["+62 серебра   ·   2 кристалла","+48 серебра   ·   3 шкуры","+36 серебра   ·   2 эссенции"]
const SHELL_TIME:=6.
var g
var active:=false
var trophies:=0
var worm:=false
var art
var beast:Dictionary={}
var shell_used:=false
var shell_time:=0.
var answered:=0
var clock:=0.
var phase:=""
var result:=""
var outcome:=-1
var route:=false
var river:=0.
var rise:=0.
var burst_point:=Vector2.ZERO
var start_point:=Vector2.ZERO
var last_wave:=Vector2.ZERO
var lured:=false
var previous:=""
var origin_hp:=1.
var origin_mana:=1.
var origin_pots:=3
var dust:=0.
var poison:=Vector2.ZERO
var hiss:=0.
var volley:=0.

func _init(game):g=game
func fresh():
	unload()
	trophies=0
func read_save(cfg):trophies=clampi(int(cfg.get_value("hunts14","trophies",0)),0,7)
func write(cfg):
	if trophies>0:cfg.set_value("hunts14","trophies",trophies)
func unload():
	active=false
	if art and is_instance_valid(art.root):
		art.root.hide()
		art.root.queue_free()
	art=null
	beast={}
	phase=""
func won(i:int)->bool:return bool(trophies&(1<<i))

func _hero()->Vector2:return g.xz(g.hero.position)
func _point(f:Dictionary)->Vector2:return g.xz(f.node.position)
func _safe()->bool:
	if not g.has_save or g.hp<=0 or g.siege.active:return false
	if g.in_city:return true
	if g.locals.active:return not g.locals.hostile() and not g.folio.walking()
	return g.wild.active and not g.wild.sail() and not g.wild.danger()

func command(cmd:String)->bool:
	if cmd in ["hunt_basilisk","hunt_worm"]:
		if not active and g.page in ["adventure","legends14","region_book"]:
			if _safe():_start(cmd=="hunt_worm")
			else:
				g.panel("")
				g.note("Нужна безопасная стоянка на суше",3.)
		return true
	if not active:return false
	if cmd=="title":
		g.save_game()
		return false
	if cmd in ["home","retry"] and g.page in ["pause","dead"]:
		_return_home()
		return true
	if cmd=="hunt_exit" and g.page=="":
		_return_home()
		return true
	if cmd=="hunt_context" and g.page=="":
		if phase=="result":_return_home()
		elif phase=="revealed" and lured and _hero().distance_to(_point(beast))<5.5:_mark()
		elif phase in ["under","emerge","revealed","trace","burrow"]:
			route=true
			_guide()
		return true
	return false

func _start(is_worm:bool):
	if active or not _safe():return
	previous="field" if g.wild.active else ("local" if g.locals.active else "city")
	g.save_game()
	origin_hp=g.hp/g.max_hp
	origin_mana=g.mana/g.max_mana
	origin_pots=g.potions
	g.spawn_stage(1,false,false,true)
	active=true
	worm=is_worm
	shell_used=false
	shell_time=0.
	outcome=-1
	answered=0
	route=false
	lured=false
	result=""
	clock=0.
	river=0.
	dust=0.
	hiss=0.
	volley=3.1
	art=Art.new()
	art.build(g, worm,PIER,SPRING,DEN)
	g.hp=maxf(1.,origin_hp*g.max_hp)
	g.mana=origin_mana*g.max_mana
	g.potions=origin_pots
	g.hero.position=g.floor_pos(Vector2(0.,12.5 if worm else 14.27))
	g.camera_target=g.hero.position
	g.panel("")
	g.update_camera(1.)
	g.grace=.65
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	beast=_spawn(Vector2(-1.4,8.76) if worm else Vector2(-.7,9.95),false)
	if worm:
		last_wave=Vector2(3.3,8.4)
		_dive()
	else:
		phase="duel"
		art.animate(beast.parts,.0,0.,0.)
	g.sound.play("boss")

func _return_home():
	var msg:=result if result!="" else "Охота прервана"
	if previous=="local":
		g.locals.enter(g.locals.region,g.locals.kind,g.locals.level,"",true,g.locals.vault)
	elif previous=="field":g.wild.enter(g.wild.loc,true)
	else:
		g.spawn_stage(g.checkpoint,true)
		g.hp=maxf(1.,g.max_hp*origin_hp)
		g.mana=g.max_mana*origin_mana
		g.potions=origin_pots
		g.panel("")
		g.update_camera(1.)
		g.save_game()
	g.note(msg,3.1)

func _spawn(p:Vector2,young:bool)->Dictionary:
	var f:Dictionary=g.spawn_enemy("knight" if young else "boss",p.x,p.y)
	var level:=roundi(1.+g.town.combat_rank())
	f.maximum=(310+level*27) if young else (640+level*86+level*level*2)
	if worm:f.maximum=roundi(f.maximum*.72)
	f.hp=f.maximum
	f.title="Молодой василиск" if young else ("Песчаный червь" if worm else "Король василисков")
	f.mult=.95+minf(1.7,level*.044)
	f.parts=art.rig(f.node,young)
	f.cool=.87
	f.active=true
	f.swing=0.
	f.warn=0.
	f.pounce=0.
	f.answered=false
	g.aim(f.node,p.direction_to(_hero()))
	return f

func finished()->bool:return active and phase=="result"

func _finish(id:int):
	if phase=="result":return
	phase="result"
	outcome=id
	g.destination=null
	g.hud.release_all()
	g.dismiss()
	g.bolts.clear()
	g.reset_combat()
	g.state="idle"
	g.cast=false
	g.phase=0.
	g.history.clear()
	g.hero.pose(.01,"idle",0.)
	for f in g.foes:
		f.dead=true
		f.node.hide()
	if worm:art.wave.hide()
	if id<0:
		result="Охота сорвалась. Снаряжение сохранено."
		g.hp=1.
		g.invulnerable=2.
		return
	if won(id):
		result="Трофей уже в коллекции. Повтор без награды."
		return
	trophies|=1<<id
	result=REWARDS[id]
	# Claim before gain() writes the save, preventing repeated taps or a reload
	# between collecting a trophy and leaving the hunting ground.
	g.wild.gain([39,32,36][id],[62,48,36][id],[[0,0,0,0,2,0],[0,0,3,0,0,0],[0,0,0,0,0,2]][id])
	g.ring(_hero(),1.95,JADE,.88)
	g.sound.play("loot")

# Runs after the rounded incoming damage and before normal death handling.
# A hard hit cannot skip the 3% shield. Mark the king temporarily untargetable
# without triggering death, kill credit, or appending actors mid-iteration.
func guard(f:Dictionary)->bool:
	if worm or phase=="result":return false
	if f.node==beast.node:
		if not shell_used and f.hp<=ceili(.03*f.maximum):
			f.hp=ceili(.03*f.maximum)
			f.dead=true
			f.wind=0.
			f.stun=0.
			f.parts.body.hide()
			f.parts.stone.show()
			shell_used=true
			shell_time=SHELL_TIME
			phase="shell"
			hiss=0.
			g.ring(_point(f),1.84,JADE,.72)
			g.sound.play("rune")
			return true
	elif phase=="shell" and not f.answered:
		f.answered=true
		answered+=1
		f.wind=0.
		f.dead=true
		f.node.hide()
		g.sparks(_point(f),JADE)
		g.ring(_point(f),.92,JADE,.44)
		g.sound.play("parry")
		_focus()
		return true
	return false

func _wards():
	var origin:=_hero()
	var axis:=origin.direction_to(_point(beast))
	if axis.is_zero_approx():axis=Vector2.UP
	for s in [-1.,1.]:
		var direction:Vector2=axis.rotated(s*.91)
		var p:Vector2=g.slide(origin,direction*1.86,.46)
		if p.distance_to(origin)<.94:p=g.slide(origin,-direction*1.68,.46)
		var f:=_spawn(p,true)
		f.pounce=2.5 if s<0 else 4.5
		f.duration=f.pounce
		g.ring(p,.76,RUSH,.57)
	_focus()

func _focus():
	# Preserve explicit thumb aim. Neutral attacks turn to the surviving guard.
	if g.state in ["dodge","block"] or g.hud.auto_dir.length_squared()>.001:return
	var target=g.nearest(15.)
	if target==null:return
	var axis:=_hero().direction_to(_point(target))
	if not axis.is_zero_approx():
		g.face=axis
		g.aim(g.hero,g.face)

func _thaw():
	beast.parts.stone.hide()
	beast.parts.body.show()
	beast.dead=false
	beast.cool=.8
	beast.stun=.56
	beast.wind=0.
	phase="duel"
	shell_time=0.
	for f in g.foes:
		if f.node!=beast.node:
			f.node.hide()
			f.dead=true
	g.ring(_point(beast),2.1,JADE,.62)
	g.sparks(_point(beast),JADE)
	g.sound.play("hit")
	_focus()

func _follow(f:Dictionary,dt:float,speed:float):
	var p:=_point(f)
	var d:Vector2=g.direction_to(p,_hero(),g.body_radius(f.node))
	if not d.is_zero_approx():
		g.move_unit(f.node,d*dt*speed)
		g.aim(f.node,d)

func _shell(dt:float):
	if g.foes.size()==1:_wards()
	shell_time-=dt
	# A volley may interrupt both guards on their first frame. Keep the
	# feedback on screen long enough to see it, without extending the shield.
	if (answered==2 and shell_time<=SHELL_TIME-.81) or shell_time<=0.:
		_thaw()
		return
	for i in range(1,g.foes.size()):
		var f:Dictionary=g.foes[i]
		if f.dead:continue
		f.pounce-=dt
		f.swing=maxf(0.,f.swing-dt)
		var dist:=_point(f).distance_to(_hero())
		if dist>1.17 and f.pounce>.32:_follow(f,dt,3.45)
		g.aim(f.node,_point(f).direction_to(_hero()))
		if f.pounce<=0.:
			f.swing=.24
			f.pounce=2.74
			g.ring(_point(f),1.98,RUSH,.32)
			if dist<1.98:g.take_hit(18.,f)
			else:g.evade()
		art.animate(f.parts,clock+i,clampf(1.-f.pounce,0.,1.),f.swing/.24)
	if g.move_dir.is_zero_approx() and g.state=="idle":_focus()

func _duel(dt:float):
	if beast.dead:
		_finish(0)
		return
	volley-=dt
	if volley<=0.:
		volley=4.95
		hiss=1.14
		poison=_hero()
		g.ring(poison,1.86,RUSH,hiss)
	if hiss>0.:
		hiss-=dt
		if hiss<=0.:
			g.ring(poison,1.86,JADE,.33)
			g.sparks(poison,JADE)
			if _hero().distance_to(poison)<1.86:g.take_hit(17.,beast,true)
	_attack(dt,1.48,2.02,16.,2.48)

func _attack(dt:float,reach:float,impact:float,power:float,speed:float):
	var f:=beast
	var p:=_point(f)
	var dist:=p.distance_to(_hero())
	g.motion.foe(f,dt)
	f.swing=maxf(0.,f.swing-dt)
	f.cool-=dt
	if f.stun>0.:
		f.stun=maxf(0.,f.stun-dt)
		f.warn=0.
		f.cool=maxf(.3,f.cool)
	elif f.warn>0.:
		f.warn-=dt
		if f.warn<=0.:
			f.swing=.26
			f.cool=1.04
			g.ring(p,impact,AMBER,.27)
			var forward:Vector2=f.dir
			if dist<impact and forward.dot(p.direction_to(_hero()))>-.11:
				g.take_hit(power,f)
			g.sound.play("hit")
	else:
		var d:=p.direction_to(_hero())
		g.aim(f.node,d)
		if dist>reach and speed>0.:_follow(f,dt,speed)
		elif dist<=reach and f.cool<=0.:
			f.warn=.72
			f.dir=d
			g.ring(p,impact,RUSH,.72)
	art.animate(f.parts,clock,clampf(1.-f.warn/.72,0.,1.) if f.warn>0. else .0,f.swing/.26)

func _dive():
	beast.dead=true
	beast.node.hide()
	beast.warn=0.
	beast.swing=0.
	beast.stun=0.
	phase="under"
	rise=2.55
	start_point=last_wave
	lured=false
	art.wave.show()
	art.wave.position=g.floor_pos(start_point)

func _guide():
	if not route:return
	var dest:=PIER
	if phase=="trace":dest=SPRING+Vector2(0.,1.32)
	elif phase=="burrow":dest=DEN
	elif phase=="revealed" and lured:dest=_point(beast)
	if _hero().distance_to(dest)<.48:
		g.destination=null
		route=false
	else:g.destination=dest

func _sand(dt:float):
	if phase=="revealed" and beast.dead:
		_finish(1)
		return
	if g.move_dir.length_squared()>.001:route=false
	_guide()
	art.gems.rotation.y=clock*.88
	art.gems.position.y=.07*sin(clock*2.)
	art.lure.rotation.y=clock*.26
	dust-=dt
	if phase=="trace" or phase=="burrow":
		river=move_toward(river,SPRING.y,dt*6.7)
		art.wave.position=g.floor_pos(Vector2(sin(1.2*river)*.44,river))
		if river<=SPRING.y+.01:art.wave.hide()
		if phase=="trace" and _hero().distance_to(SPRING)<2.27:
			phase="burrow"
			g.ring(SPRING,1.93,JADE,.83)
			g.sound.play("rune")
			art.spring.hide()
			art.trove.show()
			g.destination=null
			route=false
		elif phase=="burrow" and _hero().distance_to(DEN)<1.15:
			art.trove.hide()
			_finish(2)
		return
	rise-=dt
	if phase=="under":
		var aim:=_hero()
		var at:=start_point.lerp(aim,smoothstep(0.,2.55,2.55-rise))
		art.wave.position=g.floor_pos(at)
		art.wave.rotation.y=atan2(start_point.x-aim.x,start_point.y-aim.y)
		if dust<=0.:
			dust=.24
			g.sparks(at,AMBER)
		if rise<=0.:
			burst_point=aim
			lured=aim.distance_to(PIER)<1.54
			phase="emerge"
			rise=.93
			g.ring(burst_point,1.72,RUSH,.92)
	elif phase=="emerge" and rise<=0.:
		art.wave.hide()
		phase="revealed"
		rise=6.3 if lured else 4.64
		last_wave=burst_point
		beast.node.position=g.floor_pos(g.slide(burst_point,Vector2.UP*.48,.61))
		beast.node.show()
		beast.dead=false
		beast.cool=1.14
		g.sparks(burst_point,AMBER)
		g.ring(burst_point,2.12,AMBER,.49)
		g.sound.play("boss")
		if _hero().distance_to(burst_point)<1.72:g.take_hit(12.,beast,true)
		_focus()
		_attack(dt,2.28,2.76,16.,0.)
	elif phase=="revealed":
		_attack(dt,2.28,2.76,16.,0.)
		if not beast.dead and rise<=0.:_dive()

func _mark():
	if beast.dead:return
	phase="trace"
	beast.dead=true
	beast.node.hide()
	art.trail.show()
	art.lure.hide()
	river=_point(beast).y
	art.wave.position=beast.node.position
	art.wave.rotation.y=0.
	art.wave.show()
	g.destination=null
	route=false
	g.ring(_point(beast),1.9,JADE,.71)
	g.sound.play("rune")

func tick(dt:float):
	if not active or phase=="result":return
	clock+=dt
	art.tide.position.y=.046*sin(clock*.84)
	if worm:_sand(dt)
	elif phase=="shell":_shell(dt)
	else:_duel(dt)
	if g.hp<=0.:
		_finish(-1)
		return
	if phase!="result":
		g.separate_actors()
		if g.state=="idle" and g.move_dir.is_zero_approx() and g.hud.auto_dir.is_zero_approx():_focus()

func hint()->String:
	match phase:
		"duel":
			if hiss>0.:return "Ядовитый взгляд   ·   выйди из круга"
			if shell_used:return "Панцирь расколот   ·   добей короля"
			return "На 3% здоровья василиск окаменеет"
		"shell":return "Обе атаки сорваны   ·   панцирь треснул" if answered==2 else "Сбей атаки двух стражей   ·   %d / 2   ·   %.1f с"%[answered,shell_time]
		"under":return "Примани волну в золотой круг у опоры"
		"emerge":return "Червь под мостом   ·   перекат из круга" if lured else "Перекат из красного круга!"
		"revealed":return "Поставь метку или убей червя   ·   %.1f с"%rise if lured else "Для метки вымани червя к опоре моста"
		"trace":return "Метка ведёт через мост к фонтану"
		"burrow":return "Мираж исчез   ·   найди клад за фонтаном"
	return ""

func hud(h):
	h.aim_guide()
	if g.red>0.:h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(.8,0,0,minf(g.red,.23)))
	var x:float=h.size.x*.5
	h.grad(Rect2(0,0,h.size.x,155),Color(h.INK,.74),Color(h.INK,0),true)
	h.bar(Vector2(90,62),222,clampf(g.hp/g.max_hp,0,1))
	h.medallion(Vector2(60,61),35,5,h.BRASS)
	g.wild.atlas._fit(h,g.build.hero_name,Vector2(97,37),127.,21,h.IVORY,true,0.)
	h.words("%d / %d"%[ceili(g.hp),g.max_hp],Vector2(320,39),16,h.IVORY,h.BODY,1.)
	h.grad(Rect2(93,83,219*g.mana/g.max_mana,8),Color("5279c4"),h.BLUE)
	h.words(str(floori(g.mana)),Vector2(319,88),16,h.BLUE,h.BODY,0.)
	h.menu_icon("pause",Vector2(h.size.x-57,51))
	h.menu_icon("sound",Vector2(h.size.x-130,51))
	h.button("hunt_exit","К месту старта",Vector2(144,139),235,false,52)
	if not finished():h.controls()
	var caption:="Песчаный червь" if worm else "Король василисков"
	var tip:=hint()
	if phase=="result":
		var c:=Vector2(x,h.size.y*.43)
		var box:=Rect2(c-Vector2(268,109),Vector2(536,222))
		h.draw_colored_polygon(h.bevel(box,14),INK)
		h.rim(box,14,h.GOLD,h.BRASS)
		h.words(RECORDS[outcome] if outcome>=0 else "Отступление",c-Vector2(0,61),34,h.IVORY,h.TITLE)
		g.wild.atlas._fit(h,result,c-Vector2(0,7),488,20,JADE)
		h.button("hunt_context","Вернуться",c+Vector2(0,60),313,true,62)
		return
	var box:=Rect2(x-244.,14.,488.,100.)
	h.draw_colored_polygon(h.bevel(box,12),INK)
	h.rim(box,12,h.BRASS,Color("2f4048"))
	h.words(caption,Vector2(x,38),30,h.IVORY,h.TITLE)
	if phase not in ["trace","burrow"]:h.bar(Vector2(x-185.,60),370.,clampf(float(beast.hp)/beast.maximum,0.,1.))
	else:h.linework(Vector2(x,65),177.)
	g.wild.atlas._fit(h,tip,Vector2(x,90),459,19,JADE if phase!="emerge" and hiss<=0. else RUSH)
	if g.notice_time>0.:
		h.draw_colored_polygon(h.bevel(Rect2(x-233,123,466,37),9),INK)
		g.wild.atlas._fit(h,g.notice,Vector2(x,141),444,18,h.IVORY)
	if phase=="shell":
		for i in range(1,g.foes.size()):
			var f:Dictionary=g.foes[i]
			if f.dead:continue
			var p:Vector2=g.camera.unproject_position(f.node.position+Vector3.UP*1.72)
			h.draw_circle(p,23.,INK)
			h.draw_arc(p,21.,-PI*.5,-PI*.5+TAU*clampf(f.pounce/f.duration,.001,1.),24,RUSH,3.)
			h.words("%.1f"%maxf(0.,f.pounce),p,16,h.IVORY)
	if worm:
		var action:="К опоре моста"
		if phase=="revealed" and lured:
			action="Поставить метку" if _hero().distance_to(_point(beast))<5.5 else "К червю"
		elif phase=="trace":action="К фонтану"
		elif phase=="burrow":action="В логово"
		h.button("hunt_context",action,Vector2(x,h.size.y-(76 if h.touch else 183)),306,true,62)
