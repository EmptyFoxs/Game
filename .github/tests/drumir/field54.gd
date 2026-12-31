extends SceneTree
# Geometric footprint of a single root seen from the campaign camera.
# The 16 yaw samples cancel out orientation bias. 2 cm cells count
# overlaps only once. This omits material, lighting and terrain occlusion.
const Beds=preload("res://bank34/patches34.gd")
const Sprigs=preload("res://bank34/sprigs.gd")
var failures:=[]
var checks:=0
func verify(ok:bool,reason:String):
	checks+=1
	if not ok:failures.append(reason)

func projected(mesh:ArrayMesh)->int:
	var faces:=mesh.get_faces()
	var coverage:=0
	for j in 16:
		var right:=Vector3.RIGHT.rotated(Vector3.UP,.56+TAU*j/16.)
		var up:=(Vector3.UP*16.+right.cross(Vector3.UP)*-14.).normalized()
		var points:=PackedVector2Array()
		for p in faces:points.append(Vector2(right.dot(p),up.dot(p))*50.)
		var seen:={}
		for i in range(0,points.size(),3):
			var a:=points[i]
			var b:=points[i+1]
			var c:=points[i+2]
			if absf((b-a).cross(c-a))<.00001:continue
			var lo:=a.min(b).min(c).floor()
			var hi:=a.max(b).max(c).ceil()
			for y in range(int(lo.y),int(hi.y)):
				for x in range(int(lo.x),int(hi.x)):
					if Geometry2D.point_is_inside_triangle(Vector2(x+.5,y+.5),a,b,c):seen[Vector2i(x,y)]=true
		coverage+=seen.size()
	return coverage

# Stored measurements on cb6856e at the same 16 headings. Per row:
# covered area samples, indexed vertices and triangle count at each tier.
const MODELS:={
	"feather":[[1206,1966,2741],[60,100,140],[24,40,56]],
	"wormwood":[[5207,7527,9027],[46,89,112],[18,35,44]],
	"juniper":[[2513,3267,4051],[96,128,160],[36,48,60]],
	"boughs":[[5591,8905,11581],[56,88,120],[20,32,44]]
}

func check_mesh(mesh:ArrayMesh,name:String,tier:int):
	var expected:Array=MODELS[name]
	var main:=name in ["feather","juniper"]
	var label:=name+" "+str(tier+1)
	var coverage:=projected(mesh)
	var count:=mesh.surface_get_array_len(0)
	var faces:=mesh.surface_get_array_index_len(0)/3
	verify(mesh.get_surface_count()==1 and count<=expected[1][tier] and faces<=expected[2][tier],label+" mobile budget")
	verify(coverage>=expected[0][tier]*(1.35 if main else .99),label+" projected area")
	var data:=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var wind:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var bright:=0
	var cool:=0
	var linked:={}
	for i in points.size():
		var p:=points[i]
		var c:=colors[i]
		if p.y<0.:linked[p]=true
		if wind[i].x<9.5:continue
		verify(absf(wind[i].y-maxf(0.,p.y))<.001,label+" wind joint")
		verify(p.y<.7 and Vector2(p.x,p.z).length()<.57,label+" clearance")
		if c.g>.71 and c.b>.56:bright+=1
		if c.g>.42 and c.b>c.r*1.12:cool+=1
	verify(bright>=count*.12,label+" pale tips")
	if name!="feather":verify(cool>=minf(9.,count*.1),label+" cool leaves")
	if main:
		# Folded awns, cones and tips must share an actual joint with the
		# anchored stem; merely intersecting it at rest would tear in gusts.
		# Use the actual indexed surface. Mesh.get_faces snaps tiny joints.
		var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var last:=-1
		while last!=linked.size():
			last=linked.size()
			for j in range(0,ids.size(),3):
				if linked.has(points[ids[j]]) or linked.has(points[ids[j+1]]) or linked.has(points[ids[j+2]]):
					for k in 3:linked[points[ids[j+k]]]=true
		verify(linked.has_all(Array(points)),label+" connected to ground")
	print("FIELD54 ",label," projection ",expected[0][tier]," -> ",coverage," vertices ",count," triangles ",faces," pale ",bright," cool ",cool)

func _initialize():
	var beds:=Beds.new()
	var sprigs:=Sprigs.new()
	for tier in 3:
		var q:=tier+1
		check_mesh(sprigs.make(Sprigs.motif(1,"dry"),q),"feather",tier)
		check_mesh(sprigs.make(Sprigs.motif(2,"dry"),q),"juniper",tier)
		check_mesh(beds._bed(1,q),"wormwood",tier)
		check_mesh(beds._bed(2,q),"boughs",tier)
	print("FIELD54 ",checks," checks ",failures.size()," failures ",failures.slice(0,6))
	quit(int(not failures.is_empty()))
