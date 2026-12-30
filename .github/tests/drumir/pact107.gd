extends "nerve106.gd"

const Pact=preload("res://saga/pact107.gd")
var pact_results:=[]

func pact107(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("castle")
	await inspect_vessel()
	var choices:=["saga_sign_rescue","saga_sign_rally"]
	await press(choices[side])
	if not ok(not g.saga.ready(),"a blank pact cannot be sealed"):return
	await press("saga_sign_read")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_seal")
	await press(choices[1-side])
	if not ok(not g.saga.ready(),"a mismatched clause is refused"):return
	await take("memory-lun-pact-seal-"+str(side))
	await press(choices[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Pact.KEY)==[30,"castle",side],"the actual contract records the choice"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("exit")

func talk107(side:int):
	if side:
		await venue(g.saga.accounts.witness(107))
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Nerve.END[side]),"Andrey remembers the physical passage"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(107)==side,"accepted the chosen account"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func paths107(side:int):
	await road(w.center(30)+Vector2(6,11),"Citadel road")
	await road(w.center(30)+l.DOOR,"Citadel gate","door30")
	if side:await pact107(side)
	await talk107(side)
	if not side:await pact107(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	if not ok(g.saga.current()==108 and g.saga.traces.get(107)==side and not g.saga.witness.progress.has(Pact.KEY),"district decision and survey are recorded"):return
	await venue("castle")
	await revisit("witness34")
	if not ok(g.notice==Pact.AFTER[side] and g.saga.echo(108)==Pact.AFTER[side],"the clause is visible and passed to Orcus"):return
	pact_results.append(g.notice)
	await take("memory-lun-pact-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://pact107_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 107:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=107
		g.saga.traces[106]=side
		g.saga.answers[105]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(30)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await paths107(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(pact_results.size()==2 and pact_results[0]!=pact_results[1],"two lasting clauses")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("PACT107 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
