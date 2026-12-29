extends Node3D

# The counter, guest, door and all collision rectangles belong to Streets.
# Fit the new furniture to those same four supper rectangles. Do not move a
# chair, guest, interactable or path when the graphics profile changes.
const Crowns=preload("res://districts/crowns34.gd")
const Ports=preload("res://districts/ports34.gd")
const Passes=preload("res://districts/passes34.gd")
static var NAMES:Dictionary={
	2:"Под белыми рёбрами",3:"Двор мака",5:"Улей на дубе",
	6:"Восьмой огонь",8:"Берлога",9:"Соляная ладья",
	11:"Тёплый звон",12:"Смена на вес",13:"Две тени",
	14:"Медный самовар",16:"Пропавший час",17:"Тихая колыбель"
}
const Paving=preload("res://districts/paving.gd")
# Existing paving and both existing point lights. A cold light at a basin
# uses the same energy as the old lantern and never adds a shadow pass.
static var FINISH:Dictionary={
	2:[Paving.TILES,Paving.TILES_N,Color("a4988f"),Color("ed9447"),Color("e6b27e")],
	3:[Paving.STONE,Paving.STONE_N,Color("d8c6ac"),Color("c6e8de"),Color("fde8b3")],
	5:[Paving.WOOD,Paving.WOOD_N,Color("aa8962"),Color("d3dc85"),Color("f7bd65")],
	6:[Paving.WOOD,Paving.WOOD_N,Color("819196"),Color("dd8b48"),Color("a0c9cf")],
	8:[Paving.WOOD,Paving.WOOD_N,Color("b28a6e"),Color("fb963a"),Color("edb475")],
	9:[Paving.WOOD,Paving.WOOD_N,Color("91aba5"),Color("8cd4d1"),Color("ddd4a8")],
	11:[Paving.WOOD,Paving.WOOD_N,Color("889dad"),Color("a0e1ff"),Color("ffc174")],
	12:[Paving.WOOD,Paving.WOOD_N,Color("a26d46"),Color("ffac3e"),Color("f1ce77")],
	13:[Paving.TILES,Paving.TILES_N,Color("b4c5bc"),Color("6dc9f5"),Color("83e1c0")],
	14:[Paving.STONE,Paving.STONE_N,Color("dbc29e"),Color("fc9957"),Color("8bd4bb")],
	16:[Paving.TILES,Paving.TILES_N,Color("765b8b"),Color("c98cea"),Color("ffac8a")],
	17:[Paving.WOOD,Paving.WOOD_N,Color("73685b"),Color("b8c581"),Color("ff994a")]
}
static var SAY:Dictionary={
	2:"Кост вырезал со свистом даже ложки. Вчера к ужину завыл весь стол. Дозор решил, что летят стрелы.",
	3:"Фрея подняла осколок со дна фонтана. Спереди лепесток мака, сзади поворот на старую дорогу. Ищи второй у портика.",
	5:"Эрлан обвил арену медовой лозой. Теперь, когда бойцы кланяются, им на плечи садятся пчёлы.",
	6:"Вельт зажёг восемь огней, по одному на каждую ночь у заслона. Стоит одному погаснуть, и из тумана зовут по имени.",
	8:"На просеке лежал пояс Седого. Пряжку кто-то погрыз. За пнём — медвежий след, а дальше отпечатки босых ног.",
	9:"Шкипер за ужином перевернул лодку прямо на столе. Мела увидела под килем карту. Утром остался один соляной налёт.",
	11:"У Колокола Серебра я нашёл собачий след. А к ночи в трактире под пологом зазвенел жетон. Там сидел один старик.",
	12:"Сегодня из шахты подняли пустую вагонетку. А весовщик выдал плату за полную. Зайди к нему в трактир.",
	13:"На закате у Кладки Севера две тени. По одной послали спасателей, а вторая привела Таля прямо к двери трактира.",
	14:"Голем у дворца простоял без движения сорок лет. Вчера закипел самовар, и голем отдал ему честь.",
	16:"Мать ступила на плиту дроу ещё девочкой. Вернулась на минуту старше. За столом у печатника её ждал взрослый сын.",
	17:"Ночью смотрю на башню — три яйца. На рассвете ещё три в колыбели. А сторож велел молчать."
}
# The patron on the right answers the question from the street. Leave the
# guest on the left available to House without an Address.
static var REPLY:Dictionary={
	11:["Звонарь","Я отдал жетон белому вожаку. Это звенит пряжка его ошейника. Каждую зиму меняю подкладку. Он сам приходит за ней."],
	12:["Весовщик","Весы показали шестьдесят три пуда. Столько весила вся последняя смена. Имена ещё на доске. Плату разнесём семьям."],
	13:["Смотритель","Под парусиной глянь в воду. Видишь синий шов? Таль расколол камень надвое. Вторую половину унесли под землю. Они светятся вместе."],
	14:["Мех-крафтер","В клапане самовара свисток старшего мастера. Он учил железных солдат кланяться. Хотел бы я ещё хоть раз слышать его смех."],
	16:["Печатник","Я тогда трижды сменил печать, а она всё берегла первую. Вон там, на золотой нити, висит мой молочный зуб."],
	17:["Сторож","Под башней вьюга. Это мы перенесли кладку сюда. Наверху лежат белые камни. Слышишь? В первом уже стучит клюв."]
}

# Each set declares its own text, light settings and one mesh builder.
# Merge once. No room geometry is loaded for inactive settlements.
static var builders:Dictionary={}
static func _static_init():
	for area_id in REPLY:builders[area_id]=Passes
	for region_set in [
		preload("res://districts/shrines34.gd"),Ports,Crowns
	]:
		NAMES.merge(region_set.NAMES)
		REPLY.merge(region_set.REPLY)
		SAY.merge(region_set.SAY)
		FINISH.merge(region_set.FINISH)
		for area_id in region_set.NAMES:builders[area_id]=region_set

var alarm:=false
var witness:Dictionary={}
var sea:Dictionary={}
var area:int
var indoor:bool
var original:Array[MeshInstance3D]=[]
var material:ShaderMaterial
var batch:MeshInstance3D
var floor_material:ShaderMaterial
var previous:=[]
var lights:Array[OmniLight3D]=[]
var light_hues:Array[Color]=[]
var rug:Vector3
var bays:Array[Transform3D]=[]

func install(parent:Node3D,id:int,surface:ShaderMaterial,inside:bool,data:Dictionary):
	area=id
	sea=data.get("sea34",{})
	name="Halls34"
	material=surface
	indoor=inside
	if indoor:
		data.title=NAMES[area]
		floor_material=parent.get_node("Paving").material_override
		for key in ["flags","bumps","dust"]:
			previous.append(floor_material.get_shader_parameter(key))
		for part in parent.get_children():
			if part is OmniLight3D:
				lights.append(part)
				light_hues.append(part.light_color)
			if not part.has_meta(&"hall34"):continue
			original.append(part)
			if part.get_meta(&"hall34")=="rug":rug=part.position
			else:bays.append(part.transform)
	else:
		for site in data.sites:
			if site.key=="citizen2":
				witness=site
				site.say=SAY[area]
	parent.add_child(self)

func _ready():
	add_to_group(&"sculpt24")
	refit_sculpt24()

func present(state:Dictionary):
	if area not in Crowns.NAMES:return
	var current:=bool(state.get("siege",false))
	if current==alarm:return
	alarm=current
	if not witness.is_empty():witness.say=Crowns.ALARM[area] if alarm else SAY[area]
	if batch:
		batch.mesh=null
		refit_sculpt24()

func refit_sculpt24():
	visible=int(get_tree().get_meta(&"sculpt24",1))>=2
	if visible and not batch:
		batch=MeshInstance3D.new()
		batch.name="Carving"
		batch.material_override=material
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	if visible and not batch.mesh:
		batch.mesh=builders[area].new().build(self) if area in builders else Joiner.new().build(self)
	for part in original:part.visible=not visible
	if indoor:
		var look:Array=FINISH[area]
		var keys:=["flags","bumps","dust"]
		for j in keys.size():
			floor_material.set_shader_parameter(keys[j],look[j] if visible else previous[j])
		for j in mini(2,lights.size()):
			lights[j].light_color=look[j+3] if visible else light_hues[j]

class Joiner extends "res://wild/places/atelier.gd":
	const U=Vector3.UP
	const X=Vector3.RIGHT
	const Z=Vector3.BACK
	const WAX=Color("cc8739")
	const HONEY=Color("d49434")
	const BONE=Color("e7d3a7")
	const ASH=Color("433b43")
	const WINE=Color("952333")
	const MOSS=Color("758d39")
	const BRICK=Color("af563f")
	const PLASTER=Color("c4b28c")
	const POPPY=Color("d33930")
	const TEAL=Color("287e8c")
	const TIDE=Color("155670")
	const FOAM=Color("a4dbd4")
	const TAR=Color("37282a")
	const MIST=Color("487579")

	func build(hall:Node3D)->ArrayMesh:
		var id:int=hall.area
		rng.seed=34187+id*701
		if hall.indoor:
			frame.origin=hall.rug
			_floor(id)
			for i in hall.bays.size():
				frame=hall.bays[i]
				match id:
					2:_refectory(i)
					3:_atrium(i)
					5:_apiary(i)
					6:_watch(i)
					8:_lodge(i)
					9:_quay(i)
		else:
			frame=hall.get_parent().get_node("Landmark").transform
			frame.origin+=U*.29
			_monument(id)
			frame=hall.get_parent().get_node("Front_inn").transform
			_sign(id)
		return finish()

	# Radius, height pairs form the mouldings of pottery, columns and kilns.
	func _profile(p:Vector3,rings:Array,tones:Array,finish_id:int,sides:=12):
		for j in range(0,rings.size()-2,2):
			ring(p.x,p.z,p.y+rings[j+1],rings[j],p.y+rings[j+3],rings[j+2],tones[(j/2)%tones.size()],finish_id,sides)

	func _arch(a:Vector3,b:Vector3,c:Vector3,r:float,tip:float,tint:Color,mat:=WOOD,n:=9):
		var last:=a
		for i in n:
			var t:=(i+1.)/n
			var next:=a.lerp(b,t).lerp(b.lerp(c,t),t)
			rod(last,next,lerpf(r,tip,i/float(n)),vary(tint,.94,1.04),mat,7,lerpf(r,tip,t))
			last=next

	func _petal(p:Vector3,d:Vector3,side:Vector3,tint:Color,material_id:=WOOD):
		var fold:=p+d*.48+U*.017
		for s:float in S:
			var a:=p+d*.166+side*.52*s
			var b:=p+d*.424+side*s
			var c:=p+d*.758+side*.679*s
			face([p,a,b,fold],tint.darkened(.18 if s<0 else .05),material_id)
			face([fold,b,c,p+d],tint if s<0 else tint.lightened(.09),material_id)

	func _flower(p:Vector3,r:float):
		for i in 6:
			var a:=i*TAU/6.
			var d:=X*cos(a)+Z*sin(a)
			_petal(p+U*(i*.002),d*r+U*.043,d.cross(U)*r*.39,vary(POPPY),WOOD)
		jewel(p.x,p.y+.046,p.z,r*.218,TAR)
		jewel(p.x,p.y+r*.18+.045,p.z,r*.081,BRASS)

	func _floor(id:int):
		# All walking surfaces stay below the cutaway's .105 m floor line.
		match id:
			2:
				# Hand-laced runner split by a line of opposing ivory points.
				for i in 20:
					var z:=(i-9.5)*.267
					var w:=1.43+.169*cos(i*PI)
					box(0,.014,z,2.*w,.019,.263,vary(WINE),WOOD)
					for s:float in S:
						var tip:=Vector3(s*(.27+.52*absf(cos(i*PI*.19))),.033,z)
						var end:=Vector3(s*(w-.297),.031,z)
						face([tip,end-Z*.117,end+Z*.117],BONE if i%2 else BRONZE,METAL)
						rod(end+X*.294*s,end+X*.412*s,.031,BONE,WOOD,4)
				for s:float in S:
					for k in 2:box(s*(1.272+.116*k),.031,0.,.046,.01,5.345,BRASS if k else BEAM,WOOD)
			3:
				# A cracked mosaic rosette of independently fired tesserae.
				for j in 5:
					var inner:=.389+j*.453
					var outer:=inner+.439
					for k in 32:
						var a:=(k+.031+.5*(j%2))*PI/16.
						var b:=a+.181
						var t:=PLASTER if j%2 else (BRICK if k%2 else TEAL)
						if j==4 and k in [3,8,9,10,16,25,26]:continue
						face([polar(0,.016,0,inner,a),polar(0,.016,0,outer,a),polar(0,.016,0,outer,b),polar(0,.016,0,inner,b)],vary(t),METAL)
				for i in 8:
					var d:=Vector3(cos(i*PI*.25),0,sin(i*PI*.25))
					_petal(d*.226+U*.028,d*1.489,d.cross(U)*.47,POPPY)
				ring(0,0,.04,.377,.04,0.,BRASS,METAL,20)
			5:
				# Hexagonal oak parquet, edged with pale wax.
				for j in range(-3,4):
					for k in range(-3,4):
						var x:=.753*(k+(j&1)*.5)
						var z:=.653*j
						if x*x+z*z>5.38:continue
						ring(x,z,.028,.421,.028,.372,BRASS,METAL,6)
						ring(x,z,.028,.372,.028,0.,vary(PINE if j&1 else MOSS),WOOD,6)
						if (j+k)%3==0:ring(x,z,.034,.178,.034,0.,WAX,METAL,6)
				for s:float in S:
					for j in 5:
						var p:=Vector3(s*(1.144+sin(j*.67)) ,.036,j-.9)
						_petal(p,X*.583*s-Z*.233,Z*.187,MOSS)
			6:
				# A tarred causeway, with eight warm glass markers.
				for i in 21:
					var z:=(i-9.)*.273
					box(.088*sin(i),.017,z,2.663+.276*cos(i),.034,.26,vary(MIST),WOOD)
					for side:float in S:
						if i%5==2:
							band(side*1.052,z,.032,.121,.036,BRASS,METAL,8)
							band(side*1.052,z,.073,.089,.014,WAX,LIGHT,8)
						else:
							band(side*.939,z,.035,.039,.016,IRON,METAL,6)
				for s:float in S:box(.864*s,.046,.273,.072,.018,5.808,TAR,WOOD)
			8:
				# A splayed winter hide, hand-cut and fringed along its outline.
				for i in 56:
					var a:=i*TAU/56.
					var b:=a+TAU/56.
					var p:=_hide(a)
					var q:=_hide(b)
					face([U*.017,p,q],vary(Color("663821")),WOOD)
					face([p*.815+U*.012,p+U*.01,q+U*.01,q*.815+U*.012],vary(Color("bc8c5a")),WOOD)
					for j in 3:
						var f:=p.lerp(q,j/3.)
						var g:=p.lerp(q,(j+1.)/3.)
						face([f+U*.014,g+U*.014,(f+g)*rng.randf_range(.527,.564)],vary(OAK),WOOD)
				for s:float in S:
					for i in 4:
						var p:=Vector3(s*.643,.041,-1.362+i*.842)
						_petal(p,-X*.528*s+Z*.274,Z*.085,BONE)
			9:
				# Raised causeway beside a pair of sea-green evaporation pans.
				for s:float in S:
					var x:=1.881*s
					box(x,.018,.324,1.437,.026,5.242,TIDE,WOOD)
					box(x,.033,.324,1.312,.01,5.121,TEAL,WATER)
					for i in 11:
						var z:=.324+(i-5.)*.472
						rod(Vector3(x-.651,.051,z),Vector3(x+.651,.051,z),.031,FOAM,WOOD)
						for u:float in S:
							var p:=Vector3(x+.654*u,.053,z)
							rod(p,p+Z*.48,.041,BEAM,WOOD)
				for i in 17:
					box(0,.031,.322+(i-8.)*.306,2.193,.05,.29,vary(OAK),WOOD)
					for side:float in S:band(.943*side,.322+(i-8.)*.306,.05,.032,.024,BRASS,METAL,6)

	func _hide(a:float)->Vector3:
		var bulge:=.79+.736*pow(absf(sin(2.*a)),7)+.027*cos(17.*a)
		return Vector3(2.029*bulge*cos(a),.022,1.829*bulge*sin(a))

	func _bowl(p:Vector3,r:float,c:Color):
		var old:=start(p,0.,r)
		_profile(Vector3.ZERO,[.51,0.,.83,.227,1.,.58,.904,.624,.817,.518,0.,.518],[BEAM,OAK,BONE,BEAM,c],WOOD,10)
		frame=old

	func _coal(p:Vector3,r:float):
		var old:=start(p,0.,r)
		for i in 9:
			var q:=polar(0,0,0,.45,i*TAU/9.)
			var h:=rng.randf_range(.55,1.327)
			rod(q,q+U*h-X*.174,.266,vary(WAX),LIGHT,6,.005)
		frame=old

	func _refectory(i:int):
		box(0,.118,0,2.717,.23,1.832,ASH)
		box(0,.24,0,2.58,.059,1.739,IRON,METAL)
		for s:float in S:
			for j in 3:
				var p:=Vector3((j-1.)*.894,.238,.756*s)
				var top:=Vector3(p.x+.188*s,1.62+.29*(1.-absf(j-1.)),.227*s)
				_arch(p,p+U*1.456+Z*.197*s,top,.127,.014,BONE,WOOD,9)
				band(p.x,p.z,p.y,.145,.143,BRONZE,METAL,8)
			box(0,.424,s*.726,2.447,.114,.136,BEAM,WOOD)
		if i in [0,3]:
			for k in 4:
				var x:=(k-1.5)*.483
				rod(Vector3(x,.287,-.389),Vector3(x,.364,.389),.123,TAR,WOOD,6)
				_coal(Vector3(x,.374,0),.336)
			rod(Vector3(-1.221,1.11,0),Vector3(1.221,1.11,0),.044,IRON,METAL,6)
			for s:float in S:
				rod(X*s*1.09+U*.28,X*s*1.09+U*1.182,.059,IRON,METAL,6)
				rod(X*s*.317+U*1.1,X*s*.721+U*1.1,.151,BRONZE,WOOD,8,.221)
		else:
			for s:float in S:box(s*.922,.513,0,.144,.573,1.17,BEAM,WOOD)
			box(0,.78,0,2.416,.139,1.13,OAK,WOOD)
			for j in 5:_bowl(Vector3((j-2.)*.452,.851,.18*cos(j*PI)),.177,WINE)

	func _column(p:Vector3,h:float):
		var old:=start(p)
		_profile(Vector3.ZERO,[.291,0.,.291,.143,.212,.237,.196,h-.221,.273,h-.162,.298,h,.0,h],
			[BRICK,PLASTER,PLASTER,BONE,BRICK,PLASTER],STONE,12)
		for j in 8:
			var a:=j*PI*.25
			rod(polar(0,.223,0,.214,a),polar(0,h-.193,0,.199,a),.019,BONE,WOOD,5)
		frame=old

	func _atrium(i:int):
		if i in [0,1]:
			var o:=Vector3.ZERO
			_profile(o,[.973,0.,1.026,.185,.937,.269,.891,.213,.0,.213],[BRICK,PLASTER,BONE,TEAL],STONE,20)
			ring(0,0,.245,.901,.245,0.,TEAL,WATER,20)
			_profile(o,[.342,.228,.16,.762,.414,.889,.461,1.051,.383,.976,0.,.976],[PLASTER,BRICK,BONE],STONE,16)
			for j in 7:
				var a:=j*TAU/7.
				var p:=polar(0,.247,0,.772,a)
				_arch(U*1.063,U*1.622+p*.689,p,.021,.014,FOAM,WATER,7)
				_flower(p,.114)
			for s:float in S:
				_column(X*s*1.19-Z*.727,1.667+.55*s)
				_flower(X*s*1.19-Z*.727+U*(1.667+.55*s),.208)
		else:
			box(0,.201,0.,2.69,.4,1.602,PLASTER)
			box(0,.432,0.,2.706,.117,1.648,BRICK,WOOD)
			for n in 4:
				var q:=X*(n-1.5)*.626+U*.536
				box(q.x,.518,0,.607,.09,1.553,vary(TEAL),WOOD)
				_flower(q+U*.024,.194)
			for s:float in S:_column(X*s*1.207-Z*.693,.977)

	func _hive(p:Vector3,r:float):
		var old:=start(p,0.,r)
		for i in 7:
			var y:=i*.156
			var w:=.596*sqrt(1.-y*y)
			ring(0,0,y,w,y+.117,w*.934,vary(HONEY),WOOD,12)
			var next_width:=.596*sqrt(maxf(0.,1.-(y+.156)*(y+.156)))
			ring(0,0,y+.117,w*.934,y+.156,next_width,BEAM,WOOD,12)
		rod(Vector3(0,.234,.516),Vector3(0,.234,.593),.142,TAR,WOOD,8,.119)
		frame=old

	func _apiary(i:int):
		if i in [0,1]:
			var inward:=1. if i==0 else -1.
			var foot:=-X*inward*.629-Z*.252
			_arch(foot,foot+U*1.273-X*.338*inward,U*2.423,.384,.177,BEAM,WOOD)
			for j in 7:
				var a:=j*TAU/7.
				var lower:=polar(foot.x,.044,foot.z,.67,a)
				rod(foot+U*.461,lower,.148,vary(OAK),WOOD,6,.057)
				var tip:=polar(0,2.63+.226*sin(a*3.),0,.941,a)
				rod(U*2.27,tip,.114,BEAM,WOOD,6,.029)
				for k in 5:
					var t:=k*TAU/5.
					var d:=X*cos(t)+Z*sin(t)
					_petal(tip,d*.438+U*.117,d.cross(U)*.191,vary(MOSS),CLOTH)
			for k in 2:
				var p:=Vector3(inward*(.351+.595*k),.684,.136)
				var q:=Vector3(p.x,2.525,p.z)
				rod(U*2.384,q,.048,BEAM,WOOD,6)
				rod(p,q,.026,BRASS,METAL,5)
				_hive(p+U*(.356*k),.642-.121*k)
				rod(foot+U*.462,p,.134,OAK,WOOD,6)
		else:
			for j in 3:
				var x:=(j-1.)*.869
				band(x,0,0,.286,.736,BEAM,WOOD,10)
				band(x,0,.728,.498,.086,vary(HONEY),WOOD,6)
				ring(x,0,.817,.462,.817,.393,BRASS,METAL,6)
				_bowl(Vector3(x,.821,0),.236,HONEY)
			for s:float in S:
				rod(Vector3(-1.14,.331,s*.818),Vector3(1.14,.331,s*.818),.153,OAK,WOOD,8)
				for j in S:band(j*.973,s*.818,0,.127,.264,BEAM,WOOD,7)

	func _lamp(p:Vector3,k:float):
		var old:=start(p,0.,k)
		_profile(Vector3.ZERO,[.228,0.,.259,.091,.172,.15,.218,.52,.283,.579,.064,.761,0.,.761],
			[IRON,BRONZE,Color("c38441"),BRASS,IRON,BRONZE],METAL,9)
		ring(0,0,.152,.186,.517,.232,Color("ca8741"),LIGHT,9)
		for j in 4:
			var a:=j*PI*.5
			rod(polar(0,.14,0,.197,a),polar(0,.526,0,.241,a),.022,TAR,METAL,5)
		_arch(X*.072+U*.715,U*1.064,-X*.072+U*.715,.021,.021,BRASS,METAL,6)
		frame=old

	func _watch(i:int):
		# Bog-oak sentry benches, paired lamps and an open peat stove.
		var left:=-1. if i%2==0 else 1.
		for s:float in S:
			var p:=Vector3(.941*s,0,-.479)
			var h:=2.221 if i<2 else 1.314
			band(p.x,p.z,.0,.133,h+.087,BEAM,WOOD,9)
			for y in [.164,h-.431,h-.026]:band(p.x,p.z,y,.148,.069,IRON,METAL,9)
			rod(p+U*h,p+U*h+Z*.528,.068,OAK,WOOD,7)
			rod(p+U*(h-.46),p+U*h+Z*.469,.041,BRONZE,METAL,5)
			_lamp(p+U*(h-.883)+Z*.437,.996)
		for j in 6:
			var p:=Vector3(0,.144+j*.156,-.476)
			rod(p-X*1.093,p+X*1.093,.108,vary(MIST),WOOD,7)
		if i<2:
			var o:=X*left*.348+Z*.264
			_profile(o,[.481,0.,.593,.178,.548,.661,.621,.773,.634,.882,.548,.915,.483,.799,0.,.799],
				[ASH,IRON,BRONZE,TAR],METAL,14)
			_coal(o+U*.81,.39)
			rod(o+X*left*.561+U*.433,o+X*left*.561+U*1.321,.062,IRON,METAL,7)
			rod(o+X*left*.561+U*1.282,o+U*1.282,.051,IRON,METAL,6)
			_arch(o-X*.156+U*1.163,o+U*1.423,o+X*.156+U*1.163,.018,.018,IRON,METAL,6)
			_bowl(o+U*1.093,.188,TAR)
		else:
			for s:float in S:
				box(.951*s,.222,.258,.228,.441,.877,BEAM,WOOD)
			for j in 5:box(0,.482,.226+(j-2.)*.208,2.437,.143,.201,vary(OAK),WOOD)
			for k in 3:box((k-1.)*.762,.585,.214,.726,.106,.937,vary(MIST),WOOD)
			for j in 2:_bowl(Vector3(.917*left,.646,j*.397),.171,WAX)

	func _antler(p:Vector3,r:float):
		var old:=start(p,0.,r)
		for s:float in S:
			var last:=Vector3.ZERO
			for j in 7:
				var t:=(j+1.)/7.
				var q:=X*s*(.863*sin(1.876*t))+U*(.462*t+.703*t*t)-Z*.14*t
				rod(last,q,.113-j*.014,vary(BONE),WOOD,6,.099-j*.014)
				if j in [1,2,3,4]:
					_arch(q,q+U*.268,q+U*(.638-j*.064)-X*s*.169,.065,.006,BONE,WOOD,4)
				last=q
		frame=old

	func _lodge(i:int):
		# Split logs, iron cooking tripod and cross-cut stump tables.
		if i in [0,3]:
			for j in 10:
				var a:=j*TAU/10.
				var p:=polar(0,.012,0,.658,a)
				var q:=polar(0,.012,0,.658,a+.574)
				rod(p,q,.148,vary(STONE_GREY),STONE,6)
			_coal(U*.066,.587)
			for j in 3:
				var a:=j*TAU/3.+.314
				rod(polar(0,0,0,.978,a),polar(0,1.847,0,.109,a+PI),.063,BEAM,WOOD,7,.041)
			rod(U*1.74,U*1.231,.024,IRON,METAL,5)
			_arch(X*.369+U*.936,U*1.562,-X*.369+U*.936,.026,.026,IRON,METAL)
			_profile(Vector3.ZERO,[.147,.61,.413,.739,.459,.962,.421,1.08,.329,1.037,0.,1.037],[IRON,ASH,BRONZE,TAR,BRICK],METAL,16)
			for side:float in S:
				for j in 3:
					var p:=Vector3(side*1.137,.128+(j/2)*.263,(j%2)*.376)
					rod(p-Z*.74,p+Z*.426,.148,vary(BEAM),WOOD,8)
					rod(p+Z*.426,p+Z*.452,.128,BONE,WOOD,8,.001)
		else:
			_profile(Vector3.ZERO,[.681,0.,.493,.42,.518,.676,.793,.736,.814,.881,0.,.881],[BEAM,OAK,BEAM,OAK,BONE],WOOD,16)
			for j in 6:
				var r:=.127+j*.123
				ring(0.,0.,.887,r,.887,r-.026,OAK,WOOD,18)
			_bowl(Vector3(-.226,.898,.164),.313,MOSS)
			for s:float in S:
				for q:float in S:
					band(s*1.09,q*.436,.011,.304,.457,OAK,WOOD)
					band(s*1.09,q*.436,.464,.312,.043,BONE,WOOD)
			_antler(U*.896-Z*.286,.834)

	func _hull(length:float,width:float,scale_y:float):
		# Shaped ribs, planked clinker sides and upturned stem.
		for side:float in S:
			for i in 14:
				var a:=i*PI/14.
				var b:=(i+1)*PI/14.
				var p:=Vector3(length*cos(a),scale_y*(.833+.377*pow(cos(a),4)),side*width*sin(a))
				var q:=Vector3(length*cos(b),scale_y*(.833+.377*pow(cos(b),4)),side*width*sin(b))
				var x:=Vector3(p.x*.838,.123,p.z*.353)
				var y:=Vector3(q.x*.838,.123,q.z*.353)
				for j in 3:
					var t:=j/3.
					var f:=(j+1.)/3.
					face([x.lerp(p,t),y.lerp(q,t),y.lerp(q,f),x.lerp(p,f)],[BEAM,TEAL,BONE][j],WOOD)
				rod(p,q,.042,OAK,WOOD,5)
				if i%2==1:rod(x,p,.042,BEAM,WOOD,5)
		rod(X*length*.867+U*.132,-X*length*.867+U*.132,.144,TAR,WOOD,7)

	func _net(o:Vector3,w:float,h:float):
		var old:=start(o)
		rod(-X*w*.5,X*w*.5,.047,BEAM,WOOD,7)
		for i in range(-8,9):
			var x:=w*i/16.
			var end:=minf(h,(w*.5-absf(x))/.55)
			if end>.025:
				for s:float in S:
					rod(X*x,X*(x+end*.55*s)-U*end+Z*end*.137,.013,BONE,WOOD,3)
			if i%4==0:jewel(x,-.091,.021,.071,BRICK)
		frame=old

	func _quay(i:int):
		if i<2:
			_hull(1.389,.769,1.)
			for j in 6:box((j-2.5)*.346,.702,0,.319,.056,1.25-.214*absf(j-2.5),vary(OAK),WOOD)
			for j in 3:
				var x:=(j-1.)*.561
				_bowl(Vector3(x,.733,.153*cos(PI*j)),.229,FOAM)
			for s:float in S:
				rod(X*.981*s-Z*.409,X*.981*s+U*1.971-Z*.409,.044,BEAM,WOOD,6)
				band(.986*s,-.409,1.91,.087,.086,BRASS,METAL,8)
			_net(Vector3(0,1.872,-.411),2.229,.959)
		else:
			# Each open pan has different-sized crystals growing out of brine.
			for s:float in S:
				for d:float in S:band(s*1.111,d*.663,.0,.128,.871,vary(BEAM),WOOD,8)
				box(0,.572,s*.721,2.61,.311,.091,TEAL,WOOD)
				box(s*1.28,.572,0,.088,.311,1.469,BEAM,WOOD)
			box(0,.517,0,2.53,.081,1.38,TIDE,WOOD)
			box(0,.597,0,2.53,.019,1.37,TEAL,WATER)
			for j in 23:
				var p:=Vector3(rng.randf_range(-1.04,1.04),.607,rng.randf_range(-.52,.52))
				var q:=p+U*rng.randf_range(.084,.446)
				rod(p,q,.114,vary(FOAM),WOOD,5,.143)
				rod(q,q+U*.081,.143,BONE,WOOD,5,.005)

	func _monument(id:int):
		match id:
			2:
				for s:float in S:
					_arch(Vector3(.726*s,1.74,-.313),Vector3(1.459*s,2.437,-.412),Vector3(1.156*s,3.254,-.651),.148,.009,BONE,WOOD)
					for j in 4:
						var q:=Vector3(.674*s,.84+j*.328,-.299)
						_arch(q,q+X*s*.62+U*.142,q+X*s*.379+U*.537,.074,.007,BONE,WOOD,6)
					_arch(Vector3(.213*s,1.832,.905),Vector3(.482*s,2.368,1.048),Vector3(.812*s,1.817,.614),.068,.028,BRASS,METAL,8)
					rod(Vector3(.628*s,.477,.111),Vector3(.38*s,1.281,.776),.096,BONE,WOOD,8,.009)
			3:
				for s:float in S:
					var h:=2.719 if s<0 else 1.695
					var last:=Vector3(.721*s,0,.31)
					for j in 21:
						var p:=polar(.725*s,(j+1.)*h/21.,0,.322,(j+1.)*.412)
						rod(last,p,.037,PINE,WOOD,5)
						var d:=p-Vector3(.725*s,p.y,0)
						_petal(p,d+U*.14,d.cross(U)*.418,vary(MOSS),CLOTH)
						if j%4==1:_flower(p,.137)
						last=p
				for j in 8:
					var p:=polar(0,.266,0,.967,j*TAU/8.)
					_flower(p,.147)
			5:
				for j in 12:
					var a:=j*PI/6.
					var p:=polar(0,.651,0,1.039,a)
					var q:=polar(0,.651,0,1.039,a+PI/6.)
					_arch(p,p.lerp(q,.5)-U*.303,q,.036,.034,PINE,WOOD,5)
					jewel(p.x,p.y,p.z,.085,HONEY)
					if j%3==1:_hive(p,.472)
				for side:float in S:
					var p:=Vector3(.781*side,2.73,-.217)
					if side<0.:_arch(p,U*3.005-Z*.32,Vector3(-.78*side,2.73,-.219),.043,.043,BRASS,METAL)
					_heartleaf(p)
			6:
				for j in 8:
					var p:=Vector3((j-3.5)*.313,1.97+.251*cos(j*PI),.05)
					rod(p-Z*.233-U*.536,p,.051,IRON,METAL)
					_lamp(p,.579)
			8:
				rod(Vector3(-.417,.433,-.237),Vector3(-.417,1.69,-.237),.089,OAK,WOOD,7)
				_antler(Vector3(-.417,1.668,-.237),.89)
				for i in 5:
					var p:=polar(0,.048,0,.921,i*TAU/5.)
					for j in 8:
						var t:=j*TAU/8.
						var h:=.234+.068*cos(t*3.)
						_petal(p,Vector3(.214*sin(t),h,.178*cos(t)),Vector3(cos(t),0,-sin(t))*.089,MOSS,CLOTH)
						if j%2==0:jewel(p.x+.15*sin(t),p.y+h,p.z+.13*cos(t),.065,TIDE)
			9:
				_net(Vector3(0,2.057,.124),1.749,.853)
				for s:float in S:
					var p:=Vector3(.79*s,0,-.51)
					rod(p,p+U*2.122,.053,BEAM,WOOD,7)
					rod(p+U*2.056,p+U*2.056+Z*.656,.037,BONE,WOOD,6)
					_lamp(p+U*2.066,.736)
					for j in 5:
						var q:=Vector3(.113*s*(j+1),.172,.926)
						rod(q,q+U*(.159+.107*sin(j)),.088,FOAM,WOOD,5,.016)

	func _heartleaf(p:Vector3):
		for j in 7:
			var a:=j*TAU/7.
			var d:=Vector3(cos(a),sin(a),.188)
			_petal(p,d*.478,Vector3(d.y,-d.x,0)*.168,vary(MOSS),CLOTH)
		jewel(p.x,p.y,p.z+.065,.087,HONEY)

	func _sign(id:int):
		# Each exterior borrows the profile of its own working interior.
		var old:=start(Vector3(0,3.536,2.666))
		match id:
			2:
				for s:float in S:
					for j in 4:
						var p:=X*s*(.492+.304*j)
						_arch(p-Z*.773,p+U*.27,p+U*(.691+.143*j)+X*.209*s,.118,.013,BONE,WOOD)
					rod(X*s*.623-Z*.742,X*s*.682+U*.361,.034,BRONZE,METAL)
			3:
				for s:float in S:
					var p:=Vector3(1.318*s,-.072,0.)
					rod(p,p-Z*.758,.085,BRICK,STONE)
					_column(p,.923)
					for j in 4:_flower(p+X*(j-1.5)*.192+U*.96,.137)
				_arch(-X*1.316+U*.902,U*1.474,X*1.316+U*.902,.086,.086,PLASTER,STONE,14)
				for j in 8:
					var x:=(j-3.5)*.313
					_flower(X*x+U*(1.244-.139*x*x),.154)
			5:
				for i in 3:
					var p:=X*(i-1)*.93
					rod(p-Z*.822,p,.084,BEAM,WOOD)
					_hive(p,.706)
					rod(p+U*.671,p+U*.939,.033,BEAM,WOOD,6)
					_heartleaf(p+U*.877)
			6:
				for s:float in S:
					rod(X*s*1.453-Z*.733,X*s*1.453,.107,BEAM)
				rod(-X*1.467,X*1.467,.074,BEAM,WOOD,7)
				for i in 8:_lamp(X*(i-3.5)*.364,.653)
			8:
				rod(-Z*.804,Z*.009,.152,OAK,WOOD,7)
				_antler(Vector3.ZERO,1.122)
				for s:float in S:
					_arch(X*s*.757+U*.457-Z*.759,X*s*1.136+U*.61,X*s*.879+U*.693,.078,.051,BEAM)
			9:
				rod(U*.331-Z*.94,U*.331+Z*.227,.085,BEAM)
				_hull(1.37,.476,.783)
				for s:float in S:
					rod(X*s*1.17-Z*.912,X*s*1.17+U*.199,.071,BEAM,WOOD,7)
					rod(X*s*1.17+U*.199,X*s*1.17+U*.635,.037,BONE,WOOD,7)
		frame=old
