extends "blade34.gd"
# The short start prepares only prior history. Travel, tavern, combat,
# rescue, final reasoning and return visits go through touch input.
const M63=preload("res://saga/satchel34.gd")
var sheets63:=0
var transfers63:=0
var bags63:=[]
var signs63:=[]
var echoes64:=[]

func photo62(_label:String,_side:int):pass
func photo63(label:String,side:int):
	if not failed.is_empty():return
	sheets63+=1
	await take("memory-lun-satchel-"+label+"-"+str(side))

func transfer63():
	if not failed.is_empty():return
	var k:String=l.kind
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	g.saga.field.satchel.write(before)
	var field63:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.decision,g.saga.paid,g.saga.count]
	var ledger:Dictionary=g.saga.witness.progress.duplicate()
	var entries:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk 63"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable imprint"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.satchel.write(after)
	if not ok(l.active and l.region==0 and l.kind==k and p.distance_to(l._pos())<.5 and g.muted,"same district and hero"):return
	if not ok(before.get_value("saga","satchel63")==after.get_value("saga","satchel63") and ledger==g.saga.witness.progress and entries==g.saga.witness.history,"books and inn board preserved"):return
	if not ok(field63==[g.saga.field.choice,g.saga.traces,g.saga.decision,g.saga.paid,g.saga.count],"transfer preserved chapter progress"):return
	transfers63+=1

func before63(side:int):
	if OS.get_environment("SATCHEL34_LONG")=="1":
		await route62(side)
		if not failed.is_empty():return
		await venue("exit")
		await road(Vector2(-122,-165),"headland")
		await road(Vector2(-24,-130),"bend")
		await road(Vector2(-24,24),"edge")
		await road(w.center(0)+l.DOOR,"home","door0")
		await menu_action("guide_saga")
		await hit("begin")
		return
	save="user://satchel_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 63:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=63
	for completed in [5,6,25,61,62]:
		if g.saga.field.PLACES.has(completed):g.saga.field.choice[completed]=side
	g.saga.traces[62]=1-side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	if not g.muted:await press("sound")
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")

func board63(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==0 and g.saga.current()==63 and l.saga_site()=="dungeon","old town"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("inn")
	await venue(ITEM)
	if not ok(l.sites[ITEM].case_id==253 and g.page=="saga","wanted poster"):return
	await press("saga_sign_left" if side else "saga_sign_right")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"protect the letter"):return
	await press("saga_sign_right" if side else "saga_sign_left")
	await photo63("offer",side)
	await transfer63()
	await venue(ITEM)
	await press("saga_sign_0")
	if not ok(g.saga.witness.progress.get(253,0)==1 and g.saga.witness.notice!="","wrong currency"):return
	await press("saga_sign_2" if side else "saga_sign_1")
	await press("saga_sign_hide" if side else "saga_sign_keep")
	if not ok(g.saga.witness.progress.get(253,0)==2 and not g.saga.ready() and g.saga.witness.notice!="","memory of the blade"):return
	await press("saga_sign_keep" if side else "saga_sign_hide")
	if not ok(g.saga.tracing and g.saga.ready(),"notice withdrawn"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.level==0 and l.saga_site()==M63.BUNDLE and not g.saga.ready() and g.saga.decision==side,"optional trace retained"):return
	if g.saga.field.choice.has(5) and not ok(l.root.has_node(M63.OLD) and not l.root.get_node("grym34_master").visible,"old grym memory, not a second grym"):return

func rub63(direction:int,cancel:=false):
	if not failed.is_empty():return
	await process_frame
	var center:Vector2=g.saga.field.satchel.sole
	var thumb:=InputEventScreenTouch.new()
	thumb.index=9
	thumb.position=center-Vector2(direction*61,0)
	thumb.pressed=true
	g.hud._input(thumb)
	if not ok(g.saga.plaza.pointer==9,"rubbing contact"):return
	var motion:=InputEventScreenDrag.new()
	motion.index=9
	motion.position=center+Vector2(direction*58,0)
	g.hud._input(motion)
	await process_frame
	thumb.position=motion.position
	thumb.canceled=cancel
	thumb.pressed=false
	g.hud._input(thumb)
	await process_frame
	ok(g.saga.plaza.pointer==-20,"released paper")

func follow63(side:int):
	if not failed.is_empty():return
	await inside_walk(M63.BUNDLE)
	await hit("rescue" if not side else "trail")
	await menu_action("guide_saga")
	await hit("return")
	if not ok(l.saga_site()==M63.BUNDLE and not l.sites.has(M63.TORCH) and not l.sites.has(M63.PRESS),"clear discarded path"):return
	await inside_walk(M63.BUNDLE)
	await hit("trail" if not side else "rescue")
	for step in 2:
		if not failed.is_empty():return
		var target:String=l.saga_site()
		if not ok(target in [M63.TORCH,M63.PRESS] and l.valid(l.sites[target].pos,.37),"reachable evidence"):return
		await inside_walk(target)
		if side==0:
			var heel:bool=(step!=0)!=(g.saga.field.choice.get(5)==1)
			await hit("heel" if not heel else "toe")
			await hit("dust")
			if not ok(g.saga.field.note!="" and g.saga.field.satchel.rub==0,"misprint"):return
			if step==0:
				await hit("heel" if heel else "toe")
				await transfer63()
				await inside_walk(target)
				await photo63("print0",side)
				await hit("dust")
			else:
				var direction:=1 if heel else -1
				await rub63(direction,true)
				if not ok(g.saga.field.satchel.rub==0 and g.page=="saga","cancelled stroke"):return
				await rub63(-direction)
				if not ok(g.saga.field.note!="" and g.page=="saga","nails tear the page"):return
				await photo63("print1",side)
				await rub63(direction)
		else:
			await hit("book")
			if not ok(l.root.has_node(M63.WEIGHT) and l.saga_site()==M63.BUNDLE and not l.sites.has(target),"one notebook only"):return
			if step==0:await transfer63()
			if not ok(l.root.has_node(M63.WEIGHT) and g.saga.field.satchel.cargo!=0,"physical notebook back"):return
			await photo63("carrying"+str(step),side)
			await inside_walk(M63.BUNDLE)
			var keep:bool=g.saga.field.choice.get(6,g.saga.answers[6])==1
			await hit("hood" if keep else "lining")
			if not ok(g.saga.field.note!="" and l.root.has_node(M63.WEIGHT),"open seam cannot hold books"):return
			await hit("lining" if keep else "hood")
			if not ok(not l.root.has_node(M63.WEIGHT),"book packed"):return
	if not ok(g.saga.field.satchel.collected==3 and l.saga_site()==M63.DOOR and l.root.has_node(M63.MASTER) and not g.saga.ready(),"hidden door and teacher"):return
	await transfer63()
	await inside_walk(M63.DOOR)
	await photo63("master",side)
	await hit("call")
	if not ok(g.saga.ready() and g.saga.paid==63 and not g.saga.receipt and g.saga.field.choice.get(63)==side,"still need to identify the tracks"):return
	await press("saga_pick0")
	if not ok(g.saga.paid==63 and g.saga.message!="","wrong tracks"):return
	await transfer63()
	await menu_action("guide_saga")
	var cost:int=g.town.data.silver
	await press("saga_pick1")
	if not ok(g.saga.receipt and g.saga.paid==64 and g.saga.traces.get(63)==side and g.saga.answers[63]==-1 and g.saga.witness.history.get(253)==[0,"inn",side] and g.town.data.silver==cost+g.saga.silver(63),"find the door once"):return
	await press("saga_next")
	await press("saga_close")

func after63(side:int):
	if not failed.is_empty():return
	await inside_walk("exit")
	await venue("dungeon")
	await transfer63()
	await revisit(M63.BUNDLE)
	if not ok(g.notice==g.saga.field.result(63)[1] and g.saga.current()==64 and g.saga.goal()==["meet",4],"old room and next quest"):return
	bags63.append(hash(l.root.get_node(M63.BUNDLE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	echoes64.append(g.saga.echo(64))
	await photo63("binding",side)
	await inside_walk("exit")
	await venue("inn")
	await revisit(ITEM)
	if not ok(g.notice==M63.LATER[side] and g.saga.paid==64,"poster's consequence"):return
	signs63.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await photo63("tavern",side)

func route63(side:int):
	await before63(side)
	await board63(side)
	await follow63(side)
	await after63(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("SATCHEL34_SHOTS")
	for side in 2:
		await route63(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("SATCHEL34 bags ",bags63," notices ",signs63," ",echoes64)
		ok(sheets63==12 and transfers63==10 and bags63[0]!=bags63[1] and signs63[0]!=signs63[1] and echoes64[0]!=echoes64[1],"two promises and two letters")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve frames")
	print("SATCHEL34 ",count," checks ",transfers63," transfers ",local_steps," steps ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
