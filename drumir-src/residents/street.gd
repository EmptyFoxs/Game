extends RefCounted

const People=preload("res://residents/people.gd")
const Person=preload("res://residents/artisan.gd")
const EXISTING=["citizen1","citizen2","merchant1","guard1","guard2"]
const R=.362
var walkers:=[]
var traffic=preload("res://residents/traffic.gd").new()
var route=traffic.nav
var reserved:=PackedVector2Array()

func clear():
	walkers.clear()
	reserved.clear()
	traffic.clear()

func _space(p:Vector2)->bool:
	if not route.valid(p,R):return false
	for q in reserved:
		if p.distance_squared_to(q)<2.15:return false
	return true

func _stop(target:Vector2,seed_value:int,first:Vector2)->Dictionary:
	for j in 80:
		var angle:float=seed_value*.68+j*2.399963
		var candidate:=target+Vector2.from_angle(angle)*(1.57+(j/12)*.64)
		if not _space(candidate):continue
		if first.distance_squared_to(candidate)<5.:continue
		var path:PackedVector2Array=route.plan(first,candidate,R)
		# Adjacent alleys can be separated by a building or by the space
		# reserved around a visitor. Keep searching on this side of the wall.
		if path.is_empty():continue
		return {"stop":candidate,"path":path}
	return {}

func _route(l,uid:int,places:Array)->Dictionary:
	var tasks:=[]
	var stops:=PackedVector2Array()
	var points:=PackedVector2Array()
	var centers:=PackedVector2Array()
	for key in places:
		var place:Vector2=l.sites[key].pos
		var destination:=_stop(place,uid+stops.size()*8,l.data.start if stops.is_empty() else stops[-1])
		if destination.is_empty():continue
		var stop:Vector2=destination.stop
		if not stops.is_empty():points.append_array(destination.path)
		stops.append(stop)
		centers.append(place)
		tasks.append(key)
		reserved.append(stop)
	if stops.size()<2:return {}
	var closing:PackedVector2Array=route.plan(stops[-1],stops[0],R)
	if closing.is_empty():return {}
	points.append_array(closing)
	return {"stops":stops,"points":points,"centers":centers,"tasks":tasks}

func populate(l,costume):
	clear()
	route.setup(l.data)
	reserved.append(l.data.start)
	for key in l.sites:
		var site:Dictionary=l.sites[key]
		if key in EXISTING:
			reserved.append(site.pos)
			if not site.node.has_meta("producer"):
				costume.fit(site.node,12+EXISTING.find(key))
				costume.insignia(site.node,l.region)
			continue
		# Only the residents' private routing grid contains these extra walls.
		# The hero can still walk right up to any person or door.
		var size:=Vector2.ONE*(1.9 if key=="companion" else 1.24)
		route.walls.append(Rect2(site.pos-size*.5,size))
	for i in 4:
		var uid:int=l.region*4+i
		var plan:=_route(l,uid,People.ROUTES[People.job(uid)])
		if plan.is_empty():continue
		var actor:=Person.new()
		actor.name="Artisan%d"%i
		l.root.add_child(actor)
		actor.prepare(uid,costume)
		var origin:Vector2=plan.stops[0]
		var key:="neighbor_%d"%i
		l.sites[key]={"key":key,"node":actor,"pos":origin,"title":People.label(uid),"uid":uid}
		traffic.add(plan,actor,l.sites[key],People.PACE[People.job(uid)],uid,.47+i*.81)
		walkers.append(plan)
	# Street actors and artisans need the same collision and priority rules.
	# A standalone street preview still runs its original short patrol loop.
	for existing in l.streets._walkers.duplicate():
		var places:=[]
		for point in existing.stops:
			for key in l.sites:
				if l.sites[key].pos==point and not key in EXISTING and not key.begins_with("neighbor_"):
					places.append(key)
					break
		var index:=EXISTING.find(existing.site.key)
		var uid:int=144+l.region*5+index
		var plan:=_route(l,uid,places)
		if plan.is_empty():continue
		l.streets._walkers.erase(existing)
		traffic.add(plan,existing.actor,existing.site,existing.speed,uid,.32+index*.52)
	for w in traffic.crowd:
		var contact:=MeshInstance3D.new()
		contact.name="Contact"
		contact.mesh=l.g.shadow_mesh
		contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		contact.position=Vector3.UP*.056
		contact.scale=Vector3(.63,1.,.71)
		w.actor.add_child(contact)
	route.grids.clear()

func tick(l,dt:float):
	var day:int=l.g.watch.day()
	var festival:bool=l.g.world26.enabled(l.region) and day%6==0
	traffic.tick(l._pos(),l.target,dt,l.g.watch.hour(),festival)
	if l.region not in [l.g.world26.FOREST,l.g.world26.NEXT_FOREST] or l.g.trail.house.owner==0:return
	var names:=[l.g.trail.house.RITA,l.g.trail.house.TIM]
	var owner:int=l.g.trail.house.owner
	var order:=[0,1] if owner in [1,3] else [1,0]
	if l.region==l.g.world26.NEXT_FOREST:order.reverse()
	for i in mini(walkers.size(),2):
		var w:Dictionary=walkers[i]
		w.site.title=names[order[i]]+" · "+("У очага" if w.tasks[w.station] in ["inn","house"] else "Смена")
