extends "wide153.gd"

# Both profiles start at the canyon before opening chapter 157. After that,
# only the touch stick and HUD buttons can move the hero or affect the water.
const Foam=preload("res://saga/foam157.gd")
var results157:=[]

func take(label:String):
	if not failed.is_empty() or capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	if label.trim_prefix("foam157-") not in ["leak","clay","return-0","wave","net","lift","return-1"]:return
	g.update_camera(1.)
	g.hud.queue_redraw()
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func transfer157():
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var target:Vector2=l.saga_world_point()
	var cash:int=g.town.data.silver
	var n:=Foam.stage(g.saga)
	var record=g.saga.witness.history.get(Foam.KEY)
	var decision:int=g.saga.decision
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save in canyon"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var restored=codec.decode(code)
	if not ok(code.begins_with("DR34.") and restored!=null,"decode in canyon"):return
	await retire()
	if not ok(restored.save(save)==OK,"restore in canyon"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and not l.active and w.pos().distance_to(p)<.4 and w.travel_target==null,"resume at same position"):return
	if not ok(l.saga_world_point()==target and g.saga.paid==157 and g.town.data.silver==cash,"objective and coins"):return
	ok(Foam.stage(g.saga)==n and g.saga.witness.history.get(Foam.KEY)==record and g.saga.decision==decision and not g.saga.ready(),"net, evidence and answer")

func act157(j:int,label:String):
	await road(w.center(10)+Foam.OFFSETS[j],"foam157-"+label,Foam.SITES[j])

func switch157():
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var n:=Foam.stage(g.saga)
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(not g.saga.tracing and not g.saga.ready(),"optional branch left without credit"):return
	for key in Foam.SITES:
		if not ok(not w.objs[key].node.visible,"hidden while working for Aule "+key):return
	await press("saga_trace")
	await press("saga_close")
	if not ok(w.pos()==p and w.travel_target==null and Foam.stage(g.saga)==n,"free return from the journal"):return
	for key in Foam.SITES:
		if not ok(w.objs[key].node.visible,"visible on resuming "+key):return

func expect157(n:int)->bool:
	return failed.is_empty() and ok(Foam.live(g.saga) and Foam.stage(g.saga)==n and g.page=="" and not g.saga.ready() and not g.saga.witness.history.has(629),"expected "+str(n)+" got "+str(Foam.stage(g.saga))+" "+g.notice)

func journey157(side:int):
	var entry:Vector2=w.pos()
	await menu_action("guide_saga")
	for cmd in ["saga_play","saga_trace","saga_close"]:await press(cmd)
	if not ok(w.pos()==entry and w.travel_target==null and Foam.live(g.saga) and w.objs.has_all(Foam.SITES),"journal starts trace on foot"):return
	g.saga.signal_event("gather",10,"0")
	if not expect157(0):return
	await act157(3,"dry-"+str(side))
	if not expect157(0):return
	if side==0:
		await act157(2,"leak")
		if not expect157(0):return
		await act157(1,"clay")
		if not expect157(Foam.CLAY):return
		await act157(2,"washed")
		if not expect157(0):return
		await act157(1,"second")
		await switch157()
		await transfer157()
		if not expect157(Foam.CLAY):return
		await road(w.center(10)+Vector2(0,-20),"foam157-north")
		if not expect157(Foam.CLAY):return
		await act157(2,"seal")
	else:
		await act157(0,"valve")
		if not expect157(Foam.FLOW):return
		for i in 60:advance()
		var crest=w.objs[Foam.SITES[0]].crest
		if not ok(crest.is_visible_in_tree() and crest.position.z>2. and crest.position.z<4.,"moving foam"):return
		await take("foam157-wave")
		for i in 190:advance()
		if not expect157(0):return
		await act157(0,"again")
		await act157(3,"net")
		if not expect157(Foam.NET):return
		await road(w.center(10)+Vector2(0,-16),"foam157-dropped")
		if not expect157(0):return
		await act157(0,"release")
		await act157(3,"catch")
		if not expect157(Foam.NET):return
		await transfer157()
		if not expect157(Foam.NET):return
		for i in 165:advance()
		if not expect157(Foam.CAUGHT):return
		await switch157()
		await transfer157()
		if not expect157(Foam.CAUGHT):return
		await act157(3,"lift")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(629)==[10,"city",side] and not g.saga.witness.progress.has(629),"outcome "+str(side)):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and not g.saga.ready(),"independent journal decision"):return
	var cash:int=g.town.data.silver
	await transfer157()
	if not failed.is_empty():return
	await act157(2+side,"return-"+str(side))
	if not ok(g.notice==Foam.AFTER[side] and g.town.data.silver==cash and not g.saga.ready(),"proof on return without payment"):return
	var meshes:=[]
	for j in [2,3]:meshes.append(hash(w.objs[Foam.SITES[j]].node.get_node("Channel").mesh.get_faces()))
	if side:ok(meshes[0]!=results157[0] and meshes[1]!=results157[1],"changed braces and outfall")
	results157=meshes
	print("FOAM157 ",side," ",g.notice," DR34 ",reloads," taps ",taps)

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://foam157_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 157:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[624]=[3,"dungeon",side]
		g.saga.paid=157
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(0,-3))
		await journey157(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("FOAM157 ",count," checks ",length_m," m ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
