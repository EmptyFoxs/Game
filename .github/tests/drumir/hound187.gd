extends "snow186.gd"

const Hound187=preload("res://saga/hound187.gd")

func snow186(side:int):
	await super.snow186(side)
	if failed.is_empty():await hound187(side)

func brush187(side:int):
	var keys:=Hound187.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var spot:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and spot.distance_to(l._pos())<.2,"trace starts in the same hall"):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","find the real chest"):return
		await use130(keys[2])
		if not ok(not Hound187.stage(g.saga,749),"no cloth in a locked chest"):return
		var silver:int=g.town.data.silver
		await use130("chest")
		if not ok(g.town.data.silver>=silver+14,"ordinary chest loot remains available"):return
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[2],"chest alone gives no credit"):return
	await use130(keys[2])
	await portable67()
	if not failed.is_empty():return
	if not ok(Hound187.stage(g.saga,749)==1 and l.done("chest") and l.near(keys[2]),"carry the cloth after DR34"):return
	await view159("hound187-brush-"+str(side))
	await use130(keys[side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(749)==[25,"dungeon",side] and not Hound187.stage(g.saga,749),"cloth to hound or shaft"):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and spot.distance_to(l._pos())<.2,"independent clue decision"):return
	if not g.saga.ready():await press("saga_close")

func trail187(side:int):
	var keys:=Hound187.SITES
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","seek the real grate "+l.saga_site()):return
		await use130(keys[1-side])
		if not ok(not Hound187.stage(g.saga),"closed gate protects the trail"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and not g.saga.witness.history.has(748) and l.saga_site()==keys[1],"open grate alone gives no credit"):return
	await use130(keys[side])
	await use130(keys[1-side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Hound187.stage(g.saga)==(3 if side else 1) and l.done("secret") and l.near(keys[1-side]),"change plan and restore it in place"):return
	if side:
		await use130(keys[2])
		if not ok(Hound187.stage(g.saga)==4 and l.saga_site()==keys[1],"wool on brush"):return
		await use130(keys[1])
		if not ok(Hound187.stage(g.saga)==5 and l.saga_site()==keys[0],"cleaner busy with bait"):return
		await use130(keys[0])
		if not ok(not g.saga.ready() and Hound187.stage(g.saga)==5,"stay close for a full breath"):return
		var frames:=0
		while frames<200 and l.sites[keys[0]].nose<1.:
			frame_inside()
			frames+=1
		if not ok(l.sites[keys[0]].nose>=1.,"hound smells the trail"):return
		if g.saga.witness.history.get(749)==[25,"dungeon",0] and not ok(frames<=55,"scent saves time"):return
	else:
		await press("nearby")
		if not ok(Hound187.stage(g.saga)==1,"cannot lock the shaft off centre"):return
		var trap:Dictionary=l.sites[keys[1]]
		var initial:float=trap.drum.position.x
		for j in 240:
			if trap.aligned:break
			frame_inside()
		if not ok(trap.aligned and absf(initial-trap.drum.position.x)>.15 and l.nearest()==keys[1],"moving cleaner enters the notch"):return
		await view159("hound187-cleaner")
		await press("nearby")
		if not ok(Hound187.stage(g.saga)==2 and l.saga_site()==keys[0],"locked shaft protects the trail"):return
	await use130(keys[0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(748)==[25,"dungeon",side] and not Hound187.stage(g.saga),"hound found the door"):return

func hound187(side:int):
	if not ok(l.active and l.kind=="city" and l.region==25 and g.saga.current()==187 and Hound187.live(g.saga) and l.saga_site()=="dungeon","descend at White Watch"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Hound187.room(l) and l.sites.has_all(Hound187.SITES) and not l.sites.has("fit34_work"),"first ice gallery"):return
	var clue:=1-side
	for trace in [bool(side),not bool(side)]:
		if trace:await brush187(clue)
		else:await trail187(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both results in place, no lamps"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(187)
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"choose who keeps the mitten"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.deeds.get(187)==1-side and g.saga.promise(194)==1-side,"remember the mitten for the northern door"):return
	if not ok(g.saga.receipt and g.saga.paid==188 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one reward in the catacombs"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==188 and g.saga.traces.get(187)==1-clue and g.saga.witness.history.get(748)==[25,"dungeon",side] and g.saga.witness.history.get(749)==[25,"dungeon",clue],"both results survive DR34"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and l.done("chest") and l.sites.has_all(Hound187.SITES),"open locks and tools on return"):return
	for j in [0,2]:
		await use130(Hound187.SITES[j])
		if not j:await view159("hound187-return-"+str(side))
		if not ok(g.notice==(Hound187.AFTER[side] if not j else Hound187.SIGNS[clue]) and g.town.data.silver==due,"no duplicate reward on return "+g.notice):return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==25 and g.saga.active and g.saga.current()==188 and not g.saga.ready(),"leave for Anunakh"):return
	print("HOUND187 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
