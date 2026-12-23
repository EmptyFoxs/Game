extends "res://actors/insignia.gd"

# Millimetres in joint space, just like the original goldwork. All the new
# pieces share the existing live palette and one skinned surface.
const SECTIONS = 36

func cut(skin_in:Skin, kind:String) -> ArrayMesh:
	skin = skin_in
	_use("chest")
	for side:float in S:
		_shoulderguard(kind, side)
	_brooch(kind)
	for socket in ["lowerarm.l", "lowerarm.r"]:
		_use(socket)
		_cuff(kind)
	var mesh := _bake()
	mesh.surface_set_name(0, "CourtMantle")
	return mesh

func _point(p:Vector3, n:Vector3, material:int, tone:float, color:=Color.WHITE):
	pos.append(bind * (p * .001))
	normal.append((bind.basis * n).normalized())
	colors.append(color.srgb_to_linear())
	finish.append(Vector2(material, tone))
	bones.append_array(PackedInt32Array([joint, 0, 0, 0]))
	weights.append_array(PackedFloat32Array([1., 0., 0., 0.]))

# One indexed strip between the last two rows of a surface. Reversing winding
# on the reflected shoulder keeps the double-sided shader's lighting correct.
func _join(width:int, flipped:=false, closed:=false):
	var start := pos.size() - 2 * width
	for i in range(width if closed else width - 1):
		var a := start + i
		var b := start + (i + 1) % width
		var c := b + width
		var d := a + width
		if flipped:
			index.append_array(PackedInt32Array([a,b,c,a,c,d]))
		else:
			index.append_array(PackedInt32Array([a,c,b,a,d,c]))

# Round piping, with a continuous frame along the garment edge.
func _welt(path:PackedVector3Array, axis:Vector3, radius:float, material:=GOLD, loop:=false):
	const SIDES = 8
	var last := path.size()-1
	for i in range(path.size() + int(loop)):
		var k := i % path.size()
		var prev := k-1 if loop else maxi(k-1,0)
		var next := (k+1)%path.size() if loop else mini(k+1,last)
		var t := path[prev].direction_to(path[next])
		var a := axis.slide(t).normalized()
		var b := t.cross(a)
		for j in SIDES:
			var u := TAU*j/SIDES
			var n := a*cos(u) + b*sin(u)
			_point(path[k]+n*radius,n,material,1.)
		if i > 0:
			_join(SIDES,false,true)

# Fluted fabric for the mage, a rolled leather capelet for the duelist,
# and a convex polished steel shell for the knight. The inner lip sits
# below the four removable plates from the armourer's shoulder socket.
func _shell(kind:String, side:float, a:float, v:float) -> Vector3:
	var mage := kind == "mage"
	var leather := kind == "duelist"
	var front := sin(a)
	var top := cos(a)
	var span := 253. if mage else (229. if leather else 261.)
	var x := 157. + span*v - 21.*front*front*v
	var fold := cos(8.*a) if mage else cos(4.*a)
	var relief := fold*(9. if mage else 3.)*sin(PI*v)
	var arch := sin(PI*v)
	var height := 155. + arch*26. - 73.*v*v + relief
	var depth := (204. if mage else 174.) + 26.*arch - 42.*v*v + relief
	var drop := (89. if mage else 67.)*v*v
	var y := 76. + height*top - drop
	if mage:
		y -= (1.-top)*v*9.
		x += 8.*v*fold
	return Vector3(side*x, y, front*depth)

func _shoulderguard(kind:String, side:float):
	var material := STEEL if kind=="hero" else (CLOTH if kind=="mage" else SOFT)
	const ROWS = 18
	var tip := PackedVector3Array()
	var piping := PackedVector3Array()
	for row in range(ROWS+1):
		var v := row/float(ROWS)
		var edge := PackedVector3Array()
		# A darker inset channel just inside the gold roll.
		var tone := .54 if row >= ROWS-2 else .86 + .21*sin(v*PI)
		for i in range(SECTIONS+1):
			var a := lerpf(-2.26,2.14,i/float(SECTIONS))
			var p := _shell(kind,side,a,v)
			var u := _shell(kind,side,a+.002,v) - _shell(kind,side,a-.002,v)
			var w := _shell(kind,side,a,v+.002) - _shell(kind,side,a,v-.002)
			var n := u.cross(w).normalized()*side
			# The new shoulder slot carries seam coordinates in the tint channels.
			var uv_tint:=Color(float(i)/SECTIONS,v,.5).linear_to_srgb()
			_point(p,n,7 if material==CLOTH else (8 if material==STEEL else 9),tone,uv_tint)
			edge.append(p)
		tip.append(edge[-1])
		if row > 0:
			_join(SECTIONS+1, side<0.)
		if row == ROWS-2:
			piping = edge
		if row == ROWS:
			_welt(edge,X,8.)
	_welt(piping,X,3.5)
	_welt(tip,Z,6.)
	for a:float in [-1.44,1.44]:
		var p := _shell(kind,side,a,.55)
		var sign_z := signf(a)
		_bezel(p + Z*sign_z*2.,27.,39.,15.,sign_z,ENAMEL if kind=="hero" else GEM)
		for tilt:float in S:
			var q := _shell(kind,side,a+tilt*.42,.82)
			_curve(p+Z*sign_z*5.,p.lerp(q,.5)+Z*sign_z*18.+Y*15.,q,4.,2.)

func _brooch(kind:String):
	# Surround the original hinged diamond without hiding its cut stone.
	var centre := Vector3(0,12,230)
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	for i in 48:
		var a := i*TAU/48.
		var radial := Vector3(57.*cos(a),72.*sin(a),0.)
		outer.append(centre+radial)
		inner.append(centre+radial*.83+Z*3.)
		if i%6==3:
			var p := centre+radial
			var q := centre+radial*1.23
			_rod(p,q,6.,1.,GOLD)
	_welt(outer,Z,5.,GOLD,true)
	_welt(inner,Z,7.,ENAMEL if kind=="mage" else STEEL,true)
	_bezel(centre-Y*91.,14.,23.,10.)

func _cuff(kind:String):
	const N = 28
	for j in 5:
		var v := j/4.
		var r := 82.-v*4.+sin(v*PI)*4.
		for i in N:
			var a := i*TAU/N
			var n := X*cos(a)+Z*sin(a)
			var p := n*r + Y*lerpf(136.,198.,v)
			_point(p,n,ENAMEL if kind=="mage" else STEEL,.79+.12*cos(7.*a))
		if j>0:
			_join(N,true,true)
	for j in 2:
		var path := PackedVector3Array()
		for i in N:
			var a := i*TAU/N
			path.append((X*cos(a)+Z*sin(a))*(84.-j*3.)+Y*(136.+j*62.))
		_welt(path,Y,6.,GOLD,true)
