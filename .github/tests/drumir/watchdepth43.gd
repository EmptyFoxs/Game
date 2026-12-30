extends "prismdepth42.gd"

# Inherit the real HUD route, including the duel in the White Watch
# and the ordered runes at the Cape. Compare the moving part with its
# fixed frame at the lever, during the stroke and after reloading.
const STROKES={
	250:[.678,0.,.847], 251:[-.593,0.,1.861],
	252:[.753,0.,.889], 254:[.739,0.,.756],
	260:[.526,PI*.75,1.15], 261:[-.501,-PI*1.5,1.631],
	262:[.441,PI*.4,1.199], 264:[.628,-PI*.5,1.205]
}
var sweeps:=0

func covered(h,key:int)->bool:
	# Frost emblem, former paddle line or wick. Ignore the axle when
	# probing the rotating assemblies by testing off the centre line.
	var p:=Vector3(.021 if key<260 else .229,STROKES[key][2],0.)
	var local:Transform3D=h._drive.transform.affine_inverse()*h._mount
	var eye:=local*(p+Vector3.BACK*1.1)
	var target:=local*(p+Vector3.FORWARD*.47)
	var faces:PackedVector3Array=h._drive.mesh.get_faces()
	for i in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(eye,target,faces[i],faces[i+1],faces[i+2])!=null:
			return true
	return false

func check_pose(h,key:int):
	var pose:Transform3D=h._mount.affine_inverse()*h._drive.transform
	var t:=smoothstep(0.,1.,h._stroke)
	var spec:Array=STROKES[key]
	verify(pose.origin.is_equal_approx(Vector3.UP*spec[0]*t),"slide "+str(key))
	verify(pose.basis.is_equal_approx(Basis(Vector3.UP,spec[1]*t)),"turn "+str(key))
	if h._stroke in [0.,1.]:
		verify(covered(h,key)==(h._stroke==0.),"sight line "+str(key)+" stroke "+str(h._stroke))

# Sweep the complete surface in the wall's local space, including
# between the start and end angles where the paddles reach furthest.
func clearance(key:int):
	var extents:=AABB()
	for q in [1,2,3]:
		var plan=Plan.new(key/10,0 if key%10==4 else key%10,13 if key%10==4 else 0)
		var art=Style.new()
		art.compose(plan,q)
		var points:PackedVector3Array=art.moving().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var mount:Transform3D=art.spindle_mount()
		for i in 51:
			var t:=smoothstep(0.,1.,i/50.)
			var pose:=mount*Transform3D(Basis(Vector3.UP,art.spindle_turn*t),art.travel*t)
			for v in points:
				var p:Vector3=pose*v
				if extents==AABB():extents=AABB(p,Vector3.ZERO)
				extents=extents.expand(p)
			sweeps+=1
	verify(extents.position.y>.3 and extents.end.y<2.6,"within stops "+str(key))
	verify(extents.position.z>.09 and extents.end.z<1.10,"clear of wall and aisle "+str(key))
	verify(extents.position.x>-.64 and extents.end.x<.64,"between pillars "+str(key))

func run():
	for key in STROKES:clearance(key)
	print("WATCHDEPTH43 sweeps ",sweeps)
	await expedition("WATCHDEPTH43","W5_REGION",[25,26])
