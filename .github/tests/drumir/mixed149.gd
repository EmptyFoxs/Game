extends "wax149.gd"

# Take a detour while the square is only half investigated. The player may
# choose either order, even when the wax changes the suggested orientation.
func detour149(side:int):
	var s=g.saga
	var pillar=s.witness.Pillar
	var mark:int=(2|(pillar.target(s)<<2)) if side else 1
	if not ok(l.kind=="city" and not s.tracing and not s.ready(),"start on the square"):return
	await use130(pillar.SITES[side])
	if side:
		for i in pillar.target(s):await press(H142+"right149")
		await press(H142+"fix149")
	if not ok(s.witness.progress.get(596)==mark and not s.ready(),"one task in town"):return
	var point:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_shelf","saga_pause"]:await press(cmd)
	if not ok(not s.active and not l.sites.has(pillar.SITES[0]),"shelving retires the puzzle"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	if not ok(s.active and s.witness.progress.get(596)==mark and l.sites.has_all(pillar.SITES),"restore the same partial puzzle"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(s.tracing and s.witness.progress.get(596)==mark and point.distance_to(l._pos())<.15,"change route in place"):return
	await steps149(side)
	if not failed.is_empty():return
	s=g.saga
	if not ok(l.kind=="city" and s.witness.progress.get(596)==mark and l.saga_site()==pillar.SITES[1-side],"back to the missing task"):return
	if not ok(s.witness.history.get(597)==[33,"dungeon",side] and not s.ready(),"wax cannot complete seal"):return
	await use130(pillar.SITES[1-side])
	if not side:
		for i in pillar.target(s):await press(H142+"right149")
		await press(H142+"fix149")
	if not ok((s.witness.progress.get(596,0)&3)==3 and pillar.angle(s)==2 and not s.ready(),"neither order chooses verdict"):return
	await use130(pillar.SITES[0 if side else 2])
	if not ok(s.ready() and s.witness.history.get(596)==[33,"city",1-side],"independent final verdict"):return
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(s.current()==150 and s.paid==150 and not s.witness.progress.has(596),"paid once and work retired"):return
	ok(s.echo(150).contains(Wax.MEMO[side]) and s.echo(150).contains(pillar.AFTER[1-side]),"both memories in the next chapter")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://mixed149_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 149:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=149
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(33)+Vector2(7,13))
		var start:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if not ok(start==w.pos() and w.travel_target==null and not g.saga.tracing and l.saga_world_point()==w.center(33)+l.DOOR,"journal leaves the hero outside"):break
		await road(w.center(33)+l.DOOR,"Jade gate","door33")
		await detour149(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print(get_script().resource_path.get_file()," ",count," checks ",length_m," m ",local_steps," indoor steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
