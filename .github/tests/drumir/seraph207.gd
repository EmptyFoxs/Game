extends "soul206.gd"

const Seraph207=preload("res://saga/seraph207.gd")

func soul206(side:int):
	await super.soul206(side)
	if failed.is_empty():await seraph207(side)

func signal207(side:int):
	var keys:=Seraph207.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()==keys[2],"seek wing on foot"):return
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Seraph207.stage(g.saga,829),"spire alone cannot signal"):return
	if side:
		for j in 2:await station151(keys[4])
		if not ok(Seraph207.stage(g.saga,829)==2 and l.saga_site()==keys[3],"gold first, one order per post"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Seraph207.stage(g.saga,829)==2 and l.saga_site()==keys[3],"carry the gold feather through DR34"):return
		await station151(keys[3])
		if not ok(Seraph207.stage(g.saga,829)==3 and not g.saga.ready() and l.saga_site()==keys[2],"bring both quills back"):return
		await view159("seraph207-quills")
	else:
		var p:Vector2=l.sites[keys[2]].pos
		steer180(p-Seraph207.MIRROR)
		await station151(keys[2])
		if not ok(not g.saga.ready(),"wrong side of the mirror"):return
		steer180(p+Seraph207.MIRROR)
		await view159("seraph207-healers")
	if side:await station151(keys[2])
	else:await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(829)==[30,"city",side],"wing recorded "+str([g.page,g.notice,l._pos()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"recipient independent of signal"):return
	if not g.saga.ready():await press("saga_close")

func passage207(side:int):
	var keys:=Seraph207.SITES
	await station151(keys[0])
	if not ok(Seraph207.stage(g.saga)==1 and not g.saga.ready(),"the gate alone cannot pass anyone"):return
	if side:
		await station151(keys[1])
		await station151(keys[1])
		if not ok(Seraph207.stage(g.saga)==4 and not g.saga.ready(),"cannot cover the stone in sunlight"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Seraph207.stage(g.saga)==4 and l.saga_site()==keys[1],"wait for shadow after transfer"):return
		for i in 260:
			if l.sites[keys[1]].hit:break
			frame_inside()
		if not ok(l.sites[keys[1]].hit and not g.saga.ready(),"shadow only opens a window"):return
		await view159("seraph207-shadow")
		await press("nearby")
	else:
		var p:Vector2=l.sites[keys[0]].pos
		steer180(p+Seraph207.PLATES[1])
		for i in 155:frame_inside()
		if not ok(Seraph207.stage(g.saga)==1,"no families ahead of the wounded"):return
		steer180(p+Seraph207.PLATES[0])
		for i in 41:frame_inside()
		steer180(p)
		for i in 52:frame_inside()
		if not ok(Seraph207.stage(g.saga)==1 and is_zero_approx(l.sites[keys[0]].age),"leaving the plate releases the gate"):return
		for group in 2:
			steer180(p+Seraph207.PLATES[group])
			for i in 180:
				if Seraph207.stage(g.saga)==group+2:break
				if i==67:await view159("seraph207-cross"+str(group))
				frame_inside()
			if not ok(Seraph207.stage(g.saga)==group+2 and not g.saga.ready(),"group crossed "+str([group,p,l._pos()])):return
			if group==0:
				await portable67()
				if not failed.is_empty():return
				if not ok(Seraph207.stage(g.saga)==2 and l.sites[keys[0]].pos.is_equal_approx(p) and l.saga_site()==keys[0],"first group safe after transfer"):return
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(828)==[30,"city",side],"gate or stone "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func seraph207(side:int):
	if not ok(l.active and l.kind=="city" and l.region==30 and Seraph207.live(g.saga),"start at Citadel "+str([g.saga.current(),g.page,l.kind])):return
	var keys:=Seraph207.SITES
	if not space185(keys):return
	for trace in [bool(side),not bool(side)]:
		if trace:await signal207(side)
		else:await passage207(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical passage settles the vow"):return
	var at:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(207)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==208 and g.town.data.silver==due and l._pos().distance_to(at)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==208 and g.saga.answers[207]==side and g.saga.traces.get(207)==1-side and Seraph207.result(g.saga,828)==side and Seraph207.result(g.saga,829)==side,"vow and independent recipient survive transfer"):return
	await venue("inn")
	await venue("exit")
	if not failed.is_empty():return
	for i in [2,side]:
		await station151(keys[i])
		if not ok(g.notice==(Seraph207.SIGNS[side] if i==2 else Seraph207.AFTER[side]) and g.town.data.silver==due,"return without reward "+g.notice):return
		steer180(l.sites[keys[i]].pos+Vector2(-.88,1.3))
		await view159("seraph207-return%d-%d"%[side,i])
	if not ok(l.kind=="city" and l.region==30 and g.saga.current()==208 and not g.saga.ready(),"reach the next chapter in the Citadel"):return
	print("SERAPH207 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
