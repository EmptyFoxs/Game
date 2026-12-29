extends "freight34.gd"

# The history fixture stops at 057. No room, step, outcome, item or
# position is prepared for the prince's ring or the two temple routes.
const T58=preload("res://saga/throne34.gd")
var photos58:=0
var hands58:=0
var shrines58:=[]
var stones58:=[]

func shot53(_label:String,_side:int):pass
func shot58(label:String,side:int):
	if not failed.is_empty():return
	photos58+=1
	await take("memory-lun-throne-"+label+"-"+str(side))

func depart58(side:int):
	save="user://throne34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 58:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=58
	if OS.get_environment("THRONE34_BARE")!="1":
		g.saga.field.choice[57]=side
		g.saga.traces[57]=1-side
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
	if not ok(g.saga.active and w.pos()==p and g.saga.current()==58 and g.saga.goal()==["room",15,"temple"],"temple on foot"):return
	await press("saga_close")
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"north")
	await road(Vector2(-130,-145),"west")
	await road(Vector2(-232,-225),"dusk")
	await road(w.center(15)+l.DOOR,"gate15","door15")

func slide58(code:int,retracted:=false):
	if not failed.is_empty():return
	for n in 3:await process_frame
	var at:Vector2=g.saga.plaza.track_area.get_center()
	var d:Vector2=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][code]
	var down:=InputEventScreenTouch.new()
	down.index=8
	down.position=at
	down.pressed=true
	g.hud._input(down)
	if not ok(g.saga.plaza.pointer==8,"ring captured"):return
	var e:=InputEventScreenDrag.new()
	e.index=8
	e.position=at+d*67.
	g.hud._input(e)
	await process_frame
	down.pressed=false
	down.position=e.position
	down.canceled=retracted
	g.hud._input(down)
	hands58+=1
	await process_frame
	ok(g.saga.plaza.pointer==-20,"release ring")

func step58(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_site()=="landmark" and g.saga.tracing,"step at monument"):return
	await venue("landmark")
	await shot58("step",side)
	await press("guide_saga")
	if not ok(g.saga.plaza.here(g.saga) and not g.saga.ready(),"at stone only"):return
	var a=g.saga.plaza
	await slide58(a.direction(58,0),true)
	if not ok(a.stages.get(58,0)==0,"cancel ring"):return
	await slide58((a.direction(58,0)+1)%4)
	if not ok(not a.problem.is_empty() and not g.saga.ready(),"caught setting"):return
	await slide58(a.direction(58,0))
	if not ok(a.stages.get(58)==1,"ring in notch"):return
	await shot58("ring",side)
	await restore53()
	if not ok(g.saga.plaza.stages.get(58)==1 and g.saga.tracing and g.saga.paid==58,"notch retained"):return
	await menu_action("guide_saga")
	for j in [1,2]:
		var d:int=g.saga.plaza.direction(58,j)
		if side:await press("saga_plaza_"+str(d))
		else:await slide58(d)
	if not ok(g.saga.ready() and not g.saga.plaza.stages.has(58),"ring intact"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	ok(g.saga.decision==1-side and l.saga_site()=="temple" and not g.saga.ready(),"free vow")

func hear58():
	await press53("hear")
	if not ok(g.page=="" and T58.read(g.saga.witness)==16,"rings armed"):return
	await venue("witness34")
	await press53("repeat")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"altar too far"):return
	await press("saga_close")
	for j in 2:
		var which:=T58.order(g.saga)^j
		var target:Vector2=T58.VEILS[which]
		await pace46(Vector2(0.,3.97))
		await pace46(Vector2(target.x,4.12))
		for frame in 24:g.step(1./60.)
		if not ok(T58.read(g.saga.witness)==16+j,"no words from wrong direction "+str(l._pos())):return
		await pace46(target)
		for frame in 22:g.step(1./60.)
		if not ok(T58.read(g.saga.witness)==17+j,"hear "+str([l._pos(),g.face])):return
		if j==0:
			await shot58("echo",0)
			await restore53()
			if not ok(T58.read(g.saga.witness)==17 and not g.saga.ready(),"first whisper retained"):return
	await venue("witness34")
	await shot58("voice",0)
	await press53("repeat")

func wax58():
	await press53("wax")
	await press53("read")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"reversed text"):return
	await press53("reverse")
	await press53("read")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","misaligned"):return
	await shot58("wax",1)
	for i in T58.curb(g.saga):await press53("slip")
	await restore53()
	if not ok(T58.read(g.saga.witness)==80+T58.curb(g.saga),"rubbing held"):return
	await venue("witness34")
	for i in T58.cipher(g.saga)-1:await press53("press")
	await shot58("stamp",1)
	await press53("read")

func road58(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.region==15 and l.kind=="city" and g.page=="" and g.saga.active and g.saga.current()==58,"dark lands"):return
	var guard:=T58.shield(g.saga)
	await step58(side)
	if not failed.is_empty():return
	if not ok(T58.shield(g.saga)==guard,"057 survived"):return
	await venue("temple")
	if not ok(l.saga_site()=="witness34" and l.sites.witness34.case_id==232 and not g.saga.ready() and l.sites.witness34.node.has_node("Ruata"),"priestess in view"):return
	await shot58("ruata",side)
	await venue("witness34")
	if side:await wax58()
	else:await hear58()
	if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.witness.history[232][2]==side and g.saga.encounter()[0]=="vow" and g.saga.paid==58,"decision not made by investigation"):return
	await shot58("choice",side)
	await restore53()
	if not ok(g.saga.witness.history[232][2]==side and g.saga.decision==1-side and g.saga.ready() and not g.saga.receipt,"both records separate"):return
	await menu_action("guide_saga")
	var silver:int=g.town.data.silver
	await press("saga_pick"+str(side))
	if not ok(g.saga.paid==59 and g.saga.receipt and g.saga.traces.get(58)==1-side and g.saga.answers[58]==side and g.saga.witness.history[232][2]==side and g.town.data.silver==silver+g.saga.silver(58),"only one payment"):return
	await press("saga_next")
	await press("saga_close")
	await restore53()
	if not ok(g.saga.current()==59 and not g.saga.receipt and l.sites.witness34.title==T58.END[side] and g.saga.path(61)[1]==("Лаит" if side else "Руата"),"061 promise"):return
	await venue("exit")
	await venue("exit")
	await road(w.center(15)+l.DOOR,"return15","door15")
	if not failed.is_empty():return
	if not ok(l.sites.landmark.title==T58.TRACE[1-side] and l.root.has_node("Plaza34"),"seal remains"):return
	stones58.append(hash(l.root.get_node("Plaza34").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("landmark")
	await shot58("after",side)
	await press("guide_back")
	await venue("temple")
	if not ok(l.sites.witness34.result==side and l.sites.witness34.node.has_node("Vow"),"empty place"):return
	shrines58.append(hash(l.sites.witness34.node.get_node("Vow").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await revisit("witness34")
	await shot58("temple",side)
	await venue("exit")
	ok(g.saga.paid==59 and g.town.data.silver==silver+g.saga.silver(58) and g.saga.current()==59 and l.kind=="city" and g.page=="","return to door")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("THRONE34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await depart58(side)
		await road58(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(photos58==16 and shrines58[0]!=shrines58[1] and stones58[0]!=stones58[1],"different vows and rings")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen captures")
	print("THRONE34 ",count," checks ",indoor_loads," restores ",length_m," m ",taps," taps ",hands58," drags ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
