extends "res://craft24/geometry.gd"

# One shared static surface and one shaft with its own local pivot. Reuse the
# gallery material, including its contact field, occluder cut and camera focus.
const AZURE=Color("4aaafb")
# Potters use the same two dyes as the painters upstream (districts/dyes34.gd).
const INK=Color("20589b")
const TURQUOISE=Color("46b6c5")
const VERDIGRIS=Color("487f78")
const OXIDE=Color("854729")
const CALCITE=Color("d6ceb7")
const LINING=Color("15333e")
var kind:=0
var grade:=0
var anchor:=Transform3D.IDENTITY
var second:=Transform3D.IDENTITY
var inlet:=false
var bezel:=false

func _xyz(q:Vector2,h:float)->Vector3:return Vector3(q.x,h,q.y)

# Work only on a back edge of the walkable grid. Require a complete strip
# behind the bearing. Don't depend on a fixed room or a particular replay.
func _mount(plan,origin:Vector2,avoid:Vector3)->Transform3D:
	var score:=INF
	var best:=Transform3D.IDENTITY
	for back:Vector2i in [Vector2i.UP,Vector2i.LEFT]:
		var side:=Vector2i(-back.y,back.x)
		for along in range(-10,11):
			for depth in range(-10,13):
				var p:=Vector2i(origin)+side*along+back*depth
				if not plan.open(p) or plan.open(p+back):continue
				if plan.open(p+back+side) or plan.open(p+back-side):continue
				var q:=Vector2(p)+Vector2(back)*.5
				var base:=_xyz(q,0.)
				if base.distance_squared_to(avoid)<16.:continue
				var cost:float=q.distance_squared_to(origin)+absf(along)*2.4
				if back==Vector2i.LEFT:cost+=4.
				if depth<=1:cost+=90.
				# Prefer a straight sight line across the room over a nearby wall
				# beside a connecting tunnel or the far side of a bend.
				for scan in 8:
					if not plan.open(Vector2i(Vector2(p).lerp(origin,scan/8.).round())):
						cost+=80.
						break
				if not plan.open(p-side) or not plan.open(p+side):cost+=8.
				if not plan.pools.has(p+back):cost+=3.
				if (p.x+p.y)%4==0:cost+=21.
				if cost>=score:continue
				score=cost
				best=Transform3D(Basis(U,0. if back==Vector2i.UP else PI*.5),base)
				inlet=plan.pools.has(p+back)
	return best

func sculpture(plan,detail:int)->ArrayMesh:
	grade=detail
	rich=detail==3
	kind=2 if plan.result.layout==13 else int(plan.floor_id)
	rng.seed=340017+plan.seed_value
	var lever:=Vector2.ZERO
	for item in plan.result.sites:
		if item.key=="secret":lever=item.pos
	anchor=_mount(plan,lever,Vector3.INF)
	bezel=inlet
	second=_mount(plan,plan.result.start,anchor.origin)
	if anchor!=Transform3D.IDENTITY:
		frame=anchor
		_frame(true,bezel)
	if second!=Transform3D.IDENTITY:
		frame=second
		_frame(false,inlet)
	frame=Transform3D.IDENTITY
	_pavement(plan.result.start,1.56,kind,20)
	_pavement(lever,.81,kind,14)
	for obj in plan.result.sites:
		if obj.key=="relic":_pavement(obj.pos,1.57,kind,20)
		elif kind==2 and obj.key in ["chest","chest2"]:
			_pavement(obj.pos,1.04,0 if obj.key=="chest" else 2,12)
	return finish()

func _pavement(center:Vector2,r:float,style:int,n:int):
	frame=Transform3D(Basis.IDENTITY,_xyz(center,.048))
	for j in n:
		var a:=TAU*j/n+.012
		var b:=TAU*(j+1)/n-.012
		if cos((a+b)*.5)>.73:continue
		var rr:=r+rng.randf_range(.135,.185)
		var p:=polar(0,0,0,r,a)
		var q:=polar(0,0,0,r,b)
		var end:=polar(0,0,0,rr,b)
		var edge:=polar(0,0,0,rr,a)
		if j%7==3:
			face([p,edge,q.lerp(end,.14)],CALCITE,CLOTH)
			continue
		var ink:=INK if style==0 else TURQUOISE if style==1 else BRASS
		face([p,edge,end,q],vary(ink),GLASS)
		var c:=(p+q+edge+end)*.25+U*.006
		var v:=(edge-p)*.37
		var z:=(q-p)*.31
		face([c-v,c-z,c+v,c+z],CALCITE,CLOTH)
		if rich:
			var lip:=U*.005
			face([edge+lip,edge*1.017+lip,end*1.017+lip,end+lip],BRASS,METAL)

# Cobalt slip and a pale double chevron echo the tiled roofs above. A rough
# grout bed remains in place where a corner or a whole tile has fallen off.
func _slip(x:float,y:float,z:float,w:float,h:float,k:int):
	var ratio:=.065
	var a:=Vector3(x-w*.5,y-h*.5,z)
	var b:=a+X*w
	var d:=a+U*h
	var c:=b+U*h
	var inset:=(X*w+U*h)*ratio
	var chip:=rng.randf_range(.07,.32)
	var shade:=vary(CALCITE if k%3 else AZURE,.72,.96)
	face([a,b,c-X*w*chip,d],shade,CLOTH)
	face([b,c-U*h*chip,c-X*w*chip],shade,CLOTH)
	var core:=Vector3(x,y,z+.005)
	var apex:=U*h*.456
	var side:=X*w*.453
	face([core-side,core-apex,core+side,core+apex],INK,GLASS)
	var rose:=core+Z*.004
	if k%4==0:
		face([rose-side*.58,rose-apex*.58,rose+side*.58,rose+apex*.58],BRASS,METAL)
	else:
		face([rose-side*.64,rose-apex*.54,rose+side*.64,rose+apex*.54],AZURE,GLASS)
	if rich and k%4!=2:
		var p:=a+inset+Z*.008
		var q:=d+inset*Vector3(1,-1,1)+Z*.008
		face([p,p+X*.012,q+X*.012,q],IVORY,CLOTH)
		face([p,b+inset*Vector3(-1,1,1)+Z*.008,b+inset*Vector3(-1,1,1)+Z*.008+U*.013,p+U*.013],TURQUOISE,CLOTH)

func _runoff(x:float,level:float,length:float,width:float,z:float):
	# Silt band, mineral bloom, then narrow pale rivulets with rounded roots.
	var last:=Vector3(x,level,z)
	var n:=13 if rich else 7
	for j in range(1,n+1):
		var edge:=last.lerp(Vector3(x+length,level,z),1./(n+1-j))
		edge.y=level+rng.randf_range(-.025,.025)
		var drop:=U*width
		face([last,edge,edge+drop,last+drop],Color("627b75"),CLOTH)
		var rim:=Z*.004
		face([last+rim,edge+rim,edge+rim+drop*.14,last+rim+drop*.15],CALCITE,CLOTH)
		var mid:=last.lerp(edge,.58)
		var depth:=rng.randf_range(.068,.345)
		face([mid-X*.037,mid-U*depth,mid+X*.037],CALCITE,CLOTH)
		if rich:
			var shorter:=mid-X*.053
			face([shorter-X*.015,shorter-U*depth*.52,shorter+X*.015],Color("9faba3"),CLOTH)
		last=edge

func _point(a:float,r:float,z:float)->Vector3:return Vector3(cos(a)*r,sin(a)*r,z)

# Build a turned section, with alternating voussoirs in broken arcs. All
# positions are axle-local, so the solid rim and carved rebates move together.
func _rim(radius:float,width:float,z:float,thick:float,col:Color,mat:int,arc:=TAU,phase:=0.,segments:=0):
	var n:=segments if segments>0 else (44 if rich else 28 if grade==2 else 20)
	var inner:=radius-width
	var line:=minf(.023,width*.24)
	for i in n:
		var a:=phase+arc*i/n
		var b:=phase+arc*(i+1)/n
		var p:=_point(a,inner,z)
		var q:=_point(b,inner,z)
		var v:=_point(a,radius,z)
		var w:=_point(b,radius,z)
		var shade:=col if mat==METAL else vary(col,.89,1.06)
		face([p,v,w,q],shade,mat)
		if thick<=0:continue
		var depth:=Z*thick
		face([v,w,w-depth,v-depth],col.darkened(.24),mat)
		face([p-depth,q-depth,q,p],col.darkened(.3),mat)
		if i==0 and arc<TAU:face([p-depth,v-depth,v,p],shade,mat)
		if i==n-1 and arc<TAU:face([q,w,w-depth,q-depth],shade,mat)
		if rich:
			var edge:=Z*.005
			face([v+edge,w+edge,_point(b,radius-line,z)+edge,_point(a,radius-line,z)+edge],col.lightened(.13),mat)

func _base():
	var old:=frame
	# Pipe housing and a band of hand-set tiles, with chipped corners.
	ashlar(Vector3(0,1.13,-.119),Vector3(1.46,1.19,.163),.035,LINING,TILE)
	box(0,.249,.069,2.9,.446,.094,VERDIGRIS,TILE)
	for side:float in S:
		var x:=side*1.29
		ashlar(Vector3(x,1.074,.028),Vector3(.184,1.143,.103),.049,OXIDE if kind==0 else LINING,WOOD if kind==0 else TILE)
		for yy:float in [.44,1.98]:
			box(x,yy,.138,.379,.091,.058,BRONZE,METAL)
			if rich:
				for u:float in S:jewel(x+.122*u,yy,.178,.031,BRASS)
		for j in 5:
			if j+2*kind==4+int(side):continue
			_slip(x,.634+j*.292,.148,.276,.277,j+kind)
	for j in 10:
		if j==3+kind:continue
		_slip(-1.25+j*.276,.299,.143,.261,.249,j+kind)
	_runoff(-1.4,.481,2.8,.082,.18)
	frame=old.translated_local(U*1.68)
	for i in 14:
		var a:=PI*i/14.
		var chip:=.006+rng.randf()*.019
		if kind==0 and i in [4,5]:continue
		_rim(1.42 if i!=7 else 1.519,.315,.13,.225,KEYSTONE if i%2 else CALCITE,TILE,PI/14.-chip,a,2)
		_rim(1.133,.054,.143,.065,AZURE if i%3 else TURQUOISE,GLASS,PI/14.-.007,a,2)
	if kind==0:
		# Broken feeder and the splinter left where the board tore off.
		rod(Vector3(.48,.95,.05),Vector3(1.34,1.36,.09),.083,BEAM,WOOD,7)
		rod(Vector3(.46,.9,.05),Vector3(.98,1.08,.06),.056,OAK,WOOD,5,.006)
	elif kind==1:
		# The keeper's ward plate has two cuts for each pair of keys.
		for side:float in S:
			var x:=side*.964
			for j in 3:
				var y:=-.57+j*.55
				box(x,y,.125,.123,.294,.12,BRONZE,METAL)
				box(x+.073*side,y+.091,.145,.134,.058,.115,BRASS,METAL)
	else:
		for side:float in S:
			var phase:=.71 if side>0 else PI-.71
			var k:=_point(phase,1.298,.157)
			box(k.x,k.y,k.z,.13,.13,.069,BRASS,METAL)
	_rim(1.084,.356,.067,.08,LINING,TILE)
	_rim(.756,.75,.069,0.,SOOT,CLOTH)
	frame=old

const KEYSTONE=Color("9a9884")

func _frame(working:bool,wet:bool):
	var parent:=frame
	_base()
	if wet:
		# Sparse overflow and limestone lip, never intruding into the lane.
		for sign_:float in S:
			var x:=1.149*sign_
			face([Vector3(x-.09,-.215,.111),Vector3(x+.145,-.215,.111),Vector3(x+.106,.241,.16),Vector3(x-.057,.241,.16)],TURQUOISE,GLASS)
	if not working:
		frame=parent.translated_local(Vector3(0,1.68,.203))
		match kind:
			0:_wreck()
			1:_lockplate()
			2:_sunwheel()
	frame=parent

func _shaft():
	# Contrasting stepped hub with a bronze sleeve, patinated seams and bolt.
	stem([Z*-.156,Z*-.059,Z*.097,Z*.134,Z*.14],[.148,.295,.274,.222,.069],BRONZE,METAL,24 if rich else 14,.085)
	_rim(.271,.035,.111,.04,BRASS,METAL)
	_rim(.215,.131,.136,.028,VERDIGRIS,METAL)
	rod(Z*.136,Z*.172,.106,BRASS,METAL,8)
	_rim(.106,.103,.172,0.,BRASS,METAL,TAU,PI*.125,8)
	box(0.,0.,.174,.112,.021,.019,OXIDE,METAL)

func _spoke(a:float,start_r:float,end_r:float,w:float,depth:float,hue:Color,material:int):
	var old:=frame
	frame=frame.rotated_local(Z,a)
	var length:=end_r-start_r
	box((start_r+end_r)*.5,0,depth,length,w,.093,hue,material)
	if rich:
		box(end_r-.044,0,depth+.053,.074,w*.86,.021,BRASS,METAL)
		jewel(end_r-.043,0,depth+.071,.029,VERDIGRIS)
	frame=old

func _wreck():
	# A fractured oak shroud, missing two scoops. A shaft can still turn.
	var old:=frame
	_rim(1.014,.12,.007,.084,BEAM,WOOD,TAU-.89,.91)
	_rim(.911,.025,.034,.03,VERDIGRIS,METAL,TAU-.9,.92)
	_rim(1.023,.028,.049,.029,BRASS,METAL,TAU-.892,.91)
	for j in 12:
		var a:=j*TAU/12.
		_spoke(a,.19,.886 if j not in [0,1] else .436,.119,-.012,OAK,WOOD)
		if j in [0,1]:continue
		frame=old.rotated_local(Z,a)
		# The mouth of each bucket is hollow, clipped by two raised cheeks.
		box(.901,-.078,.055,.221,.169,.041,BEAM,WOOD)
		box(.895,-.158,.067,.246,.044,.118,OXIDE,METAL)
		for s:float in S:
			box(.904+.112*s,-.073,.069,.023,.153,.119,VERDIGRIS,METAL)
		if j%3!=1:box(.905,-.061,.079,.172,.099,.014,TURQUOISE,GLASS)
		frame=old
	_shaft()

func _lockplate():
	# Two key bows, a serrated crown and a deep ward. No luminous flame.
	_rim(.847,.161,.013,.094,VERDIGRIS,METAL)
	_rim(.721,.041,.034,.028,BRASS,METAL)
	for i in 16:
		var a:=TAU*i/16.
		_spoke(a,.816,.97 if i%4 else 1.059,.137,.0,BRONZE,METAL)
		if i%2==0:_spoke(a,.214,.719,.066,-.063,IRON,METAL)
	for sign_:float in S:
		var old:=frame
		frame=frame.translated_local(X*sign_*.486)
		_rim(.144,.044,.071,.051,BRASS,METAL,TAU,0.,16)
		box(0,-.298,.05,.06,.357,.07,BRASS,METAL)
		for j in 2:box(.055*sign_,-.437+j*.096,.048,.083,.037,.053,BRASS,METAL)
		frame=old
	_shaft()

func _sunwheel():
	# Twelve folded vanes point at the enamel hour marks. One is gold.
	_rim(1.005,.092,.015,.077,BRASS,METAL)
	_rim(.897,.057,-.057,.048,AZURE,GLASS)
	for i in 12:
		var a:=TAU*i/12.
		var p:=_point(a,.193,.066)
		var q:=_point(a+.235,.844,-.029)
		var m:=_point(a+.245,.706,.044)
		var r:=_point(a+.451,.843,-.03)
		var tone:=BRASS if i==2 else TURQUOISE
		face([p,q,m],tone,METAL)
		face([p,m,r],tone.lightened(.16),METAL)
		face([m,q,r],AZURE,GLASS)
		var stud:=_point(a,.961,.036)
		jewel(stud.x,stud.y,stud.z,.043,CALCITE)
	_shaft()

func rotor()->ArrayMesh:
	# The static array is already owned by the mesh returned in sculpture().
	frame=Transform3D.IDENTITY
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()
	match kind:
		0:_wreck()
		1:_lockplate()
		2:_sunwheel()
	return finish()
