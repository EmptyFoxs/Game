extends "walksmoke34.gd"

# A single new profile. Movement outdoors uses walksmoke's touch stick and its
# short-range avoidance of obstacles and packs. Inside, tap the in-game guide.
# Crossing a threshold requires a HUD button, never a direct scene entry.
var l
var taps:=0
var rooms:=0
var local_steps:=0
var snapshots:=0
var restored:=0
var labels:=[]
var states:=[]
var waypoints:=[]
var witnesses:=[]
var crossings:=0
var edge_samples:=0
var gate_tiles:=[]
var road_edges:=0
var complete:=false
var capture_dir:=OS.get_environment("FROMGATE34_SHOTS")

func press(key:String):
	if not failed.is_empty():return
	for i in 3:await process_frame
	if not ok(g.hud.zones.has(key),"missing "+key+" on "+g.page+" "+str(g.hud.zones.keys())):return
	var rect:Rect2=g.hud.zones[key]
	if not ok(Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"offscreen button "+key):return
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=2
		e.pressed=down
		e.position=rect.get_center()
		g.hud._input(e)
	taps+=1
	await process_frame

func launch():
	g=scene.instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	w=g.wild
	t=w.tales
	l=g.locals
	await process_frame

func retire():
	g.queue_free()
	await process_frame
	await process_frame

func take(label:String):
	if not failed.is_empty():return
	g.update_camera(1.)
	await process_frame
	if not ok(g.detail_quality()==3 and g.sun.shadow_enabled,"full detail "+label):return
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func recover():
	if g.hp>g.max_hp*.61 or g.hp<=0. or g.potions<=0 or g.cooldown[4]>0:return
	var pos:Vector2=g.hud.action_center(4)
	if not ok(Rect2(Vector2.ZERO,g.hud.size).has_point(pos),"potion on screen"):return
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=5
		e.pressed=down
		e.position=pos
		g.hud._input(e)
	taps+=1

# Compare the actual neighbouring meshes and their shader parameters
# while both chunks are still present. The 25 samples span each 48 m edge.
func seam(a:Vector2i,b:Vector2i):
	if a==b:return
	var change:=b-a
	if not ok(maxi(absi(change.x),absi(change.y))==1 and w.chunks.has(a) and w.chunks.has(b),"streamed adjacent terrain "+str(a)+" "+str(b)):return
	if change.x!=0 and change.y!=0:
		var corner:=Vector2i(a.x,b.y)
		seam(a,corner)
		seam(corner,b)
		return
	var first:MeshInstance3D=w.chunks[a].root.get_node("Soil")
	var second:MeshInstance3D=w.chunks[b].root.get_node("Soil")
	var ma:=first.mesh.surface_get_arrays(0)
	var mb:=second.mesh.surface_get_arrays(0)
	if not ok(ma[Mesh.ARRAY_VERTEX].size()==625 and mb[Mesh.ARRAY_VERTEX].size()==625,"full edge resolution"):return
	var facing:=0 if change.x==1 else (1 if change.x==-1 else (2 if change.y==1 else 3))
	var back:=facing^1
	var outmask:int=first.material_override.get_shader_parameter("links34")
	var inmask:int=second.material_override.get_shader_parameter("links34")
	var from:Vector4=first.material_override.get_shader_parameter("edges34")
	var to:Vector4=second.material_override.get_shader_parameter("edges34")
	var connected:bool=(outmask&(1<<facing))!=0
	if connected:road_edges+=1
	ok(connected==((inmask&(1<<back))!=0) and is_equal_approx(from[facing],to[back]),"road alignment")
	var largest:=0.
	var worst_normal:=0.
	for i in 25:
		var ai: int=[i*25+24,i*25,600+i,i][facing]
		var bi: int=[i*25+24,i*25,600+i,i][back]
		var p:Vector3=first.global_transform*ma[Mesh.ARRAY_VERTEX][ai]
		var q:Vector3=second.global_transform*mb[Mesh.ARRAY_VERTEX][bi]
		largest=maxf(largest,p.distance_to(q))
		worst_normal=maxf(worst_normal,ma[Mesh.ARRAY_NORMAL][ai].distance_to(mb[Mesh.ARRAY_NORMAL][bi]))
		edge_samples+=1
	ok(largest<.001 and worst_normal<.002,"terrain seam "+str(a)+" "+str(b)+" gap "+str(largest)+" normal change "+str(worst_normal))
	crossings+=1

func inspect_gate(id:int):
	var tile:Vector2i=w.cell(w.pos())
	if not ok(tile==w.data.CELLS[id] and w.chunks.has(tile),"hub streamed"):return
	var visible:=0
	for child in w.chunks[tile].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			visible+=child.multimesh.visible_instance_count
	if ok(visible>0,"roadside foliage "+str(id)):gate_tiles.append(id)

func road(target:Vector2,name:String,site:=""):
	if not failed.is_empty():return
	if not ok(w.active and g.page=="" and not l.active,"road starts in world "+name):return
	await process_frame
	await process_frame
	var start_m:=length_m
	var last:Vector2=w.pos()
	var aim:=target
	var radius:=1.11 if not site.is_empty() else 3.
	finger(true)
	for i in 5100:
		if not failed.is_empty() or w.pos().distance_to(target)<radius:break
		if i%18==0 or w.pos().distance_to(aim)<.54:
			aim=bearing(target)
		steer(aim,w.pos().distance_to(target)<2.83)
		recover()
		var origin:Vector2i=w.cell(w.pos())
		advance()
		seam(origin,w.cell(w.pos()))
		if not failed.is_empty():print("Interrupt hp=",g.hp," page=",g.page," world=",w.active," sail=",w.sail()," mounted=",g.stable.is_mounted()," state=",g.state," local=",l.active," focus=",w.focus," elapsed=",w.travel_time," just moved ",w.pos())
		if i%45==0:await process_frame
		if i%180==179:
			if not ok(last.distance_to(w.pos())>1.,"stalled "+name+" from "+str(last)+" aim "+str(aim)):break
			last=w.pos()
	finger(false)
	if not failed.is_empty():return
	for i in 9:
		var origin:Vector2i=w.cell(w.pos())
		advance()
		seam(origin,w.cell(w.pos()))
	print("FROMGATE34 road ",name," ",w.pos()," meters ",snappedf(length_m-start_m,.01)," hp ",g.hp," focus ",w.focus)
	if not ok(w.pos().distance_to(target)<=radius+.52,"missed "+name):return
	waypoints.append(name)
	await take(name)
	if site.is_empty():return
	if not ok(w.focus==site and w.objs.has(site),"focus "+site):return
	if not site.begins_with("sho_") and not site.begins_with("loom140_") and not site.begins_with("slope139_") and not site.begins_with("string137_") and not site.begins_with("well84_") and not site.begins_with("rain85_") and not site.begins_with("mirror75_") and not site.begins_with("stamp90_") and not site.begins_with("span99_") and not site.begins_with("vein128_") and not site.begins_with("bear129_"):inspect_gate(w.region(w.pos()))
	var anchor:Dictionary=w.objs[site]
	if not ok(anchor.node.is_visible_in_tree() and w.pos().distance_to(anchor.pos)<w.DIST,"visible and close "+site):return
	await press("world_use")

func venue(key:String):
	if not failed.is_empty():return
	if not ok(l.active and l.sites.has(key),"site "+key):return
	var before:int=l.root.get_instance_id()
	await press("guide_open")
	for i in 5:
		if g.hud.zones.has("guide_walk:"+key) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_walk:"+key)
	if not failed.is_empty():return
	for i in 1100:
		if not l.active or l.root.get_instance_id()!=before or g.page!="":break
		var p:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		if l.active and l.root.get_instance_id()==before:
			if not ok(l._pos().distance_to(p)<.5,"indoor jump "+key):break
		if l.trail.is_empty() and l.target=="":break
	g.update_camera(1.)
	await process_frame
	var outside:bool=key=="exit" and (w.active or g.in_city) and not l.active
	var crossed:bool=l.active and l.root.get_instance_id()!=before
	ok(outside or crossed or (l.active and l.near(key) and g.page!=""),"activation "+key)
	print("FROMGATE34 local ",key," ",l.kind," ",g.page," pos ",l._pos())

func reopen(indoors:bool):
	if not failed.is_empty():return
	var pos:Vector2=l._pos() if indoors else Vector2.ZERO
	var district:int=l.region
	var xp:int=g.town.data.xp
	var gold:int=g.town.data.silver
	var known:Dictionary=w.known.duplicate()
	await press("pause")
	await press("title")
	if not ok(g.page=="title" and FileAccess.file_exists(save),"manual save"):return
	await retire()
	await launch()
	await press("continue")
	if not ok(g.page=="" and w.known==known and g.town.data.silver==gold and g.town.data.xp==xp,"discoveries and rewards survived restart"):return
	if indoors:
		if not ok(l.active and l.kind=="inn" and l.region==district and l.origin=="world" and pos.distance_to(l._pos())<.04,"same place in inn"):return
		await take("inn-reload")
	else:
		if not ok(g.in_city and not l.active and not w.active,"home survived restart"):return
	restored+=1

func district(id:int,checkpoint:bool):
	var key:="door"+str(id)
	await road(w.center(id)+l.DOOR,"gate-"+str(id),key)
	if not failed.is_empty():return
	if not ok(l.active and not w.active and l.kind=="city" and l.region==id and l.origin=="world","entered "+key):return
	if not ok(l.root.has_node("Signs34/Trade") and l.root.get_node("Signs34/Trade").is_visible_in_tree(),"visible district detail"):return
	await take("square-"+str(id))
	await venue("landmark")
	if not ok(l.guide=="landmark" and g.page=="district","active monument"):return
	labels.append(l.sites.landmark.title)
	await take("monument-"+str(id))
	await press("guide_back")
	await venue("citizen2")
	if not ok(g.page=="life" and g.life.page=="citizen" and g.life.greeting==l.sites.citizen2.say and not g.life.greeting.is_empty(),"local witness "+str(id)):return
	witnesses.append(g.life.greeting)
	await take("witness-"+str(id))
	await press("life_back")
	await venue("inn")
	if not ok(l.kind=="inn" and l.region==id and l.root.has_node("Signs34/Trade"),"entered tavern"):return
	await take("inn-"+str(id))
	await venue("inn")
	if not ok(g.page=="life" and g.life.page=="inn" and g.life.city==id,"talk to innkeeper"):return
	await press("life_row1")
	if not ok(g.life.selected==1 and g.hud.zones.has("life_go_board"),"inn rumours"):return
	await press("life_back")
	rooms+=1
	if checkpoint:await reopen(true)
	await venue("exit")
	if not ok(l.kind=="city" and l.region==id and l.near("inn"),"same inn door"):return
	await take("outside-"+str(id))
	await venue("exit")
	if not ok(w.active and not l.active and w.region(w.pos())==id and w.visited(id) and w.pos().distance_to(w.center(id)+l.DOOR)<w.DIST,"same world gate"):return
	states.append(id)

func route_from_home():
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await press(key)
	if not ok(g.in_city and not w.visited(1) and not w.visited(4),"start in Yasny"):return
	await press("world_open")
	if not ok(w.active and w.pos().distance_to(w.START)<.5,"city outskirts"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await road(Vector2(-88,45),"west")
	await district(4,true)
	if not failed.is_empty():return
	await road(Vector2(1,77),"south")
	await district(1,false)
	if not failed.is_empty():return
	await road(Vector2(145,-9),"north")
	await road(w.center(0),"home","v0_3")
	if not failed.is_empty():return
	if not ok(g.in_city and not w.active and not l.active,"return to Yasny"):return
	await reopen(false)
	ok(rooms==2 and restored==2 and states==[4,1] and labels==["Эльфийская тропа","Корзины гнолов"],"two local stories")
	ok(length_m>940 and visited_cells.size()>=18 and worst<.45 and regions.has(4) and regions.has(1),"long walk")
	ok(w.visited(1) and w.visited(4),"both discoveries persisted")
	ok(witnesses.size()==2 and witnesses[0]!=witnesses[1],"different local replies")
	ok(crossings>=18 and road_edges>=4 and gate_tiles==[4,1,0],"live edges and vegetation")
	ok(waypoints==["west","gate-4","south","gate-1","north","home"],"all stops in order")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":
		ok(snapshots==17,"all requested frames captured")
	complete=failed.is_empty()

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(2400,1080) if OS.get_environment("FROMGATE34_WIDE")=="1" else Vector2i(844,390)
	save="user://fromgate34_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	print("FROMGATE34 viewport ",root.size," logical ",g.hud.size)
	await route_from_home()
	ok(complete,"whole trip")
	print("FROMGATE34 edges ",crossings," linked ",road_edges," samples ",edge_samples," gates ",gate_tiles," labels ",labels)
	print("FROMGATE34 ",count," checks; meters ",length_m," zones ",regions," cells ",visited_cells.size()," frames ",frames," maximum step ",worst," local steps ",local_steps," taps ",taps," restored ",restored," captures ",snapshots," failed ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty() or rooms!=2 or restored!=2))
