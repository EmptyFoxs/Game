extends RefCounted

# Detail geometry is specified in millimetres in each socket's local frame.
# Bake the inverse bind once into the vertices and reuse a single weighted
# surface per class and race. The weapon and shield remain fully stowable.
const FINISH=preload("res://actors/insignia.gdshader")
const GOLD=0
const STEEL=1
const CLOTH=2
const GEM=3
const SOFT=4
const ENAMEL=5
const METAL=6
const BONE=Color("f5d69e")
const SILVER=Color("ede8d9")
const BRONZE=Color("d17938")
const INK=Color("182338")
const LEATHER=Color("6b3727")
const COAL=Color("311c20")
const COPPER=Color("ae572b")
const S=[-1.,1.]
const Z=Vector3.BACK
const X=Vector3.RIGHT
const Y=Vector3.UP
static var cache:Dictionary={}
var skin:Skin
var joint:=0
var bind:=Transform3D.IDENTITY
var pos:=PackedVector3Array()
var normal:=PackedVector3Array()
var colors:=PackedColorArray()
var finish:=PackedVector2Array()
var bones:=PackedInt32Array()
var weights:=PackedFloat32Array()
var index:=PackedInt32Array()

static func design(source:MeshInstance3D,kind:String,race:int)->ArrayMesh:
	var key:=kind+str(race)
	if not cache.has(key):
		var atelier:=preload("res://actors/insignia.gd").new()
		atelier.skin=source.skin
		atelier._make(kind,race)
		cache[key]=atelier._bake()
	return cache[key]

func _use(joint_name:String):
	for i in skin.get_bind_count():
		if skin.get_bind_name(i)==joint_name:
			joint=i
			bind=skin.get_bind_pose(i).affine_inverse()
			return
	push_error("Missing armour joint "+joint_name)

func _bake()->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pos
	a[Mesh.ARRAY_NORMAL]=normal
	a[Mesh.ARRAY_COLOR]=colors
	a[Mesh.ARRAY_TEX_UV]=finish
	a[Mesh.ARRAY_INDEX]=index
	a[Mesh.ARRAY_BONES]=bones
	a[Mesh.ARRAY_WEIGHTS]=weights
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_name(0,"Regalia")
	return mesh

func _face(p:PackedVector3Array,m:int,shade:=1.,color:=Color.WHITE):
	var n:=((p[1]-p[0]).cross(p[2]-p[0])).normalized()
	if n.is_zero_approx():return
	n=(bind.basis*n).normalized()
	var offset:=pos.size()
	for q in p:
		pos.append(bind*(q*.001))
		normal.append(n)
		colors.append(color.srgb_to_linear())
		finish.append(Vector2(m,shade))
		bones.append(joint)
		bones.append(0)
		bones.append(0)
		bones.append(0)
		weights.append(1.)
		weights.append(0.)
		weights.append(0.)
		weights.append(0.)
	index.append(offset)
	index.append(offset+2)
	index.append(offset+1)
	if p.size()==4:
		index.append(offset)
		index.append(offset+3)
		index.append(offset+2)

func _rod(a:Vector3,b:Vector3,r:float,t:float,m:=GOLD,shade:=1.,color:=Color.WHITE,sides:=5):
	var axis:=a.direction_to(b)
	var u:=axis.cross(X if absf(axis.x)<.88 else Y).normalized()
	var v:=axis.cross(u)
	var last:=u
	for i in range(1,sides+1):
		var angle:=TAU*i/sides
		var next:=u*cos(angle)+v*sin(angle)
		if t==0.:
			_face([a+last*r,a+next*r,b],m,shade,color)
		else:
			_face([a+last*r,a+next*r,b+next*t,b+last*t],m,shade,color)
		last=next

func _curve(a:Vector3,b:Vector3,c:Vector3,r:float,t:float,m:=GOLD,color:=Color.WHITE,count:=6):
	var old:=a
	var radius:=r
	for j in range(1,count+1):
		var u:=j/float(count)
		var p:=a.lerp(b,u).lerp(b.lerp(c,u),u)
		var w:=lerpf(r,t,u)
		_rod(old,p,radius,w,m,1.,color,4)
		old=p
		radius=w

func _bezel(p:Vector3,width:float,height:float,depth:float,side:=1.,m:=GEM):
	var tip:=p+Z*depth*side
	var bezel:=p+Z*depth*.29*side
	var axes:=[X*width,Y*height,-X*width,-Y*height]
	for i in 4:
		var a:Vector3=axes[i]
		var b:Vector3=axes[(i+1)%4]
		_face([p+a,p+b,bezel+b*.68,bezel+a*.68],GOLD,1.27 if i<2 else .79)
		_face([bezel+a*.68,bezel+b*.68,tip],m,1.34 if i<2 else .68)

func _ring(p:Vector3,r:float,w:float,m:=GOLD,n:=14):
	var prev:=X
	for i in range(1,n+1):
		var a:=TAU*i/n
		var q:=X*cos(a)+Y*sin(a)
		_face([p+prev*r,p+q*r,p+q*(r+w),p+prev*(r+w)],m,1.12 if i<n*.5 else .85)
		prev=q

# A folded steel vane with a second facet, a raised rib and a bevel.
func _vane(a:Vector3,b:Vector3,w:Vector3,normal_dir:Vector3,m:=STEEL):
	var start:=a.lerp(b,.28)
	var point:=a.lerp(b,.465)+normal_dir*w.length()*.57
	var left:=start-w
	var right:=start+w
	_face([a,left,point],m,.62)
	_face([left,b,point],m,.79)
	_face([b,right,point],m,1.22)
	_face([right,a,point],m,1.01)
	_face([left,b,point.lerp(left,.76)],GOLD)
	_rod(a,point,4.5,3.5)
	_rod(point,b,3.5,0.)

func _make(kind:String,race:int):
	if kind not in ["hero","mage","duelist"]:
		_humanoid(kind)
		return
	_use("chest")
	_gorget(kind)
	_use("head")
	if race==1:_elven(kind)
	elif race==2:_braids(kind)
	else:_circlet(kind)
	match kind:
		"hero":
			_use("handslot.l")
			_shield()
			_use("weapon")
			_crossguard()
		"mage":
			_use("weapon")
			_staff()
		"duelist":
			_feather()
			_use("weapon")
			_basket()
	_use("hips")
	_belt(kind)
	_use("mantle")
	_clasp(kind)
	for side in [".l",".r"]:
		_use("lowerleg"+side)
		_bezel(Vector3(0,7,-140),44.,59.,16.,-1.,ENAMEL)
		_rod(Vector3(0,58,-129),Vector3(0,295,-101),8.,2.)
		_use("lowerarm"+side)
		for j in 2:
			_rod(Vector3(0,128+j*63,0),Vector3(0,143+j*63,0),84.-j*3.,84.-j*3.,GOLD,1.,Color.WHITE,10)

func _gorget(kind:String):
	# Short harness chains stop at the lapel, clear of the player's beard.
	for s:float in S:
		var root:=Vector3(s*147,116,182)
		var point:=Vector3(s*42,22,236)
		var mid:=Vector3(s*116,25,217)
		_curve(root,mid,point,6.,4.)
		_curve(root-Y*12,mid-Y*28,point-Y*15,3.,3.)
		_bezel(root,34.,42.,17.)
		if kind=="hero":
			_knight_lames(s)
		elif kind=="mage":
			# Stepped fan behind the cowl, distinct from a knight's pauldrons.
			for i in 3:
				var base:=Vector3((125+47*i)*s,120-i*12,-100)
				var vane:=Vector3((238+73*i)*s,361-58*i,-171)
				_vane(base,vane,Vector3(44,-s*13,0),Z,ENAMEL if i<2 else STEEL)
				_bezel(vane-Y*14,16.,24.,13.,-1.)
				_bezel(vane-Y*14,16.,24.,13.)
			_curve(Vector3(159*s,151,157),Vector3(269*s,241,63),Vector3(367*s,118,-61),13.,6.)
		else:
			var front:=Vector3(s*253,144,150)
			for j in 6:
				var p:=front+Vector3(18*j*s,-5*j,-6*j)
				_rod(p,p+Vector3(s*(13+j*2),-71+j*2,9),8.,4.,GOLD if j%2 else CLOTH)
			_curve(Vector3(182*s,176,81),Vector3(307*s,237,89),Vector3(385*s,107,89),11.,7.)
	_bezel(Vector3(0,12,237),48.,63.,28.)

func _knight_lames(s:float):
	# Three overlapping lames curl over the shoulders.
	for i in 3:
		var a:=Vector3(s*(169+27*i),136-i*24,159)
		var b:=Vector3(s*(362+42*i),295-i*62,20-i*36)
		_vane(a,b,Vector3(-s*13,42,0),Z,STEEL if i!=1 else ENAMEL)
		_rod(a,b,7.,2.)
	_curve(Vector3(189*s,168,-82),Vector3(304*s,257,-44),Vector3(s*422,143,66),11.,4.)

func _shield():
	# The kite is held sideways in the left socket. Its long axis is X.
	var centre:=Vector3(44,0,267)
	_ring(centre,82.,9.,GOLD,20)
	_ring(centre,69.,9.,ENAMEL,20)
	for i in 12:
		var a:=i*TAU/12.
		var reach:=X*cos(a)+Y*sin(a)
		var side:=Y*cos(a)-X*sin(a)
		var base:=centre+reach*70.
		var tip:=centre+reach*(152 if i%3==0 else 119)-Z*11.
		_face([base-side*19,tip,base+Z*18],GOLD,.63)
		_face([base+Z*18,tip,base+side*19],GOLD,1.14)
	_bezel(centre+Z*18,83.,49.,35.)

func _crossguard():
	for s:float in S:
		var p:=Vector3(s*183,151,0)
		_curve(Y*136,Vector3(s*95,93,0),p,14.,8.)
		_vane(Vector3(s*64,111,0),Vector3(s*231,211,0),Y*23,Z,ENAMEL)
		_bezel(p,18.,22.,15.)
	for s:float in S:_bezel(Vector3(0,127,s*33),41.,66.,26.,s)

func _staff():
	# Four gold tines surround the crystal without moving its casting point.
	for j in 4:
		var a:=j*PI*.5+.4
		var side:=Vector3(cos(a),0,sin(a))
		var toe:=Y*789+side*33
		var flare:=Y*1020+side*204
		var end:=Y*1212+side*146
		_curve(toe,flare+side*74,end,17.,3.,GOLD)
		_rod(end-Y*30,end,12.,25.,GEM)
		_rod(end,end+Y*61,25.,0.,GEM)
	for k in 3:
		var p:=Y*(639+k*51)
		_rod(p,p+Y*18,52.+6.*k,48.+6.*k,GOLD,1.,Color.WHITE,9)
	for s:float in S:
		_bezel(Vector3(0,784,63*s),61.,83.,24.,s)

func _basket():
	for j in 4:
		var a:=TAU*j/4.
		var side:=Vector3(cos(a),0,sin(a))
		_curve(-Y*128,side*172+Y*19,Y*138+side*57,9.,6.)
		_rod(Y*138+side*57,Y*179+side*91,13.,0.,GOLD)
	for s:float in S:_bezel(Vector3(0,138,39*s),32.,53.,19.,s)

func _feather():
	for s:float in S:
		var base:=Vector3(141,213,-63)
		var edge:=Vector3(282.+s*38,428.+s*39,-187)
		var tip:=Vector3(319.+s*65,341.+s*33,-316)
		_curve(base,edge+Y*94,tip,9.,2.,GOLD)
		for i in 10:
			var t:=float(i)*.091
			var stem:=base.lerp(edge+Y*94,t).lerp((edge+Y*94).lerp(tip,t),t)
			var barb:=(edge+Y*94-base).lerp(tip-edge-Y*94,t).normalized()
			var cross_dir:=barb.cross(Z).normalized()
			var w:=18.+sin(t*PI)*23.
			for side:float in S:
				var p:=stem+barb*54+side*cross_dir*w
				_face([stem,p,stem+barb*68],CLOTH if s>0. else GOLD,.674+.058*i)
	_bezel(Vector3(147,208,74),28.,41.,17.)

func _elven(kind:String):
	for s:float in S:
		var a:=Vector3(s*107,125,47)
		if kind=="duelist":a=Vector3(s*113,94,23)
		var b:=Vector3(s*203,202,-128)
		if kind=="hero":b+=Y*75
		var c:=Vector3(s*172,99,-79)
		_vane(a,b,Y*29,Z,STEEL)
		_curve(a,c,b,7.,0.,METAL,SILVER)
		_bezel(a+Z*15,17.,28.,16.)
		_rod(a-Y*9,a-Y*81,4.,2.,GOLD)
		_bezel(a-Y*92,12.,23.,11.)
		if kind=="mage":
			_curve(Vector3(128*s,176,77),Vector3(128*s,363,-89),Vector3(0,309,-158),8.,5.)
	if kind=="mage":
		_bezel(Vector3(0,224,179),31.,46.,12.)
		for s:float in S:_curve(Vector3(0,211,172),Vector3(72*s,196,153),Vector3(131*s,149,82),6.,5.)

func _braids(kind:String):
	# Plaited beard falls over the gorget. Its two tails have alternating
	# bright and dark strands and taper into hammered rings.
	for s:float in S:
		var chin:=Vector3(54*s,21,153 if kind=="hero" else 133)
		var end:=Vector3(76*s,-205,251)
		_curve(chin,Vector3(s*127,-89,231),end,34.,19.,SOFT,COAL)
		for k in 2:
			var last:=chin
			for i in range(1,12):
				var t:=float(i)/11.
				var mid:=Vector3(s*133,-81,247)
				var a:=i*1.62+PI*k
				var p:=chin.lerp(mid,t).lerp(mid.lerp(end,t),t)+Vector3(12*cos(a),0,12*sin(a)+13)
				_rod(last,p,13.,11.,SOFT,1.,COPPER if k else LEATHER)
				last=p
		for j in 2:
			var p:=end+Vector3(7*s,19-j*24,7)
			_rod(p,p-Y*21,31.,27.,GOLD,1.,Color.WHITE,8)
		_rod(end-Y*21,end-Y*79,22.,0.,SOFT,1.,COPPER,6)
		if kind!="hero":
			_curve(Vector3(0,40,151),Vector3(68*s,72,201),chin-Y*26,18.,13.,SOFT,COPPER)
		else:_bezel(Vector3(136*s,69,63),18.,45.,15.)

func _circlet(kind:String):
	if kind=="duelist":
		_bezel(Vector3(21,212,192),35.,29.,17.)
		return
	var front:=Vector3(0,218,172)
	for s:float in S:
		var a:=front+X*(s*21)
		var b:=Vector3(127*s,175,73)
		_curve(a,Vector3(76*s,193,156),b,7.,4.)
		_curve(a,Vector3(115*s,289,92),Vector3(132*s,173,-93),7.,4.)
		if kind=="hero":
			_vane(b,Vector3(188*s,308,-127),Y*19,X*s,ENAMEL)
			_bezel(Vector3(42*s,136,165),19.,6.,9.)
	_bezel(front,28.,42.,15.)

func _belt(kind:String):
	# A letter case, alchemist's travelling flask or a bundle of throwing
	# knives. The buckle stays centred as the hips counter-rotate.
	_bezel(Vector3(0,155,188),34.,32.,18.,1.,ENAMEL)
	if kind=="mage":
		for j in 2:
			var p:=Vector3(163+j*58,82-j*16,164-j*18)
			_rod(p+Y*63,p,13.,31.,GOLD)
			_rod(p,p-Y*48,31.,26.,GEM,1.,Color.WHITE,7)
			_rod(p-Y*48,p-Y*64,26.,13.,GOLD)
			_rod(p-Y*64,p-Y*69,13.,0.,GOLD)
			_rod(p+Y*36,p+Y*72,17.,16.,SOFT,1.,LEATHER)
	elif kind=="duelist":
		for j in 3:
			var p:=Vector3(177+j*33,94-j*9,171-j*33)
			_rod(p,p+X*53+Y*82,12.,9.,SOFT,1.,LEATHER)
			_rod(p+Y*68+X*43,p+Y*88+X*57,15.,18.)
			_rod(p-X*47-Y*114,p,7.,18.,STEEL)
			_rod(p-X*12+Y*19,p+X*17-Y*21,8.,8.)
	else:
		var p:=Vector3(-179,129,172)
		_curve(p,Vector3(-231,-17,178),Vector3(-186,-78,134),7.,4.,SOFT,LEATHER)
		_ring(p-Y*48,28.,7.)
		_bezel(p-Y*56+Z*7,19.,25.,13.)

func _clasp(kind:String):
	var centre:=Vector3(0,-104,-145)
	# Gold rain guard and clasp across the back of the mantle.
	for s:float in S:
		var left:=Vector3(s*219,10,-57)
		_curve(left,Vector3(s*166,-88,-154),centre,9.,7.)
		_curve(left,Vector3(s*163,-144,-157),centre-Y*36,6.,4.)
		for j in 3:
			var p:=Vector3((69+j*43)*s,-104+17*j,-138)
			if kind=="hero":_vane(p,p+Vector3(s*29,-103+j*16,-85),X*21,-Z,STEEL)
			elif kind=="mage":_bezel(p-Y*14,13.,29.,13.,-1.)
			else:_rod(p+Y*59,p+Vector3(74*s,-31,-33),8.,3.)
	_bezel(centre-Z*12,51.,72.,24.,-1.)

func _humanoid(kind:String):
	_use("chest")
	if kind=="hermit":
		for s:float in S:
			_curve(Vector3(271*s,139,199),Vector3(214*s,-97,287),Vector3(0,-174,281),7.,6.)
		_bezel(Vector3(0,-177,278),51.,73.,29.)
		_ring(Vector3(0,-173,284),69.,6.)
		for i in 8:
			var a:=TAU*i/8.
			var dir:=X*cos(a)+Y*sin(a)
			_rod(Vector3(0,-173,284)+dir*78.,Vector3(0,-173,284)+dir*109.,7.,0.)
		return
	var flag:=kind=="boss"
	var reach:=1.17 if flag else 1.
	for s:float in S:
		var p:=Vector3(s*242,106,153)*reach
		_bezel(p,34.,59.,26.,1.,GEM if flag else ENAMEL)
		_curve(p,Vector3(s*217,-43,246),Vector3(0,-116,203),11.,9.,SOFT,LEATHER)
		for j in 3:
			var q:=Vector3(s*(48+j*47),-103+23*j,206)
			_rod(q,q+Y*25,17.,16.,GOLD)
			_rod(q,q+Vector3(23*s,-91+j*11,23),18.,0.,SOFT,1.,BONE)
		_hunter_kit(kind,s,reach)
	_bezel(Vector3(0,-102,216),45.,64.,21.)
	if kind=="archer":
		# A leather quiver with separately fletched shafts behind the shoulder.
		var base:=Vector3(-172,-287,-302)
		var rim:=Vector3(238,142,-367)
		_rod(base,rim,66.,94.,SOFT,1.,LEATHER,8)
		_rod(rim-(rim-base)*.08,rim,103.,96.,GOLD,1.,Color.WHITE,8)
		for i in 4:
			var toe:=rim+Vector3(37*(i-1.5),-16*(i-1.5),24*(i%2))
			var end:=toe+Vector3(148+19*i,213+16*i,-28)
			_rod(toe,end,6.,5.,SOFT,1.,BONE,4)
			_vane(end-Y*94-X*63,end,Vector3(-19,11,0),-Z,CLOTH)

func _hunter_kit(kind:String,s:float,reach:float):
	var flag:=kind=="boss"
	if kind=="archer":return
	for j in (4 if flag else 2):
		var base:=Vector3(s*(242+j*28),182-j*18,61-j*31)*reach
		var peak:=base+Vector3(s*(71+27*j),143-j*14,-38)*reach
		_rod(base-Y*93,base,45.,37.,STEEL)
		_rod(base,base+Y*23,46.,38.,GOLD)
		_rod(base+Y*23,peak,34.,0.,SOFT,1.,BONE,6)
