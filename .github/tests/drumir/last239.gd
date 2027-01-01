extends "evac238.gd"

const Last239=preload("res://saga/last239.gd")

func patrol239():
	var den:=Last239.den(w)
	var group:String=w.packs._quest_key(den)
	if not ok(l.saga_site()=="exit" and not l.sites.has(Last239.SITES[0]),"the patrol blocks access to the helmet"):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and not w.travel_target and l.saga_site()=="kill","reach the eastern gate on foot"):return
	var members:={}
	var moving:=false
	var strikes:=0
	for i in 3200:
		if not failed.is_empty() or Last239.stage(g.saga)>=3:break
		var axis:Vector2=den-w.pos()
		var closest:=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			if not ok(f.pack.role==Last239.PATROL[f.pack.member] and f.pack.story,"only this patrol can clear the gate"):return
			members[f.pack.member]=f.pack.role
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<closest:
				axis=gap
				closest=gap.length()
		if moving!=(axis.length()>4.8):
			moving=not moving
			finger(moving)
		if moving:steer(bearing(w.pos()+axis),false)
		if closest<7. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes+=1
		if closest<4.9 and g.powder_cd<=0.:
			_attack(5,axis)
			strikes+=1
		if closest<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%26==0:
			_attack(3,axis)
			strikes+=1
		recover()
		advance()
		if i%30==0:await process_frame
	if moving:finger(false)
	if not ok(members.size()==3 and strikes>0 and Last239.stage(g.saga)==3 and not w.packs._ambushes.has(group) and not g.saga.ready(),"three actual kills "+str([members,strikes,Last239.stage(g.saga),g.hp,w.pos(),w.packs._ambushes,g.page])):return
	for j in 130:advance()
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(Last239.stage(g.saga)==3 and l.saga_world_point()==gate and not w.packs._ambushes.has(group) and not g.saga.main_count,"no second patrol or early payment on DR34"):return
	await road(gate,"Last","door34")
	if not ok(l.kind=="city" and l.region==34 and not g.saga.ready() and l.saga_site()==Last239.SITES[0],"reach Zero Five at the foot of the wall"):return
	print("PATROL239 ",members," ",strikes," attacks")

func choose239(side:int,trace:bool):
	var key:String=Last239.SITES[int(trace)]
	var k:=957 if trace else 956
	var base:=0 if trace else 3
	if not space185([key]):return
	if trace:await use130(key)
	else:await station151(key)
	if not ok(Last239.stage(g.saga,k)==base+1 and not g.saga.ready(),"lift the hood or the visor"):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Last239.stage(g.saga,k)==base+1,"must choose a side"):return
	steer180(p+Vector2.RIGHT*(.55 if side else -.55))
	await press("nearby")
	if not ok(Last239.stage(g.saga,k)==base+2+side,"walk to the chosen side "+str([p,l._pos(),l.nearest(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	ok(Last239.stage(g.saga,k)==base+2+side and l.saga_site()==key and not g.saga.ready() and l.sites[key].tool.visible,"resume the chosen task on DR34")

func helmet239(side:int):
	await patrol239()
	if not failed.is_empty():return
	await choose239(side,false)
	if not failed.is_empty():return
	var key:String=Last239.SITES[0]
	var a:Dictionary=l.sites[key]
	steer180(a.pos)
	if side:
		for i in [1,0,1]:steer180(a.pos+Last239.CHOIR[i])
		steer180(a.pos)
		await press("nearby")
		if not ok(a.stroke==3 and not a.ready and not g.saga.ready(),"a second visit cannot fill the missing rank "+str([a.stroke,l._pos(),a.pos])):return
		steer180(a.pos+Last239.CHOIR[2])
		steer180(a.pos)
		if not ok(a.ready and a.stroke==7,"all twelve voices"):return
	else:
		await press("nearby")
		if not ok(not a.ready and not a.stroke,"no recording before the echo"):return
		for word in 2:
			for j in 130:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.stroke==word,"each word needs a fresh echo"):return
			if not word:
				await press("nearby")
				await press("nearby")
				if not ok(not g.saga.ready() and not a.ready,"a double tap cannot complete the greeting"):return
	await view159("last239-greeting"+str(side))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(956)==[34,"city",side],"record the greeting "+str([g.page,g.notice,l.nearest()])):return

func trace239(clue:int):
	var key:String=Last239.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and not g.saga.ready() and l.saga_site()=="dungeon","switch to the bolt on the square "+str([l.kind,l.saga_site(),g.saga.oath])):return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(Last239.room(l) and l.sites.has(key),"the hood hangs on the inner gate"):return
	if Reserve237.result(g.saga,948)>=0 and not ok(l.sites.has_all(Reserve237.SITES),"shield and reserve remain present"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","open the grille first"):return
		await use130(key)
		if not ok(not Last239.stage(g.saga,957),"the cord is behind the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.trace_count and not g.saga.ready() and l.saga_site()==key,"discovering the lever does not pull the cord"):return
	await choose239(clue,true)
	if not failed.is_empty() or not old_nef237():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready() and a.age<2.,"cannot close on the last guard"):return
		for j in 130:frame_inside()
		await press("nearby")
		if not ok(not a.ready and a.stroke==1,"standing by the right staple does not lock the gate"):return
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.RIGHT*.56)
		if not ok(a.ready and a.tool.position.x>.24,"slide the bolt across the empty passage"):return
	else:
		steer180(p+Vector2.DOWN*.59)
		steer180(p)
		await press("nearby")
		if not ok(a.stroke==2 and not a.ready and not g.saga.ready(),"one pull is not the signal"):return
		steer180(p+Vector2.DOWN*.59)
		steer180(p)
		if not ok(a.ready and a.stroke==4,"two tugs to the lower stair"):return
	await view159("last239-bolt"+str(clue))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(957)==[34,"dungeon",clue],"record one outcome at the gate"):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(feet)<.2,"support stays independent of the bolt"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func last239(side:int):
	await pair239(side,side)

func pair239(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Last239.live(g.saga),"start under the dome "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await trace239(clue)
		else:await helmet239(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no nine-light puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(239)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"deed before payment"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==240 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment on site"):return
	await press("saga_next")
	if not ok(g.saga.view=="shelf" and not g.saga.active and g.saga.selected==8 and l._pos().distance_to(feet)<.2,"book IX waits for the player"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==240 and s.answers[239]==-1 and s.deeds.get(239)==1-side and s.traces.get(239)==1-clue and Last239.result(s,956)==side and Last239.result(s,957)==clue,"keep all decisions across books"):return
	if not ok(s.echo(240).contains(Last239.AFTER[side]) and s.echo(240).contains(Last239.SIGNS[clue]),"both decisions reach book nine "+s.echo(240)):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("secret") and Last239.room(l),"the grille stays open"):return
	await use130(Last239.SITES[1])
	var balance:int=g.town.data.silver
	await use130(Last239.SITES[1])
	if not ok(g.notice==Last239.SIGNS[clue] and g.town.data.silver==balance and s.paid==240,"no second reward in the nave "+g.notice):return
	await view159("last239-hood"+str(clue))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Last239.SITES[0])
	if not ok(g.notice==Last239.AFTER[side] and g.town.data.silver==balance and s.paid==240 and not s.ready() and not w.travel_target,"the recorded greeting survives "+g.notice):return
	await view159("last239-helmet"+str(side))
	print("LAST239 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
