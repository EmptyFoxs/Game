extends "path253.gd"

const Wall254=preload("res://saga/wall254.gd")

func defend254(side:int):
	var cash:int=g.town.data.silver
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	await press("guide_siege")
	var b=g.siege
	if not ok(b.active and b.defending and b.region==34 and b.support.speaker=="Стоединый" and b.support.plan[1]=="time","Stoediny can slow down the enemy"):return
	var phases:={}
	var walked:=0.

	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not phases.has(b.phase):
			print("WALL254 ",side," ",b.phase," hp ",g.hp," kills ",b.kills," gate ",b.gate_hp)
			phases[b.phase]=true
		if not ok(g.saga.paid==254 and not g.saga.ready() and g.alive_count()<=6,"no signal until the real flag falls"):return
		var range_m:=INF
		var axis:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var d:Vector2=g.xz(f.node.position)-l._pos()
			if d.length()<range_m and l.clear_path(l._pos(),l._pos()+d,.05):
				range_m=d.length()
				axis=d
		if j%28==0:
			if b.phase==0 and b.ram_wait<=0. and g.hud.zones.has("siege_ram"):await press("siege_ram")
			elif b.phase==1 and range_m>4.7 and g.hud.zones.has("siege_focus"):await press("siege_focus")
			elif b.phase==2 and not l.near("flag") and g.hud.zones.has("siege_focus"):await press("siege_focus")
		if not b.support.used and b.phase==0 and g.hud.zones.has("siege_support"):
			await press("siege_support")
			if b.support.used and not ok(g.foes.any(func(f):return not f.dead and f.stun>2.5),"the guard halts time for the attackers"):return
		if range_m<6.9 and j%6==0 and g.state in ["idle","run"]:strike159(0,axis)
		if range_m<4.7 and g.powder_cd<=0.:strike159(5,axis)
		if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:strike159(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		walked+=l._pos().distance_to(previous)
		if j%22==0 and not g.resolving:await process_frame
	if not ok(b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6. and b.support.used,"defend with Stoediny "+str([phases,b.won,b.kills,b.progress,walked,b.support.used,g.hp])):return
	await process_frame
	await process_frame
	if not ok(l.active and l.kind=="city" and l.region==34 and not g.siege.active and g.saga.paid==254 and g.town.data.silver>=cash+55,"return to the Citadel with garrison pay"):return
	var after:int=g.town.data.silver
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==254 and not g.saga.ready() and g.saga.witness.Wall254.stage(g.saga)==1 and not l.siege_briefing() and g.saga.paid==254 and g.saga.witness.history==history and g.town.data.silver==after and not g.siege.active and w.travel_target==null,"no duplicate defence, payout or lift after reloading"):return
	print("WALL254 win ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func restore254(trace:bool,n:int):
	var key:String=Wall254.SITES[int(trace)]
	var k:=1017 if trace else 1016
	var feet:Vector2=l._pos()
	var p:Vector2=l.sites[key].pos
	await portable67()
	if not failed.is_empty():return
	if not ok(Wall254.stage(g.saga,k)==n and not g.saga.ready() and l.saga_site()==key and l.sites.has(key),"recover "+key+" at "+str(n)+" "+str([l.saga_site(),l.kind,l.region])):return
	ok(feet.distance_to(l._pos())<.2 and p.distance_to(l.sites[key].pos)<.01 and l.sites[key].has("tool"),"preserve feet, rig and tool "+str([p,l.sites[key].pos,l._pos(),feet]))

func choose254(trace:bool,side:int):
	var key:String=Wall254.SITES[int(trace)]
	var k:=1017 if trace else 1016
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Wall254.stage(g.saga,k)==1 and not g.saga.ready(),"no accidental choice "+str([key,l.nearest(),g.notice])):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	if not ok(Wall254.stage(g.saga,k)==2+side,"choose from the side "+str([l.nearest(),l._pos(),p,g.notice])):return
	await restore254(trace,2+side)

func lift254(side:int):
	if l.kind=="castle":await venue("exit")
	var key:String=Wall254.SITES[0]
	if not ok(l.saga_site()=="companion" and not l.sites.has(key),"hold city before opening the lift "+str([l.saga_site(),l.kind])):return
	await venue("companion")
	if not ok(l.siege_briefing() and not g.siege.active,"speak to the commander"):return
	await defend254(side)
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and Wall254.stage(g.saga)==1 and not g.saga.ready(),"the city held, rescue remains"):return
	await choose254(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(not a.ready and Wall254.stage(g.saga)==3,"no reverse turn"):return
		for turn in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:steer180(p+turn*.56)
		if not ok(a.ready and a.step==5,"a full turn engages the switch "+str([l._pos(),a.step,a.title])):return
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 18:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Wall254.stage(g.saga)==2,"unsafe to release without tension"):return
		for j in 92:frame_inside()
		if not ok(a.ready and a.prisoner.position.y<.8,"counterweight lowers the prisoner"):return
	await view159("wall254-lift"+str(side))
	await press("nearby")
	await restore254(false,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.LEFT*.56)
		for j in 90:frame_inside()
		await press("nearby")
		if not ok(Wall254.stage(g.saga)==5 and not a.ready,"key stays in until the clock stops"):return
		steer180(p+Vector2.RIGHT*.56)
		for j in 93:frame_inside()
		if not ok(a.ready and a.tool.position.x>.53,"brake holds the clock at the siding"):return
	else:
		steer180(p)
		await press("nearby")
		if not ok(Wall254.stage(g.saga)==4 and not a.ready,"no catch above the landing"):return
		for j in 158:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.prisoner.position.y<.28,"prisoner reaches the landing"):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1016)==[34,"city",side],"lift secured "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func call254(clue:int):
	var key:String=Wall254.SITES[1]
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="castle" and g.saga.tracing and feet.distance_to(l._pos())<.2,"look for the horns on foot "+str([l.kind,l.saga_site(),g.page])):return
	await venue("castle")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.trace_count,"enter the castle to find the two horns"):return
	await choose254(true,clue)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		for i in 2:
			steer180(p+Vector2.RIGHT*(.56 if i else -.56))
			await press("nearby")
			if not ok(a.step==i and Wall254.stage(g.saga,1017)==3,"wait for the answering light"):return
			for j in 136:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.tool.visible,"flash at the horn"):return
			await press("nearby")
	else:
		steer180(p+Vector2.RIGHT*.56)
		for j in 75:frame_inside()
		steer180(p)
		await press("nearby")
		if not ok(a.step==2 and not a.ready and Wall254.stage(g.saga,1017)==2,"one silent horn alone is insufficient"):return
		steer180(p+Vector2.LEFT*.56)
		for j in 75:frame_inside()
		steer180(p)
		if not ok(a.step==3 and a.ready,"hear the footsteps on the other tower"):return
		await press("nearby")
	await restore254(true,4+clue)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p+Vector2.RIGHT*.56)
	if clue:
		var first:=false
		var second:=false
		var dark:=false
		for j in 160:
			if a.tool.visible and a.tool.position.x<.0:
				if dark:second=true
				first=true
			elif first:dark=true
			frame_inside()
		if not ok(first and second,"double reply from the left tower"):return
		await press("nearby")
		if not ok(not a.ready and Wall254.stage(g.saga,1017)==5,"right tower obeys the order"):return
		steer180(p+Vector2.LEFT*.56)
	else:
		await press("nearby")
		if not ok(not a.ready and Wall254.stage(g.saga,1017)==4,"no shift sent before fetching the guard"):return
		steer180(p+Vector2.DOWN*.56)
		steer180(p+Vector2.RIGHT*.56)
		if not ok(a.shift.position.x>.35,"escort from below"):return
	if not ok(a.ready,"complete the roll call "+str([a.title,p,l._pos(),a.step])):return
	await view159("wall254-horns"+str(clue))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1017)==[34,"castle",clue],"castle witness "+str([g.notice,g.page])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"independent promise"):return
	if not g.saga.ready():await press("saga_close")

func pair254(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Wall254.live(g.saga),"return to the battlements "+str([l.kind,l.region,g.saga.current()])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await call254(clue)
		else:await lift254(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no duplicate choice in the journal"):return
	var due:int=g.town.data.silver+g.saga.silver(254)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==255 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==255 and s.traces.get(254)==1-clue and s.answers[254]==-1 and Wall254.result(s,1016)==side and Wall254.result(s,1017)==clue and not s.ready() and not w.travel_target,"next task waits and both outcomes survive "+str([s.current(),s.answers[254],s.traces.get(254)])):return
	if not ok(s.echo(255).contains(Wall254.AFTER[side]) and s.echo(255).contains(Wall254.SIGNS[clue]),"both choices remembered"):return
	if l.kind=="city":await venue("castle")
	if not failed.is_empty():return
	var key:String=Wall254.SITES[1]
	if not ok(l.sites.has(key) and l.sites[key].has("shift")==(not bool(clue)),"a fresh guard or a blocked horn"):return
	await station151(key)
	if not ok(g.notice==Wall254.SIGNS[clue] and not s.ready(),"hear testimony again "+g.notice):return
	await venue("exit")
	if not failed.is_empty():return
	key=Wall254.SITES[0]
	var balance:int=g.town.data.silver
	await station151(key)
	if not ok(g.notice==Wall254.AFTER[side] and g.town.data.silver==balance and not g.siege.active and s.paid==255 and s.current()==255 and not w.travel_target,"no repeat defence or payment "+g.notice):return
	await view159("wall254-return"+str(side))
	print("WALL254 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
