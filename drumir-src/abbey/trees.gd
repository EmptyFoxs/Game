extends Node3D

# Each stand of vegetation is baked once. One continuous gust field bends
# fine foliage. The 3D branches, roots, stone fragments and vines stay still.
const GROVE = preload("res://abbey/grove/grove.gdshader")
const DRIFT = preload("res://abbey/grove/current.gdshader")
const LEAVES = [Color("d67726"),Color("d29d32"),Color("ba5220"),Color("dda557"),Color("913923"),Color("c67632")]
const IVY = [Color("696635"), Color("6c7346"), Color("677152"), Color("59603a"), Color("99733c")]
const SLATE = [Color("74736a"),Color("73726b"),Color("575c5e"),Color("797264"),Color("918270")]
const UP := Vector3.UP
const STONE := Vector2(.5,0)
const WOOD := Vector2(1,0)
var rng := RandomNumberGenerator.new()
var oak_number:=0
var point := PackedVector3Array()
var normal := PackedVector3Array()
var tint := PackedColorArray()
var style := PackedVector2Array()
var bark_uv := PackedVector2Array()
var index := PackedInt32Array()
var material := ShaderMaterial.new()

func _ready() -> void:
	rng.seed = 2173
	var grain:=FastNoiseLite.new()
	grain.seed=138
	grain.frequency=.118
	grain.fractal_octaves=4
	var field:=NoiseTexture2D.new()
	field.width=128
	field.height=128
	field.seamless=true
	field.generate_mipmaps=true
	field.noise=grain
	material.shader=GROVE
	material.set_shader_parameter("variation",field)
	material.set_shader_parameter("bark_photo",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	material.set_shader_parameter("bark_n",preload("res://abbey/wild/bark_brown_01_nor_gl.webp"))
	_spruce(Vector3(-10.38,-.21,16.17),1.22,true)
	_finish("AncientFir")
	_oak(Vector3(-10.37,-.18,7.34),1.12,.35,.81)
	_oak(Vector3(-11.05,-.15,19.2),1.09,2.18,.67)
	_oak(Vector3(11.54,-.42,6.41),.68,4.91,.66)
	_border(9.04,6.56,20.13)
	_flowers(1)
	_finish("Heather",false)
	_oak(Vector3(-12.31,-.2,-9.16),1.05,5.66,.53)
	_oak(Vector3(-13.27,-.49,-18.15),1.23,1.68,.61)
	_oak(Vector3(9.67,-.22,-25.18),1.16,5.1,.53)
	_oak(Vector3(-6.75,-.1,-25.14),.74,5.9,.38)
	_border(11.07,-23.88,-6.56)
	_flowers(-1)
	_finish("DryGrasses",false)
	for side:int in [-1,1]:
		_bank(side)
		_finish("Reeds" if side<0 else "Shale")
		# At the back, only the green tiers and trunks are needed.
		for i in 12:
			var x:=_f(-18.5,-13.99) if i<7 else _f(-13.,11.)
			var z:=_f(6.45,21.) if side>0 else _f(-24.,-6.75)
			if i>=7:
				if side>0:x=_f(-18.,-12.)
				else:z=_f(-32.,-25.92)
			_spruce(Vector3(x,_f(.37,1.19),z),_f(.67,1.23),false)
		_finish("Hillside" if side<0 else "Treeline")
	# Low evergreen groups fill the near hillside without crossing the
	# inclined sight line between the camera and an actor at the boundary.
	for i in 15:
		var z:=_f(6.35,22.) if i<7 else _f(-24.4,-6.45)
		_spruce(Vector3(_f(15.55,18.64),.35,z),_f(.25,.42),false)
	for i in 9:
		_spruce(Vector3(_f(-11.,14.16),.19,_f(24.,26.21)),_f(.22,.37),false)
	_finish("OuterWood",false)
	_falling_leaves()

func _spruce(p:Vector3,s:float,ancient:bool)->void:
	var height:=10.87*s
	var bark:=Color("6d6051")
	var radius:=(.49 if ancient else .29)*s
	_limb(PackedVector3Array([p,p+UP*height*.18,p+UP*height*.53,p+UP*height*.82,p+UP*height]),radius,.029,16 if ancient else 7,bark)
	if ancient:
		for i in 10:
			var dir:=_rad(i*2.4)
			var bend:=dir.rotated(UP,_f(-.6,.6))
			_limb(PackedVector3Array([p+UP*1.42,p+dir*.51+UP*.52,p+dir*.89+UP*.26,p+dir*.93+bend*.56+UP*.16]),.231,.037,7,bark,true)
	var count:=74 if ancient else (37 if s>.45 else 18)
	var tiers:=[Color("2f4d3c"),Color("4b6340"),Color("596a42"),Color("71804b")]
	for i in count:
		var t:=i/float(count)
		var h:=lerpf(2.92 if ancient else 1.49,10.73,t)
		var r:=(1.-t*.91)*_f(1.64,2.88)*s
		var angle:=i*2.39996+_f(-.29,.29)
		var dir:=_rad(angle)
		var across:=dir.cross(UP)
		if ancient and dir.x>.40:r*=.53
		var a:=p+UP*h*s
		var b:=a+dir*r*.59-UP*r*.23
		var c:=a+dir*r-UP*r*_f(.05,.24)
		var base:=_pick(tiers).darkened(.11*(1.-t))
		if ancient:_limb(PackedVector3Array([a,b,c]),.073*(1.-t*.74),.009,4,bark)
		var n:=8 if ancient else (3 if s>.45 else 2)
		for j in n:
			var f:=j/float(n)
			var q:=a.lerp(b,f*2.) if f<.5 else b.lerp(c,f*2.-1.)
			var spread:=r*(1.-f*.62)*_f(.46,.72)
			for side:int in [-1,1]:
				var u:=(dir+across*side*_f(.68,1.92)).normalized()
				var v:=u.cross(UP)
				var l:=q+u*spread*.65-UP*spread*.26
				var k:=point.size()
				var tint:=base.lightened(.09*f)
				var flex:=Vector2(0.,.68)
				_v(q,UP,tint.darkened(.52))
				_v(l-v*spread*.21,(UP-v*.48).normalized(),tint.darkened(.13),flex*.45)
				_v(l+v*spread*.21,(UP+v*.48).normalized(),tint,flex*.45)
				_v(l+UP*spread*.13,UP,tint.lightened(.051),flex*.57)
				_v(l+u*spread*.45-UP*spread*.23,UP,tint.darkened(.18),flex)
				_face(k,k+1,k+3)
				_face(k,k+3,k+2)
				_face(k+1,k+4,k+3)
				_face(k+3,k+4,k+2)
				if ancient:
					for tooth in 2:
						var d:=l+u*spread*.08*tooth
						_leaf(d,(u+v*side*.64).normalized(),spread*_f(.23,.41),tint,.46,_f(-1.08,-.43))

func _flowers(side:int)->void:
	var w:=9. if side==1 else 11.
	for i in 62:
		var z:=_f(6.79,19.92 if side>0 else 23.87)*side
		var x:=_f(3.2,w+.72)*(1. if rng.randf()>.5 else -1.)
		if side>0 and x<0 and absf(z-12.)<1.4:continue
		var p:=Vector3(x,0.,z)
		var thickness:=smoothstep(3.14,w+.1,absf(x))
		for j in rng.randi_range(2,5):
			_tuft(p+_disk(.59),_f(.09,.42)*(.57+thickness),rng.randf()<(.24 if side>0 else .54))
		if thickness>.52 and rng.randf()<.41:_fern(p,_f(.62,1.23))
		if rng.randf()<.41 and side>0:
			var paint:=_pick([Color("d4bf90"),Color("dda342"),Color("967598")])
			for j in rng.randi_range(5,12):
				var a:=p+_disk(.61)
				var b:=a+UP*_f(.19,.42)+_disk(.09)
				_limb(PackedVector3Array([a,b]),.009,.006,3,Color("676e42"))
				for k in 4:_leaf(b,_rad(k*1.56),_f(.037,.076),paint,.32,_f(.12,.47))

func _f(lo:float,hi:float)->float:
	return rng.randf_range(lo,hi)

func _pick(palette:Array)->Color:
	return palette[rng.randi_range(0,palette.size()-1)]

func _rad(a:float)->Vector3:
	return Vector3(cos(a),0,sin(a))

func _disk(r:float)->Vector3:
	return _rad(_f(-PI,PI))*_f(.04,1.0)*r

func _v(p:Vector3,n:Vector3,c:Color,kind:=Vector2.ZERO,bark:=Vector2.ZERO)->void:
	point.append(p)
	normal.append(n)
	tint.append(c)
	style.append(kind)
	bark_uv.append(bark)

func _face(a:int,b:int,c:int)->void:
	index.append(a)
	index.append(b)
	index.append(c)

# Parallel transport of each cross-section keeps crooked branches continuous,
# including at the root flare. The uneven radii cast longitudinal bark shadows.
func _limb(path:PackedVector3Array,rad:float,tip:float,sides:int,shade:Color,root:=false)->void:
	var tangent:=Vector3.RIGHT
	var phase:=_f(0,TAU)
	var distance:=_f(0,1)
	var first:=point.size()
	for i in path.size():
		var at:=path[i]
		if i>0: distance+=at.distance_to(path[i-1])
		var ax:Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
		var t:=float(i)/(path.size()-1)
		var r:=lerpf(rad,tip,t)
		if i==0:r*=1.14
		if absf(ax.dot(tangent))>.99:tangent=Vector3.FORWARD if absf(ax.z)<.93 else UP
		tangent=tangent.slide(ax).normalized()
		var bitangent:=ax.cross(tangent)
		for k in sides:
			var q:=float(k)/sides
			var angle:=TAU*q
			var flute:=sin(angle*5.0+phase+.86*t)+sin(angle*2.0-phase+1.73*t)*.67
			var vec:=tangent*cos(angle)+bitangent*sin(angle)
			var n:=(vec+ax*.078).normalized()
			var rib:=flute*(.105 if sides>6 else .055)
			var light:=clampf(.83+.34*t+rib*.87+.15*n.y,.53,1.38)
			if root:light*=.76
			_v(at+vec*(r*(1+rib)),n,shade*light,WOOD,Vector2(q*rad*TAU,distance))
			if i>0:
				var a:=first+(i-1)*sides+k
				var b:=first+(i-1)*sides+(k+1)%sides
				_face(a,a+sides,b)
				_face(a+sides,b+sides,b)

func _oak(p:Vector3,s:float,bearing:float,foliage:float)->void:
	var lean:=_rad(bearing)
	var grey:=Color("5e5245").lerp(Color("857b6c"),rng.randf())
	var trunk:=PackedVector3Array([p])
	var at:=p
	for i in 8:
		at+=(lean*(.14+sin(i*1.65)*.2)+UP*_f(.35,.53)+_disk(.16))*s
		trunk.append(at)
	_branch(p,trunk,.47*s,.154*s,14,grey)
	# Broad crooked surface roots, each fraying into smaller strands.
	for i in 8:
		var d:=_rad(i*2.4+bearing)
		var f:=d.rotated(UP,_f(-1.19,1.19))
		var contact:=Vector3(p.x,0.056,p.z)+d*.68*s
		var end:=contact+f*_f(.51,1.21)*s
		if absf(end.x)>absf(p.x):end.y=-.74
		_limb(PackedVector3Array([_grow(p,trunk[2]),contact-d*.37*s+UP*.28*s,contact,contact.lerp(end,.57)+_disk(.21),end]),.188*s,.021*s,6,grey,true)
	# Forks leave the trunk at different heights. Emergent limbs fork again
	# into fine sprays, with a few surviving leaves only at the extremities.
	for i in 9:
		var angle:=bearing+i*2.39996
		var reach:=_rad(angle)
		var start:=trunk[3+floori(i*.65)]
		var dy:=.20+i*.11
		var bend:=_f(-1.18,1.18)
		var scale_factor:=_f(.88,1.35)*s
		var body:=PackedVector3Array([start])
		at=start
		for k in 5:
			var arm:=reach.rotated(UP,bend*sin(k*1.16))
			at+=(arm*_f(.31,.62)+UP*(dy*.51+_f(-.25,.35)))*scale_factor
			body.append(at)
		var thick:=_f(.112,.179)*s
		_branch(p,body,thick,.022*s,7,grey)
		for k in range(2,6):
			var twig_dir:=reach.rotated(UP,(1. if k%2 else -1.)*_f(.23,1.8))
			var fork:=PackedVector3Array([body[k]])
			var slope:=_f(-.14,.83)
			at=body[k]
			for j in 3:
				at+=(twig_dir*_f(.25,.49)+UP*(slope*.39+_f(-.12,.22))+_disk(.24))*scale_factor
				fork.append(at)
			var silver:=grey.lerp(Color("aca390"),_f(.25,.54))
			_branch(p,fork,.043*s,.007*s,4,silver)
			for j in 3:
				var a:=fork[j+1]
				var d:=twig_dir.rotated(UP,_f(-1.77,1.77))
				d.y=_f(-.28,1.13)
				var b:=a+d*scale_factor*_f(.24,.56)
				var c:=b+(d*.24+_disk(.19)+UP*.14)*s
				_branch(p,PackedVector3Array([a,b,c]),.019*s,.003*s,3,silver)
				if rng.randf()<foliage:
					for n in 6:
						var center:=a.lerp(c,rng.randf())+_disk(.107)*s
						_leaf(_grow(p,center),_rad(_f(0,TAU)),_f(.135,.273)*s,_pick(LEAVES),.86,_f(-.79,.42))

	oak_number+=1
	_finish("Oak"+str(oak_number))

# Limbs facing the path grow toward the light above the wall. Ease their
# centre lines upwards as they approach the gameplay camera's sight line.
func _branch(foot:Vector3,path:PackedVector3Array,rad:float,tip:float,sides:int,shade:Color)->void:
	var bent:=PackedVector3Array()
	for v in path:
		bent.append(_grow(foot,v))
	_limb(bent,rad,tip,sides,shade)

func _grow(foot:Vector3,v:Vector3)->Vector3:
	var above:=maxf(v.y-2.,0.)
	var rise:float
	var tilt:Vector3
	if foot.z< -23.:
		rise=v.z + 24.4 - .76*above
		tilt=Vector3(0,.67,-.86)
	elif foot.x<0:
		var wall:=9.61 if foot.z>0 else 11.6
		rise=v.x + wall - .55*above
		tilt=Vector3(-.82,.65,0)
	else:
		rise=10.29-v.x
		tilt=Vector3(.75,.2,-.52)
	if rise<=0.:return v
	return v+tilt*rise*rise/(rise+.46)

# Folded leaf with a lit midrib, bent tip and irregular silhouette.
func _leaf(p:Vector3,d:Vector3,h:float,col:Color,motion:float,lift:float)->void:
	var across:=d.cross(UP).normalized()
	var axis:=(d+UP*lift).normalized()
	var up:=across.cross(axis)
	var k:=point.size()
	var w:=h*_f(.24,.41)
	var t:=p+axis*(.43*h)
	var flex:=Vector2(0,motion)
	_v(p,up,col.darkened(.41))
	_v(t-across*w,(up-across*.34).normalized(),col.darkened(.2),flex*.5)
	_v(t+across*w,(up+across*.34).normalized(),col,flex*.5)
	_v(t+up*h*.095,up,col.lightened(.05),flex*.5)
	_v(p+axis*h-up*.12*h,up,col,flex)
	_face(k,k+1,k+3)
	_face(k,k+3,k+2)
	_face(k+1,k+4,k+3)
	_face(k+3,k+4,k+2)

# Slender bent blades and the seed heads of the taller grasses.
func _tuft(p:Vector3,s:float,dry:bool)->void:
	var basal:=Color("292d1b") if not dry else Color("554332")
	var tone:=_pick(IVY) if not dry else Color("a48a5f")
	for i in rng.randi_range(8,14):
		var u:=_rad(_f(-PI,PI))
		var a:=p+_disk(.16)*s
		var side:=u.cross(UP)*_f(.016,.038)*s
		var length:=s*_f(.36,1.09)
		var b:=a+(UP*.56+u*.23)*length
		var c:=b+(UP*_f(-.28,.49)+u*_f(.18,.56))*length
		var n:=(UP-u*.47).normalized()
		var k:=point.size()
		var tip:=tone.lightened(_f(0,.18))
		_v(a-side,n,basal)
		_v(a+side,n,basal)
		_v(b-side*.62,n,tone,Vector2(0,.29*s))
		_v(b+side*.62,n,tone,Vector2(0,.29*s))
		_v(c,n,tip,Vector2(0,.83*s))
		_face(k,k+2,k+1)
		_face(k+2,k+3,k+1)
		_face(k+2,k+4,k+3)
	if dry and s>.47:
		var stem:=p+(UP+_disk(.34))*s*1.2
		_limb(PackedVector3Array([p,stem]),.011,.005,3,Color("98825e"))
		for i in 4:_leaf(stem-UP*i*.032,_rad(i*2.4),.078,Color("b29a72"),.33,1.65)

func _fern(p:Vector3,s:float)->void:
	var angle:=_f(0,TAU)
	for i in 5:
		var arm:=_rad(angle+i*2.4)
		var across:=arm.cross(UP)
		var span:=_f(.47,.94)*s
		var stem:=PackedVector3Array([p])
		for k in 6:
			var t:=(k+1.)/6.
			var q:=p+(arm*t+UP*(1.93*t-1.56*t*t))*span
			stem.append(q)
			for side in [-1,1]:
				var a:=point.size()
				var width:=.15*span*(1.0-.76*t*t)
				var shade:=Color("36412b").lerp(Color("96a055"),t)
				var flex:=Vector2(0,.16*t)
				_v(q,UP,shade.darkened(.25),flex)
				_v(q+arm*.104*span,UP,shade,flex)
				_v(q+(across*side+arm)*width+UP*.037,UP,shade.lightened(.067),flex)
				if side>0:_face(a,a+1,a+2)
				else:_face(a,a+2,a+1)
		_limb(stem,.013*s,.004*s,3,Color("62632d"))

# Broken blocks, river scree and fallen flakes of paving share a skewed
# outline. The cap is bevelled, with lichen catching light on its upper rim.
func _stone(p:Vector3,r:float,h:float,coarse:bool)->void:
	var count:=8 if coarse else 5
	var axis:=_rad(_f(0,TAU))
	var side:=axis.cross(UP)
	var broad:=_f(.45,.87)
	var base:=_pick(SLATE)*_f(.71,1.07)
	var shift:=_disk(.28*r)
	var slope:=_f(-.21,.21)
	var first:=point.size()
	for i in count:
		var a:=TAU*(i+_f(-.167,.167))/count
		var d:=axis*cos(a)+side*(sin(a)*broad)
		var n:=(axis*cos(a)+side*(sin(a)/broad)).normalized()
		var offset:=d*r*_f(.82,1.18)
		var top:=h*(1.0+cos(a)*slope+_f(-.12,.11))
		_v(p+offset-UP*.16*h,n,base.darkened(.54),STONE)
		_v(p+offset*_f(.88,1.04)+UP*(top*.66)+shift*.6,(n+UP*.14).normalized(),base.darkened(.18),STONE)
		_v(p+offset*_f(.63,.89)+UP*top+shift,(n*.48+UP).normalized(),base,STONE)
	_v(p+UP*h*1.1+shift,UP,base.lightened(.026),STONE)
	for i in count:
		var a:=first+i*3
		var b:=first+((i+1)%count)*3
		_face(a,b,a+1)
		_face(b,b+1,a+1)
		_face(a+1,b+1,a+2)
		_face(b+1,b+2,a+2)
		_face(a+2,b+2,first+count*3)

func _litter(p:Vector3,radius:float,number:int)->void:
	var col:=_pick(LEAVES)
	for i in number:
		var at:=p+_disk(radius)
		at.y+=_f(-.009,.009)
		_leaf(at,_rad(_f(0,TAU)),_f(.074,.189),col.lerp(_pick(LEAVES),rng.randf())*_f(.61,1.02),0.,_f(-.08,.16))

func _border(width:float,z0:float,z1:float)->void:
	for edge in 4:
		var along:=Vector3.BACK if edge<2 else Vector3.RIGHT
		var inward:Vector3=[Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD][edge]
		var corner:=Vector3(width if edge==1 else -width,0.,z1 if edge==3 else z0)
		var length:=z1-z0 if edge<2 else width*2
		for i in int(length*1.11):
			var a:=corner+along*((i+rng.randf())/int(length*1.11))*length
			if edge>=2 and absf(a.x)<3.84:continue
			if rng.randf()<.83:
				var h:=_f(.32,.85)
				for j in rng.randi_range(2,4):
					_tuft(a+inward*_f(.05,.43)+_disk(.29),h*_f(.51,1.1),rng.randf()<.58)
				if rng.randf()<.22:_fern(a+inward*.28,h*1.24)
			if rng.randf()<.72:
				_litter(a+inward*_f(.12,1.4)+UP*.023,_f(.32,1.2),rng.randi_range(7,22))
			for j in rng.randi_range(1,4):
				var dx:=_f(.08,1.08)
				var r:=_f(.043,.21)/(1+dx)
				_stone(a+inward*dx+_disk(.29),r,r*_f(.23,.75),false)
		_finish(("SouthWall" if z0>0 else "NorthWall")+str(edge))
	for i in 24:
		var p:=Vector3(_f(-width,width),.02,_f(z0,z1))
		_litter(p,_f(.32,.77),rng.randi_range(3,9))

func _ivy(p:Vector3,along:Vector3,facing:Vector3,drop:float,span:float)->void:
	for i in rng.randi_range(3,6):
		var a:=p+along*_f(-.43,.43)*span
		var length:=drop*_f(.36,1.02)
		var points:=PackedVector3Array([a])
		var ca:=_pick(IVY)
		var count:=maxi(4,roundi(length/.102))
		for j in count:
			var t:=(j+1.)/count
			var b:=a+along*(sin(t*6.1+i*4.36)*.11)+facing*(.075*sin(t*2.8)+.05)-UP*(t*length)
			points.append(b)
			var d:Vector3=facing+along*(1 if j%2 else -1)*_f(.5,2.47)
			_leaf(b,d.normalized(),_f(.129,.248)*(1.-.34*t),ca.lerp(_pick(IVY),.56),.17,-_f(.11,1.))
		_limb(points,.012,.003,3,Color("524432"))

func _bank(side:int)->void:
	for sign_z:int in [-1,1]:
		for i in 11:
			var x:=side*(4.41+i*.66)
			if rng.randf()<.72:
				var root:=Vector3(x,.014,sign_z*6.12)
				_ivy(root,Vector3.RIGHT,Vector3.FORWARD*sign_z,_f(.79,1.7),1.12)
				for k in 4:
					_tuft(Vector3(x,-2.27,sign_z*3.79)+_disk(.38),_f(.73,1.42),true)

func _finish(label:String,cast_shadow:=true)->void:
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=point
	arrays[Mesh.ARRAY_NORMAL]=normal
	arrays[Mesh.ARRAY_COLOR]=tint
	arrays[Mesh.ARRAY_TEX_UV]=style
	arrays[Mesh.ARRAY_TEX_UV2]=bark_uv
	arrays[Mesh.ARRAY_INDEX]=index
	var geometry:=ArrayMesh.new()
	geometry.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var batch:=MeshInstance3D.new()
	batch.name=label
	# Flat litter is just above the stones. Shadows here only cause acne.
	if not cast_shadow:batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	batch.extra_cull_margin=.1
	batch.mesh=geometry
	batch.material_override=material
	add_child(batch)
	point=PackedVector3Array()
	normal=PackedVector3Array()
	tint=PackedColorArray()
	style=PackedVector2Array()
	bark_uv=PackedVector2Array()
	index=PackedInt32Array()

func _falling_leaves()->void:
	var mesh:=ArrayMesh.new()
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array([
		Vector3(-.092,0,0),Vector3(-.018,0,.052),Vector3(.029,.012,.036),
		Vector3(.091,.029,0),Vector3(.029,.015,-.036),Vector3(-.018,0,-.055),
		Vector3(-.018,.021,0)
	])
	arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,6,1,2,6,2,3,6,3,4,6,4,5,6,5,0,6])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var leaf:=ShaderMaterial.new()
	leaf.shader=DRIFT
	mesh.surface_set_material(0,leaf)
	var flying:=MultiMesh.new()
	flying.transform_format=MultiMesh.TRANSFORM_3D
	flying.use_colors=true
	flying.mesh=mesh
	flying.instance_count=113
	# The vertex shader animates all instances, including the ones on the
	# river, using the same TIME as the water. Bound their complete paths.
	flying.custom_aabb=AABB(Vector3(-15,-3,-25),Vector3(30,10,47))
	for i in flying.instance_count:
		flying.set_instance_transform(i,Transform3D.IDENTITY)
		flying.set_instance_color(i,_pick(LEAVES))
	var scatter:=MultiMeshInstance3D.new()
	scatter.name="Current"
	scatter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scatter.multimesh=flying
	add_child(scatter)
