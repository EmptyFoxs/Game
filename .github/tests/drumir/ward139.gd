extends "keyring138.gd"

const Defend139=preload("res://saga/ward139.gd")

func shield139(side:int):
	if not failed.is_empty():return
	var battle=g.siege
	if not ok(l.kind=="siege" and battle.region==18 and battle.defending and battle.ward139.live(battle),"real defence and ward enabled"):return
	var kit:String=Defend139.POSTS[side]
	var stages:={}
	var used:=false
	var stepped:=0.
	var ward=battle.ward139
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
		if not used and ward.incoming(battle) and g.hud.zones.has("siege_"+kit):
			await press("siege_"+kit)
			used=ward.mode==side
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
		if j%240==239:print("WARD139 path ",side," ticks ",j," phase ",battle.phase," hp ",g.hp," used ",used," pos ",l._pos()," count ",battle.kills)
	if not ok(used and battle.won and battle.progress>=1. and stages.size()==3 and battle.kills>0 and stepped>6.,"won real wall defence "+str([used,battle.won,stages,g.hp,l._pos()])):return
	if not ok(ward.intercepted>0 and fresh_panel,"intercepted real volley"):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and g.saga.witness.history.get(Defend139.KEY)==[Defend139.REGION,"city",side] and g.saga.ready(),"victory stores the station"):return
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	ok(g.saga.echo(140)==Defend139.AFTER[side] and g.notice==Defend139.AFTER[side],"return for the report at the First Temple")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://ward139_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Defend139.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Defend139.ID
		g.saga.witness.history[Keys.KEY]=[18,"inn",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Defend139.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Defend139.REGION)+l.DOOR,"First Temple gate","door18")
		await venue("companion")
		await press("guide_siege")
		await shield139(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("WARD139 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
