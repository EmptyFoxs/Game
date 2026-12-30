extends "coat34.gd"

const Landing=preload("res://saga/landing34.gd")
var landings:=0
var plates68:=0
var end_states:=[]

func photograph67(_label:String,_side:int):pass

func shot68(label:String,side:int):
	if not failed.is_empty():return
	plates68+=1
	await take("memory-lun-landing-"+label+str(side))

func route68(side:int):
	await route67(side)
	if not failed.is_empty():return
	await venue("exit")
	var other:String=Landing.SITES[1-side]
	var pick:String=Landing.SITES[side]
	if not ok(l.kind=="city" and l.sites.has(other) and l.sites.has(pick),"two ways off the pad"):return
	var start:Vector2=l._pos()
	await venue(other)
	if not ok(l._pos().distance_to(start)>2. and not g.saga.ready(),"first walk on foot"):return
	await press("saga_plaza_landing_check")
	if not ok(Landing.pending(g.saga.witness)==(1<<(1-side)) and not g.saga.ready(),"inspection is reversible"):return
	await press("saga_close")
	await venue(pick)
	if not ok(l.near(pick) and not l.near(other),"separate locations"):return
	await press("saga_plaza_landing_check")
	await shot68("inspection",side)
	await portable67()
	await venue(pick)
	if not ok(Landing.pending(g.saga.witness)==3,"both inspections kept"):return
	await press("saga_plaza_landing_send")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Landing.WORK)==[7,"city",side],"the selected way is cleared"):return
	var coins:int=g.town.data.silver
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==69 and g.town.data.silver==coins+g.saga.silver(68),"rewarded once"):return
	await press("saga_next")
	await press("saga_close")
	await venue("house")
	await venue("exit")
	await revisit(pick)
	if not ok(g.saga.current()==69 and l.sites[pick].phase==2 and not l.sites.has(other) and g.notice==Landing.REMEMBER[side],"later state in Frontier"):return
	end_states.append(g.saga.echo(69))
	await shot68("return",side)
	landings+=1

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route68(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(landings==2 and end_states[0]!=end_states[1] and plates68==4 and reloads==6,"both routes stay distinct")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four captures")
	print("DECK68 ",count," checks ",length_m," m ",taps," taps ",reloads," transfers ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
