extends "heart89.gd"

const ClayRoute=preload("clay86.gd")
var outcomes86:=[]

func traverse(region:int,book:int):
	await venue("exit")
	if not failed.is_empty():return
	var origin:Vector2=w.pos()
	var end:Vector2=w.center(region)+Vector2(10.,23.)
	for n in range(1,8):
		await road(origin.lerp(end,n/7.),"Book %d road %d"%[book,n])
		if not failed.is_empty():return
		if n==3:await reload_world84()
		if not ok(w.active and not w.travel_target and g.saga.current()==book and g.saga.paid==book,"same profile on the road"):return

func continue86(recipient:int):
	await ClayRoute.route86(self,recipient)
	if not failed.is_empty():return
	var mark:=1-recipient
	if not ok(Portico.mark(g.saga)==mark,"player chose the other tool"):return
	await traverse(3,87)
	if not failed.is_empty():return
	await play87(mark)
	if not failed.is_empty():return
	await venue("exit")
	if not failed.is_empty():return
	await attack88(mark)
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if mark:
		# From the western patrol approach the gate from the east of the rocks.
		await road(w.center(3)+Vector2(12.,16.),"Bell outcrop")
	await temple88(mark)
	if not failed.is_empty():return
	await venue("exit")
	await traverse(10,89)
	if not failed.is_empty():return
	await join89(mark)
	if not failed.is_empty():return
	ok(g.saga.paid==90 and g.saga.current()==90 and Rain.outcome(g.saga)==recipient and Portico.mark(g.saga)==mark and Heart.side(g.saga)==mark,"six paid chapters, one profile")


# Seed only the smith's advice. Decide the water's destination at the well,
# then walk to the siege, Lost City and back without another fixture.
func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://supply85_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 84:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=84
		g.saga.witness.history[Cradle.FORGE]=[13,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(7)+Vector2(9,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await water84(side)
		if not failed.is_empty():break
		var recipient:=1-side
		var paid:int=g.saga.paid
		var purse:int=g.town.data.silver
		await water_site(self,Well.RACK if recipient else Well.SHADE)
		if not ok(g.town.data.silver==purse and g.saga.paid==paid and paid==85,"another visit cannot pay for the water twice"):break
		if not ok(Rain.remembered(g.saga)==recipient and Well.recommended(g.saga)==side,"player overruled the smith"):break
		var origin:Vector2=w.pos()
		var target:Vector2=w.center(10)+Vector2(10.,23.)
		for j in range(1,8):
			await road(origin.lerp(target,j/7.),"Caravan "+str(j))
			if not failed.is_empty():break
			if not ok(w.active and not w.travel_target and g.saga.current()==85,"walked toward the canyon"):break
			if j==4:
				await reload_world84()
				if not ok(Rain.remembered(g.saga)==recipient,"supply remained on the road after import"):break
		if not failed.is_empty():break
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		for i in [recipient,side]:
			var key:String=Rain.MAT_SITES[i]
			await road(w.objs[key].pos,"Wet mat "+str(i),key)
		if not ok(g.saga.ready() and g.saga.tracing,"two distinct mats through the stick"):break
		await press("saga_care" if recipient else "saga_watch")
		await press("saga_close")
		await road(w.center(10)+Vector2(6,11),"Canyon approach")
		await road(w.center(10)+l.DOOR,"Canyon city gate","door10")
		await venue("companion")
		await take("memory-lun-rain-brief-"+str(side))
		await press("guide_siege")
		await defence(recipient)
		if failed.is_empty():await continue86(recipient)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if returns85.size()!=2 or returns85[0]==returns85[1]:failed.append("two outcomes")
		for pair in [outcomes86,outcomes87,returned88,heart_reports]:
			ok(pair.size()==2 and pair[0]!=pair[1],"independent consequences along the road")
		ok(patrols88.size()==2 and patrols88[0].distance_to(patrols88[1])>20.,"opposite patrols")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=24:failed.append("24 captured frames")
	print("SUPPLY85 ",count," checks ",length_m," m ",reloads," transfers ",local_steps," interior steps ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
