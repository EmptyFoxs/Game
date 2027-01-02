extends "cross259.gd"

const Letter260=preload("res://saga/letter260.gd")

func select260(cmd:String):
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for button in [cmd,"saga_close"]:await press(button)
	if not failed.is_empty():return
	ok(feet.distance_to(l._pos())<.2 and not w.travel_target and not g.saga.ready(),"change lead on foot "+cmd)

func resume260(k:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	var key:String=Letter260.SITES[k-1040]
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.region==0 and Letter260.room(l)==k and Letter260.stage(s,k)==n and not s.ready() and l.saga_site()==key and l.sites.has(key),"resume the letter "+str([k,n,l.kind,l.saga_site(),s.witness.progress])):return
	ok(l._pos().distance_to(feet)<.2 and l.sites[key].pos.distance_to(p)<.01 and l.sites[key].tool.visible and not s.witness.history.has(k),"no advance or displacement on reload")

func cast260(k:int,side:int):
	var key:String=Letter260.SITES[k-1040]
	if not space185([key]):return
	await station151(key)
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and Letter260.stage(g.saga,k)==1 and not g.saga.ready(),"inspect only "+str([key,l.saga_site(),g.notice])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Letter260.stage(g.saga,k)==1,"do not lock a choice from the middle"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume260(k,2+side,p)

func address260(side:int):
	var key:String=Letter260.SITES[0]
	if not ok(l.saga_site()=="house","find Mira at home"):return
	await venue("house")
	if not ok(not g.saga.ready() and l.saga_site()==key and not g.saga.main_count,"entering the house cannot deliver a letter"):return
	await cast260(1040,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready() and Letter260.stage(g.saga)==2+side,"not enough to touch the paper"):return
	if side:
		steer180(p+Vector2.UP*.56)
		for j in 136:
			if a.ready:break
			frame_inside()
		if not ok(absf(a.tool.position.x)<.22,"align the two holes"):return
	else:
		for offset in Letter260.SIGN:steer180(p+offset)
		if not ok(a.step==5 and not a.marks[4].visible,"write Mira's initial "+str([a.step,l._pos(),p])):return
	if not ok(a.ready,"the first half is visible"):return
	await view159("letter260-window-"+str(side))
	await press("nearby")
	await resume260(1040,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the light must stay on the glass"):return
		for j in 96:frame_inside()
	else:
		for edge in Letter260.FOLD:
			steer180(p+edge*.56)
			steer180(p)
		if not ok(a.step==6 and a.tool.scale.z<.6,"fold all three edges "+str([a.step,a.title])):return
	if not ok(a.ready,"align or fold "+str([a.title,p,l._pos()])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1040)==[0,"house",side],"Mira receives the letter "+str([g.page,g.notice])):return

func ink260(clue:int):
	var key:String=Letter260.SITES[1]
	await select260("saga_trace")
	if l.kind!="city":await venue("exit")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()=="companion" and l.visitor==g.saga.speaker() and not g.saga.accounts.live(g.saga),"the spirit has the letter "+str([l.visitor,l.saga_site(),g.saga.speaker()])):return
	await station151(key)
	if not ok(not Letter260.stage(g.saga,1041) and not g.saga.ready(),"wait for the spirit's breath"):return
	await station151("companion")
	if not ok(l.saga_site()==key and Letter260.stage(g.saga,1041)==1 and not g.saga.trace_count,"the spirit gives the paper, not testimony "+str([g.notice,g.page,l.saga_site()])):return
	await cast260(1041,clue)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and a.step==2 and Letter260.stage(g.saga,1041)==3,"roll back to the top"):return
		steer180(p+Vector2.UP*.56)
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 24:frame_inside()
		var scale0:float=a.tool.scale.x
		steer180(p+Vector2.UP*.56)
		for j in 24:frame_inside()
		if not ok(a.tool.scale.x<scale0 and not a.ready,"the page dries if you leave"):return
		steer180(p+Vector2.DOWN*.56)
		for j in 104:frame_inside()
	if not ok(a.ready,"condense or roll "+str([a.title,p,l._pos()])):return
	await view159("letter260-ink-"+str(clue))
	await press("nearby")
	await resume260(1041,4+clue,p)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p+Vector2.LEFT*.56)
	if clue:steer180(p+Vector2.UP*.56)
	steer180(p+Vector2.RIGHT*.56)
	if not ok(a.ready and a.step==2+clue,"read the first word or peel the copy "+str([a.step,a.title])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1041)==[0,"city",clue],"read the reverse "+str([g.notice,g.page])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"testimony stays independent"):return
	if not g.saga.ready():await press("saga_close")

func watch260(hour:int):
	var room:String=Letter260.ROOMS[hour]
	var key:String=Letter260.SITES[2]
	await select260("saga_oath")
	if not ok(g.saga.oath and l.saga_site()==room,"use the hour chosen in the Citadel"):return
	await venue(Letter260.ROOMS[1-hour])
	if not ok(l.saga_site()=="exit" and not l.sites.has(key) and not g.saga.ready(),"the other watch cannot stand in for the chosen one"):return
	await venue("exit")
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and not g.saga.oath_count,"report in person"):return
	await station151(key)
	if not ok(Letter260.stage(g.saga,1042)==1+2*hour,"first inspection only"):return
	var p:Vector2=l.sites[key].pos
	await select260("saga_fight")
	if not ok(not l.sites.has(key) and l.saga_site()=="exit","leave the watch unfinished"):return
	await portable67()
	await select260("saga_oath")
	await resume260(1042,1+2*hour,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"first look cannot settle a watch"):return
	if hour:
		steer180(p+Vector2.LEFT*.56)
		for j in 142:
			if a.ready:break
			frame_inside()
	else:
		for i in [2,0,1]:steer180(p+Letter260.PLATES[i])
		if not ok(a.step==7,"search every plate in any order"):return
	if not ok(a.ready,"answer the first sentry or uncover the letter "+str([a.step,a.title])):return
	await view159("letter260-watch-"+str(hour))
	await press("nearby")
	await resume260(1042,2+2*hour,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if hour:
		steer180(p+Vector2.RIGHT*.56)
		for j in 142:
			if a.step:break
			frame_inside()
	steer180(p)
	for j in 151:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"wait for the bell or sign the list "+str([a.step,a.title])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1042)==[0,room,hour],"the right watch received the letter "+str([g.page,g.notice])):return

func pair260(side:int,clue:int,pledged:=false):
	if not ok(l.kind=="city" and l.region==0 and Letter260.live(g.saga),"the passage ends in the Bright City"):return
	var hour:int=g.saga.promise(260)
	if not ok(hour in [0,1] and g.saga.deeds.get(255)==hour,"the hour from 255"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await ink260(clue)
		elif pledged:await watch260(hour)
		else:await address260(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.oath==pledged and not g.saga.tracing and g.saga.encounter()[0]=="read","no additional signal puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(260)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==261 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"single payment without teleporting"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==261 and s.answers[260]==-1 and s.traces.get(260)==1-clue and s.promise(260)==hour and s.used_paths.get(260,-1)==(hour if pledged else -1) and not w.travel_target and not s.ready(),"carry both actions into Tanya's story"):return
	var line:String=Letter260.WATCH[hour] if pledged else Letter260.AFTER[side]
	if not ok(s.echo(261).contains(line) and s.echo(261).contains(Letter260.SIGNS[clue]) and not s.witness.history.has(1040 if pledged else 1042),"only the chosen route and testimony reach Tanya "+s.echo(261)):return
	if l.kind!="city":await venue("exit")
	await venue(Letter260.ROOMS[hour] if pledged else "house")
	for i in [2 if pledged else 0,1]:
		var key:String=Letter260.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"remember "+key):return
		await station151(key)
		if not ok(g.notice==(Letter260.SIGNS[clue] if i==1 else line) and g.town.data.silver==due and not s.ready(),"read without another reward "+str([g.notice,key])):return
		await view159("letter260-return-"+str(i)+"-"+str(side))
		if i!=1:await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"walk back into town"):return
	print("LETTER260 ",side,"/",clue," pledged ",pledged," hour ",hour," ",taps," taps ",reloads," DR34 ",local_steps," steps")
