extends "dana82.gd"

# Burrow, clutch and parcel all operate on this hero. No fixture after
# the initial road. Continue to the City of Statues on the same save.
func through82(side:int):
	await trail77(side)
	if not failed.is_empty():return
	var traveled:=length_m
	var start:Vector2=w.pos()
	var destination:Vector2=w.center(35)+Vector2(6,11)
	if not ok(w.active and w.region(start)==16 and g.saga.current()==80,"leaving the market for Dana"):return
	for n in range(1,9):
		await road(start.lerp(destination,n/9.),"Statue road "+str(n))
		if not failed.is_empty():return
		if n==4:await transfer_arha()
		if not failed.is_empty():return
	await play80(side)
	if not failed.is_empty():return
	if not ok(length_m-traveled>740. and g.saga.traces.get(79)==side and l.region==35,"walked to the city with the order intact"):return
	await play81(side)
	if not failed.is_empty():return
	filming=true
	await meeting(side)
	filming=false
	if not failed.is_empty():return
	if not ok(g.saga.current()==83 and g.saga.paid==83 and g.saga.traces.get(80)==1-side and g.saga.traces.get(82)==side and g.saga.accounts.told.get(82)==side,"both promises and the encounter survived"):return
	print("PASSAGE82 ",side," ",length_m-traveled," m to Dana, ",reloads," DR34 ",local_steps," steps ",taps," taps")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://passage82_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 77:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=77
		g.saga.witness.history[Mirror.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(-10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await through82(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if city_sites.size()!=2 or city_sites[0].distance_to(city_sites[1])<3.:failed.append("unique meeting places")
		if returns.size()!=2 or returns[0]==returns[1]:failed.append("different approaches")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=5:failed.append("five rendered frames")
	print("PASSAGE82 ",count," checks ",length_m," m ",sea," boat frames ",reloads," DR34 ",local_steps," steps ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
