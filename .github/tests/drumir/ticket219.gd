extends "vow220.gd"

const Ticket219=preload("res://saga/ticket219.gd")

func stub219(clue:int):
	var keys:=Ticket219.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready() and l.saga_site()=="dungeon","no jump to the luggage"):return
	await venue("dungeon")
	if not ok(l.under_city and Ticket219.room(l) and l.sites.has_all(keys.slice(4)) and not l.sites.has("fit34_work"),"luggage on first floor "+str(l.sites.keys())):return
	if Pick216.result(g.saga,864)>=0 and not ok(l.sites.has_all(Pick216.SITES.slice(0,3)),"the old shaft remains accessible"):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","luggage first"):return
		await use130(keys[4])
		if not ok(not Ticket219.stage(g.saga,877),"no luggage before chest"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[4],"loot cannot solve the stub"):return
	await use130(keys[5])
	if not ok(not Ticket219.stage(g.saga,877),"empty press"):return
	await use130(keys[4])
	if not ok(Ticket219.stage(g.saga,877)==1,"take stub"):return
	await use130(keys[5+clue])
	if not ok(Ticket219.stage(g.saga,877)==2+clue and not g.saga.ready(),"prepare paper"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Ticket219.stage(g.saga,877)==2+clue and l.done("chest") and l.saga_site()==keys[5-clue],"keep creased paper after import"):return
	if clue:
		await use130(keys[4])
		var desk:Dictionary=l.sites[keys[4]]
		var p:Vector2=desk.pos
		var first:float=1. if desk.edge==2 else -1.
		steer180(p+Vector2.RIGHT*.47*first)
		await press("nearby")
		if not ok(desk.edge in [1,2] and Ticket219.stage(g.saga,877)==3,"one edge is insufficient "+str([p,l._pos(),desk.edge])):return
		steer180(p-Vector2.RIGHT*.47*first)
		if not ok(desk.edge==3,"the other slot picks up the carbon"):return
		await press("nearby")
		if not ok(Ticket219.stage(g.saga,877)==4 and not g.saga.ready(),"press before lifting the sheet"):return
		await view159("ticket219-sheet")
		await press("nearby")
	else:
		var hinge:Dictionary=l.sites[keys[5]]
		for j in 250:
			if hinge.age>1.7 and hinge.age<2.1:break
			frame_inside()
		await press("nearby")
		if not ok(not hinge.ready and not g.saga.ready(),"flat paper cannot match the corner"):return
		for j in 250:
			if hinge.ready:break
			frame_inside()
		if not ok(hinge.ready and absf(hinge.part.rotation.y-PI*.5)<.31,"align the right angle on the jig"):return
		await view159("ticket219-jig")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(877)==[8,"dungeon",clue],"luggage result "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"separate support"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func road219(side:int):
	var keys:=Ticket219.SITES
	if not ok(l.kind=="city" and l.saga_site()==keys[0],"walk to the loaded cart "+l.saga_site()):return
	if not space185(keys.slice(0,4)):return
	await station151(keys[3])
	if not ok(not Ticket219.stage(g.saga),"the oak cannot tell the way alone"):return
	await station151(keys[0])
	if not ok(Ticket219.stage(g.saga)==1 and not g.saga.ready(),"find the ticket"):return
	await station151(keys[1+side])
	if not ok(Ticket219.stage(g.saga)==(4 if side else 2) and l.saga_site()==keys[2-side],"clay or rubbing"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Ticket219.stage(g.saga)==(4 if side else 2) and l.saga_site()==keys[2-side],"resume in the right direction"):return
	await station151(keys[2-side])
	var table:Dictionary=l.sites[keys[2-side]]
	var pad:=Vector2.LEFT*.51 if side else Vector2.DOWN*.51
	steer180(table.pos+pad)
	for j in 23:frame_inside()
	steer180(table.pos-pad)
	for j in 90:frame_inside()
	await press("nearby")
	if not ok(is_zero_approx(table.age) and not g.saga.ready() and Ticket219.stage(g.saga)==(4 if side else 2),"moving off the pad interrupts work"):return
	steer180(table.pos+pad)
	for j in 83:frame_inside()
	if not ok(table.ready and table.part.position.y<.01,"wet the ticket or flatten clay "+str([l._pos(),table.pos,table.age])):return
	await view159("ticket219-road"+str(side))
	await press("nearby")
	if not ok(Ticket219.stage(g.saga)==(5 if side else 3) and l.saga_site()==keys[3] and not g.saga.ready(),"put up the sign at the oak"):return
	var oak:Dictionary=l.sites[keys[3]]
	var mark:=Vector2.RIGHT*(.87 if side else -.87)
	var walk:PackedVector2Array=l.nav.plan(l._pos(),oak.pos-mark,.56)
	if not ok(not walk.is_empty(),"walk to the far side of the oak"):return
	for corner:Vector2 in walk:
		for attempt in 5:
			steer180(corner)
			if l._pos().distance_to(corner)<.2:break
	if not ok(l.nearest()==keys[3],"reach the wrong side of the oak on foot "+str([l._pos(),oak.pos,l.nearest()])):return
	await press("nearby")
	if not ok(not g.saga.ready() and not oak.ready,"mirror image on the wrong side"):return
	steer180(oak.pos+mark)
	if not ok(oak.ready and l.nearest()==keys[3],"align arrow on the correct side "+str([oak.pos,l._pos(),l.nearest()])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(876)==[8,"city",side],"mark the road "+str([g.page,g.notice])):return

func ticket219(side:int):
	await pair219(side,side)

func pair219(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==8 and Ticket219.live(g.saga),"start at the cart "+str([l.kind,l.region,g.saga.current(),g.page])):return
	var promise:int=g.saga.promise(220)
	for trace in [bool(side),not bool(side)]:
		if trace:await stub219(clue)
		else:await road219(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the physical road replaces the rune quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(219)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==220 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==220 and g.saga.answers[219]==-1 and g.saga.traces.get(219)==1-clue and Ticket219.result(g.saga,876)==side and Ticket219.result(g.saga,877)==clue,"ticket, stub, support survive transfer"):return
	if not ok(g.saga.promise(220)==promise and g.saga.echo(220)==Ticket219.AFTER[side]+" "+Ticket219.SIGNS[clue],"previous promise and ticket journal"):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("chest") and Ticket219.room(l),"old luggage cannot be looted again"):return
	await use130(Ticket219.SITES[4])
	var balance:int=g.town.data.silver
	await use130(Ticket219.SITES[4])
	if not ok(g.notice==Ticket219.SIGNS[clue] and g.town.data.silver==balance and g.saga.paid==220,"no repeat payment at luggage "+g.notice):return
	await view159("ticket219-after"+str(clue))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Ticket219.SITES[3])
	if not ok(g.notice==Ticket219.AFTER[side] and g.town.data.silver==balance and g.saga.paid==220,"oak remembers the way "+g.notice):return
	steer180(l.sites[Ticket219.SITES[3]].pos+Vector2(-.82,1.45))
	await view159("ticket219-oak"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==8 and g.saga.current()==220 and not g.saga.ready(),"walk on to the next task"):return
	print("TICKET219 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
