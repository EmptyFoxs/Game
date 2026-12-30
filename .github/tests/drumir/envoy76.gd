extends "jade76.gd"

var legs76:=[]
var sailing76:=0
var steps76:=0
var reloaded76:=false

func advance():
	var wet:bool=w.sail()
	var before:Vector2=w.pos()
	g.step(DELTA)
	g.update_camera(DELTA)
	var step:float=before.distance_to(w.pos())
	length_m+=step
	frames+=1
	steps76+=1
	if wet:sailing76+=1
	ok(step<.57 and w.active and g.page=="" and g.hp>0. and w.travel_target==null,"continuous land or water route")

func seam(a:Vector2i,b:Vector2i):
	if a==b:return
	if not ok(w.chunks.has(a) and w.chunks.has(b),"streamed terms"):return
	if w.chunks[a].root.has_node("Soil") and w.chunks[b].root.has_node("Soil"):
		if a.x==b.x or a.y==b.y:super.seam(a,b)
		else:
			var corner:=Vector2i(a.x,b.y)
			if w.chunks.has(corner) and w.chunks[corner].root.has_node("Soil"):super.seam(a,b)

func leave75(side:int):
	await road(w.center(13)+Vector2(-1,14),"Arha roadside")
	await road(w.center(13)+l.DEPTH,"Arha entry","depth13")
	await inside_walk("witness34")
	await press("saga_sign_cover")
	await press("saga_sign_lower")
	await press("saga_sign_right" if side==0 else "saga_sign_left")
	if not ok(l.sites.has(Mirror.PASSAGE),"chalk passage after adjusting the shield"):return
	var passage:Vector2=l.sites[Mirror.PASSAGE].pos
	await inside_walk(Mirror.PASSAGE)
	if not ok(l._pos().distance_to(passage)<2.3 and g.saga.receipt,"walked out of the shield shadow"):return
	await press("saga_next")
	await press("saga_close")
	await inside_walk("exit")
	if l.active:await venue("exit")

func cross76(side:int):
	var a:Vector2=w.pos()
	var b:Vector2=w.center(33)+Vector2(6.,11.)
	var old:=length_m
	var span:=ceili(a.distance_to(b)/53.)
	reloaded76=false
	var start_sea:=sailing76
	for i in range(1,span+1):
		await road(a.lerp(b,float(i)/span),"Envoy road "+str(i))
		if not failed.is_empty():return
		if w.sail() and not reloaded76:
			await resume76()
			await take("memory-lun-envoy-sea-"+str(side))
		if i==span:await take("memory-lun-envoy-road-"+str(side))
	if not ok(reloaded76 and sailing76-start_sea>110 and length_m-old>1000. and not w.sail(),"sailed and landed before walking to the castle"):return
	await player76(side)
	if failed.is_empty():legs76.append(length_m-old)

func resume76():
	var at:Vector2=w.pos()
	var prior:Dictionary=g.saga.witness.history.duplicate(true)
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save at sea"):return
	var code:String=g.profiles.transfer.encode(cfg)
	var restored=g.profiles.transfer.decode(code)
	if not ok(code.begins_with("DR34") and restored!=null and restored.save(save)==OK,"transfer at sea"):return
	await retire()
	await launch()
	await press("continue")
	reloaded76=ok(w.active and w.sail() and at.distance_to(w.pos())<.47 and prior==g.saga.witness.history,"position and Arha record stay intact at sea")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://envoy76_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 75:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=75
		g.saga.witness.history[g.saga.witness.Lathe74.KEY]=[14,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(-10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await leave75(side)
		if failed.is_empty():await cross76(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if legs76.size()!=2:failed.append("two routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=8:failed.append("eight frames")
	print("ENVOY76 ",count," checks ",length_m," m ",sailing76," boat frames ",steps76," outdoor frames ",taps," taps ",legs76," ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
