extends RefCounted

# Domna's workshop. Streaming cells own the nodes. Reuse geometry between
# visits but not the cutaway, signal or state of the drive.
const Shape=preload("res://wander28/log_house_form.gd")
const Finish=preload("res://wander28/log_house_finish.gdshader")
const FAR=Vector3(999.,999.,999.)
static var _sets:={}
var _surface:ShaderMaterial
var _room:MeshInstance3D
var _hood:MeshInstance3D
var _sign:MeshInstance3D
var _quality:=-1
var _ending:=0
var _focus:=FAR
var _phase:=0.
var _pull:=0.

func build(parent:Node3D,quality:int):
	for part in [_room,_hood,_sign]:
		if is_instance_valid(part):part.queue_free()
	_surface=ShaderMaterial.new()
	_surface.shader=Finish
	_surface.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
	_surface.set_shader_parameter("grain",preload("res://abbey/wild/weathered_planks_nor_gl.webp"))
	_surface.set_shader_parameter("stone",preload("res://abbey/stone/mossy_rock_diff.webp"))
	_surface.set_shader_parameter("focus",_focus)
	_surface.set_shader_parameter("drive",Vector2(_phase,_pull))
	_room=MeshInstance3D.new()
	_room.name="Workshop28"
	_hood=MeshInstance3D.new()
	_hood.name="BlueShutter28"
	_sign=MeshInstance3D.new()
	_sign.name="WeatherSign28"
	for part:MeshInstance3D in [_room,_hood,_sign]:
		part.material_override=_surface
		part.visibility_range_end=44.
		parent.add_child(part)
	_quality=-1
	set_quality(quality)

func _signal():
	_sign.visible=_ending!=0 and _hood.visible
	if _ending==0:return
	var shapes:Array=_sets[_quality>=2]
	if not shapes[_ending+1]:
		shapes[_ending+1]=Shape.new().signal_mesh(_ending)
	_sign.mesh=shapes[_ending+1]

func set_quality(quality:int):
	if _quality==quality or not is_instance_valid(_room):return
	var fine:=quality>=2
	if not _sets.has(fine):
		_sets[fine]=[Shape.new().room(fine),Shape.new().roof(fine),null,null]
	_room.mesh=_sets[fine][0]
	_hood.mesh=_sets[fine][1]
	_quality=quality
	_surface.set_shader_parameter("detailed",fine)
	_signal()

func set_focus(world_pos:Vector3):
	if _focus==world_pos:return
	_focus=world_pos
	if _surface:_surface.set_shader_parameter("focus",world_pos)

func tick(dt:float,cut:bool,running:bool,ending:int):
	if not is_instance_valid(_room) or _room.is_queued_for_deletion():return
	if cut==_hood.visible or ending!=_ending:
		_hood.visible=not cut
		_ending=clampi(ending,0,2)
		_signal()
	if dt>0. and (running or _pull>0.):
		_pull=move_toward(_pull,1. if running else 0.,dt*2.35)
		_phase=fposmod(_phase+dt*_pull*1.93,TAU)
		_surface.set_shader_parameter("drive",Vector2(_phase,_pull))
