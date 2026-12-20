extends Node3D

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
var _legs: Array[PackedInt32Array] = []
var _thigh: float
var _shin: float
var _last_pos := Vector3.ZERO
var _stride_phase := .87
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
var _helmet_shape := Vector3.ONE
var _seated := false
var _regular_model := Transform3D.IDENTITY

func change_species(species:String, boss:bool):
	# A creature replaces the humanoid rig, retaining its world transform,
	# encounter ID, contact shadow and the shared combat query API.
	if _model:
		_model.free()
		_model=null
		_anim=null
		_rig=null
		_parts.clear()
	if is_instance_valid(creature):creature.free()
	creature=preload("res://hunt/beast.gd").new()
	add_child(creature)
	creature.setup(species,boss,_glint)
	var shadow=get_node_or_null("Contact")
	if shadow:shadow.scale*=1.17 if species=="marsh" else 1.08

func setup(kind: String) -> void:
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
	_time = fmod(get_instance_id() * .37, TAU)
	if kind == "mage":
		_stave_light = OmniLight3D.new()
		_stave_light.light_color = Color("6cdbea")
		_stave_light.omni_range = 1.65
		_stave_light.light_energy = .27
		_model.add_child(_stave_light)
	pose(0.0, "idle", 0.0)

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
		_garb["Portrait"].albedo_color = [Color("fff5ed"),Color("f6f7ff"),Color("ffddce")][race]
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
	_fit_equipment()

func _fit_equipment() -> void:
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
	if state == "idle":
		if _kind in ["hero","hermit"]:
			return "Idle"
		return "2H_Melee_Idle" if _kind == "boss" else "Idle_Combat"
	if _kind != "hero" and state == "run" and _walking and _anim.has_animation("Walking_A"):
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
	var strafe := _kind == "hero" and state in ["attack","block"]
	var was_moving := _taking_step
	_taking_step = false
	if state != "run" and not strafe:
		return state
	motion.y = 0.0
	var distance := motion.length()
	if delta <= 0.0 or distance < delta * .075 or distance > maxf(.65, delta * 10.0):
		return state if strafe else "idle"
	_taking_step = true
	var speed := distance / (delta * _model.scale.z)
	_walking = speed < (2.23 if _walking else 1.9)
	var stride := clampf(.55 + speed * .484, 1.16, 3.58)
	if not was_moving:
		_stride_phase = .87
		_stride = stride
	else:
		_stride = lerpf(_stride, stride, 1.0 - exp(-delta * 15.0))
	_locomotion = (_model.basis.inverse() * (basis.inverse() * motion)).normalized()
	var next := _stride_phase + distance / (_stride * _model.scale.z)
	stepped = floori(next * 2.0) != floori(_stride_phase * 2.0)
	_stride_phase = fposmod(next, 1.0)
	return state

# Solve a two-link leg in the sagittal plane. During stance the ankle travels
# backwards by precisely the distance travelled by the body. During recovery
# a Hermite curve matches that velocity at both ends while the heel lifts.
func _plant_leg(leg: PackedInt32Array, phase: float, pelvis: Transform3D, sprint: float) -> void:
	var stance := .64 / _stride
	var swing := clampf((phase - stance) / (1.0 - stance), 0.0, 1.0)
	var forward := .32 - phase * _stride
	if phase > stance:
		forward = lerpf(-.32, .32, smoothstep(0.0, 1.0, swing))
		forward -= (_stride - .64) * swing * (1.0-swing) * (1.0-2.0*swing)
	var arc := sin(PI * swing)
	var lift := arc * arc * lerpf(.105, .345, sprint) * (1.0 + .4 * cos(PI * swing))
	var roll := arc * (.26 + .52 * cos(PI * swing)) * lerpf(.42, 1.0, sprint)
	var hip := pelvis * _rig.get_bone_pose_position(leg[0])
	var ankle := Vector3(_rig.get_bone_rest(leg[0]).origin.x, .119 + lift, 0.0) + _locomotion * forward
	if _kind == "hero":
		# A wider lateral step for strafing, with each foot staying on
		# its own side of the centre line.
		var side := signf(_rig.get_bone_rest(leg[0]).origin.x)
		ankle.x = side * clampf(side * ankle.x, .048, .36)
		ankle.z += pelvis.origin.z
	else:
		ankle.x = clampf(ankle.x, hip.x - .08, hip.x + .08)
	var reach := ankle - hip
	var d := clampf(reach.length(), .05, _thigh + _shin - .001)
	var bend := acos(clampf((_thigh*_thigh + d*d - _shin*_shin) / (2.0*_thigh*d), -1.0, 1.0))
	var knee := acos(clampf((d*d - _thigh*_thigh - _shin*_shin) / (2.0*_thigh*_shin), -1.0, 1.0))
	var lean := Quaternion(Vector3.FORWARD, atan2(-reach.x, -reach.y))
	var thigh := lean * Quaternion(Vector3.RIGHT, PI - atan2(reach.z, Vector2(reach.y,reach.x).length()) - bend)
	var shin := Quaternion(Vector3.RIGHT, knee)
	var sole := Quaternion(Vector3.RIGHT, 2.374 + roll)
	_blend_joint(leg[0], pelvis.basis.get_rotation_quaternion().inverse() * thigh)
	_blend_joint(leg[1], shin)
	_blend_joint(leg[2], (thigh * shin).inverse() * sole)
	_blend_joint(leg[3], _rig.get_bone_rest(leg[3]).basis.get_rotation_quaternion())

func _blend_joint(joint: int, target: Quaternion) -> void:
	_rig.set_bone_pose_rotation(joint, _rig.get_bone_pose_rotation(joint).slerp(target, _gait_weight))

func _ground_feet(delta: float, moving: bool) -> void:
	var gait := 1.0 if moving else 0.0
	if _kind == "hero" and _state == "attack":
		# Retain the leading leg's authored lunge through contact.
		gait *= 1.0 - .79 * smoothstep(.1,.32,_progress) * (1.0 - smoothstep(.62,.85,_progress))
	_gait_weight = move_toward(_gait_weight, gait, delta * 12.5)
	if _gait_weight <= 0.0:
		return
	var sprint := smoothstep(1.16, 3.15, _stride)
	var bob := cos(TAU * 2.0 * (_stride_phase - .16))
	var pelvis := _rig.get_bone_pose_position(_hips)
	var height := lerpf(.79 + .017 * bob, .788 - .049 * bob, sprint)
	if _kind != "hero" or _state not in ["attack", "block"]:
		pelvis.y = lerpf(pelvis.y, height - _rig.get_bone_pose_position(_root).y, _gait_weight)
		_rig.set_bone_pose_position(_hips, pelvis)
	# Keep a clear line of sight over the shield. The source sprint curves
	# tilt the chest forwards by 30 degrees, even when only jogging.
	if _kind == "hero" and _state == "run":
		var back := _rig.get_bone_pose_rotation(_spine)
		var tilt := maxf(0.0, back.get_euler().x - .08)
		_rig.set_bone_pose_rotation(_spine, back * Quaternion(Vector3.RIGHT, -tilt * _gait_weight))
	var frame := _rig.get_bone_global_pose(_hips)
	_plant_leg(_legs[0], _stride_phase, frame, sprint)
	_plant_leg(_legs[1], fposmod(_stride_phase + .5, 1.0), frame, sprint)

func react_to_hit(heavy := false) -> void:
	if creature:
		creature.impact()
		return
	_flash = .115
	_recoil = .24
	_strength = .22 if heavy else .13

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
			var lean := Quaternion(Vector3.RIGHT, -kick) * Quaternion(Vector3.UP, kick * .45)
			_rig.set_bone_pose_rotation(_chest, _rig.get_bone_pose_rotation(_chest) * lean)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		_glint.albedo_color = Color(1.0, .65, .35, _flash * 3.4)
		for part in _parts:
			part.material_overlay = _glint if _flash > 0.0 else null

func _dismount() -> void:
	_seated=false
	_model.transform=_regular_model
	var shadow=get_node_or_null("Contact")
	if shadow:
		shadow.visible=true
		shadow.scale=Vector3.ONE

func pose(delta: float, state: String, progress: float, chain: int = -1, is_magic: bool = false) -> void:
	if _seated:_dismount()
	_animate(delta,state,progress,chain,is_magic)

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
		if state == "hit":
			react_to_hit()
		var blend := .085 if state in ["run","idle"] else .028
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
	if _kind == "boss" and state == "attack":
		_steady_axe(phase)
	_react(delta, state)
	if _seated:return
	if _job >= 0:
		_fit_equipment()
		if _job == 1:
			var charge := 0.0
			if state == "attack" and is_magic:
				charge = smoothstep(.12, .55, progress) * (1.0 - smoothstep(.55, .74, progress))
			_stave_light.global_position = cast_origin()
			_stave_light.light_energy = .22 + charge * 1.45
			_rune.emission_energy_multiplier = .54 + .10 * sin(_time * 2.8) + 3.2 * charge
	if _mantle >= 0 and _hem >= 0 and _kind != "knight":
		var target := .018 + _gait_weight * (.035 + .062 * _stride)
		if state == "dodge":
			target = .61 * sin(progress * PI)
		_lift = lerpf(_lift, target, 1.0 - exp(-delta * 9.0))
		var wave := .019 * sin(_time * 4.33) if state != "dead" else 0.0
		_rig.set_bone_pose_rotation(_mantle, Quaternion(Vector3.RIGHT, _lift * .29 + wave))
		_rig.set_bone_pose_rotation(_hem, Quaternion(Vector3.RIGHT, _lift + wave * 2.0))

# Seat axes match the actor's collider: -Z is forward. Transforming the
# skinned body, rather than its collider, keeps movement and range on land.
func sit(dt:float,seat:Transform3D,riding:bool,sway:float=0.,speed:float=0.) -> void:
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
	_animate(dt,"idle",0.,-1,false)
	stepped=false
	var tall:float=_regular_model.basis.get_scale().y
	_rig.set_bone_pose_scale(_head,_helmet_shape)
	_model.transform=seat*Transform3D(_regular_model.basis,Vector3(0,-.812*tall,0))
	_rig.set_bone_pose_position(_root,Vector3.ZERO)
	_rig.set_bone_pose_rotation(_root,Quaternion.IDENTITY)
	_rig.set_bone_pose_position(_hips,Vector3(0,.812,0))
	_rig.set_bone_pose_rotation(_hips,Quaternion.IDENTITY)
	_rig.set_bone_pose_rotation(_spine,Quaternion(Vector3.RIGHT,(.18 if riding else .1)+.018*sway))
	_rig.set_bone_pose_rotation(_chest,Quaternion(Vector3.UP,sway*.035))
	_rig.set_bone_pose_rotation(_head,Quaternion(Vector3.RIGHT,-.09)*Quaternion(Vector3.UP,sin(_time*1.2)*.08))
	var align:=Quaternion(Vector3.RIGHT,PI)
	for i in 2:
		var side:=1. if i==0 else -1.
		var leg:=_legs[i]
		var thigh:=Vector3(.269*side,-.206,.29) if riding else Vector3(.075*side,-.035,.436)
		var lower:=Vector3(.062*side,-.37,-.185) if riding else Vector3(.028*side,-.415,.08)
		var q:=Quaternion(Vector3.DOWN,thigh.normalized())*align
		var shin:=Quaternion(Vector3.DOWN,lower.normalized())*align
		_rig.set_bone_pose_rotation(leg[0],q)
		_rig.set_bone_pose_rotation(leg[1],q.inverse()*shin)
		_rig.set_bone_pose_rotation(leg[2],shin.inverse()*Quaternion(Vector3.UP,.14*side)*Quaternion(Vector3.RIGHT,2.38))
		_rig.set_bone_pose_rotation(leg[3],_rig.get_bone_rest(leg[3]).basis.get_rotation_quaternion())
		var grip:=Vector3(.15*side,.31,.52) if riding else Vector3(.208*side*cos(.28*sway),.325-.208*side*sin(.28*sway),.51)
		var hand:=grip/_model.scale+Vector3.UP*.812
		_reach_handle(".l" if i==0 else ".r",side,hand)
	if _mantle>=0:_rig.set_bone_pose_rotation(_mantle,Quaternion(Vector3.RIGHT,.16+.08*speed+.028*sway))
	if _hem>=0:_rig.set_bone_pose_rotation(_hem,Quaternion(Vector3.RIGHT,.23+.275*speed+.05*sway))
	# Free both hands, retaining item IDs and the original attachments.
	for joint in [_sword,_shield]:
		if joint>=0:_rig.set_bone_pose_scale(joint,Vector3.ONE*.0001)
	if is_instance_valid(_stave_light):_stave_light.light_energy=0.
	var contact=get_node_or_null("Contact")
	if contact:
		contact.visible=riding
		contact.scale=Vector3(1.37,1.,2.05)

func _reach_handle(tag:String,side:float,target:Vector3):
	var shoulder:=_rig.find_bone("upperarm"+tag)
	var elbow:=_rig.find_bone("lowerarm"+tag)
	if shoulder<0 or elbow<0:return
	var upper:=_rig.get_bone_global_pose(shoulder)
	var fore:=_rig.get_bone_global_pose(elbow)
	var a:=.307
	var b:=.352
	var arm:=upper.origin.direction_to(target)
	var d:=clampf(upper.origin.distance_to(target),.12,a+b-.001)
	var projection:=(a*a+d*d-b*b)/(2.*d)
	var pole:=Vector3(side*.48,-1.,-.12).slide(arm).normalized()
	var mid:=upper.origin+arm*projection+pole*sqrt(maxf(0.,a*a-projection*projection))
	_set_orientation(shoulder,Basis(Quaternion(upper.basis.y.normalized(),upper.origin.direction_to(mid)))*upper.basis)
	_set_orientation(elbow,Basis(Quaternion(fore.basis.y.normalized(),mid.direction_to(target)))*fore.basis)
