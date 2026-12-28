extends RefCounted
## Aren in the ford. A single continuous surface from jaw to hairline,
## sculpted around the orbit, zygoma, brow and nose. In local head mm.
const BROW:=Color("382520")
const ROOT:=Color("352729")
const HAIR:=Color("59403a")
const GLINT:=Color("705342")
const SKIN:=Color("d79a72")
const LID:=Color("924f3c")
const BRIDGE:=[Vector4(-18,16,36,34),Vector4(-12,37,68,31),
	Vector4(-4,57,82,26),Vector4(6,72,89,23),Vector4(17,83,97,15),
	Vector4(31,90,105,6),Vector4(42,94,113,0),Vector4(51,96,118,-4),
	Vector4(61,99,121,-9),Vector4(70,102,126,-13),Vector4(78,104,128,-14),
	Vector4(86,106,131,-16),Vector4(95,108,133,-19),Vector4(106,109,136,-21),
	Vector4(114,110,136,-22),Vector4(123,111,135,-23),Vector4(132,111,137,-22),
	Vector4(140,111,139,-20),Vector4(150,112,141,-20),Vector4(161,111,141,-20),
	Vector4(176,110,139,-21),Vector4(192,107,135,-22),Vector4(209,102,126,-22),
	Vector4(238,77,102,-24),Vector4(258,42,58,-27),Vector4(263,2,2,-27)]
const NOSE:=[0.,0.,0.,0.,0.,0.,0.,1.,5.,8.,28.,42.,36.,28.,23.,16.,11.,6.,4.,0.,0.,0.,0.,0.,0.,0.]

static func form(g):
	g._use("head")
	g.lathe(Vector3.ZERO,[Vector4(-90,83,77,-8),Vector4(-24,72,83,-19),Vector4(64,84,92,-32)],Color("885843"),g.SKIN,16)
	var n:=40 if g.fine else 30
	var pts:=PackedVector3Array()
	var palette:=PackedColorArray()
	for row in BRIDGE.size():
		var ring:Vector4=BRIDGE[row]
		var y:=ring.x
		for i in n:
			# Dense samples around the nose, long arcs around the occiput.
			var u:float=TAU*i/n
			var a:=u-.53*sin(u)
			var x:=sin(a)*ring.y
			var d:=absf(x)
			var z:=ring.w+ring.z*cos(a)
			var front:=smoothstep(.21,.78,cos(a))
			var socket:=front*exp(-pow((y-122.)/15.,2.)-pow((d-44.)/25.,2.))
			var brow:=front*exp(-pow((y-143.-d*.054)/9.,2.)-pow((d-43.)/34.,2.))
			var cheek:=front*exp(-pow((y-98.)/19.,2.)-pow((d-64.)/29.,2.))
			var jaw:=front*exp(-pow((y-8.)/18.,2.)-pow(x/32.,2.))
			var width:=11.+5.*exp(-pow((y-83.)/11.,2.))
			var ridge:float=NOSE[row]*front*exp(-pow(x/width,2.))
			z+=ridge-8.*socket+10.*cheek+8.*brow+8.*jaw
			var beard:float=1.-smoothstep(30.,51.,y-.74*maxf(0.,d-30.))
			var hue:=SKIN.lerp(Color("bd6645"),.39*cheek).darkened(.29*socket+.06*brow)
			hue=hue.lerp(ROOT,beard*.77)
			hue=hue.darkened(.21*(1.-front)+.23*smoothstep(181.,220.,y))
			pts.append(Vector3(x,y,z))
			palette.append(hue)
	for j in BRIDGE.size():
		for i in n+1:
			var k:=j*n+i%n
			var side:=pts[j*n+(i+1)%n]-pts[j*n+(i+n-1)%n]
			var vert:=pts[mini(k+n,pts.size()-n+i%n)]-pts[maxi(i%n,k-n)]
			var normal:=side.cross(vert).normalized()
			g._v(pts[k],normal,palette[k],g.SKIN,Vector2(float(i)/n,float(j)/(BRIDGE.size()-1)))
		if j:g.stitch(n+1)
	for s:float in [-1.,1.]:
		# Partly covered iris. The upper lid and the brow slant inward.
		var eye:=Vector3(s*42,122,100)
		g.oval(eye,Vector3(19,6.3,9),Color("bba08c"),g.EYE,10,.13*s)
		g.oval(eye+Vector3(-1*s,1,8),Vector3(7,7,3),Color("365150"),g.EYE,8)
		g.oval(eye+Vector3(-2*s,1,11),Vector3(3.7,5.1,1.7),Color("100e14"),g.EYE,7)
		var start:=Vector3(20*s,121,112)
		var end:=Vector3(66*s,126,89)
		g.tube(start,Vector3(s*44,137,119),end,3.2,2.1,BROW,g.HAIR,6)
		g.tube(start,Vector3(s*44,108,119),end,2.1,1.2,LID,g.SKIN,5)
		g.tube(Vector3(14*s,138,129),Vector3(s*49,155,123),Vector3(80*s,143,90),5.7,1.4,BROW,g.HAIR,7)
		g.oval(Vector3(15*s,80,127),Vector3(10,9,11),Color("ba7759"),g.SKIN,9)
		g.oval(Vector3(13*s,76,134),Vector3(5,2,3),Color("562923"),g.SKIN,7)
		g.oval(Vector3(108*s,98,-16),Vector3(15,34,25),Color("b06c51"),g.SKIN,10,s*.21)
		g.tube(Vector3(110*s,94,1),Vector3(136*s,125,5),Vector3(116*s,132,-25),7.,4.,SKIN,g.SKIN,5)
		g.tube(Vector3(0,47,118),Vector3(19*s,49,117),Vector3(36*s,46,104),3.,1.4,Color("512b2b"),g.SKIN,5)
		g.tube(Vector3(0,42,116),Vector3(18*s,41,115),Vector3(29*s,45,106),4.1,.8,Color("ab6052"),g.SKIN,5)
		g.tube(Vector3(2*s,58,116),Vector3(27*s,61,116),Vector3(43*s,36,100),7.,3.,HAIR,g.HAIR,6)
		# Jaw stubble, irregular sideburns and a swept-back fringe.
		g.tube(Vector3(99*s,134,49),Vector3(106*s,93,33),Vector3(85*s,42,51),13.,4.,ROOT,g.HAIR,6)
		for i in 6:
			var t:=float(i)/6.
			var strand:=Vector3(s*(6.+78.*t),26.+29.*t,113.-49.*t*t)
			g.tube(strand,strand+Vector3(4*s,-20,1),Vector3(s*(9+52*t),-21+17*t,91.-20.*t),8.,2.,HAIR if i%3==1 else ROOT,g.HAIR,4)
	# Side part with broad locks running back to the nape. Vary the length,
	# width and angle without adding transparent hair cards or extra draws.
	g.lathe(Vector3.ZERO,[Vector4(19,72,72,-79),Vector4(59,104,93,-74),Vector4(95,115,102,-74),Vector4(148,121,120,-59),
		Vector4(185,120,153,-28),Vector4(223,113,149,-22),Vector4(260,88,119,-16),
		Vector4(279,39,65,-22),Vector4(284,2,3,-25)],ROOT,g.HAIR,22)
	for j in 16:
		var a:=TAU*j/16.+.08
		var v:=sin(a)
		var f:=cos(a)
		var start:=Vector3(v*52.-21,260.+12.*v,42.*f)
		var bend:=Vector3(157.*v-14,256.+27.*sin(3.*a),194.*f-29)
		var tip:=Vector3(v*99.+20.*f,47.+125.*maxf(f,0.)+31.*sin(a*5.),164.*f-34.)
		tip.y+=23.*maxf(f,0.)
		if f>.2:tip.x+=27.
		g.tube(start,bend,tip,32.,2.2,HAIR if j%3 else ROOT,g.HAIR,6,.78)
		if g.fine and j%2==0:
			g.tube(start+Vector3.UP*24.,bend*1.11,tip+Vector3(8,5,3),5.,1.,GLINT,g.HAIR,6,.57)
	for j in 5:
		var z:=98.-47.*j
		g.tube(Vector3(-79,206,z*.83),Vector3(5.,345.-6.*j,z-45.),Vector3(116,172.-22.*j,z-38.),23.,6.,HAIR,g.HAIR,8,.79)
