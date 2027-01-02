extends "orcus95.gd"

const Wedge=preload("res://saga/wedge96.gd")
var returns96:=[]
const Stick96=preload("clay86.gd")

func play96(side:int):
	await road(w.center(15)+Vector2(6,11),"Dark Lands approach")
	await road(w.center(15)+l.DOOR,"Dark Lands gate","door15")
	await venue("companion")
	await take("memory-lun-wedge-brief-"+str(side))
	await press("guide_siege")
	await defence96(side)

func handle96(side:int):
	var b=g.siege
	var hook:Dictionary=l.sites[Wedge.SITES[0]]
	var beam:Dictionary=l.sites[Wedge.SITES[1]]
	if not ok(beam.has("ring") and beam.has("grip") and not g.saga.ready(),"approaching a tool cannot decide the siege"):return
	if side==0:
		var before:int=b.squad.size()
		Stick96.move86(self,Wedge.pull(hook))
		if not ok(g.saga.witness.progress.get(Wedge.KEY)==Wedge.RETURN_CORD and b.squad.size()==before,"one signal cannot summon reinforcements"):return
		Stick96.move86(self,hook.pos)
		if not ok(g.saga.witness.progress.get(Wedge.KEY)==Wedge.TUG_AGAIN,"cord reset before second pull"):return
		Stick96.move86(self,Wedge.pull(hook))
		ok(b.squad.size()==before+2-Wedge.branch(g.saga),"squad follows the survivors from Orcus")
	else:
		if not ok(not beam.node.visible and g.saga.witness.progress.get(Wedge.KEY)==Wedge.CARRY,"lift the spare beam"):return
		Stick96.move86(self,b.fort.control)
		for i in 13:frame_inside()
		if not ok(beam.hold_from>=0 and g.saga.witness.progress[Wedge.KEY]==Wedge.CARRY,"time on the socket matters"):return
		Stick96.move86(self,b.fort.control+Vector2.UP*1.86)
		if not ok(beam.hold_from<0 and not beam.node.visible,"leaving interrupts placement"):return
		Stick96.move86(self,b.fort.control)
		for i in 85:
			frame_inside()
			if g.saga.witness.progress[Wedge.KEY]==2:break
		ok(beam.node.visible and beam.pos.distance_to(b.fort.control)<1.2 and beam.spare>0,"set the beam on the actual gate")
	ok(g.saga.witness.progress.get(Wedge.KEY)==1+side and not beam.has("ring") and not beam.has("grip") and not b.usable(Wedge.SITES[1-side]),"no second crew from the same fight")

func standards96(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_site()==Wedge.STANDARDS[0] and g.saga.trace_needed()==2,"the guide leads to both banners in the city"):return
	var first:String=Wedge.STANDARDS[side]
	var second:String=Wedge.STANDARDS[1-side]
	await revisit(first)
	await portable67()
	if not ok(Wedge.trace_mask(g.saga)==(1<<side),"first inspection survived a save transfer"):return
	await revisit(first)
	if not ok(g.saga.trace_count==1 and not g.saga.ready(),"one banner can only be counted once"):return
	await revisit(second)
	if not ok(g.saga.ready() and Wedge.trace_mask(g.saga)==3,"both standards examined"):return
	await menu_action("guide_saga")
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if not ok(g.saga.witness.history.get(Wedge.TRACE)==[15,"city",side],"two flags lead to an independent choice"):return
	await revisit(second)
	ok(g.notice==Wedge.TRACE_REPORT[side],"the chosen notice is visible on the wall")
	await take("memory-lun-wedge-banner-"+str(side))

func defence96(side:int):
	if not failed.is_empty():return
	var battle=g.siege
	if not ok(l.kind=="siege" and battle.region==15 and battle.defending and l.sites.has_all(Wedge.SITES),"real Dark Lands defence and two accessible stations"):return
	var skip:=side<0
	var kit:String=Wedge.SITES[maxi(side,0)]
	var stages:={}
	var used:=skip
	var stepped:=0.
	var stock:int=battle.squad.size()
	var fresh_panel:=false
	for j in 5100:
		if not failed.is_empty() or not battle.active or g.resolving or g.hp<=0.:break
		stages[battle.phase]=true
		if not fresh_panel and g.hud.zones.has("siege_"+kit):
			var zone:Rect2=g.hud.zones["siege_"+kit]
			if not ok(Rect2(Vector2.ZERO,g.hud.size).encloses(zone),"crew button inside phone viewport"):return
			for key in ["siege_engine","siege_order","siege_ram","siege_focus","siege_support","pause"]:
				if g.hud.zones.has(key) and not ok(not zone.intersects(g.hud.zones[key]),"crew button does not cover "+key):return
			fresh_panel=true
		if not used and battle.phase==0 and j%28==0 and g.hud.zones.has("siege_"+kit):
			await press("siege_"+kit)
		if not used and g.saga.witness.progress.get(Wedge.KEY,0)>=Wedge.TUG:
			handle96(side)
			if not failed.is_empty():return
		used=used or g.saga.witness.progress.get(Wedge.KEY,0)==side+1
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
		if j%240==239:print("WEDGE96 path ",side," ticks ",j," phase ",battle.phase," hp ",g.hp," used ",used," pos ",l._pos()," count ",battle.kills)
	if not ok(fresh_panel and used and battle.won and battle.progress>=1. and stages.size()==3 and battle.kills>0 and stepped>6.,"won real fight "+str([used,battle.won,stages,g.hp,l._pos()])):return
	if side==0 and not ok(stock>0 and (not battle.active or battle.squad.size()>stock),"the squad retains its reinforcements until unloading"):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and Wedge.record(g.saga)==side and g.saga.ready(),"Dark Lands and story return after the siege"):return
	if not skip:await standards96(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if skip:
		ok(g.saga.current()==97 and Wedge.record(g.saga)==-1 and not l.sites.has(Wedge.SITES[0]) and not l.sites.has(Wedge.SITES[1]),"ordinary defence grants no invented support")
		return
	if not ok(g.saga.witness.history.get(Wedge.KEY)==[15,"city",side],"battle support retained"):return
	await revisit(Wedge.SITES[side])
	if not ok(g.notice==Wedge.REPORT[side] and g.saga.echo(97)==Wedge.REPORT[side]+" "+Wedge.TRACE_REPORT[side],"different survivors after return"):return
	await take("memory-lun-wedge-return-"+str(side))
	returns96.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://wedge96_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 96:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=96
		g.saga.traces[95]=1-side if OS.get_environment("WEDGE96_CROSS")=="1" else side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(15)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play96(-1 if OS.get_environment("WEDGE96_SKIP")=="1" else side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty() and OS.get_environment("WEDGE96_SKIP")!="1":
		ok(returns96.size()==2 and returns96[0]!=returns96[1],"two defence results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==6,"six rendered frames")
	print("WEDGE96 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
