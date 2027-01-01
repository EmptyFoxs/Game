extends "shad243.gd"

const Debt244=preload("res://saga/debt244.gd")

func debt244(side:int):
	await pair244(side,side)

func ruby244(side:int):
	var keys:=Debt244.SITES
	if not ok(l.saga_site()=="landmark" and not g.saga.plaza.live(g.saga),"walk to the city memorial"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[1])
	if not ok(not Debt244.stage(g.saga) and not g.saga.ready(),"no ruby before reading the inscription"):return
	await station151("landmark")
	if not ok(Debt244.stage(g.saga)==1 and not g.saga.ready(),"the memorial is a clue "+str([g.page,g.notice,l.saga_site()])):return
	await station151(keys[1])
	if not ok(Debt244.stage(g.saga)==1,"the palm is sealed"):return
	await station151(keys[2*(1-side)])
	if not ok(Debt244.stage(g.saga)==3-side,"first tool available"):return
	await station151(keys[2*side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Debt244.stage(g.saga)==2+side and l.saga_site()==keys[1] and not g.saga.ready(),"keep the selected tool and the palm"):return
	await station151(keys[1])
	if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[1]]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.RIGHT*.6)
		for j in 28:frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and not a.ready,"do not remove the pin under load"):return
		for j in 75:frame_inside()
		steer180(p)
		if not ok(a.ready and a.tool.rotation.z>.55,"open the wrist with the hammer "+str([a.age,l._pos(),p])):return
		await view159("debt244-wrist")
	else:
		steer180(p+Vector2(-.55,.46))
		await press("nearby")
		if not ok(not g.saga.ready(),"cannot pull without catching the braid"):return
		for offset in [Vector2.UP*.55,Vector2.DOWN*.46,Vector2(-.59,.46)]:steer180(p+offset)
		if not ok(a.ready and a.tool.position.x<-.38,"move the seventh braid aside "+str([a.count,l._pos(),p])):return
		await view159("debt244-comb")
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(976)==[35,"city",side] and l.sites[keys[1]].dwarf.who=="Дурин","the dwarf emerges by the statue "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func stone244(clue:int):
	var key:String=Debt244.SITES[3]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="companion" and l.visitor=="Квазимодо" and not g.saga.accounts.live(g.saga) and feet.distance_to(l._pos())<.2,"ask the real master on foot "+str([g.page,l.visitor,l.saga_site(),g.saga.speaker()])):return
	if not space185([key]):return
	await station151(key)
	if not ok(not Debt244.stage(g.saga,977),"cannot guess the master's request"):return
	await station151("companion")
	if not ok(Debt244.stage(g.saga,977)==1 and not g.saga.ready() and l.saga_site()==key,"talking does not restore the plaque "+str([g.notice,g.page])):return
	await station151(key)
	steer180(l.sites[key].pos+Vector2.RIGHT*(.59 if clue else -.59))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Debt244.stage(g.saga,977)==2+clue and l.saga_site()==key and not g.saga.ready(),"remember the stonework "+str([g.notice,l._pos(),l.nearest(),Debt244.stage(g.saga,977)])):return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.LEFT*.6)
		await press("nearby")
		if not ok(not g.saga.ready() and Debt244.stage(g.saga,977)==3,"one pass leaves the grooves empty"):return
		steer180(p+Vector2.RIGHT*.6)
		steer180(p+Vector2.LEFT*.6)
		if not ok(a.ready and absi(a.count)>=3,"rub the number into view "+str([a.count,l._pos(),p])):return
		await view159("debt244-rubbing")
	else:
		steer180(p)
		for j in 150:
			if a.tool.position.y<1.15:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and Debt244.stage(g.saga,977)==2,"a resting hammer cannot carve"):return
		for j in 150:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y>1.55,"hit the chisel at full swing"):return
		await view159("debt244-chisel")
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Debt244.stage(g.saga,977)==4+clue and not g.saga.ready() and l.saga_site()=="companion","the master must see the work "+str([g.notice,l.saga_site()])):return
	await station151("companion")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(977)==[35,"city",clue],"show the inscription to Quasimodo "+str([g.notice,g.page])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of the plaque"):return
	if not g.saga.ready():await press("saga_close")

func pair244(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Debt244.live(g.saga),"reach the City of a Thousand Statues "+str([l.kind,l.region,g.saga.current()])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await stone244(clue)
		else:await ruby244(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no multiple choice after finding the ruby"):return
	var due:int=g.town.data.silver+g.saga.silver(244)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==245 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"collect payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==245 and s.answers[244]==-1 and s.traces.get(244)==1-clue and Debt244.result(s,976)==side and Debt244.result(s,977)==clue,"keep the tool and plaque choices"):return
	if not ok(s.echo(245).contains(Debt244.AFTER[side]) and s.echo(245).contains(Debt244.SIGNS[clue]),"both traces lead into the letter"):return
	for i in [1,3]:
		var key:String=Debt244.SITES[i]
		await station151(key)
		if not ok(g.notice==(Debt244.AFTER[side] if i==1 else Debt244.SIGNS[clue]) and g.town.data.silver==due and s.paid==245 and not s.ready() and w.travel_target==null,"return to "+key+" without repeat reward "+g.notice):return
		if i==1 and not ok(not l.sites[key].has("dwarf"),"Durin has left for the inn"):return
		if i==3 and not ok(l.sites[key].title==("Семёрка" if clue else "Имя"),"persistent inscription"):return
		await view159("debt244-return"+str(i)+str(side)+str(clue))
	print("DEBT244 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
