extends "res://world.gd"

# A self-contained encounter. The full campaign keeps its own main scene.
var build_label:=str(ProjectSettings.get_setting("application/config/version")).get_slice("-",1).to_upper()
var crossing_label:="Переправа    ·    "+build_label
var leaving34:=false
var walking34:=false
var guided34:=false
var light34:=0
var bare34:=true
var group34:=false
var lineup34:=0
const LINEUPS34:=["Поединок","Трое и лучник","Трое в ближнем бою"]
var software34:=false
var analysis34:=false
var view34:=0
const ANGLE34:=["Общий план","Страж","Гнолл","Мельница","Тропа","Плащ","Лучник"]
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
	var targets:=[Vector3.ZERO,hero.position+Vector3.UP*.92,foes[0].node.position+Vector3.UP*.95,
		Vector3(6.41,-.64,-3.43),Vector3(-.54,.29,-7.66),hero.position+Vector3.UP*1.02,
		foes.back().node.position+Vector3.UP*.93]
	var offsets:=[Vector3.ZERO,Vector3(3.22,1.67,-4.11),Vector3(3.02,1.72,3.84),
		Vector3(4.45,4.1,5.8),Vector3(3.08,4.06,5.79),Vector3(2.47,2.4,4.59),Vector3(-3.52,2.13,3.72)]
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

# Skip creation of a temporary hero, an NPC and the campaign editor during
# browser startup. The preview has its own fixed roster and no save files.
func begin_creation():
	draft.preset()

func _ready():
	if OS.has_feature("android"):
		var gpu:=RenderingServer.get_video_adapter_name().to_lower()
		software34="swiftshader" in gpu or "emulator" in gpu or "llvmpipe" in gpu or OS.has_feature("x86_64")
	seed(117)
	save_path="user://bridge34.cfg"
	quality=1 if software34 else 3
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

# Use the normal spawn pipeline, including contact shadows and combat state.
func make_actor(kind:String,p:Vector2):
	var actor=super(kind,p)
	if kind=="hero":actor.set_meta(&"bare34",bare34)
	return actor

func deploy_group():
	if stage!=1:
		super()
		return
	if walking34:return
	var first=spawn_enemy("knight",0.,-1.25)
	first.hp=180 if group34 else 320
	first.maximum=first.hp
	if group34:
		spawn_enemy("knight",-1.35,-4.75)
		spawn_enemy("knight",1.37,-5.38)
		if lineup34==1:spawn_enemy("archer",-.45,-7.15)

func reset34():
	walking34=false
	guided34=false
	destination=null
	zoom_to=1.
	lens=1.
	view34=0
	seed(117)
	quest_taken=true
	gift=-1
	checkpoint=1
	spawn_stage(1)
	var f=foes[0]
	hero.position=Vector3(0,0,1.25)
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
	abbey.get_node("Brink34").visible=parts34[1]
	for batch in foliage.get_children():
		if batch.name=="Rift":continue
		var fine:=batch.name=="Osmunda" or String(batch.name).begins_with("Ultra")
		batch.visible=parts34[1] and (not fine or detail_quality()==3)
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
	if walking34:
		step_walk34(dt)
		return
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
		for f in foes:f.node.pose(dt,"idle",0.)
		bridge28.update(minf(dt,.05))

# Keep the old controller out of the campaign. The callback belongs to
# the script rather than the disposed preview instance.
static func campaign_ready34(tree:SceneTree):
	var game=tree.current_scene
	if game==null or game.scene_file_path!="res://world.tscn":return
	await tree.process_frame
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	if is_instance_valid(game) and game.page in ["create","title"] and game.hud.is_visible_in_tree():
		print("DEV34_CAMPAIGN ",game.page," ",game.hud.size)

func report_menu34():
	# A command can run before this frame's layout. Wait for the HUD to own
	# the new touch zones before the next browser input.
	if OS.has_feature("web"):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	if page=="bridge34" and not leaving34:print("DEV34_MENU")

func enter_campaign34():
	var tree:=get_tree()
	var ready34:=campaign_ready34.bind(tree)
	tree.scene_changed.connect(ready34,CONNECT_ONE_SHOT)
	var err:=tree.change_scene_to_file("res://world.tscn")
	if err!=OK:
		tree.scene_changed.disconnect(ready34)
		leaving34=false
		result34="Повтори вход"
		hud.queue_redraw()
		push_error("DEV34 campaign load "+error_string(err))

func command(cmd:String,skill_axis:=Vector2.ZERO):
	if leaving34:return
	match cmd:
		"campaign34":
			if page!="bridge34" or analysis34:return
			leaving34=true
			hud.release_all()
			hud.queue_redraw()
			enter_campaign34.call_deferred()
		"helm34":
			if page!="bridge34" or detail_quality()<2:return
			bare34=not bare34
			hero.set_meta(&"bare34",bare34)
			hero.refit_sculpt24()
			print("DEV34_BARE ",bare34)
			hud.queue_redraw()
		"walk34":
			if page=="bridge34":begin_walk34()
		"pace34":
			if not walking34:return
			if guided34 or destination!=null:
				guided34=false
				destination=null
			else:
				guided34=true
				if arrived34:
					forward34=not forward34
					arrived34=false
		"lens34":
			if not walking34:return
			lens34=(lens34+1)%3
			zoom_to=[1.,.65,1.32][lens34]
			print("DEV34_LENS ",lens34)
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
			view34=(view34+1)%(ANGLE34.size() if lineup34==1 else ANGLE34.size()-1)
			print("DEV34_VIEW ",view34)
			analysis34=false
			inspect34()
			hud.queue_redraw()
		"more34":
			analysis34=not analysis34
			hud.queue_redraw()
		"squad34":
			if page!="bridge34":return
			lineup34=(lineup34+1)%LINEUPS34.size()
			group34=lineup34!=0
			print("DEV34_LINEUP ",lineup34)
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
			print("DEV34_SKY ",light34)
		"grade34":
			quality=(quality+3)%4
			display16.reset()
			illuminate34()
		"title","quit","restart","retry","new","profiles","home","pause":
			result34=""
			reset34()
			report_menu34()
		_:
			if page!="bridge34":super(cmd,skill_axis)

func draw_bridge34(h):
	var w:float=h.size.x
	var y:float=h.size.y
	h.grad(Rect2(0,0,w,168),Color("041117ed"),Color("04111700"),true)
	h.words("Д Р У М И Р    /    0.34   "+build_label,Vector2(44,43),18,h.GOLD,h.BODY,0.)
	h.words((view_title34() if view34 else "Переправа") if result34=="" or view34!=0 else result34,Vector2(42,103),48,h.IVORY,h.TITLE,0.)
	h.button("sky34",LIGHTS34[light34],Vector2(w-330,61),198.,false,62.)
	h.button("grade34",DETAIL34[quality],Vector2(w-126,61),182.,false,62.)
	h.button("more34","Закрыть" if analysis34 else "Настройки",Vector2(w-545,61),198.,false,62.)
	if not analysis34:
		h.button("campaign34","Открываем…" if leaving34 else "Кампания",Vector2(w-162,152),254.,true,78.)
	if not analysis34 and detail_quality()>=2 and view34 in [1,5]:
		h.button("helm34","Надеть шлем" if bare34 else "Снять шлем",Vector2(147,170),213.,false,75.)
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
	h.button("look34","Ракурс  ·  "+view_title34()+"  ›",Vector2(189,y-71),314.,false,78.)
	h.button("walk34","Пройти долину",Vector2(473,y-71),218.,false,78.)
	if view34==0 and not analysis34:
		h.words("Перед ударом нажми щит, затем меч",Vector2(44,141),21,h.IVORY,h.BODY,0.)
	h.button("squad34",LINEUPS34[lineup34]+"  ›",Vector2(w-538,y-71),282.,false,78.)
	h.button("fight34","Вступить в бой" if tries34==0 else "Ещё один бой",Vector2(w-205,y-71),328.,true,79.)

# The path uses the existing walkable banks, the plank deck and the camp.
# Ordinary movement, collision and the camera remain live in both directions.
const Trail34=preload("res://bank34/trail.gd")
const SOUTH34:=Trail34.SOUTH
const NORTH34:=Trail34.NORTH
const TRAIL34:=Trail34.WALK
var lens34:=0
var forward34:=true
var arrived34:=false
var still34:=0.

func begin_walk34():
	analysis34=false
	walking34=true
	forward34=true
	guided34=true
	arrived34=false
	still34=0.
	lens34=0
	camera.fov=32.
	spawn_stage(1)
	hero.position=floor_pos(SOUTH34)
	face=SOUTH34.direction_to(TRAIL34[1])
	aim(hero,face)
	camera_target=hero.position
	panel("")
	illuminate34()
	update_camera(1.)
	print("DEV34_WALK ",hero.position)

func tap(pos:Vector2):
	if not walking34:
		super(pos)
		return
	var point:=ground(pos)
	if not in_bounds(point,body_radius(hero)):return
	guided34=false
	destination=point
	ring(point,.26,Color("edd494"),.52)

func step_walk34(dt:float):
	var foot:=xz(hero.position)
	if hud.stick_id!=-20 or not move_dir.is_zero_approx():
		guided34=false
		destination=null
	if guided34:
		# Rejoin the trail ahead of the player after a manual detour.
		var sign_z:float=-1. if forward34 else 1.
		destination=NORTH34 if forward34 else SOUTH34
		for k in TRAIL34.size():
			var node:Vector2=TRAIL34[k if forward34 else -1-k]
			if (node.y-foot.y)*sign_z>.44:
				destination=node
				break
	super.step(dt)
	var now:=xz(hero.position)
	if guided34 and now.distance_to(NORTH34 if forward34 else SOUTH34)<.22:
		arrived34=true
		guided34=false
		destination=null
		print("DEV34_ARRIVED ",forward34," ",now)
	if destination!=null and now.distance_squared_to(foot)<.0000002:
		still34+=dt
		if still34>.56:
			guided34=false
			destination=null
	else:still34=0.

func draw_walk34(h):
	var w:float=h.size.x
	var y:float=h.size.y
	var z:float=hero.position.z
	var place:="Южный берег" if z>6.25 else ("Переправа" if z> -6.25 else ("Лесная тропа" if z> -12. else "Лагерь гноллов"))
	h.grad(Rect2(0,0,w,156),Color("041117e9"),Color("04111700"),true)
	h.words(place,Vector2(42,66),37,h.IVORY,h.TITLE,0.)
	var course:=clampf(inverse_lerp(SOUTH34.y,NORTH34.y,z),0.,1.)
	h.draw_line(Vector2(45,92),Vector2(343,92),h.INK,7.)
	h.draw_line(Vector2(45,92),Vector2(45+298*course,92),h.GOLD,4.)
	for post in [SOUTH34.y,6.25,-6.25,NORTH34.y]:
		h.gem(Vector2(45+298*inverse_lerp(SOUTH34.y,NORTH34.y,post),92),5,h.IVORY)
	h.gem(Vector2(45+298*course,92),8,h.GOLD)
	h.button("sky34",LIGHTS34[light34],Vector2(w-555,61),197.,false,73.)
	h.button("lens34",["Камера · Обычно","Камера · Близко","Камера · Далеко"][lens34],Vector2(w-322,61),232.,false,73.)
	h.button("pause","К бою",Vector2(w-111,61),155.,false,73.)
	h.controls(true)
	var label:="Остановиться" if guided34 or destination!=null else ("Пойти обратно" if arrived34 else "Идти по тропе")
	h.button("pace34",label,Vector2(w-189,y-73),313.,true,79.)
