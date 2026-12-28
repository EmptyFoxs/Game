extends MeshInstance3D
## The sun map covers the full valley. Supplement it at the feet, legs and
## equipment with a pose-driven penumbra on the flat crossing. One small,
## depth-tested receiver per nearby fighter. Never project into the river.
const INK=preload("res://forge34/umbra.gdshader")
var unit
var g
var paint:=ShaderMaterial.new()
var joints:=PackedVector2Array()
var ids:=PackedInt32Array()

func attach(actor,world):
	name="Footfall34"
	unit=actor
	g=world
	actor.add_child(self)
	top_level=true
	visible=false
	cast_shadow=SHADOW_CASTING_SETTING_OFF
	paint.shader=INK
	paint.render_priority=-1
	material_override=paint
	joints.resize(14)
	var surface:=PlaneMesh.new()
	surface.size=Vector2(5.,5.)
	mesh=surface
	# Sample after the controller, while the parent actor is still live.
	process_priority=55

func _process(_delta:float):
	visible=g.sun.shadow_enabled and g.detail_quality()>=2 and g.stage==1 and g.abbey.visible and not unit._seated and not unit.creature and is_instance_valid(unit._rig) and unit._state!="dead"
	if not visible:return
	var p:Vector3=unit.global_position
	if absf(p.x)>3.5 or absf(p.z)>6.5 or unit._legs.size()!=2:
		hide()
		return
	if ids.is_empty():
		ids=PackedInt32Array([unit._legs[0][2],unit._legs[1][2],unit._legs[0][1],unit._legs[1][1],
			unit._hips,unit._chest,unit._head,unit._arm_l,unit._arm_r,unit._wrist_l,unit._wrist_r,
			unit._legs[0][3],unit._legs[1][3]])
	var sun:Vector3=g.sun.global_basis.z
	var ray:=Vector2(-sun.x,-sun.z)/maxf(.58,sun.y)
	position=Vector3(p.x+ray.x*.82,.034,p.z+ray.y*.82)
	var frame:Transform3D=unit._rig.global_transform
	for i in ids.size():
		var point:Vector3=frame*unit._rig.get_bone_global_pose(ids[i]).origin
		joints[i]=Vector2(point.x,point.z)+ray*maxf(0.,point.y-(.104 if i<2 else .025))
	var tip:Vector3=unit.blade_points()[1]
	joints[13]=Vector2(tip.x,tip.z)+ray*maxf(0.,tip.y)
	paint.set_shader_parameter("joint",joints)
	paint.set_shader_parameter("shade",(.78 if g.display16.effective_shadows()==2 else .39)*g.sun.shadow_opacity*clampf(g.sun.light_energy/.76,.27,1.))
