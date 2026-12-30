extends RefCounted

const NPC=preload("res://folk/npc.gd")
const AXLE=preload("res://craft24/trim.gd").AXLE
const DRAW=preload("res://wild/places.gd")
var parent:Node3D
var surface:ShaderMaterial
var board:ShaderMaterial
var upper:ShaderMaterial
var wheel:MeshInstance3D
var low:MeshInstance3D
var miller
var refugee
var skiff:MeshInstance3D
var line:MeshInstance3D
var cask:MeshInstance3D
var carried:MeshInstance3D
var flame:MeshInstance3D
var crank:MeshInstance3D
var setpiece:MeshInstance3D
var convoy:Node3D
var travel:=0.

func clear():
	if board:board.set_shader_parameter("breach34",false)
	if upper:upper.set_shader_parameter("breach34",false)
	if is_instance_valid(wheel):wheel.drive=1.
	if is_instance_valid(parent):
		parent.hide()
		parent.queue_free()
		parent.get_parent().remove_child(parent)

func _add(name:String,mesh:Mesh,pos:=Vector3.ZERO)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.name=name
	item.mesh=mesh
	item.material_override=surface
	item.position=pos
	parent.add_child(item)
	return item

func _person(where:Node3D,role:String,p:Vector3,angle:float):
	var npc:=NPC.new()
	where.add_child(npc)
	npc.setup(role)
	npc.position=p
	npc.rotation.y=angle
	npc.attend(.291,true,true,"market")
	return npc

func install(g,e):
	parent=Node3D.new()
	parent.name="WheelStory34"
	g.abbey.add_child(parent)
	surface=DRAW.new()._material
	surface.set_shader_parameter("focus",Vector2(121.,110.))
	var deck:MeshInstance3D=g.abbey.find_child("BridgeBoards",true,false)
	if deck.has_meta("ultra_props_original"):
		board=deck.get_meta("ultra_props_original")[1]
		upper=deck.mesh.surface_get_material(0)
	else:board=deck.material_override
	_add("Post",Timber.new().make("post"))
	crank=_add("Winch",Timber.new().make("winch"),Vector3(2.849,.986,-.517))
	crank.rotation.z=-e.turns*PI*.5
	miller=_person(parent,"merchant",Vector3(2.816,0,5.812),-1.524)
	if e.stage!=e.DONE:
		cask=_add(e.BARREL,Timber.new().make("cask"),g.floor_pos(e.KEG))
		carried=_add("FullPail",Timber.new().make("pail"))
		carried.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		carried.visible=e.water
		skiff=_add("Boat",Timber.new().make("boat"))
		refugee=_person(skiff,"merchant",Vector3(.317,.227,.052),-1.487)
		line=_add("Hauser",Timber.new().make("rope"))
		flame=_add("SlowMatch",Timber.new().make("flame"),g.floor_pos(e.FUSE))
		flame.visible=e.underway() and not e.fire
		line.visible=e.underway()
		skiff.visible=e.underway()
		if e.underway():
			begin()
			flame.visible=not e.fire
	quality(g,e,g.detail_quality())
	animate(g,e,0.)

func begin():
	miller.rotation.y=-2.87
	miller.attend(.41,true,true,"forge")
	flame.show()
	line.show()
	skiff.show()

func quality(g,e,tier:int):
	wheel=g.abbey.get_node_or_null("Relief24/Mill")
	if is_instance_valid(wheel):wheel.drive=0. if e.held() else 1.
	if tier<2 and not low:low=_add("TimberWheel",Timber.new().make("rotor"),AXLE)
	if low:low.visible=tier<2

func aftermath(g,e):
	miller.point34=0.
	for n in [skiff,flame,cask,carried,line]:
		if is_instance_valid(n):n.hide()
	quality(g,e,g.detail_quality())
	board.set_shader_parameter("breach34",e.outcome in [e.PEOPLE,e.LOST])
	if upper:upper.set_shader_parameter("breach34",e.outcome in [e.PEOPLE,e.LOST])
	match e.outcome:
		e.BREAD:
			setpiece=_add("SashAtPost",Timber.new().make("sash"))
			convoy=_add("BreadCart",Timber.new().make("bread"))
		e.PEOPLE:
			setpiece=_add("RepairCrew",Timber.new().make("works"))
			_person(setpiece,"smith",Vector3(-2.759,0,-1.597),1.921)
			convoy=_add("Ferry",Timber.new().make("boat"))
			_person(convoy,"herald",Vector3(.317,.225,0),1.587)
			convoy.rotation.y=PI*.5
		e.BOTH:
			setpiece=_add("RopeWalk",Timber.new().make("rigging"))
			_person(setpiece,"citizen",Vector3(2.726,0,-4.081),-1.017)
			convoy=_add("BreadCart",Timber.new().make("bread"))
		e.LOST:
			setpiece=_add("Detour",Timber.new().make("detour"))
	animate(g,e,0.)

func animate(g,e,dt:float):
	if low and low.visible and not e.held():low.rotation.z+=dt*.364
	if is_instance_valid(wheel):wheel.drive=0. if e.held() else 1.
	if e.underway():
		carried.visible=e.water
		if carried.visible:
			var side:=Vector3(g.face.y,0.,-g.face.x)
			carried.position=g.hero.position+side*.381+Vector3.UP*(.503+.024*sin(e.clock*4.2))
			carried.rotation.y=atan2(g.face.x,g.face.y)
		var t:=smoothstep(.029,1.154,e.beat) if e.stage==e.INTRO else 1.
		var wind:=sin(e.clock*1.371)
		skiff.position=Vector3(8.221-2.176*t,-1.968+.071*wind,.757+.276*t+.22*e.turns)
		skiff.rotation=Vector3(.048*wind,t*1.257,.034*wind)
		var tip:Vector3=skiff.transform*Vector3(1.607,.533,0)
		var end:=AXLE+Vector3.BACK*.683
		line.position=end
		line.look_at(tip)
		line.scale.z=end.distance_to(tip)
		flame.scale.y=(.935+.189*sin(e.clock*6.57))*(.611 if e.nicked else 1.)
		# Aim relative to the turning skiff. Facing +Z in the resident rig.
		var to_match:Vector3=skiff.to_local(flame.global_position)-refugee.position
		var to_post:Vector3=crank.position-miller.position
		refugee.rotation.y=lerp_angle(-1.517,atan2(to_match.x,to_match.z),t)
		miller.rotation.y=lerp_angle(-1.524,atan2(to_post.x,to_post.z),t)
		miller.point34=0. if e.boat else smoothstep(.06,.53,t)
		refugee.point34=0. if e.fire else smoothstep(.46,.99,t)
	elif convoy:
		travel+=dt
		if e.outcome==e.PEOPLE:
			convoy.position=Vector3(-5.063,-1.944+.036*sin(travel),2.157*sin(travel*.353))
		else:
			convoy.position=Vector3(-2.198,0.,6.961+5.9*cos(travel*.276))

class Timber extends "res://wild/places/atelier.gd":
	const X=Vector3.RIGHT
	const Z=Vector3.BACK
	const U=Vector3.UP
	const LINEN=Color("c7a679")
	const RUSSET=Color("a92727")
	const CYAN=Color("1aaabe")
	func _rim(p:Vector3,r:float,n:int,blade:bool):
		for i in n:
			var a:=i*TAU/n
			var b:=a+TAU/n
			var d:=X*cos(a)+U*sin(a)
			var next:=X*cos(b)+U*sin(b)
			rod(p+d*r,p+next*r,.061 if not blade else .129,BEAM,WOOD,6)
			rod(p,p+d*r,.034 if not blade else .078,OAK,WOOD,5)
			if blade:
				var pt:=p+d*(r+.061)
				rod(pt-Z*.321,pt+Z*.321,.149,OAK,WOOD,5)
			else:jewel(p.x+d.x*r,p.y+d.y*r,p.z+.038,.061,BRASS)

	func make(key:String)->Mesh:
		rng.seed=340917
		match key:
			"post":
				for s:float in S:
					box(2.87,.536,-.846+.273*s,.173,1.082,.166,BEAM,WOOD)
					box(2.87,.206,-.846+.273*s,.249,.087,.243,BRONZE,METAL)
				rod(Vector3(2.849,.986,-1.248),Vector3(2.849,.986,-.293),.126,IRON,METAL,8)
				for i in 7:
					rod(Vector3(2.847,.986,-1.158+i*.069),Vector3(2.847,.986,-1.095+i*.069),.247,vary(LINEN),WOOD,12)
				rod(Vector3(2.854,1.071,-.952),AXLE+Z*.683,.044,LINEN,WOOD,7)
			"winch":
				_rim(Vector3.ZERO,.427,8,false)
				rod(X*.405,X*.405+Z*.328,.072,CYAN,METAL,6)
				jewel(.405,0,.327,.097,BRASS)
			"rotor":
				_rim(Vector3.ZERO,1.771,12,true)
				rod(-Z*.815,Z*.843,.132,IRON,METAL,8)
				for s:float in S:rod(X*.833*s-U*1.77,Z*.442,.121,BEAM)
			"pail":
				rod(Vector3.ZERO,U*.254,.114,BEAM,WOOD,10,.151)
				for i in 2:rod(U*(.028+i*.184),U*(.052+i*.184),.128+i*.024,BRASS,METAL,10)
				rod(U*.255,U*.261,.135,FROST_BLUE(),WATER,10)
				for side:float in S:rod(X*.145*side+U*.22,U*.419,.012,IRON,METAL,5)
			"cask":
				barrel(0,0,0.,1.047)
				band(0,0,.879,.328,.051,CYAN,METAL,12)
				jewel(0,.938,0,.176,FROST_BLUE(),GLASS)
			"boat":
				# Eighteen ribs define the pointed hull and both gunwales.
				for i in 18:
					var a:=i*PI/9.
					var b:=a+PI/9.
					var p:=Vector3(1.828*cos(a),.532+.209*pow(cos(a),4),.674*sin(a))
					var q:=Vector3(1.828*cos(b),.532+.209*pow(cos(b),4),.674*sin(b))
					face([p,q,q*Vector3(.716,.031,.579),p*Vector3(.716,.031,.579)],vary(BEAM),WOOD)
					rod(p,q,.054,OAK,WOOD,6)
				for i in 8:box((i-3.5)*.311,.162,0,.304,.114,.836-.023*pow(i-3.5,2),OAK,WOOD)
				for s:float in S:box(.942*s,.421,0,.43,.129,.993,BEAM,WOOD)
				barrel(-.812,0,.484,.674)
			"rope":rod(Vector3.ZERO,-Z,.046,LINEN,WOOD,7)
			"flame":
				rod(Vector3.ZERO,Vector3(-1.467,.072,-.856),.057,TAR_COLOR())
				box(-1.346,.22,-.835,.463,.441,.551,BEAM,WOOD)
				for i in 9:
					var p:=polar(0,.067,0,.156,i*.695)
					rod(p,p+U*(.547+.422*cos(i)),.17,RUSSET if i%3 else FIRE,LIGHT,7,.012)
			"sash":
				flag(2.86,1.754,5.127,.67,1.003,RUSSET)
			"bread":
				var old:=start(Vector3.ZERO,PI*.5)
				for s:float in S:
					_rim(Vector3(0,.431,s*.544),.41,10,false)
					box(0,.924,s*.433,1.562,.409,.086,BEAM,WOOD)
				box(0,.683,0,1.68,.154,.913,OAK,WOOD)
				for i in 6:
					var x:=(i%3-1)*.476
					var z:=(floori(i/3.)-.5)*.419
					band(x,z,.759,.209,.481,vary(LINEN),WOOD,9)
					ring(x,z,1.239,.209,1.337,.077,LINEN,WOOD,9)
				frame=old
			"works","detour":
				# The temporary plank spine preserves the original walkable
				# width. Missing boards at its right edge expose the current.
				for i in 10:
					var z:=(i-4.5)*.259
					box(-.42,.011,z,6.314,.034,.249,vary(OAK if key=="works" else BEAM),WOOD)
					if key=="works":box(3.201,.078,z,.824,.064,.247,OAK,WOOD)
					else:box(-2.412,.039,z,.738,.043,.241,BRASS,WOOD)
				for s:float in S:
					box(2.991,.11,1.595*s,.219,.221,1.032,BEAM,WOOD)
					flag(-2.831,1.648,1.917*s,.524,.826,CYAN if key=="works" else LINEN)
			"rigging":
				for s:float in S:
					box(2.969,.723,-4.081+.761*s,.159,1.447,.155,OAK,WOOD)
				for k in 4:
					var y:=.541+.221*k
					rod(Vector3(2.968,y,-4.841),Vector3(2.968,y,-3.321),.056,LINEN if k%2 else CYAN,WOOD,6)
		return finish()
	func FROST_BLUE()->Color:return Color("65dbee")
	func TAR_COLOR()->Color:return Color("4f3929")
