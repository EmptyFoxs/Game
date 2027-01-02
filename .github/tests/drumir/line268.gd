extends "nut267.gd"

const Line268=preload("res://saga/line268.gd")

func resume268(i:int,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Line268.SITES[i]
	if not ok(l.region==0 and l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2,"restore the same station on foot"):return
	ok(l.sites[key].pos.distance_to(p)<.01 and Line268.stage(g.saga,1072+i)==n and not g.saga.ready() and not g.saga.witness.history.has(1072+i),"preserve only completed moves")

func door268(side:int,p:Vector2):
	var key:String=Line268.SITES[0]
	var a:Dictionary=l.sites[key]
	var axis:=Vector2.UP if side else Vector2.RIGHT*Line268.weak(g.saga)
	steer180(p+axis.orthogonal()*.58)
	steer180(p-axis*.58)
	await press("nearby")
	if not ok(not a.ready and Line268.stage(g.saga)==2+side,"start at the warm end or behind the door"):return
	steer180(p+axis*.58)
	steer180(p)
	steer180(p-axis*.58)
	if not ok(a.ready and a.step==2,"pull the thread or brace the door "+str([a.title,a.step,p,l._pos()])):return
	await press("nearby")
	await resume268(0,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p)
	for j in 100:frame_inside()
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"the entrance is blocked or the thread is too loose"):return
	if side:
		steer180(p+Vector2.LEFT*.58)
		for j in 100:frame_inside()
		if not ok(a.step and a.tool.position.z>.1 and a.helper.position.z>-.1 and not a.ready,"neighbours carry the horn inside"):return
		steer180(p)
	else:
		steer180(p+Vector2.DOWN*.59)
		for j in 75:frame_inside()
	if not ok(a.ready,"complete the connection "+str([a.title,a.age,p,l._pos()])):return
	await view159("line268-door-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Line268.result(g.saga,1072)==side,"Lait can speak through the glass or horn"):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func pulses268(side:int,p:Vector2):
	var key:String=Line268.SITES[1]
	var a:Dictionary=l.sites[key]
	var weak_end:=Vector2.RIGHT*Line268.weak(g.saga)
	steer180(p-weak_end*.58)
	await press("nearby")
	if not ok(not a.ready and Line268.stage(g.saga,1073)==2+side,"neither pulse can be copied at the strong end"):return
	steer180(p+(Vector2.UP if side else weak_end)*.58)
	for j in 170:
		if a.ready and (not side or absf(a.tool.position.y-a.twin.position.y)<.09):break
		frame_inside()
	if not ok(a.ready,"catch the missing heartbeat or link the beads "+str([a.title,a.age,p,l._pos()])):return
	await press("nearby")
	await resume268(1,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"support must continue"):return
	if side:
		steer180(p+weak_end*.56)
		for j in 54:frame_inside()
		if not ok(a.age*weak_end.x>.58 and not a.ready,"staying on the weak end splits the beats"):return
		steer180(p-weak_end*.56)
		for j in 96:
			if a.age*weak_end.x<=.05:break
			frame_inside()
		steer180(p)
	else:
		steer180(p+Vector2.DOWN*.64)
		for j in 68:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"one beat is not enough"):return
		for j in 68:frame_inside()
	if not ok(a.ready,"match the beats or release the string "+str([a.title,a.age,p,l._pos()])):return
	await view159("line268-pulses-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Line268.result(g.saga,1073)==side,"Mira recognises the beat"):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"report independent of procedure"):return
	if not g.saga.ready():await press("saga_close")

func choose268(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Line268.SITES[i]
	if trace:
		var feet:Vector2=l._pos()
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and l.kind=="city" and feet.distance_to(l._pos())<.2 and l.saga_site()=="companion" and l.visitor=="Мира" and not w.travel_target,"ask Mira on the square "+str([l.visitor,l.saga_site()])):return
		await station151("companion")
	else:
		if not ok(l.kind=="city" and l.saga_site()=="house" and not l.sites.has(key),"go to the house on foot"):return
		await venue("house")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and Line268.stage(g.saga,1072+i)==i,"arrival alone is insufficient"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Line268.stage(g.saga,1072+i)==1,"no default method"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume268(i,p,2+side)
	if not failed.is_empty():return
	if trace:await pulses268(side,p)
	else:await door268(side,p)

func pair268(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Line268.live(g.saga),"begin at the square in Bright City"):return
	var wallet:int=g.town.data.silver
	var shell:=Line268.result(g.saga,1069)
	for trace in [bool(side),not bool(side)]:
		await choose268(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==268,"neither half pays early"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no repeated rune puzzle"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(268)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==269 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one in-place payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==269 and Line268.result(s,1069)==shell and s.answers[268]==-1 and s.traces.get(268)==1-clue and Line268.result(s,1072)==side and Line268.result(s,1073)==clue,"both decisions survive"):return
	if not ok(s.echo(269).contains(Line268.AFTER[side]) and s.echo(269).contains(Line268.SIGNS[clue]),"both consequences reach the last token"):return
	if l.kind=="city":await venue("house")
	for i in [0,1]:
		if not failed.is_empty():return
		var key:String=Line268.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"retain the changed pane"):return
		await station151(key)
		if not ok(g.notice==(Line268.SIGNS[clue] if i else Line268.AFTER[side]) and s.paid==269 and g.town.data.silver==due and not s.ready(),"no repeat payment on return "+g.notice):return
		await view159("line268-return-"+str(i)+"-"+str(side))
		if not i:await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"walk to the final meeting yourself"):return
	print("LINE268 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
