extends "agate34.gd"

const Coat=preload("res://saga/mantle34.gd")
var plates:=0
var reloads:=0
var racks:=[]
var futures:=[]

func photo66(_label:String,_side:int):pass

func photograph67(label:String,side:int):
	if not failed.is_empty():return
	plates+=1
	await take("memory-lun-coat-"+label+str(side))

func portable67():
	if not failed.is_empty():return
	var store_data:=ConfigFile.new()
	var prior:Array=[g.saga.witness.progress.duplicate(),g.saga.witness.history.duplicate(true),g.saga.traces.duplicate(),g.saga.decision,g.saga.paid]
	if not ok(store_data.load(save)==OK,"cloak saved"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(store_data)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable cloak"):return
	await reload_local()
	if not ok(prior==[g.saga.witness.progress,g.saga.witness.history,g.saga.traces,g.saga.decision,g.saga.paid],"same work and decision"):return
	reloads+=1

func opening67(side:int):
	save="user://coat34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in 67:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=67
	g.saga.field.choice[66]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	var from:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(w.pos()==from,"journal stays on the map"):return
	await road(Vector2(1,77),"south")
	await road(Vector2(10,190),"sands")
	await road(w.center(7)+l.DOOR,"frontier","door7")
	if not ok(l.region==7 and l.kind=="city" and l.visitor=="Оксана","Frontier on foot"):return

func see_oksana(side:int):
	if side:
		await venue("guard1")
		if not ok(g.saga.accounts.evidence.has(67),"heard watch at the post"):return
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(67)==side,"heard Oksana"):return
	await press("saga_close")

func route67(side:int):
	await opening67(side)
	if side:await see_oksana(side)
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("house")
	if not ok(l.saga_site()=="witness34" and not g.saga.ready(),"no credit for entering "+str([l.saga_site(),g.saga.ready(),g.saga.goal(),g.saga.witness.venue(g.saga),l.sites.keys()])):return
	await photograph67("rack",side)
	await venue("witness34")
	await press("saga_sign_fold" if side==0 else "saga_sign_hem")
	await press("saga_sign_list")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","cannot tear out the list"):return
	if side:
		await press("saga_sign_2")
		if not ok(Coat.at(g.saga.witness)==Coat.HEM,"middle still held"):return
		await press("saga_sign_4")
	else:await press("saga_sign_top")
	await photograph67("seam",side)
	await portable67()
	await venue("witness34")
	if side:
		for index in [0,3,1,2]:await press("saga_sign_"+str(index))
	else:
		var turns:=Coat.pattern(g.saga)^2
		if turns&1:await press("saga_sign_left")
		if turns&2:await press("saga_sign_top")
	await press("saga_sign_list")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Coat.CASE)==[7,"house",side],"list free"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	if not side:await see_oksana(side)
	await portable67()
	await menu_action("guide_saga")
	var coins:int=g.town.data.silver
	await press("saga_pick"+str(side))
	if not ok(g.saga.paid==68 and g.saga.receipt and g.saga.traces.get(67)==side and g.town.data.silver==coins+g.saga.silver(67),"single payout"):return
	await press("saga_next")
	await press("saga_close")
	await venue("house")
	await revisit("witness34")
	if not ok(g.saga.current()==68 and l.sites.witness34.result==side and g.notice==Coat.return_line(g.saga,side),"return to altered house"):return
	racks.append(hash(l.sites.witness34.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	futures.append(g.saga.echo(68))
	await photograph67("return",side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route67(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(racks.size()==2 and racks[0]!=racks[1] and futures[0]!=futures[1] and reloads==4,"both world results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==6,"six frames")
	print("COAT34 ",count," checks ",reloads," restores ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
