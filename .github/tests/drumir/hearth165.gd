extends "ward164.gd"

const Bowl165=preload("res://saga/hearth165.gd")

func route164(side:int):
	await super.route164(side)
	if failed.is_empty():await sing165(side)

func extra165(_side:int):pass

func mirror165(i:int,n:int):
	if not failed.is_empty():return
	await station151(Bowl165.SITES[i])
	ok(not g.saga.ready() and Bowl165.stage(g.saga)==n and g.saga.paid==165,"mirror %d expected %d got %d "%[i,n,Bowl165.stage(g.saga)]+g.notice)

# Follow a tangent with the same HUD stick used outside. An inward
# correction counters the inertia of the analogue movement controller.
func turn165(direction:int,goal:int):
	if not failed.is_empty():return
	var center:Vector2=Bowl165.SPOTS[0]
	var first:=Bowl165.stage(g.saga)
	var arc:=0.
	finger(true)
	for j in 550:
		var d:Vector2=l._pos()-center
		if not ok(d.length()>.52 and d.length()<2.35,"inside winding ring "+str(d)):break
		var axis:Vector2=d.rotated(direction*PI*.5).normalized()+d.normalized()*(1.2-d.length())*1.9
		var p:Vector3=g.hero.position
		var screen:Vector2=g.camera.unproject_position(p+Vector3(axis.x,0.,axis.y))-g.camera.unproject_position(p)
		drag.position=stick.position+screen.normalized()*56.
		g.hud._input(drag)
		frame_inside()
		arc+=d.angle_to(l._pos()-center)
		if (Bowl165.stage(g.saga)-goal)*direction>=0:break
	finger(false)
	if not ok((Bowl165.stage(g.saga)-goal)*direction>=0 and absf(arc)>absf(goal-first)*TAU/24.-.5,"signed turns "+str([first,goal,arc,Bowl165.stage(g.saga),l._pos()])):return
	print("TURN165 ",first," -> ",Bowl165.stage(g.saga)," radians ",arc)

func sing165(side:int):
	if not ok(l.active and l.kind=="city" and l.region==16 and g.saga.current()==165 and not g.saga.ready(),"walk to Hestia from the infirmary"):return
	await extra165(side)
	if not failed.is_empty():return
	if not ok(l.saga_site()=="temple","walk to temple"):return
	await venue("temple")
	var keys:=Bowl165.SITES
	if not ok(Bowl165.in_room(l) and Bowl165.live(g.saga) and l.sites.has_all(keys),"temple with bowl before treatment "+str(l.sites.keys())):return
	for k in keys:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+k):return
		for other in l.sites:
			if k!=other and not ok(p.distance_to(l.sites[other].pos)>=1.85,"distinct "+k+" "+other):return
	var mid:=Bowl165.MID
	if not side:
		await mirror165(0,mid)
		var winding:=-1 if Bowl165.focus(g.saga)==7 else 1
		turn165(winding,mid+12*winding)
		turn165(-winding,mid+6*winding)
		await portable67()
		if not ok(Bowl165.stage(g.saga)==mid+6*winding,"partial winding after DR34"):return
		await view159("hearth165-thread")
		turn165(winding,mid+Bowl165.TURN*winding)
		if not ok(Bowl165.wound(Bowl165.stage(g.saga)) and not g.saga.ready(),"wind by movement only"):return
	else:
		await mirror165(0,mid)
		await mirror165(0,0)
		await mirror165(2,3)
		await mirror165(2,6)
		await mirror165(2,0)
		await mirror165(1,4)
		await portable67()
		if not ok(Bowl165.stage(g.saga)==4,"both mirrors retain turns"):return
		if Bowl165.focus(g.saga)==5:await mirror165(1,8)
		await mirror165(2,2 if Bowl165.focus(g.saga)==5 else 7)
		if Bowl165.focus(g.saga)==5:await mirror165(2,5)
		await view159("hearth165-mirror")
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[0],"final action at bowl "+l.saga_site()):return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(660)==[16,"temple",side] and not g.saga.witness.progress.has(660),"physical intervention before reply"):return
	var pos:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(165)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==166 and g.town.data.silver==due and pos.distance_to(l._pos())<.21,"receipt in temple"):return
	await view159("hearth165-result-"+str(side))
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	await station151(keys[0])
	if not ok(g.saga.current()==166 and g.town.data.silver==due and g.notice==Bowl165.AFTER[side],"thread survives transfer without second payment"):return
	await venue("exit")
	await venue("temple")
	await station151(keys[0])
	if not ok(g.saga.current()==166 and g.town.data.silver==due and g.notice==Bowl165.AFTER[side],"revisit temple"):return
	await venue("exit")
	if not ok(l.active and l.region==16 and l.kind=="city" and not g.saga.ready(),"back to square on foot"):return
	print("HEARTH165 ",side," ",taps," taps ",reloads," DR34")
