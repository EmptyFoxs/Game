extends RefCounted

# Target selection only lives on the current battlefield. Never serialize a
# monster index: packs stream out and another actor can reuse the same slot.
const RANGE:=13.
const COPPER:=Color("ffb16a")
var g
var _target:Dictionary={}
var _outside:=0.

func clear():
	_target={}
	_outside=0.

func _can_select(f:Dictionary)->bool:
	if f.dead or f.hp<=0 or f.get("veiled",false):return false
	if not is_instance_valid(f.node) or f.node.is_queued_for_deletion() or not f.node.is_visible_in_tree():return false
	var a:Vector2=g.xz(g.hero.position)
	var b:Vector2=g.xz(f.node.position)
	return a.distance_squared_to(b)<=RANGE*RANGE and g.clear_path(a,b) and g.elements.props.obstruction(a,b,.055)==null

func current()->Dictionary:
	if _target.is_empty():return {}
	if not g.paths.can_fight() or not _can_select(_target):
		clear()
		return {}
	for f in g.foes:
		if is_same(f,_target):return f
	clear()
	return {}

func direction()->Vector2:
	var selected:=current()
	if selected.is_empty():return Vector2.ZERO
	return g.xz(g.hero.position).direction_to(g.xz(selected.node.position))

func _center(f)->Vector3:
	return f.node.position+Vector3.UP*(1.4 if f.kind=="boss" else 1.)

func tap(pos:Vector2,stick:=false)->bool:
	if not g.paths.can_fight() or g.arena14.active or g.wild.harvest.active():return false
	# Find the nearest projected body, not whichever enemy spawned first.
	var best:=INF
	var picked:Dictionary={}
	for f in g.foes:
		if f.dead or f.get("veiled",false) or not is_instance_valid(f.node):continue
		var chest:=_center(f)
		if not g.camera.is_position_in_frustum(chest):continue
		var point:Vector2=g.camera.unproject_position(chest)
		var projected:float=point.distance_to(g.camera.unproject_position(f.node.position))
		var extent:=clampf(projected*.73,28.,50.)
		var offset:Vector2=(pos-point)/Vector2(extent,extent*1.42)
		var score:=offset.length_squared()
		if score<1. and score<best and _can_select(f):
			picked=f
			best=score
	if picked.is_empty():
		if not stick:clear()
		return false
	if is_same(_target,picked):
		clear()
		g.note("Цель снята",1.15)
		return true
	_target=picked
	_outside=0.
	if g.locals.active:g.locals.stop()
	if g.wild.active:g.wild.stop_walk()
	g.destination=null
	if g.state=="idle":
		g.face=direction()
		g.aim(g.hero,g.face)
	g.note("%s  ·  Ещё раз — отмена"%picked.title.left(26),1.7)
	return true

func step(dt:float):
	if _target.is_empty():return
	var selected:=current()
	if selected.is_empty():return
	if g.camera.is_position_in_frustum(_center(selected)):_outside=0.
	else:
		_outside+=dt
		if _outside>.45:clear()

# Plan from the gate only when the player starts a gathering objective.
# A field can be just outside the streaming radius when the path is chosen.
# Prefer a short detour over sending a low-level gatherer through its camp.
func gather_point(area:int)->Dictionary:
	var w=g.wild
	var start:Vector2=w.pos()
	var choices:=[]
	for site in w.nearby():
		if site.has("slot") and w.region(site.pos)==area:choices.append(site)
	choices.sort_custom(func(a,b):return start.distance_squared_to(a.pos)<start.distance_squared_to(b.pos))
	if choices.is_empty():return {}
	var nearest:float=start.distance_to(choices[0].pos)
	var camps:=[w.packs.lair(area)]
	var checked:={}
	var step:float=w.packs.GROUP_STEP
	for site in choices:
		# Keep the closer reserve if every nearby route involves a fight.
		if start.distance_to(site.pos)>nearest+17.:break
		if site.pos.distance_to(w.center(area))<w.packs.SAFE-2.:return site
		var low:=Vector2i(((start.min(site.pos)-Vector2.ONE*10.)/step).floor())
		var high:=Vector2i(((start.max(site.pos)+Vector2.ONE*10.)/step).floor())
		for x in range(low.x,high.x+1):
			for y in range(low.y,high.y+1):
				var cell:=Vector2i(x,y)
				if checked.has(cell):continue
				checked[cell]=true
				var group:Dictionary=w.packs._field(cell)
				if not group.is_empty():camps.append(group.pos)
		var safe:=true
		for camp in camps:
			var q:=Geometry2D.get_closest_point_to_segment(camp,start,site.pos)
			if q.distance_squared_to(camp)<100.:
				safe=false
				break
		if safe:return site
	return choices[0]

func command(cmd:String)->bool:
	if cmd!="assist_ride":return false
	if g.page=="" and g.has_save and g.hp>0 and g.wild.active and not g.wild.sail():g.stable.quick_ride()
	return true

func _mount(h):
	if not g.wild.active or g.wild.sail() or g.stable.favorite()==0:return
	if g.wild.harvest.active() or g.wild.danger():return
	var p:=Vector2(h.size.x-446,256)
	var box:=Rect2(p-Vector2(54,28),Vector2(108,56))
	# Like the bag, this fixed control must outrank floating site labels.
	for key in h.zones.keys():
		if not box.intersects(h.zones[key]):continue
		if key.begins_with("site:"):h.zones.erase(key)
		else:return
	h.button("assist_ride","Пешком" if g.stable.saddle else "В седло",p,108,false,56)

func draw(h):
	_mount(h)
	if _target.is_empty() or h.sight.moved:return
	var f:=current()
	if f.is_empty() or not g.camera.is_position_in_frustum(_center(f)):return
	# Broken arcs flank the silhouette. Leave health, stagger, damage text and
	# the centre of the model unobstructed, even in a pack of grunts.
	var center:Vector2=g.camera.unproject_position(_center(f))
	var span:float=center.distance_to(g.camera.unproject_position(f.node.position))
	var radius:=clampf(span*.72,24.,56.)
	for a in [0.,PI]:
		h.draw_arc(center,radius,a-.65,a+.65,14,Color(h.INK,.9),5.,true)
		h.draw_arc(center,radius,a-.65,a+.65,14,COPPER,2.4,true)
		var point:=center+Vector2.from_angle(a)*radius
		h.gem(point,5.5,h.INK)
		h.gem(point,3.5,h.HIGHLIGHT)
