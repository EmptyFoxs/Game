extends "res://sculpt24/person.gd"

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

func _stole(s:float,mage:bool):
	var lobes:=6 if mage else 4
	for i in lobes:
		var from:=Vector3(s*123,164-i*9,24)
		var ridge:=Vector3(s*(308+17*i),396-29*i,124-38*i)
		var tip:=Vector3(s*(406+15*i),84-38*i,94-34*i)
		tube(from,ridge,tip,58.,4.,Color.WHITE.darkened(i*.08),DYE,10,.64)
		tube(from+Y*28,ridge+Y*34,tip,7.,2.,TRIM24,METAL24,10)
	for i in 3:
		var p:=Vector3(298*s,126-i*23,187)
		tube(p,Vector3(256*s,-43-i*37,239),Vector3(77*s,3-i*28,218),6.,4.,BRASS,METAL24,14)
	if mage:
		for j in 3:
			oval(Vector3((240+29*j)*s,4-12*j,224),Vector3(10,24,12),Color("88bcd4"),EYE,9)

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
