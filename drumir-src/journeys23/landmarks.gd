extends "res://stage23/props.gd"

# Portable tools in the open field use true scene geometry. The moving
# character can approach from any direction, including from behind a wheel.
func object(kind:String):
	match kind:
		"forge":
			frame.basis=Basis.IDENTITY.scaled(Vector3.ONE*.84)
			_bench()
		"trap":
			for n in 11:
				var x:float=(n-5)*.17
				var z:=sqrt(1.-x*x)
				box(x,.038,0,.076,.069,z*2.,SLATE,METAL)
				for s in S:jewel(x,.099,.78*z*s,.047,BRONZE)
			ring(0,0,.07,1.06,.11,.94,IRON,METAL,32)
			ring(0,0,.11,.94,.11,.895,BRASS,METAL,32)
			for i in 4:
				var p:=polar(0,0,0,.45,PI*.5*i)
				band(p.x,p.z,.103,.097,.046,ROSE,LIGHT)
		"pipes":
			for s in S:
				rod(Vector3(.85*s,0,0),Vector3(.85*s,.72,0),.159,COPPER,METAL,14)
				for h in [0.,.43,.655]:band(.85*s,0,h,.192,.08,BRASS,METAL,14)
			rod(Vector3(-1.01,.69,0),Vector3(1.01,.69,0),.149,COPPER,METAL,14)
			band(0,0,.72,.226,.57,BRONZE,METAL,12)
			_wheel(0,1.11,.22,.452,true)
			rod(Vector3(0,1.11,.27),Vector3(.3,1.41,.27),.061,ROSE,METAL,7)
		"gears":
			box(0,.27,0,1.81,.56,.89,IRON,METAL)
			box(0,.75,0,1.58,.66,.22,BEAM,WOOD)
			for v in [Vector3(-.38,1.06,.422),Vector3(.39,.836,.307)]:
				var o:=start(Vector3(v.x,v.y,.21))
				_wheel(0,0,0,v.z,true)
				for j in 15:
					var a:=TAU*j/15.
					rod(Vector3(cos(a)*v.z,sin(a)*v.z,0.),Vector3(cos(a)*(v.z+.069),sin(a)*(v.z+.069),0.),.061,BRASS,METAL)
				frame=o
		"signal":
			rod(Vector3.ZERO,Vector3.UP*2.21,.082,BEAM,WOOD,10,.055)
			band(0,0,0,.42,.179,SLATE)
			band(0,0,.18,.24,.156,BRASS,METAL)
			for j in 3:
				var x:=.57*cos(j*PI)
				var h:=1.+.46*j
				rod(Vector3(0,h,0),Vector3(x,h,0),.057,IRON,METAL)
				_light(x,h,.0)
		"bridge":
			for s in S:
				box(s*.613,.081,0,.143,.157,1.831,BEAM,WOOD)
				for j in S:
					band(s*.716,j*.713,.03,.103,.79,BEAM,WOOD,8)
					band(s*.716,j*.713,.75,.121,.097,BRASS,METAL,8)
				rod(Vector3(s*.716,.7,-.71),Vector3(s*.716,.7,.71),.046,OAK,WOOD)
			for n in 9:box(0,.204,(n-4)*.188,1.34,.089,.175,vary(OAK),WOOD)
		"search":
			box(0,.317,0,1.28,.596,.772,OAK,WOOD)
			box(0,.705,0,1.333,.155,.789,BEAM,WOOD)
			for s in S:
				box(s*.457,.403,0,.079,.802,.813,BRONZE,METAL)
				box(.0,.752,.247*s,.61,.077,.14,IVORY,CLOTH)
			trim(0,.469,.406,.249,.319,BRASS)
		"ward":
			for n in 3:band(0,0,.18*n,1.-n*.139,.16,SLATE if n!=1 else BRONZE,METAL,16)
			band(0,0,.524,.32,.392,BEAM,WOOD,10)
			for s in S:
				band(s*.643,0,.368,.081,.674,BRASS,METAL,8)
				_light(s*.643,1.043,.0)
			ring(0,0,.881,.06,1.373,.274,Color("55d4d5"),LIGHT)
			ring(0,0,1.373,.274,1.812,0,Color("90ebdf"),GLASS)
			_hoop(Vector3(0,1.374,0),.47,.055,.028,BRASS)

func district(code:String):
	var rock:=Color("787774")
	var tint:=Color("267470")
	var paint:=Color("983e2f")
	var tiles:=Color("6f4844")
	if code in ["w","l","d"]:
		tint=Color("386988")
	if code in ["s","l","t","b","d","n"]:
		tiles=Color("36566b")
		tint=Color("93393e")
		rock=Color("827a6e")
	var cave:=code in ["g","r","m","v","u"]
	box(0,.096,0,9.7,.24,9.7,SLATE if cave else rock)
	# Slightly overhanging course around each raised parcel.
	for i in 4:
		var turn:=start(Vector3.ZERO,i*PI*.5)
		for n in 5:box((n-2)*1.94,.217,4.692,1.92,.238,.31,vary(rock))
		frame=turn
	match code:
		"h","w","s","l","d":
			_house(tiles,tint,rock,code)
		"n","b":
			_tower(tiles,tint,code=="b")
		"c":
			for j in S:
				var tent:=start(Vector3(j*2.14,.2,-.63),-.056*j,.915)
				for v in S:
					face([Vector3(-1.87*v,0,2.93),Vector3(0,2.86,2.93),Vector3(0,2.86,-2.93),Vector3(-1.87*v,0,-2.93)],vary(IVORY),CLOTH)
					rod(Vector3(0,2.86,2.93),Vector3(-1.87*v,0,3.42),.038,OAK)
					face([Vector3(0,2.85,2.926),Vector3(-1.87*v,0,2.926),Vector3(-.61*v,0,2.926)],paint,CLOTH)
					face([Vector3(0,2.85,-2.926),Vector3(-1.87*v,0,-2.926),Vector3(0,0,-2.926)],BEAM,CLOTH)
					rod(Vector3(0,0,v*2.93),Vector3(0,3.02,v*2.93),.065,BEAM)
				rod(Vector3(0,2.86,3.17),Vector3(0,2.86,-3.17),.082,BEAM)
				frame=tent
			for i in S:
				lantern(i*3.81,3.77,.222)
				barrel(i*2.94,3.62,.22)
		"o":
			for i in 4:
				var tr:=start(Vector3.ZERO,i*PI*.5)
				for j in [-3.2,-1.08,1.08]:
					band(j,3.2,.21,.619,.41,SLATE)
					rod(Vector3(j,.49,3.2),Vector3(j,3.87,3.2),.38,IVORY,STONE,10,.27)
					band(j,3.2,3.8,.451,.213,SLATE)
				box(0,4.19,3.2,7.23,.423,.922,IVORY)
				box(0,4.43,3.2,7.46,.17,1.113,tiles,TILE)
				frame=tr
			band(0,0,.21,2.33,.64,SLATE)
			band(0,0,.852,2.189,.02,Color("326d78"),WATER)
			rod(Vector3(0,.857,0),Vector3(0,3.157,0),.38,BRASS,METAL,12,.08)
			jewel(0,3.147,0,.395,Color("a0e7ec"),GLASS)
		"g","r","m","v","u":
			_cavern(code)
		"a":
			for i in 5:
				var p:=polar(0,.217,0,2.649,i*TAU/5.)
				_tree(p,1.12+.2*cos(i*2.3))
			for i in 16:
				var p:=polar(0,.211,0,3.81,i*TAU/16.)
				_slag(p.x,p.y,p.z,.385,.5,PINE if i%2 else Color("638749"))
			for i in S:lantern(i*3.81,3.87,.21,1.16)
		"k":
			for sign in S:
				var smith:=start(Vector3(sign*2.25,.21,-.8))
				var high:float=3.7+sign*.7
				band(0,0,.0,1.69,1.84,SLATE,STONE,12)
				ring(0,0,1.84,1.69,2.68,.794,IRON,METAL,12)
				band(0,0,2.68,.794,high,SOOT,STONE,12)
				for y in [1.81,2.68,high+2.39]:band(0,0,y,1.76 if y<2. else .847,.157,BRONZE,METAL,12)
				box(0,.914,1.61,1.273,1.547,.23,SOOT,STONE)
				box(0,.881,1.75,1.085,1.33,.1,FIRE,LIGHT)
				for i in 5:box((i-2)*.211,.881,1.81,.043,1.332,.044,IRON,METAL)
				frame=smith
			for i in 4:barrel(i*1.118-3.17,3.+.31*cos(i*2.36),.223)
			lantern(3.713,3.38,.223)
		"j":
			for n in S:
				var deck:=start(Vector3(2.136*n,.239,0),.041*n)
				for j in 4:
					for k in S:box(k*1.65,1.513,(j-1.5)*1.875,.142,3.316,.169,BEAM,WOOD)
				for j in 11:
					var x:=.332*(j-5)
					var h:=2.8+.29*cos(j*.643)
					box(x,h,0,.379,.08,6.54,IVORY if j%2 else tint,CLOTH)
					box(x,h-.164,3.28,.379,.328,.07,IVORY if j%2 else tint,CLOTH)
				for j in 4:barrel(-1.24+.89*j,2.394,.0,.94)
				box(0,.74,-2.65,2.553,1.264,1.291,BEAM,WOOD)
				box(0,1.1,-2.65,2.58,.128,1.339,BRONZE,METAL)
				frame=deck
		"p":
			_port()
		"t":
			band(0,0,.2,4.,.33,SLATE,STONE,22)
			for i in 6:
				var rot:=start(Vector3.ZERO,i*PI/3.)
				band(0,2.673,.462,.78,1.46,paint,CLOTH,14)
				for y in [.534,1.842]:band(0,2.673,y,.801,.147,BRASS,METAL,14)
				band(0,2.673,1.981,.75,.046,IVORY,CLOTH,14)
				for n in 10:
					var a:=TAU*n/10.
					rod(polar(0,.684,2.673,.795,a),polar(0,1.845,2.673,.795,a+.349),.028,IVORY,CLOTH)
				frame=rot
			band(0,0,.536,.089,5.867,BEAM,WOOD,10)
			flag(0,6.056,.131,2.915,3.597,paint)

func _house(tiles:Color,tint:Color,rock:Color,code:String):
	var height:=4.139 if code in ["d","h"] else 3.329
	var barred:=code=="s"
	var plaster:=rock if barred else Color("bc9670") if code=="h" else Color("857569")
	box(0,height*.5,0,6.77,height,6.68,plaster)
	for side in 4:
		var rot:=start(Vector3.ZERO,side*PI*.5)
		box(0,.593,3.428,6.81,.764,.23,SLATE)
		for j in [-1,0,1]:
			box(1.67*j+1.662,height*.52,3.411,.167,height,.223,BEAM,WOOD)
			if side%2==0 and not j:
				box(0,1.419,3.453,1.587,2.43,.272,SOOT)
				box(0,1.397,3.597,1.423,2.38,.113,BEAM,WOOD)
				for s in S:box(0,1.357+.638*s,3.68,1.444,.128,.102,IRON,METAL)
				jewel(.39,1.297,3.71,.109,BRASS)
			else:
				var x:float=j*2.268
				box(x,1.865,3.421,1.337,1.62,.31,SOOT)
				box(x,1.88,3.593,1.064,1.312,.061,EBONY if barred else Color("cc8f48"),LIGHT if not barred else STONE)
				for n in range(-1,2):
					if barred or n==0:box(x+n*.353,1.88,3.651,.085,1.457,.083,IRON if barred else BEAM,METAL if barred else WOOD)
				box(x,1.822,3.657,1.135,.091,.091,BEAM,WOOD)
				box(x,1.131,3.61,1.29,.1,.301,CHALK)
		box(0,height,3.5,7.28,.238,.248,BEAM,WOOD)
		box(3.361,height*.5,3.34,.27,height,.274,BEAM,WOOD)
		for n in 5:
			var z:=3.97-.779*n
			var y:=height+.323+n*.477
			var high:=y+.468
			var u:=z-.779
			face([Vector3(-z,y,z),Vector3(z,y,z),Vector3(u,high,u),Vector3(-u,high,u)],vary(tiles),TILE)
			box(0,y-.087,z,2.*z,.216,.086,tiles.darkened(.21),TILE)
		rod(Vector3(3.928,height+.377,3.928),Vector3(.05,height+2.78,.05),.117,BRONZE,METAL,6)
		lantern(-3.932,3.834,.221,.876)
		frame=rot
	jewel(0,height+2.79,0,.277,BRASS)
	if code in ["l","d"]:
		for s in S:flag(2.201*s,height+.042,3.783,1.395,2.944,tint)
	if code=="w":
		for i in 3:barrel(-1.24+i*1.043,-4.115,.213)
	if code=="d":
		_shield(.0,3.092,3.624)

func _tower(tiles:Color,tint:Color,bell:bool):
	band(0,0,.216,3.68,.443,SLATE,STONE,16)
	ring(0,0,.659,3.35,4.67,2.82,STONE_GREY,STONE,16)
	for h in [2.17,4.44]:band(0,0,h,3.417-.093*h,.248,IVORY,STONE,16)
	for n in 8:
		var rot:=start(Vector3.ZERO,n*PI*.25)
		box(0,3.055,3.099,.473,1.331,.258,EBONY)
		band(.0,2.546,4.65,.123,2.272,BEAM,WOOD)
		if n%2==0:flag(.0,4.64,3.39,1.429,2.82,tint)
		frame=rot
	if bell:
		ring(0,0,4.811,1.419,5.923,.7,BRASS,METAL,18)
		ring(0,0,5.923,.7,6.737,.571,BRONZE,METAL,18)
		band(.0,0,6.68,.221,.51,BRASS,METAL)
	else:
		band(.0,0,4.714,.294,.796,BRONZE,METAL)
		jewel(0,5.803,0,.49,FIRE,LIGHT)
	band(.0,0,6.757,3.37,.252,BEAM,WOOD,16)
	ring(0,0,7.001,3.474,8.835,.0,tiles,TILE,16)
	jewel(0,8.817,0,.21,BRASS)
	for s in S:lantern(s*3.858,3.816,.221)

func _tree(p:Vector3,s:float):
	rod(p,p+Vector3.UP*s*3.883,.219,BEAM,WOOD,8,.084)
	for i in 10:
		var a:=i*2.4
		var top:=p+Vector3(cos(a)*1.114,2.66+.171*i,sin(a)*1.114)*s
		rod(p+Vector3.UP*(1.381+.189*i),top,.116,BEAM,WOOD,5,.032)
		var c:Color=[Color("955331"),Color("b88636"),Color("717935")][i%3]
		_crown(top,c)

func _cavern(code:String):
	for n in 10:
		var a:=TAU*n/10.
		var p:=polar(0,0,0,2.97,a)
		_slag(p.x,.148,p.z,1.738,2.42+1.116*cos(5.*a+1.2*n),SLATE if code!="r" else Color("736456"))
	_slag(0,.127,0,2.52,4.187,STONE_GREY)
	for j in 4:
		var rot:=start(Vector3.ZERO,j*PI*.5)
		if code in ["m","g"]:
			for side in S:
				box(side*2.31,1.937,3.891,.268,3.6,.343,BEAM,WOOD)
				rod(Vector3(side*2.31,2.02,3.9),Vector3(side*.812,3.67,3.9),.124,OAK,WOOD)
			box(.0,3.62,3.887,5.38,.274,.322,OAK,WOOD)
			_light(2.32,2.514,4.178)
			if code=="g":
				var gear:=start(Vector3(0,1.659,4.19),0.,1.173)
				_wheel(0,0,0,1.14,true)
				frame=gear
		elif code in ["r","v"]:
			for i in 6:
				var a:=rng.randf_range(.0,.73)
				var p:=Vector3((i-2.5)*1.144,.217,3.683+rng.randf_range(-.231,.213))
				rod(p,p+Vector3(a-.36,rng.randf_range(.562,2.382),.252),.367,Color("408b98") if code=="v" else Color("b99066"),GLASS,6,.018)
		else:
			for n in S:
				rod(Vector3(n*1.061,.213,4.123),Vector3(n*1.061,3.65,4.123),.199,COPPER,METAL,9)
				for h in [.47,1.713,3.35]:band(n*1.061,4.123,h,.244,.179,BRONZE,METAL,10)
			rod(Vector3(-1.26,3.627,4.123),Vector3(1.26,3.627,4.123),.202,BRONZE,METAL,9)
			_wheel(1.061,1.38,4.498,.553,true)
		frame=rot

func _port():
	for i in 10:box(0,.306,(i-4.5)*.923,9.45,.201,.913,vary(OAK),WOOD)
	for s in S:
		for j in S:
			band(4.092*s,4.092*j,.32,.229,1.611,BEAM,WOOD,10)
			band(4.092*s,4.092*j,1.556,.272,.193,IRON,METAL)
			_light(4.092*s,1.937,4.092*j)
	for i in 9:barrel((i%3-1)*1.29-1.752,(i/3-1)*1.32+1.36,.405,1.363)
	band(1.307,-1.255,.406,.253,4.897,BEAM,WOOD,14)
	box(1.307,5.111,1.121,.332,.344,6.121,OAK,WOOD)
	rod(Vector3(1.307,3.206,-1.255),Vector3(1.307,5.137,1.106),.172,BEAM,WOOD,6)
	rod(Vector3(1.307,5.34,3.47),Vector3(1.307,1.673,3.47),.048,BEAM,WOOD,5)
	_hoop(Vector3(1.307,1.551,3.47),.218,.053,.057,IRON)

# Smooth lobed crowns. The individual leaves share the same folded normals
# and warm-to-cool colour gradient as the surrounding hedge.
func _crown(at:Vector3,c:Color):
	var shape:=Vector3(rng.randf_range(.88,1.23),rng.randf_range(.89,1.38),rng.randf_range(.82,1.17))
	var start_idx:=_vert.size()
	var bump:=rng.randf_range(0.,TAU)
	for j in 6:
		var pitch:=PI*(j*.2-.5)
		for i in 10:
			var a:=TAU*i*.1+.13*j
			var n:=Vector3(cos(a)*cos(pitch),sin(pitch),sin(a)*cos(pitch))
			var r:=1.+.09*cos(3.*a+bump)*cos(pitch)+.063*sin(4.*pitch+4.*a)*cos(pitch)
			_vert.append(frame*(at+n*shape*r))
			_norm.append((frame.basis*(n/shape)).normalized())
			_tint.append(c.darkened(.29-.21*n.y).lightened(.14*maxf(n.y,0.)))
			_uv.append(Vector2(7.,0.))
			if j>0:
				var b:=start_idx+(j-1)*10+i
				var d:=start_idx+(j-1)*10+(i+1)%10
				if j>1:_idx.append_array(PackedInt32Array([b,d,b+10]))
				if j<5:_idx.append_array(PackedInt32Array([d,d+10,b+10]))

func verge(mode:int):
	var green:=mode==0 or mode==4
	for side in 4:
		var old:=start(Vector3.ZERO,PI*.5*side)
		for j in 17:
			var distal:=rng.randf_range(3.76,15.7)
			var lateral:=rng.randf_range(3.7,5.34)
			var pos:=Vector3(distal,0,lateral) if j%2 else Vector3(lateral,0,distal)
			if j%4==0 and mode!=3:
				var span:=rng.randf_range(.067,.195)
				var c:=SLATE if mode!=0 else Color("79624d")
				_slag(pos.x,-.037,pos.z,span,span*.86,c)
			if mode!=3 and (green or j%3==1 or mode==2):
				var hue:=Color("819853") if green else Color("988255") if mode!=2 else Color("48988a")
				for k in 9:
					var angle:=k*2.41
					var north:=Vector3(cos(angle),0,sin(angle))
					var foot:=pos+north*rng.randf_range(.027,.147)
					var tip:=foot+north*rng.randf_range(.038,.171)+Vector3.UP*rng.randf_range(.094,.461)
					var base:=north.cross(Vector3.UP)*rng.randf_range(.013,.038)
					face([foot-base,foot+base,tip],vary(hue,.65,1.19),7)
			if mode==3 or j%3==0:
				var hue:=Color("a26037") if green else Color("b9a36b")
				for k in 4:
					var center:=pos+Vector3(rng.randf_range(-.93,.93),.003,rng.randf_range(-.91,.91))
					var edge:=Vector3(rng.randf_range(-.091,.09),0,.04)
					var cross_edge:=edge.cross(Vector3.UP)*1.72
					face([center-edge,center+cross_edge+Vector3.UP*.018,center+edge,center-cross_edge],vary(hue),7)
		frame=old
