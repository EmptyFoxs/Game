extends "hour233.gd"

const Lash234=preload("res://saga/lash234.gd")

func sting234():
	var den:=Lash234.den(w)
	var group:String=w.packs._quest_key(den)
	if not ok(l.saga_site()=="exit" and not l.sites.has(Lash234.SITES[0]),"no lash before the two creatures"):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and w.travel_target==null,"walk through the east gate"):return
	var members:={}
	var moving:=false
	var strikes:=0
	for i in 2600:
		if not failed.is_empty() or Lash234.stage(g.saga)>=2:break
		var axis:Vector2=den-w.pos()
		var closest:=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			if not ok(f.pack.role=="sting" and f.pack.story,"named patrol only"):return
			members[f.pack.member]=true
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
	if not ok(members.size()==2 and strikes>0 and Lash234.stage(g.saga)==2 and not w.packs._ambushes.has(group) and not g.saga.ready(),"two stings defeated by touch "+str([members,strikes,Lash234.stage(g.saga),g.hp,w.pos(),w.packs._ambushes,g.page,g.tracker.active()])):return
	for j in 130:advance()
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(Lash234.stage(g.saga)==2 and l.saga_world_point()==gate and not w.packs._ambushes.has(group) and not g.saga.ready(),"return to the wall without more creatures"):return
	await road(gate,"Lash","door34")
	if not ok(l.kind=="city" and l.region==34 and not g.saga.ready() and l.saga_site()==Lash234.SITES[0],"reach the support by hand"):return
	print("STING234 ",members," ",strikes," attacks")

func tool234(side:int,forge:bool):
	var k:String=Lash234.SITES[int(forge)]
	var state:=937 if forge else 936
	var base:=0 if forge else 2
	if not space185([k]):return
	await station151(k)
	if not ok(Lash234.stage(g.saga,state)==base+1 and not g.saga.ready(),"unwind the lash or take the sample"):return
	var p:Vector2=l.sites[k].pos
	steer180(p)
	await press("nearby")
	if not ok(Lash234.stage(g.saga,state)==base+1,"no automatic selection at the center"):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	if not ok(Lash234.stage(g.saga,state)==base+2+side,"choose the tool by walking"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Lash234.stage(g.saga,state)==base+2+side and l.saga_site()==k and not g.saga.ready(),"same tool after DR34"):return
	var a:Dictionary=l.sites[k]
	p=a.pos
	if forge and side:
		steer180(p+Vector2.RIGHT*.57)
		for j in 120:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"metal cannot coil around an absent blade"):return
		steer180(p)
		for j in 115:frame_inside()
	elif forge:
		steer180(p+Vector2.LEFT*.57)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"water alone cannot temper a cold scale"):return
		steer180(p+Vector2.RIGHT*.57)
		steer180(p+Vector2.LEFT*.57)
	elif side:
		for j in 320:
			if a.count==4:break
			frame_inside()
		await press("nearby")
		if not ok(a.count==4 and not a.ready and not g.saga.ready(),"overflow is not a sample"):return
		for j in 320:
			if a.ready:break
			frame_inside()
	else:
		steer180(p+Vector2.DOWN*.59)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"must start at the top of the seam"):return
		for d in [-1,1,-1,1]:steer180(p+Vector2.DOWN*(d*.59))
	if not ok(a.ready and l.nearest()==k,"tool ready "+str([a.count,a.age,a.pos,l._pos(),g.notice])):return
	await view159("lash234-"+str(state)+"-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(state)==[34,l.kind,side],"record the work exactly once "+str([g.page,g.notice,g.saga.main_count,g.saga.trace_count])):return

func metal234(clue:int):
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and here.distance_to(l._pos())<.2 and l.saga_site()=="forge","select the sample on the square"):return
	await venue("forge")
	if not failed.is_empty():return
	await tool234(clue,true)
	if not failed.is_empty():return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"keep support separate from the metal"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func lash234(side:int):
	await pair234(side,side)

func pair234(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Lash234.live(g.saga),"start at the arch"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await metal234(clue)
		else:
			await sting234()
			if not failed.is_empty():return
			await tool234(side,false)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both tasks finished"):return
	var due:int=g.town.data.silver+g.saga.silver(234)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==235 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==235 and g.saga.answers[234]==-1 and g.saga.traces.get(234)==1-clue and Lash234.result(g.saga,936)==side and Lash234.result(g.saga,937)==clue,"separate outcomes survive"):return
	if not ok(g.saga.echo(235).contains(Lash234.AFTER[side]) and g.saga.echo(235).contains(Lash234.SIGNS[clue]),"remember both signs"):return
	if l.kind=="forge":await venue("exit")
	await venue("forge")
	await station151(Lash234.SITES[1])
	if not ok(g.notice==Lash234.SIGNS[clue] and g.town.data.silver==due,"no second sample "+g.notice):return
	await venue("exit")
	await station151(Lash234.SITES[0])
	if not ok(g.notice==Lash234.AFTER[side] and g.town.data.silver==due and g.saga.paid==235 and not g.saga.ready() and w.travel_target==null,"the scar on the wall "+g.notice):return
	print("LASH234 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
