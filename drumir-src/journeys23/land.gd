extends Node3D
# Directions run from the southern starting street towards the north.
# One character corresponds to an architectural family flanking a street.
# e.g. a garden, a workshop, an open colonnade, an ore crusher or a quay.
const PLANS=[
	["rmgg","nmhr","kkwg","ahoj","wjpk","armv","nomh"],
	["phjw","pjwo","slnh","jbsa","orrk","gupm","njwk"],
	["wkhn","ajop","krsh","mugl","hbws","jgkh","bkop"],
	["djch","jwpl","kobn","awlp","tnls","sgro","bdmg"],
	["rmvm","gmrw","avom","grku","lvru","wmon","mjvg"],
	["ovrr","gvvo","mbor","ruvg","guwm","kvom","vumr"],
	["uumg","wrmu","ogpu","mkmr","upvg","oguv","pnvr"],
	["pvum","grpw","pukp","jkpn","owmg","pbku","sndw"],
	["shnd","coct","wlhd","asnc","dkln","sjbo","obnt"],
	["obdl","hnjt","abjs","oabc","nlos","btan","lobd"],
	["ckwt","nctk","gtdl","otsh","akgn","bnot","cstd"],
	["lcot","dsca","ntol","wkcn","dthb","ocbn","odbl"],
]
const SIDES=[
	["wkgk","gmwk","rkhw","kjha","lgkn","knwr","kowb"],
	["ssnl","sdco","snsh","shln","ocwb","nsmk","kowb"],
	["phjo","pjop","wjpa","pnbo","ahjc","npjo","kowb"],
	["bvoo","omvv","orua","vngo","sobv","vawj","kowb"],
	["hwhs","nhaj","dshk","nhpd","wkal","nosh","kowb"],
	["gukp","mskw","phwk","glwp","uopn","bwrk","kowb"],
]
# 0 dirt, 1 rails, 2 canal, 3 paved procession path, 4 moss.
const SURFACES=[1,2,0,3,1,4,2,2,3,3,1,3]
const MOODS=[
	Vector3(1.04,.96,.86),Vector3(.76,.88,1.04),Vector3(1.03,.89,.79),Vector3(.93,.89,.86),
	Vector3(.86,.91,1.02),Vector3(.74,1.03,1.06),Vector3(.75,.88,1.07),Vector3(.84,.92,1.05),
	Vector3(.95,.96,1.02),Vector3(.99,.94,.85),Vector3(1.05,.85,.76),Vector3(.83,.92,1.03),
]
const TOOLS=["gears","pipes","signal","trap","forge","bridge","search","ward"]
const Studio=preload("res://journeys23/landmarks.gd")
const FLOOR=preload("res://journeys23/avenue.gdshader")
const SCENERY=preload("res://journeys23/street.gdshader")
const PLANK=preload("res://abbey/wild/weathered_planks_diff.webp")
const BRICK=preload("res://abbey/stone/castle_brick_01_diff.webp")
const ROCK=preload("res://abbey/stone/mossy_rock_diff.webp")
const RELIEF=preload("res://abbey/stone/mossy_rock_nor_gl.webp")

var blocks:Array=[]
var selected:=Vector2.INF
var _scenery:=ShaderMaterial.new()
var _tools:=ShaderMaterial.new()
var _ground:=ShaderMaterial.new()
var _stored:={}
var _squares:=[]
var _visible:={}
var _last:=Vector2.INF
var _goal:=Vector2.ZERO
var _mode:=0
var _tiles:={}
var _palette:Vector3
var _march:Dictionary={}
var _window:=Vector4.ZERO

func build(t,chapter:int,branch:int):
	_march=t.company.march.members
	var row_set:Array=PLANS[chapter]
	_mode=SURFACES[chapter]
	_palette=MOODS[chapter]
	if chapter==2 and branch in range(6):
		row_set=SIDES[branch]
		_mode=[1,3,2,4,0,1][branch]
	if chapter==1 and branch==0:_mode=0
	_floor(chapter)
	_tools.shader=preload("res://stage23/stage.gdshader")
	_tools.set_shader_parameter("planks",PLANK)
	_tools.set_shader_parameter("rock",ROCK)
	_tools.set_shader_parameter("relief",RELIEF)
	_scenery.shader=SCENERY
	_scenery.set_shader_parameter("wood",PLANK)
	_scenery.set_shader_parameter("rough",RELIEF)
	_scenery.set_shader_parameter("stone",ROCK if chapter in [0,4,5,6,7] else BRICK)
	_scenery.set_shader_parameter("mood",_palette)
	# The four diagonal lots leave every road clear for a full 11.2 metres.
	for row in 8:
		for col in 8:
			var cell:=Vector2(col-3.5,3.5-row)*32.
			var code:=col*137+row*83+chapter*73+maxi(branch,0)*41
			var seq:String=row_set[mini(row,6)]
			var tile:=seq.substr((code+col/2+row*col)%4,1)
			var split:=code%3==0
			if split:
				var other:=seq.substr((code+col/2+row*col+1)%4,1)
				for s in [-1,1]:
					_lot(cell+Vector2(5.524*s,5.524*s*(1 if (code%4)<2 else -1)),tile if s==1 else other,.984,code+s)
			else:
				_lot(cell,tile,2.14,code)
	# Shallow, walkable roadside cover. Even the tallest grasses reach only
	# the knees. Only the raised architecture above goes into the path grid.
	for row in 7:
		for col in 7:
			var center:=Vector2(col-3,3-row)*32.
			var j:=(chapter*13+col*5+row*7+col*row)%3
			_squares.append([center,"verge"+str(j),1.,float((col+row*3)%2)*PI,1.])
			var sector:=Vector2i((center/32.).floor())
			if not _tiles.has(sector):_tiles[sector]=[]
			_tiles[sector].append(_squares.size()-1)
	# All geometry is shared per type. Load only nearby instances.
	focus(Vector2(-96,96))

func _lot(center:Vector2,key:String,scale_xz:float,code:int):
	var size:=Vector2.ONE*9.7*scale_xz
	if not key in "hwlsdnbocgrmvuakjpt":key="o"
	blocks.append(Rect2(center-size*.5,size))
	_squares.append([center,key,scale_xz,(code%4)*PI*.5,.86+(code%5)*.083])
	var sector:=Vector2i((center/32.).floor())
	if not _tiles.has(sector):_tiles[sector]=[]
	_tiles[sector].append(_squares.size()-1)

func _floor(chapter:int):
	_ground.shader=FLOOR
	_ground.set_shader_parameter("phase",float(chapter)*.815)
	_ground.set_shader_parameter("mood",_palette)
	_ground.set_shader_parameter("surface",_mode)
	_ground.set_shader_parameter("stone_n",RELIEF)
	_ground.set_shader_parameter("boards",PLANK)
	var soil:=preload("res://abbey/wild/forest_floor_diff.webp")
	var walk:=preload("res://abbey/wild/grass_path_3_diff.webp")
	if _mode==3:
		soil=preload("res://abbey/stone/rock_tile_floor_diff.webp")
		walk=preload("res://abbey/stone/monastery_stone_floor_diff.webp")
	elif _mode!=0:
		soil=ROCK
		walk=preload("res://abbey/stone/rock_tile_floor_diff.webp")
	_ground.set_shader_parameter("ground",soil)
	_ground.set_shader_parameter("walk",walk)
	var plane:=PlaneMesh.new()
	plane.size=Vector2(284.,284.)
	var label:=MeshInstance3D.new()
	label.name="Avenue"
	label.mesh=plane
	label.position.y=-.011
	label.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.material_override=_ground
	add_child(label)

func _mesh(key:String)->MeshInstance3D:
	if not _stored.has(key):
		var workshop:=Studio.new()
		workshop.rng.seed=key.hash()
		if key in TOOLS:workshop.object(key)
		elif key.begins_with("verge"):workshop.verge(_mode)
		else:workshop.district(key)
		_stored[key]=workshop.finish()
	var art:=MeshInstance3D.new()
	art.mesh=_stored[key]
	art.material_override=_tools if key in TOOLS else _scenery
	add_child(art)
	return art

func prop(kind:String,at:Vector2)->Node3D:
	if kind not in TOOLS:return null
	var art:=_mesh(kind)
	art.position=Vector3(at.x,.016,at.y)
	art.rotation.y=.56
	return art

# One additional uniform, no shader variant or extra transparent pass.
# Keep the existing opening when travelling alone. A follower is always
# read from the live roster, including while the hero stands still.
func _company(pos:Vector2):
	var ends:=Vector4.ZERO
	var i:=0
	for m in _march.values():
		if not is_instance_valid(m.node) or not m.node.visible:continue
		var point:Vector3=m.node.position
		var offset:=Vector2(point.x,point.z)-pos
		if offset.length_squared()>36.:continue
		ends[i]=offset.x
		ends[i+1]=offset.y
		i+=2
		if i==4:break
	if ends!=_window:
		_window=ends
		_scenery.set_shader_parameter("followers",ends)

func focus(pos:Vector2):
	if not _march.is_empty() or _window!=Vector4.ZERO:_company(pos)
	_scenery.set_shader_parameter("hero",pos)
	_tools.set_shader_parameter("visitor",Vector3(pos.x,0.,pos.y))
	if _goal!=selected:
		_goal=selected
		var p:=_goal if _goal.is_finite() else Vector2.ONE*200.
		_ground.set_shader_parameter("destination",p)
		_scenery.set_shader_parameter("goal",p)
	if _last.distance_squared_to(pos)<9.:return
	_last=pos
	# Corner-to-corner play never instantiates the whole district at once.
	for idx in _visible.keys():
		if pos.distance_squared_to(_squares[idx][0])>60.*60.:
			_visible[idx].hide()
			_visible[idx].queue_free()
			_visible.erase(idx)
	var sector:=Vector2i((pos/32.).floor())
	for x in range(sector.x-2,sector.x+3):
		for y in range(sector.y-2,sector.y+3):
			for idx in _tiles.get(Vector2i(x,y),[]):
				if _visible.has(idx):continue
				var row:Array=_squares[idx]
				var radius:=29. if str(row[1]).begins_with("verge") else 49.
				if pos.distance_squared_to(row[0])>radius*radius:continue
				var art:=_mesh(row[1])
				art.position=Vector3(row[0].x,0.,row[0].y)
				art.rotation.y=row[3]
				art.scale=Vector3(row[2],row[4],row[2])
				_visible[idx]=art
