extends "import245.gd"

const Vow245=preload("res://saga/vow245.gd")

func go():
	await start_eight(245,path245)

func post245(side:int):
	var room:String=Vow245.ROOMS[side]
	var key:String=Vow245.SITES[1+side]
	var post:String=Vow245.SITES[0]
	await venue("inn")
	await station151(Letter245.SITES[1])
	if not ok(Letter245.stage(g.saga)==1 and g.saga.instructions()==Letter245.hint(g.saga) and not g.saga.ready(),"observe Durin before consulting the post"):return
	await venue("exit")
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow245.live(g.saga) and g.saga.promise(245)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"token or manifest, in place "+str([l.saga_site(),g.saga.promise(245)])):return
	if not ok(g.saga.instructions()==Vow245.hint(g.saga) and Letter245.stage(g.saga)==1,"keep the earlier lead while switching the directions"):return
	if not space185([post]):return
	await station151(post)
	if not ok(not Vow245.stage(g.saga) and not g.saga.ready(),"no letter in the mail yet"):return
	await venue(Vow245.ROOMS[1-side])
	if not ok(not l.sites.has(Vow245.SITES[2-side]) and l.saga_site()=="exit" and not g.saga.ready(),"the other address stays closed"):return
	await venue("exit")
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==key and not Vow245.stage(g.saga) and not g.saga.ready(),"no automatic result "+str([l.kind,l.saga_site(),g.saga.ready(),l.sites.keys()])):return
	if not space185([key]):return
	await station151(key)
	if not ok(Vow245.stage(g.saga)==1+3*side and not g.saga.ready(),"inspect the scale or name plates"):return
	await menu_action("guide_saga")
	for cmd in ["saga_fight","saga_close"]:await press(cmd)
	if not ok(not g.saga.oath and not l.sites.has(key) and not g.saga.ready(),"leave the promise"):return
	await portable67()
	if not failed.is_empty():return
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(l.kind==room and l.saga_site()==key and Vow245.stage(g.saga)==1+3*side,"resume the inspection"):return
	var a:Dictionary=l.sites[key]
	var marks:=Vow245.NOTCHES
	steer180(a.pos+marks[0])
	if not side:
		steer180(a.pos+marks[2])
		for j in 150:frame_inside()
	await press("nearby")
	if not ok(not a.open and Vow245.stage(g.saga)==1+3*side,"wrong address or the weight settled"):return
	steer180(a.pos+marks[0])
	steer180(a.pos+marks[2])
	if not ok(a.open,"reach the second plate or lift the weight "+str([l._pos(),a.pos,a.age,a.title])):return
	await view159("path245-"+room)
	await press("nearby")
	await portable67()
	if not failed.is_empty() or not ok(Vow245.stage(g.saga)==2+3*side and l.saga_site()==key,"save the open lock or lightened pan"):return
	a=l.sites[key]
	if side:
		steer180(a.pos+marks[1])
		steer180(a.pos+marks[0])
		await press("nearby")
		if not ok(not a.open and a.count==2,"the latch must click back"):return
		steer180(a.pos+marks[1])
	else:
		steer180(a.pos)
		await press("nearby")
		if not ok(not a.open and a.age<1.5,"wait for equilibrium"):return
		for j in 105:frame_inside()
	if not ok(a.open and a.part.visible,"address confirmed or scale balanced"):return
	await view159("path245-open"+str(side))
	await press("nearby")
	if not ok(not g.saga.ready() and l.saga_site()=="exit" and Vow245.stage(g.saga)==3+3*side,"carry the letter across town"):return
	await venue("exit")
	await portable67()
	if not failed.is_empty() or not ok(l.saga_site()==post and l.kind=="city" and not g.saga.ready(),"post after DR34"):return
	await station151(post)
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(982)==[35,"city",side],"the original reaches Durin"):return

func path245(side:int):
	var clue:=1-side
	var future:int=g.saga.promise(246)
	for trace in [bool(side),not bool(side)]:
		if trace:await alphabet245(clue)
		else:await post245(side)
		if not failed.is_empty():return
	if not ok(g.saga.oath and not g.saga.tracing and g.saga.ready() and g.saga.encounter()[0]=="read","the trace preserves the promise"):return
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(245)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==246 and g.saga.used_paths.get(245)==side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"pay once for returning the original"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==246 and s.paid==246 and s.used_paths.get(245)==side and Vow245.result(s)==side and not s.witness.history.has(980) and not s.witness.progress.has(980) and s.promise(246)==future,"only the winning route survives"):return
	if not ok(s.traces.get(245)==1-clue and Letter245.result(s,981)==clue and not s.witness.progress.has(982),"independent support"):return
	if not ok(s.echo(246).contains(Vow245.AFTER[side]) and s.echo(246).contains(Letter245.SIGNS[clue]),"both signs reach the forge "+s.echo(246)):return
	await venue(Vow245.ROOMS[side])
	await station151(Vow245.SITES[side+1])
	if not ok(g.notice==Vow245.AFTER[side] and not s.ready() and g.town.data.silver==due,"no second payment at the source"):return
	await venue("exit")
	await station151(Vow245.SITES[0])
	if not ok(l.region==35 and l.kind=="city" and not s.ready() and g.town.data.silver==due and g.notice==Vow245.AFTER[side],"the post remembers "+g.notice):return
	await view159("path245-post"+str(side))
	print("PATH245 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
