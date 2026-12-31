extends "wide153.gd"

# Two independent profiles at the Lost City gate. The stick and the HUD
# control every step from there, including the final walk back to the proof.
const Terrace=preload("res://saga/trail154.gd")

func take(label:String):
	if not failed.is_empty():return
	g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	if not ok(w.focus in Terrace.SITES and g.hud.zones.has("world_use"),"action in frame "+label):return
	var track=w.objs[w.focus].node.get_node("Track")
	if not ok(track.is_visible_in_tree() and g.camera.is_position_in_frustum(track.global_position),"terrace visible "+label):return
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func visit154(j:int,label:String):
	await road(w.center(3)+Terrace.OFFSETS[j],label,Terrace.SITES[j])

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://lens154_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 154:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[612]=[2,"city",side]
		g.saga.paid=154
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(6,11))
		var entry:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if not ok(w.pos()==entry and w.travel_target==null and Terrace.live(g.saga),"free start"):break
		var prefix:="terrace154-%d-"%side
		for j in [side,1-side,2+side,3-side]:
			await visit154(j,prefix+Terrace.SITES[j])
			if not failed.is_empty():break
		if not ok(g.saga.ready() and g.saga.witness.history.get(616)==[3,"city",side],"direction selects outcome"):break
		for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
		await visit154(2+side,prefix+"return")
		ok(g.notice==Terrace.AFTER[side] and g.saga.current()==155,"proof on return")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==10,"five views per route")
	print("LENS154 ",count," checks ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
