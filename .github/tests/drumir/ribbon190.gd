extends "chain189.gd"

const Ribbon190=preload("res://saga/ribbon190.gd")

func chain189(side:int):
	await super.chain189(side)
	if failed.is_empty():await ribbon190(side)

func wind190(i:int):
	var hub:Vector2=l.sites[Ribbon190.SITES[4]].pos
	for j in 5:
		var angle:float=PI*.5*(i+j*.25)
		await pull182(hub+Vector2.from_angle(angle)*Ribbon190.RADIUS)

func line190(side:int):
	var keys:=Ribbon190.SITES
	g.saga.signal_event("city",35,"")
	if not ok(not g.saga.ready() and l.saga_site()==keys[0],"entry alone cannot set the order"):return
	await station151(keys[3])
	if not ok(not Ribbon190.stage(g.saga) and not g.saga.ready(),"tail cannot go first"):return
	if side:
		await station151(keys[4])
		var hub:Vector2=l.sites[keys[4]].pos
		await pull182(hub+Vector2.RIGHT*Ribbon190.RADIUS)
		await pull182(hub)
		await pull182(hub+Vector2.DOWN*Ribbon190.RADIUS)
		if not ok(Ribbon190.stage(g.saga)==4,"cannot cut across the spindle"):return
		for i in 2:await wind190(i)
		if not ok(Ribbon190.stage(g.saga)==6,"wind half a turn "+str([l._pos()-hub,Ribbon190.stage(g.saga),g.notice])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Ribbon190.stage(g.saga)==6 and not g.saga.ready(),"second notch survives transfer"):return
		await view159("ribbon190-capstan")
		await wind190(2)
		if not g.saga.witness.history.has(761) or Ribbon190.result(g.saga,761)!=1:await wind190(3)
		if not ok(Ribbon190.stage(g.saga)==8 and not g.saga.ready(),"wind until the last notch "+str([Ribbon190.stage(g.saga),g.notice])):return
		await station151(keys[4])
	else:
		await station151(keys[0])
		await station151(keys[2])
		if not ok(Ribbon190.stage(g.saga)==1 and not g.saga.ready(),"cannot skip black wagon"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Ribbon190.stage(g.saga)==1 and l.saga_site()==keys[1],"keep lead wagon in DR34"):return
		await station151(keys[1])
		if Ribbon190.result(g.saga,761)!=0:await station151(keys[2])
		if not ok(Ribbon190.stage(g.saga)==3 and not g.saga.ready(),"front three in formation"):return
		await view159("ribbon190-column")
		await station151(keys[3])
	ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(760)==[35,"city",side],"column passes in town "+str([g.page,g.notice]))

func horns190(side:int):
	var keys:=Ribbon190.SITES
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and l.saga_site()==keys[5],"look for ribbons in place"):return
	g.saga.signal_event("meet",35,g.saga.speaker())
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Ribbon190.stage(g.saga,761),"chat and guess are insufficient"):return
	if side:await station151(keys[3])
	else:
		await station151(keys[5])
		await station151(keys[2])
	await portable67()
	if not failed.is_empty():return
	if not ok(Ribbon190.stage(g.saga,761)==2+side and not g.saga.ready(),"remember knot or cord in DR34"):return
	if side:
		await station151(keys[5])
		if not ok(not g.saga.ready(),"loose end needs tension"):return
		var pole:Vector2=l.sites[keys[5]].pos
		await pull182(pole+Vector2.RIGHT*1.33)
		for j in 65:frame_inside()
		if not ok(l.sites[keys[5]].lit,"cord taut at the rim "+str(l._pos()-pole)):return
		await view159("ribbon190-horns")
	await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(761)==[35,"city",side],"ribbon on the horn "+str([g.page,g.notice])):return
	feet=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(feet)<.2,"support independent from knot"):return
	if not g.saga.ready():await press("saga_close")

func ribbon190(side:int):
	if not ok(l.active and l.kind=="city" and l.region==35 and Ribbon190.live(g.saga),"start 190 inside town "+str([g.saga.current(),g.page,l.kind,g.notice])):return
	if not space185(Ribbon190.SITES):return
	var due:int=g.town.data.silver+g.saga.silver(190)
	for trace in [bool(side),not bool(side)]:
		if trace:await horns190(side)
		else:await line190(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","no rune keypad"):return
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==191 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one reward in the square"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(Ribbon190.SITES[3])
	if not ok(g.notice==Ribbon190.AFTER[side] and g.saga.current()==191 and g.saga.active and g.saga.witness.history.get(760)==[35,"city",side],"revisit the convoy "+g.notice):return
	await station151(Ribbon190.SITES[5])
	if not ok(g.notice==Ribbon190.SIGNS[side] and g.saga.traces.get(190)==1-side and g.saga.witness.history.get(761)==[35,"city",side] and g.town.data.silver==due and not g.saga.ready() and g.page=="","revisit the horns "+g.notice):return
	print("RIBBON190 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
