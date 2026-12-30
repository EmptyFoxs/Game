extends "wander28.gd"

var crossing
var original:Environment
var base:Environment
var sun_state:Dictionary
var rim:float
var water:ShaderMaterial

func at(clock:float):
	g.watch.elapsed=clock-w.travel_time
	crossing._forecast(0.,true)
	crossing._follow()

func daylight():
	for property in sun_state:
		verify(g.sun.get(property)==sun_state[property],"clear daylight "+property)
	verify(g.rim.light_energy==rim,"original rim")
	for key in ["background_color","fog_light_color","ambient_light_color","ambient_light_energy",
			"tonemap_white","tonemap_exposure","tonemap_mode"]:
		verify(g.camera.environment.get(key)==base.get(key),"noon environment "+key)
	var local_density:float=base.fog_density*(.27 if g.detail_quality()>=2 else 1.)
	verify(is_equal_approx(g.camera.environment.fog_density,local_density),"bridge-only haze")
	verify(not crossing._fall.visible and crossing._rain==0. and crossing._snow==0.,"dry day")
	verify(water.get_shader_parameter("bridge_weather")==Vector2.ZERO,"river in clear light")
	verify(g.hero.cape28.exposure==Vector3.ZERO and g.hero.cape28.wind==Vector3.ZERO,"dry wool")

func dry_exit():
	verify(g.camera.environment==original and crossing._game==null,"release crossing weather")
	verify(water.get_shader_parameter("bridge_weather")==Vector2.ZERO,"no rain in other abbey scenes")
	verify(g.rim.light_energy==rim,"rim restored")
	for property in sun_state:verify(g.sun.get(property)==sun_state[property],"restored "+property)

func run():
	path="user://bridge28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	g.quest_taken=true
	original=g.camera.environment
	base=original if original else g.get_world_3d().environment
	for key in ["basis","light_color","light_energy","shadow_opacity","sky_mode"]:
		sun_state[key]=g.sun.get(key)
	rim=g.rim.light_energy
	crossing=g.bridge28
	verify(crossing!=w.climate and crossing._game==null,"distinct inactive crossing")
	w.travel_time=27.
	g.watch.elapsed=528.-w.travel_time
	g.spawn_stage(1)
	await process_frame
	water=g.abbey.find_child("River",true,false).material_override
	verify(water.shader.get_shader_uniform_list().any(func(u):return u.name=="bridge_weather"),"river shader")
	verify(crossing._fall.get_parent()==g.abbey and crossing.tracks==null,"one field without world tracks")
	verify(g.camera.environment!=base and not w.active and w.climate._game==null,"isolated environment")
	daylight()
	var hearth=g.abbey
	hearth._process(.016)
	var day_glow:float=hearth.glows34[1].get_shader_parameter("strength")
	verify(hearth.daylight34>.99 and day_glow<=.361 and hearth.lights[1].light_specular<=.141,"guarded daytime flame on right bank")
	at(248.)
	hearth._process(.016)
	var night_glow:float=hearth.glows34[1].get_shader_parameter("strength")
	verify(hearth.daylight34<.01 and night_glow>day_glow*1.8,"brazier still guides at night")
	verify(hearth.lights.filter(func(lamp):return lamp.visible).size()<=hearth.MAX_HEARTH_LIGHTS,"local light budget")
	verify(hearth.lights.all(func(lamp):return not lamp.shadow_enabled),"local light does not replace shadow setting")
	var shade:Vector2=water.get_shader_parameter("bridge_weather")
	verify(shade.x>.99 and not crossing._fall.visible,"night at the right bank")
	verify(g.sun.light_energy<sun_state.light_energy*.45 and g.rim.light_energy<rim,"night contrast")
	verify(g.camera.environment.ambient_light_energy<base.ambient_light_energy,"ambient night light")
	at(528.)
	daylight()
	g.watch.elapsed=1008.-w.travel_time
	g.panel("")
	for frame in 9:g.step(1./60.)
	verify(crossing._rain>.03 and crossing._rain<.25,"gradual transition after sampled weather change")
	verify(crossing._wet>0. and crossing._wet<crossing._rain,"wet wool lags rain")
	verify(w.travel_time==27. and g.watch.time()>1008.,"civil time independent of travel")
	at(1008.)
	verify(g.watch.clock()=="12:00" and crossing._rain>.98 and crossing._snow==0.,"heavy rain on third day")
	verify(crossing._fall.visible and crossing._fall.position==g.hero.position,"shower follows hero")
	verify(crossing._drops.mesh.material.get_shader_parameter("clock")==1008.,"rain animation uses civil time")
	verify(crossing._fall.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no extra shadow pass")
	verify(g.hero.cape28.exposure.x>.98 and g.hero.cape28.wind.length()>.3,"soaked cape")
	verify(water.get_shader_parameter("bridge_weather").y>.98,"rain on river surface")
	verify(g.sun.light_energy<sun_state.light_energy*.6 and g.sun.shadow_opacity<sun_state.shadow_opacity,"cloud cover")
	for quality in 4:
		g.quality=quality
		g.display16.shadow_mode=quality%3
		g.tune_rendering()
		at(1008.)
		verify(crossing._drops.visible_instance_count==crossing.COUNTS[quality],"particle budget")
		verify(g.sun.shadow_enabled==(quality%3!=0),"independent shadows")
		verify((g.hero.cape28!=null)==(quality>=2),"fabric detail")
	g.watch.elapsed=528.-w.travel_time
	crossing.update(.25)
	verify(crossing._rain>.5 and crossing._wet>crossing._rain,"gradual drying")
	var drops:Node3D=crossing._fall
	var coat=g.hero.cape28
	g.spawn_stage(2)
	verify(not drops.visible and drops.is_queued_for_deletion() and coat.exposure==Vector3.ZERO,"no residual spray or wetness")
	dry_exit()
	await process_frame
	verify(not is_instance_valid(drops),"rain field freed")
	g.spawn_stage(1,false,false,true)
	verify(not g.abbey.visible,"expedition is not a bridge")
	dry_exit()
	g.spawn_stage(1)
	at(1008.)
	w.enter(w.center(11)+w.START)
	verify(crossing._game==null and w.climate._game==g and w.climate._snow>.45,"glacier uses world weather")
	verify(w.climate._drops!=crossing._drops and w.climate._rain==0.,"no shared weather resources")
	var flakes:Node3D=w.climate._fall
	g.spawn_stage(1)
	at(528.)
	verify(not flakes.visible and w.climate._game==null,"no outdoor particles after return")
	daylight()
	g.spawn_stage(0,true)
	dry_exit()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("BRIDGE28 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
