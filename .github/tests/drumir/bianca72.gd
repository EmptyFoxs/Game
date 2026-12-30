extends "gate71.gd"

const Bianca=preload("res://saga/bianca72.gd")
var scenes72:=0
var last72:=[]

func photo72(label:String,side:int):
	if not failed.is_empty():return
	scenes72+=1
	await take("memory-lun-bianca-"+label+str(side))

func testimony72(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==72 and g.saga.traces.get(71)==side,"witness from the rear gate"):return
	await inside_walk("exit")
	if side:
		await venue(g.saga.accounts.witness(72))
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(72)==side,"Bianca testifies in person"):return
	await press("saga_trace")
	await press("saga_close")
	await venue("temple")
	await venue("witness34")
	if not ok(g.saga.witness.here(g.saga) and l.sites.witness34.case_id==Bianca.KEY,"two sworn orders in the temple"):return
	await press("saga_sign_trace")
	await press("saga_sign_0")
	if not ok(not g.saga.ready(),"with only a date the seal is inconclusive"):return
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.phase(g.saga)==1,"date preserved"):return
	await press("saga_sign_compare")
	await photo72("evidence",side)
	await press("saga_sign_0")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","reject a clearly different date"):return
	await press("saga_sign_"+str(Bianca.matching(g.saga)))
	if not ok(g.saga.ready() and g.saga.witness.history.has(Bianca.KEY),"signed by someone else"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.paid==73 and g.saga.traces.get(72)==side,"Bianca's choice uses what was actually heard"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await venue("temple")
	await revisit("witness34")
	if not ok(g.saga.current()==73 and g.notice==Bianca.REPORT[side],"different notices in the actual temple"):return
	last72.append(g.saga.echo(73))
	await photo72("return",side)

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
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(last72.size()==2 and last72[0]!=last72[1] and scenes72==4,"two decisions and aftermaths")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==26,"twenty-six frames")
	print("BIANCA72 ",count," checks ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
