extends RefCounted

# One day is eight minutes of actual travel, including time on board.
# The same saved clock drives the sunlight, the weather and the water.
const DAY:=480.
const FALL=preload("res://wild/terrain/fall.gdshader")
const LANTERN=preload("res://wild/terrain/lantern.gdshader")
const Tracks=preload("res://wander28/tracks.gd")
const PLACES=preload("res://wild/places.gd")
const COUNTS:=[480,920,1380,1550]

var _game
var _env:Environment
var _original:Environment
var _sun_state:Dictionary
var _lanterns:=ShaderMaterial.new()
var _drops:MultiMesh
var _fall:MultiMeshInstance3D
var _light:=0.
var _age:=0.
var _rain:=0.
var _snow:=0.
var _wet:=0.
var tracks:Tracks
var _bridge:=false
var _river:ShaderMaterial
var _soil34:ShaderMaterial
var _wheel34:ShaderMaterial
var _last_water34:=-1.
var _last_grade34:=-1
var _base:Environment
var _rim_energy:=0.

func start(wild):
	_begin(wild.g,wild.root,false)
	wild.scenery.quality=_game.detail_quality()
	wild.scenery.surf=wild.sea.style
	wild.sea.style.set_shader_parameter("grain",wild.scenery.grain())
	_forecast(0.,true)
	wild.scenery.passage28(wild.pos(),0.)
	_follow()

# The old crossing has no outdoor chunks, boats or tracks. It owns a
# separate weather field and uses civil time, including hours spent in town.
func start_bridge(game):
	_begin(game,game.abbey,true)
	_rim_energy=game.rim.light_energy
	var river:=game.abbey.find_child("River",true,false) as MeshInstance3D
	if river:_river=river.material_override
	var grass:=game.abbey.get_node_or_null("GnollHill/Meadow") as MeshInstance3D
	if grass:_soil34=grass.material_override
	_last_water34=-1.
	_last_grade34=-1
	_forecast(0.,true)
	_follow()

func _begin(game,parent:Node3D,bridge:bool):
	if _game!=null:stop()
	_game=game
	_bridge=bridge
	var sun:DirectionalLight3D=_game.sun
	_sun_state={"basis":sun.basis,"light_color":sun.light_color,
		"light_energy":sun.light_energy,"shadow_opacity":sun.shadow_opacity,
		"sky_mode":sun.sky_mode}
	# A mobile reflection cubemap should not be re-baked for each shadow angle.
	if not _bridge:sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_original=_game.camera.environment
	_base=_original if _original else _game.get_world_3d().environment
	_env=_base.duplicate()
	_game.camera.environment=_env
	if not _drops:
		_drops=_weather_field()
		_lanterns.shader=LANTERN
	_fall=MultiMeshInstance3D.new()
	_fall.name="Weather"
	_fall.multimesh=_drops
	_fall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(_fall)
	_age=0.

func stop():
	if not is_instance_valid(_game):return
	if not _bridge:_game.wild.scenery.forest_light60(null)
	if is_instance_valid(_game.hero) and _game.hero.cape28:_game.hero.cape28.clear_weather()
	_clear_tracks()
	if is_instance_valid(_fall):
		_fall.hide()
		_fall.queue_free()
	if _bridge:
		_game.rim.light_energy=_rim_energy
		_game.abbey.daylight34=1.
		if _river:_river.set_shader_parameter("bridge_weather",Vector2.ZERO)
		surfaces34(true)
		_river=null
		_soil34=null
		_wheel34=null
		_bridge=false
	_base=null
	_game.camera.environment=_original
	for key in _sun_state:_game.sun.set(key,_sun_state[key])
	_env=null
	_original=null
	_fall=null
	_game=null

func _weather_field()->MultiMesh:
	# A single GPU batch follows the camera. Individual drops are wrapped in
	# world space in the vertex shader so they don't move with the character.
	var field:=MultiMesh.new()
	field.transform_format=MultiMesh.TRANSFORM_3D
	field.use_custom_data=true
	var quad:=QuadMesh.new()
	var effect:=ShaderMaterial.new()
	effect.shader=FALL
	quad.material=effect
	field.mesh=quad
	field.instance_count=COUNTS[-1]
	field.custom_aabb=AABB(Vector3(-21,-1,-21),Vector3(42,12,42))
	var rng:=RandomNumberGenerator.new()
	rng.seed=70782
	for i in field.instance_count:
		field.set_instance_transform(i,Transform3D.IDENTITY)
		field.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	return field

func chunk(section:Node3D,area:int,hub:bool):
	var soil:=section.get_node_or_null("Soil") as MeshInstance3D
	if soil:soil.material_override.set_shader_parameter("rainfall",_wet)
	if not hub:return
	# Reuse real lamp locations. Each town has just one glow batch, including
	# the pools of light on the paving, with no extra dynamic light slots.
	var lamps:Array[Vector3]=[]
	if area in PLACES.CITIES:
		for x in [-2.347,2.347]:
			for z in [-5.31,5.31]:lamps.append(Vector3(x,1.68,z))
	if area==0:
		for x in [-2.92,2.92]:lamps.append(Vector3(x,1.18,1.))
	else:
		lamps.append(Vector3(0,1.79 if area in PLACES.Models.WELLS else .63,0))
	var lights:=MultiMesh.new()
	lights.transform_format=MultiMesh.TRANSFORM_3D
	lights.use_custom_data=true
	lights.mesh=QuadMesh.new()
	lights.instance_count=lamps.size()*2
	for i in lamps.size():
		var lamp:=lamps[i]
		var color:=Color("ff973c")
		if lamp.x==0. and area in PLACES.Models.WELLS:
			color=Color(PLACES.Models.HERALDRY[area][3])
		for j in 2:
			var at:=lamp
			if j==1:at.y=.045
			lights.set_instance_transform(i*2+j,Transform3D(Basis.IDENTITY,at))
			lights.set_instance_custom_data(i*2+j,Color(color.r,color.g,color.b,j))
	var node:=MultiMeshInstance3D.new()
	node.name="LampGlow"
	node.multimesh=lights
	node.material_override=_lanterns
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin=3.
	node.visible=_light>.01
	section.add_child(node)

func update(dt:float):
	if not is_instance_valid(_game):return
	_age+=dt
	if not _bridge and _game.detail_quality()>=2:
		_game.wild.scenery.passage28(_game.wild.pos(),dt)
		if not tracks and _game.hero._taking_step:
			tracks=Tracks.new()
			tracks.begin(_game.wild)
		if tracks:tracks.walk(_game.wild,dt)
	elif tracks:_clear_tracks()
	# Only the rainfall needs frame-rate motion. Lighting is slow and smooth.
	if _age>=.125:
		_forecast(_age,false)
		_age=0.
	_follow()

func _clear_tracks():
	if is_instance_valid(tracks):
		tracks.hide()
		tracks.queue_free()
	tracks=null

func _follow():
	if not _bridge:_game.wild.scenery.sight59(_game.hero.global_position)
	if not _fall.visible:return
	_fall.position=_game.hero.position
	_drops.mesh.material.set_shader_parameter("clock",_game.watch.time() if _bridge else _game.wild.travel_time)

func _weather(t:float,zone:int)->Vector2:
	# Wet coasts and marshland keep drizzle between showers. The glacier
	# receives only snow and the volcanic canyon stays dry.
	var wave:=.63*cos(t*.047+zone*2.7)+.37*sin(t*.086+zone*1.91)
	if zone==11:return Vector2(0.,.74+.25*wave)
	if zone==10:return Vector2.ZERO
	if zone==9:return Vector2(.76+.23*wave,0.)
	var threshold:float=[.55,.76,.55,.49,.28,.18,.05,.68,.01,.0,.0,.0][zone]
	# At t=0 the capital is clear.
	return Vector2(smoothstep(threshold,.99,-wave),0.)

func _forecast(dt:float,first:bool):
	var w=_game.wild
	var t:float=_game.watch.time() if _bridge else w.travel_time
	var area:int=0 if _bridge else w.region(w.pos())
	var zone:int=0 if _bridge else w.biome(area)
	var target:=_weather(t,zone)
	var blend:=1. if first else 1.-exp(-dt*.83)
	_rain=lerpf(_rain,target.x,blend)
	_snow=lerpf(_snow,target.y,blend)
	var clouds:=_rain+.69*_snow
	_fall.visible=_rain+_snow>.016
	if _fall.visible:
		_drops.visible_instance_count=COUNTS[_game.detail_quality()]
		_drops.mesh.material.set_shader_parameter("fall",Vector2(_rain,_snow))

	var wet:=lerpf(_wet,_rain,1. if first else 1.-exp(-dt*(.4 if _rain>_wet else .095)))
	var change:=absf(wet-_wet)>.001 or first
	_wet=wet
	if _game.hero.cape28:_game.hero.cape28.weather(_rain,_snow,_wet,t,dt,first)
	if _bridge:
		_crossing()
		return
	var phase:=TAU*(fposmod(_game.watch.time(),DAY)/DAY+.4)
	var height:=-cos(phase)
	var day:=smoothstep(-.21,.28,height)
	w.scenery.forest_light60(_game.hero if area==8 else null,day)
	var gold:=smoothstep(-.23,.1,height)*(1.-smoothstep(.1,.58,height))
	var rising:=sin(phase)>0.
	var sun:DirectionalLight3D=_game.sun
	var warm:=Color("ffb282") if rising else Color("ff9454")
	sun.light_color=Color("89b2f3").lerp(Color("ffddaa"),day).lerp(warm,gold).lerp(Color("c3d5eb"),clouds*.82)
	sun.light_energy=lerpf(.28,.95,day)*(1.-clouds*.49)
	sun.shadow_opacity=(.58+.29*day)*(1.-clouds*.73)
	var angle:=-23.-17.*absf(height)
	sun.rotation_degrees=Vector3(angle,-51.+78.*sin(phase-TAU*.4),0)
	var mist:=Color("2a4174").lerp(Color("7295b9"),day)
	mist=mist.lerp(Color("e5a89a") if rising else Color("cb806d"),gold*.64)
	_env.fog_light_color=mist.lerp(Color("728fa2")*day+Color("25364a")*(1.-day),clouds*.8)
	_env.background_color=_env.fog_light_color
	_env.fog_density=.0029+.003*(1.-day)+gold*.002+clouds*.0065
	_env.ambient_light_color=Color("7699ed").lerp(Color("90b8e3"),day).lerp(Color("aa8ddf"),gold*.62)
	_env.ambient_light_energy=.263+.078*day+.046*clouds
	var tint:=Vector3(.34,.48,.72).lerp(Vector3.ONE,day).lerp(Vector3(.83,.87,.94),clouds*.56)
	var glint:=Vector3(.05,.13,.24)*(1.-day)+Vector3(.75,.31,.095)*gold
	w.sea.life.light(day,clouds,zone,_game.detail_quality())
	w.scenery.quality=_game.detail_quality()
	w.sea.style.set_shader_parameter("sea_light",tint)
	w.sea.style.set_shader_parameter("solar_axis",sun.global_transform.basis.z.normalized())
	w.sea.style.set_shader_parameter("surface_detail",_game.detail_quality())
	w.sea.style.set_shader_parameter("storm",clouds)
	var sunlight:=Vector2(.287*sin(phase),(.194+.42*day)*(1.-clouds*.82))
	w.sea.style.set_shader_parameter("sunlight",sunlight)
	w.sea.style.set_shader_parameter("glint",glint*(1.-clouds*.74))

	var old_light:=_light
	_light=(1.-smoothstep(-.21,.19,height))+.25*clouds
	_lanterns.set_shader_parameter("strength",1.33*_light)
	if change:w.scenery.weather28(_wet)
	var toggle:=(old_light>.01)!=(_light>.01)
	if not toggle and not change:return
	for tile in w.chunks.values():
		var section:Node3D=tile.root
		if toggle:
			var glow:=section.get_node_or_null("LampGlow") as Node3D
			if glow:glow.visible=_light>.01
		if change:
			var soil:=section.get_node_or_null("Soil") as MeshInstance3D
			if soil:soil.material_override.set_shader_parameter("rainfall",_wet)


# Slow film on the boards and cart ruts. Share the same weather clock
# as the cloak, with no extra texture passes or per-frame scene searches.
func surfaces34(clear:=false):
	if not _bridge or _game==null:return
	var grade:int=0 if clear else _game.detail_quality()
	var depth:float=0. if grade==0 else clampf(_wet,0.,1.)
	if grade==_last_grade34 and is_equal_approx(depth,_last_water34):return
	if grade>=2 and _wheel34==null:
		var wheel:=_game.abbey.get_node_or_null("Relief24/Mill") as MeshInstance3D
		if wheel:_wheel34=wheel.material_override
	var boards:ShaderMaterial=_game.display16.lighting.decor.finish
	for mat in [_soil34,boards,_wheel34]:
		if mat:mat.set_shader_parameter("rain34",depth)
	_last_water34=depth
	_last_grade34=grade

func _crossing():
	surfaces34()
	# Preserve the original angle, exposure and filmic curve. The two
	# brazier reflections stay visible after the skylight fades.
	var height:=-cos(_game.watch.hour()*TAU/24.)
	var dark:=1.-smoothstep(-.21,.28,height)
	_game.abbey.daylight34=(1.-dark)*(1.-.64*_rain)
	var sun:DirectionalLight3D=_game.sun
	var daylight:Color=_sun_state.light_color
	sun.light_color=daylight.lerp(Color("bdcee1"),_rain*.81).lerp(Color("829fe7"),dark)
	sun.light_energy=_sun_state.light_energy*(1.-.68*dark)*(1.-.48*_rain)
	sun.shadow_opacity=_sun_state.shadow_opacity*(1.-.31*dark)*(1.-.63*_rain)
	_game.rim.light_energy=_rim_energy*(1.-.58*dark)*(1.-.32*_rain)
	_env.ambient_light_color=_base.ambient_light_color.lerp(Color("758add"),dark)
	_env.ambient_light_energy=_base.ambient_light_energy*(1.-.42*dark)*(1.-.16*_rain)
	var clear_density:float=_base.fog_density
	if _game.detail_quality()>=2 and not _game.has_meta(&"legacy_light34"):
		clear_density*=.27
	_env.fog_density=clear_density+.0035*dark+.0085*_rain
	_env.fog_light_color=_base.fog_light_color.lerp(Color("5e758c"),_rain).lerp(Color("293d67"),dark)
	_env.background_color=_base.background_color.lerp(Color("687c8a"),_rain).lerp(Color("1f3156"),dark)
	if _river:_river.set_shader_parameter("bridge_weather",Vector2(dark,_rain))
