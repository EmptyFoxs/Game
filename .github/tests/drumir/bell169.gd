extends "flood169.gd"

const Toll169=preload("res://saga/bell169.gd")

func play169(side:int):
	await super.play169(side)
	if not failed.is_empty():return
	var report:String=g.saga.echo(170)
	ok(Toll169.AFTER[1-side] in report and Flood.AFTER[side] in report,"both choices remembered in the next chapter")

func wait169(crest:bool):
	# Wait on the real room clock with enough time left for the touch.
	# Neither the clock nor the witness ledger is set by this test.
	for j in 500:
		if not failed.is_empty():return
		var phase:float=l.sites[Toll169.SITES[0]].elapsed
		if Toll169.high(l)==crest and fmod(phase,Toll169.HALF)<1.5:return
		frame_inside()
	ok(false,"tide never reached "+str(crest))

func extra169(rescue:int):
	var side:=1-rescue
	if not failed.is_empty():return
	var start:Vector2=w.pos()
	var window:=Flood.window(g.saga)
	var reach:=Flood.reach(g.saga)
	var keys:=Toll169.SITES
	var id:=Toll169.KEY
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(w.active and not l.active and w.pos().distance_to(start)<.3 and Toll169.live(g.saga),"selecting the bell leaves us outside"):return
	await road(w.center(7)+l.DEPTH,"Frontier cistern","depth7")
	if not failed.is_empty():return
	if not ok(Toll169.in_room(l) and l.sites.has_all(keys) and not g.saga.ready() and not l.sites.has("fit34_work"),"three stations under Frontier"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","find the grille before the bell "+l.saga_site()):return
		await use130("secret")
	if not failed.is_empty():return
	if not ok(l.done("secret") and g.page=="" and not g.saga.ready() and not g.saga.witness.history.has(id) and l.saga_site()==keys[0],"opening the grille alone is not a signal"):return
	var stations:={}
	for key in keys:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"walk to "+key):return
		stations[key]=p
	await use130(keys[2])
	if not ok(not Toll169.stage(g.saga),"no knot without the cord"):return
	if side:
		await use130(keys[1])
		if not ok(Toll169.stage(g.saga)==3 and l.saga_site()==keys[2],"carry cord from entrance"):return
		await use130(keys[2])
	else:
		await use130(keys[0])
		if not Toll169.stage(g.saga):
			wait169(false)
			await use130(keys[0])
	if not failed.is_empty():return
	var n:=Toll169.stage(g.saga)
	if not ok((n in [4,5] if side else n in [1,2]) and not g.saga.ready(),"unfinished warning "+str([n,g.notice])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and Toll169.stage(g.saga)==n and l.near(keys[2 if side else 0]),"keep the unfinished work in DR34"):return
	for k in keys:
		if not ok(l.sites.has(k) and l.sites[k].pos.distance_to(stations[k])<.01,"stable instrument "+k):return
	if side:
		wait169(n==4)
		if not ok(l.nearest()==keys[2] and l.sites[keys[2]].title.begins_with("Жди"),"wait at the gauge"):return
		await press("nearby")
		if not ok(Toll169.stage(g.saga)==n,"same water level earns no second knot"):return
		wait169(n==5)
		if not ok(l.sites[keys[2]].title.ends_with("узел"),"visible second knot"):return
		await press("nearby")
		if not ok(Toll169.stage(g.saga)==6 and l.saga_site()==keys[1] and not g.saga.ready(),"both knots still need comparison"):return
		await view159("bell169-cord")
		await use130(keys[1])
	else:
		wait169(true)
		if not ok(l.nearest()==keys[0] and l.sites[keys[0]].title=="Колокол · жди","visible cue for the rising water"):return
		await press("nearby")
		if not ok(Toll169.stage(g.saga)==2 and not g.saga.ready(),"the rising water muffles a second strike"):return
		wait169(false)
		await view159("bell169-ebb")
		if not ok(l.nearest()==keys[0] and l.sites[keys[0]].title=="Колокол · бей!","visible cue without sound"):return
		await press("nearby")
	if not failed.is_empty():return
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(id)==[7,"dungeon",side] and not g.saga.witness.progress.has(id),"report from Frontier "+g.notice):return
	var here:Vector2=l._pos()
	var cash:int=g.town.data.silver
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and g.saga.paid==169 and g.town.data.silver==cash and here.distance_to(l._pos())<.22,"report does not finish the rescue or leave the room"):return
	await press("saga_close")
	await portable67()
	if not failed.is_empty():return
	await use130(keys[0])
	if not ok(g.notice==Toll169.AFTER[side] and g.town.data.silver==cash and not g.saga.ready(),"remember warning without reward "+g.notice):return
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(7)+l.DEPTH)<6. and g.saga.current()==169,"return to the same entrance on foot"):return
	if not ok(Flood.window(g.saga)==window+10*side and Flood.reach(g.saga)==reach+.5*(1-side),"only the chosen strategy benefits on the surface"):return
	print("BELL169 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
