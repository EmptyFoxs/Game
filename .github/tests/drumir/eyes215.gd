extends "vessel214.gd"

const Eyes215=preload("res://saga/eyes215.gd")

func roots215(side:int):
	var keys:=Eyes215.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="dungeon","no transfer to the roots"):return
	await venue("dungeon")
	if not ok(l.under_city and Eyes215.room(l) and l.sites.has_all(keys.slice(3)) and not l.sites.has("fit34_work"),"roots at first grille "+str(l.sites.keys())):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","grille first"):return
		await use130(keys[3])
		if not ok(not Eyes215.stage(g.saga,861),"no work behind the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[3],"the grille alone does not free the root"):return
	await use130(keys[4])
	if not ok(not Eyes215.stage(g.saga,861),"inspect the roots before opening the well"):return
	await use130(keys[3])
	await use130(keys[5 if side else 4])
	if not ok(Eyes215.stage(g.saga,861)==(4 if side else 2) and not g.saga.ready(),"redirect the gutter or take the crowbar"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and Eyes215.stage(g.saga,861)==(4 if side else 2) and l.saga_site()==keys[4 if side else 3],"preserve the chosen tool under the city "+str([l.done("secret"),Eyes215.stage(g.saga,861),l.saga_site()])):return
	if side:
		await use130(keys[5])
		if not ok(Eyes215.stage(g.saga,861)==4 and not g.saga.ready(),"dry channel alone cannot wash the clay away"):return
		await view159("eyes215-drain")
		await use130(keys[4])
	else:
		await use130(keys[3])
		if not ok(Eyes215.stage(g.saga,861)==3 and not g.saga.ready(),"insert the lever"):return
		var p:Vector2=l.sites[keys[3]].pos
		steer180(p-Vector2.RIGHT*.48)
		await press("nearby")
		if not ok(Eyes215.stage(g.saga,861)==3 and not g.saga.ready(),"wrong end cannot lever the slab"):return
		steer180(p+Vector2.RIGHT*.48)
		if not ok(l.sites[keys[3]].landed and l.nearest()==keys[3],"stand on the bronze end "+str([p,l._pos(),l.nearest()])):return
		await view159("eyes215-lever")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(861)==[16,"dungeon",side],"root released "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing and l._pos().distance_to(here)<.2,"separate help at the roots"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func branches215(side:int):
	var keys:=Eyes215.SITES
	if not ok(l.kind=="city" and l.saga_site()==keys[0],"start by the World Tree "+l.saga_site()):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[2])
	if not ok(not Eyes215.stage(g.saga),"no feather without observing the birds"):return
	if side:
		await station151(keys[1])
		if not ok(Eyes215.stage(g.saga)==3 and not g.saga.ready(),"collect grain before approaching the tree"):return
	await station151(keys[0])
	if not ok(Eyes215.stage(g.saga)==(4 if side else 1) and not g.saga.ready(),"set out grain or watch the first bird"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Eyes215.stage(g.saga)==(4 if side else 1) and l.saga_site()==keys[0],"resume at the tree without awarding a feather"):return
	var tree:Dictionary=l.sites[keys[0]]
	var p:Vector2=tree.pos
	if side:
		steer180(p+Vector2.RIGHT*1.05)
		for i in 30:frame_inside()
		steer180(p)
		for i in 115:frame_inside()
		await press("nearby")
		if not ok(is_zero_approx(tree.age) and not g.saga.ready(),"moving close scares the hungry bird"):return
		steer180(p+Vector2.RIGHT*1.05)
		for i in 109:frame_inside()
		if not ok(tree.landed and tree.birds[0].position.y<.5 and not g.saga.ready(),"bird lands at the grain "+str([p,l._pos(),tree.age])):return
		await view159("eyes215-grain")
		await press("nearby")
	else:
		steer180(p+Vector2(-.66,.96))
		for i in 240:
			if tree.age>1.84:break
			frame_inside()
		await press("nearby")
		if not ok(Eyes215.stage(g.saga)==1 and not g.saga.ready(),"do not follow the delayed shadow"):return
		for i in 245:
			if tree.landed:break
			frame_inside()
		if not ok(tree.landed and tree.birds[0].position.y>2. and tree.birds[1].position.y<1.5,"only the first bird is in flight"):return
		await view159("eyes215-shadow")
		await press("nearby")
		if not ok(Eyes215.stage(g.saga)==2 and not g.saga.ready() and l.saga_site()==keys[2],"take the feather to the perch"):return
		await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(860)==[16,"city",side],"two observations "+str([g.page,g.notice,l.nearest()])):return

func eyes215(side:int):
	await pair215(side,side)

func pair215(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==16 and Eyes215.live(g.saga),"start above the roots "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await roots215(clue)
		else:await branches215(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical result replaces the bird quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(215)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==216 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==216 and g.saga.answers[215]==-1 and g.saga.traces.get(215)==1-clue and Eyes215.result(g.saga,860)==side and Eyes215.result(g.saga,861)==clue,"bird, root and help survive DR34"):return
	var keys:=Eyes215.SITES
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Eyes215.room(l),"no second grille"):return
	await use130(keys[3])
	if not ok(g.notice==Eyes215.SIGNS[clue] and g.town.data.silver==due,"the root remembers "+g.notice):return
	await view159("eyes215-root"+str(clue))
	await venue("exit")
	await station151(keys[0])
	if not ok(g.notice==Eyes215.AFTER[side] and l.sites[keys[0]].birds[0].visible==bool(side) and g.town.data.silver==due and g.saga.paid==216,"nest or golden footprints, no second payment "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-.85,1.4))
	await view159("eyes215-return"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==16 and g.saga.current()==216 and not g.saga.ready(),"leave on foot for the next task"):return
	print("EYES215 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
