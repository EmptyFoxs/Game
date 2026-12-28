extends "res://districts/landmarks.gd"

# Furniture, X/Z position, axis-aligned footprint, quarter-turns, optional
# node name for the home upgrades. Keep a direct path from door to service.
const PLANS = {
	"inn":[
		["bar",0,-2.62,5.1,.94,0],["shelf",-2.76,-5.88,2.38,.755,0],
		["shelf",0,-5.88,2.38,.755,0],["kegs",3.42,-5.4,2.48,1.74,0],
		["supper",-4.53,.39,3.01,2.21,0],["supper",4.72,.69,3.01,2.21,0],
		["supper",-4.39,4.27,3.01,2.21,0],["supper",4.88,4.43,3.01,2.21,0],
		["stove",-6.91,-3.69,1.267,2.27,1],["rug",0,.45,0,0,0],
		["strings",6.73,-3.94,1.31,1.51,3]],
	"market":[
		["goods",0,-2.74,3.31,1.47,0],["kegs",-2.99,-5.39,2.49,1.73,0],
		["shelf",1.24,-5.88,2.46,.79,0],["stock",4.53,-5.32,2.41,1.98,0],
		["local",-5.56,-2.17,1.21,2.48,1],["goods",5.39,-1.34,1.91,3.26,3],
		["trade",-5.26,2.31,1.91,3.26,1],["stock",5.48,4.76,2.41,1.98,2],
		["workshop",3.94,2.19,3.11,1.55,0],["textiles",-4.45,5.26,2.46,1.09,2],
		["tile",0,.53,0,0,0]],
	"forge":[
		["iron",0,-2.55,1.81,1.22,0],["draught",-4.91,-4.27,3.89,3.91,0],
		["tools",-1.56,-5.77,2.42,.97,0],["tools",1.59,-5.77,2.42,.97,0],
		["grind",4.91,-3.91,1.73,1.62,0],["ore_pile",-5.27,-.11,2.14,1.97,1],
		["trough",4.76,.91,1.35,2.63,3],["stock",5.33,4.73,2.41,1.98,2],
		["tools",-6.94,3.59,.927,2.52,1],["ore_pile",-4.93,4.73,2.14,1.97,0]],
	"temple":[
		["altar",0,-2.85,3.21,1.29,0],["sun",0,-5.58,2.86,1.37,0],
		["pillar",-5.58,-4.23,1.16,1.17,0],["pillar",5.58,-4.23,1.16,1.17,0],
		["pillar",-5.58,.12,1.16,1.17,0],["pillar",5.58,.12,1.16,1.17,0],
		["pillar",-5.58,4.24,1.16,1.17,0],["pillar",5.58,4.24,1.16,1.17,0],
		["votive",-3.61,-2.82,1.74,.911,0],["votive",3.61,-2.82,1.74,.911,0],
		["pews",-3.26,.79,2.38,2.99,0],["pews",3.26,.79,2.38,2.99,0],
		["runner",0,1.18,0,0,0]],
	"castle":[
		["throne",0,-5.04,3.43,2.19,0],["runner",0,1.18,0,0,0],
		["pillar",-5.51,-4.17,1.16,1.17,0],["pillar",5.51,-4.17,1.16,1.17,0],
		["pillar",-5.51,3.81,1.16,1.17,0],["pillar",5.51,3.81,1.16,1.17,0],
		["war_map",-4.76,-.07,3.07,1.79,1],["desk",4.76,-.07,2.31,1.46,0],
		["court",-3.22,-3.67,1.19,1.22,0],["court",3.22,-3.67,1.19,1.22,0],
		["court",-3.22,3.81,1.19,1.22,0],["court",3.22,3.81,1.19,1.22,0]],
	"cellar":[
		["coffer",0,-2.63,1.41,.917,0],["stock",.96,-5.24,2.41,1.98,0],
		["kegs",-4.19,-5.19,2.49,1.73,0],["kegs",5.24,-5.19,2.49,1.73,0],
		["stock",-5.88,-1.79,2.41,1.98,1],["stock",-3.67,-1.42,1.98,2.41,1],
		["kegs",4.69,-1.11,2.49,1.73,0],["kegs",-5.16,2.69,2.49,1.73,2],
		["shelf",-6.97,4.97,.94,2.43,1],["stock",5.51,4.66,2.41,1.98,3],
		["barrier",2.773,2.53,.42,4.47,1],["votive",-2.17,5.71,1.74,.91,2]],
	"house":[
		["desk",0,-2.88,2.31,1.46,0],["bed",-4.88,-4.32,2.19,3.13,0],
		["coffer",-4.69,-1.83,1.41,.917,0],["shelf",-6.99,1.15,.88,2.46,1],
		["supper",4.36,1.89,3.01,2.21,0],["rug",0,.49,0,0,0],
		["tray",0,-5.85,2.38,.97,0,"HouseTray"],
		["stove",4.43,-5.64,2.27,1.27,0,"HouseStove"],
		["tools",-6.92,4.91,.928,2.52,1,"HouseRack"]]
}

static func layout(kind:String)->Array:return PLANS[kind]

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	_local(palette,theme,kind)
	match kind:
		"bar":_counter()
		"shelf":_shelf()
		"kegs":_kegs()
		"supper":_supper()
		"stove":_stove()
		"rug","runner":_carpet(kind=="runner")
		"strings":
			if province==0:
				start(Vector3.ZERO,0.,.734)
				_portrait()
			else:_harp()
		"goods":return preload("res://districts/trade_stalls.gd").new().table(province,true)
		"stock":_crates()
		"textiles":_fabrics()
		"workshop":return preload("res://districts/trade_stalls.gd").new().stand(province)
		"tile":
			var floor_tile:=preload("res://districts/plazas.gd").new()
			floor_tile.province=province
			floor_tile.start(Vector3.ZERO,0.,.456)
			return floor_tile.build(palette,theme,"square")
		"trade":
			match province:
				1,2,8,12,13,20,22,23,27,29,30,35:_tools()
				0,3,15,16,19,28,34:_shelf()
				4,5,18,24,32:
					for j in 2:
						var old:=start(Vector3(0,0,(j-.5)*.959))
						_planter()
						frame=old
				9,10,14,21,26:_kegs()
				_:_fabrics()
		"local":
			match province:
				0,4,5,18,24,28,32:_planter()
				1,3,14,15,16,19,20,27,31,35:_chest()
				2,10,12,13,22,23,26,29,30,33:
					start(Vector3.ZERO,0.,.652)
					_ore_pile()
				_:_fabrics()
		"iron":_anvil()
		"draught":_forge()
		"tools":_tools()
		"grind":_grindstone()
		"ore_pile":_ore_pile()
		"trough":_trough()
		"altar":
			if province==18:
				start(Vector3.ZERO,0.,.877)
				_altar_stone()
			elif province==32:_grove()
			else:_altar()
		"sun":_sanctuary()
		"votive":
			if province in [4,5,8,24,32]:
				start(Vector3.ZERO,0.,.76)
				_planter()
			else:_votive()
		"pews":
			if province in [2,17,19,27]:
				for s in S:
					var old:=start(Vector3(0,0,s*.789),0.,.487)
					_monument("skull")
					frame=old
			else:_pews()
		"pillar":_column()
		"throne":
			_throne()
			_hall_crest()
		"war_map":_table_map()
		"court":_court()
		"desk":_desk()
		"coffer":_chest()
		"barrier":_bars()
		"bed":_bed()
		"tray":_planter()
		_:_shell(kind.trim_prefix("room_"))
	return finish()

func _shell(kind:String):
	var timber:=kind in ["inn","market","house"]
	var slab:=OAK if timber else wall
	var stone:=kind=="cellar"
	var high:=kind in ["castle","temple"]
	var h:=4.58 if high else 3.42
	var trim_color:=BEAM if timber else IVORY
	var m:=WOOD if timber else STONE
	if stone:
		slab=STONE_GREY.darkened(.213)
		trim_color=IRON
	if kind=="forge":slab=wall.darkened(.335)
	box(0,-.675,0,109,.42,109,Color("141323"),STONE)
	box(0,-.228,0,16.09,.427,13.41,slab,m)
	# Walls facing the camera are cut down to the sill. The other walls
	# carry tall windows, banners, wainscot rails and supporting beams.
	for side in 4:
		var w:=6.48 if side%2 else 7.895
		var thick:=.328
		var old:=start(Vector3.ZERO,side*PI*.5)
		var d:=7.91 if side%2 else 6.61
		var base_h:=h if side<2 else .72
		box(0,base_h*.5,-d,2*w,base_h,thick,slab,m)
		for y in [.224,base_h-.081]:
			box(0,y,-d,w*2+.263,.194,thick+.157,trim_color,m)
		if side<2:
			box(0,1.015,-d+.193,w*2.,.109,.117,BEAM,WOOD)
			for i in 6:
				var x:=(i-2.5)*w/2.5
				box(x,h*.5,-d+.236,.224,h,.25,trim_color,m)
				_frieze(x,h-.41,-d+.244,.332,.368)
				if i==5:continue
				x+=w*.2
				if stone:
					if i%2==0:
						for j in 3:rod(Vector3(x+.23*j,.223,-d+.242),Vector3(x+.86+.23*j,2.342,-d+.26),.072,OAK)
				elif i%2==0:_portal(x,1.164,-d+.218,.656 if high else .519,h-1.534)
				else:flag(x,h-.218,-d+.377,1.29,h-1.181,cloth)
		if side==2:
			for s in S:lantern(s*1.12,-d+.28,0.,.892)
			_portal(0,.086,-d+.25,.827,2.48,true)
			_portal(0,.086,-d-.21,.827,2.48,true)
		frame=old
	for s in S:box(s*.979,.012,5.32,.081,.017,1.79,BRASS,METAL)
	for i in 3:
		var z:=4.68+i*.466
		for s in S:rod(Vector3(s*.341,.023,z),Vector3(0,.023,z+.31),.042,BRASS,METAL)

func _table(w:float,d:float,h:=.843):
	for s in S:
		for t in S:box(s*(w*.5-.17),h*.5,t*(d*.5-.11),.111,h,.13,BEAM,WOOD)
	box(0,h-.184,0,w-.239,.196,d-.141,BEAM,WOOD)
	box(0,h-.068,0,w,.136,d,OAK,WOOD)
	for s in S:box((w*.5-.25)*s,h+.003,0,.076,.022,d+.022,BRONZE,METAL)

func _mug(x:float,y:float,z:float):
	ring(x,z,y,.081,y+.182,.107,BRONZE,METAL)
	ring(x,z,y+.182,.107,y+.197,.093,BRASS,METAL)
	band(x,z,y+.171,.095,.012,SOOT)
	var a:=Vector3(x+.086,y+.156,z)
	for i in 5:
		var angle:=(i+1)*PI/5.
		var b:=Vector3(x+.086+.088*sin(angle),y+.094+.062*cos(angle),z)
		rod(a,b,.017,BRASS,METAL)
		a=b

func _bottle(x:float,y:float,z:float,c:Color):
	var h:=rng.randf_range(.183,.276)
	band(x,z,y,.094,h,c,GLASS,7)
	ring(x,z,y+h,.094,y+h+.072,.043,c,GLASS,7)
	band(x,z,y+h+.072,.043,.115,c,GLASS,7)
	band(x,z,y+h+.17,.053,.041,BRASS,METAL,7)

func _candle(x:float,y:float,z:float):
	var h:=rng.randf_range(.174,.362)
	band(x,z,y,.114,.037,BRASS,METAL,7)
	band(x,z,y,.073,h,IVORY,STONE,7)
	rod(Vector3(x,y+h,z),Vector3(x+.025,y+h+.174,z),.058,FIRE,LIGHT,5,.007)

func _counter():
	var w:=5.03
	var h:=1.117
	box(0,h*.5,0,w,h,.754,BEAM,WOOD)
	box(0,h,0,w+.074,.107,.949,OAK,WOOD)
	for j in 7:
		var x:=(j-3.)*w/7.
		box(x,.517,.379,w/7.-.063,.67,.092,OAK,WOOD)
		jewel(x,.822,.449,.052,BRASS)
		if j==0:_candle(x,1.171,.199)
		elif j%2:_mug(x,1.171,.061)
		else:_bottle(x,1.171,-.133,PINE)

func _shelf():
	box(0,1.21,-.309,2.38,2.426,.112,BEAM,WOOD)
	for s in S:box(1.136*s,1.21,0,.128,2.426,.682,OAK,WOOD)
	for i in 5:
		var y:=.23+i*.544
		box(0,y,0,2.417,.102,.737,OAK,WOOD)
		if i==4:continue
		for j in 7:
			var x:=(j-3.)*.285
			if i==2 or j%3==1:
				box(x,y+.246,.045,.216,.388,.369,vary([cloth,ROSE,PINE][j%3]),CLOTH)
				box(x,y+.27,.231,.222,.073,.021,BRASS,METAL)
			else:_bottle(x,y+.054,.047,[PINE,IRON,ROSE][j%3])

func _kegs():
	for s in S:
		for i in 3:barrel((i-1.)*.724,s*.362,0.,.963)
	for i in 2:barrel(.364-i*.724,.087,1.012,.929)

func _supper():
	_table(2.807,1.16)
	for s in S:
		box(0,.457,s*.942,2.63,.118,.296,OAK,WOOD)
		for t in S:
			box(t*.974,.221,s*.942,.136,.438,.25,BEAM,WOOD)
			var x:float=t*.77
			var z:float=s*.313
			# A split loaf, the lighter cuts baked into its crust.
			band(x,z,.845,.171,.021,IVORY)
			ring(x,z,.866,.171,.899,.233,IVORY)
			ring(x,z,.899,.233,.908,.239,cloth,CLOTH)
			var crust:=vary(Color("d88b41"))
			ring(x,z,.867,.128,.926,.151,crust)
			ring(x,z,.926,.151,.984,.083,crust)
			ring(x,z,.984,.083,1.002,0.,crust)
			for u in [-.046,.023]:
				rod(Vector3(x+u-.026,.982,z-.057),Vector3(x+u+.037,.986,z+.058),.019,IVORY)
			_mug(x-.387,.846,z-.076)
	_bottle(.073,.844,-.072,PINE)
	_candle(-.241,.844,.104)

func _stove():
	box(0,1.01,0,2.14,2.02,.939,STONE_GREY)
	box(0,.761,.482,1.52,1.198,.116,SOOT)
	for s in S:box(s*.883,.84,.452,.287,1.68,.37,wall)
	box(0,1.667,.148,2.263,.171,1.142,BEAM,WOOD)
	box(0,2.561,-.156,1.143,1.685,.841,wall)
	for i in 7:
		var x:=(i-3.)*.171
		rod(Vector3(x,.247,.578),Vector3(x+.072,rng.randf_range(.75,1.321),.602),.167,FIRE,LIGHT,6,.009)
		box(x,.288,.608,.041,.556,.057,IRON,METAL)
	rod(Vector3(-.84,.338,.651),Vector3(.84,.338,.651),.064,IRON,METAL)
	_bottle(.773,1.763,.499,PINE)
	_candle(-.749,1.763,.475)

func _carpet(long:bool):
	var w:=1.269 if long else 1.946
	var d:=4.36 if long else 2.21
	var c:=cloth.darkened(.18 if long else .11)
	box(0,.011,0,w*2.,.018,d*2.,c,CLOTH)
	for s in S:
		for dist in [.066,.186]:
			box(s*(w-dist),.024,0,.045,.009,d*2.,BRASS,CLOTH)
			box(0,.024,s*(d-dist),w*2.,.009,.047,BRASS,CLOTH)
		for j in 17:
			box((j-8.)*w*.117,.015,s*(d+.099),.047,.012,.221,IVORY,CLOTH)
	for i in 12:
		var a:=i*TAU/12
		var b:=a+TAU/12
		var p:=polar(0,.026,0,w*.292,a)
		var q:=polar(0,.026,0,w*.292,b)
		var r:=polar(0,.026,0,w*(.71 if i%2 else .521),(a+b)*.5)
		face([p,q,r],BRASS if i%2 else IVORY,CLOTH)
		rod(p,q,.021,BRASS,CLOTH)

func _harp():
	band(0,0,.021,.595,.182,OAK,WOOD,8)
	rod(Vector3(-.571,.187,0),Vector3(-.482,2.214,0),.097,BRASS,METAL)
	rod(Vector3(.553,.187,0),Vector3(-.482,2.214,0),.144,OAK)
	rod(Vector3(.553,.187,0),Vector3(.58,2.521,0),.094,BRASS,METAL)
	rod(Vector3(-.482,2.214,0),Vector3(.58,2.521,0),.088,OAK)
	for i in 7:rod(Vector3(.499-i*.143,.291+i*.275,0),Vector3(.499-i*.143,2.502-.039*i,0),.011,IVORY,METAL)

func _crates():
	for i in 5:
		var x:=(i%2-.5)*1.116 if i<4 else .216
		var z:=(floorf(i/2.)-.5)*.947 if i<4 else .102
		var y:=.432 if i<4 else 1.291
		box(x,y,z,1.082,.844,.916,vary(OAK),WOOD)
		for s in S:
			box(x+s*.491,y,z,.095,.861,.95,BEAM,WOOD)
			box(x,y+s*.373,z,1.109,.112,.934,BEAM,WOOD)
		rod(Vector3(x-.476,y-.377,z+.471),Vector3(x+.476,y+.377,z+.471),.056,BEAM)

	# A two-pan balance on the upper case. Its beam and slings lean
	# towards the weights, with coins on the opposite tray.
	var base:=start(Vector3(.216,1.722,.102))
	band(0,0,.0,.181,.082,BRONZE,METAL)
	rod(Vector3(0,.08,0),Vector3(0,.719,0),.046,BRASS,METAL,8)
	var arm:=Vector3(.337,.052,0)
	var pivot:=Vector3(0,.61,0)
	rod(pivot-arm,pivot+arm,.027,BRASS,METAL)
	jewel(0,.612,.025,.071,BRONZE)
	for side in S:
		var hook:Vector3=pivot+arm*side
		var y:=hook.y-.367
		var x:=hook.x
		for j in 3:rod(hook,polar(x,y+.054,0,.172,j*TAU/3.),.011,BRONZE,METAL)
		ring(x,0,y,.102,y+.054,.172,BRASS,METAL)
		band(x,0,y,.107,.019,BRASS,METAL)
		band(x,0,y+.019,.074,.151 if side<0. else .049,IRON if side<0. else BRASS,METAL)
	frame=base

func _fabrics():
	_table(2.346,1.029)
	for i in 4:
		var x:=(i-1.5)*.554
		var c:Color=[cloth,ROSE,PINE,roof][i]
		for s in S:rod(Vector3(x,.997,s*.43),Vector3(x+.001,.997,0),.139,c,CLOTH,8)
		rod(Vector3(x,1.273,-.41),Vector3(x,1.273,.431),.139,c.lightened(.27),CLOTH,8)
		box(x,.537,.531,.387,.771,.039,c,CLOTH)
		box(x,.272,.553,.387,.069,.021,BRASS,CLOTH)

func _tools():
	for s in S:box(s*1.061,1.042,0,.176,2.082,.43,BEAM,WOOD)
	for h in [.161,1.078,1.924]:box(0,h,0,2.32,.132,.344,OAK,WOOD)
	for i in 5:
		var x:=(i-2.)*.404
		if i%2:
			rod(Vector3(x,.184,.198),Vector3(x,1.721,.207),.043,OAK)
			box(x,1.613,.191,.32,.217,.234,IRON,METAL)
			box(x,1.648,.191,.116,.324,.15,BRASS,METAL)
		else:
			box(x,.813,.202,.122,1.23,.074,SNOW,METAL)
			rod(Vector3(x,.201,.202),Vector3(x,.067,.202),.061,SNOW,METAL,4,.008)
			box(x,1.438,.211,.347,.071,.122,BRASS,METAL)
			rod(Vector3(x,1.421,.218),Vector3(x,1.857,.218),.051,BEAM)
			jewel(x,1.826,.223,.071,BRASS)

func _grindstone():
	for s in S:
		rod(Vector3(-.61,.083,s*.469),Vector3(0,1.034,s*.469),.119,BEAM)
		rod(Vector3(.61,.083,s*.469),Vector3(0,1.034,s*.469),.119,BEAM)
	rod(Vector3(0,1.011,-.312),Vector3(0,1.011,.312),.748,STONE_GREY,STONE,14)
	rod(Vector3(0,1.011,-.727),Vector3(0,1.011,.727),.151,BRASS,METAL,7)
	rod(Vector3(0,1.011,.718),Vector3(.336,1.313,.718),.068,IRON,METAL)
	rod(Vector3(.336,1.313,.718),Vector3(.336,1.313,.963),.068,BEAM)

func _ore_pile():
	for i in 15:
		var x:=rng.randf_range(-.729,.729)
		var z:=rng.randf_range(-.709,.709)
		ring(x,z,.021,.337,.551-absf(z*x),.191,vary(SOOT),STONE,6)
	for i in 5:jewel((i-2.)*.264,.523,sin(i)*.338,.193,vary(BRONZE),METAL)

func _trough():
	box(0,.348,0,2.572,.698,1.248,OAK,WOOD)
	box(0,.703,0,2.42,.022,1.112,WATER_BLUE,WATER)
	for s in S:
		box(s*1.234,.684,0,.147,.273,1.233,BEAM,WOOD)
		box(0,.686,s*.567,2.59,.281,.154,BEAM,WOOD)
		box(s*1.016,.366,0,.088,.735,1.304,IRON,METAL)

	# Forging tongs rest on the rim. Only the tips sit in the water.
	for s in S:
		var joint:=Vector3(-.43,.82,0)
		rod(Vector3(-1.28,.88,.141*s),joint,.034,IRON,METAL,6)
		rod(joint,Vector3(-.117,.69,-.052*s),.048,SOOT,METAL,6)
	band(-.43,0,.813,.052,.057,BRASS,METAL)
	for r in [.143,.244,.371]:
		ring(-.117,0,.719,r,.721,r+.013,IVORY,STONE,16)

func _altar():
	box(0,.163,0,3.124,.341,1.257,wall)
	box(0,.659,0,2.717,.721,.941,IVORY)
	_frieze(0,1.034,0,3.128,1.223)
	for s in S:
		_candle(1.284*s,1.148,.211)
		_candle(1.081*s,1.148,-.178)
		face([Vector3(0,1.17,.423),Vector3(s*.472,1.248,.423),Vector3(s*.472,1.248,-.381),Vector3(0,1.17,-.381)],IVORY,STONE)
	for i in 7:jewel((i-3.)*.326,.663,.529,.099,light,GLASS)
	# Two brass clasps and a bookmark draped over the front of the altar.
	for s in S:box(.437*s,1.251,.327,.082,.026,.185,BRASS,METAL)
	rod(Vector3(0,1.184,.22),Vector3(0,1.158,.62),.035,ROSE,CLOTH)
	rod(Vector3(0,1.158,.62),Vector3(.038,.745,.598),.035,ROSE,CLOTH)
	jewel(.038,.732,.6,.056,BRASS)

func _sanctuary():
	match province:
		2,17,19:_dragon()
		5,28:_dome()
		10,14:_warrior()
		11,25:_bell()
		15,16:_codex()
		18:
			# Paired votives for the two deities of the First Temple.
			for s in S:
				var x:float=.681*s
				var h:float=2.679-.337*s
				ring(x,0,0,.433,h,.191,DARK,METAL,8)
				for i in 3:band(x,0,h-.151*i,.246,.083,BRASS,METAL,8)
				jewel(x,h+.37,0,.307,Color("d74067") if s<0 else Color("ddb7ed"),GLASS)
			_codex()
		34:_masks()
		20:
			start(Vector3.ZERO,0.,.511)
			_clock()
		21,22,23:_mirrors()
		27:_soul()
		29:_monument("stone_tree")
		30:_source()
		32:
			start(Vector3.ZERO,0.,.663)
			_tree()
		33:_landmark("jade")
		35:_mirror_gallery()
		_:_sunburst()

func _sunburst():
	box(0,.267,0,2.672,.511,1.212,wall)
	rod(Vector3(0,.493,0),Vector3(0,2.19,0),.169,BRASS,METAL,8)
	for i in 16:
		var a:=i*TAU/16.
		var p:=Vector3(cos(a),sin(a),0)
		var c:=Vector3(0,2.249,0)
		rod(c+p*.657,c+p*(1.498 if i%2 else 1.094),.147,BRASS,METAL,4,.003)
		jewel(p.x*.687,c.y+p.y*.687,.113,.124,light,GLASS)
	rod(Vector3(0,2.249,-.166),Vector3(0,2.249,.134),.673,light,LIGHT,16)
	jewel(0,2.249,.257,.41,IVORY,GLASS)

func _votive():
	_table(1.71,.889)
	for i in 10:_candle((i%5-2.)*.281,.847,-.19+.362*floorf(i/5.))

func _pews():
	for i in 3:
		var z:=(i-1.)*1.151
		box(0,.469,z,2.331,.123,.518,OAK,WOOD)
		box(0,.799,z+.234,2.331,.514,.114,BEAM,WOOD)
		for s in S:box(.981*s,.233,z,.136,.472,.423,BEAM,WOOD)

func _column():
	band(0,0,.018,.579,.369,wall,STONE,10)
	band(0,0,.387,.516,.153,BRASS,METAL,10)
	ring(0,0,.539,.414,3.812,.32,IVORY,STONE,12)
	band(0,0,3.818,.421,.217,BRASS,METAL,10)
	band(0,0,4.033,.553,.227,wall,STONE,10)
	flag(0,3.814,.397,.773,1.676,cloth)
	jewel(0,4.493,0,.242,light,GLASS)

func _throne():
	box(0,.13,0,3.319,.246,2.147,wall)
	box(0,.351,-.21,2.911,.219,1.694,IVORY)
	box(0,.696,0,1.342,.506,1.199,BRASS,METAL)
	box(0,.99,0,1.219,.173,1.071,ROSE,CLOTH)
	box(0,1.829,-.543,1.477,2.628,.209,BRONZE,METAL)
	box(0,1.897,-.439,1.193,1.949,.167,ROSE,CLOTH)
	for i in 5:
		var x:=(i-2.)*.307
		rod(Vector3(x,3.051,-.541),Vector3(x,3.852-absf(x),-.541),.156,BRASS,METAL,5,.021)
		jewel(x,3.16,-.402,.099,light,GLASS)
	for s in S:
		box(s*.699,1.29,.018,.147,.163,1.133,BRASS,METAL)
		box(s*.699,.894,.442,.164,.836,.167,BRASS,METAL)
		jewel(s*.699,1.411,.454,.119,BRASS)

func _court():
	band(0,0,0,.519,.372,wall,STONE,8)
	ring(0,0,.376,.393,1.523,.227,BRASS,METAL,8)
	ring(0,0,1.516,.268,1.836,.511,BRONZE,METAL,8)
	for i in 6:
		var p:=polar(0,1.841,0,.307,TAU*i/6.)
		rod(p,p+Vector3(-.042,rng.randf_range(.31,.742),.048),.169,FIRE,LIGHT,5,.011)

func _table_map():
	_table(1.64,2.974)
	box(0,.858,0,1.384,.024,2.742,IVORY,CLOTH)
	for i in 13:
		var x:=rng.randf_range(-.449,.449)
		var z:=rng.randf_range(-1.106,1.116)
		if absf(z)<.275:continue
		x=.36*signf(x) if absf(x-.23*sin(3.*z))<.211 else x
		ring(x,z,.876,.175,rng.randf_range(1.053,1.259),.057,STONE_GREY if i%2 else PINE,STONE,5)
	for s in S:
		rod(Vector3(s*.389,.86,s*.952),Vector3(s*.389,1.479,s*.952),.024,BRASS,METAL)
		flag(s*.389+.132,1.426,s*.952,.241,.179,ROSE if s>0 else cloth)

	# The brass ford links the two camps across a river of blue tiles.
	for i in 10:
		var z:=(i-5)*.261
		var a:=Vector3(.23*sin(z*3.),.882,z)
		var b:=Vector3(.23*sin((z+.261)*3.),.882,z+.261)
		rod(a,b,.035,WATER_BLUE,CLOTH)
	for i in 7:
		box((i-3)*.081,.932,0,.067,.052,.24,OAK,WOOD)
	for s in S:
		for i in 3:
			var x:float=s*(.33+i*.122)
			band(x,0,.874,.056,.09,BRONZE,METAL,8)
			jewel(x,1.,0,.049,ROSE if s<0 else cloth,CLOTH)

func _bars():
	for i in 12:box((i-5.5)*.397,1.375,0,.073,2.755,.074,IRON,METAL)
	for y in [.243,1.37,2.676]:box(0,y,0,4.465,.106,.141,IRON,METAL)
	jewel(.17,1.374,.112,.108,BRASS)

func _pillow(x:float):
	var c:=IVORY
	var old:=start(Vector3(x,.875,-.999))
	frame.basis=frame.basis.scaled(Vector3(.461,.286,.347))
	ring(0,0,-.33,.77,-.11,1.,c.darkened(.14),CLOTH,16)
	ring(0,0,-.11,1.,.13,.95,c,CLOTH,16)
	ring(0,0,.13,.95,.43,.61,c,CLOTH,16)
	ring(0,0,.43,.61,.5,0.,c,CLOTH,16)
	frame=old

func _bed():
	box(0,.288,0,2.111,.497,3.079,BEAM,WOOD)
	box(0,.618,0,1.979,.341,2.876,IVORY,CLOTH)
	# Each course wraps the foot and both sides of the bed. A shallow
	# sag, turned-down hem and paired woven borders replace a flat slab.
	var stripes:=[[-.67,-.51,cloth.lightened(.27)],[-.51,.92,cloth],[.92,1.01,IVORY],
		[1.01,1.14,cloth],[1.14,1.21,BRASS],[1.21,1.435,cloth]]
	for s in S:
		var prev:=Vector3.ZERO
		for i in 15:
			var x:float=s*(minf(i,12)*.083+.05*maxi(0,i-12))
			var y:=.91+.024*cos(x*13.)-.075*pow(x,6.)-.06*maxi(0,i-12)
			var p:=Vector3(x,y,0)
			if i:
				for stripe in stripes:
					var a:Vector3=Vector3.BACK*stripe[0]
					var b:Vector3=Vector3.BACK*stripe[1]
					var points:=[prev+a,prev+b,p+b,p+a]
					if s<0:points.reverse()
					face(points,stripe[2],CLOTH)
				var lip:=Vector3.BACK*1.435
				face([prev+lip,p+lip,Vector3(x,.621,1.435),Vector3(prev.x,.621,1.435)],cloth,CLOTH)
				rod(prev+Vector3.FORWARD*.659,p+Vector3.FORWARD*.659,.042,cloth.lightened(.36),CLOTH,6)
			prev=p
		_pillow(s*.46)
		for t in S:
			band(s,1.428*t,0.,.115,1.34,OAK,WOOD,8)
			band(s,1.428*t,1.23,.134,.064,BRONZE,METAL,8)
			jewel(s,1.411,t*1.428,.138,BRASS)
	box(0,1.058,-1.426,2.128,.617,.181,BEAM,WOOD)

func _planter():
	_table(2.339,.918)
	for i in 4:
		var x:=(i-1.5)*.556
		ring(x,0,.851,.157,1.167,.241,OAK,STONE,8)
		band(x,0,1.167,.254,.086,BRONZE,STONE,8)
		band(x,0,1.252,.221,.011,SOOT,STONE,8)
		for j in 5:
			var p:=polar(x,1.571+rng.randf_range(-.07,.229),0,.227,TAU*j/5.)
			rod(Vector3(x,1.258,0),p,.019,PINE,WOOD)
			var old:=start(p,0.,.217)
			_spray(Vector3.ZERO,j*1.174,PINE)
			frame=old
			jewel(p.x,p.y,p.z,.079,ROSE if i%2 else FIRE,CLOTH)
