extends "anchors34.gd"

# W5 from the approach road to each vault and back. The two-port route uses
# the normal seal and guardian rules inherited from crypts34 and undercroft34.
var observing:=false
var intermediate:=0
var released:={}
var shapes:=[]

func sector()->int:
	return l.region*10+(4 if l.vault else l.level)

# Shoot from the corridor towards the supporting wall, testing triangles of
# the moving part itself rather than the central point or its bounding box.
func covered(h,key:int)->bool:
	var p:Vector3={
		230:Vector3(.007,.623,0),
		231:Vector3(.394,.014,0),
		234:Vector3(.537,.015,0),
		240:Vector3(.188,1.135,0),
		244:Vector3(.139,1.333,0)
	}[key]
	var local:Transform3D=h._drive.transform.affine_inverse()*h._mount
	if key<240:local=local.rotated_local(Vector3.RIGHT,-PI*.5)
	var eye:=local*(p+Vector3.BACK*1.1)
	var target:=local*(p+Vector3.FORWARD*.27)
	var faces:PackedVector3Array=h._drive.mesh.get_faces()
	for i in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(eye,target,faces[i],faces[i+1],faces[i+2])!=null:
			return true
	return false

func check_pose(h,key:int):
	var pose:Transform3D=h._mount.affine_inverse()*h._drive.transform
	var t:=smoothstep(0.,1.,h._stroke)
	var angle:float={230:PI,231:-PI*.5,234:PI/6.,240:-PI*.68,244:PI*.5}[key]
	var travel:float=.361 if key<240 else .556
	verify(pose.origin.is_equal_approx(Vector3.UP*travel*t),"bearing travel "+str(key))
	verify(pose.basis.is_equal_approx(Basis(Vector3.UP,angle*t)),"turn "+str(key))
	if h._stroke in [0.,1.]:
		verify(covered(h,key)==(h._stroke==0.),"sight line "+str(key)+" stroke "+str(h._stroke))

func frame():
	super.frame()
	if not observing or not failures.is_empty():return
	var h=l.hollows
	if h._stroke<=0. or h._stroke>=1.:return
	check_pose(h,sector())
	intermediate+=1

func pull():
	if not failures.is_empty():return
	await process_frame
	var h=l.hollows
	verify(is_instance_valid(h._drive),"mobile fitting ready")
	if not failures.is_empty():return
	var part:MeshInstance3D=h._drive
	var mesh:Mesh=part.mesh
	var key:=sector()
	var shape:=hash(mesh.get_faces())
	verify(shape not in shapes,"distinct fitting "+str(key))
	shapes.append(shape)
	verify(not h._released and h._stroke==0.,"closed fitting")
	check_pose(h,key)
	intermediate=0
	observing=true
	await super.pull()
	observing=false
	if not failures.is_empty():return
	verify(h._released and h._stroke==1. and intermediate>=3,"full stroke")
	verify(h._drive==part and part.mesh==mesh,"fitting reused")
	check_pose(h,key)
	released[key]=part.transform
	print("PRISMDEPTH42 sector ",key," motion samples ",intermediate)

func restore_room(id:int,level:int,vault:bool):
	await super.restore_room(id,level,vault)
	if not failures.is_empty():return
	await process_frame
	var key:=sector()
	check_pose(l.hollows,key)
	if l.done("secret"):
		verify(released.has(key) and l.hollows._drive.transform.is_equal_approx(released[key]),"restored pose "+str(key))

func run():
	await expedition("PRISMDEPTH42","W5_REGION",[23,24])
