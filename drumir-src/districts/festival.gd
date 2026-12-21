extends "res://districts/procession.gd"

# Moving signs and installations in the civic square. Only the city builds
# these at full scale. The two small foundations stay in their old sockets.
func _wing(s:float):
	super._wing(s)
	var left:=s<0.
	match province:
		0:
			# Canvas over the outdoor portrait stalls and a rack of brushes.
			_parasol(Vector3(s*.471,0,-.48),2.873,1.811,Color("238495") if left else Color("b63c45"))
			if not left:_attachment(Vector3(0,3.61,0),"weathervane",.39)
		1:
			if left:
				for j in 3:
					var p:=Vector3(.736,.08,.65-.324*j)
					rod(p,p+Vector3(-.381,2.211,0),.092,BEAM)
					rod(p+Vector3(-.381,2.211,0),p+Vector3(-.691,2.928,.082),.171,IVORY,STONE,6,.015)
				_trophy()
			else:_straw()
		2:
			var anchor:=Vector3(s*.341,.067,-.681)
			rod(anchor,anchor+Vector3(-s*.326,3.691,0),.172,SOOT,STONE,6,.111)
			_membrane(s,3.788,Color("a53739"))
			if left:_attachment(Vector3(.128,3.147,-.69),"tassels",1.19)
		3:
			# The upper aqueduct has collapsed on the right.
			var h:=3.466 if left else 2.034
			var q:=Vector3(s*1.213,h+.586,-.173)
			rod(Vector3(0,h,-.11),q,.394,IVORY,STONE,6)
			if left:
				rod(q,Vector3(-2.097,h+.734,-.314),.341,wall,STONE,5)
				_attachment(Vector3(-1.281,h+.471,-.153),"tassels",.747)
			for j in 8:
				var p:=Vector3(s*.946,h+.426-j*.267,-.169)
				_spray(p,j*1.1,PINE)
				jewel(p.x,p.y,p.z,.129,PINE,FOLIAGE)
		4:
			# Woven beehives under the linden arches.
			for j in 3:
				var x:=(j-1.)*.557
				for k in 7:
					var r:=.336-.0051*k*k
					band(x,.666,.144*k+.069,r,.127,Color("cf913e") if k%2 else BRASS,WOOD,8)
				_medal(Vector3(x,.446,.993),.096,DARK,STONE)
			_attachment(Vector3(.011,1.537,.633),"swarm",.966*s)
		5:
			# Fan of tournament shields and a hanging gong.
			for j in 5:
				var p:=Vector3(s*(.388+j*.218),.167,-.451)
				var q:=Vector3(s*(.46+j*.414),2.973-.264*j,-.672)
				rod(p,q,.059,BEAM)
				rod(q,q+Vector3(s*.143,.622,0),.128,IRON,METAL,5,.0)
				var at:=start(p.lerp(q,.541),-.221*s,.931-j*.064)
				_shield(ROSE if left else Color("1c7391"))
				frame=at
			if left:
				rod(Vector3(.23,3.885,0),Vector3(1.671,3.885,0),.097,BEAM)
				_attachment(Vector3(1.323,3.884,.087),"chime",1.474)
		6:
			if left:
				_mooring_post(Vector3(.134,0,-.267),3.551)
				_attachment(Vector3(0,3.743,.11),"watch",.688)
			else:
				_mooring_post(Vector3(-.718,0,.643),1.546)
				_mooring_post(Vector3(.71,0,.682),1.33)
			for j in 4:
				var p:=Vector3((j-1.5)*.437,0,.863)
				rod(p,p+Vector3(-.19,.737+sin(j*.98)*.488,.061),.136,BEAM,WOOD,6,.013)
		7:
			if left:_parasol(Vector3(-.51,0,-.286),2.948,1.984,Color("b7472b"))
			else:
				for j in 5:
					var c:Color=[Color("215c79"),BRASS,Color("943536")][j%3]
					var y:=.261+.254*j
					var x:=.506-.104*j
					rod(Vector3(x,y,-.944),Vector3(x,y,.687),.207,c,CLOTH,10)
					_medal(Vector3(x,y,.691),.188,c,CLOTH)
				_attachment(Vector3(0,4.697,0),"weathervane",.573)
		8:
			if left:
				# The circular saw turns between two stout A-frames.
				for k in S:
					rod(Vector3(.664*k,0,-.772),Vector3(0,1.643,-.774),.127,BEAM)
				box(0,1.497,-.652,2.431,.144,.776,OAK,WOOD)
				_attachment(Vector3(0,1.704,-.552),"blade",1.346)
			else:_trophy()
		9:
			# The saltern has a deep wooden scoop wheel and open sluices.
			for k in S:
				_mooring_post(Vector3(.746*k,0,-.656),1.639)
				rod(Vector3(.763*k,1.238,-.776),Vector3(s*1.964,.19,-1.126),.103,OAK)
			if not left:
				for j in 4:
					var p:=Vector3(.043+.468*j,.015,-.711)
					ring(p.x,p.z,p.y,.678,.745+.262*cos(j),0.,SNOW,STONE,8)
		10:
			# Two kiln chimneys linked by a drying shelf.
			for j in 3:
				box(.624*s,.257+j*.639,-.068,.676,.094,1.579,BEAM,WOOD)
				for k in S:
					var y:=.311+j*.638
					var x:float=s*.756
					ring(x,k*.41,y,.199,y+.32,.266,Color("ca5936"),STONE,7)
					ring(x,k*.41,y+.319,.267,y+.469,.121,Color("d77d49"),STONE,7)
			_attachment(Vector3(0,3.332 if left else 2.141,0),"sparks",1.162*s)
		11:
			if left:
				var old:=start(Vector3(-.637,.087,-.31),.36,.817)
				_fir()
				frame=old
			else:
				# Bell hanging in the snow-laden fir.
				box(-.644,3.061,.416,1.612,.119,.179,BEAM,WOOD)
				_attachment(Vector3(-1.242,3.056,.416),"chime",1.226)
			for j in 6:jewel(.79*cos(j),.144,.884*sin(j),.421,SNOW,FOLIAGE)
		12:
			for j in 5:
				var p:=Vector3(s*.584,.382+j*.419,.486)
				rod(p,p+Vector3(.86*s,.0,0),.111,OAK)
			for j in 3:
				var p:=Vector3(.333*s,.1+j*.249,.724-.397*j)
				jewel(p.x,p.y,p.z,.371,BRASS,STONE)
		13:
			for j in 6:
				var p:=Vector3(s*.613,.056,-.832+.318*j)
				var q:=p+Vector3(s*(.56+.14*j),1.277+.31*j,-.721)
				rod(p,q,.296,Color("244777"),STONE,5,.179)
				rod(q,q+Vector3(.366*s,.719,-.194),.194,Color("51ccef"),GLASS,5,0.)
		14:
			# Two conch fountains on the royal quay.
			band(0,0,.099,1.113,.341,IVORY,STONE,12)
			band(0,0,.439,1.019,.041,WATER_BLUE,WATER,12)
			for j in 6:
				var a:=j*TAU/6.
				var p:=polar(0,1.872,0,.554,a)
				for k in 7:
					var t:=(k+1)/7.
					var q:=polar(0,1.872-1.373*t*t,0,.554+.408*t,a)
					rod(p,q,.037,Color("90dbe2"),GLASS,4)
					p=q
			var old:=start(Vector3(0,3.486,0),-.63*s,.487)
			_monument("statue")
			frame=old
			_attachment(Vector3(0,.69,0),"fountain",s*1.24)
		15:
			# Suspended clan seals against black pine trunks.
			for j in 3:
				var p:=Vector3(s*.251,3.218+.234*j,-.287)
				var q:=p+Vector3(s*(.884+.324*j),-.3+.29*j,.142)
				rod(p,q,.077,SOOT)
				rod(q,q-Vector3.UP*.668,.022,BRONZE,METAL)
				_medal(q-Vector3.UP*.734,.271,SOOT,STONE)
				trim(q.x,q.y-.712,q.z+.027,.22,.333,aura)
		16:
			# Stellar map with a brass equatorial ring around the astrolabes.
			for i in 20:
				var a:=TAU*i/20
				var p:=polar(0,1.284+.51*sin(a),0,1.512,a)
				var q:=polar(0,1.284+.51*sin(a+TAU/20),0,1.512,a+TAU/20)
				rod(p,q,.047,BRASS,METAL)
				if i%4==0:jewel(p.x,p.y,p.z,.132,IVORY,GLASS)
		17:
			# Two broad feathered wings emerging from the ruins.
			var p:=Vector3(.047,2.03,-.41)
			var q:=p+Vector3(1.186*s,.929,0)
			rod(p,q,.23,BRONZE,METAL,6,.127)
			for j in 9:
				var u:=j/8.
				var r:=p.lerp(q,u)
				var tip:=r+Vector3((1.386+.469*u)*s,-1.31+.493*u,.327)
				var mid:=r.lerp(tip,.478)
				face([r,mid+Vector3.UP*.346,tip,mid-Vector3.UP*.177],IVORY if j%2 else Color("a4734d"),CLOTH)
				rod(r,tip,.051,BRONZE,METAL,4,.003)
			if left:_attachment(Vector3(.164,3.89,-.121),"swarm",.771)
		18:
			for j in 4:
				var p:=Vector3(.311*s,.067,-.356)
				var q:=Vector3((.72+j*.348)*s,3.976-j*.437,-.719)
				rod(p,q,.192,wall,STONE,7)
				rod(q,q+Vector3(0,1.118,0),.212,roof,TILE,6,0.)
				jewel(q.x,q.y,q.z,.192,aura,GLASS)
			_attachment(Vector3(0,3.34,.127),"incense",.613*s)
		19:
			if not left:
				for k in S:rod(Vector3(.748*k,0,-.694),Vector3(.791*k,4.019,-.467),.142,SOOT,STONE)
				box(0,3.911,-.466,2.47,.237,.336,IRON,METAL)
				_attachment(Vector3(.933,3.891,-.46),"shackle",.917)
			else:_trophy()
		20:
			if left:
				for j in 6:
					var p:=Vector3(-.798,.174+j*.592,-.397)
					var q:=p+Vector3(-.621+.09*j,0,0)
					rod(p,q,.056,BRASS,METAL)
					jewel(q.x,q.y,q.z,.161,aura,GLASS)
			else:
				for j in 5:
					var p:=Vector3((j-2.)*.295,.18,.445)
					rod(p,p+Vector3(0,.623+.473*sin(.785*j),0),.109,BRASS,METAL,7)
		21:
			# Nets, tied floats, a dangling catch and wicker baskets.
			for j in 3:
				_mooring_post(Vector3((j-1.)*.477,0,-.533),.817+.231*sin(j*2.26))
			if not left:
				rod(Vector3(0,2.811,0),Vector3(1.416,2.811,0),.069,BEAM)
				_attachment(Vector3(1.246,2.804,0),"catch",1.608)
			else:_straw()
		22:
			# A low copper steam pipe curves behind each paddle housing.
			for j in 3:
				var p:=Vector3((.146+.271*j)*s,.0,-.563)
				var q:=p+Vector3(0,2.371+.466*j,0)
				rod(p,q,.154,COPPER,METAL,8)
				rod(q,q+Vector3(s*.681,.371,0),.144,COPPER,METAL,8,.219)
				for k in 4:band(p.x,p.z,.311+k*.547,.17,.087,BRASS,METAL,8)
		23:
			# Suspended triangular diffraction frames.
			for j in 2:
				var a:=Vector3(-1.227,1.582,.108*j)
				var b:=Vector3(1.227,1.582,.108*j)
				var c:=Vector3(0,3.879,.108*j)
				for pair in [[a,b],[b,c],[c,a]]:rod(pair[0],pair[1],.067,BRASS,METAL)
		24:
			if left:
				for j in 8:
					var p:=polar(0,.063,.0,1.021,j*TAU/8)
					rod(p,p+Vector3(p.x*.56,.733+.421*sin(j*2.3),p.z*.56),.029,PINE)
				_attachment(Vector3(.23,1.634,.628),"swarm",.662)
			else:
				var old:=start(Vector3(0,2.971,.062),.44,.731)
				_pagoda(1.821,1.821,.0,1.176)
				frame=old
		25:
			if left:
				for j in 5:
					var p:=Vector3(-.796+j*.327,.0,-.477)
					rod(p,p+Vector3(-.741,2.647+.742*sin(.692*j),0),.226,SNOW,STONE,6,.123)
			else:_attachment(Vector3(0,3.623,0),"watch",1.241)
		26:
			if left:
				_attachment(Vector3(0,3.561,0),"sparks",1.119)
			else:
				for j in 7:
					var p:=Vector3(.713*cos(j),.198+.151*sin(j),.756*sin(j))
					jewel(p.x,p.y,p.z,.411,SOOT,STONE)
		27:
			if left:_attachment(Vector3(-1.047,4.124,.312),"shackle",.686)
			else:
				rod(Vector3(-1.111,3.398,-.376),Vector3(1.074,3.398,-.376),.153,SOOT,STONE)
				for k in S:flag(.927*k,3.245,-.183,.621,2.139,Color("8a3034"))
		28:
			# A kitten's ball of yarn swings from the catwalk.
			if left:
				rod(Vector3(0,2.511,0),Vector3(-1.16,2.511,0),.078,OAK)
				_attachment(Vector3(-.979,2.501,0),"yarn",1.257)
			else:_parasol(Vector3(.527,0,-.352),2.933,1.573,Color("458464"))
		29:
			for j in 5:
				var a:=j*1.257
				var p:=polar(0,.196,0,.917,a)
				var q:=p+Vector3(sin(a),1.687+.573*sin(j),cos(a))
				rod(p,q,.152,STONE_GREY,STONE,6,.04)
				jewel(q.x,q.y,q.z,.263,aura,GLASS)
			_attachment(Vector3(0,2.438,0),"geodes",.282*s)
		30:
			_membrane(s,4.291,Color("9f2c1d"))
			_attachment(Vector3(0,1.482,.933),"sparks",1.691*s)
		31:
			if left:
				_attachment(Vector3(0,4.229,0),"weathervane",.436)
			else:
				for k in S:
					for j in 3:
						var p:=Vector3(s*.616,.037,-.583+j*.261)
						rod(p,p+Vector3(k*.474,2.077,0),.079,BEAM)
						rod(p+Vector3(k*.474,2.077,0),p+Vector3(k*.693,2.626,0),.146,IRON,METAL,5,0.)
		32:
			for j in 3:
				var p:=Vector3(.723*s,.2,-.501+j*.458)
				var q:=Vector3((.991+j*.689)*s,2.763-.541*j,-.638)
				rod(p,q,.143,BEAM,WOOD,6,.037)
				for k in 5:
					var old:=start(q+Vector3(.432*sin(k*2.37),.336*cos(k*2.164),.315*sin(k)),s*.367,.461)
					for i in 7:
						var petal:=Vector3(cos(i*TAU/7),sin(i*TAU/7),.1)
						var edge:=petal.cross(Vector3.BACK)*.191
						face([Vector3.ZERO,petal*.45+edge,petal*.763,petal*.45-edge],Color("e798b8"),CLOTH)
					jewel(0,0,.05,.111,BRASS)
					frame=old
			_attachment(Vector3(.393*s,2.814,.159),"swarm",.431*s)
		33:
			for k in S:
				var x:float=.723*k
				band(x,0,.0,.203,1.416,Color("2c805d"),STONE,7)
				band(x,0,1.312,.329,.138,BRASS,METAL,7)
				ring(x,0,1.446,.467,1.713,.066,roof,TILE,6)
			_attachment(Vector3(s*.523,3.972,.474),"chime",.886*s)
		34:
			_attachment(Vector3(0,2.518,0),"geodes",-.573*s)
		35:
			if left:
				rod(Vector3(.0,3.736,-.041),Vector3(-1.974,3.736,-.041),.101,BRASS,METAL)
				_attachment(Vector3(-1.62,3.733,0),"mirror",.565)
			else:
				for i in 2:
					var old:=start(Vector3(.611+.573*i,0,-.253),-.384,.469+.138*i)
					_monument("statue")
					frame=old

func _shield(c:Color):
	var tip:=Vector3(0,-.641,0)
	var top:=Vector3(0,.491,0)
	var boss:=Vector3(0,.051,.192)
	for s in S:
		var a:=Vector3(s*.371,.319,0)
		var b:=Vector3(s*.309,-.239,0)
		face([top,a,b,boss],c,STONE)
		face([tip,b,boss],c.darkened(.221),STONE)
		for edge in [[a,b],[b,tip],[a,top]]:rod(edge[0],edge[1],.034,BRASS,METAL)
	jewel(0,0,.172,.116,BRASS)

func _parasol(origin:Vector3,h:float,r:float,c:Color):
	rod(origin,origin+Vector3.UP*(h+.561),.071,BEAM)
	for j in 16:
		var a:=j*TAU/16
		var b:=a+TAU/16
		var p:=origin+polar(0,h,0,r,a)
		var q:=origin+polar(0,h,0,r,b)
		var mid:=(p+q)*.5
		var top:=origin+Vector3.UP*(h+.486)
		var tint:=IVORY if j%2 else c
		face([p,q,top],tint,CLOTH)
		face([p,q,mid-Vector3.UP*.283],tint,CLOTH)
		rod(p,top,.019,BRASS,METAL)
	jewel(origin.x,h+.57,origin.z,.133,BRASS)

func _membrane(s:float,h:float,c:Color):
	var peak:=Vector3(.079*s,h,-.664)
	for j in 6:
		var a:=PI*.5*j/6
		var b:=PI*.5*(j+1)/6
		var p:=Vector3((.18+sin(a)*2.722)*s,2.118+1.918*sin(a),-.711)
		var q:=Vector3((.18+sin(b)*2.722)*s,2.118+1.918*sin(b),-.711)
		var tip:=(p+q)*.5-Vector3.UP*.22
		rod(peak,p,.053,IVORY if province==2 else SOOT,STONE,6,.019)
		face([peak,p,tip,q],vary(c),CLOTH)

func _mooring_post(p:Vector3,h:float):
	rod(p,p+Vector3.UP*h,.163,BEAM)
	for y in [h-.1,h-.216,h-.31]:band(p.x,p.z,y,.179,.083,OAK,WOOD,6)

func _trophy():
	for k in S:
		var p:=Vector3(.498*k,.123,-.537)
		var q:=p+Vector3(.294*k,2.682,0)
		rod(p,q,.092,BEAM)
		rod(q,q+Vector3(-.384*k,.734,0),.124,IVORY,STONE,6,.007)
		rod(q,q+Vector3(.519*k,.467,0),.092,IVORY,STONE,6,.007)

func _straw():
	for j in 4:
		var x:=(j-1.5)*.401
		ring(x,.611,.035,.298,.646,.106,Color("ad7940"),WOOD,7)
		ring(x,.611,.641,.114,1.039,.216,Color("e4bb68"),WOOD,7)
		band(x,.611,.537,.161,.091,BEAM,WOOD,7)

func _movement(form:String):
	match form:
		"weathervane":
			rod(Vector3.ZERO,Vector3.UP*.423,.034,BRONZE,METAL)
			rod(Vector3(-.711,.423,0),Vector3(.788,.423,0),.047,BRASS,METAL)
			face([Vector3(.658,.204,0),Vector3(1.113,.423,0),Vector3(.658,.661,0)],BRASS,METAL)
			face([Vector3(-.496,.104,0),Vector3(-.496,.743,0),Vector3(-1.0,.59,0),Vector3(-1.0,.286,0)],ROSE,CLOTH)
		"swarm","sparks","fountain","incense","geodes":
			var glow:=form=="sparks" or form=="incense"
			var wide:=form=="geodes"
			var r:=1.414 if wide else (.411 if glow else .911)
			var col:=FIRE if glow else (Color("95e6ed") if form=="fountain" else aura)
			for j in (9 if wide else 19):
				var p:=polar(0,.337*cos(j*3.)+.113*(j%3),0,r*(1.+.183*sin(j*1.62)),j*2.39)
				if form=="swarm" and province==17:
					for k in S:face([p,p+Vector3(.273*k,.086,0),p+Vector3(.073*k,-.107,-.221)],SOOT,CLOTH)
				elif form=="swarm" and province==4:
					jewel(p.x,p.y,p.z,.066,BRASS)
					for k in S:face([p,p+Vector3(.101*k,.092,0),p+Vector3(.05*k,.087,-.127)],IVORY,CLOTH)
				else:jewel(p.x,p.y,p.z,.212 if wide else .056,col,GLASS)
		"blade":
			_medal(Vector3.ZERO,.711,IRON,METAL,24)
			for j in 24:
				var a:=j*TAU/24
				var b:=(j+1)*TAU/24
				face([Vector3(.698*cos(a),.698*sin(a),0),Vector3(.894*cos(a),.894*sin(a),0),Vector3(.698*cos(b),.698*sin(b),0)],IVORY,METAL)
			jewel(0,0,.08,.132,BRASS)
		"watch":
			band(0,0,-.352,.571,.712,roof,METAL,8)
			for k in S:
				box(.561*k,0,0,.106,.549,.684,IVORY,LIGHT)
				box(.781*k,0,0,.353,.154,.267,aura,GLASS)
			ring(0,0,.36,.734,1.041,0.,roof,TILE,8)
		"chime":
			rod(Vector3.ZERO,Vector3.DOWN*.397,.034,BEAM)
			ring(0,0,-.862,.384,-.391,.183,BRASS,METAL,9)
			band(0,0,-.892,.416,.08,BRONZE,METAL,9)
			jewel(0,-.942,0,.143,BRASS)
		"shackle":
			_chain(Vector3.ZERO,Vector3.DOWN*1.047,5)
			_halo(Vector3.DOWN*1.432,.41)
		"catch":
			for j in 3:
				var p:=Vector3((j-1)*.341,-.576-.281*j,0)
				rod(Vector3.ZERO,p,.019,BEAM)
				rod(p,p+Vector3.DOWN*.36,.061,Color("5198ac"),METAL,7,.173)
				rod(p+Vector3.DOWN*.36,p+Vector3.DOWN*.59,.173,IVORY,METAL,7,.023)
				jewel(p.x,p.y-.406,.141,.043,DARK)
		"yarn":
			rod(Vector3.ZERO,Vector3.DOWN*.881,.021,ROSE)
			jewel(0,-1.091,0,.274,ROSE,CLOTH)
			for j in 4:band(0,0,-1.208+.067*j,.219,.032,Color("ffba77"),CLOTH,8)
		"mirror":
			rod(Vector3.ZERO,Vector3.DOWN*.361,.026,BRASS,METAL)
			_halo(Vector3.DOWN*1.021,.701)
			_medal(Vector3.DOWN*1.021,.678,Color("b2dddf"),METAL)
		"tassels":
			for j in 4:
				var p:=Vector3((j-1.5)*.164,-.731-.173*sin(j),0)
				rod(Vector3.ZERO,p,.022,BRONZE,METAL)
				rod(p,p+Vector3.DOWN*.292,.036,IVORY,STONE,5,.119)
		_:super._movement(form)
