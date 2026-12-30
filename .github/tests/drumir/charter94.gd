extends "garden93.gd"

const Charter=preload("res://saga/charter94.gd")
var passes94:=[]

func seal94(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("castle")
	await venue("witness34")
	await press("saga_sign_write")
	if not ok(not g.saga.ready(),"no early charter"):return
	await press("saga_sign_seal")
	await take("memory-lun-charter-seal-"+str(side))
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Charter.KEY)==1,"wax stamp observed before reload"):return
	var captions:=["saga_sign_leaf","saga_sign_gate"]
	await press(captions[1-side])
	await press("saga_sign_write")
	if not ok(not g.saga.ready(),"a mismatched sign is refused"):return
	await press(captions[side])
	await press("saga_sign_write")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Charter.KEY)==[16,"castle",side],"check the actual seal"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")

func play94(side:int):
	await road(w.center(16)+Vector2(6,11),"Anunakh road")
	await road(w.center(16)+l.DOOR,"Anunakh gate","door16")
	if side:await seal94(side)
	if side:
		var guard:String=g.saga.accounts.witness(94)
		await venue(guard)
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Charter.BEFORE[side]),"Anunakh remembers the garden choice"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(94)==side,"separate audience with Anunakh"):return
	if not side:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await seal94(side)
		await menu_action("guide_saga")
	for key in [3,1,0,2]:await press("saga_pick"+str(key))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==95 and g.saga.traces.get(94)==1-side,"rank and decision live in the next chapter"):return
	await venue("castle")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Charter.REPORT[side] and g.saga.echo(95)==Charter.REPORT[side] and l.sites.witness34.title==Charter.AFTER[side],"charter kept at the castle"):return
	passes94.append(g.notice)
	await take("memory-lun-charter-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://charter94_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 94:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=94
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(16)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play94(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(passes94.size()==2 and passes94[0]!=passes94[1],"two distinct charters")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("CHARTER94 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
