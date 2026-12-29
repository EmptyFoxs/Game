extends "res://delves/ruins34.gd"

# Keep the real, occupied entrance plinth. At higher settings replace its
# sculpture rather than stacking an extra prop on top of the old one.
const W3=[11,12,13,14,16,17]
const SILVER=Color("afc9d3")
const HOAR=Color("aacbd9")
const GLACIER=Color("5b98ae")
const DARKWOOD=Color("45352e")
const AURUM=Color("d39b43")
const SHALE=Color("514540")
const LAKE=Color("297386")
const SEASHELL=Color("cdba91")
const INLAY=Color("9870aa")
const SPINEL=Color("b981c8")
const BLUED=Color("3d3a56")
const MARROW=Color("ceb693")
const BONE_ASH=Color("84746c")
var fixture:=Transform3D.IDENTITY
var signature:=0
var sleepers:Array[Vector2i]=[]

func _wall(plan,origin:Vector2,avoid:Vector3)->Transform3D:
	var anchor_at:=_mount(plan,origin,avoid)
	if anchor_at!=Transform3D.IDENTITY:return anchor_at
	# In the Rift a shelf can run through the entire first chamber. Search
	# beyond its lip, still requiring three solid neighbours at the back.
	var best:=INF
	for offset:Vector2 in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		var candidate:=_mount(plan,origin+offset*8.,avoid)
		if candidate==Transform3D.IDENTITY:continue
		var gap:=candidate.origin.distance_squared_to(_xyz(origin,.0))
		if gap<best:
			anchor_at=candidate
			best=gap
	return anchor_at

func compose(plan,detail:int)->ArrayMesh:
	region=plan.region_id
	stage=4 if plan.result.layout==plan.Vault.ID else plan.floor_id
	grade=detail
	rich=grade==3
	sides=[0,6,9,12][grade]
	rng.seed=341781+plan.seed_value
	crust=plan.natural or plan.mine
	_palette()
	var lever:=Vector2.ZERO
	for obj in plan.result.sites:
		if obj.key=="secret":lever=obj.pos
	backing=_wall(plan,lever,Vector3.INF)
	entrance=_wall(plan,plan.result.start,backing.origin)
	var lift:=Z*(.195 if crust else .047)
	if backing!=Transform3D.IDENTITY:
		backing=backing.translated_local(lift)
		frame=backing
		_bed()
		_mural()
	if entrance!=Transform3D.IDENTITY:
		entrance=entrance.translated_local(lift)
		frame=entrance
		_cornice()
	if fixture==Transform3D.IDENTITY:
		# Standalone plan inspection lacks the mason's selected transform.
		fixture=Transform3D(Basis(U,.46),_xyz(plan.result.start+Vector2(2,-2),0))
	frame=fixture
	var first:=_vert.size()
	_votive()
	signature=hash(_vert.slice(first))
	_spoor(plan)
	_margin(plan)
	return finish()

func _palette():
	var group:=W3.find(region)
	worn=[SLATE,SHALE,CHALK,SEASHELL,BLUED,BONE_ASH][group]
	pigment=[SILVER,AURUM,LAKE,PATINA,SPINEL,MARROW][group]

func _obelisk(p:Vector3,h:float,r:float,c:Color):
	var v:=p+U*h
	stem([p,p+U*h*.14,p+U*h*.79,v],[r*.78,r,r*.76,r*.41],c,TILE,sides,.08)
	band(p.x,p.z,p.y+h*.13,r*1.06,.071,pigment,METAL,sides)
	band(v.x,v.z,v.y-.114,r*.651,.087,BRONZE,METAL,sides)

func _prism(p:Vector3,tip:Vector3,r:float,c:Color):
	# Cut each facet separately. One narrow, satin face, no emission.
	var axis:=(tip-p).normalized()
	var cross:=axis.cross(Z).normalized()
	var fore:=cross.cross(axis)
	for i in 6:
		var a:=i*TAU/6.
		var b:=(i+1)*TAU/6.
		var v:=(cross*cos(a)+fore*sin(a))*r
		var w:=(cross*cos(b)+fore*sin(b))*r
		var q:=p.lerp(tip,.74)
		var col:=c.darkened([.0,.117,.201,.255,.171,.021][i])
		face([p+v,p+w,q+w*.83,q+v*.83],col,GLASS)
		face([q+v*.83,q+w*.83,tip],col.lightened(.154),GLASS)
		if rich and i==1:rod(p+v,q+v*.83,.007,SILVER,METAL,3)

func _chain(p:Vector3,h:float,n:int):
	for j in n:
		var half:=h*.595/n
		var mid:=p+U*h*((j+.5)/n)
		var d:=(X if j%2 else Z)*(.071 if rich else .062)
		for s:float in S:
			var a:=mid+d*s
			rod(a,mid-U*half,.019,BRONZE,METAL,4)
			rod(a,mid+U*half,.019,BRASS,METAL,4)

func _cable(p:Vector3,q:Vector3,drop:float,c:Color,r:=.013):
	var last:=p
	var n:=8 if rich else 5
	for j in range(1,n+1):
		var t:=j/float(n)
		var at:=p.lerp(q,t)-U*drop*sin(t*PI)
		rod(last,at,r,c,CLOTH,4)
		last=at

func _basket(p:Vector3,s:float,c:Color,ore:bool):
	var old:=start(p,0.,s)
	stem([U*.01,U*.097,U*.505,U*.56,U*.58,U*.399],[.299,.337,.416,.461,.397,.367],c,WOOD,sides*2,.065)
	for h in [.088,.511]:ring(0,0,h,.34+h*.21,h+.069,.357+h*.21,IRON,METAL,sides*2)
	band(0,0,.414,.361,.009,SHALE if ore else BRINE,TILE if ore else WATER,sides)
	if ore:
		for k in 8:
			var v:=polar(0,.511,0,.239,k*.7854)
			stone(v,Vector3(.151,.091+.036*(k%2),.147),AURUM if k%2 else SHALE,METAL if k%2 else TILE,6)
	else:
		for k in 3:ring(0,0,.439,.094+.077*k,.439,.106+.077*k,SILVER,GLASS,sides*2)
	frame=old

func _tent(p:Vector3,w:float,h:float,c:Color):
	var v:=p+U*h
	for s:float in S:
		var t:=v+X*w*s-U*(w*.49)
		rod(p+X*w*s,t,.052,CEDAR,WOOD,sides)
		rod(t,v,.049,COPPER,METAL,sides)
		var m:=v.lerp(t,.53)-U*.071
		for a:Vector3 in [v,t]:
			face([a-Z*w,m-Z*w,m+Z*w,a+Z*w],c,CLOTH)
		rod(t-Z*w,t+Z*w,.059,CEDAR,WOOD,sides)
		if rich:
			for j in 6:
				var r:=t+Z*w*(j/3.-1.)
				face([r,r+Z*w*.316,r+Z*w*.166-U*.16],AURUM,CLOTH)

func _watch():
	match stage:
		0:
			# A tarred lookout under a snow cap, the lantern still burning.
			for s:float in S:
				for k:float in S:
					var p:=X*s*.318+Z*k*.318
					rod(p,p+U*1.431,.077,DARKWOOD,WOOD,sides)
				rod(Vector3(.328*s,.269,.326),Vector3(-.328*s,1.172,.326),.043,OAK,WOOD,sides)
			ashlar(U*1.287,Vector3(.533,.084,.528),.042,DARKWOOD,WOOD)
			_tent(U*1.372,.584,1.198,HOAR)
			lantern(0,0,1.358,.458)
			for j in 7:
				var x:=(j-3)*.152
				rod(Vector3(x,2.279,.565),Vector3(x,1.907-.104*cos(j),.565),.048,HOAR,GLASS,6,.001)
		1:
			# The fracture runs across a vein rather than a uniform ore pile.
			for i in 4:
				var p:=Vector3((i-1.5)*.211,.143,.024)
				var tip:=p+Vector3(.114*sin(i),1.314+.369*i,.089)
				_prism(p,tip,.232,SLATE)
			for i in 4:
				var p:=Vector3(-.376+i*.176,.508+i*.349,.28)
				var q:=p+Vector3(.179,.143,.012)
				rod(p,q,.051,SILVER,METAL,6)
				rod(q,q+Vector3(.017,.256,-.011),.036,SILVER,METAL,5)
			rod(Vector3(.398,.152,.381),Vector3(-.271,1.793,.391),.041,OAK,WOOD,7)
			rod(Vector3(-.538,1.644,.401),Vector3(.052,1.876,.401),.076,IRON,METAL,7,.016)
		2:
			for j in 7:
				var a:=j*TAU/7.
				_prism(polar(0,.141,0,.242,a),polar(0,1.657+.335*cos(a*3),0,.519,a),.197,GLACIER)
			_prism(U*.758,U*2.767,.321,HOAR)
			band(0,0,.65,.443,.121,SILVER,METAL,sides*2)
		4:
			_obelisk(Vector3.ZERO,1.272,.373,SLATE)
			_bell(U*1.191,.864)
			for s:float in S:
				var v:=X*s*.62+U*1.237
				rod(v,v+U*1.036,.058,SILVER,METAL,sides)
				rod(v+U*1.036,U*2.542,.066,SILVER,METAL,sides)
			for i in 8:
				var a:=i*.7854
				_prism(U*2.568,U*2.568+Vector3(cos(a),sin(a),.17)*(.428 if i%2 else .56),.09,HOAR)

func _goldfield():
	match stage:
		0:
			# Tall open headframe. A warm shaft and suspended ore skip.
			for s:float in S:
				for j:float in S:
					var v:=Vector3(.391*s,.027,.277*j)
					rod(v,v*.459+U*2.973,.081,DARKWOOD,WOOD,sides)
					rod(v+U*1.371,v*.456+U*2.464-X*s*.374,.042,OAK,WOOD,6)
			for h in [2.514,2.936]:box(0,h,0,.947,.133,.604,OAK,WOOD)
			_chain(U*1.118,1.379,6)
			_basket(U*.647,.794,DARKWOOD,true)
			jewel(0,2.181,.158,.138,Color("bb7634"),LIGHT)
		1:
			for s:float in S:
				for j:float in S:
					var p:=Vector3(.375*s,.265,.289*j)
					rod(p,p+X*.116*s,.198,IRON,METAL,sides)
					jewel(p.x+.124*s,p.y,p.z,.078,BRASS)
				rod(Vector3(.362*s,.044,-1.116),Vector3(.362*s,.044,1.119),.039,IRON,METAL,5)
			ashlar(U*.512,Vector3(.447,.081,.487),.021,IRON,METAL)
			frame=frame.rotated_local(U,PI*.5)
			for s:float in S:
				for j in 3:box(0,.646+j*.154,s*.34,1.034,.136,.156,vary(CEDAR),WOOD)
				box(s*.447,.804,0,.083,.602,.744,BEAM,WOOD)
				for k:float in S:box(s*.416,.797,k*.418,.081,.613,.063,IRON,METAL)
			for j in 9:
				var v:=Vector3((j%3-1)*.267,.992,(j/3-1)*.214)
				stone(v,Vector3(.157,.132,.159),AURUM if j%3 else SHALE,METAL if j%3 else TILE,sides)
		2:
			_obelisk(Vector3.ZERO,1.341,.462,SHALE)
			for j in 5:
				var a:=TAU*j/5.
				_prism(polar(0,1.071,0,.224,a),polar(0,1.675+.418*(j%3),0,.442,a),.196,AURUM)
			for i in 3:
				var p:=Vector3(.399-.071*i,.277+i*.279,.186+i*.074)
				rod(p,p-X*.189+U*.319,.072,AURUM,METAL,sides)
		3:
			for i in 4:
				var a:=PI*.5*i+.57
				var p:=polar(0,.07,0,.293,a)
				var q:=p*1.327+U*(1.321+.694*(i%2))
				rod(p,q,.151,SOOT,WOOD,sides,.129)
				rod(q,q+U*.375-X*.159,.113,SOOT,WOOD,5,.006)
				rod(p+Z*.117,q+Z*.114,.022,Color("b24920"),LIGHT,3)
			for j in 6:_prism(Vector3.ZERO,polar(0,.58,0,.413,j*1.047),.149,BASALT)
		4:
			_obelisk(Vector3.ZERO,1.142,.354,SHALE)
			for j in range(-4,5):
				var v:=Vector3(sin(j*.327),cos(j*.327),0.)
				_prism(U*1.192,U*1.192+v*(.89+.243*(j%2)),.142,AURUM)
			for j in 3:
				for i in 3-j:
					ashlar(Vector3((i-1+.5*j)*.266,1.204+.149*j,.327),Vector3(.119,.071,.143),.023,AURUM,METAL)

func _votive():
	match region:
		11:_watch()
		12:_goldfield()
		13:_karst()
		14:_wharf()
		16:_drow()
		17:_chasm()

func _mirror(p:Vector3,r:float,h:float,c:Color):
	var old:=start(p)
	stem([Vector3.ZERO,U*h*.27,U*h,U*h*.99,U*h*.62],[r*.46,r*.74,r,r*.856,r*.569],c,TILE,sides*2,.062)
	band(0,0,h*.847,r*.781,.014,LAKE,WATER,sides*2)
	for j in 3:
		var d:=r*(.13+j*.228)
		ring(0,0,h*.85+.026,d,h*.85+.026,d+.017,SILVER,GLASS,sides*2)
	frame=old

func _karst():
	match stage:
		0:
			for s:float in S:
				stem([X*s*.287,X*s*.469+U*1.223,X*s*.338+U*2.143,U*2.434],[.304,.197,.289,.26],CHALK,TILE,sides)
			for j in 5:
				var p:=X*(j-2)*.173
				var d:=absf(j-2)
				rod(p,p+U*(.715+.27*d),.136,PLASTER,TILE,sides,.01)
				rod(p+U*(2.49-.099*d),p+U*(1.721-.133*d),.139,SALT,TILE,sides,.009)
		1:
			_mirror(Vector3.ZERO,.718,.946,CHALK)
			for s:float in S:
				var p:=Vector3(.478*s,.079,-.273)
				stem([p,p+U*.638,p+U*1.526,p*.5+U*1.891,U*2.116],[.126,.106,.136,.078,.022],CHALK,TILE,sides)
			_prism(U*2.118,U*1.311,.128,LAKE)
		2:
			for i in 9:
				var a:=i*.698
				_prism(polar(0,.044,0,.238,a),polar(0,1.455+.663*cos(a*5),0,.585,a),.143,LAKE if i%2 else GLACIER)
			for j in 4:_prism(U*(j*.081),U*(2.995-.386*j)+X*(j*.16-.208),.171,HOAR)
		3,4:
			# The lower lake has a suspended heart instead of a solid spire.
			for i in 4:
				var p:=polar(0,0,0,.491,i*PI*.5+.67)
				var h:=2.477 if stage==4 else 1.968+.318*i
				_obelisk(p,h,.165,CHALK)
				_prism(p+U*h,p*.24+U*3.285,.156,HOAR)
			if stage==4:
				_mirror(Vector3.ZERO,.427,.583,CHALK)
				_chain(U*2.108,1.136,5)
				_prism(U*2.201,U*.941,.264,LAKE)
			else:
				_obelisk(Vector3.ZERO,3.338,.255,PLASTER)
				for j in 5:band(0,0,1.386+.344*j,.244,.051,BRASS,METAL,sides)

func _wharf():
	match stage:
		0:
			# Curved ribs rising from a weathered keel, cargo in the hold.
			for i in 5:
				var z:=(i-2)*.277
				var w:=.432-.059*absf(i-2)
				for s:float in S:
					var p:=Z*z
					stem([p,p+X*s*w+U*.388,p+X*s*(w+.106)+U*(1.423+.111*i)],[.079,.068,.047],CEDAR,WOOD,sides)
			for s:float in S:
				for j in 3:
					box(s*(.392+.03*j),.417+j*.193,0,.116,.173,1.272,OAK if j<2 else PATINA,WOOD if j<2 else METAL)
			_basket(U*.783,.814,BEAM,false)
		1:
			# A patinated dockyard automaton bolted into its cradle.
			for s:float in S:
				_obelisk(X*.233*s,.913,.202,SEASHELL)
				ashlar(Vector3(s*.427,1.419,0),Vector3(.173,.239,.297),.074,PATINA,METAL)
				rod(Vector3(s*.487,1.34,0),Vector3(s*.589,.716,.256),.142,BRONZE,METAL,sides)
				jewel(.573*s,.669,.24,.17,PATINA)
			stem([U*.783,U*1.3,U*1.592,U*1.674],[.267,.373,.413,.286],PATINA,METAL,sides*2)
			ashlar(U*1.913,Vector3(.255,.273,.266),.077,COPPER,METAL)
			box(0,1.928,.263,.41,.074,.056,LAKE,GLASS)
			jewel(0,1.382,.369,.12,AURUM)
		4:
			rod(Vector3.ZERO,U*3.186,.094,CEDAR,WOOD,sides,.041)
			for j in 3:
				var w:=.701-.118*j
				var v:=U*(1.673+.602*j)
				rod(v-X*w,v+X*w,.044,CEDAR,WOOD,sides)
				for i in 6:
					var p:=v+X*w*(i/3.-1.)
					var q:=p+X*w/3.
					var offset:=Vector3(.067,-.338,.206)
					face([p,q,q+offset,p+offset],PATINA if i%3 else SEASHELL,CLOTH)
					face([p+offset,q+offset,q-U*.575,p-U*.575],SEASHELL,CLOTH)
			_basket(Vector3.ZERO,1.231,PATINA,false)

func _web(p:Vector3,r:float,n:int):
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var v:=Vector3(cos(a),sin(a),.076)*r
		var w:=Vector3(cos(b),sin(b),.076)*r
		rod(p,p+v,.016,SILVER,CLOTH,3)
		for j in (4 if rich else 3):
			var t:=.328+j*.211
			rod(p+v*t,p+w*t,.011,INLAY,GLASS,3)

func _drow():
	if stage!=4:_obelisk(Vector3.ZERO,.744,.386,BLUED)
	for s:float in S:
		var x:=X*.386*s
		var top:=U*(2.619+.21*s)
		stem([x,x+U*.547,x*1.516+U*1.758,x+U*2.32,top+X*.1*s],[.17,.125,.071,.098,.012],INLAY if stage==0 else BRONZE,METAL,sides)
	match stage:
		0:
			for s:float in S:_tine(X*s*.178+U*.751,s,1.346)
			jewel(0,1.326,0,.17,SPINEL,GLASS)
		1:
			for i in 5:
				var a:=TAU*i/5.
				_prism(U*.727,polar(0,1.618,0,.417,a),.146,AMETHYST)
			_prism(U*1.476,U*2.321,.28,SPINEL)
			band(0,0,1.421,.329,.079,BRASS,METAL,sides)
		2:
			for i in 18:
				var a:=TAU*i/18.
				var b:=TAU*(i+1)/18.
				var v:=Vector3(cos(a)*.416,1.624+sin(a)*.821,0)
				var w:=Vector3(cos(b)*.416,1.624+sin(b)*.821,0)
				rod(v,w,.067,SPINEL if i%3 else BRASS,GLASS,sides)
				face([v,w,U*1.624-Z*.287],NIGHT if i%2 else BLUED,GLASS)
		4:
			var p:=U*1.422
			_web(p,.843,9)
			stone(p,Vector3(.188,.352,.201),BLUED,METAL,sides)
			for s:float in S:
				for j in 4:
					var q:=p+Vector3(.417*s,.237*j-.394,.167)
					rod(p,q,.047,INLAY,METAL,sides)
					rod(q,q+Vector3(.14*s,.26*j-.344,-.193),.034,BRONZE,METAL,sides,.006)

func _chasm():
	match stage:
		0:
			for i in 6:
				var a:=i*1.047
				var p:=polar(0,.031,0,.21,a)
				var v:=p*2.43+U*(1.728+.772*cos(a*4))
				_prism(p,v,.227,NIGHT)
				rod(p*.725,v*.821,.043,AMETHYST,GLASS,4,.006)
		1:
			stock(Vector3.ZERO,1.27)
			for i in 16:
				var a:=i*2.4
				var v:=polar(0,1.23+i*.026,0,.671,a)
				var w:=polar(0,v.y+.133,0,.657,a+1.943)
				rod(v,w,.062,DARKWOOD if i%3 else MARROW,WOOD,5,.026)
				if i%3==1:_leaf(v,w*.517-U*.927,.137,PINE)
			for i in 3:stone(polar(0,1.621,0,.212,2.094*i),Vector3(.164,.277,.167),MARROW,CLOTH,sides,.024)
		2:
			_mirror(Vector3.ZERO,.604,.629,BONE_ASH)
			for s:float in S:
				_tine(X*s*.238+U*.438,s,1.553)
				for j in 3:_cable(X*s*.51+U*1.499,X*(-s*.515)+U*1.59,.217+j*.167,INLAY)
		4:
			for s:float in S:
				_tine(X*s*.236,s,2.682)
				for i in 4:
					var a:=i*PI*.5
					var p:=polar(0,1.46,0,.317,a)
					rod(p,U*(1.454+.727*s),.036,BONE_ASH,CLOTH,sides)
			_chain(U*2.186,.499,3)
			_prism(U*1.967,U*1.004,.145,AMETHYST)

func _mural():
	for a:float in S:
		var v:=X*1.052*a
		match region:
			11:
				stock(v,2.911)
				for j in 3:_prism(v+U*(1.183+j*.689),v+U*(1.729+j*.666)+X*.314*a,.119,HOAR)
			12:
				for j in 3:
					var p:=v+U*(.611+j*.797)
					rod(p,p-X*.511*a+U*.801,.081,CEDAR if stage!=3 else SOOT,WOOD,sides)
				stock(v,2.938)
			13:
				if stage<=1:_prism(v,v+U*2.861,.26,CHALK)
				else:_column(v,2.855,CHALK)
			14:
				_column(v,2.771,SEASHELL)
				_chain(v+U*.254+Z*.176,2.43,8)
			16:
				for j in 2:_tine(v+U*1.22*j,a,1.625)
			17:
				for j in 3:_tine(v+U*.737*j,a,1.552)
		var p:=v+U*2.794
		rod(p,U*3.227,.123,pigment,METAL,sides)
		if rich:_cable(p+Z*.172,U*3.228+Z*.164,.317,pigment,.026)
	if region==16 and stage==4:_web(Vector3(0,1.732,.182),1.274,10)

func _cornice():
	for s:float in S:
		var p:=X*1.066*s
		match region:
			11,12:
				stock(p,2.311)
				rod(p+U*2.282,U*2.567,.104,DARKWOOD,WOOD,sides)
			13,16:
				_obelisk(p,1.667,.281,worn)
				_prism(p+U*1.656,p+U*(2.628+.166*s),.204,pigment)
			14:
				_column(p,2.156,SEASHELL)
				_cable(p+U*2.322,U*2.339,.356,PATINA,.036)
			17:
				_tine(p*.751,s,2.628)
				_tine(p*.678,-s,1.736)
	for i in range(stage+1):
		var p:=Vector3(.231*(i-.5*stage),1.765,.115)
		_prism(p,p+U*.376,.094,pigment)

func _tunnel_frames(plan):
	# Derive each timber span from the same rail cells as Mason._rails.
	# Embed both feet in rock. A frame never plants a new post on the lane.
	var limit:int=[0,2,3,4][grade]
	for route in plan.routes:
		for i in range(1,route.size()-1):
			var site:Vector2i=route[i]
			var axis:Vector2i=site-route[i-1]
			if axis.length_squared()!=1 or route[i+1]-site!=axis:continue
			var close:=false
			for prev in sleepers:
				if prev.distance_squared_to(site)<8:close=true
			if close:continue
			var across:=Vector2i(axis.y,-axis.x)
			var sockets:=[]
			for sign_in in [-1,1]:
				for n in [2,3]:
					if plan.open(site+across*n*sign_in):continue
					sockets.append((n-.432)*sign_in)
					break
			if sockets.size()!=2:continue
			frame=Transform3D(Basis(U,atan2(axis.x,axis.y)),_xyz(Vector2(site),.0))
			var y:=2.691+.054*cos(sleepers.size())
			for j in 2:
				var foot:=X*float(sockets[j])
				var head:=foot+U*y
				stock(foot,y)
				rod(head-U*.632,head-X*.706*signf(foot.x),.089,OAK,WOOD,sides)
				if rich:
					box(foot.x,y-.116,.034,.391,.147,.287,IRON,METAL)
					jewel(foot.x,y-.116,.206,.046,BRASS)
			rod(X*float(sockets[0])+U*y,X*float(sockets[1])+U*y,.127,BEAM,WOOD,sides)
			sleepers.append(site)
			if sleepers.size()>=limit:return

func _spoor(plan):
	frame=Transform3D(Basis.IDENTITY,_xyz(plan.result.start,.029))
	for s:float in S:
		for i in 9:
			var p:=Vector3(s*(1.452+.051*sin(i)),.001*i,.468-.397*i)
			var d:=X*s
			match region:
				11:
					# Two staggered rows of heel marks in the snow.
					var q:=p+d*(.204*(i%2))
					face([q,q+d*.114,q+d*.151-Z*.182,q-Z*.209],SILVER,CLOTH)
				12:
					var fall:=Vector3(.031*s,.021,-.186)
					var c:=AURUM if stage==2 or stage==4 else (LAVA if stage==3 else SHALE)
					face([p,p+d*(.147+.109*sin(4.*i)),p+fall],c,METAL)
					if stage==2:rod(p+fall,p-Z*.367,.023,AURUM,METAL,4,.006)
				13:
					var k:=Z*(.134+.024*sin(i))
					face([p+d*.064,p-k,p-Z*.321+d*.104],CHALK,TILE)
					face([p-k,p+d*.192-k,p-Z*.321+d*.104],LAKE if stage in [1,4] else HOAR,GLASS)
				14:
					for j in 4:
						var t:=PI*(.16*j+.216)
						var u:=PI*(.16*j+.376)
						var base:=p-Z*.157
						face([base,base+(d*sin(t)+Z*cos(t))*.193,base+(d*sin(u)+Z*cos(u))*.193],SEASHELL if j%2 else PATINA,CLOTH)
				16:
					var tip:=p-Z*.273+d*.113
					face([p,tip,p-Z*.356,p-Z*.181-d*.089],SPINEL if i%(stage+2)==0 else BRONZE,METAL)
				17:
					if i%3==0:continue
					for j in 3:
						var v:=p-Z*.116+d*(j-1)*.109
						face([p,v-Z*.111+d*.037,v-Z*.129-d*.037],MARROW,CLOTH)
	if region==12 and stage==1:_tunnel_frames(plan)

func _margin(plan):
	var strips:=[]
	for z in range(-plan.half+1,plan.half):
		for x in range(-plan.half+1,plan.half):
			var p:=Vector2i(x,z)
			if not plan.open(p):continue
			for d:Vector2i in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				if plan.open(p+d):continue
				strips.append([p,d])
				break
	var count:=mini(strips.size(),[0,12,22,35][grade])
	for j in count:
		var line:Array=strips[(j*strips.size()/count+plan.seed_value)%strips.size()]
		var inward:Vector2=-Vector2(line[1])
		var p:=Vector2(line[0])-inward*.371
		frame=Transform3D(Basis(U,atan2(inward.x,inward.y)),_xyz(p,.037))
		edge_count+=1
		var c:=pigment if j%2 else worn
		for i in 2:
			var chip:=Vector3(.169*i-.078,.016,.015)
			var h:=rng.randf_range(.134,.312)
			match region:
				11,13,16:_prism(chip,chip+Vector3(.063,h,.077),.089,c)
				12:rod(chip,chip+Vector3(.124,.066,.121),.065,c,METAL,5,.072)
				14:face([chip,chip+X*.171,chip+Z*.149],c,TILE)
				17:rod(chip,chip+Vector3(-.082,h,.129),.048,MARROW,CLOTH,5,.004)
				_:_rubble_at(chip,h,c,i+j)

func _rubble_at(chip:Vector3,h:float,c:Color,_i:int):
	rod(chip,chip+Vector3(.042,.331*h,.04),.076,c,TILE,4,.023)

func _clear_surface():
	frame=Transform3D.IDENTITY
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()

func moving()->ArrayMesh:
	_clear_surface()
	travel=U*(.741 if stage%2==0 else -.672)
	var p:=Vector3(0,1.422,.311)
	match region:
		11:
			for i in (4+stage):
				var a:=TAU*i/(4+stage)
				var dir:=Vector3(cos(a),sin(a),.077)
				_prism(p,p+dir*.705,.165,HOAR)
			jewel(0,p.y,.446,.188,SILVER)
		12:
			match stage:
				0:
					_chain(p+U*.422,1.267,6)
					_basket(p-U*.218,.878,BEAM,true)
				1:
					# Two sliding locks over a rack of rail keys.
					for s:float in S:
						rod(p+X*s*.414-U*.564,p+X*s*.414+U*.67,.086,IRON,METAL,sides)
					for j in 4:box(0,1.011+.318*j,.376,1.094,.131,.092,OAK,WOOD)
				2:
					for j in 5:
						var v:=p+Vector3((j-2)*.253,.931-.099*(j%2),.09)
						_prism(p-U*.338,v,.168,AURUM)
				3:
					_chain(p+U*.209,1.318,5)
					stone(p,Vector3(.333,.326,.231),SOOT,TILE,sides)
					for s:float in S:rod(p+Z*.184,p+X*.272*s+U*.229+Z*.193,.035,LAVA,LIGHT,4)
				4:
					for j in 4:
						for k in 4-j:
							ashlar(p+Vector3((k-1.5+.5*j)*.298,j*.16,0),Vector3(.14,.071,.136),.017,AURUM,METAL)
		13:
			for i in 3+stage:
				var v:=p+X*(i-1-.5*stage)*.211
				_prism(v+U*.826,v-U*(.381+.196*sin(i*1.77)),.109,LAKE if stage in [1,4] else GLACIER)
		14:
			if stage==0:_basket(p,.916,CEDAR,false)
			if stage==1:
				for s:float in S:
					rod(p,p+X*s*.513+U*.262,.097,PATINA,METAL,sides)
					jewel(.513*s,p.y+.26,.311,.166,COPPER)
			if stage==4:flag(0,1.577,.323,1.137,1.433,PATINA)
		16:
			if stage==4:
				stone(p,Vector3(.246,.416,.156),SPINEL,METAL,sides)
				for s:float in S:
					for i in 4:
						var v:=p+Vector3(s*.443,.239*i-.327,.111)
						rod(p,v,.044,INLAY,METAL,7)
						rod(v,v+X*.264*s-U*.104,.029,BRASS,METAL,7,.003)
			else:_web(p,.627+stage*.071,5+stage)
		17:
			for i in 3+stage:
				var v:=p+X*(i-1-.5*stage)*.227+U*.581
				rod(v,v-U*.784,.029,BONE_ASH,CLOTH,sides)
				rod(v-U*.777,v-U*(1.089+.114*sin(i)),.095,MARROW,CLOTH,sides,.009)
			box(0,p.y+.58,.312,.857+.231*stage,.089,.097,SOOT,WOOD)
	return finish()
