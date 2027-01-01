extends "debt244.gd"

const Letter245=preload("res://saga/letter245.gd")

func glass245(side:int):
	var keys:=Letter245.SITES
	var p:Vector2=l._pos()
	if g.page=="saga":await press("saga_close")
	if not ok(l.kind=="city" and l.saga_site()=="inn" and l._pos().distance_to(p)<.2,"find Durin without leaving town"):return
	await venue("inn")
	if not failed.is_empty() or not space185(keys.slice(0,2)):return
	if not ok(l.kind=="inn" and not g.saga.ready() and l.saga_site()==keys[1],"the letter stays hidden on entry"):return
	await station151(keys[0])
	if not ok(not Letter245.stage(g.saga),"the mirror alone is empty"):return
	await station151(keys[1])
	var actor:Dictionary=l.sites[keys[1]]
	if not ok(Letter245.stage(g.saga)==1 and actor.dwarf.who=="Дурин" and actor.tool.visible and actor.tool.get_parent()==actor.dwarf.body and actor.tool.position.z<0.,"the original is sewn to Durin’s back"):return
	steer180(l.sites[keys[1]].pos+Vector2.RIGHT*(.58 if side else -.58))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Letter245.stage(g.saga)==(5 if side else 2) and l.saga_site()==keys[0] and not g.saga.ready(),"remember copy or mirror"):return
	await station151(keys[0])
	if not failed.is_empty():return
	var glass:Dictionary=l.sites[keys[0]]
	if side:
		if not ok(Letter245.stage(g.saga)==5,"the wet print cannot be turned"):return
		steer180(glass.pos)
		for j in 80:frame_inside()
		if not ok(glass.ready and glass.tool.rotation.y>3.,"the dry copy turns in the mirror"):return
		await view159("letter245-print")
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		if not ok(not g.saga.ready() and l.saga_site()==keys[1] and Letter245.stage(g.saga)==6,"bring the print to the dwarf"):return
		await station151(keys[1])
	else:
		for j in 3:
			glass=l.sites[keys[0]]
			steer180(glass.pos+Vector2.RIGHT*(.58 if j else -.58))
			await press("nearby")
			if not ok(Letter245.stage(g.saga)==2+j and not glass.ready,"a wrong reflection cannot advance the reading"):return
			steer180(glass.pos+Vector2.RIGHT*(1-j)*.58)
			for tick in 240:
				if glass.ready:break
				frame_inside()
			if not ok(glass.ready and glass.tool.visible and glass.title==Letter245.RUNES[j],"read the reversed glyph "+str([j,glass.title,l._pos()])):return
			await view159("letter245-glyph"+str(j))
			await press("nearby")
			if not j:
				await portable67()
				if not failed.is_empty():return
				if not ok(Letter245.stage(g.saga)==3 and l.saga_site()==keys[0],"save after the first glyph"):return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(980)==[35,"inn",side],"letter outcome "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func alphabet245(clue:int):
	var key:String=Letter245.SITES[2]
	var p:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="city" and l.saga_site()=="landmark" and l._pos().distance_to(p)<.2,"choose the alphabet in town"):return
	if not space185([key]):return
	await station151(key)
	if not ok(not Letter245.stage(g.saga,981),"the statue gives the key"):return
	await station151("landmark")
	if not ok(Letter245.stage(g.saga,981)==1 and l.saga_site()==key and not g.saga.ready(),"read the first letter at the statue"):return
	await station151(key)
	var pos:Vector2=l.sites[key].pos
	steer180(pos+Vector2.RIGHT*(.58 if clue else -.58))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Letter245.stage(g.saga,981)==2+clue and l.saga_site()==key,"restore Che's tablet"):return
	var slab:Dictionary=l.sites[key]
	var start:=Vector2(.55,-.47) if clue else Vector2(0.,.58)
	steer180(slab.pos-start)
	await press("nearby")
	if not ok(not g.saga.ready() and not slab.ready,"missing the tip or braid"):return
	steer180(slab.pos+start)
	steer180(slab.pos-start)
	if not clue:
		await press("nearby")
		if not ok(not slab.ready and not g.saga.ready(),"hold the braid out of the way"):return
		for j in 55:frame_inside()
	if not ok(slab.ready and slab.tool.visible,"reveal the sign "+str([l._pos(),slab.pos,slab.title])):return
	await view159("letter245-tablet"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(981)==[35,"city",clue],"Che's sign recorded"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"choose support independently"):return
	if not g.saga.ready():await press("saga_close")

func pair245(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Letter245.live(g.saga),"begin with the letter in town"):return
	var future:int=g.saga.promise(246)
	for trace in [bool(side),not bool(side)]:
		if trace:await alphabet245(clue)
		else:await glass245(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second message quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(245)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==246 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"pay at Durin's side"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==246 and s.answers[245]==-1 and s.traces.get(245)==1-clue and Letter245.result(s,980)==side and Letter245.result(s,981)==clue and s.promise(246)==future,"both methods and the night watch survive"):return
	if not ok(s.echo(246).contains(Letter245.AFTER[side]) and s.echo(246).contains(Letter245.SIGNS[clue]),"both results point to Gammi"):return
	if l.kind=="inn":await venue("exit")
	await venue("inn")
	await station151(Letter245.SITES[1])
	if not ok(g.notice==Letter245.AFTER[side] and l.sites.has(Letter245.SITES[0])==not bool(side) and g.town.data.silver==due,"return to Durin without a second payment"):return
	await view159("letter245-durin"+str(side))
	await venue("exit")
	await station151(Letter245.SITES[2])
	if not ok(g.notice==Letter245.SIGNS[clue] and g.town.data.silver==due and not s.ready() and s.paid==246 and not w.travel_target,"return to the marker without a trip to the forge"):return
	await view159("letter245-sign"+str(clue))
	print("LETTER245 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
