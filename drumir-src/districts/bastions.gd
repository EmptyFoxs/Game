extends "res://districts/skyline.gd"

# Local episodes from the novels, scaled to the camera. Construction stays
# on the occupied plinths, with the gaps between them open to travellers.
const BASALT=Color("303344")
const GARNET=Color("d91243")
const PEONY=Color("ff83a1")
const Outposts=preload("res://districts/plans.gd")

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	if kind=="relic":
		_local(palette,theme,kind)
		var plan:Array=Outposts.PLANS[province]
		var yaw:float=plan[2]-.518
		for s in S:
			var at:=start(Vector3(plan[3]*s,0,-.6).rotated(Vector3.UP,yaw),yaw)
			match province:
				1:_gnoll_stakes(s)
				2:_rib_spurs(s)
				5:_lists(s)
				10:
					for j in 2:
						var previous:=start(Vector3((j-.5)*.975,.071,.87),-.109*s,.808)
						_warrior()
						frame=previous
				11:_snow_drift(s)
				12:_spoil(s)
				13:_dwarf_seal(s)
				20:_time_wing(s)
				27:_stone_cell(s)
				28:_grille(s)
				30:_open_leaf(s)
				31:_quiver(s)
				32:_forward_tower(s)
				33:_arrows(s)
				34:_idol(s)
			frame=at
	return super.build(palette,theme,kind)

# Gnoll Hollow. A low fence with chipped points and tattered standards.
func _gnoll_stakes(s:float):
	for i in 7:
		var x:=(i-3)*.268
		var h:=.88+.173*sin(i*2.903+s)
		rod(Vector3(x,0,.707),Vector3(x,h,.742),.159,vary(BEAM),WOOD,7)
		ring(x,.742,h,.155,h+.371,0.,OAK,WOOD,7)
	box(0,.479,.83,1.961,.152,.103,OAK,WOOD)
	var p:=Vector3(.723*s,0,-.442)
	rod(p,p+Vector3(.285*s,3.32,0),.098,BEAM)
	var last:=p+Vector3(.258*s,3.174,0)
	for i in 7:
		var q:=last+Vector3(.251*s,.054*cos(i),.111*sin(i*1.42))
		var drop:=Vector3.DOWN*(.621+.168*sin(i*8.12))
		face([last,q,q+drop,last+Vector3.DOWN*.71],vary(Color("933f21"),.55,1.13),CLOTH)
		if i%2==0:face([q+drop,last+Vector3.DOWN*.71,q+Vector3.DOWN*1.047],BEAM,CLOTH)
		last=q

# Klan, ch. 9. Layers of ribs turn inward over the dragon's spine.
func _rib_spurs(s:float):
	for j in 4:
		var z:=-.627+j*.409
		var p:=Vector3(s*.437,.097,z)
		var q:=Vector3(s*(1.14-j*.127),2.218-.138*j,z)
		var tip:=Vector3(s*(.817-j*.308),3.193-.187*j,z-.091)
		rod(p,q,.239,IVORY,STONE,7,.189)
		rod(q,tip,.194,IVORY,STONE,7,.134)
		rod(tip,tip+Vector3(-s*(1.069+.11*j),.613,-.119),.143,IVORY,STONE,7,0.)
		jewel(p.x,.479,p.z,.381,IVORY,STONE)

func _dragon():
	if province!=2:
		super._dragon()
		return
	var old:=start(Vector3.ZERO,0.,1.21)
	super._dragon()
	# Brow ridges, narrow nasal bones, curved outer tusks and ember eyes.
	for s in S:
		rod(Vector3(s*.13,2.081,.953),Vector3(s*.886,2.311,.534),.127,IVORY,STONE,7,.172)
		rod(Vector3(s*.716,1.576,.604),Vector3(s*.847,.676,.862),.174,IVORY,STONE,7,.102)
		rod(Vector3(s*.847,.676,.862),Vector3(s*.674,.119,.984),.103,IVORY,STONE,7,0.)
		rod(Vector3(s*.328,1.801,.794),Vector3(s*.148,1.546,.951),.133,IVORY,STONE,6,.07)
		jewel(.459*s,1.914,.953,.118,Color("ff6909"),LIGHT)
		for j in 3:
			var p:=Vector3(s*.736,1.861+j*.13,.253-j*.197)
			rod(p,p+Vector3(s*(.78-.085*j),.329+j*.164,-.079),.263,IVORY,STONE,6,0.)
	frame=old

# The Forest Castle's upper arena and lower cells share red-roofed towers.
func _lists(s:float):
	for j in 3:
		var z:=.667-.468*j
		box(0,.363+j*.301,z,1.836,.175,.463,OAK,WOOD)
		for k in S:box(k*.686,.147+j*.152,z,.166,.393+j*.304,.192,BEAM,WOOD)
	for k in S:
		var x:float=.807*k
		band(x,.83,.016,.071,1.071,BRASS,METAL,6)
		jewel(x,1.108,.83,.097,BRASS)
	flag(0,.906,.851,1.214,.741,ROSE if s<0 else Color("2866a6"))

func _grille(s:float):
	for j in 8:
		var x:=(j-3.5)*.264
		box(x,1.313,.796,.071,2.539,.085,IRON,METAL)
	for j in 3:
		box(0,.151+j*1.166,.799,2.059,.134,.154,SOOT,METAL)
		for k in S:jewel(.878*k,.158+j*1.166,.905,.068,BRONZE)
	box(s*.495,1.296,.921,.364,.339,.131,BRASS,METAL)
	jewel(s*.495,1.277,1.017,.069,SOOT)
	for k in S:
		box(.938*k,1.32,0,.109,2.58,1.556,BEAM,WOOD)
		for j in 4:box(.923*k,2.66,(j-1.5)*.47,.328,.366,.439,STONE_GREY)

func _dome():
	# The mother crystal beneath the shield in Sryv. Its small copies are
	# set in gold. The cats still stand watch at the flanking grilles.
	for i in 8:
		var a:=i*TAU/8.
		var p:=polar(0,.071,0,.993,a)
		rod(p,Vector3.UP*2.573,.053,BRASS,METAL,5,.017)
		jewel(p.x,.163,p.z,.176,GARNET,LIGHT)
		for j in 7:
			var t:=(j+1)*PI/14.
			var q:=polar(0,sin(t)*2.765,0,1.134*cos(t),a)
			rod(p,q,.022,WATER_BLUE,GLASS,5)
			p=q
	ring(0,0,.198,.117,1.931,.818,GARNET,GLASS,7)
	ring(0,0,1.931,.818,2.588,0.,GARNET,LIGHT,7)
	jewel(0,2.766,0,.104,BRASS)

func _snow_drift(s:float):
	for i in 6:
		var x:=(i-2.5)*.278
		var h:=.473+.271*sin(i*1.448+s)
		ring(x,.51,.051,.439,h,.132,SNOW,STONE,7)
		ring(x,.51,h,.132,h+.111,0.,SNOW,STONE,7)

func _spoil(s:float):
	for i in 23:
		var a:=i*2.401
		var r:=.84-i*.028
		var p:=Vector3(.156*s+r*sin(a),.212+i*.031,r*cos(a)*.68+.211)
		jewel(p.x,p.y,p.z,.346,vary(STONE_GREY),STONE)
		if i%3==0:jewel(p.x,p.y+.147,p.z+.157,.193,BRASS,METAL)

func _dwarf_seal(s:float):
	for j in 3:
		for i in 3:
			var x:=(i-1)*.598
			var y:=.29+j*.486
			box(x,y,.586,.582,.467,.417,vary(Color("70708c")))
			var p:=Vector3(x,y,.809)
			rod(p-Vector3.UP*.151,p+Vector3.UP*.151,.026,light,LIGHT)
			for k in S:
				match (i+j*2)%3:
					0:rod(p,p+Vector3(.128*s,.139*k,0),.03,light,LIGHT)
					1:rod(p+Vector3.UP*.119,p+Vector3(.143*k,-.043,0),.027,light,LIGHT)
					2:rod(p+Vector3.DOWN*.089,p+Vector3(.151*k,.123,0),.026,light,LIGHT)
	jewel(0,1.511,.611,.236,light,LIGHT)

func _time_wing(s:float):
	var root:=Vector3(s*.241,1.849,.373)
	for j in 11:
		var a:=.31+j*.103
		var out:=Vector3(s*cos(a),sin(a),-.073)
		var up:=Vector3(-s*sin(a),cos(a),0)*.151
		var mid:=root+out*(.94+j*.052)
		var tip:=root+out*(1.427+j*.094)+Vector3(0,-.338,.137)
		face([root,mid+up,tip,mid-up],IVORY if j%2 else SNOW,STONE)
		rod(root,tip,.042,BRASS,METAL,4,.003)
	_medal(root,.37,BRASS,METAL)
	jewel(root.x,root.y,root.z+.062,.223,FIRE,LIGHT)

# The Grey Bastion. Inspection arch and steel door on either side of the
# chained hound. The walls are built in courses of individual rough blocks.
func _stone_cell(s:float):
	for k in S:
		for j in 6:
			box(.838*k,.256+j*.496,.422,.376,.481,.81,vary(wall))
	for i in 9:
		var a:=PI*i/9.
		var b:=PI*(i+1)/9.
		var p:=Vector3(.859*cos(a),2.886+.725*sin(a),.575)
		var q:=Vector3(.859*cos(b),2.886+.725*sin(b),.575)
		rod(p,q,.257,wall,STONE,6)
		if s<0:rod(p+Vector3.BACK*.291,q+Vector3.BACK*.291,.068,Color("66e8ff"),LIGHT,7)
	if s<0:
		for k in S:
			box(.807*k,1.437,.864,.112,2.91,.084,Color("66e8ff"),LIGHT)
	else:
		for j in 5:box((j-2.)*.273,1.451,.793,.264,2.856,.11,IRON,METAL)
		for j in 3:
			box(0,.427+j*.996,.851,1.364,.173,.095,SOOT,METAL)
			for k in S:jewel(k*.51,.427+j*.996,.922,.059,BRASS)
		box(-.39,1.388,.917,.339,.456,.094,BRONZE,METAL)
		jewel(-.39,1.399,.984,.087,SOOT)

func _soul():
	# Sryv, ch. 13. Articulated dark neck plates, scarlet eyes, blue claws.
	# Pose a life-size effigy on the plinth, tethered to the Soul Stone.
	var fur:=Color("242531")
	var steel:=Color("596379")
	band(-.681,-.401,.0,.218,1.786,IRON,METAL,8)
	band(-.681,-.401,1.749,.376,.126,BRASS,METAL,8)
	jewel(-.681,2.141,-.401,.386,Color("b1214b"),GLASS)
	band(-.681,-.401,2.379,.138,.096,BRASS,METAL,7)
	var at:=start(Vector3(.183,0,.014),-.808)
	var hip:=Vector3(0,.759,-.576)
	var chest:=Vector3(.0,1.169,.212)
	var head:=Vector3(.0,1.558,.631)
	rod(hip,chest,.326,fur,STONE,9,.473)
	jewel(0,.763,-.579,.381,fur,STONE)
	rod(chest,head,.433,fur,STONE,8,.263)
	for j in 4:
		var p:=chest.lerp(head,j*.167)
		rod(p,p+Vector3(0,.097,.108),.462-.034*j,steel if j%2 else IRON,METAL,8,.429-.034*j)
	jewel(.0,1.567,.63,.397,fur,STONE)
	rod(head,head+Vector3(0,-.074,.489),.251,fur,STONE,7,.139)
	jewel(.0,1.516,1.104,.142,DARK,STONE)
	rod(Vector3(.0,1.421,.654),Vector3(.0,1.287,1.069),.141,fur,STONE,6,.076)
	for s in S:
		rod(Vector3(.236*s,1.744,.633),Vector3(.315*s,2.063,.484),.178,fur,STONE,5,0.)
		jewel(.208*s,1.657,.878,.087,Color("ff2108"),LIGHT)
		rod(Vector3(.129*s,1.433,.98),Vector3(.118*s,1.294,1.),.043,IVORY,STONE,5,0.)
		for j in 2:
			var front:=j==1
			var joint:=Vector3(s*.282,.38,.329+.169*s if front else -.811)
			var foot:=Vector3(s*.299,.127,.633+.145*s if front else -.509)
			rod(chest if front else hip,joint,.194,fur,STONE,7,.107)
			rod(joint,foot,.123,fur,STONE,7,.074)
			jewel(foot.x,foot.y,foot.z,.171,fur,STONE)
			for i in 3:
				var claw:=foot+Vector3((i-1)*.084,-.052,.08)
				rod(claw,claw+Vector3(0,-.043,.148),.043,Color("69cdfd"),GLASS,5,0.)
	rod(hip,Vector3(0,1.017,-1.119),.132,fur,STONE,7,.094)
	rod(Vector3(0,1.017,-1.119),Vector3(.064,1.451,-1.18),.096,fur,STONE,7,0.)
	frame=at
	# Sagging steel leash, with alternating links.
	for j in 9:
		var t:=j*.125
		var p:=Vector3(-.677+.791*t,1.519-.413*sin(t*PI),-.313+1.02*t)
		var v:=Vector3(.089,.0,-.081) if j%2 else Vector3.UP*.117
		var u:=Vector3(.081,-.151*cos(t*PI),.082)
		for k in S:
			rod(p-u,p+v*k,.039,BRASS,METAL,5)
			rod(p+u,p+v*k,.039,BRASS,METAL,5)

# Asmodeus' Lesser Citadel. Unmanned, open gates under the high spires.
func _open_leaf(s:float):
	var at:=start(Vector3(.134*s,.0,.579),-.458*s)
	frame.basis=frame.basis.scaled_local(Vector3(.651,1.,1.))
	for i in 7:
		var x:=s*(.132+.273*i)
		var h:=3.132+.447*sin(i*PI/6)
		box(x,h*.5,0,.269,h,.137,Color("532435"),METAL)
		rod(Vector3(x,h,0),Vector3(x,h+.432,0),.131,IRON,METAL,5,0.)
	for j in 3:box(.932*s,.438+j*1.121,0,1.964,.144,.257,BRONZE,METAL)
	for k in S:
		var p:=Vector3(.932*s,1.512,.145*k)
		for d in S:
			rod(p+Vector3.UP*(d*1.11),p+Vector3(.627,0,0),.059,FIRE,GLASS)
			rod(p+Vector3.UP*(d*1.11),p-Vector3(.627,0,0),.059,FIRE,GLASS)
	frame=at
	for i in 3:
		var x:=s*(.339*i-.331)
		var h:=4.711-absf(x)*2.
		ring(x,-.592,.1,.369,h-.967,.182,SOOT,STONE,6)
		ring(x,-.592,h-.967,.241,h,0.,Color("b0262a"),METAL,6)
		jewel(x,h,-.592,.087,FIRE,LIGHT)

func _ballista():
	if province!=31:
		super._ballista()
		return
	# Seventh tower. A rising gun platform with corbels under its crown.
	ring(0,0,.0,1.041,1.536,.881,wall,STONE,10)
	band(0,0,.206,1.071,.174,Color("a75031"),STONE,10)
	for i in 10:
		var a:=(i+.5)*TAU/10
		var prev:=start(polar(0,0,0,.904,a),a)
		box(0,.852,.027,.146,.583,.081,SOOT)
		box(0,1.361,.064,.232,.316,.276,BRONZE)
		box(0,1.821,.081,.417,.331,.282,wall)
		frame=prev
	band(0,0,1.491,1.197,.196,OAK,WOOD,10)
	var old:=start(Vector3.UP*1.711,.821,1.221)
	super._ballista()
	frame=old

func _quiver(s:float):
	for j in 5:
		var p:=Vector3((j-2)*.204,.088,.694)
		var tip:=p+Vector3((j-2)*.143,1.88+.214*cos(j+s),.15)
		rod(p,tip,.057,BEAM)
		rod(tip,tip+Vector3((j-2)*.039,.383,.026),.122,IRON,METAL,5,0.)
		for k in S:rod(p,p+Vector3(.093*k,.423,.035),.051,ROSE,CLOTH)
	for k in S:box(.482*k,.626,.683,.111,1.151,.164,BEAM,WOOD)
	box(0,1.142,.881,1.421,.147,.163,BRONZE,METAL)

# The overhanging profiles of Yavanna's basalt bastions protect each walk.
func _forward_tower(s:float):
	for i in 5:
		var x:=(i-2.)*.413
		var p:=Vector3(x,.054,.497)
		rod(p,p+Vector3(x*.107,1.917,.241),.293,BASALT,STONE,6,.338)
		rod(p+Vector3(0,.594,.321),p+Vector3(0,1.207,.356),.064,DARK,STONE,6)
		box(x,2.268,.611,.273,.472,.411,BASALT)
	box(0,1.962,.574,2.354,.248,.829,IRON)
	for k in S:
		rod(Vector3(.85*k,1.947,.493),Vector3(.901*k,2.981,.493),.081,BEAM)
	box(0,2.994,.469,2.722,.149,1.097,BASALT)
	box(0,3.076,1.021,2.788,.126,.126,BRASS,METAL)
	flag(s*.481,2.738,.992,.723,1.522,Color("397442"))

# Battle, ch. 16. The dispatch at Jade Pillar records the attack by Sho.
# The marks of the siege are an interpretation, not a stated floor plan.
func _arrows(s:float):
	# A broken shield wall and the red-fletched arrows stuck in it.
	var at:=start(Vector3(0,.0,.843),-.25*s)
	for i in 7:
		var x:=(i-3)*.257
		var h:=1.933-.056*absf(i-3)
		box(x,h*.5,.0,.242,h,.107,Color("77332c") if i%2 else Color("b5332f"),WOOD)
		if i in [0,6]:box(x,.931,.042,.135,1.923,.106,BRASS,METAL)
	for j in 2:box(0,.273+j*1.297,.043,1.779,.083,.126,BRASS,METAL)
	_medal(Vector3(0,.974,.139),.479,BRASS,METAL)
	_medal(Vector3(0,.974,.157),.387,Color("278055"),GLASS)
	jewel(0,.98,.202,.264,BRASS,METAL)
	for j in 5:
		var p:=Vector3(s*(j-2)*.256,.513+.312*j,.089)
		var q:=p+Vector3(.463*s,.518+.259*sin(j),.758)
		rod(p,q,.031,BEAM)
		for k in S:rod(q,q+Vector3(k*.087,.193,.191),.064,ROSE,CLOTH,4,.014)
	frame=at

# Path of a Young God, the road to the Chancery. The two sleeping beast
# gods have different silhouettes, but both carry the white brand.
func _idol(s:float):
	var at:=start(Vector3(-.231*s,.066,.729),-.282*s,1.147)
	var body:=Color("4e4a71") if s<0 else Color("78464b")
	var skin:=Color("9992b8") if s<0 else Color("b6895c")
	var y:=2.843 if s<0 else 2.561
	for k in S:
		var hip:=Vector3(k*.334,1.146,0)
		var foot:=Vector3(k*.54,.156,.297)
		rod(hip,foot,.342,body,STONE,7,.196)
		box(foot.x,.163,foot.z,.501,.271,.673,skin)
		var arm:=Vector3(.694*k,y-.434,0)
		var paw:=Vector3(.853*k,1.301,.317)
		rod(arm,paw,.377,body,STONE,8,.201)
		jewel(arm.x,arm.y,arm.z,.477,skin,STONE)
		jewel(paw.x,paw.y,paw.z,.256,BRASS)
		for j in 3:
			var p:=paw+Vector3(.099*(j-1),-.117,.052)
			rod(p,p+Vector3(.03*k,-.236,.186),.061,IVORY,STONE,5,0.)
	ring(0,0,.793,.498,y-.422,.843,body,STONE,9)
	band(0,0,1.223,.627,.173,BRASS,METAL,10)
	band(0,0,y-.471,.781,.162,BRONZE,METAL,10)
	jewel(0,y,.109,.794,skin,STONE)
	rod(Vector3(0,y,.264),Vector3(0,y-.19,.984),.364,body,STONE,8,.282)
	jewel(0,y-.182,.983,.301,body,STONE)
	for k in S:
		jewel(.333*k,y+.088,.631,.097,PEONY,LIGHT)
		var p:=Vector3(.456*k,y+.281,.083)
		if s<0:
			var q:=p+Vector3(.653*k,.319,0)
			rod(p,q,.244,IVORY,STONE,7,.146)
			rod(q,q+Vector3(.072*k,.67,.071),.15,IVORY,STONE,7,0.)
			rod(p+Vector3(0,-.182,.113),p+Vector3(.376*k,.114,.429),.081,BRONZE,METAL)
		else:
			rod(p,p+Vector3(.36*k,.451,.174),.294,body,STONE,6,0.)
			var q:=Vector3(.311*k,y-.394,.826)
			rod(q,q+Vector3(.233*k,.079,.371),.181,IVORY,STONE,7,.113)
			rod(q+Vector3(.233*k,.079,.371),q+Vector3(.314*k,.59,.397),.116,IVORY,STONE,7,0.)
	rod(Vector3(-.527,y+.081,.527),Vector3(-.277,y+.317,.507),.041,SNOW,LIGHT,5)
	frame=at

func _square():
	if province==32:
		# A narrow approach between the trenches. Flower offerings remain
		# in the round sanctuary behind the line of forward towers.
		roadside=false
		_strip(0,-1.614,11.947,5.528,.014,BASALT,STONE)
		for j in 5:
			for i in 9:
				var x:=(i-4)*1.302
				var z:=(j-2)*1.044-1.617
				_strip(x,z,1.266,1.013,.026,vary(Color("484b60")),STONE)
		_strip(0,-.311,3.46,10.311,.033,BASALT,STONE)
		for i in 11:_strip(0,-5.01+i*.927,3.379,.881,.042,vary(Color("616276")),STONE)
		for s in S:
			_strip(s*3.929,2.261,4.492,2.097,.021,DARK,STONE)
			for k in S:_strip(3.943*s,2.261+k*1.066,4.613,.113,.05,BASALT,STONE)
			for j in 11:
				for k in S:
					var x:float=s*(1.931+j*.392)
					_diamond(x,2.261+.516*k,.168,.418,.051,IRON,STONE)
					_diamond(x,2.261+.51*k,.082,.286,.059,STONE_GREY,STONE)
		_medallion(Vector3.UP*.046,2.133,Color("326042"),STONE,20)
		for i in 12:_ray(i*PI/6.,1.115,2.102,.341,.061,BRASS,Color("e193a5"),STONE)
		return
	if province==28:
		roadside=false
		for i in 11:
			for j in 7:
				var x:=(i-5)*1.034
				var z:=(j-3)*1.247
				_strip(x,z,1.013,1.227,.029,vary(Color("545466")),STONE)
				if absf(x)<2.18 and absf(z)<2.79:
					_diamond(x,z,.487,.591,.04,Color("833249"),STONE)
		for s in S:
			_strip(s*3.71,-.506,1.827,6.41,.031,IRON,METAL)
			for j in 17:_strip(s*3.71,-3.43+j*.367,1.743,.219,.042,DARK,STONE)
		for i in 8:
			var p:=polar(0,.049,0,2.254,(i+.5)*PI/4.)
			_diamond(p.x,p.z,.153,.237,.061,GARNET,GLASS)
		return
	super._square()
	match province:
		5:
			# Moat with plank crossings on the two approaches.
			var at:=start(Vector3.ZERO)
			frame.basis=frame.basis.scaled_local(Vector3(1.432,1.,.904))
			for j in 48:
				if j%24 in [0,1,22,23]:continue
				var a:=j*TAU/48.
				_slab(a,a+TAU/48.,4.511,5.433,.031,Color("288a8b"),WATER)
				_slab(a,a+.123,5.434,5.567,.041,IVORY,STONE)
			frame=at
		11:
			# Ore tracks crossing the ice on the downhill side of the keep.
			var track:=start(Vector3(-3.492,0,-.918),-.273)
			for j in 13:_strip(0,.638+j*.441,1.514,.205,.061,BEAM,WOOD)
			for k in S:_strip(k*.492,3.262,.081,5.923,.071,IRON,METAL)
			frame=track
		12:
			# A single mountain stream curls behind the rails. Its cut
			# banks broaden into irregular gravel pools at both ends.
			for j in 31:
				var x:=(j-15)*.481
				var z:=-4.368+.071*x*x+.357*cos(.917*x)
				var r:=.632+.102*sin(x*1.3)+.384*pow(absf(x)*.138,5.)
				_medallion(Vector3(x,.006+j*.00013,z),r+.222,Color("756456"),STONE,9)
				_medallion(Vector3(x,.011+j*.00013,z),r,Color("237681"),WATER,9)
				for k in S:
					var p:=Vector3(x+.114*sin(j),.019+float(j%3)*.001,z+k*(r+.038*cos(j)))
					_medallion(p,.169+.053*sin(j*1.943),vary(STONE_GREY),STONE,6)
		34:
			for s in S:
				var x:float=s*3.818
				_strip(x,2.723,4.256,1.479,.047,BASALT,STONE)
				_strip(x,2.723,3.934,1.187,.054,Color("95b337"),WATER)
				for i in 29:
					var p:=Vector3(x+1.79*sin(i*2.541),.063,2.723+.404*cos(i*3.611))
					_medallion(p,.056+.033*sin(i*.238),Color("defc78"),GLASS,8)

func _fence():
	if province==32:
		# Aule's wall across the canyon, with a projecting parapet. Keep the
		# spikes in the outside ditch, away from the navigable inner street.
		box(0,1.561,-.183,10.,3.311,.686,BASALT)
		box(0,3.232,-.227,10.,.417,1.28,IRON)
		for i in 11:box((i-5)*.883,3.658,-.11,.596,.447,.662,BASALT)
		for s in S:
			var x:float=s*2.5
			ring(x,-.689,-.213,.848,3.352,1.282,BASALT,STONE,8)
			band(x,-.689,3.332,1.282,.193,IRON,STONE,8)
			for k in S:box(x+k*.719,4.023,-.716,.146,1.381,.196,BEAM,WOOD)
			box(x,4.627,-.684,2.944,.211,2.814,BASALT)
		box(0,.016,-2.51,10.,.112,1.637,DARK)
		for j in 18:
			var p:=Vector3((j-8.5)*.548,.052,-2.306)
			rod(p,p+Vector3(.0,.866,-.402),.171,IRON,METAL,5,0.)
		return
	super._fence()
	if province==27:
		for j in 3:
			for i in 6:
				box((i-2.5)*1.667,.306+j*.533,.152,1.639,.507,.522,vary(wall))

func _arch():
	if province==32:
		# Timber belongs to the sanctuary, the military gate is basalt.
		for s in S:
			var x:float=2.928*s
			ring(x,.0,.0,.911,4.114,1.029,BASALT,STONE,8)
			band(x,0,4.053,1.221,.331,IRON,METAL,8)
			for i in 8:
				var a:=i*PI/4.
				var p:=polar(x,4.366,0,.983,a)
				rod(p,p+Vector3.UP*.511,.196,BEAM)
			box(x,4.984,0,2.591,.316,2.461,BASALT)
			for j in 3:
				var p:=Vector3(x+(j-1.)*.412,1.515,.934)
				rod(p,p+Vector3.UP*.83,.084,DARK,STONE)
			flag(x,3.911,1.112,1.084,1.673,Color("297347"))
			rod(Vector3(x,2.537,0),Vector3(s*1.132,3.983,0),.313,BASALT,STONE,6)
		box(0,4.161,0,5.717,.643,1.171,BASALT)
		for j in 6:box((j-2.5)*.723,4.571,.309,.444,.624,.546,BASALT)
		for j in 12:
			var x:=(j-5.5)*.367
			rod(Vector3(x,3.975,.451),Vector3(x,3.289,.451),.126,IRON,METAL,5,0.)
		return
	super._arch()
	match province:
		1:
			for s in S:
				var at:=start(Vector3(2.912*s,0,.284))
				_gnoll_stakes(s)
				frame=at
		11,12:
			# Mine timbers and a pair of ore hoists under the snow line.
			for s in S:
				var x:float=s*2.88
				_wheel(Vector3(x,4.239,.812),.66)
				rod(Vector3(x,4.239,.812),Vector3(x,1.071,.812),.043,BEAM)
				if province==11:
					for i in 6:
						var p:=Vector3(s*(.913+i*.427),4.316,.417)
						rod(p,p+Vector3.DOWN*(.351+.251*sin(i)),.111,SNOW,GLASS,5,0.)
		27:
			for i in 17:
				var a:=i*PI/17.
				var b:=(i+1)*PI/17.
				rod(Vector3(cos(a)*2.127,2.57+1.63*sin(a),.427),Vector3(cos(b)*2.127,2.57+1.63*sin(b),.427),.114,Color("72edff"),LIGHT,7)
			for s in S:band(2.127*s,.427,0,.118,2.57,Color("72edff"),LIGHT,7)
		30:
			for s in S:
				var at:=start(Vector3(2.911*s,.0,.642))
				_open_leaf(s)
				frame=at
		34:
			for s in S:
				var at:=start(Vector3(s*2.384,.0,.813),-s*.489,1.171)
				box(s*.741,2.402,0,1.48,4.821,.122,Color("7533ab"),METAL)
				for i in 3:
					var x:float=s*(.146+i*.596)
					box(x,2.396,.092,.116,4.818,.085,Color("421f61"),METAL)
					for j in 10:jewel(x,.241+j*.477,.161,.091,PEONY,GLASS)
				frame=at

func _keep():
	super._keep()
	match province:
		5,28:
			for s in S:
				var x:float=2.51*s
				ring(x,.162,5.371,1.533,8.783,.114,Color("aa3d32"),TILE,9)
				band(x,.162,5.292,1.532,.143,IVORY,STONE,9)
				band(x,.162,8.724,.071,.923,BRASS,METAL,7)
				flag(x,9.586,.162,.883,.613,cloth)
		11:
			for s in S:
				var p:=Vector3(2.527*s,1.453,1.768)
				rod(p-Vector3(.611,.684,0),p+Vector3(.631,.785,0),.086,BEAM)
				rod(p+Vector3(.231,1.003,0),p+Vector3(1.031,.536,0),.135,SNOW,METAL,5,.041)
		30:
			# Open shutters on the inner keep as well as the perimeter gate.
			box(0,1.236,1.456,1.942,1.979,.041,Color("160d21"))
			for s in S:
				var at:=start(Vector3(s*.968,.254,1.488),-.848*s)
				box(s*.478,1.069,0,.968,2.131,.116,Color("7b2936"),METAL)
				for j in 3:box(s*.477,.267+j*.788,.071,.972,.084,.081,BRONZE,METAL)
				jewel(s*.83,1.063,.171,.092,FIRE,GLASS)
				frame=at
		34:
			for s in S:
				var x:float=2.539*s
				for j in 8:
					var r:=j*PI/16.
					var q:=(j+1)*PI/16.
					ring(x,.261,5.312+sin(r)*1.674,cos(r)*1.432,5.312+sin(q)*1.674,cos(q)*1.432,BRASS,METAL,12)
				jewel(x,7.074,.261,.227,BRASS)

func _vault(cave:bool):
	super._vault(cave)
	if not cave:return
	match province:
		1:
			for s in S:
				var at:=start(Vector3(s*1.942,0,1.122),0.,.892)
				_gnoll_stakes(s)
				frame=at
		11,12:
			for s in S:
				rod(Vector3(s*1.147,.0,1.753),Vector3(s*1.147,3.161,1.753),.143,BEAM)
				rod(Vector3(s*1.147,1.98,1.753),Vector3(s*.478,2.983,1.753),.123,OAK)
				var at:=start(Vector3(s*2.009,0,1.233),0.,.731)
				_spoil(s)
				frame=at
			box(0,2.96,1.75,3.716,.281,.293,BEAM,WOOD)
		13:
			for s in S:
				var at:=start(Vector3(s*1.86,0,1.094))
				_dwarf_seal(s)
				frame=at

# The baskets sit on the lip of a dark cave, reached by a beaten trail.
func _baskets():
	var dirt:=Color("916144")
	ring(0,-.245,0,1.137,1.763,.758,dirt,STONE,9)
	ring(0,-.245,1.763,.761,2.153,.523,Color("ac7b49"),STONE,9)
	band(0,-.245,2.15,.522,.079,Color("9e8139"),STONE,9)
	box(0,.842,.694,1.373,1.628,.27,Color("201820"))
	for i in 10:
		var t:=PI*i/9.
		var p:=Vector3(.845*cos(t),.817+1.035*sin(t),.652)
		jewel(p.x,p.y,p.z,.327,vary(dirt),STONE)
	for s in S:
		rod(Vector3(.743*s,0,.807),Vector3(.682*s,1.574,.827),.102,BEAM)
		for j in 3:
			var x:float=s*(.113+j*.127)
			rod(Vector3(x,2.184,0),Vector3(x+.164*s,2.609-.111*j,.077),.043,OAK)
	box(0,1.486,.844,1.721,.177,.169,BEAM,WOOD)
	var at:=start(Vector3(.287,.04,.886),.1,.481)
	super._baskets()
	frame=at

func _bell():
	super._bell()
	var at:=start(Vector3(-.107,.0,.526),.156)
	box(0,.318,0,1.23,.141,.604,BEAM,WOOD)
	for k in S:
		box(0,.524,k*.276,1.264,.289,.067,IRON,METAL)
		box(k*.59,.524,0,.064,.289,.557,IRON,METAL)
		for j in S:
			_wheel(Vector3(k*.372,.202,j*.323),.213)
			box(k*.472,.524,j*.313,.048,.303,.067,BRONZE,METAL)
	frame=at
	for i in 19:
		jewel(.417*sin(i*2.742),.677+.053*sin(i),.518+.238*cos(i),.151,vary(SNOW),METAL)

func _source():
	if province!=30:
		super._source()
		return
	# A concealed spring, visible through a break in the obsidian.
	ring(0,0,.026,1.048,.436,.997,SOOT,STONE,12)
	band(0,0,.421,.997,.059,Color("fb6228"),LIGHT,12)
	for i in 11:
		var a:=i*TAU/11.
		var p:=polar(0,.311,0,.899,a)
		var q:=polar(0,1.463-.831*cos(a),0,.688,a)
		rod(p,q,.323,BASALT,STONE,6,.201)
		rod(q,q+Vector3(-.156*p.x,.341,-.171*p.z),.209,SOOT,STONE,6,0.)
	for i in 6:
		var p:=polar(0,.517,0,.482,i*PI/3)
		rod(p,Vector3(0,1.436,0),.043,Color("fbb140"),GLASS,6,.011)
	jewel(0,1.339,.091,.399,Color("ef3721"),GLASS)
	jewel(0,2.018,.091,.123,Color("ff8323"),LIGHT)
