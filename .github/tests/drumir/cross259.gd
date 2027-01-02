extends "coin259.gd"

func go():
	await start_eight(256,cross259)

func cross259(side:int):
	await cross258(side)
	if not failed.is_empty():return
	await home259(side)

func home259(side:int):
	var archive:Dictionary=g.saga.witness.history.duplicate(true)
	var hour:int=g.saga.promise(260)
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==19 and not w.travel_target,"leave Branka on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var edges:=crossings
	var gate:Vector2=w.center(0)+l.DOOR
	for p in [Vector2(733,-335),Vector2(736,-318),Vector2(685,-310),Vector2(579,-274),Vector2(465,-240),Vector2(337,-186),Vector2(219,-139),Vector2(95,-85),Vector2(27,-18),gate]:
		await road(p,"Bright City "+str(p),"door0" if p==gate else "")
		if not failed.is_empty():return
		if p==Vector2(337,-186):
			var afloat:bool=w.sail()
			await transfer169()
			if not failed.is_empty() or not ok(afloat==w.sail(),"same surface on return"):return
		var s=g.saga
		if not ok(s.current()==259 and s.active and s.paid==259 and not s.ready() and s.promise(260)==hour and not w.travel_target and s.witness.history==archive,"do not spend the coin on the road"):return
	if not ok(l.active and l.region==0 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"walk home through the gate"):return
	await portable67()
	if not failed.is_empty():return
	await pair259(side,1-side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(260)==hour and g.saga.paid==260,"time and payment after the passage"):return
	for key in archive:
		if not ok(g.saga.witness.history.get(key)==archive[key],"archive "+str(key)):return
	print("CROSS259 ",side," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",taps," taps ",reloads," DR34 ",local_steps," steps")
