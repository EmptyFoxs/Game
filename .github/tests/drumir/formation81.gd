extends "palms80.gd"

const Formation=preload("res://saga/formation81.gd")
var returns:=[]
var filming:=false

func take(label:String):
	if filming:await super.take(label)

func swords(side:int):
	var origin:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l._pos().distance_to(origin)<.1 and l.sites.has_all(Formation.POSTS),"swords on this square"):return
	var first:=Formation.first(g.saga)
	await revisit(Formation.POSTS[2])
	if not ok(g.saga.trace_count==0 and not g.saga.ready(),"closed passage"):return
	await revisit(Formation.POSTS[first])
	await revisit(Formation.POSTS[first])
	if not ok(g.saga.trace_count==1 and not g.saga.ready() and Formation.phase(g.saga)==1,"two separate levers"):return
	await transfer_arha()
	if not ok(l.saga_site()==Formation.POSTS[1-first],"keep the changed shadow"):return
	await revisit(Formation.POSTS[1-first])
	await transfer_arha()
	if not ok(l.saga_site()==Formation.POSTS[2] and not g.saga.ready(),"the blades are held but nobody has crossed"):return
	await venue(Formation.POSTS[2])
	if not ok(g.saga.ready() and g.page=="saga","cross the actual passage"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await revisit(Formation.POSTS[2])
	ok(g.notice==Formation.GUARD_WORDS[side] and l.sites.has_all(Formation.SITES),"path reflects decision")

func play81(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==81 and g.saga.witness.history.get(Palms.KEY)==[35,"city",side],"the actual outcome of the previous chapter decides the formation"):return
	if not ok(l.region==35 and l.kind=="city" and l.sites.has_all(Formation.SITES),"both physical clues in the city"):return
	if not ok(l.sites[Formation.SITES[0]].pos.distance_to(l.sites[Formation.SITES[1]].pos)>3.,"different approach paths"):return
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_set")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","cannot skip both clues"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await clue(Formation.SITES[side])
	await transfer_arha()
	if not ok(Formation.found(g.saga)==1<<side,"progress restored between observations"):return
	await swords(side)
	if not failed.is_empty():return
	await clue(Formation.SITES[1-side])
	if not ok(Formation.found(g.saga)==3 and not g.saga.ready(),"walked to both clues"):return
	await venue("landmark")
	await press("guide_saga")
	await take("memory-lun-formation-mirror-"+str(side))
	await press("saga_plaza_set")
	if not ok(g.saga.ready() and g.saga.encounter()[3]==Formation.ORDERS[side],"different readable formations"):return
	await press("saga_pick"+Formation.ORDERS[side][3])
	if not ok(g.saga.state==0 and not g.saga.receipt,"mirror order rejected"):return
	for n in Formation.ORDERS[side]:await press("saga_pick"+n)
	if not ok(g.saga.receipt and g.saga.paid==82,"right order opens the palace approach"):return
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await transfer_arha()
	if not ok(g.saga.traces.get(81)==side,"guard result persisted"):return
	await revisit(Formation.POSTS[2])
	if not ok(g.notice==Formation.GUARD_WORDS[side],"the passage survives loading"):return
	await clue(Formation.SITES[side],true)
	if not ok(not l.sites.has(Formation.SITES[1-side]) and g.saga.echo(82)==Formation.WORDS[side],"revisited only the chosen gate"):return
	await take("memory-lun-formation-return-"+str(side))
	returns.append(g.notice)

func clue(key:String,after:=false):
	if not failed.is_empty():return
	await menu_action("guide_walk:"+key)
	for i in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	var index:=Formation.SITES.find(key)
	ok(g.page=="" and (g.notice==Formation.WORDS[index] if after else bool(Formation.found(g.saga)&(1<<index))),"inspected "+key+" / "+g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://formation81_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		filming=false
		for n in 80:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=80
		g.saga.traces[79]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(35)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play80(side)
		filming=true
		await play81(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if returns.size()!=2 or returns[0]==returns[1]:failed.append("different gate outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("FORMATION81 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
