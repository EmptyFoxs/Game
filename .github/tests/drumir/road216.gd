extends "cross215.gd"

# Keep the live hero from the roots until reaching the buried pick.
# Walking, loading and changing leads must leave the grille untouched.
func go():
	await start_eight(215,road216)

func intact216(side:int,shadow:int)->bool:
	var s=g.saga
	if not ok(s.active and s.paid==216 and s.current()==216 and not s.ready() and not s.receipt and not s.trace_count and not s.main_count,"the pick is still buried"):return false
	if not ok(s.promise(220)==side and s.promise(222)==shadow and s.traces.get(215)==1-shadow,"keep two outstanding promises"):return false
	return ok(Eyes215.result(s,860)==side and Eyes215.result(s,861)==shadow and w.travel_target==null,"the seed and roots persist")

func road216(side:int):
	await eyes215(side)
	await journey216(side,side)

func journey216(side:int,shadow:int):
	if not failed.is_empty() or not intact216(side,shadow):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==16,"leave the first city"):return
	var gate:Vector2=w.center(8)+l.DOOR
	var start:=length_m
	var edges:=crossings
	var before:Vector2=w.pos()
	for p in [Vector2(-117,-165),Vector2(-25,-147),Vector2(59,-89),Vector2(145,-9),Vector2(273,44),Vector2(421,106),Vector2(538,121),Vector2(646,130),Vector2(682,144)]:
		await road(p,"wild forest "+str(p))
		if not failed.is_empty() or not intact216(side,shadow):return
		if p==Vector2(273,44):
			await transfer169()
			if not failed.is_empty() or not intact216(side,shadow):return
	await road(gate,"Wild Forest","door8")
	if not failed.is_empty() or not intact216(side,shadow):return
	if not ok(l.active and l.kind=="city" and l.region==8 and length_m-start>=before.distance_to(gate)-2. and crossings>edges,"enter the forest on foot"):return
	var feet:Vector2=l._pos()
	for tracing in [true,false]:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact216(side,shadow):return
		if not ok(l._pos().distance_to(feet)<.2 and g.saga.tracing==tracing and l.saga_site()==("forge" if tracing else "dungeon"),"select the smith or the grate in place "+str([g.saga.goal(),l.saga_site()])):return
		await portable67()
		if not failed.is_empty() or not intact216(side,shadow):return
		if not ok(l.region==8 and l.kind=="city" and l._pos().distance_to(feet)<.2 and g.saga.tracing==tracing,"resume at the gate"):return
	print("ROAD216 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
