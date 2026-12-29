extends "res://tailor28/grip.gd"

# Field coats for the staff and paired blades, in authored millimetres.
# All folds and garment fasteners share the skinned Silhouette surface.
# A flexible shoulder has a continuous path from chest to upper arm.
# Keep both the hand socket and the lower sleeve out of this blend.
const LINING=Color("251e2c")
const TANNED=Color("7f4433")
const SILVER_EDGE=Color("bfced5")
const BRONZE_EDGE=Color("bf8c4c")
var mage34:=false
var silver34:Color

func _coat():
	# Overlapping waist, fitted side panels, loose chest and neck roll.
	var rings:=[Vector3(-236,181,143),Vector3(-221,217,183),Vector3(-208,225,192),
		Vector3(-199,213,184),Vector3(-172,214,184),Vector3(-160,227,198),
		Vector3(-146,215,187),Vector3(-112,218,196),Vector3(-98,239,208),
		Vector3(-72,239,206),Vector3(-52,236,198),Vector3(28,251,209),
		Vector3(96,261,212),Vector3(154,254,187),Vector3(191,201,161),
		Vector3(208,158,126),Vector3(226,117,104)]
	var n:=32 if fine else 20
	for j in rings.size():
		var h:Vector3=rings[j]
		var slope:Vector3=rings[mini(rings.size()-1,j+1)]-rings[maxi(0,j-1)]
		for i in n+1:
			var a:=TAU*i/n
			var x:=sin(a)
			var z:=cos(a)
			var pleat:=sin(7.*a+.13*j)*sin(a*4.+j*.079)
			var crossing:=maxf(0.,z)*maxf(0.,1.-absf(x-.246)*1.34)
			var p:=Vector3(x*(h.y+pleat*8.),h.x+absf(x)*8.-crossing*23.,z*(h.z+7.*pleat)+crossing*11.)
			var slope_y:=-(x*x*slope.y+z*z*slope.z)/maxf(1.,slope.x)
			var normal34:=Vector3(x+.103*pleat,slope_y,z).normalized()
			var slot:=DYE if mage34 else SUEDE
			var col:=(Color.WHITE if mage34 else TANNED).darkened(.19-.087*pleat)
			if j<8:
				slot=STEEL24 if mage34 else SUEDE
				col=Color("777c8b") if mage34 else Color("512b24")
			if j in [0,3,6,7]:col=LINING
			if j in [2,5,15]:
				slot=METAL24
				col=silver34
			_v(p,normal34,col,slot,Vector2(float(i)/n,j/16.))
		if j:stitch(n+1)
	for s:float in S:
		# Open the collar below the beard and let the braid disappear at
		# the nape instead of making a neck ring.
		for j in 2:
			var p:=Vector3(s*47,9+23*j,231-4*j)
			var q:=Vector3(s*213,55+60*j,213)
			var r:=Vector3(s*171,182+33*j,-30)
			tube(p,q,r,21.,27.,Color.WHITE.darkened(.26+.17*j),DYE,9,.67)
			tube(p+Y*15,q+Y*19,r+Y*17,4.,4.,silver34,METAL24,8)
		for j in 2:
			var p:=Vector3(19*s,-118-j*42,209-j*8)
			var q:=Vector3(141*s,-95-36*j,203-j*9)
			var r:=Vector3(226*s,-51-28*j,74)
			tube(p,q,r,12.,8.,Color.WHITE if mage34 else TANNED,STEEL24 if mage34 else SUEDE,7)

func _shawl(s:float):
	# Fanned velvet behind the head. The shoulders remain below the ears.
	var n:=20 if fine else 12
	for j in 7:
		var v:float=[0.,.25,.5,.77,.917,.96,1.][j]
		for i in n+1:
			var u:=float(i)/n
			var wave:=sin(PI*u)
			var pleat:=cos(6.*PI*u+.47*v)
			var x:float=lerpf(158.,387.,u)*v+(1.-v)*(76.+184.*u)
			var y:=70.+v*(268.-113.*u+21.*pleat)+71.*u*(1.-v)
			var z:=lerpf(-221.,-179.,v)+18.*pleat*wave+38.*u*(1.-v)
			var pos34:=Vector3(s*x,y,z)
			var nor:=Vector3(.24*s+.21*s*pleat,.24+.47*v,-.86).normalized()
			var slot:=METAL24 if j in [4,6] or i==n else DYE
			var col:=silver34 if slot==METAL24 else Color.WHITE.darkened(.36-.155*pleat-.094*v)
			_v(pos34,nor,col,slot,Vector2(u,v))
		if j:stitch(n+1,s<0.)
	for i in 2:
		var p:=Vector3(s*34,-21-i*11,252)
		var q:=Vector3(s*144,-103-i*21,254)
		var r:=Vector3(s*228,96,184)
		tube(p,q,r,5.,3.,silver34,METAL24,10)
	oval(Vector3(s*201,108,204),Vector3(31,42,18),silver34,METAL24,10)
	oval(Vector3(s*201,108,219),Vector3(19,26,12),Color("6bc5d0"),EYE,9)

func _belted(s:float):
	if s<0.:
		# A double baldric under the dagger-side shoulder flap.
		for i in 2:
			var p:=Vector3(204+34*i,132,164-12*i)
			var q:=Vector3(50+33*i,-38,345)
			var r:=Vector3(-139+32*i,-219,159)
			tube(p,q,r,24.,18.,BELT,SUEDE,13,.62)
			tube(p+Z*12.,q+Z*14.,r+Z*12.,3.,2.,BRASS,METAL24,11)
		return
	oval(Vector3(211,117,194),Vector3(51,53,17),BRASS,METAL24,12)
	oval(Vector3(211,117,209),Vector3(37,39,13),Color("2e4942"),EYE,10)
	for i in 6:
		var p:=Vector3(211,117,224)
		var a:=TAU*i/6.
		strap(p,p+Vector3(cos(a)*30.,sin(a)*30.,0),4.,TRIM24,METAL24)

func _panel(s:float):
	var arm:=-1
	var tag:=&"upperarm.l" if s>0. else &"upperarm.r"
	for k in skin.get_bind_count():
		if skin.get_bind_name(k)==tag:arm=k
	var long_side:=s>0.
	var n:=24 if fine else 16
	# Continuous articulated cap. At the inner seam the chest carries all
	# the weight. At the cuff the deltoid drives the hanging cloth.
	for row in 12:
		var v:float=[0.,.095,.21,.33,.44,.56,.677,.774,.815,.89,.961,1.][row]
		var weight:=smoothstep(.105,.985,v)*(.46 if long_side else .38)
		var border:=row in [8,10]
		for k in n+1:
			var u:=float(k)/n
			var a:=lerpf(-2.13,1.984,u)
			var front:=sin(a)
			var high:=cos(a)
			var fold:=cos(u*TAU*(6. if mage34 else 4.)+.473*v)
			var roll:=fold*(14. if mage34 else 6.)*sin(v*2.39)
			var gather:=sin(PI*v)
			var radius:=185.+28.*gather-32.*v*v+roll
			var crown:=147.+31.*gather-25.*v*v+roll
			var reach:=230. if mage34 else (279. if long_side else 203.)
			var length:=v*reach-(35.*front*front+19.*front)*v
			var hang:=42. if mage34 else (87. if long_side else 18.)
			var flap:=maxf(0.,1.-absf(a+.81)*1.68)
			var drop:=(hang+flap*36.-11.*fold)*v*v
			var p:=Vector3(s*(143.+length),113.+crown*high-drop-10.*front,radius*front-16.*v)
			var normal34:=Vector3(s*(.16+v*v*.57),high+.14*fold,front).normalized()
			var textile:=mage34 or long_side
			var slot:=DYE if textile else SUEDE
			var col:=(Color.WHITE if textile else TANNED).darkened(.226-.126*fold+.19*maxf(0.,-high))
			if border or k in [0,n]:
				col=silver34 if row!=10 else silver34.lightened(.18)
				slot=METAL24
			if row==9:col=LINING
			if row==11:
				p+=Vector3(-7.*s,-7.*high,-7.*front)
				col=LINING
			_v(p,normal34,col,slot,Vector2(u,v))
			bones[-3]=arm
			weights[-4]=1.-weight
			weights[-3]=weight
		if row:stitch(n+1,s>0.)

func _gathers(s:float):
	# Separate, fully rotating under-sleeve. Folded silk for the caster,
	# three overlapping scales for the sword arm; the left arm is lighter.
	var n:=20 if fine else 12
	var plain:=not mage34 and s<0.
	for j in 10:
		var h:float=[4.,38.,60.,83.,123.,137.,166.,187.,198.,211.][j]
		var r:float=[76.,104.,123.,125.,129.,114.,117.,116.,118.,104.][j]
		for k in n+1:
			var a:=TAU*k/n
			var fold:=cos(7.*a+h*.011)
			var radius:=r+(.0 if plain else fold*8.)
			var p:=Vector3(radius*sin(a),h+6.*sin(2.*a),radius*cos(a))
			var nor:=Vector3(sin(a),.503*(h/202.-.47),cos(a)).normalized()
			var col:=(TANNED if plain else Color.WHITE).darkened(.324-.178*fold)
			var slot:=SUEDE if plain else DYE
			if j in [3,5,8]:
				col=silver34
				slot=METAL24
			_v(p,nor,col,slot,Vector2(float(k)/n,j/9.))
		if j:stitch(n+1)
