extends "clasp34.gd"

const ITEM="witness34"

func start_trial(side:int):
	save="user://court34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for i in 19:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=19
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	if side==0:await press("saga_trace")
	await press("saga_close")

func evidence(room:String,side:int):
	await venue(room)
	if not ok(l.sites.has(ITEM) and not g.saga.ready() and l.saga_site()==ITEM and not l.near(ITEM),"no passive credit "+room):return
	await take("memory-"+room+"-approach"+str(side))
	await venue(ITEM)
	var prefix:="saga_sign_"
	if room=="inn":
		await press(prefix+"listen")
		await press(prefix+"kitchen")
	else:
		await press(prefix+("wax" if side else "steam"))
		await press(prefix+"0")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","incorrect evidence"):return
	await take("memory-"+room+"-wrong"+str(side))
	var progress:int=g.saga.witness.phase(g.saga)
	await reload_local()
	if not ok(g.saga.witness.phase(g.saga)==progress and l.near(ITEM),"restore evidence"):return
	await venue(ITEM)
	if room=="inn":
		if side:await press(prefix+"wait")
		await press(prefix+("yard" if side==0 else "kitchen"))
		if not ok(g.saga.tracing and g.saga.ready(),"witness in safety"):return
		await press("saga_watch" if side else "saga_care")
	else:
		await press(prefix+("steam" if side else "wax"))
		await take("memory-copies"+str(side))
		await press(prefix+"2")
		if not ok(g.saga.ready(),"signed transcript"):return

func route19(side:int):
	await start_trial(side)
	if side:
		await evidence("castle",side)
		await press("saga_trace")
	else:await evidence("inn",side)
	if not failed.is_empty():return
	await press("saga_close")
	await venue("exit")
	await evidence("inn" if side else "castle",side)
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.decision==side,"both leads"):return
	await press("saga_pick2")
	await press("saga_next")
	await reload_local()
	if not ok(g.saga.current()==20 and g.saga.traces.get(19)==side and g.saga.paid==20,"after trial"):return
	await venue("exit")
	for room in ["inn","castle"]:
		await venue(room)
		if not ok(l.sites.has(ITEM) and l.sites[ITEM].result==side,"aftermath "+room):return
		await revisit(ITEM)
		await take("memory-"+room+"-after"+str(side))
		await venue("exit")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		await route19(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==14,"fourteen frames")
	print("WITNESS34 ",count," checks ",indoor_loads," restarts ",local_steps," steps ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
