extends "fang34.gd"

# LUN34_LONG=1 earns the ring in the field. The short route seeds only the
# previous record; all travel and both altar ceremonies use the live controls.
var views46:=0
var echoes46:=[]
var relics46:=[]
func capture44(_label:String,_side:int):pass
func take(label:String):
	if label.begins_with("memory-lun-"):await super.take(label)

func plate46(label:String,side:int):
	if not failed.is_empty():return
	views46+=1
	await take("memory-lun-"+label+"-"+str(side))

func depart46(side:int):
	if OS.get_environment("LUN34_LONG")=="1":
		await road45(side)
		if not failed.is_empty():return
		await menu_action("guide_saga")
		await hit("begin")
		await road(Vector2(282,-218),"pass")
	else:
		save="user://lun46_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
		for n in 46:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=46
		g.saga.field.choice[45]=side
		g.saga.traces[45]=side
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
	if not failed.is_empty():return
	if not ok(l.region==18 and g.saga.field.playing(g.saga) and g.saga.current()==46 and l.saga_site()=="landmark" and g.muted,"first temple"):return
	await venue("landmark")
	if not failed.is_empty():return
	if not ok(("расходится" if side else "синяя жила") in g.saga.field.lun.voice(g.saga),"ring changes introduction"):return
	await plate46("ring",side)
	await hit("water" if side else "silver")

func restore46():
	if not failed.is_empty():return
	var cfg:=ConfigFile.new()
	g.saga.field.lun.write(cfg)
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(disk))
	if not ok(copy!=null and copy.get_value("saga","lun46")==cfg.get_value("saga","lun46"),"DR34 at the altar"):return
	await reload_local()
	if not failed.is_empty():return
	var next:=ConfigFile.new()
	g.saga.field.lun.write(next)
	ok(cfg.get_value("saga","lun46")==next.get_value("saga","lun46"),"spindle and pressure retained")

func trace46(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(g.saga.tracing and not l.sites.has("lun34_dial"),"spindle hidden while consulting"):return
	await press("saga_close")
	await venue("merchant1")
	await press("life_back")
	await venue("companion")
	await press("talk34_read")
	if not ok(g.saga.ready() and g.saga.tracing,"consultation"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	ok(g.saga.decision==side and g.saga.field.playing(g.saga) and g.saga.field.lun.craft==side,"back to ring")

func pace46(point:Vector2):
	if not failed.is_empty():return
	finger(true)
	for k in 220:
		var line:Vector2=point-l._pos()
		if line.length()<.3:break
		var target:Vector3=g.hero.position+Vector3(line.x,0.,line.y)
		var aim:Vector2=g.camera.unproject_position(target)-g.camera.unproject_position(g.hero.position)
		drag.position=stick.position+aim.normalized()*80.
		g.hud._input(drag)
		var was:Vector2=l._pos()
		g.step(1./60.)
		g.update_camera(1./60.)
		local_steps+=1
		if not ok(was.distance_to(l._pos())<.5,"continuous thread"):break
	finger(false)
	for k in 8:g.step(1./60.)
	ok(l._pos().distance_to(point)<.8,"spindle "+str([l._pos(),point]))

func work46(side:int):
	if not failed.is_empty():return
	if side:
		for n in 3:
			await venue("lun34_dial")
			if not failed.is_empty():return
			if n==0:
				await hit("release")
				if not ok(g.saga.field.note!="" and g.saga.field.lun.step==0,"water level rejected"):return
				await hit("raise")
				await hit("resume")
				await restore46()
				await venue("lun34_dial")
				await plate46("height",side)
			for k in [1,3,1][n]:await hit("lower" if n==1 else "raise")
			await hit("release")
			if not ok(g.saga.field.lun.step==n+1 and g.saga.paid==46,"sluice "+str(n)):return
	else:
		await pace46(Vector2(0.,4.24))
		await pace46(Vector2(-3.25,4.24))
		if not ok(g.saga.field.lun.step==1 and g.saga.paid==46,"thread to west"):return
		await restore46()
		await plate46("silver",side)
		await pace46(Vector2(3.25,4.24))
		await pace46(Vector2(0.,4.24))
	if not ok(g.saga.field.lun.step==3 and l.saga_site()=="lun34_altar" and not l.sites.has("lun34_dial"),"altar reached"):return
	await venue("lun34_altar")
	await hit("listen")
	await restore46()
	await venue("lun34_altar")
	await plate46("scratch",side)
	var silver:int=g.town.data.silver
	await hit("paw" if side else "write")
	if not ok(g.saga.receipt and g.saga.paid==47 and g.saga.traces.get(46)==side and g.saga.field.choice.get(46)==side and g.town.data.silver==silver+g.saga.silver(46),"one inscription"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await road(w.center(18)+l.DOOR,"return","door18")
	await reload_local()
	if not failed.is_empty():return
	await revisit("lun34_altar")
	if not ok(g.saga.current()==47 and l.sites.landmark.title==g.saga.field.result(46)[0] and l.sites.lun34_altar.title==l.sites.landmark.title and g.notice==g.saga.field.result(46)[1],"altar remembered"):return
	var mesh:Mesh=l.root.get_node("lun34_altar").mesh
	ok(mesh.get_surface_count()==1 and l.root.has_node("Lait46"),"Lait and the inscription")
	relics46.append(hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	echoes46.append(g.saga.echo(47))
	await plate46("revisit",side)

func route46(side:int):
	await depart46(side)
	await trace46(side)
	await work46(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("LUN34_SHOTS")
	for side in 2:
		await route46(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("LUN34 marks ",relics46," ",echoes46)
		ok(views46==8 and relics46[0]!=relics46[1] and echoes46[0]!=echoes46[1],"two inscriptions")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"eight pictures")
	print("LUN34 ",count," checks ",indoor_loads+restored," restores ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
