extends RefCounted

# A loaded cart follows the actual line walked by the player. Ferries and
# fast travel restart that line, so a jump across the map adds no mileage.
const MIN_ROUTE=28.
const GAP=3.65
const RADIUS=.355
const WOOD=Color("89543a")
const IRON=Color("443635")
const BRASS=Color("d8a654")
const TARP=Color("457673")
const LINEN=Color("f1d09f")
var wagon:Node3D
var porter:Node3D
var wheels:Array=[]
var previous:=Vector2.INF
var track:Array[Vector2]=[]
var st:SurfaceTool

func clear():
	hide()
	if is_instance_valid(wagon):wagon.queue_free()
	wagon=null
	porter=null
	wheels.clear()

func hide():
	previous=Vector2.INF
	track.clear()
	if is_instance_valid(wagon):wagon.hide()

func safe(w)->bool:
	if not w.active or w.sail() or w.danger():return false
	var p:Vector2=w.pos()
	if not w.data.land(p) or p.distance_squared_to(w.center(w.region(p)))<29.*29.:return false
	for group in w.packs._ambushes.values():
		if group.pos.distance_squared_to(p)<16.*16.:return false
	for site in w.tales.sites():
		if site.pos.distance_squared_to(p)<10.*10.:return false
	return true

func follow(g,w,dt:float)->float:
	var p:Vector2=w.pos()
	if w.sail():
		hide()
		return 0.
	if not is_instance_valid(wagon) or wagon.get_parent()!=w.root:
		clear()
		_build(w.root)
	var metres:=previous.distance_to(p)
	if not previous.is_finite() or metres>maxf(1.75,dt*20.):
		wagon.hide()
		track.clear()
		track.append(p)
		previous=p
		return 0.
	previous=p
	if p.distance_squared_to(track.back())>.12*.12:track.append(p)
	var gap:=GAP
	var at:=p
	var ahead:=p
	for i in range(track.size()-1,-1,-1):
		var length:=at.distance_to(track[i])
		if length>=gap:
			at=at.move_toward(track[i],gap)
			ahead=track[mini(i+7,track.size()-1)]
			if i>1:track=track.slice(i)
			break
		gap-=length
		at=track[i]
	if track.size()<3 or at.distance_squared_to(p)<2.75*2.75 or not w.data.land(at):
		wagon.hide()
		return metres
	var motion:=at.distance_to(g.xz(wagon.position)) if wagon.visible else 0.
	wagon.position=g.floor_pos(at)
	g.aim(wagon,at.direction_to(ahead))
	var lead:Vector2=g.xz(porter.global_position)
	wagon.visible=w.data.land(lead) and lead.distance_squared_to(p)>1.3*1.3
	porter.walking(motion>.001)
	if motion>0.:
		for axle in wheels:axle.rotation.x-=motion/RADIUS
	return metres

# Merge the cart and both wheel pairs into three vertex-colour surfaces.
func _begin():
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)

func _finish(parent:Node3D,pos:Vector3)->MeshInstance3D:
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.81
	node.material_override=mat
	parent.add_child(node)
	node.position=pos
	st=null
	return node

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
	st.set_color(tint)
	for point in [a,b,c,a,c,d]:st.add_vertex(point)

func _box(center:Vector3,size:Vector3,tint:Color,angle:=0.):
	var axes:=[Vector3.RIGHT*size.x*.5,Vector3.UP.rotated(Vector3.RIGHT,angle)*size.y*.5,Vector3.BACK.rotated(Vector3.RIGHT,angle)*size.z*.5]
	for i in 3:
		var u:Vector3=axes[(i+1)%3]
		var v:Vector3=axes[(i+2)%3]
		for sign_n in [-1,1]:
			var p:Vector3=center+sign_n*axes[i]
			var a:Vector3=u*sign_n
			_quad(p-a-v,p-a+v,p+a+v,p+a-v,tint)

func _build(parent:Node3D):
	wagon=Node3D.new()
	wagon.name="Обоз"
	parent.add_child(wagon)
	porter=preload("res://folk/npc.gd").new()
	wagon.add_child(porter)
	porter.setup("merchant")
	porter.position.z=-1.52
	_begin()
	_box(Vector3(0,.49,0),Vector3(1.04,.14,1.53),WOOD)
	for sign_x in [-1,1]:
		var x:float=sign_x*.44
		_box(Vector3(x*.8,.58,-1.23),Vector3(.058,.074,1.32),WOOD,.22)
		for j in 3:_box(Vector3(x,.625+j*.143,0),Vector3(.076,.133,1.47),WOOD.lightened(.07*j))
		for z in [-.67,.67]:
			_box(Vector3(x*1.11,.76,z),Vector3(.06,.53,.069),IRON)
			_box(Vector3(x*1.11,1.,z),Vector3(.083,.084,.085),BRASS)
		_box(Vector3(0,.76,sign_x*.69),Vector3(.85,.38,.07),WOOD)
	_box(Vector3(0,.98,0),Vector3(.69,.46,1.03),LINEN)
	for j in 10:
		var prev:=Vector3(cos(PI*j/10.)*.56,.95+sin(PI*j/10.)*.52,0.)
		var next:=Vector3(cos(PI*(j+1)/10.)*.56,.95+sin(PI*(j+1)/10.)*.52,0.)
		for span in [[-.85,-.76,BRASS],[-.76,-.28,TARP],[-.28,-.19,LINEN],[-.19,.19,TARP.darkened(.19)],[.19,.28,LINEN],[.28,.76,TARP],[.76,.85,BRASS]]:
			var a:Vector3=Vector3.BACK*span[0]
			var b:Vector3=Vector3.BACK*span[1]
			_quad(prev+a,prev+b,next+b,next+a,span[2])
	_finish(wagon,Vector3.ZERO)
	for z in [-.47,.47]:
		_begin()
		_box(Vector3.ZERO,Vector3(1.33,.092,.092),IRON)
		for sign_x in [-1,1]:
			var hub:=Vector3(sign_x*.601,0,0)
			_box(hub,Vector3(.179,.14,.14),BRASS)
			for i in 4:_box(hub,Vector3(.062,RADIUS*1.82,.044),WOOD,PI*i/4.)
			for i in 16:
				var a:=TAU*i/16.
				var spoke:=Vector3.UP.rotated(Vector3.RIGHT,a)
				_box(hub+spoke*(RADIUS-.03),Vector3(.101,.056,.132),IRON,a)
		wheels.append(_finish(wagon,Vector3(0,RADIUS,z)))
