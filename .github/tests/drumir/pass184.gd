extends "cart183.gd"

const Pass184=preload("res://saga/pass184.gd")

func cart183(side:int):
	await super.cart183(side)
	if failed.is_empty():await pass184(side)

func mine184(side:int):
	var keys:=Pass184.SITES
	await venue("dungeon")
	if not ok(l.under_city and l.kind=="dungeon" and not l.level and not l.sites.has("fit34_work") and l.sites.has_all(keys.slice(0,3)),"gallery below South Castle"):return
	if not l.done("chest"):
		await use130(keys[side])
		if not ok(not Pass184.stage(g.saga) and not g.saga.ready(),"clay still locked"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[0],"chest alone gives no credit"):return
	await use130(keys[2])
	if not ok(not Pass184.stage(g.saga),"unreadable card"):return
	if mixed_south():
		await use130(keys[1-side])
		if not ok(Pass184.stage(g.saga)==(1 if side else 4),"choose the other tool first"):return
	await use130(keys[side])
	await portable67()
	if not ok(l.near(keys[side]) and Pass184.stage(g.saga)==(4 if side else 1),"keep water or lens"):return
	await use130(keys[2])
	if not ok(Pass184.stage(g.saga)==(5 if side else 2),"clay on the table"):return
	if mixed_south():
		fight_inside()
		await venue("down")
		if not ok(l.kind=="dungeon" and l.level==1 and not l.sites.has(keys[0]) and not l.sites.has(keys[1]) and not l.sites.has(keys[2]) and l.saga_site()=="exit","down ignores props "+str([l.level,l.kind,l.saga_site()])):return
		fight_inside()
		await portable67()
		if not ok(l.kind=="dungeon" and l.level==1 and not g.saga.ready() and Pass184.stage(g.saga)==(5 if side else 2),"hold method below"):return
		fight_inside()
		await venue("exit")
		if not ok(l.kind=="dungeon" and not l.level and l.sites.has_all(keys.slice(0,3)) and Pass184.stage(g.saga)==(5 if side else 2) and not g.saga.ready(),"return up"):return
		if not ok(l.done("chest") and l.saga_site()==keys[1 if side else 2],"chest stays open after the lower floor"):return
	if side:
		await use130(keys[1])
		if Pass184.stage(g.saga)==5:
			for j in 210:
				if l.sites[keys[1]].aligned:break
				frame_inside()
			await use130(keys[1])
	else:
		await use130(keys[2])
		if not ok(Pass184.stage(g.saga)==2,"no premature peeling"):return
		for j in 120:frame_inside()
		await use130(keys[2])
	if not ok(Pass184.stage(g.saga)==(6 if side else 3) and not g.saga.ready(),"ray caught or clay removed"):return
	await view159("pass184-mine-"+str(side))
	await use130(keys[2 if side else 0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(736)==[31,"dungeon",side] and not Pass184.stage(g.saga),"restored pass in gallery"):return
	if not side:
		await press("saga_close")
		await venue("exit")

func inn184(side:int):
	var keys:=Pass184.SITES
	await menu_action("guide_saga")
	var spot:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and l._pos().distance_to(spot)<.2 and l.saga_site()=="inn","walk to inn"):return
	await venue("inn")
	if not ok(l.kind=="inn" and l.sites.has_all(keys.slice(3)) and not g.saga.ready(),"inn alone gives no credit"):return
	await station151(keys[5])
	if not ok(not Pass184.stage(g.saga,737),"need mug or charcoal"):return
	if mixed_south():
		await station151(keys[4-side])
		if not ok(Pass184.stage(g.saga,737)==(1 if side else 3),"first tavern choice"):return
	await station151(keys[3+side])
	await portable67()
	if not ok(Pass184.stage(g.saga,737)==(3 if side else 1),"keep mug or charcoal"):return
	await station151(keys[5])
	if not ok(Pass184.stage(g.saga,737)==(4 if side else 2),"use the token"):return
	if side:
		await station151(keys[3])
		if not ok(Pass184.stage(g.saga,737)==5,"paper is held"):return
	await station151(keys[5 if side else 3])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(737)==[31,"inn",side] and not Pass184.stage(g.saga,737),"token resolved"):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and spot.distance_to(l._pos())<.2,"independent decision"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pass184(side:int):
	if not ok(l.active and l.region==31 and l.kind=="city" and g.saga.current()==184 and Pass184.live(g.saga),"start with Stas"):return
	var clue:=1-side if mixed_south() else side
	for trace in [bool(side),not bool(side)]:
		if trace:await inn184(clue)
		else:await mine184(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing,"both tasks ready"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(184)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==185 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==185 and g.saga.traces.get(184)==1-clue and g.saga.witness.history.get(736)==[31,"dungeon",side] and g.saga.witness.history.get(737)==[31,"inn",clue],"both results kept"):return
	if l.kind=="inn":
		await venue("exit")
		await venue("dungeon")
	await use130(Pass184.SITES[2])
	if not ok(g.notice==Pass184.AFTER[side] and g.town.data.silver==due,"return to pass "+g.notice):return
	await venue("exit")
	await venue("inn")
	await station151(Pass184.SITES[5])
	await view159("pass184-token-"+str(side))
	if not ok(g.notice==Pass184.SIGNS[clue] and g.town.data.silver==due and not g.saga.ready(),"return to token "+g.notice):return
	await venue("exit")
	if not ok(l.kind=="city" and l.region==31 and g.saga.active and g.saga.current()==185 and not g.saga.ready(),"leave for the papers"):return
	print("PASS184 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
