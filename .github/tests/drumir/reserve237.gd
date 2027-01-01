extends "saw236.gd"

const Reserve237=preload("res://saga/reserve237.gd")

func old_nef237()->bool:
	var s=g.saga
	if not ok(Reserve237.room(l) and l.under_city and not l.sites.has("fit34_work"),"first nave with no old fitting"):return false
	if Door222.result(s,888)>=0 and not ok(l.sites.has_all(Door222.SITES.slice(0,3)),"service stairs remain"):return false
	if Deal224.result(s,897)>=0 and not ok(l.sites.has_all(Deal224.SITES.slice(3)),"ransom remains"):return false
	if Hour233.result(s,933)>=0 and not ok(l.sites.has(Hour233.SITES[2]),"the old clock remains"):return false
	return true

func bridge237(side:int):
	var keys:=Reserve237.SITES
	var first:String=keys[side]
	var last:String=keys[1-side]
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","go to the tanks on foot"):return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(not g.saga.main_count and not g.saga.ready(),"no credit at the door"):return
	if not space185(keys):return
	await use130(first)
	if not ok(Reserve237.stage(g.saga)==1+side and l.saga_site()==last,"carry copper or lead to the other tank"):return
	await use130(first)
	if not ok(Reserve237.stage(g.saga)==1+side and not g.saga.ready(),"cannot connect tank to itself"):return
	await portable67()
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.saga_site()==last and Reserve237.stage(g.saga)==1+side,"retain direction on DR34"):return
	await use130(last)
	if not ok(Reserve237.stage(g.saga)==3+side and not g.saga.ready(),"bringing the part is not installing it"):return
	var a:Dictionary=l.sites[last]
	var p:Vector2=a.pos
	if side:
		steer180(p-Reserve237.BALANCE)
		for j in 100:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready() and is_zero_approx(a.age),"standing beside the plate leaves the gate shut"):return
		steer180(p+Reserve237.BALANCE)
		for j in 85:frame_inside()
		if not ok(a.ready and a.tool.position.y<.63,"the gate descends "+str([l._pos(),p,a.age])):return
	else:
		steer180(p+Reserve237.ARC[0])
		steer180(p)
		steer180(p+Reserve237.ARC[-1])
		await press("nearby")
		if not ok(not a.stroke and not a.ready and not g.saga.ready(),"short circuit if the bus crosses the gap"):return
		for d:Vector2 in Reserve237.ARC:steer180(p+d)
		if not ok(a.ready and a.stroke==5,"wrap the break without crossing "+str([l._pos(),p,a.stroke])):return
	await view159("reserve237-main"+str(side))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(948)==[34,"dungeon",side],"record the bypass "+str([l.nearest(),g.notice,g.page])):return

func cache237(clue:int):
	var keys:=Reserve237.SITES
	var k:String=keys[2]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and feet.distance_to(l._pos())<.2 and not w.travel_target,"change leads in place"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","go to the ordinary chest first"):return
		await use130(k)
		if not ok(not Reserve237.stage(g.saga,949),"no cache behind a locked lid"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and not g.saga.trace_count and l.saga_site()==k,"a chest receipt is not a charge "+str([l.saga_site(),g.notice])):return
	await use130(k)
	if not ok(Reserve237.stage(g.saga,949)==1,"open the blue cache"):return
	var p:Vector2=l.sites[k].pos
	steer180(p)
	await press("nearby")
	if not ok(Reserve237.stage(g.saga,949)==1,"must choose a tool"):return
	steer180(p+Vector2.RIGHT*(.54 if clue else -.54))
	await press("nearby")
	if not ok(Reserve237.stage(g.saga,949)==2+clue,"take mirror or measure"):return
	await portable67()
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("chest") and l.saga_site()==k and Reserve237.stage(g.saga,949)==2+clue,"same instrument by the open chest"):return
	var a:Dictionary=l.sites[k]
	p=a.pos
	if clue:
		steer180(p+Vector2.LEFT*.54)
		for j in 2:await press("nearby")
		steer180(p)
		await press("nearby")
		if not ok(a.amount==6 and not a.ready and not g.saga.ready(),"cannot seal the excess charge "+str(a.amount)):return
		steer180(p+Vector2.RIGHT*.54)
		await press("nearby")
		steer180(p)
		if not ok(a.amount==4 and a.ready,"return two measures and seal half"):return
	else:
		var heading:Vector2=p.direction_to(l.sites.exit.pos)
		steer180(p-heading*.58)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"beam must point towards the actual stair"):return
		steer180(p+heading*.58)
		if not ok(a.ready,"beam aligned "+str([p,l._pos(),heading])):return
	await view159("reserve237-cache"+str(clue))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(949)==[34,"dungeon",clue],"record the blue reserve"):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and feet.distance_to(l._pos())<.2,"choose support independently"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func reserve237(side:int):
	await pair237(side,side)

func pair237(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Reserve237.live(g.saga),"start below the dome"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await cache237(clue)
		else:await bridge237(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the bypass replaces the lights"):return
	var due:int=g.town.data.silver+g.saga.silver(237)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==238 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"single payment in the nave"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==238 and s.answers[237]==-1 and s.traces.get(237)==1-clue and Reserve237.result(s,948)==side and Reserve237.result(s,949)==clue,"keep the bypass and reserve decisions"):return
	if not ok(s.echo(238).contains(Reserve237.AFTER[side]) and s.echo(238).contains(Reserve237.SIGNS[clue]),"two lasting consequences"):return
	await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("chest") and l.sites.has_all(Reserve237.SITES),"open chest and both working tanks on return"):return
	for i in [1-side,2]:
		var key:String=Reserve237.SITES[i]
		await use130(key)
		var balance:int=g.town.data.silver
		await use130(key)
		if not ok(g.notice==(Reserve237.SIGNS[clue] if i==2 else Reserve237.AFTER[side]) and g.town.data.silver==balance and g.saga.paid==238,"no second reward "+g.notice):return
		await view159("reserve237-return"+str(i)+str(side))
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==34 and not w.travel_target and not g.siege.active and not g.saga.ready(),"no automatic battle under the dome"):return
	print("RESERVE237 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
