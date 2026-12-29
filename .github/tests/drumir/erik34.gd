extends "kirill34.gd"
# The ten prior jobs and the opening token are the only fixtures. Use the
# real Saga menu, stick and button controls from the alternative route onward.
const Erik=preload("res://saga/erik34.gd")

func take(label:String):
	if not label.begins_with("basket"):return
	var old:=capture_dir
	capture_dir=OS.get_environment("ERIK34_SHOTS")
	if not capture_dir.is_empty():
		# kirill34 filters its own captures, so use its grandparent's capture rules.
		g.update_camera(1.)
		g.hud.queue_redraw()
		if DisplayServer.get_name()!="headless":
			root.disable_3d=false
			for i in 2:
				await process_frame
				await RenderingServer.frame_post_draw
			ok(root.get_texture().get_image().save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"save "+label)
			snapshots+=1
			root.disable_3d=true
	capture_dir=old

func escort(side:int):
	var item:Dictionary=w.objs[g.saga.field.id(11,0)]
	var e=g.saga.field.erik
	if side==0:
		for i in 20:advance()
		ok(e.metres==0.,"master waits")
	else:
		for i in 71:advance()
		ok(e.metres>3.,"guard heads out")
	finger(true)
	for n in 800:
		var lead:=2.59 if side==0 else -4.53
		var goal:Vector2=item.start+item.dir*clampf(e.metres+lead,0.,Erik.ROUTE)
		if w.pos().distance_to(goal)>.36:steer(goal,true)
		else:
			drag.position=stick.position
			g.hud._input(drag)
		advance()
		if n%45==0:await process_frame
		if n==51:
			finger(false)
			await take("basket-walk"+str(side))
			var progress:float=e.metres
			await relaunch()
			e=g.saga.field.erik
			item=w.objs[g.saga.field.id(11,0)]
			if not ok(e.phase==Erik.WALK and is_equal_approx(e.metres,progress) and e.side==side,"escort resumed"):return
			finger(true)
		if e.phase==Erik.THERE or not failed.is_empty():break
	finger(false)
	if not ok(e.phase==Erik.THERE,"escort "+str([e.phase,e.metres,w.pos(),item.start,item.end,e.state])):return
	await mark(11,1)

func walk_erik(side:int):
	save="user://basket_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await press(key)
	var s=g.saga
	for n in 11:s.answers.append(0 if s.scene(n)[0]=="vow" else -1)
	s.paid=11
	s._prepare()
	await press("quarter")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("guide_open")
	for page in 4:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	for key in ["guide_saga","saga_play","saga_field_begin"]:await press(key)
	if not ok(s.field.playing(s) and l.active and g.page=="","accepted at the gate"):return
	await venue("exit")
	await press("world_open")
	await road(Vector2(145,-9),"north")
	await road(w.center(1)+Vector2(-13,-1),"arrival1")
	if not failed.is_empty():return
	var basket:String=s.field.id(11,0)
	if not ok(w.objs.has(basket),"a free strip by the road"):return
	var it:Dictionary=w.objs[basket]
	ok(w.clear(it.start,it.end,.8),"passable")
	print("ERIK site ",it.pos," to ",it.end)
	await mark(11,0)
	if not failed.is_empty():return
	var initial:Vector2=it.start
	var pay:int=s.silver(11)
	await press("saga_field_cord")
	ok(s.field.erik.phase==0 and s.field.note!="","outside strap blocks")
	await take("basket-knot"+str(side))
	await press("saga_field_strap")
	await press("saga_field_resume")
	await take("basket-road"+str(side))
	await relaunch()
	if not ok(g.saga.field.erik.phase==1 and w.objs[basket].start==initial,"partial weave restored"):return
	await press("world_use")
	await press("saga_field_rush")
	await press("saga_field_cord")
	await press("saga_field_public" if side==0 else "saga_field_spy")
	if not ok(g.page=="" and g.saga.field.erik.phase==Erik.WALK,"start escort"):return
	await escort(side)
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	# Entering the settlement radius gives a separate, one-time discovery award.
	var before:int=g.town.data.silver
	var loot:int=g.gear.materials[1-side]
	await press("saga_field_report")
	s=g.saga
	if not ok(s.receipt and s.field.choice.get(11)==side and s.traces.get(11)==side and g.town.data.silver==before+pay and g.gear.materials[1-side]==loot+1,"both credits"):return
	await press("saga_next")
	ok(s.current()==12 and not s.echo(12).is_empty(),"Taali remembers")
	await press("saga_close")
	if not ok(w.active and w.pos()==p,"remain at post"):return
	await relaunch()
	if not failed.is_empty():return
	for i in 12:advance()
	var key:String=g.saga.field.id(11,1)
	if not ok(w.focus==key and w.objs[key].title==Erik.TITLES[side] and w.objs[key].node.has_node("Shift"),"witness on site"):return
	await press("world_use")
	ok(g.page=="" and g.town.data.silver==before+pay and g.saga.traces.get(11)==side and g.gear.materials[1-side]==loot+1,"single reward")
	await take("basket-post"+str(side))
	await retire()
	runs+=1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if failed.is_empty():await walk_erik(side)
	if not OS.get_environment("ERIK34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"screenshots")
	ok(runs==2 and restored==6 and worst<.45,"two road routes")
	print("ERIK34 ",runs," journeys ",restored," reloads ",length_m," m ",taps," taps ",snapshots," frames, failures ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
