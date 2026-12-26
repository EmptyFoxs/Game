extends "res://hunt/sculpt.gd"

# Small, opaque meshes using the same vertex-paint shader as the larger
# beasts. Each recipe runs only once, including the asymmetric wing patterns.
const INK:=Color("17172c")
const IVORY:=Color("ffedc1")
const GOLD:=Color("ffb536")
const BRASS:=Color("bf6d2a")
const EMBER:=Color("f34d23")
const COAL:=Color("413540")
const WINE:=Color("701831")
const LEAF:=Color("609b2c")
const FERN:=Color("0c5449")
const LIME:=Color("bbf831")
const SHELL:=Color("de3174")
const LILAC:=Color("a55bec")
const SALT:=Color("6bfff4")
const SURF:=Color("16b0be")
const NAVY:=Color("14437a")
const CREAM:=Color("e9e1ce")
const STORM:=Color("495d88")
const MANE:=Color("562a31")
const HIDE:=Color("ae623e")
const SAND:=Color("e6a047")
const GLOW:=Color("fff49c")
const PAIR:=[-1.,1.]
var kind:String

func _eye(p:Vector3,r:float,tint:Color,slit:=false):
	oval(p,Vector3(r,r*.94,r*.67),INK,.21,0.,8)
	oval(p+Vector3.FORWARD*r*.37,Vector3(r*.78,r*.71,r*.46),tint,.16,.61,8)
	oval(p+Vector3.FORWARD*r*.78,Vector3(.18 if slit else .35,.54 if slit else .36,.11)*r,INK,.2,0.,6)
	oval(p+Vector3(-.2,.22,-.88)*r,Vector3.ONE*r*.11,IVORY,.3,.61,5)

func _annulus(center:Vector3,normal:Vector3,r:float,girth:float,tint:Color,n:=10,glow:=.0):
	var start:=Vector3.UP if absf(normal.y)<.69 else Vector3.RIGHT
	for i in n:
		var p:=start.rotated(normal,TAU*i/n)*r
		var q:=p.rotated(normal,TAU/n)
		shaft(center+p*1.03-(q-p)*.08,center+q*1.03+(q-p)*.08,girth,girth,tint,.8,glow,5)

func _body():
	match kind:
		"lynx":
			oval(Vector3(0,.03,.06),Vector3(.239,.27,.69),SAND,.3)
			oval(Vector3(0,.08,-.31),Vector3(.282,.336,.334),HIDE,.29)
			oval(Vector3(0,-.094,-.123),Vector3(.22,.21,.452),IVORY,.31)
			for s in PAIR:
				for i in 8:
					var p:=Vector3(s*(.216-.089*(i%2)),.101+.123*(i%2),.123*i-.417)
					oval(p,Vector3(.043,.062,.084),MANE,.41,0.,6)
				for i in 3:
					fang(Vector3(.213*s,.16,-.41+i*.106),Vector3(.26*s,-.17,-.27+i*.116),.073,MANE)
		"bison":
			oval(Vector3(0,.01,.18),Vector3(.405,.428,.627),HIDE,.58)
			oval(Vector3(0,.162,-.246),Vector3(.536,.57,.53),MANE,.62)
			for s in PAIR:
				for i in 6:
					var p:=Vector3((.459-.013*i)*s,.06+.03*(i%2),i*.15-.45)
					fang(p,p+Vector3(.066*s,-.57+.048*i,.08),.155,MANE if i<4 else HIDE,.0,.42)
				fang(Vector3(.24*s,.52,-.4),Vector3(.32*s,.96,-.18),.121,STORM,.14)
			for i in 7:
				var p:=Vector3(0,.56-.064*i,-.35+.148*i)
				fang(p,p+Vector3(0,.36-.027*i,.24),.155,SURF if i%2==0 else STORM,.26)
		"tortoise":
			oval(Vector3.ZERO,Vector3(.612,.34,.738),COAL,.73,0.,12)
			oval(Vector3(0,.157,.05),Vector3(.612,.437,.68),EMBER,.67,.36,12)
			for i in 9:
				var a:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/9.)
				oval(a*Vector3(.464,.0,.541)+Vector3(0,.244,.05),Vector3(.229,.238,.241),COAL,.92,0.,6)
				fang(a*.55+Vector3.UP*.084,a*.86+Vector3.UP*.124,.122,BRASS,.18)
			for i in 3:
				var z:=.31*(i-1)
				oval(Vector3(0,.486-absf(z)*.35,z),Vector3(.31,.181,.24),INK,.98,0.,6)
				fang(Vector3(0,.56-absf(z)*.35,z),Vector3(0,.86-absf(z)*.41,z+.113),.139,BRASS,.18)
		"toad":
			oval(Vector3(0,0,.04),Vector3(.51,.327,.57),LEAF,.37)
			oval(Vector3(0,-.098,-.055),Vector3(.433,.244,.52),IVORY,.26)
			for s in PAIR:
				for i in 5:
					var p:=Vector3((.19+.11*(i%2))*s,.245-.052*(i%2),-.24+.142*i)
					oval(p,Vector3.ONE*(.108-.029*(i%2)),FERN,.33,0.,6)
					oval(p+Vector3.UP*.071,Vector3.ONE*.047,LIME,.34,.47,6)
				oval(Vector3(.327*s,.017,.386),Vector3(.25,.265,.351),FERN,.43)
		"drummer":
			# A kettle-drum bolted to a short, articulated mining automaton.
			shaft(Vector3(0,-.18,.06),Vector3(0,.58,.06),.27,.359,INK,.83,0.,9)
			oval(Vector3(0,.553,.017),Vector3(.296,.262,.269),BRASS,.69,0.,10)
			oval(Vector3(0,.56,-.19),Vector3(.264,.121,.133),COAL,.61)
			oval(Vector3(0,.691,.005),Vector3(.4,.082,.364),GOLD,.72)
			fang(Vector3(0,.736,.01),Vector3(0,1.055,.11),.122,EMBER,.44)
			shaft(Vector3(0,-.223,-.333),Vector3(0,.21,-.506),.413,.464,WINE,.61,0.,12)
			oval(Vector3(0,.185,-.504),Vector3(.451,.069,.45),IVORY,.29,0.,12,-.4)
			for i in 10:
				var a:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/10.).rotated(Vector3.RIGHT,-.4)
				var b:=a.rotated(Vector3.UP.rotated(Vector3.RIGHT,-.4),PI/10.)
				shaft(a*.404+Vector3(0,-.21,-.34),b*.454+Vector3(0,.18,-.51),.028,.031,GOLD,.46,.08,5)
			for s in PAIR:
				for i in 5:
					var bolt:=Vector3(.245*s,.352+.059*i,-.079)
					oval(bolt,Vector3.ONE*.024,BRASS,.48,.0,5)
				shaft(Vector3(.066*s,.648,-.273),Vector3(.22*s,.667,-.213),.023,.042,GOLD,.61,.0,6)
				oval(Vector3(s*.114,.576,-.303),Vector3(.067,.055,.046),GLOW,.31,.86,6)
				oval(Vector3(s*.39,.334,.022),Vector3(.173,.194,.215),BRASS,.71)
		"moth":
			oval(Vector3(0,.0,.097),Vector3(.163,.174,.47),LILAC,.42)
			oval(Vector3(0,.057,-.178),Vector3(.23,.245,.256),IVORY,.39)
			oval(Vector3(0,.089,-.374),Vector3(.211,.168,.183),INK,.31)
			for s in PAIR:
				for j in 5:
					var root:=Vector3(.165*s,.103,-.291).lerp(Vector3(.115*s,.031,.024),.19*j)
					fang(root,root+Vector3(s*.128,.149,.144),.088,CREAM if j%2 else IVORY,.02,.27)
				_eye(Vector3(.114*s,.12,-.47),.092,SALT)
				var p:=Vector3(.15*s,.212,-.361)
				var q:=p+Vector3(.225*s,.316,-.21)
				shaft(p,q,.027,.016,LILAC)
				oval(q,Vector3.ONE*.055,SALT,.39,.71,6)
				for i in 4:
					fang(Vector3(.07*s,.094,.093*i),Vector3(.138*s,.23,.2+.14*i),.072,SHELL,.3)
		"lantern":
			shaft(Vector3.DOWN*.51,Vector3.UP*.457,.238,.386,GOLD,.88,.66,7)
			for y in PAIR:
				oval(Vector3.UP*.412*y,Vector3(.445,.12,.445),INK,.82,0.,8)
				fang(Vector3.UP*.357*y,Vector3.UP*.72*y,.376,BRASS,.12,.9,8)
				oval(Vector3.UP*.663*y,Vector3.ONE*.091,GLOW,.5,.78,7)
			for i in 8:
				var p:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/8.+PI/8.)
				shaft(p*.267+Vector3.DOWN*.398,p*.403+Vector3.UP*.427,.044,.068,COAL,.72,0.,6)
				fang(p*.367+Vector3.UP*.321,p*.649+Vector3.UP*.597,.072,GOLD,.2)
			_eye(Vector3(0,.14,-.326),.22,GLOW,true)
		"jelly":
			oval(Vector3(0,.194,0),Vector3(.461,.392,.47),NAVY,.31,0.,12)
			for i in 10:
				var p:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/10.)
				oval(p*.348+Vector3.UP*.114,Vector3(.19,.23,.198),SURF,.31,.2,7)
				oval(p*.485+Vector3.UP*.102,Vector3.ONE*.072,SALT,.2,.77,7)
			for s in PAIR:
				_eye(Vector3(.144*s,.263,-.416),.104,IVORY)
				oval(Vector3(.222*s,.449,.064),Vector3(.101,.109,.122),LILAC,.3,.31,7)
			oval(Vector3(0,.555,.0),Vector3(.182,.092,.2),SALT,.26,.46)
		"blossom":
			oval(Vector3(0,-.044,0),Vector3(.261,.298,.27),FERN,.49)
			for i in 6:
				var p:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6.)
				fang(Vector3.DOWN*.24,p*.846+Vector3.DOWN*.39,.179,LEAF,.0,.45)
				fang(Vector3.DOWN*.24,p*.719+Vector3.DOWN*.307,.084,LIME,.13)
				shaft(p*.19+Vector3.DOWN*.14,p*.329+Vector3.DOWN*.446,.07,.044,FERN)
			oval(Vector3.UP*.239,Vector3(.293,.222,.293),WINE,.49)
			for s in PAIR:_eye(Vector3(.129*s,.145,-.251),.099,GOLD,true)
		"cobra":
			for i in 3:
				var p:=Vector3(.081*(1-i),.133*i,.115)
				_annulus(p,Vector3.UP,.398-.073*i,.121,FERN if i!=1 else BRASS,9)
			fang(Vector3(.2,.0,.36),Vector3(.715,.264,.675),.144,LIME,.31)
			shaft(Vector3(0,.175,.11),Vector3(0,.604,.045),.182,.139,FERN)
			shaft(Vector3(0,.325,-.048),Vector3(0,.619,-.08),.075,.064,GOLD)
		"owl":
			oval(Vector3.ZERO,Vector3(.32,.4,.34),STORM,.57)
			oval(Vector3(0,-.02,-.117),Vector3(.267,.373,.285),CREAM,.4)
			for s in PAIR:
				fang(Vector3(.11*s,-.04,.275),Vector3(.211*s,-.265,.834),.143,STORM)
				for i in 3:
					var p:=Vector3(.118*s,-.239,-.13)
					fang(p,p+Vector3(.096*(i-1),-.189,-.228),.057,GOLD,.13)
				for i in 3:fang(Vector3(.136*s,.12-.09*i,-.34),Vector3(.06*s,.014-.09*i,-.385),.037,NAVY)
		"ray":
			oval(Vector3(0,.022,0),Vector3(.42,.169,.735),NAVY,.24,0.,11)
			oval(Vector3(0,-.032,-.11),Vector3(.344,.125,.577),SALT,.25,.14)
			for s in PAIR:
				_eye(Vector3(.227*s,.104,-.404),.083,GLOW)
				fang(Vector3(.194*s,.038,-.397),Vector3(.283*s,.201,-.951),.121,SURF,.14)
				for i in 6:oval(Vector3(s*(.121+.069*(i%2)),.168-.018*absf(2-i),-.276+.128*i),Vector3.ONE*.044,SALT,.31,.55,6)

func _head():
	match kind:
		"lynx":
			oval(Vector3.ZERO,Vector3(.239,.22,.231),SAND,.31)
			oval(Vector3(0,-.057,-.193),Vector3(.149,.096,.132),IVORY,.26)
			oval(Vector3(0,-.017,-.303),Vector3(.068,.04,.037),MANE,.65)
			for s in PAIR:
				for j in 3:
					var cheek:=Vector3(.103*s,-.049-.025*j,-.256)
					fang(cheek,cheek+Vector3(.267*s,.061-.071*j,-.037),.009,IVORY,.0,.35,4)
					var brow:=Vector3(.063*s,.108+.028*j,-.159+.029*j)
					shaft(brow,brow+Vector3(.084*s,.03,.062),.016,.025,MANE,.44,.0,5)
				if _tier24>=2:
					oval(Vector3(.076*s,-.062,-.274),Vector3(.071,.058,.052),CREAM)
					for j in 5:
						var tuft:=Vector3(.155*s,-.036*j,-.12)
						curl24(tuft,tuft+Vector3(.114*s,.023,-.02),tuft+Vector3(.124*s,-.121,.07),.038,.002,IVORY if j%2 else SAND)
						curl24(Vector3(.15*s,.23,-.023),Vector3(.31*s,.371,.032),Vector3((.319-.018*j)*s,.458-.013*j,.132),.019,.002,INK)
				var ear:=Vector3(.224*s,.329,.036)
				fang(Vector3(.114*s,.122,0),ear,.112,MANE,.0,.47)
				fang(Vector3(.12*s,.13,-.048),ear+Vector3.FORWARD*.035,.084,HIDE,.0,.36)
				fang(ear*.84,ear+Vector3(.053*s,.174,.073),.039,INK)
				_eye(Vector3(.104*s,.041,-.189),.066,LIME,true)
				fang(Vector3(.159*s,-.025,-.102),Vector3(.351*s,-.182,-.021),.116,IVORY)
				fang(Vector3(.091*s,-.072,-.24),Vector3(.098*s,-.263,-.278),.044,IVORY)
		"bison":
			oval(Vector3.ZERO,Vector3(.39,.379,.364),MANE,.49)
			oval(Vector3(0,-.128,-.259),Vector3(.285,.205,.252),HIDE,.48)
			oval(Vector3(0,-.146,-.428),Vector3(.217,.134,.112),COAL,.41)
			for s in PAIR:
				_eye(Vector3(.219*s,.061,-.265),.073,SALT)
				oval(Vector3(.088*s,-.112,-.512),Vector3.ONE*.039,INK,.61,0.,6)
				var p:=Vector3(.243*s,.128,-.022)
				var q:=Vector3(.59*s,.032,-.116)
				var r:=Vector3(.765*s,.187,-.275)
				if _tier24>=2:
					curl24(p,Vector3(.53*s,-.061,-.038),r,.153,.071,IVORY)
					curl24(r,Vector3(.857*s,.338,-.372),Vector3(.688*s,.49,-.428),.073,.002,SALT,.2)
					for j in 5:
						var forelock:=Vector3(s*(.035+j*.041),.265,-.18)
						curl24(forelock,forelock+Vector3(-.07*s,-.092,-.22),forelock+Vector3(-.011*s,-.212+.026*j,-.21+.015*j),.057,.003,MANE if j%2 else STORM)
				else:
					shaft(p,q,.144,.103,IVORY,.46)
					shaft(q,r,.111,.066,IVORY,.46)
					fang(r,Vector3(.688*s,.49,-.428),.075,SALT,.44)
				for j in 3:
					var x:=.36+.204*j
					shaft(p.lerp(q,x),p.lerp(q,x+.126),.15-.011*j,.142-.011*j,BRASS if j==1 else COAL,.67,.0,7)
					var tuft:=Vector3(.32*s,.08-.093*j,-.146)
					fang(tuft,tuft+Vector3(.128*s,-.216,-.068),.114,MANE if j!=1 else HIDE)
				shaft(Vector3(.087*s,.158,-.327),Vector3(.311*s,.21,-.163),.066,.102,STORM,.68)
				fang(Vector3(.21*s,-.17,-.213),Vector3(.22*s,-.476,-.311),.088,COAL)
				fang(Vector3(.139*s,-.24,-.051),Vector3(.144*s,-.641,-.118),.158,MANE)
			for i in 3:
				var p:=Vector3((i-1)*.135,.226,-.104)
				fang(p,p+Vector3(.0,.083,-.324),.09,STORM,.19)
		"toad":
			oval(Vector3.ZERO,Vector3(.483,.217,.39),LEAF,.29)
			oval(Vector3(0,-.119,-.036),Vector3(.445,.096,.375),WINE,.24)
			for s in PAIR:
				if _tier24>=2:
					curl24(Vector3(.01*s,-.052,-.393),Vector3(.318*s,-.1,-.392),Vector3(.452*s,-.035,-.125),.016,.023,LIME)
					for j in 3:oval(Vector3((.111+.06*j)*s,.07,-.344+.029*j),Vector3.ONE*.026,FERN)
				var p:=Vector3(s*.262,.15,-.091)
				oval(p,Vector3(.177,.183,.155),FERN,.43)
				_eye(p+Vector3(0,.052,-.099),.133,GOLD)
				fang(Vector3(.341*s,.096,.038),Vector3(.501*s,.374,.148),.108,LIME,.18)
		"tortoise":
			oval(Vector3.ZERO,Vector3(.247,.198,.28),BRASS,.86)
			oval(Vector3.UP*.104,Vector3(.285,.163,.289),COAL,.92,0.,7)
			for s in PAIR:
				if _tier24>=2:
					for j in 3:
						var start:=Vector3(.019*s,.12+.052*j,-.287+.021*j)
						curl24(start,start+Vector3(.186*s,.017,.003),start+Vector3(.261*s,-.091,.169),.018,.011,BRASS)
				_eye(Vector3(.143*s,.007,-.192),.073,GOLD)
				fang(Vector3(.178*s,.149,-.033),Vector3(.331*s,.26,-.23),.098,EMBER,.26)
			fang(Vector3(0,-.012,-.167),Vector3(0,-.124,-.436),.149,IVORY)
		"cobra":
			oval(Vector3.ZERO,Vector3(.227,.174,.256),FERN,.41)
			oval(Vector3(0,-.047,-.167),Vector3(.2,.116,.197),LEAF,.45)
			for s in PAIR:
				_eye(Vector3(.152*s,.049,-.148),.069,LIME,true)
				fang(Vector3(.127*s,-.083,-.244),Vector3(.102*s,-.317,-.365),.052,IVORY)
				shaft(Vector3(0,-.185,-.214),Vector3(.084*s,-.167,-.588),.018,.009,SHELL)
		"owl":
			oval(Vector3.ZERO,Vector3(.405,.31,.288),STORM,.37)
			for s in PAIR:
				for i in 4:
					var feather:=Vector3((.22+.035*i)*s,.192-.065*i,-.142)
					fang(feather,feather+Vector3(.106*s,-.101,.074),.067,CREAM if i%2 else STORM,.0,.42)
					var down:=Vector3(s*(.072+.048*i),-.119,-.226+.017*i)
					fang(down,down+Vector3(.051*s,-.202,.046),.068,IVORY if i%2 else CREAM)
				oval(Vector3(.161*s,.014,-.149),Vector3(.2,.235,.166),IVORY,.36)
				fang(Vector3(.186*s,.16,.021),Vector3(.474*s,.504,.099),.123,NAVY)
				if _tier24>=2:
					for j in 5:
						var p:=Vector3(.24*s,.107-.045*j,-.261)
						curl24(p,p+Vector3(.091*s,.019,.009),p+Vector3(.13*s,-.039,.03),.029,.001,CREAM if j%2 else STORM)
				_eye(Vector3(.141*s,.053,-.259),.122,GOLD)
				shaft(Vector3(0,.156,-.315),Vector3(.35*s,.238,-.19),.038,.074,CREAM)
			fang(Vector3(0,-.036,-.288),Vector3(0,-.187,-.491),.098,GOLD,.19)

func _limb(lower:bool):
	var r:float={"bison":.146,"lynx":.083,"tortoise":.143,"toad":.118,"drummer":.128}[kind]
	var c:Color={"bison":HIDE,"lynx":SAND,"tortoise":COAL,"toad":FERN,"drummer":BRASS}[kind]
	shaft(Vector3.ZERO,Vector3.UP,r*.9,r*.75,c,.48,0.,7)
	if not lower:oval(Vector3.UP*.26,Vector3(1.19*r,.516,1.19*r),c,.53,0.,7)
	var a:=.79 if lower else .51
	shaft(Vector3.UP*a,Vector3.UP*(a+.192),r,r,INK if kind!="toad" else LEAF,.53,0.,7)

func _foot():
	match kind:
		"toad":
			for i in 3:
				var p:=Vector3(.114*(i-1),-.044,-.197)
				shaft(Vector3.ZERO,p,.057,.031,LEAF)
				oval(p,Vector3(.053,.035,.054),LIME,.53,.17,6)
		"bison","drummer":
			if _tier24>=2 and kind=="bison":
				for s in PAIR:oval(Vector3(.062*s,-.029,-.051),Vector3(.066,.089,.155),COAL)
			oval(Vector3.ZERO,Vector3(.135,.123,.175),INK,.87,0.,7)
			shaft(Vector3.ZERO,Vector3.UP*.115,.122,.124,BRASS,.72,0.,7)
		_:
			oval(Vector3.ZERO,Vector3(.117,.113,.144),IVORY if kind=="lynx" else COAL,.42)
			if _tier24>=2 and kind=="lynx":
				for i in 4:
					var pad:=Vector3((i-1.5)*.05,-.048,-.114)
					oval(pad,Vector3(.035,.057,.073),CREAM)
					curl24(pad,pad+Vector3(0,.027,-.077),pad+Vector3(0,-.03,-.108),.019,.002,MANE)
				return
			for i in 3:fang(Vector3(.062*(i-1),.02,-.057),Vector3(.086*(i-1),-.066,-.227),.038,IVORY if kind=="tortoise" else MANE)

func _tail():
	if kind=="ray":
		shaft(Vector3.ZERO,Vector3(0,.15,.774),.093,.041,NAVY)
		fang(Vector3(0,.147,.687),Vector3(0,.21,1.19),.061,SALT,.5)
	elif kind=="lynx":
		shaft(Vector3.ZERO,Vector3(0,.161,.311),.093,.071,SAND)
		oval(Vector3(0,.14,.291),Vector3(.079,.073,.126),INK,.42)
	elif kind=="bison":
		shaft(Vector3.ZERO,Vector3(0,-.329,.29),.061,.026,HIDE)
		fang(Vector3(0,-.288,.268),Vector3(0,-.605,.351),.093,MANE)

func _jaw():
	if kind=="toad":
		oval(Vector3(0,-.06,-.1),Vector3(.432,.161,.314),IVORY,.35)
		oval(Vector3(0,.037,-.103),Vector3(.399,.065,.273),SHELL,.32)
	else:
		oval(Vector3(0,-.025,-.074),Vector3(.152,.068,.171),IVORY,.41)

func _wing(s:float,rear:bool):
	match kind:
		"moth":
			# Eyespots sit on both sides of the wing so they survive a full flap.
			var tip:=Vector3(s*(.928 if rear else 1.31),.03,.713 if rear else -.55)
			var heart:=tip*.555
			var size:=.476 if rear else .647
			for layer in 3:
				var color:Color=[INK,LILAC,SHELL][layer]
				oval(heart,Vector3(size-.084*layer,.046+.014*layer,size*.72-layer*.065),color,.34,.09,11)
			shaft(Vector3.ZERO,heart,.073,.048,LILAC,.39,.28)
			fang(heart,tip*1.19,.102,LILAC,.17)
			for n in 3:
				var p:=heart+Vector3(.066*s,0,.047)
				oval(p,Vector3(.188-.052*n,.084+.024*n,.152-.037*n),[SALT,INK,GOLD][n],.17,.36 if n!=1 else 0.,9)
				var point:=heart+Vector3((.169+n*.114)*s,0.,-.156+.133*n)
				oval(point,Vector3(.036,.078,.043),IVORY,.3,.44,6)
			if rear:fang(heart,tip+Vector3(-.187*s,-.163,.524),.118,SHELL,.22)
		"owl":
			shaft(Vector3.ZERO,Vector3(.692*s,0,-.158),.146,.11,STORM,.41)
			for i in 8:
				var root:=Vector3(.064*i*s,0,.051-.024*i)
				var end:=Vector3((.211+.17*i)*s,.071-.016*i,.757-.119*i)
				shaft(root,end,.133,.069,CREAM if i%2==0 else STORM,.51,0.,6,.48)
				fang(root.lerp(end,.68),end+Vector3(.159*s,-.014,.079),.074,NAVY,.11)
				oval(root+Vector3(.094*s,.052,-.016),Vector3(.115,.085,.165),STORM,.51,0.,7)
		"ray":
			# Double-sided swept fins, with luminescent rows following the ribs.
			var rim:=[Vector3(.012*s,0,-.51),Vector3(.552*s,.077,-.32),Vector3(1.047*s,.162,-.25),Vector3(1.48*s,.32,-.33),Vector3(1.067*s,.048,.23),Vector3(.644*s,-.035,.382),Vector3(.026*s,0,.575)]
			for i in rim.size()-1:
				var a:Vector3=rim[i]
				var b:Vector3=rim[i+1]
				var color:Color=(SURF if i%2==1 else NAVY).srgb_to_linear()
				color.a=.8
				_face(Vector3.ZERO,a,b,Vector3.UP,Vector3.UP,Vector3.UP,color,.0)
				_face(Vector3.ZERO,b,a,Vector3.DOWN,Vector3.DOWN,Vector3.DOWN,color,.0)
				shaft(a,b,.037,.022,SURF,.38,.32,5)
				for j in 3:
					var p:=a.lerp(b,.43)*(.44+.22*j)
					oval(p,Vector3.ONE*.034,SALT,.33,.71,6)

func _petal():
	oval(Vector3(0,.33,0),Vector3(.191,.389,.13),SHELL,.35,.07,8,.09)
	fang(Vector3(0,.407,.02),Vector3(0,.886,-.091),.174,WINE,.15,.43)
	fang(Vector3(0,.42,-.071),Vector3(0,.833,-.204),.092,IVORY,.14)
	shaft(Vector3(0,.127,.105),Vector3(0,.592,.139),.036,.021,GOLD,.37,.46,5)

func _hood(s:float):
	oval(Vector3(.157*s,.038,.0),Vector3(.329,.435,.109),FERN,.36)
	oval(Vector3(.204*s,.029,-.041),Vector3(.247,.336,.091),GOLD,.31,.17)
	oval(Vector3(.243*s,.059,-.095),Vector3(.127,.233,.072),INK,.32)
	oval(Vector3(.244*s,.096,-.155),Vector3(.055,.149,.029),LIME,.31,.67,7)
	for i in 3:fang(Vector3(.327*s,.178-.12*i,.036),Vector3((.573-i*.041)*s,.28-.133*i,.179),.089,BRASS,.19)

func _tendril():
	var prev:=Vector3.ZERO
	for i in 4:
		var p:=Vector3(.071*sin(1.67*i),-.203*(i+1),.075*i)
		shaft(prev,p,.047,.037,LILAC if i%2 else SURF,.41,.19,5)
		prev=p
	oval(prev,Vector3(.068,.103,.069),SALT,.25,.72,7)

func _maul():
	shaft(Vector3.ZERO,Vector3(0,.09,-.49),.06,.042,MANE,.52)
	shaft(Vector3(0,.076,-.331),Vector3(0,.099,-.47),.069,.062,GOLD,.52)
	oval(Vector3(0,.097,-.517),Vector3(.152,.146,.137),GOLD,.63,.13,8)

func _sting():
	match kind:
		"toad":
			shaft(Vector3.ZERO,Vector3.FORWARD,.059,.045,SHELL,.37)
			oval(Vector3.FORWARD,Vector3(.101,.059,.073),Color("ff8d9e"),.32,.19,7)
		"moth":
			shaft(Vector3.ZERO,Vector3(0,-.083,-.314),.051,.037,SHELL,.36)
			fang(Vector3(0,-.083,-.307),Vector3(0,-.086,-.633),.056,SALT,.55)
		"lantern":
			fang(Vector3.ZERO,Vector3(0,0,-.912),.129,GLOW,.72,.87,5)
			shaft(Vector3.ZERO,Vector3.FORWARD*.355,.148,.127,BRASS,.77)
		"blossom":
			shaft(Vector3.ZERO,Vector3(0,.092,-.358),.092,.122,LEAF)
			fang(Vector3(0,.09,-.277),Vector3(0,-.123,-.687),.143,GOLD,.29)
		"jelly":
			shaft(Vector3.ZERO,Vector3.FORWARD*.663,.076,.046,LILAC,.3,.2)
			fang(Vector3.FORWARD*.55,Vector3.FORWARD*.953,.102,SALT,.68)
		"ray":
			fang(Vector3.ZERO,Vector3(0,-.018,-.572),.106,SALT,.63)
