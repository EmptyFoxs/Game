extends Node3D

const Actor = preload("res://actors/actor.gd")
const Sound = preload("res://sound/sound.gd")
const Fx = preload("res://fx.gd")
const Hud = preload("res://hud.gd")
const Abbey = preload("res://abbey/abbey.gd")
const FORWARD := Vector2(0,-1)
const YAW := 0.56
const SAVE := "user://bridge.cfg"
var save_path := "user://smoke.cfg" if OS.get_environment("ECHO_QA")=="1" else SAVE
const Character = preload("res://character.gd")
const SPELL_COST := 8.0
const KEEPER_POS := Vector2(1.2,12.05)
var build = Character.new()
var draft = Character.new()
var has_save := false
var quest_taken := false
var keeper
var preview_yaw := -.33
var max_hp := 150.0
var max_mana := 100.0
var mana := 0.0
var cast := false
var bolts: Array = []
const OPTIONS := ["Солнце","Луна","Гроза"]
const NAMES := ["У ворот", "Каменный мост", "Зал клятв", "Хранитель"]
var camera := Camera3D.new()
var shadow_mesh := PlaneMesh.new()
var sound := Sound.new()
var hud
var units := Node3D.new()
var hero
var foes: Array = []
var arrows: Array = []
var effects: Array = []
var floating: Array = []
var history: Array = []
var ghost
var echo_time := 0.0
var ghost_frames: Array = []
var page := "title"
var stage := 0
var gift := -1
var checkpoint := 0
var saved_gift := -1
var muted := false
var shadows := true
var sun := DirectionalLight3D.new()
var elapsed := 0.0
var hp := max_hp
var potions := 3
var combo := 0
var last_hit := -8.0
var cooldown := [0.0,0.0,0.0,0.0,0.0]
var state := "idle"
var phase := 0.0
var length_sec := 0.0
var face := FORWARD
var move_dir := Vector2.ZERO
var destination = null
var target = null
var attack_held := false
var buffer := 0.0
var invulnerable := 0.0
var grace := 0.0
var impact_time := 0.0
var shake := 0.0
var step_time := 0.0
var red := 0.0
var notice := ""
var notice_time := 0.0
var boss_enraged := false
var play_time := 0.0
var camera_target := Vector3.ZERO
var lens := 1.0
var zoom_to := 1.0
var fade_out := 0.0
var renderer := ""
var play_fps := 0
var quality := 1

func tune_rendering():
	# Draw the HUD at native resolution. Only reduce resolution of the 3D world.
	var height := maxi(1,DisplayServer.window_get_size().y)
	var target_h:float = [720.0,1080.0,1440.0][quality]
	get_viewport().scaling_3d_scale = minf(1.0,target_h/height) if OS.has_feature("android") else 1.0
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if quality==0 else Viewport.MSAA_2X
	Engine.max_fps = 30 if quality==0 else 60

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = true
	get_tree().quit_on_go_back = false
	var cfg := ConfigFile.new()
	if cfg.load(save_path)==OK:
		checkpoint=clampi(cfg.get_value("story","stage",0),0,3)
		saved_gift=cfg.get_value("story","gift",-1)
		muted=cfg.get_value("game","muted",false)
		shadows=cfg.get_value("game","shadow",true)
		quality=clampi(cfg.get_value("game","quality",1),0,2)
		has_save=build.read_save(cfg)
		quest_taken=cfg.get_value("story","quest",false) or checkpoint>0
	if not has_save:
		build=Character.new()
		build.preset()
		checkpoint=0
		saved_gift=-1
		quest_taken=false
	renderer=RenderingServer.get_current_rendering_driver_name().capitalize()
	tune_rendering()
	get_viewport().size_changed.connect(tune_rendering)
	sound.set_enabled(not muted)
	add_child(sound)
	add_child(Abbey.new())
	add_child(units)
	setup_lighting()
	hud=Hud.new()
	var layer:=CanvasLayer.new()
	add_child(layer)
	var fx=Fx.new()
	fx.game=self
	layer.add_child(fx)
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game=self
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if has_save:
		spawn_stage(0)
		panel("title")
		update_camera(1.0)
	else:
		begin_creation()

func begin_creation():
	draft=Character.new()
	preview_yaw=-.33
	spawn_stage(0)
	for child in units.get_children():
		if child!=hero:child.hide()
	panel("create")
	hud.creator.open()
	preview_build()

func turn_preview(radians:float):
	preview_yaw=wrapf(preview_yaw+radians,-PI,PI)
	aim(hero,Vector2(sin(YAW+preview_yaw),cos(YAW+preview_yaw)))

func preview_build():
	hero.outfit(draft.race,draft.job,draft.dye)
	turn_preview(0)
	update_portrait()

func update_portrait():
	if get_viewport().get_visible_rect().size.y < 1:return
	var ratio:float=get_viewport().get_visible_rect().size.aspect()
	var across:=Vector3(cos(YAW),0,-sin(YAW))
	var away:=Vector3(sin(YAW),0,cos(YAW))
	var focus:Vector3=hero.position+Vector3.UP*(.82 if draft.race==2 else 1.04)
	var viewport_w:float=maxf(1,get_viewport().get_visible_rect().size.x)
	var axis:float=hud.creator.portrait_axis(viewport_w)/viewport_w
	# Leave room for the outstretched blade even on 4:3 screens.
	var dist:=5.58*maxf(1.,.46/maxf(.1,axis*ratio))
	focus+=across*((1.-2.*axis)*Vector2(dist,.72).length()*tan(deg_to_rad(camera.fov*.5))*ratio)
	camera.position=focus+away*dist+Vector3.UP*.72
	camera.look_at(focus)

func approach_keeper():
	if not is_instance_valid(keeper) or page!="":return
	destination=KEEPER_POS
	target=null
	ring(KEEPER_POS,1.08,Color("ffd691"),.65)

func setup_lighting():
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("8195a7")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a1bfdf")
	env.ambient_light_energy=.31
	var overcast:=ProceduralSkyMaterial.new()
	overcast.sky_top_color=Color("233449")
	overcast.sky_horizon_color=Color("bccad6")
	overcast.ground_horizon_color=Color("928376")
	overcast.ground_bottom_color=Color("222224")
	overcast.sky_energy_multiplier=.68
	overcast.sun_angle_max=6.0
	var sky_texture:=Sky.new()
	sky_texture.sky_material=overcast
	env.sky=sky_texture
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.0
	env.fog_enabled=true
	env.fog_light_color=Color("6e859c")
	env.fog_density=.0045
	var sky:=WorldEnvironment.new()
	sky.environment=env
	add_child(sky)
	sun.rotation_degrees=Vector3(-34,-51,0)
	sun.light_color=Color("ffd699")
	sun.light_energy=.86
	sun.shadow_enabled=shadows
	sun.shadow_opacity=.9
	sun.shadow_bias=.024
	sun.shadow_normal_bias=.75
	sun.directional_shadow_max_distance=47
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	var rim:=DirectionalLight3D.new()
	rim.light_color=Color("a5d4ee")
	rim.light_energy=.21
	rim.rotation_degrees=Vector3(-25,145,0)
	add_child(rim)
	add_child(camera)
	camera.current=true
	camera.near=.18
	camera.far=100
	camera.fov=32.0
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	# A short, soft contact shadow keeps the feet grounded even without dynamic shadows.
	var shadow:=StandardMaterial3D.new()
	shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.render_priority=-2
	var ao:=GradientTexture2D.new()
	ao.fill=GradientTexture2D.FILL_RADIAL
	ao.fill_from=Vector2(.5,.5)
	ao.fill_to=Vector2(1,.5)
	ao.gradient=Gradient.new()
	ao.gradient.offsets=PackedFloat32Array([0,.18,.45,.75,1])
	ao.gradient.colors=PackedColorArray([Color("0b0921d9"),Color("0a0c20ba"),Color("0a102075"),Color("08101a22"),Color("07081200")])
	shadow.albedo_texture=ao
	shadow_mesh.material=shadow
	shadow_mesh.size=Vector2(1.92,1.64)

func save_game():
	var config:=ConfigFile.new()
	if has_save:build.write(config)
	config.set_value("story","quest",quest_taken)
	config.set_value("game","quality",quality)
	config.set_value("story","stage",checkpoint)
	config.set_value("story","gift",saved_gift)
	config.set_value("game","muted",muted)
	config.set_value("game","shadow",shadows)
	config.save(save_path)

func xz(v:Vector3)->Vector2:
	return Vector2(v.x,v.z)

func floor_pos(v:Vector2,y:=0.0)->Vector3:
	return Vector3(v.x,y,v.y)

func on_map(v:Vector2)->Vector2:
	var width:=3.0
	if v.y>6.25: width=8.65
	if v.y< -6.25: width=10.65
	return Vector2(clampf(v.x,-width,width),clampf(v.y,-23.4,19.55))

func move_unit(unit,vector:Vector2):
	var pos:=xz(unit.position)
	var next:=pos+vector
	if absf(pos.x)>3 and absf(pos.y)>=6.25 and absf(next.y)<6.26:
		next.y=signf(pos.y)*6.26
	unit.position=floor_pos(on_map(next))

func direction_to(pos:Vector2,to:Vector2)->Vector2:
	if absf(pos.x)>2.72 and absf(pos.y)>6.25 and signf(pos.y)*to.y<6.25:
		return pos.direction_to(Vector2(signf(pos.x)*2.43,signf(pos.y)*6.84))
	if absf(pos.y)<=6.25 and absf(to.x)>2.95:
		return pos.direction_to(Vector2(clampf(to.x,-2.66,2.66),signf(to.y)*6.68))
	return pos.direction_to(to)

func aim(unit,dir:Vector2):
	if dir.length_squared()>.001:
		unit.rotation.y=atan2(-dir.x,-dir.y)

func make_actor(kind:String,p:Vector2):
	var unit=Actor.new()
	units.add_child(unit)
	unit.setup(kind)
	var contact:=MeshInstance3D.new()
	contact.name="Contact"
	contact.mesh=shadow_mesh
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.position=Vector3(0,.052,0)
	if kind=="boss":contact.scale=Vector3(1.69,1,1.69)
	unit.add_child(contact)
	unit.position=floor_pos(p)
	aim(unit,Vector2.DOWN)
	return unit

func spawn_enemy(kind:String,x:float,z:float):
	var unit=make_actor(kind,Vector2(x,z))
	var health={"knight":115,"archer":82,"boss":970}[kind]
	var f={"node":unit,"kind":kind,"hp":health,"maximum":health,"clock":0.0,
		"wind":0.0,"duration":1.0,"attack":0,"dir":Vector2.DOWN,"dead":false,
		"cool":.48+foes.size()*.28,"stun":0.0,"angry":false,"speed":2.65,
		"active":false,"shove":Vector2.ZERO,"style":"","reach":0.0}
	foes.append(f)
	return f

func spawn_stage(index:int):
	for child in units.get_children():
		child.queue_free()
	foes.clear()
	arrows.clear()
	effects.clear()
	floating.clear()
	ghost_frames.clear()
	history.clear()
	ghost=null
	echo_time=0
	stage=index
	keeper=null
	cast=false
	bolts.clear()
	max_hp=build.health()
	max_mana=build.mana()
	mana=max_mana
	hp=max_hp
	potions=3
	hero=make_actor("hero",Vector2(0,[15.0,8.0,-6.7,-8.4][stage]))
	hero.outfit(build.race,build.job,build.dye)
	face=FORWARD
	aim(hero,face)
	var light:=OmniLight3D.new()
	light.light_color=Color("bccde2")
	light.light_energy=.49
	light.omni_range=3.5
	light.position=Vector3(0,1.5,0)
	hero.add_child(light)
	if stage==0 and not quest_taken:
		keeper=make_actor("hero",KEEPER_POS)
		keeper.outfit(0,0,2)
		aim(keeper,KEEPER_POS.direction_to(xz(hero.position)))
	elif stage==0:
		spawn_enemy("knight",-2.3,10.5)
		spawn_enemy("knight",2.3,9.45)
		spawn_enemy("archer",-.5,7.6)
	elif stage==1:
		spawn_enemy("knight",1.35,3.8)
		spawn_enemy("archer",-1.45,.75)
		spawn_enemy("knight",-.6,-2.85)
		spawn_enemy("archer",1.85,-5.75)
	elif stage==2:
		spawn_enemy("knight",-3.25,-11.3)
		spawn_enemy("knight",1.8,-12.5)
		spawn_enemy("archer",4.7,-15.0)
		spawn_enemy("archer",-4.8,-16.6)
	else:
		spawn_enemy("boss",0,-15)
	state="idle"
	cooldown.fill(0.0)
	phase=0
	buffer=0
	step_time=0
	play_time=0
	grace=0
	impact_time=0
	invulnerable=0
	shake=0
	red=0
	last_hit=-8
	fade_out=0
	notice_time=0
	hud.release_all()
	boss_enraged=false
	camera_target=hero.position
	hero.pose(.01,"idle",0)

func panel(name:String):
	if name=="pause" and page=="":play_fps=Engine.get_frames_per_second()
	if page=="create" and name!="create":hud.creator.close()
	hud.release_all()
	page=name
	visible=hud.cover==null or name not in ["title","prologue"]
	get_tree().paused=page in ["pause","help","perks","confirm","oath","lore","sheet"]
	hud.queue_redraw()

func command(cmd:String):
	sound.play("ui")
	match cmd:
		"new":
			begin_creation()
		"enter":
			if page!="create" or not draft.valid():return
			draft.hero_name=draft.clean_name(draft.hero_name)
			build=draft
			has_save=true
			quest_taken=false
			gift=-1
			checkpoint=0
			saved_gift=-1
			save_game()
			spawn_stage(0)
			panel("")
			update_camera(1.0)
			note("Мост забвения   ·   Южный двор",2.8)
		"meet":approach_keeper()
		"oath","lore":
			if keeper!=null:panel(cmd)
		"accept":
			if page!="oath" or keeper==null:return
			quest_taken=true
			save_game()
			spawn_stage(0)
			grace=1.4
			panel("")
			update_camera(1.0)
			note("Верни осколок Камня воскрешения",3)
		"continue","retry":
			if not has_save:return
			gift=saved_gift
			spawn_stage(checkpoint)
			panel("")
			update_camera(1.0)
		"quality":
			quality=(quality+1)%3
			tune_rendering()
			save_game()
		"sheet":panel("sheet")
		"pause","perks","help","confirm":panel(cmd)
		"resume":panel("")
		"sound":
			muted=not muted
			sound.set_enabled(not muted)
			save_game()
		"shadows":
			shadows=not shadows
			sun.shadow_enabled=shadows
			save_game()
		"title":
			spawn_stage(0)
			panel("title")
		"gift0","gift1","gift2":
			gift=cmd.right(1).to_int()
			panel("")
			next_stage()

func note(msg:String,duration:=2.1):
	notice=msg
	notice_time=duration

func next_stage():
	stage+=1
	checkpoint=stage
	saved_gift=gift
	potions=mini(4,potions+1)
	hp=minf(max_hp,hp+48)
	save_game()
	hud.release_all()
	bolts.clear()
	for old in foes:old.node.queue_free()
	foes.clear()
	arrows.clear()
	if stage==1:
		spawn_enemy("knight",1.35,3.8)
		spawn_enemy("archer",-1.45,.75)
		spawn_enemy("knight",-.6,-2.85)
		spawn_enemy("archer",1.85,-5.75)
		note("Отрази стрелу щитом перед попаданием",3.0)
	elif stage==2:
		spawn_enemy("knight",-3.25,-11.3)
		spawn_enemy("knight",1.8,-12.5)
		spawn_enemy("archer",4.7,-15.0)
		spawn_enemy("archer",-4.8,-16.6)
		note("Эхо повторяет твои последние три секунды",3.0)
	elif stage==3:
		var bx:=0.0 if hero.position.distance_to(Vector3(0,0,-15))>4.3 else (-5.0 if hero.position.x>0 else 5.0)
		spawn_enemy("boss",bx,-15)
		sound.play("boss")
		note("Верни осколок Камня воскрешения",2.5)
		grace=2.25
		ring(Vector2(bx,-15),3.5,Color("ff8a36"),1.8)

func _notification(what):
	if not is_node_ready():return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and page=="" and hp>0:panel("pause")
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if page=="title":get_tree().quit()
		elif page=="create":
			if hud.creator.name_field.has_focus():hud.creator.name_field.release_focus()
			else:hud.creator.back()
		elif page=="lore":panel("oath")
		elif page=="sheet":panel("pause")
		elif page=="pause":panel("")
		elif page=="help":panel("pause")
		elif page=="prologue":panel("title")
		elif page=="letter":panel("victory")
		elif page=="confirm":panel("title")
		elif page=="" and hp>0:panel("pause")

func nearest(limit:float):
	var best=null
	for f in foes:
		if f.dead:continue
		var dist=hero.position.distance_to(f.node.position)
		if dist<limit:
			best=f
			limit=dist
	return best

func tap(pos:Vector2):
	if keeper!=null and pos.distance_to(camera.unproject_position(keeper.position+Vector3.UP))<95:
		approach_keeper()
		return
	var origin:=camera.project_ray_origin(pos)
	var ray:=camera.project_ray_normal(pos)
	var dest:=xz(origin-ray*origin.y/ray.y)
	var best:=72.0
	target=null
	for f in foes:
		if f.dead:continue
		var center:Vector2=camera.unproject_position(f.node.position+Vector3.UP*(1.45 if f.kind=="boss" else .86))
		var d:=pos.distance_to(center)
		if d<best:
			best=d
			target=f
	if target==null:
		destination=on_map(dest)
		ring(destination,.54,Color("96f6ff"),.42)
	else:destination=null

func action(i:int):
	if page!="" or hp<=0:return
	if i==0 and keeper!=null:
		approach_keeper()
		return
	if i==0:
		buffer=.28
		attack_held=true
		return
	if cooldown[i]>0:return
	if i==4:
		if potions==0 or hp>=max_hp:return
		potions-=1
		hp=minf(hp+74,max_hp)
		cooldown[4]=1.6
		sound.play("heal")
		ring(xz(hero.position),1.6,Color("88ffbd"),.5)
		return
	if i==3:
		if history.size()<6 or not history.any(func(x):return x.strike):
			note("Сначала сделай несколько ударов")
			return
		cooldown[3]=8 if gift==1 else 12
		ghost_frames=history.duplicate()
		echo_time=ghost_frames.back().time-ghost_frames.front().time
		ghost=make_actor("hero",ghost_frames.front().p)
		ghost.outfit(build.race,build.job,build.dye)
		var aura:=ShaderMaterial.new()
		aura.shader=preload("res://actors/spirit.gdshader")
		for part in ghost.find_children("*","MeshInstance3D",true,false):
			if part.name!="Contact":part.material_override=aura
		ring(xz(ghost.position),2.75,Color("68fbff"),.56)
		sound.play("echo")
		return
	if state=="dodge":return
	if i==1:
		cooldown[i]=.97
		state="block"
		phase=0
		length_sec=.59
		var near=nearest(9)
		if near!=null:face=xz(hero.position).direction_to(xz(near.node.position))
		aim(hero,face)
		ring(xz(hero.position),1.18,Color("ffdc89"),.28)
	elif i==2:
		state="dodge"
		phase=0
		length_sec=.395
		cooldown[i]=1.38
		face=move_dir.normalized() if move_dir.length()>.15 else -face
		target=null
		destination=null
		invulnerable=.365
		sound.play("roll")
		aim(hero,face)

func begin_swing(enemy):
	cast=build.job==1 and mana>=SPELL_COST and enemy!=null
	if cast:mana-=SPELL_COST
	combo=(combo+1)%3 if elapsed-last_hit<1.02 else 0
	last_hit=elapsed
	buffer=0
	if enemy!=null:face=xz(hero.position).direction_to(xz(enemy.node.position))
	aim(hero,face)
	state="attack"
	phase=0
	length_sec=(.64 if cast else [.42,.46,.63][combo])/build.attack_speed()
	sound.play("heavy" if combo==2 else "swing")

func strike(p:Vector2,d:Vector2,chain:int,echo:=false):
	var power:float=[26.0,30.0,53.0][chain]*build.damage(false)
	var color:=Color("8dfaff")
	if chain==2:color=Color("ffe193")
	if echo:
		power*=1 if gift==1 else .72
		color=Color("31e9ff")
	var radius:=2.6 if chain==2 else 2.2
	effects.append({"type":"slash","p":p,"dir":d,"life":.21,"max":.21,"radius":radius,"color":color,"side":chain%2})
	for f in foes:
		if f.dead:continue
		var off:=xz(f.node.position)-p
		if off.length()>radius+(.63 if f.kind=="boss" else .25):continue
		if d.dot(off.normalized())<(-.49 if chain==2 else .02):continue
		damage_foe(f,power*(1.24 if gift==0 else 1.0),off.normalized(),chain==2)
		if gift==2:hp=minf(max_hp,hp+4.5)

func launch_spell(p:Vector2,dir:Vector2,chain:int,is_echo:bool):
	var damage:float=(40.0 if chain==2 else 28.0)*build.damage(true)
	if is_echo and gift!=1:damage*=.72
	if gift==0:damage*=1.24
	bolts.append({"p":p+dir*.27,"dir":dir,"left":9.2,"damage":damage,"echo":is_echo,"heavy":chain==2})
	ring(p,.82,Color("b094ed"),.32)
	sound.play("arrow")

func update_spells(dt:float):
	for i in range(bolts.size()-1,-1,-1):
		var bolt=bolts[i]
		var previous:Vector2=bolt.p
		var travel:=minf(dt*16.,bolt.left)
		bolt.p+=bolt.dir*travel
		bolt.left-=travel
		var victim=null
		var nearest_dist:=INF
		for f in foes:
			if f.dead:continue
			var center:=xz(f.node.position)
			var closest:=Geometry2D.get_closest_point_to_segment(center,previous,bolt.p)
			if center.distance_to(closest)>(1.05 if f.kind=="boss" else .66):continue
			if previous.distance_squared_to(center)<nearest_dist:
				victim=f
				nearest_dist=previous.distance_squared_to(center)
		if victim!=null:
			damage_foe(victim,bolt.damage,bolt.dir,bolt.heavy)
			if gift==2:hp=minf(max_hp,hp+4.5)
			ring(xz(victim.node.position),1.33,Color("bf99ff"),.34)
			bolts.remove_at(i)
		elif bolt.left<=0:bolts.remove_at(i)

func damage_foe(f,amount:float,dir:Vector2,strong:=false):
	if f.dead:return
	f.hp-=roundi(amount)
	var p:=xz(f.node.position)
	if f.kind!="boss":
		f.shove=dir*(5.5 if strong else 2.4)
		if strong or f.wind<=0:
			f.stun=maxf(f.stun,.29 if strong else .13)
			f.wind=0
	f.active=true
	sparks(p,Color("ffcc71"))
	floating.append({"p":p,"text":str(roundi(amount)),"life":.72,"color":Color("ffeca9")})
	impact_time=.075 if strong else .033
	shake=.105 if strong else .045
	sound.play("hit")
	if f.hp<=0:
		f.dead=true
		f.clock=0
		if target==f:target=null
		ring(p,1.15,Color("60c5f2"),.53)
		sound.play("death")

func update_hero(dt:float):
	var p:=xz(hero.position)
	var landed:=false
	if state in ["dodge","attack","block"]:
		var old:=phase
		phase=minf(1,phase+dt/length_sec)
		if state=="dodge":move_unit(hero,face*dt*9.7)
		if state=="attack":
			if phase<.36 and not cast:move_unit(hero,face*dt*2.6)
			if old<.43 and phase>=.43:
				if cast:launch_spell(xz(hero.position),face,combo,false)
				else:strike(xz(hero.position),face,combo)
				landed=true
		if phase>=1:state="idle"
	if state=="idle" or state=="run":
		var travel:=move_dir
		if travel.length()>.13:
			destination=null
			target=null
		if target!=null and target.dead:target=null
		var chosen=target
		if chosen==null and (attack_held or buffer>0):chosen=nearest(9)
		var wants:=attack_held or buffer>0 or target!=null
		var range_limit:=1.92
		if chosen!=null and chosen.kind=="boss":range_limit=2.38
		if build.job==1 and mana>=SPELL_COST:range_limit=8.5
		if wants and chosen!=null and p.distance_to(xz(chosen.node.position))>range_limit:
			if travel.length()<.13:travel=direction_to(p,xz(chosen.node.position))
		elif wants:
			begin_swing(chosen)
		elif destination!=null:
			if p.distance_to(destination)<.16:destination=null
			else:travel=direction_to(p,destination)
		if state!="attack":
			state="idle"
			if travel.length()>.13:
				state="run"
				face=travel.normalized()
				aim(hero,face)
				move_unit(hero,travel.limit_length(1)*dt*5.45*build.pace())
				if elapsed>step_time:
					step_time=elapsed+.29
					sound.play("step")
	hero.pose(dt,state,phase)
	history.append({"time":elapsed,"p":xz(hero.position),"face":face,"state":state,"progress":phase,"strike":landed,"combo":combo,"cast":cast})
	while history.size()>1 and elapsed-history[0].time>3.05:history.pop_front()

func update_ghost(dt:float):
	if ghost==null:return
	echo_time-=dt
	while not ghost_frames.is_empty() and ghost_frames.back().time-ghost_frames.front().time>=echo_time:
		var frame=ghost_frames.pop_front()
		ghost.position=floor_pos(frame.p)
		aim(ghost,frame.face)
		ghost.pose(dt,frame.state,frame.progress)
		if frame.strike:
			if frame.cast:launch_spell(frame.p,frame.face,frame.combo,true)
			else:strike(frame.p,frame.face,frame.combo,true)
	if ghost_frames.is_empty():
		ring(xz(ghost.position),1.5,Color("82f7ff"),.36)
		ghost.queue_free()
		ghost=null

func ring(p:Vector2,r:float,color:Color,life:float):
	effects.append({"type":"ring","p":p,"radius":r,"color":color,"life":life,"max":life})

func sparks(p:Vector2,color:Color):
	effects.append({"type":"sparks","p":p,"radius":1.15,"color":color,"life":.31,"max":.31})

func parry():
	sound.play("parry")
	var p:=xz(hero.position)
	ring(p,2.1,Color("a2f9ff"),.42)
	sparks(p,Color("fcffbf"))
	shake=.12
	impact_time=.065
	floating.append({"p":p,"text":"Парирование","life":.72,"color":Color("adffff")})

func take_hit(amount:float,source,smash:=false):
	if hp<=0 or invulnerable>0:return
	if state=="block" and not smash:
		if phase<=.58 and source!=null:
			parry()
			var heavy=source.kind=="boss"
			source.stun=.62 if heavy else 1.25
			source.wind=0.0
			damage_foe(source,44.0,xz(hero.position).direction_to(xz(source.node.position)),true)
			return
		amount=ceilf(amount*.22)
		sound.play("parry")
	hp=maxf(0,hp-amount)
	invulnerable=.46
	red=.31
	shake=.22 if smash else .13
	sound.play("hurt")
	var p:=xz(hero.position)
	sparks(p,Color("ff775d"))
	floating.append({"p":p,"text":"−"+str(roundi(amount)),"life":.72,"color":Color("ff9076")})
	if hp==0:
		sound.play("death")
		state="dead"
		hud.release_all()

func fire(f,dir:Vector2):
	arrows.append({"p":xz(f.node.position)+dir*.45,"dir":dir,"life":2.15,
		"reflected":false,"speed":10.3 if f.kind=="archer" else 8.25,"source":f})

func update_arrows(dt:float):
	for i in range(arrows.size()-1,-1,-1):
		var a=arrows[i]
		a.life-=dt
		var old:Vector2=a.p
		a.p+=a.dir*dt*a.speed
		var p:=xz(hero.position)
		if a.reflected:
			for f in foes:
				if f.dead:continue
				var c:=xz(f.node.position)
				if c.distance_to(Geometry2D.get_closest_point_to_segment(c,old,a.p))<(.95 if f.kind=="boss" else .67):
					damage_foe(f,88,a.dir,true)
					a.life=0
					break
		elif p.distance_to(Geometry2D.get_closest_point_to_segment(p,old,a.p))<.51 and hp>0:
			if state=="block" and phase<=.58:
				a.reflected=true
				a.life=1.58
				a.speed=17.0
				a.dir=a.p.direction_to(xz(a.source.node.position)) if not a.source.dead else -a.dir
				parry()
			else:
				take_hit(14 if a.source.kind=="archer" else 20,null)
				a.life=0
		if a.life<=0:arrows.remove_at(i)

func windup(f,dir:Vector2):
	f.attack+=1
	f.dir=dir
	aim(f.node,f.dir)
	if f.kind=="archer":
		f.duration=1.24
		f.style="shot"
		f.reach=14.5
		f.cool=2.76
	elif f.kind=="boss":
		if f.attack%3==0:
			f.style="smash"
			f.duration=1.73
			f.reach=4.48
			note("Выйди из круга или сделай перекат",1.4)
		else:
			f.style="cleave"
			f.duration=1.12 if boss_enraged else 1.37
			f.reach=3.95
		f.cool=f.duration+(.42 if boss_enraged else .87)
	else:
		f.duration=1.04
		f.style="cleave"
		f.reach=2.47
		f.cool=2.08
	f.wind=f.duration

func enemy_impact(f):
	var p:=xz(f.node.position)
	var off:=xz(hero.position)-p
	match f.style:
		"shot":
			sound.play("arrow")
			fire(f,f.dir)
		"smash":
			sound.play("heavy")
			shake=.25
			ring(p,f.reach,Color("ff9144"),.39)
			if off.length()<f.reach:take_hit(43,f,true)
			if boss_enraged:
				for i in 10:fire(f,f.dir.rotated(TAU*i/10.0))
		"cleave":
			var heavy=f.kind=="boss"
			sound.play("heavy" if heavy else "swing")
			effects.append({"type":"slash","p":p,"dir":f.dir,"life":.24,"max":.24,"radius":f.reach,"color":Color("ff8761"),"side":1})
			if off.length()<f.reach and off.normalized().dot(f.dir)>cos(1.18):
				take_hit(31 if heavy else 18,f)

func update_foe(f,dt:float):
	f.clock+=dt
	if f.dead:
		if f.clock<1.23:f.node.pose(dt,"dead",minf(f.clock,1))
		if f.clock>1.48:
			f.node.position.y=-minf((f.clock-1.48)*2.5,4)
			if f.clock>3:f.node.hide()
		return
	var p:=xz(f.node.position)
	var h:=xz(hero.position)
	var dist:=p.distance_to(h)
	var dir:=p.direction_to(h)
	var boss=f.kind=="boss"
	var archer=f.kind=="archer"
	if grace<=0 and (dist<10.75 or f.active or boss):
		f.active=true
	else:
		f.node.pose(dt,"idle",0)
		return
	if boss and not boss_enraged and f.hp<=f.maximum*.5:
		boss_enraged=true
		ring(p,3.6,Color("ff5729"),.7)
		note("Ярость Хранителя • Берегись осколков",2)
		sound.play("boss")
	if f.shove.length()>.025:
		move_unit(f.node,f.shove*dt)
		f.shove=f.shove.move_toward(Vector2.ZERO,dt*21)
	f.cool-=dt
	if f.stun>0:
		f.stun-=dt
		f.node.pose(dt,"hit",clampf(1-f.stun/.35,0,1))
		return
	if f.wind>0:
		var before:float=f.wind
		f.wind=maxf(0,f.wind-dt)
		f.node.pose(dt,"attack",1-f.wind/f.duration)
		if before>f.duration*.34 and f.wind<=f.duration*.34:enemy_impact(f)
		return
	var reach:=2.83 if boss else (9.65 if archer else 1.81)
	var allowed:bool=not archer or absf(p.y-h.y)<6.0 or (absf(p.x)<3.05 and absf(h.x)<3.05)
	if dist<=reach and f.cool<=0 and allowed:
		windup(f,dir)
		return
	var walk:=Vector2.ZERO
	if dist>reach*.93 or not allowed:walk=direction_to(p,h)
	elif archer and dist<3.1 and f.cool>.4:walk=-dir*.56
	var spacing:=1.5 if boss else 1.03
	if dist<spacing:walk-=dir*minf((spacing-dist)*3,1)
	for other in foes:
		if other==f or other.dead:continue
		var delta:=p-xz(other.node.position)
		if delta.length()<1.08:walk+=delta.normalized()*(1.08-delta.length())*1.65
	if walk.length()>.07:
		var speed:=3.7 if boss and boss_enraged else (2.92 if boss else 2.57)
		move_unit(f.node,walk.limit_length(1)*speed*dt)
		aim(f.node,dir if archer else walk)
		f.node.pose(dt,"run",0)
	else:
		aim(f.node,dir)
		f.node.pose(dt,"idle",0)

func update_camera(dt:float):
	var title:=page=="title"
	var ratio:float=get_viewport().get_visible_rect().size.aspect()
	var right:=Vector3(cos(YAW),0,-sin(YAW))
	var away:=Vector3(sin(YAW),0,cos(YAW))
	lens=lerpf(lens,zoom_to,1.0-exp(-dt*11.0))
	var point:Vector3=hero.position+Vector3(0,.56,-1.18*lens)
	if title:
		point=hero.position+Vector3(0,.97,0)-right*clampf(.96*ratio,1.26,2.15)
	camera_target=camera_target.lerp(point,1.0-exp(-dt*8.3))
	if shake>.002:
		point=camera_target+Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
	else:point=camera_target
	var offset:Vector3=away*16.0+Vector3.UP*14.0
	if title:offset=away*7.75+Vector3.UP*4.35
	else:offset*=.814*lens*clampf(1.49/maxf(.5,ratio),1,1.33)
	camera.position=point+offset
	camera.look_at(point)

func step(dt:float):
	play_time+=dt
	notice_time-=dt
	red=maxf(red-dt,0)
	shake=move_toward(shake,0,dt*1.05)
	for items in [effects,floating]:
		for i in range(items.size()-1,-1,-1):
			items[i].life-=dt
			if items[i].life<=0:items.remove_at(i)
	if hp<=0:
		fade_out+=dt
		hero.pose(dt,"dead",minf(fade_out,1))
		if fade_out>=1.35:panel("dead")
		return
	if impact_time>0:
		impact_time-=dt
		dt*=.19
	elapsed+=dt
	grace-=dt
	for i in cooldown.size():cooldown[i]=maxf(0,cooldown[i]-dt)
	invulnerable-=dt
	mana=minf(max_mana,mana+dt*(2+build.stats[3]))
	if hp>0:hp=minf(max_hp,hp+dt*.1*build.stats[3])
	update_hero(dt)
	if keeper!=null:
		var away_from_keeper:=xz(hero.position)-KEEPER_POS
		aim(keeper,away_from_keeper)
		keeper.pose(dt,"idle",0)
		if away_from_keeper.length()<1.78:
			aim(hero,-away_from_keeper)
			hero.pose(dt,"idle",0)
			panel("oath")
		return
	buffer=maxf(0,buffer-dt)
	update_ghost(dt)
	update_spells(dt)
	for f in foes:update_foe(f,dt)
	update_arrows(dt)
	if hp<=0:return
	if nearest(100.0)==null:
		arrows.clear()
		fade_out+=dt
		if fade_out>1.17:
			fade_out=0
			if stage==0:
				sound.play("loot")
				panel("perks")
			elif stage==3:
				sound.play("win")
				panel("victory")
			else:
				sound.play("loot")
				next_stage()

func _process(delta:float):
	var dt:=minf(.075,delta)
	if page=="create":
		hero.pose(dt,"idle",0)
		update_portrait()
	elif page=="title":
		aim(hero,Vector2(.06,1.0))
		hero.pose(dt,"idle",0)
		for f in foes:f.node.pose(dt,"idle",0)
		update_camera(dt)
	elif page=="":
		step(dt)
		update_camera(dt)
