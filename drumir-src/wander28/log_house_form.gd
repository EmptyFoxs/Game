extends "res://wild/places/atelier.gd"

const COPPER=Color("df864a")
const PALE=Color("f3c477")
const SLATE=Color("3b595e")
const BLUE=Color("247fd3")
const SKY=Color("68c8ed")
const TEAL=Color("317c76")
const TIMBER=Color("936045")
const CANVAS=Color("e7cf91")
const WHEEL=10
const BELL=20
const TETHER=30
const CRANK=40
var fine:=false

func _vertex(pos:Vector3,n:Vector3,c:Color,m:int):
	_vert.append(pos)
	_norm.append(n.normalized())
	_tint.append(c)
	_uv.append(Vector2(float(m),0.))

# Indexed trunks with smooth normals, capped ends and heartwood rings.
func _log(p:Vector3,q:Vector3,r:float,hue:Color):
	var count:=12 if fine else 7
	var axis:=(q-p).normalized()
	var along:=axis.cross(Vector3.UP)
	var off:=rng.randf_range(-.023,.023)
	var base:=_vert.size()
	var bark:=vary(hue,.92,1.08)
	var cap:=vary(Color("d09a65"))
	_vertex(p,-axis,cap,WOOD)
	_vertex(q,axis,cap,WOOD)
	for i in count:
		var theta:=i*TAU/count+off
		var n:=Vector3.UP*sin(theta)+along*cos(theta)
		var d:=n*r
		var lit:=.89+.10*sin(theta)
		_vertex(p+d,n,bark*lit,WOOD)
		_vertex(q+d,n,bark*lit,WOOD)
		_vertex(p+d,-axis,cap,WOOD)
		_vertex(q+d,axis,cap,WOOD)
		var a:=base+2+i*4
		var b:=base+2+((i+1)%count)*4
		_idx.append_array(PackedInt32Array([a,b,a+1,b,b+1,a+1,base,b+2,a+2,base+1,a+3,b+3]))
	if fine:
		for sign_end:float in S:
			var end:Vector3=p if sign_end<0 else q
			var h:=end+axis*sign_end*.002
			var mark:=h+Vector3.UP*off
			for i in count:
				var a:=i*TAU/count
				var b:=(i+1)*TAU/count
				var u:=Vector3.UP*sin(a)+along*cos(a)
				var v:=Vector3.UP*sin(b)+along*cos(b)
				face([mark+u*r*.53,mark+v*r*.53,mark+v*r*.64,mark+u*r*.64],TIMBER,WOOD)

func _walls(front:bool):
	for i in 10:
		var y:=.284+i*.259
		var tip:=3.84+.127*(i%2)+rng.randf_range(-.036,.036)
		if front:
			for s in S:
				var left:=1.284 if i<8 else .012
				if s>0 and i in [3,4,5,6,7]:continue
				_log(Vector3(left*s,y,3.10),Vector3(tip*s,y,3.10),.154,TIMBER)
		else:
			_log(Vector3(-tip,y,-3.10),Vector3(tip,y,-3.10),.154,TIMBER)
			for s in S:
				var z:=3.43-.12*(i%2)+rng.randf_range(-.03,.03)
				_log(Vector3(3.65*s,y,-z),Vector3(3.65*s,y,z),.154,TIMBER)
	var z:=3.1 if front else -3.1
	for s in S:
		var x:float=s*3.65
		box(x,1.36,z,.385,2.95,.36,BEAM,WOOD)
		for y in [.27,2.48]:
			box(x,y,z,.424,.093,.413,SLATE,METAL)
		if not front:
			box(x,.012,0.,.345,.34,6.42,STONE_GREY)
			box(x,2.72,0.,.365,.217,6.47,BEAM,WOOD)
		else:
			box(2.46*s,.01,z,2.37,.32,.346,STONE_GREY)
			box(1.34*s,1.22,z,.263,2.52,.40,BEAM,WOOD)
			rod(Vector3(s*1.31,1.83,z+.15),Vector3(s*1.89,2.36,z+.15),.085,OAK,WOOD,6)
			for y in [.34,1.98]:
				box(1.34*s,y,z,.272,.091,.421,TEAL,METAL)
				jewel(1.34*s,y,z+.23,.04,PALE)
	box(0.,2.74,z,7.88,.268,.372,BEAM,WOOD)
	if front:
		box(0.,2.375,z,3.08,.22,.46,TIMBER,WOOD)
		box(0.,2.46,z+.24,3.19,.042,.044,PALE,METAL)
	else:box(0.,.01,z,7.51,.34,.363,STONE_GREY)

func _floor():
	# Horizontal boards tucked beneath the sill. A short gap shows the
	# shadowed bedding between adjacent planks, even on the low preset.
	box(0.,-.092,0.,7.29,.214,6.20,SOOT,WOOD)
	var n:=20 if fine else 14
	var w:=6.16/n
	for i in n:
		var z:= -3.08+w*(i+.5)
		var join:=rng.randf_range(-2.39,2.39)
		var h:=.045+.026*smoothstep(.04,1.7,2.95-z)
		for j in 2:
			var a:= -3.61 if j==0 else join+.011
			var b:=join if j==0 else 3.61
			box((a+b)*.5,h-.062,z,b-a,.124,w-.012,vary(OAK,.74,.98),WOOD)
			if fine:
				box(join+.046*(2*j-1),h+.003,z,.019,.007,.019,IRON,METAL)
	# Loom-woven runner with a repeating sawtooth motif, frayed at the hem.
	box(.035,.081,.235,2.16,.018,3.50,Color("934938"),CLOTH)
	for s in S:
		box(.035+.97*s,.093,.235,.133,.012,3.49,TEAL,CLOTH)
		box(.035+.861*s,.093,.235,.032,.012,3.49,CANVAS,CLOTH)
		for i in 8:
			var z:= -1.51+i*.436
			var a:=Vector3(.035+.813*s,.10,z)
			var b:=Vector3(.035+.813*s,.10,z+.40)
			var c:=Vector3(.035+.583*s,.10,z+.185)
			face([a,b,c] if s<0. else [a,c,b],CANVAS,CLOTH)
		if fine:
			for i in 26:
				rod(Vector3(-1.01+.083*i,.079,.235+1.74*s),Vector3(-1.+.083*i,.076,.235+s*rng.randf_range(1.80,1.89)),.014,CANVAS,CLOTH)
	for k in 3:
		var z:= -.77+k
		for i in 4:
			var a:=polar(.035,.099,z,.459,i*PI*.5)
			var b:=polar(.035,.099,z,.459,(i+1)*PI*.5)
			var c:=Vector3(.035,.099,z)
			face([a,b,c.lerp(b,.71),c.lerp(a,.71)],CANVAS,CLOTH)
			face([c.lerp(a,.69),c.lerp(b,.69),c],Color("1e6688"),CLOTH)
			face([c.lerp(a,.31)+Vector3.UP*.003,c.lerp(b,.31)+Vector3.UP*.003,c+Vector3.UP*.003],IVORY,CLOTH)

func _workbench():
	var old:=start(Vector3(-2.70,0,-.75))
	for s in S:
		for t in S:
			box(.45*s,.47,1.17*t,.137,.81,.145,BEAM,WOOD)
		box(.47*s,.77,0.,.108,.178,2.63,BEAM,WOOD)
		box(.47*s,.36,0.,.077,.091,2.46,BRONZE,WOOD)
	for j in 4:box((j-1.5)*.288,.88,0.,.284,.128,2.65,vary(OAK),WOOD)
	# The sailmaker's pattern is a folded triangle with a blue hem.
	var a:=Vector3(.41,.961,.887)
	var b:=Vector3(.41,.962,-.863)
	var c:=Vector3(-.473,.963,-.56)
	face([a,b,c],IVORY,CLOTH)
	for pair in [[a,b],[b,c],[c,a]]:
		rod(pair[0],pair[1],.022,BLUE,CLOTH,5)
		if fine:
			for i in 9:
				var f:Vector3=pair[0].lerp(pair[1],(i+.28)/9.)
				var e:Vector3=pair[0].lerp(pair[1],(i+.68)/9.)
				rod(f+Vector3.UP*.021,e+Vector3.UP*.021,.005,IVORY,CLOTH)
	for p in [a,b,c]:
		jewel(p.x,.986,p.z,.042,BRASS)
	# Needle pushed into the corner. The blue thread leads to its spool.
	var eye:=Vector3(.256,1.214,-.054)
	rod(Vector3(.348,.946,-.158),eye,.004,SNOW,METAL,6,.019)
	for s in S:
		rod(eye,eye+Vector3(.028*s,.045,0),.007,IVORY,METAL)
		rod(eye+Vector3(.028*s,.045,0),eye+Vector3.UP*.077,.007,IVORY,METAL)
	var prev:=eye+Vector3.UP*.044
	for j in 12:
		var t:=(j+1.)/12.
		var at:=prev.lerp(Vector3(-.31,1.10,.621),1./(12-j))
		at.y=maxf(.976,1.258-.15*t-.259*sin(t*PI))
		at.x+=.028*sin(8.*t)
		rod(prev,at,.01,BLUE,CLOTH,5)
		prev=at
	for i in 3:
		var z:=.621 if i==0 else (-1.085 if i==1 else 1.064)
		var h:=.247+i*.041
		var x:= -.31 if i<2 else -.10
		var n:=12 if fine else 8
		band(x,z,.95,.132,.032,BRONZE,WOOD,n)
		band(x,z,.98,.109,h,[BLUE,ROSE,CANVAS][i],CLOTH,n)
		band(x,z,.978+h,.132,.033,OAK,WOOD,n)
		band(x,z,1.011+h,.041,.013,BEAM,WOOD,n)
	frame=old

func _kiln():
	var old:=start(Vector3(2.6,0,-1.9))
	var stone:=Color("d9b78c")
	var soot:=Color("382c31")
	box(0.,.20,0.,1.49,.34,1.48,STONE_GREY)
	box(0.,.664,-.211,1.39,.816,.924,stone)
	box(0.,.952,.31,1.39,.212,.75,stone)
	for s in S:
		box(.517*s,.615,.437,.348,.586,.49,stone)
		box(.57*s,1.236,-.076,.164,.34,1.16,stone)
	box(0.,.602,.27,.754,.535,.046,soot)
	for j in 9:
		var a:=PI*j/9.
		var b:=PI*(j+1)/9.
		var q:=Vector3(0.,.594,.70)
		var u:=Vector3(cos(a),sin(a),0)
		var v:=Vector3(cos(b),sin(b),0)
		face([q+u*.284,q+v*.284,q+v*.457,q+u*.457],vary(TIMBER),STONE)
		face([q+u*.284,q+v*.284,q+v*.284-Vector3.BACK*.43,q+u*.284-Vector3.BACK*.43],soot,STONE)
	for j in 4:
		rod(Vector3(-.25,.373+j*.042,.43),Vector3(.27,.392+j*.018,.653),.052,vary(soot),WOOD,6)
	box(0.,1.081,0.,1.5,.087,1.5,BEAM,STONE)
	box(0.,1.36,-.444,1.37,.56,.47,stone)
	box(0.,1.62,-.444,1.29,.19,.52,TIMBER,STONE)
	box(0.,1.8,-.443,.87,.27,.6,stone)
	box(0.,2.34,-.451,.68,1.04,.61,stone)
	for s in S:
		box(.261*s,1.39,-.192,.353,.369,.052,SLATE,TILE)
		trim(.261*s,1.39,-.15,.22,.266,BRASS)
	# Charred two-part mould. One side shows the channel and sprue,
	# the other still holds a proof casting of the new retaining pin.
	for j in 2:
		var z:=j*.373+.041
		box(0.,1.18,z,.955,.111,.323,STONE_GREY,STONE)
		box(.034,1.24,z,.77,.018,.105,soot,STONE)
		box(.33,1.24,z,.144,.019,.204,soot,STONE)
	rod(Vector3(-.386,1.26,.416),Vector3(.32,1.26,.416),.051,COPPER,METAL,10)
	rod(Vector3(-.386,1.26,.416),Vector3(-.398,1.26,.416),.051,PALE,METAL,10,.001)
	rod(Vector3(.324,1.254,.306),Vector3(.324,1.254,.522),.062,PALE,METAL,10)
	if fine:
		for i in 4:box(-.262+i*.067,1.31,.415,.018,.013,.055,BRASS,METAL)
	frame=old

func _linen():
	# Two cuts of cloth draped over a pole. Hang clear of both work areas.
	rod(Vector3(-3.2,2.38,-2.62),Vector3(-.58,2.38,-2.62),.053,BEAM,WOOD,8)
	for x in [-3.02,-.76]:
		rod(Vector3(x,2.38,-2.64),Vector3(x,2.58,-3.04),.054,BRASS,METAL)
	for i in 2:
		var h:=1.52-.47*i
		var tint:=TEAL if i==0 else CANVAS
		var prev:=Vector3(-2.885+i*1.12,2.43,-2.65)
		var edge:=prev+Vector3(0.,-h,.16)
		for j in 12:
			var at:=Vector3(prev.x+.084,2.435,-2.575-.041*cos(j*1.63))
			var bottom:=at+Vector3(0.,-h+.043*cos(j*.64),.097+.04*sin(j*TAU/3.))
			var border:=edge.lerp(prev,.105)
			var next_border:=bottom.lerp(at,.105)
			face([prev,edge,bottom,at],vary(tint,.79,1.02),CLOTH)
			rod(border,next_border,.019,CANVAS if i==0 else TEAL,CLOTH,5)
			if fine:rod(bottom,bottom+Vector3(0.,-.109,.012),.013,CANVAS,CLOTH)
			prev=at
			edge=bottom
	# Two spare hoops and a small net hang above the clear floor.
	for i in 2:
		var base:=Vector3(-3.442,1.63+i*.075,1.252+i*.93)
		var radius:=.425-i*.088
		var n:=22 if fine else 11
		for j in n:
			var a:=TAU*j/n
			var b:=TAU*(j+1)/n
			var u:=Vector3(0.,cos(a),sin(a))
			var v:=Vector3(0.,cos(b),sin(b))
			rod(base+radius*u,base+radius*v,.036,COPPER if i==0 else TEAL,METAL)
			if i==0 and j%2==0:
				rod(base+u*radius,base+Vector3(0.,-.25*radius,-.16*radius)-u*.667*radius,.009,CANVAS,CLOTH)
		rod(base+Vector3.UP*radius,base+Vector3.UP*radius-Vector3.RIGHT*.20,.042,BEAM,WOOD)
	# A shelf of small jars. Baked highlights help find the furnace at dusk.
	box(.485,1.5,-2.715,1.74,.116,.322,BEAM,WOOD)
	for x in [-.144,1.16]:
		rod(Vector3(x,1.09,-2.92),Vector3(x,1.48,-2.60),.04,OAK,WOOD,6)
	for i in 4:
		var x:= -.034+.342*i
		var z:= -2.716
		var h:=1.738+.068*sin(i*1.79)
		var c:Color=[PALE,TIMBER,TEAL,IVORY][i]
		ring(x,z,1.53,.1,h,.155,c,STONE)
		ring(x,z,h,.155,h+.14,.077,c,STONE)
		band(x,z,h+.14,.089,.036,BRONZE,METAL,8)
	for i in 3:
		var z:=.761+.32*i
		rod(Vector3(3.24,2.14,z),Vector3(3.58,2.14,z),.052,BEAM,WOOD,6)
		rod(Vector3(3.31,2.17,z),Vector3(3.35,1.71-i*.052,z),.035,OAK,WOOD,6)
		rod(Vector3(3.35,1.71-i*.052,z),Vector3(3.35,1.59-i*.052,z),.119,BRONZE,METAL,8,.077)

func room(detailed:bool)->ArrayMesh:
	fine=detailed
	rng.seed=100728
	_floor()
	_walls(false)
	_workbench()
	_kiln()
	_linen()
	return finish()

func _shutter():
	# Recessed double shutter, with one tall openwork hinge at either side.
	var old:=start(Vector3(2.30,1.56,3.10))
	box(.06,0.,0.,2.24,1.51,.155,BEAM,WOOD)
	for s in S:
		box(.92*s,.011,.133,.142,1.52,.18,TEAL,WOOD)
		box(.847*s,.011,.235,.048,1.467,.047,CANVAS,WOOD)
		box(0.,.677*s,.157,2.096,.125,.284,OAK,WOOD)
		box(0.,.681*s,.314,2.07,.049,.044,PALE,METAL)
		for i in 4:
			box((.119+i*.20)*s,0.,.207,.193,1.213,.132,vary(BLUE,.91,1.09),WOOD)
		for y in [-.42,.42]:
			box(.45*s,y,.302,.76,.101,.077,Color("3aa7dd"),WOOD)
			box(.695*s,y,.359,.441,.059,.058,IRON,METAL)
			jewel(.493*s,y,.394,.047,PALE)
			band(.91*s,.339,y-.114,.06,.221,BRONZE,METAL,8)
		if fine:
			for i in range(-2,3):
				trim(i*.177+.41*s,.561,.311,.114,.092,CANVAS)
			for i in 4:
				box((.119+i*.2)*s,-.29,.279,.013,.522,0.01,SKY,WOOD)
	# A white sail against indigo. The split in the shutter is the mast.
	var sail:=Vector3(0.,-.03,.354)
	face([sail+Vector3(.016,-.181,0),sail+Vector3(.33,-.162,0),sail+Vector3(.016,.39,0)],IVORY,CLOTH)
	face([sail+Vector3(-.016,-.181,0),sail+Vector3(-.316,-.142,0),sail+Vector3(-.016,.199,0)],SKY,CLOTH)
	rod(Vector3(-.323,-.262,.354),Vector3(.323,-.262,.354),.027,PALE,METAL)
	box(.01,.879,.163,2.07,.13,.396,TEAL,WOOD)
	# Bell profile and striker rotate as the rope is tugged from the axle.
	var p:=start(Vector3(.69,.78,.44))
	rod(Vector3(0.,.066,-.33),Vector3(0.,.066,.12),.05,IRON,METAL,7)
	band(0.,0.,-.114,.055,.17,OAK,BELL+WOOD,8)
	var n:=18 if fine else 11
	ring(0.,0.,-.199,.15,-.103,.059,COPPER,BELL+METAL,n)
	ring(0.,0.,-.442,.184,-.199,.150,COPPER,BELL+METAL,n)
	ring(0.,0.,-.527,.258,-.442,.184,COPPER,BELL+METAL,n)
	band(0.,0.,-.536,.259,.039,PALE,BELL+METAL,n)
	band(0.,0.,-.224,.162,.023,PALE,BELL+METAL,n)
	rod(Vector3(0.,-.643,0.),Vector3(0.,-.52,0.),.019,IRON,BELL+METAL)
	jewel(0.,-.641,.0,.072,BRASS,BELL+METAL)
	frame=p
	frame=old

func _wheel():
	# A little sluice through the mill wheel. One peg on the axle lifts
	# the cord each turn. The moving crank always meets its blue cord.
	var center:=Vector3(4.40,1.02,2.30)
	var rail:=Color("76523e")
	box(4.401,.037,2.014,1.01,.127,2.8,BEAM,WOOD)
	box(4.401,.116,2.014,.88,.042,2.8,Color("408898"),WATER)
	for s in S:
		box(4.40+.481*s,.129,2.016,.106,.227,2.89,rail,WOOD)
		rod(Vector3(4.387+.38*s,.079,2.306),Vector3(4.387+.38*s,1.096,2.306),.094,BEAM,WOOD,7)
	rod(center+Vector3(-.639,0,0),center+Vector3(.561,0,0),.147,IRON,METAL,10)
	rod(center+Vector3(.556,0,0),center+Vector3(.594,0,0),.149,BRASS,METAL,10,.001)
	var count:=20 if fine else 12
	for i in count:
		var a:=TAU*i/count
		var b:=TAU*(i+1)/count
		var u:=Vector3(0.,sin(a),cos(a))
		var v:=Vector3(0.,sin(b),cos(b))
		for s in S:
			var p:=center+Vector3(.265*s,0.,0.)
			face([p+.766*u,p+.766*v,p+.871*v,p+.871*u],vary(OAK),WHEEL+WOOD)
			if fine:
				face([p+.863*u,p+.863*v,p+.888*v,p+.888*u],BRASS,WHEEL+METAL)
		face([center+.87*u-.27*Vector3.RIGHT,center+.87*v-.27*Vector3.RIGHT,center+.87*v+.27*Vector3.RIGHT,center+.87*u+.27*Vector3.RIGHT],BEAM,WHEEL+WOOD)
	for i in 10:
		var a:=TAU*i/10.
		var radial:=Vector3(0.,sin(a),cos(a))
		var side:=Vector3(0.,cos(a),-sin(a))
		rod(center+.066*radial,center+.836*radial,.058,rail,WHEEL+WOOD,5,.078)
		var p:=center+.79*radial
		var q:=center+.955*radial+.044*side
		face([p-.305*Vector3.RIGHT,p+.305*Vector3.RIGHT,q+.305*Vector3.RIGHT,q-.305*Vector3.RIGHT],vary(OAK),WHEEL+WOOD)
		rod(q-.30*Vector3.RIGHT,q+.30*Vector3.RIGHT,.025,TEAL,WHEEL+METAL,5)
		jewel(p.x+.275,p.y,p.z,.042,PALE,WHEEL+METAL)
	# Fixed eye at the eaves, then the short lifting arm and pull line.
	var high:=Vector3(3.88,2.35,3.57)
	var tip:=Vector3(4.94,1.13,2.53)
	rod(Vector3(3.66,2.35,3.25),high,.065,BEAM,WOOD,6)
	jewel(high.x,high.y,high.z,.083,PALE)
	rod(Vector3(4.945,1.02,2.30),tip,.045,PALE,WHEEL+METAL,6)
	rod(tip-Vector3.RIGHT*.04,tip+Vector3.RIGHT*.072,.041,BRONZE,WHEEL+METAL,6)
	rod(Vector3(2.99,2.159,3.54),high,.022,SKY,TETHER+CLOTH,6)
	rod(high,tip,.024,SKY,CRANK+CLOTH,6)

func _gable():
	for s in S:
		var z:float=s*3.13
		var apex:=Vector3(0.,4.95,z)
		var left:=Vector3(-3.74,2.786,z)
		var right:=Vector3(3.74,2.786,z)
		face([left,right,apex],TIMBER,WOOD)
		for j in 17:
			var x:=(j-8)*.395
			var h:=2.04-.569*absf(x)
			box(x,2.80+h*.5,z+s*.038,.38,h,.079,vary(TIMBER),WOOD)
		for side in S:
			rod(Vector3(0.,4.88,z+s*.164),Vector3(3.72*side,2.804,z+s*.164),.119,BEAM,WOOD,7)
			rod(Vector3(.97*side,2.805,z+s*.164),Vector3(0.,4.214,z+s*.164),.083,TEAL,WOOD,6)
		rod(Vector3(0.,2.796,z+s*.16),Vector3(0.,4.91,z+s*.16),.114,BEAM,WOOD,7)
	# Inlaid spool of copper wire above the door.
	for i in 12:
		var a:=i*TAU/12.
		var b:=(i+1)*TAU/12.
		var u:=Vector3(cos(a),sin(a),0.)
		var v:=Vector3(cos(b),sin(b),0.)
		var p:=Vector3(0,3.546,3.47)
		face([p,p+.33*u,p+.33*v],SLATE,METAL)
		rod(p+.339*u,p+.339*v,.034,COPPER,METAL)
		face([p+.203*u,p+.448*v,p+.203*v],PALE,METAL)
	jewel(0.,3.546,3.48,.134,PALE)

func _tile_strip(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color,side:float):
	face([a,d,c,b] if side>0. else [a,b,c,d],tint,TILE)

func _shingles():
	var n:=12 if fine else 8
	var m:=17 if fine else 12
	for s in S:
		var ridge:=Vector3(0.,4.98,0.)
		var eave:=Vector3(4.151*s,2.59,0.)
		var normal:=Vector3(.5*s,.866,0.)
		var side:=Vector3.BACK*3.766
		face([ridge+side,ridge-side,eave-side,eave+side],SOOT,WOOD)
		rod(eave-side,eave+side,.112,BEAM,WOOD,7)
		for end:float in S:
			var p:=ridge+side*end
			var q:=eave+side*end
			rod(p,q,.136,BEAM,WOOD,7)
			rod(p+.035*normal+.099*end*Vector3.BACK,q+.035*normal+.099*end*Vector3.BACK,.056,TEAL,WOOD,6)
			rod(p+.118*normal+.084*end*Vector3.BACK,q+.118*normal+.084*end*Vector3.BACK,.029,CANVAS,WOOD,6)
			for i in 7:
				var pos:=p.lerp(q,(i+.62)*.132)
				jewel(pos.x,pos.y,pos.z+end*.167,.043,PALE)
		# Overlapping courses with eased, chipped lower lips and scalloped ends.
		for i in n:
			var a:=ridge.lerp(eave,i/float(n))
			var b:=ridge.lerp(eave,(i+1.)/n)
			var pitch:=7.421/m
			for j in m+i%2:
				var x:=maxf(-3.71,-3.71+(j-.5*(i%2))*pitch)
				var y:=minf(3.71,-3.71+(j+1.-.5*(i%2))*pitch)
				var depth:=rng.randf_range(.042,.083)
				var row:=a+normal*.037
				var lip:=b+normal*(depth+.034)+Vector3(s*.088,-.049,0.)
				var u:=row+Vector3.BACK*x
				var v:=row+Vector3.BACK*(y-.009)
				var p:=lip+Vector3.BACK*(x+.024)
				var q:=lip+Vector3.BACK*(y-.023)
				var c:=vary([Color("845143"),Color("934f38"),Color("aa6041"),Color("a3583a"),Color("815649")][rng.randi_range(0,4)])
				if fine:
					var f:=u.lerp(v,.51)+normal*.017
					var t:=p.lerp(q,.51)+Vector3(.043*s,-.013,0.)+normal*.036
					_tile_strip(u,p,t,f,c,s)
					_tile_strip(f,t,q,v,c*.93,s)
					for edge in [[p,t],[t,q]]:
						face([edge[0],edge[1],edge[1]-normal*.064,edge[0]-normal*.064],c*.71,TILE)
				else:
					_tile_strip(u,p,q,v,c,s)
					face([p,q,q-normal*.061,p-normal*.061],c*.68,TILE)
	rod(Vector3(0.,5.011,-3.97),Vector3(0.,5.011,3.97),.187,BEAM,WOOD,10)
	for j in 8:
		var z:=j*.997-3.526
		rod(Vector3(0.,5.011,z-.074),Vector3(0.,5.011,z+.074),.209,TEAL,METAL,9)
	# Stone chimney and matching iron cap.
	box(2.6,3.84,-2.36,.71,2.24,.63,Color("d9b78c"))
	for j in 4:
		box(2.6,3.90+.289*j,-2.36,.734,.068,.66,TIMBER,STONE)
	box(2.6,5.02,-2.36,.855,.16,.835,SLATE,METAL)
	box(2.6,5.112,-2.36,.566,.031,.515,SOOT,STONE)
	for s in S:
		for t in S:box(2.6+s*.32,5.27,-2.36+t*.325,.057,.379,.057,IRON,METAL)
	box(2.6,5.438,-2.36,.969,.084,.945,BRONZE,METAL)

# Weather-beaten copper rain chains and the carved swallow boards on the
# lintel. Built into the same surface as the facade, clear of the door.
func _porch():
	var verde:=Color("21635f")
	var sea:=Color("244767")
	var rim:=Color("d9ac66")
	var line:=Vector3(.0,2.81,3.36)
	for s:float in S:
		var outer:=Vector3(s*3.64,2.74,3.41)
		var apex:=Vector3(0.,4.90,3.41)
		for j in 8:
			var p:=apex.lerp(outer,.12+j*.102)
			var q:=apex.lerp(outer,.22+j*.102)
			var tip:=(p+q)*.5-Vector3.UP*(.18+.041*cos(j*PI))
			face([p,q,tip],verde,WOOD)
			rod(p,tip,.021,rim,METAL)
			rod(q,tip,.021,rim,METAL)
			if fine:jewel(tip.x,tip.y,tip.z+.018,.048,COPPER)
		var a:=Vector3(.55*s,3.48,3.50)
		var b:=Vector3(1.93*s,3.09,3.50)
		var c:=Vector3(1.27*s,3.13,3.50)
		var d:=Vector3(.80*s,3.25,3.50)
		face([a,b,c],sea,WOOD)
		face([a,c,d],verde,WOOD)
		rod(a,b,.032,COPPER,METAL,6)
		rod(b,c,.024,PALE,METAL,5)
		rod(c,d,.029,PALE,METAL,5)
		for i in 3:
			var p:=a.lerp(b,.16+i*.17)
			var q:=d.lerp(c,.26+i*.36)
			rod(p,q,.021,SKY,WOOD)
		var pillar:=Vector3(s*1.39,2.06,3.37)
		var p:=line+Vector3(2.41*s,0,0)
		rod(pillar,p,.079,BEAM,WOOD,8)
		if s<0.:
			# A copper lantern with a hood, open lattice and honey glass.
			var x:=-2.35
			var z:=3.62
			rod(p,Vector3(x,2.66,z),.054,IRON,METAL,6)
			rod(Vector3(x,2.67,z),Vector3(x,2.39,z),.024,COPPER,METAL,6)
			ring(x,z,2.165,.344,2.447,.068,BRONZE,METAL,10)
			band(x,z,2.116,.331,.056,rim,METAL,10)
			ring(x,z,1.69,.166,2.14,.238,Color("ffb44f"),GLASS,10)
			ring(x,z,1.57,.085,1.70,.241,COPPER,METAL,10)
			for j in 6:
				var angle:=float(j)*TAU/6.
				rod(polar(x,1.69,z,.178,angle),polar(x,2.128,z,.252,angle),.021,IRON,METAL)
			jewel(x,1.56,z,.068,TEAL)
		# A weathered braid tied around each doorpost.
		for j in (3 if fine else 1):
			var y:=.62+.45*j
			var u:=Vector3(1.34*s,y,3.318)
			rod(u+Vector3(-.13,.04,0.),u+Vector3(.13,.21,0.),.028,verde,WOOD)
			rod(u+Vector3(.13,.04,0.),u+Vector3(-.13,.21,0.),.028,rim,WOOD)
			jewel(u.x,u.y+.13,u.z+.01,.055,COPPER)

func roof(detailed:bool)->ArrayMesh:
	fine=detailed
	rng.seed=210289
	_walls(true)
	_gable()
	_shingles()
	_shutter()
	_wheel()
	_porch()
	return finish()

func signal_mesh(ending:int)->ArrayMesh:
	var old:=start(Vector3(0.,5.04,2.87),.12,1.14)
	rod(Vector3.DOWN*.29,Vector3.UP*1.76,.062,BEAM,WOOD,8,.041)
	jewel(0.,1.736,0.,.079,PALE)
	if ending==1:
		var top:=Vector3(0.,1.63,0.)
		var p:=Vector3(0.,.361,0.)
		for i in 10:
			var t:=(i+1)*.1
			var q:=Vector3(1.63*t,.334+.076*cos(t*5.),sin(t*PI)*.35)
			face([top,p,q],BLUE if i in [0,1,7,8,9] else IVORY,CLOTH)
			rod(p,q,.031,CANVAS,CLOTH)
			p=q
		rod(top,p,.025,CANVAS,CLOTH)
	else:
		var p:=Vector3(0.,1.04,0.)
		rod(p-Vector3.RIGHT*1.07,p+Vector3.RIGHT*1.07,.043,COPPER,METAL,7)
		for s:float in S:
			var head:=p+Vector3(.808,.367*s,0.)
			var tip:=p+Vector3(1.512,0.,0.)
			var back:=p+Vector3(-1.382,.468*s,0.)
			var spine:=p+Vector3(-.471,0.,0.)
			face([head,tip,p+Vector3(.923,0.,.04)],PALE if s>0 else COPPER,METAL)
			face([spine,back,p+Vector3(-1.079,0.,.04)],COPPER,METAL)
			rod(spine,back,.04,PALE,METAL,5)
			rod(head,tip,.04,COPPER,METAL,5)
			rod(p+Vector3(-.812,0.,.048),back,.023,TEAL,METAL,5)
		trim(0.,1.046,.043,.735,.963,PALE)
		jewel(0.,1.046,.142,.156,TEAL)
	frame=old
	return finish()
