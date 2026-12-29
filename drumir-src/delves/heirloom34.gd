extends "res://craft24/geometry.gd"

# Small objects are viewed across the hall. A bold outer shape, a dark
# second material and a few broad cuts survive the reduced mobile render.
# Keep the face tilted toward the fixed isometric eye, not edge-on.
const GOLD=Color("f2c26b")
const ENAMEL=Color("285273")
const WAX=Color("bc4045")
const BONE=Color("f1dbb1")
const LEAF=Color("53bd86")
const JADE=Color("68ebc9")
const ICE=Color("9fcde1")
# Engravings are read at the stair after the corresponding treasure has
# been returned. Their order follows the stable region IDs in vaults.gd.
const INSCRIPTION=[
	"Ключник помечал на нём высоту каждой весны.",
	"Сломанный кончик остался в дверях караулки.",
	"Из трещины всё ещё сыплется белый песок.",
	"На последнем листе вместо имён отпечатки ладоней.",
	"Корешок поворачивается к выходу из пещеры.",
	"Край зашит той же нитью, что и лесные сети.",
	"На вилке выбиты два слова. «Слушай после».",
	"У колышка с границы был точно такой узор.",
	"Поперёк кости идут три следа от тетивы.",
	"В тени на лепестках выступает рассол.",
	"Гончар оставил на боку отпечаток большого пальца.",
	"На обороте нацарапан первый день оттепели.",
	"Метка мастера скрывает семь шахтёрских клейм.",
	"В капле виден свод собора, даже здесь.",
	"Под сургучом вместо подписи узел морского троса.",
	"Его тень на ткани тоньше волоса.",
	"Начало и конец пряжи связаны под обмоткой.",
	"У самого края стекла дрожит один тонкий звук.",
	"От прикосновений стёрлись слова о долге.",
	"Отверстие проделано под шнур детской лодки.",
	"В нижней колбе одна песчинка ползёт вверх.",
	"Один путь перечёркнут и проложен по суше.",
	"Вокруг заклёпок медь до сих пор горячая.",
	"На ребре вырезана крошечная восходящая луна.",
	"Под лепестками прячется последняя капля прилива.",
	"В толще льда застряло зелёное зерно.",
	"Пахнет маслом, смолой и мокрой парусиной.",
	"На рукояти семь зарубок. Одна совсем свежая.",
	"При свете фонаря зрачок сужается в щель.",
	"В янтаре застыла пыльца с далёкого берега.",
	"Пять зубцов отливают шестую тень.",
	"Две половины ленты сшиты разными руками.",
	"Внутри видна жилка молодого листа.",
	"От сердцевины расходятся тонкие следы резца.",
	"Излом повторяет рисунок пола в нефе.",
	"На щеке остался след когда-то яркой краски."
]
var n:=10
var tier:=1

func _arc(a:Vector3,b:Vector3,c:Vector3,r:float,col:Color,slot:=METAL,tip:=-1.):
	var points:=PackedVector3Array()
	var sizes:=PackedFloat32Array()
	var steps:=2+tier
	for i in steps+1:
		var t:=i/float(steps)
		points.append(a.lerp(b,t).lerp(b.lerp(c,t),t))
		sizes.append(lerpf(r,tip,t) if tip>=0 else r)
	stem(points,sizes,col,slot,4+tier)

func _coin(center:Vector3,r:float,depth:float,col:Color,slot:=METAL):
	var old:=frame
	frame=frame*Transform3D(Basis(X,PI*.5),center)
	band(0,0,-depth*.5,r,depth,col,slot,n)
	frame=old

func _loop(center:Vector3,r:float,width:float,col:Color):
	for i in n:
		rod(center+U.rotated(Z,i*TAU/n)*r,center+U.rotated(Z,(i+1)*TAU/n)*r,width,col,METAL,5)

func _facet(center:Vector3,v:Vector3,width:float,col:Color,slot:=GLASS):
	rod(center-v*.46,center+v*.07,.005,col.darkened(.25),slot,6,width)
	rod(center+v*.07,center+v*.54,width,col,slot,6,.005)

func _drop(c:Color):
	stem([U*-.42,U*-.36,U*-.17,U*.045,U*.29,U*.52],[.03,.206,.312,.282,.135,.005],c,GLASS,n)
	_arc(Vector3(-.15,-.26,.24),Vector3(-.25,-.11,.24),Vector3(-.11,.16,.22),.021,IVORY,GLASS,.006)

func _leaf(a:Vector3,b:Vector3,size:float,hue:Color):
	var v:=b-a
	var mid:=a.lerp(b,.4)
	var r:=v.normalized().cross(Z)*size
	var ridge:=mid+Z*.061
	for sign_side in S:
		var edge:Vector3=mid+r*sign_side
		var lo:Vector3=a if sign_side>0 else b
		var hi:Vector3=b if sign_side>0 else a
		face([lo,ridge,edge],hue,CLOTH)
		face([edge,ridge,hi],hue.lightened(.17),CLOTH)
		face([lo,edge,ridge],hue.darkened(.1),CLOTH)
		face([edge,hi,ridge],hue,CLOTH)
	rod(a,ridge,.018,GOLD,METAL,4,.012)
	rod(ridge,b,.012,GOLD,METAL,4,.006)

func _fossil(kind:int):
	if kind==2:
		stone(Vector3.ZERO,Vector3(.29,.235,.155),BONE,STONE,n)
		for s in S:
			_arc(Vector3(.1*s,.03,0),Vector3(.26*s,.39,-.06),Vector3(.51*s,.27,.0),.128,BONE,STONE,.05)
			rod(Vector3(.15*s,-.03,0),Vector3(.37*s,-.25,0),.115,IVORY,STONE,6,.055)
		rod(Vector3(0,-.17,0),Vector3(0,-.5,0),.13,IVORY,STONE,6,.009)
		_coin(Z*.155,.125,.06,BRONZE)
		return
	var gold:bool=kind==8
	if gold:
		_arc(Vector3(-.25,.36,0),Vector3(-.28,-.27,.04),Vector3(.42,-.35,0),.204,BONE,STONE,.004)
		_loop(Vector3(-.241,.29,-.062),.206,.045,GOLD)
		for s in S:
			rod(Vector3(-.24,.23,.21),Vector3(-.24+s*.23,.38,.12),.043,GOLD)
		jewel(-.24,.24,.24,.081,JADE,GLASS)
	else:
		_arc(Vector3(.15,.325,0),Vector3(.21,-.23,.0),Vector3(-.31,-.46,0),.17,IVORY,STONE,.026)
		stone(Vector3(.15,.33,0),Vector3(.23,.134,.185),BONE,STONE,n)
		for i in 3:band(.143,0,.124+i*.056,.184,.032,WAX,CLOTH,n)

func _scroll(kind:int):
	if kind in [3,18]:
		var book:=kind==3
		var cover:=WAX if book else STONE_GREY
		ashlar(Vector3.ZERO,Vector3(.338,.438,.094),.041,cover,CLOTH if book else STONE)
		if book:
			rod(Vector3(-.31,-.44,.01),Vector3(-.31,.44,.01),.077,BRONZE,METAL,7)
			box(.01,-.405,0,.57,.085,.135,IVORY,CLOTH)
			for s in S:box(.21,.31*s,.098,.25,.063,.05,GOLD,METAL)
			box(.018,0,.12,.69,.077,.045,GOLD,METAL)
			_coin(Z*.166,.108,.044,ENAMEL)
		else:
			rod(Vector3(0,-.34,.117),Vector3(0,.31,.117),.036,GOLD,METAL)
			rod(Vector3(-.21,.14,.12),Vector3(.21,.14,.12),.039,GOLD,METAL)
			for s in S:_arc(Vector3(.26*s,-.26,.12),Vector3(.17*s,-.24,.12),Vector3(.09*s,-.13,.12),.023,BRASS)
		return
	var chart:=kind==21
	box(0,0,0,.766,.614,.046,BONE,CLOTH)
	for s in S:
		var v:=Vector3(s*.362,0,.03) if chart else Vector3(0,s*.326,.03)
		var axis:=U if chart else X
		rod(v-axis*.407,v+axis*.407,.066,IVORY,CLOTH,8)
		for j in S:
			var pos:Vector3=v+axis*.411*j
			jewel(pos.x,pos.y,pos.z,.067,BRASS)
	if chart:
		_arc(Vector3(-.284,.16,.044),Vector3(-.04,-.294,.044),Vector3(.24,.07,.044),.047,ENAMEL,GLASS)
		for s in S:rod(Vector3(.105,.066*s+.14,.075),Vector3(.245,-.066*s+.14,.075),.023,WAX,CLOTH,5)
	else:
		for i in 3:box(-.035,.16-i*.095,.033,.54-.07*i,.025,.019,BEAM,CLOTH)
		for s in S:rod(Vector3(.08,-.19,.072),Vector3(.08+.092*s,-.46,.097),.044,WAX,CLOTH)
		_coin(Vector3(.08,-.18,.102),.125,.065,WAX,CLOTH)
		jewel(.08,-.18,.153,.055,GOLD)

func _botany(kind:int):
	match kind:
		4:
			stone(U*-.178,Vector3(.225,.227,.17),BRASS,METAL,n)
			_arc(Vector3(.055,-.31,.167),Vector3(-.216,.028,.17),Vector3(.1,.36,0),.039,LEAF,CLOTH,.016)
			_leaf(Vector3(.029,.246,0),Vector3(.434,.39,0),.14,JADE)
			_leaf(Vector3(-.038,.166,0),Vector3(-.364,.349,0),.124,LEAF)
		24:
			stone(Vector3.ZERO,Vector3.ONE*.177,IVORY,GLASS,n,.015)
			for i in 7:
				var v:=U.rotated(Z,i*TAU/7.)
				_leaf(v*.072+Z*.066,v*(.47 if i%2==0 else .4)-Z*.051,.115,Color("ce78a1") if i%2==0 else BONE)
		29:
			for s in S:
				_arc(Vector3(0,-.35,0),Vector3(s*.463,-.27,0),Vector3(s*.34,.246,0),.051,BRONZE)
				_leaf(Vector3(s*.276,-.206,0),Vector3(s*.464,-.06,0),.069,GOLD)
				_leaf(Vector3(s*.356,.012,0),Vector3(s*.212,.236,0),.066,GOLD)
			_leaf(Vector3(0,-.27,0),Vector3(0,.474,0),.186,LEAF)
		32:
			_drop(JADE)
			for s in S:
				_leaf(Vector3(0,-.43,0),Vector3(.443*s,.08,0),.112,LEAF)
			jewel(0,-.408,.08,.081,GOLD)

func _insignia(kind:int):
	if kind==5:
		rod(-U*.52,U*.465,.043,BRASS,METAL,6)
		jewel(0,.483,0,.083,GOLD)
		rod(Vector3(-.42,.32,0),Vector3(.42,.32,0),.035,GOLD,METAL,6)
		for s in S:
			var x:float=.165*s
			box(x,.069,.044,.328,.479,.037,PINE,CLOTH)
			rod(Vector3(x,-.16,.044),Vector3(.317*s,-.426,.044),.16,LEAF,CLOTH,4,.008)
			rod(Vector3(0,-.137,.081),Vector3(.2*s,.2,.081),.031,IVORY,METAL)
		return
	var order:=kind==31
	var inferno:=kind==30
	_coin(Vector3.ZERO,.331,.113,BRONZE if inferno else GOLD)
	_coin(Z*.06,.285,.063,SOOT if inferno else ENAMEL)
	if order:
		for s in S:
			rod(Vector3(.12*s,.145,-.092),Vector3(.305*s,.428,-.092),.131,WAX,CLOTH)
			for j in 3:
				rod(Vector3(.21*s,.068-.058*j,.09),Vector3(.509*s,.216-.092*j,.09),.063,IVORY,METAL,5,.009)
		_facet(Z*.123,U*.391,.079,GOLD,METAL)
	elif inferno:
		for j in 5:
			var v:=U.rotated(Z,j*TAU/5.)
			rod(v*.327,v*.495,.091,WAX,METAL,6,0.)
			rod(v*.239+Z*.133,v.rotated(Z,TAU*.4)*.239+Z*.133,.02,FIRE,GLASS)
		jewel(0,0,.151,.097,FIRE,LIGHT)
	elif kind==7:
		rod(-U*.483+Z*.11,U*.429+Z*.11,.035,IVORY,METAL,6)
		for s in S:rod(U*.16+Z*.111,Vector3(.238*s,-.092,.111),.024,GOLD,METAL)
		jewel(0,.389,.11,.078,ICE)
	elif kind==19:
		_loop(Vector3.ZERO,.416,.024,BRASS)
		for s in S:
			rod(Vector3(-.197,.16*s,.112),Vector3(.197,-.16*s,.112),.029,BONE,METAL)
		jewel(0,0,.154,.09,BRASS)
	else:
		_loop(Vector3.ZERO,.406,.04,LEAF)
		for i in 6:
			var v:=U.rotated(Z,i*TAU/6.)
			rod(v*.162+Z*.104,v*.336+Z*.104,.071,JADE,GLASS,6,.006)
		_coin(Z*.126,.101,.09,JADE,GLASS)

func _crystals(kind:int):
	match kind:
		11:
			for i in 8:
				var v:=U.rotated(Z,i*TAU/8.)
				rod(v*.12,v*(.36 if i%2 else .524),.091,ICE if i%2 else IVORY,METAL,6,.0)
			_coin(Vector3.ZERO,.18,.09,BRASS)
			jewel(0,0,.093,.145,ENAMEL,GLASS)
		13:
			_drop(ICE)
			for s in S:_arc(Vector3(s*.039,-.47,0),Vector3(.71*s,-.215,0),Vector3(s*.038,.459,0),.024,GOLD)
			_coin(Vector3(0,.405,.076),.066,.077,ENAMEL)
		15:
			_facet(Vector3.ZERO,Vector3(.29,.925,.013),.19,Color("67569d"))
			_facet(Vector3(-.216,.0,-.015),Vector3(-.159,.39,0),.111,Color("bb82b9"))
			_facet(Vector3(.217,-.12,-.013),Vector3(.278,.41,0),.112,Color("825797"))
			_arc(Vector3(-.312,.086,.15),Vector3(.059,-.298,.25),Vector3(.364,-.016,.15),.029,GOLD)
		17:
			for s in S:
				for i in 2:
					var v:=Vector3(s*(.13+i*.17),.065,0)
					_facet(v,U*(.873-i*.42),.109,ICE if i==0 else JADE)
			rod(Vector3(-.392,-.093,.08),Vector3(.392,-.093,.08),.042,BRASS,METAL)
			jewel(0,-.12,.15,.11,JADE,GLASS)
		23:
			for i in 7:
				var v:=U.rotated(Z,i*TAU/7.)
				rod(v*.176,v*.465,.036,GOLD,METAL,6,.007)
			rod(-Z*.19,Z*.094,.033,BRASS,METAL,7,.274)
			rod(Z*.094,Z*.266,.274,FIRE,GLASS,7,.073)
			jewel(0,0,.263,.078,IVORY,LIGHT)
		25:
			for i in 6:
				var v:=U.rotated(Z,i*TAU/6.)
				_facet(v*.23,v*.54,.078,ICE)
				for s in S:rod(v*.225,v.rotated(Z,s*.328)*.367,.032,IVORY,GLASS,5,0.)
			jewel(0,0,0,.15,JADE,GLASS)

func _mechanisms(kind:int):
	match kind:
		0: # waterline, watch-red cap and a line weight
			rod(-U*.513,U*.497,.031,BRASS,METAL,6)
			stem([-U*.336,-U*.25,U*.009,U*.227,U*.29],[.028,.156,.23,.17,.04],GOLD,METAL,n)
			band(0,0,-.046,.241,.085,ENAMEL,METAL,n)
			band(0,0,.286,.078,.16,WAX,CLOTH,n)
			_loop(Vector3(0,-.42,0),.069,.027,BRASS)
			jewel(0,.486,0,.073,FIRE,GLASS)
		6: # fork
			for s in S:
				_arc(Vector3.ZERO,Vector3(.241*s,-.021,0),Vector3(.226*s,.261,0),.044,BRASS)
				rod(Vector3(.226*s,.216,0),Vector3(.226*s,.495,0),.043,IVORY,METAL,6)
				band(.226*s,0,.355,.067,.123,ICE,METAL,n)
			rod(Vector3.ZERO,-U*.416,.07,BRASS,METAL,6)
			jewel(0,-.41,0,.105,BRONZE)
		12: # one beveled ingot and a stamped pick
			ashlar(Vector3.ZERO,Vector3(.454,.232,.147),.057,GOLD,METAL)
			for s in S:
				box(.314*s,0,.153,.042,.33,.025,BRONZE,METAL)
				rod(Vector3(-.133*s,-.137,.169),Vector3(.131*s,.137,.169),.025,BRONZE,METAL)
			_arc(Vector3(-.226,.112,.181),Vector3(0,.21,.181),Vector3(.226,.112,.181),.03,BRONZE)
		16: # blackwood shuttle, first strand
			for s in S:
				rod(Vector3(-.366,.21*s,0),Vector3(.366,.21*s,0),.061,BRONZE,METAL,8)
				rod(Vector3(.281*s,-.235,0),Vector3(.281*s,.235,0),.056,BRASS,METAL)
				_facet(Vector3(.27*s,.278,0),Vector3(.157*s,.279,0),.066,Color("ae90ec"))
			for j in 5:
				band(0,0,-.195+j*.079,.203,.072,Color("d49fc6") if j%2 else IVORY,CLOTH,n)
			_arc(Vector3(0,.0,.21),Vector3(.41,-.18,.18),Vector3(.01,-.449,.07),.024,IVORY,CLOTH,.009)
		20: # broken hourglass
			for s in S:
				band(0,0,s*.368-.035,.32,.069,BRASS,METAL,n)
				rod(Vector3(.263*s,-.359,0),Vector3(.263*s,.359,0),.028,BRASS,METAL,5)
				rod(Vector3.ZERO,U*s*.34,.031,ICE if s<0 else ENAMEL,GLASS,n,.219)
				jewel(.263*s,.389,0,.065,GOLD)
			jewel(0,0,0,.082,FIRE,LIGHT)
		22:
			rod(-U*.35,-U*.15,.139,IRON,METAL,n,.32)
			band(0,0,-.17,.349,.171,BRONZE,METAL,n)
			band(0,0,-.031,.36,.049,GOLD,METAL,n)
			for i in 3:
				var v:=Vector3((i-1)*.199,-.031,0)
				_arc(v,v+U*.298+X*.15,v+U*(.53 if i==1 else .33)-X*.055,.12,FIRE,GLASS,.009)
			jewel(0,.103,.102,.118,FIRE,LIGHT)
		26:
			band(0,0,-.29,.216,.39,ENAMEL,METAL,n)
			band(0,0,-.315,.249,.09,BRASS,METAL,n)
			ring(0,0,.102,.236,.21,.097,BRASS,METAL,n)
			_arc(U*.19,Vector3(.166,.267,0),Vector3(.082,.482,0),.04,BONE,CLOTH)
			jewel(.083,.445,0,.087,FIRE,LIGHT)
			_loop(Vector3(0,-.267,0),.19,.037,GOLD)
			_coin(Z*.211,.109,.046,GOLD)
		27:
			rod(-U*.534,U*.243,.052,BRONZE,METAL,8)
			band(0,0,-.496,.077,.28,WAX,CLOTH,n)
			for h in [-.505,-.247,.11]:band(0,0,h,.104,.06,GOLD,METAL,n)
			for s in S:
				_arc(U*.15,Vector3(s*.382,.286,0),Vector3(s*.217,.473,0),.063,BRASS,METAL,.013)
			_facet(U*.32,U*.426,.111,WAX)
			jewel(0,.167,0,.091,GOLD)

func _masks(kind:int):
	if kind==28:
		for s in S:
			_arc(X*-.476,U*s*.5,X*.476,.044,BRASS,METAL,.02)
			rod(Vector3(.23*s,.199,0),Vector3(.35*s,.417,0),.095,BRONZE,METAL,6,.0)
		stone(Vector3.ZERO,Vector3(.327,.199,.103),LEAF,GLASS,n,.02)
		_facet(Z*.143,U*.359,.053,DARK,METAL)
		jewel(-.093,.055,.118,.041,IVORY,LIGHT)
	elif kind==34:
		face([Vector3(-.33,.362,0),Vector3(-.342,-.048,0),Vector3(.036,-.48,.021),Vector3(.004,.391,.11)],ENAMEL,METAL)
		face([Vector3(.055,.363,.096),Vector3(.093,-.34,.11),Vector3(.311,.106,0),Vector3(.289,.309,0)],IRON,METAL)
		rod(Vector3(-.33,.392,0),Vector3(.31,.362,0),.047,GOLD,METAL)
		rod(Vector3(-.33,.388,0),Vector3(-.345,-.041,0),.047,GOLD,METAL)
		rod(Vector3(-.345,-.041,0),Vector3(.036,-.48,.027),.047,GOLD,METAL)
		rod(Vector3(.007,.356,.142),Vector3(.026,-.37,.108),.024,ICE,GLASS)
		jewel(-.092,.061,.143,.088,JADE,GLASS)
	else:
		stone(Vector3.ZERO,Vector3(.316,.412,.196),IVORY,STONE,n,.037)
		for s in S:
			_arc(Vector3(.033*s,.113,.198),Vector3(.146*s,.19,.19),Vector3(.253*s,.093,.162),.059,BONE,STONE,.029)
			rod(Vector3(.048*s,.073,.199),Vector3(.21*s,.079,.163),.026,SOOT,METAL)
			rod(Vector3(.23*s,.209,.13),Vector3(.389*s,.379,.071),.085,IVORY,STONE,6,.006)
		rod(Vector3(0,.11,.181),Vector3(0,-.096,.23),.041,IVORY,STONE,6,.087)
		rod(Vector3(-.094,-.177,.176),Vector3(.094,-.177,.176),.026,BRONZE,METAL)

func build(id:int,quality:int)->ArrayMesh:
	tier=quality
	n=[6,8,12,16][tier]
	rich=tier==3
	rng.seed=5269+43*id
	match id:
		1,2,8:_fossil(id)
		3,14,18,21:_scroll(id)
		4,24,29,32:_botany(id)
		5,7,19,30,31,33:_insignia(id)
		11,13,15,17,23,25:_crystals(id)
		0,6,12,16,20,22,26,27:_mechanisms(id)
		28,34,35:_masks(id)
		9:
			for i in 7:
				var v:=U.rotated(Z,i*TAU/7.)
				_facet(v*.23,v*.446,.122,IVORY if i%2 else ICE)
			jewel(0,0,.073,.164,Color("e99f9f"),GLASS)
		10:
			rod(-U*.35,U*.111,.204,WAX,TILE,n,.299)
			ring(0,0,.098,.3,.21,.163,BRONZE,TILE,n)
			band(0,0,.201,.191,.075,GOLD,METAL,n)
			for s in S:_arc(Vector3(.133*s,.245,0),Vector3(.57*s,.216,0),Vector3(.211*s,-.221,0),.048,WAX,TILE)
			_coin(Z*.27,.136,.068,FIRE,GLASS)
			rod(Vector3.ZERO,U*.451,.14,FIRE,GLASS,6,0.)
	# A polyline of light on the rim echoes the region's floor engraving.
	# The extra cuts are absent on low presets and never add draw calls.
	if tier>=2:
		for i in (3 if rich else 2):
			var v:=U.rotated(Z,-.38*i+.38)
			var center:=v*.585-Z*.236
			rod(center-v*.031,center+v*.031,.021,GOLD,METAL,5,.011)
	return finish()
