extends "vow153.gd"

# Prepared profiles at the Keep. Route taps pass through the viewport in
# physical pixels to test letterboxing, scaling and round-off at 915x412.

var slim:=999.
var physical:=0

func press(key:String):
	if not failed.is_empty():return
	for i in 3:await process_frame
	if not ok(g.hud.zones.has(key),"missing "+key+" on "+g.page+" "+str(g.hud.zones.keys())):return
	var rect:Rect2=g.hud.zones[key]
	if not ok(Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"offscreen "+key):return
	var xf:Transform2D=root.get_final_transform()
	var mid:Vector2=(xf*rect.get_center()).round()
	if not ok(Rect2(Vector2.ZERO,Vector2(root.size)).has_point(mid),"midpoint outside screen "+key):return
	if key.begins_with("guide_walk:paw") or key.begins_with("saga_"):
		slim=minf(slim,(xf*rect).size.y)
		physical+=1
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=2
		e.pressed=down
		e.position=mid
		root.push_input(e,false)
	taps+=1
	await process_frame

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://ux56_both%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		print("DISPLAY ",root.size," HUD ",g.hud.size," XF ",root.get_final_transform()," taps ",taps)
		if not failed.is_empty():break
		for n in 153:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",0]
		g.saga.witness.history[604]=[2,"city",side]
		g.saga.witness.history[608]=[2,"city",side]
		g.saga.paid=153
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(2)+Vector2(-18,17))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(2)+l.DOOR,"Bone Keep","door2")
		await journey153(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(physical>0 and slim>=30. and reloads>=6,"wide touch sample, button height and transfers")
	print("WIDE153 ",count," checks ",local_steps," local steps ",reloads," DR34 ",taps," taps ",physical," tracked min-height ",slim," ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
