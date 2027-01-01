extends "raft195.gd"

const Voice196=preload("res://saga/voice196.gd")

func raft195(side:int):
	await super.raft195(side)
	if failed.is_empty():await voice196(side)

func horn196(side:int):
	var keys:=Voice196.SITES
	var at:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="city" and l._pos().distance_to(at)<.2 and l.saga_site()==keys[3],"go to Gleb without relocation"):return
	if not space185(keys.slice(3)):return
	g.saga.signal_event("meet",25,g.saga.speaker())
	await station151(keys[5])
	if not ok(not g.saga.ready() and not Voice196.stage(g.saga,785),"no award for a conversation or blowing the long horn first"):return
	if side:
		await station151(keys[4])
		await station151(keys[5])
		await station151(keys[5])
		if not ok(not Voice196.stage(g.saga,785),"a long-long ending loses the call"):return
		await station151(keys[4])
		await portable67()
		if not failed.is_empty():return
		if not ok(Voice196.stage(g.saga,785)==2 and l.saga_site()==keys[5],"short call saved"):return
		await station151(keys[5])
		await view159("voice196-horn")
		await station151(keys[4])
	else:
		await station151(keys[3])
		await station151(keys[3])
		if not ok(Voice196.stage(g.saga,785)==1,"words blown away on exhale"):return
		await portable67()
		if not failed.is_empty():return
		for j in 180:
			if l.sites[keys[3]].lit:break
			frame_inside()
		await view159("voice196-breath")
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(785)==[25,"city",side],"the voice reaches Katya "+str([g.page,g.notice])):return
	at=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and at.distance_to(l._pos())<.2,"keep the message in place"):return
	if not g.saga.ready():await press("saga_close")

func cord196(side:int):
	var keys:=Voice196.SITES
	if not ok(l.saga_site()=="house","find the broken cord"):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not g.saga.main_count,"visiting alone cannot fix a cord"):return
	if not space185(keys.slice(0,3)):return
	var helper:=Voice196.result(g.saga,785)
	if side:
		await station151(keys[2])
		steer180(Voice196.HOUSE[2]+Vector2.DOWN*.37)
		for j in 100:frame_inside()
		if not ok(Voice196.stage(g.saga)==9 and not g.saga.ready(),"standing too close cannot carry a voice"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Voice196.stage(g.saga)==9 and l.saga_site()==keys[2],"listen again after loading"):return
		steer180(Voice196.HOUSE[2]+Vector2.DOWN*(1.67 if helper==1 else 1.27))
		await view159("voice196-ring")
		for j in 110:
			if Voice196.stage(g.saga)==10:break
			frame_inside()
		if not ok(Voice196.stage(g.saga)==10,"lock the correct echo "+str([l._pos(),Voice196.width(g.saga)])):return
	else:
		await station151(keys[0])
		if helper==0:
			if not ok(Voice196.stage(g.saga)==4,"Gleb holds the first turn"):return
			await portable67()
		else:
			await station151(keys[0])
			await station151(keys[0])
			if not ok(Voice196.stage(g.saga)==6,"nine turns cannot fit"):return
			await portable67()
			if not failed.is_empty():return
			if not ok(Voice196.stage(g.saga)==6 and l.saga_site()==keys[1],"six turns saved"):return
			await station151(keys[1])
		await station151(keys[0])
		if not ok(Voice196.stage(g.saga)==7 and not g.saga.ready(),"seven turns before speaking"):return
		await view159("voice196-spool")
	await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(784)==[25,"house",side],"give the transmitter to Lait "+str([g.page,g.notice])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func voice196(side:int):
	if not ok(l.active and l.kind=="city" and l.region==25 and Voice196.live(g.saga),"begin at White Watch "+str([l.kind,g.saga.current(),g.page])):return
	for clue in [bool(side),not bool(side)]:
		if clue:await horn196(side)
		else:await cord196(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second trial"):return
	var at:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(196)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==197 and g.town.data.silver==due and l._pos().distance_to(at)<.2,"paid at the final station"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==197 and g.saga.traces.get(196)==side and g.saga.witness.history.get(784)==[25,"house",side] and g.saga.witness.history.get(785)==[25,"city",side],"both records restored"):return
	if l.kind=="house":await venue("exit")
	await station151(Voice196.SITES[3])
	if not ok(g.notice==Voice196.SIGNS[side] and g.town.data.silver==due,"Gleb remembers the call "+g.notice):return
	await venue("house")
	await station151(Voice196.SITES[2])
	if not ok(g.notice==Voice196.AFTER[side] and g.town.data.silver==due and l.sites[Voice196.SITES[2]].person.visible==(side==0),"return to Katya's stone "+g.notice):return
	await view159("voice196-reunion"+str(side))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==25 and g.saga.current()==197 and not g.saga.ready(),"on foot to Mira"):return
	print("VOICE196 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
