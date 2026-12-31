extends "shoring167.gd"

const Kitchen168=preload("res://saga/kitchen168.gd")

func rescue167(side:int):
	await super.rescue167(side)
	if failed.is_empty():await cook168(side)

func check168(room:String)->bool:
	if not ok(l.active and l.region==16 and l.kind==room and Kitchen168.live(g.saga),"no credit for entering "+room):return false
	var start:=3 if room=="cellar" else 0
	for key in Kitchen168.SITES.slice(start,start+3):
		if not ok(l.sites.has(key),"kitchen station "+key):return false
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"walk to "+key):return false
		for other in l.sites:
			if other!=key and not ok(p.distance_to(l.sites[other].pos)>=1.85,"separate "+key+" from "+other):return false
	return true

func cellar168(side:int):
	var keys:=Kitchen168.SITES
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready(),"start the cook's key on foot"):return
	if l.kind=="castle":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="cellar","cellar door on the square "+l.saga_site()):return
	await venue("cellar")
	if not check168("cellar"):return
	await station151(keys[3])
	if not ok(not Kitchen168.stage(g.saga,673) and not g.saga.ready(),"no bare hands in boiling fat"):return
	await station151(keys[4+side])
	if not ok(Kitchen168.stage(g.saga,673)==1+2*side and l.saga_site()==keys[3],"choose tool before rendering"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[4+side]) and l.saga_site()==keys[3] and not g.saga.ready(),"reload with sieve or brine"):return
	await station151(keys[3])
	var n:=Kitchen168.stage(g.saga,673)
	if not ok((n>3 if side else n==2) and l.saga_site()==keys[4+side],"take a single key from the pot"):return
	for j in 625:frame_inside()
	if side:
		if not ok(not Kitchen168.stage(g.saga,673) and not g.saga.ready(),"thawed key cannot lift the gate"):return
		await station151(keys[5])
		await station151(keys[3])
	else:
		if not ok(Kitchen168.stage(g.saga,673)==2,"key in the net survives indefinitely"):return
	await station151(keys[5-side])
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(673),"key does not fit the wrong gate"):return
	await view159("kitchen168-cellar-"+str(side))
	await station151(keys[4+side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(673)==[16,"cellar",side] and not g.saga.witness.progress.has(673),"water diversion "+g.notice):return
	var spot:Vector2=l._pos()
	var money:int=g.town.data.silver
	if not ok(not g.hud.zones.has("saga_care" if side else "saga_watch"),"cannot claim the other diversion"):return
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and g.saga.paid==168 and g.town.data.silver==money and l._pos().distance_to(spot)<.2,"credit only the trace in place"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func castle168(side:int):
	var keys:=Kitchen168.SITES
	if not ok(l.kind=="city" and l.saga_site()=="castle","palace on foot "+l.saga_site()):return
	await venue("castle")
	if not check168("castle"):return
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Kitchen168.stage(g.saga),"bell alone cannot settle the kitchen"):return
	await station151(keys[side])
	if not ok(Kitchen168.stage(g.saga)>0 and not g.saga.ready(),"start work at the kitchen "+g.notice):return
	if side:
		await station151(keys[1])
		if not ok(Kitchen168.stage(g.saga)<Kitchen168.STIR,"stirring too early does not help"):return
		for j in 330:frame_inside()
		if not ok(not Kitchen168.stage(g.saga) and not g.saga.ready(),"burnt broth leaves the watch hungry"):return
	else:
		for j in 60:frame_inside()
		if not ok(l.sites[keys[0]].cook.position.x<2. and l.sites[keys[0]].grille.position.y>2.,"cook runs while gate is open"):return
		await station151(keys[2])
		if not ok(not Kitchen168.stage(g.saga) and not g.saga.ready() and l.sites[keys[0]].grille.position.y==0.,"leaving the plate closes the gate"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Kitchen168.stage(g.saga)>0,"resume at the kitchen during work"):return
	for j in 144:frame_inside()
	await view159("kitchen168-castle-"+str(side))
	if side:
		if not ok(Kitchen168.stage(g.saga)>=Kitchen168.STIR and l.sites[keys[1]].state==4,"visible signal to stir"):return
		await station151(keys[1])
	else:
		for j in 60:frame_inside()
	if not ok(Kitchen168.stage(g.saga)==(Kitchen168.SERVE if side else Kitchen168.SAFE) and not g.saga.ready() and l.saga_site()==keys[2],"finish at the spit "+g.notice):return
	await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(672)==[16,"castle",side] and not g.saga.witness.progress.has(672),"bell after the work "+g.notice):return

func cook168(side:int):
	if not ok(Choir166.in_room(l) and g.saga.current()==168 and g.saga.paid==168,"start in the First City"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await cellar168(1-side)
		else:await castle168(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no vote can undo the work"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(168)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==169 and g.saga.answers[168]==side and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"settle in place once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	for room in [l.kind,"castle" if l.kind=="cellar" else "cellar"]:
		if l.kind=="city":await venue(room)
		if not failed.is_empty():return
		var trace:bool=room=="cellar"
		await station151(Kitchen168.SITES[5-side if trace else side])
		if not ok(g.saga.current()==169 and g.town.data.silver==due and g.notice==(Kitchen168.SIGNS[1-side] if trace else Kitchen168.AFTER[side]),"both changes persist "+room+" "+g.notice):return
		await venue("exit")
	if not ok(Choir166.in_room(l) and not g.saga.ready() and g.saga.current()==169,"leave by the same town doors"):return
	print("KITCHEN168 ",side," ",taps," taps ",reloads," DR34")
