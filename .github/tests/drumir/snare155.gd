extends "wide153.gd"

# Two independent profiles at the Lost City gate. The stick and the HUD
# control every step from there, including the final walk back to the proof.
const Trap=preload("res://saga/snare155.gd")

func take(label:String):
	if not failed.is_empty():return
	g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	if not ok(w.focus in Trap.SITES and g.hud.zones.has("world_use"),"action in frame "+label):return
	var track=w.objs[w.focus].node.get_node("Trap")
	if not ok(track.is_visible_in_tree() and g.camera.is_position_in_frustum(track.global_position),"snare visible "+label):return
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func visit155(j:int,label:String):
	await road(w.center(3)+Trap.OFFSETS[j],label,Trap.SITES[j])

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://lens155_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 155:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[612]=[2,"city",side]
		g.saga.witness.history[616]=[3,"city",side]
		g.saga.paid=155
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(0,-5))
		var entry:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if not ok(w.pos()==entry and w.travel_target==null and Trap.live(g.saga),"free start"):break
		var prefix:="snare155-%d-"%side
		g.saga.signal_event("kill",3,"")
		if not ok(not g.saga.ready(),"kills give no credit"):break
		await visit155(2,prefix+"locked")
		if not ok(not g.saga.ready(),"locked trap"):break
		if side==0:
			await visit155(1,prefix+"winch")
			await press("watch_sneak")
			await visit155(0,prefix+"silence")
			if not ok(Trap.stage(g.saga)==3,"quiet approach"):break
			await press("watch_sneak")
			await visit155(2,prefix+"noise")
			if not ok(not g.saga.ready(),"noisy rescue refused"):break
			await press("watch_sneak")
		else:
			await visit155(0,prefix+"call")
			await visit155(1,prefix+"wrong_side")
			if not ok(Trap.stage(g.saga) in [4,6],"south side cannot drop net"):break
			await road(w.center(3)+Trap.OFFSETS[1]+Vector2(0,-1.75),prefix+"north",Trap.SITES[1])
			if not ok(Trap.stage(g.saga)==12,"north release"):break
		await visit155(2,prefix+"release")
		if not ok(g.saga.ready() and g.saga.witness.history.get(620)==[3,"city",side],"outcome"):break
		if not ok(g.saga.encounter()[0]=="read","no ordeal"):break
		for cmd in ["saga_pick0","saga_pick"+str(side),"saga_next","saga_close"]:await press(cmd)
		await visit155(2,prefix+"return")
		ok(g.notice==Trap.AFTER[side] and g.saga.current()==156 and g.saga.paid==156 and g.saga.deeds.get(155)==side,"proof on return")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("SNARE155 ",count," checks ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
