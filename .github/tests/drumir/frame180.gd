extends "cross180.gd"

const Frame180=preload("res://saga/frame180.gd")

func call179(side:int):
	await super.call179(side)
	if failed.is_empty():await frame180(side)

func steer180(p:Vector2):
	finger(true)
	for j in 150:
		var aim:Vector2=p-l._pos()
		if aim.length()<.16:break
		var point:Vector3=g.hero.position+Vector3(aim.x,0.,aim.y)
		drag.position=stick.position+g.camera.unproject_position(g.hero.position).direction_to(g.camera.unproject_position(point))*72.
		g.hud._input(drag)
		frame_inside()
	finger(false)
	for j in 5:frame_inside()

func copper180(side:int):
	var keys:=Frame180.SITES
	await venue("forge")
	if not ok(l.kind=="forge" and l.sites.has_all(keys.slice(0,3)) and not l.sites.has("fit34_work") and not g.saga.ready(),"enter the forge on foot"):return
	await station151(keys[2])
	if not ok(not Frame180.stage(g.saga) and not g.saga.ready(),"arch alone cannot open"):return
	await station151(keys[side])
	if not ok(Frame180.stage(g.saga)==(5 if side else 1),"take wire or fork"):return
	if side:
		await portable67()
		await station151(keys[2])
		if not ok(Frame180.stage(g.saga)==5 and not g.saga.ready(),"wrong pitch"):return
		for j in range(1,Frame180.pitch(g.saga)):await station151(keys[1])
		if not ok(Frame180.stage(g.saga)==7 and not g.saga.ready(),"three marks on Mira's chart"):return
	else:
		steer180(Frame180.PINS[0])
		if not ok(Frame180.stage(g.saga)==2,"first guide "+str(l._pos())):return
		await portable67()
		if not ok(Frame180.stage(g.saga)==2,"wire held on first guide"):return
		steer180(Frame180.PINS[1])
		if not ok(Frame180.stage(g.saga)==3,"second guide "+str(l._pos())):return
	await view159("frame180-arch-"+str(side))
	await station151(keys[2])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(720)==[22,"forge",side] and not Frame180.stage(g.saga),"frame confirmed in person"):return
	if not side:
		await press("saga_close")
		await venue("exit")

func mine180(side:int):
	var keys:=Frame180.SITES
	await menu_action("guide_saga")
	var spot:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and l._pos().distance_to(spot)<.2 and l.saga_site()=="dungeon","walk to mine"):return
	await venue("dungeon")
	if not ok(l.under_city and l.kind=="dungeon" and not l.level and not l.sites.has("fit34_work") and l.sites.has_all(keys.slice(3)),"same mine"):return
	if not l.done("chest"):
		await use130(keys[3])
		if not ok(not Frame180.stage(g.saga,721) and not g.saga.ready(),"real chest needed"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[3],"chest alone gives no credit"):return
	await use130(keys[5])
	if not ok(not Frame180.stage(g.saga,721),"no blank tags"):return
	var first:String=keys[4 if side else 3]
	await use130(first)
	await portable67()
	if not ok(l.near(first) and Frame180.stage(g.saga,721)==(4 if side else 1),"keep reed or cord"):return
	await use130(keys[5])
	if not ok(Frame180.stage(g.saga,721)==(5 if side else 2),"fit the tag"):return
	await use130(first)
	if side and Frame180.stage(g.saga,721)==5:
		for j in 210:
			if l.sites[first].down:break
			frame_inside()
		await use130(first)
	if not ok(Frame180.stage(g.saga,721)==(6 if side else 3) and not g.saga.ready(),"second eye or strike under press"):return
	await view159("frame180-mine-"+str(side))
	await use130(keys[5])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(721)==[22,"dungeon",side] and not Frame180.stage(g.saga,721),"finished tag"):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and spot.distance_to(l._pos())<.2,"independent decision"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func frame180(side:int):
	if not ok(l.active and l.region==22 and l.kind=="city" and g.saga.current()==180 and Frame180.live(g.saga),"start with Erik"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await mine180(side)
		else:await copper180(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing,"both tasks ready"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(180)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==181 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==181 and g.saga.traces.get(180)==1-side and g.saga.witness.history.get(720)==[22,"forge",side] and g.saga.witness.history.get(721)==[22,"dungeon",side],"both results kept"):return
	if l.kind=="forge":
		await venue("exit")
		await venue("dungeon")
	await use130(Frame180.SITES[5])
	if not ok(g.notice==Frame180.SIGNS[side] and g.town.data.silver==due,"return to tag "+g.notice):return
	await venue("exit")
	await venue("forge")
	await station151(Frame180.SITES[2])
	await view159("frame180-open-"+str(side))
	if not ok(g.notice==Frame180.AFTER[side] and g.town.data.silver==due and not g.saga.ready(),"return to frame "+g.notice):return
	await venue("exit")
	if not ok(l.kind=="city" and l.region==22 and g.saga.active and g.saga.current()==181 and not g.saga.ready(),"leave for Durin"):return
	print("FRAME180 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
