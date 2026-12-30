extends "dome70.gd"

const Arena=preload("res://saga/arena71.gd")
var gate71_results:=[]
var pictures71:=0

func gate71_shot(label:String,side:int):
	if not failed.is_empty():return
	pictures71+=1
	await take("memory-lun-arena-"+label+str(side))

func crowd71(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue(Arena.WHISTLE)
	if not ok(Arena.here(g.saga),"a man at the real back gate"):return
	await press("saga_plaza_arena_mark" if side==0 else "saga_plaza_arena_signal")
	await venue("exit")
	var at:=Arena.approach(g.saga)
	if not ok(w.active and at.is_finite() and w.pos().distance_to(at)>12.,"no automatic transport"):return
	var group:String=w.packs._quest_key(at)
	await road(at,"arena71 outer approach")
	var distance:=INF
	for j in 2000:
		if (g.saga.ready() and (side==0 or not w.packs._ambushes.has(group))) or not failed.is_empty():break
		var aim:=Vector2.ZERO
		distance=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			var p:Vector2=g.xz(f.node.position)
			if w.pos().distance_to(p)<distance and w.clear(w.pos(),p,.06):
				distance=w.pos().distance_to(p)
				aim=w.pos().direction_to(p)
		if side==1 and distance<6.5 and g.state in ["idle","run"] and j%6==0:strike69(0,aim)
		if distance<4.7 and g.powder_cd<=0.:strike69(5,aim)
		if distance<8. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:strike69(3,aim)
		finger(true)
		var target:=at
		if side==1 and distance<INF and distance>3.4:target=w.pos()+aim*4.
		if side==1 and distance<=3.4:finger(false)
		else:steer(target,false)
		recover()
		advance()
		if not ok(g.hp>0,"the hero reaches the outside place alive"):return
		if j%80==0:await process_frame
	finger(false)
	var battle:Array=[]
	for f in g.foes:
		if f.has("pack") and f.pack.group==group:battle.append([f.pack.role,f.hp,f.active,g.xz(f.node.position)])
	if not ok(g.saga.ready() and (side==0 or not w.packs._ambushes.has(group)),"escorted or fought " + str([g.saga.trace_count,g.saga.trace_needed(),at,g.saga.witness.progress,w.packs._ambushes.get(group),battle])):return
	await gate71_shot("outside",side)
	await relaunch()
	await menu_action("guide_saga")
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await road(w.center(7)+l.DOOR,"arena71 return","door7")
	ok(l.kind=="city" and g.saga.decision==side,"return to Bomba follows the world")

func arena71(side:int):
	if not failed.is_empty():return
	if not ok(Arena.lever(g.saga)==(side==0),"the last field choice changes how the gate works"):return
	await venue("dungeon")
	if side==0:
		await crossing_inside("secret")
	else:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk("fit34_work")
	await press("saga_fit_open")
	if not ok(not g.saga.ready(),"winch must not fall"):return
	await press("saga_fit_wedge")
	await gate71_shot("gate",side)
	await portable67()
	await inside_walk("fit34_work")
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"chock stays in place"):return
	await press("saga_fit_chain" if side==0 else "saga_fit_counter")
	await press("saga_fit_open")
	if not ok(g.saga.ready() and g.saga.fittings.archive.get(Arena.ID)==side,"opening through the selected way"):return
	await press("saga_pick1")
	await press("saga_pick3")
	await press("saga_pick0")
	await press("saga_pick2")
	if not ok(g.saga.receipt and g.saga.paid==72,"record with the freed captives"):return
	await press("saga_next")
	await press("saga_close")
	await inside_walk("exit")
	await venue("dungeon")
	await revisit(g.saga.fittings.MARK)
	if not ok(g.notice==Arena.MARK[side] and g.saga.current()==72,"distinct unlocked gate on return"):return
	gate71_results.append(g.notice)
	await gate71_shot("return",side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route68(side)
		await drain69(side)
		await assault69(side)
		await arm70(side)
		await crowd71(side)
		await arena71(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(gate71_results.size()==2 and gate71_results[0]!=gate71_results[1] and pictures71==6,"endings on the map")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==22,"twenty-two frames")
	print("GATE71 ",count," checks ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
