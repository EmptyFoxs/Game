extends "res://districts/fronts.gd"

# Small-scale scenes on the central dais. The larger monuments are repeated
# at architectural scale in the relevant halls and on the fortifications.
func build(palette:int,theme:String,kind:String)->ArrayMesh:
	_local(palette,theme,kind)
	if kind!="relic":return super.build(palette,theme,kind)
	band(0,0,.033,1.249,.101,wall,STONE,12)
	band(0,0,.134,1.215,.065,BRASS,METAL,12)
	band(0,0,.198,1.146,.092,roof,TILE,12)
	start(Vector3.UP*.29)
	match province:
		0:_portrait()
		1:_baskets()
		2:_dragon()
		3:_remnant()
		4:_forest_sign()
		5:_arena()
		6:_barricade()
		7:_waystone()
		8:_cut()
		9:_skiff()
		10:_warrior()
		11:_bell()
		12:
			start(Vector3.ZERO,0.,.857)
			_landmark("wagon")
			for i in 12:jewel(rng.randf_range(-.71,.731),1.348+rng.randf()*.185,rng.randf_range(-.36,.41),.129,BRASS)
		13:_masonry()
		14:_golem()
		15:_codex()
		16:_plate()
		17:_nest()
		18:_altar_stone()
		19:_shackle()
		20:
			start(Vector3.ZERO,0.,.446)
			_clock()
			jewel(0,2.904,1.1,.469,ROSE,LIGHT)
		21:_lifeline()
		22:_machine()
		23:_mirrors()
		24:
			start(Vector3.ZERO,0.,.686)
			_lotus()
		25:_chained_lens()
		26:_lightship()
		27:_soul()
		28:_dome()
		29:
			start(Vector3.ZERO,0.,.691)
			_monument("stone_tree")
			_ore()
		30:_source()
		31:_ballista()
		32:_grove()
		33:
			start(Vector3.ZERO,0.,.747)
			_landmark("jade")
		34:_masks()
		35:_mirror_gallery()
	return finish()

# Atelier rods are open-ended. A flat vertical disc needs its own cap.
func _medal(p:Vector3,r:float,c:Color,m:int,sides:=12):
	for i in sides:
		var a:=i*TAU/sides
		var b:=(i+1)*TAU/sides
		face([p,p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(b),sin(b),0)*r],c,m)

func _portrait():
	for s in S:rod(Vector3(s*.727,0,.38),Vector3(0,2.943,-.108),.069,BEAM)
	rod(Vector3(0,0,-.911),Vector3(0,2.91,-.139),.077,OAK)
	box(0,1.654,.275,1.76,2.057,.145,BRONZE,METAL)
	box(0,1.654,.361,1.637,1.943,.046,BRASS,METAL)
	box(0,1.654,.396,1.519,1.848,.043,Color("d4ae88"),CLOTH)
	# Portrait painted in layers of flat, cut pigment.
	var hair:=Color("412636")
	var skin:=Color("ffc48c")
	_medal(Vector3(-.064,1.894,.451),.489,hair,METAL)
	_medal(Vector3(.041,1.914,.475),.306,skin,METAL,10)
	box(.023,1.514,.468,.268,.275,.018,skin,METAL)
	for s in S:
		var x:float=.121*s+.066
		box(x,1.937,.494,.072,.054,.013,BEAM,CLOTH)
		face([Vector3(-.713*s,.769,.473),Vector3(-.437*s,1.331,.473),Vector3(0,1.469,.473),Vector3(0,.769,.473)],cloth,CLOTH)
		rod(Vector3(s*.381,2.052,.484),Vector3(s*.326,1.231,.485),.099,hair,CLOTH,5,.042)
		rod(Vector3(s*.49,1.292,.492),Vector3(0,1.054,.497),.024,BRASS)
	box(.074,1.763,.499,.094,.035,.01,ROSE,CLOTH)
	jewel(0,1.05,.509,.064,light,GLASS)
	box(0,.595,.388,1.994,.124,.513,OAK,WOOD)
	for i in 4:band((i-1.5)*.24,.519,.66,.099,.085,[ROSE,PINE,BRASS,IRON][i],CLOTH,8)
	rod(Vector3(.673,.633,.5),Vector3(1.014,1.266,.492),.023,OAK)
	rod(Vector3(1.014,1.266,.492),Vector3(1.094,1.421,.492),.041,ROSE,CLOTH,6,.007)

func _baskets():
	for i in 3:
		var p:=polar(0,0,0,.622,i*TAU/3+.21)
		var h:=.802+.222*i
		ring(p.x,p.z,0,.312,h,.517,OAK,WOOD,10)
		for j in 6:band(p.x,p.z,h*j*.193,.334+j*.038,.067,BEAM,WOOD,10)
		for j in 8:
			var q:=polar(p.x,h,p.z,.303,j*PI/4.)
			jewel(q.x,h,q.z,.19,vary(BEAM),STONE)
		var stick:=p+Vector3(.121,h+1.079,-.139)
		rod(p+Vector3.UP*h,stick,.044,BEAM)
		rod(stick-Vector3.RIGHT*.231,stick+Vector3.RIGHT*.231,.074,IRON,METAL)

func _dragon():
	# Horns, the eye sockets and tooth rows straddling a traversable arch.
	box(0,1.679,0,1.629,.808,1.091,IVORY)
	ring(0,0,1.844,1.004,2.431,.523,IVORY,STONE,8)
	ring(0,0,2.431,.523,2.491,0.,IVORY,STONE,8)
	box(0,1.454,.51,1.321,.456,.69,IVORY)
	for s in S:
		rod(Vector3(.613*s,2.182,-.104),Vector3(1.058*s,2.754,-.332),.227,IVORY,STONE,6,.091)
		rod(Vector3(1.058*s,2.754,-.332),Vector3(1.032*s,3.126,-.395),.096,IVORY,STONE,6,.006)
		_medal(Vector3(.459*s,1.911,.879),.236,DARK,METAL,6)
		jewel(.459*s,1.909,.918,.086,light,GLASS)
		box(.237*s,1.469,.864,.154,.123,.085,SOOT)
		rod(Vector3(.707*s,1.637,0),Vector3(1.021*s,.089,.059),.233,IVORY,STONE,6,.119)
		for j in 3:
			var x:float=(.531-.183*j)*s
			rod(Vector3(x,1.313,.749),Vector3(x,.657+j*.218,.825),.118,IVORY,STONE,5,.009)

func _remnant():
	for s in S:
		band(.729*s,0,0,.39,.194,IVORY,STONE,8)
		var h:=2.46 if s<0 else 1.418
		band(.729*s,0,.19,.266,h,wall,STONE,8)
		band(.729*s,0,h+.191,.377,.188,IVORY,STONE,8)
		var p:=Vector3(.729*s,h+.423,0)
		rod(p,p+Vector3(-s*.574,.282*s,0),.199,wall,STONE)
	for i in 7:jewel(rng.randf_range(-.681,.634),.122,.472,.237,STONE_GREY,STONE)
	jewel(0,1.03,0,.469,SOOT,METAL)
	for s in S:jewel(.146*s,1.106,.266,.078,ROSE,LIGHT)

func _forest_sign():
	rod(Vector3.ZERO,Vector3(0,2.61,0),.136,BEAM)
	for s in S:
		var y:float=1.921+.294*s
		box(.131*s,y,0,1.591,.432,.177,OAK,WOOD)
		face([Vector3(.863*s,y-.316,.051),Vector3(1.228*s,y,.051),Vector3(.863*s,y+.316,.051)],OAK,WOOD)
		for j in 5:box((j-2.)*.188,y,.1,.049,.119+rng.randf()*.11,.026,IVORY)
		for j in 3:_spray(Vector3(s*.339,.123,.164),j*1.78,PINE)
	jewel(0,2.75,0,.159,light,GLASS)

func _arena():
	for i in 12:
		var p:=polar(0,0,0,1.007,i*TAU/12.)
		var q:=polar(0,0,0,1.007,(i+1)*TAU/12.)
		band(p.x,p.z,0,.062,.61,OAK,WOOD,6)
		rod(p+Vector3.UP*.456,q+Vector3.UP*.456,.029,BRASS,METAL)
	for s in S:
		var hilt:=Vector3(.621*s,.67,.141*s)
		var tip:=Vector3(-.816*s,2.748,.141*s)
		rod(hilt,hilt.lerp(tip,-.25),.073,BEAM)
		rod(hilt,tip,.151,SNOW,METAL,4,.023)
		rod(hilt+Vector3(.377*s,.251,0),hilt-Vector3(.377*s,.251,0),.07,BRASS,METAL)
		jewel(hilt.x,hilt.y,hilt.z+.08,.098,light,GLASS)

func _barricade():
	for i in 7:
		var x:=(i-3.)*.321
		var h:=1.649+.178*(i%3)
		band(x,0,0,.157,h,OAK,WOOD,6)
		ring(x,0,h,.157,h+.429,.011,BEAM,WOOD,6)
	for y in [.367,1.269]:box(0,y,.181,2.248,.269,.108,BEAM,WOOD)
	for i in 8:box((i-3.5)*.206,1.273,.245,.031,.211,.024,IVORY)
	flag(0,1.11,.326,.778,.896,cloth)

func _waystone():
	for i in 4:
		var h:=i*.587
		ring(0,0,h,.764-i*.107,h+.579,.647-i*.107,wall,STONE,7)
		band(0,0,h+.5,.67-i*.107,.083,BRASS,METAL,7)
		jewel(0,h+.259,.68-i*.107,.108,light,GLASS)
	jewel(0,2.669,0,.289,light,LIGHT)

func _cut():
	_timber()
	var p:=Vector3(-.299,.348,-.229)
	var q:=Vector3(.513,1.968,-.226)
	rod(p,q,.076,BEAM)
	rod(q-Vector3.RIGHT*.242,q+Vector3.RIGHT*.313,.103,IRON,METAL)
	face([q,q+Vector3(.456,.287,0),q+Vector3(.474,-.218,0)],IVORY,METAL)

func _skiff():
	var old:=start(Vector3.ZERO,0.,.546)
	_barge()
	frame=old
	for s in S:
		jewel(.523*s,.147,.687,.24,ROSE,METAL)
		for i in S:rod(Vector3(.523*s,.167,.68),Vector3(.523*s+.243*i,.353,.869),.063,ROSE,METAL)

func _warrior():
	for s in S:
		box(.281*s,.571,0,.35,1.12,.382,BRONZE,METAL)
		box(.281*s,.112,.119,.436,.219,.558,IRON,METAL)
		rod(Vector3(.481*s,1.88,0),Vector3(.701*s,1.369,.437),.177,BRONZE,METAL,6)
		box(.509*s,1.92,0,.363,.351,.542,IRON,METAL)
	box(0,1.498,0,.983,1.088,.546,BRONZE,METAL)
	for i in 5:box(0,1.084+i*.183,.286,1.023,.147,.082,IRON,METAL)
	band(0,0,2.026,.298,.429,BRONZE,METAL,8)
	ring(0,0,2.433,.449,2.816,.113,IRON,METAL,8)
	jewel(0,2.874,.037,.119,ROSE)
	rod(Vector3(-.717,0,.484),Vector3(-.717,2.703,.484),.054,BEAM)
	rod(Vector3(-.717,2.703,.484),Vector3(-.717,3.184,.484),.174,SNOW,METAL,4,.004)
	rod(Vector3(.717,1.332,.435),Vector3(.717,1.332,.57),.521,IRON,METAL,8)
	_medal(Vector3(.717,1.332,.574),.521,IRON,METAL,8)
	jewel(.717,1.332,.652,.18,BRASS)

func _bell():
	for s in S:
		box(.832*s,1.197,0,.174,2.493,.253,BEAM,WOOD)
		rod(Vector3(.832*s,.635,0),Vector3(.832*s,.045,.698),.079,OAK)
	box(0,2.389,0,1.987,.18,.232,OAK,WOOD)
	rod(Vector3(0,1.714,0),Vector3(0,2.411,0),.074,BRASS,METAL)
	ring(0,0,.917,.619,1.193,.401,BRASS,METAL,12)
	ring(0,0,1.192,.401,1.867,.32,BRASS,METAL,12)
	ring(0,0,1.86,.321,2.056,.127,BRASS,METAL,12)
	band(0,0,.949,.658,.092,IVORY,METAL,12)
	jewel(0,.816,0,.191,BRONZE)
	_roof(1.152,.579,2.531,.392)

func _masonry():
	for j in 5:
		for i in 3:
			var x:=(i-1.)*.651+.141*(j%2)
			box(x,.214+j*.403,0,.633,.377,.631,vary(wall))
			if i==1 or j==2:jewel(x,.216+j*.403,.342,.091,light,GLASS)
	jewel(.117,2.31,0,.327,light,LIGHT)
	rod(Vector3(-.876,.039,.488),Vector3(-.134,1.424,.439),.049,BEAM)
	box(-.135,1.433,.442,.384,.172,.158,IRON,METAL)

func _golem():
	for s in S:
		box(.339*s,.483,0,.522,.947,.727,IRON,METAL)
		box(.339*s,.154,.23,.613,.307,.912,BRONZE,METAL)
		rod(Vector3(.689*s,1.812,0),Vector3(.921*s,.881,.254),.29,IRON,METAL,8)
		box(.843*s,1.89,0,.571,.559,.678,cloth,METAL)
		jewel(.924*s,.794,.257,.359,BRASS)
	box(0,1.544,0,1.37,1.132,.897,IRON,METAL)
	_wheel(Vector3(0,1.564,.473),.43)
	jewel(0,1.553,.519,.179,light,LIGHT)
	box(0,2.318,0,.766,.594,.656,BRONZE,METAL)
	box(0,2.344,.342,.674,.107,.041,light,LIGHT)
	band(0,0,2.589,.481,.141,cloth,METAL,8)

func _codex():
	ring(0,0,0,.779,1.141,.465,wall,STONE,8)
	_frieze(0,1.228,0,1.619,1.227)
	for s in S:
		var a:=Vector3(0,1.341,.494)
		var b:=Vector3(.855*s,1.541,.494)
		var d:=Vector3(0,.589,-.929)
		face([a,b,b+d,a+d],IVORY,STONE)
		for i in 6:
			var offset:=d*(.143*i+.126)+Vector3.BACK*.034
			rod(a.lerp(b,.134)+offset,a.lerp(b,.746)+offset,.015,BEAM)
		jewel(.648*s,1.745,.182,.097,ROSE)
	jewel(0,2.31,0,.197,light,GLASS)

func _plate():
	for i in 3:band(0,0,i*.108,1.109-i*.094,.114,BRASS if i==1 else SOOT,METAL,8)
	for i in 8:
		var p:=polar(0,.339,0,.836,i*TAU/8.)
		var q:=polar(0,.339,0,.836,(i+3)*TAU/8.)
		rod(p,q,.026,light,GLASS)
		rod(p,p+Vector3.UP*(.674 if i%2 else .294),.127,IRON,METAL,4,.013)
	jewel(0,1.138,0,.39,light,LIGHT)

func _nest():
	band(0,0,0,.784,.842,STONE_GREY,STONE,10)
	for i in 22:
		var a:=TAU*i/22.
		var p:=polar(0,1.304,0,.936,a)
		var q:=polar(0,.847,0,.732,a+.96)
		rod(p,q,.087,vary(OAK),WOOD)
	for i in 3:
		var p:=polar(0,.788,0,.352,TAU*i/3.)
		ring(p.x,p.z,.826,.197,1.241,.317,IVORY,STONE,9)
		ring(p.x,p.z,1.241,.317,1.639,.079,IVORY,STONE,9)
		jewel(p.x,1.632,p.z,.076,light,GLASS)

func _altar_stone():
	for i in 3:band(0,0,i*.27,1.076-i*.133,.28,SOOT,STONE,8)
	box(0,.936,0,1.942,.327,1.296,DARK,METAL)
	for s in S:
		var p:=Vector3(s*.81,.981,0)
		rod(p,p+Vector3(s*.171,.816,0),.14,BRONZE,METAL,5,.016)
		jewel(p.x,.953,.686,.093,Color("bf306f"),LIGHT)
	jewel(0,1.713,0,.489,Color("9e336c"),GLASS)
	rod(Vector3(0,1.128,0),Vector3(0,2.567,0),.087,Color("a83f69"),LIGHT,5,.009)

func _chain(a:Vector3,b:Vector3,count:int):
	for i in count:
		var p:=a.lerp(b,(i+.5)/count)
		for j in 8:
			var v:=j*TAU/8.
			var w:=(j+1)*TAU/8.
			var side:=Vector3.RIGHT if i%2 else Vector3.BACK
			var x:=Vector3.UP*.222
			rod(p+x*cos(v)+side*.117*sin(v),p+x*cos(w)+side*.117*sin(w),.033,IRON,METAL,5)

func _shackle():
	for s in S:
		band(.78*s,0,0,.219,.607,wall,STONE,7)
		_chain(Vector3(.78*s,.421,0),Vector3(.38*s,1.53,0),4)
	var old:=start(Vector3(0,.61,-.3),0.,.636)
	_dragon()
	frame=old

func _lifeline():
	band(0,0,0,.53,1.321,BEAM,WOOD,9)
	band(0,0,1.316,.64,.137,BRONZE,METAL,9)
	var a:=Vector3(.618,.118,0)
	for i in 42:
		var b:=polar(0,.118+i*.022,0,.639,i*.405)
		rod(a,b,.071,IVORY,WOOD,6)
		a=b
	rod(a,Vector3(-.848,1.553,.192),.068,IVORY,WOOD,6)
	lantern(0,0,1.453,.631)

func _machine():
	box(0,1.34,-.142,.232,2.672,.459,BEAM,WOOD)
	for i in 2:
		var c:=Vector3(i*.867-.441,.817+i,0)
		_wheel(c,.613)
		for j in 12:
			var a:=(j+.5*i)*TAU/12.
			var d:=Vector3(cos(a),sin(a),0)
			rod(c+d*.552,c+d*.753,.078,BRASS,METAL)
		rod(c+Vector3.BACK*.094,c+Vector3(.226,.331,.093),.058,ROSE,METAL,5,.014)

func _mirrors():
	for s in S:
		band(.534*s,0,0,.433,.543,BRONZE,METAL,8)
		var c:=Color("63dee7") if s>0 else Color("c070ff")
		ring(.534*s,0,.541,.061,1.46,.421,c,GLASS,5)
		ring(.534*s,0,1.46,.421,2.38,.03,c,GLASS,5)
		for i in 3:band(.534*s,0,1.238+.193*i,.444,.028,BRASS,METAL,7)
		rod(Vector3(.534*s,2.372,0),Vector3(0,2.83,0),.028,c,LIGHT,5)
	jewel(0,2.83,0,.143,light,LIGHT)

func _chained_lens():
	start(Vector3.ZERO,0.,.589)
	_tower()
	_lens()
	for s in S:_chain(Vector3(s*1.633,.072,.689),Vector3(.1*s,4.174,.846),14)

func _lightship():
	for i in 3:
		var p:=polar(0,0,0,.657,i*TAU/3.)
		var h:=1.554+.407*i
		ring(p.x,p.z,0,.348,h,.196,SOOT,STONE,8)
		band(p.x,p.z,h,.363,.147,BRASS,METAL,8)
		rod(p+Vector3.UP*h,p+Vector3.UP*(h+.743),.316,[FIRE,light,WATER_BLUE][i],LIGHT,6,.006)

func _soul():
	for i in 6:
		var p:=polar(0,0,0,.769,i*TAU/6.)
		rod(p,p+Vector3.UP*2.235,.046,IRON,METAL,5)
	for h in [.054,2.206]:band(0,0,h,.853,.141,BRONZE,METAL,10)
	jewel(0,1.143,0,.481,Color("de3978"),GLASS)
	for s in S:
		rod(Vector3(.356*s,.336,.12),Vector3(.491*s,1.941,-.087),.105,ROSE,LIGHT,5,.009)
		jewel(.217*s,1.309,.379,.096,FIRE,LIGHT)
	lantern(0,0,2.355,.462)

func _dome():
	var old:=start(Vector3.ZERO,0.,.671)
	_monument("cat")
	frame=old
	for i in 8:
		var a:=i*TAU/8.
		var p:=polar(0,.008,0,1.117,a)
		jewel(p.x,.074,p.z,.122,light,GLASS)
		for j in 8:
			var t:=(j+1)*PI/16.
			var q:=polar(0,sin(t)*2.437,0,1.117*cos(t),a)
			rod(p,q,.024,WATER_BLUE,GLASS,5)
			p=q
	jewel(0,2.547,0,.136,light,LIGHT)

func _source():
	for i in 8:
		var p:=polar(0,0,0,.937,i*TAU/8.)
		var q:=p+Vector3.UP*(.816 if i%2 else 1.29)
		rod(p,q,.252,SOOT,STONE,6,.024)
	band(0,0,.034,.899,.292,Color("ff5216"),LIGHT,10)
	for i in 5:
		var p:=polar(0,.302,0,.583,i*TAU/5.)
		var q:=polar(0,1.961,0,.274,i*TAU/5.+1.051)
		rod(p,q,.093,Color("ff5f21"),GLASS,5,.02)
		jewel(q.x,q.y,q.z,.116,BRASS)
	jewel(0,1.343,0,.481,Color("ce350e"),LIGHT)
	jewel(0,2.471,0,.279,Color("ff6521"),GLASS)

func _ballista():
	for s in S:
		_wheel(Vector3(.577*s,.442,0),.466,PI*.5)
		rod(Vector3(.422*s,.428,0),Vector3(0,1.31,0),.109,BEAM)
		var p:=Vector3(s*1.134,1.405,.196)
		rod(Vector3(0,1.529,.699),p,.128,OAK,WOOD,6,.072)
		rod(p,Vector3(0,1.072,-.923),.026,IVORY)
	rod(Vector3(0,.956,-.928),Vector3(0,1.449,.943),.193,BEAM,WOOD)
	rod(Vector3(0,1.141,-.952),Vector3(0,1.673,1.072),.062,IRON,METAL)
	rod(Vector3(0,1.657,.979),Vector3(0,1.728,1.283),.147,SNOW,METAL,4,.006)

func _grove():
	for i in 7:
		var p:=polar(0,0,0,.788,i*TAU/7.)
		ring(p.x,p.z,0,.166,.394,.255,BRONZE,STONE,7)
		band(p.x,p.z,.381,.284,.091,BRASS,METAL,7)
		_spray(p+Vector3.UP*.491,i*1.086,PINE)
		for s in S:
			var q:=p+Vector3(.112*s,.909+.228*cos(i),.138*s)
			rod(p+Vector3.UP*.381,q,.034,PINE,WOOD)
			jewel(q.x,q.y,q.z,.131,ROSE if i%2 else IVORY,CLOTH)
	for i in 15:
		var p:=polar(0,.097+.071*i,0,.436-.027*i,i*1.963)
		jewel(p.x,p.y,p.z,.217,BRASS)


func _masks():
	band(0,0,0,.673,.253,BRONZE,METAL,10)
	rod(Vector3.ZERO,Vector3(0,2.533,0),.094,IRON,METAL,6)
	for i in 3:
		var p:=Vector3((i-1.)*.642,2.45 if i==1 else 1.434,0)
		rod(Vector3(0,p.y,0),p+Vector3.UP*.045,.089,BRONZE,METAL)
		rod(p-Vector3.UP*.416,p+Vector3.UP*.328,.163,IVORY,STONE,7,.365)
		ring(p.x,p.z,p.y+.328,.365,p.y+.493,0.,IVORY,STONE,7)
		for s in S:jewel(p.x+.129*s,p.y+.051,.246,.076,ROSE,GLASS)
		rod(p+Vector3(-.267,.237,.251),p+Vector3(.184,-.227,.251),.029,ROSE,METAL)

func _mirror_gallery():
	for i in 3:
		var old:=start(Vector3((i-1.)*.74,0,.299 if i!=1 else -.161),(.5-i)*.179,.369 if i!=1 else .672)
		_monument("statue")
		frame=old
	band(0,.453,.024,.625,.067,WATER_BLUE,WATER,12)

func _arch():
	if province==2:
		var old:=start(Vector3.ZERO,0.,2.856)
		_dragon()
		frame=old
	else:super._arch()

func _fence():
	if province!=2:
		super._fence()
		return
	# Interlocking vertebrae of the dead dragon form the rampart.
	for i in 8:
		var x:=(i-3.5)*1.246
		rod(Vector3(x-.627,1.138,0),Vector3(x+.627,1.138,0),1.167,vary(IVORY),STONE,7)
		rod(Vector3(x,.937,0),Vector3(x+.25,2.978,.223),.46,IVORY,STONE,5,.116)
		for s in S:rod(Vector3(x,1.027,0),Vector3(x-.191,1.784,1.159*s),.399,IVORY,STONE,6,.092)

func _keep():
	if province==2:
		var old:=start(Vector3(0,0,.473),0.,1.746)
		_dragon()
		frame=old
		for s in S:
			var x:float=s*2.661
			band(x,0,0,.844,5.449,SOOT,STONE,9)
			for i in 8:
				var p:=polar(x,0,0,.847,TAU*i/8.)
				var q:=polar(x,3.124,0,1.252,TAU*i/8.)
				rod(p,q,.203,IVORY,STONE,6)
				rod(q,Vector3(x,6.21,0),.198,IVORY,STONE,6,.072)
			band(x,0,4.677,1.104,.263,IVORY,STONE,7)
		_portal(0,.14,1.032,.878,2.171,true)
		return
	super._keep()
	match province:
		0:
			for s in S:
				for i in 5:
					var root:=Vector3(1.37*s,.459+.472*i,1.527)
					_spray(root,i*.827,PINE)
					jewel(root.x,root.y,root.z,.099,IVORY,CLOTH)
		1,6:
			for i in 7:rod(Vector3((i-3.)*.52,3.951,.963),Vector3((i-3.)*.57,5.61,.948),.127,BEAM,WOOD,5,.022)
		3,17:
			for s in S:
				for j in 3:
					var p:=Vector3(2.532*s,.568+j*1.072,1.561)
					rod(p,p+Vector3(.191*s,.449,0),.087,SOOT,STONE)
					rod(p+Vector3(.191*s,.449,0),p+Vector3(.074*s,.937,0),.083,SOOT,STONE)
			if province==17:
				var old:=start(Vector3(-2.51,4.393,1.337),0.,.476)
				_nest()
				frame=old
		4,5,8,24,32:
			for s in S:
				for i in 5:
					var a:float=.616*s+i*.251
					var p:=Vector3(2.531*s,4.847-i*.369,1.616)
					_spray(p,a,PINE)
					jewel(p.x,p.y,p.z+.136,.123,ROSE,CLOTH)
			if province==32:
				var old:=start(Vector3(0,3.991,0),0.,.738)
				_tree()
				frame=old
		9,14,21,22,25,26:
			for s in S:_wheel(Vector3(2.525*s,1.253,1.553),.69)
		10,33:
			for j in 3:
				var w:=2.326-j*.529
				_roof(w,w*.872,4.559+j*.987,.797)
				if j<2:box(0,5.151+j*.986,0,w*1.12,.833,1.989,wall)
				for s in S:
					var p:=Vector3(s*w,4.622+j*.986,w*.872)
					rod(p,p+Vector3(.22*s,.41,0),.096,BRASS,METAL,5,.026)
		11:
			for s in S:
				var old:=start(Vector3(2.569*s,.084,1.307),0.,.643)
				_landmark("frost")
				frame=old
		12,13,29:
			for s in S:
				var old:=start(Vector3(2.496*s,.21,1.116),0.,1.239)
				_crystals()
				frame=old
		15,16,18,30,34:
			for s in S:
				for i in 3:
					var x:float=s*(.516+i*.527)
					var h:=8.916-i*1.073
					ring(x,-.743,3.92,.687,h,.046,roof,TILE,6)
					jewel(x,h,-.743,.146,light,GLASS)
				for i in 3:
					var x:float=1.733*s
					rod(Vector3(x,2.263+.6*i,1.313),Vector3(x-.524*s,3.913+.323*i,1.331),.094,BRONZE,METAL,6,.031)
			if province==30:
				var old:=start(Vector3(0,4.199,1.049),0.,.54)
				_source()
				frame=old
		19:
			for s in S:_chain(Vector3(2.501*s,.451,1.517),Vector3(.967*s,4.731,1.379),14)
		20:
			for s in S:_wheel(Vector3(2.559*s,2.416,1.569),.926)
		23:
			var old:=start(Vector3(0,4.343,1.),0.,.923)
			_mirrors()
			frame=old
		27:
			# Bars stand in the jambs. Keep the centre door visible.
			for s in S:
				for i in 5:
					var x:float=s*(1.157+i*.221)
					rod(Vector3(x,.143,1.481),Vector3(x,4.373,1.481),.055,IRON,METAL)
				_chain(Vector3(2.587*s,.395,1.481),Vector3(2.587*s,4.672,1.481),14)
		28:
			for i in 9:
				var p:=Vector3(-3.941+i*.979,3.773,.736)
				rod(p,Vector3(0,8.294,-.113),.024,WATER_BLUE,GLASS)
			for s in S:
				var old:=start(Vector3(s*2.525,4.057,1.244),0.,.44)
				_monument("cat")
				frame=old
		7,31:
			for s in S:
				var old:=start(Vector3(s*1.112,4.436,.253),s*.251,.769)
				_ballista()
				frame=old
		35:
			for s in S:
				var old:=start(Vector3(s*2.415,0,1.453),0.,.743)
				_monument("statue")
				frame=old

func _hall_crest():
	# Relics on both sides of the throne keep the central aisle usable.
	for s in S:
		var old:=start(Vector3(1.277*s,.253,.464),-.177*s,.356)
		match province:
			0:_portrait()
			1,4,8:_forest_sign()
			2,19:_dragon()
			3,6,13:_remnant()
			5,28:_dome()
			9,21:_skiff()
			10:_warrior()
			11,25:_bell()
			12,22:_machine()
			14:_golem()
			15,16:_codex()
			17:_nest()
			18:_altar_stone()
			20:_plate()
			23:_mirrors()
			24,32:_grove()
			26,30:_source()
			27:_soul()
			29:_monument("stone_tree")
			33:_landmark("jade")
			34:_masks()
			35:_monument("statue")
			_:_ballista()
		frame=old
