extends "witness34.gd"

# History before 268 is a fixture. All travel, inspection and responses from
# this point, including the ninth volume's ending, use the public game HUD.
const NEIGHBOUR="citizen2"
func meet268(side:int):
	save="user://family_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for j in 268:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=268
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_trace")
	await press("saga_close")
	if side:
		await venue(NEIGHBOUR)
		if not ok(g.page=="life" and g.saga.accounts.evidence.has(268) and not g.saga.ready(),"street first"):return
		await take("memory-thread-street1")
		await press("life_back")
		await reload_local()
	await venue("companion")
	if not ok(l.visitor=="Мира" and g.page=="district" and not g.saga.ready() and g.saga.accounts.nearby(l),"Mira before book"):return
	await take("memory-thread-mira"+str(side))
	if side==0:
		if not ok(not g.hud.zones.has("talk34_read"),"absent testimony"):return
		await press("talk34_ask")
		for n in 1600:
			if g.page!="":break
			var p:Vector2=l._pos()
			g.step(1./60.)
			local_steps+=1
			if not ok(l._pos().distance_to(p)<.45,"walking to neighbour"):return
		if not ok(g.page=="life" and g.saga.accounts.evidence.has(268),"asked neighbour"):return
		await take("memory-thread-street0")
		await press("life_back")
		await reload_local()
		await venue("companion")
	await take("memory-thread-proof"+str(side))
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.accounts.told.get(268)==side and g.page=="saga","delivery"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("house")
	await venue(ITEM)
	for key in ["turn","turn","open"]:await press("saga_sign_"+key)
	if not ok(g.saga.ready(),"window open"):return
	await take("memory-thread-circuit"+str(side))
	for key in ["2","1","3","0"]:await press("saga_pick"+key)
	await press("saga_next")
	await reload_local()
	if not ok(g.saga.current()==269 and g.saga.accounts.told.get(268)==side and g.saga.echo(269).contains("Мир"),"memory"):return
	await venue("exit")
	await venue(NEIGHBOUR)
	if not ok(g.life.greeting.contains("подшиты" if side else "оставил"),"changed testimony"):return
	await press("life_back")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	if not ok(g.saga.plaza.here(g.saga),"first token"):return
	for i in 3:await press("saga_plaza_0")
	await take("memory-thread-beat"+str(side))
	await reload_local()
	await venue("landmark")
	await press("guide_saga")
	for i in [1,0,0]:await press("saga_plaza_"+str(i))
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue(ITEM)
	for k in ["map","call","stairs"]:await press("saga_sign_"+k)
	if not ok(g.saga.ready() and not g.saga.receipt,"open channel"):return
	await press("saga_pick"+str(side))
	await take("memory-thread-result"+str(side))
	await press("saga_next")
	if not ok(g.saga.finished() and g.saga.view=="ending" and g.saga.answers[269]==side and g.saga.traces[269]==side,"ending"):return
	await take("memory-thread-letter"+str(side))
	await reload_local()
	if not ok(g.saga.finished() and g.saga.paid==270 and g.saga.accounts.told.get(268)==side,"restored"):return
	await venue("landmark")
	if not ok(l.sites.landmark.title==["Окно семьи","Карта переходов"][side] and l.root.has_node("Plaza34"),"visible memorial"):return
	await take("memory-thread-monument"+str(side))
	await press("guide_back")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		await meet268(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("OATHS34 ",count," checks ",local_steps," steps ",taps," taps ",indoor_loads," restarts ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
