extends "road221.gd"

const Jean221=preload("res://saga/jean221.gd")

func registry221(clue:int):
	var keys:=Jean221.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="castle","no transfer to the registry "+l.saga_site()):return
	await venue("castle")
	if not space185(keys.slice(3)):return
	await station151(keys[4])
	if not ok(not Jean221.stage(g.saga,885),"no printing without opening the registry"):return
	await station151(keys[3])
	if not ok(Jean221.stage(g.saga,885)==1 and not g.saga.ready(),"open the registry before picking a lead"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Jean221.stage(g.saga,885)==2+clue and not g.saga.ready() and l.saga_site()==keys[4+clue],"restore wheel or wire "+l.saga_site()):return
	var item:Dictionary=l.sites[keys[4+clue]]
	var p:Vector2=item.pos
	if clue:
		steer180(p+Vector2(0.,-.28))
		steer180(p+Vector2(.75,.38))
		if not ok(item.drawn<-.8 and Jean221.stage(g.saga,885)==3,"broken wire must be picked up again"):return
		steer180(p+Vector2(0.,-.28))
		steer180(p+Vector2(0.,.4))
		if not ok(item.drawn>.2 and item.tip.visible,"wire follows the player "+str([p,l._pos(),item.drawn])):return
		await view159("jean221-wire")
		steer180(p+Vector2(0.,1.06))
		if not ok(Jean221.stage(g.saga,885)==4 and not g.saga.ready() and l.saga_site()==keys[3],"bring the seal to the clerk on foot"):return
		await station151(keys[3])
	else:
		steer180(p+Vector2(-.61,.82))
		for i in 350:
			if item.age>=.3 and item.age<1.3:break
			frame_inside()
		await press("nearby")
		if not ok(Jean221.stage(g.saga,885)==2 and not g.saga.ready() and l.nearest()==keys[4],"number 78 is not Jean"):return
		for i in 350:
			if item.pulse==1:break
			frame_inside()
		if not ok(item.pulse==1 and item.tip.visible,"second die at pointer"):return
		await view159("jean221-wheel")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(885)==[34,"castle",clue],"restore name or expose overseer "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"choose help in the castle"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func duty221(side:int,reverse:bool):
	var keys:=Jean221.SITES
	if not space185(keys.slice(0,3)):return
	if not ok(l.sites[keys[0]].person.who=="Жан" and l.visitor!="Жан" and l.saga_site()==keys[0],"one Jean on the square "+l.saga_site()):return
	await station151(keys[2])
	if not ok(not Jean221.stage(g.saga),"no watch before Jean asks"):return
	await station151(keys[0])
	if not ok(Jean221.stage(g.saga)==1 and not g.saga.ready(),"meeting the sergeant alone is insufficient"):return
	await station151(keys[1+side])
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[1+side]].pos
	var offset:=Vector2.RIGHT*(.82 if reverse else -.82)
	if side:
		steer180(p)
		var flag:Dictionary=l.sites[keys[2]]
		for i in 315:
			if flag.pulse==1:break
			frame_inside()
		if not ok(flag.pulse==1 and l.nearest()==keys[2],"first signal at guardhouse "+str([p,l._pos(),flag.age])):return
		await press("nearby")
		if not ok(Jean221.stage(g.saga)==5 and not g.saga.ready(),"no handoff at the first signal"):return
		steer180(p+Vector2.DOWN*1.09)
		if not ok(flag.age==0. and not flag.pulse,"leaving the post resets the signal"):return
	else:
		steer180(p+offset)
		await press("nearby")
		await press("nearby")
		if not ok(Jean221.stage(g.saga)==2+int(reverse) and not g.saga.ready(),"cannot pin the same sheet twice "+str([p,l._pos(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Jean221.stage(g.saga)==(5 if side else 2+int(reverse)) and l.saga_site()==keys[1+side],"restore guard duty or first sheet "+l.saga_site()):return
	p=l.sites[keys[1+side]].pos
	if side:
		steer180(p)
		var post:Dictionary=l.sites[keys[2]]
		for i in 315:
			if post.pulse==2:break
			frame_inside()
		if not ok(post.pulse==2 and post.tip.visible,"second flag is raised"):return
		await view159("jean221-watch")
		await press("nearby")
	else:
		steer180(p-offset)
		await press("nearby")
		await press("nearby")
		if not ok(Jean221.stage(g.saga)==4 and not g.saga.ready(),"cannot seal the edges"):return
		await view159("jean221-list")
		steer180(p)
		await press("nearby")
		if not ok(Jean221.stage(g.saga)==6 and not g.saga.ready() and l.saga_site()==keys[0],"take both sheets to Jean"):return
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(884)==[34,"city",side],"signed complaint or guard duty "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func jean221(side:int):
	await pair221(side,side)

func pair221(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Jean221.live(g.saga),"start beside Jean "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await registry221(clue)
		else:await duty221(side,bool(clue))
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","work on the square decides the answer"):return
	var due:int=g.town.data.silver+g.saga.silver(221)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==222 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"manual payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==222 and g.saga.answers[221]==side and g.saga.traces.get(221)==1-clue and Jean221.result(g.saga,884)==side and Jean221.result(g.saga,885)==clue,"duty, registry and help survive DR34"):return
	var keys:=Jean221.SITES
	if l.kind=="castle":await venue("exit")
	await venue("castle")
	await station151(keys[3])
	if not ok(g.notice==Jean221.SIGNS[clue] and not l.sites.has(keys[4]) and not l.sites.has(keys[5]),"permanent entry "+g.notice):return
	await venue("exit")
	await station151(keys[0])
	if not ok(g.notice==Jean221.AFTER[side] and l.visitor!="Жан" and not l.sites.has(keys[1]) and not l.sites.has(keys[2]) and g.town.data.silver==due and g.saga.paid==222,"return to Jean without duplicate pay "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-.85,1.27))
	await view159("jean221-return"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==34 and g.saga.current()==222 and not g.saga.ready(),"walk on after Jean"):return
	print("JEAN221 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
