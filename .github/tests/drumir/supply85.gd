extends "rain85.gd"

# Seed only the smith's advice. Decide the water's destination at the well,
# then reach the siege without creating another profile or entering a new map.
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
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if returns85.size()!=2 or returns85[0]==returns85[1]:failed.append("two outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=8:failed.append("eight captured frames")
	print("SUPPLY85 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
