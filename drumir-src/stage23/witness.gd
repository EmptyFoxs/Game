extends Node3D

# The speaking characters are scenery. They have no combat targets,
# hitboxes or AI, and leave the encounter with their set.
var hero:Node3D
var surface:ShaderMaterial
var speaker:Node3D
var muzzle:Node3D
var elapsed:=0.
var _last:=Vector3.INF

func _process(delta:float):
	if not is_instance_valid(hero):return
	var here:=hero.global_position
	var d:=here-global_position
	if d.length_squared()>81.0:
		if is_finite(_last.x):
			surface.set_shader_parameter("visitor",Vector3.ONE*100.)
			_last=Vector3.INF
		return
	if here.distance_squared_to(_last)>.0009:
		surface.set_shader_parameter("visitor",here)
		_last=here
	elapsed+=delta
	if speaker and d.length_squared()>.18:
		var face:=atan2(-d.x,-d.z)
		var diff:=angle_difference(speaker.rotation.y,face)
		speaker.rotation.y=rotate_toward(speaker.rotation.y,face,delta*2.2)
		if speaker.has_method("attend"):
			speaker.attend(diff,d.length_squared()<6.25,false,speaker.role)
	if muzzle:
		muzzle.rotation=Vector3(.095*sin(2.6*elapsed),.19*sin(1.42*elapsed),.052*sin(1.9*elapsed))
