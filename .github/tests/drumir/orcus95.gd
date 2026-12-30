extends "charter94.gd"

const Orcus=preload("res://saga/orcus95.gd")
var patrols95:=[]
var echoes95:=[]

func fight95(side:int):
	var at:=Orcus.anchor(w,side)
	var home:Vector2=w.center(17)
	if not ok(w.region(at)==17 and at.distance_to(home)>24. and w.region(Orcus.anchor(w,1-side))==17,"two real world approaches"):return
	var group:String=w.packs._quest_key(at)
	var peak:=0
	var required:int=g.saga.needed()
	var before:Vector2=w.pos()
	g.emit_event("kill",17,"stalker")
	if not ok(not g.saga.ready() and g.saga.count==0 and w.pos()==before,"an unrelated encounter cannot advance the job"):return
	await road(at,"Orcus patrol "+str(side))
	for i in 1360:
		if g.saga.ready() or not failed.is_empty():break
		var axis:=Vector2.ZERO
		var near:=INF
		var live:=0
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			live+=1
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<near:
				axis=gap
				near=gap.length()
		peak=maxi(peak,live)
		if near<8. and i%6==0 and g.state in ["idle","run"]:_attack(0,axis)
		if near<4.9 and g.powder_cd<=0.:_attack(5,axis)
		if near<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%26==0:_attack(3,axis)
		recover()
		advance()
		if i%30==0:await process_frame
	if not ok(peak==required and g.saga.ready() and not g.saga.receipt,"the actual patrol is defeated "+str([peak,required,w.pos(),g.hp,w.packs._ambushes])):return
	for i in 35:advance()
	patrols95.append(at)


func lower95(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(17)+l.DOOR,"Orcus gate","door17")
	await venue("dungeon")
	var fit=g.saga.fittings
	fight_inside()
	if side==0:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	else:
		await approach77("secret")
	await inside_walk(fit.PLACE)
	await press("saga_fit_release")
	if not ok(not g.saga.ready(),"unsafe bolt remains closed"):return
	await press("saga_fit_trace")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var keys:=["saga_fit_strap","saga_fit_latch"]
	await press(keys[1-side])
	await press("saga_fit_release")
	if not ok(not g.saga.ready(),"wrong load point cannot clear the route"):return
	await take("memory-lun-orcus-work-"+str(side))
	await press(keys[side])
	await press("saga_fit_release")
	if not ok(g.saga.ready() and fit.archive.has(Orcus.LATCH),"proper tension at the real bolt"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await inside_walk("exit")

func play95(side:int):
	await fight95(side)
	await lower95(side)
	await menu_action("guide_saga")
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==96 and g.saga.traces.get(95)==side and g.saga.echo(96)==Orcus.WORDS[side],"bridge survivors remembered"):return
	await portable67()
	if not ok(g.saga.echo(96)==Orcus.WORDS[side],"route preserved after loading the next chapter"):return
	echoes95.append(g.saga.echo(96))
	await take("memory-lun-orcus-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://orcus95_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 95:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=95
		g.saga.witness.history[Charter.KEY]=[16,"castle",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(17)+Vector2(9,20))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play95(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(patrols95.size()==2 and patrols95[0].distance_to(patrols95[1])>30.,"different places for the fights")
		ok(echoes95.size()==2 and echoes95[0]!=echoes95[1],"two reports for Orcus")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("ORCUS95 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
