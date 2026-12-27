extends RefCounted
## A small, independent cape armature. No mutations of imported animation
## tracks or skin bind tables. Only the shoulder frame follows the main rig.
const PRINT=preload("res://tailor28/brocade.gdshader")
const COLS:=3
const ROWS:=5
const REST:=&"windward_original"
static var patterns:={}
static var bodies:={}
var rig:Skeleton3D
var cloth:MeshInstance3D
var bends:=PackedVector3Array()
var speeds:=PackedVector3Array()
var thread:ShaderMaterial
var tier:=-1

# Remove triangles weighted to the imported two-joint cloak. Keep the order
# of the surfaces so per-character overrides (including dyes) remain valid.
static func _unlined(mesh:ArrayMesh,skin:Skin)->ArrayMesh:
	var id:=mesh.get_instance_id()
	if bodies.has(id):return bodies[id]
	var hidden:=PackedByteArray()
	hidden.resize(skin.get_bind_count())
	for i in hidden.size():hidden[i]=int(skin.get_bind_name(i) in [&"mantle",&"hem"])
	var out:=ArrayMesh.new()
	for i in mesh.get_surface_count():
		var surf:=mesh.surface_get_name(i)
		var a:=mesh.surface_get_arrays(i)
		if surf in ["Shadow","Inlay","Cloth"]:
			var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
			var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
			var f:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			var ids:=PackedInt32Array()
			for k in range(0,f.size(),3):
				var at:=4*f[k]
				if (hidden[b[at]] and w[at]>0.) or (hidden[b[at+1]] and w[at+1]>0.):continue
				ids.append(f[k])
				ids.append(f[k+1])
				ids.append(f[k+2])
			a[Mesh.ARRAY_INDEX]=ids
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		out.surface_set_name(i,surf)
		out.surface_set_material(i,mesh.surface_get_material(i))
	bodies[id]=out
	return out

static func unpin(source:MeshInstance3D):
	if source.has_meta(REST):
		source.mesh=source.get_meta(REST)
		source.remove_meta(REST)

func pin(source:MeshInstance3D):
	if not source.has_meta(REST):
		source.set_meta(REST,source.mesh)
		source.mesh=_unlined(source.mesh,source.skin)

func take_off(a):
	if is_instance_valid(cloth):
		a._parts.erase(cloth)
		unpin(a._parts[0])
	if is_instance_valid(rig):rig.free()
	rig=null
	cloth=null
	thread=null
	tier=-1

func palette(a):
	thread.set_shader_parameter("wool",a._garb.Cloth.albedo_color)
	thread.set_shader_parameter("braid",a._garb.Inlay.albedo_color)

static func _point(job:int,u:float,v:float)->Vector3:
	var h:float=[1.257,1.31,.793][job]
	var width:float=[.508,.467,.446][job]
	var wave:=cos(PI*(4.4*u+.19*v+.08*sin(4.*u+v*PI)))
	var notch:float=pow(v,5.)*([.124*u*u,.155*absf(u),.147*(1.-absf(u))][job]+.023*wave)
	var x:=u*lerpf(.23,width,pow(v,.81))
	var z:=-.114-.351*v-.069*sin(PI*v)+.068*u*u+wave*(.016+.015*v)
	return Vector3(x,-.034-v*(h-.034)+notch,z)

static func _pattern(job:int,ultra:bool)->ArrayMesh:
	var key:=job*2+int(ultra)
	if patterns.has(key):return patterns[key]
	var nx:=56 if ultra else 32
	var ny:=31 if ultra else 18
	var points:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var joints:=PackedInt32Array()
	var weights:=PackedFloat32Array()
	var faces:=PackedInt32Array()
	for row in ny+1:
		var v:=float(row)/ny
		var r:=mini(ROWS-2,floori(v*(ROWS-1)))
		var fr:=v*(ROWS-1)-r
		for i in nx+1:
			var u:=float(i)/nx
			var x:=2.*u-1.
			var p:=_point(job,x,v)
			var tangent:=_point(job,x+.001,v)-p
			var down:=_point(job,x,v+.001)-p
			points.append(p)
			normals.append(tangent.cross(down).normalized())
			uv.append(Vector2(u,v))
			# Bilinear weighting between two neighbouring rails and joints.
			var c:=mini(COLS-2,floori(u*(COLS-1)))
			var fc:=u*(COLS-1)-c
			var left:=c*ROWS+r
			joints.append_array([left,left+1,left+ROWS,left+ROWS+1])
			weights.append_array([(1.-fr)*(1.-fc),fr*(1.-fc),(1.-fr)*fc,fr*fc])
			if row and i:
				var j:=points.size()-1
				faces.append_array([j-nx-2,j-1,j-nx-1,j-nx-1,j-1,j])
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=points
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_INDEX]=faces
	a[Mesh.ARRAY_BONES]=joints
	a[Mesh.ARRAY_WEIGHTS]=weights
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_name(0,"Windward")
	patterns[key]=mesh
	return mesh

func fit(a,level:int):
	if level==tier:return
	var item:MeshInstance3D=a._parts[0]
	pin(item)
	tier=level
	if not is_instance_valid(rig):
		rig=Skeleton3D.new()
		rig.name="CapeSkeleton28"
		a._rig.add_child(rig)
		bends.resize(COLS*ROWS)
		speeds.resize(COLS*ROWS)
		for col in COLS:
			var last:=Vector3.ZERO
			for r in ROWS:
				var id:=rig.add_bone("Rail%d_%d"%[col,r])
				var p:=_point(a._job,col-1.,r/float(ROWS-1))
				if r:rig.set_bone_parent(id,id-1)
				rig.set_bone_rest(id,Transform3D(Basis.IDENTITY,p-last))
				rig.reset_bone_pose(id)
				last=p
		rig.transform=a._rig.get_bone_global_pose(a._mantle)
		cloth=MeshInstance3D.new()
		cloth.name="Windward"
		rig.add_child(cloth)
		cloth.skin=rig.create_skin_from_rest_transforms()
		cloth.skeleton=NodePath("..")
		thread=ShaderMaterial.new()
		thread.shader=PRINT
		thread.set_shader_parameter("order",a._job)
		cloth.material_override=thread
		cloth.material_overlay=item.material_overlay
		if item.material_override:
			cloth.material_override=item.material_override
			cloth.cast_shadow=item.cast_shadow
		cloth.extra_cull_margin=.57
		a._parts.append(cloth)
	cloth.mesh=_pattern(a._job,level==3)
	thread.set_shader_parameter("close_up",level==3)
	palette(a)

# Damped hinges, integrated at a bounded step even after an OS pause.
# Lower hinges are softer. The outers lag independently on turns.
func update(a,dt:float,mount_speed:=0.):
	rig.transform=a._rig.get_bone_global_pose(a._mantle)
	if dt<=0.:return
	var stride:float=TAU*a._stride_phase
	var turn:float=clampf(a._turn+a._pivot,-1.,1.)
	var pace:float=clampf(a._speed*.215,0.,1.)
	var sway:float=a._gait_weight*sin(stride)
	var strike:float=sin(PI*a._progress) if a._state=="attack" else 0.
	var roll:float=sin(PI*a._progress) if a._state=="dodge" else 0.
	var hit:float=clampf(a._recoil*4.,0.,1.)*a._hit_side
	var lift:float=.47*pace+.47*roll+.15*strike+.07*absf(sway)+.11*a._pitch
	if a._seated:lift=.47+.2*clampf(mount_speed,0.,1.)
	var drag:float=-turn*.34+strike*(a._progress-.5)*.8+hit*.21+sway*.074
	var elapsed:=minf(dt,.1)
	var steps:=ceili(elapsed*90.)
	var h:=elapsed/steps
	for col in COLS:
		var side:=col-1.
		for r in ROWS:
			var k:=col*ROWS+r
			var air:float=sin(a._time*4.2-r*1.04+side*1.33)*(.018+.027*pace)
			var goal:=Vector3(lift*(.41-.079*r)+side*drag*.115+air,.12*drag+air*.45,.275*drag+air*.54)
			if a._state=="dead":goal=Vector3.ZERO
			var stiffness:=246.-35.*r
			var damping:=23.-3.*r
			var p:=bends[k]
			var v:=speeds[k]
			for i in steps:
				v+=((goal-p)*stiffness-damping*v)*h
				p+=v*h
			p.x=clampf(p.x,-.054,.30)
			p.z=clampf(p.z,-.21,.21)
			bends[k]=p
			speeds[k]=v
			rig.set_bone_pose_rotation(k,Quaternion.from_euler(p))
