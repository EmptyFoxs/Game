extends "bear241.gd"

func go():
	await start_eight(241,shift241)

func parked241(side:int,trace:bool)->bool:
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and s.current()==241 and s.tracing==trace and s.paid==241 and not s.ready() and not s.receipt and not s.main_count and not s.trace_count and not w.travel_target,"no credit or travel during a diversion"):return false
	if not ok(Bear241.stage(s)==4-side and not s.witness.history.has(964) and not s.witness.history.has(965),"honey or sleeve still pending"):return false
	for i in 3:
		if not ok(l.sites.has(Bear241.SITES[i])==(trace==(i==2)),"remove inactive tool "+str(i)):return false
	return true

# Import after unloading the profile so a save on shutdown cannot mask
# a missing objective or a lost checkpoint in the transferred bytes.
func import241():
	if not failed.is_empty():return
	var work:Array=[g.saga.witness.progress.duplicate(),g.saga.witness.history.duplicate(true),g.saga.tracing]
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"saved at the diversion"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var decoded=codec.decode(code)
	if not ok(code.begins_with("DR34.") and decoded!=null,"decode the interrupted memory"):return
	await retire()
	if not ok(decoded.save(save)==OK,"import the transferred checkpoint"):return
	await launch()
	await press("continue")
	reloads+=1
	ok(work==[g.saga.witness.progress,g.saga.witness.history,g.saga.tracing],"same work and direction after import")

func switch241(side:int,trace:bool):
	var feet:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty() or not parked241(side,trace):return
	if not ok(l._pos().distance_to(feet)<.2,"switch on foot"):return
	if trace and l.sites.has("companion") and not ok(l.sites.companion.title==l.visitor,"remove sleeve prompt before reload "+l.sites.companion.title):return
	await import241()
	if not failed.is_empty() or not parked241(side,trace):return
	if not ok(l._pos().distance_to(feet)<.2 and g.town.data.silver==silver,"same spot and purse on resume"):return
	ok(l.saga_site()==(Bear241.SITES[2] if trace else "companion"),"correct route after DR34 "+l.saga_site())

func shift241(side:int):
	var keys:=Bear241.SITES
	await station151("companion")
	await station151(keys[side])
	if not failed.is_empty():return
	if side:
		await station151("companion")
		steer180(l.sites.companion.pos+Vector2.DOWN*.36)
		for j in 250:
			if l.sites[keys[1]].ready:break
			frame_inside()
		if not ok(l.sites[keys[1]].ready and l.sites.companion.title=="Протянуть","interrupt as the wind turns"):return
	else:
		var p:Vector2=l.sites[keys[0]].pos
		for step in Bear241.PAWS:steer180(p+step)
		await press("nearby")
		await station151("companion")
		var origin:Vector2=l.sites.companion.pos
		await menu_action("guide_walk:"+keys[0])
		for j in 130:
			if origin.distance_to(l.sites.companion.pos)>1.:break
			frame_inside()
		if not ok(l.sites[keys[0]].leading and not l.sites[keys[0]].ready and origin.distance_to(l.sites.companion.pos)>1. and not l.trail.is_empty(),"interrupt while both are walking"):return
	await switch241(side,true)
	if not failed.is_empty():return
	await station151(keys[2])
	if not ok(Bear241.stage(g.saga,965)==1,"begin the clue without resolving it"):return
	await switch241(side,false)
	if not failed.is_empty():return
	if not ok(Bear241.stage(g.saga,965)==1 and l.visitor=="Гумунгус" and not l.sites[keys[0]].leading and not l.sites[keys[1]].ready,"call or offer again, with the moss remembered"):return
	await station151("companion")
	if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[side]]
	if side:steer180(l.sites.companion.pos+Vector2.DOWN*.36)
	else:
		if not ok(a.leading and not a.ready,"call the bear back after the diversion"):return
		await station151(keys[0])
	for j in 640:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"bear can still reach the mark or sniff the sleeve"):return
	if not g.saga.ready():await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Bear241.result(g.saga,964)==side and Bear241.result(g.saga,965)<0,"only the actual work resolves the memory"):return
	var due:int=g.town.data.silver+g.saga.silver(241)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==242 and g.town.data.silver==due,"single reward"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await import241()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.answers[241]==side and not s.traces.has(241) and not s.witness.progress.has(965) and not s.witness.history.has(965) and not l.sites.has(keys[2]) and l.sites.has(keys[side]) and not s.ready() and s.paid==242,"abandoned trace stays unclaimed after transfer"):return
	print("SHIFT241 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
