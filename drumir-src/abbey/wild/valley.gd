extends "res://abbey/trees.gd"

# Build in a handful of cullable batches. Keep all vertical detail outside
# the collision contours, including the sides of the crossing.
const Path34=preload("res://bank34/trail.gd")
const GROUND=preload("res://abbey/wild/ground.gdshader")
const SCREE=preload("res://abbey/wild/scree.gdshader")
const PLANK=preload("res://abbey/wild/plank.gdshader")
const MEADOW=preload("res://abbey/wild/aerial_grass_rock_diff.webp")
const BARK=preload("res://abbey/wild/bark_brown_01_diff.webp")
const BARK_N=preload("res://abbey/wild/bark_brown_01_nor_gl.webp")
const OAK=Color("79624d")
const DARK=Color("463931")
const IRON=Color("424544")
const ROPE=Color("ab9264")
const ASH=Color("b8a07a")
const BRASS=Color("d2954d")
const DX=Vector3.RIGHT
const DZ=Vector3.BACK

func _ready()->void:
	pass

func build(field:Texture2D,hearths:Array)->void:
	name="GnollHill"
	rng.seed=86512
	material.shader=GROUND
	material.set_shader_parameter("meadow",MEADOW)
	material.set_shader_parameter("meadow_n",preload("res://abbey/wild/aerial_grass_rock_nor_gl.webp"))
	material.set_shader_parameter("path",preload("res://abbey/wild/grass_path_3_diff.webp"))
	material.set_shader_parameter("path_n",preload("res://abbey/wild/grass_path_3_nor_gl.webp"))
	material.set_shader_parameter("leaves",preload("res://abbey/wild/forest_floor_diff.webp"))
	material.set_shader_parameter("leaves_n",preload("res://abbey/wild/forest_floor_nor_gl.webp"))
	material.set_shader_parameter("patch",field)
	_land(1)
	_land(-1)
	material=ShaderMaterial.new()
	material.shader=PLANK
	material.set_shader_parameter("board",preload("res://abbey/wild/weathered_planks_diff.webp"))
	material.set_shader_parameter("board_n",preload("res://abbey/wild/weathered_planks_nor_gl.webp"))
	_deck()
	material=ShaderMaterial.new()
	material.shader=SCREE
	material.set_shader_parameter("cliff",preload("res://abbey/stone/mossy_rock_diff.webp"))
	material.set_shader_parameter("cliff_n",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	material.set_shader_parameter("moss",MEADOW)
	for sign_z in [1,-1]:
		_ridge(sign_z)
	_rocks(Vector3(-10.58,-.2,12),-DZ,DX,1.03)
	_finish("HermitageCrag")
	_rocks(Vector3(1.2,-.24,-26.39),DX,DZ,1.73)
	_finish("DenCrag")
	material=ShaderMaterial.new()
	material.shader=GROVE
	material.set_shader_parameter("variation",field)
	material.set_shader_parameter("bark_photo",BARK)
	material.set_shader_parameter("bark_n",BARK_N)
	_tunnel(Vector3(-10.15,-.15,12),-DZ,DX,1.03)
	_homestead()
	_finish("Hermitage")
	_tunnel(Vector3(1.2,-.13,-25.13),DX,DZ,1.73)
	_fort()
	_finish("GnollCamp")
	_crossing()
	_finish("Footbridge")
	for p:Vector2 in hearths:
		_torch(Vector3(p.x,0,p.y))
	_finish("Torches")

static func height_at(p:Vector2)->float:
	var side:=1 if p.y>=0. else -1
	var q:=absf(p.y)
	var x:=p.x
	var w:=9.12 if side>0 else 11.13
	var d:=20.1 if side>0 else 24.1
	var dist:=maxf(absf(x)-w,q-d)
	var h:=-.012
	if q<6.25:
		var line:=4.66+.26*sin(x*1.71)+.29*sin(x*.64+side)+.13*sin(x*4.5)
		h-=3.2*smoothstep(6.25,line-.73,q)
	elif dist>0.:
		var slow:=.35+.25*sin(x*.83+q)+.23*cos(q*.65)
		h+=minf(dist,10.)*(.17+slow)*smoothstep(0.,1.,dist)
		if x>0 or (side>0 and q>d):h*=.26
		if side>0 and x<0.:
			h*=smoothstep(2.02,3.75,absf(q-12.))
		elif side<0 and q>d:
			h*=smoothstep(3.39,5.29,absf(x-1.2))
	return h

func _land(side:int)->void:
	var w:=9.12 if side>0 else 11.13
	var d:=20.1 if side>0 else 24.1
	# Flat walkable terraces blend into an undulating lip and riverbed.
	var cols:=85
	var rows:=50 if side>0 else 62
	for j in rows:
		for i in cols:
			var x:=float(i-42)*.5
			# Coarse outer strip covers the diagonal corners at maximum zoom.
			if i==0:x=-47.
			if i==cols-1:x=47.
			var r:=float(j)
			var q:=r*.5+1.25
			if j==rows-1:q=48.
			var dist:=maxf(absf(x)-w,q-d)
			var h:=height_at(Vector2(x,side*q))
			var z:=side*q
			var trail:=absf(x+sin((z-6.)*.46)*1.14)
			if side>0:
				trail=minf(trail,Vector2(maxf(x,0),z-12.-sin((x+9.)*.34)*1.04).length()*.88)
			elif z< -15.:
				trail=minf(trail,Vector2(x-1.2,(z+19)*.81).length()*.51)
			var edge:=smoothstep(-3.,.44,dist)
			if side>0:
				edge+=smoothstep(-8.85,-10.47,x)*(1.-smoothstep(1.35,2.61,absf(q-12.)))
			else:
				edge+=smoothstep(23.89,25.04,q)*(1.-smoothstep(2.43,3.67,absf(x-1.2)))
			# UV keeps the original Retro mask. UV2 follows the walk to both gates.
			var walk:=Path34.distance_m(Vector2(x,z))
			_v(Vector3(x,h,z),UP,Color.WHITE,Vector2(trail,edge),Vector2(walk,0.))
			var k:=point.size()-1
			if j>0 and i>0:
				if side>0:
					_face(k-cols-1,k-cols,k)
					_face(k-cols-1,k,k-1)
				else:
					_face(k-cols-1,k,k-cols)
					_face(k-cols-1,k-1,k)
	_finish("Meadow" if side>0 else "HuntingGrounds",false)

func _deck()->void:
	# Horizontal boards have their own bevel and knots. No shared seams.
	for k in 46:
		var depth:=12.72/46.
		var z:=(k-22.5)*depth
		var y:=_f(-.008,.0)
		var half:=depth*.484
		var left:=_f(-3.83,-3.59)
		var right:=_f(3.59,3.83)
		var start:=floorf(_f(0.,9.))
		var tint:=Color("eac8a5")*_f(.74,1.17)
		var v:=rng.randf()
		var first:=point.size()
		for i in 4:
			var dz:float=[-half,-half*.91,half*.91,half][i]
			var dy:float=[-.026,0.,0.,-.026][i]
			var n:Vector3=[(UP-DZ).normalized(),UP,UP,(UP+DZ).normalized()][i]
			var uvx:float=(start+.5+dz/half*.47)/9.
			_v(Vector3(left,y+dy,z+dz),n,tint,Vector2(uvx,v))
			_v(Vector3(right,y+dy,z+dz),n,tint,Vector2(uvx,v+2.65))
			if i>0:
				var a:=first+i*2
				_face(a-2,a-1,a)
				_face(a-1,a+1,a)
		for side:int in [-1,1]:
			var x:=left if side<0 else right
			var a:=point.size()
			_v(Vector3(x,y-.026,z-half),DX*side,tint,Vector2(0,v))
			_v(Vector3(x,y-.026,z+half),DX*side,tint,Vector2(.1,v))
			_v(Vector3(x,y-.22,z+half),DX*side,tint,Vector2(.1,v+.07))
			_v(Vector3(x,y-.22,z-half),DX*side,tint,Vector2(0,v+.07))
			_face(a,a+1,a+2)
			_face(a,a+2,a+3)
	_finish("BridgeBoards")

func _ridge(side:int)->void:
	var w:=9.86 if side>0 else 11.84
	for sign_x:int in [-1,1]:
		for i in (29 if side>0 else 37):
			var z:float=side*(6.65+.48*i)
			if side>0 and sign_x<0 and absf(z-12.)<2.05:continue
			var r:=_f(.3,.91)
			var p:=Vector3(sign_x*(w+r*.56+.04),-.21,z)
			_stone(p,r,r*_f(.77,1.85),true)
			for j in 2:
				var q:=p+_disk(.54)
				q.y=-.03
				q.x=sign_x*_f(w-.61,w+.07)
				_stone(q,_f(.1,.39),_f(.11,.37),false)
			if sign_x<0 and (not side>0 or absf(z-12.)>3.14):
				_stone(p-DX*2.47,_f(1.04,2.23),_f(1.75,4.04),true)
		for i in 25:
			var x:float=sign_x*(3.78+.51*i)
			var p:=Vector3(x,-2.76,side*_f(4.35,5.43))
			_stone(p,_f(.64,1.25),_f(1.23,2.48),true)
			for j in 2:
				_stone(p+_disk(.58)-DZ*side*.92,_f(.15,.7),_f(.21,1.08),false)
		for i in 17:
			var x:float=sign_x*(3.71+.35*i)
			_stone(Vector3(x,-.41,side*_f(5.22,5.37)),_f(.29,.51),_f(.49,.81),true)
		for i in 30:
			var x:float=sign_x*(i+_f(.1,.7))*.36
			if side<0 and absf(x-1.2)<4.01:continue
			var z:=20.68 if side>0 else -25.62
			var r:=_f(.34,.84) if side>0 else _f(.81,1.63)
			_stone(Vector3(x,-.22,z),r,r*_f(.69,1.54),true)
			if side<0:_stone(Vector3(x,-.5,z-2.6),2.19,_f(2.8,5.61),true)
	# Looser outer scree breaks up the edge beyond the flat combat terraces.
	for k in 37:
		var z:float=side*_f(6.6,20.75 if side>0 else 25.)
		var x:=w+_f(.89,4.67)
		var r:=_f(.53,1.23)
		_stone(Vector3(x,-.04,z),r,r*_f(.8,1.87),true)
		if side>0:
			var p:=Vector3(_f(-12.,13.),-.16,_f(21.55,25.4))
			_stone(p,r,r*_f(.7,1.67),true)
	_finish("GladeBanks" if side>0 else "HillBanks")

func _rocks(p:Vector3,right:Vector3,out:Vector3,s:float)->void:
	# Overlapping masses, incomplete at the base to leave a cave mouth.
	for side:int in [-1,1]:
		for i in 3:
			var q:=p+right*side*(2.33+i*1.17)*s
			_stone(q,_f(1.03,1.31)*s,_f(2.13,3.43)*s,true)
			_stone(q-out*s*1.37,1.58*s,_f(3.69,4.92)*s,true)
			_stone(q+out*s*.56,.62*s,_f(.8,1.24)*s,true)
		_stone(p+right*side*1.74*s,.68*s,2.63*s,true)
	for i in 7:
		var x:=(i-3)*.56
		var y:=2.44-.19*x*x
		_stone(p+(right*x+UP*y)*s,.94*s,_f(1.3,2.42)*s,true)
		_stone(p+(right*x+UP*y-out*1.64)*s,1.48*s,_f(2.24,3.08)*s,true)
	_stone(p-out*3.65*s,2.29*s,4.28*s,true)

func _tunnel(p:Vector3,right:Vector3,out:Vector3,s:float)->void:
	var arch:=[Vector2(-1.49,0),Vector2(-1.47,1.52),Vector2(-1.19,2.04),Vector2(-.5,2.55),Vector2(.41,2.43),Vector2(1.23,2.01),Vector2(1.48,.91),Vector2(1.52,0)]
	var base:=point.size()
	for i in 3:
		for r:Vector2 in arch:
			var shade:Color=[Color("48382e"),Color("140e0d"),Color("030206")][i]
			var q:=p+((right*r.x+UP*r.y)*(1.-i*.09)+out*(.24-i*.76))*s
			_v(q,out,shade,Vector2(.18,0))
	var n:=arch.size()
	for i in 2:
		for j in n:
			var a:=base+i*n+j
			var b:=base+i*n+(j+1)%n
			_face(a,b,a+n)
			_face(b,b+n,a+n)
	for j in range(1,n-1):
		_face(base+2*n,base+2*n+j,base+2*n+j+1)
	for k in 9:
		var a:=p+(UP*2.48+out*.25+right*(k-4)*.51)*s
		_ivy(a,right,out,_f(.42,1.38)*s,.85*s)

func _log(a:Vector3,b:Vector3,r:float,c:Color,tip:float=-1.)->void:
	var t:=r if tip<0. else tip
	_limb(PackedVector3Array([a,b]),r,t,8,c)
	var d:=(b-a).normalized()
	var side:=DX if absf(d.dot(DX))<.96 else DZ
	side=side.slide(d).normalized()
	var other:=d.cross(side)
	var first:=point.size()
	for i in 8:
		var angle:=i*TAU/8
		var u:=side*cos(angle)+other*sin(angle)
		_v(b+u*t,d,c.lightened(.13))
	for i in range(1,7):
		_face(first,first+i,first+i+1)

func _wrap(p:Vector3,r:float,h:float,c:Color)->void:
	_log(p-UP*h*.5,p+UP*h*.5,r,c)

func _cord(a:Vector3,b:Vector3,sag:float,r:float)->void:
	var line:=PackedVector3Array()
	for i in 9:
		var t:=i/8.
		line.append(a.lerp(b,t)-UP*(4.*t*(1.-t)*sag))
	_limb(line,r,r,5,ROPE)

func _torch(p:Vector3)->void:
	_log(p-UP*2.65,p+UP*1.79,.175,DARK,.111)
	_wrap(p+UP*1.67,.15,.18,BRASS)
	_log(p+UP*1.73,p+UP*2.04,.108,IRON,.29)
	_wrap(p+UP*2.02,.325,.068,BRASS)
	for i in 7:
		var u:=_rad(i*TAU/7)
		_log(p+UP*1.79+u*.13,p+UP*2.23+u*.34,.031,IRON,.015)

func _crossing()->void:
	for side:int in [-1,1]:
		var x:float=side*3.64
		_log(Vector3(x,-.271,-6.49),Vector3(x,-.271,6.49),.23,DARK)
		var last:Vector3
		for j in 7:
			var p:=Vector3(x,0,-5.61+1.87*j)
			_log(p-UP*2.69,p+UP*.91,.131,OAK)
			_wrap(p+UP*.22,.148,.094,IRON)
			for k in 3:_wrap(p+UP*(.66+.045*k),.155,.044,ROPE)
			if j>0:
				_cord(last+UP*.74,p+UP*.74,.18,.041)
				_cord(last+UP*.39,p+UP*.39,.12,.025)
				_log(last-UP*.51,p-UP*1.56,.11,DARK)
			last=p
		for i in 33:
			var p:=Vector3(side*_f(2.43,3.17),.016,_f(-6.12,6.12))
			_litter(p,.42,rng.randi_range(2,6))
		for i in 46:
			_wrap(Vector3(side*2.89,.0,(i-22.5)*12.72/46.),.042,.019,IRON)

func _homestead()->void:
	# Rough-split timber lintel, antler charms and a dry stack of kindling.
	for side:int in [-1,1]:
		var p:=Vector3(-9.68,0,12+side*1.26)
		_log(p,p+UP*2.33,.11,OAK)
		_log(p+UP*1.43,p+UP*2.13-DZ*side*.64,.074,OAK)
		_wrap(p+UP*1.85,.14,.14,ROPE)
	_log(Vector3(-9.66,2.09,10.24),Vector3(-9.66,2.12,13.76),.135,DARK)
	_cord(Vector3(-9.51,2.04,10.66),Vector3(-9.51,2.04,13.34),.11,.021)
	for i in 9:
		var z:=11.+.25*i
		var p:=Vector3(-9.5,1.99-.06*sin(i*.41),z)
		var q:=p-UP*_f(.05,.36)
		_log(p,q,.009,DARK)
		_log(q,q-UP*.12,.043,BRASS if i%2 else ASH,.008)
	for k in 4:
		for i in (5-k):
			var a:=Vector3(-9.37,.084+k*.132,14.2+.162*i+k*.081)
			_log(a-DX*.69,a+DX*_f(.02,.16),.08,OAK)

func _fort()->void:
	for i in 2:
		var across:=DZ if i==0 else DX
		var inside:=DX if i==0 else DZ
		var start:=Vector3(-12.,0,-24.) if i==0 else Vector3(-10.,0,-24.89)
		for j in (43 if i==0 else 57):
			var p:=start+across*j*.381+inside*_f(-.11,.07)
			if i==1 and absf(p.x-1.2)<3.24:continue
			var r:=_f(.154,.224)
			var q:=p+UP*_f(1.39,2.97)+_disk(.18)
			_log(p-UP*.18,q,r,OAK*_f(.69,1.09),r*.92)
			_log(q,q+UP*_f(.26,.73),r*.91,ASH,.014)
			if j%6==0:_wrap(q-UP*.24,r*1.12,.141,IRON)
	for i in 2:
		var p:=Vector3(-11.77,.71+i*.6,-23.87)
		_log(p,p+DZ*16.18,.106,DARK)
	for side:int in [-1,1]:
		var p:=Vector3(1.2+side*2.41,0,-24.48)
		_log(p,p+UP*4.58,.249,OAK,.168)
		_log(p+UP*4.58,p+UP*5.35,.171,ASH,.012)
		for i in 5:_wrap(p+UP*(3.41+i*.083),.23,.08,ROPE)
		_log(p+UP*2.42,p+UP*3.47-DX*side*.95,.11,DARK)
		_banner(p+UP*3.56+DX*side*1.19+DZ*.08)
	_log(Vector3(-3.14,3.65,-24.18),Vector3(5.64,3.72,-24.18),.219,DARK)
	var crest:=Vector3(1.2,3.67,-23.99)
	for side:int in [-1,1]:
		var a:=crest+DX*side*.18
		_limb(PackedVector3Array([a,a+DX*side*.37+UP*.22,a+DX*side*.59+UP*.75,a+DX*side*.53+UP*1.26]),.17,.01,8,ASH)
		_log(a+UP*.25,a-UP*.47-DX*side*.14,.177,ASH,.078)
		_log(a+DZ*.16,a+DZ*.22,.075,Color("271914"))

func _banner(p:Vector3)->void:
	var first:=point.size()
	for i in 12:
		var x:=(i-5.5)*.117
		var bottom:=2.42-absf(x)+_f(-.23,.29)
		for k in 6:
			var t:=k*.2
			var y:=bottom*t
			var color:=Color("a33722")*(.7+.21*sin(x*20.)+.11*t)
			if k==1:color=Color("ca8b4a")
			_v(p+DX*x-UP*y+DZ*(.14+sin(x*13.+t*1.7)*.095),DZ,color,Vector2(0.,2.24*t))
			if i>0 and k>0:
				var a:=first+i*6+k
				_face(a-7,a-1,a)
				_face(a-7,a,a-6)
