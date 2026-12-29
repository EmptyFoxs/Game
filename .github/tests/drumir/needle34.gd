extends "silk34.gd"

# Fixture history ends after 060. Do not pre-set the tools, fight,
# choice, location, lever, book board or deed. The third pass uses
# the ordinary handle instead of taking either oath shortcut.
const N61=preload("res://saga/needle34.gd")
var stills61:=0
var notes61:=[]
var props61:=[]
var direct61:=false

func frame60(_label:String,_side:int):pass
func photo61(label:String,side:int):
	if not failed.is_empty() or direct61:return
	stills61+=1
	await take("memory-lun-needle-"+label+"-"+str(side))

func depart61(side:int):
	if not direct61 and OS.get_environment("NEEDLE34_LONG")=="1":
		await route60(side)
		if not failed.is_empty():return
		await venue("exit")
		return
	save="user://needle34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 61:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=61
	g.saga.field.choice[60]=side
	g.saga.traces[58]=1-side
	if not direct61:g.saga.traces[60]=1-side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	var p:Vector2=w.pos()
	await press("saga_play")
	if not ok(g.saga.active and w.pos()==p and g.saga.current()==61 and g.saga.goal()==["secret",15],"start on foot"):return
	await press("saga_close")
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"north")
	await road(Vector2(-130,-145),"west")
	await road(Vector2(-232,-225),"dusk")
	await road(w.center(15)+l.DOOR,"gate15","door15")


func transfer61():
	if not failed.is_empty():return
	var before:=ConfigFile.new()
	g.saga.field.write(before)
	var state=before.get_value("saga","kirill34")
	var oath:bool=g.saga.oath
	if g.page=="saga":await press("saga_close")
	await transfer60()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.write(after)
	if direct61 and l.kind=="dungeon" and not ok(l.done("secret"),"preserve open gate"):return
	if not ok(g.saga.oath==oath and after.get_value("saga","kirill34")==state,"same knots after restart"):return
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(disk))
	ok(copy!=null and copy.get_value("saga","kirill34")==state,"DR34 knots")

func patrol61(side:int):
	if not failed.is_empty():return
	await venue("exit")
	await road(w.center(15)+Vector2(22,0),"to the east of the arch")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_go")
	var origin:Vector2=l.saga_world_point()
	var group:String=w.packs._quest_key(origin)
	var total:int=g.saga.trace_needed()
	print("NEEDLE34 patrol ",origin," ",group)
	finger(true)
	var walking:=true
	var attacks:=0
	for i in 1950:
		if not failed.is_empty():break
		if g.saga.ready() and not w.danger() and g.state=="idle":break
		var dist:=INF
		var axis:=Vector2.ZERO
		for foe in g.foes:
			if foe.dead or not foe.has("pack") or foe.pack.group!=group:continue
			var d:Vector2=g.xz(foe.node.position)-w.pos()
			if d.length()<dist:
				dist=d.length()
				axis=d
		if dist>=7.25:
			if not walking:
				walking=true
				finger(true)
			steer(bearing(w.pos()+axis if dist<INF else origin),true)
		elif walking and dist<=6.2:
			finger(false)
			walking=false
		if dist<8.4 and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			attacks+=1
		if dist<4.8 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%50==0:await process_frame
	if walking:finger(false)
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.trace_count==total and attacks>0 and not w.danger(),"real patrol "+str([attacks,total,g.saga.trace_count,w.pos(),origin])):return
	await menu_action("guide_saga")
	await photo61("rift",side)
	await press("saga_watch" if side else "saga_care")
	if not ok(g.saga.decision==side and g.saga.field.step==0 and not g.saga.ready(),"extra lead only"):return
	await press("saga_close")
	await road(w.center(15)+l.DOOR,"return15","door15")

func gear61(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	if not direct61:await press("saga_oath")
	if not ok(g.saga.promise(61)==side and g.saga.oath!=direct61 and g.saga.field.needle.knot(g.saga)==side,"058 and 060 preserved"):return
	await hit("begin")
	if not ok(g.page=="" and g.saga.field.step==1,"live objective"):return
	if not direct61:
		if side:
			await venue("house")
			if not ok(l.saga_site()==N61.LOCKER and not g.saga.ready(),"actual house"):return
			await venue(N61.LOCKER)
			await hit("l" if g.saga.field.needle.pick(g.saga) else "r")
			if not ok(g.saga.field.note!="" and g.saga.field.step==1,"ring is no knife"):return
			await photo61("cloth",side)
			await hit("r" if g.saga.field.needle.pick(g.saga) else "l")
			await venue("exit")
		else:
			if not ok(l.saga_site()=="companion" and l.visitor=="Макария","visitor with second handle"):return
			await venue("companion")
			await photo61("makaria",side)
			await hit("second")
		if not ok(g.saga.field.step==2 and g.saga.field.order==side and not g.saga.ready(),"equipment held"):return
		await transfer61()
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.saga_site()=="dungeon" and g.page=="","real descent"):return
	await venue("dungeon")
	if not ok(l.level==0 and l.sites.has(N61.RATCHET) and not l.sites.has("fit34_work") and not g.saga.ready(),"grate without credit"):return
	if direct61:
		if not l.done("secret"):await crossing_inside("secret")
		if not ok(l.done("secret") and not g.saga.ready(),"lever does not free prisoner"):return
	if not ok(l.saga_site()==N61.RATCHET,"pin station"):return
	await inside_walk(N61.RATCHET)
	if not failed.is_empty():return
	if direct61:
		await hit("cut" if side else "split")
		await inside_walk(N61.RATCHET)

func release61(side:int):
	if not failed.is_empty():return
	await hit("pin")
	if not ok(not g.saga.field.note.is_empty() and g.saga.field.step==2,"pin can slip"):return
	await photo61("pin",side)
	if side:
		var line:int=g.saga.field.needle.loose(g.saga)
		await hit("line"+str(line))
		await hit("pin")
		if not ok(g.saga.field.step==2 and g.saga.field.note!="","neck line must remain slack"):return
		await hit("line"+str(line))
		await hit("line"+str((line+1)%3))
		await transfer61()
		await inside_walk(N61.RATCHET)
		await hit("line"+str((line+2)%3))
	else:
		await hit("up")
		await transfer61()
		await inside_walk(N61.RATCHET)
		for j in g.saga.field.needle.turns(g.saga)-1:await hit("up")
	await hit("pin")
	if not ok(g.page=="" and l.saga_site()==N61.CRADLE and not l.sites.has(N61.RATCHET) and l.root.has_node("Needle61_cast"),"walk back with a taut line"):return
	await photo61("room",side)
	await inside_walk(N61.CRADLE)
	if not failed.is_empty():return
	await hit("free")
	if not ok(g.saga.field.step==3 and not g.saga.ready() and g.saga.field.note!="","brace required"):return
	await hit("brace")
	await photo61("lait",side)
	await hit("free")
	if not ok(not l.root.has_node("Needle61_cast") and g.saga.ready() and not g.saga.passed and not g.saga.receipt and g.saga.encounter()[0]=="ordeal" and g.saga.field.choice.get(61)==side and g.saga.paid==61,"board open but no award"):return
	await photo61("trial",side)
	await transfer61()
	if not ok(g.saga.field.choice.get(61)==side and g.saga.ready() and g.saga.decision==side,"method and lead intact"):return
	await menu_action("guide_saga")
	for i in 30:
		if g.saga.passed or not failed.is_empty():break
		var hint:int=g.saga.trials.ordeal.hint(g.saga.encounter(),g.saga.state)
		await press("saga_pick"+str(hint))
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.saga.paid==61,"deed still open"):return
	await photo61("shadow",side)
	await transfer61()
	await menu_action("guide_saga")
	var before:int=g.town.data.silver
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==62 and g.saga.deeds.get(61)==1-side and g.saga.field.choice.get(61)==side and g.saga.traces.get(61)==side and g.saga.used_paths.get(61,-1)==(-1 if direct61 else side) and g.town.data.silver==before+g.saga.silver(61),"exactly one payment and independent deed"):return
	await press("saga_next")
	await press("saga_close")
	await transfer61()
	if not ok(g.saga.current()==62 and g.saga.deeds.get(61)==1-side and g.saga.answers[58]==side and g.saga.answers[60]==side,"062 remembers"):return
	notes61.append(g.saga.echo(62))
	await fight42("exit")
	if not ok(l.active and l.kind=="city" and l.region==15,"back through the district exit"):return
	await venue("dungeon")
	if not ok(l.sites.has(N61.CRADLE) and l.sites[N61.CRADLE].title==N61.TITLES[side],"remains after exit"):return
	var balance:int=g.town.data.silver
	props61.append(hash(l.root.get_node(N61.CRADLE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await revisit(N61.CRADLE)
	await photo61("traces",side)
	if not ok(g.saga.paid==62 and g.town.data.silver==balance and g.saga.current()==62,"no second award"):return
	await fight42("exit")

func road61(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==15 and g.saga.active and g.saga.current()==61 and g.page=="","arrive from 060"):return
	await patrol61(side)
	await gear61(side)
	await release61(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("NEEDLE34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for mode in 3:
		if not failed.is_empty():break
		direct61=mode==2
		await depart61(mode%2)
		await road61(mode%2)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(stills61==16 and props61[0]!=props61[1] and notes61[0]!=notes61[1],"two visible outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("NEEDLE34 ",count," checks ",transfers60," restores ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
