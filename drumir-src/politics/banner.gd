extends RefCounted

var node:MeshInstance3D
var tools:SurfaceTool

static func _circle(center:Vector2,r:float)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for i in 16:pts.append(center+Vector2.from_angle(i*TAU/16.)*r)
	return pts

static func paths(n:int)->Array:
	var result:=[]
	var pts:=PackedVector2Array()
	match n:
		0:
			for i in 19:pts.append(Vector2.from_angle(lerpf(-1.03,-5.25,i/18.))*15.)
			for i in 15:pts.append(Vector2(8,0)+Vector2.from_angle(lerpf(1.54,4.74,i/14.))*12.)
			result.append(pts)
			result.append(_circle(Vector2(8,0),3.))
		1:result.append(PackedVector2Array([Vector2(-13,14),Vector2(-9,0),Vector2(-12,-5),Vector2(-12,-14),Vector2(-7,-14),Vector2(-7,-9),Vector2(-2,-9),Vector2(-2,-14),Vector2(2,-14),Vector2(2,-9),Vector2(7,-9),Vector2(7,-14),Vector2(12,-14),Vector2(12,-5),Vector2(9,0),Vector2(13,14)]))
		2:
			result.append(_circle(Vector2(0,6),9))
			for j in 4:result.append(_circle(Vector2(-12+j*8, -4 if j in [0,3] else -11),3.6))
		3:
			for i in 12:
				var p:=Vector2.from_angle(i*TAU/12.)
				var q:=Vector2.from_angle((i+1)*TAU/12.)
				result.append(PackedVector2Array([p*9.,p*15.,q*15.,q*9.]))
			result.append(_circle(Vector2.ZERO,4))
		4:
			for group in [[[-4,-3],[4,-3],[2,15],[-2,15]],[[-13,-14],[13,-14],[13,-4],[-13,-4]]]:
				var shape:=PackedVector2Array()
				for v in group:shape.append(Vector2(v[0],v[1]).rotated(.64))
				result.append(shape)
		5:
			for j in 16:pts.append(Vector2.from_angle(j*PI/8.)*(17. if j%2==0 else 8.))
			result.append(pts)
		6:result.append(PackedVector2Array([Vector2(0,-16),Vector2(13,-4),Vector2(0,16),Vector2(-13,-4)]))
		7:
			for i in 13:pts.append(Vector2(sin(i*PI/6.)*8-4,-13+i*2))
			for i in range(12,-1,-1):pts.append(Vector2(sin(i*PI/6.)*8+3,-13+i*2))
			result.append(pts)
			result.append(_circle(Vector2(4,-11),5))
	return result

func attached(root)->bool:return is_instance_valid(node) and node.get_parent()==root

func clear():
	if is_instance_valid(node):
		node.hide()
		node.queue_free()
	node=null

func _patch(poly:PackedVector2Array,col:Color,origin:Vector3,scale:float):
	tools.set_color(col)
	for i in Geometry2D.triangulate_polygon(poly):
		tools.add_vertex(origin+Vector3(poly[i].x,-poly[i].y,0)*scale)

func place(parent,center:Vector2,state:Dictionary):
	clear()
	node=MeshInstance3D.new()
	node.name="ClanBanner"
	parent.add_child(node)
	node.position=Vector3(center.x+.16,0,center.y+1.57)
	node.rotation.y=-.44
	tools=SurfaceTool.new()
	tools.begin(Mesh.PRIMITIVE_TRIANGLES)
	tools.set_smooth_group(-1)
	var gold:=Color("eec27b")
	for j in 8:
		var a:=Vector3(cos(j*PI/4.),0,sin(j*PI/4.))*.077
		var b:=Vector3(cos((j+1)*PI/4.),0,sin((j+1)*PI/4.))*.077
		var tip:=Vector3.UP*3.86
		tools.set_color(Color("6b442b"))
		for p in [a,a+tip,b,b,a+tip,b+tip]:tools.add_vertex(p)
		tools.set_color(gold)
		for p in [a*1.35+tip,tip+Vector3.UP*.4,b*1.35+tip]:tools.add_vertex(p)
	var layout:=PackedVector2Array([Vector2(-1,0),Vector2(-1.1,1.58),Vector2(-.5,1.29),Vector2(.1,1.58),Vector2(.1,0)])
	var top:=Vector3(0,3.8,0)
	_patch(layout,state.color.darkened(.21),top,1.)
	_patch(PackedVector2Array([Vector2(-1.15,-.06),Vector2(-1.15,.03),Vector2(.14,.03),Vector2(.14,-.06)]),gold,top+Vector3.BACK*.01,1.)
	for sign_z in [-1,1]:
		var origin:=top+Vector3(-.5,-.65,.012*sign_z)
		_patch(_circle(Vector2.ZERO,17),Color("202330"),origin,.029)
		for shape in paths(state.emblem):_patch(shape,state.color.lightened(.3),origin+Vector3.BACK*.01*sign_z,.025)
		if state.siege:_patch(PackedVector2Array([Vector2(-1,.03),Vector2(-1,.24),Vector2(.1,.24),Vector2(.1,.03)]),Color("ee373b"),top+Vector3.BACK*.015*sign_z,1.)
	# One gold-edged pennon per built level, on the same batched mesh.
	for n in state.get("development",0):
		var pennant:=top+Vector3(.06,-.2-.34*n,0)
		var pin:=PackedVector2Array([Vector2(0,0),Vector2(.59,.04),Vector2(.43,.15),Vector2(.59,.27),Vector2(0,.27)])
		_patch(pin,gold,pennant,1.)
		_patch(pin,Color("65d9c0") if n%2==0 else state.color,pennant+Vector3(0,-.038,.012),.72)
	tools.generate_normals()
	node.mesh=tools.commit()
	tools=null
	var cloth:=StandardMaterial3D.new()
	cloth.vertex_color_use_as_albedo=true
	cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
	node.material_override=cloth
