extends "cross199.gd"

const Pass199=preload("res://saga/pass199.gd")

func order198(side:int):
	await super.order198(side)
	if failed.is_empty():await pass199(side)

func scale199(side:int):
	var keys:=Pass199.SITES
	if not ok(l.kind=="city" and l.region==17,"take the scale at the wall"):return
	var spot:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and spot.distance_to(l._pos())<.2 and l.saga_site()==keys[3],"choose the scale here "+l.saga_site()):return
	await station151(keys[4])
	if not ok(not Pass199.stage(g.saga,797),"camp needs a scale"):return
	await station151(keys[3])
	await portable67()
	if not failed.is_empty():return
	if not ok(Pass199.stage(g.saga,797)==1 and not g.saga.ready(),"scale survives transfer"):return
	if side:
		var pivot:Vector2=l.sites[keys[3]].pos
		steer180(pivot+Pass199.ARC[0])
		if not ok(Pass199.stage(g.saga,797)==2,"trace from the left"):return
		steer180(pivot)
		if not ok(Pass199.stage(g.saga,797)==1,"cutting through ruins the arc"):return
		for j in 3:
			steer180(pivot+Pass199.ARC[j])
			if not ok(Pass199.stage(g.saga,797)==2+j,"chalk arc "+str([j,l._pos(),pivot])):return
		await view159("pass199-arc")
	await station151(keys[4])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(797)==[17,"city",side],"record the route or move the tents"):return
	spot=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and l._pos().distance_to(spot)<.2,"keep the report in place"):return
	if not g.saga.ready():await press("saga_close")

func shield199(side:int):
	var keys:=Pass199.SITES
	if not ok(l.saga_site()=="dungeon","walk to the pass "+l.saga_site()):return
	await venue("dungeon")
	if not ok(l.under_city and Pass199.room(l) and l.sites.has_all(keys.slice(0,3)),"real pass and mounted horn "+str(l.sites.keys())):return
	await use130(keys[2])
	if not ok(not Pass199.stage(g.saga) and not g.saga.ready(),"empty net catches nobody"):return
	await use130(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Pass199.stage(g.saga)==(3 if side else 1) and l.saga_site()==keys[0],"begin under the fangs or with the horn"):return
	var gate:Dictionary=l.sites[keys[0]]
	if side:
		await use130(keys[0])
		if not ok(Pass199.stage(g.saga)==4 and l.saga_site()==keys[2] and not gate.parts[0].visible and gate.title.contains("сети"),"race the guardian"):return
		for j in ceili(gate.limit*60)+15:frame_inside()
		if not ok(Pass199.stage(g.saga)==0 and not g.saga.ready() and gate.parts[0].visible,"the beast returns without a net"):return
		await use130(keys[1])
		await use130(keys[0])
		await view159("pass199-run")
		await use130(keys[2])
	else:
		var p:Vector2=gate.pos
		steer180(p+Vector2(.48,.38))
		for j in 224:frame_inside()
		if not ok(not Pass199.stage(g.saga) and not g.saga.ready(),"wrong shield breaks formation"):return
		await use130(keys[0])
		for j in 2:
			steer180(p+Vector2(.48 if j else -.48,.38))
			if not ok(Pass199.stage(g.saga)==1+j,"stand in front of the pair "+str([l._pos(),p,g.notice])):return
			for step in 240:
				if Pass199.stage(g.saga)!=1+j:break
				frame_inside()
			if not j:
				if not ok(Pass199.stage(g.saga)==2 and not gate.parts[1].visible and gate.title.begins_with("Вправо"),"one pair under cover"):return
				await view159("pass199-fang")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(796)==[17,"dungeon",side],"both pairs safe "+str([g.notice,g.page,l._pos(),gate.pos])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func pass199(side:int):
	if not ok(l.kind=="city" and l.region==17 and Pass199.live(g.saga),"enter the Valley on foot"):return
	for clue in [bool(side),not bool(side)]:
		if clue:await scale199(side)
		else:await shield199(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no arithmetic test"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(199)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==200 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"pay on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==200 and g.saga.traces.get(199)==side and Pass199.result(g.saga,796)==side and Pass199.result(g.saga,797)==side,"scale and column survive"):return
	if l.kind=="city":await venue("dungeon")
	await use130(Pass199.SITES[2])
	if not ok(g.notice==Pass199.AFTER[side] and g.town.data.silver==due,"pass on return "+g.notice):return
	await view159("pass199-return"+str(side))
	await venue("exit")
	await station151(Pass199.SITES[4])
	if not ok(g.notice==Pass199.SIGNS[side] and g.town.data.silver==due and l.region==17 and not g.saga.ready(),"camp on return "+g.notice):return
	print("PASS199 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
