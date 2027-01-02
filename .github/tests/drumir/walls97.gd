extends "wedge96.gd"

const Walls=preload("res://saga/walls97.gd")
var contracts97:=[]

func warrant97(pact:int):
	var who:=Walls.plate_side(g.saga)
	var choice:String=Walls.SITES[pact]
	await revisit(choice)
	if not ok(not g.saga.ready(),"authorisation is not automatic"):return
	await portable67()
	if not ok(Walls.warrant(g.saga)==(Walls.SEAL if not pact else Walls.CLOCK),"partly prepared pact persists"):return
	if pact:
		var d:=Vector2((2.*who-1.)*Walls.NOTCH,0.)
		Hands91.move86(self,Walls.HAND-d)
		for j in 38:frame_inside()
		if not ok(Walls.warrant(g.saga)==Walls.CLOCK,"wrong notch cannot set the clock"):return
		Hands91.move86(self,Walls.HAND+d)
		if not ok(Walls.warrant(g.saga)==Walls.CLOCK,"a brief crossing cannot hold the hour"):return
		for j in 38:frame_inside()
		if not ok(Walls.warrant(g.saga)==Walls.TIMED,"time set on the correct floor mark"):return
	else:
		if not ok(l.saga_site()==Walls.SITES[2+who],"marked guard from actual standard"):return
		await revisit(Walls.SITES[3-who])
		if not ok(Walls.warrant(g.saga)==Walls.SEAL,"guard without the standard cannot witness"):return
		var guard:String=Walls.SITES[2+who]
		Hands91.move86(self,l.sites[guard].pos+Vector2(1.15 if not who else -1.15,.55))
		if not ok(l.nearest()==guard,"nearby selects the guard instead of the steward"):return
		await press("nearby")
		if not ok(Walls.warrant(g.saga)==Walls.SIGNED,"the actual guard signs"):return
	await portable67()
	ok(l.saga_site()=="witness34" and not g.saga.ready() and Walls.warrant(g.saga)==(Walls.SIGNED if not pact else Walls.TIMED),"return with a valid pact")

func shield97(side:int,pact:int):
	await venue("castle")
	if not ok(l.sites.has_all(Walls.SITES),"both authorisation routes present"):return
	for key in Walls.SITES:
		if not ok(l.valid(l.sites[key].pos,.42) and not l.nav.plan(l.data.start,l.sites[key].pos).is_empty(),"access to "+key):return
	for direction:float in [-1.,1.]:
		if not ok(l.valid(Walls.HAND+Vector2(direction*Walls.NOTCH,0.),.42),"both notches clear the columns"):return
	if pact:await warrant97(pact)
	if not failed.is_empty():return
	await venue("witness34")
	await press("saga_sign_test")
	if not ok(not g.saga.ready(),"the contract requires a real shield test"):return
	await press("saga_sign_uncover")
	await portable67()
	await venue("witness34")
	if not ok((g.saga.witness.progress.get(Walls.KEY)&3)==1,"the raised shutter survived a transfer"):return
	var stops:=["saga_sign_wedge","saga_sign_brace"]
	await press(stops[1-side])
	await press("saga_sign_test")
	if not ok(not g.saga.ready(),"a mismatched stop cannot raise the shield"):return
	await press(stops[side])
	if not pact:
		await press("saga_sign_test")
		if not ok(not g.saga.ready(),"correct stop alone cannot issue a warrant"):return
		await press("saga_close")
		await revisit(Walls.SITES[1])
		if not ok(Walls.warrant(g.saga)==Walls.CLOCK,"may switch from the clock to the pledge"):return
		await warrant97(pact)
		if not failed.is_empty():return
		await venue("witness34")
	await take("memory-lun-walls-shield-"+str(side))
	await press("saga_sign_test")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Walls.KEY)==[15,"castle",pact] and not l.sites.has(Walls.SITES[0]),"physical shield and freely chosen outcome"):return
	await press("saga_close")
	await venue("exit")

func plate97(side:int,pact:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side==0:
		await approach77("chest")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done("chest"),"optional detour keeps the treasure closed"):return
	await inside_walk(fit.PLACE)
	await press("saga_fit_engrave")
	if not ok(not g.saga.ready(),"no mark before inspecting the plate"):return
	await press("saga_fit_warm")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var holders:=["saga_fit_house","saga_fit_gate"]
	await press(holders[1-side])
	await press("saga_fit_engrave")
	if not ok(not g.saga.ready(),"mismatched plate refused"):return
	await press(holders[side])
	await press("saga_fit_engrave")
	if not ok(g.saga.ready() and fit.archive.get(Walls.PLATE)==side,"real plate changed after the two paths"):return
	await press("saga_care" if pact==0 else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func play97(side:int):
	await road(w.center(15)+Vector2(6,11),"Contract road")
	await road(w.center(15)+l.DOOR,"Contract gate","door15")
	await in_city97(side,1-side if OS.get_environment("WALLS97_CROSS")=="1" else side)

func in_city97(side:int,pact:=-1):
	if pact<0:pact=side
	var holder:=Walls.plate_side(g.saga)
	if not ok(l.kind=="city" and l.region==15 and Walls.side(g.saga)==side,"actual siege stop in Dark Lands"):return
	if side==1:await plate97(holder,pact)
	if not failed.is_empty():return
	await shield97(side,pact)
	if not failed.is_empty():return
	if side==0:await plate97(holder,pact)
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==98 and g.saga.traces.get(97)==pact,"contract accepted and the plate signed"):return
	await venue("castle")
	await portable67()
	await revisit("witness34")
	if not ok(l.sites.witness34.title==Walls.AFTER[pact] and not l.sites.has(Walls.SITES[1]),"settled pact and clock put away"):return
	if not ok(g.notice==Walls.REPORT[pact] and g.saga.echo(98)==Walls.REPORT[pact],"buyer responds to the distinct visible contract"):return
	await take("memory-lun-walls-result-"+str(side))
	contracts97.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://walls97_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 97:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=97
		g.saga.witness.history[Wedge.KEY]=[15,"city",side]
		var mark:=1-side if OS.get_environment("WALLS97_SWAP")=="1" else side
		g.saga.witness.history[Wedge.TRACE]=[15,"city",mark]
		g.saga.traces[96]=mark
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
		await play97(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(contracts97.size()==2 and contracts97[0]!=contracts97[1],"two lasting access agreements")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("WALLS97 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
