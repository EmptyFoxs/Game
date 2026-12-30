extends "mirror109.gd"

const Tally=preload("res://saga/tally110.gd")
var couriers:=[]

func reckon110(side:int):
	var tale=g.saga
	await venue("companion")
	await press("talk34_private")
	if not ok(not tale.ready() and Tally.known(tale)==0,"early guessing is rejected"):return
	await press("guide_back")
	await revisit(Tally.SITES[side])
	if not ok(Tally.known(tale)==1<<side,"the first document is read in person"):return
	await portable67()
	await revisit(Tally.SITES[1-side])
	if not ok(Tally.known(g.saga)==3,"separate documents survive exploration"):return
	await venue("companion")
	await press("talk34_private")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="mind","Klop is ready to tally"):return
	await press("saga_pick0")
	if not ok(not g.saga.receipt,"a wrong sum can be corrected"):return
	await press("saga_close")

func courier110(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("companion")
	await press("talk34_private")
	if not ok(not g.saga.ready(),"Klop cannot take a report without finding the courier"):return
	await press("guide_back")
	await revisit(Tally.SITES[2])
	couriers.append(g.notice)
	await portable67()
	await venue("companion")
	await press("talk34_private" if side==0 else "talk34_read")
	if not ok(g.saga.ready() and Tally.result(g.saga)==side,"only the selected treatment is filed"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")

func market111(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("market")
	await inspect_vessel()
	await press("saga_sign_order")
	if not ok(not g.saga.ready(),"unmeasured supplies are not allocated"):return
	var inputs:=["saga_sign_measure","saga_sign_count"]
	await press(inputs[side])
	await portable67()
	await inspect_vessel()
	await press(inputs[1-side])
	await press("saga_sign_order" if side==0 else "saga_sign_column")
	if not ok(g.saga.witness.history.get(Tally.MARKET)==[14,"market",side] and g.saga.ready(),"local supply resolution"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func solve110(side:int):
	await road(w.center(Tally.REGION)+Vector2(6,11),"Freetown road")
	await road(w.center(Tally.REGION)+l.DOOR,"Freetown gate","door14")
	await courier110(side)
	await venue("inn")
	await inspect_vessel()
	var kitchen:bool=g.saga.witness.seed_for(g.saga)%2==1
	await press("saga_sign_listen")
	await press("saga_sign_kitchen" if kitchen else "saga_sign_yard")
	if not ok(g.saga.ready(),"Klop's report still has its tavern route"):return
	for mark in "2130":await press("saga_pick"+mark)
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("exit")
	await portable67()
	if not ok(g.saga.current()==111 and Tally.result(g.saga)==side and g.saga.echo(111)==Tally.AFTER[side],"register affects next chapter"):return
	await revisit(Tally.SITES[2])
	if not ok(g.notice==Tally.AFTER[side],"result physically remains at checkpoint"):return
	if side:await market111(side)
	await reckon110(side)
	if not side:await market111(side)
	await menu_action("guide_saga")
	await press("saga_pick2")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==112 and Tally.result(g.saga)==side and g.saga.echo(112)==Tally.MARKET_AFTER[side],"route remains open for headquarters"):return
	await venue("market")
	await revisit("witness34")
	ok(g.notice==Tally.MARKET_AFTER[side],"the chosen market contract stays at the market")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://tally110_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 110:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=110
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Tally.REGION)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await solve110(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(couriers.size()==2 and couriers[0]!=couriers[1],"courier response depends on the 109 exchange")
	print("TALLY110 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
