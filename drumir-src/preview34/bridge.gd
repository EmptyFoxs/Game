extends "res://world.gd"

# A self-contained encounter. The full campaign keeps its own main scene.
const CROSSING_LABEL:="Переправа    ·    DEV2"
var light34:=0
var group34:=false
var software34:=false
var analysis34:=false
var view34:=0
const ANGLE34:=["Общий план","Страж","Гнолл","Мельница","Тропа"]
func view_title34()->String:
	return "Берег" if view34==3 and detail_quality()<2 else ANGLE34[view34]

# Each view uses the same actors, lighting, moving wheel and terrain. Keeping
# the camera fixed while the menu is open makes tier changes comparable.
func inspect34():
	if page!="bridge34":return
	# Widen the lens at the axle, out of the low alder branch. Restore
	# the normal lens before starting a fight or changing the view.
	camera.fov=44. if view34==3 and detail_quality()>=2 else 32.
	if view34==0:
		update_camera(1.)
		return
	var targets:=[Vector3.ZERO,hero.position+Vector3.UP*.97,foes[0].node.position+Vector3.UP*.95,
		Vector3(6.41,-.64,-3.43),Vector3(-.54,.29,-7.66)]
	var offsets:=[Vector3.ZERO,Vector3(3.98,2.34,-3.04),Vector3(4.09,2.34,2.94),
		Vector3(4.45,4.1,5.8),Vector3(3.08,4.06,5.79)]
	if view34==3 and detail_quality()<2:
		targets[3]=Vector3(4.22,.0,-5.24)
		offsets[3]=Vector3(6.1,6.45,9.4)
	var target:Vector3=targets[view34]
	camera.position=target+offsets[view34]
	camera.look_at(target)

var parts34:=[true,true,true,true]
const LAYERS34:=["Река","Листва","Брызги","Искры"]

var result34:=""
var tries34:=0
var elapsed34:=0.
var marker34:=false
const LIGHTS34:=["Полдень","Дождь","Сумерки"]
const DETAIL34:=["Ретро","Средняя","Высокая","Ультра"]

func save_game():
	pass

func tune_rendering():
	super()
	if software34:
		# Software GLES can stall the Android compositor on a cold pipeline.
		# Keep UI resolution, limit only the 3D pass. All presets stay selectable.
		get_viewport().msaa_3d=Viewport.MSAA_DISABLED
		get_viewport().scaling_3d_scale=.72 if quality<=1 else .9
		Engine.max_fps=30

func _ready():
	if OS.has_feature("android"):
		var gpu:=RenderingServer.get_video_adapter_name().to_lower()
		software34="swiftshader" in gpu or "emulator" in gpu or "llvmpipe" in gpu or OS.has_feature("x86_64")
	seed(117)
	save_path="user://bridge34.cfg"
	super()
	draft.job=0
	draft.preset()
	draft.race=0
	draft.dye=0
	build=draft
	town.fresh()
	trail.fresh()
	paths.fresh()
	gear.fresh()
	wild.fresh()
	for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26]:service.fresh()
	display16.adaptive=false
	display16.shadow_mode=0 if software34 else 2
	quality=1 if software34 else 3
	display16.reset()
	hud.touch=true
	reset34()
	if OS.has_feature("web"):_first_frame34()
	print("DEV34_READY ",renderer," ",get_viewport().size," quality=",quality," shadows=",display16.shadow_mode)

func _first_frame34():
	await RenderingServer.frame_post_draw
	print("DEV34_FRAME")

func reset34():
	view34=0
	seed(117)
	quest_taken=true
	gift=-1
	checkpoint=1
	spawn_stage(1)
	for i in range(foes.size()-1,0,-1):
		if group34:
			foes[i].node.position=Vector3(-1.35 if i%2 else 1.37,0,-4.-1.05*i)
			aim(foes[i].node,Vector2.DOWN)
			continue
		foes[i].node.hide()
		foes[i].node.queue_free()
		foes.remove_at(i)
	var f=foes[0]
	f.hp=180 if group34 else 320
	f.maximum=f.hp
	hero.position=Vector3(0,0,1.25)
	f.node.position=Vector3(0,0,-1.25)
	face=Vector2.UP
	aim(hero,face)
	aim(f.node,Vector2.DOWN)
	camera_target=hero.position
	grace=.4
	panel("bridge34")
	illuminate34()

func illuminate34():
	watch.elapsed=[528.,1008.,248.][light34]-wild.travel_time
	watch.tick(.001)
	tune_rendering()
	bridge28._forecast(0.,true)
	bridge28._follow()
	show_parts34()
	inspect34()
	hud.queue_redraw()

func show_parts34():
	abbey.find_child("River",true,false).visible=parts34[0]
	var foliage:Node=abbey.get_node("Riverbank34")
	for batch in foliage.get_children():
		if batch.name!="Rift":batch.visible=parts34[1] and (batch.name!="Osmunda" or detail_quality()==3)
	var spray:Node=abbey.get_node_or_null("Relief24/Mill/Runoff")
	if spray:spray.set_meta(&"dry34",not parts34[2])
	for item in hud.get_parent().get_children():
		if item is Fx:
			item.visible=parts34[3]
			item.set_process(parts34[3])
			for mark in item.marks:mark.visible=false
			if not parts34[3]:item.ribbons.clear_surfaces()
	hud.queue_redraw()

func step(dt:float):
	super(dt)
	elapsed34+=dt
	if elapsed34>=3. and elapsed34-dt<3.:print("DEV34_ACTIVE ",hp," ",hero.position)
	if not marker34 and elapsed34>=20.:
		marker34=true
		print("DEV34_20S ",hp," ",alive_count()," ",Performance.get_monitor(Performance.MEMORY_STATIC))
	if page=="dead":
		result34="Страж пал"
		reset34()

func next_stage():
	result34="Мост удержан"
	reset34()

func _process(dt:float):
	super(dt)
	if page=="bridge34":
		hero.pose(dt,"idle",0.)
		foes[0].node.pose(dt,"idle",0.)
		bridge28.update(minf(dt,.05))

func command(cmd:String,skill_axis:=Vector2.ZERO):
	match cmd:
		"fight34":
			if page!="bridge34":return
			analysis34=false
			view34=0
			inspect34()
			tries34+=1
			elapsed34=0.
			marker34=false
			panel("")
			sound.play("signal")
			print("DEV34_FIGHT ",tries34," ",light34," ",detail_quality())
		"look34":
			if page!="bridge34":return
			view34=(view34+1)%ANGLE34.size()
			analysis34=false
			inspect34()
			hud.queue_redraw()
		"more34":
			analysis34=not analysis34
			hud.queue_redraw()
		"squad34":
			group34=not group34
			result34=""
			reset34()
		"layers0","layers1","layers2","layers3":
			var index:=int(cmd.right(1))
			parts34[index]=not parts34[index]
			show_parts34()
		"shadow34":
			display16.shadow_mode=(display16.shadow_mode+1)%3
			illuminate34()
		"sky34":
			light34=(light34+1)%3
			illuminate34()
		"grade34":
			quality=(quality+3)%4
			display16.reset()
			illuminate34()
		"title","quit","restart","retry","new","profiles","home","pause":
			result34=""
			reset34()
		_:
			if page!="bridge34":super(cmd,skill_axis)

func draw_bridge34(h):
	var w:float=h.size.x
	var y:float=h.size.y
	h.grad(Rect2(0,0,w,168),Color("041117ed"),Color("04111700"),true)
	h.words("Д Р У М И Р    /    0.34   DEV2",Vector2(44,43),18,h.GOLD,h.BODY,0.)
	h.words((view_title34() if view34 else "Переправа") if result34=="" or view34!=0 else result34,Vector2(42,103),48,h.IVORY,h.TITLE,0.)
	h.button("sky34",LIGHTS34[light34],Vector2(w-330,61),198.,false,62.)
	h.button("grade34",DETAIL34[quality],Vector2(w-126,61),182.,false,62.)
	h.button("more34","Закрыть" if analysis34 else "Настройки",Vector2(w-545,61),198.,false,62.)
	if analysis34:
		var x:float=w-238.
		h.draw_rect(Rect2(x-219.,110,438,344),Color("09171bf5"))
		h.words("Тени",Vector2(x-194,163),22,h.IVORY,h.BODY,0.)
		h.button("shadow34",display16.SHADOWS[display16.shadow_mode],Vector2(x+86,154),215.,true,57.)
		h.words("Проверка графики",Vector2(x-194,223),22,h.GOLD,h.BODY,0.)
		for i in 4:
			var title34:String=LAYERS34[i]+("  +" if parts34[i] else "  –")
			h.button("layers%d"%i,title34,Vector2(x-101+(i%2)*202,270.+floori(i*.5)*69),191.,parts34[i],58.)
		h.words("Частота кадров    %d"%Engine.get_frames_per_second(),Vector2(x-194,418),22,h.IVORY,h.BODY,0.)
	h.grad(Rect2(0,y-185,w,185),Color("04111700"),Color("041117f6"),true)
	h.button("look34","Ракурс  ·  "+view_title34()+"  ›",Vector2(200,y-71),326.,false,73.)
	if view34==0 and not analysis34:
		h.words("Перед ударом нажми щит, затем меч",Vector2(44,141),21,h.IVORY,h.BODY,0.)
	h.button("squad34","Отряд гноллов" if group34 else "Поединок",Vector2(w-543,y-71),309.,false,73.)
	h.button("fight34","Вступить в бой" if tries34==0 else "Ещё один бой",Vector2(w-205,y-71),328.,true,79.)
