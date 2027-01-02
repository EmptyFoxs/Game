extends "pledge75.gd"

# Both ways into the oath depend on a deed performed back in Freetown.
# Only that earlier history and the initial road position are fixtures.
const Verse=preload("res://saga/verse78.gd")

# Migration fixtures stay separate from the played route. Use the DR34 codec
# against an independent Saga, never assign progress on the live character.
func legacy_verse():
	var codec=g.profiles.transfer
	var copy=preload("res://saga/saga.gd").new()
	copy.setup(g)
	for variant in [null,0,2,4,5,6,-1,"3"]:
		for earned in [0,1]:
			var cfg:=ConfigFile.new()
			var hero=codec.Hero.new()
			hero.preset()
			hero.write(cfg)
			g.saga.write(cfg)
			cfg.set_value("saga","oath_count",earned)
			if variant==null:cfg.erase_section_key("saga","verse78")
			else:cfg.set_value("saga","verse78",variant)
			var imported=codec.decode(codec.encode(cfg))
			if not ok(imported!=null,"legacy verse import"):return
			copy.read_save(imported)
			var verse=copy.plaza.verse
			if not ok(copy.current()==78 and copy.oath and copy.ready()==bool(earned),"legacy credit preserved"):return
			if not ok(verse.marks==(2 if not earned and variant is int and variant==2 else 0),"only partial clues in an unfinished promise"):return
			if not ok(verse.ending==(variant-4 if earned and variant is int and variant in [4,5] else -1),"no invented ending"):return

func verse78(ending:int):
	if ending==0:legacy_verse()
	if not ok(not g.saga.ready() and not g.saga.oath_count and l.sites.landmark.title==Verse.TITLE,"no automatic credit from walking to the stone"):return
	await press("guide_saga")
	var clue:String=["chalk","echo"][ending]
	await press("saga_plaza_"+clue)
	await press("saga_plaza_"+clue)
	await press("saga_plaza_guard")
	if not ok(not g.saga.ready() and g.saga.plaza.verse.marks==1<<ending,"one line cannot decide the path"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(g.saga.plaza.verse.marks==1<<ending and not g.saga.ready() and g.saga.oath,"line restored at stone"):return
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_"+["echo","chalk"][ending])
	await press("saga_plaza_rise")
	if not ok(not g.saga.ready() and g.saga.plaza.verse.marks==3 and not g.saga.plaza.problem.is_empty(),"wrong word keeps both lines"):return
	await take("memory-lun-oath78-verse-"+str(ending))
	await press("saga_plaza_"+["bridge","guard"][ending])
	if not ok(g.saga.plaza.verse.ending==ending and l.sites.landmark.title==Verse.TITLES[ending],"stone reacts to last word"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.plaza.verse.ending==ending and g.saga.encounter()[2]==Verse.AFTER[ending],"spoken promise is payable after restoring"):return
	await menu_action("guide_saga")

func oath78(side:int,ending:int):
	await road(w.center(13)+Vector2(6,11),"Arha oath road")
	await road(w.center(13)+l.DOOR,"Arha gate","door13")
	if not failed.is_empty():return
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_oath")
	await press("saga_close")
	var target:String=["castle","landmark"][side]
	if not ok(g.saga.oath and not g.saga.ready() and l.saga_site()==target and feet.distance_to(l._pos())<.1,"oath only identifies the destination"):return
	var total:int=g.town.data.silver+g.saga.silver(78)
	await venue(target)
	if not failed.is_empty():return
	if side==0:
		if not ok(not g.saga.ready(),"entering the castle gives no seal"):return
		await venue("witness34")
		await press("saga_sign_steam")
		await press("saga_sign_2")
		if not ok(not g.saga.ready(),"paper alone is insufficient"):return
		await transfer_arha()
		await venue("witness34")
		if not ok(g.saga.witness.progress.get(314)==1,"seal still needs wax"):return
		await press("saga_sign_wax")
		await press("saga_sign_0")
		if not ok(not g.saga.ready(),"wrong impression"):return
		await take("memory-lun-oath78-seal")
		await press("saga_sign_2")
	else:
		await verse78(ending)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.oath and not g.saga.receipt,"promise ready for the reader"):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(78)==side and g.saga.paid==79 and g.town.data.silver==total,"one payment for the promise"):return
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await transfer_arha()
	if not failed.is_empty():return
	if side==0:
		await revisit("witness34")
	else:
		await venue("landmark")
		if not ok(g.saga.echo(79)==Verse.AFTER[ending] and l.sites.landmark.say==Verse.AFTER[ending] and l.root.has_node("Plaza34"),"same outcome on the square and in the next chapter"):return
		await take("memory-lun-oath78-mark-"+str(ending))
		await press("guide_back")
	if not ok(g.saga.current()==79 and g.saga.used_paths.get(78)==side and g.town.data.silver==total and g.saga.paid==79,"no second payment on return"):return
	await take("memory-lun-oath78-return-"+str(side)+"-"+str(ending))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for route in 3:
		var side:=mini(route,1)
		save="user://oath78_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 78:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=78
		g.saga.deeds[74]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await oath78(side,route-1)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty() and not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"eight rendered frames")
	print("OATH78 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
