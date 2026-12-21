extends "res://districts/workshops.gd"

# Square centrepieces. Style selects the neighbouring builders' materials,
# not the identity of the place. Each sculpture is baked to one surface.
const NEIGHBOURS=preload("res://districts/wards.gd")

func _settle(i:int,style:int):
	province=clampi(style,0,NEIGHBOURS.LIST.size()-1)
	var ward:Array=NEIGHBOURS.LIST[province]
	_local(ward[1],ward[3],"satellite"+str(i))
	school=Design.STYLES[province][0]
	aura=Color(Design.STYLES[province][3])

func monument(i:int,style:int)->ArrayMesh:
	_settle(i,style)
	match i:
		0:_humas()
		1:_herald_bell()
		2:_veterans()
		3:_hatred()
		4:_shuifong()
		5:_scarlet()
		6:_blind_king()
		7:_cursed_garden()
		8:_ryazan()
		9:_stanislav()
		10:_mirage()
		11:_violet()
		12:_alchemy()
		13:_gunnar()
		14:_solar_siege()
		15:_eternal()
		16:_celestial()
		17:_drow_jeweller()
		18:_underkingdom()
	return finish()

# A masonry frame, dial or arc in the vertical plane of the facade.
func _rim(p:Vector3,r:float,thick:float,c:Color,m:int,count:=16,arc:=TAU):
	var q:=p+Vector3.RIGHT*r
	for j in count:
		var a:=arc*(j+1)/count
		var v:=p+r*Vector3(cos(a),sin(a),0.)
		rod(q,v,thick,c,m,6)
		q=v

func _stairs(w:float,z:float,count:int,c:Color):
	for j in count:
		var height:=.145*(count-j)
		box(0,height*.5,z+.236*j,w+.184*j,height,.239,c)

# Four castles in relief around a noble house. Higher towers at the rear
# keep all four roofs legible in the low approach view.
func _humas():
	var blue:=Color("285f89")
	box(0,.21,0,5.32,.42,2.96,STONE_GREY)
	box(0,.48,0,5.41,.16,3.03,IVORY)
	box(0,2.05,-.24,3.96,3.02,2.05,wall)
	box(0,2.25,-.24,4.12,.16,2.22,IVORY)
	box(0,3.6,-.24,4.22,.23,2.32,BRASS,METAL)
	var home:=start(Vector3(0,0,-.24))
	_gable(2.07,1.22,3.69,1.54)
	frame=home
	_portal(0,.56,.797,.52,1.57,true)
	_stairs(1.43,1.01,4,IVORY)
	for s in S:
		for rear in [false,true]:
			var h:=4.21 if rear else 5.12
			var x:float=(2.19 if rear else 1.26)*s
			var z:=.98 if rear else -1.142
			band(x,z,.50,.644,h-.49,IVORY,STONE,8)
			for y in [.61,1.93,h-.44]:
				band(x,z,y,.691,.105,BRONZE,METAL,8)
			for a in [-PI*.5,0.,PI*.5,PI]:
				var f:=start(Vector3(x,h-1.82,z),a)
				_portal(0,.04,.646,.158,1.09)
				frame=f
			ring(x,z,h-.16,.655,h,.755,IVORY,STONE,8)
			ring(x,z,h,.79,h+1.37,0.,blue,TILE,8)
			jewel(x,h+1.395,z,.136,BRASS)
			rod(Vector3(x,h+1.36,z),Vector3(x,h+1.84,z),.034,BRASS,METAL)
			face([Vector3(x,h+1.53,z),Vector3(x+.49,h+1.69,z),Vector3(x,h+1.84,z)],ROSE,CLOTH)
		for y in [.81,2.53]:_portal(s*1.029,y,.806,.23,.91)
		band(s*.653,1.09,.55,.101,1.67,IVORY,STONE,7)
	box(0,2.273,1,1.76,.213,.94,IVORY)
	for j in 9:box((j-4)*.191,2.62,1.389,.059,.51,.063,BRONZE,METAL)
	box(0,2.895,1.39,1.71,.073,.094,BRASS,METAL)
	flag(0,4.34,1.242,1.06,1.35,blue)
	for x in [-.31,.31]:
		for y in [3.57,4.02]:
			box(x,y,1.367,.168,.264,.03,IVORY)
			box(x,y+.142,1.367,.24,.08,.03,BRASS,METAL)

# The caller stands below a suspended bronze bell, between two war trumpets.
func _herald_bell():
	band(0,0,0,1.63,.29,wall,STONE,12)
	band(0,0,.29,1.49,.31,OAK,WOOD,12)
	band(0,0,.60,1.5,.071,BRASS,METAL,12)
	_stairs(1.56,1.18,4,STONE_GREY)
	for s in S:
		var x:float=s*1.46
		for e in S:
			var foot:=Vector3(x,.02,e*1.16)
			var head:=Vector3(x,4.77,e*.24)
			rod(foot,head,.24,BEAM,WOOD,4,.157)
			band(x,foot.z,0,.339,.48,wall,STONE,6)
			band(x,foot.z,.47,.348,.09,BRASS,METAL,6)
			rod(foot.lerp(head,.52),Vector3(x*.45,4.54,0),.103,OAK)
		box(x,4.013,0,.38,.19,1.29,BRONZE,METAL)
		box(x,4.36,.756,.33,.43,.143,BRASS,METAL)
		flag(s*2.142,4.573,0,.93,2.63,cloth)
		var p:=Vector3(x*.56,1.35,1.04)
		var q:=Vector3(s*2.34,2.165,1.28)
		rod(p,q,.075,BRASS,METAL,7,.153)
		rod(p.lerp(q,.66),q,.17,BRASS,METAL,8,.437)
		rod(q,q+(q-p).normalized()*.066,.45,BRONZE,METAL,8,.017)
		rod(Vector3(x,.35,.82),p.lerp(q,.42),.079,BRONZE,METAL)
	box(0,4.665,0,5.64,.322,.578,BEAM,WOOD)
	box(0,4.878,0,5.82,.11,.727,BRASS,METAL)
	for s in S:
		rod(Vector3(0,5.91,0),Vector3(s*2.49,4.74,0),.153,OAK)
		rod(Vector3(0,5.91,0),Vector3(s*.85,4.83,0),.094,BEAM)
	jewel(0,5.9,0,.24,BRASS)
	band(0,0,3.83,.131,.72,IRON,METAL,8)
	ring(0,0,3.75,.603,4.13,.162,BRASS,METAL,14)
	ring(0,0,2.791,.805,3.75,.603,Color("ba793d"),METAL,14)
	ring(0,0,2.437,1.169,2.791,.805,BRASS,METAL,14)
	band(0,0,2.316,1.179,.136,BRONZE,METAL,14)
	for y in [2.852,3.659]:band(0,0,y,.84-(y-2.85)*.24,.062,BRASS,METAL,14)
	_medal(Vector3(0,3.25,.753),.24,BRASS,METAL,8)
	jewel(0,2.219,0,.265,IRON)
	rod(Vector3(0,2.175,0),Vector3(.52,1.12,.527),.034,IVORY)
	box(0,1.048,1.031,.48,.784,.39,BEAM,WOOD)
	box(0,1.444,1.031,1.024,.097,.61,OAK,WOOD)
	box(0,1.501,1.024,.68,.03,.472,IVORY,CLOTH)
	for x in [-.35,.35]:rod(Vector3(x,1.539,.77),Vector3(x,1.539,1.29),.07,IVORY,CLOTH,8)

# Portal hall behind a cut-away arena. Slots run through the merlons.
func _veterans():
	var fire:=Color("ffbc5e")
	var p:=Vector3(0,2.452,-.781)
	var gleam:=Color("8bdbf9")
	for s in S:
		var x:float=s*2.088
		box(x,2.229,-.816,1.305,4.462,1.83,wall)
		box(x,4.449,-.816,1.5,.289,2.021,STONE_GREY)
		for j in [-1,0,1]:
			box(x+j*.554,4.81,-.816,.368,.578,1.893,wall)
		for y in [1.92,3.35]:
			box(x,y,.124,.137,.832,.059,DARK)
			box(x,y+.12,.125,.399,.125,.061,DARK)
			box(x,y-.49,.148,.613,.108,.175,IVORY)
		flag(x,1.47,.198,.742,1.17,cloth)
	box(0,2.583,-1.533,3.408,5.126,.451,wall)
	box(0,5.162,-1.533,3.735,.187,.726,IVORY)
	for j in 6:box((j-2.5)*.656,5.47,-1.541,.371,.537,.635,wall)
	_medal(p,1.701,IRON,METAL,24)
	_rim(p,1.794,.176,BRONZE,METAL,24)
	_rim(p,1.551,.099,fire,LIGHT,24)
	for j in 6:
		var c:=Color("1b4676").lerp(gleam,j*.176)
		_medal(p+Vector3.BACK*(.021+j*.045),1.492-.237*j,c,GLASS if j<5 else LIGHT,24)
	for j in 12:
		var a:=j*PI/6
		var v:=p+Vector3(cos(a),sin(a),0)*1.784
		jewel(v.x,v.y,v.z+.116,.134,fire if j%3 else SNOW,LIGHT)
		var b:=a+.92
		rod(v.lerp(p,.239)+Vector3.BACK*.165,p+Vector3(cos(b)*.447,sin(b)*.447,.25),.034,gleam,LIGHT,5,.014)
	band(0,0,0,1.979,.292,STONE_GREY,STONE,20)
	band(0,0,.292,1.861,.079,BRASS,METAL,20)
	band(0,0,.371,1.743,.035,Color("ca9567"),STONE,20)
	for s in S:
		for j in 5:
			var a:float=s*(.62+.294*j)
			var v:=polar(0,.24,0,1.867,a)
			band(v.x,v.z,0,.117,.995,BEAM,WOOD,6)
			jewel(v.x,1.,v.z,.125,BRASS)
			if j:
				for h in [.542,.89]:
					rod(polar(0,h,0,1.867,a),polar(0,h,0,1.867,a-.294*s),.041,OAK)

# An iron-clad barricade cut to resemble the keep's humanoid defenders.
func _hatred():
	var basalt:=Color("453742")
	var ember:=Color("ff5d24")
	band(0,0,0,1.872,.342,basalt,STONE,12)
	band(0,0,.342,1.815,.183,BRONZE,METAL,12)
	for i in 13:
		var x:float=(i-6)*.387
		var h:float=rng.randf_range(2.702,4.61)
		var z:=absf(x)*.393-1.428
		var q:=Vector3(1.114*x,h,z-.23)
		rod(Vector3(x,0,z),q,.292,vary(BEAM),WOOD,6,.274)
		rod(q,q+Vector3(.113*x,.772,-.01),.273,OAK,WOOD,6,0.)
		rod(q-Vector3.UP*.256,q-Vector3.UP*.061,.296,IRON,METAL,6)
	for s in S:
		for y in [.783,1.773,2.971]:
			rod(Vector3(0,y,-1.09),Vector3(2.613*s,y,-.147),.186,BRONZE,METAL)
		rod(Vector3(.68*s,.17,.286),Vector3(2.816*s,4.587,-.12),.147,IRON,METAL,6)
		rod(Vector3(2.41*s,3.634,-.024),Vector3(2.976*s,5.132,-.184),.312,IVORY,STONE,5,0.)
	var skin:=Color("776550")
	ring(0,0,.454,1.231,1.393,1.712,basalt,STONE,10)
	ring(0,0,1.393,1.712,2.847,1.359,skin,STONE,10)
	ring(0,0,2.847,1.359,3.835,1.497,skin,STONE,10)
	ring(0,0,3.835,1.497,4.528,.926,IRON,METAL,10)
	ring(0,0,4.528,.926,4.897,.38,basalt,STONE,10)
	band(0,0,3.764,1.566,.213,BRONZE,METAL,10)
	band(0,0,4.818,.527,.18,BRASS,METAL,10)
	ring(0,0,4.99,.436,6.18,0.,IRON,METAL,7)
	box(0,1.835,1.282,2.13,.728,.61,SOOT)
	box(0,1.437,1.487,1.813,.243,.425,skin)
	for j in 7:
		var x:float=(j-3)*.238
		ring(x,1.661,1.927,.014,2.222,.135,IVORY,STONE,5)
		ring(x,1.633,1.511,.136,1.772,.014,IVORY,STONE,5)
	for s in S:
		var p:=Vector3(s*.699,3.02,1.254)
		_medal(p,.393,DARK,STONE,8)
		_medal(p+Vector3.BACK*.075,.225,ember,LIGHT,8)
		box(p.x,p.y,1.354,.093,.341,.065,SOOT)
		rod(Vector3(s*.13,3.174,1.49),Vector3(s*1.327,3.553,1.11),.287,basalt,STONE,5,.172)
		rod(Vector3(s*1.368,2.387,.508),Vector3(s*.746,2.52,1.393),.487,skin,STONE,5,.273)
		for z in [-.85,.02,.85]:jewel(s*(1.583-.31*absf(z)),3.854,z,.139,BRASS)
		var root:=Vector3(s*1.124,1.39,1.234)
		var tip:=Vector3(s*1.345,2.254,1.614)
		rod(root,tip,.298,IVORY,STONE,7,.201)
		rod(tip,Vector3(s*1.273,2.892,1.87),.201,IVORY,STONE,7,0.)
		band(root.x,root.z,1.317,.335,.203,BRONZE,METAL,7)
		var base:=Vector3(1.171*s,3.777,.124)
		var mid:=Vector3(2.096*s,4.297,.189)
		rod(base,mid,.548,BRONZE,METAL,7,.352)
		rod(mid,Vector3(s*2.443,5.717,.246),.352,IVORY,STONE,7,0.)
	rod(Vector3(0,3.596,1.366),Vector3(0,2.492,1.61),.194,skin,STONE,5,.404)
	for s in S:jewel(s*.196,2.463,1.791,.101,SOOT,STONE)

func _paper_lamp(p:Vector3,col:Color):
	band(p.x,p.z,p.y-.367,.104,.118,BRASS,METAL,8)
	ring(p.x,p.z,p.y-.257,.135,p.y-.143,.213,col,LIGHT,8)
	band(p.x,p.z,p.y-.143,.213,.287,col,LIGHT,8)
	ring(p.x,p.z,p.y+.142,.213,p.y+.258,.139,col,LIGHT,8)
	band(p.x,p.z,p.y+.253,.137,.068,BRONZE,METAL,8)
	for s in S:band(p.x,p.z,p.y+s*.133,.218,.017,ROSE,CLOTH,8)
	ring(p.x,p.z,p.y-.694,.062,p.y-.368,.019,ROSE,CLOTH,5)

# Seven lanterns, the ornate courtyard and the bars of the work cellars.
func _shuifong():
	roof=Color("146661")
	var red:=Color("ae3521")
	box(0,.3,0,5.227,.616,2.84,STONE_GREY)
	box(0,.654,0,5.43,.125,2.966,IVORY)
	box(0,1.861,-.716,4.22,2.29,.526,wall)
	box(0,1.538,-.427,2.371,1.638,.19,SOOT)
	for j in 9:box((j-4)*.264,1.544,-.233,.091,1.635,.091,IRON,METAL)
	for j in [-1,1]:
		box(0,1.532+j*.421,-.214,2.371,.092,.129,BRONZE,METAL)
		for k in [-1,1]:
			var x:float=j*(1.313 if k==1 else 2.138)
			band(x,.492,.686,.243,.257,IVORY,STONE,8)
			band(x,.492,.943,.179,2.032,red,WOOD,8)
			for y in [.969,2.72]:band(x,.492,y,.202,.113,BRASS,METAL,8)
			box(x,2.893,.492,.611,.197,.646,BEAM,WOOD)
		box(1.894*j,1.68,-.38,.653,1.688,.181,roof,TILE)
		trim(1.894*j,1.68,-.261,.54,1.354,BRASS)
	_pagoda(2.822,1.772,3.009,1.396)
	box(0,4.33,0,2.68,1.353,1.764,red,WOOD)
	for k in 7:
		var x:float=(k-3)*.699
		rod(Vector3(x,3.,1.309),Vector3(x,2.681,1.309),.022,BEAM)
		_paper_lamp(Vector3(x,2.389,1.309),Color("ff682c") if k%2==0 else Color("ffcc5c"))
		box((k-3)*.356,4.457,.89,.269,.686,.072,Color("ffb549"),GLASS)
		box((k-3)*.356,4.457,.949,.042,.731,.04,BEAM,WOOD)
	for h in [4.128,4.483,4.817]:box(0,h,.946,2.646,.051,.043,BRONZE,METAL)
	_pagoda(1.986,1.372,4.997,1.24)
	jewel(0,6.71,0,.14,BRASS)
	for s in S:
		for j in 4:box(s*(.887+j*.496),1.038,1.339,.094,.684,.094,red,WOOD)
		box(s*1.637,1.389,1.339,1.848,.113,.127,BRONZE,METAL)
	_stairs(1.21,1.212,4,STONE_GREY)

# Fort put up for auction. The standard and gavel stand on the old rampart.
func _scarlet():
	var red:=Color("cd1a28")
	var ruby:=Color("891824")
	for j in 3:
		var piece:=start(Vector3((j-1)*1.704,0,absf(j-1)*.431-.892),-(j-1)*.439)
		box(0,1.083,0,1.997,2.175,1.433,Color("733e3d"))
		for k in 4:
			box(0,.311+k*.502,.714,2.003,.464,.177,vary(ruby),STONE)
		box(0,2.184,0,2.031,.244,1.702,SOOT,METAL)
		for x in [-.696,0.,.696]:
			box(x,2.565,.539,.468,.562,.522,red)
			box(x,2.869,.539,.507,.081,.57,IRON,METAL)
		for x in [-.72,.72]:
			box(x,1.078,.81,.178,2.127,.244,BRONZE,METAL)
			for y in [.382,1.726]:jewel(x,y,.929,.089,BRASS)
		if j!=1:flag(0,2.176,.997,.961,1.855,red)
		frame=piece
	for j in 3:
		var x:float=(j-1)*1.704
		var y:float=6.373 if j==1 else 4.728
		var z:float=-.764 if j==1 else -.284
		band(x,z,2.23,.073,y-2.19,BRONZE,METAL,7)
		ring(x,z,y,.196,y+.581,0.,BRASS,METAL,6)
		var w:=1.553 if j==1 else .892
		flag(x,y-.059,z+.107,w,3.19 if j==1 else 1.721,red)
		for s in S:
			rod(Vector3(x+.425*w*s,y-.13,z+.198),Vector3(x+.425*w*s,y-1.322,z+.198),.035,BRASS,METAL)
			if j==1:
				rod(Vector3(x,y-1.172,z+.267),Vector3(.314*s,y-.654,z+.267),.057,IVORY,METAL)
				rod(Vector3(x,y-1.172,z+.267),Vector3(.314*s,y-1.642,z+.267),.057,IVORY,METAL)
	band(0,1.013,0,.911,.364,SOOT,STONE,12)
	band(0,1.013,.364,.831,.112,BRASS,METAL,12)
	band(0,1.013,.476,.754,.175,OAK,WOOD,12)
	var p:=Vector3(-.246,1.381,1.026)
	var axis:=Vector3(-.217,.976,0)
	rod(p,p+Vector3(2.153,.478,.106),.115,OAK,WOOD,8)
	rod(p-axis*.538,p+axis*.538,.431,BEAM,WOOD,10)
	for s in S:
		rod(p+axis*s*.419,p+axis*s*.631,.491,BRASS,METAL,10)
		rod(p+axis*s*.582,p+axis*s*.674,.412,BRONZE,METAL,10,.021)
	for k in 16:
		var v:=polar(0,0,1.014,1.119+rng.randf_range(0,.41),k*TAU/16.)
		v.z=clampf(v.z,.383,1.789)
		band(v.x,v.z,0,.145,rng.randf_range(.117,.39),BRASS,METAL,8)

# A neutral exchange beneath the blindfolded king and even scales.
func _blind_king():
	var marble:=Color("a2a9bc")
	var purple:=Color("4d316d")
	band(0,0,0,1.754,.356,SOOT,STONE,10)
	band(0,0,.356,1.623,.125,BRASS,METAL,10)
	ring(0,0,.481,1.491,1.833,1.183,IRON,STONE,10)
	band(0,0,1.833,1.537,.227,marble,STONE,10)
	ring(0,-.197,2.06,1.478,2.613,1.716,purple,CLOTH,10)
	ring(0,-.197,2.613,1.716,3.547,.527,purple,CLOTH,10)
	ring(0,-.197,2.842,.48,3.957,.986,marble,STONE,10)
	ring(0,-.197,3.957,.986,4.879,.863,marble,STONE,10)
	ring(0,-.197,4.879,.863,5.371,.021,marble,STONE,10)
	for s in S:
		for k in 4:
			var p:=polar(0,4.687,-.197,.878,s*(1.15+k*.38))
			rod(p,p+Vector3(.241*s,-1.77,-.127),.254,SOOT,STONE,6,.084)
		rod(Vector3(0,3.657,.499),Vector3(.436*s,3.494,.47),.13,SOOT,STONE,6,.039)
		rod(Vector3(0,2.418,1.43),Vector3(1.277*s,2.744,.979),.119,BRASS,METAL,7)
	for j in 5:
		var x:float=(j-2)*.173
		rod(Vector3(x,3.511,.466),Vector3(x*.793,2.822+absf(x),.911),.172,IRON,STONE,5,.029)
	rod(Vector3(0,4.322,.705),Vector3(0,3.817,.935),.111,marble,STONE,5,.216)
	band(0,-.197,3.993,1.017,.411,SOOT,CLOTH,12)
	for h in [3.991,4.367]:band(0,-.197,h,1.025,.042,BRONZE,METAL,12)
	band(0,-.197,4.628,1.083,.345,BRASS,METAL,12)
	for j in 12:
		var a:=j*TAU/12.
		var p:=polar(0,4.825,-.197,1.047,a)
		var q:=polar(0,5.689+.36*cos(3*a),-.197,1.274,a)
		rod(p,q,.273,BRASS,METAL,5,.036)
		jewel(q.x,q.y,q.z,.113,Color("9f69dc"),GLASS)
		jewel(p.x,p.y,p.z,.148,purple,GLASS)
	box(0,2.423,1.434,5.029,.119,.128,BRASS,METAL)
	jewel(0,2.417,1.516,.261,Color("bb7bdf"),GLASS)
	for s in S:
		var x:float=2.201*s
		band(x,-.343,0,.373,.267,SOOT,STONE,8)
		band(x,-.343,.221,.067,3.065,IRON,METAL,6)
		ring(x,-.343,3.231,.191,3.895,0.,IVORY,METAL,5)
		var p:=Vector3(x,1.355,-.274)
		_medal(p,.699,BRASS,METAL)
		_medal(p+Vector3.BACK*.03,.584,IRON,METAL)
		jewel(x,1.355,-.195,.276,BRONZE)
		for j in 3:
			rod(Vector3(x,2.416,1.433),polar(x,1.271,1.433,.572,j*TAU/3),.024,BRASS,METAL)
		ring(x,1.433,1.019,.137,1.27,.574,BRASS,METAL,10)
		band(x,1.433,1.267,.574,.031,BRONZE,METAL,10)

func _rosebush(p:Vector3,r:float):
	jewel(p.x,p.y,p.z,r,vary(PINE),FOLIAGE)
	for i in 5:
		var q:=polar(p.x,p.y+r*.43,p.z,r*.68,i*TAU/5.)
		jewel(q.x,q.y,q.z,r*.493,vary(Color("50714d")),FOLIAGE)
		if i%2==0:jewel(q.x,q.y+.296*r,q.z,r*.247,Color("bf365e"),CLOTH)

# The garden has grown right through the broken palace window.
func _cursed_garden():
	var pale:=Color("a394b6")
	box(0,.179,0,5.613,.361,2.941,roof)
	box(0,.388,0,5.749,.136,3.11,pale)
	box(0,.477,0,5.468,.052,2.763,Color("41413d"))
	box(0,2.411,-1.196,3.822,4.083,.463,wall)
	_portal(0,.445,-.928,1.451,4.742,true)
	_medal(Vector3(0,3.852,-.796),.844,SOOT,STONE)
	for j in 9:
		var a:=j*TAU/9.
		var v:=Vector3(cos(a),sin(a),0.)
		var p:=Vector3(0,3.852,-.752)
		_medal(p+v*.514,.155,Color("d04d89") if j%2 else light,GLASS,8)
		rod(p+v*.221,p+v*.322,.052,BRONZE,METAL)
		rod(p+v*.711,p+v*.824,.052,BRONZE,METAL)
	_rim(Vector3(0,3.852,-.713),.827,.067,pale,STONE)
	jewel(0,3.852,-.676,.262,light,LIGHT)
	for s in S:
		var x:float=s*1.786
		var h:=5.271 if s>0 else 3.816
		band(x,-1.103,.377,.384,h-.39,pale,STONE,8)
		band(x,-1.103,h-.244,.482,.268,roof,STONE,8)
		if s>0:ring(x,-1.103,h,.428,6.58,0.,roof,TILE,8)
		else:ring(x,-1.103,h,.359,h+.369,.193,pale,STONE,5)
		rod(Vector3(0,5.47,-1.103),Vector3(x,4.215,-1.103),.328,pale,STONE)
		rod(Vector3(0,5.759,-1.103),Vector3(x,4.504,-1.103),.184,roof,TILE)
		var p:=Vector3(2.082*s,.494,.321)
		for j in 7:
			var q:=p+Vector3(-.21*s+sin(j*2.)*.261,.72,-.154)
			rod(p,q,.234-.027*j,BEAM,WOOD,6,.211-.027*j)
			var v:=p.lerp(q,.647)
			var branch:=v+Vector3(s*(.868 if j%2 else -.761),.56,.073)
			rod(v,branch,.093,BEAM,WOOD,5,.026)
			rod(branch,branch+Vector3(-.098*s,.431,.06),.052,BEAM,WOOD,5,.01)
			if j%2==0:_rosebush(branch,.417)
			if j%3==0:_rosebush(q,.338)
			p=q
		for j in 5:
			_rosebush(Vector3((.934+j*.411)*s,.596+.134*sin(j),1.146),.473)
		for j in 4:
			var v:=Vector3((.995+j*.417)*s,.568,1.547)
			rod(v,v+Vector3.UP*(.497+j*.133),.047,IRON,METAL)
			jewel(v.x,v.y+.497+j*.133,v.z,.094,BRASS)
		rod(Vector3(.948*s,.913,1.547),Vector3(2.283*s,1.33,1.547),.049,IRON,METAL)
	for j in 5:
		var before:=start(Vector3(.063*sin(j),.509,j*.413-.482),.123*sin(j*2.))
		box(0,0,0,1.322,.068,.379,vary(pale))
		frame=before
	_stairs(1.552,1.405,3,pale)

# Two concentric shield edges over the drawbridge and siege batteries.
func _ryazan():
	var marble:=Color("e0e5e4")
	var blue:=Color("83ddff")
	box(0,2.216,-1.271,5.368,4.443,.998,marble)
	box(0,4.471,-1.271,5.609,.223,1.154,IRON)
	for i in 10:box((i-4.5)*.566,4.777,-1.272,.341,.566,1.087,marble)
	_portal(0,.435,-.755,.956,3.329,true)
	for s in S:
		var x:float=1.921*s
		box(x,1.047,.169,1.567,2.091,2.591,marble)
		for y in [.287,1.834,2.12]:box(x,y,.169,1.653,.126,2.656,IRON)
		var f:=start(Vector3(x,2.189,.224),s*.164,.849)
		_ballista()
		frame=f
		flag(x,1.799,1.544,1.102,1.521,cloth)
		band(x,-1.271,4.507,.041,1.579,BRASS,METAL,5)
		face([Vector3(x,5.377,-1.271),Vector3(x+s*.912,5.709,-1.271),Vector3(x,6.046,-1.271)],cloth,CLOTH)
		jewel(x,6.083,-1.271,.096,BRASS)
		var q:=Vector3(s*.901,3.392,-.666)
		var p:=Vector3(s*.901,.534,1.759)
		rod(p,q,.054,IRON,METAL,6)
		for j in 14:
			var v:=p.lerp(q,j/14.)
			jewel(v.x,v.y,v.z,.074,BRONZE)
		rod(Vector3(s*.87,.214,-.656),Vector3(s*.87,.214,1.758),.131,BEAM)
	for j in 10:box(0,.348,-.555+.241*j,1.987,.177,.217,vary(OAK),WOOD)
	for j in 2:
		var p:=Vector3(0,3.417,-.311+j*.212)
		_rim(p,2.719+j*.202,.042,blue if j else Color("59a3da"),LIGHT,24,PI)
		for k in 13:
			var v:=p+Vector3(cos(k*PI/12),sin(k*PI/12),0)*(2.719+j*.202)
			jewel(v.x,v.y,v.z,.074,blue,LIGHT)
	for s in S:
		for j in 2:
			var x:float=s*(2.719+j*.202)
			var z:float=-.311+j*.212
			rod(Vector3(x,0,z),Vector3(x,3.455,z),.039,blue,LIGHT)

func _vial(x:float,y:float,z:float,c:Color,size:float):
	var before:=start(Vector3(x,y,z),0.,size)
	ring(0,0,0,.153,.22,.258,c,GLASS,7)
	ring(0,0,.22,.258,.446,.083,c,GLASS,7)
	band(0,0,.442,.073,.163,c,GLASS,7)
	band(0,0,.576,.099,.066,BRASS,METAL,7)
	frame=before

# A cutaway of an apothecary's shop from the street of little door bells.
func _stanislav():
	var green:=Color("21735b")
	var wine:=Color("883145")
	var liquids:=[Color("d45347"),Color("6fdacc"),Color("89bf48"),Color("b781dc"),Color("f4b14a")]
	box(0,.182,0,5.363,.362,3.267,OAK,WOOD)
	box(0,2.033,-1.163,5.133,3.493,.317,BEAM,WOOD)
	roof=wine
	_gable(2.794,1.739,3.76,1.823)
	for j in 5:
		var x:float=j*1.231-2.462
		box(x,2.062,-.731,.104,3.414,.524,OAK,WOOD)
		if j%2==0:box(x,2.061,1.047,.159,3.392,.191,BEAM,WOOD)
		if j==4:continue
		for k in 4:
			var y:=.743+k*.723
			box(x+.611,y,-.73,1.21,.102,.588,OAK,WOOD)
			for b in 3:
				_vial(x+.234+.377*b,y+.059,-.691,liquids[(j+k*3+b)%5],rng.randf_range(.539,.86))
	for s in S:
		var x:float=s*1.263
		box(x,.971,1.087,2.121,1.157,.817,green,WOOD)
		box(x,1.547,1.087,2.289,.147,.941,OAK,WOOD)
		for j in 4:_vial(x-.806+j*.517,1.623,1.165,liquids[(j+1)%5],rng.randf_range(.686,1.156))
		for h in [.472,1.401]:box(x,h,1.503,2.112,.088,.087,BRASS,METAL)
		trim(x,.947,1.534,1.156,.837,BRASS)
	for j in 12:
		var x:float=-2.538+j*.423
		var c:=green if j%2==0 else IVORY
		face([Vector3(x,3.054,1.771),Vector3(x+.423,3.054,1.771),Vector3(x+.423,3.71,.591),Vector3(x,3.71,.591)],c,CLOTH)
		box(x+.211,2.948,1.766,.421,.227,.054,c,CLOTH)
		if j%2:
			var v:=x+.187
			rod(Vector3(v,2.943,1.73),Vector3(v,2.65,1.73),.022,BRONZE,METAL)
			ring(v,1.735,2.451,.169,2.747,.041,BRASS,METAL,8)
			jewel(v,2.423,1.735,.056,BRONZE)
	_medal(Vector3(0,4.397,1.822),.778,BRASS,METAL)
	_medal(Vector3(0,4.397,1.835),.687,green,WOOD)
	_vial(0,3.937,1.559,Color("ffb334"),1.589)

# A rainbow fountain that promises water, beside the false rescue beacon.
func _mirage():
	var hues:=[Color("ff7b6b"),Color("ffd462"),Color("a8e872"),Color("4ee6c8"),Color("51c8ff"),Color("849dff"),Color("d99aff")]
	var old:=start(Vector3(0,0,-.05))
	band(0,0,0,1.897,.214,wall,STONE,16)
	band(0,0,.214,1.741,.381,Color("ba7743"),STONE,16)
	band(0,0,.595,1.817,.138,BRASS,METAL,16)
	band(0,0,.733,1.681,.028,WATER_BLUE,WATER,16)
	ring(0,0,.758,.626,2.092,.183,wall,STONE,10)
	ring(0,0,1.986,.247,2.298,.954,BRASS,METAL,14)
	band(0,0,2.293,.958,.076,Color("41a8ec"),WATER,14)
	for i in 14:
		var a:=i*TAU/14.
		var c:Color=hues[i%7].darkened(.329)
		var p:=polar(0,2.337,0,.284,a)
		var high:=4.036+.191*sin(i*2.47) if i%2==0 else 1.656
		var outset:=1.186 if i%2==0 else 1.481
		for j in range(1,15):
			var t:=j/14.
			var q:=polar(0,2.337+4*t*(1.-t)*high,0,.284+t*outset,a+.476*t)
			rod(p,q,.093-.062*t,c,LIGHT if i%2==0 else GLASS,5,.087-.063*t)
			if j%4==0:jewel(q.x,q.y,q.z,.081,c,LIGHT)
			p=q
		rod(p,p-Vector3.UP*1.621,.036,c,GLASS,5,.018)
		var v:=polar(0,2.342,0,.88,a)
		rod(v,v+Vector3(v.x*.19,-1.622,v.z*.19),.071,WATER_BLUE,WATER,6,.042)
	for i in 24:
		var p:=polar(0,rng.randf_range(3.393,6.961),0,rng.randf_range(.292,1.241),i*2.397)
		jewel(p.x,p.y,p.z,rng.randf_range(.037,.102),hues[i%7],LIGHT)
	frame=old

func _striped_beacon():
	start(Vector3.ZERO,0.,.571)
	var x:=0.
	band(x,0,0,1.016,.173,BRONZE,METAL,12)
	band(x,0,.171,.891,.087,Color("ffd352"),LIGHT,12)
	band(x,0,.257,.804,.046,wall,STONE,12)
	for i in 11:band(x,-.468,.297+i*.307,.216,.308,IVORY if i%2 else ROSE,STONE,8)
	band(x,-.468,3.671,.398,.143,BRASS,METAL,8)
	_medal(Vector3(x,1.791,-.186),.485,BRONZE,METAL)
	_medal(Vector3(x,1.791,-.163),.412,SOOT,METAL)
	for s in S:
		var v:=Vector3(x+.214*s,1.867,-.133)
		rod(Vector3(x,2.159,-.133),v,.049,Color("ff3530"),LIGHT)
		rod(Vector3(x,1.454,-.133),v,.049,Color("ff3530"),LIGHT)
	_rim(Vector3(x,4.636,-.468),.571,.041,Color("ffd768"),LIGHT)
	jewel(x,4.636,-.468,.441,Color("88edff"),LIGHT)

func _violet():
	var lavender:=Color("be87ff")
	var core:=Color("753ee1")
	var alloy:=Color("a4c9e3")
	var base:=Color("372d58")
	var streak:=Color("fad8ff")
	band(0,0,0,1.974,.186,base,STONE,20)
	band(0,0,.186,1.864,.084,lavender,LIGHT,20)
	band(0,0,.27,1.774,.108,IRON,METAL,20)
	for j in 12:
		var t:=start(Vector3.ZERO,j*PI/6)
		box(0,.387,1.448,.064,.019,.377,streak,LIGHT)
		frame=t
	for j in 7:
		var x:float=(j-3)*.624
		var h:float=4.836-absf(x)*.867
		var z:float=-1.162+absf(x)*.36
		band(x,z,.291,.429,h,base,METAL,6)
		ring(x,z,h+.291,.431,h+1.403,0.,alloy,METAL,6)
		band(x,z+.096,.336,.391,h,lavender,GLASS,6)
		rod(Vector3(x,.472,z+.512),Vector3(x,h+.256,z+.512),.027,streak,LIGHT)
	for s in S:
		var x:float=2.117*s
		band(x,.117,0,.541,.553,alloy,METAL,6)
		ring(x,.117,.541,.512,4.124,.359,core,METAL,6)
		ring(x,.117,4.124,.361,5.431,0.,lavender,GLASS,6)
		for y in [.608,3.862]:band(x,.117,y,.541,.139,alloy,METAL,6)
		var hilt:=Vector3(1.141*s,1.341,.853)
		var tip:=Vector3(-1.045*s,3.661,.853+.132*s)
		var axis:=(tip-hilt).normalized()
		var guard:=Vector3(axis.y,-axis.x,0)
		rod(hilt,tip,.213,alloy,METAL,4,.029)
		rod(hilt+Vector3.BACK*.134,tip,.042,streak,LIGHT,5,.011)
		rod(hilt,hilt-axis*.711,.076,base,METAL,7)
		rod(hilt-guard*.421,hilt+guard*.421,.094,BRASS,METAL,7)
		var pommel:=hilt-axis*.729
		jewel(pommel.x,pommel.y,pommel.z,.162,lavender,LIGHT)
	# Sparse luminous ribs preserve the view of the duel and paired blades.
	for j in 6:
		var t:=start(Vector3(0,0,-.162),j*PI/6.)
		frame.basis=frame.basis.scaled(Vector3(1.,1.,.622))
		_rim(Vector3(0,3.465,0),2.782,.034,lavender if j%2 else core,LIGHT,16,PI)
		frame=t
	jewel(0,6.307,-.162,.373,streak,LIGHT)
	trim(0,4.107,.481,1.063,1.517,streak)

# Low-poly ovals for sculpture with separate latitude and longitude spans.
func _oval(p:Vector3,extent:Vector3,c:Color,m:int,n:=10):
	var old:=start(p)
	frame.basis=frame.basis.scaled_local(extent)
	for j in 6:
		var a:float=(j-3)*PI/6
		var b:float=a+PI/6
		ring(0,0,sin(a),maxf(.002,cos(a)),sin(b),maxf(0.,cos(b)),c,m,n)
	frame=old

# Memorial to the siege by elephants. The howdah carries an alembic.
func _alchemy():
	var hide:=Color("7f8796")
	var crimson:=Color("952d37")
	var turquoise:=Color("248c9b")
	var elixir:=Color("45c19f")
	box(0,.133,0,5.542,.272,2.677,STONE_GREY)
	box(0,.286,0,5.641,.08,2.739,BRASS,METAL)
	box(0,.386,0,5.444,.12,2.551,Color("474971"))
	_oval(Vector3(-.691,2.464,0),Vector3(1.62,1.185,1.092),hide,METAL,12)
	for s in S:
		for k in S:
			var x:float=-.722+k*.953
			var foot:=Vector3(x+s*.18,.467,s*.633)
			var knee:=Vector3(x-.103,1.548,s*.571)
			var hip:=Vector3(x,2.573,s*.462)
			rod(foot,knee,.397,hide,METAL,8,.36)
			rod(knee,hip,.364,hide,METAL,8,.557)
			band(foot.x,foot.z,.454,.423,.216,hide,METAL,8)
			band(foot.x,foot.z,.728,.413,.097,BRASS,METAL,8)
			for j in 3:
				var toe:=polar(foot.x,.518,foot.z,.366,.589+j*.729)
				jewel(toe.x,toe.y,toe.z,.099,IVORY,METAL)
		var z:float=s*1.046
		box(-.794,2.867,z,1.78,1.448,.109,crimson,CLOTH)
		box(-.794,2.847,z+s*.065,1.528,1.138,.074,turquoise,CLOTH)
		for i in 5:
			var x:float=-1.491+.351*i
			rod(Vector3(x,2.271,z),Vector3(x,1.923,z),.033,BRASS,METAL)
			jewel(x,1.951,z,.106,BRASS)
		trim(-.794,2.861,z+s*.151,1.189,1.001,BRASS)
		var p:=Vector3(.717,2.633,.741*s)
		var q:=Vector3(1.821,2.033,s*.798)
		rod(p,q,.179,IVORY,METAL,8,.106)
		rod(q,Vector3(2.537,2.138,s*.776),.109,IVORY,METAL,8,0.)
		_oval(Vector3(.473,2.89,s*.801),Vector3(.584,.836,.239),hide,METAL)
		_oval(Vector3(.467,2.948,s*.977),Vector3(.433,.607,.094),Color("b58276"),METAL)
		_oval(Vector3(1.318,3.125,s*.632),Vector3(.138,.11,.064),SOOT,STONE,6)
		jewel(1.35,3.136,s*.69,.051,IVORY,GLASS)
		rod(Vector3(.451,2.597,1.092*s),Vector3(.451,2.278,1.092*s),.039,BRASS,METAL)
		jewel(.451,2.29,1.092*s,.122,BRASS)
	_oval(Vector3(1.007,3.007,0),Vector3(.911,.893,.79),hide,METAL,12)
	_oval(Vector3(.937,3.641,0),Vector3(.746,.406,.667),crimson,CLOTH)
	band(.937,0,3.704,.766,.089,BRASS,METAL,12)
	jewel(.941,4.065,0,.144,turquoise,GLASS)
	var trunk:=[Vector3(1.364,3.261,0),Vector3(1.841,2.714,0),Vector3(2.155,2.464,0),Vector3(2.524,2.438,0),Vector3(2.75,2.717,0),Vector3(2.746,3.083,0),Vector3(2.542,3.301,0)]
	for i in range(1,trunk.size()):
		var r:=.413-.045*i
		rod(trunk[i-1],trunk[i],r+.048,hide,METAL,8,r)
		jewel(trunk[i].x,trunk[i].y,0,r*1.127,hide)
	rod(trunk[-1],Vector3(2.434,3.39,0),.164,BRASS,METAL,8,.112)
	rod(Vector3(-2.044,2.792,0),Vector3(-2.441,1.325,0),.056,hide,METAL,5)
	jewel(-2.441,1.315,0,.124,IRON)
	box(-.754,3.517,0,2.164,.218,2.294,BEAM,WOOD)
	box(-.754,3.656,0,2.414,.097,2.408,BRASS,METAL)
	for s in S:
		for k in S:
			band(-.754+s*1.063,k*1.075,3.691,.058,.517,BRONZE,METAL,6)
			jewel(-.754+s*1.063,4.212,k*1.075,.099,BRASS)
		box(-.754,4.092,s*1.075,2.175,.069,.063,BRASS,METAL)
		box(-.754+s*1.063,4.092,0,.069,.069,2.213,BRASS,METAL)
	band(-1.173,0,3.689,.558,.211,IRON,METAL)
	_oval(Vector3(-1.173,4.472,0),Vector3(.688,.749,.688),elixir,GLASS)
	band(-1.173,0,4.401,.721,.126,BRASS,METAL,12)
	ring(-1.173,0,4.808,.626,5.323,.25,BRONZE,METAL)
	band(-1.173,0,5.301,.209,.519,BRASS,METAL,8)
	rod(Vector3(-1.173,5.698,0),Vector3(-.046,5.177,0),.119,BRASS,METAL,8)
	rod(Vector3(-.046,5.177,0),Vector3(-.046,4.552,0),.102,BRONZE,METAL,8)
	_vial(-.046,3.711,0,Color("b266d9"),1.422)
	for i in 5:jewel(-1.173+.189*sin(i*1.8),5.974+i*.21,.282*cos(i),.121-i*.011,elixir,GLASS)

# Gunnar's armory. The display blade and its guard are seen above the roof.
func _gunnar():
	var steel:=Color("adc7dd")
	var turquoise:=Color("3cbdb3")
	var cyan:=Color("45b9ea")
	band(0,0,0,1.957,.126,STONE_GREY,STONE,12)
	band(0,0,.124,1.826,.127,IVORY,STONE,12)
	box(0,1.523,-.748,4.625,3.014,.976,Color("5e696c"))
	box(0,3.071,-.748,4.824,.203,1.172,BEAM,WOOD)
	for s in S:
		var x:float=s*2.124
		box(x,1.569,-.122,.306,3.15,.362,BEAM,WOOD)
		box(x,3.161,-.122,.596,.244,.697,OAK,WOOD)
		for y in [.247,2.791]:box(x,y,-.122,.381,.237,.443,BRASS,METAL)
		for k in 3:
			var p:=Vector3((.726+k*.482)*s,1.137,.091)
			var q:=p+Vector3(.336*s,2.928+k*.373,0)
			rod(p,q,.068,BEAM,WOOD,6)
			rod(q,q+Vector3(.054*s,.733,0),.204,steel,METAL,4,0.)
			rod(q-Vector3.UP*.099,q+Vector3.UP*.039,.095,BRASS,METAL,6)
		box(s*1.369,2.891,.124,1.66,.129,.277,BRONZE,METAL)
		var p:=Vector3(s*1.673,1.687,.194)
		_medal(p,.863,BRASS,METAL,16)
		_medal(p+Vector3.BACK*.018,.781,turquoise,METAL,16)
		_rim(p+Vector3.BACK*.022,.68,.043,BRASS,METAL)
		jewel(p.x,p.y,.259,.362,IRON,METAL)
		for j in 8:
			var a:=j*TAU/8.
			var q:=p+Vector3(cos(a)*.553,sin(a)*.553,.029)
			jewel(q.x,q.y,q.z,.074,BRASS)
		barrel(s*2.413,.772,0.,1.192)
		band(s*2.413,.772,.999,.381,.024,WATER_BLUE,WATER,12)
	var old:=start(Vector3(.044,.25,.787),-.24,1.425)
	_anvil()
	frame=old
	band(0,-.188,1.07,.228,1.77,SOOT,METAL,8)
	for i in 6:band(0,-.188,1.224+.211*i,.24,.045,BRASS,METAL,8)
	_medal(Vector3(0,2.647,.122),.509,BRASS,METAL)
	for s in S:
		var h:=Vector3(0,2.688,.107)
		var v:=h+Vector3(s*.751,-.218,0)
		rod(h,v,.227,BRONZE,METAL,5,.126)
		rod(v,v+Vector3(s*.439,.448,0),.132,BRASS,METAL,5,.041)
		jewel(s*1.176,2.918,.107,.118,cyan,LIGHT)
		var base:=Vector3(0,2.561,-.095)
		var mid:=Vector3(0,5.352,-.095)
		var peak:=Vector3(0,6.908,-.095)
		var edge:=Vector3(.463*s,.0,0)
		for e in S:
			var spine:=Vector3(0,0,.137*e)
			face([base+edge,mid+edge,mid+spine,base+spine],steel if s>0 else IVORY,METAL)
			face([mid+edge,peak,mid+spine],SNOW,METAL)
		rod(base+edge,mid+edge,.043,cyan,LIGHT)
		rod(mid+edge,peak,.043,cyan,LIGHT)
	for j in 4:trim(0,3.514+.566*j,.129,.264,.504,turquoise)
	jewel(0,2.66,.264,.343,cyan,GLASS)

# Solar shield on a battered wall and a bronze ram slung from timber A-frames.
func _solar_siege():
	var gold:=Color("ecaa36")
	var ochre:=Color("bd7750")
	var sky:=Color("2f607d")
	var sun:=Vector3(0,4.427,-.596)
	for j in 9:
		var x:float=(j-4)*.616
		var h:=4.646-absf(x)*.858+rng.randf_range(-.513,.697)
		box(x,h*.5,-1.228,.623,h,.937,vary(ochre))
		if j%3==0:box(x,h+.147,-1.228,.591,.356,.976,wall)
		var q:=Vector3(x,h-.283,-.718)
		box(q.x,q.y,q.z,.468,.118,.135,IVORY)
	_medal(sun,1.662,BRONZE,METAL,24)
	_medal(sun+Vector3.BACK*.039,1.504,sky,METAL,24)
	_rim(sun+Vector3.BACK*.073,1.599,.119,gold,METAL,24)
	for j in 20:
		var a:=j*PI/10.
		var axis:=Vector3(cos(a),sin(a),0.)
		var p:=sun+axis*1.457+Vector3.BACK*.122
		rod(p,p+axis*(.947 if j%2==0 else .626),.226,gold,METAL,4,0.)
		rod(p-axis*.816,p-axis*.104,.127,gold,METAL,5,.034)
	_oval(sun+Vector3.BACK*.087,Vector3(.784,.784,.339),gold,METAL)
	_medal(sun+Vector3.BACK*.454,.423,Color("ee7922"),LIGHT)
	for s in S:
		var x:float=s*1.336
		var top:=Vector3(x,2.702,.606)
		for k in S:
			var p:=Vector3(x,.331,.608+k*.917)
			rod(p,top,.174,BEAM,WOOD,4)
			rod(p-Vector3.UP*.269,p+Vector3.UP*.137,.259,IRON,METAL,6)
			rod(p.lerp(top,.816),Vector3(x,1.409,.563),.068,IRON,METAL,6)
		box(x,.184,.604,.484,.329,2.302,OAK,WOOD)
	rod(Vector3(-1.773,2.683,.606),Vector3(1.777,2.683,.606),.172,BEAM,WOOD)
	rod(Vector3(-2.556,1.323,.644),Vector3(1.881,1.323,.644),.455,OAK,WOOD,10)
	for x in [-2.422,-1.353,-.527,.526,1.353]:
		rod(Vector3(x-.106,1.323,.644),Vector3(x+.106,1.323,.644),.484,IRON,METAL,10)
	_oval(Vector3(1.914,1.42,.661),Vector3(.694,.561,.453),BRONZE,METAL)
	_oval(Vector3(2.428,1.174,.661),Vector3(.483,.4,.413),gold,METAL)
	for s in S:
		var z:float=.657+s*.423
		jewel(2.347,1.553,z,.133,SOOT)
		var p:=Vector3(1.852,1.532,z)
		var q:=p
		for j in 22:
			var a:=j*.316
			var v:=p+Vector3(cos(a),sin(a),.424*s)*(.664-j*.022)
			if j:rod(q,v,.166-j*.005,IVORY,METAL,7)
			q=v
	for j in 11:
		var old:=start(Vector3(-2.409+(j%4)*.571,.142,j*.136+.192),j*1.471)
		box(0,0,0,.511,.281,.442,vary(wall))
		frame=old

func _ivory_die(x:float,z:float,yaw:float):
	var old:=start(Vector3(x,.962,z),yaw)
	box(0,0,0,1.292,1.292,1.292,IVORY)
	for j in 4:
		var side:=start(Vector3.ZERO,j*PI*.5)
		for s in S:
			for k in S:
				if j==0 or (j==1 and s==k) or (j==2 and s!=k) or j==3:
					_medal(Vector3(s*.328,k*.331,.655),.106,SOOT,STONE,8)
		if j==0 or j==1:_medal(Vector3(0,0,.654),.107,ROSE,STONE,8)
		for s in S:
			rod(Vector3(s*.631,-.631,.641),Vector3(s*.631,.631,.641),.027,BRASS,METAL)
			rod(Vector3(-.631,s*.631,.641),Vector3(.631,s*.631,.641),.027,BRASS,METAL)
		frame=side
	band(0,0,.647,.144,.011,ROSE,STONE,10)
	frame=old

# The oath of the ninety-nine gaming houses. Wheel, cards and ivory dice.
func _eternal():
	var felt:=Color("175d52")
	var red:=Color("ba2636")
	var p:=Vector3(0,3.992,-.267)
	box(0,.149,0,5.696,.311,3.438,BRONZE,METAL)
	box(0,.286,0,5.579,.077,3.34,felt,CLOTH)
	for s in S:
		rod(Vector3(s*1.158,.22,-.412),p-Vector3.BACK*.422,.309,BEAM,WOOD,4,.194)
		var card:=start(Vector3(s*1.99,2.31,-.982))
		frame.basis=frame.basis*Basis(Vector3.BACK,-s*.36)
		box(0,0,0,1.051,2.416,.128,BRASS,METAL)
		box(0,0,.073,.957,2.281,.038,IVORY)
		for j in [-1,1]:
			var x:float=s*j*.286
			var y:float=j*.881
			if s<0:
				for k in S:rod(Vector3(x,y,.103),Vector3(x,y+.145*k,.103),.112,red,CLOTH,4,0.)
			else:_medal(Vector3(x,y,.117),.111,DARK,STONE,7)
		if s<0:
			for k in S:rod(Vector3(0,0,.118),Vector3(0,k*.558,.118),.384,red,CLOTH,4,0.)
		else:
			for a in [0.,2.094,-2.094]:_medal(Vector3(sin(a)*.21,cos(a)*.213+.121,.114),.209,DARK,STONE)
			box(0,-.225,.114,.162,.481,.026,DARK)
		frame=card
		_ivory_die(s*1.699,.741,s*.272)
	rod(p-Vector3.BACK*.516,p,.1,BRONZE,METAL,12,2.086)
	_medal(p,2.097,BRONZE,METAL,24)
	_rim(p,2.061,.126,BRASS,METAL,24)
	for j in 24:
		var a:=j*PI/12.
		var axis:=Vector3(cos(a),sin(a),0.)
		var edge:=Vector3(cos(a+PI/12.),sin(a+PI/12.),0.)
		var b:=p+Vector3.BACK*.092
		face([b+axis*.873,b+axis*1.944,b+edge*1.944,b+edge*.873],felt if j==6 else (red if j%2 else DARK),CLOTH)
		rod(b+axis*.873,b+axis*1.949,.025,BRASS,METAL)
		var v:=p+axis*2.083+Vector3.BACK*.093
		jewel(v.x,v.y,v.z,.105,BRASS)
		var q:=b+(axis+edge)*.828
		jewel(q.x,q.y,q.z+.058,.067,IVORY,STONE)
	_medal(p+Vector3.BACK*.137,.897,felt,CLOTH)
	_rim(p+Vector3.BACK*.185,.948,.079,BRASS,METAL)
	for j in 6:
		var a:=j*TAU/6
		var q:=p+Vector3(.711*cos(a),.711*sin(a),.273)
		rod(p+Vector3.BACK*.264,q,.058,BRASS,METAL)
		jewel(q.x,q.y,q.z,.109,BRASS)
	jewel(0,p.y,.023,.312,BRASS)
	rod(Vector3(0,6.217,.017),Vector3(0,5.434,.017),.223,FIRE,GLASS,4,0.)
	for j in 5:
		var x:float=(j-2)*.365
		for k in 3+j%3:band(x,1.121,.332+k*.092,.176,.087,BRASS if k%2 else red,METAL,8)

func _cloud_isle(p:Vector3,r:float):
	var c:=Color("655889")
	ring(p.x,p.z,p.y-r*1.38,.031,p.y-r*.403,r*.872,c,STONE,7)
	ring(p.x,p.z,p.y-r*.403,r*.872,p.y,r,c.lightened(.25),STONE,7)
	band(p.x,p.z,p.y,r,.063,PINE,STONE,7)
	for j in 7:
		var v:=polar(p.x,p.y-.229*r,p.z,r*.769,j*TAU/7)
		ring(v.x,v.z,v.y-r*rng.randf_range(.461,1.132),.009,v.y,r*.227,vary(c),STONE,5)
		jewel(v.x,v.y+.301*r,v.z,r*.156,Color("8ac6b1"),FOLIAGE)

# Suspended sanctuary and the shadows below its tiny floating gardens.
func _celestial():
	var pearl:=Color("a8c9f5")
	var violet:=Color("8063b6")
	var moon:=Color("f8d87f")
	band(0,0,0,1.938,.219,wall,STONE,12)
	band(0,0,.219,1.826,.066,violet,GLASS,12)
	band(0,0,.285,1.756,.025,Color("32768f"),WATER,12)
	_cloud_isle(Vector3(0,3.349,-.342),1.264)
	_cloud_isle(Vector3(-2.101,2.412,.323),.787)
	_cloud_isle(Vector3(2.018,4.425,-.248),.797)
	for i in 8:
		var p:=polar(0,3.362,-.342,.761,i*TAU/8)
		band(p.x,p.z,p.y,.086,1.458,pearl,STONE,6)
		band(p.x,p.z,p.y,.134,.224,BRASS,METAL,6)
	band(0,-.342,4.797,1.028,.146,IVORY,STONE,12)
	ring(0,-.342,4.941,1.072,5.56,.641,violet,TILE,12)
	ring(0,-.342,5.56,.641,5.899,.123,pearl,METAL,12)
	jewel(0,4.104,-.342,.404,Color("71a9ed"),LIGHT)
	var crescent:=Vector3(0,6.351,-.342)
	for i in 14:
		var a:=i*PI*.107+.789
		var b:=a+PI*.107
		var p:=crescent+Vector3(cos(a),sin(a),0.)*.529
		var q:=crescent+Vector3(cos(b),sin(b),0.)*.529
		rod(p,q,.023+.134*sin(i*PI/14),moon,GLASS,6,.023+.134*sin((i+1)*PI/14))
	for j in 9:
		var a:=j*.366-1.458
		var p:=polar(0,.45+.251*j,.075,1.577,a)
		band(p.x,p.z,p.y,.284,.108,pearl,STONE,6)
		jewel(p.x,p.y-.093,p.z,.112,violet,GLASS)
	for s in S:
		var x:float=2.051*s
		var y:=4.477 if s>0 else 2.473
		var z:float=-.279*s
		band(x,z,y,.244,.974,pearl,STONE,6)
		ring(x,z,y+.967,.399,y+1.774,0.,violet,TILE,6)
		jewel(x,y+1.787,z,.087,moon,GLASS)
		var ghost:=Vector3(x,1.193 if s>0 else .81,1.075)
		for j in 5:
			var tail:=ghost-Vector3(.047*s*j,.124*j,.122*j)
			jewel(tail.x,tail.y,tail.z,.348-j*.061,Color("372753"),METAL)
		for e in S:
			var q:=ghost+Vector3(.117*e,.038,.256)
			jewel(q.x,q.y,q.z,.055,Color("ef6ad4"),LIGHT)
			rod(ghost+Vector3(.229*e,.052,0),ghost+Vector3(.499*e,.539,-.127),.154,SOOT,METAL,5,0.)

# The drow jeweller's window forms a platinum spider web.
func _drow_jeweller():
	var wire:=Color("8d95c3")
	var emerald:=Color("13ac83")
	var violet:=Color("9362d9")
	var obsidian:=Color("392f54")
	var p:=Vector3(0,3.802,-.597)
	for j in 12:
		var a:=j*PI/6.
		var b:=a+PI/6.
		var v:=Vector3(cos(a),sin(a),0.)
		var q:=p+v*2.801
		rod(p,q,.042,wire,METAL,5)
		jewel(q.x,q.y,q.z,.125,emerald,GLASS)
		for k in 4:
			var r:=1.016+.536*k
			var mid:=p+Vector3(cos(a+PI/12),sin(a+PI/12),0.)*r*.877
			rod(p+v*r,mid,.025,wire,METAL)
			rod(mid,p+Vector3(cos(b),sin(b),0.)*r,.025,wire,METAL)
	for s in S:
		var x:float=s*2.381
		var q:=Vector3(x,4.151,-.632)
		rod(Vector3(x,0,-.632),q,.417,obsidian,STONE,6,.209)
		rod(q,Vector3(s*2.076,5.306,-.626),.217,obsidian,STONE,6,.042)
		for y in [.343,1.933,3.436]:band(x,-.632,y,.466-y*.042,.164,BRASS,METAL,6)
		for j in 4:
			var from:=Vector3(s*.289,3.489+j*.241,.104)
			var elbow:=Vector3(s*(1.094+j*.071),2.768+j*.666,-.033)
			var foot:=Vector3(s*(1.386+j*.246),1.845+j*1.123,-.382)
			rod(from,elbow,.129,SOOT,METAL,6,.091)
			rod(elbow,foot,.093,obsidian,METAL,6,.019)
			jewel(elbow.x,elbow.y,elbow.z,.112,BRASS)
		rod(Vector3(.273*s,3.127,.263),Vector3(.208*s,2.731,.421),.091,IVORY,METAL,5,0.)
		jewel(s*.157,3.308,.508,.074,Color("fe5493"),LIGHT)
	_oval(Vector3(0,4.341,.037),Vector3(.659,.796,.632),emerald,GLASS,8)
	band(0,.037,4.297,.71,.091,BRASS,METAL,8)
	_oval(Vector3(0,3.399,.058),Vector3(.429,.51,.464),obsidian,METAL,8)
	trim(0,4.358,.716,.961,1.247,BRASS)
	for i in 5:
		var x:float=(i-2)*1.081
		var z:float=.656+.201*absf(x)
		var h:float=1.253-(i%2)*.404
		band(x,z,0,.579,h,obsidian,STONE,8)
		band(x,z,h-.134,.596,.111,BRASS,METAL,8)
		band(x,z,h,.496,.087,Color("621b4b"),CLOTH,8)
		var c:Color=[violet,wire,emerald,ROSE,BRASS][i]
		ring(x,z,h+.109,.003,h+.613,.399,c,GLASS,8)
		ring(x,z,h+.613,.399,h+.832,.186,c.lightened(.209),GLASS,8)
		band(x,z,h+.83,.186,.022,c.lightened(.458),GLASS,8)

func _water_gear(p:Vector3,r:float,count:int,c:Color):
	_rim(p,r,r*.125,c,METAL,count)
	_rim(p,r*.875,r*.073,BRASS,METAL,count)
	for j in count:
		var a:=j*TAU/count
		var axis:=Vector3(cos(a),sin(a),0)
		var old:=start(p+axis*r*1.086)
		frame.basis=frame.basis*Basis(Vector3.BACK,a)
		box(0,0,0,r*.324,r*.203,r*.28,c,METAL)
		frame=old
		if j%2==0:rod(p,p+axis*r*.937,r*.086,BRONZE,METAL)
	jewel(p.x,p.y,p.z,r*.264,BRASS)

# Mountain craft guild. The waterwheel drives the ore crusher at the gate.
func _underkingdom():
	var granite:=Color("666778")
	var copper:=Color("b96839")
	var teal:=Color("218b96")
	box(0,.221,0,5.816,.439,3.459,granite)
	box(0,.458,0,5.666,.094,3.24,copper,METAL)
	box(0,2.506,-1.222,4.947,4.076,1.194,granite)
	for j in 7:
		var x:float=(j-3)*.719
		var h:=6.878-absf(x)*.831+rng.randf_range(-.237,.086)
		ring(x,-1.074,4.521,.731,h,.0,vary(granite),STONE,5)
	for s in S:
		var x:float=2.146*s
		for j in 6:box(x,.814+.712*j,-.493,.917,.697,.811,vary(wall))
		for h in [1.244,3.892]:box(x,h,-.493,1.033,.157,1.012,copper,METAL)
		box(x,4.836,-.493,1.174,.381,1.051,granite)
	box(0,4.293,-.533,4.174,.469,.724,copper,METAL)
	_portal(.274,.571,-.599,1.296,3.542,true)
	box(-1.376,.581,.941,2.512,.211,1.425,IRON,METAL)
	box(-1.376,.697,.941,2.287,.063,1.283,teal,WATER)
	for j in 4:
		var x:float=-2.044+j*.287
		rod(Vector3(x,4.497,.374),Vector3(x,.695,.974),.181,teal,WATER,6,.116)
	box(-1.602,4.341,-.137,1.424,.361,1.395,IRON,METAL)
	_water_gear(Vector3(-1.269,2.159,.996),1.254,14,copper)
	_water_gear(Vector3(.832,3.013,.996),.739,10,IRON)
	for j in 14:
		var a:=j*PI/7
		var p:=Vector3(-1.269+1.256*cos(a),2.159+1.256*sin(a),.606)
		var old:=start(p)
		frame.basis=frame.basis*Basis(Vector3.BACK,a)
		box(0,0,0,.396,.108,.891,OAK,WOOD)
		frame=old
	box(1.542,.938,.834,1.368,.921,1.205,granite)
	box(1.542,1.43,.834,1.617,.16,1.314,IRON,METAL)
	rod(Vector3(.809,3.009,.521),Vector3(2.019,2.24,.521),.136,BEAM,WOOD)
	box(1.84,2.206,.756,.581,.739,.784,IRON,METAL)
	jewel(1.514,1.658,.889,.327,Color("de3862"),GLASS)
	_medal(Vector3(0,4.623,-.042),.743,IRON,METAL,8)
	_rim(Vector3(0,4.623,-.043),.751,.071,BRASS,METAL,8)
	jewel(0,4.623,.065,.59,Color("ac2041"),GLASS)

# The two satellite objects are keyed to the guide's second and third
# observations. They sit beside the building without replacing the doorway.
func side(i:int,j:int,style:int)->ArrayMesh:
	_settle(i,style)
	match i*2+j:
		0:
			for row in 4:
				for k in 3:
					var t:=start(Vector3((k-1)*.559,.106+row*.217,.05),.151*sin(row+k))
					box(0,0,0,.534,.21,1.038,vary(wall))
					frame=t
			rod(Vector3(-.719,.951,-.313),Vector3(.443,1.109,.219),.052,BEAM)
			box(.436,1.098,.201,.211,.278,.477,IRON,METAL)
		1:
			for s in S:
				band(.753*s,0,0,.193,1.517,wall,STONE,6)
				jewel(s*.753,1.592,0,.223,BRASS)
				_rosebush(Vector3(s*.688,.404,.459),.32)
			for k in 7:
				var x:float=(k-3)*.178
				box(x,.629,0,.122,1.354-.442*absf(x),.089,OAK,WOOD)
			for y in [.21,.944]:box(0,y,0,1.312,.097,.126,BEAM,WOOD)
		2,23,28,30:
			_writer(i)
		3,4:
			for y in [.331,1.017]:box(0,y,0,1.818,.122,.266,BEAM,WOOD)
			for x in [-.719,.719]:
				box(x,.513,0,.123,1.049,.32,OAK,WOOD)
				box(x,.068,0,.222,.136,.918,BEAM,WOOD)
			for k in 5:
				var x:float=(k-2)*.373
				var h:=2.213-k*.223
				band(x,-.194,0,.041,h,BEAM,WOOD,5)
				ring(x,-.194,h,.139,h+.437,0.,OAK if i==2 and k>2 else IRON,METAL,5)
			if i==1:
				for x in [-.557,.557]:
					_medal(Vector3(x,.736,.153),.454,BRASS,METAL)
					_medal(Vector3(x,.736,.159),.382,cloth,CLOTH)
					jewel(x,.736,.2,.143,IRON)
		5:
			band(0,0,0,.973,.272,wall,STONE,12)
			band(0,0,.272,.886,.062,BRASS,METAL,12)
			for y in [.341,1.613]:band(0,0,y,.525,.114,BEAM,WOOD,8)
			for s in S:band(s*.45,0,.412,.038,1.284,BRASS,METAL,6)
			ring(0,0,.451,.389,1.031,.05,Color("ffbd56"),GLASS,8)
			ring(0,0,1.03,.05,1.616,.389,Color("f4ce76"),GLASS,8)
		6,7:
			for s in S:
				box(s*.517,1.052,0,.692,2.114,.923,vary(wall))
				box(s*.517,2.248,0,.724,.381,.96,roof)
			box(0,.542,0,.414,1.086,.886,wall)
			box(0,1.05,.16,1.842,.127,1.167,OAK,WOOD)
			if j==1:
				rod(Vector3(0,1.174,-.728),Vector3(0,1.174,.667),.028,BEAM)
				rod(Vector3(0,1.174,.594),Vector3(0,1.174,.934),.104,IRON,METAL,5,0.)
			else:
				var a:=Vector3(-.811,1.196,.649)
				var b:=Vector3(.397,1.191,.649)
				rod(a,b,.029,IVORY)
				for v in [a,b]:rod(v,Vector3(-.198,1.615,.649),.069,BEAM)
		8:
			box(0,.263,0,1.796,.526,1.556,wall)
			box(0,.539,0,1.527,.061,1.282,SOOT)
			for k in 9:box((k-4)*.179,.61,0,.064,.081,1.389,IRON,METAL)
			_rim(Vector3(.403,.994,.602),.216,.039,BRASS,METAL)
			rod(Vector3(.403,.782,.602),Vector3(.403,.285,.846),.046,BRASS,METAL)
			box(.334,.316,.848,.181,.098,.071,BRASS,METAL)
		9:
			band(0,0,0,.943,.299,STONE_GREY,STONE,12)
			band(0,0,.298,.847,.069,aura,LIGHT,12)
			band(0,0,.371,.747,.045,roof,STONE,12)
			for k in 7:
				var p:=polar(0,.479,0,.717,k*TAU/7)
				jewel(p.x,p.y,p.z,.109,aura,GLASS)
			jewel(0,1.173,0,.376,aura,LIGHT)
		10:
			_worktop()
			band(0,0,1.,.071,1.285,BRONZE,METAL,6)
			box(0,2.273,0,1.493,.093,.082,BRASS,METAL)
			for s in S:
				for k in S:
					rod(Vector3(s*.663,2.271,0),Vector3(s*.663,1.53,k*.29),.024,BRASS,METAL)
				band(s*.663,0,1.471,.317,.083,BRONZE,METAL,8)
				for k in 3:band(s*.663,0,1.553+k*.066,.144,.063,BRASS,METAL,8)
		11:
			band(0,0,0,.518,.779,wall,STONE,7)
			band(0,0,.731,.614,.152,IRON,METAL,7)
			band(0,0,.823,.077,2.,BEAM,WOOD,5)
			jewel(0,2.853,0,.128,BRASS)
			flag(0,2.618,.11,1.293,1.617,ROSE)
		12:
			_worktop()
			for k in 6:
				var x:float=(k-2.5)*.292
				var h:=.693-k*.056
				band(x,-.07,1.042,.132,h,BEAM,WOOD,7)
				band(x,-.07,1.044+h,.145,.062,BRONZE,METAL,7)
				box(x,1.162,.176,.247,.226,.479,BEAM,WOOD)
		13:
			box(0,.562,0,1.717,1.123,.912,wall)
			box(0,1.14,0,1.844,.116,1.036,IVORY)
			rod(Vector3(-.593,1.362,.183),Vector3(.635,1.769,.183),.121,BRASS,METAL,8,.415)
			rod(Vector3(0,1.139,.183),Vector3(0,1.531,.183),.086,BRONZE,METAL)
			flag(0,1.034,.506,.807,.971,cloth)
		14:
			band(0,0,0,.904,.481,wall,STONE,8)
			for jx in 7:
				var p:=polar(0,.799,0,.544,jx*TAU/7)
				_rosebush(p,.374)
			band(0,0,.825,.291,.274,BEAM,WOOD,8)
			for x in [-.134,0.,.134]:jewel(x,1.153,0,.102,IVORY,STONE)
		15:
			for s in S:
				band(.623*s,0,0,.142,1.974,wall,STONE,6)
				lantern(.639*s,.331,0.,.735)
			box(0,1.923,0,1.746,.173,1.324,BEAM,WOOD)
			ring(0,0,2.,1.131,2.689,0.,roof,TILE,4,PI*.25)
			_medal(Vector3(0,1.074,.041),.54,IRON,METAL)
			jewel(0,1.074,.123,.209,BRONZE)
		16,17:
			start(Vector3.ZERO,(1-j*2)*.139,.723)
			_ballista()
		18:
			_worktop()
			for k in 4:
				_vial((k-1.5)*.496,1.053,.047,Color("5896e1").lerp(ROSE,k*.23),.871+k*.057)
		19:
			for x in [-.866,.866]:box(x,1.133,0,.115,2.279,.394,BEAM,WOOD)
			for y in [1.128,2.143]:
				box(0,y,0,1.903,.097,.163,OAK,WOOD)
				for k in 3:
					var x:float=(k-1)*.56
					ring(x,0,y-.746,.265,y-.242,.087,BRASS,METAL,8)
					band(x,0,y-.249,.038,.257,IRON,METAL,6)
					jewel(x,y-.788,0,.086,BRONZE)
		20:
			_worktop()
			band(0,0,1.055,.524,.121,BRONZE,METAL,8)
			for y in [1.187,2.261]:band(0,0,y,.434,.066,BRASS,METAL,8)
			for k in 8:
				var p:=polar(0,1.219,0,.384,k*PI/4.)
				rod(p,p+Vector3.UP*1.054,.022,Color("63d3ee"),GLASS)
			jewel(0,1.746,0,.273,FIRE,LIGHT)
		21:_striped_beacon()
		22:
			band(0,0,0,.976,.154,IRON,METAL,16)
			band(0,0,.154,.931,.055,aura,LIGHT,16)
			band(0,0,.212,.799,.054,SOOT,METAL,16)
			for s in S:
				var p:=Vector3(s*.58,.266,0)
				rod(p,p+Vector3(-s*1.417,1.832,0),.078,IVORY,METAL,5,.013)
				rod(p+Vector3(-s*.491,.253,0),p+Vector3(s*.043,.666,0),.052,BRASS,METAL)
		24:
			barrel(-.334,0,0.,1.617)
			barrel(.562,0,0.,1.086)
			_vial(-.334,1.364,0,Color("e765ac"),1.692)
			_vial(.562,.918,0,Color("ffc06d"),1.161)
		25:
			for k in 4:
				for row in (4 if k==0 else 2 if k==3 else 1):
					box((k-1.5)*.461,row*.472+.236,0,.453,.466,.804,vary(wall))
			rod(Vector3(-.844,1.774,.441),Vector3(-.491,.992,.449),.052,IRON,METAL)
			rod(Vector3(-.491,.992,.449),Vector3(.236,.553,.481),.052,IRON,METAL)
		26:
			band(0,0,0,.936,.313,wall,STONE,8)
			for x in [-.51,0.,.51]:band(x,0,.303,.131,.539-absf(x)*.46,BRASS,METAL,6)
			for k in 3:
				var x:float=(k-1)*.519
				jewel(x,1.196-absf(x)*.622,0,.452,Color("56d5fa").lerp(Color("a157df"),.5*k),GLASS)
		27:
			for s in S:
				box(.491*s,.649,0,.127,1.314,.412,OAK,WOOD)
				box(.491*s,.086,0,.25,.16,1.368,BEAM,WOOD)
			var old:=start(Vector3.ZERO,PI*.5)
			_medal(Vector3(0,1.313,.179),.784,STONE_GREY,STONE)
			_medal(Vector3(0,1.313,-.179),.784,STONE_GREY,STONE)
			rod(Vector3(0,1.313,-.179),Vector3(0,1.313,.179),.784,STONE_GREY,STONE,12)
			rod(Vector3(0,1.313,-.668),Vector3(0,1.313,.727),.117,IRON,METAL)
			rod(Vector3(0,1.313,.709),Vector3(.369,1.629,.709),.075,BRONZE,METAL)
			frame=old
		29:
			for k in 5:
				var p:=Vector3(-.688+.344*k,.458+sin(k*PI/4.)*.324,0)
				_rim(p,.236,.049,IRON,METAL,8)
			box(0,.153,0,1.917,.309,.731,BEAM,WOOD)
		31:
			band(0,0,0,.455,.22,BRONZE,METAL,8)
			band(0,0,.121,.103,1.24,BEAM,WOOD,6)
			for k in 12:
				var a:=k*PI/6.
				var p:=Vector3(0,1.382,.111)
				face([p,p+Vector3(cos(a),sin(a),0.)*.831,p+Vector3(cos(a+PI/6),sin(a+PI/6),0.)*.831],ROSE if k%2 else SOOT,STONE)
			_rim(Vector3(0,1.382,.115),.833,.081,BRASS,METAL,12)
			jewel(0,1.382,.139,.221,BRASS)
		32:
			for s in S:band(.789*s,0,0,.145,1.698,IVORY,STONE,6)
			_rim(Vector3(0,1.698,0),.799,.152,IVORY,STONE,12,PI)
			band(0,0,0,.914,.143,WATER_BLUE,WATER,10)
		33:
			band(0,0,0,.947,.243,WATER_BLUE,WATER,12)
			for k in 7:
				var y:=.349+.216*k
				jewel(.212*sin(k),y,0,.348,Color("332447"),METAL)
			for x in [-.175,.068]:jewel(x,1.684,.269,.057,Color("da4fa0"),LIGHT)
		34:
			box(0,.591,0,1.791,1.181,1.193,IRON,METAL)
			_medal(Vector3(0,.597,.611),.521,BRONZE,METAL)
			_rim(Vector3(0,.597,.633),.393,.065,BRASS,METAL,8)
			for k in 4:band((k-1.5)*.341,0,1.177,.174,.084*(k+1),BRASS,METAL,8)
		35,37:
			_worktop()
			box(0,1.087,0,1.557,.085,.862,Color("611938"),CLOTH)
			jewel(.31,1.263,.141,.253,Color("37dabb"),GLASS)
			var p:=Vector3(-.161,1.938,.079)
			_rim(p,.402,.048,BRASS,METAL)
			if i==17:
				_medal(p,.372,Color("62a4bc"),GLASS)
				rod(p+Vector3(-.274,-.274,0),Vector3(-.806,1.144,0),.071,BEAM)
			else:
				band(-.161,.079,1.129,.034,.419,BRONZE,METAL,6)
				jewel(p.x,p.y+.412,p.z,.157,Color("d9497a"),GLASS)
		36:
			band(0,0,0,.941,.536,wall,STONE,10)
			band(0,0,.537,.788,.043,WATER_BLUE,WATER,10)
			_water_gear(Vector3(0,1.285,0),.697,14,BRONZE)
	return finish()

func _worktop():
	for s in S:
		for k in S:box(s*.743,.483,k*.373,.127,.973,.143,BEAM,WOOD)
	box(0,.971,0,1.933,.156,1.105,OAK,WOOD)

func _writer(i:int):
	_worktop()
	if i==11:
		for s in S:
			band(.762*s,-.416,.986,.057,1.544,IVORY,STONE,6)
			_rosebush(Vector3(.756*s,2.496,-.416),.212)
			_rim(Vector3(.182*s,2.128,-.417),.317,.052,BRASS,METAL)
		box(0,2.461,-.416,1.421,.086,.096,BRASS,METAL)
	if i==15:
		box(0,1.579,-.484,1.84,1.158,.137,Color("194737"),CLOTH)
		for k in 4:
			for x in [-.533,.32]:box(x,1.377+k*.171,-.407,.524,.045,.049,IVORY,STONE)
	if i==14:
		for k in 5:
			var x:float=(k-2)*.341
			rod(Vector3(x,1.176,.296),Vector3(x,1.176,-.306),.111,IVORY,CLOTH,8)
			rod(Vector3(x,1.176,.046),Vector3(x,1.176,-.036),.123,ROSE,CLOTH,8)
		return
	box(-.107,1.104,0,1.216,.11,.816,ROSE,WOOD)
	box(-.107,1.191,0,1.168,.109,.768,IVORY,CLOTH)
	for k in 5:
		for x in [-.376,.145]:box(x,1.246,k*.121-.264,.381,.013,.027,BEAM,WOOD)
	band(.694,-.217,1.052,.127,.243,SOOT,GLASS,8)
	var p:=Vector3(.696,1.21,-.214) if i!=11 else Vector3(.232,1.357,-.212)
	var q:=p+Vector3(-.461,1.027,.06)
	rod(p,q,.021,BRASS,METAL)
	for k in 11:
		var v:=p.lerp(q,.321+k*.054)
		for s in S:rod(v,v+Vector3(.123*s,.205,0),.048,IVORY,CLOTH,4,.006)
	if i==15:
		for k in 3:band(-.691,.296,1.231+k*.075,.131,.072,BRASS,METAL,7)
