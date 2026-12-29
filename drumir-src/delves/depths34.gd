extends "res://delves/sluice34.gd"

# The backing search and indexed surface builder are shared with the wells.
# No axle geometry. Working parts travel in local space along the wall.
const REGIONS=[1,4,7,10,15]
const TUSK=Color("dfcaa0")
const RAW=Color("9c5134")
const LIME=Color("93b546")
const BARK=Color("4b362c")
const SHELF=Color("ce995e")
const DUNE=Color("bf905d")
const FIRING=Color("c56037")
const LAVA=Color("b3421f")
const ASH=Color("595360")
const AMETHYST=Color("8853b6")
const NIGHT=Color("28243b")
var region:int
var stage:int
var travel:=Vector3.ZERO
var edge_count:=0
var sides:int
var backing:=Transform3D.IDENTITY
var entrance:=Transform3D.IDENTITY

func compose(plan,detail:int)->ArrayMesh:
	region=plan.region_id
	stage=3 if plan.result.layout==plan.Vault.ID else plan.floor_id
	grade=detail
	rich=grade==3
	sides=[0,6,8,12][grade]
	rng.seed=340228+plan.seed_value
	var lever:=Vector2.ZERO
	for obj in plan.result.sites:
		if obj.key=="secret":lever=obj.pos
	backing=_mount(plan,lever,Vector3.INF)
	entrance=_mount(plan,plan.result.start,backing.origin)
	# Rough rock faces bulge in front of the grid. Inset the rear of the
	# fittings into the rock, keep ornaments near the visible rim. A narrow
	# footing also supports the timber when the closed cell is a pool.
	var raised:bool=plan.natural or plan.mine
	var lift:=.197 if raised else .042
	backing=backing.translated_local(Z*lift)
	entrance=entrance.translated_local(Z*lift)
	for seat:Transform3D in [backing,entrance]:
		frame=seat
		ashlar(Vector3(0,-.116,-.22),Vector3(1.477,.182,.39),.065,plan.colors[0],TILE)
		if raised:
			for j in 5:
				var x:=(j-2)*.548
				stone(Vector3(x,.113,-.126),Vector3(.333,.226,.234),vary(plan.colors[0]),TILE,sides)
	frame=backing
	match region:
		1:_hunt()
		4:_grove()
		7:_frontier()
		10:_furnaces()
		15:_night()
	frame=entrance
	_threshold(plan)
	_rubble(plan)
	return finish()

# Each moving part has a different silhouette, even if seen without colour.
func moving()->ArrayMesh:
	frame=Transform3D.IDENTITY
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()
	match region:
		1:
			if stage==0:
				# Weighted drumstick drops to the taut hide.
				travel=-U*.57
				rod(Vector3(-.6,2.32,.32),Vector3(.25,2.01,.34),.052,OAK,WOOD,sides)
				stone(Vector3(.26,2.,.34),Vector3(.159,.132,.126),TUSK,CLOTH,sides)
				rod(Vector3(-.6,2.32,.32),Vector3(-.6,3.04,.06),.025,RAW)
			else:
				travel=U*.42
				for i in 5:
					var x:=(i-2)*.31
					var v:=Vector3(x,1.85-absf(x)*.34,.35)
					rod(v,v+U*.77,.018,OAK)
					stem([v,v-U*.16,v-U*.42+X*x*.1,v-U*.6+X*x*.34],[.087,.129,.073,.004],TUSK,CLOTH,sides)
					rod(v,v-U*.091,.109,RAW,CLOTH,sides)
		4:
			travel=U*(.51 if stage==0 else .85)
			if stage==0:
				for j in 9:
					var p:=Vector3(sin(j*2.1)*.67,.9+j*.134,.32)
					jewel(p.x,p.y,p.z,.046,Color("8aad43"),LIGHT)
					for s:float in S:_leaf(p,Vector3(s*.137,.091,0),.043,IVORY)
			else:
				_bloom(Vector3(0,1.38,.32),.69)
		7:
			travel=-U*.91
			var n:=3 if stage==0 else 1
			for i in n:
				var x:=(i-(n-1)*.5)*.49
				var v:=Vector3(x,1.97,.225)
				rod(v,v+U*1.65,.027,BEAM)
				ashlar(v,Vector3(.188,.248 if stage==0 else .46,.163),.031,IRON,METAL)
				for h:float in S:box(x,v.y+h*.145,.236,.411,.055,.34,BRASS,METAL)
				if stage==3:
					for s:float in S:rod(v,v+X*s*.46+U*.23,.094,BRONZE,METAL,sides,.005)
		10:
			travel=U*[.79,.63,.54,1.02][stage]
			if stage==2:
				_urn(0,1.08,.26,.58,ASH)
			else:
				for i in range(-stage-1,stage+2):
					var x:=i*.234
					var h:=.7-absf(x)*.52
					box(x,1.02+h*.5,.282,.184,h,.103,IRON,METAL)
					jewel(x,1.16,.355,.045,BRASS)
				box(0,1.02,.276,.76+stage*.47,.162,.127,BRONZE,METAL)
		15:
			travel=U*[.55,.67,.64,.77][stage]
			match stage:
				0:
					for i in 3:_shard(Vector3((i-1)*.41,1.18,.282),.57-i*.095,.174,ASH)
				1:
					for i in 2:
						var v:=Vector3(0,1.31,.277)
						var end:=v+Vector3(.57*S[i],.18,.0)
						rod(v,end,.083,BRONZE,METAL,4)
						face([v,end,end+U*.48,v+U*.53],TUSK,CLOTH)
						for k in 4:rod(v+U*(.09+k*.097),end+U*(.09+k*.097),.012,NIGHT)
				2:
					stone(Vector3(0,1.52,.3),Vector3(.305,.382,.113),AMETHYST,GLASS,sides)
					stone(Vector3(0,1.52,.397),Vector3(.084,.291,.042),DARK,CLOTH,sides)
				3:
					_shard(Vector3(0,1.22,.315),.83,.234,AMETHYST)
					for s:float in S:_shard(Vector3(.31*s,1.44,.33),.38,.108,IVORY)
	return finish()

# Edge profiles: overhanging rib arches, stretched skins, bone whistles.
func _rib(sign_:float,x:float,h:float,d:float):
	var v:=Vector3(x*sign_,.04,d)
	stem([v,v+Vector3(.14*sign_,h*.31,.052),v+Vector3(.058*sign_,h*.64,.12),
		v+Vector3(-.27*sign_,h*.87,.15),v+Vector3(-.746*sign_,h,.099)],
		[.138,.127,.114,.084,.007],TUSK,CLOTH,sides,.09)
	rod(v+U*.11,v+U*.255,.153,RAW,CLOTH,sides)

func _hunt():
	for s:float in S:
		_rib(s,1.19,2.84,.094)
		_rib(s,.85,1.95,.02)
		if stage==3:_rib(s,1.03,3.36,.011)
	for j in 10:
		var x:=(j-5)*.16
		var h:=2.24-absf(x)*.38
		face([Vector3(x,h,.133),Vector3(x+.169,h+.004,.133),
			Vector3(x+.142,.38+absf(x)*.62+rng.randf()*.23,.145),Vector3(x+.037,.407,.145)],
			vary(RAW if stage==0 else Color("73262a")),CLOTH)
	if stage==0:
		for y in [.51,1.29]:band(0,-.08,y,.495,.073,TUSK,CLOTH,sides*2)
		ring(0,-.08,.58,.45,1.3,.46,ROSE,CLOTH,sides*2)
		for k in 8:
			var a:=(k-4)*.38
			rod(polar(0,.562,-.08,.468,a),polar(0,1.33,-.08,.475,a+.33),.023,BRASS,METAL)
	else:
		for s:float in S:
			for j in 4:
				var v:=Vector3((1.09-.15*j)*s,.21,.21)
				rod(v,v+Vector3(-.13*s,.92-j*.126,.17),.142,TUSK,CLOTH,sides,.01)
		rod(Vector3(-.85,2.61,.248),Vector3(.85,2.61,.248),.086,BEAM)
		stone(Vector3(0,2.83,.198),Vector3(.447,.338,.188),TUSK,CLOTH,sides)
		for s:float in S:stone(Vector3(.157*s,2.82,.341),Vector3(.097,.102,.046),SOOT,CLOTH,sides)

func _leaf(p:Vector3,dir:Vector3,w:float,c:Color):
	var ax:=dir.cross(Z).normalized()*w
	var m:=p+dir*.47+Z*w*.52
	var tip:=p+dir
	for s:float in S:
		var v:=p+dir*.49+ax*s
		face([p,m,v],c,CLOTH)
		face([v,m,tip],c.lightened(.11),CLOTH)

func _bloom(p:Vector3,r:float):
	for i in 8:
		var a:=i*TAU/8.
		_leaf(p,Vector3(cos(a),sin(a),.081)*r,r*.196,Color("d99722"))
	jewel(p.x,p.y,p.z+.069,r*.216,Color("bc7322"),LIGHT)

func _fern(p:Vector3,s:float):
	for j in 3:
		var v:=Vector3(s*(.12+.115*j),.68-.154*j,.113)
		rod(p,p+v,.012,LIME,CLOTH,3)
		for i in 4:
			for k:float in S:_leaf(p+v*(.16+i*.19),v*.19+X*k*(.175-i*.03),.038,PINE if i<2 else LIME)

func _grove():
	for s:float in S:
		var t:=1.22*s
		stem([Vector3(t,.05,0),Vector3(t*.59,.54,.144),Vector3(t,1.61,.087),
			Vector3(t*.73,2.52,.159),Vector3(t*(-.45 if stage==3 else .17),3.04,.07)],
			[.21,.198,.31,.199,.043],BARK,WOOD,sides,.19)
		for j in 4:
			var v:=Vector3(t*.76,1.36+j*.19,.185)
			stone(v,Vector3(.257-j*.034,.046,.154),SHELF,CLOTH,sides)
		_fern(Vector3(-s*1.02,.074,.184),s)
		if stage==0:
			for j in 3:_bloom(Vector3(s*(.82+.111*j),2.43-j*.231,.281),.184)
		else:
			stem([Vector3(t,0,.06),Vector3(t*.66,.74,.13),Vector3(-t*.63,1,.174),Vector3(-t*.73,1.66,.182)],
				[.176,.145,.113,.027],OAK,WOOD,sides,.14)
	for k in 6:
		var x:=(k-3)*.159
		var v:=Vector3(x,2.89-absf(x)*.18,.158)
		rod(v,v-U*(.27+k*.041),.031,PINE,CLOTH)
		_leaf(v-U*(.27+k*.041),Vector3(.095,-.271,.075),.081,LIME)
	# Surface class 8 is flowing water here, never emissive lava.
	for i in 3:
		var v:=Vector3((i-1)*.143,.91,.191)
		face([v,v-U*1.11+Z*.135,v-U*1.11+Z*.135+X*.136,v+X*.132],WATER_BLUE,WATER)

func _frontier():
	for s:float in S:
		var x:=1.067*s
		for j in 5:
			ashlar(Vector3(x,.264+.521*j,.04),Vector3(.331,.251,.142),.04,vary(DUNE),STONE)
		if stage==0:
			for j in 2:box(x+.17*(j-.5),1.82,.189,.072,.66,.038,SOOT,CLOTH)
			ashlar(Vector3(x,2.86,.052),Vector3(.257,.247,.128),.029,DUNE,STONE)
		else:
			for j in 4:
				var v:=Vector3((.46+j*.211)*s,.15,.259)
				rod(v,v+Vector3(.239*s,1.22+j*.315,0),.077,BEAM,WOOD,sides,.012)
				rod(v+U*.832,v+Vector3(-s*.132,1.139,.126),.066,IRON,METAL,sides,.0)
	rod(Vector3(-1.38,2.64,.151),Vector3(1.38,2.64,.151),.129,BEAM,WOOD,sides)
	for h in [.24,.91]:box(0.,h,.115,1.86,.112,.123,OAK,WOOD)
	if stage==3:flag(0,3.16,.153,.699,1.63,ROSE)
	else:
		for k in 5:box((k-2)*.312,1.27,.017,.289,2.34,.108,vary(BEAM),WOOD)

# Terraced red clay, the potters' hamlet, a lava fall, ash urns and deep kiln.
func _urn(x:float,y:float,z:float,r:float,c:Color):
	var p:=Vector3(x,y,z)
	stem([p,p+U*r*.19,p+U*r*.72,p+U*r,p+U*r*1.32,p+U*r*1.43,p+U*r*1.47,p+U*r*1.39],
		[r*.27,r*.34,r*.47,r*.38,r*.24,r*.32,r*.25,r*.199],c,CLOTH,sides*2,.032)
	ring(x,z,y+1.391*r,.206*r,y+1.391*r,.0,SOOT,CLOTH,sides)
	ring(x,z,y+.812*r,.461*r,y+.98*r,.405*r,TUSK,CLOTH,sides*2)
	for s:float in S:
		stem([p+Vector3(.19*s,1.32,0)*r,p+Vector3(.53*s,1.39,0)*r,
			p+Vector3(.62*s,1.1,0)*r,p+Vector3(.41*s,.83,0)*r],
			[.057*r,.068*r,.06*r,.046*r],c,CLOTH,sides)

func _furnaces():
	for s:float in S:
		var x:=1.094*s
		if stage==0:
			stem([Vector3(x,0,0),Vector3(x,1.11,.048),Vector3(x*.88,2.59,.138)],
				[.16,.12,.15],BEAM,WOOD,sides,.15)
			rod(Vector3(x,1.92,.128),Vector3(x*.36,2.58,.128),.108,OAK,WOOD,sides)
			for i in 4:_urn(x,.084+.454*i,.189,.31 if i%2 else .36,vary(FIRING))
			for y in [.041,.499,.954,1.411]:box(x,y,.146,.575,.069,.315,OAK,WOOD)
		elif stage==1:
			for j in 6:
				var v:=Vector3(x*(.81+sin(j)*.13),.175+.474*j,.058)
				stone(v,Vector3(.46,.293,.181),SOOT,TILE,sides)
				rod(v-X*.276,v+Vector3(.24,.163,.173),.023,LAVA,LIGHT,4)
		elif stage==2:
			for j in 3:
				var v:=Vector3(x,.32+.617*j,.086)
				ashlar(v,Vector3(.333,.294,.212),.047,vary(ASH),TILE)
			_urn(x,1.846,.131,.58,SHELF)
			rod(Vector3(.85*s,2.76,.1),Vector3(.16*s,3.18,.11),.144,ASH,TILE,sides)
		else:
			stem([Vector3(x,.126,.04),Vector3(.91*s,1.43,.095),Vector3(.88*s,2.18,.052),
				Vector3(.764*s,3.37,.022)],[.326,.288,.247,.22],RAW,STONE,sides)
			for i in 5:band(.88*s,.093,1.68+i*.337,.29,.072,BRONZE,METAL,sides)
	if stage==2:
		for j in 3:
			ashlar(U*(.178+.352*j)+Z*.073,Vector3(.71-.086*j,.167,.221),.05,vary(ASH),TILE)
			box(0,.18+j*.352,.306,1.278-j*.185,.03,.028,BRASS,METAL)
		return
	if stage==0:box(0,2.61,.092,2.62,.186,.213,BEAM,WOOD)
	if stage==1:
		for i in 7:
			var x:=(i-3)*.179
			var p:=Vector3(x,2.78+sin(i)*.27,.077)
			var q:=Vector3(x-.08,.061,.213)
			face([p,q,q+X*.206,p+X*.192],vary(LAVA,.45,.86),WATER)
		return
	# Tapered firebox. A hood made of five terracotta courses protects its mouth.
	for j in 5:
		var r:=.78-j*.081+(stage*.082)
		ashlar(Vector3(0,1.765+j*.182,.015),Vector3(r,.091,.219),.021,vary(FIRING),STONE)
	for i in 7:
		var x:=(i-3)*.153
		var v:=Vector3(x,.347,.152)
		var h:=1.18-absf(x)*.93
		face([v,v+X*.139,v+X*.157+U*h,v+U*(h+.031)],Color("9f3414"),LIGHT)
		rod(v,v+Vector3(.064,.419+rng.randf()*.431,.048),.069,Color("cc6a27"),LIGHT,4,.0)
	ashlar(Vector3(0,.204,.069),Vector3(1.19,.187,.192),.059,ASH,TILE)

func _shard(p:Vector3,h:float,r:float,c:Color):
	stem([p-U*h*.38,p,p+U*h*.203,p+U*h],[.006,r,.855*r,.006],c,GLASS,sides,.25)

func _night():
	for s:float in S:
		var v:=Vector3(1.079*s,.053,.08)
		match stage:
			0:
				stem([v,v+U*1.32,v+Vector3(.182*s,2.16,.0),v+Vector3(-.345*s,3.22,.07)],
					[.231,.189,.152,.072],NIGHT,WOOD,sides,.17)
				for j in 4:
					var from:=v+U*(.88+.45*j)
					var to:=from+Vector3(-s*(.34+.084*j),.53,.15)
					rod(from,to,.089,NIGHT,WOOD,sides,.02)
					rod(to,to-U*.176-X*s*.226,.033,ASH,WOOD,sides,.005)
				for j in 3:
					var p:=v-X*s*(.12+j*.178)
					rod(p,p+U*(.57-.143*j),.045,STONE_GREY,CLOTH)
					stone(p+U*(.57-.143*j),Vector3(.154,.086,.176),TUSK,CLOTH,sides)
				rod(v,v-X*s*.806+U*.297,.028,LAVA,LIGHT)
			1:
				stem([v,v+U*.28,v+U*2.1,v+U*2.58,v+U*3.16],
					[.305,.21,.184,.24,.003],ASH,TILE,sides,.185)
				for y in [.31,2.17,2.42]:band(v.x,.07,y,.25,.085,BRONZE,METAL,sides)
				for j in 4:
					var x:=(j*.129+.34)*s
					var h:=1.12+j*.13
					band(x,.25,1.,.045,h-1.,TUSK,CLOTH,sides)
					jewel(x,h+.069,.25,.046,Color("c17234"),LIGHT)
			2:
				for i in 2:
					var d:=1. if i==0 else -1.
					stem([v+U*1.79,v+Vector3(-s*.34,1.79+.392*d,.097),
						v+Vector3(-s*.75,1.79+.57*d,.114),Vector3(0,1.79+.65*d,.201)],
						[.048,.153,.102,.094],ASH,METAL,sides,.081)
				for j in 3:_shard(v-X*s*(.146+j*.352)+U*(.541+j*.046),.67-j*.162,.161,AMETHYST)
			3:
				# Two swept wings composed of curved, vaned feathers.
				for i in 7:
					var root_p:=Vector3(s*(.12+i*.053),1.12,.074)
					var tip:=Vector3(s*(1.416-i*.093),1.267+i*.338,.167)
					var elbow:=root_p.lerp(tip,.54)+Vector3(.19*s,.12,.021)
					var ridge:=elbow+Z*.124
					var low:=elbow-Vector3(.227*s,.096,.018)
					face([root_p,elbow,ridge],ASH,METAL)
					face([elbow,tip,ridge],AMETHYST,GLASS)
					face([root_p,ridge,low],NIGHT,CLOTH)
					face([low,ridge,tip],IRON,METAL)
					rod(ridge,tip,.021,BRONZE,METAL,4,.002)
	if stage==1:
		for i in 3:
			ashlar(Vector3(0,.196+.313*i,.04),Vector3(1.05-.105*i,.152,.248),.05,ASH if i==2 else NIGHT,TILE)
		box(0,1.063,.087,1.57,.173,.427,IRON,METAL)
	elif stage>=2:
		_shard(Vector3(0,.39,.156),.65,.172,AMETHYST)

# At the stairhead the outside material is still recognisable. No interactive
# hitbox and no duplicate of the switch marker farther inside.
func _threshold(grid):
	match region:
		1:
			for s:float in S:
				_rib(s,1.12,2.643,.107)
				for j in 3:
					var p:=Vector3(s*(.46+j*.193),.07,.119)
					rod(p,p+Vector3(.14*s,1.93-j*.287,.027),.102,BEAM,WOOD,sides,.031)
					rod(p+U*.76,p+U*.927,.106,ROSE,CLOTH,sides)
			flag(0,2.46,.236,.88,1.841,RAW)
		4:
			for s:float in S:
				var v:=Vector3(1.141*s,.062,.084)
				stem([v,v-X*.354*s+U*.77,v+U*1.916,U*2.652+Z*.083],
					[.182,.151,.164,.048],OAK,WOOD,sides,.131)
				_fern(v,-s)
				for k in 4:
					var p:=v+U*(1.94+.144*k)-X*k*.205*s
					_leaf(p,Vector3(s*.312,-.417,.108),.131,LIME)
		7:
			for s:float in S:
				for j in 3:
					ashlar(Vector3(1.096*s,.48+.904*j,0),Vector3(.212,.437,.211),.075,DUNE,STONE)
				rod(Vector3(.344*s,1.79,.223),Vector3(.911*s,2.61,.121),.094,OAK)
			box(0,2.633,.071,2.81,.22,.243,BEAM,WOOD)
			for i in 5:flag((i-2)*.445,2.592,.238,.411,.51 if i!=2 else .981,ROSE if i%2 else DUNE)
		10:
			for s:float in S:
				for i in 6:
					var v:=Vector3(s*(1.061+sin(i)*.147),.211+i*.383,.042)
					stone(v,Vector3(.363,.257,.224),vary(RAW if i%3 else DUNE),TILE,sides)
				if stage==0:
					for j in 4:
						var rail:=Vector3(.69*s,.046,.55+j*.555)
						var pos:=frame*rail
						if grid.open(Vector2i(roundi(pos.x),roundi(pos.z))):
							box(rail.x,rail.y,rail.z,.087,.078,.544,IRON,METAL)
			_urn(0,.041,.051,.83,FIRING)
		15:
			for i in range(-3,4):
				var h:=1.29+absf(i)*.632
				var v:=Vector3(i*.389,.017,.052)
				stem([v,v+U*.36,v+U*(h-.431),v+U*h],[.189,.112,.142,.013],ASH,METAL,sides,.127)
				band(v.x,.051,h-.51,.16,.05,BRONZE,METAL,sides)
			_shard(Vector3(0,1.894,.121),.77,.231,AMETHYST)

func _rubble(plan):
	# Small, clustered edge accents. A deterministic stride keeps the number
	# bounded regardless of area (vault grids are much wider than floors).
	var slots:=[]
	for z in range(-plan.half+1,plan.half-1):
		for x in range(-plan.half+1,plan.half-1):
			var p:=Vector2i(x,z)
			if not plan.open(p):continue
			for d:Vector2i in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				if not plan.open(p+d):
					slots.append([p,d])
					break
	var n:=mini(slots.size(),[0,12,22,35][grade])
	for i in n:
		var at:Array=slots[(i*slots.size()/n+plan.seed_value)%slots.size()]
		var d:Vector2i=at[1]
		var point:=Vector2(at[0])+Vector2(d)*.476
		frame=Transform3D(Basis(U,atan2(-float(d.x),-float(d.y))),_xyz(point,.042))
		edge_count+=1
		match region:
			1:
				for j in 3:
					var a:=Vector3(-.282+j*.147,.041,.073)
					var b:=a+Vector3(.198,.013,.128 if j%2 else -.136)
					rod(a,b,.028,TUSK,CLOTH,5)
					jewel(a.x,a.y,a.z,.047,TUSK,CLOTH)
			4:
				for j in 5:
					var v:=Vector3(.085*j-.161,.0,.01)
					_leaf(v,Vector3((j-2)*.094,.176+rng.randf()*.247,.087),.064,PINE if j%2 else LIME)
			7:
				for j in 3:
					var v:=Vector3(.131*j-.174,.04,.047)
					rod(v,v+Vector3(.243,.061,.089),.051,DUNE,TILE,5,.009)
					rod(v,v+Vector3(.076,.172,.056),.039,BEAM,WOOD,4,.005)
			10:
				for j in 3:
					var v:=Vector3(.185*j-.218,.0,.094)
					var t:=v+Vector3(.141,.041,.132)
					face([v,t,v+X*.217],vary(FIRING),TILE)
					face([v,v+Vector3(-.045,.032,.131),t],vary(DUNE),TILE)
			15:
				for j in 2:
					var v:=Vector3(.131*j-.081,.0,.057)
					rod(v,v+U*.155,.025,STONE_GREY,CLOTH)
					ring(v.x,v.z,.132,.094,.207,.004,TUSK,CLOTH,6)
