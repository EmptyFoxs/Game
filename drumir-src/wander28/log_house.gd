extends RefCounted

# Domna's workshop. Geometry survives streaming, but the cutaway belongs to
# this copy of the house. The sign changes before the craftspeople come home.
const Shape=preload("res://wander28/log_house_form.gd")
const Trade=preload("res://wander28/log_trade.gd")
const Finish=preload("res://wander28/log_house_finish.gdshader")
const FAR=Vector3(999.,999.,999.)
const SWEEP_SECONDS:=.39
static var _sets:={}
var _surface:ShaderMaterial
var _cover:ShaderMaterial
var _room:MeshInstance3D
var _hood:MeshInstance3D
var _sign:MeshInstance3D
var _trade:MeshInstance3D
var _token:MeshInstance3D
var _quality:=-1
var _ending:=0
var _focus:=FAR
var _phase:=0.
var _pull:=0.
var _position:=0.
var _new_cell:=true
var opening:=0.
var craft:=0

static func make_finish()->ShaderMaterial:
	var finish:=ShaderMaterial.new()
	finish.shader=Finish
	finish.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
	finish.set_shader_parameter("grain",preload("res://abbey/wild/weathered_planks_nor_gl.webp"))
	finish.set_shader_parameter("stone",preload("res://abbey/stone/mossy_rock_diff.webp"))
	return finish

func build(parent:Node3D,quality:int):
	for part in [_room,_hood,_sign,_trade,_token]:
		if is_instance_valid(part):part.queue_free()
	_new_cell=true
	_ending=0
	craft=0
	_position=0.
	opening=0.
	_surface=make_finish()
	_surface.set_shader_parameter("focus",_focus)
	_surface.set_shader_parameter("drive",Vector2(_phase,_pull))
	_cover=_surface.duplicate()
	_cover.set_shader_parameter("shell",true)
	_room=MeshInstance3D.new()
	_room.name="Workshop28"
	_hood=MeshInstance3D.new()
	_hood.name="BlueShutter28"
	_sign=MeshInstance3D.new()
	_sign.name="WeatherSign28"
	_trade=MeshInstance3D.new()
	_trade.name="Craft28"
	_token=MeshInstance3D.new()
	_token.name="FourthPlace28"
	_token.hide()
	for part:MeshInstance3D in [_room,_hood,_sign,_trade,_token]:
		part.material_override=_cover if part==_hood or part==_sign else _surface
		part.visibility_range_end=44.
		parent.add_child(part)
	_quality=-1
	set_quality(quality)

func _dress():
	var shapes:Array=_sets[_quality>=2]
	if not shapes[4+craft]:shapes[4+craft]=Trade.new().trade(craft,_quality>=2)
	_trade.mesh=shapes[4+craft]
	_sign.visible=_ending!=0 and _hood.visible
	if _ending==0:
		_sign.mesh=null
		return
	if not shapes[_ending+1]:
		shapes[_ending+1]=Shape.new().signal_mesh(_ending)
	_sign.mesh=shapes[_ending+1]

static var _keepsakes:={}
static func keepsake(job:int)->ArrayMesh:
	if not _keepsakes.has(job):_keepsakes[job]=Trade.new().token(job)
	return _keepsakes[job]

func display_token(show:bool):
	if not is_instance_valid(_token):return
	_token.visible=show and craft!=0
	if _token.visible and _token.mesh!=keepsake(craft):_token.mesh=keepsake(craft)

func set_quality(quality:int):
	if _quality==quality or not is_instance_valid(_room):return
	var fine:=quality>=2
	if not _sets.has(fine):
		_sets[fine]=[Shape.new().room(fine),Shape.new().roof(fine),null,null,null,null,null]
	_room.mesh=_sets[fine][0]
	_hood.mesh=_sets[fine][1]
	_quality=quality
	_surface.set_shader_parameter("detailed",fine)
	_cover.set_shader_parameter("detailed",fine)
	_dress()

func set_focus(world_pos:Vector3):
	if _focus==world_pos:return
	_focus=world_pos
	if _surface:
		_surface.set_shader_parameter("focus",world_pos)
		_cover.set_shader_parameter("focus",world_pos)

func tick(dt:float,cut:bool,running:bool,ending:int,back_home:=false):
	if not is_instance_valid(_room) or _room.is_queued_for_deletion():return
	var mark:=clampi(ending,0,2)
	var job:=mark if back_home else 0
	if mark!=_ending or craft!=job:
		_ending=mark
		craft=job
		_dress()
	# New cells start on the right side of the threshold, including a load
	# indoors. Reverse from the current cut instead of restarting the effect.
	var target:=1. if cut else 0.
	if _new_cell or _position!=target:
		_position=target if _new_cell else move_toward(_position,target,dt/SWEEP_SECONDS)
		_new_cell=false
		opening=smoothstep(0.,1.,_position)
		_hood.visible=opening<1.
		_sign.visible=_ending!=0 and _hood.visible
		_cover.set_shader_parameter("opening",opening)
		_surface.set_shader_parameter("opening",opening)
	if dt>0. and (running or _pull>0.):
		_pull=move_toward(_pull,1. if running else 0.,dt*2.35)
		_phase=fposmod(_phase+dt*_pull*1.93,TAU)
		var drive:=Vector2(_phase,_pull)
		_surface.set_shader_parameter("drive",drive)
		_cover.set_shader_parameter("drive",drive)
