extends "dana82.gd"

const Clay=preload("res://saga/clay86.gd")
var outcomes86:=[]

func play86(side:int):
	await road(w.center(10)+Vector2(6,11),"Canyon exterior")
	await road(w.center(10)+l.DOOR,"Canyon gates","door10")
	if not ok(l.region==10 and l.kind=="city" and l.sites.has_all(Clay.SITES),"both specimens exist outside dialogue"):return
	var a:Vector2=l.sites[Clay.SITES[0]].pos
	var b:Vector2=l.sites[Clay.SITES[1]].pos
	if not ok(a.distance_to(b)>3.,"two different places"):return
	if side==0:await repair86(side)
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_mark")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","blind guess cannot advance objective"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	for i in [side,1-side]:
		var key:String=Clay.SITES[i]
		await menu_action("guide_walk:"+key)
		for frame in 1500:
			if g.page!="" or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if not ok(bool(Clay.ready(g.saga)&(1<<i)),"saw real sample "+key):return
		if i==side:await portable67()
	await venue("landmark")
	await press("guide_saga")
	await take("memory-lun-clay-cap-"+str(side))
	await press("saga_plaza_mark")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Clay.KEY)==[10,"city",side],"proved the real material"):return
	if side==1:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await repair86(side)
		await menu_action("guide_saga")
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	var key:String=Clay.SITES[side]
	await menu_action("guide_walk:"+key)
	for i in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	if not ok(not l.sites.has(Clay.SITES[1-side]) and g.notice==Clay.WORDS[side] and g.saga.echo(87)==Clay.WORDS[side],"distinct aftermath when returning"):return
	await take("memory-lun-clay-end-"+str(side))
	outcomes86.append(g.notice)
	await menu_action("guide_walk:"+Clay.REPAIR)
	for i in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	ok(g.notice==Clay.REPAIR_WORDS[side] and g.saga.traces.get(86)==side,"ember-clay choice survives the revisit")

func repair86(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue(Clay.REPAIR)
	await press("saga_plaza_clay_clear")
	if not ok(g.saga.ready() and Clay.trace_ready(g.saga),"a physically examined guard, not a generic encounter"):return
	await press("saga_watch" if side else "saga_care")
	if not ok(g.saga.witness.history.get(Clay.TRACE)==[10,"city",side],"independent repair record"):return
	await press("saga_close")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://clay86_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 86:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=86
		g.saga.witness.history[g.saga.witness.Rain85.KEY]=[10,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		filming=true
		await play86(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if outcomes86.size()!=2 or outcomes86[0]==outcomes86[1]:failed.append("two consequences")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four frames")
	print("CLAY86 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
