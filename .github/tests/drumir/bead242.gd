extends "bear241.gd"

const Bead242=preload("res://saga/bead242.gd")

func choose242(trace:bool,side:int):
	var k:=969 if trace else 968
	var keys:=Bead242.SITES.slice(2 if trace else 0,4 if trace else 2)
	var room:="forge" if trace else "inn"
	var here:Vector2=l._pos()
	if trace:
		if g.page!="saga":await menu_action("guide_saga")
		await press("saga_trace")
	if g.page=="saga":await press("saga_close")
	if not ok(g.saga.tracing==trace and l.kind=="city" and l._pos().distance_to(here)<.2 and l.saga_site()==room,"select "+room+" without travelling "+str([l.kind,l.saga_site(),g.page])):return
	await venue(room)
	if not failed.is_empty() or not space185(keys):return
	if not ok(l.kind==room and l.saga_site()==keys[0] and not g.saga.ready() and not l.sites.has("fit34_work"),"door cannot hide the cat or make a copy"):return
	await station151(keys[1])
	if not ok(not Bead242.stage(g.saga,k),"no work without a tool"):return
	await station151(keys[0])
	var p:Vector2=l.sites[keys[0]].pos
	steer180(p)
	await press("nearby")
	if not ok(Bead242.stage(g.saga,k)==1,"choose either side of the tray"):return
	steer180(p+Vector2.RIGHT*(.58 if side else -.58))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Bead242.stage(g.saga,k)==(4 if side else 2) and l.saga_site()==keys[int(trace or side)] and not g.saga.ready(),"restore the tool and the destination "+str([k,Bead242.stage(g.saga,k),l._pos(),l.nearest(),l.saga_site()])):return

func kitten242(side:int):
	await choose242(false,side)
	if not failed.is_empty():return
	var keys:=Bead242.SITES
	var p:Vector2=l.sites[keys[0]].pos
	if side:
		await station151(keys[1])
		var pans:Dictionary=l.sites[keys[1]]
		steer180(pans.pos+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(Bead242.stage(g.saga)==4,"start on the hanging pan"):return
		steer180(pans.pos+Vector2.LEFT*.58)
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		pans=l.sites[keys[1]]
		steer180(pans.pos+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(Bead242.stage(g.saga)==5 and not pans.ready,"a restored pan is at rest"):return
		steer180(pans.pos+Vector2.LEFT*.58)
		await press("nearby")
		steer180(pans.pos+Vector2.RIGHT*.58)
		if not ok(pans.ready and pans.age>0.,"ring both pans before the swing stops"):return
		await view159("bead242-pans")
		await press("nearby")
		if not ok(Bead242.stage(g.saga)==6 and l.saga_site()==keys[0],"the guards head to the kitchen"):return
		await station151(keys[0])
		var elk:Dictionary=l.sites[keys[0]]
		steer180(p+Vector2.DOWN*.5)
		await press("nearby")
		if not ok(not g.saga.ready() and elk.guard.visible,"cannot hide it in front of the guard"):return
		steer180(p+Vector2.UP*.62)
		for j in 330:
			if elk.ready:break
			frame_inside()
		if not ok(elk.ready,"stand behind Elkil until the guard looks away "+str([l._pos(),elk.age])):return
		await view159("bead242-guard")
		await press("nearby")
	else:
		steer180(p)
		await press("nearby")
		if not ok(Bead242.stage(g.saga)==2,"the pearl is missing"):return
		for axis in [Vector2.LEFT,Vector2.ZERO,Vector2.RIGHT]:steer180(p+axis*.58)
		if not ok(l.sites[keys[0]].ready,"thread the cat to the pearl"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		if not ok(Bead242.stage(g.saga)==3 and not g.saga.ready(),"threaded necklace saved before clasp"):return
		steer180(p+Vector2.LEFT*.58)
		await press("nearby")
		if not ok(not g.saga.ready(),"do not drag the clasp through Elkil"):return
		for axis in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:steer180(p+axis*.58)
		if not ok(l.sites[keys[0]].ready,"bring the thread around the neck "+str([l.sites[keys[0]].count,l._pos()])):return
		await view159("bead242-clasp")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(968)==[34,"inn",side],"save the real hiding place "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func hollow242(clue:int):
	await choose242(true,clue)
	if not failed.is_empty():return
	var keys:=Bead242.SITES
	await station151(keys[3])
	var press_tool:Dictionary=l.sites[keys[3]]
	var p:Vector2=press_tool.pos
	if clue:
		steer180(p+Vector2.LEFT*.6)
		await press("nearby")
		if not ok(Bead242.stage(g.saga,969)==4,"need to fill the mould"):return
		steer180(p+Vector2.RIGHT*.6)
		if not ok(press_tool.ready,"pour the brass"):return
		await view159("bead242-mould")
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		await press("nearby")
		if not ok(Bead242.stage(g.saga,969)==5 and not g.saga.ready(),"the casting is hot even after loading"):return
		steer180(p+Vector2.LEFT*2.3)
		for j in 74:frame_inside()
		if not ok(l.sites[keys[3]].ready,"cool the brass away from the press"):return
		await station151(keys[3])
	else:
		steer180(p+Vector2.LEFT*.58)
		for j in 65:frame_inside()
		await press("nearby")
		if not ok(Bead242.stage(g.saga,969)==2,"a thick lining will not fit"):return
		steer180(p+Vector2.RIGHT*.58)
		for j in 190:
			if press_tool.age>=3.65:break
			frame_inside()
		steer180(p)
		if not ok(press_tool.ready,"cut felt at working thickness "+str([press_tool.age,l._pos()])):return
		await view159("bead242-felt")
		await press("nearby")
	if not ok(Bead242.stage(g.saga,969)==(6 if clue else 3) and l.saga_site()==keys[2] and not g.saga.ready(),"carry work back to the drawer"):return
	await portable67()
	if not failed.is_empty():return
	await station151(keys[2])
	if clue:
		if not ok(not g.saga.ready(),"the copy has not been attached"):return
		steer180(l.sites[keys[2]].pos+Vector2.DOWN*.6)
		await press("nearby")
	else:
		if not ok(not g.saga.ready(),"the bead still rattles"):return
		steer180(l.sites[keys[2]].pos)
		for j in 90:frame_inside()
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(969)==[34,"forge",clue],"save the jeweller's solution"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"separate the work from support"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func bead242(side:int):
	await pair242(side,side)

func pair242(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Bead242.live(g.saga),"begin in the Citadel"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await hollow242(clue)
		else:await kitten242(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no necklace quiz after the real work"):return
	var due:int=g.town.data.silver+g.saga.silver(242)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==243 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"pay in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==243 and s.answers[242]==-1 and s.traces.get(242)==1-clue and Bead242.result(s,968)==side and Bead242.result(s,969)==clue,"necklace and lining retained"):return
	if not ok(s.echo(243).contains(Bead242.AFTER[side]) and s.echo(243).contains(Bead242.SIGNS[clue]),"remember both choices before the duel"):return
	await venue("exit")
	for room in ["inn","forge"]:
		await venue(room)
		await station151(Bead242.SITES[0 if room=="inn" else 3])
		if not ok(g.notice==(Bead242.AFTER[side] if room=="inn" else Bead242.SIGNS[clue]) and g.town.data.silver==due and not s.ready() and s.paid==243,"revisit "+room+" without duplicate payment"):return
		if room=="inn":
			var actor:Dictionary=l.sites[Bead242.SITES[0]]
			if not ok(actor.elk.who=="Элкил" and actor.tool.visible and actor.tool.get_parent()==actor.elk.body and not actor.has("guard") and l.sites.has(Bead242.SITES[1])==bool(side),"Elkil wears the necklace and the sentry is gone"):return
		await view159("bead242-"+room+str(side)+str(clue))
		await venue("exit")
	if not ok(l.kind=="city" and l.region==34 and w.travel_target==null,"no transfer to the duel"):return
	print("BEAD242 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
