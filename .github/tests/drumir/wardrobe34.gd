extends "night34.gd"

# 035, both choices at the real chest, optional missing glove, the two
# desks and the line, then the older promise. No direct hero movement.
var cloth36:=0
var transfers36:=0
var tales36:=[]
func frame34(_place:String,_side:int):pass

func see36(tag:String,side:int):
	cloth36+=1
	await take("memory-night-seams-"+tag+str(side))

func broken36():
	var work=g.saga.field.Wardrobe.new()
	var disk:=ConfigFile.new()
	for data in [[0,4,false],[0,6,true],[0,-1,true],[0,7,false],[-1,7,true],[1,0,true],[0,"x",true],[]]:
		disk.set_value("saga","seam36",data)
		work.read_save(g.saga,disk)
		if not ok(not work.checked and work.value==0,"reject invalid seam "+str(data)):return
	disk.set_value("saga","seam36",[0,4,true])
	work.read_save(g.saga,disk)
	ok(work.checked and work.value==4,"completed seam retained")

func carry36():
	if not failed.is_empty():return
	var before:=ConfigFile.new()
	g.saga.field.write(before)
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"saved file"):return
	var codec=g.profiles.transfer
	var decoded=codec.decode(codec.encode(disk))
	if not ok(decoded!=null,"DR34 parse"):return
	if w.active:
		if g.page=="saga":await press("saga_close")
		await relaunch()
	else:await reload_local()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.write(after)
	for key in ["seam36","nest37","kirill34"]:
		var expected=before.get_value("saga",key)
		if not ok(expected==decoded.get_value("saga",key) and expected==after.get_value("saga",key),"DR34 and disk "+key):return
	transfers36+=1

func seed36(side:int):
	await part35(side)
	if not failed.is_empty():return
	await venue("exit")

func journey36(side:int):
	await seed36(side)
	if not failed.is_empty():return
	if not ok(g.saga.current()==36 and l.kind=="city" and l.region==28,"begin clothes"):return
	await venue("exit")
	if not g.muted:await press("sound")
	await road(w.center(28)+l.DEPTH,"depth","depth28")
	if not failed.is_empty():return
	if not l.done("chest"):await crossing_inside("chest")
	await inside_walk("fit34_work")
	if not failed.is_empty():return
	for cmd in ["soot","lamp","b"]:await press("saga_fit_"+cmd)
	if not ok(g.saga.ready() and g.saga.fittings.archive.has(72) and g.hud.zones.has("saga_pick0"),"normal oath still available"):return
	await see36("chest",side)
	await hit("begin")
	if not ok(not g.saga.ready() and g.saga.field.playing(g.saga) and l.saga_site()=="exit","choose search"):return
	await press("saga_trace")
	await press("saga_close")
	await inside_walk("exit")
	await road(w.center(28)+l.DOOR,"gate","door28")
	await find_item("house",145)
	if not failed.is_empty():return
	await sign34("0")
	await sign34("1")
	await port(145)
	await sign34("2")
	await see36("cuff",side)
	await sign34("0")
	if not ok(g.saga.ready() and g.saga.tracing,"mitten"):return
	await press("saga_care" if not side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	var room:="castle" if side else "inn"
	if not ok(l.saga_site()==room,"address depends on split"):return
	await venue(room)
	await venue("wardrobe34_table")
	await hit("copy" if side else "needle")
	broken36()
	if not failed.is_empty():return
	await hit("compare" if side else "2")
	if not ok(g.saga.field.note!="" and g.saga.field.wardrobe.value==0,"wrong guess not accepted"):return
	await hit("0")
	await see36("work",side)
	await carry36()
	await venue("wardrobe34_table")
	if not failed.is_empty():return
	for code in (["1","compare"] if side else ["3","2","1"]):await hit(code)
	if not ok(g.saga.field.wardrobe.checked and not g.saga.ready(),"carry to the street"):return
	await hit("resume")
	await venue("exit")
	await venue("wardrobe34_line")
	if not failed.is_empty():return
	await see36("line",side)
	await hit("hang")
	if not ok(g.saga.ready() and g.saga.field.choice.get(36)==side and not g.hud.zones.has("saga_field_begin"),"finished voluntary path"):return
	await carry36()
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await carry36()
	if not failed.is_empty():return
	if not ok(g.saga.current()==37 and g.saga.traces.get(36)==side and g.saga.answers[36]==side and g.saga.field.choice.get(36)==side and l.sites.has("wardrobe34_line"),"oath and address persisted"):return
	await revisit("wardrobe34_line")
	tales36.append(g.saga.echo(37))
	await see36("oath",side)
	print("WARDROBE34 street ",side," ",l._pos()," ",g.saga.echo(37))

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		await journey36(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(tales36[0]!=tales36[1] and transfers36==6 and cloth36==10,"two outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==10,"all seams")
	print("WARDROBE34 ",count," checks ",length_m," m ",taps," taps ",proofs+transfers36," DR34 ",cloth36," views ",snapshots," images ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
