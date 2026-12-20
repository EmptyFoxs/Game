extends "res://wild/places/harbours.gd"

# Wrapping the original atelier keeps each complete house, its shutters,
# canopy, flowerpots and signs on a single material / one draw call.
var province:=0
var biome: String
const LOCAL_COLORS = {
	2:["d7c698","7d1e26","494447","f6ac67"], 16:["716383","65245e","241d35","65d6bc"],
	17:["817679","963c38","4b3444","ceaf8c"], 18:["685567","731e4e","241e32","f06986"],
	27:["868c97","70413b","454554","ec9781"], 28:["b99f71","4a8843","274730","59e7c7"],
	29:["837b78","696854","555b73","867aff"], 30:["5c3c46","b91d2a","20162d","ee5630"],
	31:["d8c49e","a03f29","8a553d","f6c867"], 32:["d8be97","4e922f","236646","90e571"],
	33:["cedebc","287952","206350","4dffba"], 34:["716f83","452b6e","332950","ab8bf9"],
	35:["deb393","ad592a","756749","f4be5c"]
}

func _local(palette:int,theme:String,kind:String):
	id=palette
	biome=theme
	rng.seed=12371+id*319+kind.hash()
	var swatch:Array=LOCAL_COLORS.get(province,HERALDRY[id])
	wall=Color(swatch[0])
	cloth=Color(swatch[1])
	roof=Color(swatch[2])
	light=Color(swatch[3])

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	_local(palette,theme,kind)
	match kind:
		"castle":_keep()
		"square":_square()
		"arch":_arch()
		"chapel":
			_temple()
			_portal(0,.35,1.88,.75,2.77,true)
		"inn","house":_lodge(kind=="inn")
		"shop":_bazaar()
		"smithy":_smithy()
		"board":_notices()
		"stable":_stables()
		"saga":_desk()
		"portal":_gate()
		"cellar":_vault(false)
		"dungeon":_vault(true)
		"wall":_fence()
		"outside":_landscape()
		"skull","cat","statue","easel","stone_tree":_monument(kind)
		"ore":_ore()
		"timber_heap":_timber()
		"cage","wagon","frost","jade":_landmark(kind)
		_:return mesh(palette,kind)
	var yards:={"castle":Vector2(3.47,1.71),"chapel":Vector2(2.04,1.962),"inn":Vector2(2.03,2.13),
		"house":Vector2(2.01,1.91),"smithy":Vector2(2.58,2.03),"stable":Vector2(2.39,1.78),
		"shop":Vector2(2.764,1.617),"cellar":Vector2(1.813,1.379),"dungeon":Vector2(2.71,1.73)}
	if yards.has(kind):_garden(yards[kind])
	return finish()

func _keep():
	var bastion:=biome in ["mine","fort","bones","ruins","ash","clay"]
	for s in S:
		var old:=start(Vector3(s*2.52,0,.26))
		_spire(1.175,5.3,bastion)
		frame=old
		flag(s*2.52,4.04,1.467,.83,2.38,cloth)
	box(0,1.94,-.44,4.12,3.88,2.96,wall)
	_frieze(0,3.86,-.44,4.33,3.26)
	box(0,.22,-.44,4.6,.44,3.43,STONE_GREY)
	_portal(0,.24,1.31,.99,3.21,true)
	jewel(0,3.51,1.37,.19,light,GLASS)
	for i in 5:box((i-2.)*.93,4.21,.935,.54,.56,.63,wall)
	for j in 3:box(0,.051+j*.098,1.91-.222*j,2.7-.12*j,.098,.253,IVORY)
	for s in S:lantern(s*1.521,1.65,0.,1.02)
	_banner(3.92)

func _lodge(inn:bool):
	var flat:=biome in ["clay","mine","ash","steppe","fort"]
	var h:=4.88 if inn else 2.85
	var d:=2.05 if inn else 1.77
	if flat:
		box(0,h*.5,0,3.79,h,2*d,wall)
		_frieze(0,h,0,4.06,2*d+.26)
		for s in S:
			for z in S:box(s*1.8,h*.5+.2,z*(d-.11),.38,h+.42,.38,wall)
			_portal(1.24*s,1.08,d+.038,.297,1.052)
			if inn:_portal(1.24*s,3.11,d+.038,.297,1.173)
		_portal(0,.05,d+.051,.62,2.28,true)
		for i in 6:box(-1.65+i*.65,h-.23,d+.15,.21,.23,.57,BEAM,WOOD)
		if inn:flag(0,4.56,d+.07,.71,1.34,cloth)
		for j in 3:barrel(.79,-1.34+.67*j,h+.07,.8)
	else:
		_house(3.84,2*d,h)
	if inn:
		barrel(1.82,d+.11,0.,.85)
		# A gilded tankard hanging from a wrought iron bracket.
		rod(Vector3(-1.43,3.11,d),Vector3(-1.43,3.11,d+.85),.061,IRON,METAL)
		rod(Vector3(-1.43,3.11,d+.62),Vector3(-1.43,2.73,d+.62),.029,BRASS,METAL)
		band(-1.43,d+.62,2.29,.21,.43,BRASS,METAL,8)
		band(-1.43,d+.62,2.72,.23,.08,IVORY,STONE,8)
		for s in S:
			var p:=Vector3(-1.43,2.51+.132*s,d+.62)
			rod(p,p+Vector3.RIGHT*.34,.044,BRASS,METAL)
		rod(Vector3(-1.09,2.38,d+.62),Vector3(-1.09,2.64,d+.62),.036,BRASS,METAL)
	if biome=="wood":
		for s in S:
			for i in 9:
				var p:=Vector3(s*1.85,h-.22*i,d+.1)
				_spray(p,s*PI*.29+i*.6,PINE)
				jewel(p.x,p.y,p.z+.1,.098,vary(ROSE),CLOTH)

func _bazaar():
	box(0,1.44,-.68,5.31,2.88,2.18,wall)
	_frieze(0,2.85,-.68,5.51,2.5)
	_roof(2.94,1.94,2.96,1.22)
	_portal(0,.05,.49,.59,2.38,true)
	for s in S:
		var old:=start(Vector3(s*1.81,0,1.05),s*.053,.71)
		_stall()
		frame=old

func _smithy():
	var old:=start(Vector3(-.84,0,0))
	_house(3.19,3.71,2.87)
	frame=old
	old=start(Vector3(1.69,0,-.52),0.,.636)
	_forge()
	frame=old
	old=start(Vector3(1.77,0,1.57),0.,.91)
	_anvil()
	frame=old
	rod(Vector3(.19,3.54,0),Vector3(1.74,2.93,0),.122,OAK)
	box(1.69,3.23,-.52,.62,2.87,.63,SOOT)
	_frieze(1.69,4.66,-.52,.78,.79)
	jewel(1.69,4.73,-.52,.191,FIRE,LIGHT)

func _notices():
	for s in S:
		box(s*.785,1.06,0,.145,2.13,.151,BEAM,WOOD)
		band(s*.785,0,0,.152,.208,BRONZE,METAL)
	for i in 4:box(0,.782+.27*i,.09,1.94,.256,.1,OAK,WOOD)
	_roof(1.13,.43,1.89,.32)
	for i in 6:
		var x:=(i%3-1.)*.533+rng.randf_range(-.08,.08)
		var y:=.94+floorf(i/3.)*.52
		box(x,y,.155,.39,.449,.019,IVORY if i%2 else wall)
		for k in 3:box(x,y-.111+.08*k,.174,.26-.023*k,.023,.012,BEAM,WOOD)
		jewel(x,y+.136,.172,.051,ROSE,METAL)

func _stables():
	_roof(2.89,2.19,2.83,1.41)
	for s in S:
		for t in S:box(s*2.36,1.42,t*1.7,.26,2.84,.244,BEAM,WOOD)
		for j in 4:box(s*2.35,.23+j*.319,0,.16,.29,3.76,OAK,WOOD)
		box(s*.85,1.43,1.71,.155,2.86,.178,OAK,WOOD)
		for j in 4:box(s*1.59,.23+j*.319,1.69,1.45,.29,.12,OAK,WOOD)
		# Animals poking their heads over the stall boards.
		var c:=OAK if s<0. else SOOT
		rod(Vector3(s*1.63,.93,.74),Vector3(s*1.66,1.89,1.59),.34,c,WOOD,7,.21)
		rod(Vector3(s*1.66,1.88,1.61),Vector3(s*1.49,1.49,2.08),.217,c,WOOD,7,.142)
		for t in S:
			var tip:=Vector3(s*1.66+t*.142,1.95,1.61)
			rod(tip,tip+Vector3(.048*t,.285,-.13),.082,c,WOOD,4,.014)
			jewel(s*1.64+t*.202,1.817,1.735,.044,DARK)
		rod(Vector3(s*1.52,1.536,2.043),Vector3(s*1.535,1.592,1.986),.178,BRASS,METAL,7)
	box(0,.85,-1.62,4.84,1.74,.188,BEAM,WOOD)
	for h in [.54,1.08]:box(0,h,1.752,1.71,.214,.114,BEAM,WOOD)
	rod(Vector3(-.817,.18,1.84),Vector3(.824,1.24,1.84),.072,OAK)
	for i in 7:
		var a:=PI*.23+i*.342
		var b:=a+.342
		rod(Vector3(cos(a)*.452,2.6-.485*sin(a),1.85),Vector3(cos(b)*.452,2.6-.485*sin(b),1.85),.082,BRASS,METAL,6)

func _desk():
	for s in S:
		for t in S:box(.927*s,.469,.487+t*.248,.108,.947,.099,BEAM,WOOD)
	box(0,.96,.487,2.23,.127,.862,OAK,WOOD)
	for i in 4:box(-.733,1.078+.104*i,.5,.5,.097,.402,ROSE if i%2 else PINE,CLOTH)
	for s in S:
		face([Vector3(0,1.044,.24),Vector3(.339*s,1.134,.24),Vector3(.339*s,1.134,.781),Vector3(0,1.045,.781)],IVORY,STONE)
		for j in 4:box(.163*s,1.098,.361+j*.094,.191,.018,.024,BEAM,WOOD)
	band(.612,.415,1.015,.107,.194,IRON,METAL,8)
	rod(Vector3(.612,1.109,.421),Vector3(.849,1.66,.35),.026,IVORY,WOOD)
	jewel(.812,1.56,.36,.078,IVORY,CLOTH)
	lantern(.986,.683,1.018,.31)

func _gate():
	var color:=Color("55e4f9").lerp(light,.23)
	for s in S:
		var x:float=s*1.392
		band(x,0,0,.433,.34,wall,STONE,8)
		band(x,0,.34,.33,.13,BRASS,METAL,8)
		band(x,0,.47,.274,1.4,roof,TILE,8)
		band(x,0,1.87,.33,.136,BRASS,METAL,8)
		jewel(x,2.17,0,.211,color,LIGHT)
	for i in 24:
		var a:=i*TAU/24
		var b:=a+TAU/24
		var p:=Vector3(1.27*sin(a),1.47+1.27*cos(a),0)
		var q:=Vector3(1.27*sin(b),1.47+1.27*cos(b),0)
		rod(p,q,.149,BRONZE if i%2 else BRASS,METAL,7)
		var ray:=Vector3(sin(a),cos(a),0)
		rod(p-.153*ray,q-.153*ray,.051,color,LIGHT,5)
		if i%2==0:jewel(p.x,p.y,.164,.094,color,LIGHT)
		if i%3==0:rod(p+.1*ray,p+.511*ray,.147,BRASS,METAL,4,.01)
		face([p,q,Vector3(0,1.47,0)],Color("27769c"),WATER)
	box(0,.076,0,2.92,.166,1.44,STONE_GREY)
	_frieze(0,.165,0,2.38,.93)

func _vault(cave:bool):
	var w:=2.79 if cave else 1.817
	box(0,.977,-.18,w*1.7,1.957,2.88,STONE_GREY if cave else wall)
	if cave:
		for i in 15:
			var x:=rng.randf_range(-w+.42,w-.42)
			var r:=rng.randf_range(.41,1.02)
			var z:=rng.randf_range(-.98,.33)
			var top:=3.64-absf(x)*.63+rng.randf_range(-.34,.83)
			ring(x,z,0,r+.11,top,r*.49,vary(STONE_GREY),STONE,6)
			ring(x,z,top,r*.49,top+.496,.08,wall,STONE,6)
		for s in S:
			for j in 3:
				var x:float=s*(1.343+j*.48)
				ring(x,1.219,0,.523,2.87-.71*j,.21,vary(wall),STONE,6)
				jewel(x,2.87-.71*j,1.24,.257,light,GLASS)
		_portal(0,.067,1.354,.988,2.695,true)
		for s in S:lantern(s*1.221,1.74,0.,.852)
	else:
		_frieze(0,1.97,-.18,3.91,3.12)
		_roof(w+.195,1.71,2.08,.754)
		_portal(0,.023,1.327,.671,1.87,true)
		for s in S:
			barrel(s*1.177,1.498,0.,.93)
			for i in 3:box(s*(.872+.164*i),1.299,1.32,.066,.604,.097,IRON,METAL)

func _fence():
	if biome=="dock":
		box(0,-.441,1.31,9.999,.814,3.54,BEAM,WOOD)
		for j in 17:box(-4.7+j*.585,-.02,1.31,.56,.115,3.46,OAK,WOOD)
		for i in 5:
			band(-4+i*2,0,-1.,.181,2.14,BEAM,WOOD,8)
			band(-4+i*2,0,.888,.21,.091,BRASS,METAL,8)
		for y in [.392,.811]:box(0,y,-.089,10,.108,.122,BEAM,WOOD)
	elif biome in ["steppe","wood","bones"]:
		for i in 29:
			var x:=-4.815+i*.344
			var h:=rng.randf_range(1.11,1.68)
			var c:=vary(IVORY if biome=="bones" else OAK)
			var m:=STONE if biome=="bones" else WOOD
			band(x,0,-.11,.169,h,c,m,5)
			ring(x,0,h-.11,.169,h+.45,.009,c,m,5)
		for j in 2:box(0,.35+.681*j,.118,10,.145,.096,BEAM,WOOD)
	elif biome in ["ash","mine","crystal","shade"]:
		for j in 10:
			var p:=Vector3(-4.53+j,.146,.11)
			var h:=rng.randf_range(1.077,2.35)
			ring(p.x,p.z,-.24,.864,h,.39,vary(wall),STONE,6)
			ring(p.x,p.z,h,.39,h+.376,.118,wall,STONE,6)
			if j%2==0:
				rod(p+Vector3.BACK*.49,p+Vector3(.34,h*.861,.92),.122,light,GLASS,5,.02)
	else:
		box(0,.861,0,10,1.724,.47,wall)
		box(0,1.76,0,10,.141,.56,IVORY)
		for i in 8:box(-4.4+i*1.25,2.027,0,.71,.45,.436,SNOW if biome=="ice" else wall)
		for i in 2:
			box(-4.814+i*5.,1.24,.076,.754,2.46,.771,STONE_GREY)
			_frieze(-4.814+i*5.,2.46,.076,.838,.838)
			jewel(-4.814+i*5.,2.769,.076,.182,light,GLASS)

func _landscape():
	var sea:=biome in ["dock","ash","ice"]
	if sea:
		var col:=WATER_BLUE
		if biome=="ash":col=Color("f2350c")
		if biome=="ice":col=Color("70b9cb")
		box(0,-.842,0,103,.217,103,col,WATER)
	else:
		var soil:=PINE if biome in ["wood","city","jade","temple"] else wall.darkened(.56)
		box(0,-.293,0,103,.57,103,soil)
	# Outlying silhouettes are deliberately coarser than the streets.
	for i in 72:
		var a:=i*TAU/72.
		var r:=rng.randf_range(28.,38.)/maxf(absf(sin(a)),absf(cos(a)))
		var p:=polar(0,0,0,r,a)
		var h:=rng.randf_range(3.,11.)*(.44 if biome=="dock" else 1.)
		var c:=vary(wall.darkened(.31))
		ring(p.x,p.z,-1.,5.6,h*.68,2.31,c,STONE,6)
		ring(p.x,p.z,h*.68,2.31,h,.16,SNOW if biome=="ice" else c,STONE,6)

func _monument(kind:String):
	band(0,0,0,1.06,.169,wall,STONE,8)
	band(0,0,.168,.883,.14,BRASS,METAL,8)
	match kind:
		"stone_tree":
			band(0,0,.296,.356,2.307,wall,STONE,7)
			for i in 7:
				var p:=polar(0,1.937+.208*i,0,1.274,i*2.39)
				var q:=p+Vector3.UP*(.88+.08*i)
				rod(Vector3(0,1.+i*.242,0),p,.191,STONE_GREY,STONE,6,.138)
				rod(p,q,.149,wall,STONE,6,.031)
				jewel(q.x,q.y,q.z,.235,light,GLASS)
			rod(Vector3(0,2.601,0),Vector3(-.351,4.87,.13),.35,wall,STONE,6,.027)
		"easel":
			for s in S:rod(Vector3(s*.718,.312,.336),Vector3(0,2.448,0),.074,OAK)
			rod(Vector3(0,.321,-.77),Vector3(0,2.448,0),.074,OAK)
			box(0,1.5,.338,1.52,1.303,.079,BRASS,METAL)
			box(0,1.5,.401,1.424,1.192,.048,Color("ebccab"),CLOTH)
			face([Vector3(-.663,.923,.451),Vector3(.417,.923,.451),Vector3(-.291,1.789,.451)],PINE,CLOTH)
			face([Vector3(-.228,.924,.459),Vector3(.683,.924,.459),Vector3(.334,1.382,.459)],cloth,CLOTH)
			jewel(.38,1.79,.451,.186,FIRE,GLASS)
		"skull":
			box(0,.736,0,1.227,.688,.91,IVORY)
			ring(0,0,.847,.881,1.717,.988,IVORY,STONE,8)
			ring(0,0,1.717,.988,2.227,.471,IVORY,STONE,8)
			for s in S:
				box(s*.401,1.346,.877,.45,.467,.155,DARK,METAL)
				rod(Vector3(s*.722,1.61,0),Vector3(s*1.294,2.73,0),.225,IVORY,STONE,6,.016)
				jewel(s*.41,1.369,.977,.093,light,LIGHT)
			for i in 5:box((i-2.)*.238,.722,.513,.167,.378,.166,IVORY)
		"statue":
			band(0,0,.287,.757,.413,wall,STONE,8)
			ring(0,0,.705,.671,1.803,.282,IVORY,STONE,9)
			ring(0,0,1.803,.282,2.542,.462,IVORY,STONE,9)
			band(0,0,1.93,.366,.139,BRASS,METAL,9)
			rod(Vector3(0,2.513,0),Vector3(0,3.132,.081),.261,IVORY,STONE,8)
			jewel(0,3.172,.095,.246,BRASS)
			for s in S:
				rod(Vector3(s*.39,2.44,0),Vector3(s*.734,2.356,.497),.143,IVORY,STONE,7)
				rod(Vector3(s*.734,2.356,.497),Vector3(s*.721,2.775,.667),.146,IVORY,STONE,7,.094)
				jewel(s*.721,2.961,.659,.14,light,GLASS)
		"cat":
			ring(0,0,.297,.614,1.646,.371,BRONZE,METAL,9)
			ring(0,.167,1.572,.417,2.14,.51,BRONZE,METAL,9)
			for s in S:
				rod(Vector3(s*.313,1.942,.111),Vector3(s*.419,2.53,.152),.175,BRONZE,METAL,5,.008)
				jewel(s*.205,1.923,.581,.112,light,GLASS)
				rod(Vector3(s*.184,1.227,.41),Vector3(s*.228,.449,.601),.15,BRONZE,METAL,7)
				jewel(s*.226,.432,.673,.163,BRASS)
			jewel(0,1.778,.627,.11,BRASS)
			rod(Vector3(-.353,.504,-.205),Vector3(-.868,1.167,-.376),.157,BRONZE,METAL,6)
			rod(Vector3(-.868,1.167,-.376),Vector3(-.704,1.764,-.421),.157,BRONZE,METAL,6,.086)

func _landmark(kind:String):
	match kind:
		"wagon":
			box(0,.633,0,2.517,.169,1.421,BEAM,WOOD)
			for s in S:
				for i in 3:
					box(0,.819+.173*i,s*.677,2.59,.138,.119,OAK,WOOD)
					box(s*1.216,.819+.173*i,0,.097,.138,1.325,OAK,WOOD)
				for t in S:
					box(s*1.122,.956,t*.716,.113,.807,.119,BRONZE,METAL)
					_wheel(Vector3(s*.758,.484,t*.788),.468)
			if id==12:
				for i in 21:
					var z:=rng.randf_range(-.412,.412)
					var x:=rng.randf_range(-.933,.933)
					jewel(x,rng.randf_range(1.12,1.451),z,.274,BRONZE if i%2 else IRON)
			else:
				for i in 8:
					var a:=i*PI/8.
					var b:=a+PI/8.
					var p:=Vector3(-1.247,1.24+.875*sin(a),.712*cos(a))
					var q:=Vector3(-1.247,1.24+.875*sin(b),.712*cos(b))
					face([p,q,q+Vector3.RIGHT*2.49,p+Vector3.RIGHT*2.49],IVORY if i%2 else cloth,CLOTH)
					for offset in [0.,1.245,2.49]:rod(p+Vector3.RIGHT*offset,q+Vector3.RIGHT*offset,.041,BEAM)
		"cage":
			for y in [.023,2.42]:
				band(0,0,y,.976,.24,IRON,METAL,12)
				band(0,0,y+.212,1.008,.064,BRONZE,METAL,12)
			for i in 18:
				var p:=polar(0,.197,0,.921,TAU*i/18.)
				rod(p,p+Vector3.UP*2.336,.049,IRON,METAL)
				rod(p+Vector3.UP*2.401,Vector3(0,3.09,0),.049,IRON,METAL)
			jewel(0,3.179,0,.161,BRONZE)
			box(0,1.326,.899,.496,.473,.167,BRONZE,METAL)
			jewel(0,1.321,.974,.107,SOOT)
			lantern(0,0,.249,.671)
		"frost":
			band(0,0,.03,1.061,.184,SNOW,STONE,8)
			for i in 9:
				var p:=polar(0,.16,0,.684,TAU*i/9)
				rod(p,p*1.63+Vector3.UP*rng.randf_range(.832,2.387),.254,Color("79bdd6"),GLASS,5,.021)
			rod(Vector3.ZERO,Vector3.UP*2.872,.438,Color("8aceec"),GLASS,6,.037)
			jewel(0,3.18,0,.311,light,LIGHT)
		"jade":
			for i in 3:band(0,0,.18*i,1.081-i*.144,.174,BRASS if i==1 else IVORY,STONE,8)
			band(0,0,.544,.529,3.166,Color("207752"),GLASS,9)
			for i in 24:
				var p:=polar(0,.612+.112*i,0,.561,i*.34)
				var q:=polar(0,.724+.112*i,0,.561,(i+1)*.34)
				rod(p,q,.038,BRASS,METAL)
				if i%4==0:jewel(p.x,p.y,p.z,.087,light,LIGHT)
			band(0,0,3.71,.618,.154,BRASS,METAL,9)
			jewel(0,4.217,0,.414,Color("62ffbb"),GLASS)

func _garden(size:Vector2):
	# A narrow verge on either side of the door. Low flowers or stone chips
	# taper towards the roadway so no solid prop overhangs the player.
	for s in S:
		for i in 12:
			var x:float=s*(size.x+rng.randf_range(-.14,.39))
			var z:=size.y-i*.13*size.y
			var h:=rng.randf_range(.046,.271)
			match biome:
				"ice":
					ring(x,z,-.052,.387,h+.063,.242,SNOW,STONE,7)
					ring(x,z,h+.063,.242,h+.152,.128,SNOW,STONE,7)
				"ash","crystal","mine","shade","bones","clay","ruins":
					ring(x,z,.013,.231,h,.093,vary(wall.darkened(.272)),STONE,6)
					if i%2==0:
						var crystal:=Vector3(.126*s,h*1.72,.165)
						rod(Vector3(x,.048,z),Vector3(x,.048,z)+crystal,.095,light,GLASS,5,.004)
				"dock":
					if i%5==1:
						band(x,z,0,.127,.53,BEAM,WOOD,7)
						band(x,z,.354,.152,.073,BRASS,METAL,7)
				_:
					for j in 3:
						var p:=Vector3(x,.011,z)
						var q:=p+Vector3((j-1.)*.16,h+.141,-.141)
						face([p-Vector3.RIGHT*.072,q,p+Vector3.RIGHT*.072],vary(PINE),CLOTH)
					if i%2==0:jewel(x,h+.136,z-.129,.066,ROSE if i%4==0 else IVORY,CLOTH)
