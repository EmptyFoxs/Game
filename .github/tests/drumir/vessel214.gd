extends "hearth213.gd"

const Vessel214=preload("res://saga/vessel214.gd")

func pulse214(side:int):
	var keys:=Vessel214.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"no transfer to the child"):return
	if l.kind=="dungeon":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"walk to Alyonka "+l.saga_site()):return
	if not ok(l.visitor!="Алёнка" and (not l.sites.has("companion") or l.sites.companion.title!="Алёнка"),"one child at the listening tube"):return
	if not space185(keys.slice(3,5)):return
	var p:Vector2=l.sites[keys[3]].pos
	if side:
		await station151(keys[3])
		if not ok(Vessel214.stage(g.saga,857)==3 and not g.saga.ready(),"start listening"):return
		steer180(p+Vector2.LEFT)
		await press("nearby")
		if not ok(Vessel214.stage(g.saga,857)==3 and "весь ритм" in g.notice,"the correct stones before the last beat cannot count"):return
		steer180(p+Vector2.RIGHT)
		for j in 245:frame_inside()
		await press("nearby")
		if not ok(Vessel214.stage(g.saga,857)==3 and "Два?" in g.notice,"two beats is too few "+str([g.notice,p,l._pos()])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Vessel214.stage(g.saga,857)==3 and l.saga_site()==keys[3],"listen after transfer"):return
		steer180(p+Vector2.LEFT)
		for j in 246:frame_inside()
		if not ok(l.sites[keys[3]].title=="Три удара?","visual answer remains visible without sound"):return
		await view159("vessel214-beat")
		await press("nearby")
		if not ok(Vessel214.stage(g.saga,857)==4 and not g.saga.ready(),"show the three beats to Alyonka"):return
		await press("nearby")
	else:
		await station151(keys[4])
		if not ok(Vessel214.stage(g.saga,857)==1 and not g.saga.ready(),"pick up the hearing tube"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Vessel214.stage(g.saga,857)==1 and l.saga_site()==keys[3],"retain the tube after transfer"):return
		await station151(keys[3])
		steer180(p+Vector2.RIGHT)
		await press("nearby")
		if not ok(Vessel214.stage(g.saga,857)==2 and not g.saga.ready(),"mount the tube at the blue mark "+str([g.notice,p,l._pos()])):return
		for j in 40:frame_inside()
		steer180(p)
		for j in 115:frame_inside()
		await press("nearby")
		if not ok(Vessel214.stage(g.saga,857)==2 and is_zero_approx(l.sites[keys[3]].age) and not g.saga.ready(),"lose the signal outside the listening spot"):return
		steer180(p+Vector2.RIGHT)
		for j in 112:frame_inside()
		await view159("vessel214-tube")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(857)==[16,"city",side],"child result "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"the support choice remains separate"):return
	if not g.saga.ready():await press("saga_close")

func facets214(side:int,reverse:bool):
	var keys:=Vessel214.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","go to the vault "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Vessel214.room(l) and not l.sites.has("fit34_work") and not g.saga.ready(),"first floor workstations "+str(l.sites.keys())):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","the real chest comes first"):return
		await use130(keys[0])
		if not ok(not Vessel214.stage(g.saga) and not g.saga.ready(),"no vessel before the chest"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[0],"ordinary loot cannot decide the mission "+str([g.page,g.notice,l.saga_site()])):return
	await use130(keys[0])
	if not ok(Vessel214.stage(g.saga)==1 and not g.saga.ready(),"place the vessel on the stand"):return
	if side:
		await use130(keys[5])
		if not ok(Vessel214.stage(g.saga)==5 and not g.saga.ready(),"unfold the bellows"):return
		for j in 80:frame_inside()
		await press("nearby")
		if not ok(Vessel214.stage(g.saga)==6,"one breath of air"):return
		await press("nearby")
		if not ok(Vessel214.stage(g.saga)==5,"tapping too soon loses the fire"):return
		for j in 80:frame_inside()
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		if not ok(Vessel214.stage(g.saga)==6 and l.done("chest") and l.saga_site()==keys[5],"continue after the first stroke"):return
		for j in 82:frame_inside()
		await view159("vessel214-pump")
		await press("nearby")
	else:
		var first:=1 if reverse else 2
		for j in 2:await use130(keys[first])
		if not ok(Vessel214.stage(g.saga)==1,"turning the same prism twice redirects the beam"):return
		await use130(keys[first])
		await use130(keys[0])
		if not ok(Vessel214.stage(g.saga)==1+first and not g.saga.ready(),"one beam cannot fill the vessel"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Vessel214.stage(g.saga)==1+first and l.done("chest") and l.saga_site()==keys[3-first],"remember which prism is facing the vessel "+str([Vessel214.stage(g.saga),first,l.done("chest"),l.saga_site(),g.saga.current(),g.saga.active,g.saga.ready()])):return
		await use130(keys[3-first])
		await view159("vessel214-prisms")
	if not ok(Vessel214.stage(g.saga)==(7 if side else 4) and not g.saga.ready() and l.saga_site()==keys[0],"return to the vessel on foot "+str([g.page,g.notice,l.saga_site()])):return
	await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(856)==[16,"dungeon",side],"vessel result "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func vessel214(side:int):
	await pair214(side,side)

func pair214(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==16 and Vessel214.live(g.saga),"start in the old city "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await pulse214(clue)
		else:await facets214(side,side!=clue)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical solution replaces rune order"):return
	var due:int=g.town.data.silver+g.saga.silver(214)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==215 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment at the last object"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==215 and g.saga.traces.get(214)==1-clue and Vessel214.result(g.saga,856)==side and Vessel214.result(g.saga,857)==clue,"both records survive transfer"):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("chest") and Vessel214.room(l),"no second chest"):return
	await use130(Vessel214.SITES[0])
	if not ok(g.notice==Vessel214.AFTER[side] and g.town.data.silver==due,"the vessel keeps its light "+g.notice):return
	await view159("vessel214-after"+str(side))
	await venue("exit")
	await station151(Vessel214.SITES[3])
	if not ok(g.notice==Vessel214.SIGNS[clue] and g.town.data.silver==due and g.saga.paid==215,"no duplicate payment "+g.notice):return
	steer180(l.sites[Vessel214.SITES[3]].pos+Vector2(-.84,1.35))
	await view159("vessel214-child"+str(clue))
	if not ok(l.active and l.kind=="city" and l.region==16 and g.saga.current()==215 and not g.saga.ready(),"leave on foot"):return
	print("VESSEL214 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
