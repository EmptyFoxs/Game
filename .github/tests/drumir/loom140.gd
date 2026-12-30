extends "slope139.gd"

const Net=preload("res://saga/loom140.gd")

func fight140():
	var at:=Net.den(w)
	var group:String=w.packs._quest_key(at)
	await road(at,"ambush")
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
	ok(g.saga.ready() and roles.has("weaver") and roles.has("guard"),"spider engaged "+str([roles,last_range,w.packs._ambushes]))

func net140(side:int):
	var s=g.saga
	var reel:=Net.anchor(w)
	var stake:Vector2=w.center(18)+Net.OFFSETS[side+1]
	for i in 3:
		g.emit_event("kill",18,"guard")
		if not ok(w.objs.has(Net.SITES[i]) and w.valid(w.objs[Net.SITES[i]].pos,.59) and w.available(w.objs[Net.SITES[i]]),"anchor "+str(i)):return
	if not ok(s.count==0 and l.saga_world_point()==reel,"ordinary encounters cannot cut the silk"):return
	# Take the line, walk too far and actually lose the free end.
	await road(reel,"reel",Net.SITES[0])
	await road(reel+Vector2(20,0),"slack")
	if not ok(Net.stage(g.saga)==0,"overstretch releases spool"):return
	if side==0:
		await road(reel,"reel again",Net.SITES[0])
		await road(stake+Vector2(0,-1.62),"hook")
		if not ok(w.objs[Net.SITES[0]].node.get_node("Tether").visible,"thread visible while carrying"):return
		await hook140(1,-1.32)
		if not ok(Net.stage(g.saga)==Net.ROUND_WEST,"north loop"):return
		await press("world_use")
		if not ok(not g.saga.ready(),"cannot tie from same side"):return
		await restore128()
		if not ok(Net.stage(g.saga)==Net.ROUND_WEST,"loop survives reload"):return
		await hook140(1,1.32)
		await press("saga_close")
	else:
		await road(stake,"east hook",Net.SITES[2])
		await restore128()
		if not ok(Net.stage(g.saga)==Net.HUNT and w.packs._ambushes.has(w.packs._quest_key(Net.den(w))),"real pack reloaded"):return
		await fight140()
	if not ok(g.saga.ready() and g.saga.witness.history.get(Net.KEY)==[18,"city",side],"net released"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(18)+Vector2(10,-10),"approach")
	await road(w.center(18)+l.DOOR,"gate","door18")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	if not ok(not g.saga.ready(),"lever only grants access"):return
	await press("saga_fit_out140")
	await press("saga_fit_release140")
	if not ok(not g.saga.ready() and not fit.notice.is_empty(),"insufficient torque"):return
	if side:await press("saga_fit_flip140")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	if not ok(fit.bundle(g.saga).slice(1)==[1,side],"weight and beam restored"):return
	for j in 1+side:await press("saga_fit_out140")
	await press("saga_fit_release140")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Net.TRACE)==[18,"dungeon",side],"beam balanced"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_pick"+str(1-side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==141 and g.saga.echo(141)==Net.AFTER[side]+" "+Net.BELOW[side],"both records separate from vote"):return
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Net.BELOW[side],"lever on return")
	await inside_walk("exit")
	await venue("exit")
	await road(reel,"spool remnant",Net.SITES[0])
	ok(g.notice==Net.AFTER[side],"report on return")

func hook140(job:int,offset:float):
	var point:Vector2=w.objs[Net.SITES[job]].pos+Vector2(0,offset)
	finger(true)
	for i in 250:
		if w.pos().distance_to(point)<.19:break
		steer(bearing(point),true)
		advance()
		if i%30==0:await process_frame
	finger(false)
	for i in 10:advance()
	if not ok(w.focus==Net.SITES[job] and w.pos().distance_to(point)<.57,"edge of stake "+str([w.focus,w.pos(),point])):return
	await press("world_use")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://loom140_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Net.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Net.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Ward.KEY]=[18,"city",side]
		g.saga.witness.history[g.saga.witness.Slope.KEY]=[18,"city",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Net.REGION)+Vector2(8,-10))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await net140(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("LOOM140 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
