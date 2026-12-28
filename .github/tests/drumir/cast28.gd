extends SceneTree
## Inspect the meshes the game actually selects and the complete moving rigs,
## including the extended bind table used only in the near portrait.
const Actor=preload("res://actors/actor.gd")
const Folk=preload("res://folk/npc.gd")
const Speaker=preload("res://voices23/speaker.gd")
const Costume=preload("res://cinema23/costume.gd")
const Builder=preload("res://sculpt24/person.gd")
const Foes=preload("res://hunt/foes.gd")
var checks:=0
var failures:=0
var crest_peak:=0
var cast_peak:=0

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func tier(level:int):
	set_meta(&"sculpt24",level)
	call_group(&"sculpt24",&"refit_sculpt24")

func person(kind:String):
	tier(1)
	var npc:=Folk.new()
	root.add_child(npc)
	var walkers:=["citizen","courier","mason","pilgrim"]
	if kind in walkers:
		Folk._resident=walkers.find(kind)
		npc.setup("citizen")
	elif kind in ["masked","scribe"]:
		npc.setup("herald")
		Costume.free_hands(npc,false)
		npc._look24=kind+"_free"
	else:npc.setup(kind)
	var n:=npc._rig
	var before:=n.get_bone_count()
	var gear:=npc._attire24
	var basic:=gear.skin
	var full:=gear.mesh
	var grip:=Costume.grip(npc)
	tier(3)
	var detail:MeshInstance3D=npc.sculpt24.detail
	var mesh:ArrayMesh=detail.mesh
	var size:=mesh.surface_get_array_index_len(0)/3
	cast_peak=maxi(cast_peak,size)
	var first:int=npc.sculpt24.expression.first
	check(n.get_bone_count()==before+4 and first==before,kind+" local animation")
	check(detail.skin.get_bind_count()==basic.get_bind_count()+4 and gear.skin==basic,kind+" separate bind")
	check(size<16000 and mesh.get_surface_count()==1,kind+" budget")
	var bones:PackedInt32Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_BONES]
	for j in 4:
		var binding:=basic.get_bind_count()+j
		check(bones.count(binding)>10,kind+" expression "+str(j))
		check((n.get_bone_global_rest(first+j)*detail.skin.get_bind_pose(binding)).is_equal_approx(Transform3D.IDENTITY),kind+" bind")
	npc._time=.39
	npc._pose()
	check(n.get_bone_pose_scale(first).y<.1,kind+" blink")
	npc._time=.8
	npc._gaze=.59
	npc.voice28=1.
	npc.mood28=-1.
	npc._pose()
	check(n.get_bone_pose_scale(first).y>.99 and n.get_bone_pose_position(first+1).x>.002,kind+" follows visitor")
	check(n.get_bone_pose_position(first+3).y<.132 and n.get_bone_pose_position(first+2).y<.133,kind+" speech")
	npc.voice28=0.
	npc.mood28=0.
	npc._pose()
	check(n.get_bone_pose_position(first+3).is_equal_approx(Vector3(0,.133,.105)),kind+" mouth returns")
	grip=Costume.grip(npc)
	npc.distant=true
	check(npc.sculpt24.detail==null and gear.mesh==full and gear.skin==basic,kind+" far")
	npc.distant=false
	tier(2)
	check(detail!=npc.sculpt24.detail and npc.sculpt24.detail.mesh.surface_get_array_index_len(0)/3<size,kind+" high")
	tier(0)
	tier(3)
	check(mesh==npc.sculpt24.detail.mesh and n.get_bone_count()==before+4 and grip==Costume.grip(npc),kind+" restored")
	npc.free()

func portrait():
	var npc:=Speaker.new()
	root.add_child(npc)
	npc.prepare("merchant",1)
	npc.respond("wrong")
	npc._process(.45)
	check(npc.mood28<-.9 and npc.voice28>.9,"disapproving witness")
	npc.respond("correct")
	npc._process(.45)
	check(npc.mood28>.9 and npc.voice28>.9,"witness confirms")
	npc.free()

func beast(kind:String,boss:bool):
	tier(1)
	var a:=Actor.new()
	root.add_child(a)
	a.setup("knight")
	a.change_species(kind,boss)
	var c=a.creature
	var body:=c._trunk as MeshInstance3D
	var base:=body.mesh
	var batches:int=c._surfaces.size()
	var previous:=0
	c.update(.016,"attack",.46)
	var at:PackedVector3Array=c.blade()
	for level in [2,3]:
		tier(level)
		var mesh:=body.mesh as ArrayMesh
		var data:=mesh.surface_get_arrays(0)
		var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
		var faces:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var lods:Array=mesh.get("_surfaces")[0].lods
		var count:int=lods[1].size()/2
		var near_count:=(faces.size()-count)/3
		crest_peak=maxi(near_count,crest_peak)
		check(near_count>previous and near_count<3300 and count>120,kind+" near/far counts")
		previous=near_count
		check(uv.size()==mesh.surface_get_array_len(0) and batches==c._surfaces.size() and mesh.get_surface_count()==1,kind+" one pass")
		var valid:=true
		var left:=false
		var right:=false
		for i in faces.size():
			var offset:=uv[faces[i]]
			if i<count:
				valid=valid and offset.is_zero_approx() and lods[1].decode_u16(i*2)==faces[i]
			else:
				valid=valid and offset.is_finite() and offset.length()<body.extra_cull_margin
				left=left or offset.x<-.075
				right=right or offset.x>.075
		check(valid and left and right,kind+" LOD and deformation")
		check(c.blade()==at and c._crest28.get_shader_parameter("opening28")>.99,kind+" same windup and contact")
	var archive:=body.mesh
	var twin:=Actor.new()
	root.add_child(twin)
	twin.setup("knight")
	twin.change_species(kind,boss)
	check(twin.creature._trunk.mesh==archive and twin.creature._crest28!=c._crest28,kind+" shared geometry, independent signal")
	c.update(.016,"attack",.67)
	check(c._opening28<-.29 and twin.creature._opening28==0.,kind+" independent release")
	c.update(.016,"hit",.1)
	check(c._opening28<-.15 and body.material_overlay!=null,kind+" impact")
	c.update(.2,"dead",1.)
	check(c._opening28<-.5 and body.material_overlay==null,kind+" fall")
	tier(0)
	check(body.mesh==base and body.material_override==null,kind+" retro")
	tier(3)
	check(body.mesh==archive and c._crest28.get_shader_parameter("opening28")<-.5,kind+" restored")
	a.free()
	twin.free()

func run():
	for kind in Builder.FOLK:person(kind)
	portrait()
	for kind in Foes.SPECIES:
		beast(kind,false)
		if kind in ["marsh","ember","frost"]:beast(kind,true)
	print("CAST28 ",checks," checks, failures ",failures," peak portrait ",cast_peak," crest ",crest_peak)
	quit(int(failures!=0))
