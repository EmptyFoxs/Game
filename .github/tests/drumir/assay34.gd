extends "makaria34.gd"

# ASSAY34_LONG also earns the first watch and the heartbeat of 049–050.
# The short route seeds only history. Both start new characters and travel
# through the real west channel; the book never writes their positions.
var pictures51:=0
var copies51:=0
var reports51:=[]
var rigs51:=[]
var cores51:=[]
var cuts51:=0
const LAB="kirill51_0"
func still50(_label:String,_side:int):pass
func snap51(label:String,side:int):
	if not failed.is_empty():return
	pictures51+=1
	await super.take("memory-lun-assay-"+label+"-"+str(side))

func inspect_gate(id:int):
	if w.objs.has(w.focus) and w.objs[w.focus].has("slot") and w.region(w.pos())==12:
		ok(w.chunks.has(w.cell(w.objs[w.focus].pos)) and w.region(w.objs[w.focus].pos)==12,"streamed Eldorado deposit")
		return
	super.inspect_gate(id)

func across51():
	if not failed.is_empty():return
	var outside:bool=w.active
	var p:Vector2=w.pos() if outside else l._pos()
	var old:=ConfigFile.new()
	g.saga.field.assay.write(old)
	var rich:int=g.town.data.silver
	var ores:int=g.gear.materials[0]
	var stash:Dictionary=g.saga.fittings.work.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"51 saved"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"assay round trip"):return
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.assay.write(after)
	if not ok(w.active==outside and l.active!=outside and (outside or (l.kind=="dungeon" and l.region==12)) and p.distance_to(w.pos() if outside else l._pos())<.51 and g.muted,"same station"):return
	if not ok(old.get_value("saga","assay34")==after.get_value("saga","assay34") and stash==g.saga.fittings.work and ores==g.gear.materials[0] and rich==g.town.data.silver,"unchanged assays and stock "+str([old.encode_to_text(),after.encode_to_text()])):return
	copies51+=1

func arrive51(side:int):
	if OS.get_environment("ASSAY34_LONG")=="1":
		await route50(side)
		if not failed.is_empty():return
		await venue("exit")
		await venue("exit")
		await menu_action("guide_saga")
		await hit("begin")
		await road(Vector2(254,-136),"west")
		await road(Vector2(79,-58),"track")
	else:
		save="user://assay_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 51:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=51
		g.saga.field.choice[50]=side
		g.saga.traces[50]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		await press("saga_play")
		var origin:Vector2=w.pos()
		await hit("begin")
		if not ok(w.pos()==origin and g.saga.field.playing(g.saga) and l.saga_site()=="forest34","assay begins in place"):return
		await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"turn")
	await road(Vector2(-345,-194),"channel")
	await road(w.center(12)+Vector2(25,19),"quarry")
	if not failed.is_empty():return
	if not ok(w.objs.has(LAB) and w.valid(w.objs[LAB].pos,.58) and w.region(w.pos())==12 and sea>0 and g.muted,"crossed the sea to the mines"):return
	await menu_action("guide_saga")
	if not ok(not g.hud.zones.has("saga_field_wash"),"cannot start remotely"):return
	await press("saga_close")
	await mark(51,0)
	if not failed.is_empty():return
	if not ok(w.objs[LAB].node.has_node("Cast_Эрик") and w.objs[LAB].node.has_node("Assay") and g.saga.field.assay.method==-1,"Erik and table"):return
	await snap51("offer",side)
	await hit("weigh" if side else "wash")
	if not ok(g.saga.field.assay.method==side and g.page=="","selected method"):return

func mine51(side:int):
	if not failed.is_empty():return
	for j in 2:
		var a=g.saga.field.assay
		var point:Vector2=l.saga_world_point()
		var key:String=a.next_key
		print("ASSAY51 ore ",key," ",point," off ",point-w.center(12))
		if not ok(w.objs.has(key) and w.objs[key].pos==point and key not in a.samples and w.objs[key].slot==0,"guide to new ore seam"):return
		await road(point,"ore",key)
		if not failed.is_empty():return
		var work=w.harvest
		if not ok(work.active() and work.key==key and work.assay and work.live(),"real mining with rest"):return
		var ore:int=g.gear.materials[0]
		var rocks:int=w.harvest.stone
		if j==0:
			await press("harvest_back")
			if not ok(not work.active() and not a.samples.size() and ore==g.gear.materials[0],"cancelled seam"):return
			await press("world_use")
			for n in 484:advance()
			if not ok(work.active() and work.time>work.limit and work.stage==0 and not g.saga.ready(),"no timer and no automatic credit"):return
			await snap51("strike",side)
		for n in 520:
			if not work.active() or not failed.is_empty():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<=work.width*.67:await press("harvest_hit")
			advance()
		if not ok(not work.active() and w.harvest.stone==rocks+1 and g.gear.materials[0]>ore and w.depleted.has(key) and a.samples.size()==j+1 and a.samples[j]==key and not g.saga.ready(),"one cut per real seam"):return
		cuts51+=1
		if j==0:await across51()
		if not failed.is_empty():return
	await road(w.center(12)+Vector2(-2,13),"center")
	if not ok(g.saga.paid==51 and g.saga.main_count==0 and l.saga_world_point()==w.objs[LAB].pos,"book still open"):return

func trace51(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(12)+Vector2(-2,0),"gate")
	await road(w.center(12)+l.DEPTH,"under","depth12")
	if not failed.is_empty():return
	if not ok(g.saga.tracing and l.sites.has("fit34_work") and l.level==0 and l.region==12,"old mine gallery"):return
	if side:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done("chest"),"real bypass"):return
	else:
		await crossing_inside("chest")
		if not ok(l.done("chest"),"true chest"):return
	if not ok(not g.saga.ready() and l.saga_site()=="fit34_work","evidence still needed"):return
	await inside_walk("fit34_work")
	await press("saga_fit_cut")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","wrong notch"):return
	await press("saga_fit_right")
	await snap51("core",side)
	await across51()
	if not failed.is_empty():return
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1 and l.done("chest")==not side,"wedge and chest restored"):return
	await inside_walk("fit34_work")
	if side:await press("saga_fit_right")
	await press("saga_fit_cut")
	if not ok(g.saga.tracing and g.saga.ready() and g.saga.fittings.archive.get(103)==side,"seam opened"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if not ok(g.saga.decision==side and not g.saga.ready() and g.saga.field.assay.samples.size()==2,"separate ore and core"):return
	await fight42("exit")

func carry51(j:int,k:int,cancelled:=false):
	if not failed.is_empty():return
	await process_frame
	var a=g.saga.field.assay
	var p:Vector2=a._at(j)
	var q:Vector2=a.centre+a.TRAYS[k]
	var hand:=InputEventScreenTouch.new()
	hand.index=7
	hand.pressed=true
	hand.position=p
	g.hud._input(hand)
	if not ok(g.saga.plaza.working==51 and g.saga.plaza.pointer==7,"grab cut"):return
	for n in 5:
		var e:=InputEventScreenDrag.new()
		e.index=7
		e.position=p.lerp(q,(n+1)*.2)
		g.hud._input(e)
	hand.pressed=false
	hand.canceled=cancelled
	hand.position=q
	g.hud._input(hand)
	taps+=1
	await process_frame
	ok(g.saga.plaza.pointer==-20,"release")

func sort51(side:int):
	if not failed.is_empty():return
	await road(w.center(12)+Vector2(-2,9),"out")
	await mark(51,0)
	if not failed.is_empty():return
	await hit("submit")
	if not ok(g.saga.field.note!="" and g.saga.paid==51,"no undated receipt"):return
	await carry51(0,2,true)
	if not ok(g.saga.field.assay.seats==[-1,-1],"cancelled drag"):return
	await carry51(0,0)
	if not ok(g.saga.field.note!="" and g.saga.field.assay.measured==0,"cannot guess"):return
	for j in 2:
		await carry51(j,2)
		var a=g.saga.field.assay
		if not ok(a.seats[j]==2,"in apparatus"):return
		if side:
			if not ok(not a.measured&(1<<j),"unbalanced"):return
			for i in (2 if j else 1):await hit("plus" if j else "minus")
		if not ok(a.measured&(1<<j)!=0,"measured"):return
		await carry51(j,1-(side^j))
		if not j:
			await across51()
			if not failed.is_empty():return
			await mark(51,0)
	await hit("submit")
	if not ok(g.saga.field.note!="" and not g.saga.receipt,"reject wrong grades"):return
	await snap51("balance",side)
	await hit("again")
	await carry51(side,0)
	await carry51(1-side,1)
	var money:int=g.town.data.silver
	await hit("submit")
	if not ok(g.saga.receipt and g.saga.paid==52 and g.saga.traces[51]==side and g.saga.field.choice[51]==side and g.town.data.silver==money+g.saga.silver(51),"signed once"):return
	await press("saga_next")
	await press("saga_close")
	await across51()

func revisit51(side:int):
	if not failed.is_empty():return
	var money:int=g.town.data.silver
	await road(w.center(12)+Vector2(-2,0),"gate")
	await road(w.center(12)+l.DEPTH,"return","depth12")
	if not failed.is_empty():return
	var key:="fit34_mark"
	if not ok(l.sites.has(key) and l.sites[key].ticket==103 and l.done("chest")==not side,"wedge preserved"):return
	cores51.append(hash(l.sites[key].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await snap51("gallery",side)
	await fight42("exit")
	await road(w.center(12)+Vector2(-2,9),"out")
	await road(w.objs[LAB].pos,"scribed",LAB)
	if not ok(g.saga.current()==52 and g.page=="" and g.saga.paid==52 and g.notice==g.saga.field.result(51)[1] and g.town.data.silver==money,"no double payment"):return
	reports51.append(g.saga.echo(52))
	rigs51.append(hash(w.objs[LAB].node.get_node("Assay").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await snap51("signed",side)

func route51(side:int):
	await arrive51(side)
	await mine51(side)
	await trace51(side)
	await sort51(side)
	await revisit51(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("ASSAY34_SHOTS")
	for side in 2:
		await route51(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(rigs51.size()==2 and rigs51[0]!=rigs51[1] and cores51[0]!=cores51[1] and reports51[0]!=reports51[1],"distinct tools, caves and next chapter")
		ok(pictures51==12 and copies51==8 and cuts51==4,"all journeys")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve frames")
	print("ASSAY34 ",count," checks ",copies51," DR34 ",length_m," m ",taps," taps ",underground," casts ",cuts51," deposits ",sea," water ticks ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
