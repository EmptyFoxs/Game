extends "heart89.gd"

const Stamp=preload("res://saga/stamp90.gd")
var signs90:=[]

func stroke90(target:Vector2):
	if not failed.is_empty():return
	finger(true)
	for j in 94:
		if w.pos().distance_to(target)<.117:break
		steer(target,true)
		advance()
	finger(false)
	for j in 4:advance()
	ok(w.pos().distance_to(target)<.26,"stick reaches the working edge "+str([target,w.pos()]))

func sample90(i:int,after:=false):
	var key:String=Stamp.SITES[i]
	if not ok(w.objs.has(key),"actual ore station "+key):return
	await road(w.objs[key].pos,"Eldorado "+key,key)
	if after:
		ok(g.notice==Stamp.RETURN[i] and w.objs[key].title==Stamp.AFTER[i],"material visible after leaving")
		return
	if not ok(not g.saga.ready() and not Stamp.mask(g.saga)&(1<<i),"arrival does not work the tool"):return
	var at:Vector2=w.objs[key].pos
	if i:
		stroke90(at+Vector2(0.,.14))
		stroke90(at+Vector2(0.,1.12))
		stroke90(at+Vector2(.89,1.12))
		if not ok(not Stamp.mask(g.saga)&2,"wrong end of sieve"):return
		stroke90(at+Vector2(-.89,1.12))
		stroke90(at+Vector2(.89,1.12))
		if not ok(bool(g.saga.witness.progress[Stamp.WORK]&Stamp.SHIFT) and not g.saga.ready(),"sieve still needs its return pass"):return
		await transfer_arha()
		if not ok(bool(g.saga.witness.progress[Stamp.WORK]&Stamp.SHIFT),"half-sifted ore survives the crossing"):return
		stroke90(at+Vector2(-.89,1.12))
	else:
		stroke90(at+Vector2(0.,.47))
		if not ok(bool(g.saga.witness.progress[Stamp.WORK]&Stamp.ARMED),"lever hooked"):return
		stroke90(at+Vector2(0.,2.06))
	ok(bool(Stamp.mask(g.saga)&(1<<i)) and not g.saga.ready(),"ore by hand "+str([i,w.pos(),g.saga.witness.progress]))


func hammer90(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(12)+l.DOOR,"Eldorado gate","door12")
	await venue("forge")
	await venue("witness34")
	await press("saga_sign_stone")
	if not ok(not g.saga.ready(),"check the hammer head first"):return
	await press("saga_sign_inspect")
	await take("memory-lun-stamp-hammer-"+str(side))
	await portable67()
	await venue("witness34")
	var action:=["saga_sign_stone","saga_sign_wedge"]
	await press(action[1-side])
	if not ok(not g.saga.ready(),"wrong fit rejected"):return
	await press(action[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Stamp.HAMMER)==[12,"forge",side],"actual fit work counted"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	await venue("exit")

func run90(side:int):
	if side:await hammer90(side)
	if not ok(not g.saga.ready() and w.active and not w.travel_target,"no credit for reaching the mines"):return
	await sample90(side)
	if not failed.is_empty():return
	await transfer_arha()
	await sample90(1-side)
	if not failed.is_empty():return
	if not ok(not g.saga.ready() and Stamp.mask(g.saga)==3 and Stamp.result(g.saga)<0,"both samples before deciding"):return
	if not side:await hammer90(side)
	if not failed.is_empty():return
	await transfer_arha()
	var key:String=Stamp.SITES[side]
	await road(w.objs[key].pos,"Bring ore "+str(side),key)
	if not ok(g.saga.ready() and Stamp.result(g.saga)==side and g.saga.encounter()[0]=="read","decide at the actual outcrop"):return
	await transfer_arha()
	await menu_action("guide_saga")
	if not ok(g.saga.ready() and Stamp.result(g.saga)==side and not g.hud.zones.has("saga_pick1"),"the book cannot switch the on-site choice"):return
	var out:Vector2=w.pos()
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==91 and g.saga.answers[90]==side and g.saga.traces.get(90)==side and w.pos()==out,"chapter continues from the real road"):return
	await reload_world84()
	await sample90(side,true)
	if not ok(g.saga.echo(91)==Stamp.RETURN[side],"new chapter remembers the decision"):return
	signs90.append(g.notice)
	await take("memory-lun-stamp-road-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://stamp90_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 90:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=90
		g.saga.witness.history[g.saga.witness.Heart89.KEY]=[10,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(12)+Vector2(9,22))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await run90(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(signs90.size()==2 and signs90[0]!=signs90[1],"two signs stay in the world")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("STAMP90 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
