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
			_log(true)
			for i in q:_husk(i,19)
			if q>1:_root(1,19)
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
			for i in q:_crust(i,Color("504750"))
			for i in q:_arc(i,true)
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
	for j in (4 if id==23 else 3):
		var f:=.33+.209*j
		var stem:=knee.lerp(tip,f)
		var side:=w*(1. if j%2==0 else -1.)
		var end:=stem+side*((.268 if id==23 else .17)-.022*j)+d*.072+UP*(.128 if id==23 else -.097)
		var rise:=stem.lerp(end,.47)+UP*.065
		_tri(stem,end,rise-d*.062,hair.darkened(.14),12)
		_tri(stem,end,rise+d*.053,hair,12)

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
			tint=Color("638b80")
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
		_tri(heel,back,stem,tint.lightened(.13))
		if id==11:_tri(heel,back,tip+UP*.03,Color("c5dcdf"),12)
	if id==16:_tri(end,end+w*.082,end+UP*.076,Color("d14b28"),12)

func _cypress(i:int):
	var d:=_d(STEP*i+.28)
	var w:=d.cross(UP)
	var root:=BED+d*.048
	var tint:=Color("5c8457")
	var end:=root+d*.163+UP*(.593-.036*i)
	var bend:=root.lerp(end,.41)+UP*.048
	_blade(root,bend,end,w*.043,w*.029,tint.darkened(.3))
	for j in 3:
		var stem:=bend.lerp(end,.09+.267*j)
		var side:=w*(1. if j%2==0 else -1.)
		var wing:=side*(.222-.039*j)*.79
		var ridge:=stem+wing+d*.065+UP*.121
		_tri(stem-d*.077,stem+d*.068,ridge,tint.darkened(.25))
		_tri(stem-d*.063,stem+UP*.048+d*.09,ridge+d*.068,tint)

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
			width=.099
			height=.27
		24:
			ink=Color("477e62")
			width=.19
			height=.086
		27:
			ink=Color("759342")
			width=.164
			height=.205
	if id==3 or id==13:
		_field_leaf(i,id,p,d,w,length,width,height,ink)
		return
	var mid:=p+d*length*.47+UP*height
	var peak:=p+d*length+UP*height*.53
	for j:float in [-1.,1.]:
		var edge:=mid+w*width*j-UP*.041
		var lip:=peak+w*width*j*(.63 if id in [24,27] else .09)
		_tri(p,mid,edge,ink.darkened(.16))
		_tri(edge,mid,lip,ink.lightened(.093+.087*j))
	_tri(mid-w*.014,mid+UP*.022+w*.016,peak,ink.lightened(.36))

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
	var tip:=p+d*.446+UP*(.371 if id==32 else .194)
	var ridge:=p.lerp(tip,.51)+UP*.107
	var tint:=Color("488e47") if id==4 else Color("5ba465")
	_blade(p,ridge,tip,w*.028,w*.02,tint)
	for j in 3:
		var from:=p.lerp(ridge,.72) if j==0 else ridge.lerp(tip,.386*j)
		for sign34:float in [-1.,1.]:
			var wing:=w*sign34*(.268-.057*j)
			var end:=from+wing+d*.048-UP*(.095 if id==32 else .067)
			_tri(from-d*.058,from+d*.055,end,tint.lightened(.093*j))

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

func _husk(i:int,id:int):
	var d:=_d(STEP*i+.33)
	var w:=d.cross(UP)
	var p:=BED+d*.078
	var end:=p+d*.178+UP*(.302+.097*cos(3.7*i)+(0.145 if id==12 else .0))
	var colour:=Color("db9747") if id==12 else Color("936243") if id==19 else Color("997044")
	_tri(p-w*.029,p+w*.029,end,colour.darkened(.29))
	for j in 3:
		var a:=_d(STEP*j+(i*1.53 if id==12 else 0.))
		var edge:=a.cross(UP)
		var tip:=end+a*(.296 if id==12 else .174)+UP*(.12 if id==27 else -.028 if id==19 else .076*cos(i*2.9+j*1.67))
		var bend:=end.lerp(tip,.49)+UP*.076
		if id==12:edge*=1.33
		_tri(end,bend-edge*.059,tip,colour.darkened(.12))
		_tri(end,bend+edge*.067,tip,colour.lightened(.24))

func _shelf(i:int):
	var d:=_d(.307)
	var w:=d.cross(UP)
	var base:=BED+d*(.19 if i==0 else -.25)+UP*.043
	var top:=base+UP*(.264-.057*i)+w*(.094-.185*i)
	var gills:=Color("d5d2a1")
	_tri(base-w*.037,base+w*.037,top,gills,12)
	_tri(base-d*.026,base+d*.026,top,gills.darkened(.16),12)
	var t:=Color("659e93") if i==0 else Color("88ad93")
	for j in 6:
		var a:=_d(TAU*j/6.)
		var b:=_d(TAU*(j+1)/6.)
		var r:=.178-.01*i
		var edge:=top+a*r-UP*(.057+a.x*.047)
		var next:=top+b*r-UP*(.057+b.x*.047)
		_tri(top,edge,next,t.lightened(.032*j),12)
		_tri(top-UP*.093,next,edge,gills.darkened(.11*(j%2)),12)

func _root(i:int,id:int):
	# Thick, cold splits below the burnt bark. No wind on rigid pieces.
	var d:=_d(STEP*i+.52)
	var w:=d.cross(UP)
	var p:=BED+d*.034
	var elbow:=p+d*.19+UP*(.309 if id==34 else .184)
	var end:=p+d*.41+UP*(.469 if id==34 else .067)
	var hue:=Color("85573b") if id==34 else Color("4c4443")
	var rigid:=12 if id==34 else 2
	var width:=.028 if id==34 else .084
	_tri(p-w*width,p+w*width,elbow,hue.darkened(.21),rigid)
	_tri(p+w*width,elbow,elbow+w*width,hue,rigid)
	_tri(elbow,elbow+w*width,end,hue.lightened(.12),rigid)
	for j in 3:
		var a:=elbow.lerp(end,.24*j)
		var side:=w*(1. if j%2==0 else -1.)
		var tip:=a+side*(.278-.036*j)+d*.087-UP*(.109 if id==30 else .036)
		_tri(a-d*.066,a+d*.053,tip,hue,rigid)
		var colour:=Color("c47631") if id==30 else Color("8f6f52")
		_tri(a+d*.039,tip,tip+UP*.073-side*.042,colour,rigid)
		if id==34:
			_tri(tip-d*.044,tip+d*.022,tip+UP*.097,Color("e3b65f"))

func _rosette(i:int,id:int):
	var d:=_d(STEP*i+.61)
	var lichen:=id==20
	var p:=BED+d*(.12 if i==0 else .194)
	var tint:=Color("b8ad5c") if lichen else Color("bbc8a6") if id==25 else Color("78933a")
	var top:=p+UP*(.121 if lichen else .154)
	for j in 5:
		var a:=_d(j*TAU/5.+i)
		var b:=_d((j+1)*TAU/5.+i)
		var r:=.242+.03*sin(2.*j)
		var edge:=p+a*r
		var next:=p+b*(.242+.03*sin(2.*((j+1)%5)))
		var tip:=top+a*.136+UP*(.038 if lichen else .066)
		_tri(edge,next,top,tint.darkened(.048*j))
		_tri(top,tip,edge+b*.083,tint.lightened(.14))
		if id==25:_tri(tip-a*.062,tip+b*.036,tip+UP*.113+a*.084,Color("f0efde"))

func _heather(i:int):
	var d:=_d(i*STEP+.43)
	var w:=d.cross(UP)
	var p:=BED+d*.035
	var tip:=p+UP*.342+d*.293
	var arch:=p.lerp(tip,.54)+UP*.097
	_blade(p,arch,tip,w*.029,w*.031,Color("649067"))
	for j in 5:
		var base:=arch.lerp(tip,.174*j)
		var side:=w*(1. if j%2 else -1.)
		var end:=base+side*(.213-.017*j)+UP*.06
		_tri(base-d*.054,base+d*.05,end,Color("976297"))
		_tri(end-d*.042,end+d*.06,base+side*.047+UP*.07,Color("c088bc"))

func _cane(i:int):
	var d:=_d(i*STEP+1.2)
	var w:=d.cross(UP)
	var p:=BED+d*.09
	var end:=p+UP*(.619-.093*i)+d*.144
	var stem:=p.lerp(end,.55)
	_blade(p,stem,end,w*.033,w*.023,Color("abb44f"))
	_tri(stem-d*.064,stem+d*.063,stem+UP*.066,Color("e2d69e"))
	for j in 2:
		var from:=stem.lerp(end,j*.45)
		var side:=w*(1. if j==0 else -1.)
		var tip:=from+side*.321-UP*(.137+.037*j)
		var joint:=from+side*.126+UP*.077
		_tri(from,joint-d*.076,joint+d*.058,Color("6e9b51"))
		_tri(joint-d*.076,joint+d*.058,tip,Color("8cb74b"))
