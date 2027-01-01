extends "crystal194.gd"

const Raft195=preload("res://saga/raft195.gd")

func crystal194(side:int):
	await super.crystal194(side)
	if failed.is_empty():await raft195(side)

func pin195(side:int):
	var keys:=Raft195.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="forge","to the transverse pin on foot"):return
	await venue("forge")
	if not ok(l.kind=="forge" and not g.saga.ready() and not g.saga.trace_count,"forge is not payment"):return
	if not space185(keys.slice(4)):return
	await station151(keys[6])
	if not ok(not Raft195.stage(g.saga,781),"no bare-hand repair"):return
	await station151(keys[4+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Raft195.stage(g.saga,781)==1+2*side,"save selected tool"):return
	await station151(keys[6])
	if side:
		if not ok(Raft195.stage(g.saga,781)==4,"fit the sleeve before quenching"):return
		await view159("raft195-ring")
		await station151(keys[5])
	else:
		if not ok(Raft195.stage(g.saga,781)==1,"wait for upward hammer"):return
		for j in 2:
			for frame in 160:
				if l.sites[keys[6]].lit:break
				frame_inside()
			if not ok(l.sites[keys[6]].lit,"strike window opens"):return
			await station151(keys[6])
			if j==0:
				if not ok(Raft195.stage(g.saga,781)==2 and not g.saga.ready(),"only one stroke"):return
				await station151(keys[6])
				if not ok(Raft195.stage(g.saga,781)==2,"second stroke needs a new upswing"):return
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(781)==[25,"forge",side],"keep pin method "+g.notice):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"choose a separate use in the smithy"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func freight195(side:int):
	var keys:=Raft195.SITES
	if not ok(l.kind=="city" and not g.saga.main_count and not g.saga.ready(),"no automatic passenger on return"):return
	if not space185(keys.slice(0,4)):return
	await station151(keys[1])
	if not ok(not Raft195.stage(g.saga) and "мешок" in g.notice,"do not abandon the sack with the dog "+g.notice):return
	await station151(keys[2])
	if not ok(not Raft195.stage(g.saga) and "Химера" in g.notice,"do not abandon the dog with the beast "+g.notice):return
	if side:
		await station151(keys[3])
		if not ok(Raft195.stage(g.saga)==16,"load the cradle"):return
		await station151(keys[0])
		if not ok(not Raft195.stage(g.saga),"can unload again"):return
		await station151(keys[3])
		var pivot:Vector2=l.sites[keys[3]].pos
		steer180(pivot+Vector2(-1.08,1.03))
		for n in 42:frame_inside()
		if not ok(Raft195.stage(g.saga)==17,"left pedal "+str([l._pos(),pivot])):return
		steer180(pivot)
		if not ok(Raft195.stage(g.saga)==16,"leaving bar drops latch"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Raft195.stage(g.saga)==16,"loaded cradle survives save"):return
		pivot=l.sites[keys[3]].pos
		steer180(pivot+Vector2(-1.08,1.03))
		for n in 42:frame_inside()
		steer180(pivot+Vector2(0.,1.03))
		if not ok(Raft195.stage(g.saga)==17 and absf(l.sites[keys[3]].moving.position.x)<.26,"platform follows the pedal"):return
		await view159("raft195-cradle")
		steer180(pivot+Vector2(1.08,1.03))
		if not ok(Raft195.stage(g.saga)==18 and not g.saga.ready(),"right pedal"):return
	else:
		await station151(keys[0])
		var assisted:=Raft195.result(g.saga,781)==0
		if not ok(Raft195.stage(g.saga)==(1 if assisted else 9),"dog crosses first"):return
		if not assisted:await station151(keys[3])
		await station151(keys[1])
		if not ok(Raft195.stage(g.saga)==11,"beast joins dog"):return
		await station151(keys[3])
		if not ok(Raft195.stage(g.saga)==11 and not g.saga.ready(),"unsafe empty crossing refused"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Raft195.stage(g.saga)==11,"keep pilot and passengers"):return
		await view159("raft195-passengers")
		await station151(keys[0])
		if not ok(Raft195.stage(g.saga)==2,"bring dog back"):return
		await station151(keys[2])
		if not assisted:await station151(keys[3])
		if not ok(Raft195.stage(g.saga)==6,"safe pair waiting"):return
		await station151(keys[0])
		if not ok(Raft195.stage(g.saga)==15 and not g.saga.ready(),"all passengers across"):return
	await station151(keys[3])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(780)==[25,"city",side],"handover at rope "+g.notice):return
	if g.saga.decision<0:await press("saga_close")

func raft195(side:int):
	if not ok(l.active and l.region==25 and l.kind=="city" and g.saga.current()==195 and Raft195.live(g.saga),"at the square "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await pin195(side)
		else:await freight195(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second bridge puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(195)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.saga.paid==195,"independent red line decision before payment"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==196 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"single payment here"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==196 and g.saga.promise(204)==1-side and g.saga.traces.get(195)==1-side and g.saga.witness.history.get(780)==[25,"city",side] and g.saga.witness.history.get(781)==[25,"forge",side],"retain both decisions"):return
	if l.kind=="city":await venue("forge")
	await station151(Raft195.SITES[6])
	if not ok(g.notice==Raft195.SIGNS[side] and g.town.data.silver==due,"return to pin "+g.notice):return
	await venue("exit")
	await station151(Raft195.SITES[3])
	if not ok(g.notice==Raft195.AFTER[side] and g.town.data.silver==due and not g.saga.ready(),"return to raft "+g.notice):return
	await view159("raft195-last"+str(side))
	print("RAFT195 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
