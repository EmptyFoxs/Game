extends SceneTree

const PROFILE:="user://drumir_mounts_qa.cfg"
const WATER:=Vector2(-420,16)
var g
var s
var w
var checks:=0
var failed:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/"+label+".png")

func press(cmd:String):
	await frames()
	check(g.hud.zones.has(cmd),"Missing button "+cmd)
	if not g.hud.zones.has(cmd):return
	var box:Rect2=g.hud.zones[cmd]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"Off-screen button "+cmd)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=1
		e.position=box.get_center()
		e.pressed=down
		g.hud._input(e)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=PROFILE
	root.add_child(g)
	s=g.stable
	w=g.wild
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	await frames()

func remove_profile():
	for path in [PROFILE,PROFILE+".profiles"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func ticks(n:int):
	for i in n:g.step(1./60.)

func run():
	remove_profile()
	await spawn()
	g.command("enter")
	w.enter(w.START)
	var cfg:=ConfigFile.new()
	s.read_save(cfg)
	check(s.saddle==0 and s.ship==0 and is_equal_approx(s.adjust_speed(1.),1.),"Old saves start on foot")
	cfg.set_value("transport","saddle",2)
	cfg.set_value("transport","ship",255)
	cfg.set_value("transport","rank3",-3)
	cfg.set_value("transport","rank2",99)
	s.read_save(cfg)
	check(s.saddle==0 and s.ship==0 and s.levels==s.INITIAL,"Reject invalid unlocks")
	g.town.data.silver=9
	await press("stable_open")
	check(g.page=="stable" and paused,"Stable pauses the world")
	await press("stable_use")
	check(s.error and s.levels[1]==-1 and g.town.data.silver==9,"No free horse")
	g.town.data.silver=600
	g.gear.materials=[5,9,3,7,9,5]
	await press("stable_use")
	check(s.saddle==1 and g.town.data.silver==590,"Buy and equip horse")
	await press("stable_upgrade")
	await press("stable_upgrade")
	g.command("stable_upgrade")
	check(s.levels[1]==2 and g.gear.materials[0]==0 and g.gear.materials[2]==0,"Two upgrades spend only the required stock")
	await snap("horse-preview")
	await press("stable_back")
	check(s.is_mounted() and g.hero._seated and s.steed.mount.visible,"World rider and mount visible")
	check(is_equal_approx(s.adjust_speed(1.),1.38),"Upgraded horse affects real movement")
	var foot:Vector3=s.steed.legs[0][5].position
	g.move_dir=Vector2.DOWN
	ticks(5)
	check(not g.hero.stepped and not g.hero._taking_step and g.hero._seated,"No footstep on horseback")
	check(foot.distance_to(s.steed.legs[0][5].position)>.02,"Animated hoof")
	await snap("horse-world")
	g.move_dir=Vector2.ZERO
	g.begin_swing(Vector2.LEFT)
	ticks(1)
	check(not g.hero._seated and not s.steed.mount.visible,"Automatic dismount for combat")
	check(g.hero._rig.get_bone_pose_scale(g.hero._sword).x>.6,"Weapon returned to hand")
	ticks(130)
	check(g.hero._seated and s.steed.mount.visible,"Remount after combat")
	await press("stable_open")
	await press("stable_2")
	await press("stable_use")
	g.command("stable_upgrade")
	check(s.levels[2]==0 and s.error,"Insufficient hides")
	await press("stable_rotate")
	await snap("stag-preview")
	await press("stable_back")
	var old=s.steed.mount
	w.enter(WATER)
	check(w.sail() and not s.is_mounted() and not old.is_visible_in_tree(),"Hide mount on a direct area change")
	check(g.hero._seated and not g.hero.get_node("Contact").visible,"Boat hides contact shadow")
	check(w.sea.hull==0 and s.ship_kind()=="Лодка" and is_equal_approx(s.adjust_speed(1.),1.),"Default dinghy has no hull bonus")
	var knee:int=g.hero._legs[0][1]
	var rest:Quaternion=g.hero._rig.get_bone_pose_rotation(knee)
	var drift:Transform3D=w.sea.boat.transform
	g.move_dir=Vector2.RIGHT
	ticks(30)
	check(g.hero._rig.get_bone_pose_rotation(knee).is_equal_approx(rest),"No running leg cycle at sea")
	check(not g.hero.stepped and not g.hero._taking_step and g.hero._state=="idle","No running clip at sea")
	check(not drift.basis.is_equal_approx(w.sea.boat.basis) and w.sea.wake.visible,"Waves rock the hull and the wake follows it")
	var expected:Vector3=w.sea.boat.transform*s.Ship.SEAT
	var seat:Vector3=g.hero._model.global_transform*Vector3(0,.812,0)
	check(expected.distance_to(seat)<.002,"Rider follows the moving seat")
	for side in [-1,1]:
		var hand:int=g.hero._rig.find_bone("handslot.r" if side==1 else "handslot.l")
		var palm:Vector3=g.hero._rig.global_transform*g.hero._rig.get_bone_global_pose(hand).origin
		var grip:Vector3=w.sea.vessel.helm.global_transform*Vector3(.21*side,0,0)
		check(palm.distance_to(grip)<.06,"Both hands track the moving wheel")
	await snap("boat-world")
	await press("stable_open")
	check(s.selected==3,"At sea the shipyard opens first")
	await press("stable_4")
	await press("stable_use")
	check(s.ship_kind()=="Шлюп","Selected hull label")
	await press("stable_upgrade")
	await press("stable_5")
	await press("stable_use")
	await press("stable_upgrade")
	await press("stable_upgrade")
	await snap("dragon-preview")
	await press("stable_back")
	check(w.sea.hull==2 and s.ship_kind()=="Драккар" and w.sea.tier==2 and g.town.data.silver==200,"Replace and upgrade the ship at sea")
	check(g.notice.begins_with(s.ship_name()),"At-sea swap updates the current ship notice")
	check(is_equal_approx(s.adjust_speed(1.),1.36),"Ship upgrade speed")
	g.move_dir=Vector2.RIGHT
	var start:Vector2=w.pos()
	ticks(156)
	check(start.distance_to(w.pos())>24. and start.distance_to(w.pos())<27. and is_equal_approx(s.adjust_speed(1.),1.45),"Acceleration reaches full speed in 22 metres")
	await snap("dragon-world")
	await press("world_map")
	check(g.page=="atlas" and w.atlas._focus==w.atlas.Focus.SHIP,"World atlas tracks the selected ship at sea")
	await snap("dragon-chart")
	await press("chart_back")
	g.save_game()
	g.queue_free()
	await frames()
	await spawn()
	check(s.levels==[0,2,0,0,1,2] and s.saddle==2 and s.ship==2,"All choices and ranks survive reload")
	g.command("continue")
	w.enter(Vector2(-244,16))
	check(w.sail() and w.sea.hull==2 and g.hero._seated,"Loaded ship in a different sea region")
	g.move_dir=Vector2.RIGHT
	ticks(28)
	check(not w.sail() and not w.sea.boat.visible,"Step ashore directly from a moving ship")
	g.move_dir=Vector2.LEFT
	ticks(50)
	check(w.sail() and w.sea.boat.visible and not g.hero.stepped and g.hero._seated,"Board the ship again without a footstep")
	w.enter(w.START)
	check(s.is_mounted() and s.steed.stag,"Remount the chosen stag on the mainland")
	await press("stable_open")
	await press("stable_0")
	await press("stable_use")
	await press("stable_back")
	check(not g.hero._seated and g.hero.get_node("Contact").visible and s.saddle==0,"Return to walking")
	for job in 3:
		g.hero.outfit(job,job,job)
		for riding in [true,false]:
			g.hero.sit(.016,Transform3D.IDENTITY,riding)
			check(g.hero._seated and g.hero._rig.get_bone_pose_scale(g.hero._sword).x<.001,"Stow weapon "+str(job))
			g.hero.pose(.016,"idle",0.)
			check(not g.hero._seated and g.hero._model.position.is_zero_approx(),"Restore actor "+str(job))
	g.queue_free()
	await frames()
	remove_profile()
	print("MOUNTS ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
