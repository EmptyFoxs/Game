extends SceneTree
## The actual combat rigs, with the three real imported skins. No simulation
## or world time is advanced when changing the graphics preset.
const Actor=preload("res://actors/actor.gd")
const Hyena=preload("res://foe28/hyena.gd")
const Crests=preload("res://hunt/crests.gd")
var failures:=0
var checks:=0

func _initialize():
	go.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func tier(level:int):
	set_meta(&"sculpt24",level)
	call_group(&"sculpt24",&"refit_sculpt24")

func triangles(mesh:ArrayMesh)->int:
	var count:=0
	for i in mesh.get_surface_count():
		count+=mesh.surface_get_array_index_len(i)/3
	return count

func body(mesh:ArrayMesh,original:ArrayMesh,slot:int,kind:String):
	var safe:=true
	var levels:=true
	var raw:Array=mesh.get("_surfaces")
	for i in mesh.get_surface_count():
		safe=safe and mesh.surface_get_material(i)==original.surface_get_material(i)
		var data:=mesh.surface_get_arrays(i)
		var joints:PackedInt32Array=data[Mesh.ARRAY_BONES]
		for idx in data[Mesh.ARRAY_INDEX]:
			if joints[idx*4]==slot:safe=false
		var bytes:PackedByteArray=raw[i].index_data
		var stride:int=bytes.size()/raw[i].index_count
		var lods:Array=raw[i].get("lods",[])
		levels=levels and lods.size()>=2
		for j in range(1,lods.size(),2):
			var lod:PackedByteArray=lods[j]
			safe=safe and not lod.is_empty() and lod.size()%(stride*3)==0
			for offset in range(0,lod.size(),stride):
				var idx:=lod.decode_u16(offset) if stride==2 else lod.decode_u32(offset)
				if idx*4>=joints.size() or joints[idx*4]==slot:safe=false
	check(levels,kind+" body retains mobile LODs")
	check(safe,kind+" all levels retain the correct surface materials and no double faces")
	check(triangles(original)-triangles(mesh)>8000,kind+" original head removed")

func formations(kind:String,role:String):
	tier(0)
	var a:=Actor.new()
	root.add_child(a)
	a.setup(kind)
	var base:=a._parts[0]
	var original:ArrayMesh=base.mesh
	var original_skin:=base.skin
	var old_draws:=original.get_surface_count()
	var bones:=a._rig.get_bone_count()
	var neck:=a._head
	var crests:=Crests.new()
	crests.dress(a,role,0,Color("ffbb68"))
	var tint:=base.get_active_material(old_draws-2)
	tier(2)
	var head_bind:=-1
	for j in original_skin.get_bind_count():
		if original_skin.get_bind_name(j)==&"head":head_bind=j
	body(base.mesh,original,head_bind,kind)
	var high:=triangles(a.sculpt24.detail.mesh)
	var rig:=a._rig
	var first:=rig.find_bone(Hyena.JOINTS28[0])
	check(first>=bones and rig.get_bone_count()==bones+3,kind+" three new moving bones")
	check(base.get_active_material(old_draws-2)==tint,kind+" role colour survives refit")
	check(base.mesh.get_surface_count()<=old_draws,kind+" no extra draws")
	for j in 3:
		check(rig.get_bone_parent(first+j)==neck,kind+" isolated facial joint")
		var rest:=rig.get_bone_global_rest(first+j)*base.skin.get_bind_pose(original_skin.get_bind_count()+j)
		check(rest.is_equal_approx(Transform3D.IDENTITY),kind+" inverse bind")
	tier(3)
	var ultra:ArrayMesh=a.sculpt24.detail.mesh
	var detail:=triangles(ultra)
	var raw:Array=ultra.get("_surfaces")
	var mid_count:int=raw[0].lods[1].size()/6
	var far_count:int=raw[0].lods[3].size()/6
	check(mid_count<detail*.75 and far_count<mid_count,kind+" two LOD reductions")
	check(high<detail and detail<24000 and high<11000,kind+" budget")
	check(far_count>500 and far_count<detail*.45 and a.sculpt24.detail.visibility_range_end==0.,kind+" distant head")
	var arr:=ultra.surface_get_arrays(0)
	var joints:PackedInt32Array=arr[Mesh.ARRAY_BONES]
	for i in 3:
		check(joints.count(original_skin.get_bind_count()+i)>40,kind+" deformed facial section")
	var twin:=Actor.new()
	root.add_child(twin)
	twin.setup(kind)
	check(twin._parts[0].mesh==base.mesh and twin.sculpt24.detail.mesh==ultra,kind+" crowd cache")
	check(twin._rig!=rig and twin._parts[0].skin==base.skin,kind+" unique pose, shared bind")
	var resting:=twin._rig.get_bone_pose_rotation(first)
	a.pose(.02,"attack",.57)
	check(rig.get_bone_pose_rotation(first).angle_to(resting)>.20,kind+" snarl")
	check(rig.get_bone_pose_rotation(first+1).angle_to(twin._rig.get_bone_pose_rotation(first+1))>.35,kind+" ears flattened")
	check(resting==twin._rig.get_bone_pose_rotation(first),kind+" independent faces")
	var blade:=a.blade_points()
	var origin:=a.cast_origin()
	var jaw:=rig.get_bone_pose_rotation(first)
	tier(1)
	check(base.mesh==original and base.skin==original_skin and a.sculpt24.detail==null,kind+" medium restores the original rig")
	check(a.blade_points()==blade and a.cast_origin()==origin,kind+" unchanged strike")
	tier(3)
	check(base.skin==a.sculpt24.detail.skin and a.sculpt24.detail.mesh==ultra and a.blade_points()==blade,kind+" restore in swing")
	check(rig.get_bone_pose_rotation(first).is_equal_approx(jaw) and rig.get_bone_count()==bones+3,kind+" keep attack clock")
	for state in ["dead","run","idle","hit","block","dodge"]:
		a.position.x+=.035
		a.pose(.02,state,.33)
		for j in 3:check(rig.get_bone_global_pose(first+j).is_finite(),kind+" "+state)
	tier(0)
	check(base.mesh==original and base.skin==original_skin and base.get_active_material(old_draws-2)==tint,kind+" retro restores role and original")
	check(original_skin.get_bind_count()==bones,kind+" original skin untouched")
	a.free()
	twin.free()
	print("FOE28 ",kind," detail triangles high ",high," ultra ",detail," distant ",far_count," original removed ",triangles(original)-triangles(Hyena.suits28[kind]))

func go():
	formations("knight","scout")
	formations("archer","archer")
	formations("boss","warden")
	print("FOE28 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
