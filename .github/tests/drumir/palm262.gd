extends "tanya261.gd"

const Palm262=preload("res://saga/palm262.gd")

func resume262(i:int,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Palm262.SITES[i]
	if not ok(l.region==0 and l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2,"restore the same pane on foot"):return
	ok(l.sites[key].pos.distance_to(p)<.01 and Palm262.stage(g.saga,1048+i)==n and not g.saga.ready() and not g.saga.witness.history.has(1048+i),"preserve only completed moves")

func window262(side:int,p:Vector2):
	var key:String=Palm262.SITES[0]
	var a:Dictionary=l.sites[key]
	steer180(p+Vector2.RIGHT*.56)
	await press("nearby")
	if not ok(not a.step and Palm262.stage(g.saga)==2+side,"do not copy the previous gesture"):return
	if side:
		for dir:Vector2 in [Vector2.LEFT,Vector2.RIGHT]:
			steer180(p+dir*.56)
			for j in 220:
				if a.ready and absf(a.tool.position.x)>.39:break
				frame_inside()
			if not ok(a.ready,"knock opposite Tanya "+str([a.title,a.step,a.age])):return
			await press("nearby")
	else:
		for dir:Vector2 in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]:
			steer180(p+dir*.56)
			if not ok(a.ready,"answer in reverse "+str([a.title,a.step,p,l._pos()])):return
			await press("nearby")
	if not ok(Palm262.stage(g.saga)==4+side and not g.saga.ready(),"the window needs a live reply"):return
	await resume262(0,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not g.saga.ready(),"the latch is still caught"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
		steer180(p+Vector2.RIGHT*.56)
		if not ok(not a.ready,"lowering the hook locks it again"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.RIGHT*.56)
	else:
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not g.saga.ready(),"let Tanya respond first"):return
		steer180(p+Vector2.DOWN*.56)
		for j in 90:frame_inside()
		steer180(p+Vector2.UP*.56)
	if not ok(a.ready,"hear a new answer or open the window "+str([a.title,a.step,a.age])):return
	await view159("palm262-window-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Palm262.result(g.saga,1048)==side,"window changed"):return
	if g.saga.decision<0:await press("saga_close")

func prints262(side:int,p:Vector2):
	var key:String=Palm262.SITES[1]
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		await press("nearby")
		if not ok(a.step==1 and not a.ready and Palm262.stage(g.saga,1049)==3,"one print is insufficient"):return
		steer180(p+Vector2.LEFT*.56)
	else:
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(not g.saga.ready() and not a.ready,"cold hands do not work"):return
		steer180(p+Vector2.RIGHT*.56)
		for j in 95:frame_inside()
		steer180(p+Vector2.LEFT*.56)
	if not ok(a.ready,"transfer warmth or take second print "+str([a.age,a.title])):return
	await press("nearby")
	await resume262(1,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		var target:=Vector2.DOWN if g.saga.answers[261]==1 else Vector2.UP
		steer180(p-target*.56)
		for j in 69:frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and not a.ready,"wrong orientation for this testimony"):return
		steer180(p+target*.56)
		for j in 69:frame_inside()
	else:
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"wait for Tanya before reading"):return
		steer180(p)
		for j in 95:frame_inside()
		steer180(p+Vector2.DOWN*.56)
	if not ok(a.ready,"read the warm signature or find the spiral "+str([a.title,a.age,l._pos(),p])):return
	await view159("palm262-prints-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Palm262.result(g.saga,1049)==side,"home keeps its own proof"):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"report independent of the procedure"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func choose262(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Palm262.SITES[i]
	if trace:
		var feet:Vector2=l._pos()
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and l.kind=="city" and feet.distance_to(l._pos())<.2 and l.saga_site()=="house" and not w.travel_target,"walk to Mira's house yourself"):return
		await venue("house")
	else:
		if not ok(l.kind=="city" and l.saga_site()=="landmark" and not l.sites.has(key),"find the window at the memorial"):return
		await station151("landmark")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and Palm262.stage(g.saga,1048+i)==1-i,"arrival alone is insufficient"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Palm262.stage(g.saga,1048+i)==1,"no default method"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume262(i,p,2+side)
	if not failed.is_empty():return
	if trace:await prints262(side,p)
	else:await window262(side,p)

func pair262(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Palm262.live(g.saga),"begin at the square in Bright City"):return
	var wallet:int=g.town.data.silver
	var tanya:int=g.saga.answers[261]
	for trace in [bool(side),not bool(side)]:
		await choose262(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==262,"neither half pays early"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no repeated rune puzzle"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(262)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==263 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one in-place payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==263 and s.answers[261]==tanya and s.answers[262]==-1 and s.traces.get(262)==1-clue and Palm262.result(s,1048)==side and Palm262.result(s,1049)==clue,"both decisions survive"):return
	if not ok(s.echo(263).contains(Palm262.AFTER[side]) and s.echo(263).contains(Palm262.SIGNS[clue]),"the glass points to Arash"):return
	if l.kind=="city":await venue("house")
	for i in [1,0]:
		if not failed.is_empty():return
		var key:String=Palm262.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"retain the changed pane"):return
		await station151(key)
		if not ok(g.notice==(Palm262.SIGNS[clue] if i else Palm262.AFTER[side]) and s.paid==263 and g.town.data.silver==due and not s.ready(),"no repeat payment on return "+g.notice):return
		await view159("palm262-return-"+str(i)+"-"+str(side))
		if i:await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"walk to the temple yourself"):return
	print("PALM262 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
