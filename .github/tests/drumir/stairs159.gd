extends "foam157.gd"

# Only the initial profile at the gate is prepared. Walk down from the
# city before the siege. Unlock the grate but do not solve the winch.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 1:
		save="user://stairs159_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 159:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=159
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(32)+Vector2(0,-3))
		await down159()
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("STAIRS159 ",count," checks ",taps," taps ",reloads," DR34 ",failed.slice(0,3))
	quit(int(not failed.is_empty()))

func down159():
	await menu_action("guide_saga")
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await road(w.center(32)+l.DOOR,"fortress before siege","door32")
	if not ok(l.active and l.kind=="city" and l.visitor=="Младкор" and not g.siege.active,"before the attack"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="dungeon" and l.kind=="city" and g.saga.tracing,"stairs below the wall"):return
	await venue("dungeon")
	if not ok(l.active and l.kind=="dungeon" and l.region==32 and l.level==0 and not l.vault and not l.annex and not g.saga.ready(),"first floor"):return
	await crossing_inside("secret")
	if not failed.is_empty():return
	if not ok(l.done("secret") and not g.saga.ready() and not g.siege.active,"no order from opening the grate"):return
	fight_inside()
	var at:Vector2=l._pos()
	var site:String=l.saga_site()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save by the grate"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"DR34 at the grate"):return
	await retire()
	if not ok(copy.save(save)==OK,"write first floor"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="dungeon" and l.region==32 and l.level==0 and l.done("secret") and l._pos().distance_to(at)<.51,"resume below the platform"):return
	if not ok(g.saga.current()==159 and g.saga.tracing and g.saga.paid==159 and not g.saga.ready() and l.saga_site()==site,"keep the separate objective"):return
	await crossing_inside("exit")
	ok(w.active and not g.siege.active and not g.saga.ready(),"exit without triggering the siege")
