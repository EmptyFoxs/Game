extends "sand176.gd"

const Nata177=preload("res://saga/nata177.gd")

func sand176(side:int):
	await super.sand176(side)
	if failed.is_empty():await nata177(side)

func nata177(side:int):
	await road(Vector2(-449.,240.),"From the beach")
	await road(w.center(21)+l.DOOR,"Reenter port","door21")
	if not failed.is_empty():return
	if not ok(l.region==21 and l.kind=="city" and Nata177.live(g.saga) and not g.saga.main_count,"arrive under own control"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await cargo177(side)
		else:await scent177(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and not g.saga.tracing and g.saga.ready() and g.saga.encounter()[0]=="read","physical rescue replaces ferry puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(177)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"family signal remains a separate decision"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.deeds.get(177)==1-side,"remember the signal for the next crossing"):return
	if not ok(g.saga.receipt and g.saga.paid==178 and g.town.data.silver==due and l._pos().distance_to(point)<.2,"one payment where the rescue ended"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	for room in [l.kind,"cellar" if l.kind=="inn" else "inn"]:
		if l.kind=="city":await venue(room)
		if not failed.is_empty():return
		var trace:bool=room=="cellar"
		await station151(Nata177.SITES[3 if trace else 1])
		var line:String=Nata177.SIGNS[side] if trace else Nata177.AFTER[side]
		if not ok(g.notice==line and g.town.data.silver==due and g.saga.current()==178,"see the results on return "+g.notice):return
		await venue("exit")
	if not ok(l.kind=="city" and l.region==21 and g.page=="" and not g.saga.ready(),"Orcus waits beyond the inn"):return
	print("NATA177 ",side," ",taps," taps ",reloads," DR34 ",snappedf(length_m,.01)," m")

func visit177(room:String):
	if not ok(l.kind=="city" and l.saga_site()==room,"walk to "+room+" from "+l.kind+" via "+l.saga_site()):return
	await venue(room)
	if not ok(l.kind==room and not g.saga.ready() and Nata177.live(g.saga),"no entry credit in "+room):return
	var index:=3 if room=="cellar" else 0
	for key in Nata177.SITES.slice(index,index+3):
		if not ok(l.sites.has(key),"missing station "+key):return
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"way to "+key):return
		for other in l.sites:
			if key!=other and not ok(p.distance_to(l.sites[other].pos)>1.85,"site overlap "+key+" "+other):return

func cargo177(side:int):
	var keys:=Nata177.SITES
	var point:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(point)<.2,"turn to the cargo without moving"):return
	if l.kind=="inn":await venue("exit")
	await visit177("cellar")
	if not failed.is_empty():return
	await station151(keys[3])
	if not ok(not Nata177.stage(g.saga,709) and not g.saga.ready(),"empty step cannot feed the queue"):return
	await station151(keys[4+side])
	if not ok(Nata177.stage(g.saga,709)==(5 if side else 1) and l.saga_site()==keys[3],"prepare cloth or flour"):return
	if not side:
		for n in [2,3]:
			await station151(keys[3])
			if not ok(Nata177.stage(g.saga,709)==n and not g.saga.ready(),"one portion left"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Nata177.stage(g.saga,709)==(5 if side else 3),"preserve cargo after transfer"):return
	await view159("nata177-cargo"+str(side))
	await station151(keys[3])
	if not side:
		if not ok(Nata177.stage(g.saga,709)==4 and not g.saga.ready(),"bowls still at the step"):return
		await station151(keys[4])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(709)==[21,"cellar",side],"record the cargo where it was hidden "+g.notice):return
	var cash:int=g.town.data.silver
	point=l._pos()
	if not ok(not g.hud.zones.has("saga_care" if side else "saga_watch"),"cannot reverse an actual distribution"):return
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and g.town.data.silver==cash and l._pos().distance_to(point)<.2,"report without collecting another payment"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func scent177(side:int):
	var keys:=Nata177.SITES
	await visit177("inn")
	if not failed.is_empty():return
	await station151(keys[2])
	if not ok(not Nata177.stage(g.saga) and not g.saga.ready(),"hound needs a scent"):return
	await station151(keys[side])
	if not ok(Nata177.stage(g.saga)==(4 if side else 1),"choose the scarf or scroll"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Nata177.stage(g.saga)==(4 if side else 1),"same instrument after DR34"):return
	if side:
		await station151(keys[1])
		if not ok(Nata177.stage(g.saga)==4,"no mirage yet"):return
		for frame in 240:
			if l.sites[keys[1]].lit:break
			frame_inside()
		if not ok(l.sites[keys[1]].prop.visible,"real blue double"):return
		await view159("nata177-mirage")
		await station151(keys[1])
		if not ok(Nata177.stage(g.saga)==5,"dog followed the double"):return
		await station151(keys[0])
	else:
		await station151(keys[2])
		for frame in 70:frame_inside()
		if not ok(Nata177.stage(g.saga)==2,"dog needs an actual lead"):return
		await station151(keys[1])
		for frame in 90:frame_inside()
		if not ok(Nata177.stage(g.saga)==3 and l.sites[keys[2]].prop.position.x>1.,"scent leads the hound on foot "+str(l._pos())):return
		await view159("nata177-hound")
		await station151(keys[1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(708)==[21,"inn",side],"the rescue occurred inside the inn "+g.notice):return
