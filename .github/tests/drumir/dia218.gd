extends "luck217.gd"

const Dia218=preload("res://saga/dia218.gd")

func purse218(side:int):
	var keys:=Dia218.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"take the trail in place"):return
	if l.kind=="market":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="inn","walk to the inn "+l.saga_site()):return
	await venue("inn")
	if not ok(l.kind=="inn" and not g.saga.ready() and not Dia218.stage(g.saga,873),"no purse for entering the inn"):return
	if not space185(keys.slice(3)):return
	await station151(keys[3])
	await station151(keys[5])
	if not ok(Dia218.stage(g.saga,873)==1 and not g.saga.ready(),"seller needs proof"):return
	await station151(keys[3 if side else 4])
	if not ok(Dia218.stage(g.saga,873)==2+side and not g.saga.ready(),"offer bait or reveal the lining"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Dia218.stage(g.saga,873)==2+side and l.saga_site()==keys[3 if side else 5],"keep choice at the inn"):return
	var seat:Dictionary=l.sites[keys[3]]
	if side:
		await station151(keys[3])
		if not ok(not seat.aligned and not g.saga.ready(),"no thief while watching the bench"):return
		steer180(seat.pos+Vector2(0.,3.14))
		if not ok(seat.aligned and seat.part.visible and not g.saga.ready(),"Mimin reaches for the purse when we move away "+str([seat.pos,l._pos()])):return
		steer180(seat.pos+Vector2(-.75,.86))
		await view159("dia218-hand")
		await press("nearby")
	else:
		steer180(Vector2(-.27,2.41))
		if not ok(seat.part.visible and g.xz(seat.part.global_position).distance_to(l._pos())<.68,"carry the purse back to its owner"):return
		await view159("dia218-purse")
		await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(873)==[8,"inn",side],"Mimin's purse "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"separate assistance decision"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func copper218(side:int):
	var keys:=Dia218.SITES
	if not ok(l.kind=="city" and l.saga_site()=="market","walk to Dia's counter "+l.saga_site()):return
	await venue("market")
	if not ok(l.kind=="market" and not g.saga.ready() and not Dia218.stage(g.saga),"no credit at the door"):return
	if not space185(keys.slice(0,3)):return
	if not ok(l.sites[keys[0]].person.is_visible_in_tree(),"Dia stands beside the pick"):return
	await station151(keys[1])
	if not ok(not Dia218.stage(g.saga),"cart cannot summon a pick"):return
	await station151(keys[0])
	if not ok(Dia218.stage(g.saga)==1 and not g.saga.ready(),"inspect first"):return
	await station151(keys[2 if side else 0])
	if not ok(Dia218.stage(g.saga)==2+side and not g.saga.ready(),"take the rope or remove the head"):return
	if side:
		steer180(Vector2(-.13,2.27))
		var part:Node3D=l.sites[keys[0]].part
		if not ok(part.visible and g.xz(part.global_position).distance_to(l._pos())<.68,"carry only the copper head"):return
		await view159("dia218-head")
		for j in 2:await station151(keys[1])
		if not ok(Dia218.stage(g.saga)==4 and l.saga_site()==keys[2] and not g.saga.ready(),"missing handle"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Dia218.stage(g.saga)==4 and l.saga_site()==keys[2],"head stays at cart across DR34"):return
		await station151(keys[2])
		if not ok(Dia218.stage(g.saga)==5 and l.saga_site()==keys[1],"carry the shaft on the second trip"):return
		await station151(keys[1])
	else:
		var start:Vector2=l.sites[keys[0]].pos
		var end:Vector2=l.sites[keys[1]].pos
		steer180(start)
		steer180(start+Vector2.DOWN*1.36)
		steer180(Vector2(1.6,1.45))
		steer180(end)
		await press("nearby")
		if not ok(Dia218.stage(g.saga)==2 and not g.saga.ready(),"off-axis shortcut leaves the load behind"):return
		steer180(start)
		steer180(Vector2(.99,.04))
		if not ok(Dia218.stage(g.saga)==6 and not g.saga.ready(),"the pick travels along the planks "+str([l._pos(),l.sites[keys[0]].part.position])):return
		await portable67()
		if not failed.is_empty():return
		var tool:Dictionary=l.sites[keys[0]]
		if not ok(Dia218.stage(g.saga)==6 and tool.part.visible and tool.part.position.x>=2.59 and not tool.aligned,"save midway along the track"):return
		await view159("dia218-rollers")
		steer180(end-Vector2.RIGHT*.46)
		if not ok(tool.aligned and l.nearest()==keys[1] and not g.saga.ready(),"secure the pick at the cart "+str([l._pos(),tool.part.position,l.nearest()])):return
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(872)==[8,"market",side],"pick loaded "+str([g.page,g.notice])):return

func dia218(side:int):
	await pair218(side,side)

func pair218(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==8 and Dia218.live(g.saga),"start at Dia's town "+str([l.kind,l.region,g.saga.current(),g.page])):return
	var av:=Luck217.result(g.saga,868)
	if av>=0:
		await station151(Luck217.SITES[0])
		if not ok(l.visitor!="Авось" and g.notice==Luck217.AFTER[av] and Dia218.live(g.saga) and not Dia218.stage(g.saga),"revisit Av before walking to Dia"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await purse218(clue)
		else:await copper218(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","load replaces the arithmetic quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(218)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==219 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==219 and g.saga.answers[218]==-1 and g.saga.traces.get(218)==1-clue and Dia218.result(g.saga,872)==side and Dia218.result(g.saga,873)==clue,"cart, purse and help survive DR34"):return
	var keys:=Dia218.SITES
	await venue("exit")
	for room in ["market","inn"]:
		await venue(room)
		await station151(keys[1 if room=="market" else 3 if clue else 5])
		if not ok(g.notice==(Dia218.AFTER[side] if room=="market" else Dia218.SIGNS[clue]) and g.town.data.silver==due and g.saga.paid==219,"no duplicate reward at "+room+" "+g.notice):return
		steer180(Vector2(.67,2.48))
		await view159("dia218-"+room+str(side if room=="market" else clue))
		await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==8 and g.saga.current()==219 and not g.saga.ready(),"return to the street on foot"):return
	print("DIA218 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
