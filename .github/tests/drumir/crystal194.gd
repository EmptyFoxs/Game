extends "cross194.gd"

const Crystal194=preload("res://saga/crystal194.gd")

func lait193(side:int):
	await super.lait193(side)
	if failed.is_empty():await crystal194(side)

func marks194(i:int):
	var key:String=Crystal194.SITES[i]
	var item:Dictionary=l.sites[key]
	if not ok(l.nearest()==key and not item.aligned,"start outside the notch "+str([key,l.nearest()])):return
	await press("nearby")
	if not ok(Crystal194.stage(g.saga,Crystal194.job(g.saga))==1 and not g.saga.ready(),"no instant credit by tapping"):return
	for step in 220:
		if item.aligned:break
		frame_inside()
	if not ok(item.aligned and l.nearest()==key and l._pos().distance_to(item.pos)<2.5,"wait until the opening is safe"):return
	if i:
		if not ok(item.parts[0].visible and item.parts[1].visible,"two Chimeras at the grille"):return
		await view159("crystal194-eyes")
	else:
		if not ok(item.parts[1].position.x>.24 and item.parts[0].position.x<-.24,"fork opens physically"):return
		await view159("crystal194-lever")
	await press("nearby")

func chimeras194(side:int):
	var keys:=Crystal194.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var origin:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(origin)<.2,"trace without teleport"):return
	await use130(keys[3 if not side else 0])
	if side:
		await use130(keys[2])
		if not ok(Crystal194.stage(g.saga,777)==4 and l.saga_site()==keys[1],"seal the stern first"):return
		await use130(keys[2])
		if not ok(Crystal194.stage(g.saga,777)==4 and not g.saga.ready(),"same crack cannot count twice"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Crystal194.stage(g.saga,777)==(4 if side else 1) and l.near(keys[2 if side else 3]),"preserve the first seal or the call"):return
	if side:await use130(keys[1])
	else:await marks194(3)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(777)==[25,"dungeon",side] and not Crystal194.stage(g.saga,777),"two Chimeras driven off"):return
	origin=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and origin.distance_to(l._pos())<.2,"accept the clue here"):return
	if not g.saga.ready():await press("saga_close")

func fork194(side:int):
	var keys:=Crystal194.SITES
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","grate comes first"):return
		await use130(keys[0])
		if not ok(not Crystal194.stage(g.saga),"lever inactive behind grate"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[0],"lifting grate alone does not pay"):return
	await use130(keys[1-side])
	await use130(keys[side])
	if not ok(Crystal194.stage(g.saga)==(3 if side else 1),"change method by hand"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Crystal194.stage(g.saga)==(3 if side else 1),"carry weight or move lever after DR34"):return
	if side:
		await use130(keys[2])
		if Crystal194.result(g.saga,777)==1:
			if not ok(Crystal194.stage(g.saga)==5,"ice brings up the second weight"):return
		else:
			if not ok(Crystal194.stage(g.saga)==6 and l.saga_site()==keys[1],"bring back the second weight"):return
			await use130(keys[1])
		if not ok(Crystal194.stage(g.saga)==5 and l.saga_site()==keys[0],"weights balanced"):return
		await view159("crystal194-weight")
		await use130(keys[0])
	else:
		await marks194(0)
		if not ok(Crystal194.stage(g.saga)==2 and l.saga_site()==keys[1],"close safety clasp after locking"):return
		await use130(keys[1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(776)==[25,"dungeon",side] and not Crystal194.stage(g.saga),"safe passage for the ship"):return

func crystal194(side:int):
	if not ok(l.kind=="city" and l.region==25 and Crystal194.live(g.saga) and l.saga_site()=="dungeon","descend below White Watch in person"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Crystal194.room(l) and l.sites.has_all(Crystal194.SITES) and not l.sites.has("fit34_work"),"first floor, tools placed alongside past tracks "+str(l.sites.keys())):return
	for trace in [bool(side),not bool(side)]:
		if trace:await chimeras194(side)
		else:await fork194(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","real lever replaces the lights"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(194)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==195 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"one payment under the pier"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==195 and g.saga.traces.get(194)==1-side and Crystal194.result(g.saga,776)==side and Crystal194.result(g.saga,777)==side,"both results survive"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and l.sites.has_all(Crystal194.SITES),"permanent opening on return"):return
	for j in [0,3]:
		await use130(Crystal194.SITES[j])
		if not ok(g.notice==(Crystal194.SIGNS[side] if j else Crystal194.AFTER[side]) and g.town.data.silver==due,"visit without payment "+g.notice):return
		if not j:await view159("crystal194-open"+str(side))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==25 and g.saga.current()==195 and not g.saga.ready(),"continue to Zena in the same town"):return
	print("CRYSTAL194 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
