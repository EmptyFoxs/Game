extends "cats34.gd"

# DOME34_LONG earns 029 and 030 on the road. Both tests always walk into the
# district, choose the method, turn the clock, consult Stas and carry a DR34.
const Dial=preload("res://saga/dome34.gd")
var long31:=OS.get_environment("DOME34_LONG")=="1"
var shots31:=0
var imports31:=0
var shapes31:=[]
var echoes31:=[]

func photo30(_label:String,_side:int):pass

func still31(label:String,side:int):
	if not failed.is_empty():return
	shots31+=1
	await take("memory-dome-"+label+"-"+str(side))

func opening31(side:int):
	save="user://dome34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for j in 31:g.saga.answers.append(1-side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=31
	g.saga.field.choice[30]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	await road(Vector2(56,21),"fork")
	await road(w.center(28)+Vector2(-15,3),"cats")
	await road(w.center(28)+l.DOOR,"north","door28")
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")

func state31()->Array:
	var state:=ConfigFile.new()
	g.saga.field.dome.write(state)
	return [state.get_value("saga","dome34"),g.saga.current(),g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.tracing,g.saga.paid,g.saga.bond()]

func carry31():
	if not failed.is_empty():return
	if g.page=="saga":await press("saga_close")
	var old:=state31()
	var p:Vector2=l._pos()
	var before:String=l.kind
	await press("pause")
	await press("title")
	var file:=ConfigFile.new()
	if not ok(file.load(save)==OK,"save exists"):return
	var transfer:=Transfer.new()
	var code:=transfer.encode(file)
	var moved:=transfer.decode(code)
	if not ok(code.begins_with("DR34") and moved!=null and moved.save(save)==OK,"DR34 carries timepiece and oath"):return
	await retire()
	await launch()
	await press("continue")
	if not ok(l.active and l.region==28 and l.kind==before and l._pos().distance_to(p)<.5,"position restored"):return
	if not ok(state31()==old and not g.saga.field.dome.running and g.muted,"resting dial after DR34 "+str(old)+" vs "+str(state31())):return
	imports31+=1

func work31():
	return g.saga.field.dome

func quiet31():
	return ok(g.muted and not g.sound._enabled and not g.trail.speech._speaking and g.trail.speech.queued.is_empty(),"sound and dialogue muted")

func trace31(side:int):
	if not failed.is_empty():return
	if g.page=="":await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(g.saga.tracing and not l.sites.has(Dial.EAST) and not l.sites.has(Dial.WEST),"second trail hides primary markers"):return
	await press("saga_close")
	await carry31()
	if not failed.is_empty():return
	var key:String=g.saga.accounts.witness(31)
	if not ok(key=="guard2" and l.sites.has(key) and l.saga_site()=="companion","Stas and sentry"):return
	await venue(key)
	if not ok(g.page=="life" and not g.saga.ready(),"visit the sentry"):return
	await press("life_back")
	await venue("companion")
	if not ok(g.page=="district" and l.guide=="companion" and not g.saga.ready(),"talk to Stas"):return
	await still31("witness",side)
	await press("talk34_read")
	if not ok(g.page=="saga" and g.saga.tracing and g.saga.ready() and g.saga.accounts.told.get(31)==1,"evidence read"):return
	await press("saga_watch" if side==0 else "saga_care")
	if not ok(g.saga.decision==1-side and g.saga.field.playing(g.saga) and not g.saga.tracing,"back to the same job"):return
	await press("saga_close")

func ring31(prev:int):
	var key:=Dial.WEST if prev==0 else Dial.EAST
	if not ok(l.saga_site()==key and l.valid(l.sites[key].pos,.45),"bells begin on the right wall"):return
	await venue(key)
	if not failed.is_empty():return
	var clock=l.root.get_node(key+"/Pendulum")
	if not ok(clock!=null and work31().cursor==0 and not work31().aligned(g.saga),"stationary mark"):return
	await hit("strike")
	if not ok(not g.saga.field.note.is_empty() and work31().phase==Dial.FIRST,"miss costs no progress"):return
	await hit("hold")
	if not ok(work31().running,"clock running"):return
	for j in 1100:
		if work31().cursor!=0:break
		await process_frame
	await hit("hold")
	if not ok(work31().cursor>0 and not work31().running and quiet31(),"silent running dial stops"):return
	await carry31()
	if not failed.is_empty():return
	await venue(key)
	var target:=4 if prev==0 else 3
	for j in 7:
		if work31().cursor==target:break
		await hit("advance")
	if not ok(work31().aligned(g.saga),"vow controls first beat"):return
	await still31("beat",0)
	await hit("strike")
	if not ok(work31().phase==Dial.SECOND and not work31().aligned(g.saga) and not l.sites.has(key),"second bell"):return
	await trace31(0)
	if not failed.is_empty():return
	key=Dial.EAST if prev==0 else Dial.WEST
	if not ok(l.saga_site()==key and l.valid(l.sites[key].pos,.45) and work31().aligned(g.saga),"watch decision adds breath"):return
	await venue(key)
	await still31("answer",0)
	await hit("strike")

func mould31(prev:int):
	await venue("forge")
	if not ok(l.kind=="forge" and l.saga_site()==Dial.WAX and l.valid(Dial.WAX_ROOM,.45),"free workbench"):return
	await carry31()
	if not failed.is_empty():return
	await venue(Dial.WAX)
	await still31("seal",1)
	await hit("shackle" if prev==1 else "seal")
	if not ok(not g.saga.field.note.is_empty() and work31().phase==Dial.PLATE,"wrong face of the mould"):return
	await hit("seal" if prev==1 else "shackle")
	if not ok(not l.sites.has(Dial.WAX) and l.saga_site()=="exit","take wax to city"):return
	await venue("exit")
	if not ok(l.saga_site()==Dial.EAST and not l.root.get_node(Dial.EAST).has_node("Pendulum"),"static gauge"):return
	await venue(Dial.EAST)
	await hit("raise")
	await hit("press")
	if not ok(work31().wax==1 and work31().phase==Dial.GAUGE,"half covered"):return
	await trace31(1)
	if not failed.is_empty():return
	await venue(Dial.EAST)
	if not ok(work31().wax==1 and g.saga.decision==0 and quiet31(),"preserved wax after conversation"):return
	await hit("raise")
	await hit("raise")
	await hit("lower")
	await still31("plate",1)
	await hit("press")

func route31(side:int):
	var prev:=1-side if long31 else side
	if long31:await route30(prev)
	else:await opening31(prev)
	if not failed.is_empty():return
	if not ok(g.saga.current()==31 and l.region==28 and l.kind=="city" and g.saga.bond()==1-prev and g.saga.echo(31)==CATS.ECHO[prev],"previous choice"):return
	if not g.muted:await press("sound")
	if not quiet31():return
	await menu_action("guide_saga")
	await hit("begin")
	if not ok(work31().active(g.saga) and l.saga_site()=="landmark" and l.sites.has(Dial.STAND) and l.valid(Dial.STAND_AT,.45),"timepiece"):return
	await still31("square",side)
	await venue("landmark")
	if not quiet31():return
	await hit("ring" if side==0 else "mould")
	if not failed.is_empty():return
	if side==0:await ring31(prev)
	else:await mould31(prev)
	if not failed.is_empty():return
	if not ok(work31().phase==Dial.READOUT and g.saga.paid==31 and l.saga_site()==Dial.STAND,"final step"):return
	await venue(Dial.STAND)
	await hit("eight")
	if not ok(g.saga.paid==31 and not g.saga.field.note.is_empty() and quiet31(),"incorrect estimate"):return
	await still31("estimate",side)
	var money:int=g.town.data.silver
	var spot:Vector2=l._pos()
	await hit("sixteen")
	if not ok(g.saga.paid==32 and g.saga.receipt and g.saga.answers[31]==-1 and g.saga.field.choice[31]==side and g.saga.traces[31]==1-side and g.saga.field.choice[30]==prev,"two separate choices"):return
	if not ok(l._pos()==spot and g.town.data.silver==money+g.saga.silver(31),"one reward on the spot"):return
	await still31("receipt",side)
	await press("saga_next")
	await press("saga_close")
	await carry31()
	if not failed.is_empty():return
	if not ok(g.saga.current()==32 and g.saga.echo(32)!="" and l.sites[Dial.STAND].title==Dial.TITLES[side] and l.sites.landmark.title==Dial.TITLES[side],"timepiece remains in Cats"):return
	echoes31.append(g.saga.echo(32))
	shapes31.append(hash(l.root.get_node(Dial.STAND).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await revisit(Dial.STAND)
	await still31("legacy",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route31(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(imports31==6 and shots31==14 and shapes31[0]!=shapes31[1] and echoes31[0]!=echoes31[1],"both clocks and consequences")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==14,"fourteen frames")
	print("DOME34 ",count," checks ",imports31," DR34 ",length_m," m ",local_steps," steps ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
