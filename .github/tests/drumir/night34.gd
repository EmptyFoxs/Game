extends "drop34.gd"

# Earlier answers are fixtures. Every gate from the initial spawn, street,
# building, worker and object in the two districts uses normal touch input.
const Case=preload("res://saga/night34.gd")
var proofs:=0
var stops:=0
var homes:=[]
var ways:=[]
var pictures:=0
var from_cats:=OS.get_environment("NIGHT34_LONG")=="1"

func still31(_label:String,_side:int):pass

func on_foot(side:int):
	long31=true
	await route31(side)
	if not failed.is_empty():return
	var p:Vector2=w.loc
	await venue("exit")
	if not ok(w.active and w.pos().distance_to(p)<.04,"same gate from the clock"):return
	await road(Vector2(56,21),"eastbound")
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"turn")
	await road(Vector2(-122,-165),"headland")
	await road(w.center(16)+l.DOOR,"gate","door16")
	if not ok(g.saga.current()==32 and g.saga.field.choice.get(31)==side and l.region==16 and g.muted,"Ruata expects group"):return
	if not side:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")


func take(label:String):
	if not label.begins_with("memory-night-"):return
	pictures+=1
	await super.take(label)

func frame34(place:String,side:int):
	await take("memory-night-"+place+str(side))

func new_book(n:int,side:int,region:int):
	save="user://night34_%d_%d_%d.cfg"%[n,side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in n:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=n
	g.saga.field.choice[18]=side
	if n==35:g.saga.field.choice[34]=side
	g.saga._prepare()
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	if region==16:
		await road(Vector2(-24,24),"edge")
		await road(Vector2(-24,-130),"turn")
		await road(Vector2(-122,-165),"headland")
	else:await road(Vector2(56,21),"east")
	await road(w.center(region)+l.DOOR,"gate","door"+str(region))
	if not ok(l.active and l.kind=="city" and l.region==region,"gate "+str(region)):return
	await menu_action("guide_saga")
	await press("saga_play")
	if side==0:await press("saga_trace")
	await press("saga_close")

func test_titles():
	var r=g.saga.reader
	var f:Font=g.hud.TITLE
	var start:float=g.hud.size.x*.5-640+r.HEADING_X
	var span:float=r.HEADING_WIDTH*.5
	var small:=44
	for i in g.saga.TOTAL:
		var title:String=g.saga.BOOK.CHAPTERS[i][0]
		var px:=44
		while px>14 and f.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>span*2.:px-=1
		small=mini(px,small)
		if not ok(f.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=span*2.,"heading "+str(i)):return
	ok(g.hud.zones.saga_shelf.end.x+8<=start-span and start+span+8<=g.hud.zones.links27_open.position.x,"book buttons clear all titles")
	print("NIGHT34 headings 270 minimum font ",small)

func find_item(room:String,key:int):
	await venue(room)
	if not ok(l.sites.has(ITEM) and not g.saga.ready() and l.sites[ITEM].case_id==key and not l.near(ITEM),"no credit at "+room):return
	await venue(ITEM)
	ok(g.saga.witness.here(g.saga) and not g.saga.ready(),"right bench")

func port(k:int):
	if not failed.is_empty():return
	var prev:int=g.saga.witness.progress[k]
	await reload_local()
	if not ok(g.saga.witness.progress.get(k)==prev and l.near(ITEM),"resume work "+str(k)):return
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"read DR34 source"):return
	var codec=g.profiles.transfer
	var cp=codec.decode(codec.encode(cfg))
	if not ok(cp!=null and cp.get_value("saga","work34",{}).get(k)==prev,"portable work "+str(k)):return
	proofs+=1
	await venue(ITEM)

func sign34(cmd:String):await press("saga_sign_"+cmd)

func plate(side:int):
	await find_item("temple",129)
	await sign34("1")
	await sign34("lift")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","reject wrong plate"):return
	await frame34("temple",side)
	await port(129)
	await sign34("1")
	var both_doors:bool=g.saga.field.choice.get(18,-1)==0
	if side==0:await sign34("0" if both_doors else "2")
	elif not ok(Case.read(g.saga.witness,g.saga,129)==(1 if both_doors else 4),"witness reveals upper mark"):return
	await sign34("5" if both_doors else "4")
	await sign34("lift")
	if not ok(g.saga.tracing and g.saga.ready(),"rubbing complete"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")

func audience(side:int):
	if side:
		await venue("companion")
		await press("talk34_ask")
		for i in 900:
			if g.page!="":break
			var before:Vector2=l._pos()
			g.step(1./60.)
			local_steps+=1
			if not ok(before.distance_to(l._pos())<.5,"footsteps"):return
		if not ok(g.page=="life" and g.saga.accounts.evidence.has(32),"key keeper"):return
		await press("life_back")
	await venue("companion")
	await frame34("ruata",side)
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(32)==side,"terms"):return
	if side:
		await press("saga_trace")
		await press("saga_close")

func part32(side:int):
	if from_cats:await on_foot(side)
	else:await new_book(32,side,16)
	if not failed.is_empty():return
	if side==0:await plate(side)
	await audience(side)
	if side:
		await plate(side)
		await menu_action("guide_saga")
	if not ok(g.saga.ready() and g.saga.decision==side,"promise stays"):return
	test_titles()
	await frame34("terms",side)
	var spot:Vector2=l._pos()
	var money:int=g.town.data.silver
	await press("saga_pick"+str(1-side))
	if not ok(l._pos()==spot and g.town.data.silver==money+g.saga.silver(32),"one award on the spot"):return
	await press("saga_next")
	await reload_local()
	if not ok(g.saga.current()==33 and g.saga.traces.get(32)==side and g.saga.answers[32]==1-side and g.saga.accounts.told.get(32)==side,"independent outcomes"):return
	await venue("temple")
	await revisit(ITEM)
	if not ok(l.sites[ITEM].result==side,"debt crossed off"):return
	homes.append(l.sites[ITEM].title)
	await frame34("record",side)

func market(side:int):
	await find_item("market",141)
	await sign34("match")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","wrong face"):return
	await sign34("flip")
	await sign34("turn")
	await frame34("rim",side)
	await port(141)
	for j in (2 if side==0 else 4):await sign34("turn")
	await sign34("match")
	if not ok(g.saga.ready() and g.saga.tracing,"true die"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")

func part35(side:int):
	await new_book(35,side,28)
	await cashier35(side)

func cashier35(side:int):
	if not failed.is_empty():return
	if not side:await market(side)
	await find_item("castle",140)
	await sign34("pay")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","do not pay twice"):return
	await frame34("coins",side)
	await sign34("20" if not side else "02")
	await port(140)
	if side:
		await press("saga_trace")
		await press("saga_close")
		await venue("exit")
		await market(side)
		await find_item("castle",140)
		if not ok(Case.amounts(Case.read(g.saga.witness,g.saga,140))==[6,4,4],"coin move survives detour"):return
	else:await sign34("02")
	await sign34("12")
	if not ok(Case.amounts(Case.read(g.saga.witness,g.saga,140))==[6,3,5],"shares"):return
	await frame34("shares",side)
	var money:int=g.town.data.silver
	var spot:Vector2=l._pos()
	await sign34("pay")
	if not ok(l._pos()==spot and g.town.data.silver==money+g.saga.silver(35),"one payment in place"):return
	if not ok(g.saga.receipt and g.saga.paid==36 and g.saga.traces.get(35)==side,"payment"):return
	await press("saga_next")
	await reload_local()
	if not ok(g.saga.current()==36 and g.saga.witness.history[140][2]==side and g.saga.witness.history[141][2]==side,"return to cashier"):return
	ways.append(g.saga.echo(36))
	await revisit(ITEM)
	await frame34("purses",side)
	await venue("exit")
	await venue("market")
	await revisit(ITEM)
	await frame34("shop",side)
	stops+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		for n in [32,35]:
			if n==32:await part32(side)
			else:await part35(side)
			await retire()
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
			if not failed.is_empty():break
		if not failed.is_empty():break
	if failed.is_empty():
		if from_cats:ok(imports31==6 and echoes31[0]!=echoes31[1],"clock handover")
		ok(homes[0]!=homes[1] and ways[0]!=ways[1] and stops==2 and proofs==6,"both outcomes and DR34")
		ok(pictures==18,"all views")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==18,"all frames")
	print("NIGHT34 ",count," checks ",length_m," m ",taps," taps ",indoor_loads," restarts ",proofs," DR34 ",pictures," views ",snapshots," frames ",homes," ",ways," failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
