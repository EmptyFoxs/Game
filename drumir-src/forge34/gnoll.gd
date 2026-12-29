extends "res://sculpt24/person.gd"
## The ferryman's raider. All dimensions are local to the original sockets
## (mm). The head, jaw and both ears move separately under the same cowl.
## The outer harness is one shared skinned surface, including the buckler.
const FELL:=Color("b38c73")
const STREAK:=Color("d4c6b5")
const ROOT34:=Color("513f39")
const HIDE:=Color("865543")
const WELT:=Color("ab815e")
const IRIS:=Color("ffa932")
const BITE:=Color("ded0bb")
const BLUED:=Color("5d626c")
const STEEL34:=Color("939da6")
const EDGE34:=Color("c4b8a7")
const STAIN:=Color("614544")
const BAR:=Color("c8a26e")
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

# The bridge pack shares the same facial skeleton and combat sockets.
# Colours and distinct outlines live on the skinned mesh, never on the actor.
var scout34:=false
var guide34:=false
var pelt:=FELL
var bib:=STREAK
var crest:=ROOT34
var iron34:=STEEL34
var sash:=Color("86453b")

# Tufts have a longitudinal ridge and curved sides. Their swept tips share
# the fur's surface normal rather than lighting the underside like paper.
func _tuft(a:Vector3,b:Vector3,c:Vector3,axis:Vector3,r:float,shade:Color,tip:Color):
	var across:=(c-a).cross(axis).normalized()
	for i in 3:
		var t:=float(i)*.5
		var center:=a.lerp(b,t).lerp(b.lerp(c,t),t)
		for j in 3:
			var u:=float(j-1)
			var w:=r*(1.-.98*t*t)
			_v(center+w*(across*u+axis*(1.-absf(u))*.47),(axis+across*u*.49).normalized(),shade.lerp(tip,t).darkened(absf(u)*.18),HAIR,Vector2(u*.5+.5,t))
		if i:stitch(3)

func _ear34(s:float):
	_use("EarRight28" if s<0 else "EarLeft28")
	var cols:=16 if fine else 10
	var rings:=9 if fine else 6
	var length:=160. if scout34 else (142. if seed24==0 else 129.)
	for i in rings+1:
		var t:=float(i)/rings
		var w:=(38.+31.*sin(PI*t))*(1.-.92*t*t)
		for j in cols+1:
			var u:=float(j)/cols
			var x:=sin(u*TAU)
			var z:=cos(u*TAU)
			var cup:=pow(maxf(z,0.),3.)
			var p:=Vector3(s*(1.+113.*t)+w*x,-40.+length*t-s*w*x*.57,29.-98.*t*t+w*(z*.75-.92*cup))
			var n:=Vector3(x*(1.-cup*2.9),.25,z).normalized()
			var col:=pelt.lerp(bib,.49).lerp(Color("936661"),smoothstep(.05,.53,cup)).lerp(crest,smoothstep(.5,.95,t))
			_v(p,n,col,HAIR,Vector2(u,t))
		if i:stitch(cols+1)
	tube(Vector3(s*5,-14,44),Vector3(s*59,14,20),Vector3(s*111,length*.58,-33),12.,2.,bib,HAIR,5)
	if s<0.:
		tube(Vector3(-95,-9,24),Vector3(-158,-64,-19),Vector3(-92,22,-28),8.,7.,BAR,METAL24,7)
		oval(Vector3(-117,-23,3),Vector3(13,14,12),BAR,METAL24,7)

func _snout34():
	_use("head")
	var first:=index.size()
	# A continuous brow and forehead taper into the bridge of the nose.
	lathe(Vector3.ZERO,[Vector4(-56,35,52,65),Vector4(-7,98,115,72),Vector4(68,137,140,61),Vector4(114,151,149,68),Vector4(168,149,155,52),Vector4(229,142,136,29),Vector4(270,104,113,15),Vector4(301,1,1,14)],pelt,HAIR,21)
	lathe(Vector3.ZERO,[Vector4(47,48,61,285),Vector4(56,76,104,273),Vector4(87,78,113,268),Vector4(120,65,98,250),Vector4(174,49,79,202),Vector4(210,32,40,174)],pelt.lerp(crest,.43),HAIR,16)
	lathe(Vector3(0,0,363),[Vector4(76,13,29,5),Vector4(91,46,45,4),Vector4(108,55,48,0),Vector4(128,41,35,-1),Vector4(134,8,14,-7)],Color("2b2225"),SKIN,13)
	oval(Vector3(0,42,266),Vector3(76,23,107),Color("2b1217"),SKIN,11)
	for s:float in S:
		oval(Vector3(52*s,86,304),Vector3(34,33,69),bib.lerp(pelt,.34),HAIR,13,s*.18)
		oval(Vector3(31*s,108,400),Vector3(13,9,7),Color("110d11"),SKIN,7,s*.35)
		var eye:=Vector3(70*s,153,193)
		oval(eye,Vector3(56,34,32),crest,HAIR,11,s*.35)
		oval(eye+Z*29,Vector3(22,11,13),IRIS,EYE,11,s*.33)
		oval(eye+Z*40-X*s*4,Vector3(6,11,5),Color("180e12"),EYE,8)
		oval(eye+Z*44-X*s*7+Y*5,Vector3.ONE*4,BITE,EYE,6)
		tube(Vector3(29*s,157,229),Vector3(96*s,207,235),Vector3(137*s,173,131),14.,22.,pelt,HAIR,6)
		tube(Vector3(46*s,136,219),Vector3(108*s,111,210),Vector3(138*s,145,136),6.,15.,bib,HAIR,5)
		tube(Vector3(67*s,64,331),Vector3(76*s,20,344),Vector3(72*s,-12,318),11.,1.,BITE,SKIN,5)
		for j in 4:
			var start:=Vector3(s*(108+4*j),153.-j*35,147)
			_lock(start,start+Vector3(78*s,-16,39),start+Vector3(s*(103-j*13),-66-j*16,-92),39.,pelt,bib if j%2 else pelt.lerp(bib,.5))
		_ear34(s)
		_use("head")
	if not scout34 and seed24!=1:
		# Articulated nasal. Dark fluted crown, high brass spine and brow.
		lathe(Vector3.ZERO,[Vector4(179,154,148,41),Vector4(216,165,185,38),Vector4(253,152,172,33),Vector4(298,114,125,28),Vector4(341,76,86,17),Vector4(386,14,24,12),Vector4(393,2,2,10)],iron34,METAL24,22)
		for s:float in S:
			tube(Vector3(s*9,173,252),Vector3(s*87,231,240),Vector3(s*160,198,77),11.,16.,EDGE34,METAL24,7)
			tube(Vector3(s*8,182,246),Vector3(s*82,296,191),Vector3(s*3,392,9),9.,5.,BAR,METAL24,7)
			tube(Vector3(s*156,205,57),Vector3(s*146,306,76),Vector3(s*5,391,11),8.,4.,BLUED,METAL24,6)
		tube(Vector3(0,122,323),Vector3(0,179,244),Vector3(0,298,139),13.,17.,iron34,METAL24,8)
		oval(Vector3(0,193,245),Vector3(14,14,12),BAR,METAL24,8)
	else:
		for j in 7:
			var p:=Vector3(9*sin(float(j)),248.-j*j*3.,125.-38.*j)
			if fine:
				for direction:float in S:
					var start:=p+X*direction*16
					_tuft(start,start+Vector3(direction*46,169.,-103),start+Vector3(direction*(29+3*j),106.-18.*j,-175),X*direction,24.,crest,pelt)
			_lock(p,p+Vector3(22.*sin(4.*j),165.,-103),p+Vector3(12.*cos(2.*j),84.-18.*j,-217),57.,crest,pelt)
		for s:float in S:
			tube(Vector3(0,189,245),Vector3(88*s,242,235),Vector3(141*s,218,62),12.,23.,sash,WEAVE,8)
			tube(Vector3(0,181,252),Vector3(92*s,218,242),Vector3(146*s,200,82),6.,4.,BAR,METAL24,6)
		oval(Vector3(0,196,251),Vector3(19,25,10),BAR,METAL24,9)
	_use("Jaw28")
	oval(Vector3(0,-25,118),Vector3(75,34,121),bib.lerp(pelt,.35),HAIR,15)
	oval(Vector3(0,-6,134),Vector3(70,21,111),Color("401a22"),SKIN,10)
	oval(Vector3(0,11,156),Vector3(49,12,77),Color("984f48"),SKIN,9)
	for s:float in S:
		tube(Vector3(s*48,-13,215),Vector3(s*61,11,232),Vector3(s*62,31,225),8.,1.,BITE,SKIN,5)
	_save_form(first)
	if not fine:return
	for s:float in S:
		_use("Jaw28")
		for j in 3:
			var tooth:=Vector3(s*(10+j*14),11,232-j*3)
			tube(tooth,tooth+Y*10+Z*2,tooth+Y*(11+2*j)-Z*2,6.,1.,BITE,SKIN,3)
		_use("head")
		for j in 3:
			var fang:=Vector3(s*(7+j*13),54,367-j*j*2)
			tube(fang,fang-Y*10,fang-Y*(16+4*j)-Z*3,6.,1.,BITE,SKIN,3)
		for j in 4:
			var tuft:=Vector3(s*(81+j*3),88-j*6,341.-j*13)
			_lock(tuft,tuft+Vector3(s*36,5,8),tuft+Vector3(s*(83-7*j),-3.-7*j,-28),1.3,BITE,BITE)
		tube(Vector3(39*s,151,239),Vector3(86*s,176,249),Vector3(121*s,166,184),4.,10.,crest,HAIR,6)
		for j in 28:
			var ribbon:=Vector3(s*(131-14*(j%3)),161.-5.*j,154.+9.*(j%4))
			var end:=Vector3(s*(52+4*(j%5)),-51.-34.*sin(12.*j),-61.+13.*(j%5))
			_tuft(ribbon,ribbon+Vector3(s*73,-17,42),ribbon+end,(X*s+Z).normalized(),13.+2.*(j%5),pelt,bib.lerp(pelt,float(j%4)*.18))
# A convex hide-faced shield. A small round buckler, tear and clipped kite
# are held at the identical hand pivot; no contact or hurt area is changed.
func _spoke34(a:float)->Vector3:
	var u:=cos(a)
	var v:=sin(a)
	if seed24==1:return Vector3(312*u,271*v*(1.+.32*u),0)
	if seed24==2:return Vector3(324*u,minf(263.,absf(v)*309.)*signf(v)*(1.+.16*u),0)
	return Vector3(311*u,270*v,0)

func _buckler34():
	_use("handslot.l")
	var first:=index.size()
	var n:=32 if fine else 20
	var h:=Vector3(-13,0,106)
	strap(-Y*99,Y*99,21.,HIDE,SUEDE)
	for s:float in S:
		strap(Y*s*92-Z*8,Y*s*92+Z*119,15.,BLUED,METAL24)
	for k in 7:
		var r:float=[.005,.29,.43,.52,.71,.87,.98][k]
		for i in n+1:
			var u:=float(i)/n
			var spoke:=_spoke34(u*TAU)
			var p:=h+spoke*r+Z*(56.-64.*r*r)
			var axis:=(spoke.normalized()*.5*r+Z).normalized()
			var leather:=sash.lerp(HIDE,.17+.12*sin(u*TAU*8.)+.35*r)
			if k==3:leather=leather.lerp(BAR,.46)
			_v(p,axis,leather,SUEDE,Vector2(u,r))
		if k:stitch(n+1,false)
	for k in 7:
		var r:float=[.84,.92,.988,1.027,1.014,.956,.002][k]
		var z:float=[15.,13.,6.,-13.,-31.,-35.,-8.][k]
		var tint:Color=[STAIN,BAR,EDGE34,iron34,BLUED,HIDE,STAIN][k]
		for i in n+1:
			var u:=float(i)/n
			var spoke:=_spoke34(u*TAU)
			var p:=h+spoke*r+Z*z
			var axis:=spoke.normalized()*sin(PI*k/6.)+Z*cos(PI*k/6.)
			_v(p,axis,tint,METAL24,Vector2(u,float(k)/6.))
		if k:stitch(n+1,false)
	oval(h+Z*50,Vector3(106,103,31),BAR,METAL24,12)
	oval(h+Z*63,Vector3(85,84,63),iron34,METAL24,13)
	_save_form(first)
	for i in (12 if fine else 6):
		var v:=TAU*i/(12. if fine else 6.)
		var a:=_spoke34(v)
		oval(h+a*.923+Z*15,Vector3(10,10,8),BAR,METAL24,6)
	if fine:
		var count:=[4,3,6]
		for i in count[seed24]:
			var v:float=TAU*i/count[seed24]
			var a:=_spoke34(v)
			var tangent:=Vector3(-a.y,a.x,0)
			for s:float in S:
				tube(h+a*.21+Z*61+tangent*.19*s,h+a*.53+Z*53+tangent*.15*s,h+a*.81+Z*15,13.,5.,BAR,METAL24,6)
			tube(h+a*.27+Z*66,h+a*.61+Z*42,h+a*.72+Z*28,21.,2.,iron34,METAL24,4)
		oval(h+Z*119,Vector3(27,23,13),BAR,METAL24,8)

func _mantle34(s:float):
	_use("chest")
	var first:=index.size()
	var cuts:=15 if fine else 9
	var strips:=2 if scout34 else 3
	for strip in strips:
		for j in 6:
			var v:float=[0.,.23,.64,.86,.97,1.][j]
			var t:=(float(strip)+v*1.13)/(strips+.13)
			var steel:Color=[BLUED,iron34,iron34,iron34.lerp(BAR,.36),EDGE34,HIDE][j]
			if scout34:steel=[STAIN,HIDE,HIDE,HIDE,WELT,STAIN][j]
			for k in cuts+1:
				var u:=float(k)/cuts
				var angle:=(u-.5)*4.42
				var w:=cos(angle)
				var f:=sin(angle)
				var rad:=sin(PI*v)*9.+sin(PI*t)*19.-t*t*19.-(8. if j==5 else 0.)
				var rim:=Vector3(s*(128.+288.*t-24.*f*f*t),91.+(145.+rad)*w-148.*t*t-17.*t*float(s<0.),8.+(165.+rad)*f)
				var axis:=Vector3(s*(.15+1.03*t*t+.51*(v-.4)),w,f)
				var shade:=steel.darkened(.083*(1.-w)+.057*cos(u*TAU*7.)+.09*float(strip%2))
				_v(rim,axis.normalized(),shade,SUEDE if scout34 else METAL24,Vector2(u,v))
			if j:stitch(cuts+1,s>0.)
	for i in (5 if fine else 3):
		var p:=Vector3(s*(10+29*i),160,-122)
		_lock(p,p+Vector3(66*s,123,-93),p+Vector3(s*(78+14*i),-118-23*i+41.*sin(82.*i),-168),72.,crest,pelt)
	_save_form(first)
	if not fine:return
	for i in 14:
		var p:=Vector3(s*(9+15*i),153,-112)
		_tuft(p,p+Vector3(72*s,131,-153),p+Vector3(s*(60+8*i),-118-13*i+66.*sin(47.*i),-167),-Z,37.+8.*(i%3),crest,bib if i%4==1 else pelt)
	for j in 5:
		var a:=-1.33+j*.665
		var d:=sin(a)
		var t:=.878
		var p:=Vector3(s*(128.+288.*t-24.*d*d*t),91.+143.*cos(a)-148.*t*t-17.*t*float(s<0.),8.+163.*d)
		oval(p,Vector3(11,10,11),BAR,METAL24,6)
	# A tooled band on the outside plate below the rivets.
	for i in 11:
		var angle:=-1.72+.31*i
		var tangent:=Vector3(0,-sin(angle),cos(angle))
		var radial:=Vector3(0,cos(angle),sin(angle))
		var t:=.825
		var p:=Vector3(s*(128.+288.*t-24.*sin(angle)*sin(angle)*t),91.-148.*t*t-17.*t*float(s<0.),8.)+radial*150.
		var line:=X*s*9.-radial*10.
		tube(p+tangent*17-line,p+line*2.,p-tangent*17-line,4.5,3.,BAR,METAL24,3)

func _torso34():
	_use("chest")
	var first:=index.size()
	lathe(Vector3.ZERO,[Vector4(-243,180,151,0),Vector4(-143,228,164,0),Vector4(-50,264,187,5),Vector4(47,276,193,12),Vector4(130,241,162,4),Vector4(184,147,121,0),Vector4(287,106,94,26)],HIDE,SUEDE,20)
	lathe(Vector3.ZERO,[Vector4(-146,216,172,0),Vector4(-111,247,187,0),Vector4(-20,279,203,10),Vector4(22,281,205,9),Vector4(29,260,190,0)],BLUED,METAL24,17)
	lathe(Vector3.ZERO,[Vector4(62,246,197,0),Vector4(103,245,191,2),Vector4(166,208,161,9),Vector4(201,122,118,16)],sash,WEAVE,18)
	for s:float in S:
		tube(Vector3(176*s,157,131),Vector3(149*s,121,256),Vector3(0,34,221),48.,37.,sash,WEAVE,7,.71)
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
		# The folded edge and torn ivory beads hide the joint at the collar.
		_use("chest")
		for s:float in S:
			tube(Vector3(179*s,123,177),Vector3(142*s,70,302),Vector3(0,11,257),7.,6.,BAR,METAL24,9)
			tube(Vector3(175*s,163,159),Vector3(153*s,105,294),Vector3(0,35,258),11.,9.,sash.lightened(.12),WEAVE,9)
		oval(Vector3(0,23,254),Vector3(36,39,18),BAR,METAL24,11)
		oval(Vector3(0,24,270),Vector3(22,26,10),iron34,METAL24,10)
		_use("spine")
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
	_use("upperarm"+side)
	lathe(Vector3.ZERO,[Vector4(-34,67,81,0),Vector4(36,119,111,0),Vector4(124,112,119,0),Vector4(162,115,118,2),Vector4(210,107,93,9),Vector4(261,81,82,11),Vector4(316,73,69,3)],pelt,HAIR,13)
	oval(Vector3(0,305,9),Vector3(88,91,84),BLUED,METAL24,10)
	_use("lowerarm"+side)
	lathe(Vector3.ZERO,[Vector4(-19,76,70,1),Vector4(28,96,93,0),Vector4(104,88,87,0),Vector4(207,68,70,2),Vector4(252,60,61,1),Vector4(283,54,55,0)],HIDE if scout34 else iron34,SUEDE if scout34 else METAL24,13)
	_use("handslot"+side)
	oval(Vector3(-16*s,1,6),Vector3(61,66,56),STAIN,SUEDE,10)
	_use("upperleg"+side)
	lathe(Vector3(16*s,0,0),[Vector4(24,101,121,0),Vector4(89,130,152,0),Vector4(185,121,143,0),Vector4(313,101,115,5),Vector4(394,93,104,3)],HIDE,SUEDE,14)
	_use("lowerleg"+side)
	lathe(Vector3.ZERO,[Vector4(-48,66,62,-6),Vector4(12,89,96,-12),Vector4(122,99,117,3),Vector4(245,87,101,4),Vector4(344,71,79,2),Vector4(422,70,73,3),Vector4(476,64,70,7)],pelt,HAIR,14)
	# Tapered greave with open shin and angular knee cop.
	lathe(Vector3.ZERO,[Vector4(28,99,105,0),Vector4(49,109,119,1),Vector4(131,106,129,3),Vector4(257,96,114,2),Vector4(322,85,100,2),Vector4(331,76,92,3)],HIDE if scout34 else BLUED,SUEDE if scout34 else METAL24,14)
	lathe(Vector3(0,0,-92),[Vector4(-101,28,17,0),Vector4(-61,83,46,-6),Vector4(-17,94,69,-11),Vector4(27,82,66,-10),Vector4(104,23,35,-3),Vector4(117,11,21,-2)],iron34,METAL24,12)
	_save_form(first)
	for h in [119,312]:
		var r:=124. if h==119 else 98.
		lathe(Vector3(0,h,0),[Vector4(-16,r-15,r-5,0),Vector4(-11,r-9,r,0),Vector4(9,r-9,r+2,0),Vector4(14,r-13,r-3,0)],WELT,SUEDE,12)
	tube(Vector3(0,99,-128),Vector3(0,225,-120),Vector3(0,309,-100),8.,5.,EDGE34,METAL24,4)
	_use("lowerarm"+side)
	for h in [31,215]:
		var r:=103. if h==31 else 79.
		lathe(Vector3(0,h,0),[Vector4(-18,r-4,r-6,0),Vector4(-11,r,r,0),Vector4(12,r,r,0),Vector4(18,r-4,r-6,0)],WELT,SUEDE,11)
	_use("handslot"+side)
	for i in 4:
		var p:=Vector3(4*s,44.-i*28,54)
		tube(p-X*s*34,p+Vector3(69*s,3,23),p+Vector3(46*s,1,-25),18.,14.,HIDE,SUEDE,5)
		if fine:oval(p+X*s*19,Vector3(24,14,14),iron34,METAL24,7)
	tube(Vector3(-49*s,42,9),Vector3(-65*s,56,-65),Vector3(13*s,32,-48),24.,17.,HIDE,SUEDE,6)
	if not fine:return
	_use("lowerleg"+side)
	lathe(Vector3(0,393,0),[Vector4(-31,82,83,0),Vector4(-9,91,96,0),Vector4(10,89,91,0),Vector4(51,79,82,0),Vector4(60,76,77,0)],HIDE,SUEDE,13)
	for i in 2:
		var p:=Vector3(67*s,393+21*i,-43)
		tube(p,p+Vector3(-63*s,0,-90),p+Vector3(-124*s,3,-37),6.,4.,WELT,SUEDE,5)
	_use("upperarm"+side)
	lathe(Vector3(0,204,0),[Vector4(-12,116,113,0),Vector4(-7,118,118,0),Vector4(18,111,109,0),Vector4(25,105,106,0)],WELT,SUEDE,12)
	for i in 18:
		var a:=TAU*i/18.
		var axis:=Vector3(cos(a),0,sin(a))
		var p:=axis*108+Y*(67+9*(i%4))
		_tuft(p,p+axis*25+Y*46,p+axis*(10+(i%3)*4)+Y*(82+7*(i%5)),axis,26.,pelt,bib if i%4==1 else crest)
	_use("upperleg"+side)
	for i in 2:
		var p:=Vector3(34*s,26+110*i,-7)
		lathe(p,[Vector4(0,108,152,0),Vector4(22,122,166,0),Vector4(109,112,151,0),Vector4(119,115,158,0),Vector4(126,108,147,0)],iron34 if not i else BLUED,METAL24,13)
	_use("lowerleg"+side)
	tube(Vector3(0,-65,-133),Vector3(0,-7,-204),Vector3(0,80,-134),9.,5.,BAR,METAL24,6)

func _quiver34():
	_use("chest")
	var first:=index.size()
	var foot:=Vector3(0,-227,-214)
	var lip:=Vector3(301,205,-208)
	tube(foot,foot.lerp(lip,.5),lip,78.,101.,HIDE,SUEDE,7)
	for t in [.18,.95]:
		var p:=foot.lerp(lip,t)
		var dir:=foot.direction_to(lip)*15.
		tube(p-dir,p,p+dir,84.+25.*t,84.+25.*t,BAR,METAL24,4)
	for i in (7 if fine else 4):
		var a:=TAU*i/(7. if fine else 4.)
		var base:=lip+Vector3(39*cos(a),-32*cos(a),52*sin(a))
		var tip:=base+Vector3(167+66*cos(a),193+51.*sin(a*5.),17+46.*sin(a))
		strap(base-Y*26,tip,6.,WELT,SUEDE)
		for s:float in S:
			var p:=tip.lerp(base,.31)
			var vane:=Vector3(15*s,-14*s,0)
			tube(p,p.lerp(tip,.67)+vane,tip+vane,4.,13.,bib if s<0 else sash,WEAVE,4,.31)
	_save_form(first)
	if not fine:return
	_use("weapon")
	for s:float in S:
		tube(Vector3(s*55,568,104),Vector3(s*284,554,121),Vector3(s*472,352,101),10.,6.,BAR,METAL24,9)

func _fang34():
	_use("weapon")
	for s:float in S:
		tube(Vector3(s*15,93,0),Vector3(s*137,56,0),Vector3(s*197,149,0),22.,7.,BAR,METAL24,7)
		if fine:
			tube(Vector3(0,136,s*29),Vector3(0,480,s*27),Vector3(0,918,s*12),11.,1.,BLUED,METAL24,9)
			oval(Vector3(0,92,s*39),Vector3(28,31,14),sash,SUEDE,8)

# Coat the imported tail rather than doubling it. The arrow carrier's tail
# is mirrored because the quiver and hip harness are on opposite sides.
func _brush34():
	if not fine:return
	_use("hips")
	var s:float=-1. if scout34 else 1.
	var shaft:=Vector3(174*s,-25,-416)
	var end:=Vector3(339*s,-319,-697)
	var tangent:=shaft.direction_to(end)
	var across:=tangent.cross(Y).normalized()
	var upward:=across.cross(tangent)
	for i in 16:
		var a:=TAU*i/16.
		var axis:=across*cos(a)+upward*sin(a)
		var spread:=96.+17.*sin(i*23.)
		var tip:=end+axis*spread+tangent*(46.*cos(32.*i))
		_tuft(shaft+axis*58,shaft.lerp(end,.56)+axis*147.,tip,axis,44.,pelt,crest)
		_tuft(shaft+axis*68,shaft.lerp(end,.41)+axis*119.,tip.lerp(shaft,.32)+axis*58.,axis,25.,crest,pelt.lerp(crest,.63))
	# Tack over the back of the thigh guards; the hip joint stays free.
	for side:float in S:
		_use("upperleg"+(".l" if side>0 else ".r"))
		var p:=Vector3(15.*side,156.,144.)
		tube(p-X*84,p+Vector3(0,-23,37),p+X*84,10.,10.,HIDE,SUEDE,6)
		oval(p+Z*12,Vector3(23,19,9),BAR,METAL24,8)

func _forge34(hunt:bool):
	scout34=hunt
	if hunt:
		pelt=Color("a8b7bc")
		bib=Color("d7d2bd")
		crest=Color("374355")
		iron34=Color("748e9d")
		sash=Color("268783")
	elif seed24==1:
		pelt=Color("c3b19d")
		crest=Color("65504a")
		iron34=Color("c69457")
		sash=Color("527583")
	elif seed24==2:
		pelt=Color("998c86")
		bib=Color("e0c6a0")
		crest=Color("37343c")
		iron34=Color("828c99")
		sash=Color("987558")
	_snout34()
	_torso34()
	_brush34()
	for s:float in S:
		_mantle34(s)
		_limbs34(s)
	if hunt:
		# Mel's map case replaces the quiver. His hands and animated
		# face are on this very surface and must remain visible.
		if not guide34:_quiver34()
	else:
		_buckler34()
		_fang34()
