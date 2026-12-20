extends RefCounted

# A model is compiled to one indexed surface. UV.x selects a finish in
# city/district.gdshader, so walls, metalwork, lamps and fabric share a draw.
const STONE=0
const WOOD=1
const METAL=2
const TILE=3
const LIGHT=4
const GLASS=5
const CLOTH=6
const WATER=8
const STONE_GREY=Color("858084")
const IVORY=Color("ecdfbf")
const SOOT=Color("302c36")
const BRASS=Color("dda856")
const BRONZE=Color("895332")
const OAK=Color("a96e46")
const BEAM=Color("654535")
const IRON=Color("435360")
const FIRE=Color("ff9938")
const DARK=Color("10202e")
const WATER_BLUE=Color("289aaa")
const PINE=Color("386953")
const SNOW=Color("e5f3fd")
const ROSE=Color("a83238")
const S=[-1.,1.]

var _vert:=PackedVector3Array()
var _norm:=PackedVector3Array()
var _tint:=PackedColorArray()
var _uv:=PackedVector2Array()
var _idx:=PackedInt32Array()
var frame:=Transform3D.IDENTITY
var rng:=RandomNumberGenerator.new()

func finish()->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=_vert
	a[Mesh.ARRAY_NORMAL]=_norm
	a[Mesh.ARRAY_COLOR]=_tint
	a[Mesh.ARRAY_TEX_UV]=_uv
	a[Mesh.ARRAY_INDEX]=_idx
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return m

func start(p:Vector3,yaw:=0.,scale:=1.0)->Transform3D:
	var previous:=frame
	frame=frame*Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),p)
	return previous

func vary(c:Color,lo:=.88,hi:=1.09)->Color:
	var b:=rng.randf_range(lo,hi)
	return Color(c.r*b,c.g*b,c.b*b)

func face(points:PackedVector3Array,c:Color,m:int):
	var n:Vector3=frame.basis*((points[1]-points[0]).cross(points[2]-points[0]))
	if n.length_squared()<.00000000001:return
	n=n.normalized()
	var k:=_vert.size()
	var uv:=Vector2(float(m),0.)
	for q in points:
		_vert.push_back(frame*q)
		_norm.push_back(n)
		_tint.push_back(c)
		_uv.push_back(uv)
	_idx.push_back(k)
	_idx.push_back(k+2)
	_idx.push_back(k+1)
	if points.size()==4:
		_idx.push_back(k)
		_idx.push_back(k+3)
		_idx.push_back(k+2)

func box(x:float,y:float,z:float,w:float,h:float,d:float,c:Color,m:=STONE):
	var u:=x-w*.5
	var v:=x+w*.5
	var a:=y-h*.5
	var b:=y+h*.5
	var j:=z-d*.5
	var k:=z+d*.5
	face([Vector3(u,a,k),Vector3(v,a,k),Vector3(v,b,k),Vector3(u,b,k)],c,m)
	face([Vector3(v,a,j),Vector3(u,a,j),Vector3(u,b,j),Vector3(v,b,j)],c,m)
	face([Vector3(u,a,j),Vector3(u,a,k),Vector3(u,b,k),Vector3(u,b,j)],c,m)
	face([Vector3(v,a,k),Vector3(v,a,j),Vector3(v,b,j),Vector3(v,b,k)],c,m)
	face([Vector3(u,b,k),Vector3(v,b,k),Vector3(v,b,j),Vector3(u,b,j)],c,m)

func rod(p:Vector3,q:Vector3,r:float,c:Color,m:=WOOD,sides:=4,tip:=-1.):
	var b:=(q-p).normalized()
	var u:=b.cross(Vector3.RIGHT if absf(b.y)>.96 else Vector3.UP).normalized()
	var v:=b.cross(u)
	if tip<0.:tip=r
	var start_point:=Vector3.ZERO
	var end_point:=Vector3.ZERO
	for i in sides+1:
		var a:=TAU*float(i)/sides+PI*.25
		var offset:=u*cos(a)+v*sin(a)
		var lower:=p+offset*r
		var upper:=q+offset*tip
		if i:
			if tip==0.:face([start_point,lower,upper],c,m)
			else:face([start_point,lower,upper,end_point],c,m)
		start_point=lower
		end_point=upper

func polar(x:float,y:float,z:float,r:float,a:float)->Vector3:
	return Vector3(x+r*sin(a),y,z+r*cos(a))

func ring(x:float,z:float,y:float,r:float,top:float,extent:float,c:Color,m:=STONE,n:=10,turn:=0.):
	var p:=polar(x,y,z,r,turn)
	var q:=polar(x,top,z,extent,turn)
	for i in n:
		var a:=TAU*float(i+1)/n+turn
		var l:=polar(x,y,z,r,a)
		var h:=polar(x,top,z,extent,a)
		if extent==0.:face([p,l,h],c,m)
		else:face([p,l,h,q],c,m)
		p=l
		q=h

func band(x:float,z:float,y:float,r:float,h:float,c:Color,m:=STONE,n:=10):
	ring(x,z,y,r,y+h,r,c,m,n)
	ring(x,z,y+h,r,y+h,0.,c,m,n)

func jewel(x:float,y:float,z:float,r:float,c:Color,m:=METAL):
	ring(x,z,y-r*.94,r*.12,y,r,c,m,6)
	ring(x,z,y,r,y+r*.79,0,c,m,6)

func trim(x:float,y:float,z:float,w:float,h:float,c:Color):
	var p:=Vector3(x,y+h*.47,z)
	var q:=Vector3(x,y-h*.47,z)
	for s in S:
		var t:=Vector3(x+s*w*.5,y,z)
		rod(q,t,.023,c,METAL)
		rod(t,p,.023,c,METAL)
	jewel(x,y,z,.055,FIRE,LIGHT)

func flag(x:float,y:float,z:float,width:float,h:float,c:Color):
	rod(Vector3(x-width*.68,y,z),Vector3(x+width*.68,y,z),.052,BRASS,METAL)
	var q:=Vector3.ZERO
	var p:=Vector3.ZERO
	for i in 7:
		var f:=i/6.-.5
		var e:=Vector3(x+width*f,y-h+.58*absf(f),z+.065*sin(i*1.6))
		var b:=Vector3(e.x,y,z)
		if i:
			face([p,e,b,q],vary(c),CLOTH)
			rod(p,e,.018,BRASS,METAL)
		p=e
		q=b
	trim(x,y-h*.4,z+.08,width*.57,h*.51,BRASS)

func barrel(x:float,z:float,y:=.0,s:=1.):
	var old:=start(Vector3(x,y,z),0.,s)
	ring(0,0,0,.33,.41,.38,OAK,WOOD)
	ring(0,0,.41,.38,.84,.33,OAK,WOOD)
	ring(0,0,.84,.33,.84,0.,BEAM,WOOD)
	for v in [.04,.21,.6,.77]:ring(0,0,v,.348+.034*sin(v*3.7),v+.054,.348+.034*sin(v*3.7),IRON,METAL)
	frame=old

func lantern(x:float,z:float,y:=0.,s:=1.):
	var old:=start(Vector3(x,y,z),0.,s)
	band(0,0,0,.19,.21,IRON,METAL,6)
	rod(Vector3.ZERO,Vector3(0,1.34,0),.087,BRONZE,METAL,6,.057)
	band(0,0,1.27,.216,.12,BRASS,METAL,6)
	band(0,0,1.39,.161,.37,Color("ffe1a0"),LIGHT,6)
	ring(0,0,1.76,.25,1.99,.042,IRON,METAL,6)
	for i in 3:
		var p:=polar(0,1.37,0,.168,i*TAU/3)
		rod(p,p+Vector3.UP*.43,.022,BRASS,METAL)
	jewel(0,2.01,0,.064,BRASS)
	frame=old
