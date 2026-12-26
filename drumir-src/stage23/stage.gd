extends RefCounted

const SetBuilder=preload("res://imprint24/props.gd")
const Cast=preload("res://stage23/witness.gd")
const Miner=preload("res://stage23/miner.gd")
const Resident=preload("res://folk/npc.gd")
const ROLES=["mason","merchant","smith","guard","priest","gravekeeper","mason","citizen","guard","herald","courier","guard","merchant","mason","priest","guard"]
const WALKERS={"citizen":0,"courier":1,"mason":2}
const YAW=.56
var _set:Cast
var _beam:MeshInstance3D
var _pans:Array[MeshInstance3D]=[]
var _hammer:MeshInstance3D
var _motion:Tween
var _library:Dictionary={}
var _focus:=Vector3.ZERO
var _chapter:=-1
var _surface:ShaderMaterial

func clear():
	if _motion and _motion.is_valid():_motion.kill()
	if is_instance_valid(_set):
		_set.hide()
		_set.queue_free()
	_set=null
	_motion=null
	_hammer=null
	_beam=null
	_pans.clear()

func _add(parent:Node3D,key:String,offset:=Vector3.ZERO)->MeshInstance3D:
	if not _library.has(key):
		var art:=SetBuilder.new()
		art.rng.seed=key.hash()
		art.build(key)
		_library[key]=art.finish()
	var node:=MeshInstance3D.new()
	node.mesh=_library[key]
	node.position=offset
	node.material_override=_surface
	node.name=key
	parent.add_child(node)
	return node

func _miner(at:Vector3,yaw:float)->Node3D:
	var actor:=Node3D.new()
	var sculpt:=Miner.new()
	actor.position=at
	actor.rotation.y=yaw
	_set.add_child(actor)
	sculpt.part(actor,"ChalkMiner",sculpt.body)
	_set.muzzle=sculpt.part(actor,"ChalkFace",sculpt.head)
	_set.muzzle.position=Vector3(0,1.27,-.19)
	return actor

func attach(g,t):
	clear()
	var i:int=t.index
	if i<0 or i>=ROLES.size() or not is_instance_valid(t.realm):return
	if _chapter!=i:
		_library.clear()
		_chapter=i
	if not _surface:
		_surface=ShaderMaterial.new()
		_surface.shader=preload("res://stage23/stage.gdshader")
		_surface.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
		_surface.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
		_surface.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	_surface.set_shader_parameter("visitor",Vector3.ONE*100.)
	_set=Cast.new()
	_set.name="ChapterStage"
	_set.process_mode=Node.PROCESS_MODE_ALWAYS
	t.realm.add_child(_set)
	_set.position=g.floor_pos(t.destination)
	_set.hero=g.hero
	_set.surface=_surface
	var back:Vector3=_set.position.direction_to(g.floor_pos(t.base))
	var right:=Vector3(cos(YAW),0,-sin(YAW))
	var away:=Vector3(sin(YAW),0,cos(YAW))
	var side:float=-1. if back.dot(right)>.0 else 1.
	var scene:=Node3D.new()
	_set.add_child(scene)
	scene.rotation.y=YAW
	var action:bool=t.kind in ["weigh","knock"]
	var meet:bool=t.kind=="meet"
	scene.position=right*side*(1.19 if action else 2.17)-away*(.86 if action else 1.49)
	if not meet and not action:scene.position+=side*right*.81
	_focus=scene.global_position+Vector3.UP*1.2+away*.38
	if i==1:
		var pipes:bool=t.kind=="knock" or (not action and t.choice(0)==1)
		if pipes:
			_add(scene,"drain")
			_hammer=_add(scene,"hammer",Vector3(.71,.85,.45))
		else:
			_add(scene,"wagon")
			_beam=_add(scene,"beam",Vector3(0,2.02,.65))
			for s in [-1.,1.]:
				_pans.append(_add(scene,"goods" if s<0 else "weights",Vector3(s*.91,2.02,.65)))
			update_weight(9 if meet else 6)
	else:
		_add(scene,"set"+str(i))
	if meet or action:
		var seal:=_add(_set,"seal")
		seal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if meet:
		var yaw:=atan2(-back.x,-back.z)
		var actor:=Resident.new()
		_set.add_child(actor)
		var role:String=ROLES[i]
		if WALKERS.has(role):
			# Reuse the town's rig without advancing the town's cast list.
			var saved:=Resident._resident
			Resident._resident=WALKERS[role]
			actor.setup("citizen")
			Resident._resident=saved
		else:
			actor.setup(role)
		actor.rotation.y=yaw
		_set.speaker=actor
		if i in [0,5]:
			_miner(right*side*1.18-away*.12,YAW+PI+side*.55)
		if i==0:
			var tether:=_add(_set,"tether")
			tether.rotation.y=YAW
			tether.scale.x=side
	# Debris along the approach is just a single, ground-level surface.
	var length:float=_set.position.distance_to(g.floor_pos(t.base))
	if length>7.:
		var trail:=_add(_set,"rails" if i in [0,6,7] else ("rut" if i in [1,2,3] else "tracks"))
		trail.rotation.y=atan2(back.x,back.z)
		trail.scale.z=length/30.
		trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func update_weight(total:int):
	if not is_instance_valid(_beam):return
	if _motion and _motion.is_valid():_motion.kill()
	var tilt:=clampf((9.-total)*.076,-.32,.32)
	_motion=_beam.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_motion.tween_method(_balance,_beam.rotation.z,tilt,.32)

func _balance(angle:float):
	if not is_instance_valid(_beam):return
	_beam.rotation.z=angle
	for k in 2:
		var span:float=-.91 if k==0 else .91
		_pans[k].position=Vector3(span*cos(angle),2.02+span*sin(angle),.65)

func knock(long_hit:bool):
	if not is_instance_valid(_hammer):return
	if _motion and _motion.is_valid():_motion.kill()
	_motion=_hammer.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_motion.tween_property(_hammer,"rotation:x",-.39,.055)
	_motion.tween_interval(.23 if long_hit else .03)
	_motion.tween_property(_hammer,"rotation:x",.18,.19).set_trans(Tween.TRANS_SINE)

func focus()->Vector3:
	return _focus
