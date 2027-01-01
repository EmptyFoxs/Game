extends "family197.gd"

const Order198=preload("res://saga/order198.gd")

func family197(side:int):
	await super.family197(side)
	if failed.is_empty():await order198(side)

func wait198(i:int):
	var key:String=Order198.SITES[i]
	var item:Dictionary=l.sites[key]
	var k:=Order198.job(g.saga)
	var before:=Order198.stage(g.saga,k)
	if not ok(l.nearest()==key and not item.aligned,"stand at stop "+str([key,l.nearest()])):return
	await press("nearby")
	if not ok(Order198.stage(g.saga,k)==before and not g.saga.ready(),"early signal refused"):return
	for step in 210:
		if item.aligned:break
		frame_inside()
	if not ok(item.aligned and item.parts[0 if i else before-1].position.x>.28,"cross the line"):return
	await view159("order198-cross"+str(i)+"-"+str(before))
	await press("nearby")

func path198(side:int):
	var keys:=Order198.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var origin:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(origin)<.2 and l.saga_site()=="dungeon","take trace at square"):return
	await venue("dungeon")
	if not ok(l.under_city and Crystal194.room(l) and l.sites.has_all(keys.slice(2)),"reach arch beside open gate"):return
	if not l.done("secret"):
		await use130(keys[2])
		if not ok(not Order198.stage(g.saga,793),"no remote wedge"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and not g.saga.trace_count,"gate alone not enough"):return
	await use130(keys[2+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Order198.stage(g.saga,793)==side+1 and l.saga_site()==keys[3],"wedge or moving stone saved"):return
	if side:await wait198(3)
	else:await use130(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(793)==[25,"dungeon",side],"passage open "+g.notice):return
	origin=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and origin.distance_to(l._pos())<.2,"choose on site"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func cart198(side:int):
	var keys:=Order198.SITES
	if not ok(l.kind=="city" and l.sites.has_all(keys.slice(0,2)),"cart at square"):return
	await station151(keys[1])
	if not ok(Order198.stage(g.saga)==3,"open diversion"):return
	if not side:await station151(keys[1])
	await station151(keys[0])
	await portable67()
	if not failed.is_empty():return
	if not ok(Order198.stage(g.saga)==(4 if side else 1) and not g.saga.ready(),"horse first"):return
	if side:
		var pivot:Vector2=l.sites[keys[0]].pos
		steer180(pivot+Vector2(-1.,1.))
		if not ok(Order198.stage(g.saga)==5,"step behind cart"):return
		steer180(pivot)
		if not ok(Order198.stage(g.saga)==4,"released cart rolls back"):return
		steer180(pivot+Vector2(-1.,1.))
		steer180(pivot+Vector2(0.,1.))
		if not ok(Order198.stage(g.saga)==6 and absf(l.sites[keys[0]].parts[0].position.x)<.27,"push in person"):return
		await view159("order198-push")
		steer180(pivot+Vector2(1.,1.))
		if not ok(Order198.stage(g.saga)==7 and l.saga_site()==keys[1],"light lane free"):return
		await station151(keys[1])
	else:
		await wait198(0)
		if not ok(Order198.stage(g.saga)==2 and not g.saga.ready(),"stretcher goes last"):return
		await wait198(0)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(792)==[25,"city",side],"secure the road "+g.notice):return
	if g.saga.decision<0:await press("saga_close")

func order198(side:int):
	if not ok(l.kind=="city" and l.region==25 and Order198.live(g.saga),"begin in the square"):return
	for clue in [bool(side),not bool(side)]:
		if clue:await path198(side)
		else:await cart198(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no runes after queue"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(198)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==199 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"pay once on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==199 and g.saga.traces.get(198)==1-side and Order198.result(g.saga,792)==side and Order198.result(g.saga,793)==side,"preserve both choices"):return
	if l.kind=="dungeon":await venue("exit")
	await station151(Order198.SITES[0])
	if not ok(g.notice==Order198.AFTER[side] and g.town.data.silver==due,"return to cart "+g.notice):return
	await view159("order198-square"+str(side))
	await venue("dungeon")
	await use130(Order198.SITES[3])
	if not ok(g.notice==Order198.SIGNS[side] and g.town.data.silver==due and not g.saga.ready(),"return to arch "+g.notice):return
	await venue("exit")
	print("ORDER198 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
