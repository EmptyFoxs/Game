extends "roll73.gd"

const Lathe=preload("res://saga/lathe74.gd")
var photos74:=0
var ending74:=[]

func photo74(label:String,side:int):
	if not failed.is_empty():return
	photos74+=1
	await take("memory-lun-lathe-"+label+str(side))

func screw74(side:int):
	if not failed.is_empty():return
	await venue("exit")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.level==0,"work on the first floor"):return
	if side==0:
		await crossing_inside("chest")
	else:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk("fit34_work")
	await press("saga_fit_free")
	if not ok(not g.saga.ready(),"cannot wrench the screw out"):return
	await press("saga_fit_clean")
	await press("saga_fit_left" if side else "saga_fit_right")
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"wrong direction rejected"):return
	await portable67()
	await inside_walk("fit34_work")
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"threads still exposed after reload"):return
	await press("saga_fit_right" if side else "saga_fit_left")
	await photo74("screw",side)
	await press("saga_fit_free")
	if not ok(g.saga.ready(),"correct thread"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await inside_walk("exit")

func work74(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==74 and Lathe.threading(g.saga)==side,"inherited method installed"):return
	await screw74(side)
	await venue("forge")
	await venue("witness34")
	await press("saga_sign_test")
	if not ok(not g.saga.ready(),"load is still unsupported"):return
	await press("saga_sign_brace")
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Lathe.KEY)==1,"brace kept in place"):return
	await press("saga_sign_right" if side else "saga_sign_left")
	await photo74("bench",side)
	await press("saga_sign_test")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Lathe.KEY)==[14,"forge",side],"trial on the workbench"):return
	for j in 16:
		if g.saga.receipt:break
		var e:Array=g.saga.encounter()
		var next:int=side if e[0] in ["deed","vow"] else g.saga.trials.hint(e,g.saga.state)
		await press("saga_pick"+str(next))
	if not ok(g.saga.receipt and g.saga.paid==75,"chapter signed"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await venue("forge")
	await revisit("witness34")
	if not ok(g.saga.current()==75 and g.notice==Lathe.REPORT[side],"result at the same bench"):return
	await photo74("return",side)
	ending74.append(g.saga.echo(75))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route68(side)
		await drain69(side)
		await assault69(side)
		await arm70(side)
		await crowd71(side)
		await arena71(side)
		await testimony72(side)
		await compare73(side)
		await work74(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(ending74.size()==2 and ending74[0]!=ending74[1] and photos74==6,"two work results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==36,"thirty-six frames")
	print("LATHE74 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
