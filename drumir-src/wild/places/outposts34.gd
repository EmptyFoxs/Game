extends "res://wild/places/atelier.gd"

# The twelve small settlements without a civic frontage. One existing lot
# each, in the same order as wild/places.PLANS. These are exterior buildings
# only. They borrow no space from a street, site, door or traveller.
const LOT:={1:1,2:3,4:0,6:0,7:4,8:2,12:0,13:3,15:1,17:3,19:1,20:0}
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const BONE:=Color("d8c799")
const COLD:=Color("3f495b")
const OXIDE:=Color("337670")
const HIDE:=Color("ad693b")
const SHALE:=Color("555062")
const MOSS:=Color("6e903b")
const WAX:=Color("e7ae59")
const AQUA:=Color("75b4b1")
# Narrow lots face the round square. Compress plan depth, never height,
# to keep even upper-storey timbers out of its marked tread. The pivot,
# heading, service approach and collision disc remain unchanged.
const DEPTH:={1:.78,2:.94,4:.88,8:.65,12:.78,13:.55,17:.78,19:.796}
var detail:=false

# Keep the original instance, material, transform and shadow pass. Geometry
# is shared across re-entry, lazily compiled for Medium and High/Ultra.
class Facade extends MeshInstance3D:
	var area:int
	var original:Mesh
	var bank:Dictionary
	var factory:Callable

	func _ready():
		original=mesh
		add_to_group(&"sculpt24")
		refit_sculpt24()

	func refit_sculpt24():
		var q:int=get_tree().get_meta(&"sculpt24",1)
		if q==0:
			mesh=original
			return
		var key:="outpost/%d/%d"%[area,mini(q,2)]
		if not bank.has(key):bank[key]=factory.call(area,q)
		mesh=bank[key]

static func front(id:int,cache:Dictionary)->MeshInstance3D:
	var node:=Facade.new()
	node.name="Outpost34"
	node.area=id
	node.bank=cache
	node.factory=compose
	return node

static func compose(id:int,q:int)->ArrayMesh:
	return new()._build(id,q)

func _build(id:int,q:int)->ArrayMesh:
	detail=q>1
	rng.seed=346719+id*703
	match id:
		1:_hide_lodge()
		2:_spine()
		4:_linden()
		6:_slate()
		7:_caravan()
		8:_den()
		12:_shaft()
		13:_chalk()
		15:_needles()
		17:_pass()
		19:_chains()
		20:_chronos()
	if id in DEPTH:
		var fit:=Vector3(1.,1.,DEPTH[id])
		for i in _vert.size():
			_vert[i]*=fit
			_norm[i]=(_norm[i]/fit).normalized()
	return finish()

# Wedges are separate blocks. Joints taper around the corners instead of
# drawing one smooth cylinder with a painted brick seam.
func _wall(y:float,r:float,h:float,tint:Color,n:int,offset:=0.,shrink:=0.):
	var step:=TAU/n
	var gap:=.013/r
	for j in n:
		var a:=offset+j*step+gap
		var b:=offset+(j+1)*step-gap
		var top:=y+h
		var shade:=vary(tint,.85,1.07)
		var p:=polar(0,y,0,r,a)
		var q:=polar(0,y,0,r,b)
		var s:=polar(0,top,0,r-shrink,a)
		var t:=polar(0,top,0,r-shrink,b)
		face([p,q,t,s],shade,STONE)
		var u:=polar(0,top,0,r-shrink-.14,a)
		var v:=polar(0,top,0,r-shrink-.14,b)
		face([s,t,v,u],shade.lightened(.15),STONE)
		if detail:
			face([q,polar(0,y,0,r-.12,b),v,t],shade.darkened(.22),STONE)
			face([p,s,u,polar(0,y,0,r-.12,a)],shade.darkened(.17),STONE)
	band(0,0,y-.011,r-.108-shrink,h-.018,tint.darkened(.42),STONE,n)

func _curve(p:Vector3,k:Vector3,q:Vector3,r:float,end:float,tone:Color,mat:=WOOD,parts:=6):
	var from:=p
	var n:int=parts if detail else maxi(3,parts/2)
	for i in n:
		var t:=(i+1.)/n
		var to:=p.lerp(k,t).lerp(k.lerp(q,t),t)
		rod(from,to,lerpf(r,end,i/float(n)),tone,mat,5,lerpf(r,end,t))
		from=to

func _strap(a:Vector3,b:Vector3,r:float,tint:=BRONZE):
	rod(a,b,r,tint,METAL,7)

func _roof(p:Vector3,eave:float,top:float,r:float,cap:float,shade:Color,n:=12):
	var steps:=4 if detail else 2
	for j in n:
		var tone:=vary(shade,.82,1.08)
		var a:=TAU*j/n
		var b:=TAU*(j+1)/n
		for i in steps:
			var t:=float(i)/steps
			var u:=(i+1.)/steps
			var y:=lerpf(eave,top,t)-.22*sin(PI*t)
			var h:=lerpf(eave,top,u)-.22*sin(PI*u)
			var d:=lerpf(r,cap,t)
			var e:=lerpf(r,cap,u)
			var k:=p+polar(0,y,0,d,a)
			var l:=p+polar(0,y,0,d,b)
			var m:=p+polar(0,h,0,e,b)
			var o:=p+polar(0,h,0,e,a)
			face([k,l,m,o],tone,TILE)
			if not i:face([l,k,k-U*.086,l-U*.086],BRONZE,METAL)
			if j%3==0:rod(k,o,.035,BRASS,METAL,4)

func _panel(p:Vector3,yaw:float,w:float,h:float,dye:Color):
	var saved:=start(p,yaw)
	box(0,0,0,w,.98*h,.061,SOOT,WOOD)
	for i in (5 if detail else 3):
		var n:=5 if detail else 3
		var x:=((i+.5)/n-.5)*w
		box(x,0,.039,w/n-.021,.91*h,.024,vary(dye),WOOD)
	for signum:float in S:
		box(w*.48*signum,0,.071,.071,h,.068,BEAM,WOOD)
		box(0,h*.395*signum,.084,w,.062,.044,IRON,METAL)
		if detail:
			for end:float in S:jewel(w*.39*signum,h*.395*end,.118,.037,BRASS)
	frame=saved

# A pair of bent poles supporting a stitched hide. Mesh UV class 6 keeps
# the hem alive in the same wind as the market flags.
func _hide_lodge():
	_wall(.005,1.73,.258,Color("8e684c"),11)
	var ridge:=Vector3(-.31,3.49,-.31)
	for j in 11:
		var a:=TAU*j/11.
		var b:=TAU*(j+1)/11.
		var point:=polar(0,.07,0,1.78,a)
		var peak:=point.lerp(ridge,.77)+U*.48
		var next:=polar(0,.07,0,1.78,b)
		var across:=next.lerp(ridge,.77)+U*.48
		var shade:=vary(HIDE,.72,1.05)
		if j!=0:
			rod(point,peak,.104,BEAM,WOOD,5,.057)
			rod(peak,peak+(peak-point)*.27,.059,OAK,WOOD,5,.022)
		if j in [0,10]:continue
		var hem:=point.lerp(next,.55)-U*.085
		var joint:=point.lerp(peak,.55)+polar(0,0,0,.113,a)
		var far:=next.lerp(across,.55)+polar(0,0,0,.113,b)
		face([point,hem,far,joint],shade,CLOTH)
		face([hem,next,far],shade.lightened(.044),CLOTH)
		face([joint,far,across,peak],shade.darkened(.13),CLOTH)
		rod(joint,far,.036,BONE,WOOD,4)
		if detail:
			for k in 5:
				var m:=joint.lerp(far,(k+.33)/5.)+polar(0,0,0,.032,(a+b)*.5)
				rod(m-U*.084,m+U*.084,.016,IVORY,WOOD)
	ring(ridge.x,ridge.z,2.98,.69,3.41,.114,Color("904b32"),CLOTH,11)
	for s:float in S:
		var base:=Vector3(s*.91,.12,1.39)
		var tip:=Vector3(s*.75,2.48,1.04)
		_curve(base,base+U*1.38+X*.12*s,tip,.107,.071,OAK)
		rod(tip,tip+U*.46,.094,BONE,STONE,5,.012)
		var corner:=Vector3(s*1.06,1.59,1.4)
		face([tip,corner,Vector3(s*.113,1.83,1.62),Vector3(0,2.36,1.09)],HIDE,CLOTH)
		rod(corner,Vector3(0,1.81,1.66),.036,BONE,WOOD)
	_panel(Vector3(0,1.,.98),0,1.47,1.75,BEAM)
	barrel(-.48,1.41,.23,.68)
	rod(Vector3(-.84,2.42,1.07),Vector3(.84,2.42,1.07),.104,BEAM)

func _spine():
	for i in 5:_wall(.014+i*.556,1.54-.041*i,.552,COLD,11,i*.271,.036)
	_wall(2.76,1.62,.267,Color("777171"),14)
	for j in 9:
		var a:=TAU*j/9.
		var base:=polar(0,.197,0,1.72,a)
		var knee:=polar(0,2.41,0,1.65,a)
		var tip:=polar(0,4.74+.33*cos(a),0,.61,a+.18)
		rod(base,knee,.173,BONE,STONE,6,.112)
		_curve(knee,polar(0,4.32,0,1.86,a),tip,.164,.02,IVORY,STONE)
		_strap(base.lerp(knee,.61),base.lerp(knee,.69),.178)
		if detail:jewel(knee.x,2.46,knee.z,.167,BONE,STONE)
	_roof(Vector3.ZERO,3.04,4.32,1.33,.18,Color("772f36"))
	rod(U*4.12,U*5.86,.117,BRONZE,METAL,6,.038)
	rod(Vector3(0,5.64,0),Vector3(1.026,5.64,.025),.042,BRASS,METAL)
	for j in 8:
		var a:=j*.112
		var b:=a+.112
		var p:=Vector3(a,5.64,.079*sin(a*7.))
		var q:=Vector3(b,5.64,.079*sin(b*7.))
		var tip:=Vector3(.53,4.303,.031)
		face([p-U*.77,q-U*.77,q,p],ROSE,CLOTH)
		face([q-U*.77,p-U*.77,tip],ROSE.darkened(.08),CLOTH)
		rod(q-U*.74,p-U*.74,.023,BRASS,CLOTH)

func _linden():
	_wall(.018,1.74,.253,Color("819078"),13)
	band(0,0,.233,1.26,2.16,Color("b4a16c"),WOOD,9)
	for j in 7:
		var a:=TAU*(j+.5)/7.
		var b:=TAU*(j+1.5)/7.
		var p:=polar(0,.14,0,1.68,a)
		var crown:=polar(0,2.46,0,1.48,a)
		var cap:=polar(0,2.87,0,1.48,(a+b)*.5)
		_curve(p,polar(0,1.34,0,1.37,a+.1),crown,.162,.103,OAK)
		_curve(crown,polar(0,2.77,0,1.54,a),cap,.133,.066,BONE)
		_curve(cap,polar(0,2.77,0,1.54,b),polar(0,2.46,0,1.48,b),.066,.133,BONE)
		var old:=start(polar(0,2.83,0,1.57,(a+b)*.5),(a+b)*.5)
		for s:float in S:
			var vein:=Vector3(s*.25,-.126,.096)
			face([Vector3.ZERO,vein+U*.079,vein*1.67,vein-U*.116],MOSS,CLOTH)
			rod(Vector3.ZERO,vein*1.64,.02,WAX,METAL)
		frame=old
	_panel(Vector3(0,1.31,1.33),0,1.09,2.01,OXIDE)
	_roof(Vector3.ZERO,2.83,4.23,1.888,.31,OXIDE,14)
	_roof(Vector3.ZERO,3.88,4.89,.96,.044,MOSS,10)
	jewel(0,4.94,0,.119,WAX)

func _cabin(wet:bool):
	var timber:=Color("665052") if wet else Color("b57344")
	var tile:=SHALE if wet else Color("804326")
	var breadth:=1.121 if wet else 1.189
	var depth:=.933
	_wall(.01,1.635,.29,Color("73777c") if wet else Color("927351"),12)
	var roofline:=2.326
	for j in 9:
		var y:=.39+.222*j
		var cap:=.066 if j%2==0 else .132
		var plank:=vary(timber)
		for s:float in S:
			var end:=X*(breadth+cap)
			var at:=U*y+Z*depth*s
			rod(at-end,at+end,.138,plank,WOOD,7 if detail else 5)
			var post:=X*breadth*s+U*y
			rod(post-Z*(depth+.096),post+Z*(depth+.096),.136,plank.darkened(.13),WOOD,6)
			if detail:
				rod(at+end,at+end+X*.014,.116,plank.lightened(.18),WOOD,6,.001)
				rod(at-end,at-end-X*.014,.116,plank.lightened(.18),WOOD,6,.001)
	_panel(Vector3(-.34,1.221,1.085),0,.8,1.63,timber.lightened(.23))
	for s:float in S:
		var old:=start(Vector3(s*breadth,1.38,0.),s*PI*.5)
		box(0,0,.16,1.027,.885,.032,BEAM,WOOD)
		for i in [-1,1]:
			for j in [-1,1]:box(.22*i,.185*j,.186,.387,.309,.028,AQUA if wet else WAX,GLASS)
		frame=old
	var rise:=.941 if wet else 1.416
	for s:float in S:
		var ridge:=U*(roofline+rise)
		var eave:=X*(1.22 if wet else 1.31)*s+U*roofline
		for i in (7 if detail else 4):
			var count:=7 if detail else 4
			var top:=eave.lerp(ridge,(i+1.)/count)
			var low:=eave.lerp(ridge,float(i)/count)-U*.045
			var span:=Z*1.165
			var high:=top+U*.052
			face([low+span,low-span,high-span,high+span],vary(tile),TILE if wet else WOOD)
			face([low+span,low-span,low-span-U*.071,low+span-U*.071],tile.darkened(.29),WOOD)
			if detail:
				for t in 6:
					var joint:=Z*(-1.12+.419*t+.121*(i%2))
					rod(low+joint,high+joint,.014,tile.darkened(.42),METAL)
		for z in S:rod(eave+Z*1.147*z,ridge+Z*1.147*z,.066,BEAM)
		face([ridge+Z*depth*s,Vector3(1.26,roofline,depth*s),Vector3(-1.26,roofline,depth*s)],timber,WOOD)
	rod(Vector3(0,roofline+rise,-1.47),Vector3(0,roofline+rise,1.47),.097,BRONZE)
	if wet:
		box(.67,2.835,-.58,.42,1.79,.53,STONE_GREY)
		box(.67,3.67,-.58,.553,.184,.662,SHALE)
		for s in S:rod(Vector3(s*.896,.4,1.18),Vector3(s*.896,2.44,1.18),.094,BEAM)
	else:
		for s:float in S:
			var start:=Vector3(0,roofline+rise,1.311)
			_curve(start,start+X*.711*s+U*.073,start+X*.55*s+U*.62,.084,.02,BONE,STONE)
		for i in 3:
			var at:=Vector3(.61+.043*i,.506+i*.18,1.217)
			rod(at-X*.338,at+X*.283,.108,BEAM)

func _slate():
	_cabin(true)

func _den():
	_cabin(false)

func _caravan():
	var adobe:=Color("c08b5b")
	var dye:=Color("b95837")
	for j in 4:_wall(j*.673,1.78-j*.103,.685,adobe,10,j*PI*.1,.088)
	for j in 10:
		var a:=j*TAU/10.
		var p:=polar(0,2.416,0,1.674,a)
		rod(p,p*.71+U*.71,.081,BEAM)
		var old:=start(polar(0,2.92,0,1.34,a),a)
		box(0,0,0,.63,.511,.265,vary(adobe))
		box(0,.235,0,.73,.11,.326,dye,TILE)
		frame=old
	_panel(Vector3(0,.982,1.59),0,1.039,1.86,OXIDE)
	var roof:=Vector3(-.33,0.,-.23)
	_wall_mast(roof,2.703,.63,1.173)
	for s:float in S:
		var p:=Vector3(.574*s,2.326,1.467)
		rod(p,p+Z*.271,.067,BEAM)
	for j in 6:
		var x:=.919*(j/6.-.5)
		var a:=Vector3(x,2.37,1.55)
		var low:=a+Z*.231-U*(.312+.021*cos(j*1.46))
		var d:=X*.154
		var shade:=dye if j%2 else IVORY
		face([a,a+d,low+d,low],shade,CLOTH)
		face([low,low+d,low+d*.5-U*.11],shade,CLOTH)
		for k in 3:
			var pin:=polar(0,1.48+k*.074,0,1.589,PI*(j+1)/4.)
			jewel(pin.x,pin.y,pin.z,.086,OXIDE,GLASS)
	barrel(.878,.922,.19,.717)

func _wall_mast(anchor:Vector3,y:float,r:float,h:float):
	var old:=start(anchor+U*y)
	band(0,0,0,r,h,Color("c59465"),STONE)
	for i in 8:
		var a:=TAU*i/8.
		var at:=start(polar(0,h*.61,0,r,a),a)
		box(0.,0.,0.,r*.55,h*.41,.046,SOOT,WOOD)
		box(0.,h*.22,.028,r*.61,.093,.099,BRONZE,METAL)
		frame=at
	_roof(Vector3.ZERO,h,h+.502,r+.2,.12,OXIDE,10)
	jewel(0,h+.554,0,.111,BRASS)
	frame=old

func _shaft():
	_wall(.005,1.758,.36,Color("645247"),12)
	for s:float in S:
		var top:=Vector3(s*.983,4.45,-.272)
		for side:float in S:
			var p:=Vector3(s*1.118,.21,side*1.139)
			rod(p,top,.185,OAK,WOOD,6,.131)
			for ratio:float in [.11,.52,.93]:
				_strap(p.lerp(top,ratio),p.lerp(top,ratio+.042),.204-.043*ratio,IRON)
		box(s*.961,2.42,-.105,.162,.225,1.421,BEAM,WOOD)
		rod(Vector3(s*.959,1.16,-.74),Vector3(-s*.989,3.641,-.443),.082,BEAM)
		var rail:=Vector3(s*.451,.447,.324)
		rod(rail-Z*1.35,rail+Z*1.31,.064,IRON,METAL)
	for j in 5:box(0,.357,-.613+j*.47,1.44,.127,.21,vary(BEAM),WOOD)
	box(0,4.417,-.272,2.686,.342,.571,OAK,WOOD)
	_strap(Vector3(-1.39,3.97,-.275),Vector3(1.39,3.97,-.275),.114,IRON)
	var centre:=Vector3(.127,3.97,-.275)
	_wheel(centre,.947,true)
	for s:float in S:
		rod(centre+X*.169*s+Z*.9,Vector3(.406*s,1.554,.617),.038,IRON,METAL)
		rod(centre+X*.312*s-Z*.861,Vector3(.406*s,.421,-1.18),.036,BEAM,WOOD)
	box(0,1.187,.614,1.123,.762,.838,BEAM,WOOD)
	for i in 3:box(0,.92+i*.29,1.043,1.213,.122,.087,IRON,METAL)
	for j in (8 if detail else 4):
		var p:=polar(0,1.58,.66,.312,j*2.4)
		jewel(p.x,p.y,p.z,.178,BRASS if j%3==0 else STONE_GREY,STONE)

func _wheel(center:Vector3,r:float,iron:bool):
	var n:=20 if detail else 12
	var blued:=IRON if iron else BRONZE
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var p:=center+Vector3(0,sin(a),cos(a))*r
		var q:=center+Vector3(0,sin(b),cos(b))*r
		rod(p,q,.091,blued,METAL,5)
		if i%2==0:rod(center,p,.059,OAK)
		if detail:rod(center.lerp(p,.833),center.lerp(q,.833),.046,BRASS,METAL)
	jewel(center.x,center.y,center.z,.171,BRASS)

func _chalk():
	_wall(.005,1.814,.34,Color("d9d1bb"),12)
	_wall(.34,1.686,.21,IVORY,12,.261)
	var high:=Vector3(-.2,3.824,-.106)
	rod(-U*.02,high,.104,OAK,WOOD,6,.051)
	for j in 8:
		var a:=TAU*(j+.5)/8.
		var b:=TAU*(j+1.5)/8.
		var p:=polar(0,.421,0,1.62,a)
		var top:=polar(0,2.534+.213*sin(a*2.),0,1.706,a)
		var far:=polar(0,2.534+.213*sin(b*2.),0,1.706,b)
		rod(p,top,.075,BEAM,WOOD,5)
		_curve(high,top.lerp(high,.486)-U*.388,top,.041,.035,OXIDE,CLOTH,6)
		var lower:=top.lerp(far,.5)-U*.243
		var steps:=6 if detail else 3
		for i in steps:
			var t:=float(i)/steps
			var u:=(i+1.)/steps
			var l:=top.lerp(high,t)-U*.388*t*(1.-t)*2.
			var r:=far.lerp(high,t)-U*.388*t*(1.-t)*2.
			var s:=top.lerp(high,u)-U*.388*u*(1.-u)*2.
			var v:=far.lerp(high,u)-U*.388*u*(1.-u)*2.
			var tone:=vary(IVORY,.86,1.)
			if i==0:
				face([l,lower,v,s],tone,CLOTH)
				face([lower,r,v],tone,CLOTH)
				rod(l,lower,.049,OXIDE,CLOTH)
				rod(lower,r,.049,OXIDE,CLOTH)
			elif i==steps-1:face([l,r,high],tone,CLOTH)
			else:face([l,r,v,s],tone,CLOTH)
		if j in [1,2,3,4]:
			var hem:=p+U*.414
			face([top,hem,polar(0,.87,0,1.62,b),far],Color("639799"),CLOTH)
	for i in 3:barrel(-.61+i*.589,-.53,.533,.72+i*.053)
	box(0,.844,.74,1.833,.544,.703,OAK,WOOD)
	for i in 5:
		var p:=Vector3(-.689+i*.351,1.14,.74)
		rod(p,p+Vector3(.116,.452+.13*sin(i*1.72),.047),.159,AQUA,GLASS,5,.011)

func _needles():
	var granite:=Color("383543")
	for i in 3:_wall(.011+.411*i,1.697-.092*i,.404,granite,9,i*.17,.033)
	var bright:=Color("a46d99")
	band(0,0,1.18,.881,1.801,COLD,STONE,9)
	for j in 7:
		var a:=j*TAU/7.
		var seat:=polar(0,1.19,0,1.289,a)
		var head:=polar(0,3.891+.593*sin(a*2.73),0,1.07,a+.164)
		var tip:=head-U*.297-X*.007
		_curve(seat,seat+U*1.93+polar(0,0,0,.53,a),head,.137,.025,IRON,METAL)
		_curve(seat+U*.137,seat+U*1.74,Vector3(0,3.81,0),.083,.029,BRONZE,METAL)
		var gem:=seat+U*1.161
		jewel(gem.x,gem.y,gem.z,.227,bright,GLASS)
		rod(gem,tip,.055,IRON,METAL)
		jewel(head.x,head.y,head.z,.103,BRASS)
	rod(U*2.83,U*5.656,.371,IRON,METAL,9,.036)
	for i in 4:
		var r:=.36-i*.071
		ring(0,0,3.38+i*.637,r,3.486+i*.637,r+.091,BRASS,METAL,9)
	jewel(0,5.733,0,.171,bright,GLASS)

func _pass():
	var oxblood:=Color("7c3731")
	_wall(.01,1.686,.244,SHALE,10)
	var p:=Vector3(0,2.207,-1.54)
	var q:=Vector3(.362,3.696,1.43)
	rod(p,q,.126,OAK,WOOD,6)
	for j in 6:
		var t:=j/5.
		var apex:=p.lerp(q,t)
		for s:float in S:
			var edge:=Vector3(s*(1.081+.382*sin(t*PI)),.14,-1.137+t*2.22)
			var controller:=edge+U*1.857+X*s*.278
			_curve(edge,controller,apex,.133,.061,BONE,STONE)
			if j==5:
				_curve(apex,apex+X*s*.62,apex+X*s*.621+U*.537,.106,.028,BONE,STONE)
				continue
			var next:=Vector3(s*(1.081+.382*sin((t+.2)*PI)),.142,edge.z+.444)
			var other:=p.lerp(q,t+.2)
			var ctrl:=next+U*1.857+X*s*.278
			for i in 5:
				var a:=i/5.
				var b:=(i+1.)/5.
				var u:=edge.lerp(controller,a).lerp(controller.lerp(apex,a),a)
				var v:=edge.lerp(controller,b).lerp(controller.lerp(apex,b),b)
				var l:=next.lerp(ctrl,a).lerp(ctrl.lerp(other,a),a)
				var r:=next.lerp(ctrl,b).lerp(ctrl.lerp(other,b),b)
				face([u,l,r,v],vary(oxblood),CLOTH)
	_panel(Vector3(.114,1.24,1.016),0,1.287,2.14,BEAM)
	rod(Vector3(-.976,.202,1.153),Vector3(.068,2.804,1.113),.084,OAK)
	rod(Vector3(1.15,.202,1.14),Vector3(.068,2.804,1.113),.084,OAK)
	for s:float in S:
		var a:=Vector3(s*.78,2.83,1.42)
		rod(q-U*.167,a,.031,BRONZE,METAL)
		jewel(a.x,a.y,a.z,.119,IVORY,STONE)

func _chains():
	var charred:=Color("3c3134")
	for j in 2:_wall(.02+.313*j,1.758-.105*j,.302,charred,12,j*.279,.041)
	var previous:=Vector3.ZERO
	for j in 7:
		var a:=TAU*j/6.
		var p:=polar(0,.547,0,1.373,a)
		var top:=polar(0,2.329+.38*cos(a*3.),0,1.23,a)
		if j>0:
			var steps:=7 if detail else 5
			for i in steps:
				# Align each oval to the tangent of the sagging chain.
				var t:=float(i)/steps
				var u:=(i+1.)/steps
				var from:=previous.lerp(top,t)-U*(.137+sin(PI*t)*.348)
				var to:=previous.lerp(top,u)-U*(.137+sin(PI*u)*.348)
				var old:=frame
				frame*=Transform3D(Basis(Quaternion(X,from.direction_to(to))),from.lerp(to,.5))
				var axis:=U if i%2==0 else Z
				var r:=.5*from.distance_to(to)+.042
				for signum:float in S:
					var rim:=axis*.068*signum
					var toe:=X*r*signum
					rod(toe,rim+toe*.63,.028,IRON,METAL)
					rod(rim+toe*.63,rim-toe*.63,.028,BRONZE,METAL)
					rod(rim-toe*.63,-toe,.028,IRON,METAL)
				frame=old
		if j<6:
			rod(p,top,.191,BONE,STONE,7,.114)
			rod(top,top+U*.49,.189,IVORY,STONE,6,.039)
			_strap(top-U*.245,top-U*.086,.209,IRON)
		previous=top
	band(0,0,.617,.719,1.458,charred,STONE,8)
	ring(0,0,2.04,.83,3.84,.097,IRON,METAL,8)
	for i in 3:ring(0,0,2.38+i*.377,.761-.162*i,2.488+i*.377,.688-.162*i,BRONZE,METAL,8)
	jewel(0,4.021,0,.246,Color("b75d47"),GLASS)

func _chronos():
	for j in 4:
		_wall(j*.427,1.706-j*.092,.419,Color("817578"),14,j*.224,.052)
		ring(0,0,.354+j*.427,1.705-j*.092,.436+j*.427,1.705-j*.092,BRONZE,METAL,14)
	for i in 6:
		var a:=i*TAU/6.
		var p:=polar(0,1.655,0,1.193,a)
		rod(p,p+U*2.457,.115,COLD,STONE,6)
		for y in [1.756,3.803]:band(p.x,p.z,y,.186,.149,BRASS,METAL,8)
	var sand:=Color("dea758")
	for signum:float in S:
		var y:=2.876
		ring(0,0,y,.121,y+signum*.91,.926,OXIDE,GLASS,14)
		ring(0,0,y+.904*signum,.959,y+signum*1.081,.891,sand,METAL,14)
		for j in 12:
			var a:=j*TAU/12.
			rod(polar(0,y,0,.125,a),polar(0,y+signum*.913,0,.929,a),.028,BRASS,METAL)
	band(0,0,4.048,1.516,.193,BRONZE,METAL,16)
	var old:=start(Vector3(0,5.42,0),PI*.5)
	_wheel(Vector3.ZERO,1.118,false)
	frame=old
	for j in 12:
		var a:=TAU*j/12.
		var pos:=Vector3(1.096*sin(a),5.42+1.096*cos(a),.083)
		jewel(pos.x,pos.y,pos.z,.157 if j%3==0 else .087,sand)
	rod(U*4.116,U*4.425,.114,BRASS,METAL,7)
	for s:float in S:
		_curve(Vector3(1.24*s,4.225,0.),Vector3(1.859*s,5.81,0.),Vector3(.32*s,6.494,0.),.093,.039,OXIDE,METAL)
