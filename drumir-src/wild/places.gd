extends RefCounted

# Public coordinates are in metres relative to the settlement centre. Materials
# and immutable geometry are reused when streamed cells leave and come back.
const Models=preload("res://wild/places/models.gd")
const Outposts=preload("res://wild/places/outposts34.gd")
const Harbours=preload("res://wild/places/harbours.gd")
const Front=preload("res://districts/architecture.gd")
const Parade=preload("res://districts/procession.gd")
const Stall=preload("res://districts/trade_stalls.gd")
const Wards=preload("res://districts/wards.gd")
const Plans=preload("res://districts/plans.gd")
const SHAFT=preload("res://wild/places/beam.gdshader")
const Geo=preload("res://wild/geo.gd")
# New mainland settlements reuse the coats of arms, roofs and stonework
# of related cultures. The settlement layout and its collision stay unique.
const PATRONS=[2,7,13,10,0,5,16,15,18]
const STEP_BACK=1.62
const WALL=preload("res://city/district.gdshader")
const STONE=preload("res://abbey/stone/castle_brick_01_diff.webp")
const RELIEF=preload("res://abbey/stone/castle_brick_01_nor_gl.webp")
const TIMBER=preload("res://abbey/wild/weathered_planks_diff.webp")
const PORES=preload("res://abbey/stone/rock_tile_floor_diff.webp")
const CITIES=[0,3,5,9,10,11,14,16,18,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35]
const PLANS=[
	"spire cottage stall croft hall bastion cottage spire stall cottage banner pavilion",
	"stockade tent tent stall pit stockade ruin banner",
	"bastion bastion stockade tent stockade bastion banner stockade",
	"hall spire pavilion stall spire bastion shrine hall spire cottage cottage croft",
	"tent tree stall croft tree tent",
	"tree hall stall pavilion spire cottage tree tree cottage mill croft cottage",
	"ruin shrine tent tree ruin tree ruin",
	"mill cottage croft stall tent stockade",
	"stockade tree tent banner pit ruin tent stockade",
	"barge cottage stall barge hall mill barge cottage pavilion spire stall cottage",
	"forge bastion pit stall forge pit hall forge cottage pit bastion tent",
	"cottage spire shrine stall spire cottage bastion hall pavilion cottage cottage tent",
	"pit forge tent pit mill stockade pit cottage stall tent",
	"geode shrine ruin tent geode ruin geode",
	"beacon barge stall barge hall mill cottage barge stall cottage banner barge",
	"spire ruin shrine tent shrine spire ruin",
	"stars spire pavilion cottage hall stars cottage spire hall shrine croft banner",
	"shrine tree ruin tent tree stockade banner",
	"temple pavilion shrine stall spire temple pavilion shrine spire tree croft banner",
	"bastion ruin stockade shrine ruin bastion stockade",
	"clock shrine ruin pavilion spire clock ruin shrine",
	"barge cottage nets stall mill hall cottage nets barge stall banner barge",
	"derrick forge stall barge forge hall cottage pit derrick pit banner forge",
	"prism pavilion geode stall stars prism spire pavilion cottage geode barge banner",
	"pavilion tree lotus stall tree temple cottage lotus tree croft banner barge",
	"belfry cottage stall barge bastion hall spire belfry cottage stockade banner tent",
	"vent bastion ruin stall forge vent bastion shrine pit stockade barge banner",
	"bastion hall forge stall bastion bastion stockade spire stockade cottage banner forge",
	"hall spire croft stall bastion spire cottage mill pavilion cottage banner tent",
	"geode shrine ruin tree tree geode geode tree stockade tree",
	"spire bastion forge shrine pit spire ruin bastion pit forge banner stockade",
	"hall mill pavilion stall spire bastion cottage tree croft cottage banner croft",
	"temple tree shrine pavilion tree spire hall tree croft tree banner stall",
	"stars geode stall pavilion temple spire stars shrine tree geode banner cottage",
	"bastion spire pavilion forge hall bastion spire shrine ruin stockade banner cottage",
	"shrine temple pavilion stall stars temple shrine stars shrine hall banner shrine"
]
# Quadrants avoid the four axial streets. A district has civic buildings on the
# north frontage, a second ring of workshops and low roofs near the camera.
const SITES=[
	Vector2(-6.22,-6.6),Vector2(6.14,-6.4),
	Vector2(-6.07,5.42),Vector2(6.26,5.53),
	Vector2(-4.77,-11.93),Vector2(4.83,-11.5),
	Vector2(-11.49,-4.02),Vector2(11.02,-4.48),
	Vector2(-11.32,4.32),Vector2(11.32,4.47),
	Vector2(-4.86,11.15),Vector2(4.76,11.31)]
const RADIUS={
	"nets":1.59,"derrick":1.79,"prism":1.84,"lotus":1.89,"belfry":1.69,"vent":1.77,
	"hall":2.56,"cottage":2.23,"spire":1.79,"bastion":1.85,
	"tent":1.91,"pavilion":1.99,"ruin":1.81,"shrine":1.62,"stockade":.3,
	"pit":1.94,"forge":1.69,"stars":1.835,"temple":2.33,"beacon":1.844,"geode":1.42,"clock":1.745,
	"barge":2.07,"tree":1.46,
	"croft":1.79,"mill":2.36,"stall":.67,"banner":.24}
const SIZE={"workshop":1.,"market":.77,"inn":.92,"rune":.45}
const GLOW={
	"hearth":Color("ff903e"),"circle":Color("66dbed"),
	"workshop":Color("ff8e4a"),"essence":Color("d782ff"),
	"crystal":Color("5ae0ff"),"lamp":Color("ffcd76"),"rune":Color("55e4d7")}
var _bank:Dictionary={}
var _material:=ShaderMaterial.new()

func _init():
	_material.shader=WALL
	_material.set_shader_parameter("stone",STONE)
	_material.set_shader_parameter("relief",RELIEF)
	_material.set_shader_parameter("plank",TIMBER)
	_material.set_shader_parameter("pores",PORES)

func set_focus(p:Vector2):
	_material.set_shader_parameter("focus",p)

func _style(id:int)->int:
	return PATRONS[id-Geo.PORT_END] if id>=Geo.PORT_END else id

func _piece(root:Node3D,id:int,kind:String,p:Vector2,rot:=0.,scale:=1.,lot:=-1):
	var style:=_style(id)
	# Cache native frontages by district. Several settlements share
	# heraldry, but their roofs, products and silhouettes are independent.
	var regional:=kind in ["square","market","fringe","spire","hall","cottage","bastion","temple"]
	var key:=("ward"+str(id) if regional else str(style))+"/"+kind
	if not _bank.has(key):
		if kind=="fringe":_bank[key]=Parade.new().fringe(id)
		elif kind=="market":_bank[key]=Stall.new().table(id,false)
		elif regional:
			var model:=Front.new()
			model.province=id
			_bank[key]=model.build(Wards.LIST[id][1],Wards.LIST[id][3],kind)
		else:
			var builder=Harbours.new() if style>=Geo.PORT_START or kind=="flotsam" else Models.new()
			_bank[key]=builder.mesh(style,kind)
	var regional_lot:bool=lot>=0 and Outposts.LOT.get(id,-1)==lot
	var inst:=Outposts.front(id,_bank) if regional_lot else MeshInstance3D.new()
	inst.mesh=_bank[key]
	inst.material_override=_material
	inst.position=Vector3(p.x,0.,p.y)
	inst.rotation.y=rot
	inst.scale=Vector3.ONE*scale
	if kind=="square":
		inst.name="Arrival"
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if kind=="fringe":inst.name="CivicSigns"
	if kind=="market":inst.name="StreetCounter"
	root.add_child(inst)

func _lantern(root:Node3D,kind:String):
	var point:=OmniLight3D.new()
	point.light_color=GLOW[kind]
	point.light_energy=1.93 if kind in ["hearth","circle"] else 1.21
	point.omni_range=3.98 if kind in ["hearth","circle"] else 2.73
	point.position=Vector3(0,1.52 if kind=="lamp" else 1.09,.21)
	point.distance_fade_enabled=true
	point.distance_fade_begin=22.
	point.distance_fade_length=8.
	root.add_child(point)

func prop(kind:String,parent:Node3D):
	if kind=="flotsam":
		var raft:=Node3D.new()
		parent.add_child(raft)
		_piece(raft,0,kind,Vector2.ZERO,.42)
		if raft.is_inside_tree():
			var bob:=raft.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			for side in [1.,-1.]:
				bob.tween_property(raft,"position:y",side*.053,1.31)
				bob.parallel().tween_property(raft,"rotation:z",side*.059,1.31)
		return
	var angle:float={"inn":.43,"market":-.96,"wood":-.54,"workshop":-.33}.get(kind,0.)
	var district:=0
	if kind=="market" and parent.get_parent():
		district=parent.get_parent().get_meta("district",0)
	_piece(parent,district,kind,Vector2.ZERO,angle,SIZE.get(kind,1.))
	if kind in GLOW:_lantern(parent,kind)

func _borders(id:int,parent:Node3D):
	# A single mesh for four low, walkable planting borders. The hanging
	# cloth uses the district fabric animation and the colours of this town.
	var style:=_style(id)
	var key:="borders/"+str(style)
	if not _bank.has(key):
		var form:=Models.new()
		var mark:=Color(Models.HERALDRY[style][1])
		var hem:=Color(Models.HERALDRY[style][3])
		for side in [-1.,1.]:
			for end in [-1.,1.]:
				var pin:=Vector3(2.347*side,1.26,5.31*end)
				var rail:=Vector3(.953*side,0,.071)
				form.rod(pin,pin+rail,.031,form.BRONZE,form.METAL,5)
				var fin:=pin+rail
				form.jewel(fin.x,fin.y,fin.z,.055,form.BRASS)
				for i in 6:
					var v0:=float(i)/6.
					var v1:=float(i+1)/6.
					var p:=pin+rail*(.196+v0*.716)
					var q:=pin+rail*(.196+v1*.716)
					var lower:=p-Vector3.UP*(.614+.159*sin(v0*PI))+Vector3.BACK*(.163*sin(v0*TAU))
					var other:=q-Vector3.UP*(.614+.159*sin(v1*PI))+Vector3.BACK*(.163*sin(v1*TAU))
					form.face([p,q,other,lower],mark if i in [1,2,3,4] else hem,form.CLOTH)
					form.face([lower,other,other-Vector3.UP*.049,lower-Vector3.UP*.049],hem,form.CLOTH)
				for j in 6:
					var z:float=end*(5.68+j*.362)
					form.box(2.399*side,.062,z,.182,.137,.341,Color("c4b799"),form.STONE)
					form.box(3.47*side,.072,z,.182,.151,.341,Color("a49985"),form.STONE)
				form.box(2.931*side,.066,7.757*end,1.218,.143,.188,Color("c4b799"),form.STONE)
		_bank[key]=form.finish()
	var row:=MeshInstance3D.new()
	row.name="Flowerbeds"
	row.mesh=_bank[key]
	row.material_override=_material
	row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(row)

func build(id:int,parent:Node3D)->Array:
	# Keep hit radii smaller than the approach distance, including the hero.
	var solids:Array=[Vector3(-4.,2.,.54),Vector3(-4.,-3.,.35),Vector3(4.,-2.,.54)]
	parent.set_meta("district",id)
	if _style(id)>=Geo.PORT_START:solids.append(Vector3(0,-7.-STEP_BACK,1.10))
	var rng:=RandomNumberGenerator.new()
	rng.seed=41791+931*id
	_piece(parent,id,"square",Vector2.ZERO,Plans.PLANS[id][2],1.061 if id in CITIES else .831)
	if id in CITIES:
		_piece(parent,id,"fringe",Vector2.ZERO)
		_borders(id,parent)
	if id==0:
		_piece(parent,id,"arch",Vector2.ZERO)
		for s in [-1,1]:
			solids.push_back(Vector3(2.92*s,0,.812))
	else:
		_piece(parent,id,"hearth",Vector2.ZERO)
		_lantern(parent,"circle" if _style(id) in Models.WELLS else "hearth")
	var layout=PLANS[id].split(" ")
	for i in layout.size():
		var kind:String=layout[i]
		var p:Vector2=SITES[i]+Vector2(rng.randf_range(-.39,.39),rng.randf_range(-.33,.33))
		var yaw:float=atan2(-p.x,-p.y)+rng.randf_range(-.143,.143)
		var size:=rng.randf_range(.917,1.01)
		if i<4 and i>=2:size*=.89
		var r:float=RADIUS[kind]*size
		_piece(parent,id,kind,p,yaw,size,i)
		if kind=="stockade" or kind=="stall":
			var stride:=(.835 if kind=="stall" else .474)*size
			var count:=1 if kind=="stall" else 4
			for n in range(-count,count+1):
				var s:=p+Vector2(cos(yaw),-sin(yaw))*stride*n
				solids.push_back(Vector3(s.x,s.y,r))
		else:solids.push_back(Vector3(p.x,p.y,r))
	if id in CITIES:
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				var p:=Vector2(s*2.347,t*5.31)
				_piece(parent,id,"street",p,0.,.86)
				solids.push_back(Vector3(p.x,p.y,.166))
	return solids

func _beam()->Mesh:
	if not _bank.has("shaft"):
		var form:=Harbours.new()
		for j in 16:
			var a:=TAU*j/16.
			var b:=TAU*(j+1)/16.
			var p:=Vector3(0,sin(a),cos(a))
			var q:=Vector3(0,sin(b),cos(b))
			form.face([Vector3.RIGHT*.61+p*.38,Vector3.RIGHT*12.+p*1.72,
				Vector3.RIGHT*12.+q*1.72,Vector3.RIGHT*.61+q*.38],Color.WHITE,0)
		var m:=form.finish()
		var surface:=ShaderMaterial.new()
		surface.shader=SHAFT
		m.surface_set_material(0,surface)
		_bank["shaft"]=m
	return _bank["shaft"]

func beacon(holder:Node3D,i:int):
	var at:=Vector2(0,-STEP_BACK)
	_piece(holder,i,"watchlight",at)
	var flame:=Node3D.new()
	flame.name="Burning"
	holder.add_child(flame)
	flame.hide()
	_piece(flame,i,"flame",at)
	var beam:=MeshInstance3D.new()
	beam.mesh=_beam()
	beam.position=Vector3(0,Harbours.LENS_Y,-STEP_BACK)
	beam.custom_aabb=AABB(Vector3(-12.2,-1.75,-12.2),Vector3(24.4,3.5,24.4))
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.add_child(beam)
	var point:=OmniLight3D.new()
	point.light_color=Color(Models.HERALDRY[i][3])
	point.light_energy=3.1
	point.omni_range=6.9
	point.position=Vector3(0,Harbours.LENS_Y-.14,1.-STEP_BACK)
	point.distance_fade_enabled=true
	point.distance_fade_begin=22.
	point.distance_fade_length=8.
	flame.add_child(point)

func set_lit(holder:Node3D,lit:bool):
	var flame:=holder.get_node_or_null("Burning") as Node3D
	if flame and flame.visible!=lit:flame.visible=lit

# Match the landing to the actual high water mark in the western cell.
# Keep the east-west route open beside the pier. The moored boat and
# projecting end of the pier have solid edges on the water side.
func pier(data,k:Vector2i,section:Node3D,spec:Array)->Array:
	var i:int=data.CELLS.find(k+Vector2i.RIGHT)
	if not data.port(i):return []
	var origin:=Vector2(k)*48.
	var at:=Vector2(19,Harbours.PIER_Z)
	while at.x> -15. and data.land(origin+at):at.x-=.35
	if at.x<= -15. or at.x>=19.:return []
	_piece(section,i,"pier",at)
	var lantern:=Node3D.new()
	lantern.position=Vector3(at.x+3.83,.21,at.y+.879)
	section.add_child(lantern)
	_lantern(lantern,"lamp")
	var blocks:=[]
	for x in [-3.85,-1.29,1.27,3.83]:
		spec.append(at+Vector2(x,0))
		for s in [-1.,1.]:blocks.append(Vector3(at.x+x,at.y+s*1.089,.168))
	for x in [-3.45,-2.36,-1.28]:
		blocks.append(Vector3(at.x+x,at.y-2.576,1.024))
	for j in 4:blocks.append(Vector3(at.x-.544-j,at.y,1.05))
	return blocks
