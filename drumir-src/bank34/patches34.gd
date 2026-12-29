extends "res://bank34/sprigs.gd"

# Only for sparse dry shoulders and exposed rock. A 1.6 m cell touching an
# existing planted root is left alone. No extra random numbers in the road
# sampler, and no second pass over the terrain or the collision map.
const LIMIT:=178
# One shared MultiMesh per affected cell. Per-model limits keep each
# cell below 7500 extra triangles even when all its instances are drawn.
const CAP:={2:153,3:156,7:112,10:178,11:150,13:178,18:158,23:112,25:155,30:165}
var beds:={}
var space:=PackedByteArray()

var field:=[]
var meshes:={}

func reset():
	beds.clear()
	field.clear()
	space.resize(900)
	space.fill(0)

func slot(n:int)->int:
	return floori(n/120.)*30+floori((n%60)/2.)

func reserve(n:int):
	space[slot(n)]=1

func consider(n:int,p:Vector2,h:float,up:Vector3,d:float):
	var key:=slot(n)
	if space[key]!=0 or beds.has(key):return
	var scale:=.83+.165*sin(STEP*n+.32)
	var rot:=Basis(Quaternion(UP,up))*Basis(UP,STEP*n)
	beds[key]=Transform3D(rot.scaled_local(Vector3(scale,scale*(.72 if d<3. else 1.),scale)),Vector3(p.x,h,p.y))
	field.append(key)

func placements(area:int)->Array:
	var chosen:=[]
	# The incoming sample sequence already interleaves far and near
	# cells. Keep that order so a smaller prefix covers both shoulders.
	for key in field:
		if space[key]!=0:continue
		chosen.append(beds[key])
		if chosen.size()==CAP[area]:break
	return chosen

func install(parent:MultiMeshInstance3D,items:Array,area:int):
	if items.is_empty():return
	var row:=MultiMeshInstance3D.new()
	row.name="Outwash34"
	row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.material_override=parent.material_override
	row.extra_cull_margin=.39
	var buf:=MultiMesh.new()
	buf.transform_format=MultiMesh.TRANSFORM_3D
	buf.instance_count=items.size()
	for i in items.size():buf.set_instance_transform(i,items[i])
	row.multimesh=buf
	row.set_meta("area34",area)
	parent.add_child(row)

func refresh(parent:MultiMeshInstance3D,q:int):
	var row:=parent.get_node_or_null("Outwash34") as MultiMeshInstance3D
	if not row:return
	var id:int=row.get_meta("area34")
	var code:int=id*4+q
	if not meshes.has(code):meshes[code]=_bed(id,q)
	row.multimesh.mesh=meshes[code]
	row.multimesh.visible_instance_count=ceili(row.multimesh.instance_count*[0.,.5,.82,1.][q])
	row.visibility_range_end=parent.visibility_range_end

func _bed(id:int,q:int)->ArrayMesh:
	_s=SurfaceTool.new()
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	match id:
		2:
			for i in q:_berry(i,true)
			_flake(0)
		3:
			for i in q+1:_leaf(i,false)
			_poppy(0)
		7:
			var a:=BED+UP*.237+Vector3.RIGHT*.036
			_pad(BED,a,.094,Color("678752"))
			_pad(a-UP*.08,a+UP*.12-Vector3.RIGHT*.114,.068,Color("85a455"))
			if q>=2:_pad(a-UP*.11,a+UP*.09+Vector3.RIGHT*.15,.056,Color("89a960"))
			if q==3:
				_thorn(0)
		10:
			for i in q:_flake(i,true)
			for i in q+1:_spear(i,.71)
		11:
			for i in mini(q,2):_wood(i,"dwarf_pine")
			if q==3:_flake(0)
			_flake(1)
		13:
			_flake(0)
			for i in q+1:_disk(i,"saxifrage")
		18:
			for i in mini(q,2):_spire(i,"lily")
			if q==3:_leaf(4,false)
			for i in 3:_leaf(i,false)
		23:
			for i in q+2:_reed(i,"glassgrass")
			_flake(1)
		25:
			_flake(0)
			for i in mini(q,2):_pillow(i,"reindeer")
			if q==3:_flake(2)
		30:
			for i in mini(q,2):_wood(i,"emberroot")
			if q==3:_flake(0)
			_flake(1)
	_s.index()
	return _s.commit()

# Convex pads, shallow vertical pleats and a scarlet pear, in a single
# double-sided scatter surface. UV class 12 inherits the weather response.
func _pad(base:Vector3,tip:Vector3,r:float,tone:Color):
	var rise:=tip-base
	var wide:=rise.cross(Vector3.BACK).normalized()*r
	var face:=Vector3.BACK*r*.48
	var center:=base+rise*.57
	var rim:=[base,base+rise*.39+wide*.81,base+rise*.72+wide,tip+wide*.47,tip-wide*.47,base+rise*.72-wide,base+rise*.39-wide*.81]
	for i in rim.size():
		var a:Vector3=rim[i]
		var b:Vector3=rim[(i+1)%rim.size()]
		var hue:=tone.darkened(.18+.12*cos(.96*i))
		_tri(a,center+face,b,tone,12)
		_tri(a,center-face,b,hue,12)
	var bud:=tip+rise*.17
	_tri(tip-wide*.27,tip+wide*.24,bud,Color("b74337"),12)
	_tri(tip-face*.46,tip+face*.39,bud,Color("d9503f"),12)
