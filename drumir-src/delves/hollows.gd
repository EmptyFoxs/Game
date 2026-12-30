extends RefCounted

# A detached floor owns its complete geometry. No path, height or prop comes
# from the outside biome. Free the parent to release a whole loaded level.
const Plan=preload("res://delves/strata.gd")
const Mason=preload("res://delves/mason.gd")
const Landmarks=preload("res://delves/landmarks.gd")
const Surface=preload("res://delves/slate.gdshader")
const Brick=preload("res://abbey/stone/castle_brick_01_diff.webp")
const Stone=preload("res://abbey/stone/mossy_rock_diff.webp")
const Grain=preload("res://abbey/stone/rock_tile_floor_diff.webp")
const Tile=preload("res://abbey/stone/monastery_stone_floor_diff.webp")
const Bark=preload("res://abbey/wild/forest_floor_diff.webp")
const Wood=preload("res://abbey/wild/weathered_planks_diff.webp")
const Relief=preload("res://abbey/stone/mossy_rock_nor_gl.webp")
var _portcullis:MeshInstance3D
var _material:ShaderMaterial
var _timer:=0.
var _grain:Texture2D
var _lids:={}
var _relic:MeshInstance3D
var _traps:Array[MeshInstance3D]=[]
var _lamps:Array=[]
var _flame:OmniLight3D
var _switch:MeshInstance3D
var _hinges:Array[Dictionary]=[]
var guardian
var reliquary
var threshold:MeshInstance3D
const Gallery=preload("res://delves/gallery34.gd")
var _terrace_at:=Transform3D.IDENTITY
const Ruins=preload("res://delves/ruins34.gd")
const Depths=preload("res://delves/depths34.gd")
var _travel:=Vector3.ZERO
var _mount:=Transform3D.IDENTITY
var _water_plan
var _water_root:Node3D
const Bays=preload("res://delves/bays34.gd")
var bays34
var _bays:MeshInstance3D
var _fixed:MeshInstance3D
var _drive:MeshInstance3D
var _retro_spikes:ArrayMesh
var _oath_spikes:ArrayMesh
var _tines:={}
var _profile:=0
var _released:=false
var _stroke:=0.
var _angle:=0.

# The lighting pass calls this after entering a room and on preset changes.
# Restoring a save may already have unlocked the lever before the first pass.
func sluice_detail(detail:int):
	if is_instance_valid(threshold):threshold.visible=detail>0
	if reliquary:reliquary.detail(detail)
	if not _water_plan or not is_instance_valid(_water_root) or detail==_profile:return
	var school=Gallery.school(_water_plan.region_id)
	if _water_plan.region_id==34 and not _traps.is_empty() and (_profile==0 or detail==0):
		if not _retro_spikes:_retro_spikes=_traps[0].mesh
		if not _oath_spikes:_oath_spikes=school.new().hazard()
		for trap in _traps:trap.mesh=_oath_spikes if detail>0 else _retro_spikes
	elif _water_plan.region_id!=34 and not _traps.is_empty():
		if not _retro_spikes:_retro_spikes=_traps[0].mesh
		if detail>0 and not _tines.has(detail):
			_tines[detail]=preload("res://delves/catches34.gd").new().rack(guardian.school,_water_plan.theme,detail)
		for trap in _traps:trap.mesh=_tines[detail] if detail>0 else _retro_spikes
	_profile=detail
	if school!=null:_material.set_shader_parameter("terrace_art",detail>0 and _terrace_at!=Transform3D.IDENTITY)
	if detail<=0:
		if is_instance_valid(_bays):_bays.hide()
		if is_instance_valid(_fixed):_fixed.hide()
		if is_instance_valid(_drive):_drive.hide()
		return
	var wells:bool=_water_plan.region_id==0
	var art
	if wells:art=preload("res://delves/sluice34.gd").new()
	elif school!=null:
		art=school.new()
		art.fixture=_terrace_at
	elif _water_plan.region_id in Ruins.W2:art=Ruins.new()
	else:art=Depths.new()
	var surface:ArrayMesh=art.sculpture(_water_plan,detail) if wells else art.compose(_water_plan,detail)
	if not is_instance_valid(_fixed):
		_fixed=_mesh(_water_root,surface,"Inlay34")
	else:_fixed.mesh=surface
	_fixed.show()
	if not bays34:
		bays34=Bays.new()
		var pins:Array=[art.anchor,art.second] if wells else [art.backing,art.entrance]
		bays34.select(_water_plan,pins,_lamps)
	var relief:ArrayMesh=bays34.mesh_for(_water_plan,detail)
	if relief:
		if not is_instance_valid(_bays):_bays=_mesh(_water_root,relief,"Bays34")
		else:_bays.mesh=relief
		_bays.show()
	if (art.anchor if wells else art.backing)==Transform3D.IDENTITY:return
	var shaft:ArrayMesh=art.rotor() if wells else art.moving()
	if not is_instance_valid(_drive):
		_drive=_mesh(_water_root,shaft,"Drive34")
	else:_drive.mesh=shaft
	_drive.show()
	_mount=art.anchor.translated_local(Vector3(0,1.68,.203)) if wells else art.backing
	_travel=Vector3.ZERO if wells else art.travel
	_angle=[-2.13,PI*.5,PI*.75][art.kind] if wells else 0.
	if _water_plan.region_id in [22,23,24,25,26]:
		_mount=_mount*art.spindle_mount()
		_angle=art.spindle_turn
	_drive.transform=_mount
	_turn()

func _turn():
	if is_instance_valid(_drive):
		var offset:=smoothstep(0.,1.,_stroke)
		if _travel==Vector3.ZERO:_drive.rotation.z=_angle*offset
		else:
			var pose:=_mount.translated_local(_travel*offset)
			if _angle!=0.:pose=pose.rotated_local(Vector3.UP,_angle*offset)
			_drive.transform=pose

func floors(region:int)->int:
	return Plan.BOOK[region][1].split("|").size()
func name_of(region:int)->String:
	return Plan.BOOK[region][0]

func _mesh(root:Node3D,model:ArrayMesh,label:String)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=label
	part.mesh=model
	part.material_override=_material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)
	return part

func build(root:Node3D,region:int,level:int,layout:=0,annex:=false)->Dictionary:
	threshold=null
	reliquary=null
	_timer=0.
	_lids.clear()
	_hinges.clear()
	_traps.clear()
	_retro_spikes=null
	_oath_spikes=null
	_tines.clear()
	_released=false
	_stroke=0.
	_profile=0
	bays34=null
	_bays=null
	_fixed=null
	_drive=null
	var map=Plan.new(region,clampi(level,0,floors(region)-1),layout)
	_water_plan=map if (region==0 or region in Depths.REGIONS or region in Ruins.W2 or Gallery.school(region)!=null) and not annex else null
	_water_root=root if _water_plan else null
	guardian=preload("res://delves/guardian.gd").new(map.theme,region)
	_material=ShaderMaterial.new()
	_material.shader=Surface
	_material.set_shader_parameter("extent",float(map.half*2))
	_material.set_shader_parameter("bricks",Brick)
	_material.set_shader_parameter("rock",Stone)
	_material.set_shader_parameter("floor_map",Bark if map.theme=="grove" else (Tile if map.natural or map.mine else Grain))
	_material.set_shader_parameter("plank",Wood)
	_material.set_shader_parameter("relief",Relief)
	_material.set_shader_parameter("magma",map.theme=="ember")
	_material.set_shader_parameter("woodland",map.theme=="grove")
	_material.set_shader_parameter("brine34",region==9 and not annex)
	_material.set_shader_parameter("arha34",region==13 and map.theme=="lake" and not annex)
	_material.set_shader_parameter("w1_bed34",region if not annex and region in [1,4,7,10,15] else -1)
	var builder=preload("res://delves/annex.gd").new() if annex else Landmarks.new()
	if annex:builder.carve(map,region==20 and layout==Plan.Vault.ID)
	builder.draw(map)
	_terrace_at=builder.terrace_fixture if _water_plan and Gallery.school(region)!=null else Transform3D.IDENTITY
	if not _grain:
		var noise:=FastNoiseLite.new()
		noise.seed=4759
		noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency=.037
		noise.fractal_octaves=4
		var field:=noise.get_seamless_image(192,192)
		field.generate_mipmaps()
		_grain=ImageTexture.create_from_image(field)
	_material.set_shader_parameter("cave",map.natural or map.mine)
	_material.set_shader_parameter("grain",_grain)
	_material.set_shader_parameter("glow",builder.bake())
	_lamps=builder.lights
	_halation(root)
	_mesh(root,builder.finish(),"Галереи")
	if not annex:
		_portcullis=_mesh(root,Mason.new().grille(),"Решётка")
		var v:Vector2=map.result.gate.get_center()
		_portcullis.position=Vector3(v.x,0,v.y)
		_switch=_mesh(root,Mason.new().handle(),"Рычаг")
		var lid:=Mason.new().lid()
		for s in map.result.sites:
			match s.key:
				"secret":_switch.position=Vector3(s.pos.x,.67,s.pos.y)
				"relic":
					_relic=_mesh(root,Mason.new().relic(),"Реликвия")
					_relic.position=Vector3(s.pos.x,1.58,s.pos.y)
					_relic.hide()
				"chest","chest2":
					var top:=_mesh(root,lid,s.key)
					top.position=Vector3(s.pos.x,.63,s.pos.y)+Vector3(.0,.0,-.36).rotated(Vector3.UP,.49)
					top.rotation.y=.49
					_lids[s.key]=top
		var spikes:=Mason.new().spikes()
		for p in map.result.traps:
			var hazard:=_mesh(root,spikes,"Ловушка%d"%_traps.size())
			hazard.position=Vector3(p.x,0,p.y)
			_traps.append(hazard)
		_switch.rotation.z=-.66
	_flame=OmniLight3D.new()
	_flame.name="Свет фонаря"
	_flame.omni_range=4.2
	_flame.omni_attenuation=1.5
	root.add_child(_flame)
	tick(.0,map.result.start)
	return map.result

func unlock(animate:=false):
	if _water_plan:
		_released=true
		if not animate:
			_stroke=1.
			_turn()
	if is_instance_valid(_relic):_relic.show()
	if is_instance_valid(_portcullis):_portcullis.hide()
	if is_instance_valid(_switch):
		if animate:_hinges.append({"node":_switch,"t":0.,"lever":true})
		else:_switch.rotation.z=.66

func open_lid(lid:MeshInstance3D,animate:bool):
	# The latch pops free immediately, then the hinge settles against the stop.
	lid.rotation=Vector3(-.54 if animate else -1.85,.49,0.)
	if animate:_hinges.append({"node":lid,"t":0.,"lever":false})

func take(key:String,animate:=false):
	if key=="relic" and is_instance_valid(_relic):_relic.hide()
	if _lids.has(key) and is_instance_valid(_lids[key]):open_lid(_lids[key],animate)

func _move_hinges(dt:float):
	for i in range(_hinges.size()-1,-1,-1):
		var h:=_hinges[i]
		var t:=minf(1.,h.t+dt/(.23 if h.lever else .34))
		h.t=t
		if h.lever:h.node.rotation.z=lerpf(-.66,.66,smoothstep(0.,1.,t))
		else:
			var angle:float=1.85-1.31*pow(1.-t,3.)+.075*sin(t*PI)
			h.node.rotation=Vector3(-angle,.49,0.)
		if t>=1.:_hinges.remove_at(i)

func disarm(i:int):
	if i>=0 and i<_traps.size() and is_instance_valid(_traps[i]):_traps[i].hide()

func tick(dt:float,focus:Vector2):
	if not is_instance_valid(_flame):return
	_timer+=dt
	if _released and _stroke<1.:
		_stroke=minf(1.,_stroke+dt/.84)
		_turn()
	if not _hinges.is_empty():_move_hinges(dt)
	if is_instance_valid(_relic) and _relic.visible:
		_relic.position.y=1.58+.086*sin(_timer*2.7)
		_relic.rotation.y=_timer
	_material.set_shader_parameter("focus",focus)
	var best:=64.
	var selected:=-1
	for i in _lamps.size():
		var d:=focus.distance_squared_to(_lamps[i][0])
		if d<best:
			best=d
			selected=i
	if selected<0:
		_flame.light_energy=0.
		return
	var near:Array=_lamps[selected]
	var p:Vector2=near[0]
	_flame.position=Vector3(p.x,1.57,p.y)
	_flame.light_color=near[1]
	_flame.light_energy=(.47+.072*sin(_timer*7.8)+.052*sin(_timer*9.9))*(1.-smoothstep(13.,44.,best))


# Reuse the same additive lamp pass as the surface, batched into one draw.
func _halation(root:Node3D):
	var sparks:=MultiMesh.new()
	sparks.transform_format=MultiMesh.TRANSFORM_3D
	sparks.use_custom_data=true
	sparks.mesh=QuadMesh.new()
	sparks.instance_count=_lamps.size()
	var visible:=0
	for lamp in _lamps:
		if lamp[3]<=.0:continue
		var point:=Vector3(lamp[0].x,lamp[3],lamp[0].y)
		var hue:Color=lamp[1]
		hue.a=.0
		sparks.set_instance_transform(visible,Transform3D(Basis.IDENTITY,point))
		sparks.set_instance_custom_data(visible,hue)
		visible+=1
	sparks.visible_instance_count=visible
	var pass_material:=ShaderMaterial.new()
	pass_material.shader=preload("res://wild/terrain/lantern.gdshader")
	pass_material.set_shader_parameter("strength",.63)
	var node:=MultiMeshInstance3D.new()
	node.name="Огоньки"
	node.multimesh=sparks
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override=pass_material
	root.add_child(node)
