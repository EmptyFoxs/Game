extends "quick204.gd"

const Oath204=preload("res://saga/oath204.gd")

# Only the old decision belongs to the fixture. The hero must choose to
# call it in and finish at the pier by touch, without a siege or a warp.
func pier204(side:int):
	g.saga.deeds[195]=side
	var keys:=Oath204.SITES
	var here:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(204)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(g.saga.oath and g.saga.promise(204)==side and l._pos().distance_to(here)<.2 and not g.saga.ready(),"commit at the gate in place"):return
	if not ok(l.saga_site()==(keys[2] if side else "house") and l.sites.has(keys[0]),"different signal or rope route "+l.saga_site()):return
	await station151(keys[0])
	if not ok(not Oath204.stage(g.saga) and not g.saga.ready(),"visiting the dock early pays nothing"):return
	if side:
		await station151(keys[2])
		if not ok(Oath204.stage(g.saga)==3 and not g.saga.ready(),"raise the pennant without boarding"):return
		await view159("oath204-flag")
	else:
		await venue("house")
		if not ok(l.kind=="house" and l.saga_site()==keys[1] and not g.saga.ready() and not Oath204.stage(g.saga),"entry is not the rescue"):return
		await station151(keys[1])
		if not ok(Oath204.stage(g.saga)==1 and l.saga_site()=="exit" and not g.saga.ready(),"carry the line out by hand"):return
		await view159("oath204-door")
	await portable67()
	if not failed.is_empty():return
	if not side:await venue("exit")
	if not ok(g.saga.oath and l.kind=="city" and l.region==7 and l.saga_site()==keys[0] and not g.saga.ready(),"return to the quay by foot"):return
	await station151(keys[0])
	if not ok(Oath204.stage(g.saga)==2+2*side and not g.saga.ready() and not g.siege.active,"prepare without finishing"):return
	await portable67()
	if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[0]]
	var quay:Vector2=a.pos
	await pull182(quay)
	if not ok(not a.open and l.nearest()==keys[0],"device initially blocked"):return
	await press("nearby")
	if not ok(not g.saga.ready() and Oath204.stage(g.saga)==2+2*side,"no premature departure"):return
	if side:
		for i in 240:
			if a.open:break
			frame_inside()
		if not ok(a.open and a.part.position.y<1.21,"wing under beam"):return
	else:
		await pull182(quay+Vector2.LEFT)
		await pull182(quay+Vector2.RIGHT)
		if not ok(a.step==0 and not a.open,"cutting through the post drops the loop"):return
		for direction in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
			await pull182(quay+direction)
		if not ok(a.open and a.step==5,"full loop "+str([l._pos()-quay,a.step])):return
	await view159("oath204-quay"+str(side))
	var feet:Vector2=l._pos()
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(818)==[7,"city",side] and not g.saga.witness.history.has(816),"promise alone resolves the pier "+str([g.page,g.saga.ready(),g.saga.witness.history.get(818)])):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(204)==side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment without moving"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(keys[0])
	if not ok(g.saga.current()==205 and not g.saga.ready() and g.town.data.silver==due and g.notice==Oath204.AFTER[side] and l.sites[keys[0]].actor.visible,"survivor and no second payment"):return
	await view159("oath204-after"+str(side))
	print("OATH204 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
