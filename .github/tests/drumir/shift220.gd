extends "table220.gd"

func go():
	await start_eight(220,shift220)

func switch220(cmd:String):
	var feet:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await menu_action("guide_saga")
	for k in [cmd,"saga_close"]:await press(k)
	if not ok(l.kind=="city" and l.region==8 and feet.distance_to(l._pos())<.2 and not g.saga.ready() and not g.saga.receipt and g.saga.paid==220 and w.travel_target==null,"switch in place without payment "+cmd):return
	await portable67()
	if not failed.is_empty():return
	ok(l.kind=="city" and feet.distance_to(l._pos())<.2 and g.saga.current()==220 and not g.saga.ready() and g.saga.paid==220 and g.town.data.silver==silver,"DR34 returns to the same square "+cmd)

func shift220(side:int):
	var table:=Table220.SITES
	var promise:=Vow220.SITES
	var due:int=g.town.data.silver+g.saga.silver(220)
	await venue("house")
	await station151(table[1])
	await station151(table[2])
	if not ok(Table220.stage(g.saga)==4 and not g.saga.ready(),"put the bait away before leaving"):return
	await venue("exit")
	await switch220("saga_oath")
	if not failed.is_empty():return
	if not ok(Vow220.live(g.saga) and l.saga_site()==(promise[2] if side else "temple"),"recall the choice at 210"):return
	if side:
		await station151(promise[2])
		steer180(l.sites[promise[2]].pos+Vow220.ANGLES[0])
		await press("nearby")
	else:
		await venue("temple")
		await station151(promise[1])
		await venue("exit")
	var oath_stage:=9 if side else 1
	if not ok(Vow220.stage(g.saga)==oath_stage and not g.saga.ready(),"first letter or unopened bundle"):return
	await switch220("saga_fight")
	if not failed.is_empty():return
	if not ok(l.saga_site()=="house" and Table220.stage(g.saga)==4 and not l.sites.has(promise[0]),"the unfinished oath leaves no camp"):return
	await switch220("saga_trace")
	if not failed.is_empty():return
	await venue("inn")
	await station151(table[5 if side else 4])
	var edge:Vector2=l.sites[table[3]].pos+Vector2(-.78,.55)
	steer180(edge)
	await press("nearby")
	var tea_stage:=5 if side else 2
	if not ok(Table220.stage(g.saga,881)==tea_stage and not g.saga.ready(),"leave a single knot or one cup "+str([l._pos(),edge,l.nearest(),g.notice])):return
	await venue("exit")
	await switch220("saga_trace")
	if not failed.is_empty():return
	if not ok(l.saga_site()=="house" and Table220.stage(g.saga)==4 and Table220.stage(g.saga,881)==tea_stage and Vow220.stage(g.saga)==oath_stage,"all three distinct preparations survive DR34"):return
	for key in [880,881,882]:
		if not ok(not g.saga.witness.history.has(key),"unfinished work earns no result"):return
	if side:
		await switch220("saga_oath")
		if not failed.is_empty():return
		if not ok(l.saga_site()==promise[2] and Vow220.stage(g.saga)==9,"resume at the second letter"):return
		await station151(promise[2])
		if Vow220.stage(g.saga)==9:
			steer180(l.sites[promise[2]].pos+Vow220.ANGLES[1])
			await press("nearby")
		if not ok(Vow220.stage(g.saga)==10 and not g.saga.ready(),"carry the completed sign"):return
		await station151(promise[0])
	else:
		await venue("house")
		if not ok(l.saga_site()==table[1] and Table220.stage(g.saga)==4,"resume at the net"):return
		await station151(table[1])
		steer180(l.sites[table[1]].pos+Vector2.DOWN*1.16)
		if not ok(l.sites[table[1]].aligned and not g.saga.ready(),"raise the net by hand"):return
		await press("nearby")
	var winning:=882 if side else 880
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(winning)==[8,"city" if side else "house",1],"only one path can win"):return
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==221 and s.paid==221 and g.town.data.silver==due and s.used_paths.get(220,-1)==(1 if side else -1) and not s.traces.has(220),"one payment and no credit for unfinished tea"):return
	for key in [880,881,882]:
		if not ok(not s.witness.progress.has(key) and s.witness.history.has(key)==(key==winning),"retire every abandoned route "+str(key)):return
	if l.kind=="house":await venue("exit")
	await venue("inn")
	if not ok(not l.sites.has(table[3]),"no unfinished tea on return"):return
	await venue("exit")
	if side:await station151(promise[0])
	else:
		await venue("house")
		await station151(table[1])
	if not ok(g.notice==(Vow220.AFTER[1] if side else Table220.AFTER[1]) and g.town.data.silver==due,"only the winning result remains on return "+g.notice):return
	print("SHIFT220 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
