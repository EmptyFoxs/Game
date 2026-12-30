extends "mirror75.gd"

const Jade=preload("res://saga/jade76.gd")

func player76(side:int):
	if not failed.is_empty():return
	await road(w.center(33)+Vector2(12.,9.),"Jade Column road")
	await road(w.center(33)+l.DOOR,"Jade Column gate","door33")
	if not ok(l.region==33 and l.kind=="city" and l.visitor=="Змей","ambassador visible at the gate"):return
	if side==1:await audience76(side)
	if side==1:await press("saga_close")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("castle")
	await venue("witness34")
	if not ok(l.sites.witness34.case_id==Jade.KEY and Jade.mark(g.saga)==side,"Bagheera's marks reach the embassy"):return
	await press("saga_sign_wax")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","wax cannot take a mark before seeing the reverse"):return
	await press("saga_sign_flip")
	await press("saga_sign_"+str(1-side))
	await press("saga_sign_wax")
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(Jade.KEY),"wrong rim rejected"):return
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Jade.KEY)==(3|((1-side)<<2)),"seal remains turned and wrong rim preserved"):return
	await press("saga_sign_"+str(side))
	await take("memory-lun-jade-face"+str(side))
	await press("saga_sign_wax")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Jade.KEY)==[33,"castle",side],"saved impression"):return
	await press("saga_watch" if side else "saga_care")
	if side==0:
		await press("saga_close")
		await venue("exit")
		await audience76(side)
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.paid==77 and g.saga.answers[76]==side,"both different diplomatic decisions"):return
	await press("saga_next")
	await press("saga_close")
	if l.kind=="city":await venue("castle")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Jade.REPORT[side],"return to the seal in the castle"):return
	await take("memory-lun-jade-table"+str(side))

func audience76(side:int):
	if side:
		await venue(g.saga.accounts.witness(76))
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.main_count==1 and g.saga.accounts.told.get(76)==side,"diplomat heard actual testimony"):return

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://jade76_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 76:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=76
		g.saga.witness.history[Mirror.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(33)+Vector2(16,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await player76(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty() and not capture_dir.is_empty() and DisplayServer.get_name()!="headless":
		ok(snapshots==4,"four frames")
	print("JADE76 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
