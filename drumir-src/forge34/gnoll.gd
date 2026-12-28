extends "res://sculpt24/person.gd"
## The ferryman's raider. All dimensions are local to the original sockets
## (mm). The head, jaw and both ears move separately under the same cowl.
## The outer harness is one shared skinned surface, including the buckler.
const FELL:=Color("805438")
const STREAK:=Color("c7a475")
const ROOT34:=Color("35282a")
const HIDE:=Color("77432b")
const WELT:=Color("ae7549")
const IRIS:=Color("ffa932")
const BITE:=Color("ffdfab")
const BLUED:=Color("535666")
const STEEL34:=Color("80838a")
const EDGE34:=Color("c2b59c")
const STAIN:=Color("433032")
const BAR:=Color("aa8252")
var distant:=PackedInt32Array()

func _save_form(first:int):
	distant.append_array(index.slice(first))

# In an attacking step, drive from the shield-side foot and lead with
# the sword foot. Use the existing leg solver, the actual ground under the
# paws and the authored pelvis, so weapon timing and range never change.
static func brace34(a,state:String):
	var pose:float=a._progress
	var weight:=0.
	if state=="attack":
		weight=smoothstep(.08,.49,pose)*(1.-smoothstep(.79,1.,pose))
	elif state=="hit" and a._rebound_time34>0.:
		weight=smoothstep(.0,.14,a._rebound_time34)
	if weight<.001:return
	var rig:Skeleton3D=a._rig
	# Roll the forearm with the whole shield. Rotating the wrist alone
	# would break the grip while exposing the buckler to the incoming blow.
	var elbow:=rig.find_bone("lowerarm.l")
	var upper:=rig.get_bone_global_pose(a._arm_l).basis
	var lower:=rig.get_bone_global_pose(elbow).basis
	a._set_orientation(a._arm_l,Basis(Y,-.34*weight)*upper)
	a._set_orientation(elbow,Basis(Y,-1.26*weight)*lower)
	var pelvis:=rig.get_bone_global_pose(a._hips)
	for i in 2:
		var leg:PackedInt32Array=a._legs[i]
		var plant:=Vector3(.48,.119,-.245) if i==0 else Vector3(-.405,.119,.245)
		if a.ground_height.is_valid():plant.y=a._ankle_floor(plant)
		var start:=rig.get_bone_global_pose(leg[2])
		var ankle:=start.origin.lerp(plant,weight)
		ankle.y+=(.03 if i==0 else .045)*sin(PI*weight)
		var hip:=pelvis*rig.get_bone_pose_position(leg[0])
		var radius:float=a._thigh+a._shin-.004
		var reach:=sqrt(maxf(.0,radius*radius-(hip.y-ankle.y)*(hip.y-ankle.y)))
		var step:=Vector2(ankle.x-hip.x,ankle.z-hip.z).limit_length(reach)
		ankle.x=hip.x+step.x
		ankle.z=hip.z+step.y
		var facing:=start.basis.get_rotation_quaternion().slerp(a._sole(0.,.77 if i==0 else -.34),weight)
		a._solve_leg(leg,pelvis,ankle,facing,1.)

# Tapered fur and straps. An arched middle section gives each lock a hard
# light edge with a dark root without requiring cutout texture overdraw.
func _lock(a:Vector3,b:Vector3,c:Vector3,width:float,base:Color,tip:Color):
	var count:=5 if fine else 3
	var spine:=a.direction_to(b)
	var across:=spine.cross(Z if absf(spine.z)<.77 else Y).normalized()
	for i in count+1:
		var t:=float(i)/count
		var at:=a.lerp(b,t).lerp(b.lerp(c,t),t)
		spine=(b-a).lerp(c-b,t).normalized()
		across=across.slide(spine).normalized()
		var side:=across.cross(spine)
		var r:=width*(1.-.985*t*t)
		for j in 6:
			var angle:=TAU*j/5.
			var n:=(across*cos(angle)+side*sin(angle)*1.8+spine*t*.25).normalized()
			var p:=at+r*(across*cos(angle)+side*.56*sin(angle))
			_v(p,n,base.lerp(tip,t).darkened(.082*(j%2)),HAIR,Vector2(j*.2,t))
		if i:stitch(6,false)

func _ear34(s:float):
	_use("EarRight28" if s<0 else "EarLeft28")
	var cols:=14 if fine else 9
	var rings:=7 if fine else 5
	for i in rings+1:
		var t:=float(i)/rings
		var w:=(54.+55.*sin(PI*t))*(1.-.966*t*t)
		for j in cols+1:
			var u:=float(j)/cols
			var x:=sin(u*TAU)
			var z:=cos(u*TAU)
			var cup:=pow(maxf(z,0.),3.)
			var p:=Vector3(s*(9.+128.*t)+w*x,-35.+226.*t-s*w*x*.54,33.-108.*t*t+w*(z*.61-.74*cup))
			var n:=Vector3(x*(1.-cup*3.2),.25,z).normalized()
			var col:=STREAK.lerp(Color("843f33"),smoothstep(.05,.58,cup)).lerp(ROOT34,smoothstep(.60,.97,t))
			_v(p,n,col,HAIR,Vector2(u,t))
		if i:stitch(cols+1)
	_lock(Vector3(s*57,36,26),Vector3(s*126,74,39),Vector3(s*130,125,-45),21.,FELL,STREAK)
	if s<0.:
		oval(Vector3(-104,42,9),Vector3(20,18,23),BAR,METAL24,8)
		tube(Vector3(-104,45,22),Vector3(-105,16,41),Vector3(-127,-14,35),11.,4.,BITE,SKIN,4)

func _snout34():
	_use("head")
	var first:=index.size()
	lathe(Vector3.ZERO,[Vector4(-45,36,61,62),Vector4(-13,115,120,81),Vector4(58,150,148,71),Vector4(120,172,154,71),Vector4(166,167,156,56),Vector4(238,151,139,32),Vector4(280,107,118,18),Vector4(304,1,1,13)],FELL,HAIR,21)
	lathe(Vector3.ZERO,[Vector4(43,49,57,289),Vector4(54,85,108,283),Vector4(80,95,119,283),Vector4(121,72,107,266),Vector4(169,57,87,219),Vector4(205,29,31,196)],Color("56382d"),HAIR,15)
	oval(Vector3(0,100,389),Vector3(60,39,45),Color("20191c"),SKIN,13)
	oval(Vector3(0,40,276),Vector3(83,25,115),Color("2b1217"),SKIN,11)
	for s:float in S:
		oval(Vector3(70*s,82,319),Vector3(41,33,67),STREAK,HAIR,10,s*.18)
		oval(Vector3(32*s,108,422),Vector3(16,11,8),Color("100c11"),SKIN,7,s*.35)
		var eye:=Vector3(77*s,158,211)
		oval(eye,Vector3(61,43,35),Color("322124"),HAIR,12,s*.33)
		oval(eye+Z*32,Vector3(29,16,15),IRIS,EYE,11,s*.25)
		oval(eye+Z*43-X*s*3,Vector3(8,14,6),Color("1e1011"),EYE,8)
		oval(eye+Z*48-X*s*10+Y*7,Vector3.ONE*4,BITE,EYE,6)
		tube(Vector3(28*s,166,245),Vector3(107*s,227,242),Vector3(153*s,177,132),17.,25.,ROOT34,HAIR,6)
		tube(Vector3(48*s,140,233),Vector3(107*s,121,234),Vector3(141*s,162,139),6.,15.,STREAK,HAIR,5)
		tube(Vector3(72*s,65,334),Vector3(82*s,8,361),Vector3(83*s,-31,325),17.,1.,BITE,SKIN,6)
		for j in 4:
			var cheek_root:=Vector3(s*(111+6*j),151.-j*35,152)
			_lock(cheek_root,cheek_root+Vector3(105*s,-5,59),cheek_root+Vector3(s*(161-j*20),-64-j*13,-111),48.,FELL,STREAK if j%2==1 else Color("a87853"))
		_ear34(s)
		_use("head")
	# Leather-lined nasal helm, rising between ears. Fluting catches light
	# above the brow. The sloping bridge keeps both eyes uncovered.
	lathe(Vector3.ZERO,[Vector4(172,165,147,40),Vector4(212,177,187,47),Vector4(248,165,169,43),Vector4(298,129,137,31),Vector4(331,85,103,18),Vector4(348,32,65,14),Vector4(350,1,1,11)],STEEL34,METAL24,22)
	for s:float in S:
		tube(Vector3(s*10,179,257),Vector3(s*91,230,256),Vector3(s*168,206,98),13.,22.,EDGE34,METAL24,8)
		tube(Vector3(s*10,186,259),Vector3(s*106,310,198),Vector3(s*52,331,-26),11.,9.,BAR,METAL24,7)
	tube(Vector3(0,123,336),Vector3(0,195,243),Vector3(0,291,180),18.,28.,STEEL34,METAL24,8)
	oval(Vector3(0,209,259),Vector3(16,17,13),BAR,METAL24,8)
	for j in 5:
		var p:=Vector3(7*sin(float(j)),319.-j*j*8.,74.-44.*j)
		_lock(p,p+Vector3(24.*sin(4.*j),107.,-110),p+Vector3(14.*cos(2.*j),25.-31.*j,-215),62.,ROOT34,Color("604536"))
	_use("Jaw28")
	oval(Vector3(0,-26,129),Vector3(84,38,121),FELL,HAIR,13)
	oval(Vector3(0,0,139),Vector3(74,19,115),Color("361922"),SKIN,10)
	oval(Vector3(0,9,170),Vector3(53,12,78),Color("984f48"),SKIN,9)
	for s:float in S:
		tube(Vector3(s*52,-21,225),Vector3(s*64,12,246),Vector3(s*68,38,237),11.,1.,BITE,SKIN,5)
	_save_form(first)
	if not fine:return
	for s:float in S:
		_use("Jaw28")
		for j in 3:
			var tooth:=Vector3(s*(12+j*14),10,241-j*3)
			tube(tooth,tooth+Y*12+Z*2,tooth+Y*20-Z*2,9.,2.,BITE,SKIN,3)
		_use("head")
		for j in 4:
			var fang:=Vector3(s*(9+j*14),53,376-j*4)
			tube(fang,fang-Y*16,fang-Y*24,9.,1.,BITE,SKIN,3)
			var tuft:=Vector3(s*(89+j*3),90-j*8,348.-j*15)
			_lock(tuft,tuft+Vector3(s*44,6,5),tuft+Vector3(s*(127-8*j),-3.-11*j,-37),2.,BITE,BITE)
		for j in 3:
			var ribbon:=Vector3(s*(139-j*17),137.-23.*j,162)
			_lock(ribbon,ribbon+Vector3(50*s,-13,61),ribbon+Vector3(127*s,-76-7*j,-44),18.,FELL,BITE)

# A convex shield with a hand-side grip, wrapped rim and hammered boss.
# In handslot.l, local X runs upwards when the guard is raised.
func _buckler34():
	_use("handslot.l")
	var first:=index.size()
	var n:=32 if fine else 22
	var h:=Vector3(0,0,112)
	strap(-Y*113,Y*113,22.,HIDE,SUEDE)
	for s:float in S:
		strap(Y*s*101-Z*8,Y*s*101+Z*107,16.,BLUED,METAL24)
	for k in 6:
		var r:float=[.005,.29,.60,.82,.98,1.][k]
		for i in n+1:
			var u:=float(i)/n
			var spoke:=Vector3(380*cos(u*TAU),310*sin(u*TAU),0.)
			var p:=h+spoke*r+Z*(68.-82.*r*r)
			var axis:=(spoke.normalized()*.55*r+Z).normalized()
			var leather:=HIDE.lerp(STAIN,.28+.09*sin(u*TAU*9.)+.18*r)
			_v(p,axis,leather,SUEDE,Vector2(u,r))
		if k:stitch(n+1,false)
	for k in 6:
		var r:float=[.84,.98,1.019,1.034,1.017,.946][k]
		var z:float=[19.,8.,-4.,-25.,-42.,-44.][k]
		var tint:Color=[STAIN,STEEL34,EDGE34,STEEL34,BLUED,HIDE][k]
		for i in n+1:
			var u:=float(i)/n
			var spoke:=Vector3(380*cos(u*TAU),310*sin(u*TAU),0.)
			var p:=h+spoke*r+Z*z
			var normal34:=Vector3(sin(PI*k*.2),0,cos(PI*k*.2))
			var axis:=spoke.normalized()*normal34.x+Z*normal34.z
			_v(p,axis,tint,METAL24,Vector2(u,float(k)/5.))
		if k:stitch(n+1,false)
	oval(h+Z*61,Vector3(155,144,44),BAR,METAL24,13)
	oval(h+Z*75,Vector3(132,119,74),STEEL34,METAL24,15)
	_save_form(first)
	for i in (12 if fine else 8):
		var v:=TAU*i/(12. if fine else 8.)
		var a:=Vector3(380.*cos(v),310.*sin(v),0)
		oval(h+a*.923+Z*16,Vector3(12,12,9),BAR,METAL24,6)
		if i%3==0:
			tube(h+a*.344+Z*62,h+a*.65+Z*51,h+a*.87+Z*17,17.,10.,BLUED,METAL24,5,.52)
			oval(h+a*.64+Z*50,Vector3(11,11,9),EDGE34,METAL24,6)
	if fine:
		for i in 12:
			var v:=TAU*i/12.+.21
			var a:=Vector3(380*cos(v),310*sin(v),0)
			var width:=Vector3(-a.y,a.x,0)
			tube(h+a*.45+Z*52,h+a*.72+Z*36+width*.17,h+a*.80+Z*18+width*.32,6.,2.,WELT,SUEDE,5)

# A sloping collar and overlapping curved pieces of iron. The lateral
# edge is cut shorter on the sword side to clear the swing.
func _mantle34(s:float):
	_use("chest")
	var first:=index.size()
	var cuts:=15 if fine else 11
	for strip in 2:
		for j in 6:
			var v:float=[0.,.25,.65,.86,.96,1.][j]
			var t:=float(strip)*.46+v*.54
			var steel:Color=[BLUED,STEEL34,STEEL34,STEEL34,EDGE34,HIDE][j]
			for k in cuts+1:
				var u:=float(k)/cuts
				var angle:=(u-.5)*3.99
				var w:=cos(angle)
				var f:=sin(angle)
				var rad:=sin(PI*v)*14.+sin(PI*t)*29.-t*t*26.-(12. if j==5 else 0.)
				var rim:=Vector3(s*(139.+318.*t-46.*f*f*t),101.+(186.+rad)*w-164.*t*t-21.*t*float(s<0.),16.+(213.+rad)*f)
				var axis:=Vector3(s*(.15+1.1*t*t+.35*(v-.4)),w,f)
				_v(rim,axis.normalized(),steel,METAL24,Vector2(u,v))
			if j:stitch(cuts+1,s>0.)
	for i in (5 if fine else 3):
		var u:=i/(4. if fine else 2.)
		var p:=Vector3(392*s,79,159.-312.*u)
		_lock(p,p+Vector3(81*s,-22,32),p+Vector3((94.-11.*i)*s,-138.+18.*sin(3.*i),14),50.,ROOT34,FELL if i%2 else STREAK)
	for i in (5 if fine else 3):
		var p:=Vector3(s*(12+39*i),153,-129)
		_lock(p,p+Vector3(78*s,114,-86),p+Vector3(s*(77+14*i),-104-54*i,-161),78.,STREAK,ROOT34)
	_save_form(first)
	if fine:
		for i in 4:
			var p:=Vector3(s*(17+51*i),161,-120)
			_lock(p,p+Vector3(58*s,116,-116),p+Vector3(s*(67+19*i),-114-42*i,-195),43.,ROOT34,Color("d2ac79"))
	for j in (5 if fine else 3):
		var a:=-1.3+j*(.65 if fine else 1.3)
		var d:=sin(a)
		oval(Vector3(s*(409-38*d*d),-18+187.*cos(a),16.+214.*d),Vector3(15,13,13),BAR,METAL24,6)

func _torso34():
	_use("chest")
	var first:=index.size()
	lathe(Vector3.ZERO,[Vector4(-243,180,151,0),Vector4(-143,228,164,0),Vector4(-50,264,187,5),Vector4(47,276,193,12),Vector4(130,241,162,4),Vector4(184,147,121,0),Vector4(269,106,93,4)],HIDE,SUEDE,20)
	lathe(Vector3.ZERO,[Vector4(-146,216,172,0),Vector4(-111,247,187,0),Vector4(-20,279,203,10),Vector4(22,281,205,9),Vector4(29,260,190,0)],BLUED,METAL24,17)
	lathe(Vector3.ZERO,[Vector4(62,246,197,0),Vector4(103,245,191,2),Vector4(166,208,161,9),Vector4(201,122,118,16)],Color("503431"),WEAVE,18)
	for s:float in S:
		tube(Vector3(176*s,157,131),Vector3(149*s,121,256),Vector3(0,34,221),59.,39.,STAIN,WEAVE,7,.71)
		tube(Vector3(174*s,127,173),Vector3(135*s,56,280),Vector3(0,18,239),8.,6.,BAR,METAL24,6)
		for j in 3:
			var p:=Vector3(s*(41+48*j),27.+25.*j,232.-j*7.)
			tube(p,p+Vector3(10*s,-73,13),p+Vector3(1*s,-106.+12.*j,-9),17.,2.,STREAK.lerp(BITE,.65),SKIN,4)
			oval(p,Vector3(19,18,19),BAR,METAL24,6)
	tube(Vector3(-208,17,129),Vector3(-96,-156,352),Vector3(196,-201,100),38.,36.,HIDE,SUEDE,10,.45)
	oval(Vector3(-32,-116,204),Vector3(38,43,26),BAR,METAL24,9)
	_use("spine")
	lathe(Vector3.ZERO,[Vector4(-82,214,173,0),Vector4(-46,243,184,0),Vector4(54,225,191,0),Vector4(67,220,173,0)],HIDE,SUEDE,18)
	oval(Vector3(0,14,193),Vector3(66,55,25),BAR,METAL24,10)
	oval(Vector3(0,14,211),Vector3(45,35,12),STAIN,SUEDE,9)
	_save_form(first)
	if fine:
		for i in 9:
			var a:=-1.35+i*.3375
			if i!=4:oval(Vector3(237*sin(a),14,186*cos(a)),Vector3(10,10,10),BAR,METAL24,6)
		_use("chest")
		for s:float in S:
			tube(Vector3(177*s,134,165),Vector3(144*s,78,269),Vector3(0,17,228),13.,10.,HIDE,SUEDE,9)
			strap(Vector3(s*42,26,240),Vector3(s*142,80,219),8.,BAR,METAL24)
			for j in 3:
				var p:=Vector3(s*(37+44*j),-140.+(1.-j)*7.,169.-j*8.)
				oval(p,Vector3(8,10,14),BAR,METAL24,6)

func _limbs34(s:float):
	var side:=".l" if s>0 else ".r"
	var first:=index.size()
	_use("lowerarm"+side)
	lathe(Vector3.ZERO,[Vector4(-14,75,70,2),Vector4(16,93,89,0),Vector4(117,93,89,0),Vector4(211,76,75,1),Vector4(241,69,68,2)],STEEL34,METAL24,13)
	_use("handslot"+side)
	oval(Vector3(-9*s,0,8),Vector3(61,63,59),STAIN,SUEDE,10)
	_use("upperleg"+side)
	lathe(Vector3(19*s,0,0),[Vector4(24,96,110,0),Vector4(92,125,159,0),Vector4(228,118,137,0),Vector4(262,105,119,0)],HIDE,SUEDE,14)
	_use("lowerleg"+side)
	lathe(Vector3.ZERO,[Vector4(29,89,85,-8),Vector4(75,108,114,-4),Vector4(122,103,116,2),Vector4(306,86,99,0),Vector4(384,78,83,2),Vector4(394,69,78,2)],BLUED,METAL24,14)
	oval(Vector3(0,-4,-105),Vector3(99,103,71),STEEL34,METAL24,10)
	_save_form(first)
	for h in [96,356]:
		var r:=115. if h==96 else 90.
		lathe(Vector3(0,h,0),[Vector4(-17,r-6,r-5,0),Vector4(-13,r,r,0),Vector4(11,r,r+1,0),Vector4(16,r-4,r-3,0)],WELT,SUEDE,12)
	tube(Vector3(0,106,-117),Vector3(0,260,-111),Vector3(0,356,-89),8.,5.,EDGE34,METAL24,4)
	_use("lowerarm"+side)
	for h in [54,199]:
		var r:=102. if h==54 else 88.
		lathe(Vector3(0,h,0),[Vector4(-18,r-4,r-6,0),Vector4(-11,r,r,0),Vector4(12,r,r,0),Vector4(18,r-4,r-6,0)],WELT,SUEDE,11)
	_use("handslot"+side)
	for i in 4:
		var p:=Vector3(8*s,42.-i*28,59)
		tube(p-X*s*37,p+Vector3(58*s,3,9),p+Vector3(47*s,1,-36),17.,15.,STAIN,SUEDE,4)
		oval(p+X*s*19,Vector3(22,14,13),STEEL34,METAL24,6)
	tube(Vector3(-50*s,44,7),Vector3(-66*s,44,-61),Vector3(13*s,27,-47),24.,17.,HIDE,SUEDE,6)
	if not fine:return
	# Laced cuff. The toes are still free to roll past it at toe-off.
	_use("lowerleg"+side)
	lathe(Vector3(0,387,0),[Vector4(-26,87,85,0),Vector4(-8,99,96,0),Vector4(9,95,92,0),Vector4(53,82,81,0),Vector4(63,81,80,0)],HIDE,SUEDE,13)
	for i in 2:
		var p:=Vector3(73*s,392+22*i,-40)
		tube(p,p+Vector3(-56*s,2,-90),p+Vector3(-127*s,2,-29),6.,4.,WELT,SUEDE,5)
	# Taper the upper arm into a padded elbow rather than expose the
	# original rigid seam between the shoulder and forearm.
	_use("upperarm"+side)
	lathe(Vector3.ZERO,[Vector4(90,105,109,0),Vector4(137,131,127,0),Vector4(188,130,127,0),Vector4(232,112,106,0),Vector4(269,84,89,0),Vector4(307,66,71,0)],FELL,HAIR,13)
	lathe(Vector3(0,221,0),[Vector4(-14,121,120,0),Vector4(-8,125,124,0),Vector4(21,113,114,0),Vector4(29,107,108,0)],WELT,SUEDE,12)
	oval(Vector3(0,303,27),Vector3(86,96,89),BLUED,METAL24,10)
	_use("upperleg"+side)
	for i in 2:
		var p:=Vector3(42*s,26+112*i,-7)
		lathe(p,[Vector4(0,101,151,0),Vector4(22,116,166,0),Vector4(109,111,151,0),Vector4(119,114,158,0),Vector4(126,109,149,0)],STEEL34 if not i else BLUED,METAL24,13)
	_use("lowerleg"+side)
	oval(Vector3(0,-4,-172),Vector3(13,18,11),BAR,METAL24,8)

func _forge34():
	_snout34()
	_torso34()
	for s:float in S:
		_mantle34(s)
		_limbs34(s)
	_buckler34()
