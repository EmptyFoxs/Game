extends "pact107.gd"

const Tuzik=preload("res://saga/tuzik108.gd")
var returns108:=[]

func trench108(side:int):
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
	await press("saga_fit_pass")
	if not ok(not g.saga.ready(),"open only after inspection"):return
	await press("saga_fit_look")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var options:=["saga_fit_pad","saga_fit_prop"]
	await press(options[1-side])
	await press("saga_fit_pass")
	if not ok(not g.saga.ready(),"wrong support refused"):return
	await press(options[side])
	await press("saga_fit_pass")
	if not ok(g.saga.ready() and fit.archive.has(Tuzik.LATCH),"open with matching support"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func assault108(side:int):
	if not failed.is_empty():return
	var battle=g.siege
	if not ok(l.kind=="siege" and battle.region==30 and not battle.defending and l.sites.has_all(Tuzik.SITES),"real Citadel assault and two accessible stations"):return
	var kit:String=Tuzik.SITES[side]
	var stages:={}
	var used:=false
	var stepped:=0.
	var stock:int=battle.squad.size()
	var fresh_panel:=false
	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		stages[battle.phase]=true
		if not fresh_panel and g.hud.zones.has("siege_"+kit):
			var zone:Rect2=g.hud.zones["siege_"+kit]
			if not ok(Rect2(Vector2.ZERO,g.hud.size).encloses(zone),"crew button inside phone viewport"):return
			for key in ["siege_engine","siege_order","siege_ram","siege_focus","siege_support","pause"]:
				if g.hud.zones.has(key) and not ok(not zone.intersects(g.hud.zones[key]),"crew button does not cover "+key):return
			fresh_panel=true
		if not used and battle.phase==0 and j%28==0 and g.hud.zones.has("siege_"+kit):
			await press("siege_"+kit)
		used=g.saga.witness.progress.get(Tuzik.KEY,0)==side+1
		if not used and battle.phase==1 and j%28==0:
			if g.hud.zones.has("siege_"+kit):await press("siege_"+kit)
		var range_m:=INF
		var axis:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var d:Vector2=g.xz(f.node.position)-l._pos()
			if d.length()<range_m and l.clear_path(l._pos(),l._pos()+d,.05):
				range_m=d.length()
				axis=d
		if j%28==0 and used:
			if battle.phase==0 and g.hud.zones.has("siege_ram"):await press("siege_ram")
			if battle.phase==1 and range_m>4.7 and g.hud.zones.has("siege_focus"):await press("siege_focus")
			if battle.phase==2 and not l.near("flag") and g.hud.zones.has("siege_focus"):await press("siege_focus")
		if g.hp<g.max_hp*.66 and not battle.support.used and g.hud.zones.has("siege_support"):await press("siege_support")
		if range_m<6.9 and j%6==0 and g.state in ["idle","run"]:_attack(0,axis)
		if range_m<4.7 and g.powder_cd<=0.:_attack(5,axis)
		if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:_attack(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		stepped+=l._pos().distance_to(previous)
		if j%22==0:await process_frame
		if j%240==239:print("TUZIK108 path ",side," ticks ",j," phase ",battle.phase," hp ",g.hp," used ",used," pos ",l._pos()," count ",battle.kills)
	if not ok(used and battle.won and battle.progress>=1. and stages.size()==3 and battle.kills>0 and stepped>6.,"won real fight "+str([used,battle.won,stages,g.hp,l._pos()])):return
	if side==0 and not ok(battle.squad.size()>stock,"the route brings allies to the siege"):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and g.saga.witness.history.get(Tuzik.KEY)==[30,"city",side] and g.saga.ready(),"Citadel and story return after the siege"):return
	await trench108(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.witness.history.get(Tuzik.KEY)==[30,"city",side],"battle support retained"):return
	await revisit(Tuzik.SITES[side])
	if not ok(g.notice==Tuzik.AFTER[side] and g.saga.echo(109)==Tuzik.AFTER[side],"different survivors after return"):return
	await take("memory-lun-tuzik-return-"+str(side))
	returns108.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://tuzik108_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 108:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=108
		g.saga.witness.history[Pact.KEY]=[30,"castle",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(30)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(30)+Vector2(6,11),"Asmodeus approach")
		await road(w.center(30)+l.DOOR,"Asmodeus gate","door30")
		await venue("companion")
		await take("memory-lun-tuzik-brief-"+str(side))
		await press("guide_siege")
		await assault108(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(returns108.size()==2 and returns108[0]!=returns108[1],"two assault results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("TUZIK108 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
