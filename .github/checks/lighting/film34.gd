extends SceneTree
# 21 s of the bridge encounter. The camera, encounter placement and input
# schedule are scripted. Wind-ups, contacts, reaction and AI use world.step.
const DT:=1./60.
const SIZE:=Vector2i(960,540)
const FRAMES:=315
var folder:=OS.get_environment("FILM34")
var g
var enemy:Dictionary
var parried:=-1
var answered:=false
var marked_hp:=0.
var saved:=0
var failed:=false
var focus:=Vector3.ZERO
var skirmish:=false

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if not ok:
		failed=true
		push_error("FILM34 "+label)

func prepare():
	seed(117)
	root.size=SIZE
	g=load("res://world.tscn").instantiate()
	g.save_path="user://film34_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=0
	g.draft.preset()
	g.draft.race=0
	g.draft.dye=0
	g.command("enter")
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hud.touch=true
	g.hud.hide() # Keep the separate layer for trails and sparks.
	g.hud.set_process(false)
	g.hero.position=Vector3.ZERO
	g.gift=-1
	g.watch.elapsed=528.-g.wild.travel_time
	g.watch.tick(.001)
	g.bridge28._forecast(0.,true)
	g.bridge28._follow()
	g.tune_rendering()
	enemy=g.foes[0]
	enemy.node.position=Vector3.FORWARD*1.22
	enemy.maximum=230.
	enemy.hp=enemy.maximum
	g.aim(enemy.node,Vector2.DOWN)
	for i in range(1,g.foes.size()):
		var f=g.foes[i]
		f.node.position=Vector3(-1.35 if i%2 else 1.37,0,-4.-1.05*i)
		g.aim(f.node,Vector2.DOWN)
		f.cool=.87+.4*i
		f.maximum=395. if f.kind=="archer" else 450.
		f.hp=f.maximum
	# Hold the formation for the opening travelling shot.
	g.grace=2.49
	g.update_camera(1.)
	await process_frame

func play_input(tick:int):
	if tick==150:g.windup(enemy,Vector2.DOWN)
	if tick<150:return
	if parried<0:
		if enemy.wind<=enemy.duration*.42 and g.state=="idle":
			g.action(1,Vector2.UP)
		return
	if tick==parried+9:
		g.action(0,Vector2.UP)
		check(g.hero_hit.has("reply_id"),"fresh reply")
	if tick<parried+45:return
	g.move_dir=Vector2.ZERO
	if g.state not in ["idle","run"]:return
	var best:=INF
	var heading:=Vector2.UP
	var guard:=Vector2.ZERO
	for f in g.foes:
		if f.dead:continue
		var distance:float=g.hero.position.distance_to(f.node.position)
		var aim:Vector2=g.xz(g.hero.position).direction_to(g.xz(f.node.position))
		if f!=enemy and distance<2.45:skirmish=true
		if distance<best:
			best=distance
			heading=aim
		if distance<1.88 and f.wind>0. and f.get("style","")=="cleave" and f.wind/f.duration<.45:
			guard=aim
	if not guard.is_zero_approx() and g.cooldown[1]<=0.:
		g.action(1,guard)
	elif best<1.67:g.action(0,heading)
	elif best<INF:g.move_dir=heading

func shoot(frame:int):
	var time:=frame/15.
	var pos:Vector3=g.hero.position
	var goal:=pos+Vector3.UP*.94
	var offset:Vector3
	if time<2.6:
		var u:=smoothstep(0.,2.6,time)
		goal+=Vector3(0.,-.23,-.61)
		offset=Vector3(3.14,6.08,7.15).lerp(Vector3(1.86,2.28,3.98),u)
	elif time<4.8:
		goal+=Vector3(0.,.20,-.62)
		offset=Vector3(3.41,1.76,1.59-.51*(time-2.6))
	elif time<9.:
		goal+=Vector3(0.,-.14,-.94)
		offset=Vector3(-2.39,3.82,5.51).lerp(Vector3(1.23,4.14,5.26),smoothstep(4.8,9.,time))
	elif time<14.:
		offset=Vector3(3.66,4.73,3.66).lerp(Vector3(2.5,2.67,3.56),smoothstep(9.,14.,time))
	else:
		offset=Vector3(2.56,4.39,5.04).lerp(Vector3(5.3,8.3,8.5),smoothstep(14.,21.,time))
	if frame in [0,39,72,135,210]:focus=goal
	else:focus=focus.lerp(goal,.32)
	g.camera.fov=32.
	g.camera.position=focus+offset
	g.camera.look_at(focus)

func run():
	var render:=DisplayServer.get_name()!="headless"
	if render:
		check(folder!="" and DirAccess.make_dir_recursive_absolute(folder)==OK,"output folder")
		if failed:
			quit(1)
			return
	await prepare()
	for frame in FRAMES:
		for sub in 4:
			var tick:=frame*4+sub
			play_input(tick)
			g.step(DT)
			g.update_camera(DT)
			if parried<0 and enemy.get("connected",false):
				parried=tick
				marked_hp=enemy.hp
				check(g.reply33.ready(g) and g.state=="block" and g.hp==g.max_hp,"swept parry")
			if parried>=0 and tick==parried+42:
				answered=enemy.hp<marked_hp
		shoot(frame)
		if frame%45==0:print("FILM34 frame ",frame," actor ",g.hero.position," enemies ",g.alive_count()," page ",g.page)
		if render:
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			check(image!=null and not image.is_empty() and image.get_size()==SIZE,"frame %d"%frame)
			if not failed:
				check(image.save_jpg(folder+"/%04d.jpg"%frame,.94)==OK,"write %d"%frame)
				saved+=1
			await process_frame
		elif frame%30==0:await process_frame
		if failed:break
	check(not render or saved==FRAMES,"frame count")
	check(parried>=0 and answered and skirmish,"parry, follow-up, reinforcements")
	check(g.hp>0 and g.page=="","fight remained live")
	g.queue_free()
	await process_frame
	if not failed:print("FILM34 OK")
	quit(int(failed))
