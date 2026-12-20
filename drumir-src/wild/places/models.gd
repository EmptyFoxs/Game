extends "res://wild/places/atelier.gd"

# District stone, local heraldry, roof cladding, mineral / lantern light.
const HERALDRY=[
	["e5dcbc","14727c","34677c","ffca72"],
	["918386","ca8932","574f53","ff9436"],
	["bdb39d","8c212b","594550","ff9b40"],
	["d5c6ac","683662","40335a","ffca77"],
	["baa685","538c35","376c63","c2e373"],
	["d0b592","298e77","2d5542","b1ed72"],
	["756f76","823060","4b384f","9ee687"],
	["dcca98","da7342","a75535","ffd36f"],
	["897d67","bb4530","653e35","ff9023"],
	["c2af8d","169eab","427c8c","69ffdb"],
	["866555","c8351d","462e3d","ff692b"],
	["bac5d2","25548d","526787","85f1ff"],
	["b2805e","e3a72d","8b503b","ffc747"],
	["6f727d","29839f","244f66","37e8f4"],
	["e5d7a2","ac3e2e","2a6176","ffe2a1"],
	["695464","82224c","2b2638","d286ed"],
	["decfa5","30647b","20736e","65eada"],
	["7d6158","cc4b23","4b3439","fbb17e"],
	["f0e2ba","c97127","48777a","ffcf62"],
	["8c8987","582353","31243f","a780e5"],
	["635c75","9a81b8","42315d","e1b5ff"],
	["fff2c7","e45738","177484","ffe59f"],
	["ac7762","189489","9c4a2d","ffa447"],
	["d5d9f8","578ce5","533683","85f1ff"],
	["e5d7ab","de6681","258474","ceff92"],
	["e5f3fd","284896","5e82a1","a5dfff"],
	["584953","b71e26","2e2634","ff683f"]]
const WELLS=[3,5,9,11,14,16,18,20]
var id:int
var wall:Color
var cloth:Color
var roof:Color
var light:Color

func mesh(region:int,kind:String)->ArrayMesh:
	id=region
	rng.seed=12371+region*319+kind.hash()
	wall=Color(HERALDRY[id][0])
	cloth=Color(HERALDRY[id][1])
	roof=Color(HERALDRY[id][2])
	light=Color(HERALDRY[id][3])
	match kind:
		"hall":_house(4.05,3.8,4.96)
		"cottage":_house(3.55,3.23,2.77)
		"spire":_spire(1.7,4.95)
		"bastion":_spire(1.73,3.98,true)
		"tent":_tent()
		"pavilion":_pavilion()
		"ruin":_ruin()
		"stockade":_stockade()
		"shrine":_shrine()
		"pit":_pit()
		"forge":_forge()
		"croft":_croft()
		"mill":_mill()
		"barge":_barge()
		"arch":_arch()
		"square":_square()
		"hearth":_hearth()
		"stall":_stall()
		"tree":_tree()
		"beacon":_beacon()
		"temple":_temple()
		"stars":_stars()
		"clock":_clock()
		"geode":
			start(Vector3.ZERO,0.,2.56)
			_crystals()
		"banner":_banner()
		"street":lantern(0,0,0.,1.24)
		_:_prop(kind)
	return finish()

func _frieze(x:float,y:float,z:float,w:float,d:float):
	box(x,y,z,w,.16,d,BRONZE,METAL)
	box(x,y+.094,z,w+.077,.047,d+.077,BRASS,METAL)

func _portal(x:float,y:float,z:float,w:float,h:float,door:=false):
	# A single gothic lancet with a recessed panel and an illuminated fanlight.
	var old:=start(Vector3(x,y,z))
	for s in S:
		var b:=Vector3(s*w,0,0)
		var prev:=Vector3(0,0,0)
		for j in 6:
			var t:=j*.2
			var e:=Vector3(s*w*(1.-t*t),h*(.62+.38*t),0)
			var q:=Vector3(0,e.y,0)
			face([b,e,q,prev],BEAM if door and j==0 else light.darkened(.22),WOOD if door and j==0 else GLASS)
			rod(b,e,.085 if door else .059,IVORY,STONE)
			rod(b+Vector3.BACK*.045,e+Vector3.BACK*.045,.027,BRASS,METAL)
			b=e
			prev=q
	for v in [.23,.61]:
		box(0,h*v,.038,w*1.95,.069,.055,BRONZE,METAL)
	rod(Vector3(0,0,.03),Vector3(0,h,.03),.037,BRONZE,METAL)
	if door:
		for s in S:jewel(.113*s,h*.38,.072,.062,BRASS)
		box(0,.034,.15,2*w+.42,.12,.43,wall)
	else:box(0,0,.038,2*w+.25,.13,.25,IVORY)
	frame=old

func _house(w:float,d:float,h:float):
	var a:=w/2.
	var b:=d/2.
	var timber:=id in [1,2,4,5,6,7,8,9,10,11,12,14,21,22,25]
	var plinth:=.4
	if id in [9,14,21]:
		plinth=.72
		for x in [-a+.21,a-.21]:
			for z in [-b+.19,b-.19]:
				rod(Vector3(x,0,z),Vector3(x,.84,z),.13,BEAM)
				band(x,z,.22,.173,.07,BRASS,METAL,6)
		for j in 4:box(0,(4-j)*.15,b+.15*j+.08,1.53,.145,.2,OAK,WOOD)
	else:box(0,.2,0,w+.19,.42,d+.2,STONE_GREY)
	box(0,(h+plinth)*.5,0,w,h-plinth,d,wall)
	box(0,plinth,0,w+.29,.17,d+.3,OAK if timber else IVORY,WOOD if timber else STONE)
	for side in S:
		for edge in S:
			box(side*(a-.04),h*.51,edge*(b-.04),.245,h,.24,BEAM if timber else IVORY,WOOD if timber else STONE)
		var x:float=side*w*.327
		_portal(x,1.,b+.052,.296,1.37)
		box(x,.843,b+.132,.94,.18,.255,OAK,WOOD)
		for j in 5:
			jewel(x+(j-2.)*.151,.986+rng.randf_range(.02,.17),b+.14,.12,vary(PINE if j%2 else cloth),CLOTH)
		if h>4.:
			_portal(x,3.11,b+.053,.314,1.48)
			_portal(x,3.11,-b-.053,.3,1.48)
			rod(Vector3(side*a,2.6,-b),Vector3(side*a,4.87,0),.092,OAK)
		var old:=start(Vector3(side*a,0.,0),side*PI*.5)
		_portal(0,1.18,.065,.36,1.18)
		if h>4.:flag(0,4.6,.18,.89,1.78,cloth)
		frame=old
	_portal(0,.095 if plinth<.7 else .72,b+.063,.61,2.4 if plinth<.7 else 1.91,true)
	if h>4.:
		_frieze(0,2.73,0,w+.31,d+.28)
		flag(0,4.66,b+.143,.83,1.69,cloth)
		for s in S:
			box(s*.852,3.79,b+.035,.137,2.18,.13,BEAM,WOOD)
	_frieze(0,h-.11,0,w+.41,d+.43)
	var steep:=2.23 if id in [11,25] else (1.22 if id in [5,9,14,21] else 1.63)
	_roof(a+.39,b+.37,h,steep)
	if id in [1,3,7,10,11,22,25]:
		box(-a*.62,h+.98,-b*.48,.6,2.,.61,STONE_GREY)
		_frieze(-a*.62,h+1.94,-b*.48,.72,.72)
		box(-a*.62,h+2.03,-b*.48,.41,.035,.43,SOOT,METAL)

func _roof(a:float,b:float,y:float,h:float):
	var eave:=roof
	if id in [11,25]:eave=Color("acc6de")
	var v:=y+h
	var j:=a*.57
	for s in S:
		var start_x:float=-a*s
		var b_side:float=b*s
		face([Vector3(start_x,y,b_side),Vector3(-start_x,y,b_side),Vector3(s*j,v,0),Vector3(-s*j,v,0)],eave,TILE)
		face([Vector3(s*a,y,b_side),Vector3(s*a,y,-b_side),Vector3(s*j,v,0)],eave,TILE)
		for edge in S:rod(Vector3(s*a,y,b*edge),Vector3(s*j,v,0),.074,BRASS,METAL)
		for edge in [-.61,0.,.61]:rod(Vector3(edge*a,y,b_side),Vector3(edge*j,v,0),.042,BRONZE,METAL)
		rod(Vector3(-a,y,b_side),Vector3(a,y,b_side),.12,SNOW if id in [11,25] else BRONZE,METAL)
		rod(Vector3(s*a,y,b),Vector3(s*a,y,-b),.104,BRONZE,METAL)
		rod(Vector3(j*s,v,0),Vector3(j*s,v+.58,0),.1,BRASS,METAL,5,.004)
		if id in [11,25]:
			for i in 12:
				var p:=Vector3(rng.randf_range(-a,a),y,b_side)
				rod(p,p-Vector3.UP*rng.randf_range(.13,.62),.062,Color("94bece"),GLASS,4,.013)
	rod(Vector3(-j,v,0),Vector3(j,v,0),.12,BRASS,METAL,6)

func _spire(r:float,h:float,battlement:=false):
	ring(0,0,0.,r,h,r*.91,wall,STONE,12)
	band(0,0,0.,r+.12,.37,STONE_GREY,STONE,12)
	for lvl in [.46,h-.71,h-.29]:
		var radius:=r+.17 if lvl>1. else r+.07
		band(0,0,lvl,radius,.14,IVORY,STONE,12)
		ring(0,0,lvl+.14,radius,lvl+.21,radius-.07,BRASS,METAL,12)
	band(0,0,h-.19,r+.2,.24,wall,STONE,12)
	for i in 6:
		var a:=i*PI/3.+PI/12.
		var old:=start(polar(0,h-2.72,0,r*.947,a),a)
		if i%2==0:flag(0,1.95,.14,.82,1.97,cloth)
		else:_portal(0,0.,.067,.32,1.58)
		frame=old
	if battlement:
		for i in 12:
			var a:=i*PI/6.
			var old:=start(polar(0,h+.278,0.,r+.05,a),a)
			box(0,0,0,.54,.51,.352,IVORY)
			frame=old
		_banner(h)
	else:
		var edge:=r+.34
		ring(0,0,h,edge,h+.41,edge*.76,roof,TILE,12)
		ring(0,0,h+.41,edge*.76,h+2.77,.066,roof,TILE,12)
		for i in 6:
			rod(polar(0,h+.41,0,edge*.76,i*PI/3.),Vector3(0,h+2.81,0),.049,BRASS,METAL)
		jewel(0,h+2.83,0,.134,light,LIGHT)
		rod(Vector3(0,h+2.88,0),Vector3(0,h+3.46,0),.065,BRASS,METAL,5,.012)

func _banner(y:=0.):
	var base:=Vector3(0,y,0)
	rod(base,base+Vector3.UP*2.88,.075,OAK)
	jewel(0,y+2.9,0,.11,BRASS)
	flag(.63,y+2.69,.048,1.08,1.93,cloth)

func _stall():
	var width:=2.81
	box(0,.47,.29,width,.79,.78,OAK,WOOD)
	box(0,.88,.29,width+.14,.162,.93,BEAM,WOOD)
	for s in S:
		var x:float=s*(width*.5-.09)
		rod(Vector3(x,0,-.32),Vector3(x,2.59,-.32),.072,OAK)
		box(x,.52,.7,.089,.68,.052,BRASS,METAL)
	rod(Vector3(-1.68,2.47,-.39),Vector3(1.68,2.47,-.39),.11,BEAM)
	for i in range(-4,4):
		var x:=i*.406
		var c:=IVORY if i%2==0 else cloth
		for k in 4:
			var t:=k*.25
			var j:=t+.25
			var h:=2.84-.68*t-.231*sin(PI*t)
			var top:=2.84-.68*j-.231*sin(PI*j)
			var z:=-1.05+2.13*t
			face([Vector3(x,h,z),Vector3(x,top,z+.533),Vector3(x+.406,top,z+.533),Vector3(x+.406,h,z)],c,CLOTH)
		face([Vector3(x,2.16,1.08),Vector3(x+.21,1.85,1.087),Vector3(x+.406,2.16,1.08)],c,CLOTH)
	for s in S:
		var p:=Vector3(s*1.306,2.38,-.32)
		rod(p,Vector3(p.x,2.801,-1.046),.048,BEAM)
		rod(p,Vector3(p.x,2.113,1.06),.04,BEAM)
		rod(Vector3(p.x,.12,.661),Vector3(p.x,2.137,1.04),.054,BEAM)
	for i in 4:
		var x:=(i-1.5)*.636
		box(x,1.,.317,.587,.136,.67,BRONZE,WOOD)
		for k in 6:
			var value:=Color(["ba3532","eaab3d","76a339","5d4fa5"][i])
			jewel(x+((k%2)-.5)*.231,1.167+rng.randf_range(-.035,.035),.083+floorf(k/2.)*.202,.139,vary(value),CLOTH)

func _tent():
	var old:=start(Vector3(0,0,0))
	ring(0,0,-.02,1.83,1.72,1.72,cloth,CLOTH,12)
	ring(0,0,1.72,1.98,2.82,.094,IVORY,CLOTH,12)
	ring(0,0,1.59,1.75,1.77,1.78,BRASS,METAL,12)
	for i in 12:
		var a:=i*TAU/12
		rod(polar(0,1.72,0,1.97,a),Vector3(0,2.83,0),.053,cloth,CLOTH)
		rod(polar(0,0,0,1.88,a),polar(0,1.78,0,1.81,a),.052,BEAM)
	face([Vector3(-.69,.02,1.84),Vector3(.69,.02,1.84),Vector3(0,1.72,1.8)],DARK,CLOTH)
	rod(Vector3(0,2.4,0),Vector3(0,3.82,0),.069,BRASS,METAL)
	flag(.42,3.62,.06,.71,.67,cloth)
	frame=old

func _pavilion():
	band(0,0,-.035,2.04,.271,wall,STONE,12)
	for i in 6:
		var a:=TAU*i/6
		var p:=polar(0,0,0,1.61,a)
		rod(p,p+Vector3.UP*2.75,.15,IVORY,STONE,6)
		band(p.x,p.z,.12,.228,.4,BRASS,METAL,6)
		band(p.x,p.z,2.33,.23,.26,BRASS,METAL,6)
		if i%2:lantern(p.x*.9,p.z*.9,.27,.68)
	band(0,0,2.57,2.05,.14,BRASS,METAL,12)
	ring(0,0,2.71,2.29,3.13,1.38,roof,TILE,12)
	ring(0,0,3.13,1.38,4.14,.097,roof,TILE,12)
	jewel(0,4.23,0,.181,light,LIGHT)

func _ruin():
	for i in 8:
		var p:=polar(0,0,0,1.43,i*PI/4.)
		var h:=rng.randf_range(.65,3.97)
		band(p.x,p.z,0,.42,.3,STONE_GREY)
		band(p.x,p.z,.27,.328,h,wall,STONE,8)
		band(p.x,p.z,h+.22,.31,.16,BRONZE,METAL,8)
		if i%3==0:box(p.x,h+.58,p.z,.74,.33,.74,IVORY)
	for i in 12:
		var p:=polar(0,0,0,rng.randf_range(.23,1.69),rng.randf_range(0,TAU))
		var old:=start(p,rng.randf_range(0,TAU))
		box(0,.12,0,.43,.27,.49,vary(wall))
		frame=old

func _stockade():
	for i in 10:
		var x:=(i-4.5)*.43
		var h:=rng.randf_range(2.1,2.73)
		ring(x,0,0,.232,h,.22,vary(IVORY if id in [2,19] else OAK),WOOD,7)
		ring(x,0,h,.223,h+.42,0.,IVORY if id in [2,19] else wall,WOOD,7)
	for z in S:
		for y in [.49,1.63]:box(0,y,z*.222,4.58,.22,.13,BEAM,WOOD)
	flag(0,2.13,.37,1.19,1.71,cloth)

func _shrine():
	band(0,0,0,1.66,.25,STONE_GREY,STONE,8)
	band(0,0,.25,1.43,.2,BRASS,METAL,8)
	band(0,0,.45,1.27,.14,wall,STONE,8)
	rod(Vector3(0,.54,0),Vector3(0,3.95,0),.84,wall,STONE,5,.33)
	ring(0,0,3.95,.33,4.58,0,BRASS,METAL,5)
	for i in 5:
		var a:=i*TAU/5+PI*.2
		rod(polar(0,.85,0,.66,a),polar(0,3.74,0,.307,a),.087,light,LIGHT,4,.046)
		lantern(1.15*sin(a),1.15*cos(a),.58,.55)

func _pit():
	# Pit head with twin supports, chain wheel and a loaded ore skip.
	for s in S:
		var x:float=s*1.31
		rod(Vector3(x,0,-1.47),Vector3(x,3.94,0),.23,BEAM)
		rod(Vector3(x,0,1.47),Vector3(x,3.94,0),.23,OAK)
		box(x,1.19,0,.23,.32,2.32,BEAM,WOOD)
		for z in S:
			rod(Vector3(-x,.4,1.22*z),Vector3(x,2.45,.49*z),.086,OAK)
	box(0,3.81,0,3.38,.35,.41,BEAM,WOOD)
	rod(Vector3(-1.51,3.54,0),Vector3(1.51,3.54,0),.15,IRON,METAL,7)
	_wheel(Vector3(0,3.54,0),.75,PI*.5)
	for x in [-.47,.47]:rod(Vector3(x,3.6,.53),Vector3(x,1.05,.47),.026,BRASS,METAL)
	box(0,.77,.45,1.35,.67,1.,BRONZE,METAL)
	for i in 7:jewel(rng.randf_range(-.53,.53),1.09,rng.randf_range(.16,.76),.22,SOOT)

func _wheel(center:Vector3,r:float,yaw:=0.):
	var old:=start(center,yaw)
	for i in 12:
		var a:=i*TAU/12.
		var b:=a+TAU/12.
		var p:=Vector3(r*sin(a),r*cos(a),0)
		var q:=Vector3(r*sin(b),r*cos(b),0)
		rod(p,q,.072,BRONZE,METAL)
		if i%2==0:rod(Vector3.ZERO,p,.049,OAK)
	jewel(0,0,0,.13,BRASS)
	frame=old

func _forge():
	band(0,0,0,1.95,.31,wall,STONE)
	ring(0,0,.31,1.62,2.46,.92,wall,STONE,9)
	ring(0,0,2.46,.92,3.47,.73,SOOT,METAL,9)
	band(0,0,3.47,.79,.16,BRASS,METAL,9)
	band(0,0,3.63,.65,.05,Color("ff541d"),LIGHT,9)
	for i in 3:
		var old:=start(Vector3.ZERO,i*TAU/3)
		rod(Vector3(-.48,.24,1.56),Vector3(-.48,1.28,1.31),.125,IRON,METAL)
		rod(Vector3(.48,.24,1.56),Vector3(.48,1.28,1.31),.125,IRON,METAL)
		face([Vector3(-.46,.33,1.67),Vector3(.46,.33,1.67),Vector3(.46,1.29,1.38),Vector3(-.46,1.29,1.38)],FIRE,LIGHT)
		box(0,1.38,1.42,1.34,.213,.31,IRON,METAL)
		frame=old
	for r in [1.315,1.18,1.03]:
		var h:float=(1.61-r)*3.25+.41
		ring(0,0,h,r+.117,h+.165,r+.081,BRONZE,METAL,9)
	for i in 6:rod(polar(0,3.62,0,.4,i),polar(0,rng.randf_range(3.93,4.59),0,.46,i+.51),.21,light,LIGHT,5,.012)

func _croft():
	# Rows of terracotta and herbs, with a timber frame around the plot.
	for x in [-1.49,1.49]:box(x,.18,0,.18,.39,3.04,OAK,WOOD)
	for z in [-1.43,1.43]:box(0,.18,z,3.,.39,.18,OAK,WOOD)
	box(0,.105,0,2.88,.26,2.89,BEAM,WOOD)
	for i in 4:
		var x:=(i-1.5)*.705
		for j in 4:
			var z:=(j-1.5)*.66
			var root:=Vector3(x,.23,z)
			for k in 5:
				var p:=polar(x,rng.randf_range(.47,.81),z,.23,k*TAU/5.)
				rod(root,p,.078,vary(PINE),CLOTH,3,.017)
			jewel(x,rng.randf_range(.51,.68),z,.143,Color("d9a34b") if i%2 else ROSE,CLOTH)

func _mill():
	_house(3.21,3.25,3.24)
	var base:=Vector3(0,3.48,1.97)
	rod(Vector3(0,3.48,-.17),base,.15,OAK)
	jewel(0,3.48,1.97,.242,BRASS)
	for i in 4:
		var angle:=i*PI*.5+.58
		var b:=Vector3(sin(angle),cos(angle),0)
		var d:=Vector3(b.y,-b.x,0)
		var p:=base+b*2.88
		rod(base,p,.077,OAK)
		for j in 7:
			var a:=base+b*(.73+j*.295)
			var q:=a+b*.287
			face([a,a+d*.57,q+d*.57,q],IVORY if j%3 else cloth,CLOTH)
		rod(base+b*.73+d*.57,p+d*.57,.035,BRONZE,METAL)
		rod(p,p+d*.57,.036,BRONZE,METAL)

func _barge():
	# Store on the tidal mudflats, with a clay keel and a folded sail.
	for i in 8:box(0,.18,(i-3.5)*.408,4.12,.29,.39,vary(OAK),WOOD)
	for s in S:
		for z in S:
			band(s*1.77,z*1.41,0,.129,.71,BEAM,WOOD,7)
			band(s*1.77,z*1.41,.56,.14,.08,BRASS,METAL,7)
	for s in S:
		for i in 8:
			var a:=i*PI/8.
			var b:=(i+1)*PI/8.
			var p:=Vector3(cos(a)*1.98,.85+absf(cos(a))*.51,sin(a)*.881*s)
			var q:=Vector3(cos(b)*1.98,.85+absf(cos(b))*.51,sin(b)*.881*s)
			face([p,q,Vector3(q.x*.74,.33,q.z*.5),Vector3(p.x*.74,.33,p.z*.5)],BEAM,WOOD)
			rod(p,q,.076,BRASS,METAL)
	rod(Vector3(0,.3,0),Vector3(0,3.98,0),.097,OAK)
	rod(Vector3(-1.69,3.77,.061),Vector3(1.69,3.77,.061),.081,OAK)
	for i in 6:
		var x:=-1.52+i*.51
		face([Vector3(x*.61,1.31,.2),Vector3((x+.51)*.61,1.31,.2),Vector3(x+.51,3.74,.06),Vector3(x,3.74,.06)],IVORY if i%2==0 else cloth,CLOTH)
	rod(Vector3(-2,1.32,0),Vector3(0,3.94,0),.038,OAK)
	rod(Vector3(2,1.32,0),Vector3(0,3.94,0),.038,OAK)
	barrel(-1.04,-.96,.29,.9)
	barrel(1.23,.99,.29,.73)

func _arch():
	# Twin gate piers with a high, open crown. Edges have collision, not the span.
	for s in S:
		var x:float=s*2.92
		box(x,1.92,0,1.47,3.85,1.33,wall)
		box(x,.21,0,1.62,.45,1.54,STONE_GREY)
		_frieze(x,.58,0,1.64,1.63)
		_frieze(x,3.65,0,1.68,1.63)
		for k in S:
			box(x+k*.569,2.16,.671,.16,2.91,.179,IVORY)
			flag(x,3.61,k*.783,.833,2.44,cloth)
			var p:=Vector3(x,3.69,k*.49)
			for i in 9:
				var t:=(i+1.)/9.
				var q:=Vector3(x*(1.-t*t),3.69+t*1.78,k*.49)
				rod(p,q,.235,IVORY,STONE,7)
				rod(p+Vector3.UP*.248,q+Vector3.UP*.248,.072,BRASS,METAL,6)
				p=q
		box(x,4.22,0,1.38,1.,1.21,wall)
		band(x,0,4.68,1.07,.24,IVORY,STONE,8)
		ring(x,0,4.92,1.17,6.42,.09,roof,TILE,8)
		for j in 4:rod(polar(x,4.92,0,1.19,j*PI*.5),Vector3(x,6.42,0),.053,BRASS,METAL)
		jewel(x,6.51,0,.12,light,LIGHT)
		lantern(x,1.,0.,.75)
	for i in 18:
		var a:=i*PI/18
		var b:=(i+1)*PI/18
		var p:=Vector3(2.07*cos(a),3.19+sin(a)*1.19,.04)
		var q:=Vector3(2.07*cos(b),3.19+sin(b)*1.19,.04)
		rod(p,q,.044,BRASS,METAL)
		if i%2==1:
			var d:=p-Vector3.UP*(.33+.14*cos(i*3.1))
			rod(p,d,.024,BRONZE,METAL)
			jewel(d.x,d.y,d.z,.069,light,LIGHT)
	trim(0,4.89,.23,.69,.97,BRASS)

func _square():
	# Keep all decorative inlays below the hero's feet. Docks have planks,
	# the two sanctuaries have marble and the lost city has a broken rim.
	var deck:=id in [9,14,21,22]
	var paving:=OAK if deck else wall
	var rim:=IVORY if id==18 else BRASS
	var finish:=WOOD if deck else STONE
	var sides:=8 if id in [5,10,14] else 40
	ring(0,0,-.013,5.75,.007,5.46,wall,STONE,sides)
	ring(0,0,.005,5.49,.005,0,STONE_GREY,STONE,sides)
	for i in 6:
		var r:=.82+i*.76
		var n:=12+i*4
		for j in n:
			var a:=TAU*(j+i*.5)/n
			var b:=a+TAU/n
			var h:=.013+rng.randf_range(.0,.005)
			var c:=vary(paving,.71,1.)
			if id==16 and (i+j)%3==1:c=roof
			if id!=3 or rng.randf()>.145:
				face([polar(0,h,0,r,a),polar(0,h,0,r+.744,a),polar(0,h,0,r+.744,b-.004),polar(0,h,0,r,b-.004)],c,finish)
	for r in [1.32,1.47,4.26,4.35,5.37]:
		var steps:=sides if r>5. else 48
		ring(0,0,.024,r,.024,r-.044,rim,METAL,steps)
	var count:int={3:5,5:8,9:16,10:8,11:6,14:4,16:12,18:24}.get(id,12)
	for i in count:
		var a:=i*TAU/count
		var p:=polar(0,.027,0,1.38,a)
		var length:=3.98 if i%3==0 or id in [3,5,11,14] else 2.44
		var q:=polar(0,.027,0,length,a)
		var side:=Vector3(cos(a),0,-sin(a))*(.15 if count>12 else .28)
		var mid:=p.lerp(q,.23 if id in [0,14] else .55)
		face([p,mid-side,q],roof if id!=10 else FIRE,METAL)
		face([p,q,mid+side],rim if id!=11 else SNOW,METAL)
		if id in [5,11,14]:
			# Paired forked leaves, ice crystals or a compass rose.
			for s in S:
				var upper:=p.lerp(q,.754)
				var barb:Vector3=p.lerp(q,.57)+side*2.*s
				if id==14:barb=p.lerp(q,.9)+side*3.*s
				face([upper,barb,p.lerp(q,.376)],roof if id!=11 else SNOW,METAL)
		if id in [3,16]:
			for step in 4:
				var t:=polar(0,.026,0,3.94,a+(step+.5)*TAU/(count*4))
				face([t+Vector3.RIGHT*.073,t+Vector3.BACK*.072,t+Vector3.LEFT*.073,t+Vector3.FORWARD*.072],light,GLASS)
	for i in 32:
		var a:=i*TAU/32.
		var b:=a+TAU/32.
		var c:=vary(paving if i%2==0 else STONE_GREY)
		if id==3 and rng.randf()<.24:continue
		face([polar(0,.029,0,4.39,a),polar(0,.032,0,5.33,a),polar(0,.032,0,5.33,b-.007),polar(0,.029,0,4.39,b-.007)],c,finish)
	# Fitted fan-shaped paving lets the square blend into the paths.
	for axis in 4:
		var old:=start(Vector3.ZERO,axis*PI*.5)
		for j in 6:
			var z:=5.64+j*.54
			for i in range(-2,3):
				if rng.randf()*6.<j:continue
				var x:=i*.693+.137*(j%2)
				box(x,-.022,z,.669,.082,.516,vary(paving,.55,.88),finish)
		frame=old

func _hearth():
	if id in WELLS:
		band(0,0,.03,.863,.18,wall,STONE,12)
		band(0,0,.2,.77,.1,BRASS,METAL,12)
		ring(0,0,.3,.68,.67,.842,wall,STONE,12)
		ring(0,0,.67,.842,.72,.69,BRASS,METAL,12)
		ring(0,0,.682,.69,.68,0,WATER_BLUE,WATER,12)
		rod(Vector3(0,.67,0),Vector3(0,1.67,0),.24,BRONZE,METAL,7,.124)
		band(0,0,1.42,.349,.115,BRASS,METAL,10)
		jewel(0,1.79,0,.227,light,LIGHT)
	else:
		ring(0,0,.043,.77,.06,0,SOOT,STONE,12)
		for i in 9:
			var p:=polar(0,.165,0,.68,i*TAU/9)
			jewel(p.x,p.y,p.z,.257,vary(STONE_GREY),STONE)
			rod(p*.75,Vector3(0,.51,0),.12,vary(BEAM),WOOD,5,.076)
		for i in 8:
			var p:=polar(0,.14,0,.27,i*TAU/8.)
			var q:=Vector3(p.x*.34,rng.randf_range(.58,1.06),p.z*.34)
			rod(p,q,.173,Color("ff682e") if i%2==0 else FIRE,LIGHT,5,.008)
		jewel(0,.52,0,.219,Color("fff695"),LIGHT)

func _spray(q:Vector3,a:float,c:Color):
	# A fan of compound leaves. District's existing foliage cutout expects the
	# petiole at (7,0) and the tip at (7,1). Its swaying silhouette casts shadows.
	for k in 8:
		var turn:=a+k*2.39
		var span:=rng.randf_range(.62,1.18)
		var rise:=rng.randf_range(-.52,.23) if k<5 else rng.randf_range(.5,.91)
		var side:=Vector3(cos(turn),rng.randf_range(-.31,.31),-sin(turn))*.47
		var tip:=polar(q.x,q.y+rise,q.z,span,turn)
		var first:=_uv.size()
		face([q-side,q+side,tip+side,tip-side],vary(c,.68,1.14) if k<5 else vary(c,.99,1.32),7)
		_uv[first]=Vector2(6.61,0.)
		_uv[first+1]=Vector2(7.39,0.)
		_uv[first+2]=Vector2(7.39,1.)
		_uv[first+3]=Vector2(6.61,1.)

func _tree():
	var base:=Vector3.ZERO
	var tip:=Vector3(.1,5.23,.27)
	rod(base,tip,.71,BEAM,WOOD,9,.29)
	var leaves:=Color("628344") if id in [4,5,18,24] else Color("8a522e")
	for i in 9:
		var a:=i*TAU/9
		var b:=polar(0,-.076,0,rng.randf_range(1.05,1.61),a+.14)
		var elbow:=polar(0,.134,0,.865,a-.112)
		rod(polar(0,.952,0,.529,a),elbow,.201,BEAM,WOOD,5,.18)
		rod(elbow,b,.18,BEAM,WOOD,5,.071)
		var pebble:=polar(0,.057,0,1.006,a+.27)
		jewel(pebble.x,pebble.y,pebble.z,.183,STONE_GREY,STONE)
		var p:=polar(0,3.55+.58*sin(a*3.),0,1.49,a)
		var q:=p+Vector3(.17,1.04,.19)
		rod(Vector3(0,1.85,0),p,.293,BEAM,WOOD,6,.165)
		rod(p,q,.16,OAK,WOOD,4,.049)
		rod(p,p-Vector3.UP*.58,.034,BRASS,METAL)
		jewel(p.x,p.y-.65,p.z,.103,light,LIGHT)
		for j in 3:
			var t:=polar(q.x,q.y+rng.randf_range(-.35,.76),q.z,.66,j*TAU/3)
			rod(q,t,.081,OAK,WOOD,4,.03)
			_spray(t,a,leaves if j else leaves.darkened(.24))
		var top:=polar(tip.x,tip.y+rng.randf_range(.45,1.09),tip.z,.825,a)
		rod(tip,top,.131,BEAM,WOOD,5,.04)
		_spray(top,a,leaves)

func _anvil():
	band(0,0,.027,.541,.54,OAK,WOOD,8)
	band(0,0,.455,.573,.097,IRON,METAL,8)
	box(0,.63,0,.945,.124,.58,IRON,METAL)
	box(.033,.79,0,.55,.31,.38,IRON,METAL)
	box(.01,.984,0,1.03,.187,.48,IRON.lightened(.168),METAL)
	rod(Vector3(-.442,.978,0),Vector3(-.91,1.019,0),.184,IRON,METAL,7,.025)
	rod(Vector3(.11,1.07,.13),Vector3(.54,1.29,.19),.042,OAK)
	box(.147,1.187,.111,.202,.27,.374,BRASS,METAL)
	box(-.06,1.072,-.08,.64,.063,.078,FIRE,LIGHT)
	lantern(.53,-.42,.02,.72)

func _chest():
	box(0,.34,0,1.143,.641,.708,OAK,WOOD)
	for s in S:
		box(.418*s,.345,0,.089,.66,.752,IRON,METAL)
		for r in S:jewel(.418*s,.177,.379*r,.042,BRASS)
	for j in 6:
		var a:=j*PI/6.
		var b:=a+PI/6.
		var p:=Vector3(0,.675+.342*sin(a),.365*cos(a))
		var q:=Vector3(0,.675+.342*sin(b),.365*cos(b))
		var gap:=Vector3.RIGHT*.571
		face([p-gap,p+gap,q+gap,q-gap],OAK,WOOD)
		for s in S:
			face([p+s*gap,q+s*gap,Vector3(0,.662,0)+s*gap],OAK,WOOD)
			rod(p+s*gap*.735,q+s*gap*.735,.045,BRASS,METAL)
	_frieze(0,.595,0,1.184,.741)
	box(0,.588,.408,.193,.24,.062,BRASS,METAL)
	jewel(0,.616,.46,.063,FIRE,LIGHT)

func _ore():
	for i in 12:
		var p:=polar(0,rng.randf_range(.084,.258),0,rng.randf_range(.16,.612),i*2.12)
		jewel(p.x,p.y,p.z,rng.randf_range(.273,.419),vary(STONE_GREY),STONE)
		if i%2==0:
			rod(p,p+Vector3(.069,.51,-.103),.156,vary(BRONZE),METAL,5,.073)
			jewel(p.x+.069,p.y+.51,p.z-.103,.107,BRASS,METAL)
	jewel(-.02,.52,-.12,.352,Color("b87241"),METAL)
	# Exposed seams replace the static pick, which is now a moving tool.
	for i in 4:
		var a:=i*1.57+.29
		var p:=polar(.0,.49,.0,.55,a)
		var q:=polar(.0,.64,.0,.30,a+.27)
		var t:=polar(.0,.755,.0,.15,a-.23)
		rod(p,q,.063,BRONZE,METAL,5,.045)
		rod(q,t,.048,BRASS,METAL,5,.018)
		jewel(p.x,p.y,p.z,.082,Color("e89a51"),METAL)

func _timber():
	band(-.417,-.237,.003,.43,.58,BEAM,WOOD,9)
	band(-.417,-.237,.58,.352,.027,Color("ebbf77"),WOOD,9)
	for i in 3:
		var r:=.108+.085*i
		ring(-.418,-.232,.608,r,.613,r-.018,Color("9d5d3f"),WOOD,10)
	for i in 7:
		var p:=polar(-.417,.072,-.237,.37,i*.898)
		var q:=polar(-.417,.013,-.237,.61+.06*cos(i*4.),i*.898-.15)
		rod(p,q,.09,BEAM,WOOD,5,.018)
	for i in 5:
		var p:=Vector3(-.211,.141+i*.095,.55 if i%2==0 else .19)
		var q:=Vector3(.73,.18+i*.102,.309 if i%2==0 else -.092)
		rod(p,q,.136,vary(OAK),WOOD,7)
		rod(q,q+Vector3.RIGHT*.038,.122,IVORY,WOOD,7,.0)
		rod(q+Vector3.RIGHT*.02,q+Vector3.RIGHT*.044,.053,Color("ad7048"),WOOD,6,.0)
	for i in 4:
		var p:=Vector3(-.219,.52,-.21)
		var q:=polar(-.219,1.06+.093*i,-.21,.35,i*1.48)
		rod(p,q,.031,OAK)
		jewel(q.x,q.y,q.z,.211,vary(PINE),CLOTH)

func _fiber():
	for j in 3:
		var p:=polar(0,0,0,.307,j*TAU/3.)
		for i in 6:
			var t:=polar(p.x,rng.randf_range(.53,1.18),p.z,.214,i*2.135)
			var m:=t.lerp(p,.47)
			rod(p,t,.034,vary(Color("74853d")),CLOTH,3,.018)
			rod(m,m+Vector3(sin(i)*.21,.343,cos(i)*.14),.054,vary(PINE),CLOTH,3,.002)
			jewel(t.x,t.y,t.z,.121,vary(IVORY),CLOTH)
			if i%3==0:jewel(t.x+.11,t.y+.07,t.z,.092,Color("8c94da"),CLOTH)

func _crystals():
	for i in 7:
		var p:=polar(0,.042,0,.276,i*TAU/7.)
		jewel(p.x,.112,p.z,.33,STONE_GREY,STONE)
		var d:=Vector3(p.x*.88,rng.randf_range(.55,1.33),p.z*.82)
		var q:=p+d
		rod(p,q,.178,vary(Color("35a4ca")),GLASS,5,.104)
		rod(q,q+d*.164,.104,Color("8ff6ee"),LIGHT,5,.0)

func _hide():
	for s in S:
		var x:float=.681*s
		rod(Vector3(x,0,-.219),Vector3(x,1.46,0),.076,OAK)
		for z in S:rod(Vector3(x,0,z*.372),Vector3(x,.492,0),.065,BEAM)
	rod(Vector3(-.764,1.38,0),Vector3(.764,1.38,0),.067,BEAM)
	for i in 6:
		var u:=(i-2.5)*.158
		rod(Vector3(u,1.43,-.064),Vector3(u,1.45,.08),.024,IVORY,CLOTH,4)
		rod(Vector3(u,1.45,.08),Vector3(u,1.29,.087),.024,IVORY,CLOTH,4)
	for s in S:
		for i in 4:
			var h:=.55+.18*i
			rod(Vector3(.67*s,h,.056),Vector3(.45*s,h+.138,.11),.015,IVORY,CLOTH)
	for i in 6:
		var x:=(i-3.)*.159
		var h:=.18+.31*absf(sin(i))+.051
		var k:=.18+.31*absf(sin(i+1.))+.051
		face([Vector3(x,h,.112),Vector3(x+.159,k,.112),Vector3(x+.159,1.409,.049),Vector3(x,1.409,.049)],vary(Color("d28d4c")),CLOTH)
	var old:=start(Vector3(-.26,.224,.35))
	rod(Vector3(-.39,0,0),Vector3(.42,.037,0),.192,BRONZE,WOOD,8)
	rod(Vector3(.42,.037,0),Vector3(.452,.037,0),.171,IVORY,WOOD,8,.01)
	frame=old

func _sign():
	rod(Vector3.ZERO,Vector3(0,2.076,0),.101,BEAM)
	box(0,1.28,0,.966,.541,.119,OAK,WOOD)
	box(.042,1.67,.019,1.17,.109,.191,BRASS,METAL)
	for i in S:
		rod(Vector3(.23*i,1.16,.089),Vector3(0,1.46,.089),.035,IVORY,CLOTH)
	rod(Vector3(-.194,1.18,.091),Vector3(.189,1.18,.091),.034,IVORY,CLOTH)
	lantern(.42,.235,.014,.57)
	barrel(-.241,-.322,.0,.78)

func _prop(kind:String):
	match kind:
		"ore":_ore()
		"wood":_timber()
		"hide":_hide()
		"fiber":_fiber()
		"crystal":_crystals()
		"essence":
			band(0,0,.005,.553,.179,STONE_GREY,STONE,8)
			band(0,0,.184,.441,.112,BRASS,METAL,8)
			rod(Vector3(0,.288,0),Vector3(0,.725,0),.314,BRONZE,METAL,8,.168)
			ring(0,0,.723,.158,.967,.393,BRASS,METAL,8)
			jewel(0,1.19,0,.273,Color("de88ff"),LIGHT)
			for i in 6:
				var p:=polar(0,.907,0,.341,i*PI/3.)
				rod(p,p+Vector3.UP*.397,.039,BRONZE,METAL,4,.016)
		"rune":_shrine()
		"lamp":lantern(0,0)
		"gate":
			for s in S:
				band(.737*s,0,.032,.311,.176,STONE_GREY)
				rod(Vector3(.737*s,.2,0),Vector3(.737*s,1.89,0),.19,wall,STONE,6,.103)
				jewel(.737*s,1.89,0,.136,WATER_BLUE,LIGHT)
			for i in 12:
				var a:=PI*i/12.
				var b:=PI*(i+1)/12.
				rod(Vector3(.74*cos(a),1.85+.61*sin(a),0),Vector3(.74*cos(b),1.85+.61*sin(b),0),.079,BRASS,METAL)
			trim(0,1.04,.02,.62,1.24,BRASS)
		"workshop":_anvil()
		"market":_stall()
		"inn":_sign()
		"chest":_chest()
		_:
			push_warning("Unknown object: "+kind)
			_chest()

# Port, observatory, sanctuary and vault have their own skyline.
func _beacon():
	band(0,0,0,1.87,.42,STONE_GREY,STONE,12)
	for i in 5:
		var y:=.42+i*1.08
		var r:=1.57-.14*i
		ring(0,0,y,r,y+1.08,r-.14,cloth if i%2 else IVORY,STONE,12)
		for j in 4:
			var a:=TAU*j/4+PI/12.
			var old:=start(polar(0,y+.23,0,r-.069,a),a)
			box(0,.27,0,.204,.54,.116,DARK,METAL)
			box(0,.27,.074,.112,.44,.03,light,GLASS)
			frame=old
	band(0,0,5.82,1.36,.196,BEAM,WOOD,12)
	band(0,0,6.016,.75,1.22,light,LIGHT,12)
	for i in 12:
		var a:=TAU*i/12.
		var p:=polar(0,6.02,0,1.28,a)
		var q:=polar(0,6.02,0,.778,a)
		rod(q,q+Vector3.UP*1.25,.07,IRON,METAL)
		rod(p,p+Vector3.UP*.48,.047,BRONZE,METAL)
		rod(p+Vector3.UP*.48,polar(0,6.5,0,1.28,a+PI/6),.046,BRASS,METAL)
	band(0,0,7.23,1.09,.11,BRASS,METAL,12)
	ring(0,0,7.34,1.14,8.17,.071,roof,TILE,12)
	jewel(0,8.19,0,.14,BRASS)
	_portal(0,.11,1.576,.542,1.93,true)
	for s in S:barrel(1.34*s,.84,.013,.928)

func _temple():
	# Two marble terraces under an open colonnade. Twelve ribs rise to a spire.
	band(0,0,0,2.38,.29,wall,STONE,16)
	band(0,0,.29,2.18,.18,IVORY,STONE,16)
	band(0,0,.47,1.993,.09,BRASS,METAL,16)
	for i in 10:
		var a:=(i+.5)*TAU/10
		var p:=polar(0,.54,0,1.78,a)
		rod(p,p+Vector3.UP*3.84,.184,IVORY,STONE,8,.159)
		for h in [.56,4.12]:
			band(p.x,p.z,h,.258,.213,wall,STONE,8)
			band(p.x,p.z,h+.213,.279,.082,BRASS,METAL,8)
		if i%2!=0:
			var old:=start(polar(0,0,0,1.97,a),a)
			flag(.0,4.13,.061,.798,2.23,cloth)
			frame=old
	var altar:=start(Vector3(0,.53,0),0.,.61)
	_shrine()
	frame=altar
	band(0,0,4.39,2.28,.235,IVORY,STONE,12)
	band(0,0,4.625,2.352,.126,BRASS,METAL,12)
	for i in 6:
		var a:=i*PI/12.
		var b:=a+PI/12.
		var y:=4.74+1.91*sin(a)
		var h:=4.74+1.91*sin(b)
		var r:=2.17*cos(a)
		var upper:=maxf(.0,2.17*cos(b))
		ring(0,0,y,r,h,upper,roof,TILE,12)
		for j in 12:
			var phi:=j*TAU/12
			rod(polar(0,y,0,r,phi),polar(0,h,0,upper,phi),.064,BRASS,METAL)
	band(0,0,6.59,.441,.16,BRASS,METAL,8)
	rod(Vector3(0,6.75,0),Vector3(0,7.71,0),.279,IVORY,STONE,8,.044)
	jewel(0,7.76,0,.19,light,LIGHT)

func _dais():
	for j in 3:
		band(0,0,.19*j,1.813-j*.115,.18,BRASS if j==1 else wall,METAL if j==1 else STONE,12)
	for j in 6:
		var p:=polar(0,.56,0,1.37,j*TAU/6.)
		lantern(p.x,p.z,.53,.58)

func _stars():
	_dais()
	ring(0,0,.55,.88,2.93,.36,wall,STONE,8)
	for h in [.94,1.82,2.61]:
		band(0,0,h,1.184-h*.21,.119,BRASS,METAL,8)
	rod(Vector3(0,2.92,0),Vector3(0,4.28,0),.104,BRASS,METAL,8)
	var center:=Vector3(0,4.28,0)
	jewel(0,4.28,0,.69,light,LIGHT)
	for i in 3:
		var axis:=Basis.from_euler(Vector3(.56+i*.836,i*PI*.54,i*.41))
		var r:=1.04+.287*i
		for j in 24:
			var a:=TAU*j/24.
			var b:=a+PI/12.
			var p:=center+axis*Vector3(sin(a)*r,cos(a)*r,0)
			var q:=center+axis*Vector3(sin(b)*r,cos(b)*r,0)
			rod(p,q,.076,BRASS if i!=1 else roof,METAL)
			if j%8==i:
				jewel(p.x,p.y,p.z,.178,IVORY if i==1 else cloth,GLASS)

func _clock():
	_dais()
	for y in [.56,4.91]:
		band(0,0,y,1.45,.284,BRONZE,METAL,12)
		band(0,0,y+.282,1.51,.112,BRASS,METAL,12)
	for i in 6:
		var p:=polar(0,.956,0,1.236,i*TAU/6)
		rod(p,p+Vector3.UP*4.,.123,wall,STONE,7)
		jewel(p.x,2.92,p.z,.193,light,GLASS)
	ring(0,0,.952,1.096,2.92,.109,roof,GLASS,12)
	ring(0,0,2.92,.109,4.91,1.096,light,GLASS,12)
	band(0,0,2.83,.199,.18,light,LIGHT,12)
	ring(0,0,5.306,1.32,6.47,.182,roof,TILE,12)
	jewel(0,6.58,0,.273,light,LIGHT)
