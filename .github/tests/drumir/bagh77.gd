extends "jade76.gd"

const Survey=preload("res://saga/bagh77.gd")
var screen_places:=[]
var receipts:=[]

func approach77(key:String, opens:=false):
	if not failed.is_empty():return
	for attempt in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for i in 1500:
			if g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.danger():break
	ok(g.page==("saga" if opens else "") and l.near(key),"approach "+key)

func play77(side:int):
	await road(w.center(13)+Vector2(-1,14),"Arha cave approach")
	await road(w.center(13)+l.DEPTH,"Arha entrance","depth13")
	if not ok(l.active and l.region==13 and l.kind=="dungeon" and l.level==0,"walk to ordinary Arha entrance"):return
	var places:=[]
	for key in Survey.SAMPLE_KEYS+Survey.SCREEN_KEYS:
		if not ok(l.sites.has(key),"visible "+key):return
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.46) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+key):return
		for old in places:
			if not ok(p.distance_to(old)>2.2,"separate visit "+key):return
		places.append(p)
	if not ok(not g.saga.ready() and l.root.has_node("Cast_Багира"),"visible companion, no credit from entering"):return
	await approach77(Survey.SCREEN_KEYS[side])
	if not ok(not g.saga.ready() and Survey.progress(g.saga)==0 and not g.saga.witness.history.has(Survey.KEY),"no blind installation"):return
	await approach77(Survey.SAMPLE_KEYS[side])
	if not ok(Survey.progress(g.saga)==(1<<side) and not g.saga.ready(),"first fossil counts once"):return
	await take("memory-lun-arha-bagh-sample-"+str(side))
	await portable67()
	if not ok(Survey.progress(g.saga)==(1<<side) and l.sites[Survey.SAMPLE_KEYS[side]].stage==1,"fossil and mark restored"):return
	await approach77(Survey.SAMPLE_KEYS[side])
	if not ok(Survey.progress(g.saga)==(1<<side) and not g.saga.ready(),"repeat fossil has no credit"):return
	await approach77(Survey.SAMPLE_KEYS[1-side])
	if not ok(Survey.progress(g.saga)==3 and not g.saga.ready(),"both fossils before final visit"):return
	await approach77(Survey.SCREEN_KEYS[side],true)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Survey.KEY)==[13,"dungeon",side],"chosen screen stored"):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==78,"chapter signed"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(l.sites.has(Survey.SCREEN_KEYS[side]) and not l.sites.has(Survey.SCREEN_KEYS[1-side]),"one screen remains after return"):return
	await approach77(Survey.SCREEN_KEYS[side])
	if not ok(g.notice==Survey.REPORT[side] and g.saga.echo(78)==Survey.REPORT[side],"the next chapter and return remember the choice"):return
	await take("memory-lun-arha-bagh-screen-"+str(side))
	screen_places.append(l.sites[Survey.SCREEN_KEYS[side]].pos)
	receipts.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://bagh77_%d_%d.cfg"%[side,Time.get_ticks_usec()]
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
		await play77(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(screen_places.size()==2 and screen_places[0].distance_to(screen_places[1])>2.2 and receipts[0]!=receipts[1],"both routes differ in the world and journal")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("BAGH77 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
