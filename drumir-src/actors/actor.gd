extends Node3D

const Grip28=preload("res://tailor28/grip.gd")
const Beast28=preload("res://mounts/beast.gd")
const Rounded=preload("res://actors/rounded.gd")
const Regalia=preload("res://actors/insignia.gd")
const MODELS := {
	"mage": preload("res://actors/mage.glb"),
	"duelist": preload("res://actors/duelist.glb"),
	"hermit": preload("res://actors/hermit.glb"),
	"hero": preload("res://actors/hero.glb"),
	"knight": preload("res://actors/knight.glb"),
	"archer": preload("res://actors/archer.glb"),
	"boss": preload("res://actors/boss.glb")
}
const SCALES := {"mage": 1.0, "duelist": 1.0, "hermit": .985, "hero": 1.0, "knight": 0.985, "archer": 0.965, "boss": 1.36}
const PROFESSIONS := ["hero", "mage", "duelist"]
const STAVE_SOCKET := Vector3(0, 1.077, 0)
const SLASHES := ["1H_Melee_Attack_Slice_Horizontal", "1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Chop"]
const OTHER_CLIPS := {"run": "Running_A", "dodge": "Dodge_Forward", "block": "Block", "hit": "Hit_A", "dead": "Death_A"}
const STATURE := [Vector3.ONE, Vector3(.968,1.048,.988), Vector3(1.055,.884,1.025)]
const CLOTH := [Color("bc2435"), Color("325bba"), Color("168262")]
const PLATE := [Color("cad8dc"), Color("9795b1"), Color("b69675")]
const TRIM := [Color("f7c568"), Color("e2d4b8"), Color("ffc571")]
const EDGE := [Color("dbdad2"), Color("bfc3d4"), Color("fffcf0")]
const RUNES := [Color("ffd784"), Color("76e3fa"), Color("d7ffb8")]
const SHIELD_SIZE := [1.12, 1., 1.]
const SWORD_SHAPE := [Vector3(1.065,1.0,1.0), Vector3.ONE, Vector3.ONE]
# Coordinates are in the weapon joint's bind space, after the hand socket.
const GUARD := Vector3(0.0, .135, 0.0)
const TIP := Vector3(0.0, 1.049, -.0018)
const RUNE := Vector3(0.0, .911, 0.0)
const BOLT := Vector3(0.0, .817, .1466)

var creature
var _loadout := ""
var _offhand := false
var _elf := -1
var _dwarf := -1
var _stave_light: OmniLight3D
var stepped := false
var sneaking:=false
var finishing:=false
var _crouch:=0.
var _lateral_lean:=0.
var _kind: String
var _model: Node3D
var _rig: Skeleton3D
var _anim: AnimationPlayer
var _mantle: int
var _hem: int
var _root: int
var _hips: int
var _spine: int
var _chest: int
var _left_arm := PackedInt32Array()
var _right_arm := PackedInt32Array()
var ground_height: Callable
var _legs: Array[PackedInt32Array] = []
var _thigh: float
var _shin: float
var _last_pos := Vector3.ZERO
var _stride_phase := .87
# A planted foot belongs to the terrain while the body turns above it.
# The two anchors include the sole heading and survive speed changes.
var _planted:=[false,false]
var _released:=[false,false]
var _anchors:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var _heading:=PackedFloat32Array([0.,0.])
var _under_way:=[false,false]
var _swing_time:=PackedFloat32Array([0.,0.])
var _foot_dt:=0.
var _space:=Transform3D.IDENTITY
var _inverse:=Transform3D.IDENTITY
var _yaw:=0.
var _pivot:=0.
var _pivot_phase:=.28
var _pivot_weight:=0.
var _speed:=0.
var _pitch:=0.
var _turn:=0.
var _stop:=0.
var _settle:=preload("res://actors/settle.gd").new()
var _rest_feet:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var _foot_start:=[Quaternion.IDENTITY,Quaternion.IDENTITY]
var _foot_yaw:=PackedFloat32Array([0.,0.])
var _stop_feet:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var _corner_force:=0.
var _slope:=Vector2.ZERO
var _floor_origin:=0.
var _last_yaw:=0.
var _wrist_l:int
var _wrist_r:int
var _grip_r:int
var _arm_l: int
var _arm_r: int
var _cloth_lag:=0.
var _hit_side:=1.
var _hit_push:=Vector2.DOWN
var _taking_step := false
var _gait_weight := 0.0
var _stride := 1.16
var _locomotion := Vector3.BACK
var _walking := false
var _lift := 0.0
var _state := ""
var _progress := 0.0
var _time := 0.0
var _clip := ""
var _impact := 0.0
var _flash := 0.0
var _recoil := 0.0
var _strength := 0.0
var _glint: StandardMaterial3D
var _parts: Array[MeshInstance3D] = []
var _garb := {}
var _rune: StandardMaterial3D
var _job := -1
var _head := -1
var _sword := -1
var _shield := -1
# Bind for the short deflection AFTER the swept collision. The two actors
# never own each other, and no visual change enters attack hit detection.
var _guard_time34:=0.
var _rebound_time34:=0.
var _bind_point34:=Vector3.ZERO
var _helmet_shape := Vector3.ONE
var _seated := false
var _regular_model := Transform3D.IDENTITY
var _detail: MeshInstance3D
var _metalwork: ShaderMaterial
var _palette:=PackedColorArray()
var _race:=-1
var cape28
var sculpt24=preload("res://sculpt24/rig.gd").new()

func refit_sculpt24():
	if not is_inside_tree():return
	var quality:int=get_tree().get_meta(&"sculpt24",1)
	sculpt24.actor(self,quality)
	if _job in [1,2]:refit_armour23()
	# The new cuirass includes shoulder and helmet fittings. Keep the
	# legacy relief on both fallback tiers, never draw both sets together.
	if _loadout=="hero" and is_instance_valid(_detail):
		_detail.visible=quality<2 or not is_instance_valid(sculpt24.detail)
	if _metalwork:_metalwork.set_shader_parameter("campaign34",quality>=2 and _loadout in ["hero","knight"])
	if quality>=2 and _job>=0 and not creature and _mantle>=0:
		if not cape28:cape28=preload("res://tailor28/windward.gd").new()
		cape28.fit(self,quality)
	elif cape28:_stow_cape28()
	if _seated:Grip28.mount(self,true)

func _stow_cape28():
	if cape28:
		cape28.take_off(self)
		cape28=null

# Switch only the existing skinned ornament surface. The base actor,
# skeleton, dyes, hit effects and weapon sockets remain untouched.
func _enter_tree():
	if not is_in_group(&"sculpt24"):add_to_group(&"sculpt24")
	refit_sculpt24()
	if not is_in_group(&"armour23"):add_to_group(&"armour23")
	refit_armour23()

func refit_armour23():
	if _race<0 or not is_instance_valid(_detail):return
	if is_inside_tree() and get_tree().get_meta(&"rounded23",true) and _loadout in ["hero","mage","duelist","knight","archer"]:
		_detail.mesh=Rounded.shape(_parts[0],_loadout,_race,_job in [1,2] and is_instance_valid(sculpt24.detail))
	else:
		_detail.mesh=Regalia.design(_parts[0],_loadout,_race)
	if _seated:Grip28.mount(self,true)

func _dress(race:int)->void:
	if not is_instance_valid(_detail):
		var source:=_parts[0]
		_detail=MeshInstance3D.new()
		_detail.name="Regalia"
		_detail.skin=source.skin
		_detail.skeleton=source.skeleton
		_detail.transform=source.transform
		_metalwork=ShaderMaterial.new()
		_metalwork.shader=Regalia.FINISH
		_detail.material_override=_metalwork
		_metalwork.set_shader_parameter("stone", Color("ff7d29") if _kind=="boss" else Color("74d4fa"))
		source.get_parent().add_child(_detail)
		_parts.append(_detail)
		_palette.clear()
		_race=-1
	if _race!=race:
		_race=race
		refit_armour23()
		refit_sculpt24()

func _enamel()->void:
	# The workshop may change these colours after outfit() returns. Only
	# update shader uniforms on a real change, including a fitting preview.
	if _palette.size()==4 and _palette[0]==_garb.Inlay.albedo_color and _palette[1]==_garb.Plate.albedo_color and _palette[2]==_garb.Cloth.albedo_color and _palette[3]==_rune.emission:return
	_palette=PackedColorArray([_garb.Inlay.albedo_color,_garb.Plate.albedo_color,_garb.Cloth.albedo_color,_rune.emission])
	if cape28:cape28.palette(self)
	if is_instance_valid(sculpt24.detail):
		sculpt24.detail.material_override.set_shader_parameter("dye",_palette[2])
		sculpt24.detail.material_override.set_shader_parameter("plate",_palette[1])
	for i in 4:_metalwork.set_shader_parameter(["gilt","steel","cloth","stone"][i],_palette[i])


func change_species(species:String, boss:bool):
	_stow_cape28()
	sculpt24.clear()
	# A creature replaces the humanoid rig, retaining its world transform,
	# encounter ID, contact shadow and the shared combat query API.
	if _model:
		_model.free()
		_model=null
		_anim=null
		_rig=null
		_parts.clear()
		_detail=null
		_metalwork=null
	if is_instance_valid(creature):creature.free()
	creature=preload("res://hunt/beast.gd").new()
	add_child(creature)
	creature.setup(species,boss,_glint)
	var shadow=get_node_or_null("Contact")
	if shadow:shadow.scale*=1.17 if species=="marsh" else 1.08

func setup(kind: String) -> void:
	_stow_cape28()
	sculpt24.clear()
	if _seated:_dismount()
	if is_instance_valid(creature):
		creature.free()
		creature=null
	if kind == "guard":
		kind = "hero"
	if _model:
		# Character creation can switch jobs or recolour live without losing
		# the camera, contact shadow, world light or the actor node.
		_model.free()
	_parts.clear()
	_garb.clear()
	_legs.clear()
	_left_arm.clear()
	_right_arm.clear()
	_job = -1
	_rune = null
	_clip = ""
	_offhand = false
	_stave_light = null
	_detail=null
	_metalwork=null
	_race=-1
	_hit_push=Vector2.DOWN
	_guard_time34=0.
	_rebound_time34=0.
	_crouch=0.
	_lateral_lean=0.
	_settle.cancel()
	_corner_force=0.
	_stop=0.
	sneaking=false
	finishing=false
	_taking_step=false
	_walking=false
	_clear_support()
	_pivot=0.
	_pivot_weight=0.
	_last_yaw=rotation.y
	_last_pos=position
	_gait_weight=0.
	_lift=0.
	_slope=Vector2.ZERO
	_cloth_lag=0.
	_flash=0.
	_recoil=0.
	_loadout = kind
	_kind = "hero" if kind in PROFESSIONS else kind
	_glint = StandardMaterial3D.new()
	_glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_model = MODELS[kind].instantiate()
	add_child(_model)
	_model.rotation.y = PI
	_model.scale = Vector3.ONE * SCALES[kind]
	_rig = _model.find_child("Skeleton3D", true, false)
	_mantle = _rig.find_bone("mantle")
	_hem = _rig.find_bone("hem")
	_root = _rig.find_bone("root")
	_hips = _rig.find_bone("hips")
	_spine = _rig.find_bone("spine")
	_chest = _rig.find_bone("chest")
	_sword = _rig.find_bone("weapon")
	_head = _rig.find_bone("head")
	_wrist_l=_rig.find_bone("wrist.l")
	_wrist_r=_rig.find_bone("wrist.r")
	_grip_r=_rig.find_bone("handslot.r")
	_arm_l = _rig.find_bone("upperarm.l")
	_arm_r = _rig.find_bone("upperarm.r")
	if kind == "boss":
		for joint in ["upperarm", "lowerarm", "handslot"]:
			_left_arm.append(_rig.find_bone(joint + ".l"))
			_right_arm.append(_rig.find_bone(joint + ".r"))
	for side in [".l", ".r"]:
		var leg := PackedInt32Array()
		for part in ["upperleg", "lowerleg", "foot", "toes"]:
			leg.append(_rig.find_bone(part + side))
		_legs.append(leg)
	_thigh = _rig.get_bone_rest(_legs[0][1]).origin.length()
	_shin = _rig.get_bone_rest(_legs[0][2]).origin.length()
	_anim = _model.find_child("AnimationPlayer", true, false)
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		_parts.append(node)
	if _kind!="hero":_dress(0)
	_time = fmod(get_instance_id() * .37, TAU)
	if kind == "mage":
		_stave_light = OmniLight3D.new()
		_stave_light.light_color = Color("6cdbea")
		_stave_light.omni_range = 1.65
		_stave_light.light_energy = .27
		_model.add_child(_stave_light)
	pose(0.0, "idle", 0.0)
	for i in 2:
		_rest_feet[i]=_rig.get_bone_global_pose(_legs[i][2]).origin

# Keep textures shared. A wardrobe change must not recolour another actor.
func outfit(race: int, job: int, dye: int) -> void:
	if _seated:_dismount()
	if _kind != "hero" or not _rig:
		return
	job = clampi(job, 0, PROFESSIONS.size() - 1)
	if _loadout != PROFESSIONS[job]:
		setup(PROFESSIONS[job])
	if _garb.is_empty():
		_head = _rig.find_bone("head")
		_elf = _rig.find_bone("crest_elf")
		_dwarf = _rig.find_bone("crest_dwarf")
		_shield = _rig.find_bone("handslot.l")
		for part in _parts:
			for i in part.mesh.get_surface_count():
				var key: String = part.mesh.surface_get_name(i)
				if key not in ["Cloth","Plate","Inlay","Edge","Rune","Shadow","Leather","Mail","Portrait"]:
					continue
				if not _garb.has(key):
					_garb[key] = part.mesh.surface_get_material(i).duplicate()
					_garb[key].normal_scale = .22 if key != "Cloth" else .45
					_garb[key].metallic_specular = .34
				part.set_surface_override_material(i, _garb[key])
		_rune = _garb["Rune"]
	race = clampi(race, 0, STATURE.size()-1)
	_job = clampi(job, 0, PLATE.size()-1)
	_model.scale = STATURE[race]
	_helmet_shape = [Vector3.ONE,Vector3(.948,1.01,.975),Vector3(1.09,.98,1.04)][race] / _model.scale
	# These pivots have no animation tracks. Shrink unused accessories
	# inside the helmet, retaining one skinned mesh and one draw per finish.
	if _elf >= 0:
		_rig.set_bone_pose_scale(_elf, Vector3.ONE * (1.0 if race == 1 else .0001))
	if _dwarf >= 0:
		_rig.set_bone_pose_scale(_dwarf, Vector3.ONE * (1.0 if race == 2 else .0001))
	if _garb.has("Portrait"):
		var portrait:StandardMaterial3D=_garb["Portrait"]
		portrait.albedo_color=[Color("fff0e0"),Color("fffcf7"),Color("ffdabe")][race]
		portrait.metallic=0.
		portrait.roughness=.77
		portrait.rim_enabled=true
		portrait.rim=.35
		portrait.rim_tint=.7
		portrait.emission_enabled=true
		portrait.emission=Color("f2ac81")
		portrait.emission_energy_multiplier=.076
	_garb["Shadow"].metallic = .21
	_garb["Shadow"].roughness = .79
	_garb["Mail"].metallic = .38
	_garb["Mail"].roughness = .74
	_garb["Cloth"].albedo_color = CLOTH[clampi(dye, 0, CLOTH.size()-1)]
	_garb["Plate"].albedo_color = PLATE[_job]
	_garb["Plate"].metallic = [.67, .56, .73][_job]
	_garb["Plate"].roughness = [.55, .61, .54][_job]
	_garb["Inlay"].albedo_color = TRIM[_job]
	_garb["Inlay"].metallic = .68
	_garb["Inlay"].roughness = .48
	_garb["Edge"].albedo_color = EDGE[_job]
	_garb["Edge"].roughness = .32
	_rune.albedo_color = RUNES[_job]
	_rune.emission_enabled = true
	_rune.emission = RUNES[_job]
	_rune.emission_energy_multiplier = .54 if _job == 1 else .35
	_garb["Plate"].rim_enabled=true
	_garb["Plate"].rim=.345
	_garb["Plate"].rim_tint=.52
	_garb["Cloth"].rim_enabled=true
	_garb["Cloth"].rim=.17
	_garb["Cloth"].rim_tint=.83
	_garb["Inlay"].emission_enabled=true
	_garb["Inlay"].emission=TRIM[_job]
	_garb["Inlay"].emission_energy_multiplier=.072
	_dress(race)
	_fit_equipment()

func _fit_equipment() -> void:
	_enamel()
	var size: float = SHIELD_SIZE[_job]
	_rig.set_bone_pose_scale(_head, _helmet_shape)
	_rig.set_bone_pose_scale(_sword, SWORD_SHAPE[_job])
	_rig.set_bone_pose_scale(_shield, Vector3(size, size, 1.0))

func blade_points() -> PackedVector3Array:
	if creature:return creature.blade()
	# Use exactly the live hand transform which skins each visible weapon.
	if _job == 2 and _offhand:
		var off := _rig.global_transform * _rig.get_bone_global_pose(_shield)
		return PackedVector3Array([off * (Vector3.UP * .104), off * (Vector3.UP * .55)])
	var blade := _rig.global_transform * _rig.get_bone_global_pose(_sword)
	if _job == 2 or _job == 1:
		var end := 1.17 if _job == 2 else 1.27
		return PackedVector3Array([blade * GUARD, blade * (Vector3.UP * end)])
	return PackedVector3Array([blade * GUARD, blade * TIP])

func cast_origin() -> Vector3:
	if creature:return creature.blade()[1]
	var socket := _rig.global_transform * _rig.get_bone_global_pose(_sword)
	if _loadout == "mage":
		return socket * STAVE_SOCKET
	return socket * (BOLT if _kind == "archer" else RUNE)

func _select_clip(state: String, chain: int, _is_magic: bool) -> String:
	# The hermit has an idle upper-body track only. Drive the legs from
	# displacement without asking the animation player for a missing clip.
	if _kind=="hermit":return "Idle"
	if state == "idle":
		if _kind in ["hero","hermit"]:
			return "Idle"
		return "2H_Melee_Idle" if _kind == "boss" else "Idle_Combat"
	if state == "run" and _walking and _anim.has_animation("Walking_A"):
		return "Walking_A"
	if state != "attack":
		return OTHER_CLIPS.get(state, "Idle")
	match _kind:
		"boss":
			_impact = .51
			return "2H_Melee_Attack_Chop"
		"archer":
			_impact = .24
			return "2H_Ranged_Shoot"
		"hero":
			if _loadout == "mage":
				return "Cast_A"
			return SLASHES[clampi(chain, 0, SLASHES.size()-1)]
		_:
			_impact = .236
			return SLASHES[0]

# Distances use the solved horizontal displacement, including sliding against walls.
# The start of each half-cycle is a contact. While blocked we settle into idle.
func _advance_stride(delta: float, state: String) -> String:
	var motion := position - _last_pos
	_last_pos = position
	stepped = false
	# Take the final posed soles before the clip blends to idle. Restoring
	# both authored feet at once used to drag the loaded boot backwards.
	var stopped:=(_taking_step and _state=="run" and _gait_weight>.65)
	if (stopped or _settle.support>=0) and (_seated or delta<=0. or state not in ["run","idle"]
			or motion.length_squared()>.075*.075*delta*delta
			or absf(angle_difference(_last_yaw,rotation.y))>.025):
		if _settle.support>=0:_settle.cancel()
	elif stopped:
		var a:=_rig.get_bone_global_pose(_legs[0][2])
		var b:=_rig.get_bone_global_pose(_legs[1][2])
		_foot_start[0]=a.basis.get_rotation_quaternion()
		_foot_start[1]=b.basis.get_rotation_quaternion()
		for i in 2:
			_foot_yaw[i]=angle_difference(_yaw,_heading[i]) if _under_way[i] else 0.
		_settle.begin(_planted,a.origin,b.origin,_speed)
	var strafe := _kind == "hero" and state in ["attack","block"]
	var was_moving := _taking_step
	_taking_step = false
	if state != "run" and not strafe:
		_measure(delta,state,was_moving,0.)
		return state
	motion.y = 0.0
	var distance := motion.length()
	if delta <= 0.0 or distance < delta * .075 or distance > maxf(.65, delta * 10.0):
		_measure(delta,"idle",was_moving,0.)
		return state if strafe else "idle"
	_taking_step = true
	# Measure the step along the actual travel axis. A broad dwarf moving
	# sideways and a scaled skeleton both have a different local metre.
	var local_motion:Vector3=(basis*_model.basis).inverse()*motion
	var local_distance:=local_motion.length()
	_locomotion=local_motion.normalized()
	var speed := local_distance/delta
	_walking = speed < (2.23 if _walking else 1.9)
	_measure(delta,state,was_moving,speed)
	var step_size:=sqrt(_model.scale.y/_model.scale.z)
	var stride:=clampf(.55+speed*.484,.78,3.58)*step_size
	stride*=1.-_crouch*.18
	stride*=1.-.22*smoothstep(.22,.97,absf(_locomotion.x))-.09*maxf(0.,-_locomotion.z)
	if not was_moving:
		_stride_phase = .87
		_stride = stride
	else:
		_stride = lerpf(_stride, stride, 1.0 - exp(-delta * 15.0))
	var next := _stride_phase + local_distance / _stride
	stepped = floori(next * 2.0) != floori(_stride_phase * 2.0)
	_stride_phase = fposmod(next, 1.0)
	return state

# Sample a small support plane in rig coordinates. The height callback is
# supplied by the world. Dressing-room mannequins and seated actors stay flat.
func _terrain(delta:float):
	var target:=Vector2.ZERO
	if not _seated and ground_height.is_valid() and _state in ["idle","run","block"]:
		var at:=Vector2(global_position.x,global_position.z)
		var tangent:=_rig.global_basis
		var axis_x:=Vector2(tangent.x.x,tangent.x.z)*.32
		var axis_z:=Vector2(tangent.z.x,tangent.z.z)*.32
		target=Vector2(
			float(ground_height.call(at+axis_x))-float(ground_height.call(at-axis_x)),
			float(ground_height.call(at+axis_z))-float(ground_height.call(at-axis_z))
		)/maxf(.1,.64*tangent.y.length())
		target=target.limit_length(.58)
	_slope=_slope.lerp(target,1.-exp(-delta*25.))
	if _slope.length_squared()<.000001:_slope=Vector2.ZERO
	# Keep the sampled height relative to the actor's support surface.
	# Companion roots and a raised display stand may have a vertical offset.
	if not _slope.is_zero_approx() and ground_height.is_valid():
		_floor_origin=ground_height.call(Vector2(global_position.x,global_position.z))
	else:_floor_origin=global_position.y

func _measure(delta:float,state:String,was_moving:bool,velocity:float):
	# Follow the solved path, including a wall slide or a short stick release.
	# Angular velocity leads the shoulders. Cloth follows on a longer decay.
	var turn:=angle_difference(_last_yaw,rotation.y)
	_last_yaw=rotation.y
	# A turn on the spot is a separate stance change. It cannot emit
	# running footfalls, start a new walk cycle or alter attack timing.
	if state=="idle" and not _seated and delta>0. and absf(turn)<1.12:
		var spin:=clampf(turn/maxf(delta,.001),-5.,5.)
		_pivot=lerpf(_pivot,spin*.2,1.-exp(-delta*15.))
		_pivot_weight=move_toward(_pivot_weight,smoothstep(.18,1.53,absf(spin)),delta*8.)
		_pivot_phase=fposmod(_pivot_phase+absf(turn)/1.78,1.)
	else:
		_pivot=0.
		_pivot_weight=0.
	if _seated or delta<=0. or state=="dead":
		_speed=0.
		_turn=0.
		_corner_force=0.
		_pitch=0.
		_stop=0.
		return
	var old:=_speed
	_speed=lerpf(_speed,velocity,1.-exp(-delta*15.))
	var ground_move:=_taking_step and state=="run"
	var corner:=clampf(turn/(delta*6.8),-1.,1.) if was_moving and ground_move else 0.
	_turn=lerpf(_turn,corner,1.-exp(-delta*12.))
	# Lateral acceleration depends on speed as well as yaw rate. Use the
	# actor's actual travel direction, including backing around a corner.
	var velocity_z:=velocity*_locomotion.z*_model.basis.z.length()
	var bank:=clampf(atan2(velocity_z*corner*6.8,9.81),-.78,.78) if corner!=0. else 0.
	_corner_force=lerpf(_corner_force,bank,1.-exp(-delta*9.))
	var accel:=clampf((_speed-old)/(delta*22.),-1.,1.)
	_pitch=lerpf(_pitch,accel,1.-exp(-delta*13.))
	if was_moving and state=="idle":_stop=.235
	_stop=maxf(0.,_stop-delta)
	if _taking_step or state!="idle":_stop=0.

func _offset_rotation(bone:int,euler:Vector3):
	if bone<0:return
	_rig.set_bone_pose_rotation(bone,(_rig.get_bone_pose_rotation(bone)*Quaternion.from_euler(euler)).normalized())

func _balance():
	if _seated or _state not in ["run","idle"]:return
	var run:=smoothstep(1.33,4.96,_speed)
	var rhythm:=TAU*(_stride_phase-.132)
	var set_down:=sin(PI*_stop/.235)
	var pace:=1. if _kind!="boss" else .68
	var body:=_rig.get_bone_pose_position(_hips)
	var load:=_gait_weight*pace
	var breathing:=sin(_time*(1.92 if _kind=="boss" else 2.33))
	var chest_weight:float=[1.,.86,1.09][_job] if _job>=0 else 1.
	# Translate the centre of mass over the supporting leg, then compress
	# briefly as the last foot accepts weight. Keep a stable eye line.
	body.x+=cos(rhythm)*(.024-.011*run)*load
	body.y-=set_down*.034+_crouch*.159
	body.x+=_lateral_lean*.022+_corner_force*.057*load
	body.x+=.043*_settle.load
	body.z+=.029*set_down*_locomotion.z
	_rig.set_bone_pose_position(_hips,body)
	_offset_rotation(_hips,Vector3(0.,sin(rhythm)*.048*load,-.031*cos(rhythm)*load))
	var lean:=.067*_pitch+.057*run+.127*_slope.y+.235*_crouch
	var cant:=_corner_force*.137*load+_settle.load*.061
	_offset_rotation(_chest,Vector3(_crouch*.058,0.,-_lateral_lean*.085-cant))
	_offset_rotation(_head,Vector3(-_crouch*.086,0.,_lateral_lean*.047+cant*.61))
	_offset_rotation(_spine,Vector3(lean-.041*set_down,_turn*.089,-_turn*.161)*pace)
	var breath:=.014*breathing*(1.-_gait_weight)
	_offset_rotation(_chest,Vector3(breath,_turn*.086-.061*sin(rhythm)*load,.036*cos(rhythm)*load)*chest_weight)
	_offset_rotation(_head,Vector3(-lean*.65-breath*.45,_turn*.08,_turn*.078))
	if _pivot_weight>0.:
		_offset_rotation(_chest,Vector3(0.,_pivot*.11,0.))
		_offset_rotation(_head,Vector3(0.,_pivot*.15,0.))
	if _kind=="hermit" and _state=="run":
		_offset_rotation(_arm_l,Vector3(-.2*cos(rhythm)*load,0.,0.))
		_offset_rotation(_arm_r,Vector3(.2*cos(rhythm)*load,0.,0.))
	if _kind=="hero" and _state=="run":
		# A running guard braces the shield. A mage holds the staff closer
		# to vertical. Hip and shoulder changes never affect a committed hit.
		var brace:float=[.075,.129,.039][_job] if _job>=0 else .068
		var swing:=sin(rhythm+.31)*load
		_offset_rotation(_arm_l,Vector3(-.073*swing,0.,brace*run))
		_offset_rotation(_arm_r,Vector3(-.073*swing,0.,-brace*run))

func _sole(roll:float,yaw:=0.)->Quaternion:
	var up:=Vector3(-_slope.x,1.,-_slope.y).normalized()
	return Quaternion(Vector3.UP,up)*Quaternion(Vector3.UP,yaw)*Quaternion(Vector3.RIGHT,2.374+roll)

# The smoothed plane controls balance, not the height of a boot on a
# different triangle. Use the actual terrain under the ankle on slopes.
func _ankle_floor(ankle:Vector3)->float:
	var space:=_rig.global_transform
	var mark:=space*ankle
	var ground:float=ground_height.call(Vector2(mark.x,mark.z))
	var offset:=(ground-_floor_origin)/space.basis.y.length()
	return .119+clampf(offset,-.33,.43)

func _conform_idle(frame:Transform3D):
	var amount:=maxf(_crouch,smoothstep(.003,.18,_slope.length()))
	for i in 2:
		var ankle:=_rig.get_bone_global_pose(_legs[i][2]).origin
		ankle.y=_ankle_floor(ankle) if ground_height.is_valid() and not _slope.is_zero_approx() else .119
		_stop_feet[i]=ankle
	frame=_fit_pelvis(frame,amount)
	for i in 2:_solve_leg(_legs[i],frame,_stop_feet[i],_sole(0.),amount)

func _clear_support():
	_planted.fill(false)
	_released.fill(false)
	_under_way.fill(false)

func _frame_support(dt:float):
	_foot_dt=dt
	_space=_rig.global_transform
	_inverse=_space.affine_inverse()
	_yaw=atan2(_space.basis.z.x,_space.basis.z.z)

# Pin the horizontal ankle and sole heading at the instant of contact.
# Reproject the same mark into the live skeleton, including model scale.
# A rapid reversal can exceed the knee's reach. In that case unweight
# that foot until its next swing rather than dragging it across the body.
func _support(i:int,want:Vector3,hip:Vector3,stance:bool,lift:float)->Vector3:
	if not stance:
		_planted[i]=false
		_released[i]=false
	if _planted[i]:
		var ankle:=_inverse*_anchors[i]+Vector3.UP*lift
		if (ankle.distance_squared_to(hip)<=.866*.866 and ankle.x*(1. if i==0 else -1.)>.012
				and absf(angle_difference(_yaw,_heading[i]))<.98):
			return ankle
		_planted[i]=false
		_released[i]=true
	# Ease the free foot away from its old mark. On a sharp cut the
	# desired point can jump to the opposite side of the rig in one
	# frame. Limit the shoe, never the character or the weapon sockets.
	var mark:=_space*(want-Vector3.UP*lift)
	if _under_way[i]:
		_swing_time[i]+=_foot_dt
		var rate:=3.6 if _state=="idle" else 3.1+2.31*_speed
		rate=lerpf(1.8,rate,smoothstep(0.,.052,_swing_time[i]))
		var from:=_anchors[i]
		from.y=mark.y
		if from.distance_squared_to(mark)<1.44:
			mark=from.move_toward(mark,rate*_space.basis.y.length()*_foot_dt)
		_heading[i]=rotate_toward(_heading[i],_yaw,_foot_dt*8.6)
	else:
		_heading[i]=_yaw
		_swing_time[i]=.1
		_under_way[i]=true
	var planting:bool=stance and not _released[i]
	if ground_height.is_valid() and (planting or not _slope.is_zero_approx()):
		var ground:float=ground_height.call(Vector2(mark.x,mark.z))
		var unit:=_space.basis.y.length()
		var rise:=(ground-_floor_origin)/unit
		# The swinging foot reaches the next triangle before the body does.
		# Shorten its reach on steep steps rather than forcing the knee
		# above the hip or leaving a loaded boot hanging in the air.
		if rise>.33 or (planting and rise<-.155 and rise>-.6):
			var ratio:=.33/rise if rise>0. else -.155/rise
			mark.x=lerpf(_space.origin.x,mark.x,ratio)
			mark.z=lerpf(_space.origin.z,mark.z,ratio)
			ground=ground_height.call(Vector2(mark.x,mark.z))
		var surface:=_space.origin.y+ground-_floor_origin+.119*unit
		var corrected:=Vector3(mark.x,surface,mark.z)
		if surface>mark.y:
			mark.y=minf(surface,_space.origin.y+.549*unit)
		elif planting and absf(surface-mark.y)<.235 and (_inverse*corrected).distance_squared_to(hip)<.866*.866:
			mark.y=surface
	if planting:
		_planted[i]=true
		_swing_time[i]=0.
	_anchors[i]=mark
	return _inverse*mark+Vector3.UP*lift

func _orientation(i:int,roll:float)->Quaternion:
	return _sole(roll,angle_difference(_yaw,_heading[i]) if _under_way[i] else 0.)

func _pivot_feet(pelvis:Transform3D):
	for i in 2:
		var leg:=_legs[i]
		var phase:=fposmod(_pivot_phase+.5*i,1.)
		var lift:=.105*pow(sin(PI*maxf(0.,2.*phase-1.)),2.)
		var ankle:=_rig.get_bone_global_pose(leg[2]).origin
		ankle.x=clampf(ankle.x,-.225,.225)
		ankle.z*=.62
		ankle.y=.119+lift+clampf(_slope.dot(Vector2(ankle.x,ankle.z)),-.12,.12)
		var hip:=pelvis*_rig.get_bone_pose_position(leg[0])
		ankle=_support(i,ankle,hip,phase<.5,lift)
		_solve_leg(leg,pelvis,ankle,_orientation(i,.99*lift),_pivot_weight)

# During stance the ankle travels by the distance actually covered by the
# body. A cubic return preserves its velocity at take-off and landing.
func _plant_leg(i:int, phase: float, pelvis: Transform3D, sprint: float) -> void:
	var leg:=_legs[i]
	var lateral:=smoothstep(.26,.97,absf(_locomotion.x))
	var half_step:=minf(_stride*.277,lerpf(.322,.15,lateral))
	var stance:=half_step*2./_stride
	var swing:=clampf((phase-stance)/(1.-stance),0.,1.)
	var forward:=half_step-phase*_stride
	if phase>stance:
		forward=lerpf(-half_step,half_step,smoothstep(0.,1.,swing))
		forward-=(_stride-2.*half_step)*swing*(1.-swing)*(1.-2.*swing)
	var arc:=sin(PI*swing)
	var lift:=arc*arc*lerpf(.094,.336,sprint)*(1.+.41*cos(PI*swing))
	var roll:=arc*(.29+.52*cos(PI*swing))*lerpf(.42,1.,sprint)
	lift*=1.-.53*_crouch
	roll*=1.-.41*_crouch
	var contact:=minf(phase/stance,1.)
	# Heel-to-toe transfer. Raise the ankle as the foot rolls, so the boot
	# pivots at its sole instead of pushing its toe through the road.
	if phase<stance:
		roll+=.163*smoothstep(.66,.92,contact)*(1.-smoothstep(.92,1.,contact))
		roll-=.087*sin(PI*minf(1.,contact*4.8))
		lift+=absf(roll)*.133
	var hip:=pelvis*_rig.get_bone_pose_position(leg[0])
	var side:=1. if i==0 else -1.
	# Widen the outer step while cornering. The inside boot keeps its mark.
	var width:=.104+.091*lateral+.057*maxf(0.,-side*_corner_force)
	var ankle:=Vector3(side*width,.119+lift,0.)+_locomotion*forward
	ankle.x=side*clampf(side*ankle.x,.045,.36)
	if _kind=="hero":ankle.z+=pelvis.origin.z
	ankle.y+=clampf(_slope.dot(Vector2(ankle.x,ankle.z)),-.147,.147)
	if _state=="run" and _taking_step:
		ankle=_support(i,ankle,hip,phase<stance,lift)
	_solve_leg(leg,pelvis,ankle,_orientation(i,roll),_gait_weight)
	if _gait_weight<1. and _state in ["run","idle"] and not _slope.is_zero_approx() and ground_height.is_valid():
		# The authored idle crossfade still contributes during the first
		# few frames of a turn. Correct only if that blend buried the foot.
		var blended:=_rig.get_bone_global_pose(leg[2]).origin
		var height:=_ankle_floor(blended)
		if blended.y<height:
			blended.y=height
			_solve_leg(leg,pelvis,blended,_sole(0.),1.)

func _solve_leg(leg:PackedInt32Array,pelvis:Transform3D,ankle:Vector3,sole:Quaternion,weight:float):
	var hip:=pelvis*_rig.get_bone_pose_position(leg[0])
	var reach:=ankle-hip
	var d:=clampf(reach.length(),.05,_thigh+_shin-.001)
	var bend:=acos(clampf((_thigh*_thigh+d*d-_shin*_shin)/(2.*_thigh*d),-1.,1.))
	var knee:=acos(clampf((d*d-_thigh*_thigh-_shin*_shin)/(2.*_thigh*_shin),-1.,1.))
	var lean:=Quaternion(Vector3.FORWARD,atan2(-reach.x,-reach.y))
	var thigh:=lean*Quaternion(Vector3.RIGHT,PI-atan2(reach.z,Vector2(reach.y,reach.x).length())-bend)
	var shin:=Quaternion(Vector3.RIGHT,knee)
	_blend_joint(leg[0],pelvis.basis.get_rotation_quaternion().inverse()*thigh,weight)
	_blend_joint(leg[1],shin,weight)
	_blend_joint(leg[2],(thigh*shin).inverse()*sole,weight)
	_blend_joint(leg[3],_rig.get_bone_rest(leg[3]).basis.get_rotation_quaternion(),weight)

func _blend_joint(joint:int,target:Quaternion,weight:float):
	_rig.set_bone_pose_rotation(joint,_rig.get_bone_pose_rotation(joint).slerp(target,weight))

func _fit_pelvis(frame:Transform3D,weight:float)->Transform3D:
	var drop:=0.
	var reach:=_thigh+_shin-.002
	# Match pelvis height to the more extended leg before solving either
	# knee. A tall boss can otherwise lift its loaded boot on a slope.
	for i in 2:
		var leg:=_legs[i]
		var ankle:=_stop_feet[i]
		var span:=frame*_rig.get_bone_pose_position(leg[0])-ankle
		drop=maxf(drop,span.y-sqrt(maxf(0.,reach*reach-span.x*span.x-span.z*span.z)))
	if drop>0.:
		var hips:=_rig.get_bone_pose_position(_hips)
		hips.y-=minf(drop,.16)*weight
		_rig.set_bone_pose_position(_hips,hips)
		frame=_rig.get_bone_global_pose(_hips)
	return frame

func _settle_feet():
	var frame:=_rig.get_bone_global_pose(_hips)
	var release:=smoothstep(.85,1.,_settle.progress)
	var amount:=maxf(_crouch,smoothstep(.003,.18,_slope.length()))
	for i in 2:
		var leg:=_legs[i]
		var rest:=_rest_feet[i]
		rest.y=.119+clampf(_slope.dot(Vector2(rest.x,rest.z)),-.147,.147)
		var ankle:=_settle.place(i,rest,_slope)
		if release>0.:
			var idle:=_rig.get_bone_global_pose(leg[2]).origin
			idle.y=lerpf(idle.y,.119+clampf(_slope.dot(Vector2(idle.x,idle.z)),-.147,.147),amount)
			ankle=ankle.lerp(idle,release)
		if not _slope.is_zero_approx() and ground_height.is_valid():
			var plane:=.119+_slope.dot(Vector2(ankle.x,ankle.z))
			var contact:=smoothstep(0.,.21,_settle.progress) if _settle.support==i else _settle.phase(i)
			var correction:=_ankle_floor(ankle)-plane
			ankle.y+=maxf(correction,correction*contact)
		_stop_feet[i]=ankle
	frame=_fit_pelvis(frame,lerpf(1.,amount,release))
	for i in 2:
		var leg:=_legs[i]
		var turn_out:=.17 if i==0 else -.17
		var plant:=smoothstep(0.,.21,_settle.progress) if _settle.support==i else _settle.phase(i)
		var heading:=lerpf(_foot_yaw[i],turn_out,_settle.phase(i))
		var sole:Quaternion=_foot_start[i].slerp(_sole(0.,heading),plant)
		if release>0.:
			var idle:=_rig.get_bone_global_pose(leg[2]).basis.get_rotation_quaternion()
			sole=sole.slerp(idle.slerp(_sole(0.),amount),release)
		_solve_leg(leg,frame,_stop_feet[i],sole,1.)

func _ground_feet(delta: float, moving: bool) -> void:
	var gait := 1.0 if moving else 0.0
	# Lean into a wall slide or a cut across the old heading, then follow
	# through with the shoulders. IK keeps the planted soles at ground level.
	var lateral:=_locomotion.x*smoothstep(.39,3.2,_speed) if moving and _state=="run" else 0.
	_lateral_lean=lerpf(_lateral_lean,lateral,1.-exp(-delta*11.))
	if _state in ["run","idle"] and not _seated:
		_crouch=move_toward(_crouch,1. if sneaking else 0.,delta*5.7)
	else:_crouch=0.
	_terrain(delta)
	if _kind == "hero" and _state == "attack":
		# Retain the leading leg's authored lunge through contact.
		gait *= 1.0 - .79 * smoothstep(.1,.32,_progress) * (1.0 - smoothstep(.62,.85,_progress))
	_gait_weight = move_toward(_gait_weight,gait,delta*(8.8 if _state=="idle" else 12.5))
	# Keep a clear line of sight over the shield. The source sprint curves
	# tilt the chest forwards by 30 degrees, even when only jogging.
	if _kind == "hero" and _state == "run":
		var back := _rig.get_bone_pose_rotation(_spine)
		var tilt := maxf(0.0, back.get_euler().x - .08)
		_rig.set_bone_pose_rotation(_spine, back * Quaternion(Vector3.RIGHT, -tilt * _gait_weight))
	if _settle.support>=0:
		if moving or _state!="idle" or _pivot_weight>0.:_settle.cancel()
		else:_settle.tick(delta)
	_balance()
	if _settle.support>=0:
		_clear_support()
		_settle_feet()
		return
	var pivoting:=_state=="idle" and _pivot_weight>0. and _gait_weight==0.
	if pivoting or (_state=="run" and moving):_frame_support(delta)
	else:_clear_support()
	if _gait_weight <= 0.0:
		if pivoting:_pivot_feet(_rig.get_bone_global_pose(_hips))
		elif _state=="idle" and not _seated and (_crouch>0. or not _slope.is_zero_approx()):
			_conform_idle(_rig.get_bone_global_pose(_hips))
		return
	var sprint := smoothstep(1.16, 3.15, _stride)
	var bob := cos(TAU * 2.0 * (_stride_phase - .16))
	var pelvis := _rig.get_bone_pose_position(_hips)
	var height := lerpf(.79 + .017 * bob, .788 - .049 * bob, sprint)
	height-=minf(.103,.212*absf(_slope.y)+.082*absf(_slope.x))+.159*_crouch
	if _kind != "hero" or _state not in ["attack", "block"]:
		pelvis.y = lerpf(pelvis.y, height - _rig.get_bone_pose_position(_root).y, _gait_weight)
		_rig.set_bone_pose_position(_hips, pelvis)
	var frame := _rig.get_bone_global_pose(_hips)
	_plant_leg(0, _stride_phase, frame, sprint)
	_plant_leg(1, fposmod(_stride_phase + .5, 1.0), frame, sprint)

func react_to_hit(heavy := false,force:=Vector2.ZERO,guarded:=false) -> void:
	if creature:
		creature.impact()
		return
	# Rotate the impulse into the body's frame. A shield absorbs most
	# of the torque. Backstabs pitch the shoulders forwards, side hits
	# roll them away from the contact rather than alternating randomly.
	_hit_push=Vector2.DOWN
	if not force.is_zero_approx():
		var local:=basis.inverse()*Vector3(force.x,0.,force.y)
		_hit_push=Vector2(local.x,local.z).normalized()
	_hit_side=signf(_hit_push.x) if absf(_hit_push.x)>.12 else -_hit_side
	_flash = .14 if heavy else .101
	_recoil = .24
	_strength = (.34 if heavy else .18)*(.34 if guarded else 1.)

# The two sockets share a rotation at authored keys. Around frames 21–22
# the right elbow switches IK branches and interpolating the arm's local
# rotations spins the axe backwards. Rebuild the grip from the other hand.
func _steady_axe(phase: float) -> void:
	var right := phase > .33
	var weight := smoothstep(.09, .16, phase) * (1.0 - smoothstep(.19, .27, phase))
	if right:
		weight = smoothstep(.34, .42, phase) * (1.0 - smoothstep(.45, .51, phase))
	if weight <= 0.0:
		return
	var arm := _right_arm if right else _left_arm
	var anchor := _rig.get_bone_global_pose(_left_arm[2] if right else _right_arm[2])
	var upper := _rig.get_bone_global_pose(arm[0])
	var lower := _rig.get_bone_global_pose(arm[1])
	var grip := _rig.get_bone_global_pose(arm[2])
	var offset := Vector3(.028, -.37, -.006) if right else Vector3(-.03, .365, .01)
	var goal := grip.origin.lerp(anchor * offset, weight)
	var reach := upper.origin.direction_to(goal)
	var a := upper.origin.distance_to(lower.origin)
	var b := lower.origin.distance_to(grip.origin)
	var d := clampf(upper.origin.distance_to(goal), absf(a - b) + .001, a + b - .001)
	var along := (a*a + d*d - b*b) / (2.0*d)
	var pole := Vector3.LEFT if right else Vector3(.65, .06, .85)
	var bend := (lower.origin - upper.origin).normalized().lerp(pole, weight).slide(reach).normalized()
	var elbow := upper.origin + reach * along + bend * sqrt(maxf(0.0, a*a - along*along))
	var turn := Quaternion(upper.origin.direction_to(lower.origin), upper.origin.direction_to(elbow))
	upper.basis = Basis(turn) * upper.basis
	turn = Quaternion(lower.origin.direction_to(grip.origin), elbow.direction_to(goal))
	lower.basis = Basis(turn) * lower.basis
	if right:
		var hinge := (elbow - upper.origin).cross(goal - elbow).normalized()
		upper.basis = _guide_roll(upper.basis, upper.origin.direction_to(elbow), -hinge, weight)
		lower.basis = _guide_roll(lower.basis, elbow.direction_to(goal), Vector3.DOWN, weight)
	_set_orientation(arm[0], upper.basis)
	_set_orientation(arm[1], lower.basis)
	_set_orientation(arm[2], grip.basis.orthonormalized().slerp(anchor.basis.orthonormalized(), weight))

func _guide_roll(frame: Basis, axis: Vector3, guide: Vector3, weight: float) -> Basis:
	var twist := frame.x.slide(axis).signed_angle_to(guide.slide(axis), axis)
	return Basis(axis, twist * weight) * frame

func _set_orientation(joint: int, orientation: Basis) -> void:
	var parent := _rig.get_bone_global_pose(_rig.get_bone_parent(joint))
	_rig.set_bone_pose_rotation(joint, parent.basis.get_rotation_quaternion().inverse() * orientation.get_rotation_quaternion())

func _react(delta: float, state: String) -> void:
	if _recoil > 0.0:
		_recoil = maxf(0.0, _recoil - delta)
		var t := 1.0 - _recoil / .24
		var kick := _strength * sin(PI * minf(1.0, t * 1.5)) * (1.0 - t)
		if state not in ["hit", "dead"] and not (_kind == "hero" and state == "attack"):
			var lean := Quaternion(Vector3.RIGHT,-kick*_hit_push.y)*Quaternion(Vector3.UP,kick*.53*_hit_side)
			lean*=Quaternion(Vector3.BACK,kick*.73*_hit_push.x)
			_rig.set_bone_pose_rotation(_chest, _rig.get_bone_pose_rotation(_chest) * lean)
		if state!="dead" and not _seated:
			_offset_rotation(_head,Vector3(-kick*.45*_hit_push.y,kick*.27*_hit_side,.31*kick*_hit_side))
			if state=="hit":_offset_rotation(_spine,Vector3(-.27*kick*_hit_push.y,0.,kick*.41*_hit_side))
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		_glint.albedo_color = Color(1.0, .65, .35, _flash * (1.4 if _rebound_time34>0. else 3.4))
		for part in _parts:
			part.material_overlay = _glint if _flash > 0.0 else null

func _dismount() -> void:
	_seated=false
	Grip28.mount(self,false)
	if _mantle>=0:_rig.set_bone_pose_scale(_mantle,Vector3.ONE)
	_model.transform=_regular_model
	var shadow=get_node_or_null("Contact")
	if shadow:
		shadow.visible=true
		shadow.scale=Vector3.ONE

func pose(delta: float, state: String, progress: float, chain: int = -1, is_magic: bool = false) -> void:
	if _seated:_dismount()
	_animate(delta,state,progress,chain,is_magic)

# Class-specific anticipation and follow-through. Preserve the authored
# contact track between .30 and .635, where the blade sockets are sampled.
func _execution_pose(t:float):
	if _job<0:return
	var load:=smoothstep(0.,.135,t)*(1.-smoothstep(.135,.30,t))
	var follow:=smoothstep(.635,.736,t)*(1.-smoothstep(.736,1.,t))
	if load+follow<=.0001:return
	var direction:float=[1.,-.53,-1.][_job]
	_offset_rotation(_spine,Vector3(.158*follow-.107*load,.24*direction*(load-follow),-.078*load))
	_offset_rotation(_head,Vector3(.073*load-.09*follow,-.16*direction*(load-follow),0.))
	_offset_rotation(_arm_l,Vector3(-.2*load,0.,.156*follow))
	_offset_rotation(_arm_r,Vector3(-.21*load,.082*follow,-.147*load))

# The staff, palm and glove must turn together. In handslot.r the thumb
# points along +Y, the knuckles along +X and the wrist is 23 mm off-axis.
# Aiming the socket separately used to send the cuff through the thumb.
func _staff_grip28(fore:Basis,frame:Basis):
	var r:=_rig
	var elbow:=r.get_bone_parent(_wrist_r)
	# Keep the lower end of the staff on the weapon side of the
	# stride. A shallow inward tilt carries the butt outside the cloak
	# during release. Leave the upright idle track alone.
	var aim:=fore*frame.y
	var carry:=smoothstep(.055,.30,absf(aim.x)+maxf(0.,aim.z-.16))
	var point:=smoothstep(.77,.98,aim.z)
	var guide_x:=lerpf(.028,.115,point)
	if aim.x<guide_x and carry>0.:
		var guide:=Vector3(guide_x,aim.y,aim.z).normalized()
		var tilt:=Quaternion.IDENTITY.slerp(Quaternion(aim.normalized(),guide),carry)
		frame=fore.inverse()*Basis(tilt)*fore*frame
	var staff:=frame.y.normalized()
	# Roll about the staff to follow the forearm. At the end of Cast_A
	# they nearly coincide, so keep a contribution from the keyed grip.
	var forward:=smoothstep(.68,.98,staff.y)
	var approach:=Vector3.UP.slide(staff)+frame.x*.22+frame.z*(.26*forward)
	if approach.length_squared()<.000001:approach=frame.x
	approach=approach.normalized()
	var grip:=Basis(approach,staff,approach.cross(staff)).orthonormalized()
	# Share the pitch with the elbow while retaining the staff's aim.
	var flex:=.54*tanh(staff.y*1.35)
	var reach:=approach*sqrt(1.-flex*flex)+staff*flex
	var steer:=Basis(Quaternion(Vector3.UP,reach))
	# As the chest unwinds, bring the elbow down and in before release.
	# Roll the forearm, cuff and glove together about the staff axis.
	# This carries the wrist back up without changing the aim or bend.
	var cast:=0.
	if _clip=="Cast_A":
		cast=smoothstep(.345,.525,_progress)*(1.-smoothstep(.59,.79,_progress))
	var lift:=smoothstep(.46,.94,staff.y)
	if lift>0. or cast>0.:
		var upper:=r.get_bone_global_pose(_arm_r)
		var arm:=r.get_bone_global_pose(elbow).origin-upper.origin
		var shift:=fore*(Vector3.UP-reach)*r.get_bone_rest(_wrist_r).origin.length()
		shift.x-=.12*forward
		var direction:=(arm+shift*lift).normalized()
		if cast>0.:
			direction=(direction+Vector3(.19,-.47,0.)*cast).normalized()
			fore=Basis((fore*staff).normalized(),-.51*cast)*fore
		var arc:=Quaternion(arm.normalized(),direction)
		_set_orientation(_arm_r,Basis(arc)*upper.basis)
	_set_orientation(elbow,fore*steer)
	var socket:=r.get_bone_rest(_grip_r).basis
	r.set_bone_pose_rotation(_wrist_r,(steer.transposed()*grip*socket.inverse()).get_rotation_quaternion())
	r.set_bone_pose_rotation(_grip_r,socket.get_rotation_quaternion())

# Leave space for the pommel behind the fingers. The old attack clips
# let the staff and dagger fold directly into the radius at full extension.
# Bend the wrist and carry the weapon with the palm. Steer only the inward
# portion of the arc. The live, corrected edge still drives blade_sweep.
func _brace28(wrist:int,slot:int):
	var r:=_rig
	var fore:=r.get_bone_global_pose(r.get_bone_parent(wrist)).basis
	var frame:=fore.inverse()*r.get_bone_global_pose(slot).basis.orthonormalized()
	var shaft:=frame.y
	# Keep the hand on the outside of the sleeve. Rotate around the
	# forearm when the weapon is across it, rather than turning the whole
	# weapon away from the target. In particular, aim Cast_A downrange.
	var staff:=_job==1
	var transverse:=Vector3(shaft.x,0.,shaft.z)
	var sideways:=transverse.cross(Vector3.UP)
	var side:=-1. if slot==_shield else 1.
	var preferred:=Vector3(.28*side,0.,.96) if staff else Vector3(.12*side,0.,-.99)
	var favor:=smoothstep(.28,.85,absf(shaft.y))
	sideways*=clampf(sideways.dot(preferred)*3.,-1.,1.)
	var outward:=(preferred*(.60+favor)+sideways*(1.-favor)-transverse*shaft.y*.68).normalized()
	# The socket sits 23 mm behind the palm on local Z. Orient the rest
	# offset directly so that the fingers do not carry the pommel inside.
	var hand:=r.get_bone_parent(slot)
	r.set_bone_pose_position(slot,r.get_bone_rest(slot).origin)
	r.set_bone_pose_rotation(hand,Quaternion.IDENTITY)
	r.set_bone_pose_position(hand,r.get_bone_rest(hand).origin)
	# Constrain the shaft to clear the vambrace. Along the extended
	# forearm its butt must point out, across a bent arm it can relax.
	var slope:=shaft.y
	var near:=smoothstep(.06,.49,absf(slope))
	var far:=.21 if staff else .27
	var taper:=lerpf(far,-.26,near)
	var radial:=shaft.dot(outward)
	var floor28:=-taper if slope<0. else -far
	var ceiling28:=taper if slope>0. else far
	var limit:=clampf(radial,floor28,ceiling28)
	if limit!=radial:
		var clear:=shaft.slide(outward)
		if clear.length_squared()<.000001:clear=Vector3.UP
		clear=clear.normalized()*sqrt(1.-limit*limit)+outward*limit
		frame=Basis(Quaternion(shaft,clear))*frame
	if staff:
		_staff_grip28(fore,frame)
		return
	var offset:=r.get_bone_rest(hand).origin+r.get_bone_rest(slot).origin
	var dest:=outward*.096
	dest.y=sqrt(offset.length_squared()-dest.length_squared())
	r.set_bone_pose_rotation(wrist,Quaternion(offset.normalized(),dest.normalized()))
	_set_orientation(slot,fore*frame)

# The boss of the kite shield sits 267 mm ahead of the left socket.
# Project the moving blade onto the curved guard, inside its raised rim.
func bind_guard34(attacker)->Vector3:
	if _job!=0 or _shield<0 or _seated or not _rig:
		return global_position+Vector3.UP*1.17-global_basis.z*.46
	var frame:=_rig.global_transform*_rig.get_bone_global_pose(_shield)
	var centre:=Vector3(.044,0.,.267)
	var at:=frame*centre
	_guard_time34=.28
	if not is_instance_valid(attacker) or attacker.creature or attacker._kind!="knight" or attacker._state!="attack":
		return at
	var blade:PackedVector3Array=attacker.blade_points()
	var point:=Geometry3D.get_closest_point_to_segment(at,blade[0].lerp(blade[1],.46),blade[1])
	var delta:=frame.affine_inverse()*point.lerp(at,.15)-centre
	var radius:=Vector2(delta.x/.255,delta.y/.205).limit_length()
	var offset:=Vector3(radius.x*.255,radius.y*.205,.053-.109*radius.length_squared())
	at=frame*(centre+offset)
	attacker._bind_point34=at
	attacker._rebound_time34=.209
	attacker._deflect34(1.)
	return at

# Roll the entire sword hand at the wrist. The source and target are in
# rig space. Release the blade as the stunned opponent gives ground.
func _deflect34(weight:float):
	var point:=_rig.global_transform.affine_inverse()*_bind_point34
	var grip:=_rig.get_bone_global_pose(_sword)
	var wrist:=_rig.get_bone_global_pose(_wrist_r)
	var ray:=point-wrist.origin
	if ray.length_squared()<.012:return
	var axis:=grip.basis.y.normalized()
	# Solve for the blade station on a sphere centred on the wrist.
	# This includes the offset between the hand joint and the crossguard.
	var offset:=grip.origin-wrist.origin
	var start:=offset.dot(axis)
	var distance:=clampf(sqrt(maxf(0.,ray.length_squared()-offset.length_squared()+start*start))-start,.135,1.049)
	var span:=(offset+axis*distance).normalized()
	var aim:=ray.normalized()
	var angle:=span.angle_to(aim)
	if angle<.0001 or angle>1.45:return
	var swing:=Basis(span.cross(aim).normalized(),minf(.86,angle)*weight)
	_set_orientation(_wrist_r,swing*wrist.basis)

func _parry_pose34(dt:float):
	if _rebound_time34>0.:
		if _state=="hit":
			_rebound_time34=maxf(0.,_rebound_time34-dt)
			_deflect34(smoothstep(0.,.112,_rebound_time34))
		else:_rebound_time34=0.
	if _state!="block" or _job!=0:
		_guard_time34=0.
		return
	_guard_time34=maxf(0.,_guard_time34-dt)
	var fall:=1.-_guard_time34/.28
	var kick:=sin(fall*PI)*(1.-fall)*1.57
	var brace:=smoothstep(.0,.122,_progress)*(1.-smoothstep(.76,1.,_progress))
	# Sink behind the shield, tuck the chin. Cock the sword on the free
	# side for a reply, without changing its orientation on the hit track.
	_offset_rotation(_chest,Vector3(.083*brace-.105*kick,.065*kick,0.))
	_offset_rotation(_head,Vector3(-.052*brace,.092*brace,-.035*kick))
	var arm:=_rig.get_bone_global_pose(_arm_r)
	var turn:=Basis(Vector3.UP,.27*brace)*Basis(Vector3.RIGHT,-.21*brace-.113*kick)
	_set_orientation(_arm_r,turn*arm.basis)

func _animate(delta:float,state:String,progress:float,chain:int,is_magic:bool) -> void:
	if creature:
		creature.update(delta,state,progress)
		return
	if not _anim:
		return
	_time += delta
	progress = clampf(progress, 0.0, 1.0)
	state = _advance_stride(delta, state)
	_offhand = state == "attack" and _job == 2 and chain == 1
	var clip := _select_clip(state, chain, is_magic)
	if _clip != clip or (state == "attack" and progress + .25 < _progress):
		_clip = clip
		if state == "hit" and _recoil<=0.:
			react_to_hit()
		var blend:=.125 if state=="idle" else (.096 if state=="run" else .028)
		_anim.play(_clip, 0.0 if state == "attack" and progress > .2 else blend)
	_state = state
	_progress = progress
	var duration := _anim.current_animation_length
	var phase := progress
	match state:
		"run":
			phase = _stride_phase if _kind == "hero" or _clip == "Walking_A" else fposmod(_stride_phase + .125, 1.0)
		"idle":
			phase = fmod(_time * .57 / duration, 1.0)
		"attack":
			# Hero tracks were solved in normalized attack time; a second
			# time warp would desync narrow thrusts from their contact window.
			if _kind != "hero":
				var contact := .66
				if progress < contact:
					phase = _impact * progress / contact
				else:
					phase = lerpf(_impact, 1.0, (progress-contact)/(1.0-contact))
		"block":
			phase = minf(progress * 3.0, .72)
	var at := clampf(phase, 0.0, .9999) * duration
	var step := minf(delta, at)
	_anim.seek(at - step, false)
	_anim.advance(step)
	# The world already moves the collider. Strip horizontal root motion even
	# during cross-fades out of Dodge_Forward, retaining its vertical crouch.
	var origin := _rig.get_bone_pose_position(_root)
	_rig.set_bone_pose_position(_root, Vector3(0.0, origin.y, 0.0))
	_ground_feet(delta, _taking_step)
	if state=="attack" and finishing:_execution_pose(phase)
	if _kind == "boss" and state == "attack":
		_steady_axe(phase)
	_react(delta, state)
	if _seated:return
	_parry_pose34(delta)
	if _job==0 and sculpt24.tier>=2:preload("res://forge34/guard_stance.gd").brace(self,delta)
	if sculpt24.tier>=2 and state=="idle" and not _taking_step:
		# Small head turns, independent of the weapon and movement tracks.
		var scan:=sin(_time*.86)*smoothstep(.10,.78,cos(_time*.43))
		_offset_rotation(_head,Vector3(.017*sin(_time*1.83),scan*.114,.012*sin(_time*1.3)))
	if _job >= 0:
		_brace28(_wrist_r,_grip_r)
		if _job==2:_brace28(_wrist_l,_shield)
		_fit_equipment()
		if _job == 1:
			var charge := 0.0
			if state == "attack" and is_magic:
				charge = smoothstep(.12, .55, progress) * (1.0 - smoothstep(.55, .74, progress))
			_metalwork.set_shader_parameter("charge",charge)
			_stave_light.global_position = cast_origin()
			_stave_light.light_energy = .22 + charge * 1.45
			_rune.emission_energy_multiplier = .54 + .10 * sin(_time * 2.8) + 3.2 * charge
	if _mantle >= 0 and _hem >= 0 and _kind != "knight":
		var target := .018 + _gait_weight * (.024 + .089 * _stride)
		target+=.053*maxf(0.,_pitch)+.025*sin(TAU*_stride_phase)*_gait_weight
		var trail:=-.32*_turn+.045*sin(TAU*_stride_phase-.67)*_gait_weight
		_cloth_lag=lerpf(_cloth_lag,trail,1.-exp(-delta*6.7))
		if state == "dodge":
			target = .61 * sin(progress * PI)
		_lift = lerpf(_lift, target, 1.0 - exp(-delta * 9.0))
		var wave := .019 * sin(_time * 4.33) if state != "dead" else 0.0
		_rig.set_bone_pose_rotation(_mantle, Quaternion.from_euler(Vector3(_lift*.29+wave,_cloth_lag*.38,_cloth_lag*.11)))
		_rig.set_bone_pose_rotation(_hem, Quaternion.from_euler(Vector3(_lift+wave*2.,_cloth_lag,_cloth_lag*.27)))

	if cape28:cape28.update(self,delta)
	if _loadout in ["knight","archer","boss"] and is_instance_valid(sculpt24.detail):
		preload("res://foe28/hyena.gd").pose28(self,state,phase)

# Saddle stirrups are fixed to the barrel. The three rigs have the same
# bind lengths but different external scales. Solve in unscaled bone space,
# keeping the sole on the tread as the rider loads the outside stirrup.
func _stirrup28(leg:PackedInt32Array,side:float,pelvis:Basis,pressure:float,blend:float):
	var align:=Quaternion(Vector3.RIGHT,PI)
	var thigh:Quaternion
	var shin:Quaternion
	if blend<1.:
		thigh=Quaternion(Vector3.DOWN,Vector3(.075*side,-.035,.436).normalized())*align
		shin=Quaternion(Vector3.DOWN,Vector3(.028*side,-.415,.08).normalized())*align
	if blend>0.:
		var hip:=pelvis*_rig.get_bone_pose_position(leg[0])
		# Turn the boot out slightly and keep the heel clear of the leather.
		const TREAD:=Beast28.TREAD+Vector3(.017,Beast28.TREAD_SIZE.y*.5,-.053)-Beast28.SEAT
		var ankle:=Vector3(side*TREAD.x,TREAD.y,-TREAD.z)/_model.scale+Vector3.UP*.119
		var ray:=hip.direction_to(ankle)
		var d:=hip.distance_to(ankle)
		var proj:=(_thigh*_thigh-_shin*_shin+d*d)/(2.*d)
		var pole:=Vector3(side*(.89+.08*pressure),0.,1.).slide(ray).normalized()
		var knee:=hip+ray*proj+pole*sqrt(maxf(0.,_thigh*_thigh-proj*proj))
		var upper:=Quaternion(Vector3.DOWN,hip.direction_to(knee))*align
		var lower:=Quaternion(Vector3.DOWN,knee.direction_to(ankle))*align
		thigh=thigh.slerp(upper,blend) if blend<1. else upper
		shin=shin.slerp(lower,blend) if blend<1. else lower
	# Draw the heels back under the body, then lift the far knee over
	# the saddle. The near foot extends first to receive the tread.
	if blend>0. and blend<1.:
		var drive:=smoothstep(0.,.21,blend)*(1.-smoothstep(.34,.80,blend))
		var over:=smoothstep(.21,.59,blend)*(1.-smoothstep(.62,.96,blend))
		var knee_arc:=Vector3(.14*side,-.33,.23)
		var heel_arc:=Vector3(.02*side,-.38,-.18)
		thigh=thigh.slerp(Quaternion(Vector3.DOWN,knee_arc.normalized())*align,drive)
		shin=shin.slerp(Quaternion(Vector3.DOWN,heel_arc.normalized())*align,drive)
		if side<0.:
			thigh=thigh.slerp(Quaternion(Vector3.DOWN,Vector3(-.37,.045,.21).normalized())*align,over)
			shin=shin.slerp(Quaternion(Vector3.DOWN,Vector3(-.285,-.215,-.21).normalized())*align,over)
		else:
			shin=shin.slerp(Quaternion(Vector3.DOWN,Vector3(.08,-.40,-.08).normalized())*align,over)
	var toes:=_rig.get_bone_rest(leg[3]).basis
	var level:=atan2(toes.y.y,toes.y.z)
	var sole:=Quaternion(Vector3.UP,.14*side)*Quaternion(Vector3.RIGHT,lerpf(2.38,level,blend))
	_rig.set_bone_pose_rotation(leg[0],pelvis.get_rotation_quaternion().inverse()*thigh)
	_rig.set_bone_pose_rotation(leg[1],thigh.inverse()*shin)
	_rig.set_bone_pose_rotation(leg[2],shin.inverse()*sole)
	_rig.set_bone_pose_rotation(leg[3],toes.get_rotation_quaternion())

# Seat axes match the actor's collider: -Z is forward. Transforming the
# skinned body, rather than its collider, keeps movement and range on land.
func sit(dt:float,seat:Transform3D,riding:bool,sway:float=0.,speed:float=0.,ride:=Vector4.ZERO,saddle_blend:=-1.) -> void:
	if not is_instance_valid(_rig) or _job<0:return
	_gait_weight=0.
	_taking_step=false
	# Cancel crossfades at the water's edge. A last running key should never
	# contribute to the rider's hips or transfer a foot strike to the oars.
	if not _seated:
		_clip=_select_clip("idle",0,false)
		_anim.play(_clip,0.)
		_regular_model=_model.transform
		_seated=true
		Grip28.mount(self,true)
	_animate(dt,"idle",0.,-1,false)
	stepped=false
	var tall:float=_regular_model.basis.get_scale().y
	_rig.set_bone_pose_scale(_head,_helmet_shape)
	_model.transform=seat*Transform3D(_regular_model.basis,Vector3(0,-.812*tall,0))
	_rig.set_bone_pose_position(_root,Vector3.ZERO)
	_rig.set_bone_pose_rotation(_root,Quaternion.IDENTITY)
	_rig.set_bone_pose_position(_hips,Vector3(0,.812,0))
	# The hull and saddle move relative to this actor. Counter the pitch of
	# the seat with the rider's back and turn the head into the next arc.
	# rider_load supplies signed turn, drive/brake load, m/s and stride beat.
	var mix:=float(riding) if saddle_blend<0. else clampf(saddle_blend,0.,1.)
	var transfer:=4.*mix*(1.-mix)
	var grade:=seat.basis.get_euler()
	var cant:=clampf(.78*grade.z+.161*ride.x,-.145,.145)*mix
	# A tall rider must stay within reach of the inside rein under braking.
	var reach:=.114+.044*absf(ride.x)+maxf(0.,tall-1.)*.42
	var pace:=.144+.136*smoothstep(1.45,6.2,ride.z)
	var pitch:=clampf(pace+.82*grade.x+.13*ride.y+.03*ride.w,reach,.51)
	var lean:=lerpf(.1+.25*maxf(0.,tall-1.)+.018*sway,pitch,mix)+.242*transfer
	var tilt:=Vector3(.061*ride.y+.042*ride.w,-.058*ride.x,.053*ride.x+.023*ride.w)*mix
	var pelvis:=Basis.from_euler(tilt)
	_rig.set_bone_pose_rotation(_hips,pelvis.get_rotation_quaternion())
	_rig.set_bone_pose_rotation(_spine,pelvis.get_rotation_quaternion().inverse()*Quaternion.from_euler(Vector3(lean,0.,cant)))
	_rig.set_bone_pose_rotation(_chest,Quaternion(Vector3.UP,lerpf(sway*.035,-.105*ride.x,mix)-.21*transfer))
	var gaze:=sin(_time*1.2)*.08-.17*ride.x*mix
	var nod:=Quaternion(Vector3.RIGHT,lerpf(-.09,-.57*lean,mix))
	_rig.set_bone_pose_rotation(_head,nod*Quaternion(Vector3.UP,gaze)*Quaternion(Vector3.BACK,-.5*cant))
	for i in 2:
		var side:=1. if i==0 else -1.
		_stirrup28(_legs[i],side,pelvis,ride.x*side+ride.y+.4*ride.w,mix)
		# Project the actual rim and its tangent back through the mount and
		# the nonuniform race scale. The model faces local +Z after import.
		var turn:=.28*sway*(1.-mix)
		var rim:=Vector3(.21*side*cos(turn),.325-.21*side*sin(turn),.5)
		var grip:=rim.lerp(Vector3(.15*side,.31,.52),mix)
		# Swing the left arm for balance and lead with the rein hand.
		grip+=Vector3(.16*side-.075,.038*side-.075,-.17-.07*side)*transfer
		var tangent:=(Vector3(sin(turn),cos(turn),0.)/_model.scale).normalized()
		var hand:=grip/_model.scale+Vector3.UP*.812
		_reach_handle(".l" if i==0 else ".r",side,hand,tangent,mix)
	# On the two-bone cloak, gather the loose cloth clear of the bench
	# and aft lights. Restore its full span on land and on the fine rig.
	if _mantle>=0:
		var width:=Vector3(.62,.9,1.).lerp(Vector3.ONE,mix)
		_rig.set_bone_pose_scale(_mantle,Vector3.ONE if cape28 else width)
		var fold:=.16 if cape28 else lerpf(.53,.59,mix)
		_rig.set_bone_pose_rotation(_mantle,Quaternion(Vector3.RIGHT,fold+.08*speed+.028*sway))
	if _hem>=0:_rig.set_bone_pose_rotation(_hem,Quaternion(Vector3.RIGHT,.51+.17*speed+.04*sway))
	if cape28:cape28.update(self,dt,speed,riding,sway,mix)
	# Free both hands, retaining item IDs and the original attachments.
	for joint in [_sword,_shield]:
		if joint>=0:_rig.set_bone_pose_scale(joint,Vector3.ONE*.0001)
	if is_instance_valid(_stave_light):_stave_light.light_energy=0.
	var contact=get_node_or_null("Contact")
	if contact:
		contact.visible=riding
		contact.scale=Vector3(1.37,1.,2.05)

# Solve the elbow and the wrist together. In the imported animation the
# hand socket can be nearly perpendicular to the wheel (especially on the
# staff track). Its origin is also 23 mm inside the palm, off the arm axis.
func _reach_handle(tag:String,side:float,target:Vector3,tangent:Vector3,saddle:float):
	var shoulder:=_rig.find_bone("upperarm"+tag)
	var elbow:=_rig.find_bone("lowerarm"+tag)
	var wrist:=_rig.find_bone("wrist"+tag)
	var hand:=_rig.find_bone("hand"+tag)
	var socket:=_rig.find_bone("handslot"+tag)
	if mini(shoulder,mini(elbow,mini(wrist,mini(hand,socket))))<0:return
	var upper:=_rig.get_bone_global_pose(shoulder)
	var root:=upper.origin
	var a:=_rig.get_bone_rest(elbow).origin.length()
	var b:=_rig.get_bone_rest(wrist).origin.length()
	var palm:=_rig.get_bone_rest(hand).origin+_rig.get_bone_rest(socket).origin
	var axis:=side*tangent
	var direction:=root.direction_to(target)
	var hinge:=Vector3(.48*side,-1.,-.12)
	var frame:=Basis.IDENTITY
	var mid:=Vector3.ZERO
	var goal:=target
	# One correction for the change in wrist pitch as the elbow swings out.
	for pass_id in 2:
		# A rein can turn inside the glove. Let the hand follow the
		# forearm on horseback, keeping the rigid wheel tangent aboard.
		if saddle>0.:
			var pivot:=side*tangent
			axis=pivot.slerp(pivot.slide(direction).normalized(),saddle*.58)
		var advance:=direction.slide(axis).normalized()
		frame=Basis(axis,advance,axis.cross(advance))
		goal=target-frame*palm
		var arm:=root.direction_to(goal)
		var d:=clampf(root.distance_to(goal),absf(a-b)+.0001,a+b-.0001)
		var projection:=(a*a+d*d-b*b)/(2.*d)
		mid=root+arm*projection+hinge.slide(arm).normalized()*sqrt(maxf(0.,a*a-projection*projection))
		direction=mid.direction_to(goal)
	var reach:=root.direction_to(mid)
	_set_orientation(shoulder,Basis(Quaternion(upper.basis.y.normalized(),reach))*upper.basis)
	var roll:=axis.slide(direction).normalized()
	_set_orientation(elbow,Basis(roll,direction,roll.cross(direction)))
	_set_orientation(wrist,frame)
	_rig.set_bone_pose_rotation(hand,Quaternion.IDENTITY)
	_rig.set_bone_pose_rotation(socket,_rig.get_bone_rest(socket).basis.get_rotation_quaternion())

func _exit_tree():
	# A defeated or unloaded actor can leave while the hit flash is active.
	# Clear only this rig's transient overlay. Its skin may be used again.
	for part in _parts:
		if is_instance_valid(part) and part.material_overlay!=null and part.material_overlay==_glint:
			part.material_overlay=null
