extends Node3D

const Actor = preload("res://actors/actor.gd")
const Sound = preload("res://sound/sound.gd")
const Fx = preload("res://fx.gd")
const Hud = preload("res://hud.gd")
const Abbey = preload("res://abbey/abbey.gd")
const FORWARD := Vector2(0,-1)
const YAW := 0.56
# 0.34 starts a new roster. Earlier releases keep their own files.
const SAVE := "user://trail34.cfg"
var save_path := "user://smoke.cfg" if OS.get_environment("ECHO_QA")=="1" else SAVE
const Character = preload("res://character.gd")
const SPELL_COST := 8.0
const SHOT_RANGE := 5.4
const KEEPER_POS := Vector2(-7.24,12.3)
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
const NAMES := ["Старая ель", "Тропа на холм", "Частокол", "Надсмотрщик"]
var camera := Camera3D.new()
var shadow_mesh := PlaneMesh.new()
var sound := Sound.new()
var hud
var units := Node3D.new()
var hero
var foes: Array = []
var arrows: Array = []
var effects: Array = []
var mote_pool: Array[Dictionary] = []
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
var rim:=DirectionalLight3D.new()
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
var buffer_dir := FORWARD
var hero_hit := {}
var attack_held := false
var buffer := 0.0
var invulnerable := 0.0
var grace := 0.0
var impact_time := 0.0
var shake := 0.0
var red := 0.0
var notice := ""
var notice_time := 0.0
var boss_enraged := false
var play_time := 0.0
var camera_target := Vector3.ZERO
var lens := 1.0
var zoom_to := 1.0
var zoom_mode:=0
const ZOOM=[1.0,.76,1.18,.66,1.32]
var fade_out := 0.0
var renderer := ""
var play_fps := 0
var quality := 1
var display16=preload("res://options/display.gd").new()
var touchpad=preload("res://input/touchpad.gd").new()
var assist=preload("res://convenience/assist.gd").new()
var world26=preload("res://house26/world.gd").new()
var watch=preload("res://watch/watch.gd").new()
var wheel34=preload("res://bank34/wheel34.gd").new()
var bridge28=preload("res://wild/climate.gd").new()
var legacy20=preload("res://legacy20/book.gd").new()
var bonds20=preload("res://bonds20/bonds.gd").new()
var arms20=preload("res://arms20/legacy.gd").new()
var tracker=preload("res://journal/tracker.gd").new()
var heirs=preload("res://heirs/hub.gd").new()
var souls17=preload("res://heirs/souls.gd").new()
var estate17=preload("res://heirs/estate.gd").new()
var events17=preload("res://heirs/events.gd").new()
var repute17=preload("res://heirs/repute.gd").new()
var guild17=preload("res://heirs/guild.gd").new()
var trials17=preload("res://heirs/trials.gd").new()
var evolve17=preload("res://heirs/evolve.gd").new()
var growth_return:="sheet"
func detail_quality()->int:
	return display16.detail(quality)
var abbey
var town = preload("res://town.gd").new()
var in_city := false
var elements=preload("res://elements/elements.gd").new()
var expedition=preload("res://expedition/expedition.gd").new()
var retinue=preload("res://retinue/retinue.gd").new()
var realm=preload("res://realm/realm.gd").new()
var relics=preload("res://relics/relics.gd").new()
var impact=preload("res://actors/impact.gd").new(self)
var action19=preload("res://action19/finish.gd").new(self)
var atlas15=preload("res://journey/atlas15.gd").new()
var paths=preload("res://talents/paths.gd").new()
var visual14=preload("res://legends/visual14.gd").new(self)
var arena14=preload("res://legends/arena.gd").new(self)
var hunts14=preload("res://legends/hunts.gd").new(self)
var markets14=preload("res://legends/markets.gd").new(self)
var legends14=preload("res://legends/guide.gd").new(self)
var path_return:="sheet"
var wild=preload("res://wild/outlands.gd").new()
var gear=preload("res://workshop/gear.gd").new()
var gear_return:=""
var residents=preload("res://residents/neighbors.gd").new()
var crafting=preload("res://crafting/crafting.gd").new()
var bag=preload("res://packs/satchel.gd").new()
const Tempo=preload("res://packs/tempo25.gd")
var tempo:=Tempo.new()
var motion=preload("res://packs/motion.gd").new()
var profiles=preload("res://profiles/roster.gd").new()
const Crowd21=preload("res://crowds21/flanks.gd")
var lands21=preload("res://lands21/lands.gd").new()
var politics=preload("res://politics/council.gd").new()
var castbook=preload("res://portraits/cast.gd").new()
var siege=preload("res://sieges/siege.gd").new()
var resolving:=false
var life=preload("res://life/life.gd").new()
var saga=preload("res://saga/saga.gd").new()
var domain=preload("res://domain/domain.gd").new()
var frontier=preload("res://frontier/frontier.gd").new()
var dangers=preload("res://dangers/events.gd").new()
var stable=preload("res://mounts/stable.gd").new()
var folio=preload("res://journey/folio.gd").new()
var region_book=preload("res://journey/region_book.gd").new()
var locals=preload("res://journey/locations.gd").new()
var trail=preload("res://chronicle/trail.gd").new()
# COMBAT_FIELDS
# Stats are additive fractions from equipped gear, not multipliers to stack on load.
var weapon_bonus := 0.0
var armor_bonus := 0.0
const POWDER_DELAY := 7.0
const POWDER_RADIUS := 2.45
const POWDER_FLIGHT := .48
const CAST_POINT := .55
const BLADE_LOCK := .30
const BLADE_END := .635
var powder_cd := 0.0
var counter_time:=0.
var reply33=preload("res://packs/reply33.gd").new()
var powder_mark := {}
# COMBAT_END

func tune_rendering():
	display16.configure(self)

func _ready():
	const Visit=preload("res://light22/visit.gd")
	var visit:=Visit.options(OS.get_cmdline_user_args()) if OS.has_feature("web") else []
	if not visit.is_empty():save_path="user://visit24-%d.cfg"%Time.get_ticks_usec()
	assist.g=self
	town.g=self
	paths.g=self
	folio.g=self
	trail.g=self
	trail.ai.g=self
	gear.g=self
	gear.fresh()
	dangers.g=self
	wild.setup(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = true
	get_tree().quit_on_go_back = false
	for service in [profiles,life,lands21,politics,saga,stable,locals,siege,castbook,residents,crafting,bag,motion,domain,frontier,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26]:service.setup(self)
	load_profile()
	renderer=RenderingServer.get_current_rendering_driver_name().capitalize()
	tune_rendering()
	get_viewport().size_changed.connect(tune_rendering)
	sound.set_enabled(not muted)
	add_child(sound)
	abbey=Abbey.new()
	add_child(abbey)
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
		if not visit.is_empty():Visit.start.call_deferred(self,visit)

func load_profile():
	build=Character.new()
	has_save=false
	quest_taken=false
	gift=-1
	for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26,wheel34]:service.fresh()
	var cfg := ConfigFile.new()
	if cfg.load(save_path)==OK:
		checkpoint=clampi(cfg.get_value("story","stage",0),0,3)
		saved_gift=cfg.get_value("story","gift",-1)
		muted=cfg.get_value("game","muted",false)
		trail.speech.read_save(cfg)
		shadows=cfg.get_value("game","shadow",true)
		zoom_mode=clampi(cfg.get_value("game","view",0),0,ZOOM.size()-1)
		zoom_to=ZOOM[zoom_mode]
		quality=clampi(cfg.get_value("game","quality",1),0,3)
		display16.read_save(cfg,quality)
		shadows=display16.shadow_mode>0
		touchpad.read_save(cfg)
		has_save=build.read_save(cfg)
		if has_save:
			town.read_save(cfg)
			trail.read_save(cfg)
			paths.read_save(cfg)
			gear.read_save(cfg)
			wild.read_save(cfg)
			# Timed recipes must see the passive duration bonus during restore.
			guild17.read_save(cfg)
			for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,watch,realm,relics,tracker,heirs,legacy20,world26,wheel34]:service.read_save(cfg)
			if not cfg.has_section("city"):
				town.last_home=true
				if quest_taken:town.data.patrol=1
		quest_taken=cfg.get_value("story","quest",false) or checkpoint>0
	if not has_save:
		build=Character.new()
		build.preset()
		checkpoint=0
		saved_gift=-1
		quest_taken=false

func emit_event(kind:String,region:int,detail:String=""):
	if has_save:
		gear.temper.gain(gear,kind,region,detail)
		domain.notify(kind,region,detail)
		life.signal_event(kind,region,detail)
		residents.signal_event(kind,region,detail)
		politics.signal_event(kind,region,detail)
		saga.arrive(kind,region,detail)
		for service in [expedition,retinue,realm,relics,repute17,guild17]:service.event(kind,region,detail)

func saga_route(kind:String,region:int,detail:String=""):
	if not has_save or hp<=0 or not saga.targets(kind,region) or saga.detail()!=detail:return
	tracker.note_saga()
	locals.route(kind,region,detail)
	save_game()

func start_siege(region:int,defend:bool):
	if not has_save or siege.active or region<0 or region>=wild.count() or hp<=0:return
	if (locals.hostile() and locals.danger()) or (wild.active and wild.danger()):
		if page=="politics":politics._notice("Сначала выйди из боя.",true)
		else:
			panel("")
			note("Сначала выйди из боя")
		return
	resolving=false
	locals.enter(region,"siege",int(defend))

# Never unload units while an impact or the enemy update loop is using them.
func finish_siege(victory:bool):
	if resolving or not locals.active or locals.kind!="siege":return
	resolving=true
	_settle.call_deferred(victory)

func _settle(victory:bool):
	if not resolving:return
	resolving=false
	if not locals.active or locals.kind!="siege":return
	var i:int=locals.region
	var defending:bool=siege.defending
	locals.kind="city"
	politics.siege_result(i,victory,defending)
	events17.settle(i,victory,defending)
	if victory:
		emit_event("siege",i,"defend" if defending else "attack")
		wild.gain(town.Growth.siege_reward(wild.level(i)),55,[2,2,0,0,1,1])
	locals.enter(i,"city",0,"castle")
	var outcome:="Победа · +55 серебра" if victory else "Поражение"
	note(outcome+" · "+politics.clan(politics.owner(i)),4.5)

func menu_back()->bool:
	if page=="workshop" and gear.temper.opened:gear.command("gear_back")
	elif page=="lands21":lands21.back()
	elif page=="watch19":panel("")
	elif legacy20.handles(page):legacy20.back()
	elif heirs.handles(page):heirs.back()
	elif page=="tracker":tracker.back()
	elif page=="touch16":touchpad.back(self)
	elif page=="settings16":panel("pause")
	elif page=="growth":panel(growth_return)
	elif page.begins_with("exp15"):expedition.back()
	elif page.begins_with("realm15"):realm.back()
	elif page.begins_with("rel15"):relics.back()
	elif page.begins_with("ret15"):retinue.command("ret15_back")
	elif page.begins_with("elem15"):elements.command("elem15_back")
	elif page=="atlas15":panel("adventure")
	else:return previous_menu()
	return true

func previous_menu()->bool:
	if arena14.back() or markets14.back():return true
	if page=="legends14":
		legends14.back()
		return true
	if wild.harvest.active():
		wild.harvest.cancel()
		return true
	match page:
		"folio":folio.back()
		"region_book":region_book.back()
		"adventure","keep","justice":domain.back()
		"frontier":frontier.back()
		"dangers":dangers.back()
		"residents":residents.back()
		"bag":bag.back()
		"crafting":crafting.back()
		"profiles":profiles.back()
		"saga":saga.back()
		"politics":politics.back()
		"castbook":castbook.back()
		"life":life.back()
		"stable":stable.back()
		"district":locals.back()
		_:return false
	return true

func begin_creation():
	draft=Character.new()
	draft.preset()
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
	gear.clear_preview()
	display16.lighting.gear.apply(self,detail_quality()>0)
	turn_preview(0)
	update_portrait()

func update_portrait():
	if get_viewport().get_visible_rect().size.y < 1:return
	var ratio:float=get_viewport().get_visible_rect().size.aspect()
	var across:=Vector3(cos(YAW),0,-sin(YAW))
	var away:=Vector3(sin(YAW),0,cos(YAW))
	var height:=.9 if draft.race==2 else 1.04
	if draft.job==1:height+=.18
	var focus:Vector3=hero.position+Vector3.UP*height
	var viewport_w:float=maxf(1,get_viewport().get_visible_rect().size.x)
	var axis:float=hud.creator.portrait_axis(viewport_w)/viewport_w
	# Keep the preview at a fixed scale as it turns. Only pan when the
	# weapon would go beyond the left margin or under the creation card.
	var dist:=(6.34 if draft.job==1 else 5.94)*maxf(1.,.45/maxf(.1,axis*ratio))
	var depth:=Vector2(dist,.72).length()
	var half_width:=tan(deg_to_rad(camera.fov*.5))*ratio
	var shift:float=(1.-2.*axis)*depth*half_width
	var tip:Vector3=hero.blade_points()[1]-focus
	var tip_depth:=depth-tip.dot((away*dist+Vector3.UP*.72)/depth)
	var frame_edge:float=hud.creator.panel_center(viewport_w)-hud.creator.panel_width(viewport_w)*.5-38.
	var right_limit:float=1.-2.*(frame_edge-26.)/viewport_w
	var left_limit:float=1.-52./viewport_w
	shift=clampf(shift,tip.dot(across)+tip_depth*half_width*right_limit,tip.dot(across)+tip_depth*half_width*left_limit)
	focus+=across*shift
	camera.position=focus+away*dist+Vector3.UP*.72
	camera.look_at(focus)

func approach_keeper():
	if not is_instance_valid(keeper) or page!="":return
	destination=KEEPER_POS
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
	sun.shadow_enabled=display16.effective_shadows()>0
	sun.shadow_opacity=.9
	sun.shadow_bias=.024
	sun.shadow_normal_bias=.75
	sun.directional_shadow_max_distance=[26.,40.,47.,54.][detail_quality()]
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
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
	if arena14.active:return
	var config:=ConfigFile.new()
	if has_save:build.write(config)
	config.set_value("story","quest",quest_taken)
	config.set_value("game","quality",quality)
	config.set_value("game","view",zoom_mode)
	display16.write(config)
	touchpad.write(config)
	config.set_value("story","stage",checkpoint)
	config.set_value("story","gift",saved_gift)
	config.set_value("game","muted",muted)
	trail.speech.write(config)
	config.set_value("game","shadow",shadows)
	if has_save:
		if in_city and is_instance_valid(hero):town.last_position=xz(hero.position)
		wheel34.checkpoint(self)
		town.write(config)
		trail.write(config)
		paths.write(config)
		gear.write(config)
		wild.write(config)
		for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26,wheel34]:service.write(config)
	profiles.pocket.stamp(profiles,profiles.selected,config)
	var tmp:=save_path+".tmp"
	if config.save(tmp)==OK:
		var err:=DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(save_path))
		if err==OK:profiles.committed(config)
		else:push_error("Cannot commit save: "+error_string(err))
	else:push_error("Cannot create save")

func xz(v:Vector3)->Vector2:
	return Vector2(v.x,v.z)

func floor_pos(v:Vector2,y:=0.0)->Vector3:
	if wild.active:y+=wild.scenery.elevation(v)
	return Vector3(v.x,y,v.y)

# Each foot slides against the bank and bridge rails. Split long moves,
# including dodge and knockback, so neither corner can teleport an actor.
const RAIL := 3.0
const BANK := 6.25
const EPS := .00001 # Vector2 coordinates are single precision at bank edges.

func walk_limit(v:Vector2,r:float)->float:
	if trail.active:return 15.-r
	if v.y>=BANK+r-EPS:return 8.65-r
	if v.y<=-BANK-r+EPS:return 10.65-r
	return RAIL-r

func in_bounds(p:Vector2,r:=0.0)->bool:
	if trail.voyage.active:return trail.voyage.inside(p,r)
	if expedition.active:return expedition.valid(p,r)
	if locals.active:return locals.valid(p,r)
	if wild.active:return wild.inside(p)
	if trail.active:return absf(p.x)<=15.-r+EPS and absf(p.y)<=19.-r+EPS
	return p.y>=-23.4+r-EPS and p.y<=19.55-r+EPS and absf(p.x)<=walk_limit(p,r)+EPS

func clear_path(a:Vector2,b:Vector2,r:=0.0)->bool:
	if trail.voyage.active:return trail.voyage.clear_path(a,b,r)
	if expedition.active:return expedition.clear_path(a,b,r)
	if locals.active:return locals.clear_path(a,b,r)
	if wild.active:return wild.clear(a,b,r)
	if not in_bounds(a,r) or not in_bounds(b,r):return false
	if trail.active:return true
	for bank in [-BANK-r,BANK+r]:
		var da:float=signf(bank)*(a.y-bank)
		var db:float=signf(bank)*(b.y-bank)
		if (da>=-EPS and db< -EPS) or (db>=-EPS and da< -EPS):
			var x:=lerpf(a.x,b.x,clampf((bank-a.y)/(b.y-a.y),0.,1.))
			if absf(x)>RAIL-r+EPS:return false
	return true

func slide(p:Vector2,delta:Vector2,r:float)->Vector2:
	if trail.voyage.active:return trail.voyage.slide(p,delta,r)
	if expedition.active:return expedition.slide(p,delta,r)
	if locals.active:return locals.slide(p,delta,r)
	if wild.active:return wild.slide(p,delta,r)
	if trail.active:return (p+delta).clamp(Vector2(-15+r,-19+r),Vector2(15-r,19-r))
	var count:=maxi(1,ceili(delta.length()/.105))
	var step_by:=delta/count
	for _i in count:
		var width:=walk_limit(p,r)
		p.x=clampf(p.x+step_by.x,-width,width)
		var z:=clampf(p.y+step_by.y,-23.4+r,19.55-r)
		if absf(p.x)>RAIL-r+EPS:
			if p.y>=BANK+r-EPS:z=maxf(BANK+r,z)
			elif p.y<=-BANK-r+EPS:z=minf(-BANK-r,z)
		p.y=z
	return p

func body_radius(unit)->float:
	return .60 if unit._kind=="boss" else .345

func move_unit(unit,vector:Vector2):
	var next:=slide(xz(unit.position),vector,body_radius(unit))
	next=elements.block(unit,next)
	if wild.active and unit!=hero and unit!=ghost and not wild.data.land(next):return
	unit.position=floor_pos(next)

func separate_actors():
	# Sailing has already been resolved for this step. Shore patrols cannot
	# push a hull, or launch a hero who has just stepped onto the beach.
	var active:=[] if wild.sail() else [hero]
	for f in foes:
		if not f.dead and not f.get("veiled",false):active.append(f.node)
	for i in active.size():
		for j in range(i+1,active.size()):
			var a=active[i]
			var b=active[j]
			var offset:=xz(b.position)-xz(a.position)
			var penetration:=body_radius(a)+body_radius(b)-offset.length()
			if penetration<=0.:continue
			var n:=offset.normalized() if offset.length_squared()>.000001 else Vector2.RIGHT
			var share:=.5 if a!=hero else (.78 if b._kind=="boss" else .33)
			motion.transfer(a,b,n)
			var from_b:=xz(b.position)
			move_unit(b,n*penetration*(1.0-share))
			var moved:=(xz(b.position)-from_b).dot(n)
			var previous:Vector3=a.position
			move_unit(a,-n*maxf(0.,penetration-moved))
			if a==hero and wild.active and not wild.data.land(xz(a.position)):
				a.position=previous
			var rest:=body_radius(a)+body_radius(b)-xz(b.position).distance_to(xz(a.position))
			if rest>.001:move_unit(b,n*rest)

func direction_to(pos:Vector2,to:Vector2,r:=.345)->Vector2:
	if trail.voyage.active:return trail.voyage.towards(pos,to,r)
	if expedition.active:return expedition.towards(pos,to,r)
	if locals.active:return locals.towards(pos,to,r)
	if wild.active:return wild.approach(pos,to,r)
	if trail.active:return pos.direction_to(to)
	var edge:=BANK+r
	var inside:=RAIL-r-.36
	var target:=Vector2(clampf(to.x,-walk_limit(to,r),walk_limit(to,r)),clampf(to.y,-23.4+r,19.55-r))
	if clear_path(pos,target,r):return pos.direction_to(target)
	# Approach a clear point on the near bank before following the crossing.
	# In particular, a fighter on the very edge of the bank must turn inward.
	var lane:=clampf(pos.x,-inside,inside)
	if absf(pos.y)>=edge-EPS and absf(pos.x)>inside+.04:
		return pos.direction_to(Vector2(lane,signf(pos.y)*(edge+.14)))
	var goal_side:=signf(target.y)
	if absf(target.y)<edge:goal_side=signf(target.y-pos.y)
	return pos.direction_to(Vector2(clampf(target.x,-inside,inside),goal_side*(edge+.36)))

func aim(unit,dir:Vector2):
	if dir.length_squared()>.001:
		unit.rotation.y=atan2(-dir.x,-dir.y)

func make_actor(kind:String,p:Vector2):
	var unit=Actor.new()
	units.add_child(unit)
	if kind=="knight":
		var rank:=0
		for other in foes:
			if other.kind=="knight":rank+=1
		unit.set_meta(&"style34",rank%3)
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
	if is_instance_valid(hero):unit.ground_height=hero.ground_height
	var health={"knight":89,"archer":70,"boss":695}[kind]
	var f={"node":unit,"kind":kind,"hp":health,"maximum":health,"clock":0.0,
		"wind":0.0,"duration":1.0,"attack":0,"dir":Vector2.DOWN,"dead":false,
		"cool":.48+foes.size()*.28,"stun":0.0,"angry":false,"speed":2.65,
		"active":false,"shove":Vector2.ZERO,"style":"","reach":0.0}
	f["title"]="Надсмотрщик" if kind=="boss" else ("Гнол-стрелок" if kind=="archer" else ("Гнол-посыльный" if stage==0 and foes.is_empty() else "Гнол-работник"))
	if town.data.runs>0:
		f.maximum=roundi(f.maximum*(1.+.17*mini(6,town.data.runs)))
		f.hp=f.maximum
	foes.append(f)
	return f

func alive_count()->int:
	var count:=0
	for f in foes:
		if not f.dead:count+=1
	return count

# One roster for fresh entry, continuation from a checkpoint and retries.
func deploy_group():
	assert(foes.is_empty())
	match stage:
		0:
			spawn_enemy("knight",-2.65,10.3).speed=3.12
			spawn_enemy("knight",2.3,9.45)
			spawn_enemy("archer",1.25,7.6)
		1:
			spawn_enemy("knight",1.35,3.8)
			spawn_enemy("archer",-1.45,.75)
			spawn_enemy("knight",-.6,-2.85)
			spawn_enemy("archer",1.85,-5.75)
		2:
			spawn_enemy("knight",-3.25,-11.3)
			spawn_enemy("knight",1.8,-12.5)
			spawn_enemy("archer",4.7,-15.0)
			spawn_enemy("archer",-4.8,-16.6)
		3:
			var bx:=0.0 if hero.position.distance_to(Vector3(0,0,-15))>4.3 else (-5.0 if hero.position.x>0 else 5.0)
			spawn_enemy("boss",bx,-15)

func refresh_gear():
	var ratio:float=hp/maxf(1.,max_hp)
	var arcane:float=mana/maxf(1.,max_mana)
	town.apply_bonus()
	max_hp=build.health()+life.health()+town.bonus_health()+gear.health()+wild.trade.health()
	max_mana=build.mana()+town.bonus_mana()
	hp=clampf(ratio,0.,1.)*max_hp
	mana=clampf(arcane,0.,1.)*max_mana

func close_gear():
	gear.close()
	panel(gear_return)

func sync_lighting22(unit):
	if is_instance_valid(unit) and unit==hero and is_inside_tree():
		display16.lighting.apply(self,detail_quality(),display16.effective_shadows())

# Both routes to the crossing need the same weather and contact shadows.
func start_crossing34():
	if stage!=1 or not abbey.visible:return
	bridge28.start_bridge(self)
	wheel34.enter(self)
	const Penumbra=preload("res://forge34/umbra.gd")
	Penumbra.new().attach(hero,self)
	for combatant in foes:
		if combatant.kind in ["knight","archer"]:Penumbra.new().attach(combatant.node,self)

func spawn_stage(index:int,city:=false,journey:=false,roam:=false):
	wheel34.unload()
	bridge28.stop()
	watch.unload()
	hunts14.unload()
	locals.unload()
	wild.unload()
	trail.set_area(journey)
	in_city=city
	abbey.visible=not city and not journey and not roam
	abbey.process_mode=Node.PROCESS_MODE_DISABLED if city or journey or roam else Node.PROCESS_MODE_PAUSABLE
	town.set_area(city)
	refresh_gear()
	reset_combat()
	for child in units.get_children():
		child.hide()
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
	mana=max_mana
	hp=max_hp
	potions=3+town.data.bag
	hero=make_actor("hero",town.last_position if city else [Vector2(-3.85,14.9),Vector2(0,8.0),Vector2(0,-6.96),Vector2(0,-8.4)][stage])
	hero.ground_height=func(p:Vector2)->float:return wild.scenery.elevation(p) if wild.active and not wild.sail() else 0.
	hero.outfit(build.race,build.job,build.dye)
	if has_save:gear.apply()
	face=Vector2.LEFT if city else FORWARD
	aim(hero,face)
	var light:=OmniLight3D.new()
	light.light_color=Color("bccde2")
	light.light_energy=.49
	light.omni_range=3.5
	light.position=Vector3(0,1.5,0)
	hero.add_child(light)
	if journey:hero.position=floor_pos(trail.base)
	elif city or roam:pass
	elif stage==0 and not quest_taken:
		keeper=make_actor("hermit",KEEPER_POS)
		aim(keeper,KEEPER_POS.direction_to(xz(hero.position)))
	else:
		deploy_group()
	state="idle"
	cooldown.fill(0.0)
	phase=0
	buffer=0
	hero_hit.clear()
	combo=0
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
	for service in [expedition,retinue,elements,realm,relics]:service.enter()
	start_crossing34()
	sync_lighting22.call_deferred(hero)

func panel(name:String):
	if page=="trail_map" and name!="trail_map":trail.mines.release_lens(self)
	if page=="talk" and name!="talk":town.hearing.close(self)
	if page=="trail_case" and name not in ["trail_case","trail_film23"]:trail.voices.close()
	if page=="trail_film23" and name!="trail_film23":trail.cinema.clear(trail)
	if page!=name:trail.speech.stop()
	var lens34:bool=(name=="trail_map" or page=="trail_map") and wild.active and (trail.rescue.stage>0 or trail.weigh.stage>0 or trail.copper.stage>0 or trail.court.stage>0 or trail.mines.active(trail))
	var device_view:bool=page=="trail_device" or name=="trail_device"
	if name!="":wild.harvest.cancel()
	motion.stop()
	if name=="pause" and page=="":
		play_fps=Engine.get_frames_per_second()
		if in_city or trail.active or wild.active or locals.active or wheel34.active(self):save_game()
	if page=="create" and name!="create":hud.creator.close()
	if page=="talents" and name!="talents":paths.close_editor()
	hud.release_all()
	if page!="" and name=="":display16.restart()
	if page=="arms20" and name!="arms20":arms20.close()
	if page=="bonds20" and name!="bonds20":bonds20.close()
	page=name
	if page=="trail_map" and trail.index<trail.limit() and not trail.road.agreed and trail.road.near():
		trail.speech.say(trail," ".join(trail.journal.introduction(trail)),trail.Story.JOURNEYS[trail.index].npc)
	if page=="trail_case":
		if trail.index<12:
			if trail.voices.chapter==trail.index:trail.speech.say(trail,trail.voices._line,trail.voices._story.speaker)
		elif trail.index<trail.TOTAL:
			var scene:Dictionary=trail.Story.JOURNEYS[trail.index]
			trail.speech.say(trail,scene.scene,scene.npc)
	if lens34:update_camera(1.)
	if device_view and trail.active and trail.kind in ["weigh","knock"]:update_camera(1.)
	if name=="district" and locals.guide in ["companion","landmark"]:update_camera(1.)
	# The journal and full-screen ledgers cover the scene. Avoid drawing
	# the entire city behind a book on battery-limited mobile devices.
	visible=not legacy20.handles(name) and not heirs.handles(name) and name not in ["lands21","watch19","touch16","settings16","growth","tracker","adventure","atlas15","exp15","ret15","rel15","elem15","realm15","saga"] and (hud.cover==null or name not in ["title","prologue"])
	get_tree().paused=legacy20.handles(page) or heirs.handles(page) or atlas15.is_menu(page) or page.begins_with("trail_") or page in ["wander28","lands21","watch19","touch16","tracker","settings16","growth","legends14","arena14","vein14","talents","pause","help","perks","confirm","oath","lore","sheet","talk","journal","atlas","workshop","tale","caravan","saga","stable","life","profiles","district","politics","castbook","bag","crafting","residents","keep","adventure","justice","frontier","dangers","region_book","folio"]
	hud.queue_redraw()

func command(cmd:String,skill_axis:=Vector2.ZERO):
	if cmd.begins_with("wheel34_"):
		wheel34.command(self,cmd)
		return
	if cmd=="finish19":
		action19.begin(action19.shown)
		return
	if cmd in ["harvest_hit","harvest_rail","harvest_back"]:
		if cmd=="harvest_back":wild.harvest.cancel()
		else:wild.harvest.hit()
		return
	if wild.harvest.active() and cmd not in ["pause","sound","title"]:return
	sound.play("ui")
	if resolving:return
	if lands21.command(cmd):return
	if legacy20.command(cmd):return
	if watch.command(cmd):return
	if heirs.command(cmd):return
	if cmd=="gear_open" and page=="tracker":return
	if assist.command(cmd):return
	if touchpad.command(self,cmd) or display16.command(self,cmd):return
	if cmd.begins_with("track16_") and tracker.command(cmd):return
	if cmd=="growth" and page in ["sheet","pause"] and has_save:
		growth_return=page
		panel("growth")
		return
	if cmd=="growth_back" and page=="growth":
		panel(growth_return)
		return
	if arena14.command(cmd,skill_axis) or hunts14.command(cmd) or markets14.command(cmd):return
	if legends14.command(cmd):return
	if cmd=="atlas15_open" and page=="adventure":
		panel("atlas15")
		return
	if cmd=="atlas15_back" and page=="atlas15":
		panel("adventure")
		return
	if cmd.begins_with("atlas15_volume_") and page=="atlas15":
		var key:=cmd.trim_prefix("atlas15_volume_")
		if key.is_valid_int() and int(key) in range(9):
			saga.open()
			saga.command("saga_shelf")
			saga.command("saga_book"+key)
		return
	if cmd=="atlas15_story" and page=="atlas15":
		saga.open()
		return
	if expedition.command(cmd) or retinue.command(cmd) or realm.command(cmd) or relics.command(cmd) or elements.command(cmd):return
	if page=="folio" or cmd.begins_with("folio_"):
		folio.command(cmd)
		return
	if page=="region_book":
		region_book.command(cmd)
		return
	if cmd=="region_open" and page in ["atlas","adventure"]:
		region_book.open(self,wild.atlas._picked if page=="atlas" else locals.area())
		return
	if domain.command(cmd):return
	if page=="frontier" and frontier.command(cmd):return
	if page=="dangers" and dangers.command(cmd):return
	if page=="residents" and residents.command(cmd):return
	if bag.command(cmd):return
	if page=="crafting" and crafting.command(cmd):return
	if page=="castbook" and castbook.command(cmd):return
	if page=="politics" and politics.command(cmd):return
	if siege.active and page=="" and cmd.begins_with("siege_"):
		siege.command(cmd)
		return
	if cmd=="council" and has_save and page=="" and not siege.active:
		politics.open()
		return
	if profiles.command(cmd):return
	if cmd=="saga_open" and page=="" and has_save:
		saga.open()
		return
	if cmd=="stable_open" and page=="" and has_save:
		stable.open()
		return
	if page=="saga" and saga.command(cmd):return
	if page=="life" and life.command(cmd):return
	if (page=="stable" or cmd.begins_with("stable_")) and stable.command(cmd):return
	if locals.command(cmd):return
	if cmd=="gear_open" and has_save and page in ["","atlas","sheet","bag"]:
		gear_return=page
		wild.stop_walk()
		panel("workshop")
		gear.open()
		return
	if page=="workshop" and gear.command(cmd):return
	if wild.command(cmd):return
	if cmd=="talents" and page in ["sheet","trail_map","atlas","","bag"]:
		if page=="" and not in_city and not wild.active:return
		path_return=page
		panel("talents")
		return
	if cmd=="talent_back" and page=="talents":
		if paths.cancel_rename():return
		panel(path_return)
		return
	if paths.command(cmd,skill_axis):return
	if trail.command(cmd):return
	if town.command(cmd):return
	match cmd:
		"new":
			begin_creation()
		"enter":
			if page!="create" or not draft.valid():return
			if not profiles.prepare():return
			draft.hero_name=draft.clean_name(draft.hero_name)
			build=draft
			has_save=true
			quest_taken=false
			gift=-1
			checkpoint=0
			saved_gift=-1
			town.fresh()
			trail.fresh()
			paths.fresh()
			gear.fresh()
			wild.fresh()
			for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26,wheel34]:service.fresh()
			spawn_stage(0,true)
			save_game()
			panel("")
			update_camera(1.0)
			sound.play("signal")
			if profiles.pocket.warned:note("Сохрани код героя до закрытия файла",6.)
			else:note("Ясный город   ·   Восточные ворота",2.8)
			if OS.has_feature("web"):print("DEV34_ENTERED ",in_city)
		"meet":approach_keeper()
		"oath","lore":
			if keeper!=null:panel(cmd)
		"accept":
			if page!="oath" or keeper==null:return
			quest_taken=true
			save_game()
			var start:=xz(hero.position)
			spawn_stage(0)
			hero.position=floor_pos(start)
			face=Vector2(.83,-.56).normalized()
			aim(hero,face)
			camera_target=hero.position
			grace=1.4
			panel("")
			update_camera(1.0)
			sound.play("reply")
			note("Проведи от кнопки атаки, чтобы прицелиться",4)
		"continue","retry":
			if not has_save:return
			gift=saved_gift
			spawn_stage(checkpoint,cmd=="continue" and town.last_home)
			if cmd=="continue" and wheel34.active(self):
				hero.position=floor_pos(wheel34.station)
			panel("")
			update_camera(1.0)
			if OS.has_feature("web"):print("DEV34_RESUMED ",in_city)
		"zoom":
			zoom_mode=(zoom_mode+1)%ZOOM.size()
			zoom_to=ZOOM[zoom_mode]
			save_game()
		"quality":
			quality=(quality+1)%display16.PRESETS.size()
			display16.reset()
			tune_rendering()
			save_game()
		"sheet":panel("sheet")
		"pause","perks","help","confirm":panel(cmd)
		"resume":panel("")
		"sound":
			muted=not muted
			if muted:trail.speech.stop()
			sound.set_enabled(not muted)
			save_game()
		"shadows":
			display16.shadow_mode=(display16.shadow_mode+1)%3
			tune_rendering()
			save_game()
		"title":
			spawn_stage(0)
			panel("title")
		"gift0","gift1","gift2":
			if page!="perks" or stage!=0 or alive_count()!=0:return
			gift=cmd.right(1).to_int()
			panel("")
			next_stage()

func note(msg:String,duration:=2.1):
	notice=msg
	notice_time=duration

func next_stage():
	if stage>=3:return
	if stage==1:
		wheel34.unload()
		bridge28.stop()
	stage+=1
	reset_combat()
	checkpoint=stage
	saved_gift=gift
	potions=mini(4+town.data.bag,potions+1)
	hp=minf(max_hp,hp+52)
	mana=minf(max_mana,mana+36)
	state="idle"
	cast=false
	phase=0.
	hero_hit.clear()
	dismiss()
	history.clear()
	last_hit=-8.0
	cooldown[3]=0.
	grace=1.25
	save_game()
	hud.release_all()
	bolts.clear()
	for old in foes:
		old.node.hide()
		old.node.queue_free()
	foes.clear()
	arrows.clear()
	deploy_group()
	if stage==1:
		start_crossing34()
		note("Старая ель пройдена   ·   На тропе новый отряд",3.0)
	elif stage==2:
		sound.play("signal")
		note("Тропа пройдена   ·   Новый отряд у частокола",3.0)
	elif stage==3:
		sound.play("boss")
		note("Частокол взят   ·   Срази Надсмотрщика",2.5)
		grace=2.25
		ring(xz(foes[0].node.position),3.5,Color("ff8a36"),1.8)

# During full-screen inspection the game is already paused. Clear only
# temporary input there. Committed results are saved by the tool itself.
func rest34():
	if page=="" and hp>0:
		panel("pause")
	elif page=="trail_map":
		hud.release_all()
		hud.queue_redraw()

func _notification(what):
	if not is_node_ready():return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_IN]:
		var focused:bool=what==NOTIFICATION_APPLICATION_FOCUS_IN
		trail.speech.focus(focused)
		town.hearing.focus(self,focused)
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:rest34()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if menu_back():return
		elif page=="workshop":close_gear()
		elif wild.back():return
		elif page=="talents":command("talent_back")
		elif page.begins_with("trail_"):trail.back()
		elif page=="title":get_tree().quit()
		elif page=="create":hud.creator.back()
		elif page=="lore":panel("oath")
		elif page in ["talk","journal"]:panel("")
		elif page=="atlas":panel("journal" if in_city else "pause")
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
		if f.dead or f.get("veiled",false):continue
		var dist=hero.position.distance_to(f.node.position)
		if dist<limit:
			best=f
			limit=dist
	return best

# Project the ground only after enemy hit testing has had its turn.
func ground(pos:Vector2)->Vector2:
	var origin:=camera.project_ray_origin(pos)
	var ray:=camera.project_ray_normal(pos)
	var down:=minf(-.001,ray.y)
	var point:=xz(origin-ray*origin.y/down)
	if wild.active:
		# Invert the terrain projection. Five iterations for a pointer tap,
		# never in the per-frame controller projection.
		for i in 6:
			var height:float=wild.scenery.elevation(point)
			var next:=xz(origin+ray*((height-origin.y)/down))
			if next.distance_squared_to(point)<.0001:return next
			point=next
	return point

func screen_dir(stick:Vector2)->Vector2:
	if stick.length_squared()<.00001:return Vector2.ZERO
	var center:=camera.unproject_position(hero.position)
	var axis:Vector2
	if wild.active:
		var offset:=center+stick.normalized()*32.
		var ray:=camera.project_ray_normal(offset)
		var start:=camera.project_ray_origin(offset)
		axis=xz(start+ray*((hero.position.y-start.y)/minf(-.001,ray.y))-hero.position)
	else:axis=ground(center+stick.normalized()*32.)-ground(center)
	return axis.normalized()*minf(1.,stick.length())

func tap(pos:Vector2):
	if assist.tap(pos):return
	if locals.active and locals.tap(pos):return
	if wild.active and wild.tap(pos):return
	if in_city:
		town.tap(pos)
		return
	if keeper!=null and pos.distance_to(camera.unproject_position(keeper.position+Vector3.UP))<95:
		approach_keeper()
		return
	if state not in ["idle","run"]:return
	var axis:=ground(pos)-xz(hero.position)
	if axis.length()<.15:return
	destination=null
	face=axis.normalized()
	aim(hero,face)
	ring(xz(hero.position)+face*1.15,.22,Color("ead596"),.28)

func look_dir(axis:=Vector2.ZERO)->Vector2:
	if axis.length_squared()>.001:return axis.normalized()
	var locked:Vector2=assist.direction()
	if not locked.is_zero_approx():return locked
	if move_dir.length_squared()>.001:return move_dir.normalized()
	return face

func echo_pos(d:Vector2):
	var here:=xz(hero.position)
	for delta in [d*.72+d.orthogonal()*.79,d*.72-d.orthogonal()*.79,d*.87,-d*.83]:
		var spot:Vector2=here+delta
		if not legacy20.clear(here,spot,.30) or (wild.active and not wild.data.land(spot)):continue
		var free:=true
		for f in foes:
			if not f.dead and not f.get("veiled",false) and spot.distance_to(xz(f.node.position))<body_radius(f.node)+.14:
				free=false
				break
		if free:return spot
	return null

func summon(d:Vector2):
	if ghost!=null:return
	if history.is_empty():
		note("Сначала атакуй. Тень помнит удары за %d с"%int(legacy20.memory()))
		return
	var spot=echo_pos(d)
	if spot==null:
		note("Для Тени нет места. Отступи на шаг")
		return
	cooldown[3]=8. if gift==1 else 12.
	legacy20.begin()
	ghost_frames=history.duplicate(true)
	var start:float=ghost_frames[0].time
	var angle:float=ghost_frames[0].face.angle_to(d)
	for event in ghost_frames:
		event.face=event.face.rotated(angle)
		event.time-=start
	ghost_frames[0].time=0.
	echo_time=0.
	ghost=make_actor("hero",spot)
	ghost.outfit(build.race,build.job,build.dye)
	aim(ghost,d)
	var aura:=ShaderMaterial.new()
	aura.shader=preload("res://actors/spirit.gdshader")
	aura.set_shader_parameter("tint",legacy20.color())
	aura.set_shader_parameter("power",float(legacy20.rank()-1)*.25)
	for part in ghost.find_children("*","MeshInstance3D",true,false):
		if part.name!="Contact":
			part.material_override=aura
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring(spot,1.25,legacy20.color(),.44)
	sound.play("echo")

func heal_flask():
	if potions<=0 or hp<=0 or hp>=max_hp or cooldown[4]>0:return
	potions-=1
	hp=minf(hp+74,max_hp)
	cooldown[4]=1.6
	sound.play("heal")
	ring(xz(hero.position),1.6,Color("88ffbd"),.5)

func action(i:int,axis:=Vector2.ZERO,pressed_serial:=-1):
	if wheel34.active(self):return
	if hunts14.finished():return
	if in_city or wild.sail() or (locals.active and not locals.hostile()):return
	if locals.active:locals.stop()
	if wild.active:wild.stop_walk()
	if page!="" or hp<=0:return
	if keeper!=null:
		if i==0:approach_keeper()
		return
	if i in [0,2,3,5]:watch.break_cover()
	var d:=look_dir(move_dir if i==2 and axis.is_zero_approx() else axis)
	if i==0:
		var marked:int=reply33.spend(self,pressed_serial)
		if marked!=0:
			# Commit to the chosen direction. Neither target lock nor movement
			# is overridden. Leaving guard early exposes us to a second foe.
			begin_swing(d)
			hero_hit.reply_id=marked
			length_sec*=.85
			return
		buffer=.19
		buffer_dir=d
		return
	if i==5:
		powder(axis)
		return
	if i==3 and legacy20.can_swap():
		legacy20.swap()
		return
	if i<0 or i>=cooldown.size() or cooldown[i]>0:return
	if i==4:
		heal_flask()
		return
	if i==3:
		summon(d)
		return
	if state=="dodge":return
	if siege.active or not in_city:
		if not tempo.spend(i):
			note("Выносливость восстанавливается",.8)
			return
	cast=false
	face=d
	phase=0.
	buffer=0.
	attack_held=false
	destination=null
	hero_hit.clear()
	aim(hero,face)
	if i==1:
		cooldown[i]=.83
		state="block"
		length_sec=.52
		ring(xz(hero.position),1.18,Color("ffdc89"),.28)
	elif i==2:
		state="dodge"
		length_sec=.36
		cooldown[i]=1.04
		invulnerable=maxf(invulnerable,.25)
		sound.play("roll")

func start_hit(weak:=false)->Dictionary:
	return {"done":false,"victims":[],"blade":PackedVector3Array(),"last":0.0,"weak":weak}

func begin_swing(d:Vector2):
	reply33.clear()
	cast=build.job==1
	combo=(combo+1)%3 if elapsed-last_hit<1.02 else 0
	last_hit=elapsed
	buffer=0.
	face=d
	aim(hero,face)
	state="attack"
	phase=0.
	destination=null
	var base:float=[.46,.49,.61][combo]
	if build.job==2:base=[.43,.47,.54][combo]
	if cast:base=.54
	length_sec=base/(build.attack_speed()*paths.swing_speed())
	hero_hit=start_hit(cast and mana<SPELL_COST)
	if not cast:hero_hit.carry=motion.windup(d.normalized())
	relics.begin(hero_hit)

# Closest point on a physical blade versus a vertical body capsule.
# Resolve the torso in XZ first, then the round head and foot caps in XYZ.
func blade_contact(a:Vector3,b:Vector3,p:Vector3,r:float,h:float)->Variant:
	var edge:=b-a
	var lateral:=xz(edge)
	var t:=clampf(xz(p-a).dot(lateral)/maxf(.0000001,lateral.length_squared()),0.,1.)
	var nearest:=a+edge*t
	var axis:=p+Vector3.UP*clampf(nearest.y-p.y,r,h-r)
	if absf(axis.y-nearest.y)>.00001:
		t=clampf((axis-a).dot(edge)/maxf(.0000001,edge.length_squared()),0.,1.)
		nearest=a+edge*t
	if nearest.distance_squared_to(axis)<=(r+.083)*(r+.083):return nearest
	return null

# Interpolate BOTH endpoints from the live animated sockets. No wedge or nearest
# enemy damage. One touched body is counted once for the entire stroke.
func blade_sweep(unit,hit:Dictionary,d:Vector2,chain:int,echo:bool,t:float):
	var now:PackedVector3Array=unit.blade_points()
	var prev:PackedVector3Array=hit.blade
	var old:float=hit.last
	hit.last=t
	hit.blade=now
	if t<BLADE_LOCK or old>BLADE_END or now.size()!=2:return
	if prev.size()!=2:prev=now
	var u:=clampf((BLADE_LOCK-old)/maxf(.00001,t-old),0.,1.)
	var v:=clampf((BLADE_END-old)/maxf(.00001,t-old),0.,1.)
	var before:=PackedVector3Array([prev[0].lerp(now[0],u),prev[1].lerp(now[1],u)])
	var blade:=PackedVector3Array([prev[0].lerp(now[0],v),prev[1].lerp(now[1],v)])
	var origin:=xz(unit.position)
	var power:float=([28.,30.,45.] if build.job==2 else [32.,35.,54.])[chain]*build.damage(false)
	var tint:=Color("c0e8fa") if chain!=2 else Color("ffe193")
	if echo:
		power*=1. if gift==1 else .72
		tint=legacy20.color()
	var life:=.078 if build.job==2 else .098
	effects.append({"type":"steel","a":before,"b":blade,"life":life,"max":life,"color":tint})
	var travel:=maxf(before[1].distance_to(blade[1]),before[0].distance_to(blade[0]))
	var samples:=clampi(ceili(travel/.075),1,24)
	elements.sweep(hit,before,blade,chain,echo)
	for f in foes:
		if f.dead or f.get("veiled",false) or hit.victims.has(f.node):continue
		var center:=xz(f.node.position)
		var off:=center-origin
		if d.dot(off)<0. or off.length_squared()>12.25 or not clear_path(origin,center):continue
		if elements.props.obstruction(origin,center,.06)!=null:continue
		var height:=2.68 if f.kind=="boss" else 1.90
		for k in range(samples+1):
			var alpha:=float(k)/samples
			var hilt:=before[0].lerp(blade[0],alpha)
			var tip:=before[1].lerp(blade[1],alpha)
			var point=blade_contact(hilt,tip,f.node.position,body_radius(f.node),height)
			if point==null:continue
			hit.victims.append(f.node)
			var amount:float=paths.blade_damage(f,chain,echo,power)
			amount=relics.blade(hit,f,chain,echo,amount)
			amount=legacy20.strike(f,amount,echo,hit)
			var side:Vector2=xz(f.node.position).direction_to(origin)
			if chain!=2 and f.get("cover25",false) and f.dir.dot(side)>.56 and not echo:
				motion.load_guard(f,.18)
				amount*=.76
			damage_foe(f,amount*(1.24 if gift==0 else 1.),off.normalized(),chain==2,point,false,0 if echo else hit.get("reply_id",0))
			paths.stagger(f,chain,echo)
			if gift==2:hp=minf(max_hp,hp+4.5)
			break

func strike_pose(unit,hit:Dictionary,d:Vector2,chain:int,magic:bool,t:float,duration:float,echo:bool):
	relics.pose(unit,hit,chain,t,magic,echo)
	var lock:=CAST_POINT if magic else BLADE_LOCK
	if not hit.done and t>=lock:
		hit.done=true
		if not echo:
			# A skill can spend the staff's mana between wind-up and contact.
			# Record the actual shot so the echo and the judge agree.
			if magic and mana<SPELL_COST:hit.weak=true
			if (trail.active or wild.active or locals.active) and trail.route==3 and trail.index in [44,45,46]:trail.frost32.observe_combo(chain,magic)
			history.append({"time":elapsed-t*duration,"face":d,"duration":duration,"combo":chain,"cast":magic,"weak":hit.weak,"grip":hit.get("grip",0)})
		if magic:
			if not echo and not hit.weak:mana=maxf(0.,mana-SPELL_COST)
			launch_spell(unit,d,chain,echo,hit.weak,hit.get("grip",-1),hit.get("reply_id",0))
		else:
			sound.play("thrust" if build.job==2 and chain!=2 else ("heavy" if chain==2 else "swing"))
	if not magic:blade_sweep(unit,hit,d,chain,echo,t)

func launch_spell(unit,dir:Vector2,chain:int,is_echo:bool,weak:=false,grip:=-1,reply_id:=0):
	if is_echo:reply_id=0
	var origin:Vector3=unit.cast_origin()
	var hand:=xz(origin)
	var p:=xz(unit.position)
	var damage:float=(16.0 if weak else (48.0 if chain==2 else 34.0))*build.damage(true)
	var heavy:=not weak and chain==2
	if is_echo and gift!=1:damage*=.72
	if gift==0:damage*=1.24
	damage=paths.bolt_damage(damage,is_echo)
	damage=relics.bolt(damage,chain,is_echo,weak,grip)
	# A foe in contact may already be between the torso and the crystal.
	# Check that span before the projectile is allowed to leave the staff.
	sound.play("crystal")
	var close=intercept(p,hand)
	if elements.bolt(p,hand,is_echo,heavy,close):return
	if close!=null:
		damage=paths.instinct.bolt_power(paths,close,damage,is_echo,weak)
		damage=arms20.impact(close,damage,heavy,is_echo,weak)
		damage=legacy20.strike(close,damage,is_echo,{})
		damage_foe(close,damage,dir,heavy,null,false,reply_id)
		paths.on_bolt(close,damage,is_echo,weak)
		if gift==2:hp=minf(max_hp,hp+4.5)
		ring(xz(close.node.position),1.1,Color("bf99ff"),.31)
		return
	if not clear_path(p,hand):
		sparks(p,Color("eec8ff"))
		return
	bolts.append({"p":hand,"h":origin.y,"dir":dir,"left":9.2,"damage":damage,"echo":is_echo,"heavy":heavy,"weak":weak,"serial20":legacy20.serial,"reply_id":reply_id})
	ring(hand,.45 if weak else .65,Color("b094ed"),.26)

# Ray vs expanded circle gives the first impact, even inside a single tick.
func contact(a:Vector2,b:Vector2,c:Vector2,r:float)->float:
	var v:=b-a
	var w:=a-c
	var k:=w.length_squared()-r*r
	if k<=0:return 0.
	var dot:=w.dot(v)
	var det:=dot*dot-v.length_squared()*k
	if det<0. or dot>=0. or v.length_squared()<=.0000001:return INF
	var t:=(-dot-sqrt(det))/v.length_squared()
	return t if t<=1. else INF

func intercept(a:Vector2,b:Vector2):
	var best:=INF
	var victim=null
	for f in foes:
		if f.dead or f.get("veiled",false):continue
		var center:=xz(f.node.position)
		var at:=contact(a,b,center,body_radius(f.node)+.27)
		if at<best and clear_path(a,a.lerp(b,at)) and clear_path(a.lerp(b,at),center):
			victim=f
			best=at
	return victim

func update_spells(dt:float):
	for i in range(bolts.size()-1,-1,-1):
		var bolt=bolts[i]
		var previous:Vector2=bolt.p
		var travel:=minf(dt*15.,bolt.left)
		bolt.p+=bolt.dir*travel
		bolt.left-=travel
		var victim=intercept(previous,bolt.p)
		if elements.bolt(previous,bolt.p,bolt.echo,bolt.heavy,victim):
			bolts.remove_at(i)
			continue
		if victim!=null:
			bolt.damage=paths.instinct.bolt_power(paths,victim,bolt.damage,bolt.echo,bolt.weak)
			bolt.damage=arms20.impact(victim,bolt.damage,bolt.heavy,bolt.echo,bolt.weak)
			bolt.damage=legacy20.strike(victim,bolt.damage,bolt.echo,bolt)
			damage_foe(victim,bolt.damage,bolt.dir,bolt.heavy,null,false,bolt.get("reply_id",0))
			paths.on_bolt(victim,bolt.damage,bolt.echo,bolt.weak)
			if gift==2:hp=minf(max_hp,hp+4.5)
			ring(xz(victim.node.position),1.33,Color("bf99ff"),.34)
			bolts.remove_at(i)
		elif bolt.left<=0 or not clear_path(previous,bolt.p):
			sparks(previous,Color("ccaafa"))
			bolts.remove_at(i)


func damage_foe(f,amount:float,dir:Vector2,strong:=false,point=null,execution:=false,reply_id:=0):
	if f.dead:return
	if arena14.active and arena14.shielded(f):return
	watch.break_cover()
	amount=elements.outgoing(f,amount,strong)
	if trail.active or wild.active or locals.active:amount=trail.ai.hit(f,amount)
	amount=paths.outgoing(f,amount)
	if town.data.oath and hp>0 and hp<max_hp:
		var recovered:=minf(3.,max_hp-hp)
		hp+=recovered
		floating.append({"p":xz(hero.position),"text":"+"+str(ceili(recovered)),"life":.57,"color":Color("8beabe")})
	if counter_time>0:
		amount*=1.5
		counter_time=0.
		strong=true
		ring(xz(f.node.position),1.25,Color("96f9ec"),.45)
	amount*=1.+clampf(weapon_bonus,0.,5.)
	amount*=(1.+crafting.power())*(1.+guild17.opener(f))
	amount*=gear.runes.attack(gear,f,strong)
	amount=motion.hit(f,amount,strong)
	if reply_id!=0:amount=reply33.contact(self,f,reply_id,amount)
	if execution and amount>0.:amount=f.hp
	impact.interrupt(f,amount,strong)
	if roundi(amount)>0:paths.engage()
	f.hp=maxf(0.,f.hp-roundi(amount))
	if hunts14.active and hunts14.guard(f):return
	# The death launch owns the falling pose. A new overlay would outlive the departing mesh.
	if f.hp>0. and not elements.reaction and amount>0.:f.node.react_to_hit(strong,dir)
	var p:=xz(f.node.position)
	if f.kind!="boss":
		f.shove=dir.normalized()*(4.35 if strong else 1.8)*(1.12 if f.kind=="archer" else 1.)/sqrt(motion.mass(f))
		if strong or f.wind<=0:
			f.stun=maxf(f.stun,.29 if strong else .13)
			f.wind=0
	f.active=true
	if point!=null:
		sparks(xz(point),Color("ffcc71"))
		effects.back().height=point.y
	else:sparks(p,Color("ffcc71"))
	floating.append({"p":p,"text":str(roundi(amount)),"life":.72,"color":Color("ffeca9")})
	impact_time=.075 if strong else .033
	shake=.105 if strong else .045
	sound.play("hit")
	if f.hp<=0:remove_foe(f,dir,strong,execution)

func remove_foe(f,dir:Vector2,strong:bool,execution:bool,surrender:=false):
	if execution:legacy20.execute()
	f.dead=true
	f.clock=0.
	paths.instinct.kill(paths)
	guild17.fallen()
	if surrender:
		f.node.hide()
	else:impact.launch(f,dir,strong)
	if not arena14.active and not hunts14.active and not expedition.active:
		frontier.kill(f)
		retinue.fallen(f)
		realm.fallen(f)
		relics.fallen(f)
	if wild.active:wild.packs.kill(f)
	elif locals.active:locals.kill(f)
	var point:=xz(f.node.position)
	if surrender:
		floating.append({"p":point,"text":"Сдался","life":1.4,"color":Color("b5e7ac")})
	else:
		ring(point,1.15,Color("60c5f2"),.53)
		sound.play("death")

func update_hero(dt:float):
	reply33.tick(self)
	if locals.active and locals.kind=="belfry" and locals.level==3 and locals.bell.river.aboard:
		locals.bell.river.steer(locals,dt)
		return
	action19.cooldown=maxf(0.,action19.cooldown-dt)
	hero.sneaking="watch" in self and watch.sneaking and (wild.active or trail.active or locals.active) and not wild.sail() and not stable.is_mounted()
	legacy20.shot=maxf(0.,legacy20.shot-dt)
	while not history.is_empty() and elapsed-history.front().time>legacy20.memory():history.pop_front()
	motion.tick(dt)
	update_powder(dt)
	var travel:=move_dir
	if locals.active:travel=locals.drive(dt,travel)
	if travel.length_squared()>.00001:destination=null
	if destination!=null:
		if xz(hero.position).distance_to(destination)<.08:
			destination=null
			motion.route_speed=0.
		else:travel=direction_to(xz(hero.position),destination)
	if state in ["idle","run"]:
		if (buffer>0. or attack_held) and not wild.sail():
			begin_swing(buffer_dir if buffer>0. else look_dir(hud.auto_dir))
			travel=move_dir
		else:
			state="idle"
			var manual:bool=destination==null and (not locals.active or locals.trail.is_empty() and locals.target=="")
			if travel.length_squared()>.00001 or (manual and not motion.velocity.is_zero_approx()):
				var start:=xz(hero.position)
				var speed:float=5.12*build.pace()*(1.+gear.speed())
				if wild.active and (wild.sail() or not wild.danger()):
					speed=stable.cruising(travel)*(1. if wild.sail() else trail.ai.footing())
				elif locals.active and not locals.hostile():speed=stable.ground_speed(4.85)
				else:
					if wild.active or locals.hostile():speed*=trail.ai.footing()
					speed*=1.+crafting.speed()
				if hero.sneaking:speed*=.63
				# Keep the narrow left gangway usable past the fallen span.
				if wheel34.art and wheel34.outcome==wheel34.LOST and absf(start.y)<1.3 and start.x> -1.82:
					speed*=.62
				var delta:Vector2
				if destination!=null and not wild.active and not stable.is_mounted():
					delta=motion.route_step(travel,speed,dt,start.distance_to(destination))
				else:
					delta=motion.walk(travel,speed,dt,manual)
					if destination!=null:delta=delta.limit_length(start.distance_to(destination))
				move_unit(hero,delta)
				var actual:=xz(hero.position)-start
				motion.steer(delta,actual)
				if actual.length_squared()>.0000001:
					face=actual.normalized()
					if wild.sail() or stable.is_mounted():
						hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-face.x,-face.y),1.-exp(-dt*(13. if wild.sail() else 31.)))
					else:motion.turn_body(hero,face,dt,actual.length()/maxf(dt,.00001))
				if actual.length_squared()>.0000001:state="run"
	var active:=state in ["dodge","attack","block"]
	if state!="block":motion.planted=Vector2.ZERO
	if active:
		if state!="block" or motion.mode>=0:motion.stop()
		var old:=phase
		phase=minf(1.,phase+dt/length_sec)
		if state=="dodge":
			face=motion.roll_step(face,travel,old,phase)
			aim(hero,face)
		elif action19.executing():action19.advance(old,phase)
		else:
			# Drag the attack button while winding up. Once the hand commits,
			# the weapon follows its arc even if the player is strafing away.
			if state=="attack" and not hero_hit.done and attack_held and hud.auto_dir.length_squared()>.001:
				face=hud.auto_dir.normalized()
				aim(hero,face)
			if state=="block" and travel.length_squared()>.001:
				face=travel.normalized()
				aim(hero,face)
			var slow:=.64
			if state=="attack":
				var weight:=smoothstep(.17,.37,phase)*(1.-smoothstep(.57,.84,phase))
				var min_pace:=.53 if cast or build.job==2 else .36
				min_pace=relics.tempo(min_pace,hero_hit)
				slow=lerpf(.81,min_pace,weight)
			var step_by:Vector2=travel.limit_length(1)*dt*5.12*build.pace()*slow
			if state=="block":
				step_by=motion.brace_step(travel,5.12*build.pace()*slow,dt)
			if state=="attack" and hero_hit.has("carry"):
				step_by=motion.commit(step_by,hero_hit.carry,old*length_sec,dt)
			move_unit(hero,step_by)
	hero.finishing=action19.executing()
	if not (wild.active and stable.pose(dt)):
		hero.pose(dt,state,phase,combo,cast)
		if hero.stepped and state=="run" and not wild.sail():sound.play("step")
	if action19.executing():action19.pose(phase)
	elif state=="attack":strike_pose(hero,hero_hit,face,combo,cast,phase,length_sec,false)
	if active and phase>=1.:
		if action19.executing():hero_hit.clear()
		state="idle"
		phase=0.
		cast=false

func dismiss():
	if is_instance_valid(ghost):
		ring(xz(ghost.position),1.1,legacy20.color(),.36)
		ghost.queue_free()
	ghost=null
	ghost_frames.clear()
	echo_time=0.

func update_ghost(dt:float):
	if ghost==null:return
	echo_time+=dt
	if ghost_frames.is_empty():
		dismiss()
		return
	var frame=ghost_frames.front()
	if echo_time<frame.time:
		ghost.pose(dt,"idle",0)
		return
	if not frame.has("hit"):
		legacy20.focus(frame)
		frame.hit=start_hit(frame.get("weak",false))
		frame.hit.grip=frame.get("grip",0)
		aim(ghost,frame.face)

	var t:=clampf((echo_time-frame.time)/frame.duration,0.,1.)
	legacy20.lunge(frame,t)
	ghost.pose(dt,"attack",t,frame.combo,frame.cast)
	strike_pose(ghost,frame.hit,frame.face,frame.combo,frame.cast,t,frame.duration,true)
	if t>=1. or (ghost_frames.size()>1 and echo_time>=ghost_frames[1].time and frame.hit.done):
		ghost_frames.pop_front()


func ring(p:Vector2,r:float,color:Color,life:float):
	_mote("ring",p,r,color,life)

func sparks(p:Vector2,color:Color):
	_mote("sparks",p,1.15,color,.31)

func _mote(kind:String,p:Vector2,r:float,color:Color,life:float):
	# No gameplay state lives in the transient ring/spark descriptors.
	var m:Dictionary=mote_pool.pop_back() if not mote_pool.is_empty() else {"reusable":true}
	m.type=kind
	m.p=p
	m.radius=r
	m.color=color
	m.life=life
	m.max=life
	effects.append(m)

func parry(source=null):
	reply33.open(self,source)
	legacy20.parry(source)
	paths.on_parry()
	relics.parry()
	sound.play("parry")
	var p:=xz(hero.position)
	ring(p,2.1,Color("a2f9ff"),.42)
	if source is Dictionary and source.get("kind")=="knight" and is_instance_valid(source.get("node")) and hero._job==0 and detail_quality()>0:
		var hit:Vector3=hero.bind_guard34(source.node)
		effects.append({"type":"clash34","p":xz(hit),"at":hit,"life":.32,"max":.32,"color":Color("ffbb50")})
	else:sparks(p,Color("fcffbf"))
	shake=.12
	impact_time=.065
	floating.append({"p":p,"text":"Парирование","life":.72,"color":Color("adffff")})

func evade():
	if state!="dodge" or phase>.54 or counter_time>0:return
	counter_time=2.2
	legacy20.evade()
	impact.focus()
	paths.instinct.dodge(paths)
	var p:=xz(hero.position)
	ring(p,1.42,Color("79f2e4"),.5)
	floating.append({"p":p,"text":"Уклонение  ·  +50% к удару","life":1.1,"color":Color("88ffdc")})

func take_hit(amount:float,source,smash:=false,incoming:=Vector2.ZERO):
	if hp<=0:return
	if invulnerable>0:
		if source!=null:evade()
		return
	if locals.active:locals.stop()
	if wild.active:
		if wild.sail() or wild.pos().distance_to(wild.center(wild.region(wild.pos())))<wild.packs.SAFE:return
		wild.harvest.cancel("Сбор прерван ударом")
		wild.stop_walk()
	watch.break_cover()
	if source!=null:amount*=source.get("mult",1.)
	if source!=null:incoming=xz(hero.position).direction_to(xz(source.node.position))
	var guarded:=state=="block" and not smash and face.dot(incoming)>.32
	if guarded:
		if phase*length_sec<=Tempo.PARRY_WINDOW and source!=null:
			parry(source)
			var heavy=source.kind=="boss"
			source.stun=.62 if heavy else 1.25
			source.wind=0.0
			damage_foe(source,44.0+(12.*paths.rank(1) if paths.active()==paths.BASTION else 0.),xz(hero.position).direction_to(xz(source.node.position)),true)
			return
		if tempo.absorb(amount):
			amount=ceilf(amount*.22)
			sound.play("parry")
		else:
			guarded=false
			state="idle"
			note("Защита пробита",.85)
	hero.react_to_hit(smash,-incoming,guarded)
	if paths.active()==paths.BASTION:amount*=1.-.04*paths.rank(0)
	amount=paths.received(amount)*(1.-crafting.armor())*(1.-guild17.mitigation())
	amount*=gear.runes.guard(gear,smash)
	amount=relics.guard(amount)
	motion.kick(incoming,smash,guarded)
	amount=maxf(1.,roundf(amount*(1.-clampf(armor_bonus,0.,.85))))
	amount=retinue.absorb(amount,source)
	amount=legacy20.absorb(amount)
	amount=souls17.memory.absorb(amount)
	if amount<=0.:return
	if not guarded:amount=trail.company.tactics.cover(trail,amount,source,smash)
	action19.cancel()
	impact.break_cast(smash)
	hp=maxf(0,hp-amount)
	paths.engage()
	invulnerable=maxf(invulnerable,.46)
	red=.31
	shake=.22 if smash else .13
	sound.play("hurt")
	var p:=xz(hero.position)
	sparks(p,Color("ff775d"))
	floating.append({"p":p,"text":"−"+str(roundi(amount)),"life":.72,"color":Color("ff9076")})
	if hp==0:
		sound.play("death")
		state="dead"
		dismiss()
		history.clear()
		hud.release_all()

func reset_combat():
	reply33.clear()
	souls17.memory.clear_ward()
	tempo.reset()
	legacy20.reset()
	action19.reset()
	assist.clear()
	impact.reset()
	motion.reset()
	paths.reset_combat()
	counter_time=0.
	powder_cd=0.
	powder_mark.clear()
	hero_hit.clear()
	buffer=0.
	attack_held=false

# The same ray is used by the thumb preview and by the actual launched rune.
# A blocked path shortens the throw instead of sliding it along a wall.
func powder_target(d:Vector2)->Vector2:
	var here:=xz(hero.position)
	var ray:=look_dir(d)*3.16
	if clear_path(here,here+ray,.08):return here+ray
	var lo:=0.
	var hi:=1.
	for _i in 10:
		var mid:=(lo+hi)*.5
		if clear_path(here,here+ray*mid,.08):lo=mid
		else:hi=mid
	return here+ray*lo

func powder(axis:=Vector2.ZERO):
	if page!="" or hp<=0 or keeper!=null or powder_cd>0. or state=="dodge":return
	var d:=look_dir(axis)
	# A cooldown reset while the first bomb is airborne buys one buffered throw.
	# Store only the intended direction. Re-test range and walls on release.
	if not powder_mark.is_empty():
		if not powder_mark.has("next_dir"):powder_mark.next_dir=d
		return
	_throw_powder(d)

func _throw_powder(d:Vector2):
	var goal:=powder_target(d)
	powder_mark={"start":xz(hero.position),"target":goal,"dir":d,"time":0.0}
	powder_cd=POWDER_DELAY
	sound.play("chime")

func update_powder(dt:float):
	powder_cd=maxf(0.,powder_cd-dt)
	if powder_mark.is_empty():return
	powder_mark.time+=dt
	if powder_mark.time<POWDER_FLIGHT:return
	var center:Vector2=powder_mark.target
	var forward:Vector2=powder_mark.dir
	var buffered:Vector2=powder_mark.get("next_dir",Vector2.ZERO)
	powder_mark.clear()
	ring(center,POWDER_RADIUS,Color("ff8632"),.42)
	sparks(center,Color("ffcf78"))
	effects.append({"type":"rune","p":center,"life":.58,"max":.58})
	sound.play("rune")
	shake=maxf(shake,.09)
	for f in foes:
		if f.dead or f.get("veiled",false):continue
		var point:=xz(f.node.position)
		var dist:=maxf(0.,center.distance_to(point)-body_radius(f.node))
		if dist>POWDER_RADIUS or not clear_path(center,point):continue
		var force:=1.-smoothstep(.15,POWDER_RADIUS,dist)
		var axis:=center.direction_to(point) if dist>.001 else forward
		damage_foe(f,paths.powder_damage(29.+38.*force),axis,true)
		if f.kind!="boss" and not f.dead:
			f.shove=axis*lerpf(3.2,6.1,force)/sqrt(motion.mass(f))
			f.stun=maxf(f.stun,.42+.25*force)
			if paths.active()==paths.DEMOLITION:f.stun+=.2*paths.rank(2)
	elements.ignite(center,POWDER_RADIUS)
	if buffered!=Vector2.ZERO and powder_cd<=0. and paths.can_fight():
		_throw_powder(buffered)


func fire(f,dir:Vector2):
	var p:=xz(f.node.position)
	var hand:Vector3=f.node.cast_origin() if f.kind=="archer" else floor_pos(p+dir*.56,1.)
	var start:=xz(hand)
	var near_hero:=contact(p,start,xz(hero.position),.51)
	if near_hero<INF:start=p.lerp(start,near_hero*.95)
	if not clear_path(p,start):return
	var axis:=start.direction_to(p+dir*5.) if f.kind=="archer" else dir
	arrows.append({"p":start,"h":hand.y,"dir":axis,"life":1.64,"reflected":false,
		"speed":9.2 if f.kind=="archer" else 7.45,"source":f})

func update_arrows(dt:float):
	for i in range(arrows.size()-1,-1,-1):
		var a=arrows[i]
		a.life-=dt
		var old:Vector2=a.p
		a.p+=a.dir*dt*a.speed
		var p:=xz(hero.position)
		if a.reflected:
			var victim=intercept(old,a.p)
			if elements.arrow(old,a.p,INF if victim==null else contact(old,a.p,xz(victim.node.position),body_radius(victim.node)+.27)):
				arrows.remove_at(i)
				continue
			if victim!=null:
				damage_foe(victim,86,a.dir,true)
				a.life=0
		elif hp>0:
			var u:=contact(old,a.p,p,.51)
			if elements.arrow(old,a.p,u):
				arrows.remove_at(i)
				continue
			if u!=INF and clear_path(old,p):
				a.p=old.lerp(a.p,u)
				if invulnerable>0.0:
					evade()
					a.life=0
				elif state=="block" and phase<=.50 and face.dot(-a.dir)>.32:
					a.reflected=true
					a.life=1.18
					a.speed=15.5
					a.dir=-a.dir
					parry(a.source)
				else:
					if state=="block" and face.dot(-a.dir)>.32 and a.source.kind=="archer":impact.lodge(a.dir)
					take_hit((12 if a.source.kind=="archer" else 17)*a.source.get("mult",1.),null,false,-a.dir)
					a.life=0
		if a.life<=0 or not clear_path(old,a.p):arrows.remove_at(i)


func windup(f,dir:Vector2):
	f.attack+=1
	f.dir=dir
	aim(f.node,f.dir)
	if f.kind=="archer":
		f.duration=1.24
		f.style="shot"
		f.reach=SHOT_RANGE
		f.cool=2.76
	elif f.kind=="boss":
		if f.attack%3==2:
			f.style="smash"
			f.duration=1.73
			f.reach=4.48
			note("Выйди из круга или сделай перекат",1.4)
		else:
			f.style="cleave"
			f.duration=1.12 if boss_enraged else 1.37
			f.reach=2.84
		f.cool=f.duration+(.42 if boss_enraged else .87)
	else:
		f.duration=1.04
		f.style="cleave"
		f.reach=1.91
		f.cool=2.08
	f.wind=f.duration
	f.connected=false
	f.blade=PackedVector3Array()
	f.arc25=0.

func enemy_impact(f):
	var p:=xz(f.node.position)
	var off:=xz(hero.position)-p
	match f.style:
		"shot":
			if off.length()<=SHOT_RANGE+.12 and clear_path(p,p+off,.14):
				sound.play("arrow")
				fire(f,f.dir)
			else:
				f.cool=.46
		"smash":
			sound.play("heavy")
			shake=.25
			ring(p,f.reach,Color("ff9144"),.39)
			if off.length()<f.reach and clear_path(p,p+off):take_hit(43,f,true)
			if boss_enraged:
				for i in 10:fire(f,f.dir.rotated(TAU*i/10.0))
		"cleave":
			var heavy=f.kind=="boss"
			sound.play("heavy" if heavy else "swing")

# The warning sector marks the outer limit. A moving blade must actually
# intersect the player's capsule within that sector for direct damage.
func incoming_sweep(f,t:float):
	var next:PackedVector3Array=f.node.blade_points()
	var previous:PackedVector3Array=f.blade
	var span:=Tempo.sample_span(f.get("arc25",0.),t,Tempo.CLEAVE_BEGIN,Tempo.CLEAVE_END)
	f.blade=next
	f.arc25=t
	if span.x<0. or next.size()!=2 or previous.size()!=2:return
	var a:=PackedVector3Array([previous[0].lerp(next[0],span.x),previous[1].lerp(next[1],span.x)])
	var b:=PackedVector3Array([previous[0].lerp(next[0],span.y),previous[1].lerp(next[1],span.y)])
	effects.append({"type":"steel","a":a,"b":b,"life":.103,"max":.103,"color":Color("ff965a")})
	if f.connected:return
	var at:=xz(hero.position)
	var p:=xz(f.node.position)
	var off:=at-p
	if off.length()>f.reach or off.normalized().dot(f.dir)<cos(1.18) or not clear_path(p,at):return
	var boss:bool=f.kind=="boss"
	var travel:=maxf(a[0].distance_to(b[0]),a[1].distance_to(b[1]))
	var steps:=clampi(ceili(travel/.065),1,24)
	for j in range(steps+1):
		var u:=float(j)/steps
		var contact_point=blade_contact(a[0].lerp(b[0],u),a[1].lerp(b[1],u),
			hero.position,.38 if not boss else .48,1.83)
		if contact_point==null:continue
		f.connected=true
		var cover=elements.props.obstruction(p,at,.06)
		if cover!=null:elements.props.hit(cover.item,3 if boss else 1,off.normalized())
		else:take_hit(27. if boss else 15.,f)
		return

func update_foe(f,dt:float):
	f.clock+=dt
	if f.dead:
		if f.get("surrender25",false):return
		if impact.tumble(f,dt):return
		if f.clock<1.23:f.node.pose(dt,"dead",minf(f.clock,1))
		if f.clock>1.48:
			f.node.position.y=floor_pos(xz(f.node.position)).y-minf((f.clock-1.48)*2.5,4)
			if f.clock>3:f.node.hide()
		return
	var p:=xz(f.node.position)
	var h:=xz(hero.position)
	var dist:=p.distance_to(h)
	var dir:=p.direction_to(h)
	var boss=f.kind=="boss"
	var archer=f.kind=="archer"
	if grace>0:
		f.node.pose(dt,"idle",0)
		return
	# A wave is a single alerted party. The four guards answer together
	# even if the player finished the previous fight on the far bank.
	f.active=true
	if boss and not boss_enraged and f.hp<=f.maximum*.5:
		boss_enraged=true
		ring(p,3.6,Color("ff5729"),.7)
		note(f.title+"  ·  Берегись шипов" if (trail.active or wild.active or locals.active) else "Ярость Надсмотрщика  ·  Берегись шипов",2)
		sound.play("boss")
	if impact.over_edge(f):return
	motion.foe(f,dt)
	p=xz(f.node.position)
	dist=p.distance_to(h)
	dir=p.direction_to(h)
	if f.wind>0. or f.stun>0.:f.stride=Vector2.ZERO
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
		if f.style=="cleave":incoming_sweep(f,1.-f.wind/f.duration)
		return
	var reach:=2.25 if boss else (SHOT_RANGE if archer else 1.59)
	var allowed:bool=clear_path(p,h,.14)
	# Story fights and hunts own their own survival and reward rules.
	if trail.active and trail.index==19 and trail.ford.route==3 and trail.kind=="boss" and not boss and not archer:
		if f.hp<=f.maximum*.18 and boss_enraged and dist<2.6 and allowed and state=="block":
			f.surrender25=true
			f.hp=0.
			remove_foe(f,Vector2.ZERO,false,false,true)
			return
	if dist<=reach and f.cool<=0 and allowed and Crowd21.turn(self,f,p,h):
		f.stride=Vector2.ZERO
		windup(f,dir)
		return
	if wild.active and wild.packs.pursue(f,dt,p,h,reach,allowed):return
	var walk:=Crowd21.approach(self,f,p,h,reach,allowed,dt)
	walk=Crowd21.order(self,f,p,h,walk,allowed)
	var speed:float=3.7 if boss and boss_enraged else (2.92 if boss else f.speed)
	var request:=walk.limit_length(1)*speed if walk.length_squared()>.0049 else Vector2.ZERO
	motion.approach(f,request,dir,dt)

func update_camera(dt:float):
	if wheel34.camera(self):return
	if town.charter.shown(self):
		town.charter.frame(self)
		return
	var title:=page=="title"
	var ratio:float=get_viewport().get_visible_rect().size.aspect()
	if page=="trail_map" and trail.close_up34():
		trail.frame34(ratio)
		return
	var right:=Vector3(cos(YAW),0,-sin(YAW))
	var away:=Vector3(sin(YAW),0,cos(YAW))
	# Only the view eases out for spread groups. Simulation and aim remain unchanged.
	var spread:=0.0
	if page=="" and keeper==null:
		for f in foes:
			if not f.dead and f.get("active",false) and f.has("eclipse"):spread=maxf(spread,10.)
			if not f.dead and (not wild.active and not locals.active or f.active):spread=maxf(spread,hero.position.distance_to(f.node.position))
	if page=="trail_device" and trail.active and trail.kind in ["weigh","knock"]:
		var center:Vector3=trail.theatre23.focus()+Vector3.DOWN*.85+away*.62
		camera.position=center+away*7.5+Vector3.UP*3.6
		camera.look_at(center)
		return
	if page=="district" and locals.guide in ["companion","landmark"]:
		if locals.guide=="landmark" and saga.plaza.frame(locals):return
		var meet:bool=locals.guide=="companion"
		var focus:Vector3=floor_pos(locals.sites.companion.pos) if meet else Vector3.ZERO
		if meet:
			# Frame the two faces on opposite sides, above the dialogue.
			var axis:Vector3=focus.direction_to(hero.position)
			if axis.length_squared()>.5:
				away=(axis.cross(Vector3.UP)+axis*.24).normalized()
				focus=focus.lerp(hero.position,.5)
		if meet and saga.accounts.nearby(locals):
			var tilt:=.29
			var side:=away.normalized()
			var eye:=side*cos(tilt)+Vector3.UP*sin(tilt)
			var up:=Vector3.UP*cos(tilt)-side*sin(tilt)
			var span:=maxf(4.8,7.95/maxf(.75,ratio))
			camera_target=focus+Vector3.UP*1.37-up*span*.134
			camera.position=camera_target+eye*span
			camera.look_at(camera_target)
			return
		camera_target=focus+away*(2.47 if meet else 2.45)
		camera.position=camera_target+away*(10.8 if meet else 11.6)+Vector3.UP*(7.0 if meet else 8.6)
		camera.look_at(camera_target)
		return
	var interior:=0.
	var indoors:bool=not title and locals.active and (locals.kind in locals.ROOMS or locals.kind in ["dungeon","belfry"])
	var target_lens:=zoom_to*(1.+.24*smoothstep(3.5,10.0,spread))
	if wild.active and not title and not wild.harvest.active():
		target_lens=maxf(target_lens,zoom_to*1.16)
		if wild.pos().distance_squared_to(wild.wander.village.Site.HOME)<36.:
			interior=wild.wander.village.framing
			target_lens=lerpf(target_lens,clampf(zoom_to*.71,.56,.86),interior)
	if indoors:
		target_lens=locals.indoor_view.frame(locals.nav,xz(hero.position),away,target_lens,spread,dt)
	var rate:=4.6 if lens<target_lens else 2.1
	if indoors and spread<1.5:rate=minf(rate,2.45)
	if wild.active and not title:
		var distance_home:float=wild.pos().distance_squared_to(wild.wander.village.Site.HOME)
		if distance_home<100.:
			rate=lerpf(minf(rate,2.55),rate,smoothstep(30.,100.,distance_home))
	lens=lerpf(lens,target_lens,1.0-exp(-dt*rate))
	var point:Vector3=hero.position+Vector3(0,.56,-1.18*lens)
	var view:Vector2=motion.ahead(dt)
	point+=Vector3(view.x,0.,view.y)
	if locals.active and locals.kind=="memory":point+=Vector3(0,2.51,-1.08)
	if hud.touch and not in_city and not title and keeper==null:
		# A constant screen-space allowance for the control cluster. Never track a foe.
		var border:=1.-smoothstep(1.7,2.25,ratio)
		point+=(right*.78+away*.83)*border*lens
	if indoors:point=locals.indoor_view.target(hero.position,point,locals.nav.tunnels)
	if interior>0.:
		# Keep the active surface toward the centre, clear of the thumb pad.
		# Blend between stations continuously instead of switching on focus.
		var room=wild.wander.village
		var x:float=hero.position.x-room.Site.HOME.x
		var side:=smoothstep(-1.44,1.44,x)
		var station:Vector2=room.Site.HOME+Vector2(-2.57,-.75).lerp(Vector2(2.48,-1.64),side)
		var subject:=Vector3(station.x,hero.position.y+1.04,station.y)
		point=point.lerp(hero.position.lerp(subject,.41)+Vector3.UP*.42,interior*.85)
	if title:
		point=hero.position+Vector3(0,.97,0)-right*clampf(.96*ratio,1.26,2.15)
	camera_target=camera_target.lerp(point,1.0-exp(-dt*8.3))
	if shake>.002:
		point=camera_target+Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
	else:point=camera_target
	var offset:Vector3=away*16.0+Vector3.UP*14.0
	if title:offset=away*7.75+Vector3.UP*4.35
	elif locals.active and locals.kind=="memory":offset*=1.08*lens*clampf(1.49/maxf(.5,ratio),1,1.33)
	elif locals.active and locals.kind in ["city","estate"]:offset*=1.095*lens*clampf(1.49/maxf(.5,ratio),1,1.33)
	elif in_city:offset*=.80*lens*clampf(1.49/maxf(.5,ratio),1,1.33)
	else:offset*=.814*lens*clampf(1.49/maxf(.5,ratio),1,1.33)
	if indoors:offset=locals.indoor_view.clear_eye(point,offset,right)
	camera.position=point+offset
	camera.look_at(point)

func step(dt:float):
	if arena14.active:
		arena14.step(dt)
		return
	# Expedition and campaign clocks measure actual unpaused time.
	# Dodge dilation only changes the following world simulation.
	play_time+=dt
	if trail.active and hp>0 and not trail.voyage.replay:trail.seconds+=dt
	dt=impact.tick(dt)
	souls17.memory.advance(dt)
	notice_time-=dt
	red=maxf(red-dt,0)
	shake=move_toward(shake,0,dt*1.05)
	for items in [effects,floating]:
		for i in range(items.size()-1,-1,-1):
			items[i].life-=dt
			if items[i].life<=0:
				if items[i].get("reusable",false) and mote_pool.size()<48:
					mote_pool.append(items[i])
				items.remove_at(i)
	if hunts14.finished():
		hero.pose(dt,"idle",0.)
		return
	if hp<=0:
		fade_out+=dt
		hero.pose(dt,"dead",minf(fade_out,1))
		if fade_out>=1.35:
			if locals.active and locals.kind=="belfry":locals.bell.fallen(locals)
			if siege.active:finish_siege(false)
			else:panel("dead")
		return
	if impact_time>0:
		impact_time-=dt
		dt*=.19
	elapsed+=dt
	tempo.advance(dt,state not in ["attack","dodge","block"])
	grace-=dt
	counter_time=maxf(0.,counter_time-dt)
	for i in cooldown.size():cooldown[i]=maxf(0,cooldown[i]-dt)
	invulnerable-=dt
	mana=minf(max_mana,mana+dt*(2+build.stats[3]+(paths.rank(2) if paths.active()==paths.STORM else 0)))
	if hp>0:hp=minf(max_hp,hp+dt*.1*build.stats[3])
	bag.lock=maxf(0.,bag.lock-dt)
	paths.tick(dt)
	crafting.tick(dt)
	life.tick(dt)
	domain.tick(dt)
	frontier.tick(dt)
	if not siege.active:politics.tick(dt)
	if page!="":return
	watch.tick(dt)
	if stage==1 and abbey.visible:
		bridge28.update(dt)
		if wheel34.update(self,dt):return
	for service in [expedition,realm,elements,relics,retinue,events17]:
		service.step(dt)
		if page!="" or hp<=0:return
	if in_city:
		town.tick(dt)
		return
	assist.step(dt)
	update_hero(dt)
	if locals.active:
		locals.tick(dt)
		if page!="" or not locals.active or hp<=0:return
	if wild.active:
		wild.tick(dt)
		if page!="" or not wild.active or in_city:return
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
	if hunts14.active:
		hunts14.tick(dt)
		return
	for f in foes:
		if f.get("road19",false) and not f.active and not f.dead:
			if not watch.sees(f,dt):
				watch.listen(f,xz(f.node.position),xz(hero.position))
				f.node.pose(dt,"idle",0.)
				continue
		if locals.active and not locals.engage(f,dt):continue
		if wild.active and not wild.packs.engage(f,dt):continue
		if (trail.active or wild.active or locals.active) and not f.dead:trail.ai.tick(f,dt)
		update_foe(f,dt)
	separate_actors()
	update_arrows(dt)
	if hp<=0 or wild.active or locals.active or expedition.active:return
	if trail.active:
		trail.tick(dt)
		return
	if not foes.is_empty() and alive_count()==0:
		arrows.clear()
		fade_out+=dt
		if fade_out>1.17:
			fade_out=0
			town.award_wave()
			if stage==0:
				sound.play("loot")
				panel("perks")
			elif stage==3:
				sound.play("win")
				panel("victory")
			else:
				sound.play("loot")
				next_stage()

func _physics_process(dt:float):
	if page=="":step(dt)

func _process(delta:float):
	trail.speech.tick()
	if page=="trail_map" and trail.mines.close_up(trail):
		trail.mines.room.tick34(trail,minf(delta,.08))
	if page=="talk" and town.hearing.active:town.hearing.tick(self,delta)
	# Animate just the cast or the open puzzle while the world is paused.
	if page==wild.wander.PAGE and wild.wander.scene==3:
		trail.company.embers.animate(minf(delta,.08))
	if page==wild.wander.PAGE and wild.wander.scene in [6,7]:
		wild.wander.grotto.update(wild,minf(delta,.08))
	if page==wild.wander.PAGE and wild.wander.scene>=wild.wander.pier.DOCK:
		wild.wander.pier.update(wild,minf(delta,.08))
	if page==wild.wander.PAGE and wild.wander.scene in [9,10,11]:
		wild.wander.village.update(wild,minf(delta,.08))
	if page==trail.ford.PAGE:trail.ford.tick(trail,delta)
	if page=="trail_film23":
		trail.cinema.tick(trail,delta)
		return
	if page=="" and display16.sample(delta):tune_rendering()
	var dt:=minf(.075,delta)
	if page=="frontier":frontier.menu_tick(dt)
	if page=="justice":domain.animate(dt)
	if page=="workshop" and gear.temper.striking:
		gear.temper.move(dt)
		hud.queue_redraw()
	if page=="create":
		hero.pose(dt,"idle",0)
		update_portrait()
	elif page=="title":
		aim(hero,Vector2(.06,1.0))
		hero.pose(dt,"idle",0)
		for f in foes:f.node.pose(dt,"idle",0)
		update_camera(dt)
	elif page=="district" and locals.guide=="companion":
		hero.pose(dt,"idle",0.)
		castbook.tick(dt,xz(hero.position))
		if saga.accounts.nearby(locals):
			var actor=locals.sites.companion.node
			var listening:bool=saga.accounts.evidence.has(saga.current())
			if actor.head:actor.head.rotation.x+=.09*sin(actor.time*4.3) if listening else -.034
			if not actor.arms.is_empty() and not actor.animal:
				actor.arms[0].rotation.x-=.21+.11*sin(actor.time*2.5)
	elif page=="":
		update_camera(dt)
