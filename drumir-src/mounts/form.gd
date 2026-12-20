extends RefCounted
# Small baked surfaces. One draw call per articulated part, including its ornaments.
var points:=PackedVector3Array()
var normals:=PackedVector3Array()
var colors:=PackedColorArray()

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color,out:=Vector3.ZERO):
	var n:Vector3=(c-a).cross(b-a).normalized()
	if n.is_zero_approx():return
	if n.dot(out)<0:
		var old:=c
		c=b
		b=old
		n=-n
	var tint:=color.srgb_to_linear()
	points.append(a)
	points.append(b)
	points.append(c)
	for i in 3:
		normals.append(n)
		colors.append(tint)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,color:Color,out:=Vector3.ZERO):
	tri(a,b,c,color,out)
	tri(a,c,d,color,out)

func block(center:Vector3,size:Vector3,color:Color,angles:=Vector3.ZERO):
	var x:=Basis.from_euler(angles).x*size.x*.5
	var y:=Basis.from_euler(angles).y*size.y*.5
	var z:=Basis.from_euler(angles).z*size.z*.5
	for side in [-1,1]:
		var p:Vector3=center+z*side
		quad(p-x-y,p-x+y,p+x+y,p+x-y,color,p-center)
		p=center+y*side
		quad(p-x-z,p-x+z,p+x+z,p+x-z,color,p-center)
		p=center+x*side
		quad(p-z-y,p-z+y,p+z+y,p+z-y,color,p-center)

func rod(a:Vector3,b:Vector3,ra:float,rb:float,color:Color,n:=7):
	var e:=a.direction_to(b)
	var x:=e.cross(Vector3.BACK if absf(e.z)<.93 else Vector3.RIGHT).normalized()
	var y:=e.cross(x)
	var p:=x
	for i in range(1,n+1):
		var u:=TAU*i/n
		var q:=cos(u)*x+sin(u)*y
		quad(a+ra*p,b+rb*p,b+rb*q,a+ra*q,color,p+q)
		if ra>.0002:tri(a,a+p*ra,a+q*ra,color,-e)
		if rb>.0002:tri(b,b+q*rb,b+p*rb,color,e)
		p=q

# Each cross section is perpendicular to the local path.
# The path bends in the sagittal plane, so X stays horizontal.
func profile(path:Array,width:Array,depth:Array,tint:Color,n:=12,shade:=.16):
	var prev:=[]
	for i in path.size():
		var p:Vector3=path[i]
		var along:Vector3=path[maxi(i-1,0)].direction_to(path[mini(i+1,path.size()-1)])
		var up:=along.cross(Vector3.RIGHT).normalized()
		var lateral:=up.cross(along)
		if lateral.length_squared()<.5:
			lateral=Vector3.UP
			up=along.cross(lateral)
		var ring:=[]
		for j in n:
			var u:=TAU*j/n
			ring.append(p+lateral*cos(u)*width[i]+up*sin(u)*depth[i])
		if i>0:
			var center:Vector3=(path[i-1]+p)*.5
			for j in n:
				var k:=(j+1)%n
				var norm:Vector3=(prev[j]+prev[k]+ring[k]+ring[j])*.25-center
				var light:=maxf(0.,-.1-norm.normalized().y)
				quad(prev[j],prev[k],ring[k],ring[j],tint.darkened(light*shade),norm)
		if i==0 or i==path.size()-1:
			for j in n:tri(p,ring[j],ring[(j+1)%n],tint,-along if i==0 else along)
		prev=ring

func orb(p:Vector3,rad:Vector3,tint:Color,n:=10,steps:=6):
	var path:=[]
	var rx:=[]
	var rz:=[]
	for i in range(steps+1):
		var a:=-PI*.5+PI*i/steps
		path.append(p+Vector3.UP*rad.y*sin(a))
		rx.append(maxf(.0001,rad.x*cos(a)))
		rz.append(maxf(.0001,rad.z*cos(a)))
	profile(path,rx,rz,tint,n)

func finish()->ArrayMesh:
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_NORMAL]=normals
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=false
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.70
	mat.metallic=.08
	mat.metallic_specular=.36
	m.surface_set_material(0,mat)
	points=PackedVector3Array()
	normals=PackedVector3Array()
	colors=PackedColorArray()
	return m

func place(parent:Node3D,name:String,geo:Mesh=null)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=name
	node.mesh=geo if geo!=null else finish()
	parent.add_child(node)
	return node
