extends "spark252.gd"

const Pendulum253=preload("res://saga/pendulum253.gd")

var stations253:={}

func choose253(trace:bool,side:int):
	var key:String=Pendulum253.SITES[int(trace)]
	var k:=1013 if trace else 1012
	if trace:await station151(key)
	else:await use130(key)
	if not failed.is_empty():return
	if not ok(Pendulum253.stage(g.saga,k)==1 and not g.saga.ready(),"inspect "+key+" before choosing "+str([l.saga_site(),g.notice,l.nearest()])):return
	var p:Vector2=l.sites[key].pos
	stations253[key]=p
	steer180(p)
	await press("nearby")
	if not ok(Pendulum253.stage(g.saga,k)==1,"no accidental choice in the centre"):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	if not ok(Pendulum253.stage(g.saga,k)==2+side,"choose from the side "+str([l.nearest(),l._pos(),p,g.notice])):return
	await reload253(k,key,p,2+side)

func reload253(k:int,key:String,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(Pendulum253.stage(g.saga,k)==n and not g.saga.ready() and l.saga_site()==key and l.sites.has(key),"recover "+key+" at stage "+str(n)+" "+str([l.saga_site(),l.kind,l.region])):return
	ok(feet.distance_to(l._pos())<.2 and p.distance_to(l.sites[key].pos)<.01 and l.sites[key].tool.visible,"preserve feet, rig and tool "+str([p,l.sites[key].pos,l._pos(),feet]))

func clock253(side:int):
	var key:String=Pendulum253.SITES[0]
	if not ok(l.saga_site()=="dungeon","find the escapement underground"):return
	await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and Pendulum253.room(l)==1012 and not g.saga.ready() and not l.sites.has("fit34_work"),"real mechanism on first level"):return
	if not l.done("secret"):
		await use130(key)
		if not ok(l.saga_site()=="secret" and not Pendulum253.stage(g.saga) and not g.saga.ready(),"no access through the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and l.saga_site()==key and not g.saga.main_count and not g.saga.ready(),"opening the real grille earns no credit "+str([l.saga_site(),g.notice,g.saga.main_count])):return
	await choose253(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and Pendulum253.stage(g.saga)==2+side,"do not stop by simply pressing"):return
	if side:
		for point in Pendulum253.WIND:steer180(p+point*.56)
		if not ok(a.step==4 and a.ready,"wind clockwise "+str([l._pos(),p,a.step,a.title])):return
	else:
		steer180(p+Vector2.LEFT*.56)
		for j in 178:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.rotation.z<-.49,"catch the moving weight at the turn"):return
	await view159("pendulum253-clock"+str(side))
	await press("nearby")
	await reload253(1012,key,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if not ok(l.done("secret"),"grille stays open after transfer"):return
	if not side:steer180(p+Vector2.LEFT*.56)
	steer180(p)
	if side:
		for j in 150:
			if a.ready:break
			frame_inside()
		if not ok(absf(a.tool.position.y-.9)<.19,"weight at the red mark"):return
	if not ok(a.ready,"set wedge or brake "+str([p,l._pos(),a.title,a.step])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1012)==[34,"dungeon",side],"stop the pendulum "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func arch253(clue:int):
	var key:String=Pendulum253.SITES[1]
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"find the sundial without teleporting"):return
	if l.kind!="city":await venue("exit")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()=="landmark" and l.sites[key].god.who=="Хронос" and not g.saga.trace_count,"read the arch before touching the dial"):return
	await station151(key)
	if not ok(not Pendulum253.stage(g.saga,1013) and not g.saga.ready(),"need the markings on the arch"):return
	await station151("landmark")
	if not ok(l.saga_site()==key and Pendulum253.stage(g.saga,1013)==1 and not g.saga.trace_count,"real landmark unlocks the sundial "+str([l.saga_site(),g.notice])):return
	await choose253(true,clue)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	for j in 2:
		var a:Dictionary=l.sites[key]
		if clue and not j:
			for offset in Pendulum253.CRACK:steer180(p+offset)
			if not ok(a.step==3,"follow the crack "+str([a.step,a.title,p,l._pos()])):return
		elif clue:
			steer180(p)
			await press("nearby")
			if not ok(not a.ready and Pendulum253.stage(g.saga,1013)==5,"fresh wax must cool"):return
		else:
			steer180(p+(Vector2.DOWN if j else Vector2.UP)*.56)
		for wait in 165:
			if a.ready:break
			frame_inside()
		if not ok(a.ready,"align mirrors or cast wax "+str([a.title,p,l._pos(),a.step])):return
		await view159("pendulum253-arch"+str(clue)+"-"+str(j))
		await press("nearby")
		if not j:
			await reload253(1013,key,p,4+clue)
			if not failed.is_empty():return
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1013)==[34,"city",clue] and not l.sites[key].has("tool"),"the shadow is fixed "+str([g.notice,g.page])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of fixing the clock"):return
	if not g.saga.ready():await press("saga_close")

func revisit253(slot:int,method:int):
	var key:String=Pendulum253.SITES[slot]
	if not ok(l.sites.has(key) and l.sites[key].pos.distance_to(stations253[key])<.01,"unchanged location after returning "+key):return
	if slot:await station151(key)
	else:await use130(key)
	if not failed.is_empty():return
	var balance:int=g.town.data.silver
	var feet:Vector2=l._pos()
	var line:String=(Pendulum253.SIGNS if slot else Pendulum253.AFTER)[method]
	if not ok(g.notice==line and g.save_path==save,"read the result in the active slot "+g.notice):return
	await portable67()
	if not failed.is_empty():return
	if not ok(g.save_path==save and l._pos().distance_to(feet)<.2 and l.sites.has(key) and l.sites[key].pos.distance_to(stations253[key])<.01,"restore the same slot at "+key):return
	var a:Dictionary=l.sites[key]
	if not ok(not a.has("tool") and not a.has("god") and a.node.visible and a.node.mesh.get_surface_count()>0 and a.state==10*(method+1),"only the stopped mechanism remains "+key):return
	if slot:
		if not ok(a.pos.distance_to(l.sites.landmark.pos)>=2.88,"keep the arch clear for the next mission"):return
		await station151(key)
	else:
		if not ok(l.done("secret"),"grille stays open on return"):return
		await use130(key)
	var s=g.saga
	if not ok(g.notice==line and g.town.data.silver==balance and s.paid==254 and s.current()==254 and not s.ready() and not w.travel_target,"no replay, double payment or travel "+g.notice):return
	await view159(("pendulum253-return" if slot else "pendulum253-still")+str(method))

func pair253(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Pendulum253.live(g.saga),"find the stolen second in the Citadel "+str([l.kind,l.region,g.saga.current()])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await arch253(clue)
		else:await clock253(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no duplicate choice in the journal"):return
	var due:int=g.town.data.silver+g.saga.silver(253)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==254 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==254 and s.traces.get(253)==1-clue and s.answers[253]==-1 and not s.ready() and not w.travel_target,"next task waits and the choice survives "+str([s.current(),s.answers[253],s.traces.get(253)])):return
	if not ok(s.echo(254).contains(Pendulum253.AFTER[side]) and s.echo(254).contains(Pendulum253.SIGNS[clue]),"both choices remembered"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	await revisit253(0,side)
	if not failed.is_empty():return
	await venue("exit")
	if not failed.is_empty():return
	await revisit253(1,clue)
	if not failed.is_empty():return
	print("PENDULUM253 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
