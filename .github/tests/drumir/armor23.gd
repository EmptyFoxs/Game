extends SceneTree

# Switch live actors between the original and curved meshes. Keep the
# budgets from regalia.gd and verify that even a mid-swing change is safe.
const Actor=preload("res://actors/actor.gd")
const Court=preload("res://light22/hero.gd")
var hero:Actor
var armour:=Court.new()
var failures:=0
var checks:=0

func _initialize():
	exercise.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func mode(enabled:bool):
	set_meta(&"rounded23",enabled)
	call_group(&"armour23",&"refit_armour23")

func verify(actor:Actor,label:String):
	var mesh:=actor._detail.mesh
	check(mesh.get_surface_count()==1,label+" single surface")
	check(actor._detail.skin==actor._parts[0].skin,label+" skin")
	var arrays:=mesh.surface_get_arrays(0)
	var faces:int=arrays[Mesh.ARRAY_INDEX].size()/3
	check(faces>100 and faces<(3000 if actor._job>=0 else 600),label+" triangle budget")
	var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var positions:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
	var bones:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
	var valid:=bones.size()==positions.size()*4 and weights.size()==bones.size() and normals.size()==positions.size()
	var bindings:=actor._detail.skin.get_bind_count()
	for j in positions.size():
		if not valid:break
		valid=positions[j].is_finite() and normals[j].is_finite() and normals[j].length_squared()>.98
		valid=valid and bones[j*4]>=0 and bones[j*4]<bindings and weights[j*4]>.999
	check(valid,label+" normals, positions and bone weights")

func exercise_actor(actor:Actor,label:String,curved:bool):
	var high:=actor._detail.mesh
	verify(actor,label+" rounded")
	for anim in ["idle","run","hit","attack","dead"]:
		actor.pose(1./60.,anim,.345)
		var blades:=actor.blade_points()
		for p in blades:check(p.is_finite(),label+" "+anim+" finite socket")
		mode(false)
		check((actor._detail.mesh!=high)==curved,label+" "+anim+" retro")
		check(blades==actor.blade_points(),label+" "+anim+" retro weapon")
		if anim=="idle":verify(actor,label+" retro")
		mode(true)
		check(actor._detail.mesh==high,label+" "+anim+" restored cache")
		check(blades==actor.blade_points(),label+" "+anim+" restored weapon")

func exercise():
	mode(true)
	hero=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	for job in 3:
		for race in 3:
			hero.outfit(race,job,0)
			var label:="%s/%d"%[Actor.PROFESSIONS[job],race]
			var original:=hero._detail.mesh
			armour.apply(self,true)
			check(hero._parts.size()==3 and hero._detail.mesh==original,label+" ultra underlayer")
			hero.pose(1./60.,"run",.25)
			armour.apply(self,false)
			check(hero._parts.size()==2 and hero._detail.mesh==original,label+" remove underlayer")
			exercise_actor(hero,label,true)
	hero.free()
	for kind in ["knight","archer","boss","hermit"]:
		var other:=Actor.new()
		root.add_child(other)
		other.setup(kind)
		exercise_actor(other,kind,kind in ["knight","archer"])
		other.free()
	print("ARMOR23 %d checks, %d failures"%[checks,failures])
	quit(int(failures>0))
