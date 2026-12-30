extends "price145.gd"

func restore145(s,codec):
	var c:=ConfigFile.new()
	g.save_game()
	if not ok(c.load(save)==OK,"load"):return
	var record:String=codec.encode(c)
	var copy=codec.decode(record)
	if not ok(record.begins_with("DR34") and copy!=null,"codec"):return
	s.read_save(copy)

func bypass(s):
	var prior:int=g.saga.paid
	s.signal_event("room",33,"castle")
	if not ok(not s.ready() and s.current()==145 and s.paid==prior,"no direct event"):return

func go():
	root.disable_3d=true
	root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	save="user://legacy145_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	var s=g.saga
	for n in 144:s.answers.append(0 if s.scene(n)[0]=="vow" else -1)
	s.paid=144
	s._prepare()
	s.active=true
	var codec=g.profiles.transfer
	for progress in [0,1,2,3,200]:
		s.witness.progress[576]=progress
		restore145(s,codec)
		if not ok(s.current()==144 and Reserve.stage(s)==(progress if progress<4 else 0) and not s.ready(),"legacy stage "+str(progress)):break
		s.signal_event("boss",33,"dungeon")
		if not ok(not s.ready(),"guarded boss"):break
	s.witness.progress.clear()
	s.answers.append(-1)
	s.paid=145
	s._prepare()
	for value in range(17):
		s.witness.progress[580]=value
		restore145(s,codec)
		if not ok(Price.state(s)==(value if value in [0,1,2,3,7,11,15] else 0),"receipt mask "+str(value)):return
		if value!=15:bypass(s)
	s.witness.progress.clear()
	restore145(s,codec)
	if not ok(not s.witness.history.has(576) and Price.original(s)==0,"fallback"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(33)+Vector2(7,13))
	await menu_action("guide_saga")
	if g.hud.zones.has("saga_play"):await press("saga_play")
	await press("saga_close")
	await road(w.center(33)+l.DOOR,"Legacy gate","door33")
	await venue("castle")
	bypass(g.saga)
	await revisit(Price.SITES[1])
	bypass(g.saga)
	await revisit(Price.SITES[0])
	bypass(g.saga)
	await inspect_vessel()
	await press(COPIES[1])
	bypass(g.saga)
	await press("saga_sign_confirm145")
	ok(g.saga.ready() and g.saga.encounter()[0]=="vow","fallback resolves")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("LEGACY145 ",count," checks ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
