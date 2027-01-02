extends "ash263.gd"

const Gear264=preload("res://saga/gear264.gd")

func restore264(i:int,n:int,p:Vector2):
	var key:String=Gear264.SITES[i]
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var venue_name:String=Gear264.ROOMS[g.saga.promise(264)] if i==2 else "castle" if i else "dungeon"
	if not ok(l.region==0 and l.kind==venue_name and l.sites.has(key) and l.saga_site()==key and not g.saga.ready(),"same work after return "+str([l.kind,key,l.saga_site()])):return
	if not ok(Gear264.stage(g.saga,1056+i)==n and not g.saga.witness.history.has(1056+i) and g.saga.paid==264,"no credit for choosing a tool"):return
	ok(l._pos().distance_to(feet)<.2 and l.sites[key].pos.distance_to(p)<.01,"restore hands and workbench "+str([feet,l._pos(),p,l.sites[key].pos]))

func shaft264(side:int,p:Vector2):
	var key:String=Gear264.SITES[0]
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Gear264.LOOP[0])
		steer180(p+Gear264.LOOP[1])
		if not ok(a.step==2,"two brackets hold the bypass"):return
		steer180(p)
		await press("nearby")
		if not ok(not a.step and Gear264.stage(g.saga)==3,"the rotor tears the pipe"):return
		for bracket in Gear264.LOOP:steer180(p+bracket)
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 220:
			if not a.ready:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and Gear264.stage(g.saga)==2,"teeth block the nozzle"):return
		for j in 220:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"oil between teeth or clamp pipe "+str([a.step,a.title,l._pos()-p])):return
	await view159("gear264-rotor-"+str(side))
	await press("nearby")
	await restore264(0,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.56)
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(a.step==2 and not a.ready and Gear264.stage(g.saga)==5,"pump has not primed yet"):return
		steer180(p+Vector2.RIGHT*.56)
		steer180(p+Vector2.LEFT*.56)
	else:
		steer180(p)
		steer180(p+Vector2.UP*.56)
		for j in 42:frame_inside()
		await press("nearby")
		if not ok(a.age>.4 and not a.ready and Gear264.stage(g.saga)==4,"hold clutch until oil reaches the shaft"):return
		steer180(p)
		for j in 52:frame_inside()
		if not ok(a.age==.0,"clutch release drains the chamber"):return
		steer180(p+Vector2.UP*.56)
		for j in 100:frame_inside()
	if not ok(a.ready,"the shaft no longer grates "+str([a.age,a.step,a.title])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Gear264.result(g.saga,1056)==side,"silence the gearbox "+str([g.page,g.notice,g.saga.goal()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func comb264(side:int,p:Vector2):
	var key:String=Gear264.SITES[1]
	var a:Dictionary=l.sites[key]
	var crack:=1 if Gear264.result(g.saga,1052)==1 else -1
	if not ok(a.crack==crack,"wax or knife from the temple leaves a different mark"):return
	if side:
		steer180(p)
		steer180(p+Vector2.DOWN*.56)
		for j in 141:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not a.step and Gear264.stage(g.saga,1057)==3,"overstretching releases the spring"):return
		steer180(p)
		steer180(p+Vector2.DOWN*.56)
		for j in 62:frame_inside()
	else:
		steer180(p+Vector2.LEFT*.56*crack)
		for j in 68:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Gear264.stage(g.saga,1057)==2,"do not mute the good tine"):return
		steer180(p+Vector2.RIGHT*.56*crack)
		for j in 68:frame_inside()
	if not ok(a.ready,"fit spring or felt "+str([a.age,a.step,a.title])):return
	await press("nearby")
	await restore264(1,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"wait for rightward swing"):return
		for j in 260:
			if a.ready:break
			frame_inside()
	else:
		var good:=p+Vector2.LEFT*.56*crack
		steer180(p if crack<0 else good)
		await press("nearby")
		await press("nearby")
		if not ok(a.step and not a.ready and not g.saga.ready(),"one tine twice gives no answer"):return
		steer180(good if crack<0 else p)
	if not ok(a.ready,"hear the messenger "+str([a.step,a.age,a.title,l._pos()-p])):return
	await view159("gear264-comb-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Gear264.result(g.saga,1057)==side,"physical clue in the castle "+str([g.page,g.notice,g.saga.goal()])):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"choose what to report"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func choose264(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Gear264.SITES[i]
	var destination:="castle" if trace else "dungeon"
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
		if not l.done("secret"):
			await use130(key)
			if not ok(l.saga_site()=="secret" and not Gear264.stage(g.saga) and not g.saga.ready(),"shaft cover closed"):return
			await use130("secret")
		if not ok(l.done("secret") and l.saga_site()==key and not g.saga.ready(),"lever exposes the shaft but cannot repair it"):return
		await use130(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Gear264.stage(g.saga,1056+i)==1 and not g.saga.ready(),"no default repair method"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await restore264(i,2+side,p)
	if not failed.is_empty():return
	if trace:await comb264(side,p)
	else:await shaft264(side,p)

func promise264(choice:int):
	var key:String=Gear264.SITES[2]
	var room:String=Gear264.ROOMS[choice]
	await select260("saga_oath")
	if not ok(g.saga.oath and l.saga_site()==room,"follow the old note or inventory from 20"):return
	await venue(Gear264.ROOMS[1-choice])
	if not ok(l.saga_site()=="exit" and not l.sites.has(key) and not g.saga.ready(),"a different witness cannot use the old signature"):return
	await venue("exit")
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and not g.saga.oath_count,"meet the keeper in person"):return
	await station151(key)
	if not ok(Gear264.stage(g.saga,1058)==1+2*choice,"the paper is not yet aligned"):return
	var p:Vector2=l.sites[key].pos
	await select260("saga_fight")
	if not ok(not l.sites.has(key) and l.saga_site()=="exit","leaving the oath restores the underground route"):return
	await portable67()
	await select260("saga_oath")
	await restore264(2,1+2*choice,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var start:=Vector2(-.45,-.45) if choice else Vector2.DOWN*.56
	steer180(p-start)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"sheet must slide under pins from the correct side"):return
	for place in [start,Vector2.ZERO,-start]:steer180(p+place)
	if not ok(a.ready,"align the perforations "+str([a.step,l._pos()-p])):return
	await view159("gear264-score-"+str(choice))
	await press("nearby")
	await restore264(2,2+2*choice,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if choice:
		steer180(p+Vector2.LEFT*.56)
		for j in 95:frame_inside()
		await press("nearby")
		if not ok(a.age>=1.4 and not g.saga.ready(),"a raised pin still needs to be drawn out"):return
		steer180(p)
	else:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not g.saga.ready(),"no answer before mother's pause"):return
		for j in 215:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"find the gap in the rhythm or extract the pin"):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1058)==[0,room,choice],"the witness still remembers "+str([g.page,g.notice])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func pair264(side:int,clue:int,pledged:=false):
	if not ok(l.kind=="city" and l.region==0 and Gear264.live(g.saga),"enter the Music Box on foot"):return
	var mark:int=g.saga.promise(264)
	if pledged and not ok(mark in [0,1],"a previous deed is needed for this route"):return
	for trace in [bool(side),not bool(side)]:
		if pledged and not trace:await promise264(mark)
		else:await choose264(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(g.saga.paid==264,"no premature payment"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no lights puzzle after the repair"):return
	var due:int=g.town.data.silver+g.saga.silver(264)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.encounter()[0]=="deed" and not g.saga.receipt and g.saga.paid==264,"choose where the horn points before the final session"):return
	await portable67()
	await menu_action("guide_saga")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed","restore the horn before committing a promise"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==265 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==265 and s.active and s.paid==265 and s.promise(267)==1-side and s.traces.get(264)==1-clue and feet.distance_to(l._pos())<.2 and not w.travel_target,"payment and address survive reload"):return
	var line:String=Gear264.WATCH[mark] if pledged else Gear264.AFTER[side]
	if not ok(s.used_paths.get(264,-1)==(mark if pledged else -1) and not s.witness.history.has(1056 if pledged else 1058),"only one route was completed"):return
	if not ok(s.echo(265).contains(line) and s.echo(265).contains(Gear264.SIGNS[clue]),"both messages retained"):return
	await venue("exit")
	for i in [2 if pledged else 0,1]:
		var key:String=Gear264.SITES[i]
		await venue(Gear264.ROOMS[mark] if i==2 else "castle" if i else "dungeon")
		if not failed.is_empty() or not space185([key]):return
		if not ok(not l.sites[key].has("tool"),"finished station is now evidence"):return
		if i:await station151(key)
		else:await use130(key)
		if not ok(g.notice==(Gear264.SIGNS[clue] if i==1 else line) and s.paid==265 and g.town.data.silver==due and not s.ready(),"no new reward on return "+g.notice):return
		await view159("gear264-return-"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"back at the square for Elkil"):return
	print("GEAR264 ",side,"/",clue," pledge ",pledged," via ",mark," ",taps," taps ",reloads," DR34 ",local_steps," steps")
