extends "sign230.gd"

const Rat231=preload("res://saga/rat231.gd")

func stairs231(key:String):
	var level:int=l.level
	for attempt in 8:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		for j in 1500:
			if not l.active or l.level!=level or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.level!=level or g.page!="":break
	ok(l.active and l.level!=level,"walk to "+key+" "+str([l._pos(),g.notice,g.page]))

func climb231():
	while l.level>0 and failed.is_empty():await stairs231("exit")
	if not failed.is_empty():return
	fight_inside()
	await venue("exit")

func descend231():
	await venue("dungeon")
	while l.sites.has("down") and failed.is_empty():await stairs231("down")
	ok(Rat231.room(l),"real descent to the keeper "+str([l.level,l.sites.keys()]))

func crown231(side:int):
	var keys:=Rat231.SITES
	await descend231()
	if not failed.is_empty():return
	if not ok(l.done("boss") or not l.sites.has(keys[0]),"no crown before victory"):return
	for attempt in 9:
		fight_inside()
		if l.done("boss") or not failed.is_empty():break
		await menu_action("guide_walk:boss")
		for i in 1100:
			if l.danger() or (l.trail.is_empty() and i>60) or not failed.is_empty():break
			frame_inside()
	fight_inside()
	if not ok(l.done("boss") and not g.saga.ready() and l.saga_site()==keys[0],"keeper defeated, crown still on the throne "+str([l.saga_site(),l.sites.keys(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	var key:String=keys[1+side]
	await use130(key)
	if not ok(not Rat231.stage(g.saga) and l.done("boss"),"cannot decide without the crown"):return
	await use130(keys[0])
	await use130(key)
	await portable67()
	if not failed.is_empty():return
	if not ok(Rat231.stage(g.saga)==2+side and l.saga_site()==key and l.done("boss"),"keep the crown without reviving the keeper"):return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p)
		for j in 150:
			if a.ready:break
			frame_inside()
	else:
		steer180(p+Vector2.UP*.61)
		steer180(p+Vector2.DOWN*.61)
	if not ok(a.ready and l.nearest()==key,"lower the crown or raise spears "+str([l._pos(),p,l.nearest(),a.age])):return
	await view159("rat231-crown"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(924)==[12,"dungeon",side],"leave the crown or guard the pack "+g.notice):return
	if g.saga.decision<0:
		await press("saga_close")
		await climb231()

func tithe231(clue:int):
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="landmark","walk to the statue from the city "+str([l.saga_site(),l.sites.keys(),g.notice])):return
	var key:String=Rat231.SITES[3+clue]
	await station151(key)
	if not ok(not Rat231.stage(g.saga,925),"check the list first"):return
	await station151("landmark")
	if not ok(Rat231.stage(g.saga,925)==1 and not g.saga.ready(),"the statue gives only the list "+g.notice):return
	await station151(key)
	await portable67()
	if not failed.is_empty():return
	if not ok(Rat231.stage(g.saga,925)==2+clue and l.saga_site()==key,"same task after DR34"):return
	var a:Dictionary=l.sites[key]
	if clue:
		steer180(a.pos+Vector2.RIGHT*.61)
		steer180(a.pos+Vector2.UP*.61)
	else:steer180(a.pos+Vector2.LEFT*.52)
	if not ok(a.ready and l.nearest()==key,"balance or set the trap "+str([l._pos(),a.pos,l.nearest()])):return
	await view159("rat231-tithe"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(925)==[12,"city",clue],"return cheese or catch the collector "+g.notice):return
	await press("saga_care" if clue else "saga_watch")
	if not g.saga.ready():await press("saga_close")

func rat231(side:int):
	await pair231(side,side)

func pair231(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Rat231.live(g.saga),"return to the mine from the streets "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await tithe231(clue)
		else:await crown231(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second choice over the crown"):return
	var due:int=g.town.data.silver+g.saga.silver(231)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==232 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"earn a single reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==232 and s.answers[231]==side and s.traces.get(231)==1-clue and Rat231.result(s,924)==side and Rat231.result(s,925)==clue,"keep crown, tithe and support separately"):return
	if not ok(s.echo(232).contains(Rat231.AFTER[side]) and s.echo(232).contains(Rat231.SIGNS[clue]),"two separate consequences in journal"):return
	if l.kind=="city":await descend231()
	if not ok(l.done("boss") and Rat231.room(l),"no second keeper"):return
	await use130(Rat231.SITES[0])
	var balance:int=g.town.data.silver
	await use130(Rat231.SITES[0])
	if not ok(g.notice==Rat231.AFTER[side] and g.town.data.silver==balance and s.paid==232,"the pack remembers "+g.notice):return
	await climb231()
	balance=g.town.data.silver
	await station151(Rat231.SITES[3+clue])
	if not ok(g.notice==Rat231.SIGNS[clue] and g.town.data.silver==balance and s.paid==232,"one tithe "+g.notice):return
	if not ok(l.active and l.kind=="city" and l.region==12 and not s.ready(),"continue above the mine"):return
	print("RAT231 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
