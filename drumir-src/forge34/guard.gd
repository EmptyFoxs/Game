extends "res://tailor28/grip.gd"
## The river guard's field harness. One skinned surface on the original
## bind table. Units below are millimetres in the indicated bone frame.
const BLACK:=Color("24212a")
const LEATHER34:=Color("6d4631")
const STEEL34:=Color("b3b5b0")
const SHADE34:=Color("747777")
const LIP:=Color("d7c7a3")
const RIM34:=Color("b18b59")

func knight(source:Skin,kind:String,race:int,ultra:bool)->ArrayMesh:
	skin=source
	cut28=kind
	seed24=race
	fine=ultra
	_sallet()
	_neck()
	for s:float in S:
		_pauldron(s)
		_gauntlet(s)
		_tasset(s)
		_greave(s)
		_hand(s)
	_kite()
	return final_mesh()

# A low swept helm, a raised fluted comb and lapped nape guard replace
# the tall tuft. Leave the eye slit below the brow in the original shell.
func _sallet():
	_use("head")
	var cap:=[Vector4(152,143,175,0),Vector4(160,152,181,-3),Vector4(181,150,178,-5),
		Vector4(223,135,161,-16),Vector4(262,105,131,-20),Vector4(283,64,84,-25),Vector4(296,1,2,-34)]
	lathe(Vector3.ZERO,cap,SHADE34,METAL24,24)
	lathe(Vector3.ZERO,[Vector4(150,145,178,1),Vector4(153,154,184,0),Vector4(161,154,184,0),Vector4(166,151,179,0)],LIP,METAL24,24)
	for side:float in S:
		# Recessed temple hinge under the old race-specific visor.
		tube(Vector3(123*side,146,89),Vector3(162*side,209,-12),Vector3(181*side,262,-106),16.,5.,LIP,METAL24,8,.54)
		oval(Vector3(140*side,143,56),Vector3(14,24,28),RIM34,METAL24,9)
		var lead:=Vector3(11*side,167,178)
		tube(lead,Vector3(18*side,303,129),Vector3(12*side,300,-32),10.,9.,STEEL34,STEEL24,10,.83)
		tube(Vector3(12*side,300,-32),Vector3(14*side,300,-152),Vector3(11*side,124,-232),9.,3.,STEEL34,STEEL24,9,.81)
		tube(Vector3(19*side,95,174),Vector3(114*side,101,157),Vector3(135*side,128,49),6.,4.,LIP,METAL24)
		tube(Vector3(12*side,16,142),Vector3(153*side,21,122),Vector3(154*side,152,5),11.,12.,SHADE34,METAL24,10)
		for i in 4:
			var p:=Vector3((25+i*18)*side,86,170-i*8)
			tube(p,p+Vector3(10*side,-26,3),p+Vector3(7*side,-53+i*5,-18),4.,3.,BLACK,METAL24,5)
	# Lapped nape guard. Each strip slopes away from the neck, exposing
	# a thin burnished lip and the darker underside of the previous strip.
	for band in 3:
		var n:=18 if fine else 12
		for row in 5:
			var v:float=[0.,.12,.77,.92,1.][row]
			var t:float=[-6.,0.,8.,9.,2.][row]+band*11.
			for i in n+1:
				var a:=lerpf(-1.42,1.42,float(i)/n)
				var p:=Vector3((145+t*.34)*sin(a),170.-41.*band-v*47.+20.*cos(a),-(166.+t)*cos(a)-13)
				var normal34:=Vector3(sin(a),.29-.88*float(row==4),-cos(a)).normalized()
				_v(p,normal34,LIP if row==3 else (BLACK if row==4 else SHADE34),METAL24,Vector2(float(i)/n,v))
			if row:stitch(n+1)

func _neck():
	_use("chest")
	# Leather neck seal with a blackened steel gorget. Not a uniform ring:
	# the front is cut down under the jaw, the rear overlaps the yoke.
	for row in 7:
		var v:float=[0.,.18,.29,.48,.69,.94,1.][row]
		var radius:float=[255.,247.,241.,233.,226.,230.,202.][row]
		for j in 33:
			var a:=float(j)/32.*TAU
			var s:=sin(a)
			var c:=cos(a)
			var p:=Vector3(s*radius,62.+v*150.+54.*absf(s)-40.*c,radius*c+6.)
			var normal34:=Vector3(s,.33+float(row==6),c).normalized()
			_v(p,normal34,LIP if row in [1,5] else (BLACK if row==6 else STEEL34),STEEL24,Vector2(j/32.,v))
		if row:stitch(33)
	for s:float in S:
		# Cross straps, turned collar and a chased brass clasp at each shoulder.
		tube(Vector3(169*s,171,144),Vector3(150*s,-75,307),Vector3(0,-136,202),28.,19.,LEATHER34,SUEDE,10,.45)
		var pin:=Vector3(205*s,114,198)
		oval(pin,Vector3(44,46,17),RIM34,METAL24,10)
		oval(pin+Z*12,Vector3(33,35,12),BLACK,METAL24,10)
		oval(pin+Z*18,Vector3(20,22,11),LIP,METAL24,8)
		for band in 3:
			var a:=Vector3(260*s,181-14*band,-113-14*band)
			var b:=Vector3(207*s,164-40*band,-303-39*band)
			var c:=Vector3(0,113-58*band,-285-24*band)
			tube(a,b,c,36.,31.,Color.WHITE.darkened(.31+.11*band),DYE,10,.73)
			if band==2:tube(a-Y*12,b-Y*21,c-Y*16,4.,5.,RIM34,METAL24,10)

# A spaulder is a stack of pressed shells. The raised neck stop curls
# upwards. The outer lames slope down and rearwards over the sword arm.
func _pauldron(s:float):
	_use("chest")
	var n:=20 if fine else 14
	for band in 4:
		for row in 7:
			var v:float=[0.,.13,.41,.73,.86,.96,1.][row]
			var u:=float(band)*.248+v*.29
			var offset:float=[-11.,2.,8.,7.,8.,4.,-12.][row]
			for k in n+1:
				var a:=lerpf(-1.95,1.97,float(k)/n)
				var front:=sin(a)
				var top:=cos(a)
				var taper:=pow(u,2.)
				var arch:=sin(PI*u)
				var ridge:=maxf(0.,1.-3.*absf(a))*(6.+16.*arch)
				var depth:=210.+33.*arch-44.*taper+offset
				var height:=191.+12.*arch-39.*taper+offset+ridge
				var x:=143.+319.*u-57.*front*front*u
				var y:=79.+height*top-111.*taper+19.*float(s>0.)
				var p:=Vector3(s*x,y,front*depth-2.)
				var normal34:=Vector3(s*(.23+u*.78+v*.32-.8*float(row==1)),top,front).normalized()
				var col:=Color("a7aaa8") if band%2==0 else Color("858889")
				if row==0 or row==6:col=BLACK
				if row==4:col=LIP if band%2 else STEEL34
				if row==5:col=RIM34
				_v(p,normal34,col,STEEL24,Vector2(float(k)/n,v))
			if row:stitch(n+1,s>0.)
	for j in 3:
		var a:=.32+j*.274
		var y:=80.+188.*cos(.97)-111.*a*a+19.*float(s>0.)
		var d:=(211.+32.*sin(PI*a)-44.*a*a)*sin(.97)
		for z:float in S:
			var p:=Vector3(s*(143.+277.*a),y,z*d-2.)
			oval(p,Vector3(12,13,13),RIM34,METAL24,8)
	# Broaden the elbow guard on the sword side without welding the
	# whole shoulder to the torso. Lower joints follow their own bones.
	_use("upperarm.l" if s>0. else "upperarm.r")
	for i in 2:
		var c:=Vector3(0,136+55*i,0)
		lathe(c,[Vector4(-25,108,106,0),Vector4(-10,116,114,0),Vector4(26,121,118,0),Vector4(34,116,114,0)],STEEL34 if i==0 else SHADE34,STEEL24,14)
		lathe(c,[Vector4(23,121,118,0),Vector4(28,123,119,0),Vector4(32,120,117,0)],LIP,METAL24,14)

func _gauntlet(s:float):
	_use("lowerarm.l" if s>0. else "lowerarm.r")
	var cap:=Vector3(0,0,0)
	lathe(cap,[Vector4(-94,24,19,0),Vector4(-79,74,65,0),Vector4(-51,103,92,0),Vector4(1,112,106,0),
		Vector4(30,99,96,0),Vector4(39,98,96,0),Vector4(48,86,81,0)],STEEL34,STEEL24,16)
	# A small fluted cap distinguishes the turning elbow from a ball joint.
	for side:float in S:
		tube(Vector3(side*18,-93,-6),Vector3(side*119,-64,-22),Vector3(side*95,34,-17),9.,6.,LIP,STEEL24,7,.73)
		oval(Vector3(108*side,6,-11),Vector3(11,16,17),RIM34,METAL24,7)
	for i in 3:
		var c:=Vector3(0,49+67*i,0)
		var w:=98.-i*6.
		lathe(c,[Vector4(-12,w-15,w-12,0),Vector4(-2,w,w,0),Vector4(16,w+1,w+1,0),Vector4(58,w-4,w-4,0),Vector4(67,w-7,w-7,0)],SHADE34 if i==1 else STEEL34,STEEL24,14)
		lathe(c,[Vector4(1,w,w,0),Vector4(4,w+3,w+3,0),Vector4(10,w+1,w+1,0)],LIP,METAL24,14)
	lathe(cap,[Vector4(243,82,82,0),Vector4(265,73,73,0),Vector4(285,60,60,0)],LEATHER34,SUEDE,12)

func _tasset(s:float):
	# The hip guards are hinged to the upper legs, rather than painted
	# onto a rigid skirt. A broad knee bend opens the gaps between them.
	_use("upperleg.l" if s>0. else "upperleg.r")
	var n:=14 if fine else 9
	for band in 3:
		for row in 6:
			var v:float=[0.,.16,.74,.85,.95,1.][row]
			var t:=band*.306+v*.40
			var flare:float=[-4.,3.,11.,13.,11.,4.][row]+29.*t
			for k in n+1:
				var a:=lerpf(-.48,2.65,float(k)/n)
				var width:=135.+flare-45.*smoothstep(1.6,2.65,a)
				var p:=Vector3(s*(10.+sin(a)*width),15.+222.*t-21.*sin(a*1.43)*t,-(149.+flare)*cos(a)-6.)
				var normal34:=Vector3(s*sin(a),-.22+float(row==5),-cos(a)).normalized()
				# The last strip turns under the inner padding.
				if band==2 and row==5:
					p.x*=.71
					p.z*=.69
				var col:=LIP if row==3 else (BLACK if row==5 else (STEEL34 if band%2==0 else SHADE34))
				_v(p,normal34,col,STEEL24,Vector2(float(k)/n,v))
			if row:stitch(n+1,s<0.)
	# A raised and buckled strap carries the weight of each tasset.
	tube(Vector3(s*122,3,-84),Vector3(s*144,58,-101),Vector3(s*147,131,-106),16.,12.,LEATHER34,SUEDE,7,.43)
	oval(Vector3(s*146,119,-107),Vector3(11,15,10),RIM34,METAL24,8)
	# Heavy padded breeches close the gap between the skirt and knee.
	lathe(Vector3.ZERO,[Vector4(80,131,134,0),Vector4(164,137,138,-5),Vector4(209,127,125,-2),Vector4(247,106,112,0),Vector4(283,103,116,0)],Color("43332c"),SUEDE,16)
	lathe(Vector3.ZERO,[Vector4(269,106,126,0),Vector4(283,110,126,0),Vector4(308,108,121,0),Vector4(315,100,112,0)],LEATHER34,SUEDE,16)

func _greave(s:float):
	_use("lowerleg.l" if s>0. else "lowerleg.r")
	# Poleyn, flared outer wing, fluted shin plate and leather bindings.
	oval(Vector3(s*54,5,-47),Vector3(89,93,78),STEEL34,STEEL24,12)
	oval(Vector3(s*137,5,-47),Vector3(12,26,26),RIM34,METAL24,9)
	lathe(Vector3.ZERO,[Vector4(63,85,106,-6),Vector4(84,106,117,-7),Vector4(146,110,122,-6),
		Vector4(228,90,104,-5),Vector4(333,72,86,-8),Vector4(360,75,85,-6)],STEEL34,STEEL24,16)
	for i in 2:
		var w:=109.-i*28.
		var c:=Vector3(0,112+192*i,-9)
		lathe(c,[Vector4(-17,w,w+15,0),Vector4(-10,w+5,w+20,0),Vector4(10,w+5,w+20,0),Vector4(19,w,w+14,0)],LEATHER34,SUEDE,14)
		oval(c+Vector3(s*(w+3),0,-13),Vector3(10,16,22),LIP,METAL24,8)
	# A ridged back plate and leather heel wrap break the cylinder.
	tube(Vector3(0,132,100),Vector3(0,180,132),Vector3(0,305,74),17.,6.,LIP,STEEL24,9,.61)
	lathe(Vector3.ZERO,[Vector4(352,76,90,0),Vector4(369,84,97,0),Vector4(380,83,91,0),Vector4(402,83,95,0),Vector4(418,69,86,0)],LEATHER34,SUEDE,16)

func _kite():
	_use("handslot.l")
	var p:=Vector3(44,0,290)
	for s:float in S:
		for j in 3:
			var stem:=p+Vector3(60-39*j,43*s,-8)
			var bend:=p+Vector3(21-48*j,s*(157-9*j),31)
			var tip:=p+Vector3(179-64*j,s*(214-13*j),-44)
			tube(stem,bend,tip,34.,1.,STEEL34,STEEL24,8,.42)
			tube(stem+Z*17,bend+Z*18,tip,6.,2.,RIM34,METAL24,8)
		tube(p+Vector3(8,49*s,8),p+Vector3(-92,74*s,37),p+Vector3(-275,0,-68),17.,2.,LIP,METAL24,10)
