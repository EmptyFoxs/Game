extends "anchors34.gd"

# Observe the lever animation during the normal HUD route. The moving
# part must stay on the same axis all the way through, including reloads.
var observing:=false
var intermediate:=0
var released:={}
var shapes:=[]

# Check actual triangle clearance. The ore marker appears under the
# raised bucket, while the descending press closes the gap to the anvil.
func occluded(h,stage:int)->bool:
	var local:Transform3D=h._drive.transform.affine_inverse()*h._mount
	var y:=1.039 if stage==0 else .353
	var eye:=local*Vector3(.019,y,.59)
	var target:=local*Vector3(.019,y,-.235)
	var faces:PackedVector3Array=h._drive.mesh.get_faces()
	for i in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(eye,target,faces[i],faces[i+1],faces[i+2])!=null:
			return true
	return false

func check_pose(h,stage:int):
	var pose:Transform3D=h._mount.affine_inverse()*h._drive.transform
	if stage!=4 and h._stroke in [0.,1.]:
		verify(occluded(h,stage)==(stage==int(h._stroke)),"mechanical clearance "+str(stage))
	var t:=smoothstep(0.,1.,h._stroke)
	var angle:float={0:0.,1:-PI,4:1.25*PI}[stage]
	var lift:=(-.467 if stage==1 else .579)*t
	verify(pose.origin.is_equal_approx(Vector3.UP*lift),"axial travel "+str(stage))
	verify(pose.basis.is_equal_approx(Basis(Vector3.UP,angle*t)),"turn "+str(stage))

func frame():
	super.frame()
	if not observing or not failures.is_empty():return
	var h=l.hollows
	if h._stroke<=0. or h._stroke>=1.:return
	check_pose(h,4 if l.vault else l.level)
	intermediate+=1

func pull():
	if not failures.is_empty():return
	await process_frame
	var h=l.hollows
	verify(is_instance_valid(h._drive),"shaft ready")
	if not failures.is_empty():return
	var shaft:MeshInstance3D=h._drive
	var mesh:Mesh=shaft.mesh
	var stage:int=4 if l.vault else l.level
	var shape:=hash(mesh.get_faces())
	verify(shape not in shapes,"distinct shaft "+str(stage))
	shapes.append(shape)
	verify(not h._released and h._stroke==0.,"closed shaft")
	check_pose(h,stage)
	intermediate=0
	observing=true
	await super.pull()
	observing=false
	if not failures.is_empty():return
	verify(h._released and h._stroke==1. and intermediate>=3,"full stroke")
	verify(h._drive==shaft and shaft.mesh==mesh,"shaft reused")
	check_pose(h,stage)
	released[stage]=shaft.transform
	print("COPPERDEPTH41 stage ",stage," motion samples ",intermediate)

func restore_room(id:int,level:int,vault:bool):
	await super.restore_room(id,level,vault)
	if not failures.is_empty():return
	await process_frame
	var stage:int=4 if vault else level
	check_pose(l.hollows,stage)
	if l.done("secret"):
		verify(released.has(stage) and l.hollows._drive.transform.is_equal_approx(released[stage]),"restored shaft "+str(stage))

func run():
	await expedition("COPPERDEPTH41","W5_REGION",[22])
