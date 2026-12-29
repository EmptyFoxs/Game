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
var guard34:=false
var bare34:=false
var fold:=0.
var gathered:bool:
	get:return fold>0.
var exposure:=Vector3.ZERO # water held in wool, snow cover, fresh rain
var wind:=Vector3.ZERO

# Climate samples arrive at 8 Hz on the travel clock. Match the drift of
# fall.gdshader, so turning around can put the same gust on the other rail.
func weather(rain:float,snow:float,wet:float,clock:float,dt:float,first:bool):
	var drizzle:=clampf(rain,0.,1.)
	var flakes:=clampf(snow,0.,1.)
	var cover:=flakes
	if not first:
		var rate:=.35 if flakes>exposure.y else .16+1.4*drizzle
		cover=lerpf(exposure.y,flakes,1.-exp(-maxf(dt,0.)*rate))
	var next:=Vector3(clampf(wet,0.,1.),cover,drizzle)
	# Don't keep the wet shader path alive for infinitesimal residuals.
	for i in 3:
		if next[i]<.002:next[i]=0.
	if exposure!=next:
		exposure=next
		thread.set_shader_parameter("weather28",exposure)
	if drizzle+flakes<.016:
		wind=Vector3.ZERO
		return
	var gust:=.74+.18*sin(1.41*clock)+.08*sin(3.47*clock)
	wind=(Vector3(.916,0.,-.4)*drizzle+Vector3(.991,0.,-.129)*flakes).limit_length()*gust

func clear_weather():
	wind=Vector3.ZERO
	exposure=Vector3.ZERO
	if thread:thread.set_shader_parameter("weather28",exposure)

# Remove triangles weighted to the imported two-joint cloak. Keep the order
# of the surfaces so per-character overrides (including dyes) remain valid.
static func _unlined(mesh:ArrayMesh,skin:Skin,field_guard:bool,bare:=false)->ArrayMesh:
	var id:="%d/%d/%d"%[mesh.get_instance_id(),int(field_guard),int(bare)]
	if bodies.has(id):return bodies[id]
	var hidden:=PackedByteArray()
	hidden.resize(skin.get_bind_count())
	for i in hidden.size():
		var bone:=skin.get_bind_name(i)
		hidden[i]=int(bone in [&"mantle",&"hem"] or (bare and bone in [&"head",&"crest_dwarf",&"crest_elf"]))
	# Clear the old ceremonial red horsehair and gold cage only on
	# the combat helmet. Leave race emblems and the steel visor intact.
	var helm:=-1
	var chest:=-1
	var blade:=-1
	var shield:=-1
	if not field_guard:
		# The new coats replace the entire fixed chest. Keep the imported
		# garment on the legs, face, upper arms and equipment sockets.
		for i in hidden.size():
			if skin.get_bind_name(i)==&"chest":hidden[i]=1
	if field_guard:
		for i in hidden.size():
			match skin.get_bind_name(i):
				&"head":helm=i
				&"chest":chest=i
				&"weapon":blade=i
				&"handslot.l":shield=i
	var out:=ArrayMesh.new()
	for i in mesh.get_surface_count():
		var surf:=mesh.surface_get_name(i)
		var a:=mesh.surface_get_arrays(i)
		if surf in ["Leather","Plate"]:
			preload("res://tailor28/grip.gd").unglove(a,skin,surf)
		if bare or not field_guard or surf in ["Shadow","Inlay","Cloth","Plate","Edge","Leather","Rune","Mail"]:
			var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
			var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
			var f:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			var ids:=PackedInt32Array()
			for k in range(0,f.size(),3):
				var at:=4*f[k]
				if b[at]==helm and surf in ["Inlay","Cloth","Rune","Edge"]:continue
				if b[at]==chest and surf in ["Plate","Edge","Inlay","Rune","Mail","Shadow","Cloth"]:continue
				# Replace the entire blade, guard and kite, keeping the old
				# leather handles and the wrist. No intersecting decorated hull.
				if b[at]==blade and surf!="Leather":continue
				if b[at]==shield:
					var q:Vector3=skin.get_bind_pose(shield)*pts[f[k]]
					if surf not in ["Shadow","Leather"] or q.z>.124 or absf(q.x)>.12 or absf(q.y)>.12:continue
				if (hidden[b[at]] and w[at]>0.) or (hidden[b[at+1]] and w[at+1]>0.):continue
				ids.append(f[k])
				ids.append(f[k+1])
				ids.append(f[k+2])
			# Void and Portrait may consist entirely of helmet parts. A
			# degenerate triangle preserves material indices without a face.
			a[Mesh.ARRAY_INDEX]=ids if not ids.is_empty() else PackedInt32Array([0,0,0])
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
		source.mesh=_unlined(source.mesh,source.skin,guard34,bare34)

func take_off(a):
	clear_weather()
	if is_instance_valid(cloth):
		a._parts.erase(cloth)
		unpin(a._parts[0])
		if not guard34:_old_court(a._parts[0],true)
	if is_instance_valid(rig):rig.free()
	rig=null
	cloth=null
	thread=null
	tier=-1

func palette(a):
	thread.set_shader_parameter("wool",a._garb.Cloth.albedo_color)
	thread.set_shader_parameter("braid",a._garb.Inlay.albedo_color)

static func _point(job:int,u:float,v:float)->Vector3:
	if job==0:
		# Short on the sword side, swept clear of the trailing boot on
		# the other. Gather the weave at the yoke, release below the belt.
		var billow:=v*v
		var width:=.213+.155*v+.096*billow
		var phase:=u*10.4+.63*sin(4.3*u+2.9*v)+1.68*v+.91*sin(3.3*v-1.2*u)
		var roll:=cos(phase)-.25*sin(phase*2.+v)
		var pleat:=roll*(.021+.026*v)+.007*sin(u*29.-6.*v)
		var scallop:=.052*u*u-.111*u+.029*sin(6.*u+.3)+.014*roll+.006*sin(27.*u)
		var x:=u*width+.245*pow(maxf(v,0.),1.38)+.014*roll*v
		var depth:=.132+.323*v+.166*billow+.076*sin(v*PI)
		var z:=-depth+.091*u*u+.042*billow*u+pleat
		return Vector3(x,-.034-v*1.046+scallop*pow(maxf(v,0.),3.),z)
	var h:float=[1.257,1.31,.793][job]
	var width:float=[.559,.467,.446][job]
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

func _old_court(item:MeshInstance3D,show_old:bool):
	var old:=item.get_parent().get_node_or_null("CourtMantle") as MeshInstance3D
	if old:old.visible=show_old

func fit(a,level:int):
	var bare:bool=a._job==0 and bool(a.get_meta(&"bare34",false))
	if level==tier and bare==bare34:return
	var item:MeshInstance3D=a._parts[0]
	guard34=a._job==0
	if not guard34:_old_court(item,false)
	if bare!=bare34:
		# Always filter the pristine imported body, never a previous cut.
		unpin(item)
		bare34=bare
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
		thread.set_shader_parameter("felt33",preload("res://actors/wool.png"))
		thread.set_shader_parameter("order",a._job)
		thread.set_shader_parameter("weather28",exposure)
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

func _gather(amount:float):
	if amount==fold:return
	fold=amount
	# Keep the yoke pinned and draw both edges into folds towards the
	# narrow stern. Hitch up the trailing section clear of the lamps.
	for col in COLS:
		for r in range(1,ROWS):
			var k:=col*ROWS+r
			var p:=rig.get_bone_rest(k).origin
			p.x+=(1.-col)*.067*fold
			if guard34:
				# The broad field cloak must also clear both lanterns on
				# the short skiff. Tuck the free cloth up under the belt.
				if r<4:p.x-=.054*fold
				if r>=2:p.y*=1.-.34*fold
			elif r>=2:p.y*=1.-.16*fold
			rig.set_bone_pose_position(k,p)

# Damped hinges, integrated at a bounded step even after an OS pause.
# Lower hinges are softer. The outers lag independently on turns.
func update(a,dt:float,mount_speed:=0.,riding:=false,helm:=0.,saddle_blend:=-1.):
	rig.transform=a._rig.get_bone_global_pose(a._mantle)
	# The hem used to jump a full fold on the frame the vehicle changed.
	# Follow the rider's seat fraction even when a landing is interrupted.
	var land:=float(riding) if saddle_blend<0. else clampf(saddle_blend,0.,1.)
	_gather(1.-land if a._seated else 0.)
	if dt<=0. and not a._seated:return
	var stride:float=TAU*a._stride_phase
	var turn:float=clampf(a._turn+a._pivot,-1.,1.)
	var pace:float=clampf(a._speed*.215,0.,1.)
	var sway:float=a._gait_weight*sin(stride)
	var strike:float=sin(PI*a._progress) if a._state=="attack" else 0.
	var roll:float=sin(PI*a._progress) if a._state=="dodge" else 0.
	var hit:float=clampf(a._recoil*4.,0.,1.)*a._hit_side
	var lift:float=.47*pace+.47*roll+.15*strike+.07*absf(sway)+.11*a._pitch
	if a._job==0 and a._state=="block":
		lift+=.146*smoothstep(.0,.18,a._progress)*(1.-smoothstep(.48,.97,a._progress))
	if a._seated:lift=.47+.2*clampf(mount_speed,0.,1.)
	var drag:float=-turn*.34+strike*(a._progress-.5)*.8+hit*.21+sway*.074
	# Steering, not the stale yaw from the last footfall, drives the
	# lag of the hem. The rider's sway includes trot as well as banking.
	if guard34 and not a._seated:
		# The weight of the stitched hem makes it lag behind the sword.
		if a._state=="block":
			drag+=.213*smoothstep(.0,.14,a._progress)*(1.-smoothstep(.58,.99,a._progress))
		drag+=.051*sin(a._time*2.13)*(.42+.58*pace)
	if a._seated:
		drag=helm*mount_speed*lerpf(.21,-.16,fold)
		lift+=.15*fold
		pace=lerpf(pace,mount_speed,fold)
	# Water weighs down the hem and damps oscillation. Keep enough clearance
	# for the saddle. The skeleton basis includes the animated shoulder tilt.
	var weight:=minf(1.,exposure.x+.48*exposure.y)
	var crosswind:=0.
	var headwind:=0.
	if wind!=Vector3.ZERO:
		var frame:=rig.global_basis
		crosswind=frame.x.normalized().dot(wind)
		headwind=-frame.z.normalized().dot(wind)
	lift*=1.-weight*(.11 if a._seated else .24)
	drag*=1.-.19*weight
	var flutter:=(.018+.027*pace)*(1.-.52*weight)+.034*wind.length()
	var elapsed:=clampf(dt,0.,.1)
	var steps:=maxi(1,ceili(elapsed*90.))
	var h:=elapsed/steps
	for col in COLS:
		var side:=col-1.
		for r in ROWS:
			var k:=col*ROWS+r
			var air:float=sin(a._time*4.2-r*1.04+side*1.33)*flutter
			var goal:=Vector3(lift*(.41-.079*r)+side*drag*.115+air,.12*drag+air*.45,.275*drag+air*.54)
			if wind!=Vector3.ZERO:
				# A following wind presses the cape against the back, never
				# through it. The loose lower rows can drift further sideways.
				goal.x+=maxf(-.017,headwind*.113)+.041*absf(crosswind)
				goal.z+=crosswind*(.067+.012*r)
				goal.y+=crosswind*(.045-.024*side)
			if gathered:
				goal.y*=1.-.69*fold
				goal.z*=1.-.53*fold
			if a._state=="dead":goal=Vector3.ZERO
			var stiffness:=(246.-35.*r)*(1.-.24*weight)
			var damping:=(23.-3.*r)*(1.+.21*weight)
			if guard34 and not a._seated:
				stiffness*=.79
				damping*=.96
			var p:=bends[k]
			var v:=speeds[k]
			for i in steps:
				v+=((goal-p)*stiffness-damping*v)*h
				p+=v*h
			# A unilateral contact at the back of the seat also holds on
			# the first frame, before the springs advance in a static preview.
			if a._seated:
				var stop:float=lerpf(.205,.246,fold)-r*.052
				if p.x<stop:
					p.x=stop
					v.x=maxf(0.,v.x)
				if gathered:
					var side_limit:=lerpf(.21,.021,fold)
					var roll_limit:=lerpf(.21,.035,fold)
					p.y=clampf(p.y,-side_limit,side_limit)
					p.z=clampf(p.z,-roll_limit,roll_limit)
			p.x=clampf(p.x,-.054,.30)
			p.z=clampf(p.z,-.21,.21)
			bends[k]=p
			speeds[k]=v
			rig.set_bone_pose_rotation(k,Quaternion.from_euler(p))
