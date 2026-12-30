extends "crypts34.gd"

# Shoot a short sightline towards the centre of the glass, in the
# frame of the mount. A closed stop should obscure it, a raised or
# lowered one must let it through. This checks geometry, not pixels.
var reliefs:=[]
func blocked(h)->bool:
	var local:Transform3D=h._drive.transform.affine_inverse()*h._mount
	var eye:=local*Vector3(.021,1.526,.92)
	var glass:=local*Vector3(.021,1.526,.291)
	var faces:PackedVector3Array=h._drive.mesh.get_faces()
	for i in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(eye,glass,faces[i],faces[i+1],faces[i+2])!=null:
			return true
	return false

func pull():
	if not failures.is_empty():return
	await process_frame
	verify(is_instance_valid(l.hollows._drive),"stop ready")
	if not failures.is_empty():return
	var h=l.hollows
	var drive:MeshInstance3D=h._drive
	var plate:Mesh=drive.mesh
	var closed:Transform3D=drive.transform
	var stage:int=4 if l.vault else l.level
	var shape:=hash(plate.get_faces())
	verify(shape not in reliefs,"distinct stop "+str(stage))
	reliefs.append(shape)
	verify(not h._released and h._stroke==0. and blocked(h),"glass concealed "+str(stage))
	await super.pull()
	if not failures.is_empty():return
	verify(h._released and h._stroke==1. and h._drive==drive and drive.mesh==plate,"stop reused")
	var moved:Vector3=closed.affine_inverse()*drive.position
	verify(moved.is_equal_approx(Vector3.UP*(-.526 if stage==1 else .621)),"travel "+str(stage)+" "+str(moved))
	verify(not blocked(h),"glass uncovered "+str(stage))

func restore_room(id:int,level:int,vault:bool):
	await super.restore_room(id,level,vault)
	await process_frame
	if not failures.is_empty():return
	verify(l.hollows._drive.visible and blocked(l.hollows)!=l.done("secret"),"restored glass visibility")

func run():
	await expedition("TEMPLEDEPTH40","W4_REGION",[18])
