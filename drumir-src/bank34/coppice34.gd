extends "res://bank34/meadow34.gd"

# Each silhouette is made in metres, using one shared, opaque surface. Low
# fans should be visible beneath tall branches from the actual game camera.
# The anchored axes stay the same when the player changes the quality tier.
func _copse(id:int,q:int):
	match id:
		0: # clover flowers and broad, drooping oat ears
			for i in q+1:_spike(i,0)
			_flower(1)
		2: # hooked juniper boughs sitting over pale alluvium
			for i in q:_needle(i,2)
			_flake(0)
		3: # star-shaped ivy on the steps below the poppy
			for i in q+1:_fan(i,3)
			_poppy(0)
		4: # outstretched fronds framing lime litter
			for i in q:_fringe(i,4)
			for i in mini(q,2):_leaf(i+1,false)
		5: # veined leaves above the hazel stool
			_pillow(0,"cushion")
			for i in q:_sprout(i,5)
			_nut(1)
		6: # the clump fans out horizontally after flooding
			for i in mini(q,2):_cattail(i,false)
			for i in q+1:_sedge_arch(i)
		8: # low bilberry branches over a fallen trunk
			_log(false)
			for i in q:_sprout(i,8)
		9:
			for i in q:_salt_fork(i)
			for i in mini(q,2):_brine(i)
		11: # snow collects on the windward face of dwarf pines
			for i in mini(q,2):_needle(i,11)
			if q==3:_flake(0)
			_flake(1)
		12: # dry seeds collect around the waste tips
			_flake(0)
			_spire(2,"strawflower")
			for i in q:_husk(i,12)
		13:
			_flake(0)
			for i in q+1:_fan(i,13)
		14:
			_spire(0,"mallow")
			for i in q:_sprout(i,14)
		15: # broad, tilted shelf fungi growing on the trunk
			_log(true)
			for i in mini(q,2):_shelf(i)
		16:
			for i in mini(q,2):_needle(i,16)
			for i in mini(q,2):_crust(i,Color("9c8198"))
		17:
			_needle(0,17)
			for i in q:_thorn(i+1)
		18:
			for i in mini(q,2):_spire(i,"lily")
			if q==3:_leaf(4,false)
			for i in 3:_fan(i,18)
		19:
			# Use the same scour mask as the ribs in the ash. A fallen
			# trunk may be half buried without sinking its seed heads.
			_s.set_uv2(Vector2(9,2))
			_log(true)
			for i in q:
				_s.set_uv2(Vector2(8+i,0))
				_ash_fan(i)
			if q>1:
				_s.set_uv2(Vector2(11,1))
				_root(1,19)
		20:
			for i in q:_crust(i,Color("a19881"))
			for i in mini(q,2):_rosette(i,20)
		22:
			for i in mini(q,2):_heather(i)
			for i in q:_crust(i,Color("76a58e"))
		23:
			for i in q+2:_spike(i,23)
			_flake(1)
		24:
			for i in q+1:_fan(i,24)
			for i in mini(q,2):_cattail(i,true)
		25:
			_flake(0)
			for i in mini(q,2):_rosette(i,25)
			if q==3:_flake(2)
		26:
			_s.set_uv2(Vector2(11,1))
			for i in q:_crust(i,Color("504750"))
			for i in q:
				_s.set_uv2(Vector2(8+i,0))
				_cape_wrack(i)
		27:
			for i in q:_fan(i,27)
			for i in q:_husk(i,27)
		29:
			_flake(0)
			for i in q:_rosette(i+1,29)
		30:
			for i in mini(q,2):_root(i,30)
			if q==3:_flake(0)
			_flake(1)
		31:
			_spire(0,"thyme")
			for i in q:_spike(i,31)
		32:
			for i in q:_fringe(i,32)
			for i in mini(q,2):_disk(i+2,"sorrel")
		33:
			_pillow(0,"cushion")
			for i in q:_cane(i)
		34:
			_log(false)
			for i in mini(q,2):_root(i,34)
		35:
			for i in q:_cypress(i)
			_spire(2,"iris")
		_:
			_understory(id,q)

func _spike(i:int,id:int):
	var d:=_d(STEP*i+.44)
	var w:=d.cross(UP)
	var base:=BED+d*.042
	var tip:=base+UP*(.54+.069*cos(2.2*i))+d*.346
	var hair:=Color("e4cb8e")
	var straw:=Color("a4aa56")
	if id==23:
		tip+=UP*.134-d*.099
		hair=Color("d9df9e")
		straw=Color("8da66c")
	elif id==31:
		tip+=d*.071-UP*.14
		hair=Color("ffbf4e")
		straw=Color("c49440")
	var knee:=base.lerp(tip,.54)+UP*.131-d*.087
	_blade(base,knee,tip,w*.03,w*.018,straw)
	# Lime panicles turn up in pairs. Copper ears bend under their weight.
	for j in (4 if id==23 else 3):
		var side:=w*(1. if j%2==0 else -1.)
		var stem:=knee+side*.018 if j<2 else tip
		var reach:=(.36 if id==23 else .301 if id==31 else .226)-.046*j
		var end:=stem+side*reach+d*(.16 if j<2 else -.047)
		end+=UP*(.093-.018*j if id==23 else -.15+.017*j)
		if id==0:end+=UP*.064-d*.057
		var rise:=stem.lerp(end,.56)+UP*(.027 if id==23 else .116)
		_tri(stem,end,rise-d*.098,hair.darkened(.21),12)
		_tri(stem,end,rise+d*.085,hair,12)

func _needle(i:int,id:int):
	var d:=_d(STEP*i+.28)
	var w:=d.cross(UP)
	var root:=BED+d*.048
	var tint:=Color("648f68")
	var length:=.239
	var height:=.392-.058*i
	match id:
		2:
			height-=.082
			length=.288
			tint=Color("548f81")
		11:
			height=.178
			length=.355
			tint=Color("577675")
		16:
			height+=.058
			tint=Color("75904b")
		17:
			length=.41
			height=.243
			tint=Color("3e8257")
	var end:=root+d*length+UP*height
	var bend:=root.lerp(end,.41)+UP*.048
	# Attach the three boughs to the leader's knee and tip. Every pair
	# of faces shares a ridge, including the snow on a dwarf pine.
	var left:=bend-w*.029
	var right:=bend+w*.029
	_blade(root,bend,end,w*.043,w*.029,Color("796042"))
	for j in 3:
		var stem:=left if j==1 else (right if j==0 else end)
		var side:=w*(-1. if j==1 and id!=17 else 1.)
		var reach:=(.303-.026*j)*(1.+.117*sin(i*4.+j*3.7))
		var climb:=.06 if id==11 else (.184 if id==16 else .119)
		var ahead:=.119-.032*j
		if j==2 and id in [11,17]:ahead=-.078 if id==11 else -.19
		var tip:=stem+side*reach+d*ahead+UP*climb
		var ridge:=stem.lerp(tip,.61)+UP*(.043+.029*cos(i*2.7+j))
		var front:=ridge+d*.148-UP*.073
		var back:=ridge-d*.152-UP*.031
		var heel:=stem-d*.167-side*.04+UP*.016
		_tri(stem,tip,front,tint.darkened(.16))
		_tri(stem,tip,back,tint)
		if id==2:
			_tri(heel,back,stem,Color("b6cda2"),12)
		else:
			_tri(heel,back,stem,tint.lightened(.13))
		if id==11:_tri(heel,back,tip+UP*.03,Color("c5dcdf"),12)
	if id==16:_tri(end,end+w*.082,end+UP*.076,Color("d14b28"),12)

func _cypress(i:int):
	var d:=_d(STEP*i+.28)
	var w:=d.cross(UP)
	var root:=BED+d*.048
	var tint:=Color("5c8457")
	var end:=root+d*.245+UP*(.593-.036*i)
	var bend:=root.lerp(end,.41)+UP*.048
	_blade(root,bend,end,w*.043,w*.029,tint.darkened(.3))
	for j in 3:
		var side:=w*(1. if j%2==0 else -1.)
		var stem:=bend+side*.029 if j<2 else end
		var sprig:=stem+side*(.342-.088*j)+d*(.084 if j<2 else .092)+UP*(.238-.043*j)
		var ridge:=stem.lerp(sprig,.5)-UP*.08
		_tri(stem,ridge-d*.129,sprig,tint.darkened(.29))
		_tri(stem,ridge+d*.146,sprig,tint.lightened(.064*j))

# A folded ribbon from mud to the hooked end. Alternate the steep and
# fallen stems, keeping a broad canopy on the first two at medium quality.
func _sedge_arch(i:int):
	var d:=_d(STEP*i+.79)
	var w:=d.cross(UP)
	var rise:=.5+.5*cos(i*3.42)
	var foot:=BED+d*.052
	var knee:=foot+d*.222+UP*(.242+.184*rise)
	var tip:=foot+d*(.501-.126*rise)-w*.063+UP*(.087+.164*rise)
	_blade(foot,knee,tip,w*.046,(w+d*.317)*.081,Color("81973c").lerp(Color("389478"),rise))

func _salt_fork(i:int):
	var d:=_d(STEP*i+.5)
	var w:=d.cross(UP)
	var foot:=BED+d*.04
	var fork:=foot+d*.109+UP*(.179+.045*cos(3.2*i))
	var end:=fork+d*.199+UP*(.198-.036*i)
	# Shared central rib keeps both branches attached under the wind.
	var leaf:=Color("6d9d6c")
	for sign34:float in [-1.,1.]:
		var arm:=w*sign34
		var base:=fork+arm*.062
		var tip:=fork+arm*(.251+.021*i)+d*.102+UP*(.073+.039*sign34)
		_point(foot,UP,leaf.darkened(.33),10)
		_point(base,UP,leaf,10)
		_point(end,UP,leaf.lightened(.08),10)
		var lower:=tip-d*.095
		var upper:=tip+d*.091
		var facing:=(UP+arm*.43).normalized()
		var green:=Color("9fc264")
		var warm:=Color("d9a14d")
		_point(base,facing,Color("759953"),12)
		_point(lower,facing,green,12)
		_point(upper,facing,warm,12)
		_point(lower,facing,green,12)
		_point(upper,facing,warm,12)
		_point(tip+UP*.121+arm*.04,facing,Color("c57a3d"),12)
	var knob:=end+UP*.035+d*.062
	var tip:=end+UP*.106+d*.048
	_tri(end,knob-w*.072,tip,Color("ae552c"),12)
	_tri(end,knob+w*.072,tip,Color("d67d32"),12)

func _fan(i:int,id:int):
	var d:=_d(STEP*i+.94)
	var w:=d.cross(UP)
	var p:=BED+d*.025
	var height:=.154+.031*sin(i*4.6)
	var length:=.407
	var width:=.147
	var ink:=Color("5d913e")
	match id:
		3:
			ink=Color("41774d")
			height=.093
		13:
			ink=Color("a4b769")
			width=.249
			length=.475
			height=.26
		18:
			ink=Color("698f47")
			width=.128
			height=.304
		24:
			ink=Color("477e62")
			width=.229
			height=.101
		27:
			ink=Color("759342")
			width=.205
			height=.243
	if id==3 or id==13:
		_field_leaf(i,id,p,d,w,length,width,height,ink)
		return
	# One raised rib, five triangles. A pointed blade under the lilies,
	# a cupped pad over marsh water and a curling shield in the uplands.
	var side:=w*width
	var fold:=p+d*.247+UP*(height+.031*sin(4.5*i))
	var tip:=p+d*(.46 if id==24 else .507)+UP*height*(1.12 if id==18 else .61)
	var heel:=fold-d*.132-side-UP*(height*.31)
	var lip:=fold+d*(.163 if id==24 else .084)-side*.84-UP*(height*.19)
	var right:=fold+d*(.151 if id==24 else .044)+side*1.11-UP*(height*.25)
	if id==24:tip-=d*.084
	if id==27:heel-=d*.089
	var margin:=[p,heel,lip,tip,right]
	var pigments:=[ink.darkened(.4),ink.darkened(.11),ink.lightened(.094),ink.lightened(.2),ink]
	var axis:=(UP-d*height).normalized()
	for j in 5:
		for k in [j,(j+1)%5]:
			_point(margin[k],(axis+(margin[k]-fold)*1.6).normalized(),pigments[k],10)
		_point(fold,axis,ink.lightened(.24),10)

func _field_leaf(i:int,id:int,p:Vector3,d:Vector3,w:Vector3,length:float,width:float,height:float,ink:Color):
	# A continuous five-segment margin. The previous pair of triangles
	# met only at the stem and left daylight through the central vein.
	var side:=w*width*(1.+.131*sin(i*4.3))
	var mid:=p+d*length*.47+UP*height
	var peak:=p+d*length+UP*(height*(1.21 if id==13 else .53))
	var tip:=peak+UP*(.022+.027*cos(i*4.))
	if id==3:tip+=d*.093
	var near:=mid-d*(.119 if id==3 else .095)-UP*.046
	var outer:=peak-d*(.138 if id==3 else .071)
	var left:=near-side
	var span:=1.29 if id==3 else .91
	var a:=outer-side*span-UP*.034
	var b:=outer+side*span+UP*.024
	var fold:=mid+UP*.041
	var margin:=[p,left,a,tip,b]
	var pigments:=[ink.darkened(.39),ink.darkened(.1),ink.lightened(.08),ink.lightened(.175),ink.lightened(.096)]
	var axis:=(UP-d*height).normalized()
	for j in 5:
		for k in [j,(j+1)%5]:
			var normal:Vector3=(axis+(margin[k]-fold)*1.48).normalized()
			_point(margin[k],normal,pigments[k],10)
		_point(fold,axis,ink.lightened(.22),10)

func _fringe(i:int,id:int):
	var d:=_d(STEP*i+.53)
	var w:=d.cross(UP)
	var p:=BED+d*.026
	var tip:=p+d*.497+UP*(.439 if id==32 else .194)
	var ridge:=p.lerp(tip,.47)+UP*.096
	var tint:=Color("488e47") if id==4 else Color("5ba465")
	_blade(p,ridge,tip,w*.044,w*.035,tint)
	# Opposite sets of pinnae sweep past one another along the spine.
	for sign34:float in [-1.,1.]:
		var side:=w*sign34
		var from:=ridge+side*.035
		var low:=from+side*.338-d*.136-UP*.114
		var high:=from+side*.271+d*.136+UP*(.029 if id==32 else -.063)
		var cleft:=from+side*.121+d*.054-UP*.031
		_tri(from,low,cleft,tint.darkened(.18))
		_tri(from,cleft,high,tint)
		_tri(from,tip,high,tint.lightened(.136))

func _sprout(i:int,id:int):
	var d:=_d(STEP*i+.08)
	var w:=d.cross(UP)
	var stem:=BED+d*.086
	var top:=stem+d*.24+UP*(.27 if id==8 else .39)
	var bend:=stem.lerp(top,.46)+UP*.056
	var hue:=Color("96a740") if id==8 else Color("519955") if id==14 else Color("719e45")
	# Hazel spreads low, bilberry droops over fallen wood, and hollyhock
	# leaves turn upwards on the last joint. The three lobes spread at
	# different angles instead of lying in parallel planes.
	_tri(stem-w*.018,stem+w*.018,bend,Color("774625"))
	_tri(bend,bend+w*.03,top,hue)
	for j in 3:
		var leaf:=bend if j==0 else top
		var side:=_d(STEP*(i+j)+.45)
		var span:=side.cross(UP)
		var width:=.138 if id==5 else (.099 if id==8 else .152)
		var reach:=.303-.021*j+.03*sin(i*5.+j)
		var rise:=-.106 if id==8 else .118 if id==14 else -.049
		var tip:=leaf+side*reach+UP*(rise+.047*sin(i*4.81+j*5.))
		var mid:=leaf.lerp(tip,.48)+UP*(.074+.014*j)
		_tri(leaf,tip,mid-span*width,hue.darkened(.19))
		_tri(leaf,tip,mid+span*width*.94+UP*.031,hue.lightened(.046*j))
	if id==8:
		var keel:=top+UP*.088
		_tri(top,top-w*.051+UP*.029,keel,Color("55457c"),12)
		_tri(top,top+d*.054+UP*.033,keel,Color("8275bd"),12)

# A spent seed head beside scorched wood. The papery valves split at
# unequal heights, facing both sides of the log, with ash on the ridges.
func _ash_fan(i:int):
	var d:=_d(STEP*i+1.69)
	var w:=d.cross(UP)
	var p:=BED+d*.064
	var joint:=p+d*.095+UP*(.354+.079*cos(i*3.5))
	_tri(p-w*.047,p+w*.047,joint,Color("69493e"))
	for j in 3:
		var arm:=_d(STEP*i+1.54+(j-1)*1.92)
		var side:=arm.cross(UP)
		var end:=joint+arm*(.39+.036*cos(j*3.1+i))-UP*(.128+.066*j)
		var rib:=joint.lerp(end,.52)+UP*(.102-.024*j)
		var shell:=Color("9d6544").lerp(Color("867470"),.28*j)
		_tri(joint,rib-side*.139-UP*.088,end,shell.darkened(.2))
		_tri(joint,rib+side*.17,end,shell.lerp(Color("e4cd97"),.68-.16*j),12)

# Stranded bladderwrack. A copper ribbon curls back over the basalt,
# with two folded forks rising from the edges of its broadest section.
func _cape_wrack(i:int):
	var d:=_d(STEP*i+.46)
	var w:=d.cross(UP)
	var root:=BED+d*.042
	var arch:=root+d*.173+UP*(.243+.057*sin(i*4.7))
	var end:=root+d*.469-w*.127+UP*.076
	var span:=w*.172
	var tint:=Color("987345").lerp(Color("817741"),.5*i)
	_blade(root,arch,end,w*.089,span,tint)
	for sign34:float in [-1.,1.]:
		var start:=arch+span*sign34
		var fork:=start+w*.303*sign34-d*(.169+.104*sign34)+UP*(.06*sign34-.049)
		var fold:=start.lerp(fork,.53)+UP*.096
		_tri(start,fork,fold-d*.173-UP*.084,tint.darkened(.24))
		_tri(start,fold+d*.162,fork,Color("c39756").lerp(tint,.39*i))

func _husk(i:int,id:int):
	var d:=_d(STEP*i+.33)
	var w:=d.cross(UP)
	var p:=BED+d*.078
	var end:=p+d*.178+UP*(.302+.097*cos(3.7*i)+(0.145 if id==12 else .0))
	var colour:=Color("db9747") if id==12 else Color("997044")
	_tri(p-w*.029,p+w*.029,end,colour.darkened(.29))
	for j in 3:
		var a:=_d(STEP*j+i*1.53)
		var edge:=a.cross(UP)
		var tip:=end+a*(.296 if id==12 else .274)+UP*(.12 if id==27 else .076*cos(i*2.9+j*1.67))
		var bend:=end.lerp(tip,.49)+UP*.076
		edge*=1.33 if id==12 else 1.63
		_tri(end,bend-edge*.059,tip,colour.darkened(.12))
		_tri(end,bend+edge*.067,tip,colour.lightened(.24))

func _shelf(i:int):
	var d:=_d(.307)
	var w:=d.cross(UP)
	var base:=BED+d*(.19 if i==0 else -.25)
	var top:=base+UP*(.264-.057*i)+w*(.094-.185*i)
	var gills:=Color("d5d2a1")
	_tri(base-w*.037,base+w*.037,top,gills,12)
	_tri(base-d*.026,base+d*.026,top,gills.darkened(.16),12)
	var t:=Color("659e93") if i==0 else Color("88ad93")
	for j in 6:
		var a:=_d(TAU*j/6.)
		var b:=_d(TAU*((j+1)%6)/6.)
		var r:=.239-.012*i
		var edge:=top+a*r-UP*(.057+a.x*.047)
		var next:=top+b*r-UP*(.057+b.x*.047)
		_tri(top,edge,next,t.lightened(.032*j),12)
		_tri(top-UP*.093,next,edge,gills.darkened(.11*(j%2)),12)

func _root(i:int,id:int):
	# A split stump on the ash beds. The live fork carries three buds.
	# Charred limbs stay rigid, including their exposed amber heartwood.
	var d:=_d(STEP*i+.52)
	var w:=d.cross(UP)
	var p:=BED+d*.034
	var elbow:=p+d*.199+UP*(.308 if id==34 else .224)
	var end:=p+d*.44+UP*(.469 if id==34 else .097)
	var hue:=Color("85573b") if id==34 else Color("4c4443")
	var rigid:=10 if id==34 else 2
	var width:=.044 if id==34 else .103
	var left:=elbow-w*width
	var right:=elbow+w*width
	_tri(p-w*width,p+w*width,left,hue.darkened(.21),rigid)
	_tri(p+w*width,left,right,hue,rigid)
	_tri(left,right,end,hue.lightened(.12),rigid)
	for j in 3:
		var a:=left if j==0 else right if j==1 else end
		var side:=w*(1. if j==1 else -1.)
		var tip:=a+side*(.307-.025*j)+d*(.068 if j<2 else -.099)
		tip+=UP*(.091 if id==34 else -.153 if id==30 else -.076)
		var ridge:=a.lerp(tip,.61)+UP*.044
		var colour:=Color("c47631") if id==30 else Color("8f6f52")
		_tri(a,ridge-d*.108,tip,hue,rigid)
		_tri(a,ridge+d*.081,tip,colour,rigid)
		if id==34:
			_tri(tip,tip-d*.074+UP*.071,tip+UP*.124+side*.04,Color("e3b65f"),12)

func _rosette(i:int,id:int):
	var d:=_d(STEP*i+.61)
	var lichen:=id==20
	var p:=BED+d*(.12 if i==0 else .194)
	var tint:=Color("b8ad5c") if lichen else Color("bbc8a6") if id==25 else Color("78933a")
	var top:=p+UP*(.121 if lichen else .154)
	# Alternate rooted valleys with raised scallops. Each lobe shares its
	# complete sides with both neighbours, even across the closing seam.
	for j in 5:
		var a:=_d(j*TAU/5.+i)
		var b:=_d(((j+1)%5)*TAU/5.+i)
		var ray:=(a+b).normalized()
		var edge:=p+a*.289
		var next:=p+b*.289
		var tip:=p+ray*(.354+.013*sin(j*3.4+i))+UP*(.089 if lichen else .174+.055*cos(j*2.8))
		_tri(edge,top,tip,tint.darkened(.17+.023*j))
		_tri(tip,top,next,tint.lightened(.13))
		if id==25:_tri(tip,tip-ray*.091+UP*.048,tip+UP*.144,Color("f0efde"),12)

func _heather(i:int):
	var d:=_d(i*STEP+.43)
	var w:=d.cross(UP)
	var p:=BED+d*.035
	var tip:=p+UP*.381+d*.366
	var arch:=p.lerp(tip,.47)+UP*.097
	_blade(p,arch,tip,w*.042,w*.037,Color("649067"))
	for j in 5:
		var side:=w*(1. if j%2 else -1.)
		var base:=arch+side*.037 if j<2 else tip
		var end:=base+side*(.313-.031*j)+d*(-.084 if j<2 else .059 if j<4 else -.097)+UP*(.048+.025*j)
		var fold:=base.lerp(end,.56)+UP*.067
		_tri(base,fold-d*.114,end,Color("855685"),12)
		_tri(base,fold+d*.096,end,Color("c88fbe"),12)

func _cane(i:int):
	var d:=_d(i*STEP+1.2)
	var w:=d.cross(UP)
	var p:=BED+d*.09
	var end:=p+UP*(.619-.093*i)+d*.144
	var stem:=p.lerp(end,.55)
	var joint:=w*.023
	_blade(p,stem,end,w*.033,joint,Color("abb44f"))
	_tri(stem-joint,stem+joint,stem+UP*.066+d*.09,Color("e2d69e"))
	for j in 2:
		var from:=stem+joint if j==0 else end
		var side:=w*(1. if j==0 else -1.)
		var tip:=from+side*.423+d*.097-UP*(.167+.037*j)
		var bend:=from+side*.19+UP*.096
		_tri(from,bend-d*.142,bend+d*.108,Color("6e9b51"))
		_tri(bend-d*.142,bend+d*.108,tip,Color("8cb74b"))
