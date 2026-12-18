extends Node3D

const MODELS := {
	"hero": preload("res://actors/hero.glb"),
	"knight": preload("res://actors/knight.glb"),
	"archer": preload("res://actors/archer.glb"),
	"boss": preload("res://actors/boss.glb")
}
const SCALES := {"hero": 1.0, "knight": 0.985, "archer": 0.965, "boss": 1.36}
const SLASHES := ["1H_Melee_Attack_Slice_Horizontal", "1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Chop"]
const OTHER_CLIPS := {"run": "Running_A", "dodge": "Dodge_Forward", "block": "Block", "hit": "Hit_A", "dead": "Death_A"}
const STATURE := [Vector3.ONE, Vector3(.94,1.075,.97), Vector3(1.11,.813,1.07)]
const CLOTH := [Color("b51e30"), Color("2866b4"), Color("17805c")]
const PLATE := [Color("a6afb6"), Color("51496c"), Color("947864")]
const TRIM := [Color("e9ad51"), Color("a2bde5"), Color("f3dba6")]
const EDGE := [Color("e0dbc7"), Color("afa6d6"), Color("ffead6")]
const RUNES := [Color("ffb952"), Color("80ecff"), Color("ffd6bc")]
const SHIELD_SIZE := [1.13, .91, .76]
const SWORD_SHAPE := [Vector3.ONE, Vector3(.9,.96,1.0), Vector3(.66,1.13,.86)]

var _kind: String
var _model: Node3D
var _rig: Skeleton3D
var _anim: AnimationPlayer
var _mantle: int
var _hem: int
var _lift := 0.0
var _state := ""
var _elapsed := 0.0
var _progress := 0.0
var _combo := -1
var _time := 0.0
var _clip := ""
var _impact := 0.0
var _flash := 0.0
var _glint: StandardMaterial3D
var _parts: Array[MeshInstance3D] = []
var _garb := {}
var _blade_light: ShaderMaterial
var _rune: StandardMaterial3D
var _job := -1
var _head := -1
var _sword := -1
var _shield := -1
var _helmet_shape := Vector3.ONE

func setup(kind: String) -> void:
	_kind = kind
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
	_anim = _model.find_child("AnimationPlayer", true, false)
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		_parts.append(node)
	_time = fmod(get_instance_id() * .37, TAU)
	pose(0.0, "idle", 0.0)

# The GLB shares its textures and materials across all instances. Duplicate
# only the five materials that can change, once per playable avatar.
func outfit(race:int, job:int, dye:int) -> void:
	if _kind != "hero" or not _rig:
		return
	if _garb.is_empty():
		_head = _rig.find_bone("head")
		_sword = _rig.find_bone("weapon")
		_shield = _rig.find_bone("handslot.l")
		for part in _parts:
			for i in part.mesh.get_surface_count():
				var key:String = part.mesh.surface_get_name(i)
				if key not in ["Cloth","Plate","Inlay","Edge","Rune"]:
					continue
				if not _garb.has(key):
					_garb[key] = part.mesh.surface_get_material(i).duplicate()
				part.set_surface_override_material(i, _garb[key])
		_rune = _garb["Rune"]
		_blade_light = ShaderMaterial.new()
		_blade_light.shader = preload("res://actors/blade_light.gdshader")
	race = clampi(race,0,STATURE.size()-1)
	_job = clampi(job,0,PLATE.size()-1)
	_model.scale = STATURE[race]
	# Compensate the helmet for the shorter torso so it stays round in close-up.
	_helmet_shape = Vector3.ONE / _model.scale
	_garb["Cloth"].albedo_color = CLOTH[clampi(dye,0,CLOTH.size()-1)]
	_garb["Plate"].albedo_color = PLATE[_job]
	_garb["Inlay"].albedo_color = TRIM[_job]
	_garb["Edge"].albedo_color = EDGE[_job]
	_rune.albedo_color = RUNES[_job]
	_rune.emission = RUNES[_job]
	_rune.emission_energy_multiplier = 3.0 if _job == 1 else .68
	_rune.next_pass = _blade_light if _job == 1 else null
	_fit_equipment()

func _fit_equipment() -> void:
	var size:float = SHIELD_SIZE[_job]
	_rig.set_bone_pose_scale(_head, _helmet_shape)
	_rig.set_bone_pose_scale(_sword, SWORD_SHAPE[_job])
	_rig.set_bone_pose_scale(_shield, Vector3(size,size,1))

func _select_clip(state: String) -> String:
	if state == "idle":
		if _kind == "hero":
			return "Idle"
		return "2H_Melee_Idle" if _kind == "boss" else "Idle_Combat"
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
			_combo = (_combo + 1) % 3
			_impact = [.237, .391, .582][_combo]
			return SLASHES[_combo]
		_:
			_impact = .237
			return SLASHES[0]

func pose(delta: float, state: String, progress: float) -> void:
	if not _anim:
		return
	_time += delta
	progress = clampf(progress, 0.0, 1.0)
	if _state != state or (state == "attack" and progress + .25 < _progress):
		_state = state
		_clip = _select_clip(state)
		_elapsed = 0.0
		if state == "hit":
			_flash = .13
		_anim.play(_clip, .075 if state in ["run","idle"] else .028)
	_progress = progress
	_elapsed += delta
	var duration := _anim.current_animation_length
	var phase := progress
	match state:
		"run":
			phase = fmod(_elapsed * 1.15 / duration, 1.0)
		"idle":
			phase = fmod(_time / duration, 1.0)
		"attack":
			# Align the visual apex of each motion with the simulation's damage frame.
			var contact := .43 if _kind == "hero" else .66
			if progress < contact:
				phase = _impact * progress / contact
			else:
				phase = lerpf(_impact, 1.0, (progress-contact)/(1.0-contact))
		"block":
			phase = clampf(progress*3.0, 0.0, .72)
	var at := clampf(phase, 0.0, .9999)*duration
	var step := minf(delta, at)
	_anim.seek(at-step, false)
	_anim.advance(step)
	if _job >= 0:
		_fit_equipment()
		if _job == 1:
			_rune.emission_energy_multiplier = 2.8 + .6 * sin(_time*3.0) + (sin(phase*PI)*2.2 if state == "attack" else 0.0)
	if _kind != "knight":
		var target := .31 if state == "run" else .015
		if state == "dodge":
			target = .56 * sin(progress * PI)
		_lift = lerpf(_lift, target, 1.0 - exp(-delta * 9.0))
		var wave := .024 * sin(_time * 4.33) if state != "dead" else 0.0
		_rig.set_bone_pose_rotation(_mantle, Quaternion(Vector3.RIGHT, _lift * .29 + wave))
		_rig.set_bone_pose_rotation(_hem, Quaternion(Vector3.RIGHT, _lift + wave * 2.0))
	if _flash > 0.0:
		_flash = maxf(0.0, _flash-delta)
		_glint.albedo_color = Color(1.0, .68, .36, _flash*4.0)
		for part in _parts:
			part.material_overlay = _glint if _flash > 0.0 else null
