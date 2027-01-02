extends "fairy249.gd"

const Bloom250=preload("res://saga/bloom250.gd")

func pour250(index:int):
	var a:Dictionary=l.sites[Bloom250.SITES[0]]
	var p:Vector2=a.pos
	steer180(p+Bloom250.OFFSETS[index])
	await press("nearby")
	if not ok(a.cup==Bloom250.CUPS[index] and not a.ready and a.tool.visible,"lift the right bowl "+str([a.title,l._pos(),p,index,g.notice])):return
	steer180(p+Bloom250.ROOT)
	if not ok(a.ready and not g.saga.ready(),"carry water to the stem"):return
	await press("nearby")

func flower250(side:int):
	var key:String=Bloom250.SITES[0]
	if not ok(l.kind=="city" and l.saga_site()=="dungeon" and not g.saga.tracing,"walk down to the roots"):return
	await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and Bloom250.room(l)==1000 and l.saga_site()==key and not g.saga.main_count,"entering alone does not water the flower"):return
	await use130(key)
	if not ok(Bloom250.stage(g.saga)==1 and not g.saga.ready(),"inspect three bowls"):return
	var p:Vector2=l.sites[key].pos
	steer180(p+Bloom250.ROOT)
	await press("nearby")
	if not ok(Bloom250.stage(g.saga)==1 and not l.sites[key].cup,"no empty pour"):return
	await pour250(2)
	if not failed.is_empty():return
	await pour250(2 if side else 1)
	if not failed.is_empty():return
	if side:
		if not ok(Bloom250.stage(g.saga)==1 and not g.saga.ready(),"ten drops flood the roots and release the drain"):return
	else:
		if not ok(Bloom250.stage(g.saga)==8 and Bloom250.hint(g.saga).contains("слив"),"recoverable eight drops"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Bloom250.stage(g.saga)==8 and l.sites[key].pos.distance_to(p)<.01,"recover under the open arch"):return
		steer180(p)
		await press("nearby")
		if not ok(Bloom250.stage(g.saga)==1 and not g.saga.ready(),"manual drain"):return
	for j in 3:
		if j==2:await view159("bloom250-pour"+str(side))
		await pour250(1 if side else 2 if j==2 else 0)
		if not failed.is_empty():return
		if j<2:
			var filled:int=(j+1)*(2+side)
			if not ok(Bloom250.stage(g.saga)==filled and not g.saga.ready(),"keep partial water"):return
			await portable67()
			if not failed.is_empty():return
			if not ok(Bloom250.stage(g.saga)==filled and not l.sites[key].cup and l.saga_site()==key and l.sites[key].pos.distance_to(p)<.01,"same root and water after transfer"):return
	if not ok(g.page=="saga" and g.saga.ready() and Bloom250.result(g.saga,1000)==side,"exactly nine drops and a flowering plant"):return
	if g.saga.decision<0:await press("saga_close")

func dew250(clue:int):
	var key:String=Bloom250.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target,"select the temple without travelling"):return
	if l.kind=="dungeon":
		if not ok(l.saga_site()=="exit","leave the roots on foot"):return
		await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="temple","temple on the surface"):return
	await venue("temple")
	if not failed.is_empty() or not space185([key]):return
	if not ok(Bloom250.room(l)==1001 and l.saga_site()==key and not g.saga.trace_count,"entering the temple alone does not catch water"):return
	await station151(key)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	steer180(p+Vector2.RIGHT*.54)
	await press("nearby")
	if not ok(Bloom250.stage(g.saga,1001)==1,"stand under the nozzle"):return
	steer180(p)
	for j in 150:
		if a.ready:break
		frame_inside()
	if not ok(a.ready and not g.saga.ready(),"catch the drop in flight"):return
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Bloom250.stage(g.saga,1001)==2 and l.sites[key].pos.distance_to(p)<.01,"keep the dew"):return
	steer180(p+Vector2.RIGHT*(.54 if clue else -.54))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	a=l.sites[key]
	if not ok(Bloom250.stage(g.saga,1001)==3+clue and not g.saga.ready(),"keep leaf or stone"):return
	if clue:
		steer180(p+Vector2.LEFT*.54)
		await press("nearby")
		if not ok(not g.saga.ready(),"no imprint without soaking"):return
		steer180(p+Vector2.RIGHT*.54)
		for j in 94:frame_inside()
		steer180(p+Vector2.LEFT*.54)
	else:
		steer180(p)
		await press("nearby")
		if not ok(not g.saga.ready(),"open leaf spills the drop"):return
		for point in [Vector2.DOWN,Vector2.UP,Vector2.ZERO]:steer180(p+point*.54)
	if not ok(a.ready,"finish the tenth drop "+str([g.notice,a.title,l._pos(),p])):return
	await view159("bloom250-dew"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Bloom250.result(g.saga,1001)==clue,"save the water separately from the flower"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of the tenth drop"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair250(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Bloom250.live(g.saga),"return to the temple square"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await dew250(clue)
		else:await flower250(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no arithmetic panel"):return
	var due:int=g.town.data.silver+g.saga.silver(250)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==251 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"report where the last task ended"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==251 and s.answers[250]==-1 and s.traces.get(250)==1-clue and Bloom250.result(s,1000)==side and Bloom250.result(s,1001)==clue,"keep both outcomes"):return
	if not ok(s.echo(251).contains(Bloom250.AFTER[side]) and s.echo(251).contains(Bloom250.SIGNS[clue]),"both outcomes point to the Citadel"):return
	await venue("exit")
	for i in 2:
		await venue("dungeon" if not i else "temple")
		if not failed.is_empty():return
		var key:String=Bloom250.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"keep permanent evidence"):return
		if i:await station151(key)
		else:await use130(key)
		if not ok(g.notice==(Bloom250.SIGNS[clue] if i else Bloom250.AFTER[side]) and s.paid==251 and g.town.data.silver==due and not s.ready(),"no second payment "+str([key,g.notice])):return
		await view159("bloom250-return"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.region==35 and l.kind=="city" and not w.travel_target,"no automatic journey to 34"):return
	print("BLOOM250 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
