extends "reserve237.gd"

func go():
	await start_eight(237,shift237)

func switch237(trace:bool):
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"change jobs at the same tank or cache"):return
	await portable67()
	if not failed.is_empty() or not old_nef237():return
	ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and g.saga.paid==237,"resume in place without credit")

func shift237(side:int):
	var keys:=Reserve237.SITES
	var cache:String=keys[2]
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	var points:={}
	for k in keys:points[k]=l.sites[k].pos
	await use130(keys[side])
	if not ok(Reserve237.stage(g.saga)==1+side and l.saga_site()==keys[1-side],"take copper or lead"):return
	await switch237(true)
	if not failed.is_empty():return
	if not l.done("chest"):await use130("chest")
	await use130(cache)
	steer180(l.sites[cache].pos+Vector2.RIGHT*(.54 if not side else -.54))
	await press("nearby")
	if not ok(Reserve237.stage(g.saga,949)==3-side and not g.saga.ready(),"leave both leads unfinished"):return
	await stairs231("down")
	fight_inside()
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty() or not ok(l.level==1 and l.saga_site()=="exit" and not g.saga.ready(),"take the stairs back to the cache"):return
	for k in keys:
		if not ok(not l.sites.has(k),"no duplicate below the first nave "+k):return
	await stairs231("exit")
	fight_inside()
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("chest") and l.saga_site()==cache and l.sites[cache].tool.visible,"same instrument at the open chest"):return
	await switch237(false)
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[1-side] and Reserve237.stage(g.saga)==1+side,"resume delivery to the opposite tank"):return
	await use130(keys[1-side])
	if not ok(Reserve237.stage(g.saga)==3+side and not g.saga.ready(),"the delivered part still needs fitting"):return
	await switch237(true)
	if not failed.is_empty():return
	for k in keys:
		if not ok(l.sites.has(k) and l.sites[k].pos.distance_to(points[k])<.01,"preserve the stations "+k):return
	if not ok(l.done("chest") and l.saga_site()==cache and Reserve237.stage(g.saga,949)==3-side and Reserve237.stage(g.saga)==3+side,"retain the selected tool and unfinished bypass"):return
	if not ok(not g.saga.main_count and not g.saga.trace_count and not g.saga.ready() and Reserve237.result(g.saga,948)<0 and Reserve237.result(g.saga,949)<0,"no completion on changing leads or floors"):return
	print("SHIFT237 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
