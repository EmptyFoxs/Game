extends SceneTree
## Switch graphics mid-swing. Check reused arrays, bone weights, contacts,
## visibility after a change of dress and the moving jaw in the palace.
const Actor=preload("res://actors/actor.gd")
const Citizen=preload("res://folk/npc.gd")
const Costume=preload("res://cinema23/costume.gd")
const Miner=preload("res://stage23/miner.gd")
const Wild=preload("res://hunt/wildforms.gd")
const Builder=preload("res://sculpt24/person.gd")
var failures:=0
var checks:=0
var peak:=0
var beast_peak:=0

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

func measure(item:MeshInstance3D,label:String)->int:
	check(item.mesh.get_surface_count()==1,label+" one draw")
	var a:=item.mesh.surface_get_arrays(0)
	var num:int=a[Mesh.ARRAY_INDEX].size()/3
	var valid:=num>30 and num<24000
	var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var bones:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	check(vertices.size()==normals.size() and vertices.size()*4==bones.size() and bones.size()==weights.size(),label+" skinned")
	for j in vertices.size():
		valid=valid and vertices[j].is_finite() and normals[j].length_squared()>.98
		for k in 2:valid=valid and bones[4*j+k]>=0 and bones[4*j+k]<item.skin.get_bind_count()
		valid=valid and absf(weights[4*j]+weights[4*j+1]-1.)<.001
		if not valid:break
	check(valid,label+" normals, indices, weight sum and triangle limit "+str(num))
	peak=maxi(peak,num)
	return num

func people():
	var a:=Actor.new()
	root.add_child(a)
	for kind in Actor.MODELS:
		a.setup(kind)
		for race in (3 if kind in Actor.PROFESSIONS else 1):
			if kind in Actor.PROFESSIONS:a.outfit(race,Actor.PROFESSIONS.find(kind),race)
			tier(2)
			var high:=measure(a.sculpt24.detail,kind)
			tier(3)
			check(a.sculpt24.detail.skin==a._parts[0].skin,kind+" same bind table")
			var ultra:Mesh=a.sculpt24.detail.mesh
			check(measure(a.sculpt24.detail,kind)>high,kind+" ultra more detail")
			for state in ["idle","run","attack","hit","block","dodge","dead"]:
				a.pose(.032,state,.472)
				var before:=a.blade_points()
				tier(0)
				check(a.sculpt24.detail==null and a.blade_points()==before,kind+" retro "+state)
				tier(1)
				check(a.sculpt24.detail==null,kind+" medium")
				tier(3)
				check(a.sculpt24.detail.mesh==ultra and a.blade_points()==before,kind+" resume "+state)
				var safe:=true
				for j in a._rig.get_bone_count():safe=safe and a._rig.get_bone_global_pose(j).is_finite()
				check(safe,kind+" transforms "+state)
	a.free()
	for key in Builder.FOLK:
		var npc:=Citizen.new()
		root.add_child(npc)
		if key in ["masked","scribe"]:
			npc.setup("herald")
			Costume.free_hands(npc,false)
			npc._look24=key+"_free"
			npc.refit_sculpt24()
		else:
			npc.setup(key)
			check(npc._look24==key,key+" role")
			if key in ["guard","herald"]:Costume.free_hands(npc,key=="guard")
		var original:Mesh=npc.sculpt24.original
		var ultra:Mesh=npc.sculpt24.detail.mesh
		var count:=measure(npc.sculpt24.detail,key)
		var socket:=Costume.grip(npc)
		tier(2)
		check(measure(npc.sculpt24.detail,key)<count,key+" tier budget")
		tier(0)
		check(npc._attire24.mesh==original and npc.sculpt24.detail==null,key+" original")
		tier(3)
		check(npc.sculpt24.detail.mesh==ultra and npc._attire24.mesh!=original,key+" head restored")
		check(socket==Costume.grip(npc),key+" cutscene grip")
		npc.distant=true
		check(npc._attire24.mesh==original and not npc.sculpt24.detail,key+" far outfit")
		npc.distant=false
		check(npc.sculpt24.detail.mesh==ultra,key+" near outfit")
		npc.free()

func creatures():
	var a:=Actor.new()
	root.add_child(a)
	var kinds:=["marsh","ember","frost","drake","weaver","mantis","treant","prism","shade"]+Wild.HEIGHT.keys()
	for key in kinds:
		a.setup("knight")
		tier(1)
		a.change_species(key,false)
		var old:Mesh=a.creature._trunk.mesh
		var parts:int=a.creature._surfaces.size()
		a.pose(.03,"attack",.62)
		var p:=a.blade_points()
		for level in [2,3]:
			tier(level)
			var count:=0
			var valid:=true
			for item:MeshInstance3D in a.creature._surfaces:
				valid=valid and item.mesh.get_surface_count()==1
				var data:=item.mesh.surface_get_arrays(0)
				var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
				var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
				count+=indices.size()/3
				for i in indices:valid=valid and i>=0 and i<points.size()
				for q in points:valid=valid and q.is_finite()
			check(a.creature._surfaces.size()==parts and valid,key+" no extra draws, valid buffers")
			check(count>100 and count<62000,key+" budget "+str(count))
			beast_peak=maxi(beast_peak,count)
			check(a.creature._trunk.mesh!=old and p==a.blade_points(),key+" moving attack")
		var dense:Mesh=a.creature._trunk.mesh
		tier(0)
		check(a.creature._trunk.mesh==old,key+" retro")
		tier(3)
		check(a.creature._trunk.mesh==dense and p==a.blade_points(),key+" cache")
	a.free()
	var miner:=Miner.new()
	var mount:=Node3D.new()
	root.add_child(mount)
	var head:=miner.part(mount,"ChalkFace",miner.head)
	check(head.mesh.get_surface_count()==1,"Mel")
	var bright:=head.mesh
	miner=null
	tier(0)
	check(head.mesh!=bright,"Mel retro")
	tier(3)
	check(head.mesh==bright,"Mel ultra")
	mount.free()

func go():
	people()
	creatures()
	print("SCULPT24 ",checks," checks, ",failures," failures. Peak triangles ",peak," extra humanoid, ",beast_peak," whole beast.")
	quit(1 if failures else 0)
