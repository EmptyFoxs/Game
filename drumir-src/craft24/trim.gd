extends "res://craft24/geometry.gd"

# All ornaments in a district share a single surface and the buildings'
# cutaway shader. Coordinates are relative to the actual door transforms.
const Wards=preload("res://districts/wards.gd")
const Patterns=preload("res://districts/patterns.gd")
const TEAL=Color("117d78")
const CRIMSON=Color("b02e3b")
const CANVAS=Color("e4bc78")
const LEAF=Color("639546")
const VERDIGRIS=Color("315b54")
const PEARL=Color("e2cda0")

func build(where:String,g,detail:int)->Mesh:
	rich=detail==3
	rng.seed=91437
	match where:
		"crossing":crossing()
		"gate":eastern_gate()
		"ward":ward(g.locals)
		"crypt":crypt(g.locals)
	return finish() if _idx.size() else null

func compass(r:float,h:float,tone:Color):
	var n:=56 if rich else 32
	ring(0,0,h,r,h,r*.963,tone,METAL,n)
	ring(0,0,h,.74*r,h,r*.69,BRONZE,METAL,n)
	for j in 16:
		var a:=j*PI*.125
		var tip:=polar(0,h+.006,0,(.938 if j%2==0 else .628)*r,a)
		var base:=polar(0,h+.007,0,r*.33,a)
		var inner:=polar(0,h+.006,0,r*.19,a)
		for side:float in S:
			var mid:=polar(0,h+.004,0,r*.36,a+side*.167)
			face([tip,mid,inner,base+U*.022],tone if side>0. else BRONZE,METAL)
		if rich:
			var p:=polar(0,h,0,r*.851,a+.098)
			band(p.x,p.z,h,.033*r,.014,tone,METAL,9)

func arch(at:Vector3,r:float,depth:float,c:Color):
	var n:=18 if rich else 12
	for j in n:
		var a:=PI*j/n+.008
		var b:=PI*(j+1)/n-.008
		var h1:=at+Vector3(cos(a),sin(a),0)*r
		var h2:=at+Vector3(cos(b),sin(b),0)*r
		var m:=(h1+h2)*.5
		var old:=frame
		frame*=Transform3D(Basis(Z,(a+b)*.5),m)
		ashlar(Vector3.ZERO,Vector3(depth,(h1-h2).length()*.5,depth),.023,vary(c),STONE)
		frame=old
		if rich:
			rod(h1+Z*depth,h2+Z*depth,.033,BRASS,METAL,7)
	stone(at+U*(r+.023)+Z*depth,Vector3(.17,.21,.067),BRASS,METAL,12)

func sail(x:float,y:float,z:float,width:float,tone:Color):
	var prev:=start(Vector3(x,y,z))
	var panels:=11 if rich else 9
	var n:=9 if rich else 5
	for j in panels:
		var a:=(j/float(panels)-.5)*width
		var b:=a+width/panels
		var color:=tone if j%2==0 else CANVAS
		var path:=Vector3.ZERO
		for i in n+1:
			var t:=i/float(n)
			var p:=Vector3(0,-.45*sin(t*1.32),1.13*t)
			if i:
				face([path+X*a,p+X*a,p+X*b,path+X*b],color,CLOTH)
				if rich:
					rod(path+X*a,p+X*a,.012,color.darkened(.36),CLOTH,4)
			path=p
		for i in 6:
			var t:=i/6.
			var f:=(i+1)/6.
			var u:=path+X*lerpf(a,b,t)
			var v:=path+X*lerpf(a,b,f)
			var d:=u-U*(.113+.132*sin(PI*t))
			var e:=v-U*(.113+.132*sin(PI*f))
			face([d,e,v,u],color,CLOTH)
			rod(d,e,.016,BRASS,CLOTH,4)
	for side:float in S:
		var p:=X*side*width*.5-U*.48
		rod(p-U*.46,p+Z*1.05,.035,BEAM,WOOD,6)
		rod(p+Z*1.05,p+Z*1.24,.057,BRASS,METAL,8)
	frame=prev

func planter(at:Vector3,wall:bool,shade:Color):
	var old:=start(at)
	var h:=.51 if wall else .66
	var r:=.281 if wall else .352
	stem([Vector3.ZERO,U*.06,U*h*.52,U*h*.84,U*h],[r*.61,r*.71,r,r*.89,r*.97],shade,TILE,12)
	band(0,0,h-.051,r,.084,BRASS,METAL,14)
	band(0,0,h-.008,r*.89,.024,SOOT,WOOD,14)
	for i in (12 if rich else 7):
		var a:=i*2.41
		var l:=rng.randf_range(.63,1.26)
		var tip:=polar(0,h+.175*l,0,r*1.24*l,a)
		var mid:=tip.lerp(U*h,.5)+U*(.13*l)
		var w:=Vector3(cos(a),0,-sin(a))*.071
		var green:=vary(LEAF,.65,1.18)
		face([U*h,mid+w,tip,mid-w],green,CLOTH)
		if i%3==0:
			var bud:=mid+U*.114
			rod(mid,bud,.013,PINE,CLOTH)
			stone(bud,Vector3(.074,.082,.074),ROSE if i%2 else CANVAS,CLOTH,6)
	frame=old

func standard(p:Vector3,kind:String,c:Color):
	var old:=start(p)
	rod(-Z*.37,Z*.94,.047,IRON,METAL,7)
	rod(-U*.34-Z*.15,Z*.51,.025,BRONZE,METAL,7)
	for side:float in S:
		rod(Vector3(side*.16,0,.68),Vector3(side*.16,-.326,.68),.016,BRASS,METAL)
	var at:=Z*.68-U*.549
	var n:=24 if rich else 16
	var r:=.356
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var q:=at+Vector3(cos(a),sin(a),0)*r
		var v:=at+Vector3(cos(b),sin(b),0)*r
		face([at,q,v],c,WOOD)
		rod(q,v,.026,BRASS,METAL,6)
	var mid:=at+Z*.032
	match kind:
		"forge":
			rod(mid-U*.186-X*.08,mid+U*.142+X*.071,.034,PEARL,METAL,7)
			rod(mid+U*.214-X*.052,mid+U*.081+X*.191,.069,BRASS,METAL,6)
		"inn":
			ring(mid.x,mid.z,mid.y-.151,.074,mid.y+.126,.122,PEARL,METAL,10)
			band(mid.x,mid.z,mid.y+.11,.129,.045,BRASS,METAL)
			rod(mid+X*.114+U*.079,mid+X*.206-U*.012,.023,BRASS,METAL,5)
			rod(mid+X*.206-U*.012,mid+X*.087-U*.114,.022,BRASS,METAL,5)
		_:
			for i in 8:
				var d:=Vector3(cos(i*PI*.25),sin(i*PI*.25),0.)
				rod(mid+d*.046,mid+d*(.16 if i%2 else .25),.053,BRASS,METAL,6,.007)
	frame=old

func eastern_gate():
	for i in 2:
		var old:=start(Vector3(16.96 if i==0 else 9.43,0,-5.37 if i==0 else -5.035))
		var tone:=TEAL if i==0 else CRIMSON
		arch(U*2.19+Z*.072,.988,.145,PEARL)
		for side:float in S:
			var q:=1.747*side
			sail(q,3.103,-.036,1.49,tone)
			planter(Vector3(q,.027,.359),false,tone)
			if rich:
				rod(Vector3(q,.67,.049),Vector3(q,.68,.357),.093,BEAM,WOOD,8)
				planter(Vector3(q,.632,.292),true,tone)
		standard(Vector3(1.12,2.976,.177),"forge" if i==0 else "inn",tone)
		frame=old
	for side:float in S:
		for j in 4:
			var old:=start(Vector3(7.36+4.18*j,0,2.574*side))
			compass(.294,.036,BRASS)
			frame=old
		frame=Transform3D(Basis(U,-PI*.5),Vector3(23.7,0,side*4.566))
		for j in 18:
			var a:=TAU*j/18.
			var r:=2.055 if side<0. else 1.68
			var old:=start(polar(0,.0,0,r,a),a)
			ashlar(U*.216,Vector3(.283,.25,.144),.049,vary(STONE_GREY),STONE)
			if rich:
				ashlar(U*.611,Vector3(.278,.146,.082),.042,vary(PEARL),STONE)
			frame=old
		frame=Transform3D.IDENTITY

func ward(l):
	var tint:=Color(Patterns.STYLES[l.region][3]).darkened(.24)
	for key:String in ["castle","market","inn","house","forge","temple","stable"]:
		var node=l.root.get_node_or_null("Front_"+key)
		if not node:continue
		frame=node.transform
		var size:Vector2=Wards.SIZE[key]
		var depth:=size.y*.5
		var x:=size.x*.347
		if key in ["temple","castle"]:
			arch(Vector3(0,2.23,depth-.114),1.15,.146,PEARL)
			for side:float in S:
				var p:=Vector3(1.15*side,0,depth-.114)
				stem([p,p+U*.22,p+U*2.1,p+U*2.29],[.22,.159,.129,.18],STONE_GREY,STONE,14,.109)
				for h:float in [.17,1.98,2.161]:band(p.x,p.z,h,.183,.067,BRASS,METAL,16)
		else:
			if key in ["house","inn"]:sail(0,3.139,depth-.689,2.11,tint)
			standard(Vector3(x,2.962,depth-.328),key,tint)
		if key!="stable":planter(Vector3(-x,.026,depth-.068),false,tint)
	frame=Transform3D(Basis(U,PI),Vector3(0,0,19.37))
	for side:float in S:
		var x:=side*2.92
		for j in 4:
			ring(x,0,.12+.24*j,.961-.045*j,.35+.24*j,.911-.045*j,vary(STONE_GREY),STONE,24)
		band(x,0,.942,.864,.091,BRASS,METAL,24)
		if rich:planter(Vector3(x*.973,0.,.828),false,tint)
	compass(1.26,.028,tint)

func crypt(l):
	var origin:Vector2=l.data.start
	frame.origin=Vector3(origin.x,0.,origin.y)
	compass(1.256,.028,BRASS)
	if not l.data.has("gate"):return
	var gate:Vector2=l.data.gate.get_center()
	for side:float in S:
		frame=Transform3D(Basis(U,side*PI*.5),Vector3(gate.x+side*.365,0,gate.y))
		arch(U*1.782,1.514,.123,STONE_GREY)
		for s:float in S:
			var p:=X*1.514*s
			stem([p,p+U*.24,p+U*1.64,p+U*1.81],[.173,.133,.11,.138],VERDIGRIS,METAL,14,.21)
			for h:float in [.1,.34,1.69]:band(p.x,0,h,.165,.058,BRASS,METAL,14)
			if rich:
				for j in 9:
					var rock:=p+Z*rng.randf_range(0.,.4)+X*rng.randf_range(-.22,.22)
					stone(rock,Vector3(.125,.099,.161),vary(STONE_GREY),STONE,7)

const AXLE=Vector3(6.53,-.612,-3.49)
const RADIUS=1.823
func crossing():
	# Arched braces, pegged joints, mossy shoreline and a small mill.
	# Leave both road widths and the cutouts on the parapet untouched.
	for side:float in S:
		var x:=3.61*side
		var arc:=PackedVector3Array()
		var radii:=PackedFloat32Array()
		for j in 19:
			var t:=j/9.-1.
			arc.append(Vector3(x,-.256-t*t*1.839,5.04*t))
			radii.append(.145)
			if j%2==0:
				var v:=arc[j]
				rod(v+Z*.068,v*Vector3(1,0,1),.117,vary(BEAM),WOOD,7)
				rod(v+X*.116*side,v+X*.173*side,.055,BRASS,METAL,8)
		stem(arc,radii,BEAM,WOOD,9)
		# Posts and rope ferrules are built together by Footbridge.
		# Keep this overlay clear of their variable-height timber caps.
		for edge:float in S:
			for j in (23 if rich else 13):
				var r:=rng.randf_range(.278,.839)
				var root:=Vector3(side*(4.06+9.*j/(23. if rich else 13.)),-2.12,edge*rng.randf_range(3.56,5.25))
				if root.distance_to(AXLE)<2.761:continue
				stone(root,Vector3(r*1.12,r*.74,r*.92),vary(Color("65716a")) if j%3 else BEAM,STONE,11 if rich else 8,.147)
				if j%3:continue
				for i in 14:
					var base:=root+Vector3(rng.randf_range(-.49,.48),-.184,-edge*r*.76)
					var p:=base+U*rng.randf_range(.47,1.17)
					var a:=i*2.394
					var offset:=Vector3(cos(a),0,sin(a))
					var tip:=p+offset*.28
					var w:=offset.cross(U)*.04
					var mid:=base.lerp(p,.55)
					face([base,mid+w,tip,mid-w],vary(LEAF),CLOTH)
					if i%3==0:
						rod(mid,p+U*.17,.013,LEAF,CLOTH)
						rod(p,p+U*.165,.035,CANVAS,WOOD,5)
		var b:=Vector3(AXLE.x,AXLE.y,AXLE.z+.558*side)
		for s:float in S:
			var foot:=b+X*.69*s-U*1.89
			stem([foot,b],[.134,.161],BEAM,WOOD,9)
			band(foot.x,foot.z,-2.45,.289,.694,vary(STONE_GREY),STONE,12)
			band(foot.x,foot.z,-1.82,.294,.1,BRONZE,METAL,12)
	rod(AXLE-Z*.88,AXLE+Z*.88,.153,BEAM,WOOD,14)
	rod(AXLE+Z*.558,AXLE+Z*.91,.178,IRON,METAL,14)
	stone(AXLE+Z*.91,Vector3(.183,.18,.039),IRON,METAL,12,.0)

static func paddles(detail:int)->int:
	return 24 if detail>2 else 16

func wheel(detail:int)->Mesh:
	rich=detail>2
	rng.seed=8811
	var n:=paddles(detail)
	var oak:=Color("796149")
	var iron:=Color("645d52")
	for j in n:
		var a:=j*TAU/n
		var b:=(j+1)*TAU/n
		var p:=Vector3(cos(a),sin(a),0)
		var q:=Vector3(cos(b),sin(b),0)
		var old:=frame
		frame=Transform3D(Basis(Z,a),p*RADIUS)
		# The crossboard passes through the side cheeks. A narrow
		# weather bevel catches daylight on the lip of each bucket.
		ashlar(Vector3.ZERO,Vector3(.208,.055,.447),.015,vary(oak,.78,1.26),WOOD)
		frame=old
		for side:float in S:
			var z:=side*.339
			# Segmented timber felloe with iron tyre on both cheeks.
			var center:=a+PI/n
			var axis:=Vector3(cos(center),sin(center),0.)
			frame=Transform3D(Basis(Z,center),axis*1.573+Z*z)
			ashlar(Vector3.ZERO,Vector3(.117,1.67*sin(PI/n),.087),.014,vary(oak,.69,.97),WOOD)
			frame=old
			rod(p*1.662+Z*(z+side*.074),q*1.662+Z*(z+side*.074),.036,iron,METAL,5)
			if j%2==0:
				frame=Transform3D(Basis(Z,a),p*.936+Z*z)
				ashlar(Vector3.ZERO,Vector3(.76,.086,.061),.018,vary(oak),WOOD)
				frame=old
				if rich:rod(p*1.57+Z*(side*.417),p*1.57+Z*(side*.458),.036,iron,METAL,6)
			rod(p*.31+Z*z,q*.31+Z*z,.075,iron,METAL,6)
	rod(-Z*.431,Z*.431,.286,oak,WOOD,16)
	return finish()

# One indexed strip batch for all lips, no particle simulation or extra lights.
# Duplicates at each source point open out in the vertex shader as water falls.
func runoff(detail:int)->Mesh:
	rng.seed=1786
	var count:=paddles(detail)
	var jets:=9 if detail==3 else 5
	var steps:=7 if detail==3 else 4
	for j in count:
		var angle:=j*TAU/count
		var radial:=Vector3(cos(angle),sin(angle),0.)
		for i in jets:
			var start_at:=_vert.size()
			var z:=((i+.5)/jets-.5)*.84+rng.randf_range(-.022,.022)
			var lip:=radial*(RADIUS+.2)+Z*z+Z.cross(radial)*.042
			var tint:=Color(rng.randf(),rng.randf(),.72)
			for k in steps+1:
				var base:=start_at+2*k
				for edge in 2:
					vertex(lip,U,tint,Vector2(edge,k/float(steps)))
				if k:_idx.append_array(PackedInt32Array([base-2,base-1,base,base,base-1,base+1]))
	return finish()
