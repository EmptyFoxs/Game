extends "res://sculpt24/atelier.gd"
# All pieces, including the bent fingers and the boat shuttle, live in
# one skinned draw. Dimensions here are millimetres in each joint's frame.
const FLAX=Color("fae2b0")
const BLUE=Color("48c5dd")
const SILK=Color("215577")
const WOOL=Color("f5ebd1")
const INSET=Color("243346")
var linen:=Color.WHITE
var jacket:=Color.WHITE
var skirt:=Color.WHITE
var mother:=false
var hand_skin:=Color.WHITE
var _side:=1
var _hips:=0.

func _v(p:Vector3,n:Vector3,col:Color,slot:int,uv:Vector2):
	super(p,n,col,slot,uv)
	colors[colors.size()-1]=col

func sew(binding:Skin,mom:bool,side:int,detail:bool)->ArrayMesh:
	skin=binding
	fine=detail
	mother=mom
	_side=side
	hand_skin=Color("c98e6b") if mom else Color("e2a582")
	linen=Color("e9c497") if mom else Color("ebeddb")
	jacket=Color("913930") if mom else Color("17677b")
	skirt=Color("473748") if mom else Color("163857")
	_hips=926. if mom else 976.
	_use("ground")
	_gown()
	_use("yoke")
	_bodice()
	for j in [-1,1]:
		_use("arm"+str(j))
		_sleeve()
		_use("fore"+str(j))
		_cuff()
		_use("palm"+str(j))
		_hand(j,not mom and j!=side)
		if not mom and j!=side:_shuttle()
	return final_mesh()

func _gown():
	var height:=_hips+82.
	for s:float in S:
		var at:=Vector3(s*103.,0.,28.+s*19.)
		oval(at+Y*36.,Vector3(71,34,132),COAL,SUEDE)
		oval(at+Y*64.,Vector3(69,61,126),BELT,SUEDE)
		lathe(at-Z*46.,[Vector4(58,63,75,0),Vector4(193,61,68,0),Vector4(258,75,83,0)],BELT,SUEDE)
	# The lower hem hangs in irregular gores. The apron follows their
	# actual section, rising above the boot on the leading side.
	var n:=52 if fine else 24
	var w:=1.09 if mother else .974
	for j in range(n+1):
		var u:=float(j)/n
		var a:=(u-.5)*TAU
		var s:=sin(a)
		var c:=cos(a)
		var fold:=cos(a*10.+.27*sin(3.*a))
		for key in [Vector4(0,302,241,0),Vector4(.04,312,249,0),Vector4(.10,308,245,1),Vector4(.47,263,217,1),Vector4(.84,218,177,1),Vector4(1,163,138,1)]:
			var t:float=key.x
			var depth:=fold*(1.-t)
			var y:=lerpf(138.+s*13.+cos(4.*a)*8.,height,t)
			var p:=Vector3((key.y+depth*16.)*s*w,y,(key.z+depth*14.)*c-9.)
			var norm:=Vector3(s+.36*sin(a*10.)*c,.145,c-.36*sin(a*10.)*s).normalized()
			var col:Color=skirt if key.w==1. else jacket
			_v(p,norm,col.darkened(.11-.105*fold),WEAVE,Vector2(u,t))
		if j:stitch(6)
	var m:=18 if fine else 9
	for j in m+1:
		var x:=float(j)*2./m-1.
		for k in 7:
			var t:float=[0.,.031,.081,.107,.165,.63,1.][k]
			var y:=lerpf((335. if mother else 412.)+38.*x*x,height,t)
			var amp:=lerpf(169.,137.,t)
			# Continue the apron under the belt and make the waist follow the
			# same yoke as the lower edge of the jacket, including during a nod.
			var p:=Vector3(amp*x,y,lerpf(244.,164.,t)-32.*x*x+cos(x*11.)*(6.-5.*t))
			_use("yoke" if k==6 else "ground")
			var col:=linen if mother else Color("2c8898")
			if k in [0,2]:col=jacket if mother else Color("83d7ca")
			_v(p,Vector3(x*.48,.12,1).normalized(),col.darkened(.08*cos(x*8.)+.08),WEAVE,Vector2(x,t))
		if j:stitch(7)
	_use("ground")
	if fine:
		for j in 5:
			var x:float=(j-2)*59.
			var p:=Vector3(x,(437. if mother else 510.)+.0016*x*x,246.-.00106*x*x+6.*cos(x*.067))
			for s:float in S:
				strap(p+Y*21.,p+X*s*19.,3.,jacket if mother else FLAX,WEAVE)
				strap(p-Y*21.,p+X*s*19.,3.,jacket if mother else FLAX,WEAVE)
	# Tool purse suspended outside the hip, opposite the offered hand.
	var bag:=Vector3(-_side*194.,_hips-65.,105.)
	oval(bag,Vector3(83,96,62),BELT,SUEDE,14)
	oval(bag+Vector3(0,39,26),Vector3(83,57,53),Color("97512e"),SUEDE,14)
	oval(bag+Z*79.,Vector3(12,15,7),BRASS,METAL24,8)

func _bodice():
	var o:=Y*_hips
	var w:=1.093 if mother else .994
	lathe(o,[Vector4(-30,163*w,126,0),Vector4(46,175*w,138,0),Vector4(125,157*w,135,0),
		Vector4(198,168*w,141,2),Vector4(286,192*w,166,12),Vector4(361,211*w,149,4),
		Vector4(400,212*w,125,0),Vector4(438,159,104,0),Vector4(451,80,77,0),Vector4(445,1,1,0)],jacket,WEAVE,26)
	lathe(o,[Vector4(412,78,70,0),Vector4(500,67,64,-4),Vector4(577,78,69,6)],hand_skin,SKIN)
	lathe(o,[Vector4(50,190*w,166,1),Vector4(61,194*w,172,1),Vector4(105,183*w,159,2),Vector4(116,170*w,147,1)],BELT,SUEDE,24)
	for t in [62.,102.]:
		lathe(o,[Vector4(t,195*w,172,2),Vector4(t+5.,194*w,173,2)],BRASS,METAL24,24)
	oval(o+Vector3(0,82,173),Vector3(42,34,12),BRASS,METAL24)
	oval(o+Vector3(0,82,181),Vector3(25,20,10),INSET,METAL24)
	# Linen falling from the neck into the vest. The crossing borders
	# follow the bust rather than hovering in a flat frontal plane.
	for s:float in S:
		tube(o+Vector3(101*s,429,-70),o+Vector3(170*s,474,144),o+Vector3(0,326,182),57.,29.,linen,WEAVE,9,.57)
		tube(o+Vector3(94*s,446,41),o+Vector3(102*s,420,164),o+Vector3(0,323,191),8.,6.,FLAX,WEAVE,7)
		tube(o+Vector3(151*s,391,105),o+Vector3(108*s,303,203),o+Vector3(76*s,107,146),14.,10.,Color("542f32") if mother else OCHRE,SUEDE,10)
		if fine:
			for j in 3:
				var p:=o+Vector3(s*(38.+5.*j),142.+j*47.,155.+16.*j)
				oval(p,Vector3(11,11,7),BRASS,METAL24,8)
				strap(p+Z*6.,o+Vector3(-p.x,182.+j*47.,178.+12.*j),4.,FLAX,WEAVE)
	oval(o+Vector3(0,328,197),Vector3(43,50,16),BRASS,METAL24,16)
	oval(o+Vector3(0,327,207),Vector3(31,39,15),Color("205364"),METAL24,16)
	oval(o+Vector3(0,330,218),Vector3(19,24,9),BLUE,METAL24,10)
	if mother:
		for s:float in S:
			tube(o+Vector3(86*s,425,-83),o+Vector3(300*s,429,30),o+Vector3(12*s,260,193),43.,30.,Color("724140"),WEAVE,10,.51)
			tube(o+Vector3(156*s,405,23),o+Vector3(206*s,374,177),o+Vector3(7*s,259,201),7.,6.,FLAX,WEAVE,9)

const OCHRE=Color("bc6936")
# Both arm pieces point along local +Y. Elbows overlap the gathered sleeve.
func _sleeve():
	lathe(Vector3.ZERO,[Vector4(-70,9,9,0),Vector4(-46,55,60,0),Vector4(6,82,84,0),Vector4(81,87,89,0),
		Vector4(141,80,84,0),Vector4(167,84,85,0),Vector4(186,76,76,0),Vector4(236,69,71,0),
		Vector4(279,67,68,0),Vector4(313,56,54,0),Vector4(339,8,8,0)],jacket,WEAVE,16)
	for t in [127.,143.]:
		lathe(Vector3.ZERO,[Vector4(t,87,89,0),Vector4(t+7.,87,88,0)],FLAX if mother else BLUE,WEAVE)
func _cuff():
	lathe(Vector3.ZERO,[Vector4(-55,15,15,0),Vector4(-28,64,64,0),Vector4(6,75,73,0),
		Vector4(45,78,76,0),Vector4(64,72,72,0),Vector4(75,81,76,0),Vector4(98,74,72,0),Vector4(173,52,54,0),Vector4(219,46,47,0)],linen,WEAVE,16)
	lathe(Vector3.ZERO,[Vector4(144,65,65,0),Vector4(152,67,67,0),Vector4(214,54,52,0),Vector4(222,47,45,0)],jacket,WEAVE)
	for t in [153.,201.]:
		var r:float=68.-(t-153.)*.22
		lathe(Vector3.ZERO,[Vector4(t,r,r,0),Vector4(t+8.,r-1.,r-1.,0)],FLAX,WEAVE)
	oval(Y*240.,Vector3(43,59,39),hand_skin,SKIN)
	if fine:
		for i in 10:
			var a:=TAU*i/10.
			oval(Vector3(64.*sin(a),182.,64.*cos(a)),Vector3(6,10,6),BRASS,METAL24,6)

func _hand(s:int,grip:bool):
	# Local +Z runs out from the wrist. The thumb lies toward the midline.
	oval(Vector3(0,1,40),Vector3(48,29,60),hand_skin,SKIN,14)
	oval(Vector3(-s*26.,9,46),Vector3(25,21,32),hand_skin,SKIN,9)
	for i in 4:
		# The thumb and index hold the thread. Independently open the
		# three free fingers about their own knuckles on the invitation.
		if not mother and s==_side and i>0:_use("finger"+str(i))
		var x:float=s*(-29.+i*19.5)
		var root:=Vector3(x,4.,72.-i*2.)
		var n:=Vector3(x,-1.,[117.,113.,108.,97.][i])
		var tip:=Vector3(x,-22.-4.*i,134.-8.*i)
		if grip:
			n=Vector3(x,-35.,90.)
			tip=Vector3(x,-43.,52.)
		elif i==0:
			n=Vector3(x,12,116)
			tip=Vector3(-s*27.,5,151.)
		elif i>0:tip.y-=8.*i
		tube(root,n,tip,12.,8.6,hand_skin,SKIN,6)
		oval(tip,Vector3(8,9,9),hand_skin,SKIN,7)
		if fine:oval(tip+Vector3(0,6,2),Vector3(6,3,6),hand_skin.lightened(.25),SKIN,6)
	_use("palm"+str(s))
	var end:=Vector3(-s*25.,-9.,146.)
	if grip:end=Vector3(-s*17.,-43.,69.)
	tube(Vector3(-s*32.,6,40),Vector3(-s*68.,-14.,88.),end,18.,11.,hand_skin,SKIN,7)
	oval(end,Vector3(11,11,12),hand_skin,SKIN,8)

func _shuttle():
	var p:=Vector3(0,-25,62)
	for s:float in S:
		tube(p-X*91.,p+Y*s*57.,p+X*179.,11.,6.,OCHRE,SUEDE,10)
		oval(p+X*179.,Vector3(9,8,8),BRASS,METAL24,7)
	strap(p-X*81.,p+X*176.,9.,BRASS,METAL24)
	strap(p+X*53.,p+X*137.,25.,FLAX,WEAVE)
	for j in 5:
		strap(p+X*(57.+j*17.),p+X*(64.+j*17.),26.,BLUE if j!=1 else SILK,WEAVE)
