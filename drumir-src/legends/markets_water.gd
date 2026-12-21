extends RefCounted

# Created per battle. The preview is harmless. A real obstacle is inserted
# into the same graph used by the hero, rolling, enemies, and friendly AI.
const WATER=preload("res://legends/markets_water.gdshader")
const TEAL=Color("63e6ff")
const TIME=10.
const BANK=.49
const SPAN=2.76
const LENGTH=11.82
var side:=1
var lane:=Rect2()
var preview:=false
var used:=false
var remain:=.0
var washed:=0
var channel:Node3D
var surface:ShaderMaterial
var face:ShaderMaterial

func _lane(dir:int)->Rect2:
	return Rect2(BANK if dir>0 else -BANK-SPAN,-3.18,SPAN,LENGTH)

func _enemies(s,dir:int)->int:
	var n:=0
	var water:=_lane(dir)
	for f in s.g.foes:
		if not f.dead and water.has_point(s._pos(f)):n+=1
	return n

func _material(source:bool)->ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=WATER
	material.set_shader_parameter("source",source)
	return material

func _mesh(model:PrimitiveMesh,material:Material,position:Vector3):
	var unit:=MeshInstance3D.new()
	unit.mesh=model
	unit.material_override=material
	unit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	unit.position=position
	channel.add_child(unit)

func _art(s):
	if not is_instance_valid(channel):
		channel=Node3D.new()
		channel.name="Водяной портал"
		s.fort.root.add_child(channel)
		surface=_material(false)
		face=_material(true)
		var river:=PlaneMesh.new()
		river.size=Vector2(SPAN,LENGTH)
		river.subdivide_width=9
		river.subdivide_depth=37
		_mesh(river,surface,Vector3(.0,.085,.0))
		var disc:=QuadMesh.new()
		disc.size=Vector2(3.01,3.01)
		_mesh(disc,face,Vector3(0,1.12,-LENGTH*.5+.05))
	var center:=lane.get_center()
	channel.position=Vector3(center.x,.0,center.y)
	channel.visible=true

func _select(s,dir:int):
	side=dir
	preview=true
	lane=_lane(dir)
	_art(s)
	s.g.note("Голубая полоса закроется для всех на 10 секунд",2.85)

func _hide():
	preview=false
	if is_instance_valid(channel):channel.visible=false

func command(s,key:String)->bool:
	if not key.begins_with("tide"):return false
	if used or s.phase!=0 or s.gate_hp<=.0:return true
	match key:
		"tide":
			_select(s,-1 if _enemies(s,-1)>=_enemies(s,1) else 1)
		"tide_alt":
			if preview:_select(s,-side)
		"tide_cast":
			if preview:_release(s)
		"tide_back":_hide()
	return true

func _bank(s,unit):
	if not is_instance_valid(unit):return
	var p:Vector2=s.g.xz(unit.position)
	var r:float=s.g.body_radius(unit)
	if not lane.grow(r+.01).has_point(p):return
	# Always put living units on dry ground on their original side of
	# the gate. A tower may obstruct the closest lip of the canal.
	var closest:=INF
	var dest:=p
	for x in [side*(BANK-r-.045),side*(BANK+SPAN+r+.045)]:
		for d in [.0,.45,.9,1.42,2.1,2.78]:
			var q:=Vector2(x,p.y+d*signf(p.y))
			if not s.g.locals.valid(q,r):continue
			var dist:=q.distance_squared_to(p)
			if dist<closest:
				closest=dist
				dest=q
	unit.position=s.g.floor_pos(dest)

func _sweep(s,f:Dictionary):
	if f.dead:return
	var p:Vector2=s._pos(f)
	if lane.has_point(p):
		f.assault_clock=.0
		f.assault_target=-1
		f.wind=.0
		f.shove=Vector2.ZERO
		f.stun=1.35
		washed+=1
		s.g.ring(p,1.3,TEAL,.61)
		if f.sapper:
			# Keep the swept body in the current until the death animation
			# finishes. No open-world loot is awarded by siege._wound().
			s._wound(f,f.hp)
			f["tide_from"]=p
			return
		s._wound(f,31.*s._scale)
	if not f.dead:_bank(s,f.node)

func _release(s):
	preview=false
	used=true
	remain=TIME
	var g=s.g
	g.locals.stop()
	g.locals.nav.walls.append(lane)
	g.locals.nav.grids.clear()
	_bank(s,g.hero)
	for a in s.squad:
		if not a.dead:_bank(s,a.node)
	for f in g.foes:_sweep(s,f)
	g.sound.play("rune")
	g.shake=.15
	g.ring(lane.get_center(),2.7,TEAL,.84)
	g.note("Под ударом потока — %d  ·  Обойди русло"%washed,2.25)
	_render(s)

func _render(s):
	var wave:=smoothstep(0.,.36,TIME-remain) if used else .0
	var fade:=smoothstep(.0,.46,remain) if used else 1.
	for mat in [surface,face]:
		mat.set_shader_parameter("clock",s.elapsed)
		mat.set_shader_parameter("flow",wave)
		mat.set_shader_parameter("fade",fade)

func tick(s,dt:float):
	if preview:
		if s.phase!=0 or s.gate_hp<=.0:
			_hide()
			return
		_render(s)
	elif remain>0.:
		remain=maxf(.0,remain-dt)
		if remain<=.00001:
			remain=.0
			s.g.locals.nav.walls.erase(lane)
			s.g.locals.nav.grids.clear()
			_hide()
			s.g.note("Вода сошла. Русло свободно",1.9)
			return
		# Reinforcements can enter the same stream while the channel is open.
		for f in s.g.foes:
			if not f.dead and lane.has_point(s._pos(f)):_sweep(s,f)
			if f.dead and f.has("tide_from") and f.clock<1.07:
				var p:Vector2=f.tide_from
				var u:=1.-pow(1.-clampf(f.clock/1.05,.0,1.),2.)
				p.y=lerpf(p.y,lane.end.y+.67,u)
				p.x+=.15*sin(f.clock*9.)
				f.node.position=s.g.floor_pos(p,.18*sin(u*PI))
		_render(s)

# Enemy sappers on the flooded side need an alternate gate target,
# rather than continually planning for a point in the new wall.
func route(target:Vector2)->Vector2:
	if remain>0. and lane.grow(.38).has_point(target):target.x=-side*1.18
	return target

func minimap(h,center:Vector2,scale:float):
	if not preview and remain<=0.:return
	var b:=Rect2(center+lane.position*scale,lane.size*scale)
	h.draw_rect(b,Color(TEAL,.36 if preview else .92))
	h.draw_rect(b,TEAL,false,1.5)
	h.draw_line(b.get_center()-Vector2(4.,2.),b.get_center()+Vector2(0,3.),Color.WHITE,1.5,true)
	h.draw_line(b.get_center()+Vector2(4.,-2.),b.get_center()+Vector2(0,3.),Color.WHITE,1.5,true)

func paint(s,h):
	if s._ended or (s.phase!=0 and remain<=0.):return
	var x:float=clampf(h.size.x*.5,435.,maxf(435.,h.size.x-636.))
	var c:=Vector2(x,h.size.y-(149 if h.touch else 229))
	if remain>0.:
		var box:=Rect2(c-Vector2(159,21),Vector2(318,42))
		s.g.wild.atlas._badge(h,box,Color("071829ee"),TEAL)
		h.words("%s  ·  Поток %.1f с"%["Слева" if side<0 else "Справа",remain],c,19,TEAL)
	elif used:return
	elif preview:
		var target_count:=_enemies(s,side)
		var label:="Левое" if side<0 else "Правое"
		var box:=Rect2(c-Vector2(205,77),Vector2(410,38))
		s.g.wild.atlas._badge(h,box,Color("071829ee"),TEAL)
		h.words("%s русло   ·   Целей — %d   ·   Поток 10 с"%[label,target_count],box.get_center(),18,TEAL)
		h.button("siege_tide_alt","Сменить русло",c-Vector2(121,0),178,false,57)
		h.button("siege_tide_cast","Открыть",c+Vector2(60,0),158,false,57)
		h.button("siege_tide_back","×",c+Vector2(182,0),56,false,57)
	else:
		h.button("siege_tide","Водяной портал",c,257,false,56)
