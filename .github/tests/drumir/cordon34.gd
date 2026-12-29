extends "ribbon34.gd"

# This test sets the earlier book history only. The player opens the book
# in the quarter, picks an order, handles the secondary trail and walks back.
var shapes29:=[]
var next29:=[]
var shots29:=0
const Border=preload("res://saga/cordon34.gd")
var long29:=OS.get_environment("CORDON34_LONG")=="1"
var inherited29:=[]

func still29(label:String,side:int):
	if not failed.is_empty():return
	shots29+=1
	await take("memory-cordon-"+str(side)+"-"+label)

func trace29(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	if not ok(g.saga.plaza.here(g.saga),"at Mira's cord"):return
	await still29("cord",side)
	for j in 3:await press("saga_plaza_"+str(g.saga.plaza.direction(29,j)))
	if not ok(g.saga.ready() and g.saga.tracing,"track"):return
	await press("saga_care" if side==1 else "saga_watch")
	await press("saga_close")

func visit29(place:String):
	await venue(place)
	if not ok(l.sites.has(ITEM) and l.sites[ITEM].case_id==116 and g.saga.paid==29 and not g.saga.ready(),"no passive completion in "+place):return
	await venue(ITEM)

func opening29(side:int):
	save="user://cordon34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for j in 29:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=29
	g.saga.field.choice[28]=side
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")

func from_south29(side:int):
	await continue28(side)
	if not failed.is_empty():return
	var arrived:Vector2=w.loc
	await venue("exit")
	if not ok(w.active and not l.active and g.saga.current()==29 and w.pos().distance_to(arrived)<.04,"same door as on entry"):return
	await road(w.center(31)+Vector2(0,-14),"south lane")
	await road(Vector2(-82,245),"middle")
	await road(Vector2(-62,94),"fork")
	await road(Vector2(1,17),"south wall")
	await road(w.START,"south entrance")
	await road(w.center(0)+l.DOOR,"city","door0")

func sign29(side:int,prior:int):
	await visit29("inn")
	if not failed.is_empty():return
	if not ok(g.saga.field.choice.get(28)==prior and not g.saga.witness.progress.get(116,0)&Border.VISIT,"first visit"):return
	var before:int=Border.work(g.saga.witness)
	await press("saga_sign_ask")
	var bonus:=Border.TOP if prior else Border.LINEN
	var a:=Border.work(g.saga.witness)
	if not ok(a==(before|bonus|Border.VISIT) and not a&(Border.COPY|Border.PASS),"previous chapter changes cargo only"):return
	inherited29.append(g.saga.echo(29))
	await still29("taali",side)
	await press("saga_close")
	await venue("exit")

func walk29(side:int):
	# The long journeys deliberately choose a different outcome in 029.
	# Assistance from 028 must not lock the player into a single verdict.
	var prior:=1-side if long29 else side
	if long29:await from_south29(prior)
	else:await opening29(side)
	if not failed.is_empty():return
	await venue(ITEM)
	await press("saga_sign_runner")
	if not ok(g.saga.witness.notice!="" and g.saga.paid==29,"reject premature pass"):return
	await still29("guard",side)
	await press("saga_close")
	if side==0:
		await trace29(side)
		await sign29(side,prior)
	var other:="castle" if side else "market"
	await visit29(other)
	if not failed.is_empty():return
	if side==0 and prior==0:
		await press("saga_sign_sheets")
		await press("saga_sign_hide")
		if not ok(g.saga.witness.notice!="" and not Border.work(g.saga.witness)&Border.LINEN,"remove the gifted linen"):return
		await press("saga_close")
		await venue("exit")
		await visit29("inn")
		await press("saga_sign_ask")
		if not ok(not Border.work(g.saga.witness)&Border.LINEN,"gift cannot be farmed"):return
		await press("saga_close")
		await venue("exit")
		await visit29(other)
	await press("saga_sign_lower" if side else "saga_sign_chest")
	await press("saga_sign_stitch" if side else "saga_sign_hide")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"error before approval"):return
	await still29("review",side)
	var work:int=g.saga.witness.progress[116]
	await reload_local()
	if not ok(g.saga.witness.progress.get(116)==work and l.near(ITEM),"retained job"):return
	if side:
		await venue("exit")
		await sign29(side,prior)
		await trace29(side)
		await visit29(other)
		if not ok(Border.work(g.saga.witness)&Border.BOTTOM and ((Border.work(g.saga.witness)&Border.TOP)!=0)==(prior==1),"two leaves preserved"):return
		if prior==0:await press("saga_sign_upper")
	else:await venue(ITEM)
	for key in (["lower","stitch"] if side else ["sheets","chest","hide"]):await press("saga_sign_"+key)
	await still29("prepared",side)
	await press("saga_close")
	await venue("exit")
	if not failed.is_empty():return
	await reload_local()
	if not ok(g.saga.decision==1-side and l.saga_site()==ITEM,"independent clue and gate"):return
	await venue(ITEM)
	await press("saga_sign_runner" if side else "saga_sign_roll")
	if not ok(g.saga.witness.notice!="" and not g.saga.receipt,"reject missing cargo"):return
	var here:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await press("saga_sign_roll" if side else "saga_sign_runner")
	if not ok(g.saga.receipt and g.saga.answers[29]==side and g.saga.witness.history[116]==[0,"city",side] and g.saga.traces[29]==1-side and l._pos()==here,"distinct decisions and no warp"):return
	await still29("receipt",side)
	await reload_local()
	await revisit(ITEM)
	shapes29.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await still29("city",side)
	await menu_action("guide_saga")
	await press("saga_next")
	await press("saga_play")
	next29.append(g.saga.echo(30))
	if not ok(g.saga.current()==30 and g.saga.promise(30)==side and g.saga.path(30)[0]==("castle" if side else "inn"),"next volume"):return
	await still29("next",side)
	await press("saga_close")
	await venue("inn")
	await revisit(ITEM)
	if not ok(l.sites[ITEM].result==side and g.town.data.silver==silver+g.saga.silver(29),"no second reward and inn memory"):return
	await still29("tavern",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await walk29(side)
		if side and failed.is_empty():
			if long29:
				ok(pictures27==16 and pictures28==20 and length_m>1800. and restored==6,"round trip on foot")
				ok(ends27[0]!=ends27[1] and shapes28[0]!=shapes28[1],"both earlier outcomes")
			ok(shots29==18 and inherited29[0]!=inherited29[1] and shapes29[0]!=shapes29[1] and next29[0]!=next29[1],"distinct consequences")
			if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==(54 if long29 else 18),"screens")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CORDON34 ",count," checks ",indoor_loads+restored," loads ", length_m, " m outside ",bearer_m, " m escort ",patrol_m," m guard ",local_steps," steps ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
