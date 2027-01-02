extends "res://abbey/trees.gd"

# A fixed riparian strip. Worn shelves stop before the bridge and wheel.
# Share the hill's mesh builder, wind texture and imported surface maps.
const Border=preload("res://bank34/brink34.gd")
var woodline:=PackedVector2Array()
var runners:=PackedVector2Array()
const Trail = preload("res://bank34/trail.gd")
const ROCK = preload("res://bank34/ledge.gdshader")
const AUTUMN = preload("res://bank34/foliage.gdshader")
const CANOPY = [Color("d99f32"),Color("cd5624"),Color("eeae39"),Color("868020")]
const RUSH = [Color("666e34"),Color("82723a"),Color("496542"),Color("494c24")]
var verge_points:=PackedVector2Array()
var lip_roots:=PackedVector3Array()
var cascade_start:=0
var sedge_start:=0
var sedge_roots:=PackedVector3Array()
var brakes_start:=0
var _crown:ShaderMaterial
var _grade:=-1

func _ready()->void:
	name="Riverbank34"
	add_to_group(&"sculpt24")
	refit_sculpt24()

func refit_sculpt24()->void:
	var grade:int=get_tree().get_meta(&"sculpt24",1)
	if grade==_grade:return
	_grade=grade
	visible=grade>=2
	if not visible:return
	if not _crown:_make_bank()
	# One cache, with another layer of fine stems and litter at Ultra.
	for batch:Node in get_children():
		if batch.name=="Osmunda" or String(batch.name).begins_with("Ultra"):
			batch.visible=grade==3

func _make_bank()->void:
	rng.seed=341307
	var cloud:Texture2D=get_parent().cloud
	material.shader=ROCK
	material.set_shader_parameter("grain",cloud)
	material.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	material.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	material.set_shader_parameter("lichen",preload("res://abbey/wild/aerial_grass_rock_diff.webp"))
	for s:float in [-1.,1.]:
		for i in 9:
			var x:=4.48+.967*i
			var foot:=Vector3(s*x,-2.61,-_f(4.72,5.25))
			var span:=_f(.67,1.08)
			_shelf(foot,span,_f(1.82,2.49))
			if s<0. or x>8.68:
				_shelf(foot+Vector3(_f(-.27,.34),0.,_f(.93,1.46)),span*.89,_f(.64,1.53))
			var lip:=_shelf(Vector3(s*(x-.027),-1.49,-5.39),span*.91,_f(1.68,1.91))
			# Skip the two braziers and leave patches of bare rock between
			# the drapes. The wheel turns in front of the eastern ledge.
			if i in ([1,2,4,5,6] if s<0. else [2,3,4,5,7]):lip_roots.append(lip)
			# Below the balustrade of the near shore, keep the view open.
			if i<6:_shelf(Vector3(s*x,-2.62,_f(4.23,5.17)),span,_f(1.44,2.21))
		# Small, flush fragments in wheel ruts. Larger stones border the path.
		for i in 17:
			var z:=_f(-15.,-6.55)
			var x:=s*_f(2.13,5.92)+Trail.center_x(z)
			var r:=_f(.19,.53)
			_stone(Vector3(x,-.08,z),r,_f(.27,.78)*r+.08,true)
			_stone(Vector3(x,-.05,z)+_disk(r),r*.65,r*.31+.058,false)
		for i in 32:
			var z:=_f(-14.8,-6.55)
			var x:=s*_f(.84,2.47)+Trail.center_x(z)
			_stone(Vector3(x,-.016,z),_f(.047,.101),_f(.023,.043),false)
	_finish("Rift")
	material=ShaderMaterial.new()
	material.shader=AUTUMN
	material.set_shader_parameter("grain",cloud)
	material.set_shader_parameter("bark",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	_crown=material
	# Anchors on the non-walkable strip. Reach over water, never across
	# the navigable span or the approach to the far shore.
	_alder(Vector3(-7.12,-.41,-5.58),Vector3(-3.79,5.16,-1.81),0)
	_alder(Vector3(10.26,-.47,-5.34),Vector3(9.94,8.58,.69),1)
	_alder(Vector3(-11.86,-.37,5.48),Vector3(-10.31,2.64,1.75),2)
	# Dark spreading roots break up the three exposed rock ledges.
	for side:float in [-1.,1.]:
		var root:=Vector3(-7.12,.64,-5.21) if side<0. else Vector3(10.26,.64,-4.94)
		for j in 4:
			var d:=_rad(.14+j*.93)
			_limb(PackedVector3Array([root,root+d*.37-UP*.24,root+d*.89-UP*.43,root+d*1.24-UP*.85]),.093,.018,5,Color("4c402d"),true)
	rng.seed=4583906
	# Amber saplings beyond the turn. Branches grow back from the
	# path and share the alder draw and the same phase of wind.
	for side:float in [-1.,1.]:
		for j in 2:
			var root:=Vector3(side*(3.82+1.31*j),-.05,-13.71-1.91*j)
			var elbow:=root+Vector3(side*.17,1.43,-.25)
			var fork:=elbow+Vector3(side*.2,1.2,-.33)
			_limb(PackedVector3Array([root,elbow,fork]),.084,.03,6,Color("46332c"),true)
			for tier in 6:
				var d:=_rad(2.39*tier+.62*j)
				var start:=elbow.lerp(fork,tier/5.)
				var mid:=start+d*.71+UP*.44
				var tip:=mid+d*.62+UP*_f(-.24,.19)
				_limb(PackedVector3Array([start,mid,tip]),.032,.004,4,Color("58402c"))
				for k in 11:
					var axis:=d.rotated(UP,1.08 if k%2 else -.91)
					var color:=Color("a4481f").lerp(Color("eca932"),_f(.03,.97))
					_blade(mid.lerp(tip,k*.1),axis,_f(.19,.38),color,.69,_f(-.39,.21))
	rng.seed=4583906
	_finish("Alders")
	for side:float in [-1.,1.]:
		for i in 12:
			var x:=side*(5.07+.535*i)
			var p:=Vector3(x,.007,-_f(6.63,7.07))
			_rosette(p,_f(.54,1.01),3 if absf(x)>8. else 4)
			if i%2==0:_tuft(p+_disk(.23),_f(.39,.65),false)
		# Low plant colonies stay on the margins of the walking path.
		for i in 17:
			var z:=_f(-16.,-6.74)
			var x:=side*_f(2.53,6.46)+Trail.center_x(z)
			_rosette(Vector3(x,0.,z),_f(.44,.94),5 if absf(x)>4.85 else 6)
	# Low thickets in two tiers. Soft runners end below the hip.
	for j in 9:
		var x:float=[-5.,-4.42,-4.8,-4.1,-4.84,4.72,6.55,6.73,7.44][j]
		var z:float=[-7.1,-8.35,-10.1,-11.47,-13.59,-12.84,-9.43,-11.13,-12.6][j]
		var p:=Vector3(x,.0,z)
		for k in 5:
			var d:=_rad(k*2.399+j*1.26)
			var span:=_f(.44,.72)
			var paint:=Color("485526").lerp(Color("8c8124"),_f(.08,.82))
			var tip:=p+(d+UP*.90)*span
			_limb(PackedVector3Array([p,p+(d+UP*1.365)*span*.5,tip]),.013,.005,3,Color("69633d"))
			if j%3==0:paint=paint.lerp(Color("cc6623"),.78)
			for i in 6:
				var t:=(i+1)/6.
				var leaf_dir:=d.rotated(UP,1.074 if i%2 else -1.073)
				var a:=p+(d+UP*(1.83-.93*t))*t*span
				_blade(a,leaf_dir,span*_f(.42,.69),paint.darkened(.45-.44*t),.35,_f(-.56,.35))
	# Reinvest the last subdivisions of the densely overlapping rushes
	# in foliage visible against the stream. Preserve all other seeds.
	var state:=rng.state
	rng.seed=343797
	# Split the outer fronds less often where they overlap. Use the
	# released vertices for sedge on the five exposed stone crowns.
	sedge_start=point.size()
	for lip in lip_roots:
		if absf(lip.x)>6. and absf(lip.x)<9.:
			sedge_roots.append(lip)
			_sedge(lip)
	cascade_start=point.size()
	rng.seed=343797
	for lip in lip_roots:_cascade(lip)
	rng.state=state
	_finish("Bracken")
	for side:float in [-1.,1.]:
		for i in 17:
			var z:=_f(-16.,-7.33)
			var x:=side*_f(2.18,3.17)+Trail.center_x(z)
			var p:=Vector3(x,.012,z)
			_litter(p,_f(.42,.75),rng.randi_range(7,15))
			if i%3==0:_fern(p,_f(.70,1.04))
		for i in 10:
			var p:=Vector3(side*_f(3.21,3.43),.022,_f(-5.71,5.71))
			_litter(p,.27,rng.randi_range(4,8))
	# Paired pinnae break up the broad undergrowth at the edge of the path.
	for site in [Vector3(-6.73,.0,-6.51),Vector3(-3.9,.0,-9.85),Vector3(-4.33,.0,-8.41),
			Vector3(-3.4,.0,-11.1),Vector3(-3.68,.0,-13.82),Vector3(3.78,.0,-9.8),
			Vector3(5.36,.0,-10.1),Vector3(6.99,.0,-7.74),Vector3(3.36,.0,-13.2)]:
		_plume(site,_f(.73,.93))
	# A soft, discontinuous verge. Keep stems off the worn centre of
	# the path and outside the bridge so they cannot obscure a fighter.
	rng.seed=14507
	for side:float in [-1.,1.]:
		for i in 28:
			var z:=-6.81-i*.264+_f(-.07,.07)
			var margin:=2.28+.28*sin(2.57*z+side*1.76)
			var x:=side*(margin+_f(-.26,.69))+Trail.center_x(z)
			var foot:=Vector3(x,.012,z)
			_tuft(foot,_f(.16,.5),i%4==0)
			if i%2==0:_litter(foot+Vector3(-side*.32,0,0),.43,9)
			if i%5==1:
				var stem:=foot+UP*_f(.24,.43)
				_limb(PackedVector3Array([foot,stem]),.014,.006,3,Color("654627"))
				for j in 9:
					var leaf:=_rad(j*2.4)
					var tint:=Color("9f481d").lerp(Color("e49d32"),_f(.1,.93))
					_blade(stem-UP*j*.022,leaf,_f(.163,.36),tint,.37,_f(-.32,.45))
	_finish("Osmunda",false)
	_meadow(1,"South")
	_meadow(-1,"North")
	for batch:MeshInstance3D in get_children():
		batch.visibility_range_end=39.
		if batch.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

# Strata share an oblique fracture plane. Each lip has an undercut,
# a near-vertical wet face and a broad sloped cap where moss can hold.
func _shelf(p:Vector3,w:float,h:float)->Vector3:
	var start:=point.size()
	var tone:=Color("9c9993").darkened(_f(.0,.21))
	var phase:=_f(.0,TAU)
	var lean:=_f(-.14,.11)
	var cut:=_f(.27,.67)
	var r:=PackedFloat32Array([1.,1.04,.86,.99,.93,.76])
	var y:=PackedFloat32Array([0.,cut,cut+.021,cut+.074,.81,1.])
	var ao:=PackedFloat32Array([.43,.84,.32,.73,.89,1.])
	const N:=10
	for j in N:
		var theta:=phase+(j+_f(-.13,.13))*TAU/N
		var d:=_rad(theta)
		var scale_x:=_f(.81,1.13)
		var slope:=d.x*lean+_f(-.069,.055)
		var offset:=Vector3(d.x*w*scale_x,0.,d.z*w*.8*scale_x)
		for k in 6:
			var pos:=p+offset*r[k]+UP*(y[k]*(1.+slope)*h)
			var normal_y:float=[.04,-.11,.02,.14,.42,1.81][k]
			var v:=(d+UP*normal_y).normalized()
			_v(pos,v,tone*ao[k],STONE)
	_v(p+UP*h*1.03,UP,tone,STONE)
	var lip:=point[start+5]
	for j in N:
		var a:=start+j*6
		if point[a+5].z>lip.z:lip=point[a+5]
		var b:=start+((j+1)%N)*6
		for k in 5:
			_face(a+k,b+k,a+k+1)
			_face(b+k,b+k+1,a+k+1)
		_face(a+5,b+5,start+6*N)
	return lip

# At the mill the spray keeps the head of each tuft green. The leaves
# fan sideways above the paddles, with narrow pointed tips and a dark
# basal fold. The opposite bank sits in the alder shade.
func _sedge(root:Vector3):
	var sun:=root.x>0.
	var gold:=Color("ca9848") if sun else Color("788f40")
	var start:=point.size()
	_v(root,Vector3.UP,Color("2a351b"))
	for j in 9:
		var d:=_rad(2.4*j+root.x)
		var axis:=Vector3(d.x,0.,absf(d.z)*.41)
		var side:=d.cross(UP)
		var height:=_f(.45,.91)*(1. if sun else .77)
		var reach:=_f(.32,.71)
		var curl:=.65-.52*reach
		var paint:=Color("485e29").lerp(gold,_f(.17,.94))
		var width:=side*_f(.045,.083)
		var elbow:=root+axis*reach*.37+UP*height*.54
		var tip:=root+axis*reach+UP*height*curl
		var k:=point.size()
		var n:=(UP-axis).normalized()
		_v(elbow-width,n,paint.darkened(.35),Vector2(0.,.23))
		_v(elbow+width,n,paint,Vector2(0.,.23))
		_v(elbow+UP*.039,UP,paint.lightened(.14),Vector2(0.,.23))
		_v(tip,(UP+axis).normalized(),paint.lightened(.09),Vector2(0.,.63))
		_face(start,k,k+2)
		_face(start,k+2,k+1)
		_face(k,k+3,k+2)
		_face(k+2,k+3,k+1)

# Two runners share a true vertex of the rock cap. Buds and stem have
# matching wind weights at the junction, while the blade tips flutter.
func _cascade(lip:Vector3):
	var sun:=Color("779636").lerp(Color("c99237"),_f(.05,.72))
	if lip.x<0.:sun=sun.lerp(Color("4a692c"),.52)
	var length_m:=_f(.96,1.76)
	for side:float in [-1.,1.]:
		# The stem hugs the river-facing side of the shelf.
		var last:=point.size()
		var spread:=_f(.18,.47)
		var drop:=length_m*_f(.57,1.)
		var dye:=Color("34441f")
		_v(lip,Vector3.BACK,dye)
		_v(lip+Vector3.RIGHT*.027,Vector3.BACK,dye)
		for i in 6:
			var t:=(i+1.)/6.
			var bend:=sin(t*3.75)*.09+spread*t
			var outward:=.26*sin(t*2.34)+.17*t
			var p:=lip+Vector3(side*bend,-drop*t*t,outward)
			var here:=point.size()
			var flex:=Vector2(0.,t*.23)
			_v(p,Vector3.BACK,dye,flex)
			_v(p+Vector3.RIGHT*(.027-.016*t),Vector3.BACK,dye,flex)
			_face(last,here,last+1)
			_face(last+1,here,here+1)
			last=here
			var d:=Vector3(side*(1. if i%2 else -.68),0.,.51).normalized()
			var leaf:=point.size()
			_leaf(p,d,_f(.29,.46)*(1.-.42*t),sun.darkened(.34*t),.56+.31*t,_f(-.93,.36))
			style[leaf]=flex

func _alder(foot:Vector3,crown:Vector3,colour:int)->void:
	var line:=PackedVector3Array([foot])
	var bark:=Color("423933")
	for j in 6:
		var t:=(j+1.)/6.
		var q:=foot.lerp(crown,t*t)
		q.z=lerpf(foot.z,crown.z,t*(1.11-.11*t))
		q.y=lerpf(foot.y,crown.y,t)
		q+=_disk(.14)
		if foot.z<0.:q.z=maxf(q.z,-5.74+.967*maxf(q.y-.82,0.))
		line.append(q)
	_limb(line,.323,.063,10,bark)
	for j in 6:
		var u:=_rad(j*2.39)
		_limb(PackedVector3Array([line[1],line[1].lerp(foot,.34)+u*.36,foot+UP*.69+u*.64,foot+UP*.27+u*1.03]),.15,.027,6,bark,true)
	for j in (10 if foot.z<0. else 6):
		var start:=line[5+j%2] if foot.x>0. else line[4+j%3]
		var dir:=_rad(j*2.39)
		# Orient whole branches along the bank. Bending individual
		# vertices against a boundary had collapsed foliage into spikes.
		if foot.z<0.:
			dir.z=.15+absf(dir.z)*.72
			if foot.x<0. and dir.x>0.:dir.x*=.64
			if foot.x>0. and dir.x<0.:dir.x*=.52
		var arm:=dir*_f(1.12,1.96)
		if foot.x>0.:arm.z*=.69
		var elbow:=start+arm*.57+UP*_f(.18,.71)
		if foot.z<0.:elbow.z=maxf(elbow.z,-5.74+.967*(elbow.y-.82))
		var end:=elbow+arm*.5+UP*_f(.14,.66)
		if foot.z<0.:end.z=maxf(end.z,-5.74+.967*(end.y-.82))
		_limb(PackedVector3Array([start,elbow,end]),.084,.018,6,bark)
		for i in 4:
			var a:=elbow.lerp(end,(i+.2)*.24)
			var out:=dir.rotated(UP,.79 if i%2 else -.86)
			if foot.z<0.:
				out.z=absf(out.z)*.78
				if a.x>0. and a.x<9.54:out.x=absf(out.x)
				if a.x<0. and a.x> -3.16:out.x=-absf(out.x)
			var b:=a+out*_f(.36,.79)+UP*_f(-.18,.27)
			if foot.z<0.:b.z=maxf(b.z,-5.69+.967*(b.y-.82))
			var c:=b+out*.59-UP*_f(.08,.47)
			_limb(PackedVector3Array([a,b,c]),.021,.006,3,bark)
			var paint:Color=CANOPY[colour].lerp(CANOPY[(colour+j)%4],_f(.08,.62))
			for l in 12:
				var p:=a.lerp(b,l/6.) if l<6 else b.lerp(c,(l-6)/6.)
				var leaf_dir:=out.rotated(UP,_f(.6,1.35)*(1 if l%2 else -1))
				_blade(p,leaf_dir,_f(.2,.39),paint.darkened(_f(.0,.35)),.73,_f(-.71,.26))

# Broad blades fold along a central vein and droop at the tip.
func _blade(p:Vector3,d:Vector3,h:float,col:Color,motion:float,lift:float)->void:
	var side:=d.cross(UP).normalized()
	var axis:=(d+UP*lift).normalized()
	var n:=side.cross(axis)
	var a:=point.size()
	var w:=side*_f(.18,.3)
	_v(p,n,col.darkened(.55),Vector2(.25,motion*.10),Vector2(.5,0.))
	for i in 2:
		var u:=.32+.36*i
		var flex:=Vector2(.25,motion*u)
		var mid:=p+(axis*u+n*(.092-.077*i))*h
		var offset:=w*h*(1.-.24*i)
		var base:=mid-n*(.1*h)
		_v(base-offset,(n-side*.52).normalized(),col.darkened(.26),flex,Vector2(0,u))
		_v(mid,n,col.lightened(.035),flex,Vector2(.5,u))
		_v(base+offset,(n+side*.52).normalized(),col,flex,Vector2(1,u))
	_v(p+(axis-n*.18)*h,(n+axis*.42).normalized(),col,Vector2(.25,motion),Vector2(.5,1))
	_face(a,a+1,a+2)
	_face(a,a+2,a+3)
	for i in 2:
		var k:=a+1+i
		_face(k,k+3,k+1)
		_face(k+1,k+3,k+4)
		_face(k+4,k+3,a+7)

# From the shaded central bud to the rim, one indexed strip per leaf.
func _rosette(p:Vector3,s:float,segments:=6)->void:
	var phase:=_f(0.,TAU)
	var col:=_pick(RUSH).darkened(.10)
	for j in 7:
		var out:=_rad(phase+j*2.39)
		var side:=out.cross(UP)
		var span:=_f(.62,1.)*s
		var hue:=col.lerp(_pick(RUSH),_f(.12,.52))
		var first:=point.size()
		for k in segments+1:
			var t:=float(k)/segments
			var tip:=p+(out*t+UP*t*(2.16-1.91*t))*span
			var n:=(UP+out*(t-.53)*2.3).normalized()
			var shadow:=hue.darkened(.66-.62*t)
			var flex:=Vector2(.41,.29*t)
			var width:=span*(.046+.093*sin(t*PI))*(1.-.86*t*t)
			var a:=first+k*3
			_v(tip,n,shadow.lightened(.074*t),flex,Vector2(.5,t))
			for sign_x:float in [-1.,1.]:
				var u:=side*sign_x
				var wing:=tip+(u+out*.72)*width-UP*.047*span
				_v(wing,(n+u*.67).normalized(),shadow.darkened(.054),flex,Vector2(.5+.5*sign_x,t))
			if k>0:
				_face(a-3,a-2,a)
				_face(a,a-2,a+1)
				_face(a-3,a,a-1)
				_face(a,a+2,a-1)

# The outermost pinnae at the frond tip are narrower, more upright and
# receive more light. Fold the vanes as a pair around a narrow rachis.
func _plume(p:Vector3,size:float)->void:
	var phase:=_f(0.,TAU)
	for j in 7:
		var arm:=_rad(phase+2.4*j)
		var across:=arm.cross(UP)
		var span:=size*_f(.68,1.18)
		var first:=point.size()
		var paint:=_pick([Color("adb33a"),Color("919136"),Color("718e3a")])
		for i in 10:
			var t:=i/9.
			var hinge:=p+(arm*t+UP*t*(2.78-2.28*t))*span
			var n:=(UP+arm*(t-.6)*3.).normalized()
			var tone:=paint.darkened(.71-.69*t)
			var flex:=Vector2(.0,.27*t)
			var width:=span*.014*(1.-.81*t)
			var k:=first+i*6
			for face:float in [-1.,1.]:
				var side:=across*face
				var edge:=hinge+side*width
				var width_tip:=(.05+.133*sin(PI*t))*span
				_v(edge,n,tone.lightened(.07),flex)
				_v(edge+side*width_tip+arm*.095*span-UP*span*.052,(n+side*.67).normalized(),tone,flex)
				_v(edge+(side*.41+arm*.36)*width_tip,(n+arm*.28).normalized(),tone.darkened(.21),flex)
			if i==0:continue
			_face(k-6,k-3,k)
			_face(k,k-3,k+3)
			for b in [k-6,k-3]:
				_face(b,b+1,b+2)
				_face(b+1,b+2,b+6)

# Low cover is separate from the older clumps along the cliff. The three
# spatial scales are independent of the combat RNG, quality and draw order.
# Short bent ribbons share one surface per bank with their leaves and moss.
func _meadow(side:int,bank:String)->void:
	var width:=8.94 if side>0 else 10.93
	var reach:=19.92 if side>0 else 23.86
	var cols:=ceili(width*2./.40)
	var rows:=ceili((reach-6.52)/.40)
	var accents:=PackedVector3Array()
	var hearth:=Vector2(Border.PIT.x,Border.PIT.z)
	var deep:=Color("255530") if side>0 else Color("88391e")
	rng.seed=341960+side
	for j in rows:
		for i in cols:
			var x:=-width+(i+_f(.075,.925))*width*2./cols
			var z:=side*(6.52+(j+_f(.05,.95))*(reach-6.52)/rows)
			if j==0 and absf(x)<4.5:z+=side*.132
			var p:=Vector2(x,z)
			var d:=Trail.distance_m(p)
			var fire:=p.distance_to(hearth)
			if d<1.05 or fire*fire<Border.PIT_GAP_SQ:continue
			# The shoulders stay low, including where the two footpaths fork.
			# Wider variations farther from the path break up the terraces.
			var rim:=smoothstep(1.05,1.86,d)
			var soil:=sin(.91*x+.57*z+sin(z*1.94))*.21+cos(z*1.8-x*1.09)*.14
			var patch:=clampf(.52+soil+.13*sin(3.4*x+2.11*z)+_f(-.12,.12),0.,1.)
			var gold:=smoothstep(.40,.97,patch)
			var h:=lerpf(.097,_f(.17,.25)+.135*patch,rim)*_f(.76,1.17)
			var foot:=Vector3(x,-.014,z)
			# Fires on the outer terraces sit just outside the playable rim.
			var safe:=x> -8.56 and z> -23.24 and absf(z)>6.98
			var root:=Color("475022") if side>0 else Color("35411d")
			var hue:=root.lerp(Color("99a544") if side>0 else Color("78883a"),.19+.56*patch)
			hue=hue.lerp(Color("b88537") if side<0 else Color("ceaa4b"),gold*_f(.23,.87))
			verge_points.append(p)
			var clump:=Border.understory(p,minf(d,fire))
			_sward(foot,h*(1.+.51*clump),hue.lerp(deep,.58*clump),clump)
			if d>=1.65 and patch>.48 and rng.randf()<.115 and safe:
				# Small knolls are matted leaves above the floor, not obstacles.
				_cushion(foot,hue,_f(.23,.47))
				if rng.randf()<.16:_fern(foot,_f(.34,.58))
				else:
					var phase:=_f(0.,TAU)
					for leaf in 5:
						_leaf(foot+UP*.055,_rad(phase+leaf*2.4),_f(.14,.29),hue,.25,_f(.3,1.6))
			elif d>=1.28 and patch<.44 and rng.randf()<.17:
				_litter(foot+UP*.019,.23,rng.randi_range(2,4))
			if d>1.69 and patch>.40 and rng.randf()<.032 and safe:
				_fireweed(foot,side,hue)
			if d>1.24 and rng.randf()<.29 and safe:
				accents.append(foot)
	Border.skirt(self,side,true)
	_blossoms(side)
	_finish("Meadow"+bank,false)
	# Only the overstorey of oat heads and fine leaf pairs is optional.
	# Do not thin the underlying verge when the detail tier changes.
	rng.seed=34913+side
	for p in accents:
		var dry:=sin(.95*p.z-1.5*p.x)>.27
		var tint:=Color("b5904e") if dry else Color("8d9b41")
		var height:=_f(.26,.54) if Trail.distance_m(Vector2(p.x,p.z))>1.65 else _f(.12,.2)
		var bend:=_disk(.118)
		var tip:=p+UP*height+bend
		_stem(p,tip,tint,.009)
		for k in 2:
			var blade:=_rad(k*PI+p.x+p.z*1.29)
			_leaf(p.lerp(tip,.54+k*.17),blade,height*.35,tint,.33,_f(.21,1.04))
		if dry:
			var axis:=(tip-p).normalized()
			for k in 3:
				_petal(tip+axis*(k*.019),_rad(k*2.4+p.x),.044,Color("e7bd74"),.66)
	_finish("Ultra"+bank,false)

# The ground between the orchard paths is narrower than two tread widths.
# Frame it from the outside. Beyond the water the copper heads lead up
# to the camp, leaving the fire ring and gate clear.
const ORCHARD:=[Vector2(-6.31,10.54),Vector2(-4.95,10.68),Vector2(-3.24,10.14),
	Vector2(-1.97,15.99),Vector2(-.48,13.62),Vector2(.98,11.59)]
const CAMP:=[Vector2(-3.3,-14.87),Vector2(-3.74,-18.74),Vector2(-1.45,-21.78),
	Vector2(.9,-13.66),Vector2(2.45,-16.31),Vector2(2.38,-19.63)]

func _blossoms(side:int)->void:
	# The seed heads in Ultra are seeded independently below.
	rng.seed=347612+side
	var foliage:=Color("618333") if side>0 else Color("7a7028")
	var flower:=Color("ec99a3") if side>0 else Color("d8561f")
	for patch:Vector2 in (ORCHARD if side>0 else CAMP):
		var turn:=_f(0.,TAU)
		var base:=Vector3(patch.x,-.014,patch.y)
		for i in 3:
			var stem:=base+_rad(turn+2.4*i)*(.19*i)
			var scale:=_f(.94,1.11)-.135*i
			var head:=stem+(_rad(turn+i)*.11+UP*.54)*scale
			var leaf:=foliage.lerp(Color("b9ac42"),_f(.02,.42))
			for j in 5:
				var axis:=_rad(turn+j*2.4+i)
				_blade(stem,axis,_f(.31,.44)*scale,leaf,.52,.71+.3*j)
			_stem(stem,head,leaf,.014)
			for j in 2:
				_leaf(stem.lerp(head,.46+.18*j),_rad(turn+i+PI*j),.19*scale,leaf,.25,.52)
			# The stamens, petals and stem tip share the same wind response.
			var hue:=flower.lerp(Color("ffe1a4"),_f(.03,.36))
			for j in 5:
				_petal(head,_rad(turn+j*TAU/5.),.138*scale,hue,.29+.13*i)
			for j in 3:
				_petal(head,_rad(turn+j*TAU/3.),.057*scale,Color("ffc04d"),.98)

func _sward(p:Vector3,height:float,col:Color,clump:=0.)->void:
	var turn:=_f(0.,TAU)
	var radius:=minf(height*.74,.135)
	for i in 6:
		# Outer blades form tapered arcs over a shadowed root. A few longer
		# upright blades break the silhouette without alpha cards or overdraw.
		var axis:=_rad(turn+i*2.39996+_f(-.33,.33))
		var side:=axis.cross(UP)
		var width:=side*(_f(.017,.036)+.021*clump)
		var h:=height*_f(.54,1.09)
		var base:=p+axis*_f(.017,radius)
		var n:=(UP-axis*.68).normalized()
		var tip:=col.lightened(_f(.041,.20))
		var first:=point.size()
		_v(base-width,n,col.darkened(.64))
		_v(base+width,n,col.darkened(.53))
		if i<4:
			# One straight blade retains the same tip and random sequence.
			# Spend the two saved joints on fern silhouettes at the margins.
			var end:=base+(UP*_f(.46,.93)+axis*_f(.50,.84))*h
			if i==3 or (i==2 and p.z< -6. and absf(p.x)>6.4 and turn<1.6):
				_v(end,UP,tip,Vector2(0,h*.86))
				_face(first,first+2,first+1)
				continue
			var mid:=base+(UP*.59+axis*.27)*h
			var flex:=Vector2(0,.36*h)
			_v(mid-width*.6,n,col.darkened(.14),flex)
			_v(mid+width*.6,n,col,flex)
			_v(end,UP,tip,Vector2(0,h*.86))
			_face(first,first+2,first+1)
			_face(first+1,first+2,first+3)
			_face(first+2,first+4,first+3)
		else:
			_v(base+(UP+axis*.22)*h,n,tip,Vector2(0,h*.89))
			_face(first,first+2,first+1)

func _cushion(p:Vector3,col:Color,r:float)->void:
	var a:=point.size()
	_v(p+UP*.076,UP,col.darkened(.12))
	for k in 7:
		var d:=_rad(k*TAU/7.)
		_v(p+d*r*_f(.68,1.12)-UP*.026,(UP+d*.32).normalized(),col.darkened(.55))
		_face(a,a+1+k,a+1+(k+1)%7)

func _stem(base:Vector3,tip:Vector3,hue:Color,r:float)->void:
	var k:=point.size()
	var w:=Vector3(.84,0,-.54)*r
	var flex:=Vector2(0,.34)
	_v(base-w,UP,hue.darkened(.55))
	_v(base+w,UP,hue.darkened(.55))
	_v(tip-w*.56,UP,hue,flex)
	_v(tip+w*.56,UP,hue,flex)
	_face(k,k+2,k+1)
	_face(k+1,k+2,k+3)

func _petal(p:Vector3,d:Vector3,s:float,col:Color,rise:float)->void:
	var k:=point.size()
	var w:=d.cross(UP)*s*.37
	var c:=p+(d*.65+UP*rise)*s
	var flex:=Vector2(0,.34)
	_v(p,UP,col.darkened(.46),flex)
	_v(c-w,UP,col,flex)
	_v(c+w,UP,col.lightened(.072),flex)
	_v(c+d*(s*.36),UP,col.lightened(.18),flex)
	_face(k,k+1,k+2)
	_face(k+2,k+1,k+3)

func _fireweed(p:Vector3,side:int,col:Color)->void:
	var bloom:=_pick([Color("bb5170"),Color("be7099"),Color("dcc7a1")]) if side>0 else Color("e2a73b")
	for i in 2:
		var foot:=p+_disk(.132)
		var tip:=foot+UP*_f(.39,.61)+_disk(.092)
		_stem(foot,tip,col,.014)
		for j in 4:
			_leaf(foot.lerp(tip,.29+j*.119),_rad(j*2.4+p.x),_f(.092,.148),col,.26,.78)
		for j in 7:
			var axis:=_rad(j*2.39996+p.z)
			var seat:=foot.lerp(tip,.81+j*.031)
			_petal(seat,axis,.064-.005*j,bloom,.57)
