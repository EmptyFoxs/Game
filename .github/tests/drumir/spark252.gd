extends "collection251.gd"

const Spark252=preload("res://saga/spark252.gd")

func choose252(trace:bool,side:int):
	var key:String=Spark252.SITES[int(trace)]
	var k:=1009 if trace else 1008
	if trace:await station151(key)
	else:await use130(key)
	if not failed.is_empty():return
	if not ok(Spark252.stage(g.saga,k)==1 and not g.saga.ready(),"inspect "+key+" before choosing "+str([l.saga_site(),g.notice,l.nearest()])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Spark252.stage(g.saga,k)==1,"no accidental choice in the centre"):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	if not ok(Spark252.stage(g.saga,k)==2+side,"choose from the side "+str([l.nearest(),l._pos(),p,g.notice])):return
	await reload252(k,key,p,2+side)

func reload252(k:int,key:String,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(Spark252.stage(g.saga,k)==n and not g.saga.ready() and l.saga_site()==key and l.sites.has(key),"recover "+key+" at stage "+str(n)+" "+str([l.saga_site(),l.kind,l.region])):return
	ok(feet.distance_to(l._pos())<.2 and p.distance_to(l.sites[key].pos)<.01 and l.sites[key].tool.visible,"preserve feet, rig and tool "+str([p,l.sites[key].pos,l._pos(),feet]))

func cell252(side:int):
	var key:String=Spark252.SITES[0]
	if not ok(l.saga_site()=="dungeon","follow the supply underground"):return
	await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and Spark252.room(l)==1008 and not g.saga.ready() and not l.sites.has("fit34_work"),"real storeroom on first level"):return
	if not l.done("chest"):
		await use130(key)
		if not ok(l.saga_site()=="chest" and not Spark252.stage(g.saga) and not g.saga.ready(),"no access through a locked lid"):return
		await use130("chest")
	if not ok(l.done("chest") and l.saga_site()==key and not g.saga.main_count and not g.saga.ready(),"opening the real chest earns no credit "+str([l.saga_site(),g.notice,g.saga.main_count])):return
	await choose252(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and Spark252.stage(g.saga)==3,"the book is still burning"):return
		for j in 178:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.scale.y<.22,"retrieve the ledger between flares"):return
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 16:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Spark252.stage(g.saga)==2,"keeper cannot pass under a half-raised door"):return
		for j in 126:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y>1.9 and a.keeper.position.z>.0,"hold the plate to let the keeper out"):return
	await view159("spark252-store"+str(side))
	await press("nearby")
	await reload252(1008,key,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if not ok(l.done("chest"),"open chest survives transfer"):return
	if side:
		steer180(p+Vector2.RIGHT*.56)
		steer180(p)
		await press("nearby")
		if not ok(a.step==2 and not a.ready and not g.saga.ready(),"one pedal alone is unsafe"):return
		steer180(p+Vector2.LEFT*.56)
		steer180(p)
	else:
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"cannot pull before gripping the ring"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
	if not ok(a.ready,"release pressure or pull the fuse "+str([p,l._pos(),a.title,a.step])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1008)==[34,"dungeon",side],"cell discharged by chosen method "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func arc252(clue:int):
	var key:String=Spark252.SITES[1]
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"look for sparks without teleporting"):return
	if l.kind=="dungeon":await venue("exit")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and l.sites[key].god.who=="Сиреневый" and l.sites[key].sparks.size()==2 and not g.saga.trace_count,"two sparks in the street outside the cellar"):return
	await choose252(true,clue)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	for j in 2:
		var a:Dictionary=l.sites[key]
		if clue:
			steer180(p+Vector2.RIGHT*.56)
			await press("nearby")
			if not ok(not a.ready and Spark252.stage(g.saga,1009)==3+j*2,"no short circuit before routing the wire"):return
			var path:=[Vector2.DOWN,Vector2.LEFT] if not j else [Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
			for point in path:steer180(p+point*.56)
			if not ok(a.ready and a.step==path.size(),"route copper through the posts "+str([a.title,p,l._pos(),a.step])):return
		else:
			var edge:=Vector2.RIGHT*(.57 if j else -.57)
			steer180(p-edge)
			for wait in 155:
				if a.sparks[j].position.y<.23:break
				frame_inside()
			await press("nearby")
			if not ok(not a.ready and Spark252.stage(g.saga,1009)==2+j*2,"sand must land under the spark"):return
			steer180(p+edge)
			for wait in 155:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.sparks[j].position.y<.32,"sand touches the grounded spark"):return
		await view159("spark252-arc"+str(clue)+"-"+str(j))
		await press("nearby")
		if not j:
			await reload252(1009,key,p,4+clue)
			if not failed.is_empty():return
			if not ok(l.sites[key].sparks[0].visible==bool(clue),"glass stays in the sand after transfer"):return
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1009)==[34,"city",clue] and l.sites[key].sparks.is_empty(),"stop both sparks in the street "+str([g.notice,g.page])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of disarming the cell"):return
	if not g.saga.ready():await press("saga_close")

func pair252(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Spark252.live(g.saga),"find the second supply in the Citadel "+str([l.kind,l.region,g.saga.current()])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await arc252(clue)
		else:await cell252(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no duplicate choice in the journal"):return
	var due:int=g.town.data.silver+g.saga.silver(252)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==253 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==253 and s.traces.get(252)==1-clue and s.answers[252]==side and not s.ready() and not w.travel_target,"next task waits and the vow survives "+str([s.current(),s.answers[252],s.traces.get(252)])):return
	if not ok(s.echo(253).contains(Spark252.AFTER[side]) and s.echo(253).contains(Spark252.SIGNS[clue]),"both choices remembered"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	var key:String=Spark252.SITES[0]
	if not ok(l.sites.has(key) and l.done("chest") and not s.ready(),"empty chest on return"):return
	if not ok(l.sites[key].has("keeper")==(not bool(side)),"only the escorted keeper stands by the closed door"):return
	await use130(key)
	var balance:int=g.town.data.silver
	await use130(key)
	if not ok(g.notice==Spark252.AFTER[side] and g.town.data.silver==balance and not s.ready(),"discharged cell cannot pay twice "+g.notice):return
	await view159("spark252-empty"+str(side))
	await venue("exit")
	if not failed.is_empty():return
	key=Spark252.SITES[1]
	balance=g.town.data.silver
	await station151(key)
	if not ok(g.notice==Spark252.SIGNS[clue] and g.town.data.silver==balance and s.paid==253 and s.current()==253 and not w.travel_target,"glass or copper survives the return "+g.notice):return
	await view159("spark252-return"+str(clue))
	print("SPARK252 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
