extends "keeper248.gd"

const Fairy249=preload("res://saga/fairy249.gd")

func choose249(trace:bool,side:int):
	var key:String=Fairy249.SITES[int(trace)]
	var k:=997 if trace else 996
	if trace:await station151(key)
	else:await use130(key)
	if not ok(Fairy249.stage(g.saga,k)==1 and not g.saga.ready(),"inspect the flower or waterway "+str([l.saga_site(),g.notice,l.nearest()])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Fairy249.stage(g.saga,k)==1,"inspect without committing to a method"):return
	steer180(p+Vector2.RIGHT*(.6 if side else -.6))
	await press("nearby")
	if not ok(Fairy249.stage(g.saga,k)==2+side,"stand beside the chosen supply "+str([key,l._pos(),p,l.nearest()])):return
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(Fairy249.stage(g.saga,k)==2+side and feet.distance_to(l._pos())<.2 and l.sites.has(key) and p.distance_to(l.sites[key].pos)<.01,"restore flower or channel after transfer "+str([trace,p,l._pos(),l.saga_site()])):return

func water249(side:int):
	var key:String=Fairy249.SITES[0]
	if not ok(l.saga_site()=="dungeon","search below the city"):return
	await venue("dungeon")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.under_city and Fairy249.room(l)==996 and not g.saga.ready() and not l.sites.has("fit34_work"),"the channel replaces the old lock"):return
	if not l.done("secret"):
		await use130(key)
		if not ok(l.saga_site()=="secret" and not Fairy249.stage(g.saga),"the sluice is behind the grate"):return
		await use130("secret")
	if not ok(l.done("secret") and l.saga_site()==key and not g.saga.main_count and not g.saga.ready(),"grate gives access but no credit"):return
	await choose249(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.UP*.58)
		for j in 90:frame_inside()
		steer180(p)
		await press("nearby")
		if not ok(a.age>.9 and not a.ready and Fairy249.stage(g.saga)==3,"a flood would wash the fairy away"):return
		steer180(p+Vector2.DOWN*.58)
		for j in 70:
			if a.age<.74:break
			frame_inside()
		steer180(p)
		if not ok(a.ready and a.age>=.5 and a.age<=.8,"drain the excess first "+str([a.age,a.title,l._pos(),p])):return
	else:
		steer180(p+Vector2.DOWN*.55)
		for j in 20:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Fairy249.stage(g.saga)==2,"dry stems draw no water"):return
		for j in 96:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y<.7,"wick saturated"):return
	await view159("fairy249-water"+str(side))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Fairy249.stage(g.saga)==4+side and l.done("secret") and not g.saga.ready(),"keep full basin or wet stem"):return
	a=l.sites[key]
	steer180(p+Vector2.RIGHT*.55)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"cannot skip the pegs or discharge point"):return
	if side:steer180(p+Vector2.DOWN*.55)
	else:
		for peg in Fairy249.PEGS:steer180(p+peg)
	if not ok(a.ready,"connect water to the root "+str([l._pos(),p,a.step,a.title])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(996)==[35,"dungeon",side],"method chosen in the channel "+str([g.notice,g.page])):return
	if g.saga.decision<0:await press("saga_close")

func pollen249(clue:int):
	var keys:=Fairy249.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"choose the trail in place"):return
	if l.kind=="dungeon":await venue("exit")
	if not failed.is_empty() or not space185(keys.slice(1)):return
	if not ok(l.saga_site()==keys[1] and l.sites[keys[1]].pos.distance_to(l.sites[keys[2]].pos)>3.,"two flower beds in the city "+str([l.saga_site(),l.sites[keys[1]].pos,l.sites[keys[2]].pos])):return
	await station151(keys[2])
	if not ok(not Fairy249.stage(g.saga,997) and not g.saga.ready(),"no pollen or dew yet"):return
	await choose249(true,clue)
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[2] and not g.saga.ready(),"carry supplies to the temple"):return
	await station151(keys[2])
	if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[2]]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.LEFT*.58)
		steer180(p+Vector2.RIGHT*.58)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"brush both sides of the bud"):return
		steer180(p+Vector2.LEFT*.58)
	else:
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"no dew away from the leaf"):return
		steer180(p)
		for j in 120:
			if a.ready:break
			frame_inside()
	if not ok(a.ready and a.tool.visible,"dew or pollen on the recipient "+str([p,l._pos(),a.step,a.age])):return
	await view159("fairy249-pollen"+str(clue))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(997)==[35,"city",clue],"protect wing or pollinate bud "+str([g.notice,g.page,g.saga.goal()])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of flower"):return
	if not g.saga.ready():await press("saga_close")

func pair249(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==35 and Fairy249.live(g.saga),"Lana needs help in Statue City"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await pollen249(clue)
		else:await water249(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no menu sequence after reaching the roots"):return
	var due:int=g.town.data.silver+g.saga.silver(249)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==250 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==250 and s.traces.get(249)==1-clue and s.answers[249]==-1 and not s.ready() and not w.travel_target,"the next task waits for the player"):return
	if not ok(s.echo(250).contains(Fairy249.AFTER[side]) and s.echo(250).contains(Fairy249.SIGNS[clue]),"both choices remembered"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	var key:String=Fairy249.SITES[0]
	if not ok(l.sites.has(key) and l.done("secret") and not s.ready(),"old gate stays open"):return
	await use130(key)
	var balance:int=g.town.data.silver
	await use130(key)
	if not ok(g.notice==Fairy249.AFTER[side] and g.town.data.silver==balance and not s.ready(),"same channel and no credit for the new bowls"):return
	await view159("fairy249-rill"+str(side))
	await venue("exit")
	key=Fairy249.SITES[2]
	await station151(key)
	if not ok(g.notice==Fairy249.SIGNS[clue] and g.town.data.silver==balance and s.paid==250 and s.current()==250 and not w.travel_target,"the blossom remains in the city "+g.notice):return
	await view159("fairy249-return"+str(clue))
	print("FAIRY249 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
