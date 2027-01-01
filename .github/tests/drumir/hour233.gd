extends "road233.gd"

const Hour233=preload("res://saga/hour233.gd")

func zero233(clue:int):
	var key:String=Hour233.SITES[2]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and not g.saga.ready() and l.saga_site()=="dungeon","no jump to the clock"):return
	await venue("dungeon")
	if not ok(l.under_city and Hour233.room(l) and l.sites.has(key) and not l.sites.has("fit34_work"),"clock in the nave "+str(l.sites.keys())):return
	if Door222.result(g.saga,888)>=0 and not ok(l.sites.has_all(Door222.SITES.slice(0,3)),"service stairs remain"):return
	if Deal224.result(g.saga,897)>=0 and not ok(l.sites.has_all(Deal224.SITES.slice(3)),"ransom remains"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","open the grille first"):return
		await use130(key)
		if not ok(not Hour233.stage(g.saga,933),"no reading through the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==key,"grille alone gives no evidence"):return
	await use130(key)
	if not ok(Hour233.stage(g.saga,933)==1,"inspect broken glass"):return
	steer180(l.sites[key].pos+Vector2.RIGHT*(.54 if clue else -.54))
	await press("nearby")
	if not ok(Hour233.stage(g.saga,933)==2+clue and not g.saga.ready(),"ice or pendulum "+str([l._pos(),l.nearest(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Hour233.stage(g.saga,933)==2+clue and l.done("secret") and l.saga_site()==key,"restore instrument"):return
	var a:Dictionary=l.sites[key]
	if clue:
		steer180(a.pos+Vector2.DOWN*.55)
		steer180(a.pos)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"wrong pendulum direction"):return
		steer180(a.pos+Vector2.UP*.55)
		steer180(a.pos+Vector2.DOWN*.55)
		steer180(a.pos)
		if not ok(a.stroke==2 and a.ready,"two strokes to zero "+str([a.stroke,l._pos(),a.pos])):return
	else:
		steer180(a.pos+Vector2.LEFT*.54)
		for j in 85:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"ice must touch the glass"):return
		steer180(a.pos)
		for j in 85:frame_inside()
		if not ok(a.ready and a.tool.position.y>.5,"expose the sixth finger"):return
	await view159("hour233-zero"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(933)==[34,"dungeon",clue],"clock result "+str([g.page,g.notice,l.nearest()])):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(feet)<.2,"separate support"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func rescue233(side:int):
	var keys:=Hour233.SITES
	var key:String=keys[side]
	if not ok(l.kind=="city" and l.saga_site()=="landmark","go to the arch"):return
	if not space185(keys.slice(0,2)):return
	await station151(key)
	if not ok(not Hour233.stage(g.saga),"read the arch first"):return
	await station151("landmark")
	if not ok(Hour233.stage(g.saga)==1 and not g.saga.ready(),"the engraving does not save the scout"):return
	await station151(keys[1-side])
	if not ok(Hour233.stage(g.saga)==3-side,"other tool available"):return
	await station151(key)
	if not ok(Hour233.stage(g.saga)==2+side and not g.saga.ready(),"change the rescue method"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Hour233.stage(g.saga)==2+side and l.saga_site()==key,"persist the choice"):return
	var a:Dictionary=l.sites[key]
	if side:
		steer180(a.pos+Vector2(-.55,.42))
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"no loose loop"):return
		steer180(a.pos+Vector2(.55,-.42))
		steer180(a.pos+Vector2(-.55,.42))
		if not ok(a.ready and a.tool.position.x<.05,"pull the scout back "+str([a.stroke,l._pos(),a.pos])):return
	else:
		steer180(a.pos)
		await press("nearby")
		if not ok(not a.ready and a.age<.3 and not g.saga.ready(),"early recall resets the count"):return
		for j in 315:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.age>=4. and a.age<5.,"five notches out, three back"):return
	await view159("hour233-scout"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(932)==[34,"city",side],"save scout at the arch "+str([g.page,g.notice,l.nearest()])):return

func hour233(side:int):
	await pair233(side,side)

func pair233(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Hour233.live(g.saga),"reach the Citadel "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await zero233(clue)
		else:await rescue233(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second arithmetic quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(233)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==234 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==234 and g.saga.answers[233]==-1 and g.saga.traces.get(233)==1-clue and Hour233.result(g.saga,932)==side and Hour233.result(g.saga,933)==clue,"two outcomes and support survive DR34"):return
	if not ok(g.saga.echo(234).contains(Hour233.AFTER[side]) and g.saga.echo(234).contains(Hour233.SIGNS[clue]),"both outcomes reach the journal"):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Hour233.room(l),"grille stays open after returning"):return
	await use130(Hour233.SITES[2])
	var balance:int=g.town.data.silver
	await use130(Hour233.SITES[2])
	if not ok(g.notice==Hour233.SIGNS[clue] and g.town.data.silver==balance and g.saga.paid==234,"no second reward at the clock"):return
	await view159("hour233-clock"+str(clue))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Hour233.SITES[side])
	if not ok(g.notice==Hour233.AFTER[side] and g.town.data.silver==balance and g.saga.paid==234 and not g.saga.ready(),"return to patrol "+g.notice):return
	await view159("hour233-return"+str(side))
	print("HOUR233 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
