extends "res://wild/places/models.gd"

# New waterfront pieces use the district material and its camera cutaway.
# Keep the lantern below the quest banner at the base of the tower.
const TIER=.673
const LENS_Y=4.52-TIER
const PIER_Z=4.85
const COPPER=Color("df8750")

func _prop(kind:String):
	match kind:
		"watchlight":_tower()
		"flame":_lens()
		"flotsam":_salvage()
		"pier":_pier()
		"nets":_nets()
		"derrick":_derrick()
		"prism":_prism()
		"lotus":_lotus()
		"belfry":_belfry()
		"vent":_vent()
		_:super._prop(kind)

func _tower():
	# The threshold faces the quest point, with the masonry set back from it.
	for j in 3:
		box(0,.044+.084*j,1.43-.191*j,1.28-j*.09,.088,.23,wall)
	band(0,0,-.045,1.201,.293,STONE_GREY,STONE,12)
	band(0,0,.248,1.16,.104,BRASS,METAL,12)
	for i in 4:
		var y:=.352+i*TIER
		var r:=1.117-.09625*i
		ring(0,0,y,r,y+TIER,r-.09625,cloth if i%2 else wall,STONE,12)
		var a:=PI/12.+i*TAU/6.+PI*.5
		var old:=start(polar(0,y+.115,0,r-.049,a),a)
		box(0,.22,0,.264,.51,.092,BRONZE,METAL)
		box(0,.22,.059,.175,.397,.036,DARK,GLASS)
		frame=old
	_portal(0,.251,1.098,.431,1.717,true)
	var base:=start(Vector3.DOWN*TIER)
	for j in 6:
		var a:=j*TAU/6.
		rod(polar(0,3.01,0,.828,a),polar(0,3.719,0,1.24,a),.08,IRON,METAL)
		if j%2==0:
			var old:=start(polar(0,2.77,0,.91,a),a)
			trim(0,0,0,.47,.86,BRASS)
			frame=old
	band(0,0,3.646,1.28,.17,IRON,METAL,12)
	band(0,0,3.816,1.305,.069,BRASS,METAL,12)
	band(0,0,3.885,.65,.14,BRONZE,METAL,12)
	band(0,0,4.025,.527,.981,Color("263447"),GLASS,12)
	for i in 12:
		var a:=i*TAU/12.
		var p:=polar(0,3.88,0,1.208,a)
		var q:=polar(0,3.88,0,.694,a)
		rod(p,p+Vector3.UP*.424,.036,BRONZE,METAL)
		rod(p+Vector3.UP*.424,polar(0,4.304,0,1.208,a+PI/6),.037,BRASS,METAL)
		if i%2==0:rod(q,q+Vector3.UP*1.168,.069,IRON,METAL)
	band(0,0,5.,.97,.108,BRASS,METAL,12)
	if id in [22,24]:
		ring(0,0,5.108,1.1,5.267,.714,roof,TILE,12)
		ring(0,0,5.267,.714,5.613,.53,COPPER if id==22 else wall,METAL,12)
		ring(0,0,5.613,.53,5.86,.094,roof,TILE,12)
	elif id in [23,25]:
		ring(0,0,5.108,1.132,6.43,.047,SNOW if id==25 else roof,TILE,12)
		for j in 6:
			rod(polar(0,5.108,0,1.132,j*PI/3.),Vector3(0,6.43,0),.044,BRASS,METAL)
	else:
		ring(0,0,5.108,1.132,5.834,.047,roof,TILE,12)
	rod(Vector3(0,5.81,0),Vector3(0,6.72,0),.071,BRASS,METAL,6,.037)
	jewel(0,6.76,0,.099,BRASS)
	face([Vector3(.04,6.599,0),Vector3(.04,6.231,0),Vector3(1.13,6.53,.1)],cloth,CLOTH)
	frame=base

func _lens():
	# Fresnel rings, glowing doorway and a pool of light at eye level.
	band(0,0,LENS_Y-.491,.575,.977,light,LIGHT,12)
	for j in 5:band(0,0,LENS_Y-.46+j*.198,.598,.034,IVORY,GLASS,12)
	for side in S:
		var old:=start(Vector3(side*.694,.06,.98),.59*side)
		lantern(0,0,0.,.782)
		frame=old
	for j in 9:
		var a:=(j-4)*.27
		var p:=polar(0,.122,0,1.81,a)
		jewel(p.x,p.y,p.z,.094 if j%2 else .057,light,LIGHT)

func _salvage():
	# A broken raft with a mast stub, a split coffer and a strand of pearls.
	for j in 6:
		var length:=rng.randf_range(1.64,2.4)
		box(rng.randf_range(-.19,.18),-.014,(j-2.5)*.242,length,.149,.22,vary(OAK),WOOD)
	for s in S:box(s*.67,.061,0,.09,.087,1.53,BEAM,WOOD)
	var p:=Vector3(-.821,.015,-.427)
	var q:=p+Vector3(.197,1.931,-.26)
	rod(p,q,.075,BEAM,WOOD,7,.035)
	face([q,q+Vector3(.93,-.308,.143),p.lerp(q,.65)],Color("ff6436"),CLOTH)
	rod(p.lerp(q,.79),Vector3(.87,.098,-.57),.019,IVORY)
	barrel(.857,-.204,.056,.61)
	box(0,.354,.152,1.096,.581,.664,OAK,WOOD)
	box(0,.651,.152,1.159,.084,.712,BRASS,METAL)
	box(0,.701,.152,1.036,.025,.553,DARK,WOOD)
	var old:=start(Vector3(0,.67,-.185))
	frame.basis=frame.basis.rotated(Vector3.RIGHT,-1.8)
	box(0,.05,.334,1.1,.12,.67,OAK,WOOD)
	for s in S:box(s*.43,.05,.334,.109,.162,.703,BRASS,METAL)
	frame=old
	for s in S:box(s*.431,.347,.152,.093,.531,.69,BRONZE,METAL)
	for i in 10:
		var a:=TAU*i/10
		jewel(.373*sin(a),.738+.057*sin(2*a),.158+.228*cos(a),.097,Color("bdfaff"),GLASS)
	for i in 5:jewel(-.33+i*.122,.793-i*.115,.318+i*.063,.078,Color("fff2cc"),LIGHT)
	jewel(.029,.922,.19,.231,Color("68f6fc"),GLASS)
	jewel(.029,1.262,.19,.076,IVORY,LIGHT)

func _pier():
	# Local +X points inland. The boardwalk and its bollards form one surface.
	for j in 27:
		var x:=(j-13)*.306
		box(x,-.022,0,.292,.102,2.29+rng.randf_range(-.054,.058),vary(OAK),WOOD)
	for s in S:
		var last:=Vector3.ZERO
		for j in 4:
			var p:=Vector3(-3.85+j*2.56,.63,s*1.089)
			band(p.x,p.z,-.39,.128,1.111,BEAM,WOOD,7)
			band(p.x,p.z,.52,.148,.096,BRASS,METAL,7)
			if j==0 or j==3:lantern(p.x,p.z,.664,.64)
			else:
				var mid:=p.lerp(last,.5)-Vector3.UP*.233
				rod(last,mid,.037,IVORY,WOOD)
				rod(mid,p,.037,IVORY,WOOD)
			last=p
			if j==1:
				barrel(p.x,p.z*.649,.02,.72)
				barrel(p.x+.41,p.z*.68,.03,.55)
	var old:=start(Vector3(-2.324,-.331,-2.576),-.128,.974)
	_barge()
	frame=old
	rod(Vector3(-3.85,.56,-1.08),Vector3(-3.86,.715,-2.58),.035,OAK)
	rod(Vector3(1.29,.56,-1.08),Vector3(-.61,.714,-2.25),.035,OAK)

func _nets():
	# Sagging fishing net, hanging floats, a blue skiff sail and drying fish.
	for s in S:
		var x:float=s*1.52
		rod(Vector3(x,0,0),Vector3(x,3.54,0),.102,BEAM)
		rod(Vector3(x,.07,-.87),Vector3(x,1.76,0),.078,OAK)
		barrel(s*1.208,.55,0,.81)
		jewel(x,3.63,0,.121,BRASS)
	for i in 13:
		var x:=(i-6)*.25
		var p:=Vector3(x,2.4+.243*x*x,.013)
		rod(p,p-Vector3.UP*1.34,.017,IVORY)
		if i%2==0:jewel(p.x,p.y+.029,p.z,.115,cloth if i%4==0 else IVORY,CLOTH)
		if i%3==1:
			var q:=p-Vector3.UP*.94
			rod(q,q+Vector3.UP*.45,.174,Color("9fbfc3"),METAL,5,.029)
			rod(q,q-Vector3.UP*.218,.174,IRON,METAL,5,.029)
		if i<12:
			var q:=Vector3(x+.25,2.4+.243*(x+.25)*(x+.25),.013)
			for k in 6:rod(p-Vector3.UP*k*.268,q-Vector3.UP*k*.268,.014,IVORY)
			face([p,q,Vector3(q.x,3.48,-.4),Vector3(x,3.48,-.4)],IVORY if i%4<2 else roof,CLOTH)
	rod(Vector3(-1.61,3.48,-.4),Vector3(1.61,3.48,-.4),.065,BRONZE,METAL)

func _derrick():
	band(0,0,.014,1.503,.401,IRON,METAL,10)
	band(0,0,.415,1.34,.11,COPPER,METAL,10)
	var top:=Vector3(-.263,4.529,.01)
	for s in S:
		var p:=Vector3(-.5,.524,s*.726)
		rod(p,top,.218,BRONZE,METAL,5,.13)
		rod(p+Vector3.RIGHT*1.072,top,.131,COPPER,METAL)
	var q:=Vector3(1.597,3.74,.81)
	rod(Vector3(-1.441,3.23,-.52),q,.175,OAK)
	rod(Vector3(-.39,1.82,.12),q,.109,BEAM)
	rod(top,q,.051,BRASS,METAL)
	rod(top,Vector3(-1.441,3.23,-.52),.053,BRASS,METAL)
	_wheel(Vector3(-.62,1.42,.785),.68)
	_wheel(q,.289)
	var hook:=q-Vector3.UP*1.926
	rod(q,hook,.047,IRON,METAL)
	for s in S:rod(hook,hook+Vector3(s*.414,-.54,0),.031,BRASS,METAL)
	box(hook.x,hook.y-.851,hook.z,.824,.593,.764,COPPER,METAL)
	for i in 6:jewel(hook.x+rng.randf_range(-.29,.29),hook.y-.509,hook.z+rng.randf_range(-.23,.23),.149,SOOT)
	flag(-.27,4.436,.175,.84,1.247,cloth)

func _prism():
	# A cluster of faceted, internally lit glass columns.
	_dais()
	for i in 9:
		var a:=TAU*i/8
		var h:=4.329 if i==8 else (2.43 if i%2 else 1.682)
		var r:=.526 if i==8 else .261
		var p:=polar(0,.558,0,.0 if i==8 else .868,a)
		var q:=Vector3(p.x*1.269,p.y+h,p.z*1.269)
		rod(p,q,r,roof.lerp(cloth,.46),GLASS,6,r*.95)
		rod(q,q+Vector3.UP*r*1.422,r*.95,light,GLASS,6,0.)
		rod(q-Vector3.UP*.091,q,r*1.074,BRASS,METAL,6)
		rod(p+Vector3.BACK*r,q+Vector3.BACK*r,.026,light,LIGHT)
	for j in 2:
		var axis:=Basis.from_euler(Vector3(.85,j*PI*.5,0))
		var mid:=Vector3(0,3.33,0)
		for i in 16:
			var p:=mid+axis*polar(0,0,0,1.436,i*PI/8.)
			var q:=mid+axis*polar(0,0,0,1.436,(i+1)*PI/8.)
			rod(p,q,.046,BRASS,METAL)
			if i%4==0:jewel(p.x,p.y,p.z,.117,light,LIGHT)

func _lotus():
	band(0,0,0,1.931,.347,wall,STONE,16)
	band(0,0,.347,1.896,.081,BRASS,METAL,16)
	band(0,0,.428,1.807,.062,WATER_BLUE,WATER,16)
	for i in 12:
		var a:=i*TAU/12
		var p:=polar(0,.537,0,1.339,a)
		band(p.x,p.z,.499,.372,.03,vary(PINE),CLOTH,7)
		jewel(p.x,.633,p.z,.153,cloth,CLOTH)
		var b:=polar(0,.56,0,.191,a)
		var q:=polar(0,1.23,0,.806,a)
		var t:=polar(0,2.29 if i%2 else 1.69,0,.771 if i%2 else 1.34,a)
		var side:=Vector3(cos(a),0,-sin(a))*.362
		face([b,q-side,q],roof,CLOTH)
		face([b,q,q+side],PINE,CLOTH)
		face([q-side,t,q],cloth,CLOTH)
		face([q,t,q+side],cloth.lightened(.47),CLOTH)
		rod(q,t,.023,IVORY,METAL)
	rod(Vector3(0,.5,0),Vector3(0,1.94,0),.214,BRASS,METAL)
	jewel(0,2.117,0,.364,light,LIGHT)

func _belfry():
	band(0,0,.02,1.69,.39,STONE_GREY,STONE,8)
	for s in S:
		for t in S:
			var p:=Vector3(s*.941,.39,t*.889)
			rod(p,p+Vector3.UP*3.48,.174,BEAM,WOOD,6)
			band(p.x,p.z,.428,.216,.33,IRON,METAL,6)
			rod(p+Vector3.UP*2.13,Vector3(0,3.838,p.z),.106,OAK)
		box(.941*s,3.784,0,.32,.214,2.371,OAK,WOOD)
		flag(s*1.164,3.413,.974,.532,2.24,cloth)
	box(0,3.48,0,2.39,.243,.339,OAK,WOOD)
	rod(Vector3(0,1.71,0),Vector3(0,3.526,0),.062,IRON,METAL)
	jewel(0,1.73,0,.198,BRASS)
	ring(0,0,1.978,.787,2.329,.492,BRASS,METAL,12)
	ring(0,0,2.329,.492,3.17,.277,BRONZE,METAL,12)
	band(0,0,1.951,.81,.079,BRASS,METAL,12)
	_roof(1.62,1.415,3.88,1.54)
	lantern(0,1.19,.41,.562)

func _vent():
	band(0,0,.02,1.84,.26,SOOT,STONE,12)
	band(0,0,.28,1.519,.079,light,LIGHT,12)
	for i in 12:
		var a:=i*PI/6.
		var p:=polar(0,.21,0,1.347,a)
		var q:=polar(0,2.617 if i%2 else 1.461,0,1.07,a+.16)
		rod(p,q,.431,vary(wall),STONE,5,.146)
		rod(q,q+Vector3.UP*.43,.146,SOOT,STONE,5,0.)
		rod(p*.72,q*.82,.061,light,LIGHT,4,.012)
	rod(Vector3(0,.316,0),Vector3(0,3.595,0),.786,SOOT,STONE,7,.263)
	for j in 3:band(0,0,2.184+.539*j,.589-.096*j,.106,BRASS,METAL,7)
	jewel(0,4.191,0,.683,light,LIGHT)
	for s in S:rod(Vector3(s*.323,3.27,0),Vector3(s*.896,4.9,0),.197,IRON,METAL,5,.015)
