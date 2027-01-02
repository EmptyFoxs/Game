extends "window269.gd"

# Separate prior-history fixtures only. Each approach starts at the city,
# uses the actual HUD, suspends at the bench and resumes the same hero.
func bench(i:int,k:String,trail_on:bool,steps:Array):
	save="user://venue34_%d_%d.cfg"%[i,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for j in i:g.saga.answers.append(0 if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=i
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	if trail_on and i!=263:await press("saga_trace")
	await press("saga_close")
	# The last book now has physical stations. Use the same touch and
	# save checks as the full route, then revisit the completed object.
	if i in [263,269]:
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		var key:String=Ash263.SITES[1] if trail_on else Window269.SITES[0]
		var mark:int=1053 if trail_on else 1076
		if trail_on:await choose263(1,1)
		else:await choose269(false,0)
		if not failed.is_empty():return
		if not ok(g.saga.witness.history.get(mark)==[0,k,int(trail_on)] and g.saga.paid==i,"station "+k):return
		if l.kind=="city":await venue(k)
		await reload_local()
		if not ok(l.kind==k and l.sites.has(key) and not l.sites[key].has("tool"),"restored "+k):return
		await station151(key)
		if not ok(g.notice==(Ash263.SIGNS[1] if trail_on else Window269.AFTER[0]) and g.saga.paid==i,"return "+k):return
		await check_reply()
		await view159("memory-"+k+"-return")
		print("BENCHES34 ",i," ",k," restored")
		return
	if k!="city":await venue(k)
	if not ok(g.saga.witness.venue(g.saga)==k and l.sites.has(ITEM) and not g.saga.ready() and not l.near(ITEM),"expected "+k):return
	await venue(ITEM)
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	for j in steps.size():
		if j==1:
			await view159("memory-"+k+"-inspect")
			await reload_local()
			await venue(ITEM)
		await press("saga_sign_"+str(steps[j]))
		if not ok(l._pos().distance_to(p)<.5 and g.saga.ready()==(j+1==steps.size()),"completion "+k+" "+str(j)):return
	await view159("memory-"+k+"-solved")
	await reload_local()
	ok(g.saga.ready() and not l.sites.has(ITEM) and g.saga.paid==i,"no repeated evidence")
	print("BENCHES34 ",i," ",k," ",steps," clear")

func check_reply():
	var h=g.hud
	h.queue_redraw()
	for frame in 2:await process_frame
	var display=l.display
	var box:Rect2=display._notice_box
	var lines:Array=display._notice_lines
	if not ok(lines.size() in [2,3] and " ".join(lines)==g.notice,"complete reply on return"):return
	if not ok(Rect2(Vector2.ZERO,h.size).encloses(box) and box.position.y>91 and box.end.y<200,"reply below header"):return
	for line in lines:
		if not ok(h.BODY.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,display._notice_px).x<=box.size.x-28.,"reply at full size"):return
	for key in h.zones:
		if not ok(not box.intersects(h.zones[key]),"reply overlaps "+key):return

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for path in [[22,"market",false,[4,2,"test"]],[23,"house",true,["turn","turn","open"]],[25,"temple",true,[0,1,2,2]],[63,"dungeon",false,["shore","jack","chip"]],[263,"inn",true,[]],[269,"house",false,[]]]:
		await bench(path[0],path[1],path[2],path[3])
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty() and not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve frames")
	print("BENCHES34 ",count," checks ",indoor_loads," restarts ",local_steps," steps ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

# This suite exercises the local profile. cross269 covers DR34 with the
# complete prior history, absent from these isolated venue fixtures.
func portable67():
	await reload_local()
