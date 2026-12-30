extends "ticket148.gd"

# Begin one station, leave the dungeon for a different story, then come back
# through the city stairs. No direct quest or scene changes after the gate.
func detour148(first:int):
	if not failed.is_empty():return
	var pair:=["line148_case","line148_organ"]
	var mark:=1<<first
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.region==18 and l.level==0 and not g.saga.tracing,"enter vault from town"):return
	await use130(pair[first])
	if not ok(g.saga.witness.progress.get(592)==mark and not g.saga.ready(),"one component only"):return
	await portable67()
	await venue("exit")
	if not ok(l.kind=="city" and l.region==18 and g.saga.witness.progress.get(592)==mark,"first component back in town"):return
	var origin:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.kind=="city" and l._pos().distance_to(origin)<.15 and g.saga.tracing and g.saga.witness.progress.get(592)==mark,"follow the guest without warp or losing work"):return
	# Includes another DR34 transfer with a ticket in transit and a partial lock.
	await pass_note148(first)
	if not failed.is_empty():return
	var guest:=[18,"inn",first]
	if not ok(g.saga.witness.progress.get(592)==mark and g.saga.witness.history.get(593)==guest and not g.saga.witness.history.has(592),"the guest cannot replace the missing component"):return
	await venue("dungeon")
	await portable67()
	if not ok(l.kind=="dungeon" and l.region==18 and l.level==0 and g.saga.witness.progress.get(592)==mark and l.saga_site()==pair[1-first],"restored guide leads to the missing station"):return
	await use130(pair[1-first])
	if not ok(g.saga.witness.progress.get(592)==3 and not g.saga.ready() and g.saga.witness.history.get(593)==guest,"both stations, separate receipt"):return
	await use130("line148_case" if first else "line148_press")
	var lock:=[18,"dungeon",1-first]
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(592)==lock,"opposite choice after returning"):return
	var due:int=g.town.data.silver+g.saga.silver(148)
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==149 and g.saga.paid==149 and g.town.data.silver==due,"one payment after a split route"):return
	ok(g.saga.witness.history.get(592)==lock and g.saga.witness.history.get(593)==guest and not g.saga.witness.progress.has(592) and not g.saga.witness.progress.has(593),"both physical decisions persist without unfinished work")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for first in 2:
		save="user://mixed148_%d_%d.cfg"%[first,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 148:g.saga.answers.append(first if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=148
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(18)+l.DOOR,"Temple gate","door18")
		await detour148(first)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("MIXED148 ",count," checks ",length_m," m ",local_steps," indoor steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
