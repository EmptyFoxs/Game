extends "res://districts/bastions.gd"

# Distinct construction traditions on the small streets, independently
# of the city's state or the banners of the current owner.
var purpose:String

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	purpose=kind
	if kind=="street":
		_local(palette,theme,kind)
		school=Design.STYLES[province][0]
		aura=Color(Design.STYLES[province][3])
		_lamppost()
		return finish()
	return super.build(palette,theme,kind)

func _roof(a:float,b:float,y:float,h:float):
	if a<1.58 or purpose not in ["stable","inn","house","smithy","cellar"]:
		super._roof(a,b,y,h)
		return
	match province:
		1,4,8,21:_pelt(a,b,y,h)
		3,14,16,18,35:_cupola(a,b,y,h)
		6,11,15,17,19,26,30:_sawtooth(a,b,y,h)
		9,12,20,22,25:_barrel_vault(a,b,y,h)
		10,27,31,34:_fortified(a,b,y,h)
		13,23,29:_geode_roof(a,b,y,h)
		28,32:_bloom_roof(a,b,y,h)
		_:super._roof(a,b,y,h)

# An open weave of birch shingles, linden thatch, or tarred sailcloth.
func _pelt(a:float,b:float,y:float,h:float):
	var roundhouse:=province in [1,4]
	var c:Color={1:Color("d89f6b"),4:Color("ad843e"),8:BEAM,21:Color("687982")}[province]
	var count:=5 if province in [4,8] else 2
	if roundhouse:
		var r:=maxf(a,b)
		for j in count:
			var t:=float(j)/count
			var u:=(j+1.)/count
			var profile:=t*t if province==4 else t
			var cap:=u*u if province==4 else u
			var wide:=r*(1.-profile*.8)
			var narrow:=r*(1.-cap*.8)
			ring(0,0,y+h*t,wide,y+h*u,narrow*.886,vary(c),WOOD,14)
			ring(0,0,y+h*t-.094,wide,y+h*t,wide,OAK,WOOD,14)
			if j==count-1:band(0,0,y+h*u-.016,narrow,.089,BEAM,WOOD,14)
		for j in (3 if province==1 else 1):
			rod(Vector3(0,y+h-.573,0),Vector3((j-1)*.426,y+h+.536,.0),.074,BEAM)
		if province==4:
			for i in 24:
				var p:=polar(0,y,0,r,i*TAU/24)
				rod(p,p+Vector3.DOWN*(.156+.266*absf(sin(i*.92))),.057,c,WOOD,4,.013)
		return
	var lift:=h*1.136 if province==8 else h*.841
	for s in S:
		for j in count:
			var t:=float(j)/count
			var u:=(j+1.)/count
			var x:float=s*a*(1.-t)
			var z:float=s*a*(1.-u)
			var p:=Vector3(x,y+t*lift,b)
			var q:=Vector3(z,y+u*lift,b)
			var behind:=Vector3.FORWARD*b*2.
			_inlay([p,q,q+behind,p+behind],vary(c),WOOD if province==8 else CLOTH)
			rod(p,p+behind,.092,BEAM)
		var ridge:=Vector3(0,y+lift,b*s)
		face([Vector3(-a,y,b*s),Vector3(a,y,b*s),ridge],OAK,WOOD)
		for k in S:
			var end:=Vector3(a*k,y,b*s)
			rod(end,ridge,.101,BRONZE,METAL)
			if province==8:rod(ridge,ridge+Vector3(.474*k,.397,0),.093,OAK)
		_portal(0,y+.071,b*s+.066*s,.237,lift*.491)
	rod(Vector3(0,y+lift,b),Vector3(0,y+lift,-b),.127,OAK)
	if province==21:
		for i in 7:
			var x:=(i-3.)*a*.259
			rod(Vector3(x,y+lift*(1.-absf(x/a)),b+.053),Vector3(.8*x,y+.037,b+.207),.021,IVORY)
			jewel(x,y-.101,b,.141,ROSE if i%2 else IVORY,CLOTH)

func _cupola(a:float,b:float,y:float,h:float):
	box(0,y+.044,0,a*2.,.12,b*2.,wall)
	box(0,y+.143,0,a*1.921,.121,b*1.921,BRONZE,METAL)
	var r:=minf(a,b)*.868
	var count:=12 if province==3 else 16
	var rise:=h*(1.044 if province in [14,16] else .741)
	if province==18:rise=h*1.128
	for i in 4:
		var u:=i*PI*.125
		var v:=(i+1)*PI*.125
		var p:=r*(cos(u)+(.317*sin(u*PI/1.57) if province==18 else .0))
		var q:=r*(cos(v)+(.317*sin(v*PI/1.57) if province==18 else .0))
		for j in count:
			var a0:=j*TAU/count
			var a1:=(j+1)*TAU/count
			var l:=polar(0,y+.182+rise*sin(u),0,p,a0)
			var m:=polar(0,l.y,0,p,a1)
			var n:=polar(0,y+.182+rise*sin(v),0,q,a1)
			var t:=polar(0,n.y,0,q,a0)
			var col:=Color("398391") if province==14 else roof
			if province==35:col=IVORY
			if i==3:_inlay([l,m,t],col,TILE)
			else:_inlay([l,m,n,t],vary(col),TILE)
			if j%2==0:rod(l,t,.041,BRASS,METAL,5)
	var top:=y+rise+.176
	match province:
		3:
			for s in S:band(a*.79*s,0,y+.181,.206,.461,IVORY,STONE,8)
		14:
			band(0,0,top-.221,.443,.641,wall,STONE,9)
			ring(0,0,top+.419,.544,top+1.217,0.,BRASS,METAL,9)
		16:
			_halo(Vector3(0,top+.676,0),.751)
			jewel(0,top+.676,0,.318,aura,GLASS)
		18:
			rod(Vector3.UP*top,Vector3.UP*(top+.701),.067,BRASS,METAL)
			jewel(0,top+.747,0,.209,aura,GLASS)
		35:
			band(0,0,top-.164,.623,.189,BRASS,METAL,12)
			band(0,0,top+.027,.529,.118,roof,STONE,12)

# Asymmetric rows of gables, crowned by coping, ice, or foundry flues.
func _sawtooth(a:float,b:float,y:float,h:float):
	var count:=3 if province in [15,26,30] else 2
	var half:=a/count
	for j in count:
		var x:=(j*2.+1-count)*half
		var t:=start(Vector3(x,0,0))
		var height:=h*(.688+.198*j)
		if province in [11,15,30]:height*=1.372 if j==1 else 1.
		if province==11:
			_gable(half,b,y,height*.642)
		elif province in [15,30,19]:
			_lancets(half,b,y,height*.787)
		else:
			var c:=roof
			if province==17 and j==1:c=SOOT
			for s in S:
				var end:=Vector3(half*s,y,b)
				var top:=Vector3(half*.612,y+height,b)
				var back:=Vector3.FORWARD*b*2.
				_inlay([end,top,top+back,end+back],c,TILE)
				rod(end,top,.057,IRON,METAL)
				rod(top,top+back,.074,BEAM)
				face([Vector3(-half,y,b*s),Vector3(half,y,b*s),Vector3(half*.612,y+height,b*s)],wall,STONE)
			if province==26:
				band(0,0,y,.286,height+.437,IRON,METAL,7)
				band(0,0,y+height+.426,.309,.116,FIRE,GLASS,7)
		frame=t

func _barrel_vault(a:float,b:float,y:float,h:float):
	var count:=2 if province in [9,22] else 1
	var r:=a/count
	for j in count:
		var x:=(2.*j+1-count)*r
		var height:=h*(.644 if province==12 else .86)
		var c:Color={9:Color("b7d4ce"),12:BEAM,20:roof,22:COPPER,25:SNOW}[province]
		for i in 12:
			var u:=i*PI/12.
			var v:=(i+1)*PI/12.
			var p:=Vector3(x+r*cos(u),y+height*sin(u),b)
			var q:=Vector3(x+r*cos(v),y+height*sin(v),b)
			var back:=Vector3.FORWARD*b*2.
			_inlay([p,q,q+back,p+back],vary(c),WOOD if province in [9,12] else TILE)
			for end in [0.,1.]:
				face([p+back*end,q+back*end,Vector3(x,y,b)+back*end],wall,STONE)
			for t in [0.,.5,1.]:rod(p+back*t,q+back*t,.074,IRON if province!=20 else BRASS,METAL)
		if province==20:_wheel(Vector3(0,y+height*.474,b+.11),height*.392)
		elif province==25:
			for k in 9:
				var p:=Vector3(x+r*cos(.37+k*.301),y+height*sin(.37+k*.301),b+.031)
				rod(p,p+Vector3.DOWN*rng.randf_range(.29,.821),.108,SNOW,GLASS,5,.004)
		else:_portal(x,y+.08,b+.059,.22,height*.546)

func _fortified(a:float,b:float,y:float,h:float):
	_parapet(a,b,y)
	if province==31:
		var old:=start(Vector3(-a*.47,0,0))
		_pediment(a*.461,b*.823,y+.231,h*.76)
		frame=old
	elif province==10:
		var old:=start(Vector3(0,0,-b*.27))
		_pediment(a*.717,b*.678,y+.231,h*.86)
		frame=old
	elif province==34:
		for i in 4:
			var p:=Vector3((i-1.5)*a*.341,y+.122,-.376)
			rod(p,p+Vector3((i-1.5)*.611,h*(1.+.493*sin(i)),-.622),.324,SOOT,STONE,4,.018)
	else:
		for x in S:flag(x*a*.676,y+.462,b+.229,.441,1.106,cloth)

func _geode_roof(a:float,b:float,y:float,h:float):
	_glass(a,b,y,h)
	if province==13:
		for s in S:
			rod(Vector3(s*a*.6,y,0),Vector3(s*a*.87,y+h*.872,0),.396,aura,GLASS,5,0.)
	elif province==29:
		for j in 9:
			var p:=polar(0,y-.193,0,maxf(a,b)*.962,j*TAU/9)
			rod(p,Vector3(p.x*.491,y+h*.941,p.z*.491),.142,STONE_GREY,STONE,6,.073)
			jewel(p.x,p.y,p.z,.191,aura,GLASS)
	else:
		_halo(Vector3(0,y+h*1.51,0),.62)

func _bloom_roof(a:float,b:float,y:float,h:float):
	if province==28:
		_cupola(a,b,y,h)
		for s in S:
			var p:=Vector3(s*a*.49,y+h*.56,0)
			rod(p,p+Vector3(s*.327,1.139,.0),.626,roof,TILE,4,0.)
			jewel(.398*s,p.y+.219,b*.551,.147,aura,GLASS)
	else:
		_leaves(a,b,y,h)
		for j in 10:
			var p:=polar(0,y+h*.637,0,a*.613,j*TAU/10.)
			var q:=Vector3(0,y+h*1.397,0)
			var u:=p.cross(Vector3.UP).normalized()*.263
			face([p,p.lerp(q,.377)+u,q,p.lerp(q,.377)-u],Color("e596ae"),CLOTH)

# Small address signs repeat the local material at the tavern, gate and
# workbench. They are cantilevered, invisible to navigation and sit at a
# different height from the struts of the gate or the clerk's desk.
func _craft_marker(base:Vector3,s:float,scale:float):
	if is_zero_approx(s):s=1.
	var old:=start(base,-s*.333,scale)
	match province:
		0:
			for j in 4:
				rod(Vector3.ZERO,Vector3((j-1.5)*.331,.912+.314*sin(j),0),.073,[ROSE,IVORY,BRASS,PINE][j],WOOD)
		1,8,17:
			var f:=start(Vector3.ZERO,0.,.53)
			_crest(Vector3.ZERO,.948)
			frame=f
		2,19,30:
			for j in (3 if province==2 else 2):
				var p:=Vector3(.362*j*s,0,0)
				var q:=p+Vector3(s*.119,.716,.028)
				rod(p,q,.142,IVORY if province!=30 else SOOT,STONE,6,.093)
				rod(q,q+Vector3(-s*.323,.451,.016),.093,FIRE if province==30 else IVORY,STONE,6,0.)
			if province==19:_chain(Vector3(.0,1.052,0),Vector3(.332,.243,.173),4)
		3,14,18,35:
			var count:int={3:2,14:3,18:4,35:5}[province]
			for j in count:
				var x:=(j-(count-1)*.5)*.216
				var h:=1.493-absf(x)*.9
				band(x,0,0,.089,h,IVORY,STONE,7)
				ring(x,0,h,.119,h+.236,0.,BRASS,METAL,6)
		4,5,24,32:
			var count:int={4:5,5:7,24:9,32:11}[province]
			var color:Color={4:Color("e5ba47"),5:PINE,24:Color("ffaabb"),32:Color("db7291")}[province]
			rod(Vector3.ZERO,Vector3.UP*.626,.094,BEAM)
			for j in count:
				var p:=Vector3(cos(j*TAU/count),sin(j*TAU/count),0)
				var q:=p.cross(Vector3.BACK)
				var mid:=Vector3.UP*.689
				face([mid,mid+p*.359+q*.112,mid+p*.619,mid+p*.359-q*.112],vary(color),CLOTH)
			jewel(0,.689,.096,.117,IVORY,GLASS)
		6,15,16,20,34:
			var f:=start(Vector3.ZERO,0.,.54)
			_crest(Vector3.ZERO,.921)
			frame=f
		7:
			ring(0,0,0,.272,.311,.439,Color("b95125"),STONE,9)
			ring(0,0,.311,.44,.744,.181,Color("c75b26"),STONE,9)
			band(0,0,.738,.231,.104,BRASS,METAL,8)
		9,21,25:
			rod(Vector3.ZERO,Vector3.UP*1.476,.059,BEAM)
			if province==9:
				face([Vector3(0,1.433,0),Vector3(.634,.291,0),Vector3(0,.344,0)],IVORY,CLOTH)
			elif province==21:
				for j in 3:jewel(.183*sin(j*2.303),.311+j*.431,0,.254,ROSE if j==1 else IVORY,CLOTH)
			else:
				rod(Vector3(-.481,1.121,0),Vector3(.481,1.121,0),.059,IRON,METAL)
				for k in S:jewel(.433*k,.883,0,.203,light,GLASS)
		10,12,22,26:
			var count:int={10:2,12:3,22:4,26:5}[province]
			for j in count:
				var x:=(j-(count-1.)*.5)*.241
				var y:=.954+.286*sin(j)
				band(x,0,0,.129,y,COPPER,METAL,7)
				band(x,0,y,.157,.082,IRON,METAL,7)
				ring(x,0,y+.083,.103,y+.391,.0,light,GLASS,6)
		11,13,23,29,33:
			var n:int={11:3,13:4,23:5,29:6,33:7}[province]
			for i in n:
				var x:=i-(n-1.)*.5
				var p:=Vector3(x*.258,1.184-.216*absf(x),0)
				rod(Vector3.ZERO,p,.091,aura,GLASS,5,.137)
				rod(p,p+Vector3(x*.074,.326,0),.138,SNOW if province==11 else aura,GLASS,5,.0)
		27:
			for j in 5:rod(Vector3((j-2)*.221,0,0),Vector3((j-2)*.221,1.231,.0),.061,IRON,METAL)
			box(0,.746,0,1.113,.091,.139,BRONZE,METAL)
		28:
			var f:=start(Vector3.ZERO,0.,.493)
			_monument("cat")
			frame=f
		31:
			for k in S:
				rod(Vector3(.374*k,0,.0),Vector3(-.374*k,1.198,0),.092,BEAM)
				rod(Vector3(-.374*k,1.198,0),Vector3(-.537*k,1.582,0),.141,IRON,METAL,5,0.)
	frame=old

func _lamppost():
	band(0,0,0,.209,.248,STONE_GREY,STONE,8)
	var timber:=school in ["camp","grove","lodge","stave","pier","pagoda"]
	rod(Vector3.UP*.218,Vector3.UP*2.516,.104,BEAM if timber else IRON,WOOD if timber else METAL,6,.064)
	for k in S:
		var p:=Vector3(.634*k,2.311,0)
		rod(Vector3(0,1.872,0),p,.056,BRONZE,METAL)
		rod(p,Vector3(0,2.311,0),.041,BRASS,METAL)
		band(p.x,0,1.911,.159,.357,light,GLASS,6)
		ring(p.x,0,2.266,.219,2.419,.04,roof,TILE,6)
	_craft_marker(Vector3(0,2.446,0),.0,.682)

func _notices():
	# Maintain the highly recognisable six paper notices on every board.
	super._notices()
	if school in ["terrace","forum","court","chapel","spire"]:
		for k in S:band(.949*k,0,0,.138,2.328,IVORY,STONE,8)
		box(0,2.331,0,2.186,.17,.583,wall)
	elif school in ["pier","caravan","grove","garden","camp","lodge"]:
		box(0,.289,.0,1.979,.57,.382,OAK,WOOD)
		for j in 4:box((j-1.5)*.474,.291,.207,.366,.368,.064,BEAM,WOOD)
	else:
		for k in S:rod(Vector3(.966*k,0,.211),Vector3(.737*k,1.981,.144),.081,IRON,METAL)
	_craft_marker(Vector3(0,2.214,0),.0,.754)

func _desk():
	super._desk()
	var h:=2.663 if school in ["camp","caravan","pier","garden","court","terrace"] else 2.226
	# The scribe keeps books under cover in wet towns, hanging ledgers in
	# the foundries, and a stone cabinet along the back of the portico.
	if school in ["stave","lodge","spire","foundry","bone","gaol","infernal"]:
		for k in S:rod(Vector3(1.062*k,.018,-.729),Vector3(1.062*k,h,-.729),.089,BEAM)
		for j in 4:
			var y:=.493+j*.531
			box(0,y,-.766,2.32,.077,.317,BEAM,WOOD)
			for i in 9:
				var r:=.267+.146*absf(sin(i+j*3.78))
				box((i-4.)*.219,y+.033+r*.5,-.741,.17,r,.263,[cloth,IVORY,roof,BRONZE][(i+j)%4],CLOTH)
	elif school in ["pagoda","grove","prism","forum","chapel"]:
		for k in S:band(1.059*k,-.707,0,.121,h,wall,STONE,8)
		box(0,h,-.646,2.476,.141,.432,BRASS,METAL)
		for k in S:flag(k*.852,h-.08,-.627,.37,1.443,cloth)
	_craft_marker(Vector3(-1.046,h,-.732),-1.,.473)

func _gate():
	super._gate()
	# Preserve the aperture for the portal shader. New arches span over it.
	if school in ["garden","pagoda","grove","lodge","camp","caravan"]:
		for s in S:
			var p:=Vector3(1.519*s,.421,-.238)
			var q:=Vector3(1.441*s,3.048,-.184)
			rod(p,q,.128,BEAM,WOOD,6)
			rod(q,Vector3(0,3.759,-.149),.128,BEAM,WOOD,6)
			if school in ["garden","grove","lodge"]:
				for j in 6:
					var v:=q.lerp(Vector3(0,3.759,-.149),j/6.)
					jewel(v.x,v.y,v.z,.4 if j%2 else .309,PINE,FOLIAGE)
			else:
				face([q,Vector3(0,3.759,-.149),Vector3(0,3.764,.381),Vector3(1.673*s,2.972,.44)],cloth,TILE)
		_craft_marker(Vector3(0,3.65,0),0.,.672)
	elif school in ["pier","foundry","stave","gaol"]:
		for s in S:
			var p:=Vector3(1.533*s,.291,-.263)
			var q:=Vector3(1.551*s,3.374,-.182)
			rod(p,q,.158,IRON,METAL,7)
			for i in 5:band(q.x,q.z,.569+.627*i,.216,.132,COPPER,METAL,7)
		box(0,3.319,-.181,3.737,.269,.281,BEAM,WOOD)
		_craft_marker(Vector3(0,3.449,-.172),0.,.793)
	else:
		for s in S:
			var x:float=1.533*s
			band(x,0,.281,.204,2.579,wall,STONE,7)
			band(x,0,2.813,.306,.141,BRONZE,METAL,7)
			_craft_marker(Vector3(x,2.942,0),s,.911)

func _smithy():
	super._smithy()
	var p:=Vector3(2.341,.0,1.779)
	rod(p,p+Vector3.UP*2.327,.127,BEAM)
	rod(p+Vector3.UP*2.083,Vector3(.459,2.604,1.711),.128,BEAM)
	for i in 4:
		var q:=Vector3(.892+i*.316,2.443-i*.088,1.826)
		rod(q,q+Vector3.DOWN*.484,.053,OAK)
		box(q.x,q.y-.475,q.z,.274,.149,.182,IRON,METAL)
	_craft_marker(p+Vector3.UP*2.261,1.,.68)

func _stables():
	super._stables()
	# Saddles and bridles on the side of the stalls.
	for s in S:
		var x:float=s*2.356
		box(x,1.727,.037,.134,.226,3.193,BEAM,WOOD)
		for j in 3:
			var p:=Vector3(x,1.723,(j-1)*.806)
			var q:=p+Vector3(.312*s,0,0)
			rod(p,q,.057,BRASS,METAL)
			for k in S:
				var b:=q+Vector3(0,-.52,k*.217)
				rod(q,b,.036,BEAM)
				rod(b,q+Vector3.DOWN*.701,.041,OAK)
	_craft_marker(Vector3(0,2.662,1.911),.0,.443)

func _vault(cave:bool):
	super._vault(cave)
	if cave:
		var p:=Vector3(2.031,0,1.177)
		rod(p,p+Vector3.UP*2.899,.149,BEAM)
		_craft_marker(p+Vector3.UP*2.827,1.,1.041)
	else:
		box(0,1.933,1.571,1.788,.146,.216,BRONZE,METAL)
		_craft_marker(Vector3(0,1.948,1.627),0.,.581)

func _temple():
	super._temple()
	for s in S:
		var x:float=s*1.731
		band(x,1.576,.027,.231,1.779,wall,STONE,8)
		band(x,1.576,1.799,.316,.171,BRASS,METAL,8)
		_craft_marker(Vector3(x,1.959,1.576),s,.688)
