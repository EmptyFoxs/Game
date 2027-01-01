extends "voice196.gd"

const Family197=preload("res://saga/family197.gd")

func voice196(side:int):
	await super.voice196(side)
	if failed.is_empty():await family197(side)

func wax197(side:int):
	var keys:=Family197.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and g.saga.tracing and here.distance_to(l._pos())<.2 and l.saga_site()=="market","choose wax on foot"):return
	await venue("market")
	if not ok(l.kind=="market" and not g.saga.ready() and not g.saga.trace_count,"the counter needs a real sign"):return
	if not space185(keys.slice(4)):return
	await station151(keys[5])
	if not ok(not Family197.stage(g.saga,789),"empty slate"):return
	if side:
		await station151(keys[6])
		await station151(keys[5])
		if not ok(Family197.stage(g.saga,789)==3,"arrow pointing at the merchant"):return
		await station151(keys[6])
		await portable67()
		if not failed.is_empty():return
		if not ok(Family197.stage(g.saga,789)==4 and l.saga_site()==keys[5],"arrow pointing to door after loading"):return
		await view159("family197-sign")
	else:
		await station151(keys[4])
		await station151(keys[4])
		if not ok(Family197.stage(g.saga,789)==1,"wax still cold"):return
		for i in 176:frame_inside()
		if not ok(Family197.stage(g.saga,789)==0,"wax melting away"):return
		await station151(keys[4])
		for j in 150:
			if l.sites[keys[4]].lit:break
			frame_inside()
		await view159("family197-wax")
		await station151(keys[4])
		await portable67()
		if not failed.is_empty():return
		if not ok(Family197.stage(g.saga,789)==2 and l.saga_site()==keys[5],"a portable impression"):return
	await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(789)==[25,"market",side],"market result "+g.notice):return
	here=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(g.saga.decision==side and not g.saga.tracing and l._pos().distance_to(here)<.2,"write the notice without jumping"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func escort197(side:int):
	var keys:=Family197.SITES
	if not space185(keys.slice(0,4)):return
	g.saga.signal_event("meet",25,g.saga.speaker())
	await station151(keys[1])
	if not ok(not g.saga.ready() and not Family197.stage(g.saga),"cannot recognise a relative without the father"):return
	if side:
		await station151(keys[2])
		await portable67()
		if not failed.is_empty():return
		if not ok(Family197.stage(g.saga)==3 and l.saga_site()==keys[3],"name passed to line"):return
		await station151(keys[3])
		if Family197.result(g.saga,789)!=1:
			if not ok(Family197.stage(g.saga)==4 and not g.saga.ready(),"ask to delay departure first"):return
			await station151(keys[2])
		if not ok(Family197.stage(g.saga)==5 and not g.saga.ready(),"number of the right wagon"):return
		await station151(keys[3])
	else:
		await station151(keys[0])
		await portable67()
		if not failed.is_empty():return
		if not ok(Family197.stage(g.saga)==1 and l.saga_site()==keys[1],"father ready to walk"):return
		await view159("family197-father")
		await station151(keys[1])
		for i in 900:
			if Family197.stage(g.saga)!=1:break
			frame_inside()
		if not g.saga.ready():
			if not ok(Family197.stage(g.saga)==2,"father walks to list "+str([l._pos(),l.sites[keys[0]].person.position,l.sites[keys[1]].pos])):return
			await station151(keys[1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(788)==[25,"city",side],"reply from the family "+str([g.notice,g.page])):return
	if g.saga.decision<0:await press("saga_close")

func family197(side:int):
	if not ok(l.active and l.kind=="city" and l.region==25 and Family197.live(g.saga),"start in White Watch "+str([l.kind,g.saga.current(),g.page])):return
	for clue in [bool(side),not bool(side)]:
		if clue:await wax197(side)
		else:await escort197(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the physical choice decides the vow"):return
	var at:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(197)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==198 and g.town.data.silver==due and l._pos().distance_to(at)<.2,"pay once where the family was located"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==198 and g.saga.traces.get(197)==side and g.saga.answers[197]==side and g.saga.witness.history.get(788)==[25,"city",side] and g.saga.witness.history.get(789)==[25,"market",side],"family choices after restoring"):return
	if l.kind=="city":await venue("market")
	await station151(Family197.SITES[5])
	if not ok(g.notice==Family197.SIGNS[side] and g.town.data.silver==due,"read notice again"):return
	await venue("exit")
	await station151(Family197.SITES[3 if side else 1])
	if not ok(g.notice==Family197.AFTER[side] and g.town.data.silver==due and l.sites[Family197.SITES[1]].person.visible==(side==0),"father or red flag on return "+g.notice):return
	await view159("family197-end"+str(side))
	if not ok(l.kind=="city" and l.region==25 and g.saga.current()==198 and not g.saga.ready(),"on foot to Erik"):return
	print("FAMILY197 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
