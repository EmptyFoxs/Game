extends "glass163.gd"

# Start with or without the evidence of the previous two chapters.
# Repeat the same tools for both versions of the clue.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for j in 7:
		var side:=j%2
		save="user://glass163_%d_%d.cfg"%[j,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 163:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=163
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		if j>=2:
			g.saga.witness.history[633]=[10,"forge",side]
			g.saga.witness.history[644]=[10,"dungeon",1]
			g.saga.witness.history[649]=[10,"dungeon",1]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+l.DEPTH)
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if failed.is_empty():
			if j<4:await enter163(side)
			else:await legacy163(j!=4,side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK163 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

# A DEV63 save inside the forge can have a pending vow without a pane.
# Use real controls to resume the profile and to choose the reply.
func legacy163(counted:bool,smith:int):
	await road(w.center(10)+l.DOOR,"Yaroslav","door10")
	await venue("forge")
	if not ok(Pane163.in_room(l),"forge before migration"):return
	var here:Vector2=l._pos()
	var cash:int=g.town.data.silver
	var due:int=cash+g.saga.silver(163)
	await press("pause")
	await press("title")
	await retire()
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"read forge save"):return
	cfg.set_value("saga","edition",27)
	cfg.set_value("saga","count",int(counted))
	var ledger:Dictionary=cfg.get_value("saga","ledger34",{})
	ledger.erase(649)
	# DEV63 wrote heat 2 after one bellows stroke and a generic record
	# after stamping the blade. A pending vow can also lack that record.
	if not counted:cfg.set_value("saga","work34",{652:2})
	elif smith:ledger[652]=[10,"forge",0]
	cfg.set_value("saga","ledger34",ledger)
	if not ok(cfg.save(save)==OK,"save DEV63 fixture"):return
	await launch()
	await press("continue")
	if not ok(Pane163.in_room(l) and here.distance_to(l._pos())<.51 and g.saga.witness.history.get(633)==[10,"forge",smith],"old smith and position preserved"):return
	if not ok(not g.saga.witness.history.has(652) and not Pane163.stage(g.saga) and g.saga.paid==163 and g.town.data.silver==cash,"no free solution on migration"):return
	if not counted:
		if not ok(Pane163.live(g.saga) and l.sites.has_all(Pane163.SITES),"new forge available on return"):return
		await action163(3,9)
		await portable67()
		await action163(0,10)
		return
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="vow" and not Pane163.live(g.saga),"keep pending DEV63 vow"):return
	await menu_action("guide_saga")
	await press("saga_pick1")
	if not ok(g.saga.receipt and g.saga.answers[163]==1 and g.saga.paid==164 and g.town.data.silver==due,"old vow independent of work"):return
	for k in ["saga_next","saga_close"]:await press(k)
	await portable67()
	ok(g.saga.current()==164 and not g.saga.witness.history.has(652) and g.town.data.silver==due,"no fabricated work or repeat payment")
