extends "net266.gd"

const Nut267=preload("res://saga/nut267.gd")

func restore267(i:int,n:int,p:Vector2):
	var key:String=Nut267.SITES[i]
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var venue_name:String=Nut267.ROOMS[g.saga.promise(267)] if i==2 else "temple" if i else "dungeon"
	if not ok(l.region==0 and l.kind==venue_name and l.sites.has(key) and l.saga_site()==key and not g.saga.ready(),"same work after return "+str([l.kind,key,l.saga_site()])):return
	if not ok(Nut267.stage(g.saga,1068+i)==n and not g.saga.witness.history.has(1068+i) and g.saga.paid==267,"no credit for choosing a tool"):return
	ok(l._pos().distance_to(feet)<.2 and l.sites[key].pos.distance_to(p)<.01,"restore hands and workbench "+str([feet,l._pos(),p,l.sites[key].pos]))

func hold267(a:Dictionary,ready:bool):
	for j in 280:
		if a.ready==ready:break
		frame_inside()

func opposite267(a:Dictionary,p:Vector2,side:int):
	var start:=Vector2.RIGHT*(.53 if side else -.53)
	steer180(p+start)
	await press("nearby")
	await press("nearby")
	if not ok(a.step and not a.ready and not g.saga.ready(),"the same brother or peg twice does not count"):return
	steer180(p-start)

func roots267(side:int,p:Vector2):
	var key:String=Nut267.SITES[0]
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Nut267.CHANNEL[-1])
		await press("nearby")
		if not ok(not a.ready and Nut267.stage(g.saga)==3,"the well needs a channel first"):return
		for q in Nut267.CHANNEL:steer180(p+q)
	else:
		await opposite267(a,p,side)
	if not ok(a.ready,"fit net or sap channel "+str([a.step,a.title,l._pos()-p])):return
	await press("nearby")
	await restore267(0,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.DOWN*.53)
		for j in 84:frame_inside()
		if not ok(a.step==1,"fill the mould"):return
		steer180(p+Vector2.RIGHT*.53)
		for j in 123:frame_inside()
		steer180(p)
		await press("nearby")
		if not ok(not a.step and not g.saga.ready(),"hardened sap cannot take an impression"):return
		steer180(p+Vector2.DOWN*.53)
		for j in 84:frame_inside()
		steer180(p)
	else:
		steer180(p+Vector2.LEFT*.53)
		hold267(a,false)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"missed the bounce"):return
		hold267(a,true)
	if not ok(a.ready,"catch the nut "+str([a.age,a.step,a.title])):return
	await view159("nut267-roots-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Nut267.result(g.saga)==side,"save the prophecy "+str([g.page,g.notice,g.saga.goal()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func shell267(side:int,p:Vector2):
	var key:String=Nut267.SITES[1]
	var a:Dictionary=l.sites[key]
	var late:=1 if Nut267.result(g.saga,1064)!=1 else -1
	if side:
		steer180(p+Vector2.LEFT*.53*late)
		for j in 110:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Nut267.stage(g.saga,1069)==3,"first echo is false"):return
		steer180(p+Vector2.RIGHT*.53*late)
		hold267(a,true)
	else:
		steer180(p+Vector2.LEFT*.53)
		for j in 190:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Nut267.stage(g.saga,1069)==2,"overheated shell"):return
		steer180(p)
		for j in 125:frame_inside()
		steer180(p+Vector2.LEFT*.53)
		hold267(a,true)
	if not ok(a.ready,"pick delayed answer or warm shell "+str([a.age,a.step,a.title])):return
	await press("nearby")
	await restore267(1,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.53*late)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"do not silence the true voice"):return
		steer180(p+Vector2.LEFT*.53*late)
		hold267(a,true)
	else:
		steer180(p+Nut267.COALS[0])
		steer180(p+Nut267.COALS[1])
		if not ok(a.step==2,"two live coals"):return
		steer180(p)
		await press("nearby")
		if not ok(not a.step and not g.saga.ready(),"water quenches the shell"):return
		for q in Nut267.COALS:steer180(p+q)
	if not ok(a.ready,"send warmth or suppress false report "+str([a.step,a.age,a.title,l._pos()-p])):return
	await view159("nut267-shell-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Nut267.result(g.saga,1069)==side,"physical clue at temple "+str([g.page,g.notice,g.saga.goal()])):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"choose what to report"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func choose267(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Nut267.SITES[i]
	var destination:="temple" if trace else "dungeon"
	if trace:
		var feet:Vector2=l._pos()
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target,"no travel on journal switch"):return
	if not ok(l.kind=="city" and l.saga_site()==destination,"choose route from city "+l.saga_site()):return
	await venue(destination)
	if not failed.is_empty() or not space185([key]):return
	if not ok(not g.saga.ready() and l.kind==destination and not l.sites.has("fit34_work"),"no old panel or arrival credit"):return
	if trace:await station151(key)
	else:
		if not ok(l.under_city and not l.level,"first real floor"):return
		if not l.done("chest"):
			await use130(key)
			if not ok(l.saga_site()=="chest" and not Nut267.stage(g.saga) and not g.saga.ready(),"chest still closed"):return
			await use130("chest")
		if not ok(l.done("chest") and l.saga_site()==key and not g.saga.ready(),"opening chest gives no credit"):return
		await use130(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Nut267.stage(g.saga,1068+i)==1 and not g.saga.ready(),"no default repair method"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await restore267(i,2+side,p)
	if not failed.is_empty():return
	if trace:await shell267(side,p)
	else:await roots267(side,p)

func promise267(choice:int):
	var key:String=Nut267.SITES[2]
	var room:String=Nut267.ROOMS[choice]
	await select260("saga_oath")
	if not ok(g.saga.oath and l.saga_site()==room,"follow the decision in chapter 264"):return
	await venue(Nut267.ROOMS[1-choice])
	if not ok(l.saga_site()=="exit" and not l.sites.has(key) and not g.saga.ready(),"a different witness cannot use the old signature"):return
	await venue("exit")
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and not g.saga.oath_count,"meet the keeper in person"):return
	await station151(key)
	if not ok(Nut267.stage(g.saga,1070)==1+2*choice,"the prophecy is still hidden"):return
	var p:Vector2=l.sites[key].pos
	await select260("saga_fight")
	if not ok(not l.sites.has(key) and l.saga_site()=="exit","leaving the oath restores the underground route"):return
	await portable67()
	await select260("saga_oath")
	await restore267(2,1+2*choice,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	steer180(p+Vector2.DOWN*.54)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"wrong side of plank or sentry"):return
	if choice:
		steer180(p)
		hold267(a,true)
	else:
		steer180(p+Vector2.UP*.54)
		for j in 79:frame_inside()
	if not ok(a.ready,"lever plank or speak during pause "+str([a.step,l._pos()-p])):return
	await press("nearby")
	await restore267(2,2+2*choice,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if choice:
		await opposite267(a,p,choice)
	else:
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"find the raised end first"):return
		for q in [Vector2.DOWN,Vector2.ZERO,Vector2.UP]:steer180(p+q*.54)
	if not ok(a.ready,"answer for both or draw out the prophecy"):return
	await view159("nut267-pledge-"+str(choice))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1070)==[0,room,choice],"the witness still remembers "+str([g.page,g.notice])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func pair267(side:int,clue:int,pledged:=false):
	if not ok(l.kind=="city" and l.region==0 and Nut267.live(g.saga),"begin at the square"):return
	var mark:int=g.saga.promise(267)
	if pledged and not ok(mark in [0,1],"a previous deed is needed for this route"):return
	for trace in [bool(side),not bool(side)]:
		if pledged and not trace:await promise267(mark)
		else:await choose267(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(g.saga.paid==267,"no premature payment"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","read the old prophecy"):return
	var due:int=g.town.data.silver+g.saga.silver(267)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==268 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==268 and s.active and s.paid==268 and s.traces.get(267)==1-clue and feet.distance_to(l._pos())<.2 and not w.travel_target,"payment and address survive reload"):return
	var line:String=Nut267.WATCH[mark] if pledged else Nut267.AFTER[side]
	if not ok(s.used_paths.get(267,-1)==(mark if pledged else -1) and not s.witness.history.has(1068 if pledged else 1070),"only one route was completed"):return
	if not ok(s.echo(268).contains(line) and s.echo(268).contains(Nut267.SIGNS[clue]),"both messages retained"):return
	await venue("exit")
	for i in [2 if pledged else 0,1]:
		var key:String=Nut267.SITES[i]
		await venue(Nut267.ROOMS[mark] if i==2 else "temple" if i else "dungeon")
		if not failed.is_empty() or not space185([key]):return
		if not ok(not l.sites[key].has("tool"),"finished station is now evidence"):return
		if i:await station151(key)
		else:await use130(key)
		if not ok(g.notice==(Nut267.SIGNS[clue] if i==1 else line) and s.paid==268 and g.town.data.silver==due and not s.ready(),"no new reward on return "+g.notice):return
		await view159("nut267-return-"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"return to Mira on foot"):return
	print("NUT267 ",side,"/",clue," pledge ",pledged," via ",mark," ",taps," taps ",reloads," DR34 ",local_steps," steps")
