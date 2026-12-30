extends "gates102.gd"

const Border=preload("res://saga/border103.gd")
var border_results:=[]

func map103(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_border")
	if not ok(not g.saga.ready(),"empty map cannot give a safe route"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(l.sites.has_all(Border.SITES) and l.sites[Border.SITES[0]].pos.distance_to(l.sites[Border.SITES[1]].pos)>3.,"two separate approaches in the temple district"):return
	await revisit(Border.SITES[side])
	await portable67()
	if not ok(Border.known(g.saga)==1<<side,"one mark stays recorded after transfer"):return
	await revisit(Border.SITES[1-side])
	await venue("landmark")
	await press("guide_saga")
	await take("memory-lun-border-map-"+str(side))
	await press("saga_plaza_border")
	if not ok(g.saga.ready() and Border.known(g.saga)==3,"the surveyed route can be passed on"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func talk103(side:int):
	if side:
		await venue(g.saga.accounts.witness(103))
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Gates.FOLLOW[side]),"Andrey remembers the physical passage"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(103)==side,"accepted the chosen account"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func paths103(side:int):
	await road(w.center(18)+Vector2(6,11),"First Temple road")
	await road(w.center(18)+l.DOOR,"First Temple gate","door18")
	if side:await map103(side)
	await talk103(side)
	if not side:await map103(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	if not ok(g.saga.current()==104 and g.saga.answers[103]==side and g.saga.traces.get(103)==side and not g.saga.witness.progress.has(Border.KEY),"district decision and survey are recorded"):return
	await revisit(Border.SITES[side])
	if not ok(g.notice==Border.REPORT[side] and g.saga.echo(104)==Border.REPORT[side],"the map choice is visible and passed to Zena"):return
	border_results.append(g.notice)
	await take("memory-lun-border-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://border103_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 103:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=103
		g.saga.witness.history[Gates.KEY]=[Gates.REGION,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await paths103(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(border_results.size()==2 and border_results[0]!=border_results[1],"two lasting border tracks")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("BORDER103 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
