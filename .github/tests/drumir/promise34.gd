extends "lun34.gd"

# PROMISE34_LONG earns 046 at the First Temple. Otherwise only history
# through 046 is seeded. No position, inventory, mood or progress writes
# occur after the first departure from the title.
const Promise47=preload("res://saga/promise34.gd")
var photos47:=0
var heard48:=[]
var altars47:=[]
var shadows47:=[]
var caves47:=[]
var no46:=OS.get_environment("PROMISE34_BARE")=="1"
func plate46(_label:String,_side:int):pass

func image47(label:String,side:int):
	if not failed.is_empty():return
	photos47+=1
	await take("memory-lun-vow-"+label+"-"+str(side))

func restore47():
	if not failed.is_empty():return
	var pos:Vector2=l._pos()
	var room:String=l.kind
	var expected:=ConfigFile.new()
	g.saga.field.promise47.write(expected)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"disk at Bastion"):return
	var t47=g.profiles.transfer
	var code:String=t47.encode(cfg)
	var copy=t47.decode(code)
	if not ok(code.begins_with("DR34") and copy and copy.get_value("saga","promise47")==expected.get_value("saga","promise47") and copy.get_value("saga","work34")==cfg.get_value("saga","work34"),"DR34 preserves both tasks"):return
	await retire()
	await launch()
	await press("continue")
	if not ok(l.active and l.kind==room and l._pos().distance_to(pos)<.51,"same place and room"):return
	indoor_loads+=1
	var after:=ConfigFile.new()
	g.saga.field.promise47.write(after)
	ok(after.encode_to_text()==expected.encode_to_text(),"position on threshold restored")

func depart47(side:int):
	if OS.get_environment("PROMISE34_LONG")=="1" and not no46:
		await route46(side)
		if not failed.is_empty():return
		await venue("exit")
		await road(Vector2(254,-136),"west")
		await road(Vector2(79,-58),"track")
		await road(Vector2(-24,-130),"north")
	else:
		save="user://vow47_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
		for i in 47:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=47
		if not no46:
			g.saga.field.choice[46]=side
			g.saga.traces[46]=side
		g.saga._prepare()
		await press("world_open")
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		if not g.muted:await press("sound")
		await road(Vector2(-24,24),"edge")
		await road(Vector2(-24,-130),"road27")
	await road(Vector2(-22,-253),"carts")
	await road(w.center(27)+l.DOOR,"bastion","door27")
	if not failed.is_empty():return
	if not ok(g.muted and l.active and l.region==27 and g.saga.current()==47,"arrived in silence"):return
	await menu_action("guide_saga")
	if g.hud.zones.has("saga_play"):await press("saga_play")
	await hit("begin")
	if not ok(l.saga_site()=="landmark" and l.root.has_node("Priest47") and l.root.get_node("Priest47").who=="Лаит","first petitioner"):return
	await venue("landmark")
	if not failed.is_empty():return
	if not ok(not g.saga.ready() and g.saga.field.promise47.mode<0 and g.page=="saga","no automatic credit"):return
	await image47("promise",side)
	await hit("release" if side else "lead")
	await restore47()
	if not ok(l.saga_site()=="temple" and g.saga.field.promise47.mode==side and not l.root.has_node("Priest47"),"stone carried to altar"):return

func cellar47(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("cellar")
	await venue(ITEM)
	if not ok(g.saga.witness.here(g.saga) and g.saga.witness.key(g.saga)==189,"sulphur trace"):return
	await press("saga_sign_silk")
	await press("saga_sign_1")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"one test cannot identify crack"):return
	await restore47()
	if not ok(g.saga.witness.progress.get(189)==1 and g.saga.field.promise47.phase==Promise47.CARRIED,"independent state"):return
	await venue(ITEM)
	await press("saga_sign_flour")
	await press("saga_sign_0" if no46 else "saga_sign_1")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"wrong channel"):return
	await image47("crack",side)
	await press("saga_sign_"+str(1 if no46 else side*2))
	if not ok(g.saga.tracing and g.saga.ready() and g.saga.main_count==0,"only the trace"):return
	await press("saga_care" if not side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	if not ok(l.saga_site()=="temple" and g.saga.decision==side,"resume stone"):return

func walk47(side:int):
	if not failed.is_empty():return
	await venue("temple")
	await venue(Promise47.DOOR)
	if not ok(not g.saga.ready() and g.saga.field.promise47.phase==Promise47.CARRIED and l.root.has_node(Promise47.NAME),"altar visitor"):return
	await hit("open")
	if not failed.is_empty():return
	if not ok(l.root.has_node(Promise47.DOG) and l.valid(Promise47.AT,.345) and l.valid(Promise47.END,.345) and l.clear_path(Promise47.AT,Promise47.END,.36) and l.valid(Promise47.SIDE,.32),"aisle and endpoints"):return
	var dog=l.root.get_node(Promise47.DOG)
	if not ok(dog.get_child_count()==2 and dog.get_child(0).mesh.get_surface_count()==1 and dog.get_child(1).mesh.get_surface_count()==1,"two diagonal pairs"):return
	shadows47.append(hash(dog.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	if side:
		await pace46(Promise47.SIDE)
		for j in 20:g.step(1./60.)
		await pace46(Vector2(-.2,2.89))
	else:
		await pace46(Vector2(-.65,1.87))
		for j in 19:g.step(1./60.)
		await pace46(Vector2(-.65,2.74))
	var stopped:float=g.saga.field.promise47.distance
	for j in 58:g.step(1./60.)
	if not ok(stopped>.1 and stopped<4.6 and g.saga.field.promise47.distance==stopped and not g.saga.ready() and g.saga.paid==47,"hesitation "+str([stopped,g.saga.field.promise47.distance,g.face,l._pos()])):return
	for leg in dog.get_children():
		if not ok(absf(leg.basis.y.z)<.001 and absf(leg.position.y-.509)<.002,"paws settle on carpet"):return
	await image47("pause",side)
	await restore47()
	if not failed.is_empty():return
	if not ok(absf(g.saga.field.promise47.distance-stopped)<.001 and g.saga.paid==47,"resume frozen hound"):return
	await pace46(Promise47.SIDE if side else Vector2(-.21,-.84))
	for j in 185:g.step(1./60.)
	if not ok(g.saga.field.promise47.phase==Promise47.HOME and l.saga_site()==Promise47.ALTAR and g.saga.paid==47,"crossing "+str([l._pos(),g.face,g.saga.field.promise47.distance])):return
	await image47("altar",side)
	await restore47()
	if not failed.is_empty():return
	if not ok(l.root.get_node(Promise47.DOG).position.distance_to(g.floor_pos(Promise47.END))<.02,"dog at threshold"):return
	await venue(Promise47.ALTAR)
	if not failed.is_empty():return
	var silver:int=g.town.data.silver
	await hit("home")
	if not ok(g.saga.receipt and g.saga.paid==48 and g.saga.traces.get(47)==side and g.saga.field.choice.get(47)==side and g.town.data.silver==silver+g.saga.silver(47),"one delivery"):return
	await press("saga_next")
	await press("saga_close")

func return47(side:int):
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	await road(w.center(27)+l.DOOR,"revisit","door27")
	await reload_local()
	if not failed.is_empty():return
	if not ok(g.saga.current()==48 and l.sites.landmark.title==Promise47.TITLES[side] and g.saga.field.choice.get(47)==side,"plaza remembers"):return
	heard48.append(g.saga.echo(48))
	await venue("cellar")
	await revisit(ITEM)
	if not ok(l.sites[ITEM].title==Promise47.TRACE[side],"trace remains"):return
	caves47.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("exit")
	await venue("temple")
	await revisit(Promise47.ALTAR)
	if not ok(g.notice==Promise47.LORE[side] and not l.root.has_node(Promise47.DOG) and g.saga.paid==48,"no repeat"):return
	altars47.append(shape42(Promise47.ALTAR))
	await image47("return",side)

func road47(side:int):
	await depart47(side)
	await cellar47(side)
	await walk47(side)
	await return47(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("PROMISE34_SHOTS")
	for side in 2:
		await road47(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		for arr in [heard48,altars47,shadows47,caves47]:ok(arr.size()==2 and arr[0]!=arr[1],"different branches")
		ok(photos47==10,"review moments")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==10,"ten frames")
	print("PROMISE34 ",count," checks ",indoor_loads," restores ",length_m," m ",taps," taps ",local_steps," indoor ticks ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
