extends "wall254.gd"

const Braces255=preload("res://saga/braces255.gd")

func survey255(side:int):
	var key:String=Braces255.SITES[1]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.LEFT*.56)
		for j in 130:
			if a.tool.rotation.z>.59:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and Braces255.stage(g.saga,1021)==3,"read the scale from the right only"):return
		steer180(p+Vector2.RIGHT*.56)
		for j in 190:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.rotation.z>.59,"measure the far end of the swing"):return
	else:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not a.ready and Braces255.stage(g.saga,1021)==2,"tie the near end first"):return
		for point in Braces255.RAIL:steer180(p+point)
		if not ok(a.ready and a.step==3,"rail surrounds the stair "+str([p,l._pos(),a.title])):return
	await view159("braces255-measure-"+str(side))
	await press("nearby")
	await reload255(1,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Braces255.SLOPE.back())
		await press("nearby")
		if not ok(not a.ready and Braces255.stage(g.saga,1021)==5,"a single chalk mark is not a slope"):return
		for point in Braces255.SLOPE:steer180(p+point)
	else:
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and Braces255.stage(g.saga,1021)==4,"keep the rope away from the steps"):return
		steer180(p+Vector2.UP*.56)
		for j in 90:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"transfer chalk or fasten the rope "+str([p,l._pos(),a.title,a.step])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Braces255.result(g.saga,1021)==side,"confirm the real plumb line "+str([g.page,g.notice])):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"keep the report independent"):return
	if not g.saga.ready():await press("saga_close")

func brace255(side:int):
	var key:String=Braces255.SITES[0]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Braces255.CROSS[1])
		await press("nearby")
		if not ok(not a.ready and Braces255.stage(g.saga)==3,"the chain needs its first hook"):return
		for point in Braces255.CROSS:steer180(p+point)
	else:
		for i in 2:
			steer180(p+Vector2.RIGHT*(.56 if not i else -.56))
			for j in 46:
				if a.step&(2 if not i else 1):break
				frame_inside()
			if not i:
				await press("nearby")
				if not ok(not a.ready and a.step==2 and Braces255.stage(g.saga)==2,"one prop cannot hold the ceiling"):return
	if not ok(a.ready,"raise both props or thread the chains "+str([p,l._pos(),a.title,a.step])):return
	await press("nearby")
	await reload255(0,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	var target:=Vector2.UP*.56 if side else Vector2.DOWN*.56
	steer180(p+target)
	for j in 22:frame_inside()
	await press("nearby")
	if not ok(not a.ready and a.tool.position.y<1.78 and Braces255.stage(g.saga)==4+side,"stone cannot drop at once"):return
	steer180(p-target)
	for j in 60:frame_inside()
	if not ok(a.tool.position.y>1.8,"the counterweight lifts the loose block"):return
	steer180(p+target)
	for j in 96:
		if a.ready:break
		frame_inside()
	if not ok(a.ready and absf(a.tool.position.y-(1.16 if side else .24))<.04,"seat the stone at the right height "+str([a.title,p,l._pos(),a.tool.position.y])):return
	await view159("braces255-stone-"+str(side))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Braces255.result(g.saga,1020)==side,"only the secured stone counts "+str([g.page,g.notice,g.saga.goal()])):return

func reload255(i:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	var key:String=Braces255.SITES[i]
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and not l.level and l.sites.has(key) and l.saga_site()==key and Braces255.stage(g.saga,1020+i)==n and not g.saga.ready(),"recover the same job "+str([key,n,l.saga_site()])):return
	ok(p.distance_to(l.sites[key].pos)<.01 and feet.distance_to(l._pos())<.2 and not l.sites[key].ready,"restore the work, not the gesture")

func choose255(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Braces255.SITES[i]
	if trace:
		if g.page!="saga":await menu_action("guide_saga")
		var feet:Vector2=l._pos()
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"choose the builder without moving"):return
	if l.kind=="city":
		if not ok(l.saga_site()=="dungeon","walk down to the first floor"):return
		await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and not l.level and l.kind=="dungeon" and not g.saga.ready() and not l.sites.has("fit34_work"),"entering the nave alone is insufficient"):return
	if trace and not l.done("chest"):
		await use130(key)
		if not ok(l.saga_site()=="chest" and not Braces255.stage(g.saga,1021) and not g.saga.ready(),"collect the real plumb first"):return
		await use130("chest")
	if not ok(l.saga_site()==key and not g.saga.ready(),"the chest alone cannot settle the matter "+str([l.saga_site(),g.notice])):return
	await use130(key)
	if not ok(Braces255.stage(g.saga,1020+i)==1,"inspect "+key):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Braces255.stage(g.saga,1020+i)==1,"no default side"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await reload255(i,2+side,p)
	if not failed.is_empty():return
	if trace:await survey255(side)
	else:await brace255(side)

func pair255(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Braces255.live(g.saga),"return to the Citadel for the final hour"):return
	for trace in [bool(side),not bool(side)]:
		await choose255(trace,clue if trace else side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both paths end beside the stone"):return
	var due:int=g.town.data.silver+g.saga.silver(255)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.encounter()[0]=="deed" and not g.saga.receipt and g.saga.paid==255,"let the player choose which hour to keep"):return
	await portable67()
	await menu_action("guide_saga")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed","resume before the final decision"):return
	for cmd in ["saga_pick"+str(1-side),"saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==256 and s.paid==256 and s.promise(260)==1-side and s.traces.get(255)==1-clue and g.town.data.silver==due and l._pos().distance_to(feet)<.2 and not w.travel_target,"one payment, no move, keep the chosen hour "+str([s.current(),s.paid,s.promise(260),s.traces.get(255)])):return
	if not ok(s.echo(256).contains(Braces255.AFTER[side]) and s.echo(256).contains(Braces255.SIGNS[clue]),"keep both physical results"):return
	await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not space185(Braces255.SITES):return
	for i in 2:
		await use130(Braces255.SITES[i])
		if not ok(g.notice==(Braces255.SIGNS[clue] if i else Braces255.AFTER[side]) and g.town.data.silver==due and not s.ready(),"no second payment "+g.notice):return
	await view159("braces255-return-"+str(side))
	await venue("exit")
	print("BRACES255 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
