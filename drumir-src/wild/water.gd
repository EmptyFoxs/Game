extends RefCounted

const Ship=preload("res://mounts/ship.gd")
const Pier=preload("res://wander28/pier.gd")
const PILES=Pier.ORIGIN+Vector2(Pier.Deck.OFFSET.x,Pier.Deck.OFFSET.z)
var shoals=preload("res://wild/places/shoals34.gd").new()
var life=preload("res://wild/wildlife.gd").new()
var boat:Node3D
var ocean:MeshInstance3D
var wake
var spray
var last_pos:=Vector2.ZERO
var mode:=false
var needs_pose:=false
var style:ShaderMaterial
var vessel
var hull:=-1
var tier:=-1

func build(parent:Node3D):
	shoals.reset()
	mode=false
	hull=-1
	tier=-1
	vessel=null
	boat=null
	wake=null
	spray=null
	ocean=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(155,155)
	ocean.mesh=plane
	ocean.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if style==null:
		style=ShaderMaterial.new()
		style.shader=load("res://wild/ocean.gdshader")
	ocean.material_override=style
	parent.add_child(ocean)
	style.set_shader_parameter("hull_span",Vector2.ZERO)
	style.set_shader_parameter("pier_center",PILES)
	life.create(ocean)

func _launch(g):
	var chosen:int=g.stable.ship
	var upgrade:int=g.stable.levels[3+chosen]
	if is_instance_valid(boat):
		if chosen==hull and upgrade==tier:return
		boat.hide()
		boat.queue_free()
	hull=chosen
	tier=upgrade
	vessel=Ship.new()
	vessel.build(ocean.get_parent(),hull,tier)
	boat=vessel.boat
	wake=preload("res://mounts/trail.gd").new()
	wake.setup(boat,Ship.BEAM[hull],Ship.LENGTH[hull],style.get_shader_parameter("grain"))
	spray=preload("res://mounts/spray.gd").new()
	spray.setup(boat)
	last_pos=g.wild.pos()

func update(g,pos:Vector2,sailing:bool,dt:float):
	needs_pose=false
	shoals.survey(g,pos,sailing)
	ocean.position=Vector3(pos.x,-.08,pos.y)
	if sailing:
		g.hero.position.y=0.
		if not mode:last_pos=pos
	if sailing!=mode or (sailing and hull!=g.stable.ship):
		mode=sailing
		life.sea(mode)
		g.notice_time=0
		if sailing:
			style.set_shader_parameter("hull_span",Vector2(Ship.BEAM[g.stable.ship],Ship.LENGTH[g.stable.ship]))
			g.dismiss()
			g.attack_held=false
			g.buffer=0.
			if g.state not in ["idle","run"]:
				g.state="idle"
				g.phase=0.
				g.cast=false
			g.note(g.stable.ship_name()+"   ·   Высадка у любого берега",2.4)
		else:
			# The landing step began in water mode. Sample the bank once
			# after mode changes, keeping ordinary land motion untouched.
			g.hero.position.y=g.floor_pos(pos).y
			style.set_shader_parameter("hull_span",Vector2.ZERO)
			if is_instance_valid(boat):
				vessel.dock()
				wake.erase()
				spray.reset()
				boat.hide()
			if not g.stable.is_mounted():g.hero.pose(0.,"idle",0.)
			g.note("Суша   ·   Судно у берега",1.3)
	if not sailing:return
	_launch(g)
	boat.visible=true
	var underway:bool=g.state=="run"
	var forward:Vector2=g.xz(-g.hero.transform.basis.z).normalized()
	var distance:=pos.distance_to(last_pos)
	last_pos=pos
	if dt<=0. or distance>maxf(1.,25.*dt):
		distance=0.
		wake.erase()
		spray.reset()
		vessel.dock()
	var speed:=distance/maxf(dt,.001)
	var storm:float=clampf(g.wild.climate._rain+.69*g.wild.climate._snow,0.,1.)
	var motion:Transform3D=vessel.motion(dt,underway,pos,forward,storm,g.wild.travel_time,speed)
	boat.transform=g.hero.transform*motion
	style.set_shader_parameter("to_boat",boat.global_transform.affine_inverse())
	style.set_shader_parameter("thrust",vessel.force)
	var tint=style.get_shader_parameter("sea_light")
	var quality:int=g.detail_quality()
	wake.set_water(g.wild.data,quality,tint)
	spray.set_water(g.wild.data,quality,tint)
	wake.advance(dt,pos,forward,vessel.force,storm,vessel.heel/Ship.BANK[hull])
	spray.advance(g,vessel,dt,pos,distance,forward)
	var s=g.stable
	var frame:=motion.translated_local(Ship.SEAT)
	s.transfer.hold_wheel(frame,vessel.steering,vessel.force)
	# A departure from a saddle is solved once in Stable.tick, after both
	# modes have been classified. Standalone sea updates still pose the helm.
	needs_pose=dt>0. and (s.last_mode in [1,2] or s.transfer.moving()) and pos.distance_to(s.previous)<=maxf(.65,25.*dt)
	if not needs_pose:
		s.transfer.seat=frame
		g.hero.sit(dt,frame,false,vessel.steering,vessel.force)
