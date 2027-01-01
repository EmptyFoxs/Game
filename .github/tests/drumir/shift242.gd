extends "bead242.gd"

func go():
	await start_eight(242,shift242)

var unfinished242:=0
var interrupted242:=false

# Choose a tool normally, then interrupt a physical action at the press.
# Keep the two durable choices. Pressure and a tilted ladle are transient.
func choose242(trace:bool,side:int):
	await super.choose242(trace,side)
	if not trace or not failed.is_empty():return
	var keys:=Bead242.SITES
	await station151(keys[3])
	if not failed.is_empty():return
	var tool:Dictionary=l.sites[keys[3]]
	var p:Vector2=tool.pos
	if side:
		steer180(p+Vector2.LEFT*.6)
		steer180(p)
		if not ok(tool.count==1 and not tool.ready,"tilt the ladle before switching "+str([tool.age,tool.ready])):return
	else:
		steer180(p+Vector2.RIGHT*.58)
		for j in 47:frame_inside()
		steer180(p)
		if not ok(tool.age>1. and not tool.ready,"partly compress the felt before switching "+str([tool.age,tool.ready])):return
	var feet:Vector2=l._pos()
	var cash:int=g.town.data.silver
	for active_trace in [false,true]:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		for restored in 2:
			if restored:await portable67()
			if not failed.is_empty():return
			var s=g.saga
			if not ok(l.kind=="forge" and l.region==34 and l._pos().distance_to(feet)<.2 and not w.travel_target,"keep both feet at the press"):return
			if not ok(s.tracing==active_trace and l.saga_site()==(keys[3] if active_trace else "exit") and not l.sites.has("fit34_work"),"restore selected goal at the press "+str([active_trace,restored,l.saga_site()])):return
			if not ok(l.sites.has(keys[2])==active_trace and l.sites.has(keys[3])==active_trace,"no stale drawer or press after switching"):return
			if not ok(Bead242.stage(s)==unfinished242 and Bead242.stage(s,969)==2+2*side and Bead242.result(s,968)<0 and Bead242.result(s,969)<0,"both interrupted jobs kept separately"):return
			if not ok(s.paid==242 and not s.main_count and not s.trace_count and not s.ready() and not s.receipt and g.town.data.silver==cash,"changing leads cannot complete either task"):return
	tool=l.sites[keys[3]]
	if not ok(tool.tool.visible and is_zero_approx(tool.age) and not tool.count and not tool.ready,"reload releases the press or ladle"):return
	await press("nearby")
	if not ok(Bead242.stage(g.saga,969)==2+2*side and not g.saga.ready(),"resume requires a fresh physical action"):return
	interrupted242=true

func shift242(side:int):
	interrupted242=false
	var cash:int=g.town.data.silver
	var keys:=Bead242.SITES
	await choose242(false,side)
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[side]].pos
	if side:
		await station151(keys[1])
		steer180(p+Vector2.LEFT*.58)
		await press("nearby")
		if not ok(l.sites[keys[1]].age>0.,"leave while the pan swings"):return
	else:
		for axis in [Vector2.LEFT,Vector2.ZERO,Vector2.RIGHT]:steer180(p+axis*.58)
		await press("nearby")
	unfinished242=5 if side else 3
	if not ok(Bead242.stage(g.saga)==unfinished242 and not g.saga.ready(),"leave before securing the clasp or ringing both pans"):return
	await venue("exit")
	await hollow242(1-side)
	if not failed.is_empty():return
	if not ok(interrupted242 and l.kind=="city" and l.saga_site()=="inn" and g.saga.decision==side and not g.saga.ready(),"finish the independent clue then walk to the inn"):return
	await venue("inn")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[side] and Bead242.result(g.saga,969)==1-side and Bead242.stage(g.saga)==unfinished242 and g.saga.paid==242 and g.town.data.silver==cash,"return to the interrupted inn action without payment"):return
	await station151(keys[side])
	if side:
		steer180(p+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(Bead242.stage(g.saga)==5 and not l.sites[keys[1]].ready,"the first pan stopped while we were away"):return
		for d in [-1,1]:
			steer180(p+Vector2.RIGHT*d*.58)
			await press("nearby")
		if not ok(Bead242.stage(g.saga)==6,"distract the guard again"):return
		await station151(keys[0])
		var elk:Dictionary=l.sites[keys[0]]
		steer180(elk.pos+Vector2.UP*.62)
		for j in 330:
			if elk.ready:break
			frame_inside()
	else:
		for axis in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:steer180(p+axis*.58)
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Bead242.result(g.saga,968)==side,"finish at Elkil after changing leads"):return
	var due:int=cash+g.saga.silver(242)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==243 and s.paid==243 and g.town.data.silver==due and s.traces.get(242)==side and Bead242.result(s,968)==side and Bead242.result(s,969)==1-side and not s.ready() and not w.travel_target,"one payment and both independent outcomes"):return
	print("SHIFT242 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
