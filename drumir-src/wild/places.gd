extends RefCounted

# Public coordinates are in metres relative to the settlement centre. Materials
# and immutable geometry are reused when streamed cells leave and come back.
const Models=preload("res://wild/places/models.gd")
const WALL=preload("res://city/district.gdshader")
const STONE=preload("res://abbey/stone/castle_brick_01_diff.webp")
const RELIEF=preload("res://abbey/stone/castle_brick_01_nor_gl.webp")
const TIMBER=preload("res://abbey/wild/weathered_planks_diff.webp")
const PORES=preload("res://abbey/stone/rock_tile_floor_diff.webp")
const CITIES=[0,3,5,9,10,11,14,16,18]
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
	"clock shrine ruin pavilion spire clock ruin shrine"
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

func _piece(root:Node3D,id:int,kind:String,p:Vector2,rot:=0.,scale:=1.):
	var key:=str(id)+"/"+kind
	if not _bank.has(key):
		_bank[key]=Models.new().mesh(id,kind)
	var inst:=MeshInstance3D.new()
	inst.mesh=_bank[key]
	inst.material_override=_material
	inst.position=Vector3(p.x,0.,p.y)
	inst.rotation.y=rot
	inst.scale=Vector3.ONE*scale
	if kind=="square":inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	var angle:float={"inn":.43,"market":-.96,"wood":-.54,"workshop":-.33}.get(kind,0.)
	var district:=0
	if kind=="market" and parent.get_parent():
		district=parent.get_parent().get_meta("district",0)
	_piece(parent,district,kind,Vector2.ZERO,angle,SIZE.get(kind,1.))
	if kind in GLOW:_lantern(parent,kind)

func build(id:int,parent:Node3D)->Array:
	# Keep hit radii smaller than the approach distance, including the hero.
	var solids:Array=[Vector3(-4.,2.,.54),Vector3(-4.,-3.,.35),Vector3(4.,-2.,.54)]
	parent.set_meta("district",id)
	var rng:=RandomNumberGenerator.new()
	rng.seed=41791+931*id
	if id in CITIES:
		_piece(parent,id,"square",Vector2.ZERO)
	if id==0:
		_piece(parent,id,"arch",Vector2.ZERO)
		for s in [-1,1]:
			solids.push_back(Vector3(2.92*s,0,.812))
	else:
		_piece(parent,id,"hearth",Vector2.ZERO)
		_lantern(parent,"circle" if id in Models.WELLS else "hearth")
	var layout=PLANS[id].split(" ")
	for i in layout.size():
		var kind:String=layout[i]
		var p:Vector2=SITES[i]+Vector2(rng.randf_range(-.39,.39),rng.randf_range(-.33,.33))
		var yaw:float=atan2(-p.x,-p.y)+rng.randf_range(-.143,.143)
		var size:=rng.randf_range(.917,1.01)
		if i<4 and i>=2:size*=.89
		var r:float=RADIUS[kind]*size
		_piece(parent,id,kind,p,yaw,size)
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
