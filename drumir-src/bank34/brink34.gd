extends "res://abbey/trees.gd"

# The default phone tier does not build either of the expensive riverbank
# meshes. Use two compact wind-bent strips instead. Cache them on a quality
# switch and keep the original high and ultra meadows untouched.
const Track=preload("res://bank34/trail.gd")
const Valley=preload("res://abbey/wild/valley.gd")
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const PIT:=Vector3(-2.58,0.,-20.36)
# Roots need an extra margin so the wind-bent tips clear the coals.
const PIT_GAP_SQ:=1.23
const CART:=Vector3(-6.57,0.,14.99)
var woodline:=PackedVector2Array()
var runners:=PackedVector2Array()
var feet:=PackedVector2Array()
var outer_roots:=PackedVector3Array()
var vine_starts:=PackedInt32Array()
var ledge_ranges:Array[Vector2i]=[]
var camp_roots:=PackedVector2Array()
var sorrel_roots:=PackedVector3Array()
var fern_roots:=PackedVector3Array()
var brakes_start:=0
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
		_fence_growth()
		_portal(Vector3(1.2,0.,-24.86),X,Z,1.73)
		_portal(Vector3(-9.98,0.,12.),-Z,X,1.03)
		_rock_garden()
		_camp_docks()
		_sorrel()
		_bracken()
		_finish("Wayside",false)
	if q==1 and feet.is_empty():
		for bank in [1,-1]:
			_blades(bank)
			_fans(bank)
			skirt(self,bank,false)
			_finish("June" if bank>0 else "October",false)
	for batch in get_children():
		batch.visible=q>0 if batch.name=="Wayside" else q==1

# The high meadow has a separate mesh. Give the phone its own irregular
# staggered sward. One arched blade and three broad side shoots share six
# triangles, leaving room for low rosettes between the taller seed heads.
func _blades(bank:int):
	var w:=8.92 if bank>0 else 10.92
	var depth:=13.21 if bank>0 else 17.15
	var cols:=ceili(w*2./.52)
	var rows:=ceili(depth/.46)
	var moss:=Color("475f2d") if bank>0 else Color("474f26")
	var ripe:=Color("91a746") if bank>0 else Color("b18742")
	var hue:=Color("d69044") if bank<0 else Color("cf88a7")
	var hearth:=Vector2(PIT.x,PIT.z)
	rng.seed=342791+bank
	for j in rows:
		# Slip the rows by half a stride. Small local bands of stronger
		# growth and a shared lean keep the surface from looking combed.
		var offset:=.27 if j%2 else .73
		for i in cols:
			var z:=bank*(6.63+(j+_f(.29,.71))*depth/rows)
			var x:=-w+(i+offset+_f(-.21,.21))*2.*w/cols
			var p:=Vector2(x,z)
			var d:=Track.distance_m(p)
			var fire:=p.distance_to(hearth)
			if d<1.12 or fire*fire<PIT_GAP_SQ:continue
			var root:=Vector3(x,-.016,z)
			feet.append(p)
			var sway:=cos(1.8*z+.81*x)*.21+sin(x*.58-z*1.97)*.17
			var mass:=clampf(.48+sway+_f(-.18,.18),0.,1.)
			var dye:=moss.lerp(ripe,mass)
			var h:=lerpf(.15,.235+mass*.12,smoothstep(1.12,1.96,d))
			var clump:=understory(p,minf(d,fire))
			h*=1.+.51*clump
			dye=dye.lerp(Color("235032") if bank>0 else Color("72321b"),.52*clump)
			var span:=minf(.32+.12*mass,minf(d-.90,fire-.83))
			var head:=_f(-PI,PI)
			var dir:=_rad(head+sway)
			var across:=dir.cross(UP)
			var width:=across*(.037+.028*mass+.034*clump)
			var top:=root+UP*h+dir*span*.42
			var tip:=root+dir*span+UP*h*(.43+.31*mass)
			var face:=(UP-dir*.6).normalized()
			var first:=point.size()
			_v(root-width,face,dye.darkened(.64))
			_v(root+width,face,dye.darkened(.53))
			# Retain curved blades along the trail. In the deep bed, let
			# some tips grow straight so the rim can share this budget.
			if ((i+j)%4==0 or (bank<0 and i%2==0 and absf(x)>5.7)) and d>1.7:
				_v(root+dir*span+UP*h,UP,dye.lightened(.21),Vector2(0.,h))
				_face(first,first+2,first+1)
			else:
				_v(top-width*.62,UP,dye.darkened(.11),Vector2(0.,h*.53))
				_v(top+width*.62,UP,dye,Vector2(0.,h*.53))
				_v(tip,(UP+dir*.45).normalized(),dye.lightened(.21),Vector2(0.,h))
				_face(first,first+2,first+1)
				_face(first+1,first+2,first+3)
				_face(first+2,first+4,first+3)
			var basal:=first
			for k in 3:
				var axis:=_rad(head+(k+1)*1.57+_f(-.48,.48))
				var foot:=root+axis*.059
				width=axis.cross(UP)*_f(.038,.069)
				var edge:=root+axis*span*_f(.71,.98)+UP*h*_f(.5,1.24)
				var normal2:=(UP-axis*.79).normalized()
				# An opposing shoot can reuse the first blade's root edge.
				# Keep the random samples above identical across the bed.
				if k==1 and (i+j)%2==0:
					_face(basal+1,basal,point.size())
					_v(edge,normal2,dye.lightened(.15),Vector2(0.,h))
					continue
				first=point.size()
				_v(foot-width,normal2,dye.darkened(.62))
				_v(foot+width,normal2,dye.darkened(.44))
				_v(edge,normal2,dye.lightened(.15),Vector2(0.,h))
				_face(first,first+1,first+2)
			if d<1.7 or fire<1.32 or rng.randf()>.031:continue
			for k in 3:_leaf(root+UP*.04,_rad(k*2.1+z),.36,dye,.3,.65)
			var ear:=root+UP*h*1.48+_disk(.1)
			_limb(PackedVector3Array([root,ear]),.011,.007,3,dye)
			for k in 4:_leaf(ear,_rad(k*1.57+x),.081,hue,.0,.47)

func _pole(a:Vector3,b:Vector3,r:float,col:Color,squared:=false):
	# A squared timber for beams, thin spokes and splinters. Keep the
	# larger hubs and logs rounded where their silhouette reads.
	_limb(PackedVector3Array([a,b]),r,r*.85,6 if r>.062 and not squared else 4,col)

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
			# Narrow stalks on the dirt taper into the seed head.
			# A two-sided ribbon keeps the lit and shaded edges.
			var stem:=joint-dir*.28+_disk(.067)
			var root_width:=across*_f(.016,.02)
			var tip_width:=across*_f(.012,.015)
			var k:=point.size()
			_v(stem-root_width,UP,straw.darkened(.29))
			_v(stem+root_width,UP,straw.darkened(.41))
			_v(seed_end-tip_width,UP,straw)
			_v(seed_end+tip_width,UP,straw.darkened(.18))
			_face(k,k+1,k+2)
			_face(k+2,k+1,k+3)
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
		# Both hoops are under half a metre across in the camp view.
		for i in 9:rim.append(PIT+UP*h+_rad(i*PI/4.)*r)
		_limb(rim,.027,.028,4,Color("976740"))
	var kettle:=PackedVector3Array([PIT+UP*.28,PIT+UP*.44,PIT+UP*.61])
	_limb(kettle,.207,.194,12,Color("343440"))
	for i in 5:
		var bone:=PIT+_rad(i*2.41)*_f(.89,1.34)+UP*.051
		var tip:=bone+_rad(i*.63)*.34
		_pole(bone,tip,.031,Color("d4bc96"))
		_pole(tip-X*.053,tip+X*.05,.049,Color("d4bc96"))

# Rosettes are seen almost edge-on at the camp camera. A raised vein
# between two staggered pairs of lobes gives a curved, twisted blade
# with six opaque faces. New leaves stay upright, older tips droop.
func _dock_leaf(root:int,d:Vector3,h:float,col:Color,motion:float,lift:float):
	var base:=point[root]
	# The southern outcrop is steep. Keep the tips of the low
	# outer leaves above the rock even when pointing uphill.
	if base.z>12.:lift+=.81
	var out:=d.cross(UP)
	var axis:=(d+UP*lift).normalized()
	var n:=out.cross(axis)
	var mature:=1.-smoothstep(.34,1.9,lift)
	var width:=_f(.18,.24)+.045*mature
	var roll:=.057*d.x
	var k:=point.size()
	for i in 2:
		var t:=.31+.37*i
		var arc:=.084 if i==0 else .058
		var spread:=width*(1.-.28*i)
		var lean:=.12 if i==0 else -.28
		for side:float in [-1.,1.]:
			var edge:=axis*(t+side*roll)+out*(spread*side)+n*(arc-.079+roll*side)
			var normal:=(n-axis*lean+out*(side*.47-roll)).normalized()
			var dye:=col.darkened(.28-.18*i+.078*side)
			_v(base+edge*h,normal,dye,Vector2(0.,motion*t))
	_v(base+(axis*.47+n*.137)*h,n,col.lightened(.058),Vector2(0.,motion*.47))
	_v(base+(axis*.962-n*(.082+.109*mature)+out*roll)*h,(n+axis*.54).normalized(),col.lightened(.03),Vector2(0.,motion))
	_face(root,k,k+4)
	_face(root,k+4,k+1)
	_face(k,k+2,k+4)
	_face(k+1,k+4,k+3)
	_face(k+2,k+5,k+4)
	_face(k+4,k+5,k+3)

# Two broken drifts of red dock where the alder shade ends. Offsets
# follow the bend, leaving a gap around the hearth and both torch posts.
# All tiers above Retro share these leaves in the existing wayside draw.
func _camp_docks():
	rng.seed=348575
	for offset:Vector2 in [
			Vector2(-2.65,-16.71),Vector2(-2.14,-17.13),Vector2(-2.41,-17.69),
			Vector2(-2.38,-22.01),Vector2(-2.96,-22.38),Vector2(-2.27,-22.74),
			Vector2(2.21,-17.84),Vector2(2.72,-18.13),Vector2(2.37,-18.63),
			Vector2(2.91,-20.81),Vector2(2.48,-21.25),Vector2(2.11,-22.58)]:
		var foot:=Vector2(Track.center_x(offset.y)+offset.x,offset.y)
		camp_roots.append(foot)
		var base:=Vector3(foot.x,-.012,foot.y)
		var size:=_f(.52,.78)
		var angle:=_f(0.,TAU)
		var bronze:=Color("93682d").lerp(Color("c35b2d"),_f(.09,.88))
		# Older leaves spread flat, new bronze shoots stand above the grass.
		var root:=point.size()
		_v(base,UP,Color("282511"))
		for i in 5:
			var axis:=_rad(angle+i*2.399963)
			var tint:=Color("68752d").lerp(bronze,smoothstep(.4,3.7,i))
			_dock_leaf(root,axis,size*_f(.84,1.),tint,.32+.08*i,.34+.09*i*i)

# Broad leaves break up the fine grass at the bridge heads. Carry
# the south patch out into the exposed rock behind the cart, beyond
# the rectangular limit of the short grass. One mesh for tiers 1–3.
func _sorrel():
	rng.seed=349537
	for seed_point:Vector2 in [
			Vector2(-10.17,16.56),Vector2(-9.26,18.11),Vector2(-7.17,20.46),
			Vector2(-3.43,8.31),Vector2(1.89,10.54),
			Vector2(-3.44,-8.73),Vector2(-4.27,-10.16),Vector2(1.81,-9.58),
			Vector2(2.39,-10.41)]:
		var autumn:=seed_point.y<0.
		var tint:=Color("c88933") if autumn else Color("9cb345")
		var turn:=_f(0.,TAU)
		for j in 3:
			var offset:=Vector2.from_angle(turn+j*2.4)*(.27*j)
			var p:=seed_point+offset
			var base:=Vector3(p.x,Valley.height_at(p)-.018,p.y)
			sorrel_roots.append(base)
			var size:=_f(.84,.96)-j*.15
			var root:=point.size()
			_v(base,UP,Color("192411"))
			for i in 5:
				var d:=_rad(turn+i*2.4+j*1.7)
				var dye:=Color("465729").lerp(tint,_f(.18,.56)+.09*i)
				_dock_leaf(root,d,size*_f(.85,1.),dye,.38+i*.08,.38+i*i*.12)

# Fronds crest over the broken turf along the two exposed slopes. Each
# opposing pair of leaflets shares an edge with the curved central rib.
# A single sway envelope keeps them attached through the gust cycle.
func _bracken():
	rng.seed=343136
	# Use actual half-metre terrain vertices so the root cannot float
	# over a steep triangle. Leave the gate, cart and lane unobstructed.
	for p:Vector2 in [
			Vector2(-11.5,21.25),Vector2(-10.5,22.75),Vector2(-10.,24.75),
			Vector2(-9.,25.25),Vector2(-8.,22.25),Vector2(-6.5,21.75),
			Vector2(-6.,22.75),Vector2(-4.5,21.75),
			Vector2(11.5,-17.25),Vector2(11.5,-20.25),Vector2(11.,-21.75),
			Vector2(13.,-23.25),Vector2(14.5,-25.75),Vector2(13.5,-26.25),
			Vector2(12.5,-27.75),Vector2(14.,-28.25)]:
		var base:=Vector3(p.x,Valley.height_at(p)-.02,p.y)
		fern_roots.append(base)
		var turn:=_f(0.,TAU)
		var scale:=_f(.81,1.17)
		var sun:=Color("dab553") if p.y<0. else Color("a3c050")
		for i in 4:
			var axis:=_rad(turn+i*2.4)
			var side:=axis.cross(UP)
			var tint:=Color("405326").lerp(sun,_f(.43,.95))
			var reach:=scale*_f(.68,.97)
			var rise:=scale*(.53+.092*i)
			var start:=point.size()
			for j in 5:
				var t:=j*.21
				var spine:=base+axis*(t*t*reach)+UP*(rise*t*(2.69-1.88*t))
				var half_width:=side*lerpf(.021,.009,t)
				var dye:=tint.darkened(.69*(1.-t))
				var flex:=Vector2(0.,t*.9)
				var n:=(UP+axis*(t*2.-1.)).normalized()
				var here:=point.size()
				_v(spine-half_width,n,dye,flex)
				_v(spine+half_width,n,dye,flex)
				if j==0:continue
				var spread:=side*scale*(.09+.118*sin(t*PI))
				var blade:=spine+axis*(reach*.11)+UP*(rise*(.14-.18*t))
				_v(blade-spread,n,tint,flex)
				_v(blade+spread,n,tint.lightened(.06),flex)
				_face(start,here,start+1)
				_face(start+1,here,here+1)
				_face(start,here+2,here)
				_face(start+1,here+1,here+3)
				start=here
			_v(base+axis*reach+UP*rise*.81,UP,tint.lightened(.11),Vector2(0.,.9))
			_face(start,point.size()-1,start+1)

# Keep the low eastern cover on the exposed slope. Move the clumps that
# were buried in the cliff to the front of the stockade, in the same draw.
func _fence_growth():
	rng.seed=349321
	# Broken fans at the foot of the two stone faces, then loose outliers
	# up the exposed eastern slope. The inner bed is level at z >= -24.1.
	for p:Vector2 in [
			Vector2(-5.24,-23.96),Vector2(-4.86,-23.65),Vector2(-3.72,-23.72),
			Vector2(5.84,-23.85),Vector2(6.95,-23.57),Vector2(7.28,-23.95),
			Vector2(7.75,-23.84),Vector2(8.9,-23.6),Vector2(10.32,-23.97),
			Vector2(11.5,-24.25),Vector2(13.5,-25.75)]:
		var at:=Vector3(p.x,Valley.height_at(p)-.025,p.y)
		outer_roots.append(at)
		var warmth:=.5+.5*cos(2.7*p.x)
		var col:=Color("4c6b32").lerp(Color("c87c25"),warmth)
		for j in 2:
			var d:=(Z+X*(1.25-2.5*j+sin(p.x)*.53)).normalized()
			_leaf(at,d,_f(.64,1.)+.16*warmth,col,.57,_f(.54,1.51))
	for x:float in [-9.4,-8.85,-5.32,-3.77,5.93,7.15,7.78,10.4]:
		var at:=Vector3(x,Valley.height_at(Vector2(x,-24.25))-.025,-24.25)
		outer_roots.append(at)
		# Taller on each rock face, then trail off towards the banners.
		var h:=_f(1.45,2.68)
		if x in [7.15,-5.32]:h=3.22+.09*h
		_stockade_vine(at,h)

# Alternate the facing of the leaves along a twisting stem. Both leaves
# share the stem's fixed edge, so even a full gust cannot detach them.
func _stockade_vine(at:Vector3,h:float):
	vine_starts.append(point.size())
	var base:=Color("34451e")
	var sun:=Color("a17d33") if at.x>0. else Color("839747")
	var mature:=h>2.68
	for i in 5:
		var t:=i*.25
		var curl:=sin(t*5.4+at.x)*(.49 if mature else .16)
		var root:=at+UP*h*t+X*curl*t+Z*(.09*sin(t*PI))
		var k:=point.size()
		var dye:=base.lerp(sun,t*.72)
		_v(root-X*.029,Z,dye)
		_v(root+X*.029,Z,dye)
		if i==0:continue
		var last:=k-2 if i==1 else k-8
		_face(last,k,last+1)
		_face(last+1,k,k+1)
		for side:int in [-1,1]:
			# Stagger each pair: one older leaf droops past the rib of
			# the previous pair while its smaller partner reaches for light.
			var long_leaf:bool=(side>0)==(i%2==0)
			var s:=_f(.37,.61)*(1.14-.28*t)*(1.32 if mature else 1.)
			var fall:=_f(-.18,.18)+(-.77 if long_leaf else .45)*s
			var limb:=root+X*side*s+Z*_f(.14,.33)+UP*fall
			var vein:=root.lerp(limb,.43)+Z*.09+UP*.07
			var crosswise:=(UP*s-X*side*fall).normalized()*s
			var a:=point.size()
			var b:=k+int(side>0)
			var n:=(Z+UP*.72+X*side*.24).normalized()
			var hue:=dye if long_leaf else dye.lerp(Color("c88c2b"),.32)
			_v(vein-crosswise*.22,n,hue.darkened(.37),Vector2(0.,.28))
			_v(vein+crosswise*.37,n,hue,Vector2(0.,.28))
			_v(limb,n,hue.lightened(.07),Vector2(0.,.74))
			_face(b,a,a+1)
			_face(a,a+1,a+2)

# A pair of mossy shelves below the vines. Each cross-section runs from
# buried scree over the rounded lip and back into the existing cliff.
# The tall ends break in opposite directions beside the two banners.
func _rock_garden():
	rng.seed=348628
	_ledge([
		Vector3(-7.65,-.09,-24.42),Vector3(-6.96,.47,-24.32),
		Vector3(-6.33,.65,-24.19),Vector3(-5.91,1.48,-24.31),
		Vector3(-5.48,1.74,-24.15),Vector3(-4.93,.98,-24.08),
		Vector3(-4.1,.55,-24.39),Vector3(-3.29,-.09,-24.5)])
	_ledge([
		Vector3(5.32,-.09,-24.37),Vector3(5.83,.64,-24.06),
		Vector3(6.48,1.11,-24.28),Vector3(7.31,.71,-24.12),
		Vector3(7.88,1.46,-24.16),Vector3(8.52,1.92,-24.02),
		Vector3(9.28,.86,-24.31),Vector3(10.57,-.09,-24.49)])

func _ledge(rim:Array[Vector3]):
	var first:=point.size()
	for i in rim.size():
		var p:=rim[i]
		var slope:=rim[mini(i+1,rim.size()-1)]-rim[maxi(0,i-1)]
		var up:=Z.cross(slope).normalized()
		var n:=(up*.38+Z).normalized()
		var k:=point.size()
		_v(Vector3(p.x,-.19,p.z+.24),Z,Color("202021"),STONE)
		_v(Vector3(p.x,p.y*_f(.48,.78),p.z+_f(.06,.2)),n,Color("37392e"),STONE)
		_v(p,up,Color("435529"),STONE)
		_v(p-Z*.97+UP*.12,up,Color("354227"),STONE)
		if i==0:continue
		for j in 3:
			var a:=k+j
			_face(a-4,a-3,a)
			_face(a-3,a+1,a)
	# Stagger the wind-bent fans across the crest. Share the position
	# with the rock, but keep the two shader material selectors separate.
	for i in range(2,6):
		var p:=rim[i]
		var k:=point.size()
		_v(p,UP,Color("28331a"))
		for j in (3 if i%2 else 2):
			# A long outer blade spills over the moss instead of
			# following the vertical stems of the stockade vines.
			var side:=1 if j==1 or (j==2 and p.x>0.) else -1
			var h:=_f(.53,.93)
			var rise:=-p.y*.56 if j==2 else _f(-.12,.79)
			var tip:=p+X*side*h+Z*_f(.33,.51)+UP*rise
			var center:=p.lerp(tip,.52)+UP*.22+Z*.08
			var w:=(UP*.78+Z*.47-X*side*rise)*h*.31
			var dye:=Color("72932b").lerp(Color("ed9632"),_f(.04,.76))
			var a:=point.size()
			_v(center-w,Z,dye.darkened(.28),Vector2(0.,.3))
			_v(center+w,UP,dye,Vector2(0.,.3))
			if j==2:
				# Roll the overhanging leaf over its rib into the shade.
				_v(center+Z*.09,(Z+UP*.52).normalized(),dye,Vector2(0.,.3))
				_v(tip,Z,dye.darkened(.16),Vector2(0.,.78))
				_face(k,a,a+2)
				_face(k,a+2,a+1)
				_face(a,a+3,a+2)
				_face(a+2,a+3,a+1)
			else:
				_v(tip,(UP+Z).normalized(),dye.lightened(.1),Vector2(0.,.78))
				_face(k,a,a+1)
				_face(a,a+1,a+2)
	ledge_ranges.append(Vector2i(first,point.size()))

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
		# Squared sleepers, collars and inner ribs leave the geometry
		# budget for the exposed rock lip. Keep the front arch rounded.
		_limb(frame,.1*scale,.1*scale,6 if depth==0. else 4,col)
		for i in [1,6]:
			_pole(frame[i],frame[i]+UP*.42*scale+side*(.52 if i==1 else -.52)*scale,.057*scale,col)
			_pole(frame[i]-UP*.18*scale,frame[i]-UP*.088*scale,.136*scale,Color("4e463a"),true)
	for i in 5:
		var center:=p+out*(.08-.18*i)*scale+UP*.006
		var extent:=side*(1.19-i*.069)*scale
		var c:=Color("604533").darkened(.115*i)
		_pole(center-extent,center+extent,.089*scale,c,true)
	for s:float in [-1.,1.]:
		var foot:=p+side*s*scale*1.15
		_pole(foot+UP*.21,foot+UP*.21-out*scale,.051*scale,Color("6c5340"))

# Small fans of hart's tongue and broad sorrel leaves in the medium layer.
# Their heavier, darker bases interrupt the uniform dry scatter. Each fan
# points away from the path, including at the orchard branch.
# At the bend the near bank is shaded and the opposite bank catches
# the sun. Stagger four existing fans, keeping nine blades on each root.
const BEND:=[Vector2(-2.52,-11.78),Vector2(-3.24,-14.41),Vector2(2.91,-12.96),Vector2(2.28,-15.63)]

func _fans(bank:int):
	for side:int in [-1,1]:
		for i in (7 if bank<0 else 5):
			var z:=bank*(7.75+i*2.36+_f(-.53,.53))
			var x:=Track.center_x(z)+side*_f(2.,4.9)
			var bend:=bank<0 and i in [2,3]
			if bend:
				var shift:Vector2=BEND[i-2+int(side>0)*2]
				z=shift.y
				x=Track.center_x(z)+shift.x
			var place:=Vector2(x,z)
			if Track.distance_m(place)<1.84 or place.distance_squared_to(Vector2(PIT.x,PIT.z))<1.55:continue
			var stem:=Vector3(x,.008,z)
			for j in 9:
				var d:=_rad((2.41*j)+x)
				if d.x*side<0.:d.x*=-1.
				var hue:=Color("4e702e").lerp(Color("b9b549"),_f(.03,.72))
				var length:=_f(.37,.72)
				var lift:=.35+.21*(j%4)
				if bend:
					var sunny:bool=(side>0)==(i==2)
					var young:=j%3==0
					hue=hue.lerp(Color("cc712d") if sunny else Color("8d5126"),.76 if young else .29)
					length*=1.35 if young else (.85 if sunny else 1.04)
					lift*=1.58 if young else .78
				_leaf(stem+d*.09,d,length,hue,.61,lift)

# Patches of taller turf sweep across the hillside rather than following
# the rows of the planting grid. Both meshes sample the same ground.
static func understory(p:Vector2,clearance:float)->float:
	if clearance<1.88:return 0.
	var wave:=sin(p.x*1.45-p.y*.61+sin(p.y*1.13))+.66*cos(p.x*.77+p.y*1.79)
	return smoothstep(.02,1.29,wave)*smoothstep(1.88,2.69,clearance)

# Keep the approach sparse where the orchard fork and the cart track cross.
# A runner is rooted in the same spot and bends in the same wind on every
# phone. Its second leaf leans back across the first on the richer profiles.
static func shoulder_mass(z:float,side:int)->float:
	var pocket:=sin(z*.89+side*1.91)
	var local:=cos(z*2.21+side*.92)
	return clampf(.49+.34*pocket+.15*local,0.,1.)

static func _runners(mesh,bank:int,rich:bool):
	var n:=48 if bank>0 else 60
	var depth:=12.5 if bank>0 else 16.1
	var green:=Color("527132") if bank>0 else Color("555931")
	var ripe:=Color("a0a854") if bank>0 else Color("bb8f47")
	for sign_x:int in [-1,1]:
		for j in n:
			var z:=bank*(6.99+(j+.45)*depth/n)
			var pocket:=shoulder_mass(z,sign_x)
			var offset:=1.31+.51*(1.-pocket)+sin(z*2.17+sign_x*1.71)*.19
			# Let the footpath widen between dense patches. Keep one rooted
			# shoot per interval, but move off the regular line in pairs and
			# small groups. Preserve the narrow corridor beside the coals.
			var drift:=0.
			# The first bend used to be edged by two straight rows of
			# identical amber triangles. Drift around the stones in
			# irregular pairs before returning to the camp shoulders.
			if z<0. and z>= -13.:
				var hollow:=sin(z*2.72+sign_x*1.91)+.73*cos(z*8.7+sign_x)
				drift=smoothstep(-.55,.94,hollow)*(1.-smoothstep(11.8,13.,-z))
				offset+=.55*drift
			if z< -13.:
				var shelter:=smoothstep(0.,1.7,-13.-z)
				if sign_x<0:shelter*=smoothstep(.92,1.52,absf(z-PIT.z))
				drift=shelter*smoothstep(-.57,.9,sin(z*3.4+sign_x*1.47)+.61*cos(z*7.3))
				offset+=.62*drift
			var x:=Track.center_x(z)+sign_x*offset
			var p:=Vector2(x,z)
			var lane:=Track.distance_m(p)
			var fire:=p.distance_to(Vector2(PIT.x,PIT.z))
			if lane<1.08 or fire*fire<PIT_GAP_SQ:continue
			var span:=minf(absf(z)-6.46,minf(lane-.87,fire-.84))
			mesh.runners.append(p)
			var foot:=Vector3(x,-.016,z)
			var mass:=clampf(.44*pocket+.31+.15*sin(1.53*z+.76*x)+.13*cos(4.34*z-2.78*x),0.,1.)
			# Broken drifts of broad leaves at the wheel ruts. New leaves
			# stand upright, older ones curl back across the shorter grass.
			# The arch reuses the three faces of the old narrow blade.
			var bud:=smoothstep(.24,.85,pocket+.24*cos(5.8*z+sign_x))*(.76+.24*sin(8.79*z+sign_x))
			var sun:=Color("b1c954") if bank>0 else Color("cd8936")
			var dye:=green.lerp(ripe,mass).lerp(sun,bud*.61)
			if z<0.:
				var shade_band:=smoothstep(-.47,.39,sin(z*2.48+sign_x*2.1)+.53*cos(z*4.7))
				dye=dye.lerp(Color("38502b"),.78*shade_band)
				bud=clampf(bud+.58*drift-.47*shade_band,0.,1.)
			for k in (2 if rich else 1):
				var lean:=.64+.47*sin(j*2.387+sign_x+k*1.33)
				var axis:=Vector3(sign_x*lean,0.,(1. if k==0 else -1.)*bank).normalized()
				var across:=axis.cross(UP)
				var width:=across*(.032+.019*mass+.082*bud)
				var h:=(.11+.19*mass+.23*bud+.068*lean)*(1.-.19*k)
				h*=1.+.52*drift
				var twist:=(lean-.64)*.68
				# Worst horizontal gust adds just under .06 times the flex.
				h=minf(h,span/(.90+absf(twist)))
				var curl:=foot+(UP*(.89-.29*lean)+axis*.36)*h
				var tip:=foot+(UP*(.79-.56*lean)+axis*.84+across*twist)*h
				var shade:=(UP-axis*.72).normalized()
				var first:int=mesh.point.size()
				var roll:=width+UP*twist*h*.31
				mesh._v(foot-width*.45,shade,dye.darkened(.71))
				mesh._v(foot+width*.45,shade,dye.darkened(.62))
				mesh._v(curl-roll,(UP-across*.4).normalized(),dye.darkened(.23),Vector2(0.,h*.43))
				mesh._v(curl+roll,(UP+across*.4).normalized(),dye,Vector2(0.,h*.43))
				mesh._v(tip,(UP+axis*.48).normalized(),dye.lightened(.131),Vector2(0.,h))
				mesh._face(first,first+2,first+1)
				mesh._face(first+1,first+2,first+3)
				mesh._face(first+2,first+4,first+3)

# New copper fronds grow between the larger clumps. The fan is rooted
# on the terrace and leans away from the tread. Each pair of leaflets
# shares the moving centre rib, leaving air between consecutive pairs.
const BRAKES:=[
	Vector2(-1.96,-8.06),Vector2(-2.84,-8.47),Vector2(2.38,-8.77),
	Vector2(1.97,-11.83),Vector2(-2.35,-12.51),Vector2(2.13,-14.2),
	Vector2(-2.21,-15.25),Vector2(-2.63,-15.61),Vector2(2.31,-16.73),
	Vector2(2.15,-19.11),Vector2(-2.25,-18.21),Vector2(2.76,-21.72)]
static func _brakes(mesh):
	mesh.brakes_start=mesh.point.size()
	for offset:Vector2 in BRAKES:
		var x:=Track.center_x(offset.y)+offset.x
		var p:=Vector3(x,-.016,offset.y)
		var side:=signf(offset.x)
		var sun:=.5+.5*sin(x*4.1-offset.y*.8)
		var hue:=Color("638136").lerp(Color("bd662a"),sun)
		for j in 3:
			var d:=Vector3(side*.55,0.,j-1.+.2*sin(x*3.7)).normalized()
			var span:=.69+.26*cos(x+offset.y*1.6+j*3.)
			var across:=d.cross(UP)
			var last:int=mesh.point.size()
			mesh._v(p,UP,hue.darkened(.67))
			for k in 4:
				var t:=(k+1)*.25
				var v:=p+(d*t*t+UP*t*(2.95-2.4*t))*span
				var n:=(UP+d*(t-.51)).normalized()
				var m:=Vector2(0.,t*.83)
				var tint:=hue.darkened(.43-.46*t)
				var joint:int=mesh.point.size()
				var spray:=across*span*(.087+.168*sin(PI*t))
				mesh._v(v,n,tint.lightened(.13),m)
				mesh._v(v-spray-d*.048,(n-across*.44).normalized(),tint,m)
				mesh._v(v+spray+d*.036,(n+across*.44).normalized(),tint,m)
				mesh._face(last,joint+1,joint)
				mesh._face(last,joint,joint+2)
				last=joint

# Break the straight edge where the flat turf meets the scree. One
# compact fan per two metres of margin, skipping the village gate, the
# den and the torch bases. Use the same anchors and colour drift for
# every phone profile. Nothing is planted on the deck or over a gate.
static func skirt(mesh,bank:int,rich:bool):
	_runners(mesh,bank,rich)
	if bank<0:_brakes(mesh)
	var south:=bank>0
	var rim:=9.12 if south else 11.13
	var depth:=20.1 if south else 24.1
	var stream:=RandomNumberGenerator.new()
	stream.seed=348851+bank
	for sign_x:int in [-1,1]:
		for j in (7 if south else 9):
			var z:=minf(7.65+2.*j+stream.randf_range(-.42,.42),depth-.61)
			if south and sign_x<0 and absf(z-12.)<2.42:continue
			if not south and sign_x<0 and (absf(z-10.05)<.41 or absf(z-16.83)<.41):z+=.51
			var root:=Vector2(sign_x*(rim-stream.randf_range(.045,.16)),z*bank)
			_colony(mesh,root,Vector3.RIGHT*sign_x,south,rich)
	for j in (9 if south else 11):
		var x:=-rim+1.13+2.*j+stream.randf_range(-.45,.45)
		if not south and absf(x-1.2)<3.79:continue
		var root:=Vector2(x,(depth-stream.randf_range(.07,.17))*bank)
		_colony(mesh,root,Vector3.BACK*bank,south,rich)

static func _colony(mesh,p:Vector2,out:Vector3,south:bool,rich:bool):
	mesh.woodline.append(p)
	var low:=Color("4c6e23") if south else Color("4b5424")
	var warm:=Color("9aa338") if south else Color("c17e36")
	var stem:=Vector3(p.x,-.021,p.y)
	var along:=out.cross(Vector3.UP)
	var mass:=.5+.5*sin(p.x*.86-p.y*.98)
	var dye:=low.lerp(warm,.23+.71*mass)
	var size:=.37+.29*mass
	# Broad sorrel leaves curl away from the stones. A dry margin
	# grows copper coloured seed cones; the orchard keeps new leaves.
	for i in 3:
		var d:=(-out+along*(i-1)*2.76).normalized()
		mesh._leaf(stem,d,size*(1.-.13*i),dye,.45,.62+.28*i)
	if not rich:return
	var bark:=Color("655536") if south else Color("674534")
	var joint:=stem+Vector3.UP*(.27+mass*.21)-out*.15
	var twig:=joint+Vector3.UP*size*.62+along*.15
	mesh._limb(PackedVector3Array([stem,joint,twig]),.033,.013,5,bark)
	for j in 5:
		var sign_d:=1. if j%2 else -1.
		var root:=stem.lerp(joint,.49+.22*j) if j<3 else joint.lerp(twig,.45*(j-2))
		var d:=(along*sign_d-out*.48).normalized()
		var blade:=size*(.92-.094*j)
		mesh._blade(root,d,blade,dye.darkened(.27-.054*j),.54,.55)
		# Match the midrib vertex at the second rib of _blade.
		var axis:=(d+Vector3.UP*.55).normalized()
		var crest:=root+(axis*.68+d.cross(Vector3.UP).cross(axis)*.015)*blade
		for k in [-1,1]:
			mesh._blade(crest,(d+out*k*.94).normalized(),blade*.52,dye.lightened(.067),.66,.23)
	var tip:=Color("df9061") if south else Color("cc9344")
	if mass>.36:
		mesh._limb(PackedVector3Array([twig,twig+Vector3.UP*.117]),.012,.006,4,bark)
		for j in 6:
			var direction:=Vector3(cos(j*2.4),0.,sin(j*2.4))
			mesh._blade(twig+Vector3.UP*.023*j,direction,.127-.01*j,tip,.32,.91)
	for j in 2:
		var foot:=stem+along*(.42 if j==1 else -.51)-out*.26
		mesh._cushion(foot,low,.44)
		mesh._sward(foot,.32,dye)
