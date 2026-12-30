extends "seal116.gd"

const Escape=preload("res://saga/exit117.gd")
var stations:Array[Vector2]=[]

func guard117(side:int):
	var at:=Escape.anchor(w,side)
	stations.append(at)
	if not ok(w.region(at)==Escape.REGION and at.distance_to(Escape.anchor(w,1-side))>26.,"separate escape approaches"):return
	var group:String=w.packs._quest_key(at)
	g.emit_event("kill",Escape.REGION,"guard")
	if not ok(g.saga.count==0,"unrelated guards don't clear the approach"):return
	await road(at,"Escape approach")
	var roles:={}
	var last_range:=INF
	var moving:=false
	for i in 2200:
		if g.saga.ready() or not failed.is_empty():break
		var axis:=Vector2.ZERO
		var closest:=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			roles[f.pack.role]=true
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<closest:
				axis=gap
				closest=gap.length()
		last_range=closest
		if moving!=(closest>5.2 and closest<INF):
			moving=not moving
			finger(moving)
		if moving:steer(bearing(w.pos()+axis),false)
		if closest<8. and i%6==0 and g.state in ["idle","run"]:_attack(0,axis)
		if closest<4.9 and g.powder_cd<=0.:_attack(5,axis)
		if closest<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%26==0:_attack(3,axis)
		recover()
		advance()
		if i%30==0:await process_frame
	if moving:finger(false)
	ok(g.saga.ready() and roles.has("archer" if side else "scout"),"the correct guard is defeated "+str([g.saga.count,roles,last_range,w.packs._ambushes.has(group)]))

func door117(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_lean")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var controls:=["saga_fit_shore","saga_fit_chain"]
	await press(controls[1-side])
	await press("saga_fit_open")
	if not ok(not g.saga.ready(),"the choice must match the load"):return
	await press(controls[side])
	await press("saga_fit_open")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Escape.LATCH)==[Escape.REGION,"dungeon",side],"door opened through the physical support"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==118 and g.saga.echo(118)==Escape.AFTER[side],"the new approach persists"):return
	await revisit(fit.MARK)
	if not ok(g.notice==Escape.AFTER[side],"the floor keeps the chosen support"):return
	await inside_walk("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://exit117_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Escape.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Escape.ID
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Escape.REGION)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await guard117(side)
		if not failed.is_empty():break
		await road(w.center(Escape.REGION)+Vector2(6,11),"Dark Lands road")
		await road(w.center(Escape.REGION)+l.DOOR,"Dark Lands gate","door15")
		await door117(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("EXIT117 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",stations," ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
