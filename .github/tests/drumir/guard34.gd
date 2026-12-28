extends SceneTree
## Geometry, motion, contact and tier changes on the live rig. The visual
## comparison at the bridge is separate from these mechanical invariants.
const Actor=preload("res://actors/actor.gd")
var checks:=0
var failures:=0

func _initialize():
	run.call_deferred()

func check(ok:bool,message:String):
	checks+=1
	if ok:return
	failures+=1
	push_error(message)

func inspect(hero:Actor):
	var item:MeshInstance3D=hero.sculpt24.detail
	var a:=item.mesh.surface_get_arrays(0)
	var tri:int=a[Mesh.ARRAY_INDEX].size()/3
	check(item.mesh.get_surface_count()==1 and tri>8000 and tri<24000,"field harness draw and triangle budget")
	var names:={}
	for i in a[Mesh.ARRAY_VERTEX].size():
		var k:int=a[Mesh.ARRAY_BONES][4*i]
		names[item.skin.get_bind_name(k)]=true
	for tag in [".l",".r"]:
		for limb in ["upperleg","lowerleg","upperarm","lowerarm","hand","handslot"]:
			check(names.has(StringName(limb+tag)),"articulated "+limb+tag)
	var base:=hero._parts[0]
	var tallest:=-INF
	for i in base.mesh.get_surface_count():
		var source:=base.mesh.surface_get_arrays(i)
		for v in source[Mesh.ARRAY_INDEX]:
			var k:int=source[Mesh.ARRAY_BONES][4*v]
			if base.skin.get_bind_name(k)!=&"head":continue
			var point:Vector3=base.skin.get_bind_pose(k)*source[0][v]
			tallest=maxf(tallest,point.y)
	check(tallest>.21 and tallest<.31,"old plume removed, underhelmet retained")
	var cloak:AABB=hero.cape28.cloth.mesh.get_aabb()
	check(cloak.size.x>1.15 and cloak.size.z>.55,"open pleats on field cloak")

func run():
	var hero:=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	set_meta(&"sculpt24",0)
	for race in 3:
		hero.outfit(race,0,race)
		var original:=hero._parts[0].mesh
		for quality in [2,3]:
			set_meta(&"sculpt24",quality)
			hero.refit_sculpt24()
			inspect(hero)
			var r:=hero._rig
			for i in 15:hero.pose(1./60.,"idle",0.)
			for i in 31:hero.pose(1./60.,"block",i/60.)
			var l:=r.get_bone_global_pose(hero._legs[0][2]).origin
			var right:=r.get_bone_global_pose(hero._legs[1][2]).origin
			check(l.x-right.x>.56 and right.z-l.z>.37,"braced stance")
			check(absf(l.y-.119)<.002 and absf(right.y-.119)<.002,"both boots grounded")
			var socket:=r.get_bone_global_pose(hero._sword).origin
			check(socket.y>1.26 and socket.z>.38,"sword raised")
			var point:=r.global_transform*r.get_bone_global_pose(hero._shield)*Vector3(.044,0.,.267)
			check(hero.bind_guard34(null).distance_to(point)<.0001,"shield boss still receives contact")
			set_meta(&"sculpt24",0)
			hero.refit_sculpt24()
			check(hero._parts[0].mesh==original and not hero.cape28,"ceremonial original restored")
	hero.free()
	print("GUARD34 ",checks," checks, failures ",failures)
	quit(int(failures!=0))
