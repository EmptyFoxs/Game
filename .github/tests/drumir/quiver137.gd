extends "edge136.gd"

const Silk=preload("res://saga/quiver137.gd")

func fight137():
	var at:=Silk.anchor(w)
	var group:String=w.packs._quest_key(at)
	await road(at,"archers")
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
	ok(g.saga.ready() and roles.has("archer") and roles.has("guard"),"archers engaged "+str([roles,last_range,w.packs._ambushes]))

func trap137(side:int):
	g.emit_event("kill",18,"guard")
	if not ok(g.saga.count==0,"ordinary patrols cannot resolve the trap"):return
	var key:String=Silk.SITES[1-side]
	if not ok(w.objs.has(key) and w.available(w.objs[key]) and w.objs[key].pos==l.saga_world_point(),"first approach "+key):return
	await road(w.objs[key].pos,"signal",key)
	if not ok(Silk.phase(g.saga)==1+side,"flag or trip wire"):return
	await restore128()
	if not ok(Silk.phase(g.saga)==1+side,"saved trap"):return
	if side:
		await fight137()
	else:
		key=Silk.SITES[0]
		await road(w.objs[key].pos,"release",key)
		await press("saga_close")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Silk.RECORD)==[18,"city",side],"independent outcome"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(18)+Vector2(6,11),"temple approach")
	await road(w.center(18)+l.DOOR,"temple gate","door18")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	await approach77("chest")
	await inside_walk(fit.PLACE)
	var moves:=["saga_fit_left137","saga_fit_right137"]
	await press(moves[1-side])
	await press("saga_fit_silk137")
	if not ok(not g.saga.ready() and fit.bundle(g.saga)[1]==0,"tension reset"):return
	await press(moves[side])
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	if not ok(fit.bundle(g.saga)[1]==1,"saved loop"):return
	await press(moves[1-side])
	await press(moves[side])
	await press("saga_fit_silk137" if side==0 else "saga_fit_paper137")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Silk.TRACE)==[18,"dungeon",side],"knot released"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==138 and g.saga.echo(138)==Silk.AFTER[side]+" "+Silk.TRACE_AFTER[side],"two records"):return
	await approach77(fit.MARK)
	ok(g.notice==Silk.TRACE_AFTER[side],"stored quiver")
	await inside_walk("exit")
	await venue("exit")
	key=Silk.SITES[1-side]
	await road(w.objs[key].pos,"silk return",key)
	ok(g.notice==Silk.AFTER[side],"return to road")

func late137():
	var at:=Silk.anchor(w)
	await road(w.objs[Silk.SITES[0]].pos,"spring",Silk.SITES[0])
	var group:String=w.packs._quest_key(at)
	if not ok(w.packs._ambushes.has(group),"a live ambush"):return
	await road(w.objs[Silk.SITES[1]].pos,"divert",Silk.SITES[1])
	if not ok(g.saga.ready() and Silk.start(g.saga)==0 and not w.packs._ambushes.has(group),"late diversion"):return
	await press("saga_close")
	await restore128()
	ok(g.saga.ready() and Silk.start(g.saga)==0 and not w.packs._ambushes.has(group),"no returning party")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 3:
		save="user://quiver137_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Silk.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Silk.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Edge.KEY]=[12,"city",int(side==0)]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Silk.REGION)+Vector2(0,19))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		if side==2:await late137()
		else:await trap137(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUIVER137 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
