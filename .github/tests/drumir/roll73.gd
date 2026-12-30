extends "bianca72.gd"

const Roll=preload("res://saga/roll73.gd")
var frames73:=0
var case73:=[]

func photo73(label:String,side:int):
	if not failed.is_empty():return
	frames73+=1
	await take("memory-lun-roll-"+label+str(side))

func travel73():
	await venue("exit")
	await venue("exit")
	if not ok(w.active,"exit the Frontier by its gate"):return
	for target:Vector2 in [Vector2(-80,265),Vector2(-188,253),Vector2(-291,224),Vector2(-405,193),Vector2(-511,166),Vector2(-559,127)]:
		await road(target,"westbound")
	# Approach the plaza through the south opening. Aiming straight at the
	# east door from outside can make the stick reverse at the outer posts.
	await road(w.center(14)+Vector2(2,17),"Freetown south approach")
	await road(w.center(14)+Vector2(-.5,4),"Freetown plaza")
	await road(w.center(14)+l.DOOR,"Freetown gate","door14")

func compare73(side:int):
	if not failed.is_empty():return
	await travel73()
	if not ok(l.region==14 and l.kind=="city" and g.saga.current()==73,"Freetown in the same world"):return
	if side==0:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await hear73(side)
	await venue("castle")
	await venue("witness34")
	if not ok(Roll.variant(g.saga)==side and l.sites.witness34.case_id==Roll.KEY,"the correct set of records"):return
	var good:=[1,3] if side==0 else [0,2]
	var wrong:=[0,2] if side==0 else [1,3]
	for n in wrong:await press("saga_sign_"+str(n))
	await press("saga_sign_bind")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","two names with the same surname should stay separate"):return
	await press("saga_sign_clear")
	await press("saga_sign_"+str(good[0]))
	var point:Vector2=l._pos()
	await portable67()
	await venue("witness34")
	if not ok(l._pos().distance_to(point)<.5 and g.saga.witness.progress.get(Roll.KEY)==1<<good[0],"position and first marked line survived"):return
	await press("saga_sign_"+str(good[1]))
	await photo73("match",side)
	await press("saga_sign_bind")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Roll.KEY)==[14,"castle",side],"only the duplicate was bound"):return
	if side==1:
		await press("saga_trace")
		await press("saga_close")
		await venue("exit")
		await hear73(side)
		await menu_action("guide_saga")
	if not ok(g.saga.ready() and g.saga.decision==side,"both leads resolved"):return
	await press("saga_pick2")
	if not ok(g.saga.receipt and g.saga.paid==74,"complete the exchange"):return
	await press("saga_next")
	await press("saga_close")
	if l.kind!="castle":await venue("castle")
	await portable67()
	await revisit("witness34")
	if not ok(g.saga.current()==74 and g.notice==Roll.REPORT[side],"the archive keeps the same outcome"):return
	await photo73("return",side)
	case73.append(g.saga.echo(74))

func hear73(side:int):
	if side:
		await venue(g.saga.accounts.witness(73))
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.tracing and g.saga.ready() and g.saga.accounts.told.get(73)==side,"take the statement from Alexei"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")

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
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(case73.size()==2 and case73[0]!=case73[1] and frames73==4,"two named outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==30,"thirty frames")
	print("ROLL73 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
