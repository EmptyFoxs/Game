extends "cross231.gd"

const Kids232=preload("res://saga/kids232.gd")

func ration232(clue:int):
	var keys:=Kids232.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(here)<.2 and l.saga_site()=="house","choose to enter the cook's house without moving "+str([l.saga_site(),l.kind,g.page])):return
	await venue("house")
	if not failed.is_empty() or not space185(keys.slice(3)):return
	if not ok(l.kind=="house" and not g.saga.ready() and not g.saga.trace_count,"the door is not proof"):return
	await station151(keys[4])
	if not ok(not Kids232.stage(g.saga,929),"no meal without the ladle"):return
	await station151(keys[3+2*clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Kids232.stage(g.saga,929)==1+clue and not g.saga.ready() and l.saga_site()==keys[4],"carry a half token or the last bowl"):return
	var p:Vector2=l.sites[keys[4]].pos
	await station151(keys[4])
	if not g.saga.ready() and Kids232.stage(g.saga,929)==1+clue:
		var edge:=Vector2.LEFT if clue else Vector2.RIGHT
		steer180(p-edge*.57)
		await press("nearby")
		if not ok(not g.saga.ready() and Kids232.stage(g.saga,929)==1+clue,"wrong end of the bench"):return
		steer180(p+edge*.57)
		if not clue:
			var dish:Dictionary=l.sites[keys[4]]
			for tick in 125:
				if dish.age>=1.:break
				frame_inside()
			await press("nearby")
			if not ok(dish.age>=1. and not dish.ready and not g.saga.ready(),"straighten the ladle before serving"):return
			steer180(p)
			if not ok(dish.ready and dish.porridge.position.y>.665,"full bowl and upright ladle"):return
		await view159("kids232-bench"+str(clue))
		await press("nearby")
	if clue:
		if not ok(Kids232.stage(g.saga,929)==3 and l.saga_site()==keys[5] and not g.saga.ready(),"the paired notch belongs to the other half"):return
		await portable67()
		if not failed.is_empty():return
		await station151(keys[5])
		if not g.saga.ready():
			steer180(l.sites[keys[5]].pos+Vector2.RIGHT*.57)
			await view159("kids232-token")
			await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(929)==[12,"house",clue],"one meal or two matched notches "+str([g.page,l._pos(),g.notice])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"support the miners or watch independently"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func file232(side:int):
	var keys:=Kids232.SITES
	if not ok(l.kind=="city" and l.visitor=="Бомба" and l.saga_site()=="companion","meet the lieutenant "+str([l.saga_site(),l.visitor,l.sites.keys()])):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[side])
	if not ok(not Kids232.stage(g.saga) and not g.saga.ready(),"ask Bomba before gathering the column"):return
	await station151("companion")
	if not ok(Kids232.stage(g.saga)==1 and not g.saga.ready() and not g.saga.main_count and g.page=="","orders without payment "+str([g.page,g.notice])):return
	await station151(keys[side])
	if not ok(Kids232.stage(g.saga)==2+side,"choose the column or rescue the missing boy"):return
	if side:
		var cart:Vector2=l.sites[keys[1]].pos
		steer180(cart+Vector2.RIGHT*.61)
		await press("nearby")
		if not ok(Kids232.stage(g.saga)==3 and not g.saga.ready(),"brace the correct wheel"):return
		steer180(cart+Vector2.LEFT*.61)
		await view159("kids232-wedge")
		await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Kids232.stage(g.saga)==2+2*side and l.saga_site()==keys[2] and not g.saga.ready(),"escort resumes before the banner "+str([Kids232.stage(g.saga),l.saga_site(),g.notice])):return
	var group:Dictionary=l.sites[keys[side]]
	var banner:Dictionary=l.sites[keys[2]]
	if not ok(group.kids.size()==2-side and not banner.ready,"wait for real children"):return
	var separation:float=group.pos.distance_to(banner.pos)
	await station151(keys[2])
	if not failed.is_empty():return
	if not g.saga.ready():
		steer180(banner.pos)
		for j in 660:
			if banner.ready:break
			frame_inside()
		if not ok(banner.ready and not g.saga.ready(),"wait until the last child arrives "+str([l._pos(),banner.pos,group.kids[0].position,group.pos])):return
		for child in group.kids:
			var p:Vector2=group.pos+g.xz(child.position)
			if not ok(p.distance_to(banner.pos)<2.34 and l.valid(p,.17),"escort reaches the guard on foot"):return
		await view159("kids232-file"+str(side))
		await press("nearby")
	if not ok(separation>2.3 and g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(928)==[12,"city",side],"children on foot, no instant credit"):return

func kids232(side:int):
	await pair232(side,side)

func pair232(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Kids232.live(g.saga),"start above the mine"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await ration232(clue)
		else:await file232(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the actual order replaces the old quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(232)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==233 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"single payment on the spot"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==233 and s.answers[232]==-1 and s.traces.get(232)==1-clue and Kids232.result(s,928)==side and Kids232.result(s,929)==clue,"order and meal survive separately"):return
	if not ok(s.echo(233).contains(Kids232.AFTER[side]) and s.echo(233).contains(Kids232.SIGNS[clue]),"two distinct memories"):return
	if l.kind=="city":await venue("house")
	await station151(Kids232.SITES[4+clue])
	if not ok(g.notice==Kids232.SIGNS[clue] and g.town.data.silver==due,"remember the cook "+g.notice):return
	await view159("kids232-house"+str(clue))
	await venue("exit")
	await station151(Kids232.SITES[2])
	if not ok(g.notice==Kids232.AFTER[side] and g.town.data.silver==due and l.sites[Kids232.SITES[2]].kids.size()==2-side,"the children remain at the banner "+g.notice):return
	await view159("kids232-square"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==12 and s.paid==233 and not s.ready() and w.travel_target==null,"no automatic passage to the Citadel"):return
	print("KIDS232 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
