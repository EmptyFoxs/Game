extends RefCounted

# Templates are all in local metres. UV.x runs across the centre vein,
# UV.y runs from root to tip. The vertex colours encode a light gradient.
var v:=PackedVector3Array()
var n:=PackedVector3Array()
var c:=PackedColorArray()
var uv:=PackedVector2Array()
var idx:=PackedInt32Array()
var rng:=RandomNumberGenerator.new()

func _p(point:Vector3,normal:Vector3,col:Color,st:=Vector2.ZERO):
	v.append(point)
	n.append(normal.normalized())
	c.append(col)
	uv.append(st)

func _quad(a:int,b:int,d:int,e:int):
	idx.append(a)
	idx.append(b)
	idx.append(d)
	idx.append(a)
	idx.append(d)
	idx.append(e)

func _mesh()->ArrayMesh:
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v
	data[Mesh.ARRAY_NORMAL]=n
	data[Mesh.ARRAY_COLOR]=c
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_INDEX]=idx
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return result

func _dir(yaw:float)->Vector3:return Vector3(cos(yaw),0.,sin(yaw))
func _r(lo:float,hi:float)->float:return rng.randf_range(lo,hi)

# A swept, twisting ribbon. A blade curls over its tip but a leaf turns
# sideways. Wider segments in the middle are also useful for flower petals.
func _ribbon(root:Vector3,d:Vector3,h:float,reach:float,arch:float,width:float,lo:Color,hi:Color,kind:int,steps:int):
	var across:=d.cross(Vector3.UP)
	var twist:=_r(-.39,.39)
	for j in steps+1:
		var t:=float(j)/steps
		var a:=sin(PI*t)
		var centre:=root+Vector3.UP*(h*t+arch*a)+d*reach*(.21*t+.79*t*t)
		var radial:=maxf(.015,(1.-t)*.79+a*.41)
		if kind==1:radial=.056+.94*a
		elif kind==2:radial=.17+.88*sin(t*2.6)
		elif kind==3:radial=1.-.42*t
		var width_axis:Vector3=(across+d*twist*t+Vector3.UP*(twist*.32*a)).normalized()
		var col:=lo.lerp(hi,smoothstep(.0,.92,t))
		var norm:=Vector3.UP+d*(.13+.54*t)+across*.43*twist
		if kind==2:norm=Vector3.UP-d*.31
		for s in [-1.,1.]:
			_p(centre+width_axis*width*radial*s,norm+width_axis*.22*s,col,Vector2(s,t))
		var q:=v.size()-4
		if j>0:_quad(q,q+2,q+3,q+1)

func turf(coarse:bool)->ArrayMesh:
	rng.seed=4120
	for j in (7 if coarse else 14):
		var d:=_dir(j*2.39996+_r(-.32,.32))
		var root:=d*_r(.007,.208)-Vector3.UP*.046
		var h:=_r(.16,.37)
		var col:=Color.WHITE.darkened(_r(.0,.22))
		_ribbon(root,d,h,_r(.076,.228),_r(.026,.093),_r(.013,.033),col.darkened(.67),col,0,2 if coarse else 3)
	return _mesh()

func leaves()->ArrayMesh:
	rng.seed=870
	for i in 10:
		var d:=_dir(i*2.39996+_r(-.17,.13))
		var span:=_r(.32,.51)-.024*i
		var col:=Color.WHITE.darkened(_r(0.,.28))
		_ribbon(Vector3.DOWN*.029,d,.08+i*.041,span,.107,_r(.051,.099),col.darkened(.59),col,1,5)
	return _mesh()

func _centre(at:Vector3,size:float):
	var k:=v.size()
	_p(at+Vector3.UP*.022,Vector3.UP,Color("fff193"))
	for j in 7:
		var d:=_dir(j*TAU/6.)
		_p(at+d*size,Vector3.UP+d*.46,Color("efa522"))
		if j>0:
			idx.append(k)
			idx.append(k+j)
			idx.append(k+j+1)

func flowers()->ArrayMesh:
	rng.seed=90248
	for j in 3:
		var d:=_dir(j*2.39996)
		var root:=d*.081-Vector3.UP*.03
		var h:=_r(.32,.526)
		var lean:=_r(.08,.155)
		var tip:=root+Vector3.UP*h+d*lean
		var green:=Color("68832f")
		# Leaf joints lie on the same cubic as the stalk.
		_ribbon(root,d,h,lean,.018,.013,green.darkened(.55),green,3,4)
		for t in [.25,.55]:
			var side:=d.rotated(Vector3.UP,1.11 if t<.5 else -1.1)
			var joint:Vector3=root+Vector3.UP*(h*t+.018*sin(PI*t))+d*lean*(.21*t+.79*t*t)
			_ribbon(joint,side,.08,.144,.047,.042,green.darkened(.32),green.lightened(.1),1,3)
		var blossom:=_r(.076,.112)
		for k in 6:
			var axis:=_dir(k*TAU/6.+.37*j)
			var col:=Color.WHITE.darkened(_r(.0,.115))
			_ribbon(tip,axis,_r(.024,.069),blossom,.016,.034,col.darkened(.31),col,2,3)
		_centre(tip+Vector3.UP*.006,blossom*.32)
	return _mesh()

# A ring loft, biased by a few broad fractures rather than random jitter
# on every vertex. Continuous normals give the mineral relief a smooth base.
func _rock(p:Vector3,size:Vector3,sides:int,rows:int):
	var seed_angle:=_r(0.,TAU)
	var tilt:=_r(-.127,.17)
	var k:=v.size()
	for j in rows+1:
		var t:=float(j)/rows
		var a:=lerpf(-.88,PI*.497,t)
		var ring:=pow(maxf(.001,cos(a)),.72)
		var y:=sin(a)
		var shade:=smoothstep(-.63,.71,y)
		for i in sides:
			var theta:=i*TAU/sides+seed_angle
			var d:=_dir(theta)
			var chip:=sin(theta*3.+seed_angle)*.112+sin(theta*5.-a)*.039
			var radius:=ring*(1.+chip+.09*sin(2.*theta+a))
			var h:=y+tilt*d.x*ring+.063*sin(theta*2.)*ring
			var xz:=d*radius+Vector3.RIGHT*(tilt*y*.42)
			var normal:=(d*ring+Vector3.UP*y*1.16-Vector3.RIGHT*tilt)/size
			var color:=Color("635445").lerp(Color("fbf5eb"),shade)
			_p(p+(xz+Vector3.UP*h)*size,normal,color)
			if j>0:
				var prev:=k+(j-1)*sides
				var b:=prev+(i+1)%sides
				_quad(prev+i,b,b+sides,prev+i+sides)
	var peak:=v.size()
	_p(p+(Vector3.RIGHT*tilt*.42+Vector3.UP)*size,Vector3.UP,Color("fbf5eb"))
	for i in sides:
		idx.append(peak)
		idx.append(peak-sides+i)
		idx.append(peak-sides+(i+1)%sides)

func stones(large:bool)->ArrayMesh:
	rng.seed=612+int(large)
	if large:
		_rock(Vector3.ZERO,Vector3(.51,.388,.379),13,7)
		_rock(Vector3(-.431,0,.105),Vector3(.244,.226,.225),9,5)
		_rock(Vector3(.18,0,.339),Vector3(.277,.122,.161),8,4)
	else:
		for i in 5:
			var d:=_dir(i*2.41)
			var s:=_r(.062,.146)
			_rock(d*_r(.07,.399),Vector3(s,s*.58,s*.82),6,3)
	return _mesh()
