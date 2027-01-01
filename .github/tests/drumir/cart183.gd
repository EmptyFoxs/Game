extends "journey183.gd"

const Cart183=preload("res://saga/cart183.gd")

func mixed_south()->bool:return false

func debt182(side:int):
	await super.debt182(side)
	if failed.is_empty():await cart183(side)

func clear183(keys:Array)->bool:
	for key in keys:
		if not ok(l.sites.has(key),"missing "+key):return false
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"walk to "+key):return false
		for other in l.sites:
			if other.begins_with("citizen") or other.begins_with("guard") or other.begins_with("neighbor_") or other=="merchant1":continue
			if other!=key and not ok(p.distance_to(l.sites[other].pos)>1.85,"site overlap "+str([key,other,p,l.sites[other].pos])):return false
	return true

func wheel183(side:int):
	var keys:=Cart183.SITES
	if l.kind=="castle":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[1],"reach the pump from the square"):return
	if not clear183(keys.slice(0,3)):return
	await station151(keys[0])
	if not ok(not g.saga.ready() and not Cart183.stage(g.saga),"mud cannot be taken by hand"):return
	await view159("cart183-clay"+str(side))
	if side:
		await station151(keys[2])
		if not ok(Cart183.stage(g.saga)==3,"arm lever"):return
		await portable67()
		if not ok(Cart183.stage(g.saga)==3,"save unlocked lever"):return
		var pos:Vector2=l.sites[keys[2]].pos
		await pull182(pos+Vector2.UP*1.3)
		for i in 60:frame_inside()
		if not ok(Cart183.stage(g.saga)==3,"no pressure beside pedal "+str(l._pos())):return
		await pull182(pos)
		for i in 50:frame_inside()
		if not ok(Cart183.stage(g.saga)==4 and not g.saga.ready(),"weight on pedal "+str([pos,l._pos(),g.notice])):return
		await view159("cart183-lift")
	elif g.saga.witness.history.get(733)==[31,"castle",0]:
		await station151(keys[1])
		if not ok(Cart183.stage(g.saga)==2 and not g.saga.ready(),"seal the skin in one stroke with the bandage"):return
		await portable67()
		if not ok(Cart183.stage(g.saga)==2,"sealed pressure retained"):return
	else:
		for n in [1,2,0,1]:
			await station151(keys[1])
			if not ok(Cart183.stage(g.saga)==n and not g.saga.ready(),"overpressure leaks and allows refilling"):return
		await portable67()
		if not ok(Cart183.stage(g.saga)==1,"partial pressure retained"):return
		await station151(keys[0])
		if not ok(Cart183.stage(g.saga)==1 and not g.saga.ready(),"low pressure cannot wash clay"):return
		await station151(keys[1])
		if not ok(Cart183.stage(g.saga)==2,"filled skin after reload"):return
	if not ok(l.saga_site()==keys[0],"return to wagon by hand"):return
	await station151(keys[0])
	ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(732)==[31,"city",side],"find yellow shard at axle "+g.notice)

func spoke183(side:int):
	var keys:=Cart183.SITES
	var point:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(point)<.2 and l.saga_site()=="castle","trace starts on foot"):return
	await venue("castle")
	if not ok(l.kind=="castle" and not g.saga.ready(),"castle entry not sufficient"):return
	if not clear183(keys.slice(3)):return
	await station151(keys[5])
	if not ok(not g.saga.ready() and not Cart183.stage(g.saga,733),"spring still under load"):return
	if side:
		await station151(keys[4])
		await station151(keys[4])
		if not ok(Cart183.stage(g.saga,733)==3 and not g.saga.ready(),"missed pulse gives no credit"):return
		await portable67()
		if not ok(Cart183.stage(g.saga,733)==3,"dial still running"):return
		var needle:Node3D=l.sites[keys[4]].node.get_node("Moving")
		for frame in 250:
			if absf(needle.rotation.y)<.25:break
			frame_inside()
		if not ok(absf(needle.rotation.y)<.25 and not g.saga.ready(),"wait for gold sector then interact"):return
		await view159("cart183-pulse")
		await station151(keys[4])
	else:
		await station151(keys[3])
		await station151(keys[3])
		if not ok(Cart183.stage(g.saga,733)==1 and not g.saga.ready(),"lid bound, release still needed"):return
		await station151(keys[5])
		await portable67()
		if not ok(Cart183.stage(g.saga,733)==2 and not g.saga.ready(),"released spring survives DR34"):return
		await view159("cart183-spring")
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(733)==[31,"castle",side],"identify ticking "+g.notice):return
	for frame in 3:await process_frame
	if not ok(g.hud.zones.has_all(["saga_care","saga_watch"]),"both beneficiaries available"):return
	point=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(point)<.2,"beneficiary independent of clue"):return
	if not g.saga.ready():await press("saga_close")

func cart183(side:int):
	if not ok(l.active and l.kind=="city" and l.region==31 and Cart183.live(g.saga),"south castle gate"):return
	var first:=bool(side)!=mixed_south()
	for trace in [first,not first]:
		if trace:await spoke183(side)
		else:await wheel183(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","no forced arena"):return
	var due:int=g.town.data.silver+g.saga.silver(183)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==184 and g.town.data.silver==due and l._pos().distance_to(point)<.2,"single reward where found"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.answers[183]==-1 and g.saga.traces.get(183)==1-side and not Cart183.stage(g.saga) and not Cart183.stage(g.saga,733),"cleared work, beneficiary retained"):return
	if l.kind=="city":await venue("castle")
	await station151(Cart183.SITES[3+side])
	if not ok(g.notice==Cart183.SIGNS[side],"revisit stand "+g.notice):return
	await venue("exit")
	await station151(Cart183.SITES[0])
	await view159("cart183-revisit"+str(side))
	if not ok(g.notice==Cart183.AFTER[side] and g.town.data.silver==due and g.saga.current()==184 and not g.saga.ready() and g.page=="" and l.kind=="city","revisit wheel "+g.notice):return
	print("CART183 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
