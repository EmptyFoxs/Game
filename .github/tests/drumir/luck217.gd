extends "pick216.gd"

const Luck217=preload("res://saga/luck217.gd")

func echo217(clue:int):
	var keys:=Luck217.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()==keys[3],"no transfer to the hollow "+l.saga_site()):return
	if not space185(keys.slice(3)):return
	await station151(keys[4])
	if not ok(not Luck217.stage(g.saga,869),"no plumb line without a call"):return
	await station151(keys[3])
	if not ok(Luck217.stage(g.saga,869)==1 and not g.saga.ready(),"the call alone cannot answer"):return
	if clue:await station151(keys[4])
	await portable67()
	if not failed.is_empty():return
	if not ok(Luck217.stage(g.saga,869)==1+clue and not g.saga.ready() and l.saga_site()==keys[3+clue],"return to tree or well "+l.saga_site()):return
	var item:Dictionary=l.sites[keys[3+clue]]
	steer180(item.pos+Vector2(-.65,.93))
	if not ok(l.nearest()==keys[3+clue],"reach the right instrument "+str([l.nearest(),item.pos,l._pos()])):return
	for i in 285:
		if item.age>=.78 and item.age<1.18:break
		frame_inside()
	await press("nearby")
	if not ok(Luck217.stage(g.saga,869)==1+clue and not g.saga.ready(),"early pull or first voice gives no credit"):return
	for i in 285:
		if item.lit:break
		frame_inside()
	if not ok(item.lit and item.tip.visible and item.tip.position.y<.72,"second call or plumb at water level "+str(item.age)):return
	await view159("luck217-echo"+str(clue))
	await press("nearby")
	if clue:
		if not ok(Luck217.stage(g.saga,869)==3 and not g.saga.ready() and l.saga_site()==keys[3],"take the wet line back to the root"):return
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(869)==[8,"city",clue],"voice or depth "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent help at the tree"):return
	if not g.saga.ready():await press("saga_close")

func share217(side:int,reverse:bool):
	var keys:=Luck217.SITES
	if not space185(keys.slice(0,3)):return
	if not ok(l.sites[keys[0]].person.who=="Авось" and l.visitor!="Авось","one Av on the square"):return
	if not ok(l.saga_site()==keys[0],"begin at the miner "+l.saga_site()):return
	await station151(keys[2])
	if not ok(not Luck217.stage(g.saga),"cannot sign before talking to Av"):return
	await station151(keys[0])
	if not ok(Luck217.stage(g.saga)==1 and not g.saga.ready(),"meeting the miner alone is insufficient"):return
	await station151(keys[1+side])
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[1+side]].pos
	var offset:=Vector2.RIGHT*(.8 if reverse else -.8)
	if side:
		steer180(p+Vector2.RIGHT*.91)
		await press("nearby")
		if not ok(Luck217.stage(g.saga)==5,"the seal cannot sign for you"):return
		steer180(p-Vector2.RIGHT*.83)
		steer180(p+Vector2.DOWN*.92)
		if not ok(Luck217.stage(g.saga)==5 and l.sites[keys[2]].stroke<-.78,"a broken stroke must restart"):return
	else:
		steer180(p+offset)
		await press("nearby")
		await press("nearby")
		if not ok(Luck217.stage(g.saga)==2+int(reverse) and not g.saga.ready(),"cannot fill the same bowl twice "+str([p,l._pos(),l.nearest(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Luck217.stage(g.saga)==(5 if side else 2+int(reverse)) and l.saga_site()==keys[1+side],"restore pen or first portion "+l.saga_site()):return
	p=l.sites[keys[1+side]].pos
	if side:
		steer180(p-Vector2.RIGHT*.85)
		steer180(p)
		if not ok(l.sites[keys[2]].stroke>-.24 and Luck217.stage(g.saga)==5,"continuous stroke starts at blue dot "+str([p,l._pos(),l.sites[keys[2]].stroke])):return
		await view159("luck217-sign")
		steer180(p+Vector2.RIGHT*.96)
	else:
		steer180(p-offset)
		await view159("luck217-scale")
		await press("nearby")
	if not ok(Luck217.stage(g.saga)==(6 if side else 4) and not g.saga.ready() and l.saga_site()==keys[0],"return to Av by foot "+str([Luck217.stage(g.saga),l.saga_site(),g.notice])):return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(868)==[8,"city",side],"deliver share or signed note "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func luck217(side:int):
	await pair217(side,side)

func pair217(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==8 and Luck217.live(g.saga),"start beside Av "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await echo217(clue)
		else:await share217(side,bool(clue))
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the physical delivery decides Av's answer"):return
	var due:int=g.town.data.silver+g.saga.silver(217)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==218 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==218 and g.saga.answers[217]==side and g.saga.traces.get(217)==1-clue and Luck217.result(g.saga,868)==side and Luck217.result(g.saga,869)==clue,"share, echo and decision survive DR34"):return
	var keys:=Luck217.SITES
	await venue("house")
	if not ok(l.kind=="house" and not l.sites.has(keys[0]),"no duplicate Av inside the house"):return
	await venue("exit")
	if not space185([keys[0],keys[3]]):return
	if not ok(l.visitor!="Авось" and l.sites[keys[0]].person.who=="Авось","no duplicate miner on return"):return
	await station151(keys[3])
	if not ok(g.notice==Luck217.SIGNS[clue] and not l.sites.has(keys[4]),"echo persists "+g.notice):return
	await station151(keys[0])
	if not ok(g.notice==Luck217.AFTER[side] and not l.sites.has(keys[1]) and not l.sites.has(keys[2]) and g.town.data.silver==due and g.saga.paid==218,"map or note without a second payment "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-.85,1.27))
	await view159("luck217-return"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==8 and g.saga.current()==218 and not g.saga.ready(),"walk on to Dia"):return
	print("LUCK217 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
