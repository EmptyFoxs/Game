extends "portraits.gd"

const SESSION:="user://stubborn34.cfg"
const PLATES:={"Пуха":"puha","Бомба":"bomba","Зена":"zena","Вжик":"vzhik"}
const PARTS:={"Пуха":8,"Бомба":6,"Зена":9,"Вжик":8}
var shapes34:={}
var shots34:=0

func inspect34(who:String,a):
	var parts:Array=a.find_children("*","MeshInstance3D",true,false)
	check(a.who==who and a.arms.size()==2 and a.head!=null,"Roster "+who)
	check(parts.size()==PARTS[who],"Keep articulated part count "+who)
	var tris:=0
	var bent:=0
	var data:={}
	for part in parts:
		check(part.mesh.get_surface_count()==1,"Batched "+who+" "+part.name)
		var arrays=part.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var ok:bool=vertices.size()==arrays[Mesh.ARRAY_NORMAL].size() and vertices.size()==arrays[Mesh.ARRAY_COLOR].size()
		for p in vertices:
			if not p.is_finite():ok=false
		check(ok,"Finite rig "+who)
		var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
		for i in range(0,vertices.size(),3):
			if normals[i].dot(normals[i+1])<.999 or normals[i].dot(normals[i+2])<.999:bent+=1
		data[part]=vertices
		tris+=vertices.size()/3
	check(bent*4>tris,"Curved profiles "+who+" "+str(bent)+"/"+str(tris))
	check(tris<=12000,"Triangle budget "+who+" "+str(tris))
	var h:float=a.bounds().size.y
	check(h>2.35 and h<2.84 if who=="Бомба" else h>1.28 and h<1.9,"Race height "+who)
	var heads:int=hash(data[a.head])
	check(not shapes34.has(heads),"Unique facial and crown vertices "+who)
	shapes34[heads]=true
	var main=a.arms[1].get_node("Relic")
	var extent:Vector3=main.get_aabb().size
	match who:
		"Пуха":
			check(extent.x>.46 and extent.y>2.2 and extent.z>.27,"Three-dimensional portal")
			check(a.gems.size()==1 and a.gems[0].get_parent()==a.arms[1],"Stone belongs to staff arm")
			check(a.head.get_aabb().size.x>.74 and a.head.get_aabb().size.y>.63,"Rolled hat brim")
		"Бомба":
			check(extent.x>.49 and extent.y>1.23 and extent.z>.42,"Diamond club volume")
			check(a.arms[0].get_aabb().size.x>a.arms[1].get_aabb().size.x*.8,"Single shoulder guard")
			check(a.gems.is_empty(),"No spell on club")
		"Зена":
			check(extent.y>1.8 and a.gems.size()==1,"Beacon stands clear of armour")
			check(a.arms[0].has_node("Shield") and a.tail!=null,"Strapped shield and cape")
			check(a.head.get_aabb().size.z>.65,"Crest reaches back over cloak")
		"Вжик":
			var left=a.arms[0].get_node("Relic")
			check(extent.x>.29 and extent.z>.35 and left.get_aabb().size.is_equal_approx(extent),"Twin fangs")
			check(left.get_aabb().get_center().x<0. and main.get_aabb().get_center().x>0.,"Edges point away from the body")
			check(a.tail.get_aabb().size.z>.4 and a.tail.get_aabb().size.x>.69,"Split tail")
	var grip:Transform3D=main.transform
	var moved:Transform3D=main.global_transform
	var clearance:=INF
	for frame in 80:
		a.animate(.089)
		var b:AABB=main.global_transform*main.get_aabb()
		clearance=minf(clearance,b.position.y)
		check(grip.is_equal_approx(main.transform),"Hand lock "+who)
	check(clearance>-.046,"Weapon clears ground "+who+" "+str(clearance))
	check(not moved.is_equal_approx(main.global_transform),"Moving arm "+who)
	print("STUBBORN34 ",who," ",parts.size()," surfaces ",tris," triangles, weapon ",extent," height ",h)

func crown34(who:String):
	if DisplayServer.get_name()=="headless":return
	var top:=INF
	var skull:MeshInstance3D=album.actor.head
	for v in skull.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		top=minf(top,album.camera.unproject_position(skull.global_transform*v).y)
	check(top>2. and top<album.view.size.y*.3,"Headroom "+who+" "+str(top))

func frame34(tag:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	check(shot.save_webp(capture+"/stubborn34-"+tag+".webp",false,.94)==OK,"Screenshot "+tag)
	shots34+=1

func run():
	capture=OS.get_environment("STUBBORN34_SHOTS")
	g=load("res://world.tscn").instantiate()
	g.save_path=SESSION
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	cast=g.castbook
	album=cast.gallery
	await frames()
	g.command("enter")
	var stage:=Node3D.new()
	root.add_child(stage)
	for who in PLATES:
		var actor=cast.spawn(stage,"Конопуха" if who=="Пуха" else who,Vector2.ZERO)
		inspect34(who,actor)
		cast.clear()
		await frames()
	stage.queue_free()
	g.command("saga_open")
	await press("saga_play")
	await press("saga_cast")
	await press("castbook_book2")
	for who in PLATES:
		var slot:int=album.items.find(who)
		check(slot>=0 and slot<album.ROWS,"Roster page "+who)
		await press("castbook_pick"+str(slot))
		check(album.selected==who and not album.zoom,"Album selection "+who)
		if DisplayServer.get_name()!="headless":
			check(album.actor.who==who and shapes34.has(hash(album.actor.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])),"Gallery equals field "+who)
		await frame34(PLATES[who]+"-front")
		await press("castbook_zoom")
		check(album.zoom,"Close view "+who)
		crown34(who)
		await frame34(PLATES[who]+"-face")
		await press("castbook_right")
		crown34(who)
		await press("castbook_left")
		await press("castbook_zoom")
		for j in 3:await press("castbook_right")
		await frame34(PLATES[who]+"-back")
	await press("castbook_back")
	check(g.page=="saga" and album.view==null,"Gallery cleanup")
	g.queue_free()
	await frames()
	for path in [SESSION,SESSION+".profiles"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("STUBBORN34 ",checks," checks, ",failed," failures, ",shots34," captures")
	quit(1 if failed else 0)
