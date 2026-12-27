extends SceneTree
## Test real folk models in both recruitment orders. Each coat keeps its
## original two material slots. All new gear shares one extra skinned draw.
const Regalia=preload("res://company23/regalia28.gd")
const Resident=preload("res://folk/npc.gd")
const BUDGET:=[2000,3800,7600,12000]
const SOCKETS:=[["body","head","handR","armL"],["body","head","handR","handL"],["body","head","handR","handL"]]
var wardrobe:=Regalia.new()
var checks:=0
var failures:=0
var patterns:={}
var counts:=[[],[],[]]

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	failures+=1
	printerr("FAIL REGALIA10 ",what)

func spawn(i:int):
	var actor:=Resident.new()
	root.add_child(actor)
	var cursor:=Resident._resident
	Resident._resident=1
	actor.setup(["smith","priest","citizen"][i-2])
	Resident._resident=cursor
	return actor

func quality(level:int):
	set_meta(&"sculpt24",level)
	call_group(&"sculpt24",&"refit_sculpt24")

func coat(item:MeshInstance3D,i:int,level:int,party:bool):
	var label:="%d/%d party=%s "%[i,level,party]
	var skin:=item.skin
	check(item.mesh.get_surface_count()==2,label+"silk and metal surfaces")
	var used:={}
	var draped:=false
	var valid:=true
	for k in item.mesh.get_surface_count():
		var a:=item.mesh.surface_get_arrays(k)
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
		for v in a[Mesh.ARRAY_INDEX]:
			var j:int=v*4
			var total:=w[j]+w[j+1]+w[j+2]+w[j+3]
			if absf(1.-total)>.0001:valid=false
			if w[j+2]>.01:draped=true
			used[skin.get_bind_name(b[j])]=true
	check(valid and draped==party,label+"cloth weights confined to party")
	check(used.has(&"head")==bool(level<2),label+"exactly one base head")
	check(used.has(&"handR")==bool(i==4 or not party),label+"town tools removed on recruitment")
	check(used.has(&"handL")==bool(i!=3 or not party),label+"priest's staff")

func kit(item:MeshInstance3D,i:int,level:int):
	var label:="%d/%d "%[i,level]
	check(item.mesh.get_surface_count()==1,label+"one draw")
	check(item.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON,label+"regular shadows")
	check((item.material_override is ShaderMaterial)==(level>=2),label+"materials")
	if level>=2:check(item.material_override.get_shader_parameter("precise")==bool(level==3),label+"ultra stitching")
	var a:=item.mesh.surface_get_arrays(0)
	var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	var pos:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var bounds:={}
	var skin:=item.skin
	var valid:=normals.size()==pos.size() and joints.size()==pos.size()*4 and weights.size()==joints.size()
	var contact:=[false,false,false]
	for j in pos.size():
		var b:=joints[j*4]
		if b<0 or b>=skin.get_bind_count():
			valid=false
			break
		var p:=skin.get_bind_pose(b)*pos[j]
		var socket:=String(skin.get_bind_name(b))
		valid=valid and p.is_finite() and normals[j].is_normalized() and is_equal_approx(weights[j*4],1.)
		valid=valid and socket in SOCKETS[i-2]
		if not bounds.has(socket):bounds[socket]=AABB(p,Vector3.ZERO)
		bounds[socket]=bounds[socket].expand(p)
		if i==2 and socket=="handR":
			if p.distance_to(Vector3(-.022,-.347,.473))<.002:contact[0]=true
		if i==3 and socket=="handR":
			if p.distance_to(Vector3(-.085,-.229,.202))<.002:contact[0]=true
		if i==4:
			if socket=="handR" and absf(p.distance_to(Vector3(-.022,-.472,.29))-.025)<.0001:contact[0]=true
			if socket=="handL" and absf(p.distance_to(Vector3(.022,-.472,.29))-.025)<.0001:contact[1]=true
			if socket=="body" and p.distance_to(Vector3(0,.228,.333))<.002:contact[2]=true
	for idx in faces:valid=valid and idx>=0 and idx<pos.size()
	check(valid and bounds.size()==SOCKETS[i-2].size(),label+"indices, normals, weights, sockets")
	check(contact[0] and (i!=4 or (contact[1] and contact[2])),label+"tool contact points")
	var count:=faces.size()/3
	check(count>800 and count<BUDGET[level],label+"triangle budget "+str(count))
	if level:check(count>counts[i-2][-1],label+"increasing detail")
	counts[i-2].append(count)

func run():
	for start in [0,3]:
		quality(start)
		var townsfolk:={}
		var party:={}
		var kits:={}
		for i in range(2,5):
			party[i]=spawn(i)
			kits[i]=wardrobe.dress(party[i],i,start)
			townsfolk[i]=spawn(i)
			check(wardrobe.dress(townsfolk[i],i-3,start)==null,"no tools on unrelated trades")
		for level in [0,1,2,3,2,0,3]:
			quality(level)
			for i in range(2,5):
				var member=party[i]
				var item:MeshInstance3D=kits[i]
				var town:MeshInstance3D=townsfolk[i]._attire24
				check(member._attire24.mesh!=town.mesh and item.skin==town.skin,"isolated coats, same skeleton")
				check(item.get_node(item.skeleton)==member._rig and item.skin==item.source.skin,"matching live rig")
				check(member._rig.find_children("TrailGear28","MeshInstance3D",true,false).size()==1,"single kit")
				check(not townsfolk[i]._rig.find_child("TrailGear28",true,false),"town unaffected")
				var key:int=level*3+i
				var pair:=[member._attire24.mesh,item.mesh]
				if patterns.has(key):
					check(pair==patterns[key],"reuse after setting or recruitment changes")
				else:
					patterns[key]=pair
					kit(item,i,level)
					coat(item.source,i,level,true)
					coat(town,i,level,false)
				check(wardrobe.refresh(member,i,level)==item and pair==[item.source.mesh,item.mesh],"idempotent refresh")
		for n in party.values()+townsfolk.values():n.free()
		check(get_nodes_in_group(&"sculpt24").is_empty(),"no lingering listeners")
	print("REGALIA10 ",checks," checks, ",failures," failures, triangles ",counts)
	quit(1 if failures else 0)
