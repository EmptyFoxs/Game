extends "keep34.gd"
func picture48(_what:String,_side:int):pass

func depart_50(side:int):
	await road48(side)
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	await road(w.center(18)+l.DOOR,"gate","door18")


# Only the older chapters are seeded. Both vows are earned through the
# main HUD. A DR34 round trip carries positions as well as unfinished work.
var views50:=0
var copies50:=0
var outcomes50:=[]
var posts49:=[]
var nests50:=[]
var materials50:=0
var heard49:=[]
func still50(label:String,side:int):
	if not failed.is_empty():return
	views50+=1
	await super.take("memory-lun-makaria-"+label+"-"+str(side))

func across50():
	if not failed.is_empty():return
	var k:String=l.kind
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	g.saga.field.makaria.write(before)
	var answers:Array=g.saga.answers.duplicate()
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk 50"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable copy"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.makaria.write(after)
	if not ok(l.active and l.region==18 and l.kind==k and p.distance_to(l._pos())<.51 and g.saga.answers==answers and g.muted,"same character in temple"):return
	if not ok(before.get_value("saga","makaria34")==after.get_value("saga","makaria34"),"full vigil saved"):return
	copies50+=1

func start49(side:int):
	save="user://makaria_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 49:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=49
	g.saga.field.choice[46]=side
	g.saga.field.choice[48]=side
	g.saga.traces[46]=side
	g.saga.traces[48]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	await road(Vector2(79,-58),"turn")
	await road(Vector2(254,-136),"east")
	await road(w.center(18)+l.DOOR,"gate","door18")

func witness49(side:int):
	if not failed.is_empty():return
	if not ok(l.sites.has("lun34_altar")==g.saga.field.choice.has(46) and l.saga_site()=="companion" and l.visitor=="Макария","altar still there"):return
	await venue("citizen1")
	await press("life_back")
	await venue("companion")
	await press("talk34_read")
	if not ok(g.saga.field.makaria.stage==1 and not g.saga.ready() and g.saga.accounts.told.has(49),"listen to recruits"):return
	await still50("witness",side)
	await hit("list" if side else "voters")
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(not l.sites.has("mak34_porch") and l.saga_site()=="landmark","side story takes priority"):return
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	for i in [2,0,1]:await press("saga_plaza_"+str(i))
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.paid==49,"hand at the nest"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await across50()
	if not failed.is_empty():return
	if not ok(l.saga_site()=="mak34_porch" and l.sites.has("mak34_watch") and g.saga.decision==side and g.saga.field.choice.get(48)==side,"returned to the vigil"):return
	await venue("mak34_porch")
	var silver:int=g.town.data.silver
	if side:
		await hit("midnight")
		if not ok(g.saga.field.note!="" and g.saga.field.makaria.stage==2,"double booking rejected"):return
		await hit("dusk")
	else:
		await hit("all")
		if not ok(g.saga.field.note!="" and g.saga.field.makaria.stage==2,"no blanket consent"):return
		var second:bool=g.saga.accounts.told.get(49)==1
		await hit("one" if second else "two")
		if not ok(g.saga.field.note!="" and g.saga.field.makaria.stage==2,"check actual marks"):return
		await hit("two" if second else "one")
	await across50()
	if not ok(l.root.has_node("Heirloom49")==(side==0),"six signets"):return
	await still50("shift",side)
	if side:
		await venue("mak34_watch")
		await hit("post")
	else:
		await pace46(Vector2(1.51,4.34))
		await pace46(Vector2(2.14,10.3))
	if not failed.is_empty():return
	if not ok(g.saga.receipt and g.saga.answers[49]==side and g.saga.traces.get(49)==side and g.saga.field.choice.get(49)==side and g.saga.paid==50 and g.town.data.silver==silver+g.saga.silver(49),"first watch paid once"):return
	await press("saga_next")
	await press("saga_close")
	heard49.append(g.saga.echo(50))
	await revisit("mak34_watch")
	if not ok(not l.root.has_node("Heirloom49"),"bowl set down"):return
	await still50("post",side)

func inspect_gate(id:int):
	if w.objs.has(w.focus) and w.objs[w.focus].has("slot") and w.region(w.pos())==18:
		ok(w.chunks.has(w.cell(w.objs[w.focus].pos)) and w.region(w.objs[w.focus].pos)==18,"live resource in temple district")
	else:super.inspect_gate(id)

func gather50():
	if not failed.is_empty():return
	await venue("exit")
	for j in g.saga.trace_needed():
		var site:Dictionary=g.assist.gather_point(18)
		if not ok(not site.is_empty(),"scale outside temple"):return
		var p:Vector2=site.pos
		await road(p,"scale",site.key)
		if not failed.is_empty():return
		var work=w.harvest
		if not ok(work.active() and work.key==site.key,"real harvest"):return
		for n in 680:
			if not failed.is_empty() or not work.active():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
			advance()
		if not ok(g.saga.trace_count==j+1 and work.failed==0,"scale gathered"):return
		materials50+=1
	await menu_action("guide_saga")
	if not ok(g.saga.tracing and g.saga.ready() and g.saga.paid==50,"trace 50 unpaid"):return

func pre50(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await gather50()
	if not failed.is_empty():return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await road(w.center(18)+l.DOOR,"carry","door18")
	if not ok(g.saga.decision==side and l.saga_site()=="temple","scales kept"):return
	await venue("temple")
	if not ok(l.kind=="temple" and l.sites.has("mak34_west") and l.sites.has("mak34_east") and l.root.has_node("Makaria50") and not l.sites.has(ITEM),"two cradles"):return
	await venue("temple")
	await hit("count" if side else "palm")
	await still50("two",side)

func stroke50(dir:Vector2):
	if not failed.is_empty():return
	await process_frame
	var hand:=InputEventScreenTouch.new()
	hand.index=7
	hand.pressed=true
	var c:Vector2=g.saga.field.makaria.pad.get_center()
	hand.position=c+dir*81.
	g.hud._input(hand)
	for n in 5:
		var swipe:=InputEventScreenDrag.new()
		swipe.index=7
		swipe.position=c+dir*(65.-16*n)
		g.hud._input(swipe)
	hand.pressed=false
	hand.position=c
	g.hud._input(hand)
	taps+=1
	await process_frame

func shell50(side:int):
	if not failed.is_empty():return
	await venue("mak34_west")
	if side:
		await hit("listen")
		await venue("mak34_east")
		await hit("0")
		if not ok(g.saga.field.makaria.stage==1 and g.saga.field.note!="","unbroken beat"):return
		await hit("2")
	else:
		await stroke50(Vector2.LEFT)
		if not ok(g.saga.field.makaria.stage==0 and g.saga.field.note!="","wrong edge"):return
		await stroke50(Vector2.UP)
	await across50()
	if not failed.is_empty():return
	if not ok(g.saga.field.makaria.stage==(2 if side else 1),"partial gesture"):return
	await venue("mak34_east" if side else "mak34_west")
	await still50("hand",side)
	if side:await hit("3")
	else:
		await stroke50(Vector2.RIGHT)
		await stroke50(Vector2.DOWN)
	if not ok(g.saga.field.makaria.stage==3 and g.saga.paid==50,"must still tell Makaria"):return
	await venue("temple")
	var silver:int=g.town.data.silver
	await hit("stay")
	if not ok(g.saga.receipt and g.saga.paid==51 and g.saga.answers[50]==side and g.saga.field.choice.get(50)==side and g.saga.traces.get(50)==side and g.town.data.silver==silver+g.saga.silver(50),"heartbeat oath"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await across50()
	if not failed.is_empty():return
	await revisit("mak34_watch")
	var stand:Mesh=l.root.get_node("mak34_watch").mesh
	posts49.append(hash(stand.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("temple")
	var cot:="mak34_east" if side else "mak34_west"
	await revisit(cot)
	if not ok(g.saga.current()==51 and g.saga.promise(55)==side and g.saga.promise(65)==side and l.sites[cot].title==g.saga.field.result(50)[0] and g.notice==g.saga.field.result(50)[1],"return to the nest"):return
	var shell:Mesh=l.root.get_node(cot).mesh
	nests50.append(hash(shell.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	outcomes50.append(g.saga.echo(51))
	await still50("return",side)

func route50(side:int):
	if OS.get_environment("MAKARIA34_LONG")=="1":await depart_50(side)
	else:await start49(side)
	await witness49(side)
	await pre50(side)
	await shell50(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("MAKARIA34_SHOTS")
	for side in 2:
		await route50(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("MAKARIA34 marks ",posts49," ",nests50," ",heard49," ",outcomes50)
		ok(views50==12 and copies50==8 and posts49[0]!=posts49[1] and nests50[0]!=nests50[1] and heard49[0]!=heard49[1] and outcomes50[0]!=outcomes50[1],"two watches and two vows")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve pictures")
	print("MAKARIA34 ",count," checks ",copies50," transfers ",length_m," m ",taps," taps ",materials50," harvests ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
