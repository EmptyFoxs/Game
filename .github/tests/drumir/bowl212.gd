extends "drawing211.gd"

const Bowl212=preload("res://saga/bowl212.gd")

func hand212(side:int):
	var keys:=Bowl212.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="temple","no transfer to the temple"):return
	await venue("temple")
	if not ok(l.kind=="temple" and not g.saga.ready() and not g.saga.trace_count,"no progress on entry"):return
	if not space185(keys.slice(2)):return
	await station151(keys[4])
	if not ok(not Bowl212.stage(g.saga,849),"cold water gives no warmth"):return
	if side:
		await station151(keys[2])
		var hand:Dictionary=l.sites[keys[2]]
		if not Bowl212.stage(g.saga,849):
			for j in 250:
				if absf(hand.age-2.)<.1:break
				frame_inside()
			await press("nearby")
		await press("nearby")
		if not ok(Bowl212.stage(g.saga,849)==3 and not g.saga.ready(),"open palm twice is not a signal"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Bowl212.stage(g.saga,849)==3 and l.saga_site()==keys[2],"keep the first gesture"):return
		hand=l.sites[keys[2]]
		for j in 250:
			if hand.age>3.35:break
			frame_inside()
		await view159("bowl212-fist")
		await press("nearby")
	else:
		await station151(keys[3])
		await station151(keys[2])
		if not ok(Bowl212.stage(g.saga,849)==1 and not g.saga.ready(),"scalding water rejected"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Bowl212.stage(g.saga,849)==1 and l.saga_site()==keys[4],"still needs cold water"):return
		await station151(keys[4])
		if not ok(Bowl212.stage(g.saga,849)==2 and not g.saga.ready(),"carry warm water back to the hand"):return
		await view159("bowl212-font")
		await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(849)==[18,"temple",side],"hand result "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"support choice remains independent"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func basin212(side:int):
	var keys:=Bowl212.SITES
	if not ok(l.saga_site()==keys[0],"start at the bowl "+l.saga_site()):return
	if not space185(keys.slice(0,2)):return
	await station151(keys[1])
	if not ok(not Bowl212.stage(g.saga) and not g.saga.ready(),"find out what Lait needs before turning the clock"):return
	await station151(keys[0])
	if not ok(Bowl212.stage(g.saga)==1 and not g.saga.ready(),"touch alone gives no answer"):return
	if side:
		await station151(keys[1])
		if not ok(Bowl212.stage(g.saga)==3 and l.saga_site()==keys[1],"turn the hourglass"):return
		var p:Vector2=l.sites[keys[1]].pos
		for j in 35:frame_inside()
		steer180(p+Vector2.RIGHT*2.6)
		for j in 195:frame_inside()
		if not ok(Bowl212.stage(g.saga)==3 and is_zero_approx(l.sites[keys[1]].age),"sand resets on leaving "+str([p,l._pos(),Bowl212.stage(g.saga)])):return
		await station151(keys[1])
		for j in 70:frame_inside()
		await view159("bowl212-sand")
		for j in 120:frame_inside()
		if not ok(Bowl212.stage(g.saga)==4 and not g.saga.ready(),"empty hourglass must travel back"):return
	else:
		var p:Vector2=l.sites[keys[0]].pos
		steer180(p+Vector2.RIGHT)
		for j in 145:frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and Bowl212.stage(g.saga)==1,"wrong side cannot catch the reflection"):return
		steer180(p+Vector2.LEFT)
		for j in 175:frame_inside()
		if not ok(Bowl212.stage(g.saga)==2,"meet the reflection on the left "+str([p,l._pos(),l.sites[keys[0]].part.position])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Bowl212.stage(g.saga)==(4 if side else 2) and l.saga_site()==keys[0],"carry the clock or remember the reflection across DR34"):return
	if side:await station151(keys[0])
	else:
		var p:Vector2=l.sites[keys[0]].pos
		steer180(p+Vector2.RIGHT)
		for j in 230:frame_inside()
		await press("nearby")
		if not ok(Bowl212.stage(g.saga)==2 and not g.saga.ready(),"if the reflection catches up, try again"):return
		steer180(p+Vector2.LEFT)
		for j in 233:frame_inside()
		steer180(p+Vector2.RIGHT)
		await view159("bowl212-lag")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(848)==[18,"city",side],"basin result "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	if g.saga.decision<0:await press("saga_close")

func bowl212(side:int):
	await pair212(side,side)

func pair212(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==18 and Bowl212.live(g.saga),"start in First Temple "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await hand212(clue)
		else:await basin212(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical solution determines the answer"):return
	var due:int=g.town.data.silver+g.saga.silver(212)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.saga.paid==212,"separate choice for the Shadow"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==213 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment at the last object"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==213 and g.saga.traces.get(212)==1-clue and g.saga.promise(222)==1-side and Bowl212.result(g.saga,848)==side and Bowl212.result(g.saga,849)==clue,"both outcomes and promise survive transfer"):return
	if l.kind=="temple":await venue("exit")
	await venue("temple")
	await station151(Bowl212.SITES[2])
	if not ok(g.notice==Bowl212.SIGNS[clue] and g.town.data.silver==due,"the hand remembers "+g.notice):return
	steer180(l.sites[Bowl212.SITES[2]].pos+Vector2(-.86,1.31))
	await view159("bowl212-hand"+str(clue))
	await venue("exit")
	await station151(Bowl212.SITES[0])
	if not ok(g.notice==Bowl212.AFTER[side] and g.town.data.silver==due and g.saga.paid==213,"no duplicate payment "+g.notice):return
	steer180(l.sites[Bowl212.SITES[0]].pos+Vector2(-.84,1.35))
	await view159("bowl212-after"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==18 and g.saga.current()==213 and not g.saga.ready(),"walk to the next town"):return
	print("BOWL212 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
