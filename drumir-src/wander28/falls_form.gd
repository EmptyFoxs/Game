extends "res://wild/places/atelier.gd"
# Keep the entire outcrop, the mechanism and the cache in one opaque surface.
# UV.x tens identify moving parts. Units follow the local finish palette.
const COPPER=Color("df864a")
const EDGE=Color("f6c372")
const VERDIGRIS=Color("428d80")
const SHALE=Color("758387")
const LEAF=6
const FILL=8
const SPOUT=9
const HINGE=10
const BALANCE=20
var fine:=false

func _patch(p:Vector3,n:Vector3,uv:Vector2,c:Color):
	_vert.append(p)
	_norm.append(n.normalized())
	_uv.append(uv)
	_tint.append(c)

func _cell(a:int,b:int,c:int,d:int):
	_idx.append(a)
	_idx.append(c)
	_idx.append(b)
	_idx.append(a)
	_idx.append(d)
	_idx.append(c)

# Compressed superellipsoids with shared edges and normals. The same seed
# determines each rock's silhouette in both levels of detail.
func _round(x:float)->float:
	return signf(x)*pow(absf(x),.65)

func _rock(p:Vector3,axes:Vector3,color:Color=SHALE,tiny:=false):
	var loops:int=(5 if fine else 3) if tiny else (8 if fine else 5)
	var sides:int=(8 if fine else 5) if tiny else (15 if fine else 9)
	var phase:=rng.randf_range(-PI,PI)
	var tint:=vary(color)
	var first:=_vert.size()
	for j in loops+1:
		var lat:float=(float(j)/loops-.5)*PI
		var h:=_round(sin(lat))
		var extent:=_round(cos(lat)) if j>0 and j<loops else 0.
		var count:=sides if extent>0. else 1
		for i in count:
			var a:=i*TAU/sides
			var warp:=.914+.047*sin(3.*a+phase)+.055*sin(5.*a-phase+2.6*h)
			var radial:=Vector3(_round(sin(a))*extent,h,_round(cos(a))*extent)
			var offset:=radial*warp
			offset.x+=.052*h*cos(phase)
			offset.y+=(.051+.16*cos(phase))*radial.x+.109*radial.z*sin(phase)
			var n:=radial*radial.abs()/axes
			var here:=p+offset*axes
			# Preserve the navigable width below the overhang and keep
			# upper strata inside the neighbouring road's clearance.
			here.x=clampf(here.x,-4.59,4.59)
			here.z=maxf(-5.07,here.z)
			if absf(p.x)>1.65 and not tiny and here.y<2.1:
				here.x=signf(here.x)*maxf(1.32,absf(here.x))
			_patch(here,n,Vector2.ZERO,tint*(.81+.19*h))
	for i in sides:
		var a:=first+1+i
		var b:=first+1+(i+1)%sides
		_idx.append(first)
		_idx.append(a)
		_idx.append(b)
		for j in loops-2:
			_cell(a,b,b+sides,a+sides)
			a+=sides
			b+=sides
		_idx.append(a)
		_idx.append(_vert.size()-1)
		_idx.append(b)

func _fern(base:Vector3,reach:float):
	var leaf:=Color("689550")
	for k in 6:
		var dir:=Vector3(sin(2.4*k),0.,cos(2.4*k))
		var side:=dir.cross(Vector3.UP)
		var prev:=base
		for j in range(1,6):
			var t:=j*.2
			var at:=base+(dir*(.8*t)+Vector3.UP*(t*1.6-t*t*1.16))*reach
			var c:=vary(leaf)
			for s in S:
				var tip:Vector3=prev+(dir*.24+side*s*(.21-.11*t)+Vector3.UP*.044)*reach
				face([prev,tip,at],c,LEAF)
			prev=at

func _bank():
	for side in S:
		for i in 3:
			var z:= -.48-1.68*i if side>0. else -.20-1.85*i
			var x:float=side*(2.95+.075*sin(i+side))
			var ridge:=.29*sin(2.4*i+side)
			_rock(Vector3(x,.66,z),Vector3(1.71,1.3,1.21),Color("597074"))
			_rock(Vector3(x+.08*side,2.09+ridge,z-.047),Vector3(1.64,1.24,1.13),Color("687879"))
			_rock(Vector3(x-.06*side,3.16+ridge,z-.29),Vector3(1.42,.74,1.17))
			_rock(Vector3(x+.20*side,3.78+ridge,z-.50),Vector3(.98,1.09+.66*cos(1.65*i+side+.83),.73),Color("828778"))
		# Ledges framing the aperture, with staggered courses behind.
		_rock(Vector3(side*1.88,2.77,-.73),Vector3(.80,.67,.91),Color("638182"))
		_rock(Vector3(side*1.18,1.45,-4.40),Vector3(1.69,2.03,.69),Color("44575f"))
		_rock(Vector3(side*1.93,4.02,-3.96),Vector3(1.01,1.74+.54*side,.97))
		_rock(Vector3(side*3.87,.98,.11),Vector3(.64,1.48+.25*side,.69),Color("7e827a"))
		if side<0.:
			_rock(Vector3(-2.51,.19,.55),Vector3(1.11,1.24,.49),Color("596b6a"))
			_rock(Vector3(-1.85,1.82,.33),Vector3(.71,.64,.61),Color("717973"))
			_rock(Vector3(-2.42,3.28,.17),Vector3(.94,.62,.52),Color("707a70"))
		for j in 6:
			var scale:=.45-.05*j
			_rock(Vector3(side*(2.31+.35*j),-.05,1.+.11*j),Vector3(scale,.83*scale,scale),SHALE,true)
		if fine:
			for j in 5:
				_fern(Vector3(side*(2.3+.39*j),.05,1.12+.043*j),.62 if side<0. else .27)
				_fern(Vector3(side*(1.9+.43*j),2.64+.29*sin(side),.47),.48+.2*cos(j))
	_rock(Vector3(.13,3.19,-2.61),Vector3(2.53,.78,1.87))
	_rock(Vector3(0,3.25,-1.58),Vector3(2.36,.62,.93),Color("586966"))
	_rock(Vector3(.04,4.01,-3.91),Vector3(1.72,1.37,.98))
	if fine:
		for i in 25:
			var x:=rng.randf_range(1.63,3.96)*(-1. if i%2 else 1.)
			var r:=rng.randf_range(.047,.16)
			_rock(Vector3(x,.012,rng.randf_range(1.2,2.42)),Vector3(r,r*.67,r),SHALE,true)
		for i in 10:
			_fern(Vector3((1.67+.224*(i%5))*(-1. if i<5 else 1.),3.61,-2.31-.53*sin(2.*i)),.84)

func _bowl(x:float,r:float,kind:int):
	var n:=24 if fine else 12
	var z:=1.05
	var tag:=BALANCE if kind==2 else 0
	# Slightly flared hammered copper, rolled rims and a hollow interior.
	var profile:=[Vector2(0.,1.02),Vector2(.44,1.04),Vector2(.84,1.17),Vector2(.96,1.32),
		Vector2(1.,1.35),Vector2(.92,1.38),Vector2(.85,1.34),Vector2(.71,1.17),
		Vector2(.37,1.09),Vector2(0.,1.09)]
	for i in profile.size()-1:
		var a:Vector2=profile[i]
		var b:Vector2=profile[i+1]
		var c:Color=[BRONZE,COPPER,COPPER,VERDIGRIS,EDGE,BRASS,BRONZE,BRONZE,SOOT][i]
		ring(x,z,a.y,r*a.x,b.y,r*b.x,c,tag+METAL,n)
	if kind==1:
		# Deep zig-zag scar across the rolled lip, visible from the path.
		var crack:=[Vector3(.064,1.39,r*.90),Vector3(.067,1.34,r*.99),Vector3(-.052,1.26,r*.945),
			Vector3(.012,1.23,r*.93),Vector3(-.095,1.13,r*.72),Vector3(-.076,1.07,r*.57)]
		for i in crack.size()-1:
			var p:=Vector3(x,0.,z)
			rod(p+crack[i],p+crack[i+1],.020,DARK,STONE,5)
	else:
		ring(x,z,1.33,r*.814,1.33,0.,Color("459fb1"),tag+FILL,n)
		for i in (3 if kind==0 else 5):
			var t:float=(i+1.)/(3. if kind==0 else 5.)
			var mark:=kind==2 and i==3
			box(x,1.10+.225*t,z+r*sqrt(.35+.625*t),.16 if mark else .074,.023,.034,IVORY if mark else BRASS,tag+METAL)
	for s in S:
		rod(Vector3(x+s*r*.69,.88,z),Vector3(x+s*r*.94,1.19,z),.033,IRON,METAL,5)
		jewel(x+s*r*.94,1.2,z,.046,BRASS)
	band(x,z,.88,.094,.14,VERDIGRIS,METAL,8)

func _mechanism():
	# Both symbols sit on a single slate above the middle cup.
	box(2.6,.79,1.02,2.44,.19,.61,BEAM,WOOD)
	for x in [1.71,3.50]:
		box(x,.36,.95,.15,.78,.26,BEAM,WOOD)
		box(x,.76,1.34,.174,.198,.055,VERDIGRIS,METAL)
		jewel(x,.76,1.38,.053,BRASS)
	box(2.58,1.79,1.006,1.22,.58,.135,DARK,STONE)
	for y in [1.53,2.06]:box(2.58,y,1.086,1.16,.031,.03,BRASS,METAL)
	for i in 12:
		var a:float=.50+(TAU-1.)*i/12.
		var b:float=.50+(TAU-1.)*(i+1)/12.
		var p:=Vector3(2.30,1.79,1.096)
		var u:=Vector3(cos(a),sin(a),0.)
		var v:=Vector3(cos(b),sin(b),0.)
		face([p+.197*u,p+.197*v,p+.122*v+Vector3.RIGHT*.076,p+.122*u+Vector3.RIGHT*.076],Color("f9ce82"),LIGHT)
		var q:=Vector3(2.86,1.77,1.096)
		var ang:=TAU*i/12.
		var end:=TAU*(i+1)/12.
		face([q,q+Vector3(.124*sin(ang),.126*cos(ang)+.095*pow(maxf(cos(ang),0.),4.),0.),q+Vector3(.124*sin(end),.126*cos(end)+.095*pow(maxf(cos(end),0.),4.),0.)],Color("65d9df"),LIGHT)
	# Inlet pipe becomes wet at dusk or in the rain.
	rod(Vector3(1.85,1.7,.34),Vector3(1.85,1.7,1.07),.077,VERDIGRIS,METAL,9)
	band(1.85,1.046,1.57,.087,.17,COPPER,METAL,10)
	ring(1.85,1.046,1.58,.027,1.093,.018,Color("79bdd6"),SPOUT,6)
	_bowl(1.85,.29,0)
	_bowl(2.57,.304,1)
	_bowl(3.35,.355,2)

func _coffer():
	# Linen, a soot mark and a copper pin on the hinged lid.
	var z:= -3.35
	for s in S:
		_rock(Vector3(s*.95,.18,z-.05),Vector3(.5,.53,.49),Color("4a5b64"),true)
		if fine:_fern(Vector3(s*.75,.11,z+.18),.43)
	box(0.,.071,z,1.11,.145,.655,BEAM,WOOD)
	box(0.,.31,z,1.04,.47,.593,OAK,WOOD)
	box(0.,.54,z,1.064,.063,.615,BRONZE,METAL)
	box(0.,.613,z,1.084,.144,.631,BEAM,HINGE+WOOD)
	box(0.,.691,z,1.086,.034,.633,BRASS,HINGE+METAL)
	for s in S:
		box(.39*s,.32,z,.074,.47,.62,VERDIGRIS,METAL)
		box(.39*s,.62,z,.082,.181,.66,COPPER,HINGE+METAL)
		for j in 4:jewel(.39*s,.166+.1*j,z+.314,.021,EDGE)
	box(0.,.574,z+.331,.172,.145,.03,VERDIGRIS,HINGE+METAL)
	box(.01,.714,z,.439,.017,.319,IVORY,HINGE+3)
	for j in 4:box(-.02,.726,z-.02+j*.031,.313-.081*(j%3),.007,.008,BEAM,HINGE+WOOD)
	rod(Vector3(-.19,.743,z-.11),Vector3(.24,.743,z-.11),.027,COPPER,HINGE+METAL,10)
	jewel(.24,.743,z-.11,.048,EDGE,HINGE+METAL)
	box(0.,.581,z,.66,.017,.38,SOOT,STONE)
	for s in S:
		rod(Vector3(.99*s,.32,-3.73),Vector3(.93*s,1.18,-3.73),.035,BRONZE,METAL)
		band(.93*s,-3.73,.92,.116,.094,VERDIGRIS,METAL)
		jewel(.93*s,1.135,-3.73,.126,Color("ffc671"),LIGHT)
		band(.93*s,-3.73,1.24,.116,.062,BRONZE,METAL)

func outcrop(detailed:bool)->ArrayMesh:
	fine=detailed
	rng.seed=672182
	_bank()
	_mechanism()
	_coffer()
	return finish()

# Two independent halves meet at the centre before the balance tips.
# Their longitudinal parameter is falling time, not height.
func current(detailed:bool)->ArrayMesh:
	rng.seed=210468
	var n:=15 if detailed else 8
	var m:=21 if detailed else 11
	for side in S:
		var first:=_vert.size()
		for j in m+1:
			var t:=float(j)/m
			for i in n+1:
				var u:=float(i)/n
				var x:float=side*(.0001+1.53*u)
				var wave:=.044*cos(x*8.15)+.025*sin(x*17.)
				var rail:=maxf(0.,1.-t*4.4)
				var z:= -.77+t*1.04+wave-rail*2.85
				var h:=4.17-4.17*t*t+wave*.42+rail*.07
				_patch(Vector3(x,h,z),Vector3(0.,1.04+rail*12.54,t*8.34),Vector2(side*(.0001+u),t),Color.WHITE)
				if j>0 and i>0:
					var v:=first+j*(n+1)+i
					if side<0.:_cell(v-n-2,v-n-1,v,v-1)
					else:_cell(v-n-2,v-1,v,v-n-1)

	# A shallow fan at the foot of the falls. Positive UV.x above two
	# denotes the river; above four, a single batch of ballistic droplets.
	var start_index:=_vert.size()
	for j in 4:
		for i in 6:
			var u:=i*.2
			var v:=j/3.
			_patch(Vector3(3.82*(u-.5),.016+.032*(1.-v),-.74+v*3.31),Vector3.UP,Vector2(2.+u,v),Color.WHITE)
			if i>0 and j>0:
				var k:=start_index+j*6+i
				_cell(k-7,k-1,k,k-6)
	if detailed:
		for i in 78:
			var a:=_vert.size()
			var p:=Vector3(rng.randf_range(-1.51,1.51),.056,rng.randf_range(.15,.55))
			var c:=Color(rng.randf(),rng.randf(),rng.randf())
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				_patch(p+Vector3(corner.x-.5,corner.y-.5,0.)*.006,Vector3.BACK,corner+Vector2(4.,0.),c)
			_cell(a,a+1,a+2,a+3)
	return finish()
