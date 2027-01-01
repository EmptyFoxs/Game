extends "ribbon190.gd"

const Wagon191=preload("res://saga/wagon191.gd")

func ribbon190(side:int):
	await super.ribbon190(side)
	if failed.is_empty():await wagon191(side)

func baggage191(side:int):
	var keys:=Wagon191.SITES
	if not ok(l.saga_site()=="inn","walk to Mira"):return
	await venue("inn")
	if not ok(l.kind=="inn" and not g.saga.ready() and not g.saga.main_count,"a visit alone cannot seat anyone"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[0])
	if not ok(not Wagon191.stage(g.saga),"empty hands"):return
	if side:
		await station151(keys[1])
		if not ok(Wagon191.stage(g.saga)==5,"attach the net"):return
		steer180(Wagon191.POINTS[2])
		if not ok(l.sites[keys[2]].hauling and l.saga_site()==keys[1],"take the free end by the bench"):return
		steer180(Wagon191.POINTS[0])
		if not ok(not l.sites[keys[2]].hauling and Wagon191.stage(g.saga)==5,"pulling across the axle drops the load"):return
		steer180(Wagon191.POINTS[2])
		steer180(Wagon191.POINTS[2].lerp(Wagon191.POINTS[1],.45))
		if not ok(l.sites[keys[2]].net.position.y>1. and Wagon191.stage(g.saga)==5,"rising cargo"):return
		await view159("wagon191-lift")
		await portable67()
		if not failed.is_empty():return
		if not ok(Wagon191.stage(g.saga)==5 and l.sites[keys[2]].net.position.y<.8,"unsecured net resets, no automatic passengers"):return
		steer180(Wagon191.POINTS[2])
		steer180(Wagon191.POINTS[1])
		if not ok(Wagon191.stage(g.saga)==6 and l.sites[keys[2]].net.position.y>1.9,"secure pulley by walking along rope"):return
	else:
		await station151(keys[2])
		await station151(keys[1])
		if not ok(Wagon191.stage(g.saga)==1 and not g.saga.ready(),"two bags do not fit the side basket"):return
		await station151(keys[0])
		await portable67()
		if not failed.is_empty():return
		if not ok(Wagon191.stage(g.saga)==2 and l.saga_site()==keys[2],"stowed pair survives save"):return
		await station151(keys[2])
		if Wagon191.result(g.saga,765)==0:
			if not ok(Wagon191.stage(g.saga)==4,"Mira takes the third bag"):return
		else:
			if not ok(Wagon191.stage(g.saga)==3,"carry the last bag"):return
			await station151(keys[1])
		if not ok(Wagon191.stage(g.saga)==4,"three free seats"):return
	if not ok(not g.saga.ready() and l.saga_site()==keys[2],"still waiting for passengers"):return
	await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(764)==[35,"inn",side] and not Wagon191.stage(g.saga),"travellers seated "+g.notice):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func tag191(side:int):
	var keys:=Wagon191.SITES
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and g.saga.tracing and l._pos().distance_to(feet)<.2 and l.saga_site()=="house","find the driver's house on foot"):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not g.saga.trace_count,"no award for entering the house"):return
	if not space185(keys.slice(3)):return
	await station151(keys[5])
	if not ok(not Wagon191.stage(g.saga,765),"cannot take the token barehanded"):return
	await station151(keys[3+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Wagon191.stage(g.saga,765)==1+2*side and not g.saga.ready(),"keep the tool or page"):return
	await station151(keys[5])
	if side:
		if not ok(Wagon191.stage(g.saga,765)==3,"wrong tally cannot mark the medicine"):return
		await station151(keys[4])
		if not ok(Wagon191.stage(g.saga,765)==4,"three marks"):return
		await station151(keys[4])
		if not ok(Wagon191.stage(g.saga,765)==5 and l.saga_site()==keys[5],"matching inventory entry"):return
		await view159("wagon191-register")
		await station151(keys[5])
	else:
		if not ok(Wagon191.stage(g.saga,765)==2,"return the child's token"):return
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(765)==[35,"house",side],"medicine found "+g.notice):return
	feet=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(feet)<.2,"independent concern for children or cargo"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func wagon191(side:int):
	if not ok(l.active and l.region==35 and l.kind=="city" and g.saga.current()==191 and Wagon191.live(g.saga),"start at Statue City "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await tag191(side)
		else:await baggage191(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","account for the three new passengers"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(191)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==192 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"paid once in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==192 and g.saga.traces.get(191)==1-side and g.saga.witness.history.get(764)==[35,"inn",side] and g.saga.witness.history.get(765)==[35,"house",side],"both outcomes after reload"):return
	await venue("exit")
	await venue("inn")
	await station151(Wagon191.SITES[2])
	if not ok(g.notice==Wagon191.AFTER[side] and g.town.data.silver==due and l.sites[Wagon191.SITES[2]].net.visible==bool(side),"visit the wagon again "+g.notice):return
	await view159("wagon191-passengers"+str(side))
	await venue("exit")
	await venue("house")
	await station151(Wagon191.SITES[5])
	if not ok(g.notice==Wagon191.SIGNS[side] and g.town.data.silver==due and not g.saga.ready(),"return to the bale "+g.notice):return
	await venue("exit")
	if not ok(l.kind=="city" and l.region==35 and g.saga.active and g.saga.current()==192 and not g.saga.ready(),"on foot to Stas"):return
	print("WAGON191 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
