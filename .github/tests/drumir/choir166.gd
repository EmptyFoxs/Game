extends "herb165.gd"

const Choir166=preload("res://saga/choir166.gd")

func route164(side:int):
	await super.route164(side)
	if failed.is_empty():await tune166(side)

func extra166(_side:int):pass

func tune166(side:int):
	if not ok(Choir166.in_room(l) and g.saga.current()==166 and g.saga.paid==166,"back in the First City for Eilistraee"):return
	await extra166(side)
	if not failed.is_empty():return
	if not ok(Choir166.live(g.saga) and l.sites.has_all(Choir166.SITES) and not g.saga.plaza.here(g.saga),"physical rescue, no court quiz"):return
	for k in Choir166.SITES:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"instrument reachable "+k):return
		for other in l.sites:
			if k!=other and not ok(p.distance_to(l.sites[other].pos)>=1.85,"distinct instrument "+k+" "+other):return
	await station151("landmark")
	if not ok(g.page=="" and not g.saga.ready() and not Choir166.stage(g.saga),"the slab alone tells us nothing"):return
	var key:String=Choir166.SITES[side]
	await station151(key)
	if not ok(Choir166.stage(g.saga)>0 and l.sites[key].wave.visible,"instrument sounds on touch "+g.notice):return
	if side:
		await station151("landmark")
		if not ok(not Choir166.stage(g.saga) and not g.saga.ready(),"moving interrupts the whisper"):return
	else:
		for j in 570:frame_inside()
		if not ok(not Choir166.stage(g.saga) and not l.sites[key].wave.visible,"drum echo expires"):return
		await station151("landmark")
		if not ok(not g.saga.ready() and not g.saga.witness.history.has(664),"expired echo cannot identify the trapped voices"):return
	await station151(key)
	if not ok(l.nearest()==key,"retain the action at the instrument when a pedestrian passes"):return
	await view159("choir166-"+str(side))
	if side:
		for j in 76:frame_inside()
		var quiet:bool=g.saga.witness.history.get(665)==[16,"cellar",0]
		if not ok((Choir166.stage(g.saga)==Choir166.HEARD)==quiet,"draining the pipes makes the whisper audible sooner"):return
		for j in 74:frame_inside()
		if not ok(Choir166.stage(g.saga)==Choir166.HEARD and not l.sites[key].wave.visible,"waiting in silence locates Ruata"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()=="landmark" and not g.saga.ready() and l.near(key),"after DR34 carry the news to the slab"):return
	if side:
		for j in 600:frame_inside()
		if not ok(Choir166.stage(g.saga)==Choir166.HEARD,"a whisper has no time limit"):return
	await station151("landmark")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(664)==[16,"city",side] and not Choir166.stage(g.saga) and g.saga.encounter()[0]=="read","rescue by sound "+g.notice):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(166)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==167 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"the search pays once at the slab"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(key)
	if not ok(g.notice==Choir166.AFTER[side] and g.saga.current()==167 and g.town.data.silver==due and not g.saga.ready(),"the rescue crew stays at work after DR34"):return
	await view159("choir166-rescue-"+str(side))
	print("CHOIR166 ",side," ",taps," taps ",reloads," DR34")
