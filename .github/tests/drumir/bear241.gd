extends "cage240.gd"

const Bear241=preload("res://saga/bear241.gd")

func bear241(side:int):
	await pair241(side,side)

func moss241(clue:int):
	var key:String=Bear241.SITES[2]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()==key and l._pos().distance_to(feet)<.2 and not g.saga.ready(),"look for moss on foot "+str([g.saga.tracing,l.saga_site(),g.saga.ready()])):return
	if not space185([key]):return
	await station151(key)
	if not ok(Bear241.stage(g.saga,965)==1 and not g.saga.ready(),"inspect the moss before sampling"):return
	var offset:=Vector2.RIGHT*.61 if clue else Vector2.LEFT*.61
	steer180(l.sites[key].pos-offset)
	await press("nearby")
	if not ok(Bear241.stage(g.saga,965)==3-clue,"other tool available"):return
	steer180(l.sites[key].pos+offset)
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Bear241.stage(g.saga,965)==2+clue and l.saga_site()==key and not g.saga.ready(),"restore the tool choice"):return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.RIGHT*.62)
		if not ok(not a.ready and not a.count,"the comb slips out of the crack"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
		if not ok(a.ready and a.part.position.z>.31,"draw the comb straight back "+str([a.count,l._pos(),p])):return
	else:
		steer180(p+offset)
		for j in 22:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the moss is still dry"):return
		steer180(p)
		if not ok(not a.age,"water drains away"):return
		steer180(p+offset)
		for j in 140:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.part.scale.x>2.,"moss soaked through"):return
	await view159("bear241-moss"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(965)==[34,"city",clue],"gather at the wall "+str([g.page,g.notice,g.saga.ready(),l.nearest()])):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and feet.distance_to(l._pos())<.2,"independent support, no jump"):return
	if not g.saga.ready():await press("saga_close")

func den241(side:int):
	var keys:=Bear241.SITES
	if not ok(l.saga_site()=="companion" and l.visitor=="Гумунгус" and l.sites.companion.node.who=="Гумунгус","the red bear is waiting "+str([l.saga_site(),l.visitor,l.sites.keys()])):return
	if not space185(keys.slice(0,2)):return
	await station151(keys[side])
	if not ok(not Bear241.stage(g.saga) and not g.saga.ready(),"no memory before touching the bear"):return
	await station151("companion")
	if not ok(Bear241.stage(g.saga)==1 and not g.saga.ready() and g.page=="","looking at the bear is not enough "+str([Bear241.stage(g.saga),g.saga.ready(),g.page])):return
	await station151(keys[1-side])
	if not ok(Bear241.stage(g.saga)==3-side,"both choices available"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Bear241.stage(g.saga)==2+side and not g.saga.ready() and l.sites[keys[1]].person.who=="Лаит","remember the chosen route"):return
	var a:Dictionary=l.sites[keys[side]]
	if side:
		await station151("companion")
		if not ok(not a.ready and not g.saga.ready(),"the wind blows the wrong way"):return
		steer180(l.sites.companion.pos+Vector2.DOWN*.36)
		for j in 245:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.part.rotation.x<-.28 and l.nearest()=="companion","scent reaches the bear "+str([a.age,a.part.rotation.x,l.nearest()])):return
		await view159("bear241-sleeve")
		await press("nearby")
	else:
		var p:Vector2=a.pos
		steer180(p+Bear241.PAWS[2])
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"skip no paw prints"):return
		for step in Bear241.PAWS:steer180(p+step)
		if not ok(a.ready and a.count==3 and a.part.position.x>.6,"trace the paw prints "+str([a.count,p,l._pos()])):return
		await view159("bear241-honey")
		await press("nearby")
		if not ok(Bear241.stage(g.saga)==4 and l.saga_site()=="companion" and not g.saga.ready(),"call the bear after marking the trail"):return
		await portable67()
		if not failed.is_empty():return
		await station151("companion")
		if not ok(Bear241.stage(g.saga)==4 and not g.saga.ready() and l.saga_site()==keys[0],"the bear needs to follow the hero"):return
		var origin:Vector2=l.sites.companion.pos
		await station151(keys[0])
		if not failed.is_empty():return
		a=l.sites[keys[0]]
		for j in 700:
			if a.ready:break
			var was:Vector2=l.sites.companion.pos
			frame_inside()
			if not ok(was.distance_to(l.sites.companion.pos)<.16 and l.clear_path(was,l.sites.companion.pos,.18),"bear cannot jump or cross walls"):return
		if not ok(a.ready and origin.distance_to(l.sites.companion.pos)>1.9 and l.sites.companion.pos.distance_to(a.pos)<.37,"bear reaches the honey by walking "+str([origin,l.sites.companion.pos,a.pos])):return
		await view159("bear241-bear")
		if not g.saga.ready():await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(964)==[34,"city",side],"recognition "+str([g.page,g.notice,g.saga.ready(),l.nearest()])):return

func pair241(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Bear241.live(g.saga),"start at Citadel "+str([l.kind,l.region,g.saga.current()])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await moss241(clue)
		else:await den241(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the route decides the vow"):return
	var due:int=g.town.data.silver+g.saga.silver(241)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==242 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"reward once in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==242 and s.answers[241]==side and s.traces.get(241)==1-clue and Bear241.result(s,964)==side and Bear241.result(s,965)==clue,"independent evidence and support"):return
	if not ok(s.echo(242).contains(Bear241.AFTER[side]) and s.echo(242).contains(Bear241.SIGNS[clue]),"both memories in journal"):return
	await station151(Bear241.SITES[2])
	if not ok(g.notice==Bear241.SIGNS[clue] and not l.sites.has(Bear241.SITES[1-side]),"the wall remembers "+g.notice):return
	await station151(Bear241.SITES[side])
	if not ok(g.notice==Bear241.AFTER[side] and g.town.data.silver==due and s.paid==242 and not s.ready() and w.travel_target==null,"one reward and no travel "+g.notice):return
	await view159("bear241-return"+str(side))
	print("BEAR241 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
