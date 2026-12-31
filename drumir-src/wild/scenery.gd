extends RefCounted
## A 48 m walkable cell. All world transforms are pure translations.
## Meshes are shared by all active cells; a cell owns only instance buffers
## and its local contact mask. Removing its parent is enough to unload it.
const BANK = preload("res://lands/bank.scn")
const EARTH = preload("res://wild/terrain/earth.gdshader")
const SCATTER = preload("res://wild/terrain/scatter.gdshader")
const DRIFT = preload("res://wild/terrain/drift.gdshader")
const HALF := 24.
const Outcrops = preload("res://delves/outcrops.gd")
# (natural soil tint, snow cover), (masonry, clinker), (wetland, leaf litter).
# Always derive the shared vertices at cell edges from both neighbours.
const TINT := [
	Color(.98,.86,.54,0.), Color(.65,.71,.83,0.), Color(.97,.89,.73,0.),
	Color(.87,.86,.91,0.), Color(.85,1.,.73,0.), Color(.67,.89,.79,0.),
	Color(.52,.67,.85,0.), Color(1.,.86,.75,0.), Color(.64,.88,.94,0.),
	Color(.74,.87,.82,0.), Color(.71,.55,.47,0.), Color(.68,.84,.96,1.)]
const HARD := [
	Vector2.ZERO, Vector2(.48,0), Vector2(.86,0.), Vector2(1.,0.),
	Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO,
	Vector2.ZERO, Vector2.ZERO, Vector2(.17,1.), Vector2.ZERO]
const SOFT := [
	Vector2(0.,.49), Vector2(0.,.87), Vector2(0.,.54), Vector2(0.,.66),
	Vector2(.12,.13), Vector2(.17,.61), Vector2(.29,.84), Vector2(.13,.21),
	Vector2(.28,.29), Vector2(1.,.56), Vector2(0.,.68), Vector2(0.,.54)]
const LEAVES := [
	Vector3(1.46,.65,.24), Vector3(.86,.95,.77), Vector3(1.18,.79,.45),
	Vector3(.82,.61,.92), Vector3(.79,1.39,.69), Vector3(.44,.95,.69),
	Vector3(.44,.86,.89), Vector3(1.13,.91,.58), Vector3(.71,1.06,1.03),
	Vector3(.83,.99,.57), Vector3(1.,.66,.32), Vector3(1.1,1.34,1.67)]
const POLLEN := [
	Vector3(1.,.58,.16), Vector3(.31,.77,1.), Vector3(.81,.64,.41),
	Vector3(.99,.88,.52), Vector3(.93,1.,.53), Vector3(.49,1.,.62),
	Vector3(.62,.54,1.), Vector3(1.,.62,.27), Vector3(.21,.98,1.),
	Vector3(.66,1.,.49), Vector3(1.,.42,.09), Vector3(.88,.97,1.)]
const FLOWERS := [
	Vector3(1.1,.42,.14),Vector3(.38,1.,1.4),Vector3(1.32,.19,.12),
	Vector3(.43,.58,1.4),Vector3(1.,1.09,.39),Vector3(1.25,.25,.69),
	Vector3(.89,.38,1.3),Vector3(1.1,.35,.68),Vector3(.41,1.,1.39),
	Vector3(.97,.84,1.04),Vector3(1.,.39,.21),Vector3(.6,.81,1.25)]
const SMALL := ["Field_yucca","Field_scree","Field_briar","Clump","Fern","Fallen","Rubble","Petals","Mycelium","Rails","Cinder","Lily","Bridge","Sedge","Blossoms","Brush","Meadow","Bedrock"]
const TREES := ["Birch","Gnarled","Spruce"]

const Roads=preload("res://bank34/roads.gd")
var roads:=Roads.new()
var pasture:=preload("res://bank34/pasture.gd").new()
var road_bits:=0
var road_edges:=Vector4.ZERO
var quality:=1
var surf:ShaderMaterial
var biome_at: Callable
var is_land: Callable
var _meshes := {}
const Carved = preload("res://biome28/wildflowers.gd")
var _carved:={}
var _surfaces := {}
var _dust := {}
var _styles := {}
var _sight_materials:Array[ShaderMaterial]=[]
var _hero59:=Vector3.ZERO
var _forest_actor60
var _forest_finish60:ShaderMaterial
var _day60:=0.
var _passage := Vector4.ZERO
var _dampness := 0.
var _passage_age := 0.
var _grass_materials:Array[ShaderMaterial]=[]
var _occlusion := {}
var _noise: Texture2D
var _base: ShaderMaterial
var _rng := RandomNumberGenerator.new()
var _instances := {}
var _blocked := []
var _mask: Image
var _coast := false
var _land := PackedByteArray()
var _world := Vector2.ZERO
var _zone := 0
var _area := -1
var _hub := false
var _specials := []
var _relief_tile
const NetYards=preload("res://wander28/pier_hamlet.gd")
const Workshop=preload("res://wander28/log_site.gd")
var relief:=preload("res://wild/terrain/relief.gd").new()

func elevation(p:Vector2)->float:
	var ground:=relief.elevation(p)
	if absf(p.x-Workshop.HOME.x)>3.65:return ground
	return Workshop.floor_height(relief,p,ground)

func slope(p:Vector2)->Vector2:
	var dx:=Vector2(.75,0)
	var dz:=Vector2(0,.75)
	return Vector2(elevation(p+dx)-elevation(p-dx),elevation(p+dz)-elevation(p-dz))/1.5

func build(id:int, seed_id:int, parent:Node3D, hub:bool, specials:Array, area:int = -1, entry:=Vector2(-8.6,0)) -> Array:
	if _meshes.is_empty():
		_setup()
	_world = Vector2(parent.position.x,parent.position.z)
	_zone = clampi(id,0,11)
	_hub = hub
	_area = area
	var cell:=Vector2i((_world/48.).round())
	road_bits=roads.cells.get(cell,0) if _area>=0 else 0
	road_edges=roads.edges(cell) if _area>=0 else Vector4.ZERO
	_specials = specials
	_blocked = []
	_rng.seed = seed_id*65537+_zone*17737+1601
	_mask = Image.create_empty(192,192,false,Image.FORMAT_RGBA8)
	_mask.fill(Color.WHITE)
	_relief_tile=null
	if _area>=0:
		_relief_tile=relief.tile(Vector2i((_world/48.).round()))
		_land=_relief_tile.land
		_coast=_relief_tile.coast
	else:_survey()
	if _area not in [7,10]:_riverbanks()
	if _area==10:
		preload("res://wild/terrain/crossing.gd").build(self)
	if _hub or _area not in [10,15]:Outcrops.populate(self,_area,entry)
	if _area>=0:preload("res://wild/scenery/landmarks.gd").populate(self,seed_id)
	if _area==10:preload("res://wild/terrain/escarpment.gd").place(self,seed_id)
	_scatter()
	if _area not in [7,10]:
		_groundcover()
		_botany(seed_id)
		if _area==8 and not _hub and road_bits & Roads.N and _world.y>relief.geo.anchors[8].y:
			_forest_verge62(seed_id)
	# Westbound leg of the same road, from the forest elbow to Red Ledges.
	if not _hub and _area in [8,10] and road_bits & Roads.W and _world.y==relief.geo.anchors[10].y:
		if _world.x>relief.geo.anchors[10].x and _world.x<=relief.geo.anchors[8].x:
			_turn_verge63(seed_id)
	# West of the gate the cart track gives way to the old haul cable.
	# The wash is still a walkable route even without a marked road.
	if _area==10 and _world.y==relief.geo.anchors[10].y:
		var west:float=relief.geo.anchors[10].x-_world.x
		if west>=0. and west<=96.:_turn_verge63(seed_id)
	# Keep the original scatter sequence and movement paths.
	if _area==0 and _world.distance_squared_to(Workshop.HOME)<24.*24.:
		preload("res://wander28/log_stump.gd").fell(self,Workshop.HOME)
	deck34=_instances.get("Bridge",[]).duplicate()
	_surface(parent)
	_commit(parent)
	_specks(parent)
	_specials = []
	_mask = null
	return _blocked

func grain() -> Texture2D:
	# The sea uses this same seamless noise field for short cross-waves.
	if not _noise:_setup()
	return _noise

func _setup() -> void:
	var collection := BANK.instantiate()
	for node in collection.get_children():
		_meshes[String(node.name)] = node.mesh
	collection.free()
	preload("res://wild/botany.gd").new().fill(_meshes)
	_meshes["Sedge"] = _sedge()
	_meshes["Arch"] = _arch()
	var noise := FastNoiseLite.new()
	noise.seed = 1981
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = .028
	noise.fractal_octaves = 4
	var stamp := noise.get_seamless_image(192,192)
	stamp.generate_mipmaps()
	_noise = ImageTexture.create_from_image(stamp)
	_base = ShaderMaterial.new()
	_base.shader = EARTH
	_base.set_shader_parameter("wash_center",relief.geo.anchors[10])
	_base.set_shader_parameter("grain",_noise)
	_base.set_shader_parameter("wild_grass",preload("res://abbey/wild/aerial_grass_rock_diff.webp"))
	_base.set_shader_parameter("dry_soil",preload("res://abbey/wild/grass_path_3_diff.webp"))
	_base.set_shader_parameter("old_leaves",preload("res://abbey/wild/forest_floor_diff.webp"))
	_base.set_shader_parameter("courtyard",preload("res://abbey/stone/monastery_stone_floor_diff.webp"))
	_base.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	_base.set_shader_parameter("ridges",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	_base.set_shader_parameter("blades",preload("res://abbey/wild/grass_path_3_nor_gl.webp"))
	for width in [9,13,21,29]:
		var shade := Image.create_empty(width,width,false,Image.FORMAT_RGBA8)
		for y in width:
			for x in width:
				var p:Vector2 = (Vector2(x,y)+Vector2(.5,.5))*2./width - Vector2.ONE
				shade.set_pixel(x,y,Color(.082,.082,.082,(.31 if width==9 else .69)*pow(maxf(0.,1.-p.length_squared()),2.8)))
		_occlusion[width] = shade

func _adjacent() -> Array:
	var result := []
	for z in [-1,0,1]:
		for x in [-1,0,1]:
			var id := _zone
			if biome_at.is_valid() and (x!=0 or z!=0):
				var other:int = biome_at.call(_world+Vector2(x,z)*48.)
				if other>=0 and other<12:
					id=other
			result.append(id)
	return result

func _floor_template() -> Dictionary:
	# Two neighbouring edge vertices average the same two palettes, and
	# corners average all four. Diagonal boundaries have identical colours.
	var neighbours := _adjacent()
	var key := PackedByteArray(neighbours).hex_encode()
	var profile:Array=Outcrops.SOIL.get(_area,[])
	if not profile.is_empty():key+="/"+str(_area)
	if _surfaces.has(key):
		return _surfaces[key]
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var hard := PackedVector2Array()
	var soft := PackedVector2Array()
	var indices := PackedInt32Array()
	var size := 25
	for iz in size:
		for ix in size:
			var x := ix*2.-HALF
			var z := iz*2.-HALF
			vertices.append(Vector3(x,-.018,z))
			normals.append(Vector3.UP)
			var col := Color(0,0,0,0)
			var uv := Vector2.ZERO
			var uv2 := Vector2.ZERO
			var u := .5*smoothstep(17.,24.,absf(x))
			var v := .5*smoothstep(17.,24.,absf(z))
			for j in 2:
				for i in 2:
					var index:int = neighbours[4+signi(int(x))*i+3*signi(int(z))*j]
					var weight := (u if i==1 else 1.-u)*(v if j==1 else 1.-v)
					col += TINT[index]*weight
					uv += HARD[index]*weight
					uv2 += SOFT[index]*weight
			# Geology fades to the shared edge interpolation at the boundary.
			if not profile.is_empty():
				var blend:=1.-smoothstep(15.,24.,maxf(absf(x),absf(z)))
				col=col.lerp(profile[0],blend)
				uv.x=lerpf(uv.x,profile[1],blend)
			colors.append(col)
			hard.append(uv)
			soft.append(uv2)
			if ix==size-1 or iz==size-1:
				continue
			var a := iz*size+ix
			indices.append_array(PackedInt32Array([a,a+1,a+size+1,a,a+size+1,a+size]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = hard
	arrays[Mesh.ARRAY_TEX_UV2] = soft
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	if _surfaces.size()>=48:
		var oldest = _surfaces.keys()[0]
		_surfaces.erase(oldest)
	_surfaces[key]={"mesh":mesh,"arrays":arrays}
	return _surfaces[key]

func _survey() -> void:
	# A one-vertex halo also samples the neighbours. This keeps the shared
	# coastline identical even if exactly one of the cells has a beach.
	_coast = false
	if not is_land.is_valid(): return
	_land.resize(27*27)
	for j in 27:
		for i in 27:
			var dry:bool = is_land.call(_world+Vector2(2*i-26,2*j-26))
			_land[j*27+i] = int(dry)
			if not dry: _coast = true

func _ground_mesh(template:Array) -> ArrayMesh:
	var arrays := template.duplicate()
	var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for iz in 25:
		for ix in 25:
			var n:= (iz+1)*27+ix+1
			var nearby:=_land[n-1]+_land[n+1]+_land[n-27]+_land[n+27]
			var shore:=_land[n-28]+_land[n-26]+_land[n+26]+_land[n+28]
			# Filter the binary shoreline to round off stair steps. The
			# central sign must still agree with the boat/foot transition.
			var coverage:=(_land[n]*4.+nearby*2.+shore)/16.
			var y:= -.018
			if _land[n]==0:
				y = minf(-.083,-.08+(coverage-.5)*.164) if coverage>0. else -.65
			elif coverage<1.:
				y = clampf(-.08+(coverage-.5)*.164,-.077,-.022)
			if _relief_tile:
				y+=_relief_tile.h[n]
				normals[iz*25+ix]=_relief_tile.normal(n)
			vertices[iz*25+ix].y = y
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	# CUSTOM0 defaults to four normalized bytes. No texture lookup or
	# additional draw is required for the geological blends.
	if _relief_tile:arrays[Mesh.ARRAY_CUSTOM0]=_relief_tile.geology
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func _tideline(parent:Node3D):
	# A narrow ribbon only on shore triangles. Reusing the survey halo keeps
	# neighbouring cells continuous and costs no depth-buffer read on mobile.
	if surf==null or not _coast:return
	var xyz:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var index:=PackedInt32Array()
	for j in 25:
		for i in 25:
			var n:=(j+1)*27+i+1
			var edge:=_land[n-1]+_land[n+1]+_land[n-27]+_land[n+27]
			var corner:=_land[n-28]+_land[n-26]+_land[n+26]+_land[n+28]
			uv.append(Vector2((_land[n]*4.+edge*2.+corner)/16.,-1.))
			xyz.append(Vector3(i*2.-24.,-.076,j*2.-24.))
			if i==0 or j==0:continue
			var v:=j*25+i
			var wet:=uv[v].x+uv[v-1].x+uv[v-25].x+uv[v-26].x
			if wet>0. and wet<4.:
				index.append_array(PackedInt32Array([v-26,v-25,v,v-26,v,v-1]))
	if index.is_empty():return
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=xyz
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=index
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.name="Foreshore"
	node.material_override=surf
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func _surface(parent:Node3D) -> void:
	var floor_node := MeshInstance3D.new()
	floor_node.name = "Soil"
	var template := _floor_template()
	floor_node.mesh = _ground_mesh(template.arrays) if _coast or _relief_tile else template.mesh
	var surface := _base.duplicate() as ShaderMaterial
	surface.set_shader_parameter("contact",ImageTexture.create_from_image(_mask))
	surface.set_shader_parameter("town",_hub)
	surface.set_shader_parameter("links34",road_bits)
	if _area==8 and road_bits:
		# Other Retro districts have no through-road. Fade only the outer
		# ends, preserving the full trail across every internal cell edge.
		var ends:=0
		var offsets:=[Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]
		for i in 4:
			if road_bits & (1<<i) and relief.geo.region(_world+offsets[i]*48.)!=8:
				ends|=1<<i
		surface.set_shader_parameter("trail_ends61",ends)
	surface.set_shader_parameter("province34",_area)
	surface.set_shader_parameter("edges34",road_edges)
	surface.set_shader_parameter("craft24",quality)
	surface.set_shader_parameter("geological",_relief_tile!=null)
	if _hub and Outcrops.SOIL.has(_area):
		surface.set_shader_parameter("road_cover",Outcrops.SOIL[_area][2])
	floor_node.material_override = surface
	floor_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(floor_node)
	_tideline(parent)

# Share a single wake per material family, independent of plant/instance count.
func weather28(moisture:float):
	_dampness=clampf(moisture,0.,1.)
	for look:ShaderMaterial in _styles.values():
		look.set_shader_parameter("wet28",_dampness)

func passage28(p:Vector2,dt:float):
	_passage_age+=dt
	if dt>0. and _passage_age<.031:return
	var tail:=Vector2(_passage.z,_passage.w)
	if dt<=0. or tail.distance_squared_to(p)>16.:
		tail=p
	else:
		tail=tail.lerp(p,1.-exp(-_passage_age*5.6))
	_passage_age=0.
	var wake:=Vector4(p.x,p.y,tail.x,tail.y)
	if p.distance_squared_to(tail)<.0001:wake=Vector4(p.x,p.y,p.x,p.y)
	if dt>0. and wake.is_equal_approx(_passage):return
	_passage=wake
	for look in _grass_materials:look.set_shader_parameter("walker28",wake)

# Shared rock and forest materials. Low profiles skip the grass wake, but the
# sight line must keep tracking the hero on sloped ground at every tier.
func sight59(foot:Vector3):
	if foot==_hero59:return
	_hero59=foot
	for look in _sight_materials:look.set_shader_parameter("hero59",foot)

# The hero owns a private finish on the upper two tiers. A quality
# switch or a new outfit can replace that material while standing still.
func forest_light60(actor,day:=0.):
	_forest_actor60=actor
	var finish:ShaderMaterial
	if is_instance_valid(actor) and is_instance_valid(actor.sculpt24.detail):
		finish=actor.sculpt24.detail.material_override
	if finish!=_forest_finish60:
		if _forest_finish60:_forest_finish60.set_shader_parameter("canopy60",0.)
		_forest_finish60=finish
	elif day==_day60:return
	_day60=day
	if finish:finish.set_shader_parameter("canopy60",.24+.76*day)

func _style(tree:bool,spruce:=false,grove:=false,birch:=false,karst:=false)->ShaderMaterial:
	var key := _zone*2+int(tree)+(24 if _area==15 else 0)+(48 if spruce else 0)+(96 if grove else 0)+(192 if birch else 0)+(384 if karst else 0)+(768 if _area==8 else 0)
	if _styles.has(key): return _styles[key]
	var look := ShaderMaterial.new()
	look.shader = SCATTER
	look.set_shader_parameter("birch28",birch)
	look.set_shader_parameter("forest60",_area==8)
	if karst or (_area==8 and (tree or grove)):
		_sight_materials.append(look)
		look.set_shader_parameter("karst59",karst)
		look.set_shader_parameter("hero59",_hero59)
	elif not tree and not grove:_grass_materials.append(look)
	look.set_shader_parameter("walker28",_passage)
	look.set_shader_parameter("wet28",_dampness)
	look.set_shader_parameter("grove28",grove)
	look.set_shader_parameter("stone",preload("res://abbey/stone/castle_brick_01_diff.webp"))
	look.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	look.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	look.set_shader_parameter("timber",preload("res://abbey/wild/weathered_planks_diff.webp"))
	look.set_shader_parameter("bark",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	look.set_shader_parameter("foliage",LEAVES[_zone])
	look.set_shader_parameter("flowers",FLOWERS[_zone])
	look.set_shader_parameter("zone",_zone)
	look.set_shader_parameter("tree",tree)
	look.set_shader_parameter("spruce",spruce)
	look.set_shader_parameter("ultra_foliage",quality>=1)
	look.set_shader_parameter("blackwood",_area==15)
	_styles[key] = look
	return look

# Only decorative batches are culled. Terrain, silhouettes and interactable
# objects always retain their original visibility and collision rules.
func _detail(node:MultiMeshInstance3D,key:String):
	if key in Carved.ACTIVE or key in Carved.PATCHES:
		if not _carved.has(key):_carved[key]={0:_meshes[key]}
		var tier:=quality if quality>=2 else 0
		if not _carved[key].has(tier):
			_carved[key][tier]=Carved.new().make(key,_carved[key][0],tier)
		_meshes[key]=_carved[key][tier]
		node.multimesh.mesh=_meshes[key]
	if key!="Drift" and node.material_override is ShaderMaterial:
		node.material_override.set_shader_parameter("craft24",quality)
		# Cached materials also serve the cells streamed in after a quality switch.
		node.material_override.set_shader_parameter("ultra_foliage",quality>=1)
	if key in ["Blossoms","Brush","Meadow"]:
		node.visibility_range_end=[31.,44.,54.,63.][quality]
		node.extra_cull_margin=.31
	elif key=="Drift":
		node.visibility_range_end=[37.,50.,65.,74.][quality]
		node.multimesh.visible_instance_count=roundi(node.multimesh.instance_count*[.35,.74,.92,1.][quality])

# Run after buildings, entrances and docks have supplied real footprints.
func plant34(parent:Node3D,seed_id:int,special:Array,solids:Array):
	var local:=[]
	for ob:Vector3 in solids:local.append(ob-Vector3(_world.x,_world.y,0.))
	pasture.sow(self,parent,seed_id,special,local,deck34)
	deck34.clear()

var deck34:=[]
func update_detail(chunks:Dictionary):
	if is_instance_valid(_forest_actor60):forest_light60(_forest_actor60,_day60)
	for k in chunks:
		if not is_instance_valid(chunks[k].root):continue
		for node in chunks[k].root.get_children():
			if node is MultiMeshInstance3D:
				if str(node.name).begins_with("Road34_"):pasture.detail(node,quality)
				else:_detail(node,str(node.name))
			elif node.name=="Soil":node.material_override.set_shader_parameter("craft24",quality)

func _commit(parent:Node3D) -> void:
	for key in _instances:
		var props:Array = _instances[key]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = _meshes[key]
		batch.instance_count = props.size()
		for j in props.size():
			batch.set_instance_transform(j,props[j])
		var node := MultiMeshInstance3D.new()
		node.name = key
		node.multimesh = batch
		var grove:bool=key in ["Field_fir","Field_willow","Field_witch"]
		var karst:bool=_area==13 and (key.begins_with("Outcrop_karst") or key=="Ridge")
		node.material_override = _style(key in TREES,key=="Spruce",grove,key=="Birch",karst)
		_detail(node,key)
		if key in SMALL:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
	_instances.clear()

func _specks(parent:Node3D) -> void:
	# Snow falls in a single camera-local batch over both land and sea.
	if _zone in [2,11]: return
	if not _dust.has(_zone):
		var rng := RandomNumberGenerator.new()
		rng.seed = 1982+_zone*241
		var field := MultiMesh.new()
		field.transform_format = MultiMesh.TRANSFORM_3D
		field.use_custom_data = true
		field.mesh = QuadMesh.new()
		field.instance_count = [246,157,0,169,231,275,302,223,297,315,440,0][_zone]
		field.custom_aabb = AABB(Vector3(-29,-1,-29),Vector3(58,10,58))
		for i in field.instance_count:
			var p := Vector3(rng.randf_range(-24.,24.),0,rng.randf_range(-24.,24.))
			field.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
			field.set_instance_custom_data(i,Color(rng.randf(),0.,0.,1.))
		var look := ShaderMaterial.new()
		look.shader = DRIFT
		look.set_shader_parameter("zone",_zone)
		look.set_shader_parameter("light",POLLEN[_zone])
		field.mesh.material = look
		_dust[_zone]=field
	var node := MultiMeshInstance3D.new()
	node.name = "Drift"
	node.multimesh = _dust[_zone]
	_detail(node,"Drift")
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func _rand(a:float,b:float) -> float:
	return _rng.randf_range(a,b)

# Original tufts and petals predate the roads. Reuse those draws on the
# margins of the forest trail, preserving the random stream and colliders.
func _forest_bank61(p:Vector2,width:float)->Vector2:
	var d:=Roads.distance(p,road_bits,road_edges,false)
	var margin:=.94+1.1*width
	if d>=margin:return p
	var horizontal:=road_bits & (Roads.E if p.x>=0. else Roads.W)
	var z:=Roads.bend(p.x,road_edges.x if p.x>=0. else road_edges.y,false)
	var x:=Roads.bend(p.y,road_edges.z if p.y>=0. else road_edges.w,false)
	var along_x:=horizontal!=0 and (not (road_bits & (Roads.S if p.y>=0. else Roads.N)) or absf(p.y-z)<absf(p.x-x))
	for side in [1.,-1.]:
		var gap:float=side*(margin+.43*d)
		var q:=Vector2(p.x,z+(gap if p.y>z else -gap)) if along_x else Vector2(x+(gap if p.x>x else -gap),p.y)
		if maxf(absf(q.x),absf(q.y))>23.91 or Roads.distance(q,road_bits,road_edges,false)<margin-.001:continue
		if not _on_land(q) or absf(q.y-_river(q.x))<1.58:continue
		if _clear_bank61(q,width):return q
	return Vector2.INF

func _clear_bank61(p:Vector2,width:float)->bool:
	for item:Vector2 in _specials:
		if item.distance_squared_to(p)<pow(1.16+.53*width,2):return false
	for rock:Vector3 in _blocked:
		if p.distance_squared_to(Vector2(rock.x,rock.y))<pow(rock.z+.42*width,2):return false
	for bridge:Transform3D in _instances.get("Bridge",[]):
		var rel:=bridge.affine_inverse()*Vector3(p.x,0.,p.y)
		if absf(rel.x)<1.01+width*.61 and absf(rel.z)<3.31+width*.41:return false
	return true

func _piece(key:String, p:Vector2, yaw:=0., width:=1., height:=1., y:=0.) -> void:
	if _area>=0 and key in SMALL and ((_area==0 and Workshop.clip_grass(_world+p)) or NetYards.clear_at(_world+p)):return
	if _area==8 and not _hub and road_bits and key in ["Sedge","Petals","Rush"]:
		p=_forest_bank61(p,width)
		if not p.is_finite():return
	var basis := Basis(Vector3.UP,yaw).scaled_local(Vector3(width,height,width))
	if not _instances.has(key):
		_instances[key]=[]
	if _relief_tile:
		var foot:=_world+p
		y+=_relief_tile.sample(foot) if maxf(absf(p.x),absf(p.y))<26. else elevation(foot)
		if key in SMALL:
			var ix:=clampi(roundi(p.x*.5)+13,1,25)
			var iz:=clampi(roundi(p.y*.5)+13,1,25)
			basis=Basis(Quaternion(Vector3.UP,_relief_tile.normal(iz*27+ix)))*basis
	_instances[key].append(Transform3D(basis,Vector3(p.x,y,p.y)))

func _place(key:String, p:Vector2, s:float, vertical:=1.) -> void:
	_piece(key,p,_rand(0.,TAU),s,s*vertical)

func _on_land(p:Vector2) -> bool:
	return not _coast or is_land.call(p+_world)

func _open(p:Vector2, radius:float) -> bool:
	if maxf(absf(p.x),absf(p.y))+radius>HALF-1.10: return false
	if road_bits and not _hub and Roads.distance(p,road_bits,road_edges,false)<1.29+radius:return false
	if _area==10:
		var rel:Vector2=_world+p-relief.geo.anchors[10]
		if absf(rel.y-relief.channel(rel.x))<radius+2.68:return false
	if _hub:
		if p.length()<16.+radius or minf(absf(p.x),absf(p.y))<3.+radius: return false
	elif p.length()<1.66+radius:
		return false
	for mark:Vector2 in _specials:
		if mark.distance_squared_to(p)<pow(3.11+radius,2): return false
	for rock:Vector3 in _blocked:
		if p.distance_squared_to(Vector2(rock.x,rock.y))<pow(rock.z+radius+1.66,2): return false
	if _coast:
		if not _on_land(p):return false
		for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			if not _on_land(p+dir*radius):return false
	return true

func _register(p:Vector2,radius:float,span:=Vector2.ZERO) -> void:
	# Round contact for trunks and boulders. Broken walls use a capsule-like
	# set of overlapping circles so the player can walk right up to a face.
	if span==Vector2.ZERO:
		_blocked.append(Vector3(p.x,p.y,radius))
	else:
		var r := radius-span.length()
		for q in [p-span,p,p+span]:
			_blocked.append(Vector3(q.x,q.y,r))
	var stamp:int = 13 if radius<.83 else (21 if radius<1.46 else 29)
	var texel:=Vector2i(((p+Vector2(24,24))*4.).round())
	_mask.blend_rect(_occlusion[stamp],Rect2i(0,0,stamp,stamp),texel-Vector2i.ONE*(stamp>>1))

# The same world-space river curve is used for reeds, fords and shallow water.
func _river(x:float) -> float:
	var w := x+_world.x
	var z := 9.2+sin(w*.074)*8.6+sin(w*.271)*1.20+sin(w*.015)*17.
	return fposmod(z-_world.y+42.,84.)-42.

func _riverbanks() -> void:
	if _hub or _zone in [1,2,3,10,11]: return
	var slope := 0.
	for attempt in 5:
		var x := _rand(-14.6,14.6)
		var z := _river(x)
		if absf(z)>18.: continue
		var point:=Vector2(x,z)
		if not _open(point,1.3): continue
		slope = atan2(_river(x+1.)-_river(x-1.),2.)
		var depth:=1.52 if _zone==9 else 1.16
		var direction:=Vector2(-sin(slope),cos(slope))
		var length:=3.5*depth
		if _coast and (not _on_land(point+direction*length) or not _on_land(point-direction*length)):continue
		_piece("Bridge",point,-slope,depth,.63)
		for edge in [-1,1]:
			var end:Vector2=point+direction*3.13*depth*edge+Vector2(cos(slope),sin(slope))*1.17*depth
			if _open(end,.30):
				_register(end,.30)
				_piece("Torch",end,-slope,.69,.65)
		break
	for j in 35:
		var x:=_rand(-22.8,22.8)
		var offset:=_rand(1.78,2.95)+(.86 if _zone==9 else 0.)
		var patch:=Vector2(x,_river(x)+offset*(1 if j%2==0 else -1))
		if absf(patch.y)>23. or not _on_land(patch):continue
		_place("Rush" if j%4==0 else "Sedge",patch,_rand(.34,.72))
		if _zone==9 or j%3==0:
			var pad:=Vector2(x,_river(x)+_rand(-1.25,1.25))
			if absf(pad.y)<23. and _on_land(pad):_place("Lily",pad,_rand(.47,1.24))

func _scatter() -> void:
	var desired:int = [28,22,21,19,30,37,32,17,29,25,24,24][_zone]
	if _hub: desired = roundi(desired*.65)
	if Outcrops.LANDSCAPES.has(_area):desired=maxi(4,desired-(7 if _hub else 11))
	if _area>=0:desired=maxi(0,desired-(3 if _hub else 5))
	if _area in [7,10]:desired=0
	elif _area==15:desired=3 if _hub else 6
	# Two column bases, with enough room to walk under the arch.
	if not _hub and _zone in [2,3,8] and _area not in [13,29]:
		_arc()
	if not _hub and _zone==1:
		_tracks()
	var placed:=0
	for attempt in desired*5:
		if placed>=desired:break
		var p := Vector2(_rand(-22.4,22.4),_rand(-22.4,22.4))
		if _zone not in [1,2,3,10] and absf(_river(p.x)-p.y)<(4.5 if _zone==9 else 2.95): continue
		var key := _feature(placed)
		var yaw := _rand(-.72,.38)
		var size := _rand(.74,1.18)
		var r := .68*size
		match key:
			"Birch","Gnarled","Spruce":
				yaw = _rand(-PI,PI)
				r = .49*size
			"Ridge":
				size *= .73
				r = 1.97*size
			"Furnace","Throne","Skiff","Wall","Anvil":
				size *= .78
				r = 2.11*size
			"Cart","Glacier","Bell":
				r = 1.35*size
			"Brazier","Salt":
				r = .89*size
			"Needle","Runestone","Pillar","Quartz":
				r = .62*size
		if not _open(p,r):continue
		var across := Vector2(cos(yaw),-sin(yaw))
		var span := 0.
		match key:
			"Ridge","Skiff","Wall","Throne": span=.55
			"Bell","Cart","Glacier": span=.38
		_register(p,r,across*(r*span))
		placed += 1
		var h:=size*_rand(.71,1.08)
		if key=="Ridge": h*=_rand(.51,1.68)
		if key=="Glacier": h*=_rand(.67,1.29)
		if key=="Wall": h*=_rand(.29,.92)
		_piece(key,p,yaw,size,h)
		var front := Vector2(-across.y,across.x)
		if key=="Wall":
			if _zone==10:
				_piece("Gear",p+front*.57*size,yaw,.63*size,.63*size,2.93*h)
			elif h>.5:
				_piece("Vexillum",p+front*.61*size,yaw,size,h)
		elif key=="Ridge" and _on_land(p+front*size*.73):
			if _zone in [1,10]:
				_piece("Quartz" if _zone==1 else "Cinder",p+front*size*.73,yaw,.77*size,1.1*h)
			elif _zone==11:
				_piece("Glacier",p-across*.46*size,yaw,.66*size,1.18*h)
		elif key=="Pillar" and _zone==2:
			_piece("Torch",p+front*.55*size,yaw,.52*size,.78*h)
		elif key=="Crate":
			_piece("Crate",p,yaw+.21,.74*size,.67*h,.97*h)
		# Sprays of fungi, heather and scree keep props visually anchored.
		for j in _rng.randi_range(2,5):
			var root := p+Vector2.from_angle(_rand(0.,TAU))*_rand(.36,1.29)*r
			if not _on_land(root):continue
			var detail := "Rubble"
			if _zone in [0,4,5,6,7,8,9] and j!=0:
				detail="Mycelium" if j==2 and _zone in [5,6,8,9] else "Fern"
			_place(detail,root,_rand(.57,1.11))

func _feature(i:int) -> String:
	# The first prop is a local landmark. Later props follow the biome.
	match _area:
		13:return "Ridge" if i%3 else "Quartz"
		29:return "Gnarled" if i%6==4 else ("Needle" if i%3 else "Ridge")
		30:return "Ridge" if i%3 else ("Furnace" if i%2 else "Brazier")
	if i==0:
		return ["Cart","Cart","Bell","Throne","Runestone","Bell","Needle","Cart","Needle","Skiff","Furnace","Glacier"][_zone]
	var x:=_rng.randf()
	match _zone:
		0: return "Birch" if x<.61 else ("Spruce" if x<.77 else "Ridge")
		1: return "Ridge" if x<.46 else ("Quartz" if x<.83 else "Crate")
		2: return "Pillar" if x<.28 else ("Crate" if x<.59 else ("Wall" if x<.87 else "Brazier"))
		3: return "Pillar" if x<.47 else ("Needle" if x<.77 else "Wall")
		4: return "Birch" if x<.62 else ("Spruce" if x<.87 else "Ridge")
		5: return "Spruce" if x<.71 else ("Gnarled" if x<.86 else "Ridge")
		6: return "Gnarled" if x<.58 else ("Spruce" if x<.82 else "Runestone")
		7: return "Birch" if x<.42 else ("Ridge" if x<.89 else "Gnarled")
		8: return "Spruce" if x<.55 else ("Birch" if x<.84 else "Needle")
		9: return "Salt" if x<.42 else ("Gnarled" if x<.81 else "Runestone")
		10: return "Ridge" if x<.48 else ("Wall" if x<.70 else ("Brazier" if x<.91 else "Furnace"))
		_: return "Glacier" if x<.52 else ("Spruce" if x<.86 else "Ridge")

func _arc() -> void:
	for i in 12:
		var p:= Vector2(_rand(-15.,15.),_rand(-16.,16.))
		var yaw:= _rand(-.67,.68)
		var d:=Vector2(cos(yaw),-sin(yaw))*2.43
		if not _on_land(p) or (_zone==8 and absf(_river(p.x)-p.y)<4.): continue
		if _open(p-d,.73) and _open(p+d,.73):
			_register(p-d,.73)
			_register(p+d,.73)
			_piece("Arch",p,yaw)
			return

func _tracks() -> void:
	var x:=_rand(-14.,14.)
	var yaw:=_rand(-.38,.38)
	var along:=Vector2(sin(yaw),cos(yaw))
	for i in range(-4,5):
		var p:=Vector2(x,0.)+along*4.*i
		if _on_land(p) and _on_land(p+along*2.) and _on_land(p-along*2.):
			_piece("Rails",p,yaw,1.,.51)

func _groundcover() -> void:
	var count:int=[136,67,62,54,143,133,109,161,139,112,92,76][_zone]
	for i in count:
		var p:=Vector2(_rand(-23.91,23.91),_rand(-23.91,23.91))
		if _hub and (p.length()<16. or minf(absf(p.x),absf(p.y))<2.86): continue
		if not _on_land(p):continue
		if _zone in [1,2,3,10,11]:
			var piece:="Rubble"
			if _zone==10 and i%3==0:piece="Cinder"
			if _zone==11 and i%4==0:piece="Glacier"
			if _zone==1 and i%5==1:piece="Quartz"
			if _zone in [2,3] and i%4==1:piece="Sedge"
			var size:=_rand(.29,.91)
			if piece in ["Quartz","Glacier"]:size*=.16
			_place(piece,p,size)
			continue
		if absf(p.y-_river(p.x))<1.58:continue
		_place("Sedge",p,_rand(.64,1.49))
		if i%2==0:
			var detail:="Fallen" if _zone in [0,5,6] else "Petals"
			if _zone==9:detail="Rush"
			_place(detail,p,_rand(.47,1.14),.49 if detail=="Rush" else 1.)

func _plant(key:String,p:Vector2,s:float):
	if road_bits and Roads.distance(p,road_bits,road_edges,_hub)<1.2+s*.42:return
	if not _on_land(p) or absf(p.x)>23.8 or absf(p.y)>23.8:return
	for bridge:Transform3D in _instances.get("Bridge",[]):
		var rel:=bridge.affine_inverse()*Vector3(p.x,0.,p.y)
		if absf(rel.x)<1.01+s*.61 and absf(rel.z)<3.31+s*.41:return
	_place(key,p,s,_rand(.85,1.31))
	var texel:=Vector2i(((p+Vector2(24,24))*4.).round())
	_mask.blend_rect(_occlusion[9],Rect2i(0,0,9,9),texel-Vector2i.ONE*4)

# Southern woodland track. Use the same wind-driven batches at every
# setting and leave the resource, bridge and particle random streams alone.
func _forest_verge62(seed_id:int):
	var growth:=RandomNumberGenerator.new()
	growth.seed=seed_id*4721+62
	for side in [-1.,1.]:
		var z:=growth.randf_range(-22.5,-21.)
		var end:=22.8 if road_bits & Roads.S else -1.8
		while z<end:
			var inset:=growth.randf_range(2.19,3.01)
			# Low grass on the tread side, taller bushes in the lee. Sedges
			# replace flowers by the water. Vary the breaks on opposite banks.
			var bloom:=growth.randf()<.32
			for j in 3:
				var u:=z+growth.randf_range(-.5,.5)+(j-1)*1.10
				var x:=Roads.bend(u,road_edges.z if u>=0. else road_edges.w,false)
				var p:=Vector2(x+side*(inset+growth.randf_range(.69,1.46) if j==1 else inset),u)
				var size:=growth.randf_range(.88,1.28)
				var water:=absf(u-_river(p.x))
				if absf(u)>22.8 or water<1.78 or not _on_land(p):continue
				if Roads.distance(p,road_bits,road_edges,false)<1.+1.13*size or not _clear_bank61(p,size):continue
				var key:="Brush" if j==1 else "Meadow"
				if water<5.:key="Sedge"
				elif j==2 and bloom:key="Blossoms"
				_piece(key,p,growth.randf_range(0.,TAU),size,size*growth.randf_range(.95,1.4))
				var texel:=Vector2i(((p+Vector2(24,24))*4.).round())
				_mask.blend_rect(_occlusion[9],Rect2i(0,0,9,9),texel-Vector2i.ONE*4)
			z+=growth.randf_range(3.1,5.3)

# The trail and the bottom of the wash split and rejoin. On each side
# follow the outer lip of both, leaving the second line open to walkers.
func _turn_verge63(seed_id:int):
	var dry:=_area==10
	var growth:=RandomNumberGenerator.new()
	growth.seed=seed_id*4691+63
	if dry and not _meshes.has("Field_yucca"):
		_meshes["Field_yucca"]=preload("res://wild/scenery/forms.gd").new().make("yucca")
	var haul:=dry and _world.x<=relief.geo.anchors[10].x
	var end:=22.8 if haul or road_bits & Roads.E else .4
	for side:float in [-1.,1.]:
		var x:=growth.randf_range(-22.4,-21.)
		while x<end:
			var depth:=growth.randf_range(2.25,3.34)
			var flowers:=growth.randf()<.34
			for j in 3:
				var u:=x+(j-1)*growth.randf_range(.84,1.62)
				if u < -22.8 or u>end or (_hub and absf(u)<16.):continue
				var size:=growth.randf_range(.79,1.26)
				if haul and j==1:size*=1.21
				var lip:=Roads.bend(u,road_edges.x if u>=0. else road_edges.y,_hub)
				var edge:=side*lip+depth
				if dry:
					var wash:=relief.channel(_world.x+u-relief.geo.anchors[10].x)
					edge=maxf(edge,side*wash+2.72+size+(depth-2.25)*.94)
				if j==1:edge+=growth.randf_range(.53,1.48)
				var p:=Vector2(u,side*edge)
				if not _on_land(p) or not _clear_bank61(p,size):continue
				if not dry and absf(p.y-_river(u))<1.78:continue
				if Roads.distance(p,road_bits,road_edges,_hub)<1.+1.13*size:continue
				var idx:=(roundi(p.y*.5)+13)*27+roundi(u*.5)+13
				if _relief_tile.normal(idx).y<.81:continue
				var key:="Brush" if j==1 else ("Blossoms" if j==2 and flowers else "Meadow")
				if dry:
					key="Field_yucca" if j==1 or (haul and j==2 and flowers) else "Field_scree"
				_piece(key,p,growth.randf_range(0.,TAU),size,size*growth.randf_range(.9,1.35))
				var texel:=Vector2i(((p+Vector2(24,24))*4.).round())
				_mask.blend_rect(_occlusion[9],Rect2i(0,0,9,9),texel-Vector2i.ONE*4)
			x+=growth.randf_range(2.65,4.05) if haul else growth.randf_range(3.14,5.12)

func _botany(seed_id:int):
	# A separate stream preserves every old resource, collider, and route.
	_rng.seed=seed_id*48271+17
	for plate:Transform3D in _instances.get("Ridge",[]):
		var origin:=plate.origin
		var size:=plate.basis.get_scale()
		_piece("Bedrock",Vector2(origin.x,origin.z),plate.basis.get_euler().y,size.x,size.y)
	if _zone in [1,2,3,10,11]:
		# Hardy flowers around the squares, even in otherwise barren regions.
		if not _hub:return
	else:
		var pockets:int=[27,53,71,81][quality]
		if _hub:pockets/=2
		for i in pockets:
			var p:=Vector2(_rand(-23.,23.),_rand(-23.,23.))
			if _hub and (p.length()<15.6 or minf(absf(p.x),absf(p.y))<2.8):continue
			# Along the river place continuous thickets, leaving bridge ends clear.
			var river:=_river(p.x)
			if not _hub and i%3==0 and absf(river)<18.:
				p.y=river+(_rand(3.41,4.52) if _zone==9 else _rand(2.35,3.54))*(1. if i%2 else -1.)
			if absf(p.y-river)<1.76:continue
			var ring:=Vector2.from_angle(_rand(0.,TAU))
			_plant("Meadow",p,_rand(.84,1.64))
			_plant("Blossoms" if i%3==0 else "Brush",p+ring*.44,_rand(.73,1.19))
			if quality>0:_plant("Meadow",p-ring*.88,_rand(.71,1.27))
		for tree in TREES:
			for trunk:Transform3D in _instances.get(tree,[]):
				var root:=Vector2(trunk.origin.x,trunk.origin.z)
				var side:=Vector2.from_angle(_rand(0.,TAU))
				_plant("Brush",root+side*.48,_rand(.96,1.61))
				if quality>0:_plant("Blossoms",root-side*.83,_rand(.64,1.12))
	if _hub:
		# Small borders hug the lamp bases and frontages, well off the street.
		for x in [-1.,1.]:
			for z in [-1.,1.]:
				var p:=Vector2(x*2.88,z*5.64)
				_plant("Brush",p,.86)
				_plant("Blossoms",p+Vector2(.16*x,.21*z),.87)
				_plant("Blossoms",p+Vector2(.08*x,1.17*z),.68)
				for k in 6:
					var v:=Vector2(x*(2.63+_rand(.15,.83)),z*(7.19+.84*k))
					_plant("Brush" if k%2 else "Meadow",v,.77)
					if k%3==1:_plant("Blossoms",v,1.24)

# Two reusable procedural meshes, built once rather than per patch.
func _sedge() -> ArrayMesh:
	var source:=RandomNumberGenerator.new()
	source.seed=4775
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 61:
		var theta:=source.randf_range(0.,TAU)
		var d:=Vector3(cos(theta),0,sin(theta))
		var across:=Vector3(-d.z,0,d.x)*source.randf_range(.018,.056)
		var bend:=source.randf_range(.041,.20)
		var foot:=Vector3(source.randf_range(-.87,.87),-.024,source.randf_range(-.61,.61))
		var h:=source.randf_range(.074,.36)
		var tip:=foot+Vector3.UP*h*1.17+d*bend*1.17
		var tint:=Color("8fac4a").lerp(Color("b2a963"),source.randf())
		s.set_uv(Vector2(4,0))
		s.set_normal((Vector3.UP+d*.54).normalized())
		s.set_color(tint.darkened(.53))
		s.add_vertex(foot-across)
		s.add_vertex(foot+across)
		s.set_color(tint.lightened(.084))
		s.add_vertex(tip)
	return s.commit()

func _face(s:SurfaceTool,pts:Array,col:Color,kind:int=0) -> void:
	var a:Vector3=pts[0]
	var b:Vector3=pts[1]
	var c:Vector3=pts[2]
	var normal:Vector3=(b-a).cross(c-a).normalized()
	s.set_normal(normal)
	s.set_color(col)
	s.set_uv(Vector2(kind,0))
	for i in [0,2,1,0,3,2]:
		s.add_vertex(pts[i])

func _block(s:SurfaceTool, p:Vector3, half:Vector3, tint:Color) -> void:
	var u:=Vector3.UP*half.y
	var x:=Vector3.RIGHT*half.x
	var z:=Vector3.BACK*half.z
	_face(s,[p+u-x+z,p+u+x+z,p+u+x-z,p+u-x-z],tint.lightened(.06))
	for d in [-1,1]:
		var f:Vector3=p+z*d
		var r:Vector3=p+x*d
		_face(s,[f-u-x*d,f-u+x*d,f+u+x*d,f+u-x*d],tint)
		_face(s,[r-u+z*d,r-u-z*d,r+u-z*d,r+u+z*d],tint.darkened(.09))

func _arch() -> ArrayMesh:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone:=Color("ad937f")
	for side in [-1,1]:
		var base:=Vector3(side*2.43,0,0)
		_block(s,base+Vector3.UP*.13,Vector3(.79,.18,.79),stone.darkened(.33))
		_block(s,base+Vector3.UP*.40,Vector3(.68,.09,.68),stone)
		for tier in 5:
			_block(s,base+Vector3.UP*(.79+.61*tier),Vector3(.47,.295,.46),stone.darkened(.14*(tier%2)))
		_block(s,base+Vector3.UP*3.59,Vector3(.71,.11,.67),stone.lightened(.12))
		_block(s,base+Vector3.UP*3.77,Vector3(.61,.07,.63),stone.darkened(.28))
	for i in 15:
		var t:=PI*i/15.+.004
		var u:=PI*(i+1)/15.-.004
		var j:=Vector3(cos(t),sin(t),0)
		var k:=Vector3(cos(u),sin(u),0)
		var center:=Vector3(0,3.83,0)
		var a:=center+j*(1.71 if i==7 else 1.99)
		var b:=center+k*(1.71 if i==7 else 1.99)
		var c:=center+k*(3.11 if i==7 else 2.92)
		var d:=center+j*(3.11 if i==7 else 2.92)
		var f:=Vector3.BACK*(.63 if i==7 else .48)
		var col:=stone.darkened(.09*(i%3))
		_face(s,[a+f,d+f,c+f,b+f],col)
		_face(s,[a-f,b-f,c-f,d-f],col)
		_face(s,[c+f,d+f,d-f,c-f],col.lightened(.12))
		_face(s,[a+f,b+f,b-f,a-f],col.darkened(.29))
		_face(s,[d+f,a+f,a-f,d-f],col)
		_face(s,[b+f,c+f,c-f,b-f],col)
	return s.commit()
