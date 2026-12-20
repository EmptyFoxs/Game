extends Node3D
## Border scenery only. Every mission shares the open floor [-15,15] × [-19,19].
## Character movement, obstacles and quest markers are managed by the encounter.
const BANK=preload("res://lands/bank.scn")
const GROUND=preload("res://lands/ground.gdshader")
const PROPS=preload("res://lands/prop.gdshader")
const GREEN=[Vector3(1.48,.57,.17),Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3(.65,1.26,.58),Vector3(.31,.76,.53),Vector3(.31,.66,.72),Vector3(.85,.57,1.1),Vector3(.45,1.1,.94),Vector3(.78,.96,.59),Vector3.ONE,Vector3(1.42,1.46,1.89)]
const MOOD=[Vector3(1.27,1.01,.71),Vector3(.65,.73,1.03),Vector3(.89,.84,.83),Vector3(1.13,.97,.94),Vector3(.86,1.32,.82),Vector3(.62,1.12,.96),Vector3(.48,.78,.94),Vector3(.61,.57,.96),Vector3(.78,1.11,1.23),Vector3(.74,.97,.94),Vector3(1.12,.73,.68),Vector3(.78,.94,1.08)]
const BLOOM=[Vector3(.93,.38,.095),Vector3(.52,.67,1.8),Vector3(1.1,.34,.62),Vector3(1.,.98,.85)]
var _groups:Dictionary={}
var _random:=RandomNumberGenerator.new()
var _region:=0
var _season:=0
var _chapter:=0

func _tint()->Vector3:
	if _region==0 && _season==1:return Vector3(.35,.47,.8)
	if _region==5 && _season==3:return Vector3(.45,.69,.89)
	return MOOD[_region]

func build(region:int, mission:int)->void:
	_region=region
	_season=mission%4
	_chapter=mission
	_random.seed=11737+mission*7079
	_floor()
	if _region>=9:
		_frontier()
	else:
		_edges()
		_detail()
		_landmarks(mission)
	_batch()

func _floor()->void:
	var surface:=ShaderMaterial.new()
	surface.shader=GROUND
	var noise:=FastNoiseLite.new()
	noise.seed=812
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.026
	noise.fractal_octaves=4
	var image:=noise.get_seamless_image(192,192)
	image.generate_mipmaps()
	var patch:=ImageTexture.create_from_image(image)
	surface.set_shader_parameter("patch",patch)
	var base:=preload("res://abbey/wild/aerial_grass_rock_diff.webp")
	var normal:=preload("res://abbey/wild/aerial_grass_rock_nor_gl.webp")
	var path:=preload("res://abbey/wild/grass_path_3_diff.webp")
	var path_n:=preload("res://abbey/wild/grass_path_3_nor_gl.webp")
	if _region in [0,6,7]:
		base=preload("res://abbey/wild/forest_floor_diff.webp")
		normal=preload("res://abbey/wild/forest_floor_nor_gl.webp")
	elif _region in [1,2,3,10,11]:
		base=preload("res://abbey/stone/rock_tile_floor_diff.webp")
		normal=preload("res://abbey/stone/rock_tile_floor_nor_gl.webp")
		if _region in [1,10,11]:
			path=preload("res://abbey/stone/mossy_rock_diff.webp")
			path_n=preload("res://abbey/stone/mossy_rock_nor_gl.webp")
		else:
			path=preload("res://abbey/stone/monastery_stone_floor_diff.webp")
			path_n=preload("res://abbey/stone/monastery_stone_floor_nor_gl.webp")
	elif _region==8:
		path=preload("res://abbey/stone/monastery_stone_floor_diff.webp")
		path_n=preload("res://abbey/stone/monastery_stone_floor_nor_gl.webp")
	surface.set_shader_parameter("rose",preload("res://abbey/stone/rose.webp"))
	surface.set_shader_parameter("base",base)
	surface.set_shader_parameter("base_n",normal)
	surface.set_shader_parameter("path",path)
	surface.set_shader_parameter("path_n",path_n)
	surface.set_shader_parameter("zone",_region)
	surface.set_shader_parameter("variant",_season)
	surface.set_shader_parameter("phase",float(_season)*1.76+_region*.98)
	surface.set_shader_parameter("mood",_tint())
	var plane:=PlaneMesh.new()
	plane.size=Vector2(86,92)
	plane.material=surface
	var skin:=MeshInstance3D.new()
	skin.mesh=plane
	skin.position.y=-.009
	skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(skin)
	if _region>=9:_atmosphere(patch)

func _piece(id:String,p:Vector2,angle:=0.,scale_xz:=1.,scale_y:=1.,height:=0.)->void:
	var tr:=Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(scale_xz,scale_y,scale_xz)),Vector3(p.x,height,p.y))
	# Preserve native frustum culling. A single batch for the whole map would
	# submit every tree even from a close camera looking at the opposite bank.
	var group:=id
	if id in ["Birch","Spruce","Gnarled","Ridge","Fern","Rubble","Clump","Fallen","Mycelium","Glacier","Cinder","Rush","Lily","Gear","Wall","Furnace","Salt"]:
		var size:=12. if id in ["Birch","Spruce","Gnarled","Ridge","Glacier","Gear","Wall","Furnace"] else 18.
		group+="_%d_%d"%[floori(p.x/size),floori(p.y/size)]
	if !_groups.has(group):_groups[group]=[]
	_groups[group].append(tr)

func _lamp(p:Vector2,col:Color,h:float,energy:float)->void:
	var light:=OmniLight3D.new()
	light.position=Vector3(p.x,h,p.y)
	light.light_color=col
	light.light_energy=energy
	light.omni_range=6.9
	light.omni_attenuation=1.38
	light.distance_fade_enabled=true
	light.distance_fade_begin=21.
	light.distance_fade_length=6.
	add_child(light)

func _range(a:float,b:float)->float:
	return _random.randf_range(a,b)

func _scatter(id:String,p:Vector2,a:float,b:float)->void:
	var size:=_range(a,b)
	_piece(id,p,_range(0,TAU),size,size*_range(.84,1.13))

func _edges()->void:
	# The tall banks are north and west of the playable courtyard.
	# East and south only receive a knee-high sill to preserve sight lines.
	var hall:=_region in [2,3]
	var mine:=_region==1
	for side in 4:
		var tall:=side<2
		var yaw:=side*PI*.5
		var toward:=Vector2(sin(yaw),cos(yaw))
		var along:=Vector2(toward.y,-toward.x)
		var count:=5 if side%2==0 else 6
		var depth:=19. if side%2==0 else 15.
		for j in range(-count,count+1):
			var p:=along*4.*j-toward*depth
			var offset:=p-toward*1.63
			if hall:
				if tall:
					var recess:=1.04 if _region==3 && _season>=2 && j==0 && side==0 else 0.
					_piece("Wall",offset-toward*recess,yaw)
					if recess>0.:
						for direction in [-1,1]:
							_piece("Pillar",offset+along*2.*direction-toward*.37,yaw,1.,1.24)
					var arch:=offset+along*2.+toward*.68
					if _region==3 || (j+_season)%2==0:_piece("Pillar",arch,yaw,1.,1.24)
					if _region==3 && _season>=2 && j==0 && side==0:
						continue
					if (j+_season)%2==0:
						_piece("Vexillum",offset+toward*.98,yaw,1.17,1.17)
					else:_piece("Torch",offset+toward*1.2,yaw)
				else:
					_piece("Wall",offset,yaw,1.,.12)
					_piece("Pillar",offset+along*2.,yaw,.76,.21)
				if _region==2 && abs(j+_season)%3==1:
					_piece("Crate",p-toward*.68+along*1.1,yaw+.24,.84,.84)
			elif tall:
				var profile:=_range(1.91,3.8) if mine else _range(.43,1.52)
				_piece("Ridge",offset-toward*2.39,yaw+_range(-.33,.33),1.37,profile)
				if mine:
					_piece("Timber",offset,yaw)
					_scatter("Quartz",p-toward*.91+along*_range(-1.5,1.5),.64,1.68)
					if j%2==0:_scatter("Crate",p-toward*.78,.73,1.09)
				else:
					if _region==0:
						_piece("Palisade",offset,yaw)
						if j%2==0:_piece("Torch",p-toward*.6,yaw)
					var tree:String=["Birch","","","","Birch","Spruce","Spruce","Gnarled","Birch"][_region]
					var distance:=3.4 if _region==0 else 2.43
					if side==0 && _chapter in [23,26,27,28,29,30,31,35]:
						if j==0 || (_chapter==23 && abs(j)<=2):distance=5.1
					_scatter(tree,p-toward*distance+along*_range(-1.,1.),.86,1.47)
					if _region in [5,6,7,8] && j%2==0:
						_scatter("Gnarled" if _region in [6,7] else "Spruce",offset+along*1.81-toward*2.74,.84,1.26)
					if _region==8:
						_piece("Needle" if j%2==0 else "Pillar",offset+along*1.62,yaw,.86,_range(.6,1.37))
					if _region in [6,7] && (side!=0 || j!=0):
						_piece("Runestone",p-toward*.88,yaw+_range(-.5,.5))
			else:
				_piece("Ridge",offset,yaw+_range(-.1,.1),.93,_range(.17,.33))
				if mine || _region==8:_scatter("Quartz",p-toward*.66,.32,.61)
			if abs(j*4.)>(15. if side%2==0 else 19.)+2.:continue
			if !hall:
				_scatter("Rubble",p-toward*.13,.92,1.46)
				if !mine:
					for k in 3:
						var patch:=p+along*_range(-1.93,1.93)+toward*_range(-.37,.68)
						_scatter("Fern" if k==1 else "Clump",patch,.92,1.54)
					if _region>=5:_scatter("Mycelium",p+along*1.4,.51,1.15)
		var focus:=along*(-6.+_season*4.)-toward*(depth+.87)
		if mine || _region>=6:
			_lamp(focus,Color("79dcff") if _region!=7 else Color("be81ff"),1.36,2.1)
		elif hall || _region==0:
			_piece("Brazier",focus,yaw,.72,.72)
			_lamp(focus,Color("ff863a"),1.37,2.96)

func _detail()->void:
	if _region==1:
		# Flush sleepers remain walkable. Rails meet the four different shafts.
		for j in range(-5,6):
			_piece("Rails",Vector2(-6.+4.*_season,j*4.),0.,1.,.46)
			if _season in [1,3] && j<1:_piece("Rails",Vector2(6.-4.*_season,j*4.),0.,1.,.46)
	for j in 54:
		var p:=Vector2(_range(-14.93,14.93),_range(-18.91,18.91))
		if _region in [2,3]:
			if abs(p.x)>10.28 && abs(abs(p.y)-7.35)>2. && _region==2:_scatter("Rubble",p,.27,.68)
		elif _region==1:
			_scatter("Rubble",p,.38,.96)
			if j%4==0:_scatter("Quartz",p,.16,.29)
		else:
			_scatter("Fallen",p,.69,1.27)
			for k in 2:
				_scatter("Clump",p+Vector2(_range(-.74,.74),_range(-.63,.65)),.54,.99)
			if j%3==0:_scatter("Rubble",p,.29,.71)
			if j%4==0:_scatter("Fern",p,.52,.79)
			if j%3==1:_scatter("Mycelium" if _region in [6,7] else "Petals",p,.52,.87)

func _landmarks(mission:int)->void:
	# Story landmarks sit beyond the walking limit. Only the plank crossing
	# reaches the centre, rising at most 5 cm above the walkable ford.
	if mission in [1,3,7,19]:
		for i in [-1,1]:
			_piece("Cart",Vector2(-15.91,i*5.7),PI*.5,.92,.92)
	if mission in [23,26,27,28,29,30,31,35]:
		_piece("Bell",Vector2(0,-19.69))
		if mission==23:
			for i in [-1,1]:_piece("Bell",Vector2(i*6.,-19.71),0.,.76,.76)
	if mission in [14,15]:
		_piece("Throne",Vector2(0,-19.78))
	if mission in [19,24]:
		var phase:=float(_season)*1.76+_region*.98
		_piece("Bridge",Vector2(0.,5.+cos(phase)*1.6))
	if mission in [2,20,28]:
		for i in [-1,1]:
			_piece("Crate",Vector2(-15.85,3.1*i),.07)
			_piece("Crate",Vector2(-15.85,4.27*i),.22,.84,.83)
			_piece("Crate",Vector2(-15.85,3.1*i),-.17,.79,.78,1.)

func _batch()->void:
	var look:=ShaderMaterial.new()
	look.shader=PROPS
	look.set_shader_parameter("stone",preload("res://abbey/stone/castle_brick_01_diff.webp"))
	look.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	look.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	look.set_shader_parameter("plank",preload("res://abbey/wild/weathered_planks_diff.webp"))
	look.set_shader_parameter("foliage",GREEN[_region])
	look.set_shader_parameter("zone",_region)
	look.set_shader_parameter("flowers",BLOOM[_season])
	look.set_shader_parameter("mood",_tint())
	var library:=BANK.instantiate()
	var canopy:=ShaderMaterial.new()
	canopy.shader=preload("res://lands/canopy.gdshader")
	canopy.set_shader_parameter("bark",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	canopy.set_shader_parameter("foliage",GREEN[_region])
	canopy.set_shader_parameter("zone",_region)
	canopy.set_shader_parameter("mood",_tint())
	for group in _groups:
		var id:String=group.get_slice("_",0)
		var items:Array=_groups[group]
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=library.get_node(id).mesh
		batch.instance_count=items.size()
		for j in items.size():
			batch.set_instance_transform(j,items[j])
		var node:=MultiMeshInstance3D.new()
		node.name=group
		node.multimesh=batch
		node.material_override=canopy if id in ["Birch","Spruce","Gnarled"] else look
		if id in ["Clump","Fern","Fallen","Rubble","Petals","Mycelium","Rails","Cinder","Lily"] or (id=="Bridge" and _region>=9):
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	library.free()
	_groups.clear()

func _atmosphere(grain:Texture2D)->void:
	# A single GPU-driven batch, including thin sheets of marsh mist.
	# There are no frame callbacks or particle emitters per location.
	var plane:=QuadMesh.new()
	plane.size=Vector2.ONE
	var look:=ShaderMaterial.new()
	look.shader=preload("res://lands/atmosphere.gdshader")
	look.set_shader_parameter("zone",_region)
	look.set_shader_parameter("grain",grain)
	var field:=MultiMesh.new()
	field.transform_format=MultiMesh.TRANSFORM_3D
	field.use_custom_data=true
	field.mesh=plane
	field.instance_count=[242,291,769][_region-9]
	field.custom_aabb=AABB(Vector3(-32,-2,-31),Vector3(64,11,62))
	for i in field.instance_count:
		var p:=Vector3(_range(-19.,19.),0,_range(-22.,22.))
		field.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		field.set_instance_custom_data(i,Color(_random.randf(),1. if i<49 else 0.,0.,1.))
	var node:=MultiMeshInstance3D.new()
	node.multimesh=field
	node.name="Drift"
	node.material_override=look
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _frontier()->void:
	# No obstacles inside the rectangle. Every tall prop is behind the
	# far edge of the field and the near bank stays below the hero's knee.
	var bog:=_region==9
	var foundry:=_region==10
	for side in 4:
		var tall:=side<2
		var yaw:=side*PI*.5
		var toward:=Vector2(sin(yaw),cos(yaw))
		var along:=Vector2(toward.y,-toward.x)
		var count:=4 if side%2==0 else 5
		var depth:=19. if side%2==0 else 15.
		for j in range(-count,count+1):
			var p:=along*4.*j-toward*depth
			var offset:=p-toward*1.47
			var gateway:=tall && j==0
			if bog:
				_piece("Ridge",offset-toward*3.82,yaw,1.37,_range(.34,1.) if tall else .154)
				if tall:
					_scatter("Gnarled",offset-toward*_range(2.27,4.35)+along*_range(-1.14,1.56),.68,1.29)
					if not gateway && abs(j)%3==0:_piece("Timber",offset-toward*1.8,yaw,1.,.84)
				for k in 4:
					var v:=p+along*_range(-1.91,2.1)-toward*_range(.25,2.5)
					if not gateway:_scatter("Rush" if k%2==1 else "Lily",v,.72,1.27 if tall else .62)
				if abs(j)%2==1:
					_scatter("Salt",p-toward*1.35,.59,1.28 if tall else .57)
				else:_scatter("Clump",p+along*1.3,.81,1.44)
				if tall && not gateway && (j+_season)%4==0:_piece("Skiff",offset-toward*.6,yaw+.14)
			elif foundry:
				_piece("Ridge",offset-toward*2.55,yaw,1.16,_range(1.93,3.54) if tall else .23)
				if tall && not gateway:
					_piece("Wall",offset-toward*1.52,yaw,1.,1.)
					_piece("Pillar",offset+along*1.94,yaw,1.,1.38)
					if (j+_season)%3==0:_piece("Gear",offset,yaw,.69,.69,2.62)
					else:_piece("Brazier",offset,yaw,.87,1.8)
				else:
					_piece("Ridge",offset,yaw,1.26,.19)
					if j%2==0:_scatter("Cinder",p-toward*.25,.65,1.09)
				if not gateway:_scatter("Rubble",p,.86,1.42)
			else:
				_piece("Ridge",offset-toward*2.9,yaw,1.14,_range(1.2,2.41) if tall else .24)
				if tall && not gateway:
					if (j+_season)%3==0:_scatter("Spruce",offset-toward*1.12,.8,1.17)
					else:_piece("Glacier",offset-toward*.88,yaw+_range(-.55,.55),1.29,_range(.86,2.61))
				if not gateway:
					_piece("Glacier",offset+along*1.61,yaw,.75,_range(.25,.89) if tall else .093)
					_scatter("Rubble",p-toward*.16,.93,1.52)
		var focus:=-toward*depth
		var glow:=Color("8affce") if bog else (Color("ff7226") if foundry else Color("69bbff"))
		_lamp(focus-toward*.38,glow,1.88,2.2 if foundry else .86)
		if tall:
			var at:=focus-toward*1.61
			if bog:
				if _season==0:
					_piece("Skiff",at,yaw)
					_piece("Bridge",focus+along*2.61-toward*.31,yaw,.7,.87)
				elif _season==1:
					_piece("Evaporator",at,yaw)
					_scatter("Salt",focus+along*1.7-toward*.21,.65,.79)
				elif _season==2:
					_piece("Bell",at,yaw,1.36,1.51,-.749)
					for s in [-1,1]:_piece("Needle",at+along*2.16*s,yaw,.88,.61)
				else:
					_piece("Star",at,yaw,.86,.81)
					for s in [-1,1]:
						_piece("Runestone",at+along*2.43*s,yaw,1.,1.47)
						_piece("Torch",focus+along*1.54*s-toward*.62,yaw)
			elif foundry:
				if _season==0:_piece("Furnace",at-toward*1.31,yaw,1.23,1.1)
				elif _season==1:
					_piece("Wall",at-toward*1.55,yaw,1.,1.)
					_piece("Gear",at,yaw,1.31,1.31,2.71)
				elif _season==2:_piece("Anvil",at,yaw,1.,1.)
				else:
					_piece("Wall",at-toward*1.27,yaw,1.3,1.47)
					for s in [-1,1]:
						_piece("Furnace",at-toward*.66+along*1.89*s,yaw,.75,1.03)
						_piece("Torch",at+along*.82*s+toward*.86,yaw,.73,1.22)
			else:
				if _season==0:_piece("Glacier",at-toward*1.35,yaw,1.91,1.89)
				elif _season==1:_piece("Star",at,yaw,1.3,1.3)
				elif _season==2:_piece("Bridge",at+toward*.34,yaw,1.,.91)
				else:
					_piece("Throne",at,yaw,1.21,1.09)
					_piece("Star",at-toward*1.34,yaw,1.31,1.31,2.3)
				for s in [-1,1]:_piece("Needle",at+along*2.13*s,yaw,1.04,1.46 if _season!=2 else .92)
	# Surface details close to the hero, visible from the first camera position.
	if bog:
		for i in range(-3,4):
			var p:=Vector2((_season-1.5)*3.,float(i)*6.95)
			_piece("Bridge",p,0.,1.,.67)
	if foundry && _season in [0,2]:
		for i in range(-5,6):
			for s in [-1,1]:_piece("Rails",Vector2(s*(4.17+_season*2.),i*4.),0.,1.,.27)
	if _region==11 && _season==2:
		for i in range(-3,4):_piece("Bridge",Vector2(0,i*6.95),0.,1.,.77)
	for j in 71:
		var p:=Vector2(_range(-14.76,14.76),_range(-18.75,18.75))
		if bog:
			if absf(p.x-(_season-1.5)*3.)>1.91:
				if j%3==1:_scatter("Rush",p,.19,.34)
				elif j%3==2:_scatter("Clump",p,.76,1.34)
				else:_scatter("Lily",p,.63,1.02)
		elif foundry:_scatter("Cinder" if j%4 else "Rubble",p,.29,.88)
		elif j%3==0:_piece("Glacier",p,_range(0,TAU),_range(.14,.37),_range(.03,.07))
		else:_scatter("Rubble",p,.59,.98)
