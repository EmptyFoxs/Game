extends SceneTree

const Scenery=preload("res://wild/scenery.gd")
const SAVE:="user://drumir_nature_test.cfg"
var g
var w
var checks:=0
var failed:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func capture(label:String):
	var folder:=OS.get_environment("CAPTURE")
	if folder.is_empty() or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(folder+"/nature-"+label+".png")==OK,label)

func layouts():
	var scenery:=Scenery.new()
	for zone in 12:
		var low:=[]
		for level in [0,2]:
			var tile:=Node3D.new()
			scenery.quality=level
			var blocks:=scenery.build(zone,72381+zone,tile,false,[])
			if level==0:low=blocks
			else:check(blocks==low,"Quality preserves collisions and routes in zone "+str(zone))
			var parts:=0
			for node in tile.get_children():
				if node.name not in ["Meadow","Brush","Blossoms","Bedrock"]:continue
				parts+=1
				check(node.multimesh.mesh==scenery._meshes[String(node.name)],"Shared geometry")
				check(node.multimesh.mesh.get_surface_count()==1,"Single batch for "+node.name)
				check(node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"No additional shadow passes")
			check(parts<=4,"Bounded number of batches")
			if zone in [0,4,5,6,7,8,9]:
				check(tile.has_node("Meadow") and tile.has_node("Blossoms"),"Riparian vegetation "+str(zone))
			tile.free()

func coasts():
	# Sample the same coastline from adjoining tiles. No visible discontinuity
	# or duplicate material is permitted at the common edge.
	var coast:=Scenery.new()
	coast.is_land=func(p:Vector2):return p.y<2.*sin(.26*p.x)
	coast.surf=w.sea.style
	var edge:=PackedVector2Array()
	for x in 2:
		var tile:=Node3D.new()
		tile.position=Vector3(x*48,0,0)
		coast.build(4,240+x,tile,false,[])
		var surf=tile.get_node_or_null("Foreshore")
		check(surf!=null and surf.material_override==w.sea.style,"Shallow surf and ocean share the same light")
		if surf!=null:
			var a:Array=surf.mesh.surface_get_arrays(0)
			var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
			for i in 25:
				if x==0:edge.append(uv[i*25+24])
				else:check(edge[i]==uv[i*25],"Coast continuity, row "+str(i))
		tile.free()

func run():
	layouts()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	g=load("res://world.tscn").instantiate()
	g.save_path=SAVE
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	w=g.wild
	w.enter(w.START)
	var sea=w.sea
	var life=sea.life
	check(w.chunks[Vector2i.ZERO].root.has_node("Flowerbeds"),"City planting borders")
	check(life.nodes[life.MOTH].visible and not life.nodes[life.GULL].visible,"Butterflies over land")
	await capture("square")
	coasts()
	var old=life.nodes[life.MOTH]
	var resource=life.groups[life.MOTH]
	w.enter(Vector2(55,14))
	check(life.nodes[life.MOTH]!=old and life.groups[life.MOTH]==resource,"Rebuild scene with cached animals")
	await capture("bank")
	w.enter(Vector2(-420,16))
	check(w.sail() and life.nodes[life.FISH].visible and not life.nodes[life.MOTH].visible,"Shoals at sea")
	check(sea.style.get_shader_parameter("hull_span")==Vector2(sea.Ship.BEAM[0],sea.Ship.LENGTH[0]),"Contact follows the hull")
	await capture("shoal")
	w.travel_time=288.
	g.quality=0
	w.tick(.25)
	check(not life.nodes[life.GULL].visible and life.nodes[life.FISH].visible,"Gulls settle at dusk")
	check(life.groups[life.FISH].visible_instance_count==life.COUNTS[life.FISH][0],"Low detail fauna")
	w.travel_time=0.
	w.enter(w.center(11)+w.START)
	check(sea.style.get_shader_parameter("hull_span")==Vector2.ZERO,"No phantom boat on land")
	check(not life.nodes[life.MOTH].visible and not life.nodes[life.FISH].visible,"No butterflies in ice")
	await capture("glacier")
	g.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("NATURE ",checks," checks, ",failed," failures")
	quit(1 if failed>0 else 0)
