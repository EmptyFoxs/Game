extends "res://districts/passes34.gd"

# W5. Local workshops and kitchens follow the six lamps of Voyage.
const Paving=preload("res://districts/paving.gd")
const NAMES={
	21:"Мелкая ячея",22:"Обратный ход",23:"В зелёном свете",
	24:"Восемнадцать капель",25:"Клык в железе",26:"Два фитиля"
}
const FINISH={
	21:[Paving.WOOD,Paving.WOOD_N,Color("92a9a4"),Color("97e2da"),Color("fad88b")],
	22:[Paving.WOOD,Paving.WOOD_N,Color("af815f"),Color("ffad6c"),Color("75c29e")],
	23:[Paving.TILES,Paving.TILES_N,Color("90a9bb"),Color("87cbff"),Color("edc963")],
	24:[Paving.WOOD,Paving.WOOD_N,Color("9f6c58"),Color("c7e295"),Color("ff9193")],
	25:[Paving.WOOD,Paving.WOOD_N,Color("c1dce3"),Color("91ceff"),Color("cee7e9")],
	26:[Paving.STONE,Paving.STONE_N,Color("65585b"),Color("fe7a32"),Color("fac871")]
}
const SAY={
	21:"Сетевязальщица Лив распускает лучшую сеть в слободе. А на столе у неё два обрывка толстого каната.",
	22:"У маяка две стрелки. Медники уверяют, что одна из них умеет врать. Налей мастеру чаю, пусть покажет.",
	23:"Сын стеклодува принёс в таверну синие и жёлтые стёкла. С тех пор на стене висит портрет моря.",
	24:"В трактире держат восемнадцать чашек. Когда садовница поливает цветы, все разом умолкают и считают капли.",
	25:"Цепь на маяке погрызена. У каждого порога в посёлке я нашёл такую же цепочку. Ни одной со следами зубов.",
	26:"Углежог рисует мелом на чёрном столе. Одна черта уходит к глубокому фарватеру, вторая теряется у рифа."
}
const REPLY={
	21:["Сетевязальщица","Мелкую рыбу я всегда отпускала. Крепкий канат не вяжут из старых сетей. Зато на плот хватит."],
	22:["Медник","Под столешницей два колеса. Толкнёшь медное вперёд, латунное отступит. Смотри на риски, а не на концы стрелок."],
	23:["Стеклодув","Жёлтая полоска смотрит на восток, синяя на запад. Сложи их на просвет. Видишь цвет воды над отмелью?"],
	24:["Садовница","Каждую секунду я роняю одну каплю. Пока последняя летит, лилия должна уже коснуться солёной воды. Так мы учим детей."],
	25:["Звонарь","Наши цепи охраняют пустые крюки. Белая пасть идёт на свет. Кто ж рискнёт повесить фонарь у дома?"],
	26:["Углежог","Скалы режут деревянный борт, как хлеб. Лодки проходят только на отмели. Дальше на моей карте ставит точки боцман."]
}
const WATERLINE=Color("225e6a")
const LINEN=Color("d5c9a9")
const NICKEL=Color("809298")
const HULL=Color("733e31")
const PRUSSIAN=Color("3168c9")
const SEAGREEN=Color("4fbc86")
const LILY=Color("ed7695")
const LACQUER=Color("a02d32")
const MOON=Color("a0ddd0")
const GLACIER=Color("5aa1cd")
const COAL=Color("26262e")
const SLAG=Color("6d4141")
const TORCH=Color("ef6e24")

func _crest(id:int)->Array:
	match id:
		21:return [WATERLINE,LINEN,OXIDE]
		22:return [OXIDE,BRONZE,COPPER]
		23:return [PRUSSIAN,SILVER,GOLD]
		24:return [LACQUER,MOON,LILY]
		25:return [BLUE,GLACIER,SNOW]
		_:return [COAL,CINDER,FIRE]

func _bay(id:int,j:int):
	match id:
		21:_fisher(j)
		22:_dock(j)
		23:_kiln(j)
		24:_garden(j)
		25:_snow(j)
		26:_forge(j)

func _frieze(id:int):
	_lamps(Vector3(0,.594,-.078),.356)
	var colors:=_crest(id)
	box(0,0,-.057,4.97,.913,.096,colors[0],WOOD)
	for j in 20:
		var x:=(j-9.5)*.241
		var lip:=Vector3(x,.328+.084*cos(j*.65),0)
		var end:=Vector3(x-.083,-.254-.105*sin(j*.65),0)
		rod(lip,end,.078,colors[1],METAL,6,.019)
		jewel(end.x,end.y,end.z,.058,colors[2],GLASS)

func _inlay(id:int):
	match id:
		21:
			for j in 19:
				var z:=(j-7)*.294
				var offset:=.519*sin(j*.408)
				box(offset,.022,z,2.958+.204*sin(.725*j),.027,.277,vary(WATERLINE),WOOD)
				for s:float in S:
					rod(Vector3(offset+.889*s,.047,z),Vector3(offset+.678*s,.047,z-.139),.036,LINEN,WOOD,5)
		22:
			for j in 9:
				var x:=(j-4)*.387
				box(x,.027,.489,.359,.022,5.28-.713*absf(x),vary(OXIDE),METAL)
				for n in 6:band(x,(n-1.62)*.727,.041,.056,.011,BRONZE,METAL,7)
			for s:float in S:
				box(0,.052,.814*s+.257,3.634,.018,.131,BRASS,METAL)
		23:
			for j in 8:
				for k in 7:
					var x:=(k-3)*.629
					var z:=(j-2.93)*.713
					var p:=Vector3(x,.022,z)
					var tint:=PRUSSIAN if k+j<6 else GOLD
					if k+j in [6,7]:tint=SEAGREEN
					face([p-Z*.363,p-X*.298,p+Z*.363,p+X*.298],vary(tint),GLASS)
					for s:float in S:
						rod(p-Z*.363,p-X*.298*s,.018,IRON,METAL)
						rod(p+Z*.363,p-X*.298*s,.018,IRON,METAL)
		24:
			band(0,0,.01,2.314,.015,PINE,WOOD,36)
			for i in 18:
				var a:=i*TAU/18.
				var p:=polar(0,.036,0,.311,a)
				var l:=polar(0,.036,0,1.384,a-.152)
				var r:=polar(0,.036,0,1.384,a+.152)
				var q:=polar(0,.036,0,1.812,a)
				face([p,l,q,r],vary(LILY if i%2 else IVORY),METAL)
				ring(2.048*sin(a),2.048*cos(a),.029,.114,.029,0.,MOON,GLASS,8)
			band(0,0,.03,.317,.022,GOLD,METAL,18)
		25:
			for j in 14:
				var z:=(j-4.77)*.378
				var width:=1.994+.731*cos(j*.733)
				box(0,.022,z,width,.026,.369,vary(GLACIER),WOOD)
				for s:float in S:
					face([Vector3(s*width*.511,.041,z-.174),Vector3(s*.146,.041,z+.129),Vector3(s*width*.511,.041,z+.183)],SNOW,METAL)
		26:
			for j in 11:
				var z:=(j-4)*.494
				var offset:=.115*sin(j*1.69)
				for s:float in S:
					box(offset+1.091*s,.023,z,2.111,.038,.462,vary(COAL),STONE)
					rod(Vector3(offset+.251*s,.062,z),Vector3(offset+1.243*s,.062,z+.361),.027,TORCH,METAL)

func _net(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for s:float in S:
		box(1.241*s,.947,0,.179,1.892,.207,BEAM,WOOD)
		box(1.227*s,.059,0,.314,.128,1.476,LINEN,WOOD)
	for x in 10:
		var t:=(x-4.5)*.269
		var top:=Vector3(t,1.547+.188*t*t,0)
		jewel(t,top.y,0,.097,LINEN if x%2 else TORCH)
		for j in 5:
			var p0:=top-U*.24*j+Z*.078*sin(j)
			for s:float in S:
				rod(p0,p0+X*.134*s-U*.128,.018,REED)
				rod(p0+X*.134*s-U*.128,p0-U*.24,.018,LINEN)
		if x%2:
			var fish:=top-U*.746+Z*.216
			rod(fish+U*.139,fish-U*.151,.104,NICKEL,METAL,6,.038)
			rod(fish-U*.151,fish-U*.242,.027,WATERLINE,METAL,5,.092)
			jewel(t,fish.y+.152,fish.z,.103,SILVER)
			jewel(t+.044,fish.y+.169,fish.z+.089,.028,TAR)
	frame=old

func _fisher(j:int):
	if j%2==0:_net(Vector3.ZERO,1.132 if j==0 else .886)
	else:
		for s:float in S:
			var p:=X*.728*s
			_lathe(p,[.578,0,.607,.219,.682,.83,.604,.831,.551,.663,0.,.663],[IRON,BEAM,LINEN,TAR,WATERLINE],WOOD,12)
			for i in 4:
				var q:=polar(p.x,.691,0,.326,i*1.571)
				jewel(q.x,q.y,q.z,.189,SILVER if j==1 else OXIDE)
			for i in 3:ring(p.x,0,.241*i+.14,.629+.022*i,.241*i+.21,.628+.022*i,IRON,METAL,12)

func _dock(j:int):
	if j%2==0:
		# Three patinated derricks pick up a single sheet of beaten copper.
		for s:float in S:
			var p:=X*.997*s-Z*.344
			box(p.x,.958,p.z,.174,1.917,.218,TAR,WOOD)
			rod(p+Z*1.223,p+U*1.551,.136,OXIDE,METAL,6)
			box(p.x,.125,0,.371,.214,1.953,BEAM,WOOD)
		rod(Vector3(-1.247,1.957,-.344),Vector3(1.247,1.957,-.344),.144,COPPER,METAL,8)
		_wheel(Vector3(.932,1.936,-.121),.378)
		for s:float in S:rod(Vector3(.61*s,1.922,-.29),Vector3(.61*s,.899,.039),.027,IRON,METAL)
		for i in 10:
			var a:=(i-5)*.169
			var b:=a+.166
			var panel:=Vector3(a,.623+a*a*.463,-.352)
			var q:=Vector3(b,.623+b*b*.463,-.352)
			face([panel,panel+Z*.881,q+Z*.881,q],vary(COPPER),METAL)
	else:
		var h:=.711 if j==1 else .971
		for s:float in S:
			var x:=s*.947
			box(x,.5*h,0,.191,h,1.659,TAR,WOOD)
			box(x,.062,0,.317,.128,1.798,OXIDE,METAL)
		box(0,h,0,2.642,.127,1.686,BEAM,WOOD)
		_gear(Vector3(-.454,h+.074,.103),.649,18,COPPER)
		_gear(Vector3(.618,h+.074,-.051),.414,12,OXIDE)
		if j==1:
			for s:float in S:rod(Vector3(s*.416,h+.152,0),Vector3(s*.718,h+.152,.38),.067,GOLD,METAL,6,.015)

func _glassfan(p:Vector3,k:float):
	var old:=start(p,0.,k)
	var base:=U*.112
	for j in 10:
		var a:=PI*j/10.
		var b:=a+PI*.097
		var u:=X*cos(a)+U*sin(a)
		var v:=X*cos(b)+U*sin(b)
		var color:=GOLD if j<4 else (SEAGREEN if j<6 else PRUSSIAN)
		face([base,base+u*1.186,base+v*1.186],vary(color),GLASS)
		rod(base,base+u*1.186,.026,IRON,METAL)
		rod(base+u*1.186,base+v*1.186,.049,SILVER,METAL)
		rod(base+u*.779,base+v*.779,.017,SILVER,METAL)
	box(0,.068,0,2.461,.133,.396,IRON,METAL)
	jewel(0,.17,.163,.133,JADE,GLASS)
	frame=old

func _kiln(j:int):
	if j%2==0:
		for s:float in S:
			var x:=.941*s
			band(x,0,0,.263,.167,IRON,METAL)
			rod(X*x,X*x+U*1.096,.093,SILVER,METAL,8)
		_glassfan(U*.994,1.125 if j==0 else .891)
	else:
		for i in 3:
			var p:=Vector3((i-1)*.817,0,(i%2-.5)*.718)
			var h:=.616+.361*((j+i*2)%3)
			_lathe(p,[.391,0,.461,.132,.167,.281,.151,h,.423,h+.143,0.,h+.153],[IRON,BRONZE,SILVER,IRON,IRON],METAL,12)
			for s:float in S:
				var q:=p+U*(h+.164)+X*.174*s
				var top:=q+U*(.438+.251*s)
				rod(q,top,.167,PRUSSIAN if s<0 else GOLD,GLASS,6,.102)
				rod(top,top+U*.136,.102,SEAGREEN,GLASS,6,.004)

func _lily(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for j in 12:
		var a:=TAU*j/12.
		var v:=X*cos(a)+Z*sin(a)
		var side:=v.cross(U)*.167
		var mid:=v*.413+U*.141
		var tip:=v*(.691 if j%2 else .481)+U*(.292 if j%2 else .579)
		face([Vector3.ZERO,mid-side,tip,mid+side],vary(LILY if j%2 else IVORY),CLOTH)
		rod(Vector3.ZERO,tip,.012,MOON,METAL)
	for i in 6:
		var tip:=polar(0,.305,0,.134,i*PI/3.)
		rod(Vector3.ZERO,tip,.023,GOLD,METAL)
		jewel(tip.x,tip.y,tip.z,.043,FIRE,LIGHT)
	frame=old

func _garden(j:int):
	var h:=.431 if j%2==0 else .779
	_lathe(Vector3.ZERO,[.723,0,.774,.134,.531,.216,.993,h,.912,h+.093,.79,h,0.,h],[TAR,BRASS,LACQUER,BRASS,LACQUER,MOON],WOOD,20)
	ring(0,0,h+.053,.857,h+.053,0.,MOON,WATER,24)
	_lily(U*(h+.062),1.176)
	if j==0 or j==3:
		for s:float in S:
			box(1.086*s,.888,0,.139,1.776,.181,LACQUER,WOOD)
			box(1.086*s,.119,0,.287,.239,.31,BRONZE,METAL)
			rod(Vector3(.759*s,1.971,0),Vector3(1.086*s,1.491,0),.071,BRASS,METAL)
		for i in 15:
			var x:=(i-7)*.183
			var y:=1.886+.157*x*x
			box(x,y,0,.193,.127,1.273,vary(LACQUER),TILE)
			rod(Vector3(x,y+.087,-.673),Vector3(x,y+.087,.677),.053,JADE,METAL,8)
		for x:float in [-.74,.74]:
			rod(Vector3(x,1.873,.541),Vector3(x,1.58,.541),.014,BRASS,METAL)
			jewel(x,1.493,.54,.092,LILY,LIGHT)

func _watch(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.451,0,.496,.214,.279,.293,.321,.419,.318,.931,.39,.944,.107,1.227,0.,1.291],[IRON,BLUE,IRON,FROST,IRON,GLACIER,SILVER],GLASS,12)
	for i in 6:
		var post:=polar(0,.397,0,.322,i*PI/3.)
		rod(post,post+U*.536,.042,IRON,METAL)
	frame=old

func _snow(j:int):
	if j%2==0:
		for i in 6:
			var x:=(i-2.5)*.384
			var foot:=Vector3(x,0,.544*cos(i*PI))
			var top:=foot+U*(1.128+.442*sin(i*.742)+(.814 if j==0 else .207))
			rod(foot,top,.293,GLACIER,GLASS,7,.122)
			rod(top,top+U*.372,.122,SNOW,GLASS,7,.013)
		_watch(Vector3.ZERO,1.287)
	else:
		for k in 3:
			var x:=(k-1)*.851
			band(x,0,0,.433,.521,LINEN,WOOD,9)
			ring(x,0,.361,.446,.443,.446,IRON,METAL,9)
			_watch(Vector3(x,.523,0),.749+.285*(k%2))

func _furnace(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for j in 6:
		var y:=j*.231
		var r:=1.-.096*j
		for i in 12:
			if j in [1,2,3] and i in [0,1,11]:continue
			var a:=TAU*(i+.5*(j%2))/12.
			var pos:=polar(0,y+.11,0,r,a)
			var before:=start(pos,a)
			box(0,0,0,r*.522,.219,.286,vary(SLAG),STONE)
			frame=before
	for i in 11:
		var fire:=polar(0,.226,0,rng.randf_range(.084,.667),i*.831)
		rod(fire,fire+U*(.271+.451*rng.randf()),.214,TORCH if i%2 else FIRE,LIGHT,7,.019)
	_lathe(U*1.373,[.607,0,.459,.163,.451,.399,.579,.497,.481,.523,.419,.391,0.,.391],[IRON,COAL,IRON,COAL,TAR,TAR],METAL,12)
	frame=old

func _forge(j:int):
	if j%2==0:_furnace(Vector3.ZERO,1.132 if j==0 else .818)
	else:
		for s:float in S:
			box(.934*s,.467,0,.226,.931,1.536,SLAG,STONE)
			box(.934*s,.093,0,.345,.186,1.746,IRON,METAL)
		box(0,.917,0,2.445,.212,1.734,COAL,STONE)
		for s:float in S:
			var p:=Vector3(-1.,1.046,.128)
			for i in 8:
				var q:=Vector3(-.775+.213*i,1.046,.288*s+.213*sin(i))
				rod(p,q,.026,IVORY,WOOD)
				p=q
			jewel(.799,1.094,.284*s,.122,FIRE if s>0 else LAKE,GLASS)

# A snapshot of the existing sea campaign on arrival, never a second save.
# Clearing another lamp changes a brass wick to a lit lens on next entry.
var mask:=0
var result:=0
var thread:=""

func build(hall:Node3D)->ArrayMesh:
	mask=hall.sea.get("lights",0)
	result=hall.sea.get("ending",0)
	thread=hall.sea.get("rope","")
	return super.build(hall)

static func reply(id:int,sea:Dictionary)->String:
	var lamps:int=sea.get("lights",0)
	if not (lamps&(1<<(id-21))):return REPLY[id][1]
	match id:
		21:
			if sea.get("rope","")=="skiff":return "Эльса вытащили. Сейф пусть лежит, сколько ему вздумается. Он обещал починить второй фонарь на Чёрном мысу."
			return "Сейф подняли. Пустую сеть повесили у двери. В неё каждый кладёт монету для семьи боцмана."
		22:return "Верхняя риска на обоих колёсах. Один оборот, и бухта снова видна с моря. Дай руку, я покажу, как гудит стол."
		23:return "Трещина больше не видна. Утром на окне я нашёл зелёный след твоей ладони. Стекло с ним оставил для школы."
		24:return "Я успела насчитать семнадцать капель. А потом зажглась лилия. Теперь у ключа малыши пускают кораблики."
		25:return "Цепь лопнула. В комнату впервые за зиму пробился луч маяка. Крюк над дверью занят фонарём."
		26:
			match sea.get("ending",0):
				1:return "Сухогрузы прошли. Агни растопила печь, все три буханки уже на столе. Крошки не сметай. Это лодки за рифом."
				2:return "Дети с лодок взяли мой мел. Вот эта тонкая белая линия уходит на рейд. Там ждёт сестра Наи."
				3:return "Две вспышки, пауза. Эльс провёл всех. За столом тесно. Уступишь место? Эти сёстры давно не виделись."
	return REPLY[id][1]

func _lamps(p:Vector3,step:float):
	for i in 6:
		var q:=p+X*((i-2.5)*step)
		var lit:=bool(mask&(1<<i))
		band(q.x,q.z,q.y,.118,.158,BRONZE,METAL,8)
		if lit:
			jewel(q.x,q.y+.239,q.z,.124,GOLD,LIGHT)
			rod(q+U*.246,q+U*.428,.084,TORCH,LIGHT,6,.003)
		else:
			band(q.x,q.z,q.y+.149,.072,.049,COAL,METAL,8)

func _relic(id:int):
	match id:
		21:
			_net(-Z*.548,.956)
			if thread=="skiff":
				# The boatman's dry wick survives on the bollard.
				rod(Vector3(0,.153,.776),Vector3(.677,1.602,.092),.044,LINEN,WOOD,6)
				jewel(.678,1.617,.092,.114,GOLD,LIGHT)
			if thread=="cargo":
				box(0,.226,.802,.754,.446,.498,BEAM,WOOD)
				for s:float in S:box(.267*s,.234,.802,.087,.481,.542,BRASS,METAL)
		22:
			_wheel(Vector3(0,2.565,-.271),.564)
			for s:float in S:
				_bow(X*1.101*s,X*1.137*s+U*2.87,U*2.671,.117,.053,OXIDE,METAL)
		23:
			_glassfan(-Z*.319+U*.374,1.091)
			for s:float in S:
				rod(Vector3(.944*s,0,-.29),Vector3(.944*s,.431,-.29),.097,IRON,METAL)
				rod(Vector3(1.076*s,0,.317),Vector3(1.081*s,1.282,.317),.054,BRONZE,METAL)
				jewel(1.079*s,1.32,.317,.152,GOLD if s>0 else PRUSSIAN,GLASS)
		24:
			for i in 6:
				var p:=polar(0,.17,0,.872,i*PI/3.)
				_lily(p,.446)
		25:
			for s:float in S:_watch(Vector3(.785*s,.04,.392),.583)
			_ice(Vector3(0,2.111,.644),1.319)
		26:
			for i in 13:
				var p:=polar(0,0,0,1.,i*TAU/13.)
				var before:=start(p,i*TAU/13.)
				box(0,.117,0,.457,.238,.249,vary(SLAG),STONE)
				frame=before
			if result>0:
				for i in 2:
					if not (result&(1<<i)):continue
					rod(Vector3(.467*(i*2-1),.213,.705),Vector3(.467*(i*2-1),.992,.705),.087,COAL,METAL)
					jewel(.467*(i*2-1),.989,.705,.163,FIRE,LIGHT)

func _lintel(id:int):
	var colors:=_crest(id)
	for s:float in S:rod(X*1.138*s-Z*.806,X*1.138*s,.088,colors[1],METAL)
	box(0,0,0,2.833,.181,.638,colors[0],WOOD)
	_lamps(Vector3(0,.096,.254),.396)
	match id:
		21:_net(Vector3(0,.077,-.187),.676)
		22:
			_wheel(Vector3(-.447,.751,-.137),.63)
			_wheel(Vector3(.568,.462,-.152),.397)
		23:_glassfan(Vector3(0,.079,-.162),1.089)
		24:
			for i in 3:_lily(Vector3((i-1)*.882,.087,-.144),.586+.692*(i%2))
		25:
			_watch(Vector3(0,.071,-.152),1.091)
			_ice(Vector3(0,-.048,.281),2.677)
		26:
			for s:float in S:
				_furnace(Vector3(s*.519,.068,-.252),.439 if (result>0 and result!=3) else .481)
