extends RefCounted

var g
var saltworks=preload("res://belfry29/saltworks.gd").new()
var wander=preload("res://wander28/wander.gd").new()
var active:=false
var gates=preload("res://journey/gates.gd").new()
var data=preload("res://wild/geo.gd").new()
var sea=preload("res://wild/water.gd").new()
var climate=preload("res://wild/climate.gd").new()
var atlas=preload("res://wild/atlas.gd").new()
var places=preload("res://wild/places.gd").new()
var scenery=preload("res://wild/scenery.gd").new()
var tales=preload("res://wild/tales.gd").new()
var packs=preload("res://wild/packs.gd").new()
var harvest=preload("res://harvest/gather.gd").new()
var trade=preload("res://wild/caravan.gd").new()
var root:Node3D
var chunks:={}
var objs:={}
var sites:={}
var pending:=[]
var last_cell:=Vector2i(-200,-200)
var known:={}
var depleted:={}
var travel_time:=0.
var saved:=false
var loc:=Vector2(0,5)
var marker:=0
var waypoint=null
var travel_target=null
var guarded_route:=false
var auto_interact:=""
var track=[]
var track_i:=0
var track_age:=0.
var last_route:=Vector2.ZERO
var stuck:=0.
var focus:=""
var site_id:=0
var live_revision:=-1
var save_age:=0.
var since_scan:=0.
var marker_style:={}
var last_quest:=0.
var last_hp:=1.
var last_mp:=1.
var remaining:=3
var last_area:=-1
var hold:=0.
var sprint:=false
var return_page:=""
var normal_range:=2.25
var last_gate:=false
const Deposits=preload("res://wild/deposits.gd")
const CELL=48.
const START=Vector2(0,5)
const Npc=preload("res://folk/npc.gd")
const SERVICES=["workshop","market","inn","city","legacy"]
const DIST=2.65
const SERVICE=["Верстак","Рынок","Трактир","В Ясный город","Старая тропа"]
const REST=["Гостиница","Постоялый двор","Палатка лекаря","Лазарет"]
const RESPAWN=[220.,175.,180.,145.,305.,365.]
const SEED=89763
const SALVAGE_TIME=300.

func setup(game):
	g=game
	for item in [tales,packs,atlas,trade,harvest,wander]:
		item.w=self
		item.g=g
	scenery.biome_at=func(p:Vector2):return biome(region(p))
	scenery.is_land=data.land
	for s in tales.sites():
		var key:=cell(s.pos)
		if not sites.has(key):sites[key]=[]
		sites[key].append(s)
	fresh()
func fresh():
	saved=false
	loc=START
	known={0:true}
	last_area=-1
	depleted.clear()
	waypoint=null
	marker=0
	travel_time=0.
	last_hp=1.
	last_mp=1.
	remaining=3
	for m in [packs,tales,trade,harvest,wander]:m.fresh()

func count()->int:return data.NAMES.size()
func center(i:int)->Vector2:return data.center(i)
func level(i:int)->int:return data.LEVELS[i]
func tier(i:int)->int:return preload("res://progression/growth.gd").tier(level(i))
func biome(i:int)->int:return data.BIOMES[i]
func region(p:Vector2)->int:return data.region(p)
func hub_name(i:int)->String:return data.NAMES[i]
func sail()->bool:return active and sea.mode
func visited(i:int)->bool:return known.has(i)
func cell(p:Vector2)->Vector2i:return Vector2i((p/CELL+Vector2.ONE*.5).floor())
func pos()->Vector2:return g.xz(g.hero.position)
func inside(p:Vector2)->bool:return p.clamp(data.LOW,data.HIGH)==p
func resources(i:int)->Array:return Deposits.LOCAL[i]
func resource_names(i:int)->String:
	var names:=[]
	for n in resources(i):names.append(data.LABELS[n])
	return " · ".join(names)
func monster_names(i:int)->String:return packs.monster_names(i)
func ambush(p:Vector2,roles:Array):
	stop_walk()
	packs.ambush(p,roles)
func read_save(cfg):
	saved=cfg.get_value("explore","active",false)
	loc=cfg.get_value("explore","at",START)
	if not inside(loc):loc=START
	marker=clampi(cfg.get_value("explore","home",0),0,count()-1)
	travel_time=cfg.get_value("explore","clock",0.)
	waypoint=cfg.get_value("explore","pin") if cfg.has_section_key("explore","pin") else null
	if waypoint!=null and (typeof(waypoint)!=TYPE_VECTOR2 or not inside(waypoint)):waypoint=null
	known=cfg.get_value("explore","known",{0:true})
	known[0]=true
	depleted=cfg.get_value("explore","empty",{})
	last_hp=clampf(cfg.get_value("explore","hp",1.),0.,1.)
	last_mp=clampf(cfg.get_value("explore","mana",1.),0.,1.)
	remaining=clampi(cfg.get_value("explore","flasks",3),0,5)
	for m in [packs,tales,trade,harvest,wander]:m.read_save(cfg)
func write(cfg):
	if active:
		loc=pos() if g.hp>0 else center(marker)+START
		last_hp=g.hp/g.max_hp if g.hp>0 else 1.
		last_mp=g.mana/g.max_mana if g.hp>0 else 1.
		remaining=g.potions if g.hp>0 else 3+g.town.data.bag
	for k in depleted.keys():
		if depleted[k]<=travel_time:depleted.erase(k)
	var fields={"active":saved,"at":loc,"clock":travel_time,"pin":waypoint,"home":marker,
		"known":known,"empty":depleted,"hp":last_hp,"mana":last_mp,"flasks":remaining}
	for key in fields:cfg.set_value("explore",key,fields[key])
	for m in [packs,tales,trade,harvest,wander]:m.write(cfg)
	save_age=0.
func unload():
	wander.clear()
	harvest.clear()
	if not active:return
	stop_walk()
	climate.stop()
	active=false
	packs.reset()
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	chunks.clear()
	objs.clear()
	pending.clear()
	last_cell=Vector2i(-200,-200)
	focus=""
func enter(at:Vector2,resuming:=false):
	var restoring:=resuming and saved and at==loc
	if not inside(at):at=START
	g.locals.saved=false
	g.trail.resume_trail=false
	g.spawn_stage(0,false,false,true)
	saved=true
	active=true
	g.town.last_home=false
	loc=at
	g.hero.position=g.floor_pos(loc)
	g.camera_target=g.hero.position
	root=Node3D.new()
	root.name="Друмир"
	g.add_child(root)
	sea.build(root)
	climate.start(self)
	stream(loc,true)
	# A walking hero can stop between .345 and .35 from the arch.
	# Reload with the same collision radius or a valid doorway shifts.
	if not valid(loc,g.body_radius(g.hero)):
		loc=_resume_free(at,.4) if restoring else nearest_free(at,.4)
		g.hero.position=g.floor_pos(loc)
		g.camera_target=g.hero.position
	sea.update(g,loc,not data.land(loc),0.)
	g.stable.tick(0.)
	places.set_focus(loc)
	check_area(loc)
	if resuming:
		g.hp=maxf(1.,roundf(g.max_hp*last_hp))
		g.mana=g.max_mana*last_mp
		g.potions=remaining
	g.grace=1.6
	g.panel("")
	g.update_camera(1.)
	refresh()
	g.save_game()
	if not resuming and at==START:
		g.note("Коснись имени  ·  Ная ведёт к маякам, Рада — в город",4.)

func _resume_free(p:Vector2,r:float)->Vector2:
	# Old profiles store only XZ. A new building or pier can now occupy
	# that spot. Prefer a nearby point with room to step or row away.
	var on_land:bool=data.land(p)
	# Scan loaded chunks once for all 12 rings, no pathfinder or streaming.
	var obstacles:=blockers(p,3.+r)
	for ring in range(1,13):
		for i in 16:
			var q:=p+Vector2.from_angle(i*TAU/16.)*(ring*.25)
			if not inside(q) or not _fits(q,r,obstacles) or data.land(q)!=on_land:continue
			for direction:Vector2 in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
				var next:=q+direction*.8
				if clear(q,next,r) and data.land(next)==on_land:return q
	# No matching surface within three metres. Keep the ordinary local
	# fallback instead of chasing the shoreline to a distant landing.
	return nearest_free(p,r)

func nearest_free(p:Vector2,r:float)->Vector2:
	if valid(p,r):return p
	for k in range(1,21):
		for n in 14:
			var q:=p+Vector2.from_angle(n*TAU/14.)*k*.47
			if valid(q,r):return q
	return center(region(p))+START
func travel_cost(i:int)->int:
	if i<0 or i>=count() or not visited(i) or not active:return -1
	var here:=region(pos())
	if g.domain.surcharge(here)>=20 or here==i or pos().distance_to(center(here))>16. or danger():return -1
	return 3+ceili(center(here).distance_to(center(i))/80.)
func travel(i:int):
	var price:=travel_cost(i)
	if price<0 or g.town.data.silver<price:return
	var ferry:bool=data.port(i) or data.port(region(pos()))
	g.town.data.silver-=price
	waypoint=null
	last_hp=g.hp/g.max_hp
	last_mp=g.mana/g.max_mana
	remaining=g.potions
	enter(center(i)+START,true)
	g.note(("Паром" if ferry else "Карета")+"   ·   "+hub_name(i)+"   −%d серебра"%price)
func danger()->bool:
	for f in g.foes:
		if not f.dead and f.active and pos().distance_squared_to(g.xz(f.node.position))<144.:return true
	return false
func check_area(p:Vector2):
	wander.tick(p)
	var i:=region(p)
	if i!=last_area:
		last_area=i
		g.emit_event("reach",i)
		if not sail():g.note(hub_name(i)+"   ·   Ур. %d–%d"%[level(i),mini(100,level(i)+4)],2.)
	if p.distance_squared_to(center(i))<15.*15.:
		marker=i
		if not visited(i):
			known[i]=true
			g.emit_event("visit",i)
			var xp:int=g.town.Growth.discovery_reward(data.DISCOVERY_TIERS[i])
			gain(xp,5,[])
			g.note("Открыто   ·   %s    +%d опыта"%[hub_name(i),xp],3.)
			g.sound.play("rune")
			g.save_game()

func stream(p:Vector2,now:=false):
	var c:=cell(p)
	if c!=last_cell:
		for k in chunks.keys():
			if maxi(absi(k.x-c.x),absi(k.y-c.y))>1:
				for id in chunks[k].ids:objs.erase(id)
				chunks[k].root.hide()
				chunks[k].root.queue_free()
				chunks.erase(k)
		pending.clear()
		for dx in range(-1,2):
			for dz in range(-1,2):
				var key:=c+Vector2i(dx,dz)
				if not chunks.has(key):pending.append(key)
		pending.sort_custom(func(a,b):return (Vector2(a)*CELL).distance_squared_to(p)<(Vector2(b)*CELL).distance_squared_to(p))
		last_cell=c
	if now:
		while not pending.is_empty():build_chunk(pending.pop_front())
	elif not pending.is_empty():
		build_chunk(pending.pop_front())
func shore(c:Vector2)->bool:
	for x in [-22.,0.,22.]:
		for y in [-22.,0.,22.]:
			if data.land(c+Vector2(x,y)):return true
	for n in range(-24,25,2):
		for offset in [Vector2(-24,n),Vector2(24,n),Vector2(n,-24),Vector2(n,24)]:
			if data.land(c+offset):return true
	return false
# A fixed location and cargo per sea cell prevent rerolling the chest by
# crossing a streaming boundary, reloading the save or changing the route.
func salvage_site(k:Vector2i)->Dictionary:
	var rng:=RandomNumberGenerator.new()
	rng.seed=SEED+(k.x+31)*51599+(k.y+31)*107867
	if rng.randf()>.44:return {}
	for attempt in 4:
		var at:=Vector2(k)*CELL+Vector2(rng.randf_range(-18.,18.),rng.randf_range(-18.,18.))
		if not inside(at-Vector2.ONE*3.) or not inside(at+Vector2.ONE*3.) or data.land(at):continue
		var clear_water:=true
		for n in 8:
			if data.land(at+Vector2.from_angle(n*TAU/8.)*7.):
				clear_water=false
				break
		if clear_water:
			var roll:=rng.randf()
			return {"key":"sea_%d_%d"%[k.x,k.y],"kind":"flotsam","title":"Сундук с обломков",
				"pos":at,"pearls":3 if roll<.09 else (2 if roll<.39 else 1)}
	return {}

func build_chunk(k:Vector2i):
	var c:=Vector2(k)*CELL
	var i:=region(c)
	var hub:bool=k==data.CELLS[i]
	var section:=Node3D.new()
	root.add_child(section)
	section.position=Vector3(c.x,0,c.y)
	var empty:=[]
	chunks[k]={"root":section,"ids":[],"solid":empty}
	var chest:=salvage_site(k)
	if not chest.is_empty():spawn_site(k,chest)
	if not shore(c) and not sites.has(k):return
	var seed_id:=SEED+(k.x+27)*901+(k.y+27)*82117
	var spec:=[]
	var things:=[]
	for t in sites.get(k,[]):
		var s:Dictionary=t.duplicate()
		s.quest=true
		things.append(s)
		spec.append(t.pos-c)
	if hub:
		gates.anchors(self,i,c,spec,things)
		g.saga.witness.Well84.anchors(self,k,c,spec,things)
		g.saga.witness.Mirror75.field(self,k,c,spec,things)
		g.saga.witness.Stamp90.anchors(self,k,c,spec,things)
		g.saga.witness.Sprout.anchors(self,k,c,spec,things)
		g.saga.witness.Tackle.anchors(self,k,c,spec,things)
		g.saga.witness.Slope.anchors(self,k,c,spec,things)
		g.saga.witness.Loom.anchors(self,k,c,spec,things)
		g.saga.witness.Span99.anchors(self,k,c,spec,things)
		g.saga.witness.Quiver.anchors(self,k,c,spec,things)
		g.saga.witness.Vein128.anchors(self,k,c,spec,things)
		g.saga.witness.Bear129.anchors(self,k,c,spec,things)
		g.saga.witness.Rain85.mat_anchors(self,k,c,spec,things)
		g.trail.road.anchors(i,c,spec,things)
		var service_pos=[Vector2(-4,2),Vector2(4,-2),Vector2(-4,-3),Vector2.ZERO,Vector2(0,-5)]
		for n in (5 if i==0 else 3):
			var q:Vector2=service_pos[n]
			things.append({"key":"v%d_%d"%[i,n],"kind":SERVICES[n],"title":preload("res://market/shops.gd").sign(i) if n==1 else SERVICE[n],"pos":c+q})
			spec.append(q)
		spec.append(START)
		if i==0:spec.append(Vector2(3,3))
		for pair in [[Vector2(4.5,-4.),"merchant"],[Vector2(-4.4,.4),"smith"],[Vector2(-3.3,-4.7),"citizen"]]:
			var resident=Npc.new()
			section.add_child(resident)
			if pair[1]=="merchant":preload("res://market/shops.gd").dress(resident,i)
			else:resident.setup(pair[1])
			resident.position=Vector3(pair[0].x,0,pair[0].y)
			resident.rotation.y=1.9 if pair[0].x<0 else -1.9
			resident.walking(false)
	for j in count():
		var lair:Vector2=packs.lair(j)-c
		if lair.length_squared()<1600.:spec.append(lair)
	var jetty:Array=places.pier(data,k,section,spec)
	saltworks.anchors(self,k,c,spec,things)
	Deposits.populate(self,k,seed_id,spec,things)
	wander.anchors(k,c,spec,things)
	var blocks:Array=scenery.build(biome(i),seed_id,section,hub,spec,i,g.locals.DEPTH)
	blocks.append_array(jetty)
	if hub:blocks.append_array(places.build(i,section))
	climate.chunk(section,i,hub)
	for b in blocks:
		empty.append(Vector3(c.x+b.x,c.y+b.y,b.z))
	for item in things:spawn_site(k,item)
	wander.village.plant(self,k,section,empty)
	wander.pier.plant(self,k,section,empty)
	scenery.plant34(section,seed_id,spec,empty)
	if hub and i==3:g.saga.witness.Snare.install(self,k,c)
	if k==Vector2i(7,8):g.saga.witness.Trail192.install(self,k,c)
	if k==Vector2i(0,6):g.saga.witness.Wing201.install(self,k,c)
	if k==Vector2i(0,6):g.saga.witness.Tail203.install(self,k,c)
	if k==Vector2i(0,6):g.saga.witness.Pier204.install(self,k,c)
	if k==Vector2i(11,-10):g.saga.witness.Snow186.install(self,k,c)
	if k==Vector2i(11,-10):g.saga.witness.Unicorn188.install(self,k,c)
	if k==Vector2i(-10,5):g.saga.witness.Ray178.install(self,k,c)
	if k==Vector2i(-10,5):g.saga.witness.Sand176.install(self,k,c)
	if hub and i==7:g.saga.witness.Tide170.install(self,k,c)
	if hub and i==7:g.saga.witness.Flood169.install(self,k,c)
	if hub and i==10:g.saga.witness.Foam.install(self,k,c)
	if hub and i==3:g.saga.witness.Trail154.install(self,k,c)
	if hub and i in [1,4,8,31,28,19,16,14,2,11,17,12]:g.saga.field.install(self,k,i)
	if hub and i==6:
		g.saga.field.silver.camp(self,k)
		g.saga.field.install(self,k,i)
	if k==Vector2i(-5,0):g.saga.field.drop.bank(self,k)
func spawn_site(k:Vector2i,item:Dictionary):
	var key:String=item.key
	var holder:=Node3D.new()
	var tile:Dictionary=chunks[k]
	tile.root.add_child(holder)
	holder.position=g.floor_pos(item.pos)-tile.root.position
	var kind:String=item.kind
	if kind=="well84":g.saga.witness.Well84.create(self,item,holder)
	elif kind=="rain85_mat":g.saga.witness.Rain85.mat_mesh(self,item,holder)
	elif kind=="mirror75_ash":g.saga.witness.Mirror75.create(self,item,holder)
	elif kind=="stamp90":g.saga.witness.Stamp90.create(self,item,holder)
	elif kind=="snare155":g.saga.witness.Snare.create(self,item,holder)
	elif kind=="trail192":g.saga.witness.Trail192.create(self,item,holder)
	elif kind=="wing201":g.saga.witness.Wing201.create(self,item,holder)
	elif kind=="tail203":g.saga.witness.Tail203.create(self,item,holder)
	elif kind=="pier204":g.saga.witness.Pier204.create(self,item,holder)
	elif kind=="snow186":g.saga.witness.Snow186.create(self,item,holder)
	elif kind=="unicorn188":g.saga.witness.Unicorn188.create(self,item,holder)
	elif kind=="ray178":g.saga.witness.Ray178.create(self,item,holder)
	elif kind=="sand176":g.saga.witness.Sand176.create(self,item,holder)
	elif kind=="tide170":g.saga.witness.Tide170.create(self,item,holder)
	elif kind=="flood169":g.saga.witness.Flood169.create(self,item,holder)
	elif kind=="foam157":g.saga.witness.Foam.create(self,item,holder)
	elif kind=="trail154":g.saga.witness.Trail154.create(self,item,holder)
	elif kind=="sprout147":g.saga.witness.Sprout.create(self,item,holder)
	elif kind=="tackle146":g.saga.witness.Tackle.create(self,item,holder)
	elif kind=="slope139":g.saga.witness.Slope.create(self,item,holder)
	elif kind=="loom140":g.saga.witness.Loom.create(self,item,holder)
	elif kind=="span99":g.saga.witness.Span99.create(self,item,holder)
	elif kind=="string137":g.saga.witness.Quiver.create(self,item,holder)
	elif kind=="vein128":g.saga.witness.Vein128.create(self,item,holder)
	elif kind=="bear129_hive":g.saga.witness.Bear129.hive_mesh(self,item,holder)
	elif kind=="salt29":saltworks.build(self,item,holder,tile.solid)
	elif kind=="grotto28":wander.grotto.build(self,item,holder,tile.solid)
	elif kind=="ferry28":wander.build(item,holder)
	elif kind in ["door","depth","vault"]:gates.build(self,item,holder,tile.solid)
	elif kind=="npc":
		var unit=Npc.new()
		holder.add_child(unit)
		unit.setup(item.get("model","citizen"))
		unit.rotation.y=-2.6
		unit.walking(false)
	elif kind=="beacon":
		item.port=region(item.pos)
		places.beacon(holder,item.port)
		places.set_lit(holder,tales.lit(item.port))
	elif kind not in ["city","road18","log28","pier28","kirill34"]:places.prop("lamp" if kind=="legacy" else kind,holder)
	item.node=holder
	objs[key]=item
	tile.ids.append(key)
	holder.visible=available(item)
func available(item)->bool:
	if item.kind=="well84":return g.saga.witness.Well84.visible(g.saga,item)
	if item.kind=="snare155":return g.saga.witness.Snare.visible(g.saga,item)
	if item.kind=="trail192":return g.saga.witness.Trail192.visible(g.saga,item)
	if item.kind=="wing201":return g.saga.witness.Wing201.visible(g.saga,item)
	if item.kind=="tail203":return g.saga.witness.Tail203.visible(g.saga,item)
	if item.kind=="pier204":return g.saga.witness.Pier204.visible(g.saga,item)
	if item.kind=="snow186":return g.saga.witness.Snow186.visible(g.saga,item)
	if item.kind=="unicorn188":return g.saga.witness.Unicorn188.visible(g.saga,item)
	if item.kind=="ray178":return g.saga.witness.Ray178.visible(g.saga,item)
	if item.kind=="sand176":return g.saga.witness.Sand176.visible(g.saga,item)
	if item.kind=="tide170":return g.saga.witness.Tide170.visible(g.saga,item)
	if item.kind=="flood169":return g.saga.witness.Flood169.visible(g.saga,item)
	if item.kind=="foam157":return g.saga.witness.Foam.visible(g.saga,item)
	if item.kind=="trail154":return g.saga.witness.Trail154.visible(g.saga,item)
	if item.kind=="sprout147":return g.saga.witness.Sprout.visible(g.saga,item)
	if item.kind=="tackle146":return g.saga.witness.Tackle.visible(g.saga,item)
	if item.kind=="slope139":return g.saga.witness.Slope.visible(g.saga,item)
	if item.kind=="loom140":return g.saga.witness.Loom.visible(g.saga,item)
	if item.kind=="span99":return g.saga.witness.Span99.visible(g.saga,item)
	if item.kind=="string137":return g.saga.witness.Quiver.visible(g.saga,item)
	if item.kind=="vein128":return g.saga.witness.Vein128.visible(g.saga,item)
	if item.kind=="bear129_hive":return g.saga.witness.Bear129.hive_visible(g.saga,item)
	if item.kind=="stamp90":return g.saga.witness.Stamp90.visible(g.saga,item)
	if item.kind=="mirror75_ash":return g.saga.witness.Mirror75.visible(g.saga,item)
	if item.kind=="rain85_mat":
		var rain=g.saga.witness.Rain85
		return rain.tracing(g.saga) or int(g.saga.witness.history.get(rain.MATS,[10,"city",-1])[2])==item.index
	if item.kind=="kirill34":return g.saga.field.visible(g.saga,item)
	if item.kind=="road18":
		if not g.trail.road.visible(item):return false
		if item.node.get_child_count()==0:
			if item.brief:
				var unit=Npc.new()
				item.node.add_child(unit)
				unit.setup(item.model)
				unit.rotation.y=-1.9
				unit.walking(false)
			else:
				var n:=Node3D.new()
				n.name="Approach34"
				item.node.add_child(n)
				g.trail.road.views.site(g.trail,item.idx,n)
		return true
	if item.has("quest"):return tales.active(item.key)
	return depleted.get(item.key,0.)<=travel_time
func refresh():
	var p:=pos()
	var d:=DIST*DIST
	focus=""
	for key in objs:
		var it:Dictionary=objs[key]
		it.node.visible=available(it)
		if it.kind=="beacon":places.set_lit(it.node,tales.lit(it.port))
		if it.kind=="well84" and it.node.visible:g.saga.witness.Well84.appearance(g.saga,it)
		if not it.node.visible:continue
		if it.kind=="mirror75_ash":g.saga.witness.Mirror75.refresh(g.saga,it)
		if it.kind=="stamp90":g.saga.witness.Stamp90.refresh(g.saga,it)
		if it.kind=="snare155":g.saga.witness.Snare.refresh(g.saga,it)
		if it.kind=="trail192":g.saga.witness.Trail192.refresh(g.saga,it)
		if it.kind=="wing201":g.saga.witness.Wing201.refresh(g.saga,it)
		if it.kind=="tail203":g.saga.witness.Tail203.refresh(g.saga,it)
		if it.kind=="pier204":g.saga.witness.Pier204.refresh(g.saga,it)
		if it.kind=="snow186":g.saga.witness.Snow186.refresh(g.saga,it)
		if it.kind=="unicorn188":g.saga.witness.Unicorn188.refresh(g.saga,it)
		if it.kind=="ray178":g.saga.witness.Ray178.refresh(g.saga,it)
		if it.kind=="sand176":g.saga.witness.Sand176.refresh(g.saga,it)
		if it.kind=="tide170":g.saga.witness.Tide170.refresh(g.saga,it)
		if it.kind=="flood169":g.saga.witness.Flood169.refresh(g.saga,it)
		if it.kind=="foam157":g.saga.witness.Foam.refresh(g.saga,it)
		if it.kind=="trail154":g.saga.witness.Trail154.refresh(g.saga,it)
		if it.kind=="sprout147":g.saga.witness.Sprout.refresh(g.saga,it)
		if it.kind=="tackle146":g.saga.witness.Tackle.refresh(g.saga,it)
		if it.kind=="slope139":g.saga.witness.Slope.refresh(g.saga,it)
		if it.kind=="loom140":g.saga.witness.Loom.refresh(g.saga,it)
		if it.kind=="span99":g.saga.witness.Span99.refresh(g.saga,it)
		if it.kind=="salt29" and not saltworks.reaches(self,it.site):continue
		if it.kind=="grotto28" and not wander.grotto.reaches(self,it.site):continue
		if it.kind=="pier28" and not wander.pier.reaches(self,it.site):continue
		if it.kind=="log28" and not wander.village.reaches(self,it.site):continue
		var dd:=p.distance_squared_to(it.pos)
		if dd<d:
			d=dd
			focus=key
	since_scan=.17
func nearby()->Array:
	var points:=[]
	for v in objs.values():
		if v.node.visible:points.append(v)
	return points
func action_label()->String:
	if focus.is_empty() and wander.village.by_actor(wander):return "Поговорить с семьёй" if wander.village.reunited(wander) else "Поговорить с Домной"
	if focus.is_empty() or not objs.has(focus):return ""
	var s:Dictionary=objs[focus]
	if s.kind=="flotsam":return "Поднять сундук"
	return "Собрать · "+data.LABELS[s.slot] if s.has("slot") else str(s.title)
# Small flotsam can be swept up under the hull without cancelling the
# route. The same claim path guards the map button and explicit approaches.
func _salvage(s:Dictionary):
	if not sail() or not available(s) or pos().distance_squared_to(s.pos)>DIST*DIST:return
	depleted[s.key]=travel_time+SALVAGE_TIME
	s.node.visible=false
	if focus==s.key:focus=""
	g.gear.add_pearl(s.pearls)
	g.emit_event("salvage",region(s.pos))
	gain(12,0,[])
	g.sound.play("loot")
	g.ring(s.pos,1.08,Color("66f4d8"),.66)
	g.note("Жемчуг  +%d   ·   В сумке %d   ·   Для комплекта «Прилив»"%[s.pearls,g.gear.pearls],3.2)

func use(selected:=""):
	if harvest.active():return
	refresh()
	if selected!="":
		if not objs.has(selected) or not available(objs[selected]) or pos().distance_to(objs[selected].pos)>DIST:return
		if objs[selected].kind=="salt29" and not saltworks.reaches(self,objs[selected].site):return
		if objs[selected].kind=="pier28" and not wander.pier.reaches(self,objs[selected].site):return
		if objs[selected].kind=="log28" and not wander.village.reaches(self,objs[selected].site):return
		focus=selected
	if focus.is_empty():
		wander.village.approach(wander)
		return
	if g.hp<=0 or g.page!="":return
	stop_walk()
	var s:Dictionary=objs[focus]
	if s.kind=="well84":g.saga.witness.Well84.use(self,s)
	elif s.kind=="rain85_mat":g.saga.witness.Rain85.mat_use(self,s)
	elif s.kind=="mirror75_ash":g.saga.witness.Mirror75.use(self,s)
	elif s.kind=="stamp90":g.saga.witness.Stamp90.use(self,s)
	elif s.kind=="snare155":g.saga.witness.Snare.use(self,s)
	elif s.kind=="trail192":g.saga.witness.Trail192.use(self,s)
	elif s.kind=="wing201":g.saga.witness.Wing201.use(self,s)
	elif s.kind=="tail203":g.saga.witness.Tail203.use(self,s)
	elif s.kind=="pier204":g.saga.witness.Pier204.use(self,s)
	elif s.kind=="snow186":g.saga.witness.Snow186.use(self,s)
	elif s.kind=="unicorn188":g.saga.witness.Unicorn188.use(self,s)
	elif s.kind=="ray178":g.saga.witness.Ray178.use(self,s)
	elif s.kind=="sand176":g.saga.witness.Sand176.use(self,s)
	elif s.kind=="tide170":g.saga.witness.Tide170.use(self,s)
	elif s.kind=="flood169":g.saga.witness.Flood169.use(self,s)
	elif s.kind=="foam157":g.saga.witness.Foam.use(self,s)
	elif s.kind=="trail154":g.saga.witness.Trail154.use(self,s)
	elif s.kind=="sprout147":g.saga.witness.Sprout.use(self,s)
	elif s.kind=="tackle146":g.saga.witness.Tackle.use(self,s)
	elif s.kind=="slope139":g.saga.witness.Slope.use(self,s)
	elif s.kind=="loom140":g.saga.witness.Loom.use(self,s)
	elif s.kind=="span99":g.saga.witness.Span99.use(self,s)
	elif s.kind=="string137":g.saga.witness.Quiver.use(self,s)
	elif s.kind=="vein128":g.saga.witness.Vein128.use(self,s)
	elif s.kind=="bear129_hive":g.saga.witness.Bear129.hive_use(self,s)
	elif s.kind=="salt29":saltworks.use(self,s.site)
	elif s.kind in ["ferry28","grotto28","log28","pier28"]:wander.arrive(s.site)
	elif s.kind=="kirill34":g.saga.field.use(g.saga,s)
	elif s.kind=="road18":g.command("trail_map")
	elif s.kind=="vault":g.locals.enter_vault(s.area)
	elif s.kind in ["door","depth"]:
		g.locals.enter(s.area,"city" if s.kind=="door" else "dungeon")
	elif s.has("quest"):
		tales.use(s.key)
	elif s.kind=="flotsam":
		_salvage(s)
	elif s.has("slot"):
		harvest.begin(s)
	elif s.kind=="city":
		saved=false
		g.town.go_home()
	elif s.kind=="legacy":
		saved=false
		if g.town.data.patrol==3:
			g.town.data.wins=0
			g.checkpoint=0
			g.saved_gift=-1
			g.quest_taken=false
		g.town.data.patrol=1
		g.gift=g.saved_gift
		g.town.last_home=false
		g.spawn_stage(g.checkpoint)
		g.panel("")
		g.grace=1.5
		g.note("Старая тропа   ·   Путь шахтёров")
		g.update_camera(1.)
		g.save_game()
	elif s.kind=="workshop":g.command("gear_open")
	else:trade.open(s.kind,region(s.pos))
	if active:refresh()
func gain(xp:int,silver:int,loot:Array):
	var before:int=g.town.level()+g.town.mastery()
	g.town.earn(xp)
	g.town.data.silver+=silver
	for i in mini(6,loot.size()):g.gear.materials[i]+=int(loot[i])
	var n:int=g.town.level()+g.town.mastery()-before
	if n>0:
		g.refresh_gear()
		g.hp=minf(g.max_hp,g.hp+g.max_hp*.24)
		g.mana=g.max_mana
		g.sound.play("rune")
		var label:String="Мастерство   ·   Ранг %d"%g.town.mastery() if g.town.mastery()>0 else "Новый уровень   ·   %d"%g.town.level()
		g.note(label,2.8)
	g.save_game()

# Only nearby chunks can intersect a move. A round body slides around the trunks
# instead of jumping to either side. Navigation shares the same obstacles.
func blockers(p:Vector2,reach:float)->Array:
	var out:=[]
	if g!=null and g.trail.copper.after and g.trail.choice(2)==0 and chunks.has(Vector2i.ZERO):
		g.trail.copper.art.blocks(out,p,reach)
	var a:=cell(p-Vector2.ONE*(reach+5.))
	var b:=cell(p+Vector2.ONE*(reach+5.))
	for x in range(a.x,b.x+1):
		for z in range(a.y,b.y+1):
			var k:=Vector2i(x,z)
			if not chunks.has(k):continue
			for ob in chunks[k].solid:
				if absf(ob.x-p.x)<reach+ob.z and absf(ob.y-p.y)<reach+ob.z:out.append(ob)
	return out
func valid(p:Vector2,r:=.36)->bool:
	return inside(p) and _fits(p,r,blockers(p,r))
func _fits(p:Vector2,r:float,obstacles:Array)->bool:
	for ob in obstacles:
		if p.distance_squared_to(Vector2(ob.x,ob.y))<(ob.z+r)*(ob.z+r):return false
	return true
func clear(a:Vector2,b:Vector2,r:=0.)->bool:
	if not inside(b):return false
	for ob in blockers((a+b)*.5,r+a.distance_to(b)*.5):
		var center_pt:=Vector2(ob.x,ob.y)
		var q:=Geometry2D.get_closest_point_to_segment(center_pt,a,b)
		if q.distance_squared_to(center_pt)<(r+ob.z)*(r+ob.z):return false
	return true
func slide(origin:Vector2,delta:Vector2,r:float)->Vector2:
	if delta.length_squared()<.00000001:return origin
	var p:=origin
	var obstacles:=blockers(origin,delta.length()+r+.06)
	var n:=maxi(1,ceili(delta.length()/.22))
	for k in n:
		var q:Vector2=(p+delta/n).clamp(data.LOW+Vector2.ONE*r,data.HIGH-Vector2.ONE*r)
		for ob in obstacles:
			var d:=q-Vector2(ob.x,ob.y)
			var limit:float=r+ob.z+.002
			if d.length_squared()<limit*limit:
				q=Vector2(ob.x,ob.y)+d.normalized()*limit
		p=q
	return p

func approach(p:Vector2,end:Vector2,r:float)->Vector2:
	var face:=p.direction_to(end)
	var probe:=minf(p.distance_to(end),1.25)
	if clear(p,p+face*probe,r):return face
	for angle in [.53,1.05,1.46,1.9]:
		for side in [1.,-1.]:
			var direction:=face.rotated(angle*side)
			if clear(p,p+direction*probe,r):return direction
	return face
func stop_walk():
	guarded_route=false
	travel_target=null
	auto_interact=""
	track.clear()
	track_i=0
	g.destination=null
func navigate(goal:Vector2,guarded:=false):
	stop_walk()
	guarded_route=guarded
	travel_target=goal
	last_route=pos()
	track_age=0.
	stuck=0.
func follow(p:Vector2,dt:float):
	if travel_target==null:return
	if g.move_dir.length_squared()>.0001 or g.attack_held or g.state in ["attack","dodge","block"]:
		stop_walk()
		return
	# Map and objective routes halt as soon as a hostile group engages.
	# Intentional ground taps and close-range interactions keep their own
	# destination. A hit will still interrupt either in take_hit().
	if guarded_route and not sail() and danger():
		stop_walk()
		g.motion.stop()
		g.note("Враги рядом · путь прерван",1.5)
		return
	var reach:=2.06 if auto_interact!="" else .56
	if objs.has(auto_interact) and objs[auto_interact].has("slot"):reach=1.40
	if auto_interact.begins_with("vault") and p.distance_to(travel_target)<DIST and clear(p,travel_target,0.):
		# These two entrances stand only 4.3 m apart. Do not stop on
		# the ordinary stair when following the marker to the big hall.
		var sibling:Vector2=travel_target-Vector2(0,4.3)
		if p.distance_squared_to(travel_target)<p.distance_squared_to(sibling):reach=DIST
	if p.distance_to(travel_target)<reach:
		var action:=auto_interact
		stop_walk()
		if action!="" and objs.has(action) and available(objs[action]):
			refresh()
			focus=action
			use(action)
		else:g.note("Ты у цели",1.3)
		return
	track_age-=dt
	if p.distance_to(last_route)>.38:
		last_route=p
		stuck=0.
	else:stuck+=dt
	if stuck>2.2:
		stop_walk()
		g.note("Обойди препятствие вручную")
		return
	while track_i<track.size() and p.distance_to(track[track_i])<.5:track_i+=1
	if track_age<=0 or track_i>=track.size():
		replan(p,travel_target)
	if track_i<track.size():g.destination=track[track_i]
# A rolling local path means even routes across the strait never need a world-size grid.
func replan(p:Vector2,end:Vector2):
	track_age=1.6
	track.clear()
	track_i=0
	var goal:=p+(end-p).limit_length(15.)
	if clear(p,goal,.44):
		track.append(goal)
		return
	var nav:=AStarGrid2D.new()
	nav.region=Rect2i(0,0,45,45)
	nav.cell_size=Vector2(.8,.8)
	nav.offset=p-Vector2.ONE*17.6
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	for b in blockers(p,19.):
		var mid:=Vector2(b.x,b.y)
		var origin:=Vector2i(((mid-nav.offset)/.8).round())
		var n:=ceili((b.z+.64)/.8)
		for x in range(maxi(0,origin.x-n),mini(45,origin.x+n+1)):
			for z in range(maxi(0,origin.y-n),mini(45,origin.y+n+1)):
				var cell_id:=Vector2i(x,z)
				if nav.get_point_position(cell_id).distance_to(mid)<b.z+.56:nav.set_point_solid(cell_id)
	var src:=Vector2i(22,22)
	nav.set_point_solid(src,false)
	var dest:=Vector2i(((goal-nav.offset)/.8).round())
	var path:=nav.get_point_path(src,dest,true)
	var from:=p
	for j in range(1,path.size()):
		if not clear(from,path[j],.36):
			track.append(path[j-1])
			from=path[j-1]
	if not path.is_empty():track.append(path[-1])
	else:track.append(goal)

func tap(target:Vector2)->bool:
	if wander.village.by_actor(wander,target):
		wander.village.approach(wander)
		return true
	var hit:=""
	var best:=62.
	for item in objs.values():
		if not item.node.visible:continue
		if item.kind in ["grotto28","log28","pier28","salt29"]:
			var owner=saltworks if item.kind=="salt29" else wander.pier if item.kind=="pier28" else wander.village if item.kind=="log28" else wander.grotto
			if not owner.reaches(self,item.site):continue
			if g.camera.unproject_position(g.floor_pos(item.pos,.95)).distance_to(target)<62.:
				use(item.key)
				return true
			continue
		var point:Vector3=g.floor_pos(item.pos,.95 if item.kind!="npc" else 1.35)
		if not g.camera.is_position_in_frustum(point):continue
		var d:float=g.camera.unproject_position(point).distance_to(target)
		if d<best:
			hit=item.key
			best=d
	if hit!="":
		navigate(objs[hit].pos)
		auto_interact=hit
		return true
	if not danger():
		var goal:Vector2=g.ground(target)
		if inside(goal):
			navigate(goal)
			g.ring(goal,.4,Color("ffe2a5"),.6)
			return true
	stop_walk()
	return false

func tick(dt:float):
	var p:=pos()
	travel_time+=dt
	if g.saga.current()==90:g.saga.witness.Stamp90.tick(self,p)
	if g.saga.current()==140:g.saga.witness.Loom.tick(self,p)
	if g.saga.current()==192:g.saga.witness.Trail192.tick(self,p)
	if g.saga.current()==201:g.saga.witness.Wing201.tick(self,p)
	if g.saga.current()==203:g.saga.witness.Tail203.tick(self,p)
	if g.saga.current()==204:g.saga.witness.Pier204.tick(self,p)
	if g.saga.current()==186:g.saga.witness.Snow186.tick(self,p)
	if g.saga.current()==188:g.saga.witness.Unicorn188.tick(self,p)
	if g.saga.current()==178:g.saga.witness.Ray178.tick(self,p)
	if g.saga.current()==176:g.saga.witness.Sand176.tick(self,p)
	if g.saga.current()==170:g.saga.witness.Tide170.tick(self,p)
	if g.saga.current()==169:g.saga.witness.Flood169.tick(self,p)
	if g.saga.current()==157:g.saga.witness.Foam.tick(self,p)
	if g.saga.current()==154:g.saga.witness.Trail154.tick(self,p)
	if g.saga.current()==30 and g.saga.field.playing(g.saga):g.saga.field.cats.tick(g.saga,dt)
	if g.saga.current()==48 and g.saga.field.playing(g.saga):g.saga.field.keep.tick(g.saga,dt)
	if g.saga.current()==64 and g.saga.field.playing(g.saga):g.saga.field.bridle.tick(g.saga,dt)
	if g.saga.current()==51 and g.saga.field.playing(g.saga):g.saga.field.assay.tick(g.saga,dt)
	if g.saga.current()==44 and g.saga.field.playing(g.saga):g.saga.field.fang.tick(g.saga)
	if g.saga.current() in [40,41] and g.saga.field.playing(g.saga):g.saga.field.valley.tick(g.saga,dt)
	if g.saga.current()==27 and g.saga.field.playing(g.saga):g.saga.field.draw27.tick(g.saga,dt)
	harvest.tick(dt)
	save_age+=dt
	stream(p)
	places.set_focus(p)
	sea.update(g,p,not data.land(p),dt)
	g.stable.tick(dt)
	if g.trail.index in [9,33] and g.trail.mines.active(g.trail):g.trail.mines.room.walk_kin(g.trail,dt)
	climate.update(dt)
	wander.grotto.update(self,dt)
	wander.village.update(self,dt)
	wander.pier.update(self,dt)
	check_area(p)
	since_scan-=dt
	if since_scan<=0 or tales.revision!=live_revision:
		live_revision=tales.revision
		refresh()
		if not sail():g.locals.scout_saga()
		if sail() and g.hp>0 and g.state=="run" and focus!="" and focus!=auto_interact:
			var cargo:Dictionary=objs[focus]
			if cargo.kind=="flotsam" and cargo.pearls==1 and p.distance_squared_to(cargo.pos)<=2.25:_salvage(cargo)
	if not sail():tales.tick(dt)
	if g.page!="":return
	if g.hp>0:follow(p,dt)
	if not active:return
	packs.tick(dt)
	if save_age>9.:g.save_game()
func marker_overlay(h):
	var p:=pos()
	var occupied:=[]
	for it in objs.values():
		if it.kind in ["ferry28","grotto28","log28","pier28"]:continue
		if not it.node.visible or p.distance_squared_to(it.pos)>135.:continue
		if it.key==focus and p.distance_squared_to(it.pos)<1.:continue
		var place:Vector3=g.floor_pos(it.pos,2.52 if it.kind in ["npc","road18"] else 1.64)
		if not g.camera.is_position_in_frustum(place):continue
		var pt:Vector2=g.camera.unproject_position(place)
		if pt.x<48 or pt.y<96 or pt.x>h.size.x-65 or pt.y>h.size.y-105:continue
		if pt.y<168:
			if not it.has("quest") and it.kind!="flotsam":continue
			pt.y=175.
		if pt.y>h.size.y-314 and (pt.x>h.size.x-430 or pt.x<236):continue
		var color:Color=h.GOLD if not it.has("slot") else Color("94e5c7")
		var title:String=it.title
		if it.has("quest"):color=h.BLUE
		var chosen:bool=it.key==focus
		if not chosen and (danger() or it.has("slot") and p.distance_to(it.pos)>6.):
			h.gem(pt,7,color)
			continue
		var font_size:=17
		var length:float=h.BODY.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x+24.
		var rect:=Rect2(pt-Vector2(length*.5,15),Vector2(length,30))
		if rect.end.x>h.size.x-181 and rect.position.y<303 and rect.end.y>235:continue
		if rect.position.y<285 and (rect.position.x<325 or rect.end.x>h.size.x-185):
			if it.kind!="npc":continue
			pt.y=305.
			rect.position.y=290.
		if atlas.obscured(h,rect):continue
		var covered:=false
		for taken in occupied:
			if taken.intersects(rect):covered=true
		if covered:continue
		h.draw_colored_polygon(h.bevel(rect,6.),Color("091419e5"))
		h.rim(rect,6.,color if chosen else Color("586478"),Color("1c2b36"))
		h.words(title,pt,font_size,color)
		h.zones["site:"+str(it.key)]=rect
		occupied.append(rect)
	if travel_target!=null:
		var path_from:Vector2=g.camera.unproject_position(g.hero.position)
		for i in range(track_i,track.size()):
			var endpoint:Vector2=g.camera.unproject_position(g.floor_pos(track[i],.12))
			h.draw_dashed_line(path_from,endpoint,Color("ffe8a682"),2.4,8.)
			path_from=endpoint
func back()->bool:
	if g.page==wander.PAGE:
		wander.back()
		return true
	match g.page:
		"atlas":
			if active:
				atlas.back()
				return true
		"tale":
			tales.back()
			return true
		"caravan":
			g.panel("")
			return true
	return false
func command(cmd:String)->bool:
	if cmd=="world_open" and g.has_save and (g.in_city or g.page=="title"):
		enter(loc if saved else START,saved)
		return true
	if cmd=="retry" and active and g.page=="dead":
		enter(center(marker)+START)
		return true
	if cmd=="continue" and saved and g.has_save and g.page=="title" and not g.trail.resume_trail:
		enter(loc,true)
		return true
	if not active:return false
	if cmd=="home" and g.page in ["dead","pause"]:
		saved=false
		g.town.go_home()
		return true
	if cmd=="title":
		g.save_game()
		return false
	if wander.command(cmd):return true
	if g.page=="atlas" and atlas.command(cmd):return true
	if g.page=="caravan" and trade.command(cmd):return true
	if tales.command(cmd):return true
	if cmd=="world_map" and g.page=="":
		stop_walk()
		atlas.open()
		g.panel("atlas")
		return true
	if cmd=="world_use":
		use()
		return true
	if cmd.begins_with("site:") and g.page=="":
		var key:=cmd.substr(5)
		if objs.has(key) and objs[key].kind not in ["grotto28","log28","pier28","salt29"] and available(objs[key]):
			navigate(objs[key].pos)
			auto_interact=key
		return true
	return false
