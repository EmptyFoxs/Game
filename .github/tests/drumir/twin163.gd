extends "glass163.gd"

const Twin163=preload("res://saga/twin163.gd")

func extra163(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(Twin163.live(g.saga) and l.saga_site()=="merchant1" and l.visitor=="Ярослав","trace at the gate"):return
	if side:
		await venue("companion")
		if not ok(not g.saga.ready() and not g.hud.zones.has("talk34_private") and not g.hud.zones.has("talk34_read"),"no answer before the sample"):return
		await press("guide_back")
	await venue("merchant1")
	await press("life_back")
	if not ok(Twin163.stage(g.saga)==1 and l.saga_site()=="companion","get fresh clay from Horst"):return
	await portable67()
	if side:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(not g.saga.tracing,"hide the trail on the detour"):return
		await venue("guard1")
		await press("life_back")
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(Twin163.stage(g.saga)==Twin163.LIMIT,"long way cools the clay "+str(Twin163.stage(g.saga))):return
	else:
		await station151("landmark")
		if not ok(Twin163.stage(g.saga)==Twin163.SEALED,"press hot clay at the statue "+str(Twin163.stage(g.saga))):return
	await portable67()
	await venue("companion")
	if not ok(not g.saga.ready() and g.hud.zones.has("talk34_private")==(not bool(side)),"hot and cold choices "+str(Twin163.stage(g.saga))):return
	await view159("sample163-"+str(side))
	var p:Vector2=l._pos()
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(163)==side and g.saga.witness.history.get(653)==[10,"city",side] and not g.saga.witness.progress.has(653),"resolve the sample"):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==163 and not g.saga.ready() and g.saga.decision==1-side and p.distance_to(l._pos())<.22,"return to the forge in place"):return
	await portable67()
	print("TWIN163 ",side," ",taps," taps ",reloads," transfers")

func enter163(side:int):
	await super.enter163(side)
	if not failed.is_empty():return
	if not ok(g.saga.echo(164).ends_with(Twin163.AFTER[side]),"memory of the paired blades"):return
	await road(w.center(10)+l.DOOR,"return to Horst","door10")
	await venue("merchant1")
	if not ok(g.life.greeting==Twin163.AFTER[side],"persistent account on return "+g.life.greeting):return
	await press("life_back")
	await venue("exit")
