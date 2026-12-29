extends "needle34.gd"

# Fresh heroes with history only through 061, or the actual 061 run
# when BLADE34_LONG=1. Touch controls throughout the new assignment.
const B62=preload("res://saga/blade34.gd")
var pics62:=0
var fingers62:=0
var city62:=[]
var smith62:=[]
var note63:=[]

func photo61(_label:String,_side:int):pass
func photo62(label:String,side:int):
	if not failed.is_empty():return
	pics62+=1
	await take("memory-lun-blade-"+label+"-"+str(side))

func depart62(side:int):
	if OS.get_environment("BLADE34_LONG")=="1":
		await depart61(side)
		await road61(side)
		if not failed.is_empty():return
		await venue("exit")
		await road(w.center(15)+Vector2(22,0),"east")
		await road(w.center(16)+Vector2(-16,8),"spires")
	else:
		save="user://blade34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for i in 62:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=62
		g.saga.field.choice[61]=side
		g.saga.deeds[61]=1-side
		g.saga.traces[61]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		var p:Vector2=w.pos()
		await press("saga_play")
		if not ok(g.saga.active and w.pos()==p and g.saga.current()==62 and g.saga.goal()==["meet",16],"start on foot"):return
		await press("saga_close")
		await road(Vector2(-24,24),"edge")
		await road(Vector2(-24,-130),"north")
		await road(Vector2(-122,-165),"headland")
	await road(w.center(16)+l.DOOR,"gate16","door16")

func history62()->Array:
	var s=g.saga
	return [s.field.step,s.field.bits,s.field.order,s.field.choice.duplicate(),s.accounts.told.duplicate(),s.witness.progress.duplicate(),s.traces.duplicate(),s.deeds.duplicate(),s.paid,s.decision,s.answers.duplicate(),s.tracing]

func transfer62():
	if not failed.is_empty():return
	if g.page=="saga":await press("saga_close")
	var state:=history62()
	var where:String=l.kind
	var p:Vector2=l._pos()
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"save city"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 transfer"):return
	await retire()
	await launch()
	await press("continue")
	if not ok(l.active and l.region==16 and l.kind==where and p.distance_to(l._pos())<.5 and g.muted,"same location on resume"):return
	if not ok(history62()==state,"same answers, handling, steps and silver clamps "+str([state.slice(0,6),history62().slice(0,6)])):return
	transfers60+=1

func ask62(side:int):
	await menu_action("guide_saga")
	await hit("begin")
	if not ok(g.page=="" and g.saga.field.step==1 and l.saga_site()=="companion" and l.visitor=="Павший","meet the Fallen"):return
	if side:
		await venue("companion")
		await press("talk34_ask")
		for j in 970:
			if g.page!="":break
			var before:Vector2=l._pos()
			g.step(1./60.)
			local_steps+=1
			if not ok(before.distance_to(l._pos())<.5,"footsteps to guard"):return
		if not ok(g.page=="life" and g.saga.accounts.evidence.has(62),"testimony of the guard"):return
		await press("life_back")
	await venue("companion")
	await photo62("hearing",side)
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.accounts.told.get(62)==side and not g.saga.ready() and g.saga.field.playing(g.saga),"testimony alone gives no credit"):return
	await hit("reflect" if side else "unwind")
	if not ok(l.saga_site()==B62.EDGE and g.page=="" and g.saga.field.order==side,"knife to the portal"):return

func metal62(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("forge")
	if not ok(not g.saga.ready() and g.saga.tracing and l.saga_site()=="witness34","second lead in forge"):return
	await venue("witness34")
	await press("saga_sign_lift")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","need both clamps"):return
	var lead:int=int(g.saga.traces.get(61)==0)
	for i in 2:
		for j in 4:
			if (g.saga.witness.progress.get(B62.CASE,0)&3)==g.saga.field.blade.cold(g.saga):break
			await press("saga_sign_wait")
		if not i:
			await press("saga_sign_"+("l" if lead else "r"))
			if not ok(g.saga.witness.notice!="" and g.saga.witness.progress[B62.CASE]<4,"which clamp first"):return
		await press("saga_sign_"+("r" if lead!=i else "l"))
		if not i:
			await photo62("metal",side)
			await transfer62()
			await venue("witness34")
	await press("saga_sign_lift")
	if not ok(g.saga.ready() and g.saga.tracing,"caught the silver vein"):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.ready() and g.saga.field.step==2,"main action stayed open"):return
	await press("saga_close")
	await venue("exit")

func rotate62(direction:int,retracted:=false):
	if not failed.is_empty():return
	for n in 3:await process_frame
	var at:Vector2=g.saga.field.blade.spindle
	var down:=InputEventScreenTouch.new()
	down.index=8
	down.position=at+Vector2.UP*67.
	down.pressed=true
	g.hud._input(down)
	if not ok(g.saga.plaza.pointer==8,"touched the spool"):return
	var e:=InputEventScreenDrag.new()
	e.index=8
	e.position=at+Vector2.RIGHT*67.*direction
	g.hud._input(e)
	await process_frame
	down.pressed=false
	down.position=e.position
	down.canceled=retracted
	g.hud._input(down)
	fingers62+=1
	await process_frame
	ok(g.saga.plaza.pointer==-20,"released thread")

func turn62(side:int):
	var sense:int=g.saga.field.blade.winding(g.saga)
	await rotate62(sense,true)
	if not ok(g.saga.field.bits==0,"cancelled stroke"):return
	await rotate62(-sense)
	if not ok(g.saga.field.bits==0 and g.saga.field.note!="","turn against the grain"):return
	await rotate62(sense)
	if not ok(g.saga.field.bits==1,"first loop"):return
	await photo62("spool",side)
	await transfer62()
	await venue(B62.EDGE)
	for j in g.saga.field.blade.length62(g.saga)-1:
		sense=g.saga.field.blade.winding(g.saga)
		if j:await rotate62(sense)
		else:await hit("right" if sense==1 else "left")
	if not ok(g.saga.field.step==3,"thread unwrapped"):return

func shine62(side:int):
	await hit("seat")
	for j in 2:
		if not failed.is_empty():return
		if not ok(g.page=="" and l.saga_site()==B62.EYE and l.sites.has(B62.EYE),"a glimmer by the portal"):return
		var eye:Vector2=l.sites[B62.EYE].pos
		var line:Vector2=eye.direction_to(B62.STONE_AT)
		await pace46(Vector2(4.,12.81))
		await pace46(eye-line*.91)
		for i in 35:g.step(1./60.)
		if not ok(g.saga.field.bits==j+1,"must face the hilt"):return
		await pace46(eye)
		for i in 50:g.step(1./60.)
		if not ok(g.saga.field.bits==j+2,"reflection "+str([j,l._pos(),eye,g.face,g.state])):return
		if not j:
			await photo62("mirror",side)
			await transfer62()
	if not ok(not l.sites.has(B62.EYE) and not g.saga.ready() and l.saga_site()==B62.EDGE,"read the two halves back at the slab"):return
	await venue(B62.EDGE)
	await hit("reverse")

func name62(side:int):
	if not failed.is_empty():return
	if not ok(l.sites.has(B62.EDGE) and l.saga_site()==B62.EDGE and not g.saga.ready(),"no credit at the forge"):return
	await photo62("plaza",side)
	await venue(B62.EDGE)
	if side:await shine62(side)
	else:await turn62(side)
	if not failed.is_empty():return
	if not ok(g.saga.field.step==3 and not g.saga.ready(),"read Lait's name before taking the vow"):return
	await photo62("fallen",side)
	await hit("name")
	if not ok(g.saga.ready() and not g.saga.receipt and g.saga.field.choice.get(62)==side and g.saga.paid==62 and g.saga.encounter()[0]=="vow","vow still open"):return
	await transfer62()
	await menu_action("guide_saga")
	await photo62("vow",side)
	var silver:int=g.town.data.silver
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.paid==63 and g.saga.traces.get(62)==1-side and g.saga.answers[62]==side and g.town.data.silver==silver+g.saga.silver(62),"one award and separate choices"):return
	await press("saga_next")
	await press("saga_close")
	await transfer62()
	if not ok(g.saga.current()==63 and g.saga.field.choice.get(62)==side and g.saga.accounts.told.get(62)==side,"063 remembers treatment of the blade and guard"):return
	note63.append(g.saga.echo(63))
	silver=g.town.data.silver
	await venue("exit")
	await road(w.center(16)+l.DOOR,"return16","door16")
	await venue("forge")
	if not ok(l.sites.has("witness34") and l.sites.witness34.title==B62.TRACE[1-side],"forge keeps the outcome"):return
	await revisit("witness34")
	smith62.append(hash(l.sites.witness34.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await photo62("return",side)
	await venue("exit")
	if not ok(l.sites.has(B62.EDGE) and l.sites[B62.EDGE].title==B62.AFTER[side],"knife remains"):return
	await revisit(B62.EDGE)
	city62.append(hash(l.root.get_node(B62.EDGE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await photo62("memorial",side)
	ok(l.kind=="city" and l.region==16 and g.page=="" and g.saga.active and g.saga.current()==63 and g.saga.paid==63 and g.town.data.silver==silver,"no duplicate payment")


func route62(side:int):
	await depart62(side)
	if not failed.is_empty():return
	await ask62(side)
	await metal62(side)
	await name62(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("BLADE34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await route62(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(pics62==16 and city62[0]!=city62[1] and smith62[0]!=smith62[1] and note63[0]!=note63[1],"two physical outcomes and two memories")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("BLADE34 ",count," checks ",transfers60," restores ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
