extends "rat231.gd"

func go():
	await start_eight(230,shift230)

func switch230(trace:bool):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and feet.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"change tool without moving"):return
	await portable67()
	if not failed.is_empty():return
	ok(g.saga.tracing==trace and feet.distance_to(l._pos())<.2 and l.kind=="dungeon" and l.level==0,"restore first gallery")

# Park the hook or paper at the stone. Interrupt the pencil job on a
# different floor, then actually finish the original work and return.
func shift230(side:int):
	var keys:=Sign230.SITES
	var slab:String=keys[0]
	var pencil:String=keys[1]
	await venue("dungeon")
	await use130(slab)
	if not failed.is_empty():return
	steer180(l.sites[slab].pos+Vector2.RIGHT*(.53 if side else -.53))
	await press("nearby")
	if not ok(Sign230.stage(g.saga)==2+side,"attach hook or paper"):return
	await switch230(true)
	if not failed.is_empty():return
	if not l.done("chest"):await use130("chest")
	await use130(pencil)
	await use130(keys[1-side])
	if not failed.is_empty():return
	if not ok(Sign230.stage(g.saga)==2+side and Sign230.stage(g.saga,921)==3-side and not g.saga.ready(),"two different tools"):return
	await stairs231("down")
	fight_inside()
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.level==1 and l.saga_site()=="exit" and not l.sites.has(slab) and not l.sites.has(pencil) and not g.saga.ready(),"no second inscription below"):return
	await stairs231("exit")
	fight_inside()
	if not failed.is_empty():return
	if not ok(l.done("chest") and l.saga_site()==keys[1-side],"resume the pencil job"):return
	await switch230(false)
	if not failed.is_empty():return
	if not ok(l.saga_site()==slab and Sign230.stage(g.saga)==2+side and Sign230.stage(g.saga,921)==3-side,"release pencil without losing either tool"):return
	if side:
		await use130(slab)
		await mark230(slab,Sign230.RUB)
	else:
		for j in 115:frame_inside()
		await use130(slab)
	if not ok(g.page=="saga" and g.saga.ready() and Sign230.result(g.saga,920)==side and Sign230.result(g.saga,921)<0,"finish only the stone"):return
	await press("saga_close")
	await switch230(true)
	if not failed.is_empty():return
	if not ok(Sign230.stage(g.saga,921)==3-side and g.saga.paid==230 and not g.saga.ready() and l.saga_site()==keys[1-side],"resume remaining action without payment"):return
	print("SHIFT230 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
