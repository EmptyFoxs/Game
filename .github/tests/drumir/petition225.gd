extends "deal224.gd"

const Petition225=preload("res://saga/petition225.gd")

func number225(clue:int):
	var keys:=Petition225.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(here)<.2,"switch to filing number in place"):return
	if l.kind=="castle":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"read the missing number "+l.saga_site()):return
	if not space185(keys.slice(3)):return
	await station151(keys[4+clue])
	if not ok(not Petition225.stage(g.saga,901),"inspect the gap before handling the queue"):return
	await station151(keys[3])
	if not ok(Petition225.stage(g.saga,901)==1 and not g.saga.ready(),"the last refusal is not an answer"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	var k:String=keys[4+clue]
	if not ok(l.saga_site()==k and Petition225.stage(g.saga,901)==2+clue,"keep the chosen approach to the sign"):return
	var item:Dictionary=l.sites[k]
	var p:Vector2=item.pos
	if clue:
		steer180(p+Petition225.RIGHT)
		steer180(p+Petition225.LEFT)
		steer180(p+Petition225.RIGHT)
		if not ok(item.stroke==2 and not g.saga.ready(),"outbound stroke alone gives no credit "+str([l._pos(),p,item.stroke])):return
		steer180(p+Vector2(0.,1.))
		if not ok(not item.stroke,"lifting the charcoal loses contact"):return
		steer180(p+Petition225.LEFT)
		steer180(p+Petition225.RIGHT)
		await view159("petition225-rubbing")
		steer180(p+Petition225.LEFT)
		if not ok(Petition225.stage(g.saga,901)==4 and l.saga_site()==keys[3] and not g.saga.ready(),"return the new impression"):return
		await station151(keys[3])
	else:
		steer180(p)
		for j in 36:frame_inside()
		await press("nearby")
		if not ok(Petition225.stage(g.saga,901)==2 and not g.saga.ready(),"caller still outside the line"):return
		steer180(p+Vector2(0.,.86))
		if not ok(item.age==0.,"cannot hold place from outside"):return
		steer180(p)
		for j in 115:frame_inside()
		if not ok(item.age>=1.65 and l.nearest()==k,"wait for the displaced petitioner"):return
		await view159("petition225-queue")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(901)==[34,"city",clue],"petition in the queue or evidence of alteration "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"independent support from the same position"):return
	if not g.saga.ready():await press("saga_close")

func permit225(side:int):
	var keys:=Petition225.SITES
	if not ok(l.kind=="city" and l.saga_site()=="castle","follow the sign to the castle"):return
	await venue("castle")
	if not space185(keys.slice(0,3)):return
	if not ok(l.saga_site()==keys[0] and not g.saga.ready() and l.sites[keys[0]].person.who=="Джу","locate Ju at the office"):return
	await station151(keys[1+side])
	if not ok(not Petition225.stage(g.saga),"cannot work before accepting the refusal"):return
	await station151(keys[0])
	if not ok(Petition225.stage(g.saga)==1 and not g.saga.ready(),"take the rejected paper"):return
	await station151(keys[1+side])
	if not failed.is_empty():return
	var k:String=keys[1+side]
	var p:Vector2=l.sites[k].pos
	if side:
		steer180(p+Petition225.RIGHT)
		await press("nearby")
		if not ok(Petition225.stage(g.saga)==4 and not l.sites[k].line,"a closed junction rejects a dispatch"):return
		steer180(p+Petition225.LEFT)
		await press("nearby")
		if not ok(l.sites[k].line and not g.saga.ready(),"position the central capsule"):return
	else:
		steer180(p+Vector2(-.63,.58))
		await press("nearby")
		if not ok(Petition225.stage(g.saga)==2,"do not stamp before the blue line"):return
		for j in 390:
			if l.sites[k].line==1:break
			frame_inside()
		if not ok(l.nearest()==k and l.sites[k].line==1,"shallow impression"):return
		await press("nearby")
		await press("nearby")
		if not ok(Petition225.stage(g.saga)==3 and not g.saga.ready(),"one plate cannot certify both lines"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Petition225.stage(g.saga)==3+side and l.saga_site()==k,"restore rejected paper in progress "+str([l.saga_site(),g.notice])):return
	p=l.sites[k].pos
	if side:
		if not ok(not l.sites[k].line,"loaded tube is safe on return"):return
		steer180(p+Petition225.LEFT)
		await press("nearby")
		if not ok(l.sites[k].line and l.nearest()==k,"move switch up"):return
		await view159("petition225-tube")
		steer180(p+Petition225.RIGHT)
		await press("nearby")
		if not ok(Petition225.stage(g.saga)==5 and not g.saga.ready() and l.saga_site()==keys[0],"collect the permit from Ju "+str([p,l._pos(),g.notice])):return
		await station151(keys[0])
	else:
		steer180(p+Vector2(-.63,.58))
		for j in 390:
			if l.sites[k].line==2:break
			frame_inside()
		if not ok(l.sites[k].line==2 and l.nearest()==k,"deep impression"):return
		await view159("petition225-press")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(900)==[34,"castle",side],"mining permit in hand "+str([g.page,g.notice])):return

func petition225(side:int):
	await pair225(side,side)

func pair225(side:int,clue:int):
	if not ok(l.active and l.region==34 and l.kind=="city" and Petition225.live(g.saga),"begin in the streets of the Citadel"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await number225(clue)
		else:await permit225(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second application puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(225)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==226 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"mining pass paid exactly once on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==226 and s.answers[225]==-1 and s.traces.get(225)==1-clue and Petition225.result(s,900)==side and Petition225.result(s,901)==clue,"support, number and permit persist independently"):return
	if not ok(s.echo(226).begins_with(Petition225.AFTER[side]) and s.echo(226).ends_with(Petition225.SIGNS[clue]),"two entries in the journal"):return
	var keys:=Petition225.SITES
	if l.kind=="castle":await venue("exit")
	await venue("castle")
	await station151(keys[0])
	if not ok(g.notice==Petition225.AFTER[side] and not l.sites.has(keys[1]) and not l.sites.has(keys[2]),"permit in the case "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(.68,.94))
	await view159("petition225-registered"+str(side))
	await venue("exit")
	await station151(keys[3])
	if not ok(g.notice==Petition225.SIGNS[clue] and not l.sites.has(keys[4]) and not l.sites.has(keys[5]) and g.town.data.silver==due and s.paid==226,"return to amended sign without new pay "+g.notice):return
	await view159("petition225-sign"+str(clue))
	if not ok(l.active and l.kind=="city" and l.region==34 and s.current()==226 and not s.ready() and w.travel_target==null,"set out to the mines by choice"):return
	print("PETITION225 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
