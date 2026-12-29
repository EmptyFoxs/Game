extends SceneTree
## Exercise both orders: a companion created in Retro and switched to Ultra
## can have a different Skin instance from one recruited at Ultra initially.
const Actor=preload("res://actors/actor.gd")
const Resident=preload("res://folk/npc.gd")
const Gear=preload("res://company23/gear28.gd")
const BUDGET:=[2000,3800,7600,12000]
const SOCKETS:=[["head","body"],["head","chest","handslot.r"]]
var checks:=0
var failures:=0
var patterns:={}
var counts:=[[],[]]
var gear:=Gear.new()

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	printerr("FAIL GEARPARTY ",what)
	failures+=1

func quality(level:int):
	set_meta(&"rounded23",level>0)
	call_group(&"armour23",&"refit_armour23")
	set_meta(&"sculpt24",level)
	call_group(&"sculpt24",&"refit_sculpt24")

func spawn(i:int):
	if i==0:
		var n:=Resident.new()
		root.add_child(n)
		var prev:=Resident._resident
		Resident._resident=2
		n.setup("citizen")
		Resident._resident=prev
		return n
	var m:=Actor.new()
	root.add_child(m)
	m.setup("archer")
	m.scale=Vector3.ONE*.91
	return m

func inspect(kit:MeshInstance3D,trade:int,level:int):
	var label:="%s/%d "%[["master","mel"][trade],level]
	check(kit.mesh.get_surface_count()==1,label+"one draw")
	check(kit.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON,label+"ordinary shadows")
	check((kit.material_override is ShaderMaterial)==(level>=2),label+"material")
	if level>=2:check(kit.material_override.get_shader_parameter("precise")==bool(level==3),label+"ultra stitching")
	var a:=kit.mesh.surface_get_arrays(0)
	var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	var pos:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normal:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var count:=faces.size()/3
	var bounds:={}
	var sockets:Array=SOCKETS[trade].duplicate()
	if trade==0 and level>=2:sockets.append_array(["handR","handL"])
	var valid:=pos.size()==normal.size() and joints.size()==4*pos.size() and weights.size()==joints.size()
	for j in pos.size():
		var b:=joints[j*4]
		if b<0 or b>=kit.skin.get_bind_count():
			valid=false
			break
		var point:=kit.skin.get_bind_pose(b)*pos[j]
		var socket:=String(kit.skin.get_bind_name(b))
		valid=valid and point.is_finite() and normal[j].is_normalized()
		valid=valid and is_equal_approx(weights[j*4],1.) and socket in sockets
		if not bounds.has(socket):bounds[socket]=AABB(point,Vector3.ZERO)
		bounds[socket]=bounds[socket].expand(point)
	for idx in faces:valid=valid and idx>=0 and idx<pos.size()
	check(valid and bounds.size()==sockets.size(),label+"binds, weights, normals and indices")
	if trade==0:
		check(bounds.head.end.z>.25 and bounds.head.position.y>.159,label+"headlamp ahead of brow")
		check(bounds.body.position.z<-.4 and bounds.body.end.y>.89,label+"braces over pack")
	else:
		var chalk:AABB=bounds["handslot.r"]
		check(absf(chalk.end.y-.178)<.001 and chalk.size.x<.058 and chalk.size.z<.058,label+"chalk length and grip")
		check(bounds.chest.end.y>.63 and bounds.chest.end.x>.49,label+"maps above left shoulder")
	check(count>800 and count<BUDGET[level],label+"triangle bound "+str(count))
	if level>0:check(count>counts[trade][-1],label+"increasing detail")
	counts[trade].append(count)

# Only count referenced vertices. High retains the vertex buffers of the
# imported GLB but removes entire triangles, including the old chest.
func extent(item:MeshInstance3D,joint:StringName)->AABB:
	var box:=AABB()
	if not is_instance_valid(item) or not item.is_visible_in_tree():return box
	var skin:=item.skin
	var mesh:=item.mesh
	var slot:=-1
	for i in skin.get_bind_count():
		if skin.get_bind_name(i)==joint:slot=i
	if slot<0:return box
	var bind:=skin.get_bind_pose(slot)
	var first:=true
	for i in mesh.get_surface_count():
		var a:=mesh.surface_get_arrays(i)
		var bones:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		for idx in a[Mesh.ARRAY_INDEX]:
			if bones[4*idx]!=slot or weights[4*idx]<.99:continue
			var p:=bind*vertices[idx]
			if first:box.position=p
			first=false
			box=box.expand(p)
	return box

func weapon(enemy,guide,kit:MeshInstance3D,level:int):
	var label:="archer/%d "%level
	var body:MeshInstance3D=enemy._parts[0]
	var bow:=extent(body,&"weapon")
	check(body.get_node(body.skeleton)==enemy._rig and bow.size.x>1. and bow.end.y>.80,label+"indexed crossbow survives on live rig")
	enemy.pose(.016,"attack",.57)
	var socket:Transform3D=enemy._rig.get_bone_global_pose(enemy._sword)
	check(enemy._rig.get_bone_pose_scale(enemy._sword).is_equal_approx(Vector3.ONE) and (socket.basis*Vector3.RIGHT*bow.size.x).length()>1.,label+"bow open during attack")
	check(not guide._detail.visible and kit.is_visible_in_tree(),label+"only maps on Mel")
	check(enemy._detail.is_visible_in_tree()==(level<2),label+"enemy regalia switches")
	var outfit:MeshInstance3D=enemy._detail if level<2 else enemy.sculpt24.detail
	var quiver:=extent(outfit,&"chest")
	check(quiver.end.x>.49 and quiver.end.y>.37,label+"enemy quiver above shoulder")
	if level>=2:
		var back:=extent(guide.sculpt24.detail,&"chest")
		check(back.size.x>.75 and back.end.y<.32 and back.end.x<.46,label+"guide torso without quiver")
		check(extent(guide.sculpt24.detail,&"weapon").size.is_zero_approx(),label+"no second bow on guide")
	else:
		check(not is_instance_valid(guide.sculpt24.detail) and not is_instance_valid(enemy.sculpt24.detail),label+"no double outfits")

func run():
	for start in [0,3]:
		quality(start)
		var ordinary:=[spawn(0),spawn(1)]
		var party:=[spawn(0),spawn(1)]
		var kits:=[]
		for i in 2:
			check(gear.dress(ordinary[i],i+2,start)==null,"no replacement for other companions")
			var item:=gear.dress(party[i],i,start)
			kits.append(item)
			check(gear.dress(party[i],i,start)==item,"idempotent dress")
		for level in [0,1,2,3,2,0,3]:
			quality(level)
			for i in 2:
				var n=party[i]
				var kit:MeshInstance3D=kits[i]
				check(kit.skin==kit.source.skin and kit.get_node(kit.skeleton)==n._rig,"live rig")
				check(n._rig.find_children("TrailGear28","MeshInstance3D",true,false).size()==1,"single kit")
				var key:int=level*2+i
				if patterns.has(key):check(patterns[key]==kit.mesh,"mesh reused")
				else:
					patterns[key]=kit.mesh
					inspect(kit,i,level)
				if i==0:
					check(n._attire24.mesh==ordinary[0]._attire24.mesh,"mason still shared")
					n.walking(true)
					n.position.z+=.057
					n._process(.016)
					continue
				for clip in ["idle","run","idle"]:
					n.position.z-=.045
					n.pose(.016,clip,0.)
					check(n._rig.get_bone_pose_scale(n._sword).length()<.001,"crossbow stowed")
					check(n._rig.get_bone_pose_scale(n._grip_r).is_equal_approx(Vector3.ONE),"intact chalk grip")
				var enemy=ordinary[1]
				weapon(enemy,n,kit,level)
				check(n._parts[0].mesh==enemy._parts[0].mesh,"shared harness untouched")
		for n in party+ordinary:n.free()
		check(get_nodes_in_group(&"sculpt24").is_empty(),"no lingering graphics listeners")
	print("GEARPARTY ",checks," checks, ",failures," failures, triangles ",counts)
	quit(1 if failures else 0)
