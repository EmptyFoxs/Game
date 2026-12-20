extends RefCounted

const Bestiary=preload("res://wild/packs/bestiary.gd")
const ROOMS=["inn","market","forge","castle","temple","house","cellar"]
const DOOR=Vector2(8.6,0)
const DEPTH=Vector2(-8.6,0)
var g
var w
var active:=false
var saved:=false
var region:=0
var kind:="city"
var level:=0
var origin:="world"
var under_city:=true
var root:Node3D
var data:Dictionary={}
var sites:Dictionary={}
var nav=preload("res://journey/navigation.gd").new()
var display=preload("res://journey/guide.gd").new()
var streets
var hollows
var marks:Dictionary={}
var last:=Vector2.ZERO
var health:=1.
var energy:=1.
var bottles:=3
var timer:=0.
var trail:=PackedVector2Array()
var target:=""
var arrival:=false
var moving:=0.
var stuck:=0.
var prev:Vector2
var guide:="sites"
var sheet:=0

func setup(game):
	g=game
	w=game.wild

func fresh():
	saved=false
	marks.clear()
	region=0
	kind="city"
	level=0
	origin="world"
	under_city=true
	health=1.
	energy=1.
	bottles=3
	last=Vector2.ZERO
func read_save(cfg):
	if not cfg.has_section("district"):return
	region=clampi(cfg.get_value("district","region",0),0,w.count()-1)
	kind=cfg.get_value("district","kind","city")
	if kind not in ROOMS+["city","dungeon"]:kind="city"
	level=clampi(cfg.get_value("district","floor",0),0,5)
	origin="town" if region==0 and cfg.get_value("district","origin","")=="town" else "world"
	under_city=cfg.get_value("district","urban",true)
	saved=cfg.get_value("district","active",false)
	last=cfg.get_value("district","at",Vector2.ZERO)
	health=clampf(cfg.get_value("district","hp",1.),0.,1.)
	energy=clampf(cfg.get_value("district","mana",1.),0.,1.)
	bottles=clampi(cfg.get_value("district","flasks",3),0,5)
	marks=cfg.get_value("district","marks",{})
func _capture():
	health=g.hp/g.max_hp if g.hp>0 else 1.
	energy=g.mana/g.max_mana if g.hp>0 else 1.
	bottles=g.potions if g.hp>0 else 3+g.town.data.bag
func write(cfg):
	if active:
		last=_pos() if g.hp>0 else data.start
		_capture()
	var fields:={"active":saved,"kind":kind,"region":region,"floor":level,"origin":origin,"urban":under_city,
		"at":last,"hp":health,"mana":energy,"flasks":bottles,"marks":marks}
	for key in fields:cfg.set_value("district",key,fields[key])
	timer=0.
func unload():
	if not active:return
	stop()
	active=false
	streets=null
	hollows=null
	nav.grids.clear()
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	root=null
	data={}
	sites.clear()
func _pos()->Vector2:return g.xz(g.hero.position)
func hostile()->bool:return active and kind=="dungeon"
func area()->int:return region if active else (w.region(w.pos()) if w.active else 0)
func _tag(key:String)->String:return "%d/%d/%s"%[region,level,key]
func done(key:String)->bool:return marks.has(_tag(key))
func _mark(key:String):marks[_tag(key)]=true
func valid(p:Vector2,r:float)->bool:return nav.valid(p,r)
func clear_path(a:Vector2,b:Vector2,r:float)->bool:return nav.clear(a,b,r)
func slide(p:Vector2,d:Vector2,r:float)->Vector2:return nav.slide(p,d,r)
func towards(p:Vector2,to:Vector2,r:float)->Vector2:return nav.towards(p,to,r)

func enter(i:int,place:String,floor_id:=0,at:="",resume:=false):
	if i<0 or i>=w.count() or place not in ROOMS+["city","dungeon"]:return
	if not resume:
		if not active or i!=region:origin="town" if g.in_city and i==0 else "world"
		if place=="dungeon" and not hostile():under_city=active and kind=="city"
		_capture()
	g.spawn_stage(0,false,false,true)
	active=true
	saved=true
	region=i
	kind=place
	level=0
	w.saved=false
	w.known[i]=true
	w.marker=i
	g.town.last_home=false
	g.trail.resume_trail=false
	root=Node3D.new()
	root.name="District"
	g.add_child(root)
	if hostile():
		hollows=load("res://delves/hollows.gd").new()
		level=clampi(floor_id,0,hollows.floors(i)-1)
		data=hollows.build(root,i,level)
	else:
		streets=load("res://districts/streets.gd").new()
		data=streets.city(root,i) if place=="city" else streets.interior(root,i,place)
		if place=="house":g.life.decorate()
	nav.setup(data)
	for site in data.sites:sites[site.key]=site
	if hostile():
		if done("secret"):hollows.unlock()
		else:nav.walls.append(data.gate)
		for key in ["chest","chest2","relic"]:
			if done(key):hollows.take(key)
		for n in data.traps.size():
			if done("trap"+str(n)):hollows.disarm(n)
		for n in data.enemies.size():
			var roles:PackedStringArray=Bestiary.DENS[i][5+(level+n)%3].split(" ")
			_enemy("mob"+str(n),data.enemies[n],roles[n%roles.size()])
		if sites.has("boss"):_enemy("boss",sites.boss.pos,"warden")
	var p:Vector2=data.start
	if resume and last.is_finite() and valid(last,.345):p=last
	elif sites.has(at) and valid(sites[at].pos,.345):p=sites[at].pos
	g.hero.position=g.floor_pos(p)
	g.camera_target=g.hero.position
	g.hp=maxf(1.,roundf(g.max_hp*health))
	g.mana=g.max_mana*energy
	g.potions=bottles
	g.grace=1.5
	g.panel("")
	g.update_camera(1.)
	if hostile():hollows.tick(0.,p)
	else:streets.tick(0.,p)
	if not resume:
		g.note(data.title,2.4)
		if hostile():g.emit_event("dungeon",i,str(level))
		elif place=="city":g.emit_event("city",i)
		else:
			g.emit_event("room",i,place)
			g.emit_event("interior",i,place)
	g.save_game()

func _leave():
	if kind in ROOMS:enter(region,"city",0,kind)
	elif hostile() and level>0:enter(region,"dungeon",level-1,"down")
	elif hostile() and under_city:enter(region,"city",0,"dungeon")
	elif origin=="town":
		saved=false
		g.town.go_home()
	else:
		_capture()
		saved=false
		w.last_hp=health
		w.last_mp=energy
		w.remaining=bottles
		w.enter(w.center(region)+(DEPTH if hostile() else DOOR)*.85,true)
func _enemy(key:String,p:Vector2,role:String):
	if done(key):return
	var boss:=key=="boss"
	var type:="boss" if boss else ("archer" if role in ["shaman","archer"] else "knight")
	var f:Dictionary=g.spawn_enemy(type,p.x,p.y)
	f.local_key=key
	f.role=role
	f.level=mini(40,w.level(region)+level+int(boss))
	Bestiary.outfit(g,w.packs.art,f,role,region,w.biome(region),false,false)
	f.active=false
	f.cool=1.1
	if boss:f.title="Хранитель · "+hollows.name_of(region)
func engage(f:Dictionary,dt:float)->bool:
	if f.dead:return true
	var p:Vector2=g.xz(f.node.position)
	var dist:=p.distance_squared_to(_pos())
	if not f.active and dist<49. and clear_path(p,_pos(),.05):f.active=true
	if not f.active:
		f.node.pose(dt,"idle",0.)
		return false
	if f.kind=="boss":
		if f.hp<=f.maximum*.5:f.angry=true
		if not f.angry:g.boss_enraged=false
	return true
func danger()->bool:
	for f in g.foes:
		if f.active and not f.dead and _pos().distance_squared_to(g.xz(f.node.position))<100.:return true
	return false
func kill(f:Dictionary):
	if done(f.local_key):return
	_mark(f.local_key)
	var boss:bool=f.local_key=="boss"
	var loot:=[0,0,0,0,0,0]
	loot[Bestiary.DROPS[f.role]]=3 if boss else 1
	var xp:int=180+6*f.level if boss else 24+f.level
	g.emit_event("kill",region,f.role)
	if boss:g.emit_event("boss",region,"dungeon")
	w.gain(xp,50+f.level if boss else 4,loot)
	g.note(("Страж побеждён" if boss else f.title)+"  ·  +%d опыта"%xp)
func stop():
	trail.clear()
	target=""
	arrival=false
	moving=0.
	stuck=0.
func walk(p:Vector2,key:=""):
	stop()
	g.destination=null
	trail=nav.plan(_pos(),p)
	if trail.is_empty():
		g.note("Путь закрыт. Осмотри соседние проходы")
		return
	target=key
	prev=_pos()
func _approach(key:String):
	if not sites.has(key):return
	if key=="relic" and not done("secret"):
		g.note("Сначала найди рычаг")
		return
	if key=="boss":
		for f in g.foes:
			if not f.dead and f.kind=="boss":walk(g.xz(f.node.position))
	else:walk(sites[key].pos,key)
func drive(dt:float,manual:Vector2)->Vector2:
	if manual.length_squared()>.0001 or g.attack_held:stop()
	if trail.is_empty():return manual
	var p:=_pos()
	if p.distance_to(prev)>.16:
		stuck=0.
		prev=p
	else:stuck+=dt
	if stuck>1.3:
		stop()
		return manual
	if not target.is_empty() and sites[target].has("node"):
		moving+=dt
		if moving>.4:
			moving=0.
			trail=nav.plan(p,sites[target].pos)
	while not trail.is_empty() and p.distance_to(trail[0])<.13:trail.remove_at(0)
	if target!="" and near(target,1.34):arrival=true
	if arrival or trail.is_empty():
		arrival=target!=""
		return Vector2.ZERO
	return (trail[0]-p).limit_length(dt*5.7)/maxf(.001,dt*5.7)
func usable(key:String)->bool:
	if not hostile():return true
	if key=="boss":return false
	if key=="relic" and not done("secret"):return false
	return not done(key)
func near(key:String,r:=2.18)->bool:
	return sites.has(key) and _pos().distance_to(sites[key].pos)<=r and clear_path(_pos(),sites[key].pos,.01)
func nearest()->String:
	var key:=""
	var best:=INF
	for k in sites:
		if not usable(k) or not near(k):continue
		var d:=_pos().distance_squared_to(sites[k].pos)
		if d<best:
			key=k
			best=d
	return key
func tap(pos:Vector2)->bool:
	if hostile() and danger():return false
	for k in sites:
		if not usable(k):continue
		var anchor:Vector3=g.floor_pos(sites[k].pos,1.)
		if g.camera.is_position_in_frustum(anchor) and g.camera.unproject_position(anchor).distance_to(pos)<53.:
			_approach(k)
			return true
	walk(g.ground(pos))
	return true
func tick(dt:float):
	var p:=_pos()
	if hostile():
		hollows.tick(dt,p)
		for i in data.traps.size():
			var key:="trap"+str(i)
			if done(key) or p.distance_squared_to(data.traps[i])>.72:continue
			_mark(key)
			hollows.disarm(i)
			if g.state=="dodge":g.note("Перекат через шипы")
			else:
				g.take_hit(12.+w.level(region)*.9,null,true)
				g.note("Шипы! Перекат защищает от ловушки")
				if g.hp<=0:return
	else:
		streets.tick(dt,p)
		for k in sites:
			if sites[k].has("node"):sites[k].pos=g.xz(sites[k].node.global_position)
	timer+=dt
	if timer>6.:g.save_game()
	if arrival:
		var action:=target
		stop()
		if near(action):use(action)
func use(key:String):
	if not near(key) or not usable(key) or g.page!="":return
	stop()
	if hostile() and danger():
		g.note("Рядом враги. Сначала закончи бой")
		return
	match key:
		"exit":_leave()
		"down":enter(region,"dungeon",level+1)
		"secret":
			_mark(key)
			nav.walls.erase(data.gate)
			nav.grids.clear()
			hollows.unlock()
			g.sound.play("rune")
			g.note("Решётка поднята  ·  Тайник открыт")
			g.emit_event("secret",region)
			g.save_game()
		"chest","chest2","relic":
			_mark(key)
			hollows.take(key)
			var loot:=[0,0,0,0,0,0]
			loot[5 if key=="relic" else w.resources(region)[level%3]]=2+level
			g.emit_event("chest",region,key)
			w.gain(55+level*15,14+level*3,loot)
			g.sound.play("loot")
			g.note("+%d серебра  ·  %s ×%d"%[14+level*3,("Эссенция" if key=="relic" else w.data.LABELS[w.resources(region)[level%3]]),2+level])
		"dungeon":enter(region,"dungeon")
		"stable":g.stable.open()
		"portal":_menu("portals")
		"saga":g.saga.open()
		_:
			if kind=="city" and key in ROOMS:
				enter(region,key)
				return
			var action:=key
			for npc in ["citizen","merchant","guard"]:
				if key.begins_with(npc):action=npc
			g.emit_event("talk",region,action)
			g.life.greeting=sites[key].get("say","")
			g.life.open(action,region)

func route(event:String,i:int,detail:String):
	if i<0 or i>=w.count():return
	if (hostile() and danger()) or (w.active and w.danger()):
		g.panel("")
		g.note("Заверши бой, чтобы отправиться в путь")
		return
	if event=="room" and detail in ROOMS:
		enter(i,"city")
		_approach(detail)
	elif event=="city":enter(i,"city")
	elif event=="dungeon":
		enter(i,"city")
		_approach("dungeon")
	else:
		_capture()
		saved=false
		w.last_hp=health
		w.last_mp=energy
		w.remaining=bottles
		w.enter(w.center(i)+w.START,true)
		var distance:=INF
		var point:Vector2=w.packs.lair(i)
		var key:=""
		if event=="gather":
			for it in w.nearby():
				if not it.has("slot") or w.region(it.pos)!=i:continue
				var d:float=w.pos().distance_squared_to(it.pos)
				if d<distance:
					distance=d
					key=it.key
					point=it.pos
			if key=="":
				g.note("Запасы истощены. Ищи материалы за стенами")
				return
		elif event=="kill":
			point=w.center(i)+w.center(i).direction_to(point)*26.
			g.note("Ищи противников за городской чертой")
		w.navigate(point)
		w.auto_interact=key

func _menu(view:String):
	stop()
	w.stop_walk()
	guide=view
	sheet=0
	g.panel("district")
func back():
	if guide=="restart":_menu("sites")
	else:g.panel("")

func command(cmd:String)->bool:
	if not g.has_save:return false
	if cmd=="continue" and saved and g.page=="title":
		enter(region,kind,level,"",true)
		return true
	if cmd=="world_open" and g.page=="title" or cmd in ["trail_begin","trail_town"]:saved=false
	if cmd=="title" and active:g.save_game()
	if cmd=="home" and active and g.page in ["dead","pause"]:saved=false
	if cmd=="retry" and active and g.page=="dead":
		enter(region,kind,level)
		return true
	if g.page=="":
		match cmd:
			"saga_open_hint":g.saga.open()
			"quarter":
				if g.in_city:enter(0,"city")
			"guide_open":_menu("sites" if active else "world")
			"order_open":g.life.open("log",area())
			"nearby":
				if active:use(nearest())
			_:
				if active and cmd.begins_with("walk:"):_approach(cmd.substr(5))
				else:return false
		return true
	if g.page!="district":return false
	match cmd:
		"guide_back":back()
		"guide_prev":sheet=maxi(0,sheet-1)
		"guide_next":sheet+=1
		"guide_replay":_menu("restart")
		"guide_reset":
			if guide=="restart" and hostile() and not danger():
				for key in marks.keys():
					if str(key).begins_with(str(region)+"/"):marks.erase(key)
				enter(region,"dungeon")
		"guide_world":
			saved=false
			_capture()
			w.last_hp=health
			w.last_mp=energy
			w.remaining=bottles
			w.enter(w.center(region)+w.START,true)
		"guide_saga":
			g.panel("")
			g.saga.open()
		"guide_log":g.life.open("log",area())
		"guide_stable":
			g.panel("")
			g.stable.open()
		"guide_gear":
			g.panel("")
			g.command("gear_open")
		"guide_gate","guide_cave":
			if not w.active:return true
			var i:=area()
			var city:=cmd=="guide_gate"
			g.panel("")
			w.navigate(w.center(i)+(DOOR if city else DEPTH))
			w.auto_interact=("door" if city else "depth")+str(i)
		_:
			if cmd.begins_with("guide_walk:"):
				g.panel("")
				_approach(cmd.substr(11).trim_suffix("@"))
			elif cmd.begins_with("portal:") and guide=="portals" and active and near("portal"):
				var dest:=cmd.substr(7).to_int()
				if dest!=region and w.visited(dest):enter(dest,"city",0,"portal")
			else:return false
	return true

func draw(h):display.draw(self,h)
func shortcuts(h):display.shortcuts(self,h)
func hud(h):display.hud(self,h)
