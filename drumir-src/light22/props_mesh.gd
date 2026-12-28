extends "res://signs/metalwork.gd"
# Vertex alpha selects a finish in the shared material. A complete deck,
# railing, barrel or stretch of road is one surface on WebGL.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("63737a4c")
const BLACK=Color("373b424c")
const BRONZE=Color("c4834266")
const BRASS=Color("efb56766")
const CORD=Color("d1ae7880")
const OAK=Color("ac795033")
const BEAM=Color("89543819")
# Keep these bridge-only selectors apart from the market and cask colours.
const WROUGHT=Color("39373745")
const PILE=Color("896e5612")
const TWINE=Color("95785580")
const STONE=Color("92929299")
const PAVE=Color("a29d9399")
const SLATE=Color("54677299")
const TIN=Color("72b4b966")
# Local half-extents for the face of each slab. Keep the edges tied to
# the plank, even when the block has a different length or orientation.
var _faces33:=PackedVector2Array()
var rng:=RandomNumberGenerator.new()

func build(key:String,finish:Material)->ArrayMesh:
	rng.seed=2237
	match key:
		"BridgeBoards":_deck()
		"Footbridge":_balustrade()
		"water","oil":_cask(key=="water")
		"City":_city()
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v
	data[Mesh.ARRAY_NORMAL]=ns
	data[Mesh.ARRAY_COLOR]=cs
	if not _faces33.is_empty():
		_faces33.resize(v.size())
		data[Mesh.ARRAY_TEX_UV]=_faces33
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	result.surface_set_material(0,finish)
	return result

# Top face and a mitred chamfer. Cull hidden undersides of flush paving.
func _slab(p:Vector3,sx:float,sz:float,depth:float,cut:float,col:Color,b:=Basis.IDENTITY):
	var x:=b.x*(sx*.5-cut)
	var z:=b.z*(sz*.5-cut)
	var w:=b.x*sx*.5
	var d:=b.z*sz*.5
	# Only encode the two materials with open joints. The shader also
	# checks the upward-facing normal before using this channel.
	var paving:=col.a<.05 or (col.a>.55 and col.a<.65)
	if paving:
		_faces33.resize(v.size())
		# tri() emits vertices a, c, b. Centre the unit square at zero.
		for uv:Vector2 in [Vector2(-1,-1),Vector2(1,1),Vector2(-1,1),
				Vector2(-1,-1),Vector2(1,-1),Vector2(1,1)]:
			_faces33.append(uv)
	quad(p-x-z,p-x+z,p+x+z,p+x-z,col)
	var top:=[p-x-z,p-x+z,p+x+z,p+x-z]
	var edge:=p-b.y*minf(cut,depth*.72)
	var rim:=[edge-w-d,edge-w+d,edge+w+d,edge+w-d]
	var lift:=b.y*(depth-minf(cut,depth*.72))
	for i in 4:
		var j:=(i+1)%4
		quad(top[i],rim[i],rim[j],top[j],col.lightened(.084))
		if depth>cut*1.6:quad(rim[i],rim[i]-lift,rim[j]-lift,rim[j],col.darkened(.33))

func _peg(p:Vector3,r:float,h:float,col:Color):
	drum(0.,h,r,r*.73,col,6,p)

func _deck():
	# Butt joints alternate over the two inner stringers.
	for x:float in [-3.42,-1.16,1.16,3.42]:
		box(Vector3(x,-.398,0.),Vector3(.34,.397,12.85),PILE)
	var dz:=12.72/42.
	for i in 42:
		var z:float=(i-20.5)*dz
		var left:=-rng.randf_range(3.68,3.84)
		var right:=rng.randf_range(3.68,3.84)
		var join:=1.16 if (i%5 in [0,2,4]) else -1.16
		var h:=rng.randf_range(-.007,.001)
		var cut:=rng.randf_range(.009,.014)
		for pair:Vector2 in [Vector2(left,join-.009),Vector2(join+.009,right)]:
			var tint:Color=Color("87807a00").darkened(rng.randf_range(.035,.184))
			# Sun-bleached grey boards alternate with recently replaced oak.
			if (i==6 and pair.x>0.) or (i==34 and pair.x<0.):tint=Color("bc9a7400")
			elif i%9==4:tint=Color("705f5300")
			_slab(Vector3((pair.x+pair.y)*.5,h,z),pair.y-pair.x,dz-rng.randf_range(.006,.012),.211,cut,tint)
			# Countersunk iron butterflies hold split planks together.
			if i in [3,11,18,22,32,39] and ((i%2==0)==(pair.y>3.)):
				var origin:=Vector3(2.18 if i%2==0 else -2.18,h+.003,z)
				for s:float in [-1.,1.]:
					var neck:=origin+X*(s*.15)
					_fishtail33(neck+.001*Y,s)
			for end:float in [pair.x+.119,pair.y-.119]:
				var pin:=Vector3(end,h-.001,z+rng.randf_range(-.025,.025))
				_peg(pin,.032,.011,BLACK)
	# A repair patch covers a split near the south bank. Its dowels sit
	# below the head of the old side rails, clear of the route.
	var patch:=Vector3(1.81,.022,3.634)
	_slab(patch,1.04,.524,.033,.011,Color("ba987019"))
	for dx:float in [-.42,.42]:
		for dz_pin:float in [-.17,.17]:
			_peg(patch+Vector3(dx,-.001,dz_pin),.025,.009,PILE)
	# Low edge beams held by black iron straps.
	for sign_x:float in [-1.,1.]:
		for j in 7:
			var z:=(j-3)*1.81
			var p:=Vector3(sign_x*3.172,.051,z)
			_slab(p,.26,1.791,.171,.018,PILE.lightened(.048))
			for off:float in [-.63,.63]:
				var k:=p+Z*off
				box(k,Vector3(.289,.038,.108),WROUGHT)
				_peg(k+Y*.017,.035,.017,BLACK)
		# Windblown amber leaves caught against the sill.
		for i in 32:
			var p:=Vector3(sign_x*rng.randf_range(2.6,2.95),.008,rng.randf_range(-6.3,6.3))
			var stem:=X.rotated(Y,rng.randf()*TAU)*rng.randf_range(.051,.118)
			var side:=stem.cross(Y)*.42
			var tint:Color=[Color("b3752d"),Color("944020"),Color("bc8034"),Color("855620")][i%4]
			tri(p-stem,p+stem,p+side+Y*.024,tint)
			tri(p-stem,p-side+Y*.017,p+stem,tint.darkened(.23))

# Sweep a continuous polygonal strand along a curved centreline. Use a
# constant section frame for each loop so there is no twist at the joint.
func _strand(path:PackedVector3Array,r:float,col:Color,ref:Vector3,n:=6):
	var previous:=PackedVector3Array()
	for i in path.size():
		var normal:=path[maxi(i-1,0)].direction_to(path[mini(i+1,path.size()-1)])
		var a:=normal.cross(ref).normalized()*r
		var b:=normal.cross(a)
		var ring:=PackedVector3Array()
		for j in n:ring.append(path[i]+a*cos(j*TAU/n)+b*sin(j*TAU/n))
		if i:
			for j in n:
				var k:=(j+1)%n
				quad(previous[j],previous[k],ring[k],ring[j],col)
		previous=ring

func _rope(p:Vector3,q:Vector3,r:float,sag:float):
	var cord:=PackedVector3Array()
	for i in 11:
		var t:=i/10.
		cord.append(p.lerp(q,t)-Y*(4.*sag*t*(1.-t)))
	_strand(cord,r,TWINE,X,7)
	if r<.04:return
	var braid:=PackedVector3Array()
	for i in 33:
		var t:=i/32.
		var turn:=t*TAU*7.
		braid.append(p.lerp(q,t)-Y*(4.*sag*t*(1.-t))+(X*cos(turn)+Y*sin(turn))*r*.817)
	_strand(braid,r*.39,CORD,X,4)

# Square timber with chamfered corners, an exposed end and a narrow
# weather bevel. Collars share the same section so their flats sit flush.
func _timber(p:Vector3,h:float,half:float,cut:float,tone:Color,axes:Basis):
	var corners:=PackedVector3Array()
	for q in 4:
		var face:=axes*ray(q*PI*.5)
		var along:=Y.cross(face)
		corners.append(face*half-along*(half-cut))
		corners.append(face*half+along*(half-cut))
	var cap:=p+Y*h
	var taper:=1.-minf(cut,.027)/half
	for i in 8:
		var a:=corners[i]
		var b:=corners[(i+1)%8]
		var aa:=cap+a-Y*minf(cut,.027)
		var bb:=cap+b-Y*minf(cut,.027)
		quad(p+a,p+b,bb,aa,tone.darkened(.048 if i%2 else 0.))
		quad(aa,bb,cap+b*taper,cap+a*taper,tone.lightened(.058))
		tri(cap,cap+a*taper,cap+b*taper,tone.lightened(.105))

func _balustrade():
	for side:float in [-1.,1.]:
		var last:=Vector3.ZERO
		var prev_eye:=Vector3.ZERO
		for j in 7:
			var p:=Vector3(3.61*side,0.,(j-3)*1.87)
			var top:=(1.34 if j in [0,6] else 1.18)+rng.randf_range(-.057,.069)
			var axes:=Basis(Y,rng.randf_range(-.067,.067))
			var eye:=p+Y*(top-.357)
			var wood:=PILE.darkened(rng.randf_range(.007,.137))
			_timber(p-Y*2.57,top+2.57,.174,.047,wood,axes)
			# Two turns of binding and a knotted fastening across each eye.
			for y in [-.124,.126]:
				var coil:=PackedVector3Array()
				for k in 13:
					var u:=ray(k*TAU/12.)
					coil.append(eye+axes*(u*(.181/maxf(.77,maxf(absf(u.x),absf(u.z)))))+Y*y)
				_strand(coil,.019,TWINE,Y,5)
			_timber(p+Y*(top-.078),.044,.184,.041,WROUGHT,axes)
			for side_n in [-1.,1.]:
				var notch:=p+Y*(top+.001)+axes*Vector3(.084*side_n,0,.032)
				_peg(notch,.018,.009,BLACK)
			_timber(p+Y*.136,.118,.189,.023,WROUGHT,axes)
			_timber(eye-Y*.101,.202,.191,.025,WROUGHT,axes)
			# Small cold-peened rivets on the inward and outward flats.
			for sign_x:float in [-1.,1.]:
				for off:float in [-.088,.088]:
					var stud:=eye+axes*(X*.194*sign_x+Z*off)
					box(stud,Vector3(.023,.037,.035),IRON.darkened(.25),axes)
			if j:
				_rope(prev_eye,eye,.058,rng.randf_range(.099,.182))
				beam(last-Y*.381,p-Y*1.77,.207,PILE)
				beam(p-Y*.381,last-Y*1.77,.19,PILE)
			last=p
			prev_eye=eye

	# A blackened basket wraps each existing torch. Keep the flames and
	# their light positions in the original scene. No additional material.
	for x in [-3.85,4.85]:
		for z in [-5.31,5.31]:
			var foot:=Vector3(x,0,z)
			drum(1.63,.18,.173,.206,WROUGHT,10,foot)
			drum(1.80,.24,.207,.335,BLACK,12,foot)
			for k in 10:
				var u:=ray(k*TAU/10.)
				var v:=ray((k+1)*TAU/10.)
				beam(foot+Y*1.95+u*.285,foot+Y*2.39+u*.366,.048,WROUGHT)
				beam(foot+Y*2.36+u*.366,foot+Y*2.36+v*.366,.054,BLACK)
				beam(foot+Y*2.11+u*.321,foot+Y*2.11+v*.321,.046,WROUGHT)

func _cask(water:bool):
	const STEEL=Color("4b4d5145")
	const DULL=Color("76726749")
	const BROWN=Color("3a353343")
	var enamel:=Color("36d9ffb3") if water else Color("ff963ab3")
	var paint:=Color("3541484c") if water else Color("4635284c")
	# Tapered staves, sunk head, iron hoops and brass clasps. The dark
	# internal wall seals the seams even when viewed from below.
	drum(0.,1.09,.395,.395,BLACK,18)
	var profile:=[Vector2(.407,.004),Vector2(.454,.259),Vector2(.478,.537),Vector2(.455,.84),Vector2(.405,1.108)]
	for i in 18:
		var c:Color=Color("61422e33").lightened(rng.randf_range(.0,.108))
		var a:=ray((i-.48)*TAU/18.)
		var b:=ray((i+.48)*TAU/18.)
		for j in 4:
			var lo:Vector2=profile[j]
			var hi:Vector2=profile[j+1]
			quad(a*lo.x+Y*lo.y,b*lo.x+Y*lo.y,b*hi.x+Y*hi.y,a*hi.x+Y*hi.y,c)
	# The two middle hoops carry an enamel inlay all the way round.
	for band:Vector2 in [Vector2(.061,.436),Vector2(.279,.472),Vector2(.55,.493),Vector2(.828,.471),Vector2(1.045,.435)]:
		var r:=band.y
		var h:=band.x
		drum(h-.039,.078,r,r,paint if h==.55 else STEEL,24)
		drum(h-.045,.015,r-.004,r+.004,BROWN,24)
		drum(h+.031,.015,r+.004,r-.004,DULL,24)

		for j in 8:
			var n:=ray(j*TAU/8.+.19)
			gem(n*r+Y*h,.022,.047,DULL)
	for j in 2:
		var n:=ray(j*PI)
		var mount:=n*.498+Y*.55
		var basis:=Basis(Y,j*PI)*Basis(Z,PI*.25)
		box(mount,Vector3(.205,.205,.054),BROWN,basis)
		box(mount+n*.033,Vector3(.163,.163,.035),paint,basis)
		gem(mount+n*.049,.038,.098,enamel)
	# Two hinged lifting rings, curving away from the shoulder.
	for side:float in [-1.,1.]:
		var anchor:=X*side*.48+Y*.836
		var loop:=PackedVector3Array()
		for j in 17:
			var a:=TAU*j/16.
			loop.append(anchor+Z*sin(a)*.109+(Y-X*side*.27)*(cos(a)-1.)*.109)
		_strand(loop,.019,BROWN,X)
		gem(anchor,.056,.115,DULL)
	drum(1.1,.022,.405,.399,Color("64483333"),24)
	drum(1.114,.025,.378,.369,BROWN,24)
	drum(1.139,.006,.34,.34,paint,24)
	drum(1.145,.007,.295,.295,enamel,24)
	drum(1.152,.006,.258,.258,BLACK,24)
	if water:
		var p:=Y*1.16
		drum(1.158,.011,.11,.109,enamel,16,-Z*.049)
		tri(p-X*.105-Z*.012,p+Z*.186,p+X*.105-Z*.012,enamel)
	else:
		for side:float in [-1.,1.]:box(Vector3(side*.074,1.166,0.),Vector3(.061,.015,.291),enamel)
	_peg(Vector3(.229,1.126,.254),.061,.047,DULL)

# A staggered stone course on the twelve faces of each eastern gate tower.
# Keep the relief close to the existing wall and below its first cornice.
func _tower(x:float,z:float,r:float):
	var center:=Vector3(x,0.,z)
	var span:=r*2.*sin(PI/12.)
	for j in 12:
		var basis:=Basis(Y,(j+.5)*TAU/12.)
		var n:=basis.z
		for row in 5:
			var count:=2 if row%2 else 1
			for k in count:
				var p:=center+n*(r*cos(PI/12.)+.012)+Y*(.298*(row+.5))+basis.x*span*((k+.5)/count-.5)
				var stone:Color=STONE.darkened(rng.randf_range(.0,.16)) if row>0 else SLATE
				_slab(p+n*.019,span/count-.009,.283,.077,.025,stone,basis*Basis(X,PI*.5))
		box(center+n*r*cos(PI/12.)+Y*1.53,Vector3(span+.015,.089,.133),STONE,basis)

func _fishtail33(p:Vector3,s:float):
	# A flared iron key across the grain, bound by one tarnished pin.
	for d:float in [-1.,1.]:
		var a:=p+d*Z*.102
		var b:=p+d*Z*.017
		var w:=X*d*.072
		var narrow:=X*d*.031
		quad(p-narrow,a-w,a+w,p+narrow,BLACK)
		quad(b-narrow,a-w+Y*.002,a+w+Y*.002,b+narrow,WROUGHT.lightened(.065 if s<0. else .031))
	_peg(p,.023,.008,Color("74543966"))

# A cast-iron drain at the threshold. Sunken black strip, bronze lips
# and short grates share the street draw. Nothing is added to navigation.
func _gate_drain33():
	var base:=Vector3(21.33,.012,0.)
	box(base,Vector3(.34,.008,4.5),BLACK.darkened(.72))
	for s:float in [-1.,1.]:
		var edge:=base+X*(.175*s)
		box(edge+Y*.007,Vector3(.056,.013,4.55),IRON)
		box(edge-X*(.02*s)+Y*.014,Vector3(.017,.006,4.55),BRONZE)
		for j in 9:
			_peg(edge+Z*((j-4)*.55)+Y*.014,.021,.008,BRASS)
	for j in 8:
		var middle:=base+Z*((j-3.5)*.55)
		for k in range(-2,3):
			var rib:=middle+Z*(.099*k)
			for s:float in [-1.,1.]:
				var end:=rib+X*(.157*s)-Z*.045
				beam(rib+Y*.013,end+Y*.009,.012,IRON.darkened(.04*absf(k)),.046)
		box(middle+Z*.249+Y*.009,Vector3(.31,.014,.028),BRONZE)

func _city():
	for p:Vector3 in [Vector3(15.95,0.,-4.41),Vector3(19.4,0.,-4.08)]:
		_trade_cask(p,1.)
		_trade_cask(p+Vector3(-.152,0.,.697),.74)
		_trade_cask(p+Vector3(.587,0.,.236),.92)
	# The circular bronze astrolabe and the gold road borders of the
	# original market stay visible. Start each stone run beyond that disk.
	for arm in 4:
		var basis:=Basis(Y,arm*PI*.5)
		var length:float=[17.81,24.,14.46,22.9][arm]
		for row in 8:
			var x:float=(row-3.5)*.568
			var start:=sqrt(5.84*5.84-x*x)
			var edge:=row in [0,7]
			var k:=0
			while start<length-.12:
				var w:=minf(length-start,(.53 if row%2 and k==0 else rng.randf_range(.87,1.24)))
				var p:=basis*Vector3(x,rng.randf_range(.001,.009),start+w*.5)
				var tint:=PAVE.darkened(rng.randf_range(.0,.181)) if not edge else SLATE.lightened(rng.randf_range(.015,.11))
				_slab(p,w-.014,.553,.031,.019,tint,basis*Basis(Y,PI*.5))
				if edge and k%3==0:
					_slab(p+Y*.012,.212,.212,.011,.013,BRONZE,basis*Basis(Y,PI*.25))
					_slab(p+Y*.017,.136,.136,.009,.008,TIN,basis*Basis(Y,PI*.25))
					_peg(p+Y*.017,.033,.012,BRASS)
				start+=w
				k+=1
	_gate_drain33()
	_tower(24.18,-4.74,2.04)
	_tower(24.18,4.21,1.61)
	# Alternating corner stones on the buildings facing the main street.
	for building:Vector3 in [Vector3(14.316,19.604,-5.353),Vector3(6.826,12.034,-5.018)]:
		for x:float in [building.x,building.y]:
			for i in 10:
				var p:=Vector3(x,.862+.32*i,building.z+.021)
				var w:=.418 if i%2 else .331
				_slab(p,w,.304,.115,.023,STONE.lightened(.035 if i%2 else .175),Basis(X,PI*.5))
		var width:=building.y-building.x
		# The arched entrance occupies the three central bays.
		for k in [0,1,5,6]:
			var p:=Vector3(building.x+width*(k+.5)/7.,.295,building.z+.022)
			_slab(p,width/7.-.016,.548,.091,.029,STONE.darkened(rng.randf_range(.0,.16)),Basis(X,PI*.5))

# The trade casks beside the smithy are baked into several immutable
# district meshes. Fit a coopered skin around the existing nine-sided hulls.
func _trade_cask(p:Vector3,s:float):
	var profile:=[Vector2(.319,.015),Vector2(.353,.136),Vector2(.399,.51),Vector2(.354,.853),Vector2(.303,.981)]
	for i in 15:
		var tint:=OAK.darkened(rng.randf_range(.0,.27))
		var a:=ray((i-.481)*TAU/15.)
		var b:=ray((i+.481)*TAU/15.)
		for j in 4:
			var lo:Vector2=profile[j]
			var hi:Vector2=profile[j+1]
			quad(p+(a*lo.x+Y*lo.y)*s,p+(b*lo.x+Y*lo.y)*s,p+(b*hi.x+Y*hi.y)*s,p+(a*hi.x+Y*hi.y)*s,tint)
	for ring:Vector2 in [Vector2(.105,.366),Vector2(.512,.409),Vector2(.884,.362)]:
		drum((ring.x-.037)*s,.074*s,ring.y*s,ring.y*s,IRON,16,p)
		drum((ring.x+.027)*s,.013*s,(ring.y+.004)*s,(ring.y+.004)*s,BRONZE,16,p)
		for i in 5:
			var pos:=p+(Y*ring.x+ray(i*TAU/5.+.16)*ring.y)*s
			var along:=ray(i*TAU/5.+.16)
			var w:=Y.cross(along)*.024*s
			var h:=Y*.023*s
			quad(pos-w,pos-h,pos+w,pos+h,BRASS)
	drum(.94*s,.056*s,.343*s,.334*s,BRONZE,16,p)
	drum(.993*s,.012*s,.299*s,.299*s,BEAM.lightened(.23),16,p)
	for i in [-1,0,1]:
		box(p+(X*.135*i+Y*1.005)*s,Vector3(.011,.009,.578-.077*absf(i))*s,BLACK)
	_peg(p+(X*.134+Z*.107+Y*1.009)*s,.051*s,.033*s,BRONZE)
