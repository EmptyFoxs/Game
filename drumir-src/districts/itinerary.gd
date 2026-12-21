extends "res://districts/streets.gd"

const Books=preload("res://journey/sources.gd")
const Sculptor=preload("res://districts/satellites.gd")
# Left and right facades, street depths, rear skyline, flanking rhythm,
# diagonal road heading. The two approaches also define the guide's circuit.
const STREETS=[
	["forge","tree",-4,7,"castle","house",.12],
	["board","stockade",5,-3,"hall","tent",-.42],
	["forge","bastion",-6,-3,"castle","stockade",.4],
	["bastion","bastion",2,2,"skull","stockade",.78],
	["cellar","portal",-5,8,"spire","pavilion",.2],
	["market","bastion",6,-6,"stockade","tent",-.27],
	["stable","stable",-4,-4,"statue","shrine",0.],
	["tree","house",-6,6,"castle","tree",.52],
	["bastion","bastion",7,7,"castle","spire",.09],
	["market","forge",4,9,"inn","market",.03],
	["market","beacon",-5,6,"pavilion","tree",-.52],
	["saga","temple",-2,-7,"ruin","prism",.26],
	["forge","ruin",8,-4,"mill","geode",.85],
	["geode","forge",-2,6,"spire","cottage",.18],
	["stable","tent",6,-4,"castle","spire",-.32],
	["inn","market",-5,5,"hall","pavilion",.58],
	["arch","ruin",4,-4,"temple","stars",-.16],
	["market","geode",-7,4,"spire","shrine",.73],
	["pit","forge",7,-2,"pit","ore",-.51]
]

func _lot(key:String,p:Vector2,yaw:int,s:float)->Vector2:
	var size:Vector2=Wards.SIZE.get(key,Vector2(3.2,3.2))*s
	_piece(SHOPS.get(key,key),p,yaw*PI*.5,s)
	if yaw%2:size=Vector2(size.y,size.x)
	_wall(p,size)
	return size

func build_memory(root:Node3D,i:int)->Dictionary:
	var place:Dictionary=Books.WALKS[i]
	var style:int=place.style
	var plan:Array=STREETS[i]
	_init_map(root,style,place.name,Vector2(20,20),Vector2(0,5.5))
	_kind="memory"
	_rng.seed+=i*317
	_map.road=(i+2)%6
	_map.axis=plan[6]
	_map.region=style
	_perimeter(style)
	_map.sites[0].title="Обратно"
	var street:=_piece("square",Vector2.ZERO,plan[6])
	var surface:=ShaderMaterial.new()
	surface.shader=preload("res://districts/forecourt.gdshader")
	surface.set_shader_parameter("masonry",Places.STONE)
	surface.set_shader_parameter("timber",Places.TIMBER)
	surface.set_shader_parameter("relief",Places.RELIEF)
	surface.set_shader_parameter("district",style)
	surface.set_shader_parameter("socket",Vector3(0,0,0))
	street.material_override=surface
	var monument:=MeshInstance3D.new()
	monument.name="BookMonument"
	monument.mesh=Sculptor.new().monument(i,style)
	monument.material_override=_material._material
	root.add_child(monument)
	_wall(Vector2.ZERO,Vector2(6.1,4.35))
	_site("seal0",Vector2(0,3.09),place.poi[0])
	_lot(plan[4],Vector2(i%5-2,-14),0,1.16)
	for j in 2:
		var side:=2*j-1
		var offset:=Vector2((10+i%3)*side,plan[2+j])
		var size:=_lot(plan[j],offset,1 if j==0 else 3,1.)
		var marker:=offset-Vector2(side*(size.x*.5+1.2),0)
		_site("seal"+str(j+1),marker,place.poi[j+1])
		var detail:Mesh=Sculptor.new().side(i,j,style)
		if detail!=null:
			var plinth:=MeshInstance3D.new()
			plinth.mesh=detail
			plinth.material_override=_material._material
			var near:=marker+Vector2(0,-1.98)
			plinth.position=Vector3(near.x,0,near.y)
			plinth.rotation.y=-.24*side
			root.add_child(plinth)
			_wall(near,Vector2(2.14,2.14))
		_light(marker,1.5,Color(Patterns.STYLES[style][3]),.94,5.2)
		for row in 5:
			var p:=Vector2(side*(15.5-((i+row)%3)*1.75),row*7.15-14.)
			if absf(p.y-offset.y)<5.5:continue
			_lot(plan[5] if i!=0 or row%2 else "bastion",p,1 if j==0 else 3,.81+((i+row)%3)*.11)
	_street_details(style)
	_light(Vector2(1.6,3.),2.55,Color(Patterns.STYLES[style][3]),1.06,6.1)
	Patterns.air(root,style)
	Paving.new().lay(root,_map,_theme,"")
	_routes.setup(_map)
	_walker("witness","Проводник","herald","Здесь три памятных места. Нажми «К отметке», чтобы дойти до следующего.",["seal1","seal2","seal0"],1.12)
	_walker("sentinel","Местный житель","producer",place.notes[1],["seal2","exit","seal1"],1.31)
	_routes.grids.clear()
	return _map
