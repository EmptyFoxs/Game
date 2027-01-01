extends "trail192.gd"

const Lait193=preload("res://saga/lait193.gd")

func trail192(side:int):
	await super.trail192(side)
	if failed.is_empty():await lait193(side)

func temple193(side:int):
	var keys:=Lait193.SITES
	var spot:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(spot)<.2 and l.saga_site()=="temple","walk to Zero Line"):return
	await venue("temple")
	if not ok(l.kind=="temple" and not g.saga.ready() and not g.saga.trace_count,"temple visit cannot read a spell"):return
	if not space185(keys.slice(3)):return
	await station151(keys[3])
	if not ok(not Lait193.stage(g.saga,773),"no music before opening the book"):return
	if side:
		await station151(keys[4])
		await station151(keys[4])
		if not ok(Lait193.stage(g.saga,773)==4 and not g.saga.ready(),"early reading at an angle rejected"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Lait193.stage(g.saga,773)==4 and l.saga_site()==keys[4],"pendulum survives loading"):return
		for j in 130:
			if l.sites[keys[4]].lit:break
			frame_inside()
		await view159("lait193-balance")
		await station151(keys[4])
	else:
		await station151(keys[5])
		await station151(keys[3])
		await station151(keys[3])
		if not ok(Lait193.stage(g.saga,773)==1,"two low notes reset melody"):return
		await station151(keys[3])
		await portable67()
		if not failed.is_empty():return
		if not ok(Lait193.stage(g.saga,773)==2 and l.saga_site()==keys[4],"first word after loading"):return
		await station151(keys[4])
		if not ok(Lait193.stage(g.saga,773)==3,"restore the second word"):return
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(773)==[35,"temple",side],"temple result "+str([g.notice,Lait193.stage(g.saga,773)])):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and spot.distance_to(l._pos())<.2,"support distinct from the spell"):return
	await press("saga_close")
	await venue("exit")

func aid193(side:int):
	var keys:=Lait193.SITES
	if not space185(keys.slice(0,3)):return
	g.saga.signal_event("meet",35,g.saga.speaker())
	await station151(keys[2])
	if not ok(not Lait193.stage(g.saga) and not g.saga.ready(),"no award for talking or walking to the rift"):return
	await station151(keys[side])
	if side:
		var rift:Vector2=l.sites[keys[2]].pos
		await station151(keys[2])
		if not ok(Lait193.stage(g.saga)==4,"crew needs cover"):return
		steer180(rift+Vector2.UP*1.35)
		for i in 190:frame_inside()
		if not ok(Lait193.stage(g.saga)==4,"wrong side exposed"):return
		steer180(rift+Vector2.DOWN*1.35)
		for i in 190:
			if Lait193.stage(g.saga)==5:break
			frame_inside()
		if not ok(Lait193.stage(g.saga)==5 and not l.sites[keys[1]].folk[0].visible and l.sites[keys[1]].folk[1].visible,"one crewman safe "+str([l._pos(),rift])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Lait193.stage(g.saga)==5 and not g.saga.ready(),"first crewman still safe after DR34"):return
		await view159("lait193-cover")
		steer180(rift+Vector2.UP*1.35)
		for i in 190:
			if Lait193.stage(g.saga)==6:break
			frame_inside()
		if not ok(Lait193.stage(g.saga)==6 and not l.sites[keys[1]].folk[1].visible,"both safe"):return
		await station151(keys[2])
	else:
		await station151(keys[0])
		if not ok(Lait193.stage(g.saga)==1,"early pulse rejected"):return
		for j in 2:
			for i in 170:
				if l.sites[keys[0]].lit:break
				frame_inside()
			if not j:await view159("lait193-heart")
			await station151(keys[0])
			if not ok(Lait193.stage(g.saga)==j+2 and not g.saga.ready(),"one word per beat "+str([j,g.notice])):return
			if not j:
				await station151(keys[0])
				if not ok(Lait193.stage(g.saga)==2,"cannot count same pulse twice"):return
				await portable67()
				if not failed.is_empty():return
				if not ok(Lait193.stage(g.saga)==2,"healing word still spoken"):return
		if not ok(l.sites[keys[0]].folk[0].visible,"Zena up"):return
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(772)==[35,"city",side],"saved by spell "+str([g.page,g.notice,Lait193.stage(g.saga)])):return

func lait193(side:int):
	if not ok(l.active and l.kind=="city" and l.region==35 and Lait193.live(g.saga),"start with Lait in town "+str([l.kind,g.saga.current(),g.page])):return
	var due:int=g.town.data.silver+g.saga.silver(193)
	for trace in [bool(side),not bool(side)]:
		if trace:await temple193(side)
		else:await aid193(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","confirm work, no second choice"):return
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==194 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment at the actual site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==194 and g.saga.traces.get(193)==1-side and g.saga.answers[193]==side and g.saga.witness.history.get(772)==[35,"city",side] and g.saga.witness.history.get(773)==[35,"temple",side],"spell binds vow "+str([g.saga.current(),g.saga.answers[193],g.saga.traces.get(193)])):return
	await station151(Lait193.SITES[side])
	if not ok(g.notice==Lait193.AFTER[side] and l.sites[Lait193.SITES[0]].folk[0].visible==not bool(side) and g.town.data.silver==due,"return to the rift "+g.notice):return
	await view159("lait193-result"+str(side))
	await venue("temple")
	await station151(Lait193.SITES[5])
	if not ok(g.notice==Lait193.SIGNS[side] and g.town.data.silver==due,"return to temple "+g.notice):return
	await venue("exit")
	if not ok(l.kind=="city" and l.region==35 and g.saga.current()==194 and not g.saga.ready(),"continue from Statue City"):return
	print("LAIT193 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
