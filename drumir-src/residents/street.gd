extends RefCounted

const People=preload("res://residents/people.gd")
const Person=preload("res://residents/artisan.gd")
const EXISTING=["citizen1","citizen2","merchant1","guard1","guard2"]
const R=.362
var walkers:=[]
var route=preload("res://journey/navigation.gd").new()
var reserved:=PackedVector2Array()

func clear():
	walkers.clear()
	reserved.clear()
	route.grids.clear()
	route.walls.clear()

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

func _route(l,uid:int)->Dictionary:
	var job:=People.job(uid)
	var stops:=PackedVector2Array()
	var points:=PackedVector2Array()
	var centers:=PackedVector2Array()
	for key in People.ROUTES[job]:
		var place:Vector2=l.sites[key].pos
		var destination:=_stop(place,uid+stops.size()*8,l.data.start if stops.is_empty() else stops[-1])
		if destination.is_empty():continue
		var stop:Vector2=destination.stop
		if not stops.is_empty():points.append_array(destination.path)
		stops.append(stop)
		centers.append(place)
		reserved.append(stop)
	if stops.size()<2:return {}
	var closing:PackedVector2Array=route.plan(stops[-1],stops[0],R)
	if closing.is_empty():return {}
	points.append_array(closing)
	return {"stops":stops,"points":points,"centers":centers}

func populate(l,costume):
	clear()
	route.setup(l.data)
	reserved.append(l.data.start)
	for key in l.sites:
		var site:Dictionary=l.sites[key]
		if key in EXISTING:
			reserved.append(site.pos)
			if not site.node.has_meta("producer"):costume.fit(site.node,12+EXISTING.find(key))
			continue
		# Only the residents' private routing grid contains these extra walls.
		# The hero can still walk right up to any person or door.
		var size:=Vector2.ONE*(1.9 if key=="companion" else 1.24)
		route.walls.append(Rect2(site.pos-size*.5,size))
	for i in 4:
		var uid:int=l.region*4+i
		var plan:=_route(l,uid)
		if plan.is_empty():continue
		var actor:=Person.new()
		actor.name="Artisan%d"%i
		l.root.add_child(actor)
		actor.prepare(uid,costume)
		var origin:Vector2=plan.stops[0]
		var key:="neighbor_%d"%i
		var look:Vector2=plan.centers[0]-origin
		actor.position=Vector3(origin.x,0,origin.y)
		actor.rotation.y=atan2(look.x,look.y)
		l.sites[key]={"key":key,"node":actor,"pos":origin,"title":People.label(uid),"uid":uid}
		plan.merge({"actor":actor,"key":key,"site":l.sites[key],"pause":.47+i*.81,"look":look,"next":0,"pace":People.PACE[People.job(uid)],"uid":uid})
		walkers.append(plan)
	# Retain only the smoothed waypoints while this district is loaded.
	route.grids.clear()

func tick(l,dt:float):
	var hero:Vector2=l._pos()
	for w in walkers:
		var actor=w.actor
		if not is_instance_valid(actor):continue
		var p:Vector2=w.site.pos
		var goal:Vector2=w.points[w.next]
		var d2:=p.distance_squared_to(hero)
		actor.distant=d2>117.
		var greet:bool=d2<3.36 and l.clear_path(hero,p,.01)
		actor.greeting=greet
		var attending:bool=greet or (w.key==l.target and d2<25.)
		var moving:bool=not attending and w.pause<=0.
		var face:Vector2=hero-p if attending else (goal-p if moving else w.look)
		if face.length_squared()>.001:
			actor.rotation.y=lerp_angle(actor.rotation.y,atan2(face.x,face.y),minf(1.,dt*6.4))
		actor.walking(moving)
		if not moving:
			if not attending:w.pause-=dt
			continue
		p=p.move_toward(goal,w.pace*dt)
		actor.position=Vector3(p.x,0,p.y)
		w.site.pos=p
		if p.is_equal_approx(goal):
			w.next=(w.next+1)%w.points.size()
			var index:int=w.stops.find(goal)
			if index>=0:
				w.look=w.centers[index]-p
				w.pause=1.83+fmod(w.uid*1.83+index*2.27,3.8)
