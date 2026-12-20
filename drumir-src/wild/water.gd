extends RefCounted
var boat:Node3D
var ocean:MeshInstance3D
var wake:MeshInstance3D
var mode:=false
var timer:=0.
var mesh_cache:={}
var style:ShaderMaterial

func mesh(parent:Node3D,m:Mesh,tint:String,p:Vector3,angles:=Vector3.ZERO)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=m
	if not mesh_cache.has(tint):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(tint)
		mat.roughness=.69
		if tint in ["deb853","e9cb74"]:mat.metallic=.6
		mesh_cache[tint]=mat
	n.material_override=mesh_cache[tint]
	parent.add_child(n)
	n.position=p
	n.rotation=angles
	return n
func box(node:Node3D,s:Vector3,c:String,p:Vector3,a:=Vector3.ZERO):
	var m:=BoxMesh.new()
	m.size=s
	return mesh(node,m,c,p,a)

func build(parent:Node3D):
	mode=false
	ocean=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(155,155)
	ocean.mesh=plane
	ocean.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if style==null:
		style=ShaderMaterial.new()
		style.shader=load("res://wild/ocean.gdshader")
	ocean.material_override=style
	parent.add_child(ocean)
	boat=Node3D.new()
	parent.add_child(boat)
	boat.visible=false
	box(boat,Vector3(1.05,.14,2.50),"603d2c",Vector3(0,.01,0))
	for k in range(-4,5):box(boat,Vector3(.99,.035,.256),"977047" if k%2==0 else "805b37",Vector3(0,.095,k*.27))
	for side in [-1,1]:
		var x:float=side*.57
		for i in 3:
			var a:float=0 if i==0 else (.77 if i==1 else -.77)
			var z:float=0 if i==0 else (1.43 if i==1 else -1.43)
			var dist:float=2.28 if i==0 else .86
			var offset:float=x if i==0 else x*.51
			var at:=Vector3(offset,.18 if i==0 else .23,z)
			var rot:=Vector3(0,-a*side,-.16*side)
			box(boat,Vector3(.115,.44,dist),"58301e",at,rot)
			box(boat,Vector3(.135,.045,dist),"deb853",at+Vector3.UP*.22,rot)
			box(boat,Vector3(.12,.06,dist),"143b42",at+Vector3.UP*.11,rot)
		box(boat,Vector3(.085,.12,3.04),"b3854a",Vector3(x,.26,0),Vector3(-.14*side,side*.12,0))
		box(boat,Vector3(1.05,.12,.32),"915a32",Vector3(0,.36,side*.85))
		box(boat,Vector3(.18,.69,.19),"deb853",Vector3(0,.29,side*1.72),Vector3(.22*side,0,0))
	var fin:=CylinderMesh.new()
	fin.height=.6
	fin.top_radius=.03
	fin.bottom_radius=.145
	fin.radial_segments=6
	mesh(boat,fin,"e9cb74",Vector3(0,.84,-1.77),Vector3(-.22,0,0))
	wake=MeshInstance3D.new()
	var mark:=PlaneMesh.new()
	mark.size=Vector2(3.2,5.9)
	wake.mesh=mark
	wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var foam:=ShaderMaterial.new()
	foam.shader=load("res://wild/wake.gdshader")
	wake.material_override=foam
	boat.add_child(wake)
	wake.position=Vector3(0,-.045,.72)
func update(g,pos:Vector2,sailing:bool,dt:float):
	timer+=dt
	ocean.position=Vector3(pos.x,-.08,pos.y)
	if sailing!=mode:
		mode=sailing
		g.notice_time=0
		if sailing:
			g.dismiss()
			g.attack_held=false
			g.buffer=0.
			g.note("На лодке   ·   Высадка у любого берега",2.4)
		else:g.note("Суша   ·   Лодка у берега",1.3)
	boat.visible=sailing
	if sailing:
		boat.position=g.hero.position+Vector3.UP*(.012*sin(timer*2.7))
		boat.rotation=Vector3(.019*sin(timer*2.3),atan2(-g.face.x,-g.face.y),.024*sin(timer*1.7))
		wake.visible=g.state=="run"
		g.hero.pose(dt,"idle",0.)
