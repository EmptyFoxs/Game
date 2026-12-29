extends "assay34.gd"
var transfers52:=0

var marks52:=[]
var notes53:=[]
var scenes52:=0

func snap51(_label:String,_side:int):pass

func still52(label:String,side:int):
	if not failed.is_empty():return
	scenes52+=1
	await take("memory-lun-durin-"+label+"-"+str(side))

func preserve52():
	if not failed.is_empty():return
	var k:String=l.kind
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	g.saga.field.assay.write(before)
	var ledger:Dictionary=g.saga.witness.progress.duplicate()
	var entries:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk 52"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable imprint"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.assay.write(after)
	if not ok(l.active and l.region==17 and l.kind==k and p.distance_to(l._pos())<.5 and g.muted,"same district and hero"):return
	if not ok(before.get_value("saga","assay34")==after.get_value("saga","assay34") and ledger==g.saga.witness.progress and entries==g.saga.witness.history,"imprint preserved"):return
	transfers52+=1

func depart52(side:int):
	if OS.get_environment("DURIN34_LONG")=="1":
		await route51(side)
		if not failed.is_empty():return
		await road(w.center(12)+Vector2(25,19),"crossing")
		await road(Vector2(-345,-194),"east passage")
		await road(Vector2(-341,-162),"behind the outpost")
		await road(Vector2(-24,-130),"north turn")
		await road(Vector2(256,-147),"land")
		await road(w.center(17)+Vector2(-12,11),"basin")
		await road(w.center(17)+l.DOOR,"tower","door17")
		return
	save="user://durin_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class"+str(side*2),"next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 52:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=52
	g.saga.traces[51]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	await road(Vector2(79,-58),"turn")
	await road(Vector2(256,-147),"east")
	await road(w.center(17)+Vector2(-12,11),"basin")
	await road(w.center(17)+l.DOOR,"tower","door17")

func evidence52(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(g.saga.tracing and not g.saga.ready() and l.visitor=="Дурин","ask the smith in the square"):return
	if side:
		await venue(g.saga.accounts.witness(52))
		await still52("witness",side)
		await press("life_back")
	await venue("companion")
	await still52("bench",side)
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.accounts.told.get(52)==side,"hear the truth"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	if not side:await still52("oath",side)

func work52(side:int):
	if not failed.is_empty():return
	var item:="witness34"
	var w52=g.saga.witness
	if side:await evidence52(side)
	await venue("forge")
	if not ok(l.saga_site()==item and l.sites[item].case_id==208,"forge on foot"):return
	await venue(item)
	await still52("forge",side)
	await press("saga_sign_hammer" if side else "saga_sign_press")
	await press("saga_sign_again")
	await press("saga_sign_press" if side else "saga_sign_hammer")
	await press("saga_sign_stamp")
	if not ok(not g.saga.ready() and w52.notice!="","no early signature"):return
	if side:
		await press("saga_sign_cw")
		if not ok(g.saga.witness.Durin.stage(w52)==96,"bad direction rejected"):return
		await press("saga_sign_ccw")
	else:
		await press("saga_sign_seal")
		if not ok(g.saga.witness.Durin.stage(w52)==32,"sixth untouched"):return
		await press("saga_sign_2")
		await press("saga_sign_2")
		if not ok(g.saga.witness.Durin.stage(w52)==36,"no double work"):return
	await still52("tool",side)
	await preserve52()
	if not side:
		await venue("exit")
		await evidence52(side)
		await venue("forge")
	await venue(item)
	if side:
		for key in ["cw","ccw","cw","ccw"]:await press("saga_sign_"+key)
	else:
		for key in ["3","1","0","4"]:await press("saga_sign_"+key)
	if not ok((g.saga.witness.Durin.stage(g.saga.witness)&31)==31 and g.saga.paid==52,"ten plates"):return
	await preserve52()
	await venue(item)
	var before:int=g.town.data.silver
	await press("saga_sign_stamp")
	if not ok(g.saga.receipt and g.saga.traces.get(52)==1-side and g.saga.paid==53 and g.saga.witness.history.get(208)==[17,"forge",side] and g.town.data.silver==before+g.saga.silver(52),"independent testimony and reward"):return
	await still52("receipt",side)
	await press("saga_next")
	await press("saga_close")
	await preserve52()
	if not ok(g.saga.witness.history.get(208)==[17,"forge",side] and g.saga.field.doc.rolled(g.saga)==bool(side),"Doc recognises the technique after DR34"):return
	await revisit(item)
	if not ok(g.notice==g.saga.witness.Durin.STORY[side] and g.town.data.silver==before+g.saga.silver(52),"one payment and an honest trade"):return
	marks52.append(hash(l.sites[item].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	notes53.append(g.saga.echo(53))
	await still52("after",side)
	await venue("exit")
	ok(l.kind=="city" and g.saga.current()==53 and g.saga.paid==53,"next cellar")

func road52(side:int):
	await work52(side)

func ledger52():
	var w52=preload("res://saga/witness34.gd").new()
	var fake:=ConfigFile.new()
	for side in 2:
		var proof:=[17,"forge",side]
		fake.set_value("saga","ledger34",{208:proof})
		w52.read_save(fake)
		if not ok(w52.history.get(208)==proof,"Durin signed ingot"):return
	for entry in [[16,"forge",0],[17,"temple",1],[17,"forge",2],[],null]:
		fake.set_value("saga","ledger34",{208:entry,229:[17,"forge",0]})
		w52.read_save(fake)
		if not ok(not w52.history.has(208) and w52.history.get(229)==[17,"forge",0],"reject false forge only"):return

func go():
	ledger52()
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("DURIN34_SHOTS")
	for side in 2:
		if not failed.is_empty():break
		await depart52(side)
		await road52(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(marks52.size()==2 and marks52[0]!=marks52[1] and notes53[0]!=notes53[1],"different tools and future")
		ok(scenes52==12 and transfers52==6,"all stops")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve views")
	print("DURIN34 ",count," checks ",transfers52," DR34 ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
