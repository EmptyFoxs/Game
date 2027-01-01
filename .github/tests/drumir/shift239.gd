extends "vow239.gd"

func go():
	await start_eight(239,shift239)

func pending239(main:int,trace:int)->bool:
	var s=g.saga
	if not ok(s.paid==239 and s.current()==239 and not s.ready() and not s.receipt and not s.main_count and not s.trace_count and s.decision<0,"no report or support for two unfinished jobs"):return false
	if not ok(Last239.stage(s)==main and Last239.stage(s,957)==trace and Last239.result(s,956)<0 and Last239.result(s,957)<0,"keep the open visor and the hood separate "+str([s.witness.progress,main,trace])):return false
	return ok(not s.oath and not s.scout and not Vow239.stage(s) and Vow239.result(s)<0 and not w.packs._ambushes.has(w.packs._quest_key(Last239.den(w))),"no substitute promise or second patrol")

func switch239(trace:bool):
	var feet:Vector2=l._pos()
	var room:String=l.kind
	var cash:int=g.town.data.silver
	var main:=Last239.stage(g.saga)
	var clue:=Last239.stage(g.saga,957)
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty() or not pending239(main,clue):return
	if not ok(l.active and l.kind==room and l._pos().distance_to(feet)<.2 and g.saga.tracing==trace and not w.travel_target,"change leads in place"):return
	await portable67()
	if not failed.is_empty() or not pending239(main,clue):return
	ok(l.active and l.kind==room and l.region==34 and l._pos().distance_to(feet)<.35 and g.saga.tracing==trace and g.town.data.silver==cash and not w.travel_target,"resume next to the same gate without payment")

func shift239(side:int):
	var helm:String=Last239.SITES[0]
	var bolt:String=Last239.SITES[1]
	await patrol239()
	if not failed.is_empty() or not pending239(3,0):return
	await station151(helm)
	if not failed.is_empty() or not pending239(4,0):return
	var stand:Vector2=l.sites[helm].pos
	await switch239(true)
	if not failed.is_empty() or not ok(not l.sites.has(helm) and l.saga_site()=="dungeon","leave the visor raised in the square"):return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not l.done("secret"):await use130("secret")
	if not failed.is_empty() or not pending239(4,0):return
	if not ok(l.done("secret") and l.saga_site()==bolt,"grille alone does not move the bolt"):return
	var hood:Vector2=l.sites[bolt].pos
	await choose239(1-side,true)
	if not failed.is_empty() or not pending239(4,3-side):return
	await switch239(false)
	if not failed.is_empty() or not old_nef237():return
	if not ok(not l.sites.has(bolt) and l.saga_site()=="exit" and l.done("secret"),"leave the selected tool by the open grille"):return
	await venue("exit")
	if not failed.is_empty() or not pending239(4,3-side):return
	if not ok(l.kind=="city" and l.saga_site()==helm and l.sites[helm].pos.distance_to(stand)<.01 and not l.sites[helm].tool.visible,"same raised visor without an automatic choice"):return
	await menu_action("guide_saga")
	await press("saga_go")
	for j in 1250:
		if l.trail.is_empty() or g.page!="":break
		frame_inside()
	if not ok(l.near(helm,1.34) and Last239.stage(g.saga)==4,"walk back to the helmet without recording"):return
	steer180(stand+Vector2.RIGHT*(.55 if side else -.55))
	await press("nearby")
	if not failed.is_empty() or not pending239(5+side,3-side):return
	await switch239(true)
	if not failed.is_empty():return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("secret") and l.saga_site()==bolt and l.sites[bolt].pos.distance_to(hood)<.01 and l.sites[bolt].tool.visible,"resume with the original cord or bolt"):return
	await switch239(false)
	if not failed.is_empty():return
	await venue("exit")
	if not failed.is_empty() or not pending239(5+side,3-side):return
	if not ok(l.kind=="city" and l.saga_site()==helm and l.sites[helm].tool.visible and l.sites[helm].pos.distance_to(stand)<.01,"return to the chosen greeting after both interruptions"):return
	print("SHIFT239 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
