extends Node3D

const MODELS := {
	"hero": preload("res://actors/hero.glb"),
	"knight": preload("res://actors/knight.glb"),
	"archer": preload("res://actors/archer.glb"),
	"boss": preload("res://actors/boss.glb")
}
const SCALES := {"hero": 0.91, "knight": 0.97, "archer": 0.90, "boss": 1.37}
const SLASHES := ["1H_Melee_Attack_Slice_Horizontal", "1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Chop"]
const OTHER_CLIPS := {"run": "Running_A", "dodge": "Dodge_Forward", "block": "Block", "hit": "Hit_A", "dead": "Death_A"}

var _kind: String
var _model: Node3D
var _rig: Skeleton3D
var _anim: AnimationPlayer
var _head_id: int
var _cape: MeshInstance3D
var _state := ""
var _elapsed := 0.0
var _progress := 0.0
var _combo := -1
var _time := 0.0
var _clip := ""
var _impact := 0.0
var _head_scale := Vector3.ONE
var _flash := 0.0
var _glint: StandardMaterial3D
var _parts: Array[MeshInstance3D] = []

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
	_head_id = _rig.find_bone("head")
	_head_scale = Vector3.ONE * (0.82 if kind == "boss" else 0.71)
	_anim = _model.find_child("AnimationPlayer", true, false)
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		_parts.append(node)
		if node.name == &"Skeleton_Crossbow":
			node.rotation.y = PI / 2
		if node.name == &"Knight_Cape" or node.name == &"Skeleton_Rogue_Cape":
			_cape = node
			if kind == "hero":
				node.material_override = _dye(Color("#c42233"), 0.11)
				node.scale = Vector3(1.13, 1.1, 1.04)
		if node.name.ends_with("_Eyes"):
			node.material_override = _dye(Color("#ff6f24"), 2.5)
		if node.name == &"1H_Sword":
			_add_inlay(node)
		if node.name == &"Skeleton_Warrior_Helmet":
			_add_crown(node)
	_time = fmod(get_instance_id() * .37, TAU)
	pose(0.0, "idle", 0.0)

func _dye(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func _add_inlay(sword: MeshInstance3D) -> void:
	var crystal := _dye(Color("#44e3ee"), 2.0)
	var gem := PrismMesh.new()
	gem.size = Vector3(.047, .83, .112)
	gem.material = crystal
	var instance := MeshInstance3D.new()
	instance.mesh = gem
	instance.position.y = .78
	sword.add_child(instance)

func _add_crown(helmet: MeshInstance3D) -> void:
	var bronze := _dye(Color("#b87f41"), .10)
	bronze.metallic = .45
	for i in range(-2,3):
		var spike := CylinderMesh.new()
		spike.radial_segments = 5
		spike.rings = 0
		spike.height = .51 - .065 * abs(i)
		spike.top_radius = .006
		spike.bottom_radius = .117
		spike.material = bronze
		var point := MeshInstance3D.new()
		point.mesh = spike
		point.position = Vector3(.232*i, 1.131 - .05*abs(i), .27-.037*i*i)
		point.rotation.z = -.142*i
		helmet.add_child(point)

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
	_rig.set_bone_pose_scale(_head_id, _head_scale)
	if _cape:
		var lift := .34 if state == "run" else .08
		_cape.rotation.x = lerpf(_cape.rotation.x, lift + .052*sin(_time*7.5), minf(1.0, delta*16.0))
		_cape.rotation.z = .038*sin(_time*5.5)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash-delta)
		_glint.albedo_color = Color(1.0, .68, .36, _flash*4.0)
		for part in _parts:
			part.material_overlay = _glint if _flash > 0.0 else null
