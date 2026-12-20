extends RefCounted

# Every height is in metres above the undisturbed ground. A tile includes
# a one-sample halo for normals. The same samples drive both the indexed
# triangles and the actor's feet, including exactly on a streaming seam.
const Geo=preload("res://wild/geo.gd")
const SIZE=27
const EDGE=36
const CELLS=48.
const STEP=2.
const MAX_TILES=54
var geo:=Geo.new()
var _cache:={}
var _recent:=Vector2i(9999,9999)
var _tile:Tile

class Tile:
	var h:=PackedFloat32Array()
	var land:=PackedByteArray()
	var geology:=PackedByteArray()
	var coast:=false
	var origin:=Vector2.ZERO

	func sample(p:Vector2)->float:
		var local:=(p-origin)*.5+Vector2(13.,13.)
		var ix:=clampi(floori(local.x),0,25)
		var iz:=clampi(floori(local.y),0,25)
		var i:=iz*27+ix
		var u:=local.x-ix
		var v:=local.y-iz
		# The renderer uses the NW-SE diagonal, never bilinear patches.
		if u>v:return h[i]*(1.-u)+h[i+1]*(u-v)+h[i+28]*v
		return h[i]*(1.-v)+h[i+27]*(v-u)+h[i+28]*u

	func normal(i:int)->Vector3:
		return Vector3(h[i-1]-h[i+1],4.,h[i-27]-h[i+27]).normalized()

func elevation(p:Vector2)->float:
	var k:=Vector2i(floori((p.x+24.)/CELLS),floori((p.y+24.)/CELLS))
	if k!=_recent:
		_tile=tile(k)
		_recent=k
	return _tile.sample(p)

func tile(k:Vector2i)->Tile:
	if _cache.has(k):return _cache[k]
	if _cache.size()>=MAX_TILES:_cache.erase(_cache.keys()[0])
	var result:=_build(k)
	_cache[k]=result
	return result

# All nine region labels refer to the centres used by the streamer. Evaluate
# each province's own field in world space before blending, not afterwards.
# This keeps strata and the long dune crests continuous across chunk edges.
func _build(k:Vector2i)->Tile:
	var t:=Tile.new()
	t.origin=Vector2(k)*CELLS
	t.land.resize(SIZE*SIZE)
	t.h.resize(SIZE*SIZE)
	t.geology.resize(25*25*4)
	var areas:=PackedInt32Array()
	for iz in range(-1,2):
		for ix in range(-1,2):areas.append(geo.region(t.origin+Vector2(ix,iz)*CELLS))
	var dry:=PackedByteArray()
	var stride:=EDGE+1
	dry.resize(stride*stride)
	var inland:=true
	for j in stride:
		for i in stride:
			var p:=t.origin+Vector2(i*STEP-EDGE,j*STEP-EDGE)
			var solid:=geo.land(p)
			dry[j*stride+i]=int(solid)
			if not solid:inland=false
	var centre:=areas[4]
	for j in SIZE:
		var z:=(j-13)*STEP
		var other_z:=signi(int(z))*3
		var wz:=smoothstep(16.,32.,absf(z))
		for i in SIZE:
			var x:=(i-13)*STEP
			var other_x:=signi(int(x))
			var wx:=smoothstep(16.,32.,absf(x))
			var p:=t.origin+Vector2(x,z)
			var n:=j*SIZE+i
			var index:=(j+5)*stride+i+5
			t.land[n]=dry[index]
			if dry[index]==0:
				t.coast=true
				continue
			var profile:=_field(p,centre)
			var east:=areas[4+other_x]
			if wx>0. and east!=centre:profile=profile.lerp(_field(p,east),wx)
			var south:=areas[4+other_z]
			var corner:=areas[4+other_x+other_z]
			if wz>0. and (south!=centre or corner!=east):
				var second:=_field(p,south)
				if wx>0. and corner!=south:second=second.lerp(_field(p,corner),wx)
				profile=profile.lerp(second,wz)
			if not inland:profile.x*=_coast(dry,index,stride)
			t.h[n]=profile.x
			if i>0 and i<26 and j>0 and j<26:
				var offset:=((j-1)*25+i-1)*4
				t.geology[offset]=roundi(255.*profile.y)
				t.geology[offset+1]=roundi(255.*profile.z)
				t.geology[offset+2]=roundi(255.*maxf(0.,profile.w))
				t.geology[offset+3]=roundi(255.*maxf(0.,-profile.w))
	return t

# Five 2 m rings leave level footing at all land/boat transitions and piers.
func _coast(dry:PackedByteArray,index:int,stride:int)->float:
	for k in range(1,6):
		for d in range(-k,k+1):
			if not dry[index+k*stride+d] or not dry[index-k*stride+d] or not dry[index+d*stride+k] or not dry[index+d*stride-k]:
				return smoothstep(3.,6.,float(k))
	return 1.

static func channel(x:float)->float:
	return sin(x*.076)*3.+sin(x*.146)*1.4

# A broad wash with high northern cliffs and a cut-down southern rim.
# Side gullies break up the benches and provide gentle routes to the mesa.
static func _ravine(x:float,z:float)->float:
	var signed_distance:=z-channel(x)
	var d:=absf(signed_distance)
	var rough:=sin(x*.187+.61*sin(z*.41))*.82+sin(x*.52)*.34
	var toe:=2.94+rough*.61
	var gap:=smoothstep(.03,.57,absf(sin(x*.046+.21)))
	var cap:=smoothstep(toe+4.68,toe+7.46,d)
	var shoulder:=smoothstep(toe,toe+2.85,d)
	var high:=smoothstep(11.,24.,d)
	var bluffs:=(.63+.24*sin(x*.151)+.13*sin(z*.34))*high
	var rise:=shoulder*4.18+cap*3.34+bluffs*2.26
	if signed_distance>0.:rise*=.406
	return .09+.046*sin(x*.31)+rise*(.24+gap*.76)

# Repeated transverse ridges with a long windward face and short slip face.
static func _dunes(x:float,z:float)->float:
	var u:=x*.173+z*.312+sin(x*.112-z*.064)*1.37+sin(z*.16)*.43
	var v:=z*.072-x*.086
	var dune:=.487+.448*sin(u)+.146*sin(2.*u+.26)
	var dune_size:=2.65+sin(v)*.73+.31*sin(z*.083)
	return .157+dune_size*maxf(0.,dune)+.53*(1.+sin(v+sin(u)*.38))

# Return height, sand weight, terracotta weight and exposed bedrock.
func _field(p:Vector2,n:int)->Vector4:
	var d:=p-geo.anchors[n]
	var x:=d.x
	var z:=d.y
	var r:=d.length()
	var rise:=smoothstep(17.5,31.,r)
	if n==10:return Vector4(_ravine(x,z)*rise,0.,1.,0.)
	if n==7:return Vector4(_dunes(x,z)*rise,1.,0.,0.)
	var a:=sin(.127*x+.071*z+.62*sin(z*.142)+n*.31)
	var b:=sin(.066*x-.148*z+.76*cos(x*.093)+n)
	var c:=sin(.243*x-.152*z+.51*sin(z*.196))
	var hills:=(a*.51+b*.34+c*.15+1.)*.5
	var ridge:=absf(a*.76+b*.24)
	var h:=0.
	var stone:=0.
	match n:
		0:h=.27+hills*.73
		1:h=.46+pow(hills,1.32)*4.72
		2:h=1.32*smoothstep(.28,.62,hills)+.93*ridge
		3:h=.51*ridge+.76*hills
		4:h=1.8*hills+.24*ridge
		5:h=.66*ridge+2.27*hills*hills
		6:h=3.57*smoothstep(3.,19.,absf(x+sin(z*.127)*4.))*(.58+.42*hills)
		8:h=1.82*hills+.55*absf(c)
		9:h=.19*hills
		11:h=4.31*pow(ridge,1.37)+.71*hills
		12:h=smoothstep(.22,.33,hills)+1.38*smoothstep(.53,.63,hills)+1.32*smoothstep(.73,.81,hills)
		13:h=1.11*ridge+2.63*pow(hills,2.)
		14:h=.75*hills
		15:
			# Furrowed roots and sheltered basins below the black canopy.
			h=2.31*smoothstep(.23,.71,ridge)+.41*absf(c)
			stone=-1.
		16:h=.51*ridge+1.69*smoothstep(.31,.68,hills)
		17:h=smoothstep(3.,15.,absf(z-3.*b))*(1.9+1.33*ridge)
		18:h=1.87*smoothstep(.23,.76,hills)+.76*ridge
		19:h=.48*ridge+.89*hills
		20:h=.75+.68*cos(r*.36)+.42*hills
		21:h=.27*hills
		22:h=1.67*hills
		23:h=1.76*ridge+.47*hills
		24:h=.44*hills
		25:h=2.54*hills+.85*ridge
		26:h=2.78*smoothstep(.18,.86,hills)
		27:h=1.31*smoothstep(.25,.57,hills)+.83*ridge
		28:h=1.17*hills+.29*sin(.43*z)
		29:h=2.16*pow(ridge,1.21)+.94*hills
		30:h=2.83*smoothstep(.12,.79,ridge)+.56*absf(c)
		31:h=1.29*hills+.19*ridge
		32:h=2.21*hills*hills+.48*ridge
		33:h=1.48*smoothstep(.19,.39,hills)+1.42*smoothstep(.65,.85,hills)
		34:h=2.86*ridge+.72*hills
		35:h=.64*ridge+1.46*smoothstep(.32,.71,hills)
	if n in [1,2,6,11,12,13,17,22,23,25,26,27,29,30,33,34]:stone=1.
	if Geo.BIOMES[n] not in [1,2,3,10,11]:
		var river:=9.2+sin(p.x*.074)*8.6+sin(p.x*.271)*1.2+sin(p.x*.015)*17.
		h*=smoothstep(5.7,15.,absf(fposmod(p.y-river+42.,84.)-42.))
	return Vector4(maxf(0.,h)*rise,0.,0.,stone)
