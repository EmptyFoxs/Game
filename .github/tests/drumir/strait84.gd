extends "narrows34.gd"

# Travel between the cave route and the Jade Column, using the stick for
# both shores and the boat. A profile seeded at the road has no transport unlock.
var dock_states:=[]

func take(label:String):
	if label.begins_with("strait-") or label.begins_with("Strait destination"):await super.take(label)

func seam(a:Vector2i,b:Vector2i):
	if a==b:return
	if not ok(w.chunks.has(a) and w.chunks.has(b),"both chunks streamed"):return
	if w.chunks[a].root.has_node("Soil") and w.chunks[b].root.has_node("Soil"):
		if a.x==b.x or a.y==b.y:
			super.seam(a,b)
		else:
			var corner:=Vector2i(a.x,b.y)
			if not ok(w.chunks.has(corner),"diagonal chunk streamed"):return
			if w.chunks[corner].root.has_node("Soil"):
				super.seam(a,corner)
				super.seam(corner,b)
			else:ok(w.sail() or w.sea.ocean.visible,"water along diagonal route")
	else:
		ok(w.sea.ocean.visible,"ocean covers the empty chunk")

func across(side:int):
	var from:=13 if side==0 else 33
	var to:=33 if side==0 else 13
	var a:Vector2=w.center(from)+Vector2(6.,11.)
	var b:Vector2=w.center(to)+Vector2(6.,11.)
	w.enter(a)
	var outside:Node3D=w.root
	var distance:=a.distance_to(b)
	var legs:=ceili(distance/56.)
	var dry_before:=dry_steps
	var wet_before:=water_steps
	var entered_before:=entries
	var launch_before:=launches
	var reloads_before:=restored
	var transfer_at_sea:=false
	for i in range(1,legs+1):
		await road(a.lerp(b,float(i)/legs),"Strait road segment "+str(i))
		if not failed.is_empty():return
		if not ok(w.root==outside and g.page=="" and w.travel_target==null,"one continuous route"):return
		if w.sail() and not transfer_at_sea:
			await _reopen()
			outside=w.root
			transfer_at_sea=true
		if i%5==0 or i==legs:await take("strait-"+str(side)+"-"+str(i))
	if not ok(w.region(w.pos())==to and w.data.land(w.pos()) and not w.sail(),"landfall by the target city"):return
	if not ok(transfer_at_sea and entries>entered_before and launches>launch_before and restored==reloads_before+1,"walk, launch and land with reload at sea"):return
	if not ok(dry_steps-dry_before>500 and water_steps-wet_before>110,"time travelling on both surfaces"):return
	await road(w.center(to)+l.DOOR,"Strait destination "+str(side),"door"+str(to))
	if not ok(l.region==to and l.kind=="city" and l.origin=="world","the last gate is entered by touch"):return
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	ok(l.region==to and l.kind=="city" and l.origin=="world","district retained after return")
	dock_states.append([side,to,entries-entered_before,launches-launch_before,restored-reloads_before])

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://strait84_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		await across(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if dock_states.size()!=2:failed.append("both shores")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=10:failed.append("ten rendered frames")
	print("STRAIT84 ",count," checks ",length_m," m ",water_steps," boat frames ",dock_states," ",taps," taps ",snapshots," captures ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
