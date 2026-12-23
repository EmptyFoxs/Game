extends RefCounted

const Field=preload("res://light22/biome_field.gd")
var layer:Node3D

func apply(g,enabled:bool):
	var target:Node3D
	if enabled and is_instance_valid(g.hero):
		if g.wild.active:target=g.wild.root
		elif is_instance_valid(g.abbey) and g.abbey.visible and not g.locals.active and not g.expedition.active and not g.trail.active and not g.in_city:
			target=g.abbey
	if is_instance_valid(layer):
		if layer.medium==(g.detail_quality()==1) and layer.get_parent()==target and not layer.is_queued_for_deletion():
			layer.update_focus()
			return
		layer.release()
		layer=null
	if not is_instance_valid(target) or target.is_queued_for_deletion():return
	layer=Field.new()
	layer.name="Understory"
	target.add_child(layer)
	layer.start(g)
