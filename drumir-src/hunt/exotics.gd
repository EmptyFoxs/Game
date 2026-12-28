extends "res://hunt/sculpt.gd"

# Facing -Z. Rigid segments share one vertex-painted, cached mesh per joint.
# Combat reads the moving wrist, snout or fang, including during recoil.
const INK:=Color("17142d")
const BONE:=Color("f7dea7")
const COPPER:=Color("be7433")
const GOLD:=Color("ffcc54")
const IRIS:=Color("fff592")
const JADE:=Color("087363")
const LIME:=Color("a4dd31")
const LEAF:=Color("37923e")
const WOOD:=Color("6d3b24")
const BLUE:=Color("116189")
const ICE:=Color("65fff8")
const BLOOD:=Color("952333")
const FIRE:=Color("ff7127")
const SILK:=Color("da75ff")
const CHITIN:=Color("554385")
var open:=false
var _arms:=[]
var _ornament:Node3D
var _kind:String

func setup(c,kind:String):
	_kind=kind
	c._stride=1.28
	c._base=Vector3(0,0,.03)
	c._end=Vector3(0,0,-.52)
	c._trunk=part(c,"Body"+kind,body,true)
	match kind:
		"drake":
			c._height=1.08
			for s in [-1.,1.]:
				var wing:=part(c._trunk,"Wing"+str(s),wing_blade.bind(s))
				wing.position=Vector3(.17*s,.13,-.09)
				_arms.append([s,wing])
			c._tail=part(c._trunk,"CinderTail",drake_tail)
			c._tail.position=Vector3(0,0,.38)
			c._head=part(c._trunk,"CinderHorn",horns)
			c._jaw=part(c._head,"CinderJaw",jaw)
			c._strike=c._head
			c._end=Vector3(0,-.07,-.53)
		"weaver","mantis":
			var spider:=kind=="weaver"
			c._height=.57 if spider else .84
			c._stride=1.08 if spider else 1.38
			var pairs:=4 if spider else 2
			for s in [-1.,1.]:
				for i in pairs:
					var z:float=i-(pairs-1)*.5
					var hip:=Vector3(.19*s,-.03,z*.22)
					var tip:=Vector3(s*(1.06-.18*absf(z)),0,z*(.62 if spider else 1.3)+(.03 if spider else .24))
					var a:=part(c,"Thigh"+kind,insect_leg.bind(false))
					var b:=part(c,"Point"+kind,insect_leg.bind(true))
					c._leg(hip,tip,Vector3(s*.6,1.,z*.13),.776 if spider else .9,.5*((i+int(s>0.))%2),a,b)
				if spider:
					var jaw_half:=part(c._trunk,"Fang"+str(s),fangs.bind(s))
					_arms.append([s,jaw_half])
					c._strike=jaw_half
				else:
					var arm:=part(c,"Sickle"+str(s),hook.bind(s))
					_arms.append([s,arm,part(c,"MantisArm",armour),part(c,"MantisArm",armour)])
					c._strike=arm
			c._end=Vector3(-.12,-.1,-.58)
		"treant":
			c._height=.94
			for s in [-1.,1.]:
				var foot:=part(c,"Burl",roots)
				c._leg(Vector3(.17*s,-.05,0),Vector3(.28*s,.09,.04*s),Vector3(.41*s,.03,-1),.47,.5 if s>0 else 0.,part(c,"Log",log_piece),part(c,"Log",log_piece),foot)
				var hand:=part(c,"Branch"+str(s),fist.bind(s))
				_arms.append([s,hand,part(c,"Log",log_piece),part(c,"Log",log_piece)])
				c._strike=hand
			c._end=Vector3(-.06,0,-.48)
			_ornament=part(c._trunk,"OldCrown",crown)
		"prism":
			c._height=1.07
			for i in 4:
				var guard:=part(c._trunk,"SunPlate",plate)
				_arms.append([i,guard])
			c._strike=part(c._trunk,"SunSpike",spike)
			c._end=Vector3(0,0,-.84)
			_ornament=part(c._trunk,"SunDisc",halo)
		"shade":
			c._height=1.17
			for s in [-1.,1.]:
				var shroud:=part(c._trunk,"WraithCloth"+str(s),cloth.bind(s))
				shroud.position=Vector3(s*.23,.02,0)
				_arms.append([s,shroud])
			c._strike=part(c._trunk,"WraithAxe",scythe)
			c._end=Vector3(-.12,.04,-.79)
			_ornament=part(c._trunk,"WraithHood",hood)

func animate(c,wind:float,strike:float,sweep:float,walk:float,fall:float):
	var body_node:Node3D=c._trunk
	var t:float=c._clock
	var idle:=sin(3.12*t)
	var wake:float=walk*c._motion
	var alive:=1.-fall
	if _kind in ["drake","prism","shade"]:
		body_node.position.y+=alive*(.096*idle+.18*wind-.17*strike)
		body_node.position.z-=strike*.11
	match _kind:
		"drake":
			for wing in _arms:
				var s:float=wing[0]
				wing[1].rotation=Vector3(.13*idle+.08,.28*s*wind,s*((.16+.58*sin(t*7.1)+.52*wind-.41*strike)*alive+1.23*fall))
			c._tail.rotation=Vector3(.31+.12*idle,.29*sin(t*4.4)+wake*.34,0.)
			c._head.position=Vector3(0,.1+wind*.18,-.56-.18*strike)
			c._head.rotation=Vector3(.21*wind+.12*strike,.14*idle+.61*strike*(1.-sweep*2.),-.2*wind)
			c._jaw.rotation.x=-.14-.62*wind+.08*idle
		"weaver":
			body_node.position.z-=.21*strike
			for arm in _arms:
				var s:float=arm[0]
				arm[1].position=Vector3(s*.16,-.02,-.48-.18*strike)
				arm[1].rotation=Vector3(.11*idle+.44*wind,-s*(.22+.46*wind-.33*strike),.09*s)
		"mantis","treant":
			var insect:=_kind=="mantis"
			if not insect:_ornament.rotation=Vector3(.04*idle,-.08*wake,.042*sin(t*1.72))
			for arm in _arms:
				var s:float=arm[0]
				var hit:=strike*(1. if s>0 else .46)
				var shoulder:Vector3=body_node.transform*Vector3(.25*s,.23,-.19 if insect else .0)
				var p:=Vector3(s*(.55+.21*wind)+(.38-1.17*sweep)*hit,(1.02 if insect else .63)+wake*.1*s+.41*wind-.11*hit,(-.63 if insect else -.41)+.29*wind-.85*hit+.21*wake*s)
				p=p.lerp(shoulder+Vector3(.23*s,-.09,.18),fall)
				c._joint(arm[2],arm[3],shoulder,p,Vector3(.51*s,-1. if insect else -.28,.48),.494 if insect else .58)
				arm[1].position=p
				arm[1].rotation=Vector3(.34*wind+.06*idle,.39*s+.55*hit*(sweep*2.-1.),.24*s+.37*s*wind)
		"shade":
			for arm in _arms:
				var s:float=arm[0]
				arm[1].rotation=Vector3(-.32-.16*sin(4.*t+s)-.38*c._motion,.25*s+.12*idle,s*(.16+.4*wind))
			_ornament.rotation.y=.18*idle
			c._strike.position=Vector3(.45-.19*strike,.03+.09*idle,-.28-.52*strike)
			c._strike.rotation=Vector3(.74*wind,.22-.98*wind+strike*(sweep*2.-.72),-.38+.74*strike)
		"prism":
			for arm in _arms:
				var a:float=TAU*arm[0]/4.+t*(.45 if open else 1.52)
				var v:=Vector3(cos(a),0,sin(a))
				arm[1].position=v*(.85 if open else .49+.12*wind)+Vector3.UP*(.08*sin(t*3.+arm[0])-.46*float(open))
				arm[1].rotation=Vector3(0,-a,-1.09 if open else .12*idle-.24*wind)
			_ornament.rotation.z=t*.75
			c._strike.position=Vector3(0,-.18,-.84*strike)
			c._strike.scale=Vector3.ONE*(.28+strike*.91+.36*wind)

func body():
	match _kind:
		"drake":
			oval(Vector3.ZERO,Vector3(.33,.31,.59),BLOOD,.69)
			oval(Vector3(0,-.12,-.19),Vector3(.24,.23,.39),FIRE,.6,.18)
			for i in 4:fang(Vector3(0,.16,.17*i-.23),Vector3(0,.48-i*.052,.17*i),.093,GOLD,.24)
			for s in [-1.,1.]:
				var p:=Vector3(.21*s,-.12,.18)
				var q:=Vector3(.32*s,-.41,.4)
				shaft(p,q,.17,.08,BLOOD)
				for i in 3:fang(q,q+Vector3((i-1)*.096,-.18,-.16),.052,BONE)
		"weaver":
			oval(Vector3(0,.1,.36),Vector3(.49,.46,.61),INK,.4)
			oval(Vector3(0,0,-.25),Vector3(.36,.31,.37),CHITIN,.6)
			for s in [-1.,1.]:
				for j in 4:
					var joint:=Vector3(s*.25,.37-.037*absf(j-1.5),-.022+.189*j)
					fang(joint,joint+Vector3(s*.18,.088,.179),.086,CHITIN,.1)
				oval(Vector3(.126*s,.051,-.585),Vector3.ONE*.083,SILK,.23,.84)
				for i in 3:
					oval(Vector3(.23*s,.09+i*.055,-.49+i*.084),Vector3.ONE*.047,IRIS,.6,.7,6)
					var p:=Vector3(.15*s,.53-.064*absf(1-i),.09+i*.246)
					shaft(p-Vector3(.13*s,0,.08),p,.052,.04,SILK,.5,.5,6)
					fang(p,p+Vector3(.26*s,-.13,.08),.053,SILK,.39)
				fang(Vector3(.32*s,.29,.43),Vector3(.61*s,.61,.74),.108,CHITIN)
		"mantis":
			oval(Vector3(0,-.03,.4),Vector3(.24,.31,.69),JADE,.54,0.,8,.49)
			shaft(Vector3.ZERO,Vector3(0,.62,-.52),.18,.12,LEAF)
			oval(Vector3(0,.63,-.52),Vector3(.275,.18,.18),LIME,.76)
			for s in [-1.,1.]:
				for i in 3:
					var eye:=Vector3(.216*s,.659+.044*i,-.69)
					oval(eye,Vector3(.079,.014,.027),JADE,.6,.18,5)
					var p:=Vector3(s*.076,.52-.048*i,-.571+.012*i)
					fang(p,p+Vector3(s*.092,-.077,.042),.044,LEAF,.07)
				fang(Vector3(.13*s,.17,.11),Vector3(.29*s,.71,1.08),.19,LEAF)
				oval(Vector3(.21*s,.67,-.59),Vector3(.112,.13,.106),INK,.41)
				oval(Vector3(.22*s,.68,-.68),Vector3(.059,.071,.04),IRIS,.4,.77,6)
				fang(Vector3(.08*s,.75,-.53),Vector3(.32*s,1.14,-.94),.034,LIME)
				fang(Vector3(.13*s,.59,-.57),Vector3(.032*s,.4,-.79),.066,BONE)
		"treant":
			shaft(Vector3(0,-.33,0),Vector3(0,.58,0),.32,.42,WOOD,.84)
			for i in 7:
				var v:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/7.)
				shaft(v*.24-Vector3.UP*.31,v*.34+Vector3.UP*.59,.1,.125,Color("9b6036"),.93)
			for s in [-1.,1.]:
				for i in 4:
					var knot:=Vector3(.29*s,.415-.161*i,-.314)
					var tip:=knot+Vector3(.079*s,-.165,.054)
					shaft(knot,tip,.036,.019,COPPER,.87,.05,5)
					fang(tip,tip+Vector3(.12*s,.074,.008),.049,JADE)
				oval(Vector3(.146*s,.32,-.378),Vector3(.092,.06,.062),IRIS,.14,.95,6)
				shaft(Vector3(0,.36,-.45),Vector3(.32*s,.51,-.39),.057,.114,WOOD)
				fang(Vector3(.23*s,.12,-.36),Vector3(.12*s,-.39,-.44),.13,LEAF)
			fang(Vector3(0,.36,-.36),Vector3(0,.04,-.55),.102,COPPER)
		"prism":
			for sign_y in [-1.,1.]:
				fang(Vector3.ZERO,Vector3.UP*.76*sign_y,.407,Color("ee7620"),.54,.99,5)
				fang(Vector3.UP*.48*sign_y,Vector3.UP*.88*sign_y,.226,GOLD,.15,.98,5)
			oval(Vector3(0,0,-.25),Vector3(.266,.215,.229),INK,.73)
			oval(Vector3(0,0,-.44),Vector3(.157,.173,.077),IRIS,.48,.89)
			oval(Vector3(0,0,-.51),Vector3(.055,.122,.025),INK,.18)
		"shade":
			oval(Vector3(0,-.09,0),Vector3(.36,.44,.28),INK,.57)
			fang(Vector3(0,-.13,0),Vector3(0,-1.02,.37),.39,BLUE,.14)
			for s in [-1.,1.]:
				oval(Vector3(.32*s,.04,0),Vector3(.227,.14,.24),BLUE,.89)
				shaft(Vector3(.42*s,.1,-.12),Vector3(0,-.26,-.27),.048,.029,ICE,.88,.65,6)
			oval(Vector3(0,-.24,-.31),Vector3(.09,.13,.06),ICE,.92,.78,5)

func wing_blade(s:float):
	var elbow:=Vector3(.64*s,.26,-.41)
	var wrist:=Vector3(1.02*s,.41,-.49)
	shaft(Vector3.ZERO,elbow,.116,.081,BLOOD)
	shaft(elbow,wrist,.075,.05,COPPER)
	fang(wrist,wrist+Vector3(.09*s,.16,-.18),.072,BONE)
	var ribs:=[Vector3(1.48*s,.04,.12),Vector3(1.16*s,-.16,.52),Vector3(.81*s,-.23,.84),Vector3(.35*s,-.29,.91),Vector3.ZERO]
	for i in 4:
		var a:Vector3=ribs[i]
		var b:Vector3=ribs[i+1]
		var notch:=a.lerp(b,.5).lerp(wrist,.17)
		fang(wrist,a,.057,COPPER,.04)
		for edge in [a,b]:
			var bone:Vector3=wrist.lerp(notch,.5)
			var fork:Vector3=edge.lerp(wrist,.18)
			fang(bone,fork,.018,BLOOD,.13,.54,5)
		shaft(wrist.lerp(a,.52),wrist.lerp(notch,.52),.015,.012,GOLD,.44,.26,5)
		var col:=Color("f45427").srgb_to_linear()
		col.a=.64
		for edge in [a,b]:
			_face(wrist,edge,notch,Vector3.UP,Vector3.UP,Vector3.UP,col,1.)
			_face(wrist,notch,edge,Vector3.DOWN,Vector3.DOWN,Vector3.DOWN,col,1.)
			fang(notch,edge,.024,FIRE,.53)

func drake_tail():
	shaft(Vector3.ZERO,Vector3(0,0,.64),.177,.081,BLOOD)
	fang(Vector3(0,0,.59),Vector3(0,.24,1.06),.099,FIRE,.26)
	for i in 3:fang(Vector3(0,.08,.2*i),Vector3(0,.26,.2*i+.14),.061,GOLD,.23)

func horns():
	# Overlapping brow plates, slit pupils and two rows of cheek scales
	# move with the articulated jaw and head, in the original cached mesh.
	for s in [-1.,1.]:
		for j in 3:
			var base:=Vector3(s*(.132+.027*j),.084-.079*j,.03+.039*j)
			fang(base,base+Vector3(.18*s,.16-.077*j,.257),.079,COPPER if j%2 else BLOOD)
		var brow:=Vector3(.105*s,.132,-.259)
		shaft(brow,Vector3(.224*s,.214,-.077),.045,.079,COPPER,.78,.09,6)
		oval(Vector3(.18*s,.081,-.299),Vector3(.011,.038,.013),INK,.32,.0,5)
		oval(Vector3(.082*s,.053,-.469),Vector3(.049,.028,.053),INK,.59,.0,6)
		oval(Vector3(.087*s,.076,-.473),Vector3(.026,.019,.031),FIRE,.52,.71,5)
		for i in 3:
			var tooth:=Vector3(.143*s,-.109,-.306+.063*i)
			fang(tooth,tooth+Vector3(.012*s,-.097,.017),.025,BONE)
			var axis:=Vector3(.23*s,.41,.37)
			var ring:=Vector3(.14*s,.11,-.04)+axis*(.19+.18*i)
			shaft(ring,ring+axis*.061,.123-.021*i,.117-.021*i,GOLD,.81,.08,6)
		# Fire glimmers through the margins of the scales.
		for i in 3:
			var p:=Vector3(.051*s,.187-i*.048,-.176-i*.062)
			fang(p,p+Vector3(.0,.071,.14),.045,FIRE,.32)
	oval(Vector3.ZERO,Vector3(.251,.244,.348),BLOOD,.7)
	oval(Vector3(0,-.04,-.29),Vector3(.196,.13,.26),COPPER,.76)
	for s in [-1.,1.]:
		fang(Vector3(.14*s,.11,-.04),Vector3(.37*s,.52,.33),.126,BONE)
		fang(Vector3(.15*s,-.07,.09),Vector3(.45*s,.11,.17),.12,FIRE)
		oval(Vector3(.163*s,.08,-.234),Vector3(.076,.056,.072),IRIS,.52,.87,6)
		fang(Vector3(.14*s,-.08,-.38),Vector3(.136*s,-.241,-.411),.045,BONE)

func jaw():
	shaft(Vector3(0,-.117,0),Vector3(0,-.21,-.51),.135,.098,BLOOD,.54,0.,7,.61)
	fang(Vector3(0,-.131,-.14),Vector3(0,-.13,-.49),.079,FIRE,.8)

func insect_leg(lower:bool):
	var color:=CHITIN if _kind=="weaver" else JADE
	var trim:=SILK if _kind=="weaver" else LIME
	if lower:fang(Vector3.ZERO,Vector3.UP,.085,color,0.,.77,5)
	else:shaft(Vector3.ZERO,Vector3.UP,.068,.094,color,.71,0.,5)
	var y:=.23 if lower else .79
	shaft(Vector3.UP*y,Vector3.UP*(y+.123),.088,.095,trim,.61,.31,5)

func fangs(s:float):
	shaft(Vector3.ZERO,Vector3(.09*s,.02,-.28),.125,.087,INK)
	fang(Vector3(.09*s,.02,-.23),Vector3(-.12*s,-.17,-.58),.089,SILK,.38)

func armour():
	shaft(Vector3.ZERO,Vector3.UP,.083,.086,JADE,.76,0.,6)
	oval(Vector3.UP,Vector3.ONE*.105,LIME,.82,.16,6)

func hook(s:float):
	shaft(Vector3.ZERO,Vector3(.082*s,.227,-.37),.125,.141,LEAF,.81)
	fang(Vector3(.08*s,.22,-.34),Vector3(-.116*s,-.24,-.69),.153,LIME,.37)
	for i in 3:fang(Vector3(.04*s,.14,-.29-.074*i),Vector3(0,-.02-i*.066,-.33-.061*i),.041,BONE)

func log_piece():
	shaft(Vector3.ZERO,Vector3.UP,.138,.18,WOOD,.94)
	for i in 3:
		var p:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3.)*.133
		shaft(p,p+Vector3.UP,.048,.077,COPPER,.82,.0,5)

func roots():
	oval(Vector3.ZERO,Vector3(.22,.15,.23),WOOD,.9)
	for i in 3:fang(Vector3(0,.06,0),Vector3((i-1)*.21,-.079,-.34),.097,COPPER)

func fist(s:float):
	oval(Vector3.ZERO,Vector3(.226,.242,.22),WOOD,.93)
	for i in 3:
		var p:=Vector3(0,(i-1)*.14,-.112)
		fang(p,Vector3(-.114*s,.08*i,-.49),.104,COPPER)
	oval(Vector3(.11*s,.186,0),Vector3(.138,.1,.14),LEAF,.84)

func crown():
	for s in [-1.,1.]:
		var root:=Vector3(.127*s,.42,.09)
		var fork:=Vector3(.53*s,.82,.14)
		shaft(root,fork,.176,.104,WOOD,.9)
		for i in 3:
			var p:=fork+Vector3((.31-.23*i)*s,.15+i*.097,.16*(i-1))
			fang(fork,p,.084,COPPER)
			oval(p,Vector3(.257,.177,.23),LEAF if i!=1 else LIME,.95,.07,6)
		oval(Vector3(.28*s,.64,-.17),Vector3(.19,.132,.179),LEAF,.8)
		oval(fork-Vector3(0,.06,.131),Vector3.ONE*.089,FIRE,.67,.34,6)

func plate():
	for s in [-1.,1.]:
		fang(Vector3.ZERO,Vector3(.076,.59*s,0),.205,Color("422b55"),.0,.99,4)
		fang(Vector3(.125,0,0),Vector3(.09,.58*s,0),.127,COPPER,.21,.98,4)
	oval(Vector3(.219,0,0),Vector3(.078,.158,.096),GOLD,.92,.47,5)

func spike():
	fang(Vector3(0,0,.16),Vector3(0,0,-.88),.17,GOLD,.66)

func halo():
	for i in 12:
		var a:=Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/12.)
		var b:=a.rotated(Vector3.BACK,TAU/12.)
		shaft(a*.76,b*.76,.033,.033,GOLD,.81,.48,5)
		fang(a*.72,a*(.99 if i%2==0 else .86),.066,GOLD,.53)

func hood():
	oval(Vector3(0,.31,0),Vector3(.32,.33,.31),INK,.76)
	fang(Vector3(0,.43,.015),Vector3(0,.76,.39),.27,BLUE,.12)
	oval(Vector3(0,.3,-.25),Vector3(.212,.221,.106),BONE,.8)
	fang(Vector3(0,.27,-.28),Vector3(0,.055,-.33),.146,BONE)
	for s in [-1.,1.]:
		oval(Vector3(.097*s,.32,-.333),Vector3(.089,.078,.042),INK,.4)
		oval(Vector3(.097*s,.32,-.363),Vector3(.042,.039,.025),ICE,.4,.92,6)
		fang(Vector3(.142*s,.49,-.13),Vector3(.317*s,.79,-.08),.106,ICE,.47)

func cloth(s:float):
	shaft(Vector3.ZERO,Vector3(.13*s,-.48,0),.165,.196,BLUE,.58)
	for i in 3:
		var p:=Vector3((i-1)*.105*s,-.33,0)
		fang(p,Vector3((i-1)*.22*s,-1.01+.14*i,.41+.13*i),.102,ICE if i==0 else INK,.32)

func scythe():
	shaft(Vector3(0,-.37,.19),Vector3(0,.37,-.43),.063,.078,BONE)
	shaft(Vector3(0,.33,-.28),Vector3(.03,.31,-.68),.113,.104,BLUE)
	shaft(Vector3(.03,.34,-.6),Vector3(-.14,.18,-.83),.118,.074,ICE,.83,.44)
	fang(Vector3(-.113,.22,-.82),Vector3(-.29,-.16,-.77),.082,ICE,.64)
	oval(Vector3(0,.01,-.14),Vector3(.093,.1,.132),BLUE,.71)
	shaft(Vector3(0,0,-.13),Vector3(.06,0,.32),.127,.186,INK,.5)
