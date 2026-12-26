extends "res://hunt/sculpt.gd"

const NIGHT := Color("0d1921")
const TOOTH := Color("c4b38a")
const GOLD := Color("b38b51")
const BRONZE := Color("896240")
const SALT := Color("77ad9e")
const CELADON := Color("5a9f78")
const ABYSS := Color("134449")
const SEA := Color("276469")
const EYE := Color("fdb84a")
const COAL := Color("28212a")
const BASALT := Color("423139")
const SLAG := Color("60473f")
const EMBER := Color("ff5912")
const FIRE := Color("ffc459")
const BLACK_IRON := Color("222128")
const VOID := Color("172336")
const FUR := Color("475e7c")
const DOWN := Color("6d90ae")
const FROST := Color("87bed9")
const ICE := Color("50ccff")
const BLUE := Color("2989bc")

func _rim(a:Vector3,b:Vector3,r:float,c:Color,heat:=0.):
	shaft(a,b,r,r*.99,c,.25,heat,10)

# SALT MARSH | Benthic crab. Domed turquoise shell, barnacles, salt crystals.
func shell(big:bool):
	oval(Vector3.ZERO,Vector3(.51,.29,.45),ABYSS,.23,0,13)
	oval(Vector3(0,.073,.023),Vector3(.555,.29,.48),SEA,.3,0,14)
	oval(Vector3(0,.046,.006),Vector3(.566,.114,.48),BRONZE if big else ABYSS,.28,0,14)
	oval(Vector3(0,.113,.008),Vector3(.546,.139,.485),ABYSS,.27,0,14)
	for k in 4:
		var ratio:=k/3.
		oval(Vector3(0,-.09,.24-ratio*.35),Vector3(.336+.058*ratio,.213,.139),ABYSS,.24,0.,10)
		oval(Vector3(0,.245-.054*ratio,.03+ratio*.287),Vector3(.21-ratio*.13,.14,.121),ABYSS,.27,0,10)
	for side in [-1,1]:
		var s:=float(side)
		for j in 5:
			var t:=float(j)/4.
			var p:=Vector3(s*(.29+sin(t*PI)*.18),.17,-.265+t*.623)
			oval(p,Vector3(.11,.12,.105),SEA,.26)
			var q:=p+Vector3(s*.23,.094+.136*t,.012+.158*t)
			fang(p,q,.076,TOOTH if big else CELADON)
		for j in 3:
			var p:=Vector3(.145*s,.305,-.105+.116*j)
			shaft(p,p+Vector3(.102*s,.04,.058),.025,.018,SALT,.16,.28)
		# Eye-stalks and two articulated mandible pairs.
		var eye:=Vector3(s*.194,.218,-.389)
		shaft(Vector3(.137*s,.042,-.25),eye,.078,.042,ABYSS)
		oval(eye,Vector3(.095,.062,.083),NIGHT)
		oval(eye+Vector3(.008*s,.026,-.036),Vector3(.053,.029,.054),EYE,.11,.72)
		oval(eye+Vector3(.01*s,.035,-.086),Vector3(.009,.027,.014),NIGHT)
		shaft(eye+Vector3(-.129*s,.012,-.064),eye+Vector3(.114*s,.088,-.023),.036,.047,ABYSS,.54)
		if _tier24>=2:
			curl24(Vector3(.12*s,.005,-.405),Vector3(.33*s,.33,-.677),Vector3(.52*s,.174,-.735),.019,.003,SALT)
			for j in 3:
				var a:=Vector3(.02*s,.365-.012*j,-.051+.098*j)
				curl24(a,a+Vector3(.324*s,.006,-.042),a+Vector3(.461*s,-.14,-.055),.026,.011,GOLD if j==0 else CELADON)
		# Obsidian mouth plates break up the reflective edge below the eyes.
		oval(Vector3(.092*s,.016,-.427),Vector3(.089,.078,.073),NIGHT,.76)
		fang(Vector3(s*.024,.052,-.486),Vector3(s*.064,-.048,-.531),.03,TOOTH)
		fang(Vector3(s*.09,.017,-.37),Vector3(s*.17,-.142,-.553),.068,TOOTH)
		fang(Vector3(s*.17,-.142,-.553),Vector3(s*.047,-.169,-.494),.042,SALT)
		shaft(Vector3(s*.14,.005,-.405),Vector3(s*.28,.165,-.55),.015,.009,GOLD)
		fang(Vector3(s*.28,.165,-.55),Vector3(s*.44,.214,-.624),.013,TOOTH)
		for j in 6:
			var q:=Vector3(s*(.188+j*.033),.31-j*.013,.075+sin(j)*.19)
			oval(q,Vector3(.029,.031,.026),TOOTH,.68,0.,6)
		if big:
			# Forked salt crown and geodes distinguish the matriarch.
			for j in 4:
				var p:=Vector3(s*(.097+j*.077),.29-j*.015,.213)
				var q:=p+Vector3(s*(.061+j*.055),.49-.082*j,.241)
				fang(p,q,.103,SALT,.23,.96)
				shaft(p,p.lerp(q,.23),.118,.09,GOLD,.42)
			var front:=Vector3(.054*s,.282,-.254)
			fang(front,front+Vector3(.117*s,.238,.091),.067,GOLD)
	oval(Vector3(0,.317,-.156),Vector3(.105,.075,.09),GOLD)
	oval(Vector3(0,.346,-.173),Vector3(.078,.062,.064),SALT,.64,.65)

func shell_thigh():
	shaft(Vector3.ZERO,Vector3.UP,.086,.057,ABYSS,.35)
	shaft(Vector3(0,.097,0),Vector3(0,.76,0),.089,.061,SEA,.31)
	_rim(Vector3(0,.74,0),Vector3(0,.823,0),.073,BRONZE)
	oval(Vector3(0,.92,0),Vector3(.069,.12,.07),ABYSS)

func shell_shin():
	shaft(Vector3.ZERO,Vector3(0,.719,0),.071,.033,SEA,.34)
	_rim(Vector3(0,.301,0),Vector3(0,.369,0),.062,CELADON)
	_rim(Vector3(0,.51,0),Vector3(0,.62,0),.049,ABYSS)
	fang(Vector3(0,.606,0),Vector3.UP,.039,TOOTH)
	fang(Vector3(0,.212,0),Vector3(.122,.032,0),.04,CELADON)

func claw(s:float,big:bool):
	oval(Vector3(0,0,.022),Vector3(.208,.19,.261),ABYSS,.24,0.,11)
	oval(Vector3(.018*s,.041,-.015),Vector3(.213,.179,.249),SEA,.28,0.,11)
	_rim(Vector3(0,0,.13),Vector3(0,.007,.21),.184,GOLD if big else BRONZE)
	for i in 3:
		fang(Vector3(.14*s,.073,.087-.093*i),Vector3(.282*s,.157,.17-.092*i),.062,SALT if big else CELADON)
	shaft(Vector3(.108*s,.042,-.074),Vector3(.169*s,.027,-.358),.108,.066,SEA)
	fang(Vector3(.169*s,.027,-.326),Vector3(.041*s,-.004,-.524),.071,TOOTH)
	for i in 3:
		fang(Vector3(.116*s,.035,-.218-.054*i),Vector3(.064*s,.023,-.247-.05*i),.026,TOOTH)
	if big:
		fang(Vector3(.076*s,.168,.03),Vector3(.201*s,.335,.207),.07,SALT,.2)
		oval(Vector3(.046*s,.203,-.03),Vector3(.049,.04,.071),GOLD)

func pincer(s:float):
	shaft(Vector3(0,0,0),Vector3(-s*.044,.02,-.198),.073,.052,ABYSS)
	fang(Vector3(-s*.046,.016,-.17),Vector3(.066*s,.023,-.325),.062,TOOTH)

# ASH FOUNDRY | Rock and bronze around a molten heart.
func basalt(big:bool):
	oval(Vector3(0,.271,0),Vector3(.402,.39,.251),EMBER,.85,.31)
	oval(Vector3(0,-.083,0),Vector3(.27,.196,.252),COAL,.87)
	oval(Vector3(0,.027,0),Vector3(.288,.194,.245),BASALT,.91)
	for i in 3:
		var y:float=.084+.105*i
		oval(Vector3(0,y,-.032),Vector3(.255+.044*i,.097,.225+.026*i),SLAG if i==0 else COAL,.83,0.,8)
	for s in [-1.,1.]:
		# Interlocking plates over the chest, flared pauldrons.
		for j in 3:
			var p:=Vector3(s*(.261+.031*j),.068+.122*j,-.027)
			oval(p,Vector3(.108,.083,.167),BASALT if j==1 else SLAG,.88,0.,7,.41)
			shaft(p+Vector3(s*.097,.022,0),p+Vector3(s*.066,-.03,-.12),.016,.005,EMBER,.81,.41)
		oval(Vector3(s*.271,.4,-.127),Vector3(.241,.203,.219),BASALT,.91,0.,8)
		oval(Vector3(s*.247,.451,-.175),Vector3(.179,.128,.183),SLAG,.88,0.,8)
		oval(Vector3(s*.457,.415,.013),Vector3(.255,.201,.262),COAL,.93,0.,8)
		oval(Vector3(s*.513,.499,.024),Vector3(.237,.164,.245),EMBER,.84,.38,8)
		oval(Vector3(s*.537,.544,.015),Vector3(.261,.153,.247),SLAG,.93,0.,8)
		for j in 3:
			var p:=Vector3(s*(.446+.103*j),.608-.016*j,.102-.055*j)
			fang(p,p+Vector3(s*(.061+j*.055),(.422 if big else .235)-.047*j,.136),.112,BASALT)
			fang(p+Vector3(0,.032,-.031),p+Vector3(s*.076,.142,-.046),.042,EMBER,.4)
		# The shoulders carry slag vents rather than spikes on the furnace keeper.
		if big:
			var p:=Vector3(s*.346,.459,.209)
			var q:=p+Vector3(s*.116,.604,.097)
			shaft(p,q,.158,.121,BLACK_IRON,.81)
			for z in [.48,.63,.88]:
				_rim(p.lerp(q,z),p.lerp(q,z+.112),.138,GOLD if z>.8 else BRONZE)
			oval(q,Vector3(.102,.054,.096),FIRE,.92,.84)
			for i in 3:
				var pos:=q+Vector3(s*(-.062+i*.055),.02,.022*i)
				fang(pos,pos+Vector3(s*.024,.16+.15*sin(i*1.8),.085),.036,EMBER,.74)
		for i in 3:
			var pos:=Vector3(s*(.143+.037*i),.312+.104*i,.239)
			oval(pos,Vector3(.207,.147,.122),SLAG if i==1 else BASALT,.86,0,8)
			shaft(pos+Vector3(s*-.08,0,.117),pos+Vector3(.137*s,.059,.046),.021,.009,FIRE,.42,.74)
		for i in 3:
			var p:=Vector3(s*.113,.386,-.323)
			var q:=Vector3(s*(.294+.032*i),.28+.098*i,-.309)
			shaft(p,q,.019,.008,EMBER,.8,.67)
			fang(q,q+Vector3(.105*s,.078,-.01),.02,FIRE,.64)
	# Iris of raised bronze around the core.
	for i in 8:
		var p:=Vector3(0,.379,-.285)+Vector3(.155,.0,0).rotated(Vector3.BACK,TAU*i/8.)
		oval(p,Vector3(.059,.057,.063),BRONZE if i%2==0 else GOLD,.9,0,6)
	oval(Vector3(0,.37,-.31),Vector3(.117,.136,.096),EMBER,.86,.74)
	oval(Vector3(0,.392,-.355),Vector3(.069,.09,.062),FIRE,.79,1.)
	# Recessed mask, hooked brow and a pair of white-hot eyes.
	var o:=Vector3(0,.667,-.199)
	oval(o,Vector3(.218,.23,.197),COAL,.86,0,10)
	oval(o+Vector3(0,.061,-.03),Vector3(.207,.166,.185),SLAG,.87)
	for s in [-1.,1.]:
		if _tier24>=2:
			curl24(o+Vector3(0,.012,-.221),o+Vector3(.15*s,.101,-.216),o+Vector3(.205*s,.214,-.062),.026,.006,BRONZE)
			curl24(o+Vector3(.182*s,.026,-.12),o+Vector3(.19*s,-.16,-.213),o+Vector3(0,-.16,-.202),.033,.013,BLACK_IRON)
			for j in 3:
				var p:=Vector3(s*(.105+.018*j),.282+.064*j,-.367)
				curl24(p,p+Vector3(.203*s,-.074,-.025),p+Vector3(.391*s,.02,.13),.017,.006,FIRE,.52)
		shaft(o+Vector3(s*.014,-.02,-.19),o+Vector3(s*.137,.01,-.156),.032,.023,FIRE,.39,.91)
		shaft(o+Vector3(-s*.01,-.006,-.195),o+Vector3(s*.182,.094,-.131),.046,.048,BLACK_IRON,.88)
		fang(o+Vector3(s*.119,-.039,-.14),o+Vector3(s*.081,-.198,-.178),.057,BASALT)
		if big:
			fang(o+Vector3(.114*s,.109,-.062),o+Vector3(.186*s,.411,.052),.076,GOLD)
	if big:
		fang(o+Vector3(0,.093,-.126),o+Vector3(0,.518,.008),.108,BRONZE)
		fang(o+Vector3(0,.103,-.168),o+Vector3(0,.387,-.063),.056,FIRE,.8)

func rocklimb():
	shaft(Vector3.ZERO,Vector3.UP,.115,.107,EMBER,.86,.56)
	shaft(Vector3(0,-.059,0),Vector3(0,.652,0),.211,.148,BASALT,.92)
	shaft(Vector3(0,.59,0),Vector3(0,1.076,0),.165,.137,COAL,.86)
	_rim(Vector3(0,.645,0),Vector3(0,.767,0),.169,BRONZE)
	for i in 3:
		var p:=Vector3(.138,0,0).rotated(Vector3.UP,TAU*i/3.)
		shaft(p+Vector3(0,.14,0),p*1.21+Vector3(0,.411,0),.037,.019,EMBER,.81,.45)

func fist(big:bool):
	oval(Vector3.ZERO,Vector3(.213,.238,.238),BASALT,.91)
	oval(Vector3(0,.048,-.059),Vector3(.221,.167,.221),COAL,.89)
	_rim(Vector3(0,0,.121),Vector3(0,0,.217),.222,GOLD if big else BRONZE)
	for x in [-1,0,1]:
		var p:=Vector3(.118*x,.048,-.144)
		oval(p,Vector3(.08,.14,.123),EMBER,.82,.39)
		oval(p+Vector3(0,.039,-.053),Vector3(.072,.121,.092),SLAG,.92)
		if big:fang(p+Vector3(0,.084,.013),p+Vector3(0,.233,-.171),.076,COAL)

func boot():
	oval(Vector3(0,.016,-.057),Vector3(.193,.161,.255),BASALT,.87)
	for i in 3:
		var p:=Vector3((i-1)*.112,-.014,-.255)
		oval(p,Vector3(.077,.098,.121),SLAG,.93)

# ICE FRONTIER | A narrow-waisted wolf with a ruff of glacial shards.
func wolf(big:bool):
	oval(Vector3(0,.026,-.068),Vector3(.289,.317,.604),FUR,.28,0.,12,.12)
	oval(Vector3(0,.008,.386),Vector3(.252,.254,.305),FUR,.25,0.,10)
	oval(Vector3(0,.062,-.326),Vector3(.325,.389,.321),VOID,.33)
	oval(Vector3(0,.061,-.407),Vector3(.285,.358,.289),DOWN,.34)
	shaft(Vector3(0,.061,-.28),Vector3(0,.391,-.596),.29,.214,DOWN,.29)
	for s in [-1.,1.]:
		# Tufts point backwards. Fine ice splits follow the long axis.
		for k in 6:
			var p:=Vector3(s*(.226+.031*cos(k)),.297-.088*k,-.412+.03*k)
			fang(p,p+Vector3(.124*s,.074-.051*k,.256+.048*sin(k)),.108,DOWN if k%2==0 else FUR,0.,.39,7)
		for j in 4:
			var p:=Vector3(s*(.141+.028*j),.27-.013*j,-.40+.21*j)
			fang(p,p+Vector3(s*.056,.056,.245),.078,FUR,0.,.41)
			fang(p+Vector3(.045*s,.026,-.071),p+Vector3(.061*s,.059,.19),.021,ICE,.25)
		for j in 3:
			var p:=Vector3(.173*s,.286-.074*j,-.38)
			var q:=p+Vector3(s*(.182+.056*j),.27-.074*j,.215)
			fang(p,q,.099,BLUE,.15)
			fang(p.lerp(q,.31),q+Vector3(.024*s,.038,.038),.061,ICE,.17)
		if big:
			# White-hot white-blue crystal wings above the shoulder blades.
			for i in 4:
				var p:=Vector3(s*.204,.279-.064*i,-.309+.084*i)
				var q:=p+Vector3(s*(.237+.121*i),.583-.097*i,.251+.098*i)
				fang(p,q,.121,BLUE,.16)
				shaft(p,p.lerp(q,.25),.141,.089,GOLD)
				fang(p.lerp(q,.35),q+Vector3(.031*s,.042,.03),.078,FROST,.32)
	for i in 7:
		var p:=Vector3(0,.361-.03*i,-.438+.137*i)
		fang(p,p+Vector3(0,.236-.021*i,.228),.109-.009*i,VOID,0.,.45)
		fang(p+Vector3(-.015,.084,0),p+Vector3(0,.252-.021*i,.24),.057-.004*i,ICE,.39)

func muzzle(big:bool):
	oval(Vector3(0,.016,.018),Vector3(.221,.231,.244),FUR,.34,0.,12)
	oval(Vector3(0,.05,.024),Vector3(.214,.231,.179),DOWN,.38,0.,10)
	oval(Vector3(0,-.076,-.217),Vector3(.131,.109,.213),DOWN,.35,0.,10)
	oval(Vector3(0,-.092,-.403),Vector3(.095,.064,.061),VOID,.4,0.,8)
	for s in [-1.,1.]:
		if _tier24>=2:
			oval(Vector3(s*.063,-.113,-.327),Vector3(.071,.049,.092),FROST)
			oval(Vector3(s*.038,-.085,-.458),Vector3(.022,.013,.014),NIGHT)
			oval(Vector3(s*.143,.049,-.22),Vector3(.013,.021,.007),NIGHT)
			for k in (6 if _tier24==3 else 3):
				var root:=Vector3(.085*s,-.078-.012*k,-.389+.009*k)
				curl24(root,root+Vector3(.101*s,.041,-.031),root+Vector3(.184*s,.041-.024*k,.059),.004,.001,FROST)
				var tuft:=Vector3(.168*s,.086-.043*k,-.117)
				curl24(tuft,tuft+Vector3(.157*s,.037,.021),tuft+Vector3(.207*s,-.157,.123),.045,.002,DOWN if k%2 else FROST)
		var ear:=Vector3(s*.141,.124,.058)
		var tip:=ear+Vector3(s*.089,.254,.059)
		fang(ear,tip,.11,VOID,0.,.44)
		fang(ear+Vector3(0,.027,-.05),tip+Vector3(0,-.02,-.023),.065,BLUE,.12)
		for j in 3:
			var p:=Vector3(.157*s,.044-.054*j,-.063)
			fang(p,p+Vector3(.164*s,-.039-.049*j,.127),.071,FROST,0.,.32)
		for i in 3:
			var root:=Vector3(.113*s,-.067-.023*i,-.287+.041*i)
			fang(root,root+Vector3(.118*s,.012-.033*i,-.041),.012,TOOTH,.0,.44,4)
			var tuft:=Vector3(.113*s,.118-.031*i,.07+.045*i)
			fang(tuft,tuft+Vector3(s*.152,.061,.115),.074,FUR if i%2 else DOWN,.0,.46)
		var eye:=Vector3(.126*s,.042,-.16)
		oval(eye,Vector3(.054,.05,.048),NIGHT,.18)
		oval(eye+Vector3(.011*s,.008,-.019),Vector3(.045,.025,.042),ICE,.15,.96)
		shaft(Vector3(.032*s,.042,-.219),Vector3(s*.187,.129,-.115),.036,.051,VOID,.4)
		fang(Vector3(s*.084,-.124,-.328),Vector3(s*.097,-.254,-.304),.033,TOOTH)
		fang(Vector3(s*.081,-.139,-.255),Vector3(s*.083,-.207,-.246),.023,TOOTH)
		if big:
			fang(Vector3(.116*s,.124,-.044),Vector3(.218*s,.46,.188),.083,ICE,.27)
	shaft(Vector3(0,-.057,-.356),Vector3(0,.182,-.132),.026,.061,FROST,.56,.14)
	if big:
		fang(Vector3(0,.145,-.113),Vector3(0,.427,.214),.072,GOLD)

func jaw():
	oval(Vector3(0,0,-.134),Vector3(.109,.058,.171),FUR,.27)
	oval(Vector3(0,.036,-.205),Vector3(.082,.025,.108),VOID,.29)
	for s in [-1.,1.]: fang(Vector3(s*.066,.032,-.249),Vector3(s*.072,.104,-.252),.025,TOOTH)

func tail(big:bool):
	shaft(Vector3.ZERO,Vector3(0,.117,.328),.069,.108,FUR,.33)
	shaft(Vector3(0,.099,.289),Vector3(0,.071,.622),.111,.136,DOWN,.31)
	for s in [-1.,0.,1.]:
		fang(Vector3(s*.059,.098,.403),Vector3(s*.113,.122,.732),.094,DOWN if s else FUR,0.,.36)
	fang(Vector3(0,.079,.603),Vector3(0,.17,.934),.137,FROST,.13)
	if big:fang(Vector3(0,.148,.225),Vector3(0,.37,.721),.086,BLUE,.36)

func haunch():
	shaft(Vector3(0,-.121,0),Vector3.UP,.154,.079,FUR,.31)
	oval(Vector3(0,.191,0),Vector3(.147,.417,.139),FUR,.33,0.,8)
	shaft(Vector3(0,.633,0),Vector3(0,1.04,0),.087,.078,DOWN,.24)
func shank():
	shaft(Vector3(0,-.025,0),Vector3(0,.609,0),.077,.058,FUR,.28)
	shaft(Vector3(0,.524,0),Vector3.UP,.059,.054,FROST,.33)
	_rim(Vector3(0,.492,0),Vector3(0,.57,0),.067,BLUE,.19)
func paw():
	oval(Vector3(0,0,-.024),Vector3(.092,.077,.136),DOWN,.24)
	if _tier24>=2:
		for i in 4:
			var x:=(i-1.5)*.045
			var toe:=Vector3(x,-.021,-.142+.44*absf(x))
			oval(toe,Vector3(.035,.052,.062),FROST,.22,0.,7)
			curl24(toe,toe+Vector3(x*.15,.023,-.059),toe+Vector3(x*.18,-.036,-.097),.021,.001,VOID)
		return
	for i in [-1,0,1]:
		var p:=Vector3(i*.047,-.019,-.098)
		oval(p,Vector3(.038,.052,.065),FROST,.22,0.,6)
		fang(p,p+Vector3(0,-.028,-.095),.022,VOID)
