extends SceneTree
# Check the imported, weighted boot instead of treating the ankle as its sole.
# The tread is in the barrel's coordinate frame, not the scene's XZ plane.
const Actor=preload("res://actors/actor.gd")
const Beast=preload("res://mounts/beast.gd")
const TOP:=Beast.TREAD.y+Beast.TREAD_SIZE.y*.5
var h:Actor
var points:=PackedVector3Array()
var bones:=PackedInt32Array()
var weights:=PackedFloat32Array()
var ids:=PackedInt32Array()
var bound:Array[Transform3D]=[]
var frames:=0
var hem_step:=0.
var transfer_frames:=0
var vertices:=0
var failures:=0
var checks:=0
var gap:=0.
var strap:=INF
var knee:=INF
var grip:=0.
var wrist_bend:=0.

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	if failures<8:push_error("%d / %d "%[h._job,h._race]+label)
	failures+=1

func bind_boots():
	var part:=h._parts[0]
	points.clear()
	bones.clear()
	weights.clear()
	ids.clear()
	for i in part.skin.get_bind_count():
		ids.append(h._rig.find_bone(part.skin.get_bind_name(i)))
	bound.resize(ids.size())
	for i in part.mesh.get_surface_count():
		var a:=part.mesh.surface_get_arrays(i)
		var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var seen:=PackedByteArray()
		seen.resize(v.size())
		for k in a[Mesh.ARRAY_INDEX]:
			if seen[k]:continue
			seen[k]=1
			var joint:=String(h._rig.get_bone_name(ids[b[4*k]]))
			if not (joint.begins_with("foot.") or joint.begins_with("lowerleg.")):continue
			points.append(v[k])
			for j in 4:
				bones.append(b[k*4+j])
				weights.append(w[k*4+j])
	check(points.size()>100,"boot skin")

func inspect(frame:Transform3D):
	var r:=h._rig
	var local:=frame.affine_inverse()*r.global_transform
	var skin:=h._parts[0].skin
	for i in ids.size():bound[i]=local*r.get_bone_global_pose(ids[i])*skin.get_bind_pose(i)
	var soles:=Vector2(INF,INF)
	for i in points.size():
		var p:=Vector3.ZERO
		for j in range(4*i,4*i+4):
			if weights[j]>0.:p+=(bound[bones[j]]*points[i])*weights[j]
		var side:=int(p.x>0.)
		p.x=absf(p.x)
		if absf(p.x-Beast.TREAD.x)<Beast.TREAD_SIZE.x*.5 and absf(p.z-Beast.TREAD.z)<Beast.TREAD_SIZE.z*.5:
			soles[side]=minf(soles[side],p.y-TOP)
		# Include both leather segments, allowing the thick end radius everywhere.
		var heel:=Vector3(.424,.97,-.016)
		var along:=Geometry3D.get_closest_point_to_segment(p,Vector3(.345,1.32,.02),heel)
		var spur:=Geometry3D.get_closest_point_to_segment(p,heel,Vector3(.424,.956,-.088))
		strap=minf(strap,minf(p.distance_to(along),p.distance_to(spur))-.021)
		# The tier-two shoulder decoration sits directly in front of each knee.
		var armour:=(p-Vector3(.229,1.183,-.522))/Vector3(.13,.25,.238)
		knee=minf(knee,armour.length()-1.)
	vertices+=points.size()
	gap=maxf(gap,maxf(absf(soles.x),absf(soles.y)))
	for side in [-1.,1.]:
		var tag:=".r" if side>0. else ".l"
		var hand:=local*r.get_bone_global_pose(r.find_bone("handslot"+tag)).origin
		var lower:=local*r.get_bone_global_pose(r.find_bone("lowerarm"+tag)).origin
		var wrist:=local*r.get_bone_global_pose(r.find_bone("wrist"+tag)).origin
		var palm:=local*r.get_bone_global_pose(r.find_bone("hand"+tag)).origin
		var angle:=lower.direction_to(wrist).angle_to(wrist.direction_to(palm))
		wrist_bend=maxf(wrist_bend,rad_to_deg(angle))
		grip=maxf(grip,hand.distance_to(Beast.SEAT+Vector3(.15*side,.31,-.52)))
	check((local*r.get_bone_global_pose(h._hips).origin).distance_to(Beast.SEAT)<.001,"hips")
	check(h._seated and not h.stepped,"support")
	frames+=1

func ride(beast:Beast):
	var step:=1./60.
	var loaded:=0.
	var stopping:=0.
	var arc:=0.
	var bend_min:=PI
	var bend_max:=0.
	for j in 75:
		var speed:=7. if j<45 else 0.
		var t:=step if j else 0.
		h.rotation.y-=t*3.2 if j>14 and j<39 else 0.
		h.position-=h.basis.z*speed*t
		beast.mount.transform=h.transform
		var grade:=Vector2(.29,.17) if j<36 else Vector2(-.25,.12)
		var seat:=beast.motion(t,speed*t,grade,1.)
		h.sit(t,seat,true,beast.bend,beast.weight,beast.rider_load())
		var local:=beast.body.global_transform.affine_inverse()*h._rig.global_transform
		var chest:=local*h._rig.get_bone_global_pose(h._chest).origin
		var axis:=h._rig.get_bone_global_pose(h._legs[0][0]).basis.y
		var lower:=h._rig.get_bone_global_pose(h._legs[0][1]).basis.y
		var angle:=axis.angle_to(lower)
		bend_min=minf(bend_min,angle)
		bend_max=maxf(bend_max,angle)
		if j==12:loaded=-chest.z
		if j==35:arc=chest.x
		if j==54:stopping=-chest.z
		if j in [0,12,35,54,74]:inspect(beast.body.global_transform)
	check(loaded>stopping+.07 and arc>.012,"weight shift %s"%str(Vector3(loaded,stopping,arc)))
	check(bend_max-bend_min>.018,"flexion")

# Reverse once mid-transfer. Track the outside edges in pelvis space,
# independent of the boat and saddle displacement measured in crossing.gd.
func transfer():
	var cloth:Skeleton3D=h.cape28.rig
	var last:=[Vector3.INF,Vector3.INF]
	var wheel:=Transform3D(Basis.IDENTITY,Vector3(0.,.53,.27))
	var saddle:=Transform3D(Basis.from_euler(Vector3(.21,0.,-.12)),Beast.SEAT)
	for j in 24:h.sit(1./60.,wheel,false,-.6,.8)
	var course:=range(31)+range(29,13,-1)+range(15,30)+range(28,-1,-1)
	for j in course.size():
		var mix:=smoothstep(0.,30.,float(course[j]))
		var seat:=wheel.interpolate_with(saddle,mix)
		h.sit(1./60.,seat,mix>.5,lerpf(-.6,.65,mix),.8,Vector4(.65,.3,5.,.4),mix)
		var local:=seat.affine_inverse()*h.global_transform.affine_inverse()*cloth.global_transform
		for edge in 2:
			var hem:=local*cloth.get_bone_global_pose(4+10*edge).origin
			if j:hem_step=maxf(hem_step,hem.distance_to(last[edge]))
			last[edge]=hem
		if j in [0,15,30,90]:
			var offset:=cloth.get_bone_pose_position(4).x-cloth.get_bone_rest(4).origin.x
			check(absf(offset-.067*(1.-mix))<.0001,"cloak width")
		transfer_frames+=1
	check(h.cape28.gathered,"back aboard")

func run():
	h=Actor.new()
	root.add_child(h)
	h.setup("hero")
	var host:=Node3D.new()
	root.add_child(host)
	for kind in [1,2]:
		var beast:=Beast.new()
		beast.build(host,kind,2)
		for job in 3:
			for race in 3:
				h.outfit(race,job,job)
				for quality in [0,1,2,3]:
					set_meta(&"rounded23",quality>0)
					set_meta(&"sculpt24",quality)
					h.refit_armour23()
					h.refit_sculpt24()
					bind_boots()
					ride(beast)
					if h.cape28:
						# In live play the wind starts at a per-instance phase.
						# Cover a whole flutter period, independent of node IDs.
						for start in 8:
							h._time=TAU*start/(4.2*8.)
							transfer()
					h.pose(0.,"idle",0.)
		beast.mount.free()
	check(hem_step<.06 and transfer_frames==26208,"cloak transfer")
	check(grip<.001 and wrist_bend<23. and frames==360,"rein and wrist")
	check(gap<.001 and strap>0. and knee>0.,"stirrups, straps and armour")
	h.free()
	host.free()
	print("HEM28 ",transfer_frames," transfer samples, step ",hem_step)
	print("SEAT28 ",checks," checks, ",frames," poses, ",vertices," vertices, max error (sole, rein) ",Vector2(gap,grip)," strap clearance ",strap," wrist ",wrist_bend," failures ",failures)
	quit(int(failures>0))
