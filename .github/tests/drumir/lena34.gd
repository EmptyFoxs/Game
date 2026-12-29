extends "freight34.gd"
# Only 000–053 history is preloaded. Progress in the tower district, the
# bowls and the messenger's route uses HUD inputs and ordinary DR34 files.
var shots54:=0
var transfers54:=0
var hatchlings54:=[]
var bowls54:=[]
var lines55:=[]

func page54(label:String,side:int):
	if not failed.is_empty():return
	shots54+=1
	await take("memory-lun-lena-"+label+"-"+str(side))

func preserve54():
	if not failed.is_empty():return
	var k:String=l.kind
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	g.saga.field.lena.write(before)
	var ledger:Dictionary=g.saga.witness.progress.duplicate()
	var entries:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk 54"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable imprint"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.lena.write(after)
	if not ok(l.active and l.region==17 and l.kind==k and p.distance_to(l._pos())<.5 and g.muted,"same district and hero"):return
	if not ok(before.get_value("saga","lena54")==after.get_value("saga","lena54") and ledger==g.saga.witness.progress and entries==g.saga.witness.history,"Lena and all three cups preserved"):return
	transfers54+=1

func start54(side:int):
	save="user://lena_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 54:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=54
	g.saga.field.choice[48]=side
	g.saga.field.choice[49]=side
	g.saga.field.choice[50]=side
	g.saga.traces[53]=side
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
	await road(Vector2(256,-147),"east")
	await road(w.center(17)+Vector2(-12,11),"basin")
	await road(w.center(17)+l.DOOR,"tower","door17")

func bowls(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==54 and l.visitor=="Лена" and g.saga.field.playing(g.saga) and l.sites.has("lena54_nest"),"new conversation in the old castle"):return
	await venue("citizen2")
	await press("life_back")
	await venue("companion")
	await press("talk34_read")
	if not ok(g.saga.field.lena.phase==1 and not g.saga.ready(),"Lena hears the watch"):return
	await page54("lena",side)
	await hit("cover" if side else "send")
	await venue("lena54_nest")
	await hit("turn")
	if not ok(g.saga.field.lena.way==-1 and g.saga.paid==54,"can reconsider"):return
	await venue("companion")
	await hit("send" if side else "cover")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(not l.sites.has("lena54_nest") and l.saga_site()=="temple","trace has its own destination"):return
	await venue("temple")
	await venue(ITEM)
	if not ok(l.sites[ITEM].case_id==217 and g.page=="saga","bowls in temple"):return
	await press("saga_sign_0")
	await press("saga_sign_take0")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="" and g.saga.witness.progress.get(217,0)&1,"all three required"):return
	await preserve54()
	await venue(ITEM)
	await press("saga_sign_1")
	await press("saga_sign_2")
	await press("saga_sign_take1")
	await page54("water",side)
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(217),"ringing tear rejected"):return
	await press("saga_sign_take"+str(2*side))
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.paid==54 and g.saga.witness.history.has(217),"quiet tear"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	if not ok(g.saga.field.lena.way==side and g.saga.decision==side,"decision did not override Lena"):return
	await venue("lena54_nest")

func nest54(side:int):
	if not failed.is_empty():return
	if side:
		await hit("1")
		if not ok(g.saga.field.lena.parcel==-1 and g.saga.field.note!="","mismatched plume"):return
		await page54("plume",side)
		await hit("2")
		await preserve54()
		if not ok(l.sites.has("lena54_mail") and g.saga.field.lena.parcel==2,"letter intact"):return
		await venue("lena54_mail")
		await hit("sew")
	else:
		await hit("dark")
		await page54("sun",side)
		await pace46(Vector2(-4.65,3.395))
		if not ok(g.saga.field.lena.covered==1 and l.sites.has("lena54_light"),"north glint"):return
		await preserve54()
		await pace46(Vector2(-2.28,5.48))
	if not ok(g.saga.field.lena.phase==4 and g.saga.paid==54 and not l.sites.has("lena54_light"),"news must reach Lena"):return
	await preserve54()
	await venue("lena54_nest")
	await page54("oath",side)
	var money:int=g.town.data.silver
	await hit("promise")
	if not ok(g.saga.receipt and g.saga.paid==55 and g.saga.answers[54]==side and g.saga.traces[54]==side and g.saga.field.choice.get(54)==side and g.saga.witness.history.get(217)==[17,"temple",side] and g.town.data.silver==money+g.saga.silver(54),"tears and receipt"):return
	await press("saga_next")
	await press("saga_close")
	await venue("temple")
	await revisit(ITEM)
	if not ok(g.notice==g.saga.field.Lena.ECHO[side] and l.sites[ITEM].title==g.saga.field.Lena.TRACE[side],"temple record"):return
	bowls54.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await page54("cups",side)
	await venue("exit")
	await preserve54()
	if not failed.is_empty():return
	if side:await revisit("lena54_mail")
	await revisit("lena54_nest")
	if not ok(g.saga.current()==55 and l.sites.lena54_nest.title==g.saga.field.result(54)[0] and g.notice==g.saga.field.result(54)[1] and g.town.data.silver==money+g.saga.silver(54),"nest on return"):return
	hatchlings54.append(hash(l.root.get_node("lena54_nest").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	lines55.append(g.saga.echo(55))
	await page54("brood",side)
	await menu_action("guide_saga")
	await press("saga_oath")
	if not ok(g.saga.promise(55)==side and g.saga.goal()==["room",19,"market" if side else "temple"],"Makaria vow passed to 055"):return
	await press("saga_fight")
	await press("saga_close")
	ok(g.saga.goal()==["secret",19] and l.saga_site()=="exit" and g.saga.paid==55,"main story remains open")

func route54(side:int):
	await start54(side)
	await bowls(side)
	await nest54(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("LENA34_SHOTS")
	for side in 2:
		await route54(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("LENA34 nests ",hatchlings54," trays ",bowls54," ",lines55)
		ok(shots54==12 and transfers54==8 and hatchlings54[0]!=hatchlings54[1] and bowls54[0]!=bowls54[1] and lines55[0]!=lines55[1],"two endings and two traces")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve images")
	print("LENA34 ",count," checks ",transfers54," transfers ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
