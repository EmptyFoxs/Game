extends "ticket219.gd"

const Table220=preload("res://saga/table220.gd")

func cups220(side:int,reverse:bool):
	var keys:=Table220.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"keep the original position"):return
	if l.kind=="house":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="inn","walk to the inn "+l.saga_site()):return
	await venue("inn")
	if not ok(l.kind=="inn" and not g.saga.ready() and not Table220.stage(g.saga,881),"enter without serving tea"):return
	if not space185(keys.slice(3)):return
	var old:=Dia218.result(g.saga,873)
	if old>=0:
		await station151(Dia218.SITES[3])
		if not ok(g.notice==Dia218.SIGNS[old] and not Table220.stage(g.saga,881),"Mimin's bench remains accessible"):return
	await station151(keys[3])
	if not ok(not Table220.stage(g.saga,881),"cups need pot or cloth"):return
	await station151(keys[5 if side else 4])
	if not ok(Table220.stage(g.saga,881)==(4 if side else 1) and not g.saga.ready(),"take the cloth or pot"):return
	var table:Vector2=l.sites[keys[3]].pos
	var edge:=Vector2(.78 if side and reverse else -.78,.55)
	steer180(table+Vector2.DOWN*.49)
	await press("nearby")
	if not ok(Table220.stage(g.saga,881)==(4 if side else 1),"start at an edge, never at the centre"):return
	steer180(table+edge)
	for j in 2:await press("nearby")
	var partial:=6 if reverse else 5
	if not ok(Table220.stage(g.saga,881)==(partial if side else 2) and not g.saga.ready(),"same cup or same edge counts only once "+str([l._pos(),l.nearest(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Table220.stage(g.saga,881)==(partial if side else 2) and l.saga_site()==keys[3],"remember side or first cup"):return
	var other:=Vector2(-edge.x,.55)
	steer180(table+(other if side else Vector2.DOWN*.6))
	await press("nearby")
	if not ok(Table220.stage(g.saga,881)==(7 if side else 3) and not g.saga.ready(),"second knot or second cup "+str([l._pos(),l.nearest(),g.notice])):return
	await view159("table220-"+("cloth" if side else "cups"))
	steer180(table+(Vector2.DOWN*.6 if side else other))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(881)==[8,"inn",side],"turn the table or pour the last cup "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"assistance independent of table"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func meal220(side:int):
	var keys:=Table220.SITES
	if not ok(l.kind=="city" and l.saga_site()=="house","walk to the house "+l.saga_site()):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not Table220.stage(g.saga),"enter without setting the table"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[2])
	if not ok(not Table220.stage(g.saga),"inspect the fish first"):return
	await station151(keys[1])
	if not ok(Table220.stage(g.saga)==1 and not g.saga.ready(),"both choices remain open"):return
	await station151(keys[2 if side else 0])
	if not ok(Table220.stage(g.saga)==(4 if side else 2) and not g.saga.ready(),"put bait away or take yarn"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Table220.stage(g.saga)==(4 if side else 2) and l.saga_site()==keys[1],"retain choice on return"):return
	var fish:Dictionary=l.sites[keys[1]]
	if side:
		await station151(keys[1])
		steer180(fish.pos+Vector2(-.84,.72))
		await press("nearby")
		if not ok(Table220.stage(g.saga)==5 and not fish.aligned and not g.saga.ready(),"net needs a straight pull"):return
		steer180(fish.pos+Vector2.DOWN*1.16)
		if not ok(fish.aligned and fish.part.position.y>.78 and l.nearest()==keys[1],"fish rises above the basket "+str([fish.part.position,l._pos(),l.nearest()])):return
		await view159("table220-net")
		await press("nearby")
	else:
		var cat:Dictionary=l.sites[keys[0]]
		steer180(cat.pos)
		steer180(cat.pos.lerp(fish.pos,.52))
		for i in 37:frame_inside()
		if not ok(cat.part.position.length()>.82 and not g.saga.ready(),"cat follows the yarn "+str([l._pos(),cat.part.position])):return
		steer180(fish.pos)
		for i in 54:frame_inside()
		if not ok(fish.aligned and l.nearest()==keys[1],"cat reaches the yarn "+str([l._pos(),cat.part.position,l.nearest()])):return
		await press("nearby")
		if not ok(Table220.stage(g.saga)==3 and not g.saga.ready(),"sleeping cat does not serve dinner"):return
		steer180(fish.pos+Vector2(.9,.94))
		await view159("table220-cat")
		await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(880)==[8,"house",side],"supper "+str([g.page,g.notice])):return

func table220(side:int):
	await pair220(side,side)

func pair220(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==8 and Table220.live(g.saga),"start on the street "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await cups220(clue,side!=clue)
		else:await meal220(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","supper replaces the bridge quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(220)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==221 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==221 and g.saga.answers[220]==-1 and g.saga.traces.get(220)==1-clue and Table220.result(g.saga,880)==side and Table220.result(g.saga,881)==clue,"cat, tea and help survive DR34"):return
	var keys:=Table220.SITES
	await venue("exit")
	for room in ["house","inn"]:
		await venue(room)
		await station151(keys[1 if room=="house" else 3])
		if not ok(g.notice==(Table220.AFTER[side] if room=="house" else Table220.SIGNS[clue]) and g.town.data.silver==due and g.saga.paid==221,"no duplicate reward at "+room+" "+g.notice):return
		if room=="house" and not ok(is_equal_approx(l.sites[keys[1]].part.position.y,1.03*side),"raised net only on the fishing route"):return
		steer180(l.sites[keys[1 if room=="house" else 3]].pos+Vector2(-1.16,1.34))
		await view159("table220-"+room+str(side if room=="house" else clue))
		await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==8 and g.saga.current()==221 and not g.saga.ready(),"return to the street on foot"):return
	print("TABLE220 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
