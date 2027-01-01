extends "rescue173.gd"

const Star174=preload("res://saga/star174.gd")

func rescue173(side:int):
	await super.rescue173(side)
	if failed.is_empty():await star174(side)

func trail174(side:int):
	var keys:=Star174.SITES
	var start:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.region==21 and l.kind=="city" and l._pos().distance_to(start)<.3 and g.saga.tracing,"ask Stas here on the pier"):return
	await station151(keys[0])
	if not ok(not Star174.stage(g.saga,697) and not g.saga.ready(),"no net before Stas"):return
	if side:
		await venue("guard2")
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.page=="saga" and g.saga.accounts.told.get(174)==side and Star174.stage(g.saga,697)==1 and not g.saga.ready(),"testimony only starts the rescue"):return
	await press("saga_close")
	await station151(keys[side])
	if not ok(Star174.stage(g.saga,697)==2+side and not g.saga.ready(),"begin rescue at the correct instrument"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Star174.stage(g.saga,697)==2+side and l.near(keys[side]),"preserve rescue progress"):return
	if side:
		for j in 155:frame_inside()
		if not ok(Star174.stage(g.saga,697)==4 and l.saga_site()==keys[2],"float escapes the eddy"):return
	await view159("star174-rescue"+str(side))
	await station151(keys[1+side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(697)==[21,"city",side],"save physical choice before reporting "+str([g.page,g.notice])):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==174 and g.saga.decision==1-side and not g.saga.tracing,"independent report"):return

func star174(side:int):
	var keys:=Star174.SITES
	if not ok(l.region==21 and l.kind=="city" and l.sites.has_all(keys) and Star174.live(g.saga),"on the same square after the rescue "+str([g.page,l.sites.keys()])):return
	var points:=[]
	for key in keys:
		var pos:Vector2=l.sites[key].pos
		if not ok(l.valid(pos,.42) and not l.nav.plan(l.data.start,pos).is_empty(),"reach "+key):return
		points.append(pos)
	await station151("landmark")
	if not ok(g.page.is_empty() and not g.saga.ready() and not g.saga.witness.history.has(696),"no old quiz or credit at the sign"):return
	if side:
		await trail174(side)
		if not failed.is_empty():return
		await station151(keys[2])
		if not ok(Star174.stage(g.saga)==4,"take the oar"):return
		for i in 70:frame_inside()
		if not ok(Star174.stage(g.saga)==4,"time alone cannot measure the shoal"):return
	else:
		await station151(keys[1])
		await station151(keys[1])
		if not ok(Star174.stage(g.saga)==2 and l.saga_site()==keys[0],"cannot duplicate one bearing"):return
		await trail174(side)
		if not failed.is_empty():return
		if not ok(Star174.stage(g.saga)==2,"net and reef bearing coexist"):return
	await portable67()
	if not failed.is_empty():return
	for i in 3:
		if not ok(l.sites.has(keys[i]) and l.sites[keys[i]].pos.distance_to(points[i])<.01,"station after transfer"):return
	if side:
		await menu_action("guide_walk:"+keys[0])
		for i in 800:
			frame_inside()
			if Star174.stage(g.saga)==10:break
		if not ok(Star174.stage(g.saga)==10 and not g.saga.ready(),"six lengths on foot before charting "+str(Star174.stage(g.saga))):return
	else:
		await station151(keys[0])
		if not ok(Star174.stage(g.saga)==3 and not g.saga.ready(),"bearings intersect"):return
	if not ok(l.saga_site()=="landmark","return to the chart"):return
	await view159("star174-bearing"+str(side))
	await station151("landmark")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(696)==[21,"city",side] and g.saga.encounter()[0]=="read","mark the chart in person"):return
	var due:int=g.town.data.silver+g.saga.silver(174)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==175 and g.town.data.silver==due and l._pos().distance_to(point)<.2,"one reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(l.region==21 and l.kind=="city" and g.saga.current()==175 and not g.saga.ready() and l.sites.landmark.say==Star174.AFTER[side],"chart persists into Katya's chapter "+str(l.sites.landmark.say)):return
	for i in 2:
		await station151(keys[i])
		if not ok(g.notice==(Star174.SIGNS[side] if i else Star174.AFTER[side]) and g.town.data.silver==due,"return to the shore without a second reward "+g.notice):return
	print("STAR174 ",side," ",taps," taps ",reloads," DR34")
