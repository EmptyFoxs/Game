extends RefCounted

const Vault=preload("res://delves/vaults.gd")
const Ranges=preload("res://wild/packs/ranges.gd")
const Plan=preload("res://delves/strata.gd")
const Bestiary=preload("res://wild/packs/bestiary.gd")
const ROOMS=["inn","market","forge","castle","temple","house","cellar"]
const DOOR=Vector2(8.6,0)
const DEPTH=Vector2(-8.6,0)
const Egress=preload("res://delves/egress34.gd")
var g
var w
var active:=false
var vault:=false
var saved:=false
var annex:=false
var chamber
var region:=0
var kind:="city"
var level:=0
var origin:="world"
var under_city:=true
var root:Node3D
var data:Dictionary={}
var sites:Dictionary={}
var bell=preload("res://belfry29/bell.gd").new()
var indoor_view=preload("res://journey/indoor_view.gd").new()
var nav=preload("res://journey/navigation.gd").new()
var display=preload("res://journey/guide.gd").new()
var streets
var hollows
var marks:Dictionary={}
var layouts:Dictionary={}
var last:=Vector2.ZERO
# The last outdoor doorstep is already stored in explore/at. A second
# anchor is needed only while inside one of the seven district buildings.
var doorstep:=Vector2.INF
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
var visitor:=""
var withdraw_to_title:=false
var _field_step:=Vector3i(-1,0,0)
var _field_point:=Vector2.INF
var _field_resource:=""
var _field_search:=Vector2.INF

func setup(game):
	g=game
	w=game.wild

func fresh():
	doorstep=Vector2.INF
	_field_step=Vector3i(-1,0,0)
	annex=false
	vault=false
	saved=false
	marks.clear()
	layouts.clear()
	region=0
	kind="city"
	level=0
	origin="world"
	under_city=true
	health=1.
	energy=1.
	bottles=3
	last=Vector2.ZERO
func next_layout()->int:return 1+int(layouts.get(region,0))%Plan.LAYOUTS
func next_rule()->int:return 1+(next_layout()-1)%3
func read_save(cfg):
	doorstep=Vector2.INF
	_field_step=Vector3i(-1,0,0)
	annex=false
	vault=false
	layouts.clear()
	var plans=cfg.get_value("district","layouts",{})
	if plans is Dictionary:
		for k in plans:
			if k is int and k>=0 and k<w.count() and plans[k] is int and plans[k]>0 and plans[k]<=Plan.LAYOUTS:
				layouts[k]=plans[k]
	if not cfg.has_section("district"):return
	region=clampi(cfg.get_value("district","region",0),0,w.count()-1)
	kind=cfg.get_value("district","kind","city")
	if kind not in ROOMS+["city","dungeon","estate","memory","belfry"]:kind="city"
	vault=kind=="dungeon" and cfg.get_value("district","vault",0)==1
	annex=kind=="dungeon" and cfg.get_value("district","annex",0)==1
	level=clampi(cfg.get_value("district","floor",0),0,g.folio.Book.WALKS.size()-1 if kind=="memory" else (7 if kind=="belfry" else 5))
	if kind=="belfry":region=9
	origin="town" if region==0 and cfg.get_value("district","origin","")=="town" else "world"
	under_city=cfg.get_value("district","urban",true)
	saved=cfg.get_value("district","active",false)
	last=cfg.get_value("district","at",Vector2.ZERO)
	if saved and kind in ROOMS:
		var x=cfg.get_value("district","door_x",INF)
		var z=cfg.get_value("district","door_z",INF)
		if (x is float or x is int) and (z is float or z is int) and absf(x)<20. and absf(z)<20.:
			doorstep=Vector2(x,z)
	health=clampf(cfg.get_value("district","hp",1.),0.,1.)
	energy=clampf(cfg.get_value("district","mana",1.),0.,1.)
	bottles=clampi(cfg.get_value("district","flasks",3),0,5)
	marks=cfg.get_value("district","marks",{})
	if saved and cfg.get_value("district","kind","")=="siege":
		# A suspended battle has no surviving troop nodes. Return safely
		# to the city, with the same cost as a retreat and no victory loot.
		g.politics.siege_result(region,false,level==1)
		level=0
		last=Vector2.ZERO
func _capture():
	health=g.hp/g.max_hp if g.hp>0 else 1.
	energy=g.mana/g.max_mana if g.hp>0 else 1.
	bottles=g.potions if g.hp>0 else 3+g.town.data.bag
func write(cfg):
	if active:
		last=_pos() if g.hp>0 else data.start
		_capture()
	var fields:={"active":saved,"kind":kind,"region":region,"floor":level,"origin":origin,"urban":under_city,"vault":int(vault),"annex":int(annex),
		"at":last,"hp":health,"mana":energy,"flasks":bottles,"marks":marks,"layouts":layouts.duplicate()}
	if saved and kind in ROOMS and doorstep.is_finite():
		fields.door_x=doorstep.x
		fields.door_z=doorstep.y
	for key in fields:cfg.set_value("district",key,fields[key])
	timer=0.
func unload():
	if not active:return
	if kind=="belfry":bell.leave(self)
	stop()
	active=false
	annex=false
	chamber=null
	vault=false
	g.residents.unload()
	g.castbook.clear()
	if g.siege.active:g.siege.unload()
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
func hostile()->bool:return active and (kind in ["dungeon","siege"] or (kind=="belfry" and level!=3))
func area()->int:return region if active else (w.region(w.pos()) if w.active else 0)
func _tag(key:String)->String:return ("b29/" if kind=="belfry" else "v" if vault else "")+"%d/%d/%s"%[region,level,key]
func done(key:String)->bool:return marks.has(_tag(key))
func _mark(key:String):marks[_tag(key)]=true
func valid(p:Vector2,r:float)->bool:return nav.valid(p,r)
func clear_path(a:Vector2,b:Vector2,r:float)->bool:return nav.clear(a,b,r)
func slide(p:Vector2,d:Vector2,r:float)->Vector2:
	if kind=="belfry" and level==3:return bell.river.slide(self,p,d,r)
	return nav.slide(p,d,r)
func towards(p:Vector2,to:Vector2,r:float)->Vector2:return nav.towards(p,to,r)

func vault_name(i:int)->String:return Vault.title(i)
func vault_done(i:int)->bool:return marks.has("v%d/0/relic"%i)
func enter_vault(i:int):
	if (hostile() and danger()) or (w.active and w.danger()):
		g.note("Сначала заверши бой")
		return
	enter(i,"dungeon",0,"",false,true)

# Each condition uses the existing, persistent kill and chest flags. No
# inventory key can disappear when saving, leaving, or changing floors.
func _seal()->String:
	match Vault.rule(region):
		Vault.KEY:
			if not done("chest"):return "Найди ключ в сундуке"
		Vault.PAIR:
			if not done("chest") or not done("chest2"):
				return "Собери две печати  ·  %d/2"%(int(done("chest"))+int(done("chest2")))
		Vault.DUEL:
			if not done("boss"):return "Победи хранителя ключа"
		Vault.RAID:
			var count:=0
			for j in data.enemies.size():
				if done("mob"+str(j)):count+=1
			if count<5:return "Одолей дозор  ·  %d/5"%count
		Vault.ORDER:
			if not done("chest"):return "Найди первую руну"
			if not done("chest2"):return "Найди вторую руну"
	return ""

func vault_goal()->String:
	if annex:return chamber.goal(self)
	if not vault:return ""
	if done("relic"):return "Реликвия у тебя  ·  К выходу"
	if not done("secret"):
		var hint:=_seal()
		if hint!="":return hint
		return "Подними решётку рычагом"
	if Vault.rule(region)==Vault.WARDEN and not done("boss"):return "Одолей стража реликвии"
	return "Забери реликвию  ·  "+Vault.BOOK[region][5]

func _locked(key:String)->bool:
	if not vault:return false
	if key=="secret":return _seal()!=""
	if key=="boss" and Vault.rule(region)==Vault.WARDEN:return not done("secret")
	if key=="chest2" and Vault.rule(region)==Vault.ORDER:return not done("chest")
	if key=="relic":return not done("secret") or (Vault.rule(region)==Vault.WARDEN and not done("boss"))
	return false

# A sealed prop must remain discoverable. Resolving the current objective
# never changes flags or issues loot. Only use() can do that on arrival.
func sealed(key:String)->bool:
	if not vault or not sites.has(key) or done(key):return false
	if key=="relic" and not done("secret"):return false
	return key in ["secret","chest2","relic"] and _locked(key)

func objective()->String:
	if not vault:return ""
	if done("relic"):return "exit"
	if done("secret"):return "boss" if _locked("relic") else "relic"
	if _seal()=="":return "secret"
	match Vault.rule(region):
		Vault.DUEL:return "boss"
		Vault.RAID:return "patrol"
		Vault.PAIR,Vault.ORDER:return "chest2" if done("chest") else "chest"
	return "chest"

func direction()->String:
	match objective():
		"chest","chest2":
			match Vault.rule(region):
				Vault.ORDER:return "Ко второй руне" if done("chest") else "К первой руне"
				Vault.PAIR:return "К солнечной печати" if done("chest") else "К лунной печати"
			return "К сундуку с ключом"
		"boss":return "К хранителю"
		"patrol":return "К дозору"
		"secret":return "К рычагу"
		"relic":return "К реликвии"
	return "К выходу"

func lead():
	if not active or (not vault and not annex) or g.page!="":return
	if danger():
		g.note("Сначала закончи бой")
		return
	if annex:
		chamber.lead(self)
		return
	var next:=objective()
	if next=="patrol":
		var closest:=INF
		var goal:=Vector2.ZERO
		for f in g.foes:
			if f.dead or f.kind=="boss":continue
			var pos:Vector2=g.xz(f.node.position)
			var d:=pos.distance_squared_to(_pos())
			if d<closest:
				closest=d
				goal=pos
		if closest<INF:walk(goal)
		return
	_approach(next)

func enter(i:int,place:String,floor_id:=0,at:="",resume:=false,expedition:=false,detour:=false):
	if i<0 or i>=w.count() or place not in ROOMS+["city","dungeon","siege","estate","memory","belfry"]:return
	if place=="belfry" and (i!=9 or floor_id<0 or floor_id>7):return
	if place=="estate" and g.domain.home!=i:place="city"
	var return_point:=Vector2.INF
	if not resume:
		if place=="city" and active and i==region and kind in ROOMS and at==kind:
			return_point=doorstep
		doorstep=Vector2.INF
		if place in ROOMS and active and i==region and kind=="city" and near(place):
			doorstep=_pos()
		if place=="city" and w.active and w.focus=="door"+str(i) and w.pos().distance_to(w.center(i)+DOOR)<w.DIST:
			w.loc=w.pos()
		if not active or i!=region:origin="town" if g.in_city and i==0 else "world"
		if place=="dungeon" and not hostile():
			under_city=active and kind=="city"
			if w.active:Egress.remember(self,i,expedition)
		_capture()
	g.spawn_stage(0,false,false,true)
	active=true
	saved=true
	region=i
	kind=place
	vault=place=="dungeon" and expedition
	annex=place=="dungeon" and detour
	level=0
	w.saved=false
	w.known[i]=true
	w.marker=i
	g.town.last_home=false
	g.trail.resume_trail=false
	root=Node3D.new()
	root.name="District"
	g.add_child(root)
	if place=="belfry":
		level=floor_id
		data=bell.halls.build(root,w,level,marks)
	elif place=="memory":
		level=clampi(floor_id,0,g.folio.Book.WALKS.size()-1)
		streets=load("res://districts/itinerary.gd").new()
		data=streets.build_memory(root,level)
	elif place=="siege":
		level=int(floor_id==1)
		data=g.siege.build(root,i,level==1)
	elif place=="estate":
		streets=preload("res://domain/court.gd").new()
		data=streets.build(root,g.domain)
	elif place=="dungeon":
		hollows=load("res://delves/hollows.gd").new()
		level=0 if vault else clampi(floor_id,0,hollows.floors(i)-1)
		chamber=preload("res://delves/chamber.gd").new()
		data=hollows.build(root,i,level,Vault.ID if vault else layouts.get(i,0),annex)
		# A quest can lead back to a previously cleared chamber.
		for k in ["chest","secret","boss"]:
			if k=="boss" and g.saga.witness.Leash.live(g.saga) and not g.saga.main_count and not vault and not annex and at!="draft" and i==10 and level==2:marks.erase(_tag(k))
			if k=="secret" and g.saga.current() in [157,159,162,167,169,172,173,187,189,194,198,206,215,216,222,227,229,233,239,243,248,249,250,253,259,264,266]:continue
			if k=="chest" and g.saga.current() in [148,156,161,167,172,173,175,180,184,187,201,206,208,214,219,224,228,230,237,240,246,252,255,267]:continue
			if k in ["chest","secret"] and g.saga.fittings.enabled(g.saga):continue
			if k=="boss" and g.saga.current() in [199,231,243]:continue
			if k=="boss" and g.saga.witness.Bear129.live(g.saga) and g.saga.witness.progress.has(g.saga.witness.Bear129.LOG):continue
			if k=="boss" and g.saga.witness.Ring118.live(g.saga) and g.saga.witness.progress.has(g.saga.witness.Ring118.RECORD):continue
			if k=="boss" and g.saga.current()==78 and g.saga.witness.progress.has(g.saga.witness.Clutch78.KEY):continue
			if k=="boss" and g.saga.current() in [25,43] and g.saga.field.step>0:continue
			if k=="secret" and g.saga.current() in [14,33,55,61] and g.saga.field.playing(g.saga):continue
			if k=="chest" and g.saga.current() in [18,36] and g.saga.field.step>0:continue
			if k=="chest" and g.saga.current()==12 and g.saga.field.playing(g.saga) and g.saga.field.taali.string_taken:continue
			if not vault and not annex and at!="draft" and g.saga.targets(k,i) and (level==0 or k=="boss"):marks.erase(_tag(k))
	else:
		streets=load("res://districts/streets.gd").new()
		if i>=21 and i<=26 and place in ["city","inn"]:streets.harbour(w.tales.voyage)
		data=streets.city(root,i) if place=="city" else streets.interior(root,i,place)
		if i==0 and place=="city":g.wheel34.city(g,streets)
		if i==0 and place=="market":g.wheel34.order.place(self)
		streets.present(g.politics.presentation(i))
		if place=="house":g.life.decorate()
	nav.setup(data)
	for site in data.sites:sites[site.key]=site
	if i==1 and place=="castle":g.saga.field.watch.install(self)
	if i==4 and place=="forge":g.saga.field.clasp.install(self)
	if i==1 and place in ["dungeon","temple","house"]:g.saga.field.cup.install(self)
	if i==4 and place in ["inn","dungeon"]:g.saga.field.roar.install(self)
	if place=="house" and i==0:g.saga.token.install(self)
	if i==0 and place in ROOMS:g.saga.field.lait.install(self)
	if i==0 and place in ["market","house","cellar"]:g.saga.field.gunar.install(self)
	if i==0 and place in ["inn","house"]:g.saga.field.chair.install(self)
	if i in [0,4] and place in ["forge","house","dungeon"]:g.saga.field.grym.install(self)
	if place in ["inn","castle"]:_house_sites()
	if place=="city":
		if i==35:g.saga.plaza.Formation81.install(self)
		_visitor()
		g.residents.populate(self)
		g.saga.plaza.decorate(self)
	if place=="dungeon" and not annex:
		if done("secret"):hollows.unlock()
		else:nav.walls.append(data.gate)
		for key in ["chest","chest2","relic"]:
			if done(key):hollows.take(key)
		for n in data.traps.size():
			if done("trap"+str(n)):hollows.disarm(n)
		for n in data.enemies.size():
			var roles:PackedStringArray=Bestiary.DENS[i][5+(level+n+data.layout)%3].split(" ")
			_enemy("mob"+str(n),data.enemies[n],Ranges.dungeon(i,level,n,roles[(n+data.layout)%roles.size()],data.layout))
		if sites.has("boss"):_enemy("boss",sites.boss.pos,"warden")
	if place=="dungeon":
		chamber.place(self)
		if i==1:g.saga.field.ruata.install(self)
		if i==6:g.saga.field.claw.install(self)
	g.saga.witness.install(self)
	g.saga.witness.Clutch78.install(self)
	g.saga.witness.Ring118.install(self)
	g.saga.witness.Bear129.install(self)
	g.saga.witness.Glass119.install(self)
	g.saga.witness.Echo130.install(self)
	g.saga.witness.Jade.install(self)
	g.saga.witness.Reserve.install(self)
	g.saga.witness.Order133.decorate(self)
	if i==7 and place=="castle":g.siege.Gate69.castle(self)
	if i==0:g.saga.field.older.install(self)
	if i==0 and place in ["dungeon","temple"]:g.saga.field.lilim.install(self)
	if i==18 and place in ["city","temple"]:g.saga.field.makaria.install(self)
	if i==17 and place=="city":g.saga.field.lena.install(self)
	if i==15 and place=="dungeon":g.saga.field.loom.install(self)
	if i==19 and place=="dungeon":g.saga.field.heart.install(self)
	if i==15 and place in ["house","dungeon"]:g.saga.field.needle.install(self)
	if i==16 and place=="city":g.saga.field.blade.install(self)
	if i==29 and place in ["city","house","market"]:g.saga.field.sap.install(self)
	if i==19 and place=="city":g.saga.field.wing.install(self)
	if i==17 and place=="castle":g.saga.field.doc.install(self)
	if i==15 and place=="temple":g.saga.field.silk.install(self)
	if i==0 and place=="dungeon":g.saga.field.satchel.install(self)
	if i==29 and place=="city":g.saga.field.agate.install(self)
	if i==18 and place=="city":g.saga.field.lun.install(self)
	if i==27:g.saga.field.promise47.install(self)
	if i==31:g.saga.field.ribbon.install(self)
	if i==6 and place=="city" and sites.has("landmark") and g.saga.field.choice.has(41):
		sites.landmark.title=g.saga.field.result(41)[0]
	if i==28:
		g.saga.field.cats.install(self)
		g.saga.field.wardrobe.install(self)
		g.saga.field.dome.install(self)
		g.saga.field.drop.install(self)
	g.saga.fittings.install(self)
	g.saga.witness.Lock148.install(self)
	g.saga.witness.Pillar.install(self)
	g.saga.witness.Chrono.install(self)
	g.saga.witness.Flash.install(self)
	g.saga.witness.Relief.install(self)
	g.saga.witness.Copper.install(self)
	g.saga.witness.Ring.install(self)
	if place in ROOMS or place in ["dungeon","belfry"]:
		indoor_view.prepare(root,Vector2.ZERO if place in ["dungeon","belfry"] else sites[place].pos)
	var p:Vector2=data.start
	if resume and last.is_finite() and valid(last,.345):p=last
	elif sites.has(at):
		# Old profiles have no doorstep. Also fall back if a change to
		# the district has obstructed the saved side of the frontage.
		if return_point.is_finite() and valid(return_point,.345) and return_point.distance_to(sites[at].pos)<=2.18 and clear_path(return_point,sites[at].pos,.01):
			p=return_point
		elif valid(sites[at].pos,.345):p=sites[at].pos
	g.hero.position=g.floor_pos(p)
	g.saga.witness.Lower.install(self)
	g.saga.witness.Sediment.install(self)
	g.saga.fittings.Winch.install(self)
	g.saga.witness.Cradle160.install(self)
	g.saga.witness.Smith.install(self)
	g.saga.witness.Trade.install(self)
	g.saga.witness.Sluice.install(self)
	g.saga.witness.Cloak172.install(self)
	g.saga.witness.Rescue173.install(self)
	g.saga.witness.Star174.install(self)
	g.saga.witness.Crew175.install(self)
	if region in [0,8,12,16,18,19,34]:
		for job in g.saga.witness.EIGHT_JOBS:job.install(self)
	if region==30:
		for job in g.saga.witness.CITADEL_JOBS:job.install(self)
	if region==7:
		for job in g.saga.witness.FRONTIER_JOBS:job.install(self)
	if region==17:
		for job in g.saga.witness.VALLEY_JOBS:job.install(self)
	if region==35:
		for job in g.saga.witness.STATUE_JOBS:job.install(self)
	if region==25:
		for job in g.saga.witness.FROST_JOBS:job.install(self)
	if region==31:
		for job in g.saga.witness.SOUTH_JOBS:job.install(self)
	g.saga.witness.Frame180.install(self)
	g.saga.witness.Pledge180.install(self)
	g.saga.witness.Durin181.install(self)
	g.saga.witness.Debt182.install(self)
	g.saga.witness.Nata177.install(self)
	g.saga.witness.Ray178.install(self)
	g.saga.witness.Call179.install(self)
	g.saga.witness.Strand170.install(self)
	g.saga.witness.Dispatch171.install(self)
	g.saga.witness.Kitchen168.install(self)
	g.saga.witness.Bell169.install(self)
	g.saga.witness.Shoring167.install(self)
	g.saga.witness.Ward164.install(self)
	g.saga.witness.Hearth165.install(self)
	g.saga.witness.Choir166.install(self)
	g.saga.witness.Leash.install(self)
	g.saga.witness.Glass163.install(self)
	if i==10 and place=="city":g.saga.twin.reset_stride(self)
	# The investigation precedes the pin. Reserve its anchors first on reload.
	g.saga.witness.Acid.install(self)
	g.saga.witness.Pin.install(self)
	g.saga.witness.Manifest.install(self)
	g.saga.witness.Scent.install(self)
	g.saga.witness.Paw.install(self)
	g.camera_target=g.hero.position
	g.hp=maxf(1.,roundf(g.max_hp*health))
	g.mana=g.max_mana*energy
	g.potions=bottles
	g.grace=1.5
	if place=="belfry":bell.arrive(self)
	g.panel("")
	g.update_camera(1.)
	if place=="siege":g.siege.start()
	elif place=="belfry":bell.tick(self,0.)
	elif place=="dungeon":hollows.tick(0.,p)
	else:streets.tick(0.,p)
	if not resume and place!="siege":
		g.note(data.title,2.4)
		if place=="belfry" or annex or at=="draft":pass
		elif hostile():g.emit_event("dungeon",i,str(level))
		elif place=="city":g.emit_event("city",i)
		elif place in ["estate","memory"]:g.note(data.title)
		else:
			g.emit_event("room",i,place)
			g.emit_event("interior",i,place)
	g.save_game()
	if OS.has_feature("web"):print("DEV34_DISTRICT ",region," ",kind," ",resume)

func _visitor():
	var names:Array=[]
	for chapter in g.saga.BOOK.CHAPTERS:
		if chapter[3][1]==region and chapter[3][0]=="meet" and chapter[1] not in names:names.append(chapter[1])
	visitor=names[g.saga.answers.size()%names.size()] if not names.is_empty() else ""
	if g.saga.targets("meet",region) or g.saga.targets("siege",region):visitor=g.saga.speaker()
	if region==1 and g.saga.field.cup.expects_scout(g.saga):visitor="Клоп"
	if region==0 and g.saga.field.older.expects(g.saga):visitor="Эрик"
	# Alyonka already stands beside the listening tube, including on return.
	if region==34 and visitor=="Авось" and ((g.saga.current()==224 and g.saga.active) or g.saga.witness.history.has(896)):
		visitor=""
	if region==12 and visitor=="Лаит" and ((g.saga.current()==228 and g.saga.tracing) or g.saga.witness.history.has(913)):visitor=""
	if region==34 and visitor=="Жан" and ((g.saga.current()==221 and g.saga.active) or g.saga.witness.history.has(884)):
		visitor=""
	if region==34 and visitor=="Сиреневый" and not g.saga.witness.Door222.on_duty(g.saga) and ((g.saga.current()==222 and g.saga.tracing) or g.saga.witness.history.has(889)):
		visitor=""
	if region==8 and visitor=="Авось" and ((g.saga.current()==217 and g.saga.active) or g.saga.witness.history.has(868)):
		visitor=""
	if region==16 and visitor=="Алёнка" and ((g.saga.current()==214 and g.saga.active) or g.saga.witness.history.has(857)):
		visitor=""
	if visitor.is_empty():return
	var dana:Vector2=g.saga.witness.Dana82.visit(self) if region==35 else Vector2.INF
	if dana.is_finite():
		_set_visitor(dana)
		return
	# Keep the approach clear even in quarters with different street layouts.
	for radius in [3.,4.6,2.,6.,7.5]:
		for j in 16:
			var spot:Vector2=data.start+Vector2.RIGHT.rotated(-PI*.25+j*TAU/16.)*radius
			if not valid(spot,.55) or not clear_path(data.start,spot,.38):continue
			var occupied:=false
			for key in sites:
				if sites[key].pos.distance_squared_to(spot)<3.24:occupied=true
			if occupied:continue
			_set_visitor(spot)
			return

func _set_visitor(at:Vector2):
	var node:Node3D=g.castbook.spawn(root,visitor,at)
	sites["companion"]={"key":"companion","title":visitor,"pos":at,"node":node}

# A new chapter can begin while the player is still on the same square.
# Replace only the visitor, preserving local positions, inhabitants and HP.
func refresh_speaker():
	if not active or kind!="city":return
	var scout:bool=region==1 and g.saga.field.cup.expects_scout(g.saga)
	if not scout and not (region==0 and g.saga.field.older.expects(g.saga)) and not (g.saga.targets("meet",region) or g.saga.targets("siege",region)):return
	var expected:String="Клоп" if scout else g.saga.speaker()
	if region==34 and expected=="Авось" and sites.has(g.saga.witness.Deal224.SITES[0]):return
	if region==12 and expected=="Лаит" and sites.has(g.saga.witness.Tribute228.SITES[3]):return
	if region==34 and expected=="Жан" and sites.has(g.saga.witness.Jean221.SITES[0]):return
	if region==34 and expected=="Сиреневый" and not g.saga.witness.Door222.on_duty(g.saga) and sites.has(g.saga.witness.Door222.SITES[3]):return
	if region==8 and expected=="Авось" and sites.has(g.saga.witness.Luck217.SITES[0]):return
	if region==16 and expected=="Алёнка" and sites.has(g.saga.witness.Vessel214.SITES[3]):return
	if not sites.has("companion"):
		_visitor()
		return
	var post:Dictionary=sites.companion
	var dana:Vector2=g.saga.witness.Dana82.visit(self) if region==35 else Vector2.INF
	if visitor==expected and (not dana.is_finite() or dana.is_equal_approx(post.pos)):return
	post.node.hide()
	post.node.queue_free()
	visitor=expected
	post.title=visitor
	if dana.is_finite():post.pos=dana
	post.node=g.castbook.spawn(root,visitor,post.pos)

func siege_briefing()->bool:
	if g.saga.current()==254 and g.saga.witness.Wall254.stage(g.saga)>0:return false
	if g.saga.current()==238 and g.saga.witness.Evac238.stage(g.saga)>0:return false
	if g.saga.current()==204 and g.saga.witness.Pier204.stage(g.saga)>0:return false
	if g.saga.current()==189 and g.saga.witness.Chain189.stage(g.saga)>0:return false
	return active and kind=="city" and guide=="companion" and near("companion") and g.saga.targets("siege",region) and visitor==g.saga.speaker() and not g.saga.field.watch.captured and not g.saga.field.drop.captured and not g.saga.field.wing.blocked(g.saga)

func _leave():
	if kind=="belfry":return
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
		var destination:Vector2=Egress.return_to(self) if hostile() else w.center(region)+DOOR*.85
		if kind=="city" and w.loc.is_finite() and w.loc.distance_to(w.center(region)+DOOR)<w.DIST and w.data.land(w.loc):
			destination=w.loc
		w.enter(destination,true)
func _enemy(key:String,p:Vector2,role:String):
	if done(key):return
	var boss:=key=="boss"
	var type:="boss" if boss else ("archer" if role in ["shaman","archer"] else "knight")
	var f:Dictionary=g.spawn_enemy(type,p.x,p.y)
	f.local_key=key
	f.role=role
	f.level=mini(100,w.level(region)+level+int(boss))
	for event in ["secret","chest","boss"]:
		if g.saga.targets(event,region):
			f.level=g.town.Growth.scene_level(f.level,g.town.level(),g.saga.current(),boss)
	if region==15 and not vault and not annex and level==0 and g.saga.current()==61 and g.saga.oath and g.saga.field.playing(g.saga):
		f.level=g.town.Growth.scene_level(f.level,g.town.level(),61,boss)
	if region==6 and not vault and not annex and g.saga.current()==42 and g.saga.field.playing(g.saga):
		f.level=g.town.Growth.scene_level(f.level,g.town.level(),42,boss)
	f.veteran=data.mode==1 and key=="mob0"
	Bestiary.outfit(g,w.packs.art,f,role,region,w.biome(region),f.veteran,false)
	f.active=false
	f.cool=1.1
	if boss:f.title=sites.boss.title if vault else "Хранитель · "+hollows.name_of(region)
func engage(f:Dictionary,dt:float)->bool:
	if g.siege.active:return g.siege.engage(f,dt)
	if f.dead:return true
	var p:Vector2=g.xz(f.node.position)
	var dist:=p.distance_squared_to(_pos())
	if not f.active and dist<49. and clear_path(p,_pos(),.05) and g.watch.sees(f,dt):f.active=true
	if not f.active:
		f.node.pose(dt,"idle",0.)
		return false
	if kind=="dungeon" and chamber.reprise and chamber.reprise.answer(self,f,dt):return false
	if f.kind=="boss":
		if f.hp<=f.maximum*.5:f.angry=true
		if not f.angry:g.boss_enraged=false
		if kind=="dungeon":
			if region==6 and g.saga.current()==43:g.saga.field.claw.engage(self,f)
			hollows.guardian.engage(self,f,dt)
	return true
func danger()->bool:
	for f in g.foes:
		if not f.active or f.dead:continue
		var pos:Vector2=g.xz(f.node.position)
		if _pos().distance_squared_to(pos)>=100.:continue
		# An alerted guard behind a grille cannot reach or shoot the hero.
		if kind not in ["dungeon","belfry"] or clear_path(_pos(),pos,.05):return true
	return false
func kill(f:Dictionary):
	if kind=="belfry":
		bell.kill(self,f)
		return
	if g.siege.active:
		g.siege.kill(f)
		return
	if done(f.local_key):return
	_mark(f.local_key)
	var boss:bool=f.local_key=="boss"
	var loot:=[0,0,0,0,0,0]
	loot[Bestiary.DROPS[f.role]]=3 if boss else 1
	var xp:int=g.town.Growth.dungeon_reward(f.level,boss)
	if f.get("veteran",false):
		loot[4]+=2
		xp+=24
	xp=g.town.Growth.adjusted(xp,g.town.level(),f.level)
	g.emit_event("kill",region,f.role)
	if boss:
		g.emit_event("boss",region,"dungeon")
		g.saga.witness.Clutch78.install(self)
		g.saga.witness.Ring118.install(self)
		g.saga.witness.Bear129.install(self)
		if region==12:g.saga.witness.Rat231.install(self)
		if region==34:g.saga.witness.Shad243.install(self)
	w.gain(xp,50+g.town.Growth.tier(f.level) if boss else 4,loot)
	g.note(("Страж побеждён" if boss else f.title)+"  ·  +%d опыта"%xp+("  ·  Кристалл +2" if f.get("veteran",false) else ""))
func stop():
	if chamber and chamber.snares:chamber.snares.guiding=false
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
	if kind=="belfry":
		if near(key,1.34):use(key)
		else:walk(sites[key].pos,key)
		return
	if sealed(key):
		g.note("Заперто  ·  "+vault_goal(),3.)
		lead()
		return
	if _locked(key):
		g.note(vault_goal())
		return
	if key=="relic" and not done("secret"):
		g.note("Сначала найди рычаг")
		return
	if kind=="dungeon" and (key.begins_with("lilim34_") or key.begins_with("drop34_") or key.begins_with("loom59_") or key.begins_with("satchel63_") or key.begins_with("heart55_") or key.begins_with("needle61_") or key.begins_with("claw34_")) and near(key):
		use(key)
		return
	if kind=="dungeon" and key in ["chest","chest2","secret","relic","roar34_echo","cup34_cell","cup34_hook","ruata34_bottom","ruata34_door"] and near(key):
		use(key)
		return
	if annex or (kind=="dungeon" and (key=="draft" or key.begins_with("r34_"))):
		if not usable(key):return
		if near(key,2.18 if key in ["draft","r34_pin"] else 1.34):
			use(key)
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
	# Stop within the porter's reach. At the usual range the orchard
	# fence is closer when approaching straight from the brake.
	var reach:=.85 if target=="cradle160_porter" else 1.34
	if target!="" and near(target,reach):arrival=true
	if arrival or trail.is_empty():
		arrival=target!=""
		return Vector2.ZERO
	return (trail[0]-p).limit_length(dt*5.7)/maxf(.001,dt*5.7)
func usable(key:String)->bool:
	if kind=="belfry":return sites.has(key)
	if g.siege.active:return g.siege.usable(key)
	if not hostile():return true
	if kind=="dungeon" and key.begins_with("r34_"):return chamber.reprise!=null and chamber.reprise.open_site(self,key)
	if annex or key=="draft":return chamber.open_site(self,key)
	if key=="boss" or _locked(key):return false
	if key=="relic" and not done("secret"):return false
	return not done(key)
func near(key:String,r:=2.18)->bool:
	if annex and key.begins_with("gem"):r=minf(r,1.48)
	return sites.has(key) and _pos().distance_to(sites[key].pos)<=r and clear_path(_pos(),sites[key].pos,.01)
func nearest()->String:
	# A steward stands between the two guards. Give the one who saw
	# the banner the action button only while carrying the unsigned seal.
	if region==15 and kind=="castle" and g.saga.current()==97:
		var walls=g.saga.witness.Walls97
		if walls.live(g.saga) and walls.warrant(g.saga)==walls.SEAL:
			var guard:String=walls.SITES[2+walls.plate_side(g.saga)]
			if near(guard) and usable(guard):return guard
	# Do not let a passing pedestrian take over the action button while
	# the player is standing at an instrument. Direct taps remain free.
	if region in [0,7,8,12,16,17,18,19,22,25,30,31,34,35]:
		var jobs:Array=g.saga.witness.EIGHT_JOBS if region in [0,8,12,16,18,19,34] else g.saga.witness.CITADEL_JOBS if region==30 else g.saga.witness.FRONTIER_JOBS if region==7 else g.saga.witness.VALLEY_JOBS if region==17 else g.saga.witness.STATUE_JOBS if region==35 else g.saga.witness.FROST_JOBS if region==25 else g.saga.witness.SOUTH_JOBS if region==31 else [g.saga.witness.Frame180,g.saga.witness.Durin181,g.saga.witness.Debt182]
		for job in jobs:
			if not job.live(g.saga):continue
			var station:=""
			var limit:=1.34*1.34
			for k in job.SITES:
				if not near(k,1.34) or not usable(k):continue
				var distance:=_pos().distance_squared_to(sites[k].pos)
				if distance<limit:
					station=k
					limit=distance
			if station!="":return station
	if region==21 and kind=="city" and g.saga.witness.Call179.live(g.saga):
		for station in g.saga.witness.Call179.SITES:
			if near(station,1.34):return station
	if region==16 and kind=="city" and g.saga.witness.Choir166.live(g.saga):
		for instrument in g.saga.witness.Choir166.SITES:
			if near(instrument,1.34):return instrument
	var key:=""
	var best:=INF
	for k in sites:
		if not (usable(k) or sealed(k)) or not near(k):continue
		var d:=_pos().distance_squared_to(sites[k].pos)
		if d<best:
			key=k
			best=d
	return key
# Aim at the mesh itself. At close zoom the old one-metre anchor could sit
# above the entire hatch. When two hit areas overlap, prefer the nearer one.
const PROP_HEIGHT={"draft":.11,"chest":.52,"chest2":.52,"lock":.52,"heart":1.44,
	"gem0":1.59,"gem1":1.59,"gem2":1.59,"relic":1.58}
func tap(pos:Vector2)->bool:
	if hostile() and danger():return false
	var best:=53.*53.
	var key:=""
	for k in sites:
		if not (usable(k) or sealed(k)):continue
		# A visible innkeeper stands behind the bar; the approach
		# point remains on the player's side. Keep both tap targets.
		if sites[k].has("subject34"):
			var subject:Node3D=sites[k].subject34
			if is_instance_valid(subject) and subject.is_visible_in_tree():
				var aim:=subject.global_position+Vector3.UP*float(sites[k].aim34)
				if g.camera.is_position_in_frustum(aim):
					var delta:float=g.camera.unproject_position(aim).distance_squared_to(pos)
					if delta<best:
						best=delta
						key=k
		var height:float=PROP_HEIGHT.get(k,1.) if kind=="dungeon" else 1.
		var anchor:Vector3=g.floor_pos(sites[k].pos,height)
		if not g.camera.is_position_in_frustum(anchor):continue
		var dist:float=g.camera.unproject_position(anchor).distance_squared_to(pos)
		if dist<best:
			best=dist
			key=k
	if key!="":_approach(key)
	elif kind=="dungeon" and chamber.snares and chamber.snares.tap(self,pos):return true
	else:walk(g.ground(pos))
	return true
func tick(dt:float):
	if active and region==7 and kind in ["city","castle"]:g.saga.witness.Dispatch171.tick(self,dt)
	if active and region==35:
		if kind in ["city","dungeon"]:g.saga.witness.Chain189.tick(self,dt)
		if kind=="city":g.saga.witness.Ribbon190.tick(self,dt)
		if kind in ["city","house","market"]:g.saga.witness.Vow245.tick_local(self,dt)
		if kind=="city":g.saga.witness.Debt244.tick_local(self,dt)
		if kind in ["forge","dungeon"]:g.saga.witness.Ruby246.tick_local(self,dt)
		if kind in ["inn","castle"]:g.saga.witness.Vow246.tick_local(self,dt)
		if kind in ["city","market","forge"]:g.saga.witness.Gear247.tick_local(self,dt)
		if kind in ["city","dungeon"]:
			g.saga.witness.Hunters248.tick_local(self,dt)
			g.saga.witness.Fairy249.tick_local(self,dt)
		if kind in ["temple","dungeon"]:g.saga.witness.Bloom250.tick_local(self,dt)
		if kind in ["city","inn"]:g.saga.witness.Letter245.tick_local(self,dt)
		if kind in ["inn","house"]:g.saga.witness.Wagon191.tick(self,dt)
		if kind in ["city","temple"]:g.saga.witness.Lait193.tick(self,dt)
	if active and region==30 and kind=="dungeon":g.saga.witness.Soul206.tick(self,dt)
	if active and region==7 and kind in ["temple","dungeon"]:g.saga.witness.Spirit205.tick(self,dt)
	if active and region==10 and kind=="city" and g.saga.current()==86:g.saga.plaza.Clay86.tick_local(self,dt)
	if active and region==18 and kind=="temple" and g.saga.current()==91:g.saga.witness.Mould91.tick(self)
	if active and region==17 and kind=="city" and g.saga.current()==98:g.saga.witness.Courier98.tick(self,dt)
	if active and region==15 and kind=="castle" and g.saga.current()==97:g.saga.witness.Walls97.tick(self,dt)
	if active and region==7 and kind=="city":g.saga.witness.Pier204.tick_local(self,dt)
	if active and region in [0,8,12,16,18,19,34]:
		for job in g.saga.witness.EIGHT_JOBS:
			if job.REGION==region:job.tick_local(self,dt)
	if active and region==30 and kind in ["dungeon","city"]:g.saga.witness.Thread209.tick_local(self,dt)
	if active and region==30 and kind=="city":g.saga.witness.Seraph207.tick_local(self,dt)
	if active and region==30 and kind=="castle":g.saga.witness.Ember208.tick_local(self,dt)
	if active and region==7 and kind=="city":g.saga.witness.Oath204.tick(self,dt)
	if active and region==7:g.saga.witness.Murash202.tick(self,dt)
	if active and region==7 and kind=="city":g.saga.witness.Tail203.tick_local(self,dt)
	if active and region==7 and kind=="dungeon":g.saga.witness.Wing201.tick_local(self,dt)
	if active and region==17:
		if kind in ["city","dungeon"]:g.saga.witness.Pass199.tick(self,dt)
		if kind in ["city","house"]:g.saga.witness.Gate200.tick(self,dt)
	if active and region==25:
		if kind=="dungeon":
			g.saga.witness.Hound187.tick(self,dt)
			g.saga.witness.Crystal194.tick(self,dt)
		if kind in ["city","forge"]:g.saga.witness.Raft195.tick(self,dt)
		if kind in ["city","house"]:g.saga.witness.Voice196.tick(self,dt)
		if kind in ["city","market"]:g.saga.witness.Family197.tick(self,dt)
		if kind in ["city","dungeon"]:g.saga.witness.Order198.tick(self,dt)
		if kind=="city":g.saga.witness.Promise194.tick(self,dt)
		if kind=="city":g.saga.witness.Unicorn188.tick(self,dt)
	if active and region==31:
		if kind in ["city","castle"]:g.saga.witness.Cart183.tick(self,dt)
		if kind in ["dungeon","inn"]:g.saga.witness.Pass184.tick(self,dt)
		if kind in ["cellar","city"]:g.saga.witness.Refuge185.tick(self,dt)
	if active and region==22:
		if kind in ["forge","dungeon"]:g.saga.witness.Frame180.tick(self,dt)
		if kind=="city":g.saga.witness.Durin181.tick(self,dt)
		if kind=="market":g.saga.witness.Debt182.tick(self,dt)
	if active and region==21:
		if kind in ["inn","cellar"]:g.saga.witness.Nata177.tick(self,dt)
		if kind=="city":g.saga.witness.Call179.tick(self,dt)
		if kind=="city":g.saga.witness.Star174.tick(self,dt)
		if kind in ["city","dungeon"]:g.saga.witness.Crew175.tick(self,dt)
		if kind in ["dungeon","forge"]:g.saga.witness.Cloak172.tick(self,dt)
		if kind=="dungeon":g.saga.witness.Rescue173.tick(self,dt)
	if active and region==7 and kind=="dungeon" and sites.has("bell169_cast"):g.saga.witness.Bell169.tick(self,dt)
	if active and region==16 and (sites.has("kitchen168_plate") or sites.has("kitchen168_kettle")):g.saga.witness.Kitchen168.tick(self,dt)
	if active and region==16:
		if kind=="temple" and sites.has("hearth165_spindle"):g.saga.witness.Hearth165.tick(self)
		if kind=="city":g.saga.witness.Choir166.tick(self,dt)
	if active and kind=="dungeon" and region==10 and sites.has("pin161_dais"):g.saga.witness.Pin.tick(self)
	if active and kind=="city" and region==10:g.saga.twin.tick(self)
	if active and kind=="city" and region==32:g.saga.witness.Cradle160.tick(self)
	if active and kind=="market" and region==3:g.saga.witness.Trade.tick(self,dt)
	if active and kind=="dungeon" and region==3:g.saga.witness.Manifest.tick(self,dt)
	var p:=_pos()
	if g.siege.active:
		g.siege.tick(dt)
		if g.resolving:return
	elif kind=="belfry":bell.tick(self,dt)
	elif kind=="dungeon":
		hollows.tick(dt,p)
		if region==2 and sites.has("scent153_briar"):g.saga.witness.Scent.follow(self,dt)
		if region==2 and sites.has("lower152_watch"):g.saga.witness.Lower.follow(self,dt)
		if region==0 and g.saga.current()==63 and root.has_node("Satchel63_load"):g.saga.field.satchel.carry(self,p)
		if sites.has("shad243_rim") or sites.has("grym34_master") or root.has_node("Satchel63_cast") or root.has_node("Needle61_cast") or sites.has("cup34_cell") or root.has_node("Lilim34_actor") or root.has_node("Claw34_cast"):g.castbook.tick(dt,p)
		chamber.tick(self,dt,p)
		for i in data.traps.size():
			var key:="trap"+str(i)
			if done(key) or p.distance_squared_to(data.traps[i])>.72:continue
			_mark(key)
			hollows.disarm(i)
			if chamber.snares:chamber.snares.retired(self,i)
			if g.state=="dodge":g.note("Перекат через ловушку")
			else:
				# Traps still hurt, but an environmental hit need not discard
				# the selected destination. Never resume through a fight or death.
				var pending:=target
				var onward:=trail[-1] if not trail.is_empty() else Vector2.INF
				g.take_hit(12.+(1.+g.town.Growth.rank(mini(w.level(region),g.town.level()+5)))*.9,null,true)
				if g.hp<=0:return
				if onward.is_finite() and trail.is_empty() and not danger():
					walk(onward,pending)
				g.note("Ловушка! Перекат защитит от удара")
	else:
		streets.tick(dt,p)
		if region==18 and kind=="city" and g.saga.current()==49:g.saga.field.makaria.tick(self,p)
		if region==29 and kind=="city" and root.has_node("Sap65_water"):g.saga.field.sap.carry(self,p)
		if region==16 and kind=="city" and g.saga.current()==62:g.saga.field.blade.tick(self,p,dt)
		if region==17 and kind=="city" and g.saga.current()==54:g.saga.field.lena.tick(self,p)
		if region==17 and kind=="castle" and sites.has("doc57_foundling"):g.saga.field.doc.tick(self,p,dt)
		if region==15 and kind=="temple" and g.saga.current()==60:g.saga.field.silk.tick(self,p)
		if region==29 and kind=="city" and g.saga.current()==66:g.saga.field.agate.tick(self,p)
		if region==18 and kind=="city" and g.saga.current()==46:g.saga.field.lun.tick(self,p)
		if region==15 and kind=="temple" and g.saga.current()==58:g.saga.witness.Throne.tick(self,p,dt)
		if region==17 and kind=="cellar" and g.saga.current()==53:g.saga.witness.Freight.tick(self,p)
		if region==27 and kind=="temple" and g.saga.current()==47:g.saga.field.promise47.tick(self,p,dt)
		if region==31 and kind=="city" and g.saga.current()==28:g.saga.field.ribbon.tick(self,p,dt)
		if kind=="city":g.residents.tick(dt)
		g.castbook.tick(dt,p)
		for k in sites:
			if sites[k].has("node"):sites[k].pos=g.xz(sites[k].node.global_position)
	timer+=dt
	if timer>6.:g.save_game()
	if arrival:
		var action:=target
		stop()
		if near(action):use(action)
func _house_sites():
	var resident:String=g.world26.arrival(region)
	if resident.is_empty():return
	if kind=="inn":
		var person:Vector2=Vector2(-2.39,.68)
		var actor:Node3D=data.get("inn_guest")
		if not is_instance_valid(actor):return
		actor.set_meta("drumir_resident",resident)
		sites["house_visit26"]={"key":"house_visit26","pos":person,"title":resident,"node":actor}
	elif g.trail.house.copy>0:
		var at:=Vector2(2.04,2.12)
		if valid(at,.35):sites["house_register26"]={"key":"house_register26","pos":at,"title":"Книга адресов"}

func use(key:String):
	if not near(key) or g.page!="":return
	if kind=="belfry":
		if g.hp<=0:return
		stop()
		if danger():g.note("Сначала закончи бой")
		else:bell.use(self,key)
		return
	if sealed(key):
		g.note("Заперто  ·  "+vault_goal(),3.)
		return
	if not usable(key):return
	stop()
	if (key=="companion" or key.begins_with("lait34_")) and g.saga.field.lait.meet(self,key):return
	if key=="runner34":
		g.saga.token.use(self)
		return
	if kind=="memory":
		g.folio.interact(key)
		return
	if kind=="estate":
		if key=="exit":enter(region,"city",0,"castle")
		else:g.domain.use(key)
		return
	if key.begins_with("neighbor_"):
		g.residents.open(key)
		return
	if g.siege.active:
		if key=="exit":
			withdraw_to_title=false
			_menu("retreat")
		else:g.siege.use(key)
		return
	if hostile() and danger():
		g.note("Рядом враги. Сначала закончи бой")
		return
	if key.begins_with("fit34_"):
		g.saga.fittings.use(self,key)
		return
	if region==0 and (key.begins_with("older34_") or key=="companion") and g.saga.field.older.use(self,key):return
	if key==g.siege.Gate69.NOTE:
		var report:int=g.saga.witness.history[g.siege.Gate69.METHOD][2]
		g.note(g.siege.Gate69.STORY[report],5.)
		return
	if region==35 and key=="landmark" and (g.saga.witness.Debt244.listen(self) or g.saga.witness.Letter245.listen(self)):return
	if region==35 and key=="companion" and g.saga.witness.Debt244.begin(self):return
	if key=="companion" and region==34 and g.saga.witness.Bear241.begin(self):return
	if key=="companion" and region==34 and g.saga.witness.Bench235.listen(self):return
	if key=="companion" and region==12 and g.saga.witness.Kids232.listen(self):return
	if region==0 and key=="companion" and g.saga.witness.Key265.begin(self):return
	if region==0 and key=="companion" and g.saga.witness.Line268.begin(self):return
	if region==0 and key=="landmark" and g.saga.witness.Window269.listen(self):return
	if region==0 and key=="landmark" and g.saga.witness.Key265.listen(self):return
	if region==0 and key=="companion" and g.saga.witness.Letter260.begin(self):return
	if region==0 and key=="companion" and g.saga.witness.Tanya261.begin(self):return
	if region==0 and key=="landmark" and g.saga.witness.Tanya261.listen(self):return
	if region==0 and key=="landmark" and g.saga.witness.Palm262.listen(self):return
	if region==19 and key=="companion" and g.saga.witness.Shard257.begin(self):return
	if key=="landmark" and region==34 and g.saga.witness.Map256.listen(self):return
	if key=="landmark" and region==34 and g.saga.witness.Pendulum253.listen(self):return
	if key=="landmark" and region==34 and g.saga.witness.Hour233.listen(self):return
	if key=="landmark" and region==12 and g.saga.witness.Rat231.listen(self):return
	if key=="landmark" and g.saga.twin.seal(self):return
	if region==7 and key in g.saga.witness.Oath204.SITES:
		g.saga.witness.Oath204.use(self,key)
		return
	if region==30 and key in g.saga.witness.Seraph207.SITES:
		g.saga.witness.Seraph207.use(self,key)
		return
	if region==18 and key in g.saga.witness.Vow212.SITES:
		g.saga.witness.Vow212.use(self,key)
		return
	if region==18 and key in g.saga.witness.Bowl212.SITES:
		g.saga.witness.Bowl212.use(self,key)
		return
	if region==34 and key in g.saga.witness.Evac238.SITES:
		g.saga.witness.Evac238.use(self,key)
		return
	if region==34 and key in g.saga.witness.Last239.SITES:
		g.saga.witness.Last239.use(self,key)
		return
	if region==34 and key in g.saga.witness.Vow239.SITES:
		g.saga.witness.Vow239.use(self,key)
		return
	if region==34 and key in g.saga.witness.Cage240.SITES:
		g.saga.witness.Cage240.use(self,key)
		return
	if region==34 and key in g.saga.witness.Bear241.SITES:
		g.saga.witness.Bear241.use(self,key)
		return
	if region==34 and key in g.saga.witness.Bead242.SITES:
		g.saga.witness.Bead242.use(self,key)
		return
	if region==34 and key in g.saga.witness.Collection251.SITES:
		g.saga.witness.Collection251.use(self,key)
		return
	if region==34 and key in g.saga.witness.Pendulum253.SITES:
		g.saga.witness.Pendulum253.use(self,key)
		return
	if region==34 and key in g.saga.witness.Vow253.SITES:
		g.saga.witness.Vow253.use(self,key)
		return
	if region==34 and key in g.saga.witness.Wall254.SITES:
		g.saga.witness.Wall254.use(self,key)
		return
	if region==34 and key in g.saga.witness.Map256.SITES:
		g.saga.witness.Map256.use(self,key)
		return
	if region==19 and key in g.saga.witness.Shard257.SITES:
		g.saga.witness.Shard257.use(self,key)
		return
	if region==19 and key in g.saga.witness.Bread258.SITES:
		g.saga.witness.Bread258.use(self,key)
		return
	if region==0 and key in g.saga.witness.Letter260.SITES:
		g.saga.witness.Letter260.use(self,key)
		return
	if region==0 and key in g.saga.witness.Tanya261.SITES:
		g.saga.witness.Tanya261.use(self,key)
		return
	if region==0 and key in g.saga.witness.Palm262.SITES:
		g.saga.witness.Palm262.use(self,key)
		return
	if region==0 and key in g.saga.witness.Ash263.SITES:
		g.saga.witness.Ash263.use(self,key)
		return
	if region==0 and key in g.saga.witness.Gear264.SITES:
		g.saga.witness.Gear264.use(self,key)
		return
	if region==0 and key in g.saga.witness.Key265.SITES:
		g.saga.witness.Key265.use(self,key)
		return
	if region==0 and key in g.saga.witness.Net266.SITES:
		g.saga.witness.Net266.use(self,key)
		return
	if region==0 and key in g.saga.witness.Nut267.SITES:
		g.saga.witness.Nut267.use(self,key)
		return
	if region==0 and key in g.saga.witness.Line268.SITES:
		g.saga.witness.Line268.use(self,key)
		return
	if region==0 and key in g.saga.witness.Window269.SITES:
		g.saga.witness.Window269.use(self,key)
		return
	if region==0 and key in g.saga.witness.Cord269.SITES:
		g.saga.witness.Cord269.use(self,key)
		return
	if region==0 and key in g.saga.witness.Coin259.SITES:
		g.saga.witness.Coin259.use(self,key)
		return
	if region==34 and key in g.saga.witness.Braces255.SITES:
		g.saga.witness.Braces255.use(self,key)
		return
	if region==34 and key in g.saga.witness.Spark252.SITES:
		g.saga.witness.Spark252.use(self,key)
		return
	if region==34 and key in g.saga.witness.Shad243.SITES:
		g.saga.witness.Shad243.use(self,key)
		return
	if region==34 and key in g.saga.witness.Bench235.SITES:
		g.saga.witness.Bench235.use(self,key)
		return
	if region==34 and key in g.saga.witness.Saw236.SITES:
		g.saga.witness.Saw236.use(self,key)
		return
	if region==34 and key in g.saga.witness.Reserve237.SITES:
		g.saga.witness.Reserve237.use(self,key)
		return
	if region==12 and key in g.saga.witness.Kids232.SITES:
		g.saga.witness.Kids232.use(self,key)
		return
	if region==34 and key in g.saga.witness.Hour233.SITES:
		g.saga.witness.Hour233.use(self,key)
		return
	if region==34 and key in g.saga.witness.Lash234.SITES:
		g.saga.witness.Lash234.use(self,key)
		return
	if region==12 and key in g.saga.witness.Power229.SITES:
		g.saga.witness.Power229.use(self,key)
		return
	if region==12 and key in g.saga.witness.Sign230.SITES:
		g.saga.witness.Sign230.use(self,key)
		return
	if region==12 and key in g.saga.witness.Rat231.SITES:
		g.saga.witness.Rat231.use(self,key)
		return
	if region==12 and key in g.saga.witness.Ore226.SITES:
		g.saga.witness.Ore226.use(self,key)
		return
	if region==12 and key in g.saga.witness.Vein227.SITES:
		g.saga.witness.Vein227.use(self,key)
		return
	if region==12 and key in g.saga.witness.Tribute228.SITES:
		g.saga.witness.Tribute228.use(self,key)
		return
	if region==12 and key in g.saga.witness.Vow228.SITES:
		g.saga.witness.Vow228.use(self,key)
		return
	if region==34 and key in g.saga.witness.Lana223.SITES:
		g.saga.witness.Lana223.use(self,key)
		return
	if region==34 and key in g.saga.witness.Deal224.SITES:
		g.saga.witness.Deal224.use(self,key)
		return
	if region==34 and key in g.saga.witness.Petition225.SITES:
		g.saga.witness.Petition225.use(self,key)
		return
	if region==34 and key in g.saga.witness.Jean221.SITES:
		g.saga.witness.Jean221.use(self,key)
		return
	if region==34 and key in g.saga.witness.Door222.SITES:
		g.saga.witness.Door222.use(self,key)
		return
	if region==34 and key in g.saga.witness.Vow222.SITES:
		g.saga.witness.Vow222.use(self,key)
		return
	if region==8 and key in g.saga.witness.Ticket219.SITES:
		g.saga.witness.Ticket219.use(self,key)
		return
	if region==8 and key in g.saga.witness.Vow220.SITES:
		g.saga.witness.Vow220.use(self,key)
		return
	if region==8 and key in g.saga.witness.Table220.SITES:
		g.saga.witness.Table220.use(self,key)
		return
	if region==8 and key in g.saga.witness.Pick216.SITES:
		g.saga.witness.Pick216.use(self,key)
		return
	if region==8 and key in g.saga.witness.Luck217.SITES:
		g.saga.witness.Luck217.use(self,key)
		return
	if region==8 and key in g.saga.witness.Dia218.SITES:
		g.saga.witness.Dia218.use(self,key)
		return
	if region==16 and key in g.saga.witness.Vessel214.SITES:
		g.saga.witness.Vessel214.use(self,key)
		return
	if region==16 and key in g.saga.witness.Eyes215.SITES:
		g.saga.witness.Eyes215.use(self,key)
		return
	if region==16 and key in g.saga.witness.Hearth213.SITES:
		g.saga.witness.Hearth213.use(self,key)
		return
	if region==19 and key in g.saga.witness.Vow210.SITES:
		g.saga.witness.Vow210.use(self,key)
		return
	if region==19 and key in g.saga.witness.Names210.SITES:
		g.saga.witness.Names210.use(self,key)
		return
	if region==18 and key in g.saga.witness.Drawing211.SITES:
		g.saga.witness.Drawing211.use(self,key)
		return
	if region==30 and key in g.saga.witness.Thread209.SITES:
		g.saga.witness.Thread209.use(self,key)
		return
	if region==30 and key in g.saga.witness.Ember208.SITES:
		g.saga.witness.Ember208.use(self,key)
		return
	if region==30 and key in g.saga.witness.Soul206.SITES:
		g.saga.witness.Soul206.use(self,key)
		return
	if region==7 and key in g.saga.witness.Spirit205.SITES:
		g.saga.witness.Spirit205.use(self,key)
		return
	if region==7 and key in g.saga.witness.Pier204.SITES:
		g.saga.witness.Pier204.use(self,key)
		return
	if region==7 and key in g.saga.witness.Tail203.SITES:
		g.saga.witness.Tail203.use(self,key)
		return
	if region==7 and key in g.saga.witness.Murash202.SITES:
		g.saga.witness.Murash202.use(self,key)
		return
	if region==7 and key in g.saga.witness.Wing201.SITES:
		g.saga.witness.Wing201.use(self,key)
		return
	if region==17:
		for job in g.saga.witness.VALLEY_JOBS:
			if key in job.SITES:
				job.use(self,key)
				return
	if region==35:
		for job in g.saga.witness.STATUE_JOBS:
			if key in job.SITES:
				job.use(self,key)
				return
	if region==25:
		if g.saga.witness.Promise194.intercept(self,key):return
		for job in g.saga.witness.FROST_JOBS:
			if key in job.SITES:
				job.use(self,key)
				return
	if region==31:
		for job in g.saga.witness.SOUTH_JOBS:
			if key in job.SITES:
				job.use(self,key)
				return
	if region==22 and kind=="city":
		if g.saga.witness.Pledge180.use(self,key):return
		if key=="merchant1" and g.saga.witness.Durin181.begin(self):return
		if key=="merchant1" and g.saga.witness.Debt182.listen(self):return
	if key=="landmark" and g.saga.witness.Call179.listen(self):return
	if key=="landmark" and g.saga.witness.Star174.listen(self):return
	if key=="landmark" and g.saga.witness.Strand170.listen(self):return
	if key=="landmark" and g.saga.witness.Choir166.listen(self):return
	if key=="landmark" and g.saga.witness.Copper.begin(self):return
	if key=="landmark" and g.saga.witness.Ring.begin(self):return
	if key in g.saga.witness.Paw.SITES:
		g.saga.witness.Paw.use(self,key)
		return
	if region in [7,16,21,22]:
		for job in [g.saga.witness.Frame180,g.saga.witness.Durin181,g.saga.witness.Debt182,g.saga.witness.Nata177,g.saga.witness.Ray178,g.saga.witness.Call179,g.saga.witness.Star174,g.saga.witness.Crew175,g.saga.witness.Dispatch171,g.saga.witness.Cloak172,g.saga.witness.Rescue173,g.saga.witness.Strand170,g.saga.witness.Kitchen168,g.saga.witness.Bell169,g.saga.witness.Shoring167,g.saga.witness.Ward164,g.saga.witness.Hearth165,g.saga.witness.Choir166]:
			if key in job.SITES:
				job.use(self,key)
				return
	if key in g.saga.witness.Leash.SITES:
		g.saga.witness.Leash.use(self,key)
		return
	if key in g.saga.witness.Glass163.SITES:
		g.saga.witness.Glass163.use(self,key)
		return
	if key in g.saga.witness.Pin.SITES:
		g.saga.witness.Pin.use(self,key)
		return
	if key in g.saga.witness.Acid.SITES:
		g.saga.witness.Acid.use(self,key)
		return
	if key in g.saga.fittings.Winch.SITES:
		g.saga.fittings.Winch.use(self,key)
		return
	if key in g.saga.witness.Cradle160.SITES:
		g.saga.witness.Cradle160.use(self,key)
		return
	if key in g.saga.witness.Smith.SITES:
		g.saga.witness.Smith.use(self,key)
		return
	if key in g.saga.witness.Sluice.SITES:
		g.saga.witness.Sluice.use(self,key)
		return
	if key in g.saga.witness.Manifest.SITES:
		g.saga.witness.Manifest.use(self,key)
		return
	if key in g.saga.witness.Trade.SITES:
		g.saga.witness.Trade.use(self,key)
		return
	if key in g.saga.witness.Sediment.SITES:
		g.saga.witness.Sediment.use(self,key)
		return
	if key in g.saga.witness.Scent.SITES:
		g.saga.witness.Scent.use(self,key)
		return
	if key in g.saga.witness.Lower.SITES:
		g.saga.witness.Lower.use(self,key)
		return
	if key in g.saga.witness.Copper.SITES:
		g.saga.witness.Copper.use(self,key)
		return
	if key in g.saga.witness.Ring.SITES:
		g.saga.witness.Ring.use(self,key)
		return
	if key in g.saga.witness.Relief.SITES:
		g.saga.witness.Relief.use(self,key)
		return
	if key in g.saga.witness.Flash.SITES:
		g.saga.witness.Flash.use(self,key)
		return
	if key in g.saga.witness.Chrono.SITES:
		g.saga.witness.Chrono.use(self,key)
		return
	if key in g.saga.witness.Yesterday.SITES:
		g.saga.witness.Yesterday.use(self,key)
		return
	if key in g.saga.witness.Pillar.SITES:
		g.saga.witness.Pillar.use(self,key)
		return
	if key in g.saga.witness.Lock148.SITES:
		g.saga.witness.Lock148.use(self,key)
		return
	if key in g.saga.witness.Jade.SITES:
		g.saga.witness.Jade.use(self,key)
		return
	if key in g.saga.witness.Reserve.SITES:
		g.saga.witness.Reserve.use(self,key)
		return
	if key in g.saga.witness.Order133.SITES:
		g.saga.witness.Order133.use(self,key)
		return
	if key in g.saga.witness.Echo130.SITES:
		g.saga.witness.Echo130.use(self,key)
		return
	if key.begins_with("glass119_"):
		g.saga.witness.Glass119.use(self,key)
		return
	if key.begins_with("ring118_"):
		g.saga.witness.Ring118.use(self,key)
		return
	if key==g.saga.witness.Bear129.SITE:
		g.saga.witness.Bear129.use(self)
		return
	if key==g.saga.witness.Clutch78.SITE:
		g.saga.witness.Clutch78.work(self)
		return
	if region==10 and (g.saga.witness.Heart89.use(self,key) or g.saga.witness.Heart89.read_cloth(self,key)):return
	if g.saga.witness.Bagh77.use(self,key) or g.saga.witness.Parcel79.use(self,key) or g.saga.witness.Palms80.use(self,key):return
	if key==g.saga.witness.Mirror75.PASSAGE:
		g.saga.witness.Mirror75.cross(g.saga.witness,self)
		return
	if key in g.saga.witness.Hearth132.STANDS:
		g.saga.witness.Hearth132.observe(self,key)
		return
	if key in g.saga.witness.Edge.SITES:
		g.saga.witness.Edge.use(self,key)
		return
	if key in g.saga.witness.Shadow127.POSTS:
		g.saga.witness.Shadow127.use(self,key)
		return
	if region==0 and kind=="city" and g.saga.witness.Breach114.look(self,key):return
	if region==14 and kind=="city" and g.saga.witness.Tally110.visit(self,key):return
	if region==30 and kind=="castle" and g.saga.witness.Mirror109.look(self,key):return
	if region==33 and kind=="castle" and g.saga.witness.Price.look(self,key):return
	if key=="witness34":
		g.saga.witness.use(self)
		return
	if region==31 and g.saga.field.ribbon.use(self,key):return
	if region==28 and g.saga.field.cats.use(self,key):return
	if region==28 and g.saga.field.drop.use(self,key):return
	if region==27 and g.saga.field.promise47.use(self,key):return
	if region==6 and g.saga.field.claw.use(self,key):return
	if region==28 and g.saga.field.wardrobe.use(self,key):return
	if region==18 and g.saga.field.makaria.use(self,key):return
	if region==17 and g.saga.field.lena.use(self,key):return
	if region==15 and g.saga.field.loom.use(self,key):return
	if region==19 and g.saga.field.heart.use(self,key):return
	if region==15 and g.saga.field.needle.use(self,key):return
	if region==16 and g.saga.field.blade.use(self,key):return
	if region==29 and g.saga.field.sap.use(self,key):return
	if region==19 and g.saga.field.wing.use(self,key):return
	if region==17 and g.saga.field.doc.use(self,key):return
	if region==15 and g.saga.field.silk.use(self,key):return
	if region==0 and g.saga.field.satchel.use(self,key):return
	if region==29 and g.saga.field.agate.use(self,key):return
	if region==3 and g.saga.plaza.Portico87.use(self,key):return
	if region==30 and (g.saga.plaza.Gates102.use(self,key) or g.saga.fittings.Tuzik108.revisit(self,key)):return
	if region==18 and kind=="temple" and g.saga.witness.Mould91.use(self,key):return
	if region==15 and kind=="castle" and g.saga.witness.Walls97.use(self,key):return
	if region==18 and g.saga.plaza.Border103.use(self,key):return
	if region==32 and g.saga.witness.Garden93.use(self,key):return
	if region==15 and g.saga.witness.Wedge96.use_after(self,key):return
	if region==17 and (g.saga.witness.Courier98.use(self,key) or g.saga.witness.Arch100.use(self,key) or g.saga.witness.Arch100.look(self,key) or g.saga.witness.Pledge100.start(self,key)):return
	if region==10 and (g.saga.witness.Rain85.revisit(self,key) or g.saga.plaza.Clay86.use(self,key)):return
	if region==35 and (g.saga.plaza.Formation81.use(self,key) or g.saga.witness.Dana82.use(self,key)):return
	if region==7 and g.saga.plaza.Landing.opened(self,key):return
	if region==7 and g.saga.plaza.Portal70.use(self,key):return
	if region==7 and g.saga.plaza.Arena71.use(self,key):return
	if region==18 and g.saga.field.lun.use(self,key):return
	if region==28 and g.saga.field.dome.use(self,key):return
	if key.begins_with("lilim34_"):
		g.saga.field.lilim.use(self,key)
		return
	if key.begins_with("chair34_"):
		g.saga.field.chair.use(self,key)
		return
	if key=="watch16_coffer":
		g.saga.field.watch.use(self)
		return
	if region==1 and kind=="dungeon" and g.saga.field.ruata.use(self,key):return
	if key=="clasp34_seam":
		g.saga.field.clasp.use(self)
		return
	if key.begins_with("cup34_") or (key=="companion" and region==1 and g.saga.field.cup.expects_scout(g.saga)):
		g.saga.field.cup.use(self,key)
		return
	if region==4 and g.saga.field.roar.use(self,key):return
	if key.begins_with("grym34_"):
		g.saga.field.grym.use(self,key)
		return
	if key.begins_with("gunar34_"):
		g.saga.field.gunar.use(self,key)
		return
	if kind=="dungeon" and key.begins_with("r34_"):
		chamber.reprise.use(self,key)
		return
	if annex or (key=="draft" and kind=="dungeon"):
		chamber.use(self,key)
		return
	match key:
		"exit":_leave()
		"down":enter(region,"dungeon",level+1)
		"secret":
			_mark(key)
			nav.walls.erase(data.gate)
			nav.grids.clear()
			hollows.unlock(true)
			g.ring(sites[key].pos,1.28,Color("8affeb"),.4)
			g.sound.play("rune")
			g.note("Решётка поднята  ·  "+vault_goal() if vault else "Решётка поднята  ·  Тайник открыт")
			g.emit_event("secret",region)
			chamber.reveal(self)
			g.save_game()
		"chest","chest2","relic":
			_mark(key)
			hollows.take(key,true)
			g.sparks(sites[key].pos,Color("ffd987"))
			var loot:=[0,0,0,0,0,0]
			loot[5 if key=="relic" else w.resources(region)[level%3]]=2+level
			var prize:=vault and key=="relic"
			var pearl:bool=(data.mode==2 and key=="relic") or prize
			var bonus:bool=data.mode==3 and key!="relic" and g.alive_count()==0
			var coins:=14+level*3+(20 if bonus else 0)+(42 if prize else 0)
			if pearl:g.gear.add_pearl(1)
			g.emit_event("chest",region,key)
			w.gain(44+level*12+(96 if prize else 0),coins,loot)
			g.sound.play("loot")
			if prize:
				g.note(Vault.BOOK[region][5]+"  ·  Жемчуг +1  ·  +56 серебра",3.5)
				return
			g.note("+%d серебра  ·  %s ×%d"%[coins,("Эссенция" if key=="relic" else w.data.LABELS[w.resources(region)[level%3]]),2+level]+("  ·  Жемчуг +1" if pearl else ("  ·  Премия за зачистку" if bonus else "")))
			chamber.reveal(self)
		"dungeon":enter(region,"dungeon")
		"stable":g.stable.open()
		"portal":_menu("portals")
		"saga":g.saga.open()
		"companion","landmark":
			if key=="companion":
				g.emit_event("meet",region,visitor)
				g.emit_event("talk",region,visitor)
			else:g.emit_event("landmark",region)
			_menu(key)
			if key=="companion":g.saga.accounts.speak(self)
		_:
			if kind=="city" and key in ROOMS:
				enter(region,key)
				return
			var action:=key
			for npc in ["citizen","merchant","guard"]:
				if key.begins_with(npc):action=npc
			g.emit_event("talk",region,action)
			g.life.greeting=sites[key].get("say","")
			var statement:String=g.saga.accounts.testimony(self,key)
			if statement!="":g.life.greeting=statement
			g.life.open(action,region)
			if statement!="":
				g.life.speaker=sites[key].title
				g.trail.speech.say(g.trail,statement,g.life.speaker)

# Encounters use the existing roaming combat and save partial kills in the
# pack ledger. Their makeup follows the scene, even after a den was cleared.
const PATROLS={
	"Первый приказ":"worker scout","До гонга":"stalker guard","Костяная пыль":"guard archer",
	"Зов слепой матери":"archer archer","Прореха в сети":"weaver weaver","Гул трибун":"stalker scout",
	"Каменная стража":"ember prism","Два штандарта":"guard shaman","Разомкнутая спираль":"prism mantis",
	"Ступень для знаменосца":"archer guard","Длина вспышки":"lantern prism",
	"Сбитый такт":"weaver weaver","Скрежет под створом":"drake mantis","Последний огонь":"stalker archer",
	"Кошелёк Мимина":"scout worker","Гребень волны":"shade drake","Разбежавшиеся искры":"lantern lantern",
	"След Тузика":"scout worker","За когтем мантикоры":"guard archer","Под куполом":"archer guard scout",
	"Звезда Оркуса":"guard scout shaman","На весах Ллос":"archer stalker guard","Последний зверолов":"stalker archer scout",
	"Очередь на вылет":"guard archer guard","Ноль Пятый":"ember shaman stalker",
	"Стая за спиной":"worker scout","Линия загонщиков":"archer archer","Стая в сумерках":"frost frost",
	"Зов Чёрной Смерти":"stalker stalker","Комок Нервов":"ember shaman","Удержать выход":"guard archer",
	"Шёлк на стрелах":"archer scout","Гул под мостовой":"frost frost","Тёплый песок":"marsh marsh",
	"Тринадцатый след":"ember stalker","Слабое звено":"frost frost","Билет Бэрримора":"boar frost",
	"След на хлысте":"sting sting","Охотники за богами":"stalker stalker","Ложная ветвь":"guard archer"
}

func _patrol(i:int)->Vector2:
	var here:Vector2=w.center(i)
	var den:Vector2=w.packs.lair(i)
	var default_pos:Vector2=here+here.direction_to(den)*26.
	if not g.saga.targets("kill",i):return default_pos
	var number:int=g.saga.current()
	if number==238 and g.saga.witness.Evac238.live(g.saga) and g.saga.tracing:return g.saga.witness.Evac238.deploy(w)
	if number==239 and g.saga.witness.Last239.live(g.saga) and not g.saga.tracing:return g.saga.witness.Last239.deploy(w)
	if number==234:return g.saga.witness.Lash234.deploy(w)
	var title:String=g.saga.lead(number)[1] if g.saga.tracing else g.saga.BOOK.CHAPTERS[number][0]
	var roles:=String(PATROLS.get(title,"guard scout archer")).split(" ")
	var squad:=[]
	for n in g.saga.needed()-g.saga.count:squad.append(roles[n%roles.size()])
	for j in 36:
		var side:Vector2=Vector2.RIGHT.rotated(TAU*(j+number*7)/36.)
		var target:Vector2=here+side*28.
		if w.region(target)!=i or not w.data.land(target) or target.distance_to(den)<20.:continue
		if not w.valid(target,.85):continue
		w.packs.ambush(target,squad)
		return target
	w.packs.ambush(default_pos,squad)
	return default_pos

# The book sets one walk at a time. Gates, stairs, doors and conversations
# use the very same proximity controls as an untracked visit.
const CAVE_GOALS=["secret","chest","boss","dungeon"]
const FIELD_GOALS=["kill","gather"]

# These local missions start behind the gate, even with a field or dungeon event in an old save.
func _district_gate()->bool:
	var s=g.saga
	return s.witness.Letter260.live(s) or s.witness.Tanya261.live(s) or s.witness.Palm262.live(s) or s.witness.Ash263.live(s) or s.witness.Gear264.live(s) or s.witness.Key265.live(s) or s.witness.Net266.gated(s) or s.witness.Nut267.live(s) or s.witness.Line268.live(s) or s.witness.Window269.live(s) or s.witness.Cord269.live(s) or s.witness.Coin259.live(s) or s.witness.Map256.gated(s) or s.witness.Shard257.live(s) or s.witness.Bread258.live(s) or s.witness.Braces255.live(s) or s.witness.Pendulum253.live(s) or s.witness.Vow253.live(s) or s.witness.Wall254.live(s) or s.witness.Collection251.live(s) or s.witness.Spark252.live(s) or s.witness.Gear247.live(s) or s.witness.Hunters248.live(s) or s.witness.Fairy249.live(s) or s.witness.Bloom250.live(s)

func _saga_site(event:String,i:int,detail:String)->String:
	if active and kind=="temple" and region==18 and g.saga.witness.Mould91.live(g.saga):return g.saga.witness.Mould91.route(self)
	if active and kind=="castle" and region==15 and g.saga.witness.Walls97.live(g.saga):return g.saga.witness.Walls97.route(self)
	if active and (annex or kind=="siege") and _district_gate():return "backdoor" if annex else "battle"
	if active and region==34 and g.saga.witness.Collection251.live(g.saga):return g.saga.witness.Collection251.route(self)
	if active and region==34 and g.saga.witness.Pendulum253.live(g.saga):return g.saga.witness.Pendulum253.route(self)
	if active and region==34 and g.saga.witness.Vow253.live(g.saga):return g.saga.witness.Vow253.route(self)
	if active and region==34 and g.saga.witness.Wall254.live(g.saga):return g.saga.witness.Wall254.route(self)
	if active and region==34 and g.saga.witness.Map256.live(g.saga):return g.saga.witness.Map256.route(self)
	if active and region==19 and g.saga.witness.Shard257.live(g.saga):return g.saga.witness.Shard257.route(self)
	if active and region==19 and g.saga.witness.Bread258.live(g.saga):return g.saga.witness.Bread258.route(self)
	if active and region==0 and g.saga.witness.Letter260.live(g.saga):return g.saga.witness.Letter260.route(self)
	if active and region==0 and g.saga.witness.Tanya261.live(g.saga):return g.saga.witness.Tanya261.route(self)
	if active and region==0 and g.saga.witness.Palm262.live(g.saga):return g.saga.witness.Palm262.route(self)
	if active and region==0 and g.saga.witness.Ash263.live(g.saga):return g.saga.witness.Ash263.route(self)
	if active and region==0 and g.saga.witness.Gear264.live(g.saga):return g.saga.witness.Gear264.route(self)
	if active and region==0 and g.saga.witness.Key265.live(g.saga):return g.saga.witness.Key265.route(self)
	if active and region==0 and g.saga.witness.Net266.live(g.saga):return g.saga.witness.Net266.route(self)
	if active and region==0 and g.saga.witness.Nut267.live(g.saga):return g.saga.witness.Nut267.route(self)
	if active and region==0 and g.saga.witness.Line268.live(g.saga):return g.saga.witness.Line268.route(self)
	if active and region==0 and g.saga.witness.Window269.live(g.saga):return g.saga.witness.Window269.route(self)
	if active and region==0 and g.saga.witness.Cord269.live(g.saga):return g.saga.witness.Cord269.route(self)
	if active and region==0 and g.saga.witness.Coin259.live(g.saga):return g.saga.witness.Coin259.route(self)
	if active and region==34 and g.saga.witness.Braces255.live(g.saga):return g.saga.witness.Braces255.route(self)
	if active and region==34 and g.saga.witness.Spark252.live(g.saga):return g.saga.witness.Spark252.route(self)
	if active and region==34 and g.saga.witness.Shad243.live(g.saga):return g.saga.witness.Shad243.route(self)
	if active and region==34 and g.saga.witness.Cage240.live(g.saga):return g.saga.witness.Cage240.route(self)
	if active and region==34 and g.saga.witness.Bear241.live(g.saga):return g.saga.witness.Bear241.route(self)
	if active and region==34 and g.saga.witness.Bead242.live(g.saga):return g.saga.witness.Bead242.route(self)
	if active and region==34 and g.saga.witness.Evac238.live(g.saga):return g.saga.witness.Evac238.route(self)
	if active and region==34 and g.saga.witness.Last239.live(g.saga):return g.saga.witness.Last239.route(self)
	if active and region==34 and g.saga.witness.Vow239.live(g.saga):return g.saga.witness.Vow239.route(self)
	if w.active and g.saga.witness.Evac238.live(g.saga) and g.saga.tracing and g.saga.witness.Evac238.stage(g.saga,953)>=2:return "door"
	if w.active and g.saga.witness.Last239.live(g.saga) and not g.saga.tracing and g.saga.witness.Last239.stage(g.saga)>=3:return "door"
	if active and region==34 and g.saga.witness.Bench235.live(g.saga):return g.saga.witness.Bench235.route(self)
	if active and region==34 and g.saga.witness.Saw236.live(g.saga):return g.saga.witness.Saw236.route(self)
	if active and region==34 and g.saga.witness.Reserve237.live(g.saga):return g.saga.witness.Reserve237.route(self)
	if active and region==12 and g.saga.witness.Kids232.live(g.saga):return g.saga.witness.Kids232.route(self)
	if active and region==34 and g.saga.witness.Hour233.live(g.saga):return g.saga.witness.Hour233.route(self)
	if active and region==34 and g.saga.witness.Lash234.live(g.saga):return g.saga.witness.Lash234.route(self)
	if w.active and g.saga.witness.Lash234.live(g.saga) and not g.saga.tracing and g.saga.witness.Lash234.stage(g.saga)>=2:return "door"
	if active and region==12 and g.saga.witness.Power229.live(g.saga):return g.saga.witness.Power229.route(self)
	if active and region==12 and g.saga.witness.Sign230.live(g.saga):return g.saga.witness.Sign230.route(self)
	if active and region==12 and g.saga.witness.Rat231.live(g.saga):return g.saga.witness.Rat231.route(self)
	if active and region==12 and g.saga.witness.Ore226.live(g.saga):return g.saga.witness.Ore226.route(self)
	if active and region==12 and g.saga.witness.Vein227.live(g.saga):return g.saga.witness.Vein227.route(self)
	if active and region==12 and g.saga.witness.Tribute228.live(g.saga):return g.saga.witness.Tribute228.route(self)
	if active and region==12 and g.saga.witness.Vow228.live(g.saga):return g.saga.witness.Vow228.route(self)
	if active and region==34 and g.saga.witness.Lana223.live(g.saga):return g.saga.witness.Lana223.route(self)
	if active and region==34 and g.saga.witness.Deal224.live(g.saga):return g.saga.witness.Deal224.route(self)
	if active and region==34 and g.saga.witness.Petition225.live(g.saga):return g.saga.witness.Petition225.route(self)
	if active and region==34 and g.saga.witness.Jean221.live(g.saga):return g.saga.witness.Jean221.route(self)
	if active and region==34 and g.saga.witness.Door222.live(g.saga):return g.saga.witness.Door222.route(self)
	if active and region==34 and g.saga.witness.Vow222.live(g.saga):return g.saga.witness.Vow222.route(self)
	if active and region==8 and g.saga.witness.Ticket219.live(g.saga):return g.saga.witness.Ticket219.route(self)
	if active and region==8 and g.saga.witness.Vow220.live(g.saga):return g.saga.witness.Vow220.route(self)
	if active and region==8 and g.saga.witness.Table220.live(g.saga):return g.saga.witness.Table220.route(self)
	if active and region==8 and g.saga.witness.Pick216.live(g.saga):return g.saga.witness.Pick216.route(self)
	if active and region==8 and g.saga.witness.Luck217.live(g.saga):return g.saga.witness.Luck217.route(self)
	if active and region==8 and g.saga.witness.Dia218.live(g.saga):return g.saga.witness.Dia218.route(self)
	if active and region==16 and g.saga.witness.Vessel214.live(g.saga):return g.saga.witness.Vessel214.route(self)
	if active and region==16 and g.saga.witness.Eyes215.live(g.saga):return g.saga.witness.Eyes215.route(self)
	if active and region==18 and g.saga.witness.Vow212.live(g.saga):return g.saga.witness.Vow212.route(self)
	if active and region==18 and g.saga.witness.Bowl212.live(g.saga):return g.saga.witness.Bowl212.route(self)
	if active and region==16 and g.saga.witness.Hearth213.live(g.saga):return g.saga.witness.Hearth213.route(self)
	if active and region==19 and g.saga.witness.Vow210.live(g.saga):return g.saga.witness.Vow210.route(self)
	if active and region==19 and g.saga.witness.Names210.live(g.saga):return g.saga.witness.Names210.route(self)
	if active and region==18 and g.saga.witness.Drawing211.live(g.saga):return g.saga.witness.Drawing211.route(self)
	if active and region==30 and g.saga.witness.Thread209.live(g.saga):return g.saga.witness.Thread209.route(self)
	if active and region==7 and g.saga.witness.Oath204.live(g.saga):return g.saga.witness.Oath204.route(self)
	if active and region==30 and g.saga.witness.Seraph207.live(g.saga):return g.saga.witness.Seraph207.route(self)
	if active and region==30 and g.saga.witness.Ember208.live(g.saga):return g.saga.witness.Ember208.route(self)
	if active and region==30 and g.saga.witness.Soul206.live(g.saga):return g.saga.witness.Soul206.route(self)
	if active and region==7 and g.saga.witness.Spirit205.live(g.saga):return g.saga.witness.Spirit205.route(self)
	if active and region==7 and g.saga.witness.Pier204.live(g.saga):return g.saga.witness.Pier204.route(self)
	if active and region==7 and g.saga.witness.Tail203.live(g.saga):return g.saga.witness.Tail203.route(self)
	if active and region==7 and g.saga.witness.Murash202.live(g.saga):return g.saga.witness.Murash202.route(self)
	if active and region==7 and g.saga.witness.Wing201.live(g.saga):return g.saga.witness.Wing201.route(self)
	if active and region==17:
		for job in g.saga.witness.VALLEY_JOBS:
			if job.live(g.saga):return job.route(self)
	if w.active and _district_gate():return "door"
	if w.active and (g.saga.witness.Gate200.live(g.saga) or (g.saga.witness.Pass199.live(g.saga) and g.saga.tracing)):return "door"
	if active and region==35:
		for job in g.saga.witness.STATUE_JOBS:
			if job.live(g.saga):return job.route(self)
	if active and region==25:
		for job in g.saga.witness.FROST_JOBS:
			if job.live(g.saga):return job.route(self)
	if region==31:
		for job in g.saga.witness.SOUTH_JOBS:
			if job.live(g.saga):return job.route(self)
	if region==22 and g.saga.witness.Pledge180.live(g.saga):return g.saga.witness.Pledge180.route(self)
	if region in [7,16,21,22]:
		for job in [g.saga.witness.Frame180,g.saga.witness.Durin181,g.saga.witness.Debt182,g.saga.witness.Nata177,g.saga.witness.Ray178,g.saga.witness.Call179,g.saga.witness.Star174,g.saga.witness.Crew175,g.saga.witness.Dispatch171,g.saga.witness.Cloak172,g.saga.witness.Rescue173,g.saga.witness.Strand170,g.saga.witness.Kitchen168,g.saga.witness.Bell169,g.saga.witness.Shoring167,g.saga.witness.Ward164,g.saga.witness.Hearth165,g.saga.witness.Choir166]:
			var errand:String=job.route(self)
			if errand!="":return errand
	var paw_order:String=g.saga.witness.Paw.route(self)
	if paw_order!="":return paw_order
	var line162:String=g.saga.witness.Leash.route(self)
	if line162!="":return line162
	var pane:String=g.saga.witness.Glass163.route(self)
	if pane!="":return pane
	var brooch:String=g.saga.witness.Pin.route(self)
	if brooch!="":return brooch
	var stain:String=g.saga.witness.Acid.route(self)
	if stain!="":return stain
	var cable:String=g.saga.fittings.Winch.route(self)
	if cable!="":return cable
	var basket:String=g.saga.witness.Cradle160.route(self)
	if basket!="":return basket
	var smith_order:String=g.saga.witness.Smith.route(self)
	if smith_order!="":return smith_order
	var sluice_order:String=g.saga.witness.Sluice.route(self)
	if sluice_order!="":return sluice_order
	var manifest_order:String=g.saga.witness.Manifest.route(self)
	if manifest_order!="":return manifest_order
	var trade_order:String=g.saga.witness.Trade.route(self)
	if trade_order!="":return trade_order
	var sediment_order:String=g.saga.witness.Sediment.route(self)
	if sediment_order!="":return sediment_order
	var scent_order:String=g.saga.witness.Scent.route(self)
	if scent_order!="":return scent_order
	var lower_order:String=g.saga.witness.Lower.route(self)
	if lower_order!="":return lower_order
	var copper_order:String=g.saga.witness.Copper.route(self)
	if copper_order!="":return copper_order
	var ring_order:String=g.saga.witness.Ring.route(self)
	if ring_order!="":return ring_order
	var relief:String=g.saga.witness.Relief.route(self)
	if relief!="":return relief
	var flash:String=g.saga.witness.Flash.route(self)
	if flash!="":return flash
	var today:String=g.saga.witness.Chrono.route(self)
	if today!="":return today
	var yesterday:String=g.saga.witness.Yesterday.route(self)
	if yesterday!="":return yesterday
	if active and kind=="city" and region==13 and g.saga.witness.Hearth132.trace(g.saga):
		for key in g.saga.witness.Hearth132.STANDS:
			if sites.has(key) and sites[key].mark==0:return key
	if active and kind=="city" and region==12 and g.saga.witness.Edge.live(g.saga):
		if g.saga.witness.Edge.found(g.saga):return "landmark"
		return g.saga.witness.Edge.SITES[0]
	if active and kind=="city" and region==31 and g.saga.witness.Shadow127.live(g.saga):
		for key in g.saga.witness.Shadow127.POSTS:
			if sites.has(key) and sites[key].stage==0:return key
	if active and kind=="city" and region==0 and g.saga.witness.Breach114.tracing(g.saga):return g.saga.witness.Breach114.guide(self)
	if active and kind=="castle" and region==30 and g.saga.witness.Mirror109.live(g.saga):return g.saga.witness.Mirror109.next(self)
	if active and kind=="castle" and region==33 and g.saga.witness.Price.live(g.saga):return g.saga.witness.Price.next(self)
	if active and kind=="city" and region==18 and g.saga.plaza.Border103.live(g.saga):
		for key in g.saga.plaza.Border103.SITES:
			if sites.has(key) and sites[key].state==0:return key
	if active and kind=="city" and region==30 and g.saga.plaza.Gates102.live(g.saga):
		for key in g.saga.plaza.Gates102.SITES:
			if sites.has(key) and sites[key].state==0:return key
	if active and kind=="city" and region==17 and g.saga.witness.Pledge100.live(g.saga) and g.saga.promise(100)==0:
		return g.saga.witness.Pledge100.GUIDE
	if active and kind=="dungeon" and region==17 and level==0 and not vault and not annex and g.saga.witness.Arch100.live(g.saga):
		return g.saga.witness.Arch100.route(self)
	if active and kind=="city" and region==17 and g.saga.witness.Arch100.tracing(g.saga):
		for key in g.saga.witness.Arch100.VIEWS:
			if sites.has(key) and sites[key].state==0:return key
	if g.saga.witness.Courier98.tracing(g.saga):
		if active and kind=="city" and region==17:return g.saga.witness.Courier98.route(self)
		if w.active:return "door"
		return "gate" if g.in_city else "exit"
	if g.saga.plaza.Formation81.tracing(g.saga):
		if active and kind=="city" and region==35:return g.saga.plaza.Formation81.route(g.saga)
		if w.active:return "door"
		return "gate" if g.in_city else "exit"
	if g.saga.witness.Wedge96.tracing(g.saga):
		if active and kind=="city" and region==15:return g.saga.witness.Wedge96.trace_site(self)
		if w.active:return "door"
		return "gate" if g.in_city else "exit"
	if g.saga.current() in [51,64] and g.saga.field.playing(g.saga):return g.saga.field.assay.route(self)
	if g.saga.current()==48 and g.saga.field.playing(g.saga):return g.saga.field.keep.route(self)
	if g.saga.current() in [44,45] and g.saga.field.playing(g.saga):return g.saga.field.fang.route(self)
	if g.saga.current() in [38,39] and g.saga.field.playing(g.saga):return g.saga.field.silver.route(self)
	if g.saga.current()==47 and g.saga.field.playing(g.saga):return g.saga.field.promise47.route(self)
	if g.saga.current() in [42,43] and g.saga.field.playing(g.saga):return g.saga.field.claw.route(self)
	if g.saga.current() in [33,34] and g.saga.field.playing(g.saga):return g.saga.field.drop.route(self)
	if g.saga.current()==30 and g.saga.field.playing(g.saga):return g.saga.field.cats.route(self)
	if g.saga.current()==36 and g.saga.field.playing(g.saga):return g.saga.field.wardrobe.route(self)
	if g.saga.current() in [49,50] and g.saga.field.playing(g.saga):return g.saga.field.makaria.route(self)
	if g.saga.current()==54 and g.saga.field.playing(g.saga):return g.saga.field.lena.route(self)
	if g.saga.current()==59 and g.saga.field.playing(g.saga):return g.saga.field.loom.route(self)
	if g.saga.current()==65 and g.saga.field.playing(g.saga):return g.saga.field.sap.route(self)
	if g.saga.current()==62 and g.saga.field.playing(g.saga):return g.saga.field.blade.route(self)
	if g.saga.current()==61 and g.saga.field.playing(g.saga):return g.saga.field.needle.route(self)
	if g.saga.current()==55 and g.saga.field.playing(g.saga):return g.saga.field.heart.route(self)
	if g.saga.current()==56 and g.saga.field.playing(g.saga):return g.saga.field.wing.route(self)
	if g.saga.current()==57 and g.saga.field.playing(g.saga):return g.saga.field.doc.route(self)
	if g.saga.current()==60 and g.saga.field.playing(g.saga):return g.saga.field.silk.route(self)
	if g.saga.current()==63 and g.saga.field.playing(g.saga):return g.saga.field.satchel.route(self)
	if g.saga.current()==66 and g.saga.field.playing(g.saga):return g.saga.field.agate.route(self)
	if g.saga.current()==46 and g.saga.field.playing(g.saga):return g.saga.field.lun.route(self)
	if g.saga.current()==31 and g.saga.field.playing(g.saga):return g.saga.field.dome.route(self)
	if g.saga.current()==28 and g.saga.field.playing(g.saga):return g.saga.field.ribbon.route(self)
	if g.saga.current()==25 and g.saga.field.playing(g.saga):return g.saga.field.lilim.route(self)
	if g.saga.current()==23 and g.saga.field.playing(g.saga):return g.saga.field.chair.route(self)
	if active and kind=="city" and region==32 and g.saga.witness.Garden93.live(g.saga):
		for key in g.saga.witness.Garden93.SITES:
			if sites.has(key) and sites[key].stage==0:return key
	if active and kind=="city" and region==10 and g.saga.witness.Heart89.tracing(g.saga):
		for key in g.saga.witness.Heart89.CLOTH_SITES:
			if sites.has(key) and sites[key].state==0:return key
	if active and kind=="dungeon" and region==10 and g.saga.witness.Heart89.open(g.saga):
		for key in g.saga.witness.Heart89.SITES:
			if sites.has(key) and sites[key].state==0:return key
	if active and kind=="city" and region==3 and g.saga.plaza.Portico87.live(g.saga):
		for key in g.saga.plaza.Portico87.SITES:
			if sites.has(key) and sites[key].state==0:return key
	if active and kind=="city" and region==10 and g.saga.plaza.Clay86.tracing(g.saga):return g.saga.plaza.Clay86.REPAIR
	if active and kind=="city" and region==10 and g.saga.plaza.Clay86.live(g.saga):
		var clay_target:String=g.saga.plaza.Clay86.route(self)
		if clay_target!="":return clay_target
	if active and kind=="city" and region==35 and g.saga.witness.Palms80.tracing(g.saga):
		for key in g.saga.witness.Palms80.TOOLS:
			if sites.has(key) and not sites[key].seen:return key
		return "landmark"
	if active and kind=="city" and region==35 and g.saga.plaza.Formation81.live(g.saga):
		var formation=g.saga.plaza.Formation81
		for key in formation.SITES:
			if sites.has(key) and sites[key].stage==0:return key
	if active and kind=="city" and region==7 and g.saga.plaza.Landing.active(g.saga):
		for key in g.saga.plaza.Landing.SITES:
			if sites.has(key) and not sites[key].phase:return key
	if active and kind=="city" and region==7 and g.saga.plaza.Portal70.has_plan(g.saga):
		if sites.has(g.saga.plaza.Portal70.SITES[0]):return g.saga.plaza.Portal70.SITES[0]
	if active and kind=="city" and region==14 and g.saga.witness.Tally110.active(g.saga):return g.saga.witness.Tally110.directions(self)
	var pillar149:String=g.saga.witness.Pillar.route(self)
	if pillar149!="":return pillar149
	var lock148:String=g.saga.witness.Lock148.route(self)
	if lock148!="":return lock148
	var jade143:String=g.saga.witness.Jade.route(self)
	if jade143!="":return jade143
	var reserve144:String=g.saga.witness.Reserve.route(self)
	if reserve144!="":return reserve144
	var chain:String=g.saga.witness.Order133.route(self)
	if chain!="":return chain
	var tremor:String=g.saga.witness.Echo130.route(self)
	if tremor!="":return tremor
	var glass:String=g.saga.witness.Glass119.route(self)
	if glass!="":return glass
	var talk:String=g.saga.accounts.route(self)
	if talk!="":return talk
	if active and region==7 and kind=="city" and g.saga.plaza.Arena71.applies(g.saga):
		return g.saga.plaza.Arena71.WHISTLE if not g.saga.witness.progress.has(g.saga.plaza.Arena71.RESCUE) else "exit"
	var fit:String=g.saga.fittings.route(self)
	if fit!="":return fit
	if g.saga.witness.Cordon.live(g.saga) and active and region==0 and not annex:
		var dest:String=g.saga.witness.Cordon.route(g.saga.witness)
		if kind=="city" and dest!="city":return dest
		if kind!="city" and kind!=dest:return "exit"
	if active and g.saga.witness.Bagh77.surveying(g.saga) and region==13 and kind=="dungeon" and level==0:
		var survey:String=g.saga.witness.Bagh77.route(self)
		if survey!="":return survey
	if active and sites.has(g.saga.witness.Mirror75.PASSAGE) and g.saga.witness.applies(g.saga,self):return g.saga.witness.Mirror75.PASSAGE
	if active and sites.has("witness34") and g.saga.witness.applies(g.saga,self):
		var palms=g.saga.witness.Palms80
		if kind=="city" and region==palms.REGION and palms.live(g.saga):
			for key in palms.SITES:
				if sites.has(key) and not sites[key].seen:return key
		var parcel=g.saga.witness.Parcel79
		if kind=="market" and region==parcel.REGION and parcel.working(g.saga):
			for key in parcel.STALLS:
				if sites.has(key) and not sites[key].served:return key
		return "witness34"
	if g.saga.current()==22 and g.saga.field.playing(g.saga):return g.saga.field.older.route(self)
	if g.saga.current()==18 and g.saga.field.playing(g.saga):return g.saga.field.ruata.route(self)
	if g.saga.current()==17 and g.saga.field.playing(g.saga):return g.saga.field.watch.route(self)
	if g.saga.current()==16 and g.saga.field.playing(g.saga):return g.saga.field.cup.route(self)
	if g.saga.current()==15 and g.saga.field.playing(g.saga):return g.saga.field.clasp.route(self)
	if g.saga.current()==14 and g.saga.field.playing(g.saga):return g.saga.field.roar.route(self)
	if g.saga.current()==9 and g.saga.field.playing(g.saga):return g.saga.field.gunar.route(self)
	if g.saga.current() in [5,6] and g.saga.field.playing(g.saga):
		return g.saga.field.grym.route(self)
	if active and g.saga.current() in [1,2] and g.saga.field.playing(g.saga):
		return g.saga.field.lait.route_key(self)
	if (g.saga.current() in [8,10,11,13,24,27,37,40,41] or (g.saga.current()==12 and g.saga.field.taali.string_taken) or g.saga.current() in g.saga.field.Briar.IDS) and g.saga.field.playing(g.saga):
		if w.active:return "forest34"
		if active and kind!="siege":return "backdoor" if annex else "exit"
	if g.in_city:return "quarter" if i==0 and event not in FIELD_GOALS else "gate"
	if w.active:
		if event in FIELD_GOALS:return event
		return "depth" if event in CAVE_GOALS else "door"
	if not active:return ""
	if kind=="siege":return "battle"
	if annex:return "backdoor"
	if region!=i or vault or event in FIELD_GOALS:return "exit"
	if kind=="city":
		match event:
			"meet","siege":return "companion"
			"room":return detail
			"landmark":return "landmark"
		if event in CAVE_GOALS:return "dungeon"
	if kind=="dungeon":
		if event=="boss" and sites.has(g.saga.witness.Clutch78.SITE) and g.saga.witness.Clutch78.available(self):return g.saga.witness.Clutch78.SITE
		if event=="boss":
			var ring:String=g.saga.witness.Ring118.route(self)
			if ring!="":return ring
		if event=="boss" and g.saga.witness.Bear129.live(g.saga) and sites.has(g.saga.witness.Bear129.SITE):return g.saga.witness.Bear129.SITE
		if event=="boss" and sites.has("down"):return "down"
		if event in ["boss","chest","secret"] and (level==0 or event=="boss") and not done(event):return event
	return "exit"

func saga_site()->String:
	var s=g.saga
	return _saga_site(s.goal()[0],s.goal()[1],s.detail())

func saga_label()->String:
	if w.active and g.saga.witness.Loom.live(g.saga):return "Идти к паутине"
	if w.active and g.saga.witness.Pier204.live(g.saga) and g.saga.tracing:return "Под стены Фронтира"
	if w.active and g.saga.witness.Tail203.live(g.saga) and not g.saga.tracing:return "К хвосту обоза"
	if w.active and g.saga.witness.Wing201.live(g.saga) and not g.saga.tracing:return "К обломкам ладьи"
	if w.active and g.saga.witness.Trail192.live(g.saga) and not g.saga.tracing:return "К следам Стаса"
	if w.active and g.saga.witness.Snow186.live(g.saga) and not g.saga.tracing:return "К следам у дозора"
	if w.active and g.saga.witness.Unicorn188.live(g.saga) and g.saga.tracing:return "К коням Безумцев"
	if w.active and g.saga.witness.Ray178.live(g.saga) and not g.saga.tracing:return "К сигнальному парусу"
	if w.active and g.saga.witness.Sand176.live(g.saga):return "К западному настилу"
	if w.active and g.saga.witness.Tide170.live(g.saga):return "К кромке моря"
	if w.active and g.saga.witness.Flood169.live(g.saga):return "К месту наводнения"
	if w.active and g.saga.witness.Foam.live(g.saga):return "К белой пене"
	if w.active and g.saga.witness.Snare.live(g.saga):return "К силкам за стеной"
	if w.active and g.saga.witness.Trail154.live(g.saga):return "К следам на террасе"
	if w.active and g.saga.witness.Sprout.live(g.saga):return "К грядке у стен"
	if w.active and g.saga.witness.Tackle.tracing(g.saga):return "К лестнице Шо"
	if w.active and g.saga.witness.Slope.tracing(g.saga):return "Идти к откосу"
	match saga_site():
		"forest34":return "Идти к цели"
		"quarter":return "Показать вход в кварталы"
		"gate","door":return "Идти к воротам"
		"exit","backdoor":return "Идти к выходу"
		"depth","dungeon","down":return "Идти к спуску"
		"companion":return "Идти на встречу"
		"kill":return "Выйти на след"
		"gather":return "Искать сырьё"
		"battle","":return "К игре"
	return "Идти к цели"

func saga_hint()->String:
	var key:=saga_site()
	if w.active and ((g.saga.witness.Pier204.live(g.saga) and g.saga.tracing) or (g.saga.witness.Tail203.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Wing201.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Trail192.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Snow186.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Unicorn188.live(g.saga) and g.saga.tracing) or (g.saga.witness.Ray178.live(g.saga) and not g.saga.tracing) or g.saga.witness.Sand176.live(g.saga) or g.saga.witness.Tide170.live(g.saga) or g.saga.witness.Flood169.live(g.saga) or g.saga.witness.Foam.live(g.saga) or g.saga.witness.Snare.live(g.saga) or g.saga.witness.Trail154.live(g.saga) or g.saga.witness.Sprout.live(g.saga) or g.saga.witness.Tackle.tracing(g.saga) or g.saga.witness.Slope.tracing(g.saga) or g.saga.witness.Loom.live(g.saga) or g.saga.witness.Quiver.live(g.saga)):return g.saga.instructions()
	match key:
		"forest34":return g.saga.where()+" · за стенами поселения."
		"quarter":return "Нажми «Кварталы города» справа."
		"gate":return "У восточных ворот выбери «Открытый мир»."
		"door":return "Войди в ворота города · "+g.saga.where()
		"depth":return "Войди в подземелье · "+g.saga.where()
		"companion":return "Поговори на площади · "+g.saga.speaker()
		"battle":return "Заверши сражение."
		"kill","gather":
			if not _in_field(g.saga.goal()[1]):return "Доберись до области и продолжи путь · "+g.saga.where()
			return "Ищи отряд за стенами." if key=="kill" else "Собери сырьё за стенами."
		"":return "Заверши вылазку и вернись в город."
	if not sites.has(key):return "Осмотри план местности."
	if key=="boss":return "Победи хранителя на этом этаже."
	var action:="Нажми рядом" if near(key) else "Подойди и нажми"
	return action+" · "+sites[key].title

func _in_field(i:int)->bool:
	return w.active and w.region(w.pos())==i and w.pos().distance_to(w.center(i))<52.

func _field_key()->Vector3i:
	var s=g.saga
	return Vector3i(s.current(),int(s.tracing),s.count)

func _live_resource()->bool:
	return w.objs.has(_field_resource) and w.available(w.objs[_field_resource])

# Run at the world's normal interaction scan rate, never while drawing the
# map. A player using the stick gets the same encounters as a guided walk.
# A different pinned job neither deploys this party nor changes its path.
func scout_saga(force:=false):
	var s=g.saga
	if s.plaza.Formation81.tracing(s) or s.witness.Wedge96.tracing(s) or s.witness.Courier98.tracing(s):return
	if s.fittings.Exit117.live(s):
		if g.page=="" and g.hp>0. and _in_field(s.fittings.Exit117.REGION) and g.tracker.active()==g.tracker.Pin.SAGA:s.fittings.Exit117.deploy(s)
		return
	if s.fittings.Nerve106.live(s):
		if g.page=="" and g.hp>0. and _in_field(30) and g.tracker.active()==g.tracker.Pin.SAGA:s.fittings.Nerve106.deploy(s)
		return
	if s.fittings.Spiral104.live(s):
		if g.page=="" and g.hp>0. and _in_field(30) and g.tracker.active()==g.tracker.Pin.SAGA:s.fittings.Spiral104.deploy(s)
		return
	if s.fittings.Orcus95.live(s):
		if g.page=="" and g.hp>0. and _in_field(17) and g.tracker.active()==g.tracker.Pin.SAGA:s.fittings.Orcus95.deploy(s)
		return
	if s.witness.Bell88.hunt(s):
		if g.page=="" and g.hp>0. and _in_field(3) and g.tracker.active()==g.tracker.Pin.SAGA:s.witness.Bell88.patrol(s)
		return
	if s.plaza.Arena71.applies(s):
		if g.page=="" and g.hp>0:s.plaza.Arena71.step_out(s)
		return
	if s.witness.Evac238.live(s) and s.tracing and s.witness.Evac238.stage(s,953)>=2:return
	if s.witness.Last239.live(s) and not s.tracing and s.witness.Last239.stage(s)>=3:return
	if s.witness.Lash234.live(s) and not s.tracing and s.witness.Lash234.stage(s)>=2:return
	if _district_gate() or s.witness.Pass199.live(s) or s.witness.Gate200.live(s):return
	if (s.witness.Pier204.live(s) and s.tracing) or (s.witness.Tail203.live(s) and not s.tracing) or (s.witness.Wing201.live(s) and not s.tracing) or (s.witness.Trail192.live(s) and not s.tracing) or (s.witness.Snow186.live(s) and not s.tracing) or (s.witness.Unicorn188.live(s) and s.tracing) or (s.witness.Ray178.live(s) and not s.tracing) or s.witness.Sand176.live(s) or s.witness.Tide170.live(s) or s.witness.Flood169.live(s) or s.witness.Foam.live(s) or s.witness.Snare.live(s) or s.witness.Trail154.live(s) or s.witness.Sprout.live(s) or s.witness.Tackle.tracing(s) or s.witness.Slope.tracing(s) or s.witness.Loom.live(s) or s.witness.Quiver.live(s) or s.field.playing(s) or s.witness.Well84.live(s) or s.witness.Rain85.tracing(s) or s.witness.Mirror75.ash(s) or s.witness.Stamp90.live(s) or s.witness.Span99.live(s) or s.witness.Vein128.live(s) or s.witness.Bear129.bees(s):return
	if not s.active or s.finished() or s.receipt or s.ready():return
	if g.tracker.active()!=g.tracker.Pin.SAGA or g.page!="" or g.hp<=0:return
	var task:Array=s.goal()
	if task[0] not in FIELD_GOALS or not _in_field(task[1]) or w.danger():return
	var step:=_field_key()
	if _field_step!=step:
		_field_step=step
		_field_resource=""
		_field_point=Vector2.INF
		_field_search=Vector2.INF
	if task[0]=="kill":
		if force or not _field_point.is_finite():_field_point=_patrol(task[1])
		return
	if not force:
		if _live_resource():return
		if _field_resource.is_empty() and w.pos().distance_squared_to(_field_search)<36.:return
	_field_search=w.pos()
	var deposit:Dictionary=g.assist.gather_point(task[1])
	_field_resource=deposit.get("key","")
	_field_point=deposit.get("pos",Vector2.INF)

func saga_world_point():
	var s=g.saga
	if s.field.playing(s):return s.field.target(s)
	if s.finished() or s.receipt or s.ready():return null
	if s.witness.Bear129.bees(s):return w.center(13)+s.witness.Bear129.OFFSETS[s.witness.Bear129.next_hive(s)]
	if _district_gate():return w.center(s.goal()[1])+DOOR
	if s.witness.Gate200.live(s) or (s.witness.Pass199.live(s) and s.tracing):return w.center(17)+DOOR
	if s.witness.Pier204.live(s) and s.tracing:return s.witness.Pier204.target(w)
	if s.witness.Evac238.live(s) and s.tracing:return s.witness.Evac238.target(w)
	if s.witness.Last239.live(s) and not s.tracing:return s.witness.Last239.target(w)
	if s.witness.Lash234.live(s) and not s.tracing:return s.witness.Lash234.target(w)
	if s.witness.Tail203.live(s) and not s.tracing:return s.witness.Tail203.target(w)
	if s.witness.Wing201.live(s) and not s.tracing:return s.witness.Wing201.target(w)
	if s.witness.Trail192.live(s) and not s.tracing:return s.witness.Trail192.target(w)
	if s.witness.Snow186.live(s) and not s.tracing:return s.witness.Snow186.target(w)
	if s.witness.Unicorn188.live(s) and s.tracing:return s.witness.Unicorn188.target(w)
	if s.witness.Ray178.live(s) and not s.tracing:return s.witness.Ray178.target(w)
	if s.witness.Sand176.live(s):return s.witness.Sand176.target(w)
	if s.witness.Tide170.live(s):return s.witness.Tide170.target(w)
	if s.witness.Flood169.live(s):return s.witness.Flood169.target(w)
	if s.witness.Foam.live(s):return s.witness.Foam.target(w)
	if s.witness.Snare.live(s):return s.witness.Snare.target(w)
	if s.witness.Trail154.live(s):return s.witness.Trail154.target(w)
	if s.witness.Sprout.live(s):return s.witness.Sprout.target(w)
	if s.witness.Tackle.tracing(s):return s.witness.Tackle.target(w)
	if s.witness.Slope.tracing(s):return s.witness.Slope.target(w)
	if s.witness.Loom.live(s):return s.witness.Loom.target(w)
	if s.witness.Quiver.live(s):return s.witness.Quiver.target(w)
	if s.witness.Vein128.live(s):return w.center(13)+s.witness.Vein128.POSITIONS[s.witness.Vein128.next(s)]
	if s.witness.Span99.live(s):return w.center(17)+s.witness.Span99.POSITIONS[s.witness.Span99.first(s)]
	if s.witness.Stamp90.live(s):
		var slot:int=s.witness.Stamp90.route(s)
		return w.center(12)+s.witness.Stamp90.OFFSETS[slot]
	if s.witness.Mirror75.ash(s):
		var key:String=s.witness.Mirror75.find_sample(s)
		if w.objs.has(key):return w.objs[key].pos
		return w.center(13)+Vector2(0.,15.)
	if s.plaza.Formation81.tracing(s):return w.center(35)+DOOR
	if s.witness.Wedge96.tracing(s):return w.center(15)+DOOR
	if s.witness.Courier98.tracing(s):return w.center(17)+DOOR
	if s.fittings.Exit117.live(s):return s.fittings.Exit117.anchor(w,s.fittings.Exit117.side(s))
	if s.fittings.Nerve106.live(s):return s.fittings.Nerve106.anchor(w,s.fittings.Nerve106.hand(s))
	if s.fittings.Spiral104.live(s):return s.fittings.Spiral104.anchor(w,s.fittings.Spiral104.side(s))
	if s.fittings.Orcus95.live(s):return s.fittings.Orcus95.anchor(w,s.fittings.Orcus95.district(s))
	if s.witness.Bell88.hunt(s):return s.witness.Bell88.approach(w,s.witness.Bell88.side(s))
	if s.witness.Well84.live(s):
		var key:String=s.witness.Well84.next(s)
		if w.objs.has(key):return w.objs[key].pos
		return w.center(s.witness.Well84.REGION)+Vector2(0.,14.)
	if s.plaza.Arena71.applies(s):
		if s.witness.progress.get(s.plaza.Arena71.RESCUE,0)>0:return s.plaza.Arena71.approach(s)
		return w.center(7)+DOOR
	if s.witness.Rain85.tracing(s):
		var key:String=s.witness.Rain85.next_mat(s)
		if w.objs.has(key):return w.objs[key].pos
		return w.center(s.witness.Rain85.REGION)+Vector2(0.,14.)
	var event:String=s.goal()[0]
	var i:int=s.goal()[1]
	var center:Vector2=w.center(i)
	if event in FIELD_GOALS:
		if _field_step==_field_key() and _field_point.is_finite() and _in_field(i):
			if event=="kill" or _live_resource():return _field_point
		return center+w.START
	return center+(DEPTH if event in CAVE_GOALS else DOOR)

func route(event:String,i:int,detail:String):
	if i<0 or i>=w.count() or not g.saga.targets(event,i) or g.saga.detail()!=detail:return
	g.panel("")
	if g.siege.active or (hostile() and danger()) or (w.active and w.danger()):
		g.note("Заверши бой, чтобы отправиться в путь")
		return
	var key:=_saga_site(event,i,detail)
	g.note(saga_hint(),3.)
	if g.in_city:
		g.town.stop()
		if key=="gate":g.town.visit("gate")
	elif active:
		if sites.has(key):
			if key=="boss":_approach(key)
			else:walk(sites[key].pos)
	elif w.active:
		if g.saga.plaza.Arena71.walk_out(g.saga):return
		if key=="forest34" or (g.saga.current() in [5,6,15,16,17,18,22,25] and g.saga.field.playing(g.saga)):
			w.navigate(saga_world_point(),true)
			return
		scout_saga(true)
		w.navigate(saga_world_point(),true)
		if _district_gate() or g.saga.witness.Pass199.live(g.saga) or g.saga.witness.Gate200.live(g.saga):return
		# The route is guidance only. The player chooses which bank to secure.
		if (g.saga.witness.Pier204.live(g.saga) and g.saga.tracing) or (g.saga.witness.Tail203.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Wing201.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Trail192.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Snow186.live(g.saga) and not g.saga.tracing) or (g.saga.witness.Unicorn188.live(g.saga) and g.saga.tracing) or (g.saga.witness.Ray178.live(g.saga) and not g.saga.tracing) or g.saga.witness.Sand176.live(g.saga) or g.saga.witness.Tide170.live(g.saga) or g.saga.witness.Flood169.live(g.saga) or g.saga.witness.Foam.live(g.saga) or g.saga.witness.Snare.live(g.saga) or g.saga.witness.Trail154.live(g.saga) or g.saga.witness.Sprout.live(g.saga) or g.saga.witness.Tackle.tracing(g.saga) or g.saga.witness.Slope.tracing(g.saga):return
		if event=="gather" and _in_field(i):
			if g.saga.witness.Well84.live(g.saga):
				var target:String=g.saga.witness.Well84.next(g.saga)
				if w.objs.has(target):w.auto_interact=target
			elif g.saga.witness.Bear129.bees(g.saga):
				var target:String=g.saga.witness.Bear129.HIVES[g.saga.witness.Bear129.next_hive(g.saga)]
				if w.objs.has(target):w.auto_interact=target
			elif g.saga.witness.Vein128.live(g.saga):
				var target:String=g.saga.witness.Vein128.SITES[g.saga.witness.Vein128.next(g.saga)]
				if w.objs.has(target):w.auto_interact=target
			elif g.saga.witness.Span99.live(g.saga):
				var target:String=g.saga.witness.Span99.SITES[g.saga.witness.Span99.first(g.saga)]
				if w.objs.has(target):w.auto_interact=target
			elif g.saga.witness.Stamp90.live(g.saga):
				# Never commit the player's choice of tool or delivery on arrival.
				w.auto_interact=""
			elif g.saga.witness.Mirror75.ash(g.saga):
				var target:String=g.saga.witness.Mirror75.find_sample(g.saga)
				if w.objs.has(target):w.auto_interact=target
			elif g.saga.witness.Rain85.tracing(g.saga):
				var target:String=g.saga.witness.Rain85.next_mat(g.saga)
				if w.objs.has(target):w.auto_interact=target
			elif _live_resource():w.auto_interact=_field_resource
			else:g.note("Рядом нет сырья. Осмотри окрестности города.")

func _menu(view:String):
	stop()
	w.stop_walk()
	guide=view
	sheet=0
	g.panel("district")
func back():
	if annex and guide in ["picking","hinges"]:_menu("lockbox")
	elif guide=="restart":_menu("sites")
	else:g.panel("")

func command(cmd:String)->bool:
	if not g.has_save:return false
	if active and kind=="belfry" and g.page=="district":
		if guide=="bell29" and cmd.begins_with("bell29:"):
			bell.command(self,cmd.trim_prefix("bell29:"))
			return true
		if cmd in ["guide_world","guide_replay","guide_reset"]:return true
	if cmd=="continue" and saved and g.page=="title":
		enter(region,kind,level,"",true,vault,annex)
		return true
	if cmd=="world_open" and g.page=="title":saved=false
	if g.siege.active and cmd in ["home","title"] and g.page=="pause":
		withdraw_to_title=cmd=="title"
		_menu("retreat")
		return true
	if cmd=="title" and active:g.save_game()
	if cmd=="home" and active and g.page in ["dead","pause"]:saved=false
	if cmd=="retry" and active and g.page=="dead":
		enter(region,kind,level,"",false,vault,annex)
		return true
	if active and kind=="dungeon" and chamber.snares:
		if g.page=="" and cmd.begins_with("snare34_"):
			chamber.snares.open(self,cmd)
			return true
		if g.page=="district" and guide=="sites" and cmd=="guide_snare34":
			chamber.snares.approach(self)
			return true
		if g.page=="district" and guide=="snare34" and cmd.begins_with("catch34_"):
			chamber.snares.command(self,cmd)
			return true
	if g.page=="":
		match cmd:
			"saga_open_hint":g.saga.open()
			"quarter","quarter_hud":
				if g.in_city:enter(0,"city")
			"guide_open":_menu("sites" if active else "world")
			"order_open":g.life.open("log",area())
			"vault_step":lead()
			"nearby":
				if active:
					var key:=nearest()
					if sealed(key):_approach(key)
					else:use(key)
			_:
				if active and cmd.begins_with("walk:"):_approach(cmd.substr(5))
				else:return false
		return true
	if g.page!="district":return false
	if cmd.begins_with("talk34_"):
		g.saga.accounts.choose(self,cmd.trim_prefix("talk34_"))
		return true
	if annex and (cmd.begins_with("cache_") or cmd=="chronos_begin"):
		chamber.command(self,cmd)
		return true
	match cmd:
		"guide_back":back()
		"guide_retreat":
			if guide=="retreat" and g.siege.active:
				g.finish_siege(false)
				if withdraw_to_title:g.command.call_deferred("title")
		"guide_council":g.politics.open()
		"guide_heroes":g.castbook.open(visitor if kind=="city" and active and visitor!="" else "Лаит")
		"guide_prev":sheet=maxi(0,sheet-1)
		"guide_next":sheet+=1
		"guide_replay":
			if active and kind=="dungeon" and not vault and not annex and not danger():_menu("restart")
		"guide_reset":
			if guide=="restart" and active and kind=="dungeon" and not vault and not annex and not danger():
				layouts[region]=next_layout()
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
		"guide_siege":
			if siege_briefing():
				if g.saga.witness.Relief.live(g.saga):g.saga.witness.Relief.begin(self)
				else:g.start_siege(region,g.saga.detail()=="defend")
		"guide_personal":g.residents.journal()
		"guide_log":g.life.open("log",area())
		"guide_stable":
			g.panel("")
			g.stable.open()
		"guide_gear":
			g.panel("")
			g.command("gear_open")
		"guide_vault":
			if w.active:
				var i:=area()
				g.panel("")
				w.navigate(w.center(i)+DEPTH+Vector2(0,4.3))
				w.auto_interact="vault"+str(i)
			elif active and kind=="city":enter_vault(region)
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
