extends RefCounted

# A pair of schools off the bow, passing gulls, or butterflies over a meadow.
# One cached, animated surface for each species; no independent scene trees,
# skeletons or per-animal update in GDScript. Coordinates face local +Z.
const Drift=preload("res://wild/wildlife.gdshader")
const Form=preload("res://mounts/form.gd")
const FISH:=0
const GULL:=1
const MOTH:=2
const COUNTS:=[[8,14,22,28],[2,4,6,7],[9,17,26,30]]
var groups:=[]
var nodes:=[]
var _sea:=false
var _day:=1.
var _storm:=0.
var _zone:=0

func _fish(f):
	var back:=Color("0c5261")
	var fin:=Color("23475d")
	var spine:=[Vector3(0,0,-.213),Vector3(0,.01,-.048),Vector3(0,.013,.082),Vector3(0,0,.184)]
	f.profile(spine,[.014,.058,.049,.004],[.012,.055,.047,.005],back,6)
	for s in [-1.,1.]:
		f.tri(Vector3(0,0,-.16),Vector3(.081*s,0,-.29),Vector3(0,0,-.242),fin,Vector3.UP)
		f.tri(Vector3(.03*s,0,0),Vector3(.116*s,0,-.091),Vector3(.04*s,0,-.067),fin,Vector3.UP)
	f.tri(Vector3(0,.053,.12),Vector3(.014,.054,-.124),Vector3(-.011,.054,-.094),Color("62a69a"),Vector3.UP)

func _gull(f):
	var white:=Color("fff7da")
	var silver:=Color("b1c8cc")
	var spine:=[Vector3(0,0,-.23),Vector3(0,0,.02),Vector3(0,.039,.159),Vector3(0,.053,.201)]
	f.profile(spine,[.046,.072,.054,.037],[.022,.075,.061,.033],white,7)
	f.rod(spine[3],Vector3(0,.043,.295),.026,.003,Color("d9972f"),5)
	for side in [-1.,1.]:
		var inner:=Vector3(.029*side,.026,.067)
		var rear:=Vector3(.026*side,.026,-.126)
		var bend:=Vector3(.272*side,.11,.143)
		var joint:=Vector3(.347*side,.118,-.053)
		var tip:=Vector3(.618*side,.019,-.133)
		f.quad(rear,inner,bend,joint,white,Vector3.UP)
		f.tri(joint,bend,tip,silver,Vector3.UP)
		f.tri(tip,joint.lerp(tip,.43),bend.lerp(tip,.59),Color("435473"),Vector3.UP)
		f.tri(Vector3.ZERO,Vector3(0,0,-.28),Vector3(.09*side,0,-.31),silver,Vector3.UP)
		f.orb(Vector3(side*.044,.074,.178),Vector3.ONE*.011,Color("1a2333"),5,3)

func _moth(f):
	var ink:=Color("301f34")
	f.rod(Vector3(0,0,-.071),Vector3(0,0,.07),.016,.01,ink,4)
	for side in [-1.,1.]:
		var a:=Vector3(.008*side,0,-.052)
		var b:=Vector3(.009*side,0,.039)
		var tip:=Vector3(.142*side,0,.11)
		var tail:=Vector3(.104*side,0,-.097)
		var m:=Vector3(.144*side,0,.026)
		var tip_inner:=tip*.83
		var m_inner:=m*.85
		var tail_inner:=tail*.85
		f.quad(a,b,tip_inner,m_inner,Color.WHITE,Vector3.UP)
		f.tri(a,m_inner,tail_inner,Color("fff4d7"),Vector3.UP)
		f.quad(tip_inner,tip,m,m_inner,ink,Vector3.UP)
		f.quad(m_inner,m,tail,tail_inner,ink,Vector3.UP)

func _flock(kind:int)->MultiMesh:
	var f=Form.new()
	match kind:
		FISH:_fish(f)
		GULL:_gull(f)
		MOTH:_moth(f)
	var material:=ShaderMaterial.new()
	material.shader=Drift
	material.set_shader_parameter("species",kind)
	var batch:=MultiMesh.new()
	batch.mesh=f.finish()
	batch.mesh.surface_set_material(0,material)
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.use_colors=true
	batch.instance_count=COUNTS[kind][-1]
	batch.custom_aabb=AABB(Vector3(-18,-1,-18),Vector3(36,8,36))
	var rng:=RandomNumberGenerator.new()
	rng.seed=12191+kind
	for i in batch.instance_count:
		batch.set_instance_transform(i,Transform3D.IDENTITY)
		batch.set_instance_color(i,Color.WHITE)
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	return batch

func create(parent:Node3D):
	nodes.clear()
	_sea=false
	for i in 3:
		if i>=groups.size():groups.append(_flock(i))
		var node:=MultiMeshInstance3D.new()
		node.name=["Shoal","Gulls","Butterflies"][i]
		node.multimesh=groups[i]
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.hide()
		parent.add_child(node)
		nodes.append(node)

func light(day:float,storm:float,zone:int,quality:int):
	_day=day
	_storm=storm
	_zone=zone
	for i in groups.size():
		groups[i].visible_instance_count=COUNTS[i][quality]
		var material:ShaderMaterial=groups[i].mesh.surface_get_material(0)
		material.set_shader_parameter("daylight",day)
		material.set_shader_parameter("wind",storm)
	_visibility()

func _visibility():
	nodes[FISH].visible=_sea
	nodes[GULL].visible=_sea and _day>.25 and _storm<.84
	nodes[MOTH].visible=not _sea and _storm<.68 and _zone in [0,4,5,6,7,8,9]

func sea(sailing:bool):
	if sailing==_sea:return
	_sea=sailing
	_visibility()
