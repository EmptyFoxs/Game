extends "debt244.gd"

func go():
	await start_eight(244,shift244)

# Leave through the real pause menu and import the portable data only after
# destroying the old profile. Pending gestures belong to the old scene.
func transfer244():
	for cmd in ["pause","title"]:await press(cmd)
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile at title screen"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var decoded=codec.decode(code)
	if not ok(code.begins_with("DR34.") and decoded!=null,"portable work in progress"):return
	await retire()
	if not ok(decoded.save(save)==OK,"import after unloading the old scene"):return
	await launch()
	await press("continue")
	reloads+=1

func switch244(side:int,trace:bool,stone:int):
	var keys:=Debt244.SITES
	var feet:Vector2=l._pos()
	var purse:int=g.town.data.silver
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	for resume in 2:
		if resume:await transfer244()
		if not failed.is_empty():return
		var s=g.saga
		if not ok(l.region==35 and l.kind=="city" and l._pos().distance_to(feet)<.2 and not w.travel_target,"stay in the same street"):return
		if not ok(s.current()==244 and s.tracing==trace and not s.ready() and not s.receipt and s.paid==244 and not s.main_count and not s.trace_count and purse==g.town.data.silver,"switch without payment or credit"):return
		if not ok(Debt244.stage(s)==2+side and Debt244.stage(s,977)==stone and Debt244.result(s,976)<0 and Debt244.result(s,977)<0,"keep two incomplete objectives "+str([s.witness.progress,stone])):return
		var destination:String=("companion" if not stone else keys[3]) if trace else keys[1]
		if not ok(l.saga_site()==destination and s.instructions()==Debt244.hint(s) and not s.plaza.live(s) and not s.accounts.live(s),"only the selected route and hint "+str([l.saga_site(),s.instructions()])):return
		for i in 4:
			if not ok(l.sites.has(keys[i])==(trace==(i==3)),"no alternate tools in the square "+keys[i]):return
		if trace and not ok(l.visitor=="Квазимодо" and l.sites.companion.title==l.visitor,"the master is present, no stale action"):return

func shift244(side:int):
	var keys:=Debt244.SITES
	var purse:int=g.town.data.silver
	await station151("landmark")
	await station151(keys[2*side])
	await station151(keys[1])
	if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[1]]
	if side:
		steer180(a.pos+Vector2.RIGHT*.6)
		for j in 70:frame_inside()
		steer180(a.pos)
	else:
		for offset in [Vector2.UP*.55,Vector2.DOWN*.46,Vector2(-.59,.46)]:steer180(a.pos+offset)
	if not ok(a.ready and a.title==("Снять штифт" if side else "Закрепить"),"interrupt at the final gesture"):return
	await switch244(side,true,0)
	if not failed.is_empty():return
	await station151("companion")
	await station151(keys[3])
	if not failed.is_empty():return
	steer180(l.sites[keys[3]].pos+Vector2.RIGHT*(-.59 if side else .59))
	await press("nearby")
	if not ok(Debt244.stage(g.saga,977)==3-side,"choose a separate tool at the plaque"):return
	if not side:
		steer180(l.sites[keys[3]].pos+Vector2.LEFT*.6)
		if not ok(absi(l.sites[keys[3]].count) in [1,2],"interrupt the first rubbing"):return
	await switch244(side,false,3-side)
	if not failed.is_empty():return
	a=l.sites[keys[1]]
	if not ok(a.tool.visible and not a.ready and not a.count and is_zero_approx(a.age) and a.title not in ["Закрепить","Снять штифт"],"a saved tool does not complete a gesture"):return
	await station151(keys[1])
	if not ok(not g.saga.ready() and Debt244.result(g.saga,976)<0,"the old gesture cannot finish the ruby"):return
	await switch244(side,true,3-side)
	if not failed.is_empty():return
	a=l.sites[keys[3]]
	if not ok(a.tool.visible and not a.ready and not a.count,"no stale charcoal or chisel stroke"):return
	await station151(keys[3])
	if not failed.is_empty():return
	if Debt244.stage(g.saga,977)==3-side:
		if side:
			steer180(a.pos)
			for j in 150:
				if a.ready:break
				frame_inside()
		else:
			for x in [-.6,.6,-.6]:steer180(a.pos+Vector2.RIGHT*x)
		if not ok(a.ready,"fresh work on the plaque"):return
		await press("nearby")
	if not ok(Debt244.stage(g.saga,977)==5-side and l.saga_site()=="companion","report the recovered work"):return
	await station151("companion")
	if not ok(g.page=="saga" and g.saga.ready() and Debt244.result(g.saga,977)==1-side,"master sees the correct inscription"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await transfer244()
	if not failed.is_empty():return
	if not ok(not g.saga.tracing and g.saga.decision==side and Debt244.stage(g.saga)==2+side and not g.saga.ready() and l.saga_site()==keys[1],"restore the interrupted main action after helping the master"):return
	await station151(keys[1])
	if not failed.is_empty():return
	a=l.sites[keys[1]]
	if side:
		steer180(a.pos+Vector2.RIGHT*.6)
		for j in 70:frame_inside()
		steer180(a.pos)
	else:
		for offset in [Vector2.UP*.55,Vector2.DOWN*.46,Vector2(-.59,.46)]:steer180(a.pos+offset)
	if not ok(a.ready,"repeat the interrupted gesture"):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Debt244.result(g.saga,976)==side,"resolve only after the repeated gesture"):return
	var due:int=purse+g.saga.silver(244)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await transfer244()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==245 and s.paid==245 and g.town.data.silver==due and s.traces.get(244)==side and Debt244.result(s,976)==side and Debt244.result(s,977)==1-side and not s.ready() and not w.travel_target,"two independent outcomes, one payment on return"):return
	print("SHIFT244 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
