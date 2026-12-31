extends "stairs159.gd"

const Winch=preload("res://saga/winch159.gd")

# Only the initial profile at the gate is prepared. Walk down from the
# city, use the brake and counterweight, then carry the result outdoors.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://winch159_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 159:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=159
		g.saga.witness.history[633]=[10,"forge",1-side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(32)+Vector2(0,-3))
		await under_wall(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("WINCH159 ",count," checks ",taps," taps ",reloads," DR34 ",failed.slice(0,3))
	quit(int(not failed.is_empty()))

func under_wall(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await road(w.center(32)+l.DOOR,"fortress before siege","door32")
	if not ok(l.active and l.kind=="city" and l.visitor=="Младкор" and not g.siege.active,"before the attack"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="dungeon" and l.kind=="city" and g.saga.tracing,"stairs below the wall"):return
	await venue("dungeon")
	if not ok(l.active and l.kind=="dungeon" and l.region==32 and l.level==0 and not l.vault and not l.annex and not g.saga.ready(),"first floor"):return
	if not ok(l.sites.has_all(Winch.SITES) and not l.sites.has(g.saga.fittings.PLACE) and l.saga_site()=="secret","winch stations replace the thread puzzle"):return
	var cash:int=g.town.data.silver
	await move159(0,0)
	await move159(3,5)
	if side:
		await move159(2,6)
		await resume159()
		await view159("hooks")
		await use130(Winch.SITES[3])
	else:
		await move159(3,0)
		await crossing_inside("secret")
		if not ok(not g.saga.ready() and l.saga_site()==Winch.SITES[0],"grate does not complete the order"):return
		await move159(0,1)
		await move159(1,2)
		await resume159()
		await move159(1,3)
		await move159(1,4)
		if not ok(l.saga_site()==Winch.SITES[2],"drum overshoot, pay out the line"):return
		await move159(2,3)
		if not ok(l.saga_site()==Winch.SITES[0],"aligned with the landing"):return
		await use130(Winch.SITES[0])
	if not failed.is_empty():return
	var record:=[32,"dungeon",side]
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(637)==record and l.done("secret")==not bool(side),"winch outcome independent of the floor"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await portable67()
	await use130(Winch.SITES[3 if side else 0])
	if not ok(g.saga.decision==1-side and g.notice==Winch.AFTER[side] and g.saga.paid==159,"same physical outcome after opposite reply"):return
	await view159("fallen" if side else "raised")
	await crossing_inside("exit")
	if not ok(w.active and not g.siege.active and not g.saga.ready() and g.saga.paid==159,"exit without forced siege"):return
	await road(w.center(32)+l.DEPTH,"under the fortress again","depth32")
	if not ok(Winch.in_room(l) and l.sites.has_all(Winch.SITES),"same stations through the other door"):return
	var due:int=g.town.data.silver
	await use130(Winch.SITES[0])
	ok(g.notice==Winch.AFTER[side] and g.saga.witness.history.get(637)==record and g.town.data.silver==due and due>=cash,"revisit preserves deployment and does not pay twice")
	print("WINCH159 ",side," ",g.notice," ",taps," taps ",reloads," DR34")

func move159(i:int,n:int):
	await use130(Winch.SITES[i])
	ok(Winch.stage(g.saga)==n and not g.saga.ready() and g.page=="","expected %d after %d, got %d"%[n,i,Winch.stage(g.saga)])

func resume159():
	if not failed.is_empty():return
	var at:Vector2=l._pos()
	var n:=Winch.stage(g.saga)
	var hint:String=l.saga_site()
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(not g.saga.tracing and not l.sites.has(Winch.SITES[0]),"suspend work"):return
	await press("saga_trace")
	await press("saga_close")
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save below platform"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"winch DR34"):return
	# Load a copy of a DEV61 save apart from the running profile. Even a
	# wedged side door is not proof the car reached the landing.
	cfg.set_value("saga","edition",25)
	cfg.set_value("saga","fittings34",{319:[3,1,0]})
	var old=preload("res://saga/saga.gd").new()
	old.setup(g)
	old.read_save(cfg)
	if not ok(Winch.stage(old)==1 and not old.ready() and not old.fittings.work.has(319) and not old.witness.history.has(Winch.KEY),"migrate the brake without a result"):return
	await retire()
	if not ok(copy.save(save)==OK,"write below platform"):return
	await launch()
	await press("continue")
	reloads+=1
	ok(Winch.in_room(l) and l._pos().distance_to(at)<.51 and Winch.stage(g.saga)==n and l.saga_site()==hint and not g.saga.ready(),"resume at same drum notch or hook tension")

func view159(label:String):
	var dir:=OS.get_environment("TALES34_SHOTS")
	if dir.is_empty() or not failed.is_empty() or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	g.hud.queue_redraw()
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(dir.path_join("winch159-"+label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1
