extends "loom34.gd"

# Only the record through 059 is seeded. All controls, movement and the
# optional fitting are exercised on the production scene.
const BOBBIN60:="silk60_reel"
const TOOTH60:="silk60_leaf"
const EDGE60:="silk60_hem"
var transfers60:=0
var sheets60:=0
var relics60:=[]
var tales61:=[]

func still59(_label:String,_side:int):pass
func frame60(label:String,side:int):
	if not failed.is_empty():return
	sheets60+=1
	await take("memory-lun-silk-"+label+"-"+str(side))

func transfer60():
	if not failed.is_empty():return
	var where60:String=l.kind
	var p:Vector2=l._pos()
	var shape:=ConfigFile.new()
	g.saga.field.silk.write(shape)
	var prior:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.deeds.duplicate(),g.saga.paid,g.saga.decision]
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"save in Dark Lands"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 transfer"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.silk.write(after)
	if not ok(l.active and l.region==15 and l.kind==where60 and p.distance_to(l._pos())<.5 and g.muted,"same chamber and hero"):return
	if not ok(shape.get_value("saga","silk60")==after.get_value("saga","silk60") and prior==[g.saga.field.choice,g.saga.traces,g.saga.deeds,g.saga.paid,g.saga.decision],"weave and history preserved"):return
	transfers60+=1

func start60(side:int):
	if OS.get_environment("SILK34_LONG")=="1":
		long59=OS.get_environment("LOOM34_LONG")=="1"
		await route59(side)
		return
	save="user://silk_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 60:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=60
	if g.saga.field.PLACES.has(59):g.saga.field.choice[59]=side
	g.saga.traces[59]=1-side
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
	for p in [Vector2(-24,24),Vector2(-24,-130),Vector2(-122,-165),w.center(15)+Vector2(16,6)]:await road(p,"temple road")
	await road(w.center(15)+l.DEPTH,"needle","depth15")

func needle60(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="dungeon" and l.level==0 and l.region==15 and g.saga.current()==60,"after three prisoners"):return
	await menu_action("guide_saga")
	if not g.saga.active:await press("saga_play")
	await hit("begin")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not l.done("chest"):await crossing_inside("chest")
	await inside_walk("fit34_work")
	await press("saga_fit_try")
	if not ok(not g.saga.fittings.notice.is_empty() and not g.saga.ready(),"tooth refuses"):return
	await press("saga_fit_wind")
	await frame60("key",side)
	await press("saga_close")
	await transfer60()
	await inside_walk("fit34_work")
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"partial turn retained"):return
	await press("saga_fit_wind")
	await press("saga_fit_wind")
	await press("saga_fit_try")
	await press("saga_care" if side==0 else "saga_watch")
	await hit("resume")
	if not ok(g.saga.decision==side and g.saga.field.playing(g.saga) and g.saga.fittings.archive.has(121),"needle accounted"):return
	await inside_walk("exit")
	if w.active:await road(w.center(15)+l.DOOR,"temple","door15")
	await venue("temple")

func crossing60(side:int):
	if not failed.is_empty():return
	if not ok(l.saga_site()==BOBBIN60 and l.valid(l.sites[BOBBIN60].pos,.51),"bobbin on the plan"):return
	await venue(BOBBIN60)
	await frame60("reel",side)
	await hit("mark" if side else "ease")
	if not ok(g.saga.field.silk.way==side,"select a thread"):return
	if side==0:
		if not ok(l.saga_site()==EDGE60,"a real loose end"):return
		var pos:Vector2=l.sites[EDGE60].pos
		pace46(Vector2(0.,3.56))
		pace46(Vector2(-pos.x,3.46))
		pace46(Vector2(-pos.x,pos.y))
		if not ok(g.saga.field.silk.stage==0 and g.saga.field.silk.brushed,"stepping on the tight knot does not count"):return
		for i in 3:
			if not failed.is_empty():return
			var at:Vector2=l.sites[EDGE60].pos
			await frame60("step"+str(i),side)
			pace46(Vector2(at.x,l._pos().y))
			pace46(at)
			if not ok(g.saga.field.silk.stage==i+1,"released silk "+str([i,l._pos(),at])):return
			if i==0:await transfer60()
	else:
		await venue(TOOTH60)
		await hit("ink")
		await hit("pierce")
		if not ok(g.saga.field.silk.stage==1 and not g.saga.field.note.is_empty(),"wrong pins"):return
		await frame60("teeth",side)
		var left:bool=g.saga.field.choice.get(59)!=1
		await hit("left" if left else "right")
		await hit("resume")
		await transfer60()
		await venue(TOOTH60)
		await hit("right" if left else "left")
		await frame60("rubbing",side)
		await hit("pierce")
		if not ok(g.saga.field.silk.stage==2,"press both rubbings"):return
		var odd:=1 if g.saga.traces.get(59)==1 else (2 if left else 0)
		await hit(str((odd+1)%3))
		if not ok(g.saga.field.silk.stage==2 and not g.saga.field.note.is_empty(),"ordinary seam"):return
		await frame60("puncture",side)
		await hit(str(odd))
	await transfer60()
	if not ok(l.saga_site()==BOBBIN60 and not l.sites.has(EDGE60) and not l.sites.has(TOOTH60) and g.saga.field.silk.stage==3,"return to Ruata"):return
	await venue(BOBBIN60)
	var cash:int=g.town.data.silver
	await hit("answer")
	if not ok(g.saga.receipt and g.saga.paid==61 and g.saga.answers[60]==side and g.saga.traces.get(60)==side and g.saga.field.choice.get(60)==side and g.town.data.silver==cash+g.saga.silver(60),"one vow and one payment"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await venue("temple")
	await transfer60()
	await revisit(BOBBIN60)
	if not ok(g.saga.current()==61 and g.saga.goal()==["secret",15] and g.notice==g.saga.field.result(60)[1] and g.town.data.silver==cash+g.saga.silver(60),"return to temple"):return
	tales61.append(g.saga.echo(61))
	relics60.append(hash(l.root.get_node(BOBBIN60).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await frame60("after",side)

func route60(side:int):
	await start60(side)
	await needle60(side)
	await crossing60(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("SILK34_SHOTS")
	for side in 2:
		await route60(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("SILK34 remnants ",relics60," ",tales61)
		ok(sheets60==12 and transfers60==8 and relics60[0]!=relics60[1] and tales61[0]!=tales61[1],"two knots and two consequences")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve images")
	print("SILK34 ",count," checks ",transfers60," transfers ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
