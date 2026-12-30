extends "keyring138.gd"

const Aid=preload("res://saga/crutch141.gd")
const K141:="saga_sign_"
var benches:=[]
var web141:=0

func meet141(side:int):
	if web141:
		await venue(g.saga.accounts.witness(Aid.ID))
		if not ok(g.life.greeting==Aid.SEEN[side],"resident knows what happened at the door"):return
		await press("life_back")
	await venue("companion")
	var msg:String=g.saga.accounts.line(g.saga)
	if not ok(msg.begins_with(Aid.WALL[web141]),"the sentry remembers the outcome at the wall"):return
	if not ok(msg.contains(Aid.NEWS[side]) if web141 else msg.ends_with(g.saga.accounts.TEXT[Aid.ID][1]),"dialogue matches actual help"):return
	if not ok(l.display._lines(msg,g.hud.BODY,1006,22).size()*22*1.35<=139,"caption fits at phone size"):return
	await press("talk34_read" if web141 else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(Aid.ID)==web141,"spoke on the square"):return
	await press("saga_close")

func board141()->int:
	var m:Mesh=l.sites["witness34"].node.mesh
	ok(m.get_surface_count()==1 and m.surface_get_array_index_len(0)<3900,"single surface for visible board")
	return hash(m.get_faces())

func cross141(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and l.sites.has("witness34"),"entry alone does not count"):return
	await inspect_vessel()
	var initial:=board141()
	var seam:=Aid.edge(g.saga)
	if not ok(seam==2+web141,"crossing tied to the web"):return
	await press(K141+"step141")
	await press(K141+"chalk141")
	if not ok(not g.saga.ready() and not g.saga.witness.notice.is_empty(),"no blind completion"):return
	var actions:=[]
	for key in g.hud.zones:
		if not key.begins_with(K141):continue
		var zone:Rect2=g.hud.zones[key]
		for prior in actions:
			if not ok(not zone.intersects(prior),"separate touch zones"):return
		actions.append(zone)
	if not ok(actions.size()==9,"all five planks and four controls"):return
	await take("sill-start-%d-%d"%[web141,side])
	if side:
		await press(K141+"plank141_"+Aid.BOARD[0])
		await press(K141+"plank141_"+Aid.BOARD[seam])
		await press(K141+"chalk141")
		if not ok(not g.saga.ready(),"distant planks cannot identify boundary"):return
	else:
		await press(K141+("right141" if web141 else "left141"))
		await press(K141+"step141")
		await press(K141+"step141")
		if not ok(not g.saga.ready(),"cannot take a second step on the same foot"):return
	var mid:=board141()
	if not ok(mid!=initial,"actual plank or buckle moved"):return
	await portable67()
	await inspect_vessel()
	if not ok(board141()==mid,"conditions restored on the prop"):return
	if side:
		await press(K141+"plank141_"+Aid.BOARD[seam-1])
		await press(K141+"chalk141")
	else:
		await press(K141+("left141" if web141 else "right141"))
		await press(K141+("left141" if web141 else "right141"))
		await press(K141+"step141")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Aid.KEY)==[18,"house",side],"physical solution"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")

func scene141(side:int):
	await road(w.center(18)+l.DOOR,"First Temple","door18")
	if web141:await cross141(side)
	if not failed.is_empty():return
	await meet141(side)
	if not failed.is_empty():return
	if not web141:await cross141(side)
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_pick"+str(1-side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==142 and g.saga.answers[Aid.ID]==1-side and g.saga.traces[Aid.ID]==1-side,"votes independent of rescue"):return
	if not ok(g.saga.echo(142).contains(Aid.AFTER[side]) and g.saga.witness.history.get(Aid.KEY)==[18,"house",side],"journal keeps physical solution"):return
	await venue("house")
	await revisit("witness34")
	if not ok(g.notice==Aid.AFTER[side],"return to the house"):return
	benches.append(board141())
	await take("sill-return-%d-%d"%[web141,side])
	await venue("exit")
	await venue(g.saga.accounts.witness(Aid.ID))
	if not ok(g.life.greeting.begins_with(Aid.SEEN[side]),"resident kept the testimony after signing"):return
	await press("life_back")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for variant in 4:
		var side:=variant%2
		web141=variant>>1
		save="user://crutch141_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Aid.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Aid.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Loom.KEY]=[18,"city",web141]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await scene141(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(benches.size()==4 and benches[0]==benches[2] and benches[0]!=benches[1] and benches[1]!=benches[3],"distinct props at return")
	print("CRUTCH141 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
