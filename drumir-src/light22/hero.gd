extends RefCounted

const Tailor = preload("res://light22/hero_mesh.gd")
const DETAIL = "CourtMantle"
const PREVIOUS = &"court_finish"
const ORIGINAL = &"court_original"
const Finish = preload("res://light22/hero_finish.gd")
var _patterns := {}
var _bodies := {}

# The model (including this extra surface) is freed by Actor.setup on a job
# change. Keep only immutable meshes here, never references to the old rig.
func apply(g, enabled:bool) -> void:
	var actor = g.hero
	if not is_instance_valid(actor) or actor._parts.is_empty() or actor._job < 0:
		return
	var source:MeshInstance3D = actor._parts[0]
	var parent := source.get_parent()
	var detail:MeshInstance3D = parent.get_node_or_null(DETAIL)
	if not enabled:
		if actor.cape28:actor.cape28.unpin(source)
		if detail:
			actor._parts.erase(detail)
			detail.free()
		_restore(source, actor._garb)
		if source.has_meta(ORIGINAL):
			source.mesh = source.get_meta(ORIGINAL)
			source.remove_meta(ORIGINAL)
		return
	if not detail:
		if actor.cape28:actor.cape28.unpin(source)
		var kind:String = actor._loadout
		if not _patterns.has(kind):
			_patterns[kind] = Tailor.new().cut(source.skin, kind)
		if not _bodies.has(kind):
			_bodies[kind] = Finish.refine(source.mesh)
		source.set_meta(ORIGINAL, source.mesh)
		source.mesh = _bodies[kind]
		if actor.cape28:actor.cape28.pin(source)
		detail = MeshInstance3D.new()
		detail.name = DETAIL
		detail.mesh = _patterns[kind]
		detail.skin = source.skin
		detail.skeleton = source.skeleton
		detail.transform = source.transform
		detail.material_override = actor._metalwork
		detail.material_overlay = source.material_overlay
		parent.add_child(detail)
		actor._parts.append(detail)
		if actor.cape28 and actor._job in [1,2]:detail.hide()
	_finish(source, actor._garb)

# Keep dye, rune emission and equipment colours under the wardrobe's control.
# These StandardMaterial3Ds are private copies from Actor.outfit().
func _finish(source:MeshInstance3D, garb:Dictionary) -> void:
	if source.has_meta(PREVIOUS):
		return
	var previous := {}
	for key in garb:
		var m:StandardMaterial3D = garb[key]
		previous[key] = [m.texture_filter, m.normal_scale, m.metallic_specular]
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		match key:
			"Plate", "Inlay", "Edge":
				m.normal_scale = .31
				m.metallic_specular = .49
			"Mail", "Leather", "Cloth":
				m.normal_scale = .55 if key == "Cloth" else .41
				m.metallic_specular = .29
	source.set_meta(PREVIOUS, previous)

func _restore(source:MeshInstance3D, garb:Dictionary) -> void:
	if not source.has_meta(PREVIOUS):
		return
	var previous:Dictionary = source.get_meta(PREVIOUS)
	for key in previous:
		var m:StandardMaterial3D = garb[key]
		var p:Array = previous[key]
		m.texture_filter = p[0]
		m.normal_scale = p[1]
		m.metallic_specular = p[2]
	source.remove_meta(PREVIOUS)
