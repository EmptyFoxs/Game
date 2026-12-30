extends "cask123.gd"

const Wall=preload("res://saga/wall124.gd")

func lens124(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	var ray:="saga_fit_camp" if not side else "saga_fit_road"
	await press(ray)
	if not ok(not g.saga.ready(),"lens cannot move before inspection"):return
	await press("saga_fit_look_lens")
	await portable67()
	await inside_walk(f.PLACE)
	await press(ray)
	if not ok(g.saga.witness.history.get(Wall.LENS)==[18,"dungeon",1-side],"lens keeps independent direction"):return
	await press("saga_care" if not side else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func hold(side:int):
	if not failed.is_empty():return
	var battle=g.siege
	if not ok(l.kind=="siege" and battle.region==18 and battle.defending and l.sites.has_all(Wall.POSTS),"real defence and two posts"):return
	var kit:String=Wall.POSTS[side]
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
		used=g.saga.witness.progress.get(Wall.LOG,0)==side+1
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
		if j%240==239:print("WALL124 path ",side," ticks ",j," phase ",battle.phase," hp ",g.hp," used ",used," pos ",l._pos()," count ",battle.kills)
	if not ok(used and battle.won and battle.progress>=1. and stages.size()==3 and battle.kills>0 and stepped>6.,"won real wall defence "+str([used,battle.won,stages,g.hp,l._pos()])):return
	if side==0 and not ok(battle.squad.size()>stock,"the signal brought a second defender"):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and g.saga.witness.history.get(Wall.LOG)==[Wall.REGION,"city",side] and g.saga.ready(),"victory stores the station"):return
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	if not ok(g.saga.echo(125)==Wall.AFTER[side]+" "+Wall.LENS_AFTER[1-side] and g.notice==Wall.AFTER[side],"return for the report at the First Temple"):return
	await venue("dungeon")
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Wall.LENS_AFTER[1-side],"reflection remains independent from battle support")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://wall124_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Wall.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Wall.ID
		g.saga.witness.history[Cask.RECORD]=[18,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Wall.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Wall.REGION)+l.DOOR,"First Temple gate","door18")
		await lens124(side)
		await venue("companion")
		await press("guide_siege")
		await hold(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("WALL124 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
