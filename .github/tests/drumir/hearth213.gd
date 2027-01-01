extends "bowl212.gd"

const Hearth213=preload("res://saga/hearth213.gd")

func kindling213(side:int,reverse:bool):
	var keys:=Hearth213.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"begin the kindling search on the spot"):return
	if l.kind=="house":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"walk to the block outside the forge "+l.saga_site()):return
	if not space185(keys.slice(3)):return
	if side:
		var first:=1 if reverse else 2
		var last:String=keys[6-first]
		for j in 2:await station151(keys[3+first])
		await station151(keys[3])
		if not ok(Hearth213.stage(g.saga,853)==first and l.saga_site()==last and not g.saga.ready(),"one kind of bark is not a bundle"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Hearth213.stage(g.saga,853)==first and l.saga_site()==last,"retain the kind of wood across DR34"):return
		await station151(last)
		if not ok(Hearth213.stage(g.saga,853)==3 and l.saga_site()==keys[3] and not g.saga.ready(),"carry both strips back on foot"):return
		await view159("hearth213-bark")
		await station151(keys[3])
	else:
		await station151(keys[3])
		if not ok(Hearth213.stage(g.saga,853)==4 and not g.saga.ready(),"lift the axe without splitting the log"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Hearth213.stage(g.saga,853)==4 and l.saga_site()==keys[3],"resume at the block"):return
		var block:Dictionary=l.sites[keys[3]]
		steer180(block.pos+Vector2(-.77,.72))
		for j in 120:
			if not block.aligned:break
			frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready() and Hearth213.stage(g.saga,853)==4 and "мимо" in g.notice,"a glancing blow must miss "+str([g.notice,l._pos(),block.pos,l.nearest()])):return
		for j in 120:
			if block.aligned:break
			frame_inside()
		if not ok(block.aligned and not g.saga.ready(),"waiting alone never splits the log"):return
		await view159("hearth213-axe")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(853)==[16,"city",side],"kindling in the forge yard "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"keep the assistance choice separate from the craft"):return
	if not g.saga.ready():await press("saga_close")

func draft213(side:int):
	var keys:=Hearth213.SITES
	if not ok(l.kind=="city" and l.saga_site()=="house","walk to the old house "+l.saga_site()):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not Hearth213.stage(g.saga),"a doorway does not install a hearth"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[1])
	if not ok(not Hearth213.stage(g.saga),"empty niche without a hearth"):return
	await station151(keys[0])
	for j in 9:frame_inside()
	if not ok(Hearth213.stage(g.saga)==1 and not g.saga.ready() and l.sites[keys[0]].part.rotation.z<-.7,"smoke shows a crosswind"):return
	await view159("hearth213-wind"+str(side))
	if side:
		await station151(keys[2])
		var track:Vector2=l.sites[keys[2]].pos
		steer180(track-Vector2.DOWN*.55)
		await press("nearby")
		if not ok(Hearth213.stage(g.saga)==2 and l.saga_site()==keys[2],"the bolt misses at the open end"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Hearth213.stage(g.saga)==2 and l.saga_site()==keys[2],"shutter remains unlatched on return"):return
		steer180(track+Vector2.DOWN*1.12)
		if not ok(l.sites[keys[2]].aligned and l.nearest()==keys[2],"the bolt reaches its socket "+str([l._pos(),track,l.nearest()])):return
		await view159("hearth213-latch")
		await press("nearby")
		for j in 9:frame_inside()
		if not ok(Hearth213.stage(g.saga)==3 and not g.saga.ready() and absf(l.sites[keys[0]].part.rotation.z)<.1,"bolt stops the draft but a hearth is still needed"):return
		await station151(keys[0])
	else:
		await station151(keys[1])
		if not ok(Hearth213.stage(g.saga)==1 and not g.saga.ready(),"the niche cannot summon a brazier"):return
		for j in 3:await station151(keys[0])
		if not ok(Hearth213.stage(g.saga)==4 and l.saga_site()==keys[1],"pick up, put down, pick up the brazier"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Hearth213.stage(g.saga)==4 and l.saga_site()==keys[1],"carry the brazier through DR34"):return
		steer180(Vector2(.97,.31))
		var pan:Node3D=l.sites[keys[0]].pan
		if not ok(pan.visible and g.xz(pan.global_position).distance_to(l._pos())<.67 and not g.saga.ready(),"the coals follow the carrier"):return
		await view159("hearth213-carry")
		await station151(keys[1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(852)==[16,"house",side],"hearth placement "+str([g.page,g.notice])):return

func hearth213(side:int):
	await pair213(side,side)

func pair213(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==16 and Hearth213.live(g.saga),"arrive in the first city "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await kindling213(clue,side!=clue)
		else:await draft213(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the physical placement decides the outcome"):return
	var due:int=g.town.data.silver+g.saga.silver(213)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==214 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment where the hearth work ended"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==214 and g.saga.answers[213]==-1 and g.saga.traces.get(213)==1-clue and Hearth213.result(g.saga,852)==side and Hearth213.result(g.saga,853)==clue,"two physical results and separate help survive DR34"):return
	var keys:=Hearth213.SITES
	if l.kind=="house":await venue("exit")
	await venue("house")
	await station151(keys[1-side])
	var base:Node3D=l.sites[keys[0]].node
	if not ok(g.notice==Hearth213.AFTER[side] and base.get_child_count()==2+2*side and g.town.data.silver==due,"guests gather at a communal hearth only "+g.notice):return
	steer180(Vector2(-.12,2.71))
	await view159("hearth213-home"+str(side))
	await venue("exit")
	await station151(keys[3])
	if not ok(g.notice==Hearth213.SIGNS[clue] and g.town.data.silver==due and g.saga.paid==214,"no second payment at the block "+g.notice):return
	if not ok(l.active and l.kind=="city" and l.region==16 and g.saga.current()==214 and not g.saga.ready(),"next task starts on foot"):return
	print("HEARTH213 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
