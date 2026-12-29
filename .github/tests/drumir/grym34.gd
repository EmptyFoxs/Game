extends "briar34.gd"

# No prepared history, money, deaths, destination, movement, evidence or loot.
# Replace the older forest fixture with the playable beginning of volume I.
var indoor_loads:=0
var settled:=0

func photo(label:String,side:int):
	if label.begins_with("mentor"):await super.photo(label,side)

func menu_action(key:String):
	if not failed.is_empty():return
	await press("guide_open")
	for i in 6:
		if g.hud.zones.has(key) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press(key)

func opening(side:int):
	save="user://grym_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","quarter"]:await press(key)
	await menu_action("guide_saga")
	for key in ["saga_play","saga_trace","saga_close"]:await press(key)
	await venue("house")
	await venue("runner34")
	for key in ["saga_rim34_left","saga_rim34_left","saga_rim34_press","saga_care" if side==0 else "saga_watch","saga_pick"+str(side),"saga_next"]:await press(key)
	if not ok(g.saga.current()==1 and g.saga.token.compared and g.saga.traces.get(0)==side,"000 token"):return
	await hit("begin")
	await venue("exit")
	await venue("companion")
	await hit("family" if side==0 else "shield")
	await venue("temple")
	await venue("lait34_roll")
	await hit("cord" if side==0 else "signal")
	await hit("write" if side==0 else "rift")
	await press("saga_next")
	if not ok(g.saga.current()==2 and g.saga.traces.get(1)==side,"001 roll"):return
	await hit("begin")
	await venue("exit")
	await venue("market")
	await venue("lait34_bread")
	for key in ["bread","apple","apple","apple","pack"]:await hit(key)
	await venue("exit")
	await venue("inn")
	await venue("lait34_soup")
	if side==0:
		for key in ["cook","left","right","left","right","left","right","serve"]:await hit(key)
	else:
		await hit("cart")
		await venue("exit")
		await venue("cellar")
		await venue("lait34_sacks")
		for key in ["dry","wet","west"]:await hit(key)
	await press("saga_next")
	if not ok(g.saga.current()==3 and g.saga.traces.get(2)==side,"002 meal"):return
	await press("saga_close")
	await venue("exit")
	await menu_action("guide_saga")

func reload_local():
	if not failed.is_empty():return
	var pos:Vector2=l._pos()
	var previous:String=l.kind
	var cfg:=ConfigFile.new()
	g.saga.field.grym.write(cfg)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not ok(l.active and l.kind==previous and l._pos().distance_to(pos)<.51,"resume in "+previous):return
	var again:=ConfigFile.new()
	g.saga.field.grym.write(again)
	ok(cfg.get_value("saga","grym34")==again.get_value("saga","grym34"),"retained grym work")
	indoor_loads+=1

func revisit(key:String):
	if not failed.is_empty():return
	var money:int=g.town.data.silver
	var total:int=g.saga.paid
	await menu_action("guide_walk:"+key)
	for i in 500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		var prior:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		if not ok(prior.distance_to(l._pos())<.5,"walk to "+key):return
	ok(g.page=="" and l.near(key) and g.town.data.silver==money and g.saga.paid==total,"cannot repeat "+key)

func mentor(side:int):
	await press("track16_open")
	await press("track16_read")
	await hit("begin")
	if not ok(g.saga.oath and g.saga.field.playing(g.saga),"005 promise active"):return
	await road(w.center(4)+Vector2(1,13),"south4")
	await road(Vector2(-88,45),"home")
	await road(w.center(0)+l.DOOR,"homegate","door0")
	if not failed.is_empty():return
	var room:="house" if side==0 else "forge"
	if not ok(l.saga_site()==room,"address in note"):return
	await venue(room)
	await venue("grym34_key")
	await hit("file")
	if not ok(not g.saga.field.grym.filed and g.saga.field.grym.note!="","wrong tooth"):return
	await hit("slide")
	await photo("mentor-key",side)
	await reload_local()
	await menu_action("guide_saga")
	if side==1:
		await hit("slide")
		await hit("slide")
	await hit("file")
	if not ok(g.saga.field.grym.filed and not g.saga.receipt,"key is not a blade"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.level==0 and l.root.has_node("grym34_master") and l.root.has_node("grym34_blade"),"real teacher and blade"):return
	await press("guide_open")
	for key in ["guide_walk:grym34_master@","guide_walk:grym34_blade@"]:
		if not ok(g.hud.zones.has(key),"map marker "+key):return
		for other in g.hud.zones:
			if key!=other and other.ends_with("@"):
				if not ok(not g.hud.zones[key].intersects(g.hud.zones[other]),"separate "+key+" "+other):return
	await press("guide_back")
	await venue("grym34_master")
	await hit("elf" if side else "first")
	await photo("mentor-oath",side)
	await reload_local()
	await menu_action("guide_saga")
	await hit("mark" if side else "wax")
	if not ok(g.page=="" and g.saga.field.grym.pledge==side,"oath and no blade"):return
	await photo("mentor-hall",side)
	await venue("grym34_blade")
	await hit("seal")
	await hit("heel" if side else "point")
	await hit("seal")
	if not ok(not g.saga.receipt and g.saga.field.grym.note!="","wrong seal"):return
	await hit("point" if side else "heel")
	await reload_local()
	await menu_action("guide_saga")
	var gold:int=g.town.data.silver
	await hit("seal")
	if not ok(g.saga.receipt and g.saga.used_paths.get(5)==side and g.saga.traces.get(5)==side and g.saga.field.choice.get(5)==side,"005 and both debts"):return
	await press("saga_next")
	await hit("begin")
	await reload_local()
	if not ok(g.saga.current()==6 and g.saga.field.playing(g.saga) and g.saga.echo(6)!="" and g.town.data.silver==gold+g.saga.silver(5),"005 after restart"):return
	await revisit("grym34_blade")
	await photo("mentor-letter",side)
	await venue("exit")
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==0,"return through city"):return
	await road(Vector2(-88,45),"out")
	await road(w.center(4)+Vector2(7,13),"patch road")

func cloak(side:int):
	for j in ([0,1] if side==0 else [1,0]):
		await mark(6,j)
		if not failed.is_empty():return
		var before:int=g.saga.field.grym.scraps
		await hit("warp" if j else "weft")
		if not ok(before==g.saga.field.grym.scraps and g.saga.field.grym.note!="","wrong thread"):return
		if j==0:await photo("mentor-fibre",side)
		await hit("weft" if j else "warp")
		if not ok(g.saga.field.grym.scraps==(before|(1<<j)),"untangle"):return
		if before==0:await relaunch()
	if not ok(g.saga.field.target(g.saga)==w.center(4)+l.DOOR,"forge in woods"):return
	await road(w.center(4)+l.DOOR,"woodgate","door4")
	await venue("forge")
	await venue("grym34_work")
	await hit("letter" if side else "cloak")
	for n in 4:await hit("fire")
	await hit("hammer")
	if not ok(not g.saga.field.grym.bent and g.saga.field.grym.note!="","too hot"):return
	await hit("air")
	await photo("mentor-iron",side)
	await hit("hammer")
	await reload_local()
	await menu_action("guide_saga")
	await hit("water")
	var gold:int=g.town.data.silver
	await hit("pocket" if side else "hood")
	if not ok(g.saga.receipt and g.saga.traces.get(6)==side and g.saga.answers[6]==side and g.saga.field.choice.get(6)==side,"006 trace and vow"):return
	await press("saga_next")
	await hit("begin")
	await reload_local()
	if not ok(g.saga.current()==7 and g.saga.field.playing(g.saga) and g.saga.echo(7)!="" and g.town.data.silver==gold+g.saga.silver(6),"006 forge stays"):return
	await revisit("grym34_work")
	await photo("mentor-cloak",side)
	await venue("exit")
	await venue("exit")
	if not ok(w.active,"to clearing"):return
	for j in [0,1,0]:
		await mark(7,j)
		if not failed.is_empty():return
		if g.saga.field.bits!=3 or j==1:await hit("resume")
	for n in 1+side:await press("saga_field_pull")
	await press("saga_field_rope")
	if not ok(g.saga.receipt and g.saga.field.choice.get(7)==side,"007 rescue"):return
	await press("saga_next")
	await press("saga_close")
	await relaunch()
	if not failed.is_empty():return
	if not ok(g.saga.current()==8 and g.saga.paid==8 and g.saga.answers==[side,side,-1,-1,-1,-1,side,-1],"eight jobs"):return
	for i in 8:ok(g.saga.traces.get(i)==side,"trace "+str(i))
	for i in range(1,8):ok(g.saga.field.choice.get(i)==side,"field choice "+str(i))
	ok(g.saga.deeds.get(3)==side and g.saga.used_paths.get(5)==side,"letter carried through")
	await photo("mentor-rope",side)
	settled+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("GRYM34_SHOTS")
	for side in 2:
		await straps(side)
		if failed.is_empty():await oak(side)
		if failed.is_empty():await mentor(side)
		if failed.is_empty():await cloak(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"saved views")
		ok(settled==2 and worst<.45,"two journeys")
	print("GRYM34 ",settled," journeys ",count," checks ",restored+indoor_loads," reloads ",length_m," m ",local_steps," indoor steps ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
