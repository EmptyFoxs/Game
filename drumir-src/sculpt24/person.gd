extends "res://sculpt24/atelier.gd"
const SKINS:=[Color("dd9c76"),Color("f2c89b"),Color("9c5642"),Color("bc7854"),Color("d28f62"),Color("e2ab83")]
const HAIRS:=[Color("773227"),Color("dbc18b"),Color("382126"),Color("9b8277"),Color("c7853f"),Color("402722")]
const SILKS:=[Color("9a243e"),Color("116b71"),Color("603533"),Color("42547a"),Color("3c6250"),Color("39576c")]
const FOLK:={"merchant":0,"priest":1,"smith":2,"gravekeeper":3,"herald":4,"guard":5,"citizen":6,"courier":7,"mason":8,"pilgrim":9,"scribe":10,"masked":11}
var tone:Color
var hair:Color
var silk:Color
var beard:=false
var lady:=false

func _head24(kind:String):
	var elf:=kind in ["herald","priest","merchant","citizen","courier"]
	var tall:=kind in ["merchant","priest","citizen"]
	var covered:=kind in ["pilgrim","gravekeeper","masked"]
	var cap:=kind=="guard"
	var warrior:=kind in ["mage","duelist"]
	var rows:=[
		Vector4(-6,8,17,42),Vector4(0,40,44,40),Vector4(12,59,57,37),
		Vector4(30,74,66,32),Vector4(47,83,79,26),Vector4(65,92,87,16),
		Vector4(84,99,96,9),Vector4(98,101,102,3),Vector4(115,101,102,0),
		Vector4(132,104,107,1),Vector4(146,105,109,0),Vector4(169,104,110,-3),
		Vector4(193,102,110,-6),Vector4(222,91,100,-7),Vector4(244,65,73,-9),Vector4(259,3,4,-8)]
	lathe(Vector3.ZERO,rows,tone,SKIN,36,true)
	# Bridge broadens at the alae. Eyes are inset beneath the forehead.
	var nose:=12. if lady else 16.
	lathe(Vector3.ZERO,[Vector4(58,3,5,99),Vector4(62,nose,13,110),Vector4(69,nose,17,114),Vector4(76,nose*.87,15,114),Vector4(97,10,10,108),Vector4(128,8,7,100),Vector4(135,2,2,101)],tone,SKIN,14)
	var brown:=hair.lerp(SHADOW,.52)
	var eyes:Color=[Color("285946"),Color("337494"),Color("69381d")][1 if kind=="masked" else seed24%3]
	var head_slot:=joint
	var lid:=skin.get_bind_count()-4
	var lip:=Color("a54543") if lady else tone.lerp(Color("722f2d"),.55)
	if not warrior:
		oval(Vector3(0,37,101),Vector3(24,8,4),Color("5c242a"),SKIN,12)
		joint=lid+3
	oval(Vector3(0,33,101),Vector3(24,5,5),lip,SKIN,12)
	for s:float in S:
		joint=head_slot
		oval(Vector3(s*nose,66,109),Vector3(9,6,10),tone,SKIN,10)
		oval(Vector3(s*nose*.79,62,116),Vector3(5,2,3),Color("582e2a"),SKIN,8)
		tube(Vector3(0,41,102),Vector3(10*s,46,109),Vector3(29*s,38,94),4.,1.,lip,SKIN)
		tube(Vector3(0,38,106),Vector3(16*s,38,106),Vector3(29*s,39,96),2.1,.6,Color("56211e"),SKIN)
		var eye:=Vector3(42*s,111,91)
		var tilt:=s*(.13 if lady else .06)
		if not warrior:joint=lid
		oval(eye,Vector3(23,10,10),Color("e4d9c7"),EYE,12,tilt)
		if not warrior:joint=lid+1
		oval(eye+Z*9.+Y,Vector3(9,9,4.2),eyes,EYE,12)
		oval(eye+Z*12.+Y,Vector3(4.9,6.2,2.4),SHADOW,EYE,9)
		if fine:oval(eye+Z*14.+Y*4.-X*2.,Vector3.ONE*2.4,Color("fff9db"),EYE,7)
		if not warrior:joint=lid
		var start:=Vector3(19*s,108,99)
		var end:=Vector3(70*s,113+tilt*s*26.,80)
		tube(start,Vector3(43*s,131,111),end,3.3,2.2,brown,HAIR)
		tube(start,Vector3(43*s,91,104),end,3.3,2.8,tone.darkened(.14),SKIN)
		if not warrior:joint=lid+2
		tube(Vector3(18*s,130,104),Vector3(49*s,147 if lady else 141,105),Vector3(80*s,137,72),6.4 if lady else 9.,1.7,brown,HAIR)
		joint=head_slot
		var point:=Vector3(s*(166 if elf else 124),167 if elf else 129,-37)
		tube(Vector3(93*s,85,6),Vector3(119*s,113,-14),point,22.,3.,tone,SKIN,7)
		if not warrior and not covered:
			tube(Vector3(110*s,85,18),Vector3(118*s,113,9),point+Z,6.,1.,tone.darkened(.28),SKIN)
			if tall or kind=="herald":
				strap(Vector3(110*s,91,20),Vector3(112*s,61,24),3.,BRASS,METAL24)
				oval(Vector3(112*s,56,24),Vector3(8,13,8),silk,EYE,10)
		if beard:
			tube(Vector3(88*s,101,43),Vector3(97*s,6,103),Vector3(11*s,-44,105),21.,27.,hair,HAIR,9)
			for j in (7 if fine else 4):
				var t:=j/float(6 if fine else 3)
				tube(Vector3(72*s*t,26+37*t*t,112-46*t*t),Vector3(s*(18+79*t),-27,145-25*t),Vector3(s*(11+46*t),-46-57*(1.-t),122+11*sin(j)),15.,1.5,hair.lightened(.03*(j%3)),HAIR,7)
			tube(Vector3(3*s,53,111),Vector3(36*s,58,130),Vector3(62*s,13,108),9.,4.,hair,HAIR)
	if kind in ["masked","scribe"]:
		# An interrupted left brow, brass monocle and a chain at the temple.
		tube(Vector3(21,161,104),Vector3(46,124,108),Vector3(77,70,90),3.,1.,tone.lightened(.3),SKIN)
		var center:=Vector3(43,111,113)
		for j in 14:
			var a:=TAU*j/14
			var b:=TAU*(j+1)/14
			strap(center+Vector3(33*cos(a),33*sin(a),0),center+Vector3(33*cos(b),33*sin(b),0),3.,BRASS,METAL24)
		tube(center+X*34,Vector3(125,2,113),Vector3(119,-45,3),2.,2.,BRASS,METAL24)
	if warrior:return
	# Neck and nape, with individual locks or a lined travel hood.
	oval(Vector3(0,-12,-6),Vector3(74,122,75),tone.darkened(.12),SKIN,14)
	var base:=IRON if cap else (silk.darkened(.36) if covered else hair)
	var depth:=163 if covered else (151 if cap else 142)
	lathe(Vector3.ZERO,[Vector4(157,119,depth,-12),Vector4(187,125,depth+9,-9),Vector4(227,113,depth*.91,-15),Vector4(267,73,depth*.6,-32),Vector4(283,24,30,-38),Vector4(284,1,1,-35)],base,METAL24 if cap else (WEAVE if covered else HAIR),26)
	if cap or kind=="priest" or kind=="merchant" or kind in ["smith","mason"]:
		var band:=BRASS if kind not in ["smith","mason"] else Color("963f2c")
		lathe(Vector3.ZERO,[Vector4(152,124,depth+1,-11),Vector4(159,127,depth+5,-12),Vector4(177,127,depth+5,-14),Vector4(182,123,depth,-14)],band,METAL24 if band==BRASS else WEAVE,24)
		if cap or kind in ["merchant","priest"]:
			oval(Vector3(0,165,depth-7),Vector3(15,25,11),silk,EYE)
	for s:float in S:
		if covered:
			# Rolled hood joins the shoulder behind the temple. The raised
			# seam frames the eyes and the metal chain remains in front.
			tube(Vector3(13*s,217,-36),Vector3(144*s,187,-68),Vector3(129*s,-63,-86),77.,106.,base,WEAVE,11)
			tube(Vector3(65*s,216,34),Vector3(135*s,160,18),Vector3(151*s,-88,46),41.,76.,base,WEAVE,11)
			tube(Vector3(0,213,137),Vector3(124*s,211,154),Vector3(147*s,-52,112),21.,36.,base,WEAVE,11)
			tube(Vector3(0,208,158),Vector3(111*s,204,176),Vector3(135*s,-52,148),4.,6.,BRASS,METAL24,11)
		elif cap:
			oval(Vector3(112*s,65,-14),Vector3(46,135,81),base,METAL24,14)
			tube(Vector3(104*s,174,57),Vector3(125*s,68,66),Vector3(96*s,-16,50),7.,5.,BRASS,METAL24)
		else:
			var count:=6 if fine else 4
			for j in count:
				var f:=float(j)/(count-1)
				var length:=160. if tall else (74. if lady else 8.)
				var c:=hair.lightened(.027*(j%3))
				tube(Vector3(s*(25+41*f),231,-23+96*f),Vector3(127*s,146,-103+221*f),Vector3(s*(82+31*f),9-length-16*sin(2.*j),-106+154*f),39.,5.,c,HAIR,9)
			if kind in ["merchant","citizen","smith"]:
				oval(Vector3(0,240,-99),Vector3(70,70,63),hair,HAIR,16)
			if kind=="priest" or cap:
				tube(Vector3(s*27,176,116),Vector3(71*s,241,129),Vector3(80*s,307,37),13.,2.,BRASS,METAL24)
	if cap:
		tube(Vector3(0,260,36),Vector3(0,401,-18),Vector3(0,300,-196),48.,12.,silk,WEAVE,12)
	if kind=="priest":
		for j in 5:
			var v:=j*.51-1.02
			tube(Vector3(112*sin(v),180,127*cos(v)),Vector3(124*sin(v),247,118*cos(v)),Vector3(143*sin(v),321-absf(v)*49,85*cos(v)),14.,1.,BRASS,METAL24)

func _citizen_grip(kind:String,side:float,free:bool):
	# The existing wrists are also prop sockets. Keep the tools inside the
	# glove, including when a witness has exchanged a prop for a free hand.
	var p:=Vector3(22*side,-232,130)
	if not free:
		if kind=="herald":p=Vector3(-140*side,101,296)
		elif kind=="merchant" and side<0.:p=Vector3(102,102,273)
		elif kind=="citizen" and side<0.:p=Vector3(-149,10,294)
		elif kind=="guard" or kind=="priest" or (kind in ["gravekeeper","smith"] and side<0.):return
	_use("handL" if side>0. else "handR")
	var hide:=BELT.darkened(.3) if kind in ["guard","smith","gravekeeper"] else tone
	oval(p,Vector3(56,65,59),hide,SKIN,12)
	for j in 4:
		var y:=39.-j*26.
		var a:=p+Vector3(43*side,y,16)
		var b:=p+Vector3(49*side,y,93)
		var c:=p+Vector3(-38*side,y+3,50)
		tube(a,b,c,14.,13.,hide,SKIN,7)
		oval(c,Vector3(14,13,14),hide,SKIN,8)
		if j==2 and kind in ["merchant","scribe","masked"]:
			oval(p+Vector3(16*side,y,64),Vector3(10,17,7),BRASS,METAL24,9)
	tube(p+Vector3(-32*side,51,-24),p+Vector3(-63*side,88,59),p+Vector3(-35*side,13,64),19.,16.,hide,SKIN,8)

func citizen(source:Skin,kind:String,ultra:bool,free:=false):
	skin=source
	fine=ultra
	seed24=FOLK[kind]
	beard=kind in ["smith","gravekeeper","mason","pilgrim","scribe","masked"]
	lady=kind in ["priest","merchant","citizen","courier"]
	tone=SKINS[seed24%6]
	hair=HAIRS[(seed24 if seed24<6 else seed24+4)%6]
	silk=SILKS[seed24%6]
	if kind in ["masked","scribe"]:
		hair=Color("5f5354")
		tone=Color("d7a67d")
		silk=Color("222e41")
	_use("head")
	scale24=Vector3(.99 if lady else 1.08,1.04 if beard else 1.,1.)
	# Adapt the cheekbones, jaw and brow to the trade, leaving props fixed.
	match kind:
		"guard","mason":scale24.x=1.15
		"courier","herald":scale24.x=.935
		"pilgrim","gravekeeper":scale24.z=1.07
		"priest","scribe","masked":scale24.x=.96
	offset24=Vector3(0,22,14)
	_head24(kind)
	scale24=Vector3.ONE
	offset24=Vector3.ZERO
	_use("body")
	# Gathers below the clavicle. The side cape covers the straight-cut
	# shirt, but still leaves space for the tool carried in the right hand.
	var cloth:=silk.darkened(.18)
	var heavy:=kind in ["guard","smith","mason"]
	var cape:=BELT if heavy else cloth
	var fabric:=SUEDE if heavy else WEAVE
	var width:=1.10 if heavy else 1.
	for s:float in S:
		var a:=Vector3(131*s,535,40)
		var b:=Vector3(235*s,467,191)
		var c:=Vector3(0,347 if not heavy else 390,204)
		tube(a,b,c,30.,22.,cape,fabric,10)
		tube(a+Z*19,b+Z*29,c+Z*20,4.,4.,BRASS,METAL24,9)
		if fine:
			for k in 7:
				var u:float=.23+k*.1
				var p:Vector3=a.lerp(b,u).lerp(b.lerp(c,u),u)
				oval(p+Z*25,Vector3(4,4,4),TRIM24,METAL24,6)
		_use("armL" if s>0 else "armR")
		var drop:=Vector3(36*s,-16,22)
		var r:=width*143.
		lathe(drop,[Vector4(-109,r*.95,r*.93,0),Vector4(-98,r,r,0),Vector4(-47,r,r,0),Vector4(27,r*.93,r*.9,0),Vector4(99,r*.67,r*.7,0),Vector4(123,4,4,0)],IRON if heavy else cape,METAL24 if heavy else WEAVE,18)
		lathe(drop,[Vector4(-98,r,r,0),Vector4(-90,r+4,r+4,0),Vector4(-79,r,r,0)],BRASS,METAL24,18)
		if fine:
			tube(drop+Vector3(13*s,117,19),drop+Vector3(118*s,64,r),drop+Vector3(100*s,-85,r*.75),6.,3.,BRASS,METAL24)
		_use("body")
	oval(Vector3(0,390 if heavy else 347,229),Vector3(37,44,16),BRASS,METAL24,14)
	oval(Vector3(0,390 if heavy else 347,238),Vector3(26,32,14),silk.lightened(.16),EYE,14)
	# Enamel signs on the clasps stay readable when a herald puts away
	# the warrant or an artisan has to set down a tool for a conversation.
	var clasp:=Vector3(0,390 if heavy else 347,253)
	var motif:=TRIM24
	match kind:
		"guard","courier","herald":
			for s:float in S:
				tube(clasp-Y*18,clasp+X*s*14,clasp+Vector3(s*20,16,-5),4.,2.,motif,METAL24)
				strap(clasp-Y*3,clasp+Vector3(s*14,22,-5),2.,motif,METAL24)
		"smith","mason":
			strap(clasp-Y*21,clasp+Y*10,4.,motif,METAL24)
			strap(clasp-X*18+Y*10,clasp+X*18+Y*10,7.,motif,METAL24)
		"priest","gravekeeper","pilgrim":
			for j in 6:
				var axis:=Y.rotated(Z,TAU*j/6.)
				tube(clasp,clasp+axis*12+Z*6,clasp+axis*21-Z*4,5.,1.,motif,METAL24)
		"merchant","citizen":
			for j in 3:
				oval(clasp+Vector3(8-j*8,j*13-13,0),Vector3(8,8,4),motif,METAL24,8)
		_:
			for s:float in S:
				tube(clasp-Y*19,clasp+Vector3(30*s,12,4),clasp+Y*19,3.,2.,motif,METAL24)
			oval(clasp,Vector3(5,9,4),motif,METAL24,8)
	# Gather the scarf behind the head instead of a straight horizontal edge.
	for j in 3:
		var row:=[]
		var r:=129.+j*19.
		for z in [-1.,-.64,-.1,.6,1.]:
			var w:=r+29.*cos(z)
			row.append(Vector4(540-j*26.+z*23.,w+18.,w,-5.))
		lathe(Vector3.ZERO,row,silk.darkened(.21*j),WEAVE,21)
	_use("hips")
	var bag:=Vector3(-192,0,117)
	tube(bag+Vector3(0,81,38),bag+Vector3(-32,5,108),bag+Vector3(-48,-122,36),36.,27.,BELT,SUEDE)
	oval(bag+Vector3(-23,-48,47),Vector3(72,94,56),BELT,SUEDE,16)
	oval(bag+Vector3(-23,-12,63),Vector3(74,68,52),BELT.lightened(.1),SUEDE,15)
	oval(bag+Vector3(-20,-55,108),Vector3(14,14,9),BRASS,METAL24,9)
	for s:float in S:_citizen_grip(kind,s,free)
	return final_mesh()

func _hand(s:float):
	# The closed glove follows the existing grip. +Y is the haft, +Z the
	# back of the knuckles, ±X goes from the palm across the weapon.
	_use("handslot.l" if s>0 else "handslot.r")
	for j in 4:
		var y:=float(j)*27.-41.
		var start:=Vector3(-38*s,y,28)
		var mid:=Vector3(62*s,y+3,69)
		var end:=Vector3(46*s,y+6,-24)
		tube(start,mid,end,16.,13.,BELT,SUEDE,7)
		oval(Vector3(28*s,y,45),Vector3(23,12,14),IRON,METAL24,9)
		tube(end,Vector3(36*s,y+4,-52),Vector3(1*s,y+1,-49),13.,9.,BELT,SUEDE,5)
		if fine:
			strap(Vector3(13*s,y,57),Vector3(39*s,y,57),2.,BRASS,METAL24)
	tube(Vector3(-45*s,44,4),Vector3(-56*s,49,-50),Vector3(23*s,26,-46),23.,15.,BELT,SUEDE,8)
	oval(Vector3(-15*s,41,-43),Vector3(26,17,14),IRON,METAL24,11)

func _cape(kind:String):
	_use("mantle")
	var span:=364. if kind=="duelist" else 401.
	var steps:=36 if fine else 24
	var rows:=19 if fine else 11
	# The textile follows both moving bones and shares the armourer's dye.
	var lower:=-1
	for i in skin.get_bind_count():
		if skin.get_bind_name(i)==&"hem":lower=i
	if lower==-1:return
	var h:=721. if kind=="duelist" else 1183.
	for i in rows+1:
		var v:=float(i)/rows
		for j in steps+1:
			var u:=2.*j/steps-1.
			var fold:=cos((u*4.5+.19*v)*PI)
			var x:=u*(237.+v*(span-237.))
			var y:=-86.-v*(h-86.)+(53.*u*u+fold*31.)*v*v
			var z:=-128.-294.*v-66.*sin(v*PI)+64.*u*u+fold*(19.+18.*v)
			var n:=Vector3(.86*sin((u*4.5+.19*v)*PI),.2,-1.).normalized()
			var c:=Color.WHITE.darkened(.18+.12*fold+.22*v)
			var loc:=Vector2(u*.5+.5,v)
			_v(Vector3(x,y,z),n,c,DYE,loc)
			var influence:=smoothstep(.26,.63,v)
			bones[-3]=lower
			weights[-4]=1.-influence
			weights[-3]=influence
		if i:stitch(steps+1)

func _helm(kind:String):
	if kind=="hero":
		# Compound polished visor edged by raised brass and the swept crest.
		for s:float in S:
			tube(Vector3(10*s,98,178),Vector3(95*s,91,158),Vector3(139*s,115,50),6.,3.,TRIM24,METAL24,9)
			tube(Vector3(8*s,12,141),Vector3(149*s,32,108),Vector3(153*s,159,-18),14.,17.,IRON,METAL24,11)
			for j in 5:
				var p:=Vector3((28+17*j)*s,84+2*j,171-9*j)
				tube(p,p+Vector3(12*s,-26,4),p+Vector3(6*s,-55+5*j,-21),5.,3.,BRASS,METAL24,6)
			for j in (9 if fine else 5):
				var t:=j/float(8 if fine else 4)
				var root:=Vector3(s*13,270,-35-82*t)
				var top:=Vector3(s*(31+34*t),603-89*t,-133)
				var tip:=Vector3(s*(29+43*t),284-190*t,-451+t*39)
				tube(root,top,tip,22.,1.,Color.WHITE.darkened(.04*j),DYE,13)
	elif kind in ["mage","duelist"]:
		tone=SKINS[1 if seed24==1 else (4 if seed24==2 else 0)]
		hair=Color("cbc0aa") if kind=="mage" else Color("482923")
		silk=Color("364e59")
		beard=true
		offset24=Vector3(0,-3,35)
		scale24=Vector3(.97,1.,1.03)
		_head24(kind)
		offset24=Vector3.ZERO
		scale24=Vector3.ONE
		for s:float in S:
			for j in (6 if fine else 3):
				var r:=Vector3(92*s,145,57-17*j)
				tube(r,r+Vector3(40*s,-54,46),Vector3(s*(114+12*sin(j)),-62+7*j,82-j*12),12.,3.,hair.lightened(j*.025),HAIR,10)
		if kind=="duelist":
			for j in (6 if fine else 3):
				tube(Vector3(126,213,-11),Vector3(226+12*j,526+27*j,-142),Vector3(348+j*7,369-12*j,-326),19.,1.,Color.WHITE.darkened(.06*j),DYE,12)
		else:
			for s:float in S:
				tube(Vector3(0,304,119),Vector3(126*s,231,206),Vector3(119*s,1,186),10.,9.,BRASS,METAL24,12)

func _predator(kind:String):
	var leader:=kind=="boss"
	var hunt:=kind=="archer"
	var shade:=Color("7e9490") if hunt else (Color("652d24") if leader else Color("764535"))
	var ruff:=Color("c0c3b1") if hunt else Color("af7a4d")
	for s:float in S:
		for j in (8 if fine else 5):
			var p:=Vector3(156*s,138-j*16,90+j*6)
			tube(p,Vector3(275*s,75-j*21,132),Vector3((298-11*j)*s,-63-j*19,11+j*14),42.,1.,ruff.lerp(shade,float(j)/9.),HAIR,8)
		for j in 4:
			var base:=Vector3(86*s,41-j*19,348 if not leader else 401)
			tube(base,base+Vector3(94*s,49,5),base+Vector3(184*s,47-j*22,-71),4.,.8,Color("eed5ab"),HAIR,7)
		# Cuffed ear, with a loop hanging straight down.
		var p:=Vector3(221*s,268,62)
		for j in 10:
			var v:=TAU*j/10.
			var w:=TAU*(j+1)/10.
			strap(p+Vector3(30*cos(v),43*sin(v),0),p+Vector3(30*cos(w),43*sin(w),0),6.,BRASS,METAL24)
	_use("chest")
	for s:float in S:
		var off:=Vector3(s*(268 if hunt else 320),116,50)
		var c:=shade if hunt else IRON
		lathe(off,[Vector4(-102,158,183,0),Vector4(-85,175,197,0),Vector4(-14,168,191,0),Vector4(78,128,133,0),Vector4(136,18,30,0)],c,SUEDE if hunt else METAL24,19)
		for j in (6 if fine else 3):
			var u:=j/float(5 if fine else 2)
			tube(off+Vector3(s*92,23,200*u-89),off+Vector3(s*174,65,198*u-78),off+Vector3(s*(203+41*u),-63-52*u,243*u-79),33.,2.,ruff,HAIR,7)

func knight(source:Skin,kind:String,race:int,ultra:bool):
	skin=source
	fine=ultra
	seed24=race
	_use("head")
	if kind in ["knight","boss","archer"]:_predator(kind)
	elif kind=="hermit":
		for s:float in S:
			for j in 6:
				tube(Vector3(66*s,63,126),Vector3((104-7*j)*s,-21,270),Vector3(10*s,-218+8*j,312-9*j),14.,1.,Color("aba898"),HAIR,10)
	else:
		_helm(kind)
		_cape(kind)
		_use("hips")
		var p:=Vector3(-174,68,169)
		oval(p,Vector3(70,106,49),BELT,SUEDE,15)
		oval(p+Y*42+Z*17,Vector3(72,59,42),BELT.lightened(.12),SUEDE,15)
		strap(p+Y*61+Z*57,p-Y*32+Z*57,12.,BELT.darkened(.4),SUEDE)
		oval(p+Z*65,Vector3(14,14,8),BRASS,METAL24,9)
		for s:float in S:
			_use("chest")
			for k in 3:
				var a:=Vector3(7*s,-99-40*k,211-3*k)
				var b:=Vector3(176*s,-73-k*24,185-7*k)
				var c:=Vector3(224*s,-3-k*37,62)
				tube(a,b,c,17.,9.,Color.WHITE if kind!="duelist" else BRASS,STEEL24 if kind!="duelist" else METAL24,11)
				tube(a+Y*15,b+Y*15,c+Y*8,4.,3.,BRASS,METAL24,10)
			_use("lowerarm.l" if s>0 else "lowerarm.r")
			lathe(Vector3.ZERO,[Vector4(216,81,81,0),Vector4(227,81,81,0),Vector4(250,74,74,0),Vector4(279,62,62,0),Vector4(290,55,55,0)],IRON,METAL24,19)
			for j in 2:
				var y:=225+54*j
				var r:=82-16*j
				lathe(Vector3.ZERO,[Vector4(y-5,r-4,r-4,0),Vector4(y,r,r,0),Vector4(y+5,r-4,r-4,0)],BRASS,METAL24,19)
	for s:float in S:_hand(s)
	return final_mesh()
