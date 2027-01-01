extends "narrows34.gd"

# Start at the public port once. The real stick drives both directions
# along the western track. No direct positioning after that fixture.
const PORT:=Vector2i(-9,5)
const BEACH:=Vector2i(-10,5)

func advance():
	var k:Vector2i=w.cell(w.pos())
	super.advance()
	var next:Vector2i=w.cell(w.pos())
	if k!=next:
		if not ok(k in [PORT,BEACH] and next in [PORT,BEACH],"stay on the western track"):return
		seam(k,next)

func survey173():
	var root173:Node3D=w.chunks[BEACH].root
	var pier:=Vector2.INF
	var plants:=0
	for part in root173.get_children():
		if part is MeshInstance3D and part.mesh==w.places._bank.get("21/pier"):
			pier=Vector2(part.global_position.x,part.global_position.z)
		if part is MultiMeshInstance3D and part.name.begins_with("Road34_") and part.is_visible_in_tree():
			plants+=part.multimesh.visible_instance_count
			for index in part.multimesh.instance_count:
				var at:Vector3=part.multimesh.get_instance_transform(index).origin
				if not ok(absf(at.z-4.85)>1.85 or at.x<2.81 or at.x>12.69,"open boardwalk "+str(at)):return
	if not ok(pier.is_finite() and plants>0,"western dock and planted verge "+str([pier,plants])):return
	var deck:=pier+Vector2(2.36,0.)
	var skiff:=pier-Vector2(2.32,2.58)
	if not ok(w.data.land(deck) and w.valid(deck,.44) and not w.valid(skiff,.44),"deck open, moored skiff solid"):return
	await _leg(deck,.6)
	if not failed.is_empty():return
	if not ok(not w.sail() and w.pos().distance_to(deck)<1.,"standing on the landing"):return
	print("COAST173 deck ",pier," stood ",w.pos()," Road34 visible instances ",plants)
	await take("coast173-deck")
	await _leg(Vector2(-470.,238.))
	if not failed.is_empty():return
	if not ok(not w.sail(),"leave the dock on foot"):return

func coast173():
	await _leg(Vector2(-449.,240.))
	if not failed.is_empty():return
	inspect_gate(21)
	await _leg(Vector2(-463.,240.))
	if not failed.is_empty():return
	if not ok(crossings==1 and road_edges==1 and w.cell(w.pos())==BEACH and not w.sail(),"west side on foot"):return
	if not ok(w.chunks[BEACH].root.has_node("Foreshore"),"shore surface"):return
	await survey173()
	if not failed.is_empty():return
	await _leg(Vector2(-480.,238.))
	if not failed.is_empty():return
	if not ok(w.sail() and w.sea.boat.visible and water_steps>0,"launch beside the jetty"):return
	await take("coast173-boat")
	await _reopen()
	if not failed.is_empty():return
	await _leg(Vector2(-463.,240.))
	if not failed.is_empty():return
	if not ok(not w.sail() and not w.sea.boat.visible and launches==1 and entries==1,"land on the same beach"):return
	await take("coast173-beach")
	await _reopen()
	await _leg(Vector2(-449.,240.))
	if not failed.is_empty():return
	ok(crossings==2 and road_edges==2 and edge_samples==50 and restored==2 and w.cell(w.pos())==PORT,"return over the same seam")

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	save="user://coast173_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for cmd in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(cmd)
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	w.enter(w.center(21)+Vector2(-2,3))
	await process_frame
	await process_frame
	await coast173()
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("COAST173 ",count," checks ",snappedf(length_m,.01)," m ",dry_steps," dry ",water_steps," afloat ",crossings," crossings ",edge_samples," samples ",restored," resumes ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
