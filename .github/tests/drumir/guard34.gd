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
	var tip:=-INF
	var boss:=INF
	var finite:=true
	var reaches:=[0.,0.]
	var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	for i in a[Mesh.ARRAY_VERTEX].size():
		var k:int=a[Mesh.ARRAY_BONES][4*i]
		var name:=item.skin.get_bind_name(k)
		names[name]=true
		var p:=item.skin.get_bind_pose(k)*points[i]
		finite=finite and p.is_finite() and normals[i].is_finite() and normals[i].length()>.98
		if name==&"weapon":tip=maxf(tip,p.y)
		if name==&"handslot.l":boss=minf(boss,p.distance_to(Vector3(.044,0.,.320)))
		if name==&"chest":
			var side:=int(p.x>0.)
			reaches[side]=maxf(reaches[side],absf(p.x))
	check(finite,"finite normals and positions")
	check(absf(tip-1.049)<.0006,"edge reaches the attack trace")
	check(boss<.0006,"boss reaches the parry contact")
	check(reaches[1]-reaches[0]>.021,"shield shoulder protects the neck, sword shoulder cut back")
	check(not hero._detail.visible,"no overlapping ceremonial fittings")
	for tag in [".l",".r"]:
		for limb in ["upperleg","lowerleg","upperarm","lowerarm","hand","handslot"]:
			check(names.has(StringName(limb+tag)),"articulated "+limb+tag)
	var base:=hero._parts[0]
	var tallest:=-INF
	var dressed:=tri
	var original_blade:=false
	for i in base.mesh.get_surface_count():
		var source:=base.mesh.surface_get_arrays(i)
		dressed+=source[Mesh.ARRAY_INDEX].size()/3
		for v in source[Mesh.ARRAY_INDEX]:
			var k:int=source[Mesh.ARRAY_BONES][4*v]
			if base.skin.get_bind_name(k)==&"weapon" and base.mesh.surface_get_name(i)!="Leather":original_blade=true
			if base.skin.get_bind_name(k)!=&"head":continue
			var point:Vector3=base.skin.get_bind_pose(k)*source[0][v]
			tallest=maxf(tallest,point.y)
	check(tallest>.21 and tallest<.31,"old plume removed, underhelmet retained")
	check(not original_blade and dressed<46000,"single blade, combined base and harness triangle budget")
	var cloak:AABB=hero.cape28.cloth.mesh.get_aabb()
	var cloth:Array=hero.cape28.cloth.mesh.surface_get_arrays(0)
	var pts:PackedVector3Array=cloth[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=cloth[Mesh.ARRAY_TEX_UV]
	var hem:=AABB(pts[-1],Vector3.ZERO)
	for i in pts.size():
		if uv[i].y>.999:hem=hem.expand(pts[i])
	check(cloak.size.x>.86 and cloak.size.x<1.01 and cloak.size.z>.55,"open pleats leave room for sword arm")
	check(hem.get_center().x>.18 and hem.size.y>.15 and hem.position.y>-1.21,"swept hem reveals the boots")
	print("FIELD34 ",tri," harness, ",dressed," with body")

func visor(hero:Actor):
	var base:=hero._parts[0]
	var old:=base.mesh
	var rails:Skeleton3D=hero.cape28.rig
	var shell:Mesh=hero.sculpt24.detail.mesh
	hero.set_meta(&"bare34",true)
	hero.refit_sculpt24()
	var f:=base.mesh
	check(f!=old and hero.cape28.rig==rails,"remove visor without respawning cape")
	var face:MeshInstance3D=hero.sculpt24.detail
	var open:Mesh=face.mesh
	var clean:=f.get_surface_count()==old.get_surface_count()
	var tri:int=open.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	var total:=tri
	var parts:=open.surface_get_arrays(0)
	var skin_count:=0
	var hair_count:=0
	var eyes:=[false,false]
	for v in parts[Mesh.ARRAY_VERTEX].size():
		var k:int=parts[Mesh.ARRAY_BONES][4*v]
		if face.skin.get_bind_name(k)!=&"head":continue
		var slot:Vector2=parts[Mesh.ARRAY_TEX_UV2][v]
		var p:Vector3=face.skin.get_bind_pose(k)*parts[Mesh.ARRAY_VERTEX][v]
		if slot.x<.5:skin_count+=1
		if absf(slot.x-1.)<.1:hair_count+=1
		if absf(slot.x-5.)<.1 and p.z>.08 and absf(p.y-.122)<.025:eyes[int(p.x>0.)]=true
	check(eyes[0] and eyes[1] and skin_count>500 and hair_count>300,"distinct eyes, skin and hair")
	check(open!=shell and open.get_surface_count()==1,"bare face on the same single draw")
	# The bare variant replaces the imported steel shell, so count
	# both meshes together. Do not charge the saved faces twice.
	for i in f.get_surface_count():
		var a:=f.surface_get_arrays(i)
		clean=clean and old.surface_get_name(i)==f.surface_get_name(i)
		var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		total+=indices.size()/3
		for j in range(0,indices.size(),3):
			if indices[j]==indices[j+1] and indices[j]==indices[j+2]:continue
			var bone:=base.skin.get_bind_name(a[Mesh.ARRAY_BONES][indices[j]*4])
			if bone in [&"head",&"crest_elf",&"crest_dwarf"]:clean=false
	check(clean,"remove legacy head faces, keep material order")
	check(total<46000,"bare face and harness triangle budget")
	print("OPEN34 ",tri," with face, ",total," with body")
	hero.set_meta(&"bare34",false)
	hero.refit_sculpt24()
	check(base.mesh==old and hero.sculpt24.detail.mesh==shell,"restore cached visor at the same quality")
	hero.set_meta(&"bare34",true)
	hero.refit_sculpt24()
	check(base.mesh==f and hero.sculpt24.detail.mesh==open and hero.cape28.rig==rails,"reuse bare body")
	hero.set_meta(&"bare34",false)
	hero.refit_sculpt24()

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
			visor(hero)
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
			check(hero._parts[0].mesh==original and not hero.cape28 and hero._detail.visible,"ceremonial original restored")
	hero.free()
	print("GUARD34 ",checks," checks, failures ",failures)
	quit(int(failures!=0))
