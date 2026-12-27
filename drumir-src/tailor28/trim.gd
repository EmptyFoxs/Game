extends "res://tailor28/grip.gd"

# Class-specific shoulder contours leave the clasp, weapons and headpiece
# sockets free. This is the same skinned draw as the hands and face.
func _cape(kind:String):
	_use("chest")
	for s:float in S:
		if kind=="hero":
			_pelt(s)
		else:
			_stole(s,kind=="mage")
	if kind=="hero":
		_use("handslot.l")
		_wings()
		_use("head")
		for s:float in S:
			# The swept vanes sit to either side of the old helmet comb.
			for i in 5:
				var p:=Vector3(s*(98+5*i),132+15*i,81-15*i)
				var q:=Vector3(s*(176+8*i),161+24*i,42-25*i)
				var r:=Vector3(s*(186+5*i),192+43*i,-103-21*i)
				tube(p,q,r,24.,1.,IRON if i%2 else TRIM24,METAL24,7,.43)

func _pelt(s:float):
	# A mantle of overlapping locks. Outer tips pick up the sky, while
	# roots sink under the next row. Vary length and direction by strand.
	var ash:=Color("59433c")
	var wheat:=Color("e7d3ae")
	var n:=15 if fine else 10
	for row in 2:
		for i in n:
			var u:=(i+.33*row)/(n-1.)
			var phi:=lerpf(1.34,-1.16,u)
			var radial:=Vector3(.34*s,.78*cos(phi),sin(phi))
			var origin:=Vector3(s*(178+97*row),89+151*cos(phi),176*sin(phi))
			var tip:=origin+Vector3(s*(121+34*cos(17.*i)),28-67*row+46*cos(9.*i),54*sin(phi))+radial*68.
			var ridge:=origin+Vector3(76*s,101-45*row,0)+radial*99.
			var shade:=ash.lerp(wheat,clampf(.57+.21*sin(i*7.7+row)+.16*cos(phi)-.14*row,.12,.98))
			tube(origin,ridge,tip,54.,1.4,shade,HAIR,5,.6)
			if fine and i%3==0:
				tube(origin+Y*28,ridge+radial*15.,tip+Vector3(-8*s,9,0),17.,.8,shade.lightened(.14),HAIR,4,.45)
	var brooch:=Vector3(s*229,89,228)
	oval(brooch,Vector3(64,64,18),IRON,METAL24,12)
	oval(brooch+Z*11.,Vector3(52,52,18),TRIM24,METAL24,12)
	oval(brooch+Z*24.,Vector3(41,41,12),SHADOW,SUEDE,11)
	oval(brooch+Z*31.,Vector3(24,30,15),Color.WHITE,DYE,10)
	tube(brooch,Vector3(118*s,-11,284),Vector3(55*s,28,234),9.,6.,BRASS,METAL24,12)

# The throat, shoulder and elbow move on different joints. Keep the
# standing collar entirely behind the jaw, even at maximum head turn.
func _stole(s:float,mage:bool):
	if mage:
		_moon(s)
	else:
		_sash(s)
	_use("lowerarm.l" if s>0 else "lowerarm.r")
	_sleeve(s,mage)
	_use("chest")

func _moon(s:float):
	# A high folded cowl around a dark velvet lining. The arc below the
	# silver edge is scalloped in profile, with a pin at the end of each fold.
	var n:=24 if fine else 16
	var edge:=PackedVector3Array()
	for row in 6:
		var v:=row/5.
		for i in n+1:
			var u:=float(i)/n
			var a:=2.44*u
			var high:=pow(sin(PI*u),1.38)
			var fluting:=cos(PI*8.*u)*v
			var width:=218.+v*(102.+57.*high+11.*fluting)
			var depth:=191.+57.*v
			var p:=Vector3(s*width*sin(a),84.+46.*u+v*(202.+163.*high-165.*u*u+17.*fluting),-depth*cos(a))
			var outward:=Vector3(s*sin(a),-.36,-cos(a)).normalized()
			_v(p,outward,Color.WHITE.darkened(.49-.16*v-.07*fluting),DYE,Vector2(u,v))
			if row==5:edge.append(p)
		if row:stitch(n+1,s<0.)
	for i in 4:
		var p:=edge[i*n/4]
		var q:=edge[(i*2+1)*n/8]
		var r:=edge[(i+1)*n/4]
		tube(p,q*2.-(p+r)*.5,r,9.,8.,Color("cedbe8"),METAL24,6)
		if i:
			var lip:=p+Vector3(12*s,10,0)
			tube(lip,lip-Vector3(19*s,93,-21),Vector3(194*s,96,-147+74*i),10.,2.,Color("81859d"),METAL24,6)
			oval(lip,Vector3(13,24,14),Color("79d8ec"),EYE,8)
	var pin:=Vector3(234*s,105,216)
	oval(pin,Vector3(40,50,21),Color("adbfd9"),METAL24,10)
	oval(pin+Z*18.,Vector3(23,33,15),Color("19547b"),EYE,10)
	oval(pin+Z*29.,Vector3(11,22,9),Color("95ebee"),EYE,8)
	tube(pin,Vector3(s*210,-26,259),Vector3(s*46,12,249),6.,4.,Color("e7dcb0"),METAL24,10)
	tube(pin,Vector3(s*118,-78,268),Vector3(s*45,-6,255),4.,3.,Color("9dc6ea"),METAL24,10)

func _sash(s:float):
	# A duellist turns the sword arm freely. The short, slashed half-cape
	# sits on the dagger side, held down by a double leather strap.
	if s<0.:
		for i in 2:
			var p:=Vector3(202+46*i,146,199-8*i)
			var q:=Vector3(32+36*i,-58,329)
			var r:=Vector3(-164+38*i,-276,176)
			tube(p,q,r,25.,19.,Color("7b3e21"),SUEDE,12,.46)
			tube(p+Z*12.,q+Z*12.,r+Z*13.,3.,2.,BRASS,METAL24,12)
		return
	var n:=22 if fine else 16
	var front:=PackedVector3Array()
	var back:=PackedVector3Array()
	for row in 8:
		var v:=row/7.
		for i in n+1:
			var u:=float(i)/n
			var a:=lerpf(-1.71,1.35,u)
			var roll:=sin(u*TAU*6.+.71*v)
			var arc:=sin(v*PI)
			var sweep:=v*v
			var depth:=212.+29.*arc-34.*v
			var p:=Vector3(152.+337.*v+22.*roll*sweep,84.+(230.+33.*arc+roll*14.)*cos(a)-sweep*(197.+54.*cos(a*4.)),depth*sin(a)-45.*sweep)
			var nor:=Vector3(.27+v*.53,cos(a),sin(a)).normalized()
			var edge:=row==7 or i<2
			_v(p,nor,TRIM24 if edge else Color.WHITE.darkened(.22-.15*roll),METAL24 if edge else DYE,Vector2(u,v))
			if i==n:front.append(p)
			if row==7:back.append(p)
		if row:stitch(n+1)
	for i in range(1,n,3):
		var p:=back[i]
		tube(p,p+Vector3(19,-28,-19),p+Vector3(12,-53,-29),11.,3.,TRIM24,METAL24,5)
	for i in 7:
		strap(front[i],front[i+1],9.,BRASS,METAL24)
	var seal:=Vector3(228,116,214)
	oval(seal,Vector3(52,52,14),BRASS,METAL24,12)
	oval(seal+Z*11,Vector3(39,39,13),Color("431824"),SUEDE,10)
	for k in 6:
		var a:=k*TAU/6
		var d:=Vector3(cos(a),sin(a),0.)
		strap(seal+Z*24,seal+Z*24+d*30.,5.,TRIM24,METAL24)

func _sleeve(s:float,mage:bool):
	var n:=24 if fine else 16
	var trim:=Color("c5d7eb") if mage else BRASS
	var leather:=Color("75402e")
	# Gathered cloth at the elbow, tapering into two turned seams.
	var section:=[Vector2(8,74),Vector2(31,94),Vector2(67,105),Vector2(101,92),Vector2(112,94),Vector2(122,85),Vector2(141,78)]
	for r in section.size():
		var raw:Vector2=section[r]
		var v:=float(r)/(section.size()-1)
		for i in n+1:
			var a:=TAU*i/n
			var rib:=cos(6.*a+1.43*v)
			var radius:float=raw.y+sin(v*PI)*(6.+7.*rib if mage else 4.*rib)
			var delta:=Vector3(sin(a),0.,cos(a))
			var pos28:=Vector3.UP*(raw.x+7.*sin(v*PI)*sin(a*3.))+radius*delta
			var normal28:=(delta+Y*(v-.5)*.8).normalized()
			var shade:=.21-.115*rib
			_v(pos28,normal28,(Color.WHITE if mage else leather).darkened(shade),DYE if mage else SUEDE,Vector2(float(i)/n,v))
		if r:stitch(n+1)
	lathe(Vector3.ZERO,[Vector4(112,88,88,0),Vector4(117,98,98,0),Vector4(124,96,96,0),Vector4(130,84,84,0)],trim,METAL24,18)
	if mage:
		# A split silver cuff, blue enamel and a line of set cabochons.
		lathe(Vector3.ZERO,[Vector4(129,91,91,0),Vector4(162,92,92,0),Vector4(194,87,87,0),Vector4(206,82,82,0)],Color("263c6a"),WEAVE,22)
		for j in 8:
			var a:=TAU*j/8.
			var d:=Vector3(sin(a),0,cos(a))
			var b:=Vector3(cos(a),0,-sin(a))
			var m:=d*92.+Y*163.
			for k:float in S:
				tube(d*89.+Y*129,m+b*47.*k,d*85.+Y*199,4.,3.,trim,METAL24,5)
			oval(m,Vector3(10,20,10),Color("77cada"),EYE,7)
	else:
		# Reinforced stitched leather, laced over the outside of the arm.
		lathe(Vector3.ZERO,[Vector4(126,91,91,0),Vector4(143,94,94,0),Vector4(176,91,91,0),Vector4(211,86,86,0)],leather,SUEDE,22)
		for j in 3:
			for k:float in S:
				var p:=Vector3(23*k,139.+20*j,90.-2*j)
				oval(p,Vector3(8,8,7),trim,METAL24,7)
				tube(p,p+Vector3(-20*k,8,15),p+Vector3(-46*k,18,-2),4.,4.,Color("e5b674"),WEAVE,4)
		var start:=Vector3(0,134,-91)
		for k:float in S:
			tube(start,start+Vector3(62*k,33,-6),start+Y*70,7.,3.,TRIM24,METAL24,8)
	lathe(Vector3.ZERO,[Vector4(196,84,84,0),Vector4(202,88,88,0),Vector4(209,87,87,0)],trim,METAL24,18)

func _wings():
	var p:=Vector3(44,0,290)
	for s:float in S:
		for j in 4:
			var root_pos:=p+Vector3(60-39*j,43*s,-8)
			var bend:=p+Vector3(21-48*j,s*(157-9*j),31)
			var tip:=p+Vector3(179-64*j,s*(214-13*j),-44)
			tube(root_pos,bend,tip,34.,1.,IRON if j%2 else Color.WHITE,METAL24 if j%2 else STEEL24,9,.42)
			tube(root_pos+Z*17,bend+Z*18,tip,6.,2.,TRIM24,METAL24,10)
		tube(p+Vector3(8,49*s,8),p+Vector3(-92,74*s,37),p+Vector3(-275,0,-68),17.,2.,BRASS,METAL24,12)
