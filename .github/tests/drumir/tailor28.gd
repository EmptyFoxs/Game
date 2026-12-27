extends SceneTree
# Skinning, cloth integration, contacts, dyes and tier transitions for live
# class changes. No game save or graphics adapter is required.
const Actor=preload("res://actors/actor.gd")
const Cloth=preload("res://tailor28/windward.gd")
var court=preload("res://light22/hero.gd").new()
var gear=preload("res://workshop/outfit.gd").new()
var hero:Actor
var checks:=0
var failures:=0

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func quality(tier:int):
	court.apply(self,tier>0)
	set_meta(&"sculpt24",tier)
	hero.refit_sculpt24()

func weighted(item:MeshInstance3D)->int:
	var a:=item.mesh.surface_get_arrays(0)
	var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var rig:Skeleton3D=item.get_node(item.skeleton)
	var safe:=rig.get_bone_count()==15 and item.skin.get_bind_count()==15
	for i in points.size():
		var total:=0.
		var rest:=Vector3.ZERO
		for k in 4:
			var j:=joints[i*4+k]
			var w:=weights[i*4+k]
			safe=safe and j>=0 and j<15 and w>=0.
			total+=w
			rest+=rig.get_bone_global_rest(item.skin.get_bind_bone(j))*item.skin.get_bind_pose(j)*points[i]*w
		safe=safe and absf(1.-total)<.001 and rest.distance_to(points[i])<.001 and normals[i].length()>.99
	for j in indices:safe=safe and j>=0 and j<points.size()
	check(safe and points.size()<1900 and indices.size()<10500,"bind pose, normals, triangles")
	return points.size()

func original_gone(source:MeshInstance3D):
	var valid:=true
	for i in source.mesh.get_surface_count():
		var a:=source.mesh.surface_get_arrays(i)
		var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		for idx in a[Mesh.ARRAY_INDEX]:
			for k in 4:
				if w[4*idx+k]>.0 and source.skin.get_bind_name(b[4*idx+k]) in [&"mantle",&"hem"]:
					valid=false
					break
	check(valid,"old GLB hem removed")

func simulate(hz:int):
	# Use the same wind phase at every sampling rate, independent of instance ID.
	hero._time=5.1
	var cloth:Cloth=hero.cape28
	var dt:=1./hz
	for j in hz:
		hero.rotation.y+=dt*2.7
		hero.position-=hero.basis.z*4.4*dt
		hero.pose(dt,"run",0.)
	check(cloth.bends[0].x>.1 and cloth.bends[0].z<-.02,"wind and turn")
	check(cloth.bends[0].distance_to(cloth.bends[10])>.003,"outer rails move separately")
	var rest:Vector3=cloth.bends[0]
	hero.pose(dt,"idle",0.)
	check(cloth.bends[0].x>.07,"inertia")
	for j in hz*2:hero.pose(dt,"idle",0.)
	check(cloth.bends[0].length()<.053 and rest.distance_to(cloth.bends[0])>.05,"settle")
	hero.react_to_hit(true,Vector2.RIGHT)
	for j in int(hz*.19):hero.pose(dt,"attack",.41)
	check(cloth.bends[0].length()>.01,"strike and recoil")
	for j in int(hz*.5):hero.sit(dt,Transform3D.IDENTITY,true,.24,.8)
	check(cloth.bends[0].x>.14,"ride")
	hero.sit(dt,Transform3D.IDENTITY,false,.43,.28)
	check(cloth.rig.transform.is_equal_approx(hero._rig.get_bone_global_pose(hero._mantle)),"boat")
	hero.pose(.7,"dodge",.56)
	hero.pose(0.,"dead",1.)
	for j in 15:check(cloth.rig.get_bone_global_pose(j).is_finite(),"finite track after pause")
	check(cloth.rig.transform.is_equal_approx(hero._rig.get_bone_global_pose(hero._mantle)),"pinned after dismount")

func run():
	hero=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	for job in 3:
		set_meta(&"sculpt24",0)
		hero.outfit(job,job,job)
		quality(0)
		var body:=hero._parts[0]
		var raw:=body.mesh
		quality(1)
		var medium:=body.mesh
		check(raw!=medium and not hero.cape28,"medium retains 0.27 body")
		quality(2)
		var count:=weighted(hero.cape28.cloth)
		var rig:Skeleton3D=hero.cape28.rig
		quality(3)
		check(rig==hero.cape28.rig and weighted(hero.cape28.cloth)>count,"ultra density and reuse")
		var pattern:Mesh=hero.cape28.cloth.mesh
		var fine:=body.mesh
		original_gone(body)
		gear.dress(hero,[7,4,5,8])
		hero.pose(.032,"attack",.51)
		check(hero.cape28.thread.get_shader_parameter("wool")==hero._garb.Cloth.albedo_color,"workshop dye")
		var before:=hero.blade_points()
		quality(1)
		check(not hero.cape28 and body.mesh==medium,"restore medium")
		quality(3)
		quality(0)
		check(not hero.cape28 and body.mesh==raw and hero._parts.size()==2,"restore retro")
		quality(3)
		check(hero.cape28.cloth.mesh==pattern and body.mesh==fine and hero.blade_points()==before,"cache and contact")
		for hz in [30,60]:simulate(hz)
		hero.outfit((job+1)%3,job,0)
		check(hero.cape28.cloth.mesh==pattern and hero._parts.size()==5,"race switch")
	hero.setup("hermit")
	check(not hero.cape28,"clear on class change")
	hero.free()
	print("TAILOR28 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
