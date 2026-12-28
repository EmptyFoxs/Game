extends "res://tailor28/grip.gd"
## Field harness, built in millimetres on the animation's original bind table.
## One indexed draw for the entire harness, hands, sword and kite shield.
const BLACK:=Color("2a2527")
const LEATHER34:=Color("76503b")
const STEEL34:=Color("c4c5c2")
const SHADE34:=Color("757a82")
const LIP:=Color("c5c1ae")
const RIM34:=Color("ad8754")
const BLUED:=Color("596574")
const WORN:=Color("94918b")

var bare34:=false

func knight(source:Skin,kind:String,race:int,ultra:bool)->ArrayMesh:
	skin=source
	cut28=kind
	seed24=race
	fine=ultra
	if bare34:preload("res://forge34/aren.gd").form(self)
	else:_sallet()
	_neck()
	for s:float in S:
		_pauldron(s)
		_gauntlet(s)
		_tasset(s)
		_greave(s)
		_hand(s)
		_metacarpal(s)
	_kite()
	_blade()
	return final_mesh()

# A peened rivet is a low dome, not a sphere. Spend only two rings here.
func _stud(p:Vector3,axis:Vector3,radius:float,finish34:=RIM34):
	var n:=axis.normalized()
	var tangent:=n.cross(Y if absf(n.y)<.92 else Z).normalized()
	var across:=n.cross(tangent)
	var steps:=7 if fine else 5
	for j in 3:
		var width:float=[1.1,.87,.06][j]
		var lift:float=[-.21,.34,.54][j]
		for i in steps+1:
			var a:=TAU*i/steps
			var d:=tangent*cos(a)+across*sin(a)
			_v(p+radius*(d*width+n*lift),(d*width+n*(lift+.38)).normalized(),BLACK if j==0 else finish34,METAL24,Vector2(float(i)/steps,j*.5))
		if j:stitch(steps+1)

func _sallet():
	_use("head")
	# Sloped skull with a rolled brow, a close fitting visor and a low
	# comb. A shallow crease down the middle breaks the round silhouette.
	var rows:=[Vector4(149,145,181,-1),Vector4(153,154,187,-2),Vector4(166,153,186,-4),
		Vector4(180,152,181,-7),Vector4(216,145,177,-13),Vector4(266,118,142,-15),
		Vector4(288,81,102,-20),Vector4(298,39,66,-29),Vector4(301,1,2,-35)]
	var steps:=28 if fine else 18
	for j in rows.size():
		var row:Vector4=rows[j]
		var pitch:float=[-.52,.02,.24,.15,.29,.58,.81,.96,1.][j]
		for k in steps+1:
			var a:=TAU*k/steps
			var c:=cos(a)
			var s:=sin(a)
			var ridge:=pow(1.-absf(s),7.)
			var p:=Vector3(row.y*s,row.x+ridge*j*1.85,row.z*c+row.w)
			var col:Color=[BLACK,WORN,LIP,BLUED,SHADE34,WORN,SHADE34,BLUED,SHADE34][j]
			_v(p,Vector3(s*(1.-pitch*.85),pitch,c*(1.-pitch*.85)).normalized(),col,METAL24,Vector2(float(k)/steps,j/8.))
		if j:stitch(steps+1)
	# Two arched folds either side of the comb.
	for side:float in S:
		tube(Vector3(8*side,157,183),Vector3(14*side,309,151),Vector3(9*side,313,-25),8.,9.,WORN,METAL24,8,.67)
		tube(Vector3(9*side,313,-25),Vector3(11*side,303,-176),Vector3(5*side,145,-202),9.,4.,WORN,METAL24,8,.65)
		_stud(Vector3(143*side,137,38),X*side,24.)
		_stud(Vector3(116*side,158,-118),Vector3(side,.15,-.91),9.)
	# Recessed eye slit, folded breathing plate, copper temple fasteners.
	for row in 7:
		var y:float=[2.,17.,56.,94.,106.,112.,117.][row]
		var z:float=[149.,167.,182.,194.,196.,195.,172.][row]
		for k in steps+1:
			var a:=lerpf(-1.58,1.58,float(k)/steps)
			var p:=Vector3(149.*sin(a),y+20.*absf(sin(a)),z*cos(a))
			p.z+=11.*pow(cos(a*.94),14.)
			var col:Color=[BLACK,SHADE34,BLUED,SHADE34,WORN,LIP,BLACK][row]
			_v(p,Vector3(sin(a),-.11+float(row==6),cos(a)).normalized(),col,METAL24,Vector2(float(k)/steps,row/6.))
		if row:stitch(steps+1)
	for side:float in S:
		for j in 5:
			var a:=.154+.154*j
			var p:=Vector3(side*sin(a)*149,101+11.*a,197.*cos(a)+11.*pow(cos(a*.94),14.))
			tube(p,p+Vector3(side*6,-37,-3),p+Vector3(side*4,-65,-25),4.,3.,BLACK,METAL24,4)
	for band in 3:
		var n:=14 if fine else 10
		for row in 5:
			var v:float=[0.,.12,.77,.92,1.][row]
			var t:float=[-6.,0.,8.,9.,2.][row]+band*11.
			for i in n+1:
				var a:=lerpf(-1.48,1.48,float(i)/n)
				var p:=Vector3((145+t*.34)*sin(a),166.-41.*band-v*47.+10.*cos(a)-18.*cos(a*2.),-(166.+t)*cos(a)-13)
				var normal34:=Vector3(sin(a),.29-.88*float(row==4),-cos(a)).normalized()
				_v(p,normal34,WORN if row==3 else (BLACK if row==4 else BLUED),METAL24,Vector2(float(i)/n,v))
			if row:stitch(n+1)

func _neck():
	_use("chest")
	# A breastplate pressed to a median ridge, two sliding faulds at
	# the waist, and a raised gorget turned down at the nape and throat.
	var rows:=[Vector4(-217,204,162,0),Vector4(-211,220,182,1),Vector4(-192,219,187,1),
		Vector4(-173,215,173,1),Vector4(-169,226,192,1),Vector4(-142,222,195,1),
		Vector4(-126,221,187,0),Vector4(-119,228,208,1),Vector4(-90,236,210,0),
		Vector4(-71,234,191,1),Vector4(-66,241,216,1),Vector4(2,263,231,0),Vector4(67,281,232,0),
		Vector4(125,302,214,0),Vector4(177,284,196,0),Vector4(217,228,178,-6),Vector4(248,137,124,0)]
	var steps:=28 if fine else 18
	for j in rows.size():
		var row:Vector4=rows[j]
		for i in steps+1:
			var a:=TAU*i/steps
			var c:=cos(a)
			var s:=sin(a)
			var keel:=maxf(0.,1.-absf(s)*1.49)*maxf(0.,c)
			var p:=Vector3(s*row.y,row.x+38.*absf(s)-21.*keel,row.z*c+row.w+23.*keel)
			var normal34:=Vector3(s+.32*keel*signf(s),.38*float(j>=13)-.29*float(j<11),c).normalized()
			var col:=STEEL34
			if j in [0,3,6,9,16]:col=BLACK
			if j in [1,4,7,10,14]:col=LIP
			if j in [2,5,8,15]:col=SHADE34
			_v(p,normal34,col,STEEL24,Vector2(float(i)/steps,j/16.))
		if j:stitch(steps+1)
	for row in 7:
		var v:float=[0.,.18,.29,.48,.69,.94,1.][row]
		var radius:float=[269.,263.,255.,251.,237.,224.,184.][row]
		for j in steps+1:
			var a:=float(j)/steps*TAU
			var s:=sin(a)
			var c:=cos(a)
			var p:=Vector3(s*radius,78.+v*146.+39.*absf(s)-19.*c,radius*c+6.)
			var normal34:=Vector3(s,.33+float(row==6),c).normalized()
			_v(p,normal34,LIP if row in [1,5] else (BLACK if row in [0,2,6] else WORN),METAL24,Vector2(float(j)/steps,v))
		if row:stitch(steps+1)
	# Diagonal baldric, bent to the belly of the cuirass. Set the buckle
	# off the centreline to leave the sword arm clear.
	for i in 17:
		var u:=i/16.
		var x:=lerpf(191.,-151.,u)
		var y:=lerpf(179.,-198.,u)
		var z:=236.-.0014*x*x+46.*sin(u*PI)-23.*u
		for j in 5:
			var d:float=[-27.,-23.,0.,23.,27.][j]
			var p:=Vector3(x+.74*d,y-.68*d,z-.0027*x*d-absf(d)*.23)
			_v(p,Vector3(x*.0031,.16,1.).normalized(),BLACK if j in [0,4] else LEATHER34,SUEDE,Vector2(u,j*.25))
		if i:stitch(5)
	for s:float in S:
		var pin:=Vector3(148*s,102,205)
		_stud(pin,Vector3(.57*s,.32,.8),34.)
		for band in 3:
			var a:=Vector3(224*s,189-14*band,-119-14*band)
			var b:=Vector3(188*s,149-34*band,-284-27*band)
			var c:=Vector3(0,101-37*band,-255-30*band)
			tube(a,b,c,32.,28.,Color.WHITE.darkened(.4+.081*band),DYE,8,.65)
		tube(Vector3(s*208,147,-161),Vector3(s*166,117,-366),Vector3(0,23,-319),5.,3.,RIM34,METAL24,7)
		strap(Vector3(-13+20*s,-18-19*s,279),Vector3(18+20*s,16-19*s,279),5.,RIM34,METAL24)
		strap(Vector3(-18+16*s,18+18*s,279),Vector3(20+16*s,-18+18*s,279),5.,RIM34,METAL24)

# Larger shield-side stop protects the neck. The less bulky sword shoulder
# has two overlapping wings instead of three, clear of the advancing arm.
func _pauldron(s:float):
	_use("chest")
	var wide:=s>0.
	var n:=20 if fine else 14
	var bands:=[Vector2(-.09,.54),Vector2(.41,.81),Vector2(.7,1.01)] if wide else [Vector2(-.08,.68),Vector2(.54,1.)]
	for band in bands.size():
		var bounds:Vector2=bands[band]
		for row in 8:
			var v:float=[0.,.1,.36,.68,.79,.9,.96,1.][row]
			var u:=lerpf(bounds.x,bounds.y,v)
			var offset:float=[-14.,5.,12.,7.,3.,7.,6.,-21.][row]+(8. if wide else 0.)-9.*band
			for k in n+1:
				var a:=lerpf(-2.08,2.08,float(k)/n)
				var front:=sin(a)
				var top:=cos(a)
				var taper:=u*u
				var ridge:=maxf(0.,1.-3.4*absf(a))
				var flare:=maxf(0.,1.-3.8*u) if wide else 0.
				var depth:=199.+21.*sin(PI*u)-32.*taper+offset
				var height:=169.+5.*sin(PI*u)-32.*taper+offset+ridge*19.+46.*flare
				var x:=164.+(313. if wide else 282.)*u-61.*front*front*u+14.*ridge
				var y:=87.+height*top-109.*taper-12.*front+12.*float(wide)
				var p:=Vector3(s*x,y,front*depth-3.)
				var roll:=.18+.92*u+.4*v-.87*float(row==1)-.73*flare
				var normal34:=Vector3(s*roll,top,front+.29*signf(a)*ridge).normalized()
				var col:=Color("abaeae") if band==0 else Color("878583")
				# A few shallow file marks and dark recesses break up the
				# otherwise uniform highlights on the broad upper shells.
				var spot:=sin(13.*a+1.17*band+9.1*u)*sin(8.1*a-3.7*u)
				col=col.darkened(.084+.081*spot)
				if row in [0,7]:col=BLACK
				if row==4:col=SHADE34
				if row==5:col=RIM34 if band==0 else WORN
				if row==6:col=LIP
				_v(p,normal34,col,STEEL24,Vector2(float(k)/n,v))
			if row:stitch(n+1,s>0.)
		for z:float in S:
			var u:=bounds.y-.087
			var h:=169.-32.*u*u+9.+8.*float(wide)-9.*band
			var d:=199.+21.*sin(PI*u)-32.*u*u+9.+8.*float(wide)-9.*band
			_stud(Vector3(s*(164.+(313. if wide else 282.)*u-45.*u),87.+h*.49-109.*u*u-10.*z+12.*float(wide),z*.87*d-3.),Vector3(.45*s,.5,.87*z),13.)
	for side:float in S:
		# Chased folds run across the first shell, clipped inside the lip.
		var p:=Vector3(202*s,247+26*int(wide),side*99)
		var q:=Vector3(283*s,281+11*int(wide),side*92)
		var r:=Vector3(359*s,211+16*int(wide),side*84)
		tube(p,q,r,5.,1.,SHADE34,METAL24,6,.61)
	# A tied leather reinforcement over the open outer edge, following
	# the curvature of the shell. Worn buckles point towards the back.
	for j in 21:
		var a:=lerpf(-1.64,1.3,j*.05)
		var cf:=sin(a)
		var ct:=cos(a)
		for k in 5:
			var u:float=(.26 if wide else .4)+(k-2)*.038
			var ridge:=maxf(0.,1.-3.4*absf(a))
			var edge:=absf(k-2.)
			var depth:=216.+21.*sin(PI*u)-32.*u*u-1.5*edge+8.*float(wide)
			var height:=186.+5.*sin(PI*u)-32.*u*u+ridge*19.-1.5*edge+8.*float(wide)
			var x:=164.+(313. if wide else 282.)*u-61.*cf*cf*u+14.*ridge
			var y:=87.+height*ct-109.*u*u-12.*cf+12.*float(wide)
			_v(Vector3(s*x,y,cf*depth-3.),Vector3(.34*s,ct,cf).normalized(),BLACK if k in [0,4] else LEATHER34,SUEDE,Vector2(j*.05,k*.25))
		if j:stitch(5,s<0.)
	var loop:=Vector3(233*s,138,-231) if wide else Vector3(255*s,126,-226)
	for dir:float in S:
		strap(loop+Vector3(dir*21,-19,-4),loop+Vector3(dir*21,17,7),5.,RIM34,METAL24)
		strap(loop+Vector3(-21,19*dir,6*dir),loop+Vector3(21,19*dir,6*dir),5.,WORN,METAL24)
	_stud(loop,-Z,8.)
	_use("upperarm.l" if wide else "upperarm.r")
	lathe(Vector3.ZERO,[Vector4(78,99,99,0),Vector4(119,116,113,0),Vector4(153,113,111,0),Vector4(179,111,107,0),Vector4(207,109,106,0),Vector4(229,104,102,0)],SHADE34,STEEL24,14)
	lathe(Vector3.ZERO,[Vector4(166,111,109,0),Vector4(170,117,113,0),Vector4(197,114,112,0),Vector4(200,107,107,0)],LEATHER34,SUEDE,14)

func _gauntlet(s:float):
	_use("lowerarm.l" if s>0. else "lowerarm.r")
	var cap:=Vector3(0,0,0)
	lathe(cap,[Vector4(-115,9,12,-7),Vector4(-86,79,68,-10),Vector4(-51,101,85,-8),Vector4(1,112,106,0),
		Vector4(30,99,96,0),Vector4(39,98,96,0),Vector4(48,86,81,0)],SHADE34,METAL24,16)
	lathe(cap,[Vector4(-32,103,97,-5),Vector4(-25,110,102,-4),Vector4(-7,114,106,-3),Vector4(-2,111,106,-1)],BLUED,METAL24,14)
	# A small fluted cap distinguishes the turning elbow from a ball joint.
	for side:float in S:
		tube(Vector3(side*18,-93,-6),Vector3(side*119,-64,-22),Vector3(side*95,34,-17),9.,6.,LIP,STEEL24,7,.73)
		oval(Vector3(108*side,6,-11),Vector3(11,16,17),RIM34,METAL24,7)
	for i in 3:
		var c:=Vector3(0,49+67*i,0)
		var w:=102.-i*5.
		lathe(c,[Vector4(-12,w-15,w-12,0),Vector4(-2,w,w,0),Vector4(16,w+1,w+1,0),Vector4(58,w-4,w-4,0),Vector4(67,w-7,w-7,0)],BLUED if i==1 else Color("a5a6a7"),STEEL24,14)
		lathe(c,[Vector4(1,w,w,0),Vector4(4,w+3,w+3,0),Vector4(10,w+1,w+1,0)],WORN,METAL24,14)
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
				var col:=WORN if row==3 else (BLACK if row==5 else (Color("a3a7aa") if band%2==0 else SHADE34))
				_v(p,normal34,col,STEEL24,Vector2(float(k)/n,v))
			if row:stitch(n+1,s<0.)
	# A raised and buckled strap carries the weight of each tasset.
	for side:float in S:
		var a:=Vector3(s*126,5.,side*63.-12.)
		var b:=Vector3(s*149,68.,side*72.-12.)
		var c:=Vector3(s*155,176.,side*84.-12.)
		tube(a,b,c,18.,13.,LEATHER34,SUEDE,7,.55)
		_stud(c,Vector3(s,0.,side*.43),11.)
		strap(Vector3(s*153,103,side*76.-34.),Vector3(s*153,103,side*76.+9.),5.,RIM34,METAL24)
	oval(Vector3(s*146,119,-107),Vector3(11,15,10),RIM34,METAL24,8)
	# Heavy padded breeches close the gap between the skirt and knee.
	lathe(Vector3.ZERO,[Vector4(80,131,134,0),Vector4(164,137,138,-5),Vector4(209,127,125,-2),Vector4(247,106,112,0),Vector4(283,103,116,0)],Color("43332c"),SUEDE,16)
	lathe(Vector3.ZERO,[Vector4(269,106,126,0),Vector4(283,110,126,0),Vector4(308,108,121,0),Vector4(315,100,112,0)],LEATHER34,SUEDE,16)

func _greave(s:float):
	_use("lowerleg.l" if s>0. else "lowerleg.r")
	# Poleyn, flared outer wing, fluted shin plate and leather bindings.
	oval(Vector3(s*54,5,-47),Vector3(89,93,78),SHADE34,STEEL24,12)
	oval(Vector3(s*137,5,-47),Vector3(12,26,26),RIM34,METAL24,9)
	lathe(Vector3.ZERO,[Vector4(63,85,106,-6),Vector4(84,106,117,-7),Vector4(146,110,122,-6),
		Vector4(228,90,104,-5),Vector4(333,72,86,-8),Vector4(360,75,85,-6)],Color("a1a5a8"),STEEL24,16)
	for i in 2:
		var w:=109.-i*28.
		var c:=Vector3(0,112+192*i,-9)
		lathe(c,[Vector4(-17,w,w+15,0),Vector4(-10,w+5,w+20,0),Vector4(10,w+5,w+20,0),Vector4(19,w,w+14,0)],LEATHER34,SUEDE,14)
		oval(c+Vector3(s*(w+3),0,-13),Vector3(10,16,22),LIP,METAL24,8)
	# A ridged back plate and leather heel wrap break the cylinder.
	tube(Vector3(0,132,100),Vector3(0,180,132),Vector3(0,305,74),17.,6.,LIP,STEEL24,9,.61)
	lathe(Vector3.ZERO,[Vector4(352,76,90,0),Vector4(369,84,97,0),Vector4(380,83,91,0),Vector4(402,83,95,0),Vector4(418,69,86,0)],LEATHER34,SUEDE,16)

# Four overlapping finger lames curl over the existing leather glove.
func _metacarpal(s:float):
	_use("handslot.l" if s>0. else "handslot.r")
	for j in 4:
		var y:=39.-26.*j
		for k in 5:
			var u:=k/4.
			for i in 5:
				var a:=lerpf(-1.26,1.27,i*.25)
				var p:=Vector3(s*(43.-67.*u),y+sin(a)*11.,48.+cos(a)*9.+4.*sin(PI*u)-10.*u*u)
				_v(p,Vector3(s*(.12-.61*u),sin(a),cos(a)).normalized(),WORN if k==3 else SHADE34,METAL24,Vector2(i*.25,u))
			if k:stitch(5,s>0.)

# Put the shield in the hand frame. X is vertical, Y crosses the board.
# A shallow dished face follows the contact solver from boss to rim.
func _kite_point(t:float,r:float)->Vector3:
	var a:=TAU*t
	var c:=cos(a)
	var s:=sin(a)
	var x:=c*(309.+128.*maxf(0.,-c))+23.*cos(4.*a)*maxf(0.,c)
	var y:=s*(267.+73.*c-74.*maxf(0.,-c))
	var depth:=267.-71.*r*r-14.*absf(c)*r*r
	return Vector3(44.+(x-21.)*r,y*r,depth)

func _kite():
	_use("handslot.l")
	var n:=40 if fine else 26
	var rings:=[.0001,.29,.34,.39,.63,.81,.84,.87,.89,.94,.97,1.,1.,.94,.68,.32,.0001]
	var lifts:=[53.,31.,14.,5.,1.,0.,6.,4.,3.,13.,16.,11.,-21.,-27.,-34.,-41.,-41.]
	var cols:=[LIP,WORN,BLACK,RIM34,BLUED,BLUED,WORN,BLACK,SHADE34,WORN,LIP,SHADE34,BLACK,LEATHER34,LEATHER34,BLACK,BLACK]
	for j in rings.size():
		var r:float=rings[j]
		for i in n+1:
			var t:=float(i)/n
			var p:=_kite_point(t,r)
			p.z+=lifts[j]
			var normal34:=Vector3(.53*r*cos(t*TAU),.61*r*sin(t*TAU),1.)
			if j<3:normal34=Vector3(r*2.35*cos(t*TAU),r*2.35*sin(t*TAU),1.)
			if j==11 or j==12:normal34.z=.2
			if j>12:normal34=-normal34
			var col:Color=cols[j]
			if j in [4,5] and absf(sin(t*TAU))<.51:col=Color("682e2b")
			_v(p,normal34.normalized(),col,METAL24,Vector2(t,r))
		if j:stitch(n+1,false)
	# The original folding hand bar ends at 184 mm in the socket.
	# Secure it to the dished back with a pair of riveted oak blocks.
	for side:float in S:
		var mount:=Vector3(side*92.,0.,203.)
		oval(mount,Vector3(44.,35.,39.),LEATHER34,SUEDE,9)
		_stud(mount-Z*35.,-Z,15.)
	for j in 12:
		var p:=_kite_point((j+.5)/12.,.944)
		_stud(p+Z*13.,Vector3(.001*p.x,.001*p.y,1.),10.)
	# The eight rays are low forged ribs. They carry the boss back to
	# the frame; the longest pair point to the asymmetric toe and crown.
	for j in 8:
		var t:=j/8.
		var a:=_kite_point(t,.267)+Z*32.
		var b:=_kite_point(t,.48)+Z*6.
		var c:=_kite_point(t,.87 if j%2==0 else .63)+Z*4.
		tube(a,b,c,15. if j%2==0 else 9.,2.,RIM34 if j%2==0 else WORN,METAL24,5,.63)

func _blade():
	_use("weapon")
	# Sharpened edges, two raised ridges and a recessed fuller. A long
	# profile taper ends at exactly the same tip as the gameplay trace.
	for side:float in S:
		var rows:=[Vector3(110,54,16),Vector3(155,54,16),Vector3(188,41,13),Vector3(270,39,11),
			Vector3(754,32,9),Vector3(907,25,7),Vector3(991,15,5),Vector3(1049,.1,.1)]
		for j in rows.size():
			var row:Vector3=rows[j]
			for k in 9:
				var u:float=[-1.,-.75,-.38,-.21,0.,.21,.38,.75,1.][k]
				var h:float=[0.,.54,1.,.54,.43,.54,1.,.54,0.][k]
				var nx:float=[-.8,-.42,-.15,.31,0.,-.31,.15,.42,.8][k]
				var p:=Vector3(row.y*u,row.x,row.z*h*side-1.8)
				var color34:Color=[Color.WHITE,LIP,Color("dae0e5"),SHADE34,BLUED,SHADE34,WORN,Color("c0c8cd"),Color.WHITE][k]
				_v(p,Vector3(nx,.019,side).normalized(),color34,METAL24,Vector2(u*.5+.5,float(j)/7.))
			if j:stitch(9,side>0.)
		# Down-swept quillons and a counterweight. The blade is separate
		# from the wrist, so the stow and parry tracks still affect it.
		for j in 8:
			var t:=float(j)/7.
			var p:=Vector3(side*(23.+173.*t),109.+63.*t*t-13.*t,0.)
			var width:=15.+16.*(1.-t)*(1.-t)+6.*smoothstep(.69,1.,t)
			for i in 9:
				var a:=TAU*i/8.
				var n:=Vector3(-.46*side*t*cos(a),cos(a),sin(a)).normalized()
				var col:=RIM34 if j in [1,6] else (WORN if i%2 else BLUED)
				_v(p+width*n,n,col,METAL24,Vector2(i/8.,t))
			if j:stitch(9,side>0.)
		_stud(Vector3(0,111,side*31.),Z*side,25.)
	lathe(Vector3.ZERO,[Vector4(61,24,24,0),Vector4(78,36,31,0),Vector4(102,56,35,0),Vector4(135,51,32,0),Vector4(164,31,15,0)],WORN,METAL24,12)
	lathe(Vector3.ZERO,[Vector4(-207,4,4,0),Vector4(-194,29,24,0),Vector4(-171,37,31,0),Vector4(-152,31,23,0),Vector4(-129,21,21,0)],SHADE34,METAL24,12)
	lathe(Vector3.ZERO,[Vector4(-181,35,30,0),Vector4(-175,39,33,0),Vector4(-168,38,33,0),Vector4(-163,34,30,0)],RIM34,METAL24,12)
