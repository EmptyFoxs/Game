extends "bowl212.gd"

const Vow212=preload("res://saga/vow212.gd")

func go():
	await start_eight(212,shift212)

func switch212(cmd:String):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for k in [cmd,"saga_close"]:await press(k)
	if not ok(l.kind=="city" and l.region==18 and feet.distance_to(l._pos())<.2 and not g.saga.ready() and not g.saga.receipt and g.saga.paid==212 and w.travel_target==null,"switch without moving or collecting"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.kind=="city" and feet.distance_to(l._pos())<.2 and g.saga.current()==212 and not g.saga.ready() and g.saga.paid==212,"resume at the same spot")

func shift212(side:int):
	var bowl:=Bowl212.SITES
	var mirror:=Vow212.SITES
	var money:int=g.town.data.silver
	await station151(bowl[0])
	await station151(bowl[1])
	if not ok(Bowl212.stage(g.saga)==3 and not g.saga.ready(),"start the hourglass"):return
	await switch212("saga_oath")
	if not failed.is_empty():return
	if not ok(Vow212.live(g.saga) and not l.sites.has(bowl[0]) and l.saga_site()==Vow212.ROOMS[side],"park the bowl until returning"):return
	await venue(Vow212.ROOMS[side])
	await station151(mirror[1+side])
	await venue("exit")
	await station151(mirror[0])
	if not ok(Vow212.stage(g.saga)==2+2*side and not g.saga.ready(),"park the lock or water"):return
	await switch212("saga_fight")
	if not failed.is_empty():return
	if not ok(l.saga_site()==bowl[1] and Bowl212.stage(g.saga)==3 and not l.sites.has(mirror[0]),"unattended clock cannot finish"):return
	await switch212("saga_trace")
	if not failed.is_empty():return
	await venue("temple")
	await station151(bowl[3])
	await venue("exit")
	await switch212("saga_trace")
	if not failed.is_empty():return
	if not ok(l.saga_site()==bowl[1] and Bowl212.stage(g.saga,849)==1 and Vow212.stage(g.saga)==2+2*side,"three partial paths stay separate"):return
	await station151(bowl[1])
	for j in 210:frame_inside()
	if not ok(Bowl212.stage(g.saga)==4 and not g.saga.ready(),"finish waiting only in person"):return
	await station151(bowl[0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(848)==[18,"city",1],"only the clock wins"):return
	for cmd in ["saga_pick0","saga_pick"+str(side),"saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==213 and s.paid==213 and g.town.data.silver==money+s.silver(212) and s.promise(222)==side and not s.used_paths.has(212) and not s.traces.has(212),"one award, no unfinished promise or testimony"):return
	for k in [848,849,850]:
		if not ok(not s.witness.progress.has(k) and s.witness.history.has(k)==(k==848),"retire all partial work "+str(k)):return
	print("SHIFT212 ",side," ",reloads," DR34 ",taps," taps")
