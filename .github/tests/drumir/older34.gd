extends "chain34.gd"

# Use the same real 021 release and footprints twice. Start with the first
# 21 entries paid. Between there and 023 use only taps and the touch stick.
const O=preload("res://saga/older34.gd")
var city_echo:=[]
var paths:=0
var attempts:=0

func take(label:String):
	if label.begins_with("older-"):await super.take(label)
	else:await process_frame

func tap22(key:String):
	if not failed.is_empty():return
	await process_frame
	var id:="saga_field_"+key
	if not ok(g.hud.zones.has(id),"missing "+id+" "+str(g.hud.zones.keys())):return
	var r:Rect2=g.hud.zones[id]
	if not ok(r.size.y>=62.,"small "+id):return
	for k in g.hud.zones:
		if k!=id:ok(not r.intersects(g.hud.zones[k]),"overlap "+id+" "+k)
	await press(id)

func journal():
	if not failed.is_empty():return
	await press("guide_open")
	for n in 6:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_saga")

func resume22(shelve:=false):
	if not failed.is_empty():return
	var o=g.saga.field.older
	var phase:=[o.phase,o.stride,o.clues]
	var target:String=l.saga_site()
	var paid:int=g.saga.paid
	if shelve:
		if g.page=="":await journal()
		for k in ["saga_shelf","saga_pause","saga_close"]:await press(k)
		if not ok(not g.saga.active and not l.sites.has(target),"work withdrawn"):return
	elif g.page=="saga":await press("saga_close")
	var room:String=l.kind
	var position:Vector2=l._pos()
	var origin:String=l.origin
	var money:int=g.town.data.silver
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	if not ok(l.active and l.region==0 and l.kind==room and l.origin==origin and l._pos().distance_to(position)<.05 and g.town.data.silver==money,"saved counter and purse"):return
	restored+=1
	if shelve:
		await journal()
		await press("saga_play")
		await tap22("resume")
	var r=g.saga.field.older
	ok(g.saga.active and g.saga.paid==paid and [r.phase,r.stride,r.clues]==phase and l.saga_site()==target,"same task after restart")
	ok(g.saga.traces.get(21)==side,"prior clue intact")

func approach(key:String):
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and l.sites.has(key),"local guide "+key+" got "+l.saga_site()):return
	var p:Vector2=l.sites[key].pos
	if not ok(l.valid(p,.36),"walkable "+key+" "+str(p)+" from "+str(l._pos())):return
	if key.begins_with("older34_"):
		var mesh:Mesh=l.root.get_node(key).mesh
		ok(mesh.get_surface_count()==1 and mesh.surface_get_array_index_len(0)<4500,"single draw")
	paths+=1
	await venue(key)

func from_bastion():
	await story(side)
	if not failed.is_empty():return
	await road(Vector2(-88,-119),"road")
	await road(w.center(0)+l.DOOR,"town","door0")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==0 and g.saga.current()==22 and g.saga.paid==22,"arrive on foot"):return
	await journal()
	await tap22("begin")
	await journal()
	if not ok(l.saga_site()=="market" and g.saga.field.playing(g.saga),"market is the target"):return
	await tap22("resume")
	if not failed.is_empty():return
	await venue("market")
	if not ok(not g.saga.ready() and g.saga.field.older.phase==O.WEIGH and l.saga_site()=="witness34","plain room is not enough"):return
	await approach("witness34")
	if not failed.is_empty():return
	await press("saga_sign_4")
	await press("saga_sign_test")
	if not ok(g.saga.witness.notice!="" and not g.saga.witness.history.has(88),"reject short weight"):return
	await take("older-scales")
	await resume22()
	await venue("witness34")
	if not failed.is_empty():return
	if not ok(g.saga.witness.phase(g.saga)==4,"weight kept"):return
	await press("saga_sign_2")
	await press("saga_sign_test")
	if not ok(not g.saga.ready() and g.saga.witness.history.get(88)==[0,"market",0] and g.saga.field.older.phase==O.NAME,"weighed not paid"):return
	await tap22("shadow")
	if not ok(g.saga.field.note!="" and not l.root.has_node("older34_cast_Гумунгус"),"no bear for Kloop"):return
	await tap22("name")
	await take("older-name")
	await resume22(true)
	if not failed.is_empty():return
	if not ok(l.root.has_node("older34_cast_Гумунгус") and l.root.has_node("older34_cast_Лаит"),"both came back"):return
	await take("older-bear")
	await venue("witness34")
	await tap22("follow")
	if not ok(l.saga_site()=="exit" and not l.sites.has("witness34"),"clear counter"):return
	await venue("exit")
	if not ok(l.visitor=="Эрик" and l.saga_site()=="companion","Erik in person"):return
	await approach("companion")
	await take("older-erik")
	await tap22("seek" if side else "listen")
	ok(g.saga.field.older.phase==(O.TRAIL if side else O.VOICE) and not g.saga.receipt,"same market, new path")

func voice():
	await venue("temple")
	for j in 2:
		if not failed.is_empty():return
		if not ok(g.saga.field.older.stride==j and l.root.has_node("older34_cast_Гумунгус"),"bear waiting"):return
		await take("older-mat"+str(j))
		await approach(O.MAT)
		await tap22("soft" if j else "loud")
		if not ok(g.saga.field.older.stride==j and g.saga.field.note!="","bad volume"):return
		attempts+=1
		await take("older-volume"+str(j))
		await tap22("loud" if j else "soft")
		if j==0:await resume22(true)
	await approach(O.MAT)
	if not failed.is_empty():return
	if not ok(l.root.get_node("older34_cast_Гумунгус").position.x<0,"crossed the mat"):return
	await tap22("quiet")

func inquiry():
	# The guide favours the forge for this profile. Deliberately visit the
	# inn first. The evidence is a set, not a corridor of scripted exits.
	if not ok(l.saga_site()=="forge","infernal metal remembered"):return
	for j in 2:
		await venue("forge" if j else "inn")
		await take("older-clue"+str(j))
		await approach(O.PIPE if j else O.RIBBON)
		if not failed.is_empty():return
		await tap22("single" if j else "silk")
		if not ok(g.saga.field.older.clues==j and g.saga.field.note!="","no false clue"):return
		attempts+=1
		await take("older-thread"+str(j))
		await tap22("pair" if j else "wool")
		if j==0:await resume22()
		await venue("exit")
	if not ok(l.saga_site()=="market" and g.saga.field.older.clues==3,"two clues"):return
	await venue("market")
	await resume22(true)
	await approach(O.CLAIM)
	await tap22("smith")
	if not ok(not g.saga.receipt and g.saga.field.note!="","both clues needed"):return
	await tap22("handler")

func closing():
	if not failed.is_empty():return
	if not ok(g.saga.receipt and g.saga.awarded and g.saga.paid==23 and g.saga.answers[22]==-1 and g.saga.traces.get(22)==side and g.saga.field.choice.get(22)==side,"one chapter"):return
	if not ok(g.saga.witness.history.get(88)==[0,"market",side] and g.saga.field.result(22)[0]==O.TITLES[side],"signed ledger"):return
	await take("older-signed")
	await press("saga_next")
	await resume22()
	if not failed.is_empty():return
	if not ok(g.saga.current()==23 and g.saga.echo(23)!="" and g.saga.field.choice.get(22)==side,"entry 023 remembers"):return
	city_echo.append(g.saga.echo(23))
	await venue("exit")
	await venue("inn" if side else "temple")
	if not ok(l.sites.has(O.TOKEN) and l.sites[O.TOKEN].title==O.TITLES[side],"kept in room"):return
	var before:int=g.town.data.silver
	await press("guide_open")
	for n in 5:
		if g.hud.zones.has("guide_walk:"+O.TOKEN):break
		await press("guide_next")
	await press("guide_walk:"+O.TOKEN)
	for j in 720:
		if l.trail.is_empty() and l.target=="":break
		room_frame()
	if not ok(l.near(O.TOKEN) and g.notice==O.LORE[side] and g.saga.paid==23 and g.town.data.silver==before,"remember, no repeat loot"):return
	await take("older-keepsake")
	await venue("exit")
	await venue("market")
	ok(l.sites.has("witness34") and l.sites.witness34.result==side,"scale after return")
	await venue("exit")
	if not ok(l.visitor=="Таали","next visitor"):return
	await venue("companion")
	ok(g.saga.ready() and g.saga.current()==23 and g.saga.paid==23,"next audience only")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for n in 2:
		side=n
		await from_bastion()
		if failed.is_empty():
			if side:await inquiry()
			else:await voice()
		await closing()
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(city_echo.size()==2 and city_echo[0]!=city_echo[1],"different souvenirs")
		ok(paths==10 and attempts==4 and views==20,"both routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==views,"all shots")
	print("OLDER34 ",count," checks ",inside_m," m dungeon ",length_m," m outside ",local_steps," steps ",taps," taps ",restored," loads ",paths," markers ",views," views ",snapshots," screenshots ",failed)
	quit(int(not failed.is_empty()))
