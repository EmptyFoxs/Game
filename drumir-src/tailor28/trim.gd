extends "res://forge34/yoke.gd"

# The guard's field harness replaces the ceremonial cut at high detail.
func knight(source:Skin,kind:String,race:int,ultra:bool)->ArrayMesh:
	if kind=="hero":return preload("res://forge34/guard.gd").new().knight(source,kind,race,ultra)
	skin=source
	cut28=kind
	seed24=race
	fine=ultra
	mage34=kind=="mage"
	silver34=SILVER_EDGE if mage34 else BRONZE_EDGE
	_use("head")
	_helm(kind)
	_use("chest")
	_coat()
	for s:float in S:
		_use("chest")
		if mage34:_shawl(s)
		else:_belted(s)
		_panel(s)
		_use("upperarm.l" if s>0 else "upperarm.r")
		_gathers(s)
		_use("lowerarm.l" if s>0 else "lowerarm.r")
		_sleeve(s,mage34)
		lathe(Vector3.ZERO,[Vector4(204,86,86,0),Vector4(221,89,89,0),Vector4(227,83,83,0),
			Vector4(262,72,72,0),Vector4(276,68,68,0),Vector4(280,67,67,0),Vector4(296,54,54,0)],IRON,METAL24,15)
		lathe(Vector3.ZERO,[Vector4(268,72,72,0),Vector4(277,74,74,0),Vector4(282,63,63,0)],silver34,METAL24,15)
		_hand(s)
	_use("hips")
	var pouch:=Vector3(-174,68,169)
	oval(pouch,Vector3(70,106,49),BELT,SUEDE,12)
	oval(pouch+Y*42+Z*17,Vector3(72,59,42),BELT.lightened(.12),SUEDE,11)
	strap(pouch+Y*61+Z*57,pouch-Y*32+Z*57,12.,BELT.darkened(.4),SUEDE)
	oval(pouch+Z*65,Vector3(14,14,8),BRASS,METAL24,8)
	return final_mesh()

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
