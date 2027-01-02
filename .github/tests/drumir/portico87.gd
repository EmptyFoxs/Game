extends "rain85.gd"

const Portico=preload("res://saga/portico87.gd")
var outcomes87:=[]

func inspect87(key:String,after:=false):
	if not failed.is_empty():return
	await menu_action("guide_walk:"+key)
	for i in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	var index:=Portico.SITES.find(key)
	ok(g.page=="" and (g.notice==Portico.RETURN[index] if after else bool(Portico.found(g.saga)&(1<<index))),"walked to "+key)

func weight87(side:int)->bool:
	return side==1

func rope87():
	await press("saga_fit_line")
	if not ok(g.page=="" and l.sites.has_all(Portico.RIG) and l.saga_site()==Portico.BLOCK,"chain leads to the pulley"):return
	var pulley:Vector2=l.sites[Portico.BLOCK].pos
	var stop:Vector2=l.sites[Portico.WEIGHT].pos
	if not ok(pulley.distance_to(stop)>3. and pulley.distance_to(l.sites[g.saga.fittings.PLACE].pos)>3.,"separate stations "+str([pulley,stop,l.sites[g.saga.fittings.PLACE].pos])):return
	await approach77(Portico.WEIGHT)
	if not ok(not g.saga.ready() and l.saga_site()==Portico.BLOCK,"no early release of the weight"):return
	await approach77(Portico.BLOCK)
	if not ok(not g.saga.ready() and l.saga_site()==Portico.WEIGHT and l.sites[Portico.BLOCK].result==2,"cable exactly once around block"):return
	await portable67()
	if not ok(l.saga_site()==Portico.WEIGHT and l.sites[Portico.BLOCK].result==2 and l.sites[Portico.WEIGHT].pos.distance_to(stop)<.01,"weighted cable survives transfer"):return
	await approach77(Portico.BLOCK)
	if not ok(not g.saga.ready(),"must still walk to the weight"):return
	for attempt in 9:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+Portico.WEIGHT)
		for i in 1500:
			if g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.danger():break
	if not ok(g.page=="saga" and l._pos().distance_to(stop)<2.2,"release at the counterweight"):return
	ok(not l.sites.has(Portico.BLOCK) and not l.sites.has(Portico.WEIGHT),"rig retired")

func bolt87(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	var fit=g.saga.fittings
	fight_inside()
	if side==0:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	else:
		await approach87("secret")
	await inside_walk(fit.PLACE)
	await press("saga_fit_pull")
	if not ok(not g.saga.ready() and fit.notice!="","not enough to pull a dusty bolt"):return
	await press("saga_fit_brush")
	await portable67()
	await inside_walk(fit.PLACE)
	await press("saga_fit_key"+str(1-side))
	await press("saga_fit_pull")
	if not ok(not g.saga.ready(),"wrong ring remains locked"):return
	await press("saga_fit_line")
	if not ok(not l.sites.has(Portico.BLOCK) and not g.saga.ready(),"wrong ring cannot tension a line"):return
	await press("saga_fit_key"+str(side))
	if weight87(side):await rope87()
	else:await press("saga_fit_pull")
	if not ok(g.saga.ready() and g.saga.fittings.archive.has(Portico.GRILLE),"access secured by the marked ring"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func approach87(key:String):
	for attempt in 9:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		for i in 1500:
			if g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.danger():break
	ok(l.done(key),"physical grille opened")

func play87(side:int):
	await road(w.center(3)+Vector2(6,11),"Lost City road")
	await road(w.center(3)+l.DOOR,"Lost City gates","door3")
	if not ok(l.region==3 and l.kind=="city" and l.sites.has_all(Portico.SITES),"actual approach to both sides of the portico"):return
	if side:await bolt87(side)
	await inspect87(Portico.SITES[side])
	await portable67()
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_rank")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","map rejects the single path"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await inspect87(Portico.SITES[1-side])
	if not ok(g.saga.plaza.problem=="","clear the stale missing-route warning"):return
	await venue("landmark")
	await press("guide_saga")
	await take("memory-lun-portico-map-"+str(side))
	await press("saga_plaza_rank")
	if not ok(g.saga.ready(),"both passage plans are available"):return
	if not side:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await bolt87(side)
		await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	await inspect87(Portico.SITES[side],true)
	if not ok(g.saga.traces.get(87)==1-side and g.saga.echo(88)==Portico.RETURN[side] and not l.sites.has(Portico.SITES[1-side]),"choices kept separately"):return
	if not ok(g.saga.fittings.archive.get(Portico.GRILLE)==int(not side)+(4 if weight87(side) else (1-side)*2),"approach, line and verdict survive transfer"):return
	await take("memory-lun-portico-return-"+str(side))
	outcomes87.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://portico87_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 87:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=87
		g.saga.witness.history[g.saga.witness.Clay86.KEY]=[10,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play87(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if outcomes87.size()!=2 or outcomes87[0]==outcomes87[1]:failed.append("two portico returns")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("PORTICO87 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
