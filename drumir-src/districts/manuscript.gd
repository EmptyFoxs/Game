extends "res://districts/workshops.gd"

# Six places from the novels. Large street pieces share the protected
# foundations of Procession. The interactive relic and doors stay in place.
const TownPlans=preload("res://districts/plans.gd")
const SQUARES=[0,3,14,16,18,35]
const AZURE=Color("4aaafb")
const ICEBLUE=Color("abfaff")
const SLATE=Color("2f2044")
const AMETHYST=Color("8749ab")
const TILE_RED=Color("b64429")
const LIMESTONE=Color("ead7a6")

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	if kind not in ["monuments","wards"]:return super.build(palette,theme,kind)
	_local(palette,theme,kind)
	var half:float=TownPlans.PLANS[province][3]
	if kind=="wards":
		_shields(half)
	else:
		match province:
			0:_upper_city(half)
			3:_fallen_guardians(half)
			14:_guild_arcade(half)
			16:_drow_exchange(half)
			18:_sanctuary(half)
			35:_stone_sentinels(half)
	return finish()

# Ясный город. The blue towers and the beacon rise above the ordinary
# merchants' timber awnings, like the view from the gate in book I, ch. 6.
func _azure_spire(p:Vector3,scale:float):
	var old:=start(p,0.,scale)
	band(0,0,0,1.049,.214,IVORY,STONE,10)
	ring(0,0,.214,1.,.511,.686,IVORY,STONE,10)
	band(0,0,.511,.734,.106,BRASS,METAL,10)
	ring(0,0,.62,.511,1.793,.431,Color("288abd"),GLASS,10)
	for i in 10:
		var a:=i*TAU/10
		var v:=polar(0,.589,0,.642,a)
		var crown:=polar(0,1.936,0,.631,a)
		rod(v,crown,.093,IVORY,STONE,6)
		for s in S:rod(v.lerp(crown,.63),polar(0,1.776,0,.617,a+s*PI/10),.052,BRASS,METAL)
		if i%2==0:jewel(v.x,1.169,v.z,.086,ICEBLUE,LIGHT)
	band(0,0,1.798,.886,.163,BRASS,METAL,10)
	ring(0,0,1.963,.995,2.628,.537,AZURE,TILE,10)
	ring(0,0,2.628,.537,4.366,.041,AZURE,TILE,10)
	for i in 5:
		var a:=i*TAU/5
		var mid:=polar(0,2.628,0,.548,a)
		rod(polar(0,1.963,0,.995,a),mid,.041,BRASS,METAL)
		rod(mid,Vector3(0,4.451,0),.034,BRASS,METAL,4,.013)
	band(0,0,2.602,.573,.076,IVORY,STONE,10)
	jewel(0,4.367,0,.152,ICEBLUE,LIGHT)
	frame=old

func _upper_city(half:float):
	for s in S:
		var p:=Vector3(s*(half+.523),0,-1.271)
		ring(p.x,p.z,0,.382,3.108,.267,IVORY,STONE,8)
		for j in 4:band(p.x,p.z,.117+j*.781,.428,.113,BRASS,METAL,8)
		ring(p.x,p.z,2.43,.289,2.978,.799,IVORY,STONE,8)
		_azure_spire(p+Vector3.UP*2.956,.663 if s<0 else .589)
	# Suspended beacon, with open metal petals around the central lens.
	var center:=Vector3(0,2.624,0)
	band(0,0,2.411,.416,.134,BRASS,METAL,8)
	jewel(0,3.061,0,.399,ICEBLUE,LIGHT)
	for j in 8:
		var p:=polar(0,3.037,0,.612,j*TAU/8)
		rod(center-Vector3.UP*.299,p,.086,BRASS,METAL,6,.042)
		rod(p,center+Vector3.UP*1.164,.044,BRASS,METAL,5,.011)
		jewel(p.x,p.y,p.z,.091,AZURE,LIGHT)

# One transparent pass for the bubbles or the teleportation spell.
# UV.x selects the effect in sky_wards.gdshader.
func _shields(half:float):
	if province==16:
		ring(0,0,.151,1.133,.151,2.071,Color(.47,.69,1.,.427),0,32)
		for i in 3:
			ring(.0,.0,.613,.713+i*.176,2.981,.439+.193*i,Color(.332,.763,1.,.099),0,16)
		return
	for s in S:
		var r:=2.832 if s<0 else 2.513
		for j in 16:
			var a:=(j-5)*PI/22.
			var b:=a+PI/22.
			var c:=Color("58ceff").lerp(Color("eca6ee"),.5+.5*sin(a*6.))
			c.a=.091+.116*pow(sin(a*4.),4.)
			ring(s*(half+.523),-1.271,3.635+r*sin(a),r*cos(a),3.635+r*sin(b),r*cos(b),c,GLASS,32)
		var edge:=Color(.52,.974,1.,.136)
		for j in 32:
			var a:=j*TAU/32
			var b:=a+TAU/32
			var p:=polar(s*(half+.523),3.635+r*.374,-1.271,r*.931,a)
			var q:=polar(s*(half+.523),p.y,-1.271,r*.931,b)
			rod(p,q,.023,edge,METAL)
	for j in 10:
		var c:=Color(.34,.92,1.,.119-.011*j)
		ring(0,0,3.1+j*.62,.116+.044*j,3.72+j*.62,.16+.044*j,c,1,16)
		ring(0,0,3.1+j*.62,.036,3.72+j*.62,.036,Color(.693,.901,1.,.421-.043*j),1,8)

func _arch():
	super._arch()
	if province!=0:return
	# Above the guard arch, between the two smaller blue turrets.
	box(0,5.964,0,3.319,1.926,1.612,IVORY)
	for j in 3:
		var x:=(j-1.)*.921
		for s in S:
			box(x,6.042,s*.817,.437,.812,.048,BEAM,WOOD)
			box(x,6.042,s*.857,.332,.698,.031,FIRE,GLASS)
			box(x,6.042,s*.887,.042,.724,.034,BEAM,WOOD)
	box(0,6.978,0,3.661,.243,1.936,BEAM,WOOD)
	for s in S:
		box(0,7.166,s*.777,3.563,.213,.371,LIMESTONE)
		for j in 6:box((j-2.5)*.627,7.418,s*.777,.383,.339,.376,IVORY)
		box(s*1.573,7.331,0,.383,.493,.451,IVORY)
		var x:float=5.45*s
		# Outside the wall, next to the gate rather than on the exit path.
		box(x,.534,-2.47,2.792,1.081,1.216,OAK,WOOD)
		for k in S:rod(Vector3(x+1.226*k,0,-2.47),Vector3(x+1.226*k,2.421,-2.47),.081,BEAM)
		for j in 8:
			var u:=x+(j-4)*.36
			face([Vector3(u,2.092,-1.426),Vector3(u+.36,2.092,-1.426),Vector3(u+.36,2.732,-3.221),Vector3(u,2.732,-3.221)],ROSE if j%2 else IVORY,CLOTH)
			jewel(u+.13,1.152,-2.474,.189,BRASS if j%3 else ROSE)

# Потерянный город. The eastern end of the vault has fallen away.
func _remnant():
	super._remnant()
	if province!=3:return
	# Echo the actual temple on the small plinth. Leave the broken
	# front column and the eyes of the Black Death exposed.
	for s in S:
		var x:float=.579*s
		band(x,-.632,.054,.163,2.543,STONE_GREY,STONE,7)
		rod(Vector3(x,2.128,-.632),Vector3(x*.518,2.751,.171),.139,LIMESTONE,STONE,7)
		box(x,2.512,-.563,.449,.131,.451,BRASS,METAL)
	band(0,-.221,2.534,1.137,.236,LIMESTONE,STONE,12)
	_gilded_dome(Vector3(0,2.766,-.221),.568)
	for i in 10:
		var p:=polar(0,2.617,-.231,1.131,i*TAU/10.)
		var q:=polar(0,2.517,-.231,1.164,i*TAU/10.+.372)
		var t:=p.lerp(q,.37)-Vector3.UP*(.341+.26*sin(i))
		face([p,q,t],BRASS,METAL)

func _spire(r:float,h:float,battlement:=false):
	if province!=3:
		super._spire(r,h,battlement)
		return
	band(0,0,.016,r+.146,.432,STONE_GREY,STONE,12)
	band(0,0,.389,r,h*.547,wall,STONE,12)
	for j in 12:
		var a:=j*PI/6.
		var p:=polar(0,h*.557,0,r*.744,a)
		var top:=h*(.686+.394*absf(cos(j*.648)))
		rod(p,p+Vector3.UP*(top-p.y),r*.24,vary(LIMESTONE),STONE,6)
		band(p.x,p.z,top,r*.251,.087,BRASS if j%4==0 else STONE_GREY,STONE,6)
		if j%3==0:
			var q:=polar(0,top,0,r*.724,a+.458)
			rod(Vector3(p.x,top,p.z),q,.225,wall,STONE,6)
	for j in 13:
		var p:=polar(0,h*.547+.374,0,r*rng.randf_range(.047,.927),j*TAU/13.)
		jewel(p.x,p.y,p.z,r*.327,vary(wall),STONE)

func _fallen_guardians(half:float):
	for s in S:
		var old:=start(Vector3(s*(half-.331),0,-.249),-.349*s,.789)
		band(0,0,0,.724,.249,STONE_GREY,STONE,7)
		for k in S:
			var foot:=Vector3(.243*k,.188,.327)
			rod(foot,foot+Vector3(.037*k,1.261 if s<0 else .438,0),.229,IVORY,STONE,6)
			box(foot.x,.339,.449,.468,.312,.626,LIMESTONE)
		if s<0:
			ring(0,.258,1.342,.648,2.319,.523,IVORY,STONE,7)
			rod(Vector3(.431,2.181,.214),Vector3(.878,1.574,.551),.214,IVORY,STONE,6)
			rod(Vector3(-.447,2.181,.221),Vector3(-.781,2.54,.28),.226,IVORY,STONE,6)
			band(0,.258,2.309,.289,.148,LIMESTONE,STONE,7)
			ring(0,.258,1.319,.678,1.491,.652,BRASS,METAL,7)
		else:
			var head:=start(Vector3(.418,.554,.477))
			frame.basis=frame.basis.rotated(Vector3.BACK,-1.143)
			band(0,0,-.45,.399,.716,IVORY,STONE,8)
			box(0,-.076,.428,.127,.298,.188,IVORY)
			for k in S:box(.156*k,.068,.379,.188,.078,.068,SOOT)
			ring(0,0,.197,.51,.514,.237,BRASS,METAL,8)
			frame=head
		for j in 12:
			jewel(rng.randf_range(-.635,.539),.22,rng.randf_range(.29,.941),rng.randf_range(.117,.337),vary(LIMESTONE),STONE)
		frame=old
		# Broken voussoirs on unequal stumps of the old arch.
		var prev:=Vector3(half*s,3.344 if s<0 else 1.877,-.667)
		for j in (6 if s<0 else 2):
			var next:=prev+Vector3(-s*(.171+j*.067),.557-j*.081,0)
			rod(prev,next,.397,vary(LIMESTONE),STONE,7)
			rod(prev+Vector3.BACK*.363,next+Vector3.BACK*.363,.052,BRASS,METAL)
			if j%2==1:
				var p:=next+Vector3.BACK*.391
				face([p,p+Vector3(.26,-.061,0),p+Vector3(.147,-.712-.081*j,.061)],BRASS,METAL)
			prev=next

func _temple():
	if province!=3:
		super._temple()
		return
	# Preserve the same doorway and collision footprint. One dome, one
	# surviving spire, holes between the cracked panels of the drum.
	box(0,.322,0,4.095,.63,3.821,STONE_GREY)
	for i in 12:
		var old:=start(Vector3.ZERO,i*TAU/12)
		var h:=2.126 if i in [3,8,10] else 4.039
		band(.462,1.648,.61,.218,h-.61,IVORY,STONE,7)
		band(.462,1.648,h-.279,.313,.286,LIMESTONE,STONE,7)
		if i not in [0,3,4,8,10]:box(0,2.26,1.459,.941,3.387,.317,wall)
		if i%3==1:box(0,3.151,1.629,.517,1.372,.069,BRASS,METAL)
		frame=old
	band(0,0,3.956,2.034,.326,LIMESTONE,STONE,12)
	_gilded_dome(Vector3(0,4.268,0),1.)

func _gilded_dome(origin:Vector3,scale:float):
	var old:=start(origin-Vector3.UP*(4.268*scale),0.,scale)
	for i in 6:
		var a:=i*PI/12.
		var b:=a+PI/12.
		ring(0,0,4.268+1.984*sin(a),1.943*cos(a),4.268+1.984*sin(b),1.943*cos(b),Color("bd9443") if i%3 else Color("8d7037"),TILE,16)
		for j in 8:
			var p:=polar(0,4.289+1.984*sin(a),0,1.957*cos(a),j*TAU/8)
			var q:=polar(0,4.289+1.984*sin(b),0,1.957*cos(b),j*TAU/8)
			if (i+j)%5!=1:rod(p,q,.064,BRASS,METAL)
	band(0,0,6.174,.432,.29,LIMESTONE,STONE,8)
	ring(0,0,6.464,.39,9.471,0.,BRASS,METAL,8)
	frame=old

# Фритаун. A loggia over the existing arch with one banner for each guild.
# An anvil and toothed wheel mark the quarter of the mech-crafters.
func _guild_arcade(half:float):
	for s in S:
		var x:float=half*s
		box(x,4.389,-.61,1.914,1.974,1.475,IVORY)
		box(x,5.403,-.61,2.321,.229,1.907,LIMESTONE)
		for j in 3:
			var u:=x+(j-1.)*.591
			box(u,4.694,.149,.328,1.043,.066,Color("225a74"),GLASS)
			box(u,4.694,.186,.045,1.101,.069,BRASS,METAL)
		var old:=start(Vector3(x,5.547,-.61))
		_terracotta(1.261,1.084,0,1.111)
		frame=old
		flag(x,4.392,.384,1.356,2.779,ROSE if s<0 else Color("125177"))
		_medal(Vector3(x,3.286,.532),.535,BRASS,METAL,16)
		_medal(Vector3(x,3.286,.559),.454,DARK,METAL,16)
		if s<0.:
			box(x,3.211,.594,.354,.414,.052,IVORY)
			box(x,3.081,.615,.521,.124,.065,IVORY)
			box(x,3.401,.625,.648,.166,.061,IVORY)
			face([Vector3(x-.307,3.32,.635),Vector3(x-.482,3.482,.635),Vector3(x-.232,3.482,.635)],IVORY,METAL)
		else:
			for j in 10:
				var a:=j*TAU/10
				var v:=Vector3(sin(a),cos(a),0)
				var p:=Vector3(x,3.286,.629)
				rod(p+v*.212,p+v*.397,.074,IVORY,METAL)
			_medal(Vector3(x,3.286,.627),.283,IVORY,METAL)
			_medal(Vector3(x,3.286,.644),.126,DARK,METAL)
	for j in 16:
		var a:=j*PI/16
		var b:=a+PI/16
		var p:=Vector3(half*cos(a),3.44+1.48*sin(a),-.602)
		var q:=Vector3(half*cos(b),3.44+1.48*sin(b),-.602)
		var v:=Vector3(0,0,.229)
		rod(p,q,.579,vary(LIMESTONE),STONE,6)
		rod(p+v,q+v,.367,IVORY,STONE,6)
		if j%2==0:
			var top:=Vector3(p.x,5.339,-.627)
			rod(p,top,.092,BRASS,METAL)
	box(0,5.361,-.675,2.*half,.203,.942,IVORY)
	box(0,5.511,-.675,2.*half,.093,.991,TILE_RED,TILE)
	for j in 9:
		var p:=Vector3((j-4.)*.694,5.541,-.677)
		band(p.x,p.z,p.y,.127,.673,IVORY,STONE,7)
		if j%2==0:jewel(p.x,6.259,p.z,.18,BRASS)
	box(0,6.156,-.677,5.929,.134,.244,IVORY)
	_medal(Vector3(0,5.104,.186),.641,BRASS,METAL,16)
	_medal(Vector3(0,5.104,.219),.553,Color("165183"),METAL,16)
	_wheel(Vector3(0,5.104,.314),.469)
	jewel(0,5.104,.336,.137,ICEBLUE,LIGHT)

func _terracotta(a:float,b:float,y:float,h:float):
	for i in 4:
		var old:=start(Vector3.ZERO,i*PI*.5)
		var w:=a if i%2==0 else b
		var z:=b if i%2==0 else a
		var p:=Vector3(-w,y,z)
		var q:=Vector3(w,y,z)
		var t:=Vector3(0,y+h,0)
		face([p,q,t],vary(TILE_RED),TILE)
		rod(p,q,.093,BRONZE,METAL)
		rod(p,t,.082,Color("d37b44"),TILE)
		for j in 8:
			var v:=p.lerp(q,(j+.5)/8.)
			rod(v,t,.044,Color("dc714e"),TILE,4,.008)
		frame=old
	jewel(0,y+h,.0,.137,BRASS)

# Изначальный город. Repeated pointed arches, tall dark roofs and hanging
# merchants' signs. High windows are visible from either side of the street.
func _needle(p:Vector3,scale:float,intact:=true):
	var old:=start(p,0.,scale)
	var violet:=Color("dc8cf2") if province==16 else Color("fb5b8f")
	band(0,0,0,.728,.217,SLATE,STONE,8)
	ring(0,0,.207,.613,1.81,.531,wall,STONE,8)
	for j in 8:
		var t:=start(Vector3.ZERO,j*PI/4.)
		var v:=Vector3(0,1.731,.559)
		var c:=violet if j%2==0 else AMETHYST
		for s in S:
			var q:=Vector3(.152*s,1.348,.591)
			var a:=Vector3(.152*s,.396,.639)
			face([Vector3(0,.396,.639),a,q,v],c,GLASS)
			rod(a,q,.032,SLATE,METAL)
			rod(q,v,.036,BRASS,METAL)
		if j%2==1:
			rod(Vector3(0,.121,.674),Vector3(0,1.893,.821),.124,SLATE,STONE,5,.054)
			ring(0,.821,1.721,.161,2.634,0.,SLATE,TILE,5)
		frame=t
	band(0,0,1.741,.72,.226,SLATE,STONE,8)
	band(0,0,1.881,.789,.076,BRASS,METAL,8)
	if intact:
		ring(0,0,1.984,.812,2.636,.393,SLATE,TILE,8)
		ring(0,0,2.636,.393,4.472,.012,SLATE,TILE,8)
		for i in 8:
			var q:=polar(0,2.636,0,.406,i*PI/4.)
			rod(polar(0,1.984,0,.834,i*PI/4.),q,.041,AMETHYST,METAL)
			rod(q,Vector3(0,4.537,0),.041,AMETHYST,METAL,4,.008)
		jewel(0,4.537,0,.106,violet,LIGHT)
	else:
		for j in 6:
			var q:=polar(0,1.946,0,.429,j*TAU/6)
			rod(q,q+Vector3(-.111,.248+.74*absf(sin(j)),0),.263,SOOT,STONE,5,.04)
	frame=old

func _drow_exchange(half:float):
	for s in S:
		var p:=Vector3(s*half,0,-1.06)
		ring(p.x,p.z,0,.479,1.951,.394,SLATE,STONE,8)
		_needle(p+Vector3.UP*1.216,1.057)
		for k in S:
			var q:=p+Vector3(1.283*k,2.781,0)
			rod(p+Vector3.UP*1.491,q,.168,SLATE,STONE,6)
			_needle(q,.484)
		var arm:=p+Vector3(0,3.411,.426)
		var sign_end:=arm-Vector3(s*2.121,0,0)
		rod(arm,sign_end,.074,BRASS,METAL,6)
		var prev:=arm
		for j in 9:
			var a:=(j+1)*PI/9
			var next:=arm+Vector3(-s*(1.-cos(a)),.687*sin(a),0)
			rod(prev,next,.074,SLATE,METAL,6)
			prev=next
		# Engraved coin on one side, cut gem on the other.
		var center:=sign_end+Vector3(.421*s,-.745,0)
		for k in S:
			var q:=center+Vector3(k*.382,.249,0)
			rod(q,q+Vector3.UP*.517,.034,BRASS,METAL)
		_medal(center,.594,BRASS,METAL,8)
		_medal(center+Vector3.BACK*.027,.524,SLATE,METAL,8)
		if s<0:
			_medal(center+Vector3.BACK*.047,.354,BRASS,METAL,16)
			trim(center.x,center.y,center.z+.081,.344,.626,SLATE)
		else:
			var front:=center+Vector3.BACK*.21
			for j in 6:
				var a:=j*PI/3
				var b:=(j+1)*PI/3
				var q:=center+Vector3(.357*sin(a),.462*cos(a),.062)
				var v:=center+Vector3(.357*sin(b),.462*cos(b),.062)
				face([q,v,front],ICEBLUE if j%2 else AMETHYST,GLASS)

func _plate():
	# An inscribed arc laid flush with the street lets the player walk over
	# the outer glyphs. Only the original central slab is a solid obstacle.
	super._plate()
	if province!=16:return
	for j in 32:
		var a:=j*TAU/32
		var b:=a+TAU/32
		var p:=polar(0,-.207,0,1.137,a)
		var q:=polar(0,-.207,0,1.137,b)
		var v:=polar(0,-.207,0,2.046,a)
		var t:=polar(0,-.207,0,2.046,b)
		face([p,v,t,q],SLATE if j%2 else Color("3b3157"),STONE)
		rod(v,t,.027,BRASS,METAL)
		var c:=v.lerp(t,.5)+Vector3.UP*.033
		var m:=p.lerp(q,.5)+Vector3.UP*.033
		var side:=(t-v)*.317
		var h:=m.lerp(c,.612)
		for s in S:
			rod(m.lerp(c,.269),h+side*s,.021,AMETHYST if j%2 else ICEBLUE,GLASS)
			if j%2==0:rod(h+side*s,m.lerp(c,.794),.022,ICEBLUE,GLASS)
		if j%4==0:
			var r:=polar(0,.511,0,1.019,a)
			jewel(r.x,r.y,r.z,.094,light,LIGHT)

# Первохрам. The eight wings radiate from the altar, with missing upper
# vaults on the two ruined sides. Above head height the space stays open.
func _sanctuary(half:float):
	for j in 8:
		var old:=start(Vector3.ZERO,j*PI/4.)
		var broken:=j in [0,1,6]
		var reach:=half if j in [2,6] else (2.139 if broken else 3.337)
		# A stepped, fan-shaped rib and its short flying buttresses.
		var p:=Vector3(0,1.977,.878)
		for i in 5:
			var u:=(i+1.)/5.
			var q:=Vector3(0,1.977+2.221*sin(u*PI*.5),.878+u*u*(reach-.878))
			rod(p,q,.136,wall,STONE,6)
			rod(p+Vector3.UP*.121,q+Vector3.UP*.121,.047,BRASS,METAL)
			p=q
		var peak:=Vector3(0,5.183,.851)
		for s in S:
			var edge:=Vector3(.382*s,4.134,reach)
			var base:=Vector3(.201*s,4.468,.915)
			rod(base,edge,.089,SLATE,STONE,6)
			rod(base,peak,.057,BRASS,METAL)
			if not broken:
				face([base,edge,Vector3(0,4.493,reach),peak],Color("472b49"),TILE)
				rod(edge,Vector3(0,4.493,reach),.064,BRASS,METAL)
				rod(edge,Vector3(0,4.242,reach*.56),.052,wall,STONE)
		_needle(Vector3(0,4.191,reach),.368 if not broken else .276,not broken)
		var angle:=PI/8.
		var a:=polar(0,4.793,0,.949,-angle)
		var b:=polar(0,4.793,0,.949,angle)
		rod(a,b,.191,wall,STONE,6)
		if j!=0:
			rod(Vector3(0,.451,.927),Vector3(0,4.762,.866),.129,SLATE,STONE,7)
			band(0,.927,.037,.257,.362,BRASS,METAL,7)
			jewel(0,2.496,.941,.149,light,GLASS)
			rod(Vector3(0,3.136,.928),Vector3(0,4.732,.902),.047,light,GLASS)
		frame=old
	_needle(Vector3(0,4.785,0),1.166,false)

func _altar_stone():
	super._altar_stone()
	box(0,1.113,0,1.869,.046,1.264,Color("ddd9cb"))
	var a:=Vector3(-.871,1.149,-.612)
	for p in [Vector3(-.36,1.149,-.126),Vector3(-.241,1.149,-.209),Vector3(.148,1.149,.242),Vector3(.324,1.149,.157),Vector3(.911,1.149,.594)]:
		rod(a,p,.034,SOOT,METAL)
		a=p

# Город Тысячи Статуй. The novel only mentions the trolls. The stone
# sentinels and mirror court are an interpretation, independent of the drow.
func _stone_sentinels(half:float):
	for s in S:
		var old:=start(Vector3(s*half,0,-.679),-.391*s,1.)
		_troll_carving(s)
		frame=old

func _monument(kind:String):
	if province!=35 or kind!="statue":
		super._monument(kind)
		return
	band(0,0,0,1.021,.146,LIMESTONE,STONE,10)
	band(0,0,.146,.889,.156,BRASS,METAL,10)
	var old:=start(Vector3(0,.302,-.09),0.,.721)
	_troll_carving(1.)
	frame=old

func _troll_carving(s:float):
	var rock:=Color("517266") if s<0 else Color("816451")
	var bone:=Color("eee5c4")
	band(0,0,0,.899,.328,LIMESTONE,STONE,8)
	for k in S:
		var knee:=Vector3(.393*k,1.356,.174)
		rod(Vector3(.441*k,.236,0),knee,.391,rock,STONE,7,.326)
		rod(knee,Vector3(.322*k,2.193,-.277),.367,rock,STONE,7,.462)
		box(.41*k,.456,.284,.686,.335,.946,rock)
	ring(0,-.144,1.65,.713,2.117,.557,BRONZE,METAL,8)
	band(0,-.144,2.09,.666,.173,BRASS,METAL,8)
	ring(0,-.144,2.242,.577,3.324,1.067,rock,STONE,8)
	ring(0,-.144,3.324,1.067,3.691,.421,rock,STONE,8)
	for k in S:
		# One gauntlet clasping a staff, one crossed over the chest.
		var hand:=Vector3(k*1.244,2.637,.98) if k==s else Vector3(-.329*k,2.887,.971)
		var elbow:=Vector3(k*1.297,2.314,.197)
		var shoulder:=Vector3(k*.92,3.187,-.069)
		rod(shoulder,elbow,.492,rock,STONE,8,.321)
		rod(elbow,hand,.344,rock,STONE,7,.306)
		rod(hand.lerp(elbow,.197),hand.lerp(elbow,.344),.369,BRASS,METAL,8)
		jewel(hand.x,hand.y,hand.z,.377,rock,STONE)
		band(shoulder.x,shoulder.z,3.239,.566,.161,BRASS,METAL,8)
		ring(shoulder.x,shoulder.z,3.394,.563,3.727,.243,BRONZE,METAL,8)
		rod(Vector3(k*.408,4.117,.244),Vector3(k*1.144,4.46,-.033),.251,rock,STONE,6,0.)
	# Wide brow, hooked nose, overbite and swept tusks.
	band(0,.211,3.574,.668,.892,rock,STONE,9)
	ring(0,.211,4.467,.723,4.823,.397,BRONZE,METAL,9)
	band(0,.211,4.401,.732,.145,BRASS,METAL,9)
	band(0,.211,4.806,.417,.117,BRASS,METAL,9)
	jewel(0,4.941,.211,.215,light,GLASS)
	box(0,3.634,.696,.89,.372,.608,rock)
	box(0,3.804,.927,.767,.061,.168,DARK)
	jewel(0,3.959,.931,.269,rock.lightened(.117),STONE)
	for k in S:
		rod(Vector3(k*.071,4.154,.866),Vector3(k*.544,4.322,.627),.125,rock,STONE,7)
		jewel(k*.266,4.094,.827,.091,Color("eeb339"),GLASS)
		var chin:=Vector3(k*.334,3.691,.926)
		var mid:=Vector3(k*.546,3.857,1.061)
		rod(chin,mid,.134,bone,STONE,7,.084)
		rod(mid,mid+Vector3(.071*k,.314,-.039),.093,bone,STONE,6,0.)
	var pole:=Vector3(s*1.274,2.628,.961)
	var foot:=Vector3(.581*s,.029,.394)
	rod(foot,pole,.092,BRONZE,METAL,7)
	rod(pole,pole+Vector3.UP*2.11,.092,BRONZE,METAL,7)
	for i in 3:
		var p:=foot.lerp(pole,.13+i*.251)
		band(p.x,p.z,p.y,.141,.123,BRASS,METAL,7)
	band(pole.x,pole.z,3.58,.141,.123,BRASS,METAL,7)
	jewel(pole.x,4.846,pole.z,.298,BRASS)
	ring(pole.x,pole.z,4.929,.219,5.867,.0,bone,STONE,6)

func _keep():
	super._keep()
	match province:
		0:
			_azure_spire(Vector3(0,4.52,-.751),1.631)
			for s in S:_azure_spire(Vector3(s*2.527,5.087,.248),1.273)
		14:
			_terracotta(1.921,1.764,6.484,1.521)
			for s in S:
				var old:=start(Vector3(s*2.518,5.644,.231))
				_terracotta(1.427,1.399,0,1.741)
				frame=old
		16:
			for i in 5:
				var h:=1.128+.527*(2-absf(i-2.))
				_needle(Vector3((i-2)*1.371,5.483,-1.02+.061*i*i),h)
		18:
			for i in 3:_needle(Vector3((i-1.)*2.321,5.211,.096),1.419-.233*i,i!=1)
		35:
			for s in S:
				var old:=start(Vector3(2.553*s,5.098,.0),-.337*s,.863)
				_troll_carving(s)
				frame=old

func _roof(a:float,b:float,y:float,h:float):
	if a>=1.58 and purpose in ["stable","inn","house","smithy","cellar"]:
		match province:
			0:
				# Timber rafters and small windows in the lower city.
				var original:=roof
				roof=Color("694936")
				_gable(a,b,y,h)
				roof=original
				return
			3:
				# Gaps in the damaged roof, no intact suburban cupolas.
				for i in 8:
					var x:=(i-3.5)*a*.25
					if i in [1,4,5]:continue
					box(x,y+.085,0,a*.247,.176,b*2.,vary(STONE_GREY))
					if i%2==1:box(x,y+.253,0,a*.191,.221,b*1.936,wall)
				return
			14:
				_terracotta(a,b,y,h*.783)
				return
			16,18:
				_lancets(a,b,y,h)
				return
	super._roof(a,b,y,h)

# The surrounding wall of the drow capital and the three octagonal
# defensive rings of Super-Nova are outside the playable ward. Keep an
# opening on the south axis and leave the original siege geometry alone.
func _landscape():
	super._landscape()
	if province==16:
		for side in 4:
			var old:=start(Vector3.ZERO,side*PI*.5)
			for j in 8:
				if side==2 and j in [3,4]:continue
				var x:=(j-3.5)*6.5
				box(x,2.766,-26.,6.523,6.391,1.159,SLATE)
				box(x,5.874,-26.,6.528,.137,1.297,AMETHYST,METAL)
				for k in 6:
					var w:=x+(k-2.5)*1.079
					ring(w,-26.,5.95,.344,7.344,.013,SLATE,STONE,5)
				if j%2==0:
					band(x,-26.,-.611,1.492,6.62,wall,STONE,8)
					_needle(Vector3(x,5.823,-26.),1.866)
			frame=old
	elif province==18:
		for layer in 3:
			var r:=27.132+layer*4.473
			var h:=7.561-layer*1.32
			var stride:=r*tan(PI/8.)*.5
			for side in 8:
				var old:=start(Vector3.ZERO,side*PI/4.)
				for j in 4:
					var x:=(j-1.5)*stride
					if side==4 and j in [1,2]:continue
					var top:=h*(.584 if (j+side+layer)%8==0 else 1.)
					box(x,top*.5-.46,-r,stride+.168,top+1.129,1.771,wall)
					box(x,top+.177,-r,stride+.167,.256,1.942,STONE_GREY)
					for k in 4:
						if (k+side)%6==1:continue
						box(x+(k-1.5)*stride*.25,top+.647,-r,.771,.719,1.736,wall)
					var u:=x-stride*.5
					band(u,-r,-.831,1.489,h+2.737,wall,STONE,10)
					band(u,-r,h+1.673,1.647,.391,STONE_GREY,STONE,10)
					for k in 6:
						var p:=polar(u,h+2.249,-r,1.27,k*TAU/6)
						box(p.x,p.y,p.z,.748,.567,.756,wall)
				frame=old
