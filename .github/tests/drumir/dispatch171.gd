extends "strand170.gd"

const Dispatch171=preload("res://saga/dispatch171.gd")

func sea170(side:int):
	await super.sea170(side)
	if failed.is_empty():await dispatch171(side)

func dispatch171(side:int):
	var keys:=Dispatch171.SITES
	await road(w.center(7)+l.DOOR,"Akimov","door7")
	if not failed.is_empty():return
	if not ok(l.region==7 and l.kind=="city" and not l.sites.has(keys[0]) and not g.saga.ready(),"no rescue before the interview"):return
	if side:
		await venue("guard1")
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.page=="saga" and g.saga.accounts.told.get(171)==side and not g.saga.ready() and Dispatch171.stage(g.saga)==1,"conversation alone cannot finish dispatch "+str([g.page,g.notice,g.saga.accounts.told.get(171)])):return
	await press("saga_close")
	if not ok(l.sites.has_all(keys.slice(0,3)) and l.saga_site()==keys[0],"three dispatch sites "+str([l.sites.keys(),l.saga_site()])):return
	var points:=[]
	for key in keys.slice(0,3):
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"reach "+key):return
		points.append(p)
	await station151(keys[2])
	if not ok(not g.saga.ready() and Dispatch171.stage(g.saga)==1,"guard post alone is not enough"):return
	await station151(keys[side])
	var n:=Dispatch171.stage(g.saga)
	if not ok((n==Dispatch171.RADIO if side else n==Dispatch171.WALK),"choose rescue "+str(n)):return
	var frequency:=Dispatch171.frequency(g.saga)
	var pace:=Dispatch171.pace(g.saga)
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="city" and l.saga_site()=="castle","no teleport into the archive"):return
	await venue("castle")
	if not ok(l.kind=="castle" and l.sites.has_all(keys.slice(3)) and not g.saga.ready(),"real castle journal"):return
	await station151(keys[5 if side else 3])
	await portable67()
	if not failed.is_empty():return
	if not ok(Dispatch171.stage(g.saga,685)==(4 if side else 1) and Dispatch171.stage(g.saga)==n,"journal progress and street choice survive DR34"):return
	if side:
		await station151(keys[3])
		if Dispatch171.stage(g.saga,685)==4:
			for j in 150:
				if l.sites[keys[3]].get("cut",false):break
				frame_inside()
			await station151(keys[3])
	else:
		await station151(keys[3])
		if not ok(Dispatch171.stage(g.saga,685)==1,"one voice cannot speak for both"):return
		await station151(keys[4])
	if not ok(Dispatch171.stage(g.saga,685)==(5 if side else 3) and not g.saga.ready(),"both calls still need filing "+g.notice):return
	await view159("dispatch171-archive"+str(side))
	await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(685)==[7,"castle",side],"journal outcome "+g.notice):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==171 and not g.saga.ready() and g.saga.decision==1-side and Dispatch171.stage(g.saga)==n,"vote independent of tasks"):return
	await portable67()
	await station151(keys[5])
	if not ok(g.notice==Dispatch171.SIGNS[side],"read the saved record "+g.notice):return
	await venue("exit")
	if not ok(l.kind=="city" and l.sites.has_all(keys.slice(0,3)),"back to streets"):return
	for i in 3:
		if not ok(l.sites[keys[i]].pos.distance_to(points[i])<.01,"preserve street positions "+str([i,points[i],l.sites[keys[i]].pos])):return
	if side:
		if not ok(Dispatch171.frequency(g.saga)<frequency,"break in line narrows search"):return
		await station151(keys[2])
		if not ok(not g.saga.ready() and Dispatch171.stage(g.saga)==n,"no broadcast on the wrong channel"):return
		for j in 3:
			if Dispatch171.stage(g.saga)==Dispatch171.frequency(g.saga):break
			await station151(keys[1])
		if not ok(Dispatch171.stage(g.saga)==Dispatch171.frequency(g.saga),"tune relay"):return
	else:
		if not ok(Dispatch171.pace(g.saga)>pace,"matching names speeds the family"):return
		await station151(keys[0])
		await menu_action("guide_walk:"+keys[2])
		for j in 500:
			frame_inside()
			if Dispatch171.stage(g.saga)>55:break
		if not ok(Dispatch171.stage(g.saga)>55 and Dispatch171.stage(g.saga)<Dispatch171.HOME,"moving through the streets "+str(Dispatch171.stage(g.saga))):return
	var saved:=Dispatch171.stage(g.saga)
	if not side:
		await press("pause")
		await press("resume")
	await portable67()
	if not failed.is_empty():return
	if not ok(Dispatch171.stage(g.saga)==saved and not g.saga.ready(),"resume in street "+str([saved,Dispatch171.stage(g.saga)])):return
	await view159("dispatch171-street"+str(side))
	await station151(keys[2])
	if not side and not g.saga.ready():
		for j in 240:
			if Dispatch171.stage(g.saga)==Dispatch171.HOME:break
			frame_inside()
		await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(684)==[7,"city",side] and not g.saga.witness.progress.has(684),"dispatch result "+str([g.page,g.notice,Dispatch171.stage(g.saga)])):return
	var point:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(171)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==172 and g.town.data.silver==due,"one payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==172 and l.kind=="city" and l._pos().distance_to(point)<.22,"no transfer to next chapter"):return
	await portable67()
	await station151(keys[2])
	if not ok(g.notice==Dispatch171.AFTER[side] and g.town.data.silver==due,"return to the guard post "+g.notice):return
	print("DISPATCH171 ",side," ",taps," taps ",reloads," DR34")
