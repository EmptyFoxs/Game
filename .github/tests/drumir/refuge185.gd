extends "pass184.gd"

const Refuge185=preload("res://saga/refuge185.gd")

func pass184(side:int):
	await super.pass184(side)
	if failed.is_empty():await refuge185(side)

func space185(keys:Array)->bool:
	if not ok(l.sites.has_all(keys),"missing refuge station "+str(l.sites.keys())):return false
	for key in keys:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"way to "+key):return false
		for other in l.sites:
			if key==other or other.begins_with("citizen") or other.begins_with("guard") or other.begins_with("neighbor_") or other=="merchant1":continue
			if not ok(p.distance_to(l.sites[other].pos)>1.85,"site overlap "+str([key,other,p,l.sites[other].pos])):return false
	return true

func papers185(side:int):
	var keys:=Refuge185.SITES
	if not ok(l.saga_site()=="cellar","walk into Stas's cellar"):return
	await venue("cellar")
	if not ok(l.kind=="cellar" and not g.saga.ready(),"no credit for walking into cellar"):return
	if not space185(keys.slice(0,3)):return
	if g.saga.witness.history.get(741)==[31,"city",0]:
		if not ok(Refuge185.stage(g.saga)==2 and l.saga_site()==keys[0] and "VI" in Refuge185.hint(g.saga),"imprint finds family file"):return
		await portable67()
		if not ok(Refuge185.stage(g.saga)==2 and not g.saga.ready(),"file offered after transfer, model still available"):return
	else:
		await station151(keys[0])
		if not ok(not Refuge185.stage(g.saga) and not g.saga.ready(),"empty desk cannot decide outcome"):return
	if side:
		await station151(keys[2])
		for i in 180:frame_inside()
		if not ok(Refuge185.stage(g.saga)==4,"model cannot copy itself"):return
		await station151(keys[0])
		for i in 150:
			if Refuge185.stage(g.saga)==5:break
			frame_inside()
		if not ok(Refuge185.stage(g.saga)==5,"ink first sector at desk "+str(l._pos())):return
		await portable67()
		if not ok(Refuge185.stage(g.saga)==5,"one sweep survives DR34"):return
		await station151(keys[0])
		for i in 150:frame_inside()
		if not ok(Refuge185.stage(g.saga)==6 and not g.saga.ready(),"wait for a mark on the model"):return
		await view159("refuge185-sectors")
		await station151(keys[2])
	else:
		await station151(keys[1])
		await station151(keys[0])
		if not ok(not Refuge185.stage(g.saga) and not g.saga.ready(),"family from IV cannot reunite with VI"):return
		for j in 2:await station151(keys[1])
		await portable67()
		if not ok(Refuge185.stage(g.saga)==2 and not g.saga.ready(),"retain the right file"):return
		await view159("refuge185-family")
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(740)==[31,"cellar",side],"work at Stas's table "+g.notice):return

func sign185(side:int):
	var keys:=Refuge185.SITES
	var point:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(point)<.2,"trace in place"):return
	if l.kind=="cellar":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"stone below the tower"):return
	if not space185(keys.slice(3)):return
	await station151(keys[4])
	if not ok(not Refuge185.stage(g.saga,741) and not g.saga.ready(),"no list before imprint"):return
	if side:
		await station151(keys[5])
		for i in 730:frame_inside()
		if not ok(not Refuge185.stage(g.saga,741) and not g.saga.ready(),"gate fell without a count"):return
		await station151(keys[5])
	else:
		for i in [3,4,3]:await station151(keys[i])
		if not ok(Refuge185.stage(g.saga,741)==1 and not g.saga.ready(),"imprint reads backwards"):return
		for j in 2:await station151(keys[4])
	await portable67()
	if not ok(Refuge185.stage(g.saga,741)==3+side,"record imprint or running gate"):return
	await view159("refuge185-mark"+str(side))
	await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(741)==[31,"city",side],"stone result "+g.notice):return
	point=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(point)<.2,"independent support in place"):return
	if not g.saga.ready():await press("saga_close")

func refuge185(side:int):
	if not ok(l.active and l.kind=="city" and l.region==31 and Refuge185.live(g.saga),"refuge starts in South Castle"):return
	var clue:=1-side if mixed_south() else side
	var first:=mixed_south() or bool(side)
	for trace in [first,not first]:
		if trace:await sign185(clue)
		else:await papers185(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","no old arena"):return
	var due:int=g.town.data.silver+g.saga.silver(185)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==186 and g.town.data.silver==due and l._pos().distance_to(point)<.2,"single reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.answers[185]==side and g.saga.promise(200)==side and g.saga.traces.get(185)==1-clue and g.saga.witness.history.get(741)==[31,"city",clue] and g.saga.witness.history.get(740)==[31,"cellar",side] and not Refuge185.stage(g.saga) and not Refuge185.stage(g.saga,741),"answer for 200 and independent trace after restart"):return
	if l.kind=="city":await venue("cellar")
	await station151(Refuge185.SITES[2 if side else 0])
	if not ok(g.notice==Refuge185.AFTER[side],"revisit the refuge "+g.notice):return
	await venue("exit")
	await station151(Refuge185.SITES[5 if clue else 3])
	if not ok(g.notice==Refuge185.SIGNS[clue] and g.town.data.silver==due and g.saga.current()==186 and not g.saga.ready() and l.kind=="city" and g.page=="","revisit the sixth sign "+g.notice):return
	print("REFUGE185 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
