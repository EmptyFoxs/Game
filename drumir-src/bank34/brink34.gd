extends "res://abbey/trees.gd"

# The default phone tier does not build either of the expensive riverbank
# meshes. Use two compact wind-bent strips instead. Cache them on a quality
# switch and keep the original high and ultra meadows untouched.
const Track=preload("res://bank34/trail.gd")
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const PIT:=Vector3(-2.58,0.,-20.36)
const CART:=Vector3(-6.57,0.,14.99)
var feet:=PackedVector2Array()
var profile:=-1

func _ready():
	name="Brink34"
	add_to_group(&"sculpt24")
	material.shader=GROVE
	material.set_shader_parameter("variation",get_parent().cloud)
	material.set_shader_parameter("bark_photo",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	material.set_shader_parameter("bark_n",preload("res://abbey/wild/bark_brown_01_nor_gl.webp"))
	refit_sculpt24()

func refit_sculpt24():
	var q:int=get_tree().get_meta(&"sculpt24",1)
	if profile==q:return
	profile=q
	if q>0 and not has_node("Wayside"):
		_wayside()
		_portal(Vector3(1.2,0.,-24.86),X,Z,1.73)
		_portal(Vector3(-9.98,0.,12.),-Z,X,1.03)
		_finish("Wayside",false)
	if q==1 and feet.is_empty():
		for bank in [1,-1]:
			_blades(bank)
			_fans(bank)
			_finish("June" if bank>0 else "October",false)
	for batch in get_children():
		batch.visible=q>0 if batch.name=="Wayside" else q==1

func _blades(bank:int):
	var w:=8.92 if bank>0 else 10.92
	var depth:=13.21 if bank>0 else 17.15
	var n:=ceili(w*2./.61)
	var m:=ceili(depth/.61)
	rng.seed=342791+bank
	for j in m:
		for i in n:
			var z:=bank*(6.63+(j+_f(.09,.91))*depth/m)
			var x:=-w+(i+_f(.09,.91))*2.*w/n
			var p:=Vector2(x,z)
			var d:=Track.distance_m(p)
			if d<1.12 or p.distance_squared_to(Vector2(PIT.x,PIT.z))<.58:continue
			var root:=Vector3(x,-.017,z)
			var sway:=cos(1.8*z+.81*x)*.26+sin(x*.58-z*1.97)*.22
			var h:=lerpf(.105,.26+sway*.17,smoothstep(1.12,1.84,d))
			var gold:=.47+sway
			var dye:=Color("769740") if bank>0 else Color("66762c")
			dye=dye.lerp(Color("cca358"),gold*(.57 if bank>0 else .87))
			feet.append(p)
			# Six thin blades per clump. Two of them bend at a stiff knee.
			for k in 6:
				var dir:=_rad(k*2.4+x*3.)
				var across:=dir.cross(UP)
				var base:=root+dir*_f(.027,.168)
				var w2:=across*_f(.026,.053)
				var edge:=base+(UP*_f(.64,1.22)+dir*_f(.37,1.01))*h
				var start:=point.size()
				var normal2:=(UP-dir*.56).normalized()
				_v(base-w2,normal2,dye.darkened(.56))
				_v(base+w2,normal2,dye.darkened(.48))
				if k<2:
					var mid:=base.lerp(edge,.48)+UP*(.19*h)
					_v(mid+w2*.76,normal2,dye)
					_v(mid-w2*.76,normal2,dye.darkened(.09))
					_face(start,start+1,start+2)
					_face(start+2,start+3,start)
					start+=2
				_v(edge,normal2,dye.lightened(.12),Vector2(0.,h))
				_face(start,start+1,start+2)
			if d<1.7 or (i*17+j*13)%18!=0:continue
			for k in 4:_leaf(root+UP*.04,_rad(k*1.57+z),.36,dye,.3,.65)
			var ear:=root+UP*h*1.48+_disk(.1)
			_limb(PackedVector3Array([root,ear]),.011,.007,3,dye)
			var hue:=Color("eaab5a") if bank<0 else Color("d999b3")
			for k in 4:_leaf(ear,_rad(k*1.57+x),.081,hue,.0,.47)

func _pole(a:Vector3,b:Vector3,r:float,col:Color):
	_limb(PackedVector3Array([a,b]),r,r*.85,6,col)

func _wayside():
	# South: a cart lost its load. A torn hoop, broken spokes and sheaves
	# scattered into the bend. Keep the approach and the fork walkable.
	rng.seed=348433
	var timber:=Color("956433")
	var straw:=Color("e2c07a")
	var center:=CART+UP*.26
	var ring:=PackedVector3Array()
	for j in 24:
		var theta:=j*.232-.62
		var arm:=(X*cos(theta)+Vector3(.0,.56,.83)*sin(theta))*.66
		ring.append(center+arm)
		if j%3==0:_pole(center,center+arm*(.45 if j==3 else 1.),.032,timber)
	_limb(ring,.062,.049,6,timber)
	_pole(center-Z*.112,center+UP*.13-Z*.14,.13,Color("4c463d"))
	for j in 3:
		var root:=CART+Vector3(.67+j*.22,.068,.3+.174*j)
		var dir:=_rad(j*.41-1.2)
		var across:=dir.cross(UP)
		for i in 12:
			var joint:=root+_disk(.064)
			var seed_end:=joint+dir*_f(.34,.63)+UP*_f(.06,.25)+_disk(.13)
			_pole(joint-dir*.28+_disk(.067),seed_end,.018,straw)
			_leaf(seed_end,dir,.154,straw,.07,.21)
		_pole(root-across*.14+UP*.095,root+across*.14+UP*.095,.038,Color("85382a"))
	for j in 16:
		var spot:=Vector3(-5.46+.162*j,.012,14.54+.59*sin(j*.14))+_disk(.32)
		for k in 3:_leaf(spot,_rad(_f(-PI,PI)),_f(.12,.29),straw,.0,.13)

	# North: a cold hearth with a hook, a soot-black kettle, bones and
	# glowing coals. No point light, particles, colliders or opaque tent.
	var ash:=Color("402c28")
	for i in 17:
		var dir:=_rad(i*TAU/17.)
		_stone(PIT+dir*_f(.53,.64)-UP*.046,_f(.105,.195),_f(.15,.25),false)
	for i in 9:
		var d:=_rad(2.4*i)
		var foot:=PIT+UP*_f(.06,.13)
		_pole(foot-d*.32,foot+d*.39,.072,ash)
		_leaf(foot+UP*.079,d,.13,Color("c05026"),0.,.11)
	for i in 3:
		var d:=_rad(i*TAU/3.+.6)
		_pole(PIT+d*.78-UP*.04,PIT-d*.14+UP*1.48,.045,Color("674838"))
	_pole(PIT+UP*.64,PIT+UP*1.33,.019,ash)
	for h in [.62,1.29]:
		var rim:=PackedVector3Array()
		var r:=.21 if h<1. else .093
		for i in 17:rim.append(PIT+UP*h+_rad(i*PI/8.)*r)
		_limb(rim,.027,.028,5,Color("976740"))
	var kettle:=PackedVector3Array([PIT+UP*.28,PIT+UP*.44,PIT+UP*.61])
	_limb(kettle,.207,.194,12,Color("343440"))
	for i in 5:
		var bone:=PIT+_rad(i*2.41)*_f(.89,1.34)+UP*.051
		var tip:=bone+_rad(i*.63)*.34
		_pole(bone,tip,.031,Color("d4bc96"))
		_pole(tip-X*.053,tip+X*.05,.049,Color("d4bc96"))

# Bark ribs recede inside the otherwise featureless grey tunnel. Stay
# outside the fixed walk limits on both banks. Reuse the wayside draw.
func _portal(p:Vector3,side:Vector3,out:Vector3,scale:float):
	var arch:=[Vector2(-1.22,0.),Vector2(-1.22,1.23),Vector2(-.92,1.88),Vector2(-.48,2.14),
		Vector2(.41,2.12),Vector2(1.02,1.83),Vector2(1.22,1.19),Vector2(1.22,.0)]
	for depth:float in [0.,.61]:
		var col:=Color("644534") if depth==0. else Color("332827")
		var frame:=PackedVector3Array()
		for corner in arch:
			frame.append(p+((side*corner.x+UP*corner.y)*(1.-depth*.24)-out*depth)*scale)
		_limb(frame,.1*scale,.1*scale,6,col)
		for i in [1,6]:
			_pole(frame[i],frame[i]+UP*.42*scale+side*(.52 if i==1 else -.52)*scale,.057*scale,col)
			_pole(frame[i]-UP*.18*scale,frame[i]-UP*.088*scale,.136*scale,Color("4e463a"))
	for i in 5:
		var center:=p+out*(.08-.18*i)*scale+UP*.006
		var extent:=side*(1.19-i*.069)*scale
		var c:=Color("604533").darkened(.115*i)
		_pole(center-extent,center+extent,.089*scale,c)
	for s:float in [-1.,1.]:
		var foot:=p+side*s*scale*1.15
		_pole(foot+UP*.21,foot+UP*.21-out*scale,.051*scale,Color("6c5340"))

# Small fans of hart's tongue and broad sorrel leaves in the medium layer.
# Their heavier, darker bases interrupt the uniform dry scatter. Each fan
# points away from the path, including at the orchard branch.
func _fans(bank:int):
	for side:int in [-1,1]:
		for i in (7 if bank<0 else 5):
			var z:=bank*(7.75+i*2.36+_f(-.53,.53))
			var x:=Track.center_x(z)+side*_f(2.,4.9)
			var place:=Vector2(x,z)
			if Track.distance_m(place)<1.84 or place.distance_squared_to(Vector2(PIT.x,PIT.z))<1.55:continue
			var stem:=Vector3(x,.008,z)
			for j in 9:
				var d:=_rad((2.41*j)+x)
				if d.x*side<0.:d.x*=-1.
				var hue:=Color("4e702e").lerp(Color("b9b549"),_f(.03,.72))
				_leaf(stem+d*.09,d,_f(.37,.72),hue,.61,.35+.21*(j%4))
