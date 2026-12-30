extends "res://delves/terraces34.gd"

# Six ports. A torn sail, verdigris, leaded glass, rushes, salt ice and
# a cinder lantern link the stair to a different coast in each expedition.
const W5=[21,22,23,24,25,26]
const ROPE=Color("b7a683")
const TAR=Color("342f35")
const KELP=Color("5a794a")
const RUSSET=Color("994d36")
const LEAD=Color("483c42")
const OPAL=Color("5b9f99")
const TIDAL=Color("398686")
const PEONY=Color("d29793")
const FIR=Color("567862")
const ICE_CORE=Color("497083")
const COAL=Color("443942")
const SUNSET=Color("d87939")

func _palette():
	var group:=W5.find(region)
	worn=[TAR,RUSSET,LEAD,FIR,ICE_CORE,COAL][group]
	pigment=[ROPE,PATINA,OPAL,PEONY,HOAR,SUNSET][group]

func _net(p:Vector3,w:float,h:float):
	var cols:=6 if grade>=2 else 4
	for i in cols+1:
		var a:=float(i)/cols
		var root:=p+X*w*a
		var tip:=root-U*h*(.91+.114*cos(i*2.11))+Z*.174
		rod(root,tip,.014,ROPE,CLOTH,3)
		if i%2==0:jewel(tip.x,tip.y,tip.z,.063,LEAD)
	for j in 5:
		var q:=p-U*h*.175*j+Z*.034*j
		_cable(q,q+X*w,.056*j,ROPE,.017)

func _kelp(p:Vector3,h:float,n:int):
	for j in n:
		var root:=p+X*(j-(n-1)*.5)*.081
		var a:=root+Vector3(.173*sin(j),h*.468,.094)
		var b:=root+Vector3(.174*cos(j),h*(.8+.193*sin(j*2.29)),.124)
		face([root,a-X*.056,a+X*.056],KELP,CLOTH)
		face([a-X*.056,b,a+X*.056],FIR,CLOTH)
		_leaf(a,Vector3(.188*cos(j),.167,.084),.049,KELP)

func _fluke(p:Vector3,h:float):
	for s:float in S:
		var v:=p+Vector3(.406*s,.149,0)*h
		rod(p,v,.052*h,IRON,METAL,sides)
		face([v-X*h*.111,v+X*h*.144,v+X*s*h*.042+U*.248*h],SILVER,METAL)
		rod(p+U*.819*h,p+U*.819*h+X*.279*s*h,.067*h,CEDAR,WOOD,sides)
	rod(p,p+U*h,.071*h,IRON,METAL,sides)
	jewel(p.x,p.y+h,p.z,.116*h,BRONZE)

func _smuggler():
	if stage==0:
		var mast:=Vector3(-.413,2.792,.0)
		rod(X*.231,mast,.118,TAR,WOOD,sides,.074)
		rod(mast-X*.144,mast+X*1.011,.064,BEAM,WOOD,sides)
		_net(mast,.932,1.41)
		for s:float in S:
			var p:=X*.29*s
			var v:=p+Vector3(.219*s,1.121,-.369)
			stem([Vector3.ZERO,p+U*.278,v],[.118,.081,.051],CEDAR,WOOD,sides)
		_basket(Vector3.ZERO,1.121,TAR,false)
		_kelp(Vector3(-.35,.061,.391),.724,4)
	else:
		# Vertical keel with the cross-section of six surviving ribs.
		rod(Vector3.ZERO,U*2.771,.116,TAR,WOOD,sides,.084)
		for j in 6:
			var v:=U*(.322+.379*j)-Z*.207
			for s:float in S:
				var a:=v+X*s*(.317+.117*sin(j*.711))
				var b:=a+Z*.468+X*s*.123
				stem([v,a+Z*.132,b],[.062,.041,.033],BEAM,WOOD,sides)
				if j<4:rod(a,a+U*.32,.093,OAK,WOOD,5)
		_fluke(Vector3(0,.44,.246),1.412)

func _coil(p:Vector3,r:float,h:float,turns:int):
	var old:=start(p)
	var n:=turns*(sides+2)
	var a:=Z*r
	for i in range(1,n+1):
		var t:=i/float(n)
		var b:=polar(0,h*t,0,r,t*TAU*turns)
		rod(a,b,.038,COPPER,METAL,5)
		a=b
	frame=old

func _smelter():
	match stage:
		0:
			for s:float in S:
				stock(X*s*.388,2.639)
				rod(X*s*.401+U*1.612,X*(-s*.359)+U*2.519,.062,TAR,WOOD,sides)
			ashlar(U*2.644,Vector3(.617,.089,.341),.047,PATINA,METAL)
			_chain(Vector3(.013,1.178,.246),1.417,7)
			_basket(Vector3(.012,.604,.243),.942,COPPER,true)
			for s:float in S:rod(X*s*.331-Z*.597,X*s*.331+Z*.597,.076,PATINA,METAL,sides)
		1:
			stem([Vector3.ZERO,U*.362,U*1.121,U*1.579,U*2.589],[.507,.44,.487,.241,.193],COAL,TILE,sides*2,.106)
			for j in 4:
				var p:=polar(0,.389,0,.427,j*1.571)
				var q:=p*.417+U*1.314
				stem([p,p*1.166+U*.681,q],[.081,.091,.062],PATINA,METAL,sides)
			_coil(U*1.576,.238,.873,4)
			for j in 6:_prism(U*2.426,polar(0,2.935,0,.273,j*1.047),.058,SUNSET)
		4:
			for i in 4:
				var a:=i*1.571
				rod(polar(0,0,0,.476,a),polar(0,2.434,0,.52,a+.3),.048,PATINA,METAL,sides)
			_coil(U*.138,.448,2.162,5)
			_mirror(U*2.37,.611,.348,PATINA)
			_prism(U*.313,U*2.119,.171,LAKE)

func _pane(p:Vector3,w:float,h:float,c:Color):
	var a:=p+U*h
	var b:=p+X*w
	var v:=p-U*h
	var d:=p-X*w
	var top:=p+Z*.179
	var corners:=[a,b,v,d,a]
	for i in 4:
		face([corners[i],corners[i+1],top],c.darkened(.063*i),GLASS)
		rod(corners[i],corners[i+1],.038,LEAD,METAL,6)
		rod(corners[i],top,.017,BRONZE,METAL,4)

func _mirrors():
	match stage:
		0:
			for j in 5:
				var r:=.611-.059*j
				ashlar(U*(.116+.216*j),Vector3(r*.871,.109,r*.871),.036,SALT,TILE)
			_pane(U*1.973,.509,.903,OPAL)
			for s:float in S:_prism(X*s*.392+U*.524,X*s*.505+U*1.871,.114,SEASHELL)
		1:
			for i in 3:
				frame=frame.rotated_local(U,TAU/3.)
				_pane(U*1.501+Z*.308,.403,1.371,[HOAR,OPAL,GLACIER][i])
				rod(Z*.304,Z*.304+U*.321,.114,LEAD,METAL,sides)
		4:
			_obelisk(Vector3.ZERO,1.142,.361,LEAD)
			_pane(U*1.866,.444,.736,OPAL)
			for i in 9:
				var a:=PI*i/8.
				var d:=Vector3(cos(a),sin(a),-.061)
				_prism(U*1.891+d*.464,U*1.864+d*(.679+.214*(i%2)),.071,SUNSET if i%2 else PLASTER)

func _lotus(p:Vector3,r:float):
	for row in 2:
		var n:=6+3*row
		for i in n:
			var a:=TAU*i/n+.214*row
			var v:=Vector3(cos(a),0,sin(a))
			var side:=v.cross(U)
			var tip:=p+v*r*(.655+.292*row)+U*r*(.861-.429*row)
			var petal:=p+v*r*(.366+.182*row)+U*r*.141
			var middle:=petal+U*.055*r
			for s:float in S:
				var edge:=petal+side*.236*r*s
				face([p,edge,middle],PEONY,CLOTH)
				face([middle,edge,tip],MARBLE_TIDE if row else PEONY,CLOTH)
	stone(p+U*.238*r,Vector3(.26,.171,.26)*r,BRASS,CLOTH,sides)
const MARBLE_TIDE=Color("e0c4b3")

func _garden():
	if stage==0:
		_mirror(Vector3.ZERO,.636,.658,FIR)
		for i in 3:
			var v:=polar(0,.569,0,.114,i*2.094)
			var q:=polar(0,1.113+.497*i,0,.384,i*2.094)
			stem([v,v.lerp(q,.493)+X*.077,q],[.039,.054,.026],FIR,WOOD,6)
			_lotus(q,.416)
			_kelp(v,.601,3)
	else:
		for j in 5:
			var p:=polar(0,0,0,.411,j*1.257)
			stem([p,p+U*.531,p*.571+U*1.208,p*.381+U*2.161],[.096,.054,.112,.09],FIR,WOOD,sides)
		for y in [.821,1.376]:band(0,0,y,.416,.071,COPPER,METAL,sides)
		_lotus(U*2.063,.786)

func _drift(p:Vector3,h:float,n:int,c:Color):
	for i in n:
		var v:=p+X*.182*(i-.5*(n-1))
		_prism(v,v-U*h*(.628+.317*sin(i*1.47))+X*.045,.108,c)

func _icewall():
	match stage:
		0:
			for s:float in S:
				var p:=X*.224*s
				_prism(p,p*1.587+U*(2.384+.327*s),.291,ICE_CORE)
				_prism(p+Z*.21,p+Z*.316+U*(1.193-.371*s),.082,HOAR)
			for i in 4:
				var p:=U*(.313+i*.438)+Z*.07
				rod(p,p+X*.101+U*.226,.036,HOAR,GLASS,5)
				rod(p+X*.101+U*.226,p+U*.439,.026,GLACIER,GLASS,5)
		1:
			for s:float in S:
				rod(X*s*.42,X*s*.454+U*2.186,.142,HOAR,WOOD,sides)
			ashlar(U*2.235,Vector3(.642,.098,.478),.058,HOAR,TILE)
			_drift(U*2.158+Z*.203,1.427,6,GLACIER)
			_drift(U*2.158-Z*.263,.984,5,HOAR)
			for i in 6:_prism(Vector3.ZERO,polar(0,.618+.194*cos(i),0,.421,i*1.047),.148,ICE_CORE)
		2:
			_obelisk(Vector3.ZERO,1.583,.517,ICE_CORE)
			for i in 7:
				var v:=polar(0,1.657,0,.429,i*.898)
				ashlar(v,Vector3(.124,.217,.138),.034,HOAR,TILE)
			_tent(U*1.572,.317,1.158,HOAR)
		4:
			_mirror(Vector3.ZERO,.462,.678,ICE_CORE)
			for j in 3:
				for s:float in S:
					var p:=Vector3(s*.383,.084,(j-1)*.353)
					_prism(p,U*(2.388+.291*j)+X*s*.134+Z*p.z,.204,HOAR)
			_chain(U*1.467,1.116,5)
			_prism(U*1.503,U*.763,.178,GLACIER)

func _beacon(p:Vector3,r:float,c:Color):
	var old:=start(p,.0,r)
	stem([Vector3.ZERO,U*.191,U*1.411,U*1.62],[.501,.533,.327,.426],c,TILE,sides*2,.043)
	for i in 6:
		var v:=polar(0,1.61,0,.342,i*1.047)
		rod(v,v+U*.617,.046,LEAD,METAL,6)
	for y in [1.531,2.193]:band(0,0,y,.519,.084,RUSSET,METAL,sides)
	ring(0,0,2.274,.527,2.717,.057,TAR,TILE,sides)
	frame=old
func _cape():
	match stage:
		0:
			_beacon(Vector3.ZERO,.946,COAL)
			_net(Vector3(-.461,1.43,.447),.944,1.103)
			_kelp(Vector3(.227,.0,.392),.894,4)
		1:
			_mirror(Vector3.ZERO,.591,.818,COAL)
			for s:float in S:_tine(X*s*.236+U*.617,s,1.266)
			for j in 4:_kelp(polar(0,.638,0,.357,j*1.571),.7+.164*j,3)
		2:
			for j in 5:
				var v:=polar(0,.068,0,.391,j*1.257)
				_prism(v,v*1.268+U*(1.074+.24*j),.204,COAL)
				rod(v*.693,v+U*(.551+.24*j),.043,LAVA,GLASS,4)
		4:
			_beacon(Vector3.ZERO,1.176,TAR)
			lantern(0,0,1.975,.496)
			_chain(Vector3(-.452,.044,.318),1.756,8)

func _votive():
	match region:
		21:_smuggler()
		22:_smelter()
		23:_mirrors()
		24:_garden()
		25:_icewall()
		26:_cape()

# The bearing is part of the masonry. Only the carriage, screw or
# impeller moves, as a single mesh in the coordinate system of its axle.
const AXLE22=Vector3(0,0,.49)
var spindle_turn:=0.

func _copper_bearing():
	var old:=start(AXLE22)
	match stage:
		0:
			for s:float in S:
				box(.53*s,1.46,0,.092,2.184,.102,IRON,METAL)
				for y in [.411,2.509]:
					box(.53*s,y,-.212,.194,.114,.578,COPPER,METAL)
					jewel(.53*s,y,.077,.055,BRASS)
			# The telescoping ram fits the head even at full extension.
			rod(U*2.267,U*2.891,.081,IRON,METAL,sides)
			for y in [2.267,2.826]:band(0,0,y,.109,.066,COPPER,METAL,sides)
			rod(Vector3(0,2.58,-.491),Vector3(0,2.58,.073),.164,PATINA,METAL,sides)
			rod(Vector3(0,2.58,.072),Vector3(0,2.58,.111),.065,BRASS,METAL,sides)
			# The raised bucket uncovers the ore marker.
			jewel(0,1.039,-.365,.174,SUNSET,GLASS)
		1:
			for s:float in S:
				rod(Vector3(.654*s,1.639,-.431),Vector3(.191*s,1.296,0),.071,COPPER,METAL,sides)
				for i in 4:
					box(.609*s,.488+i*.205,-.329,.172,.089,.133,SUNSET if i<3 else BRASS,GLASS)
			band(0,0,1.197,.319,.256,PATINA,METAL,sides)
			for y in [1.197,1.411]:band(0,0,y,.344,.046,BRASS,METAL,sides)
			band(0,0,.167,.364,.099,COAL,TILE,sides)
			band(0,0,.266,.312,.026,SUNSET,GLASS,sides)
		4:
			rod(U*.266,U*2.719,.071,IRON,METAL,sides)
			for y in [.333,2.602]:
				box(0,y,-.199,.263,.159,.594,PATINA,METAL)
				band(0,0,y-.089,.189,.178,COPPER,METAL,sides)
			ring(0,0,.396,.151,.748,.477,PATINA,METAL,sides*2)
			band(0,0,.731,.486,.056,BRASS,METAL,sides*2)
			band(0,0,.784,.423,.014,TIDAL,GLASS,sides*2)
	frame=old

func _copper_shaft():
	spindle_turn=0.
	match stage:
		0:
			_basket(U*.753,.897,PATINA,true)
			box(0,1.612,0,1.145,.115,.117,COPPER,METAL)
			rod(U*1.612,U*2.294,.047,BRASS,METAL,sides)
			for s:float in S:
				box(.53*s,1.612,0,.183,.291,.205,PATINA,METAL)
				jewel(.53*s,1.612,.116,.071,BRASS)
				rod(X*.327*s+U*1.2,X*.154*s+U*1.607,.034,ROPE,WOOD,6)
		1:
			# Half a revolution drops the press by half the thread pitch.
			spindle_turn=-PI
			rod(U*.809,U*2.766,.142,IRON,METAL,sides)
			_coil(U*.847,.173,absf(travel.y)*4.,2)
			band(0,0,.767,.254,.109,COPPER,METAL,sides)
			rod(Vector3(-.382,2.779,0),Vector3(.382,2.779,0),.067,PATINA,METAL,sides)
			for s:float in S:jewel(.38*s,2.779,0,.094,BRASS if s>0 else COPPER)
		4:
			spindle_turn=1.25*PI
			band(0,0,.921,.127,.832,PATINA,METAL,sides)
			for y in [.946,1.621]:band(0,0,y,.174,.087,COPPER,METAL,sides)
			for i in 5:
				var a:=TAU*i/5.
				var b:=polar(0,1.068,0,.452,a)
				var c:=polar(0,1.575,0,.452,a+.733)
				var root_a:=polar(0,1.068,0,.104,a)
				var root_b:=polar(0,1.575,0,.104,a+.733)
				var tint:=COPPER if i==0 else PATINA
				face([root_a,b,c],tint,METAL)
				face([root_a,c,root_b],tint,METAL)
				rod(b,c,.026,BRASS,METAL,5)
				rod(root_b,c,.031,COPPER,METAL,5)

# The glassmakers' shift glass, leaf mirrors and sun wheel share a spindle
# perpendicular to the wall. Their exposed brass key and glasswork advance
# together, clearing the back plate. No hinge nodes or transparent layers.
const GLASS_HUB=Vector3(0,1.42,.313)
const STEM_FOOT=Vector3(0,0,.546)

func spindle_mount()->Transform3D:
	if region==25:return Transform3D(Basis.IDENTITY,RIME_TRACK)
	if region==26:return Transform3D(Basis.IDENTITY,CAPE_AXIS)
	if region==23:return Transform3D(Basis(X,PI*.5),GLASS_HUB)
	return Transform3D(Basis.IDENTITY,AXLE22 if region==22 else STEM_FOOT)

func _glass_support():
	var old:=start(GLASS_HUB)
	rod(-Z*.343,Z*.408,.068,LEAD,METAL,sides)
	rod(-Z*.261,-Z*.167,.16,BRONZE,METAL,sides)
	if stage==0:
		# Half-scale around the glass. The thin hand travels to the
		# opposite stop when the amber chamber is tipped upwards.
		for i in 13:
			var a:=PI*i/12.
			var d:=X*sin(a)+U*cos(a)
			rod(d*.711-Z*.264,d*(.792 if i%3==0 else .753)-Z*.264,.023,BRASS,METAL,5)
		for s:float in S:
			rod(X*.473*s-Z*.231,U*.542-Z*.231,.035,LEAD,METAL,5)
			rod(X*.473*s-Z*.231,-U*.542-Z*.231,.035,LEAD,METAL,5)
	elif stage==1:
		for s:float in S:
			_pane(X*.394*s-Z*.272,.213,.308,SUNSET)
			jewel(0.,.61*s,-.165,.089,GLACIER,GLASS)
	else:
		for i in 6:
			var a:=TAU*i/6.
			var d:=X*cos(a)+U*sin(a)
			rod(d*.238-Z*.246,d*.889-Z*.246,.041,BRASS,METAL,6)
			jewel(d.x*.537,d.y*.537,-.201,.12,SUNSET,GLASS)
			_prism(d*.725-Z*.242,d*.976-Z*.242,.068,SEASHELL)
	frame=old

func _glass_dial():
	# Author the ornament in the wall plane, then mount it on its axle.
	frame=frame.rotated_local(X,-PI*.5)
	travel=U*.361
	rod(-Z*.094,Z*.083,.123,PATINA,METAL,sides)
	rod(Z*.054,Z*.121,.085,BRASS,METAL,sides)
	jewel(0.,0.,.13,.073,SUNSET,GLASS)
	match stage:
		0:
			spindle_turn=PI
			for s:float in S:
				var p:=U*s*.568
				rod(p-X*.357,p+X*.357,.053,BRONZE,METAL,sides)
				stem([U*.047*s,U*.169*s,U*.351*s,U*.468*s,p],[.049,.067,.201,.232,.207],GLACIER if s>0 else SUNSET,GLASS,sides*2)
				box(0.,p.y,0.,.438,.053,.426,BRONZE,METAL)
				rod(Vector3(.303*s,-.563,0.),Vector3(.303*s,.563,0.),.026,BRASS,METAL,6)
				for z:float in S:jewel(.303*s,.568*z,0,.071,BRASS)
			face([U*.54-X*.098,U*.681,U*.54+X*.098],SEASHELL,METAL)
		1:
			spindle_turn=-PI*.5
			for s:float in S:
				var p:=X*.387*s
				_pane(p,.34,.407,OPAL if s>0 else GLACIER)
				rod(Vector3(.387*s,-.417,0),Vector3(.387*s,.417,0),.018,SILVER,METAL,6)
				rod(X*.082*s,X*.76*s,.033,LEAD,METAL,sides)
				jewel(.756*s,0.,0.,.055,BRASS)
		4:
			spindle_turn=PI/6.
			for i in 6:
				var a:=TAU*i/6.
				var d:=X*cos(a)+U*sin(a)
				var edge:=U*cos(a)-X*sin(a)
				var root:=d*.077
				var tip:=d*.821
				var high:=d*.522+Z*.16
				for s:float in S:
					var v:=d*.417+edge*s*.184
					face([root,v,high],GLACIER if s>0 else INLAY,GLASS)
					face([high,v,tip],HOAR if s>0 else OPAL,GLASS)
					rod(root,v,.022,LEAD,METAL,5)
					rod(v,tip,.023,BRONZE,METAL,5)
			jewel(0,0,.161,.114,BRASS)
	frame=Transform3D.IDENTITY

func _reed_support():
	var old:=start(STEM_FOOT)
	_mirror(Vector3.ZERO,.518,.573,FIR)
	band(0,0,.471,.115,.427,PATINA,METAL,sides)
	for j in 3:band(0,0,.486+.179*j,.131,.039,BRASS,METAL,sides)
	for s:float in S:
		var p:=Vector3(.487*s,0.,-.241)
		_kelp(p,1.132,3)
		rod(p,p+U*.935,.045,FIR,WOOD,sides)
		jewel(p.x,.942,p.z,.066,BRASS)
		_cable(p+U*.89,U*.776,.126,COPPER,.029)
	if stage==0:
		# Tide scale behind the float.
		rod(Vector3(.573,.21,-.447),Vector3(.573,2.079,-.447),.045,FIR,WOOD,sides)
		for i in 7:
			var p:=Vector3(.573,.975+i*.181,-.447)
			rod(p,p-X*(.25 if i%3==0 else .114),.027,SEASHELL,METAL,6)
	else:
		# A pearl inside three curved reeds, visible as the petals rise.
		for j in 3:
			var v:=polar(0,0,0,.382,j*TAU/3.)
			stem([v+U*.524,v*1.343+U*1.326,v*1.231+U*1.941],[.066,.054,.037],FIR,WOOD,sides)
			_leaf(v*1.3+U*1.557,v*.412+U*.267,.093,KELP)
		var at:=Vector3(.139,1.333,-.337)
		rod(at-U*.211-Z*.187,at,.063,BRASS,METAL,sides)
		stone(at,Vector3(.15,.16,.12),IVORY,GLASS,sides,.014)
	frame=old

func _flower_lift():
	travel=U*.556
	spindle_turn=-PI*.68 if stage==0 else PI*.5
	rod(U*.285,U*1.285,.057,FIR,WOOD,sides)
	if stage==0:
		# Reed float. Its brass lip points to the highest tide notch.
		ring(0,0,.955,.097,1.11,.351,PATINA,METAL,sides*2)
		band(0,0,1.11,.354,.047,BRASS,METAL,sides*2)
		_lotus(U*1.156,.454)
		var d:=X.rotated(U,-spindle_turn)
		rod(U*1.142,d*.459+U*1.142,.025,COPPER,METAL,5)
		jewel(d.x*.459,1.142,d.z*.459,.067,BRASS)
	else:
		for i in 3:
			var v:=polar(0,0,0,.211,i*TAU/3.)
			var tip:=v+U*(1.334+i*.16)
			stem([U*.935,U*1.073+v*.767,tip],[.044,.037,.026],FIR,WOOD,6)
			_lotus(tip,.148+i*.028)
			_leaf(tip-U*.165,v*.529+U*.071,.081,KELP)
		_lotus(U*1.261,.364)

# White Watch. The teeth ride two black iron tracks. At the end of each
# stroke the brass snowflake on the fixed backplate becomes visible.
const RIME_TRACK=Vector3(0,0,.473)
const CAPE_AXIS=Vector3(0,0,.583)

func _frost_bed():
	var old:=start(RIME_TRACK)
	for s:float in S:
		var x:=s*.533
		rod(X*x+U*.374,X*x+U*2.339,.042,IRON,METAL,sides)
		for y in [.359,2.345]:
			box(x,y,-.185,.177,.142,.549,IRON,METAL)
			jewel(x,y,.116,.077,BRASS)
			_prism(Vector3(x,y-.066,-.205),Vector3(x+.038*s,y-.281,-.179),.069,HOAR)
	var y_mark:float=[.847,1.861,.889,0.,.756][stage]
	var mark:=U*y_mark-Z*.346
	rod(mark-Z*.133,mark,.282,ICE_CORE,TILE,sides)
	for j in 6:
		var d:=Vector3(sin(j*PI/3.),cos(j*PI/3.),0)
		var k:=d.cross(Z)
		rod(mark,mark+d*.222,.024,BRASS,METAL,5)
		for s:float in S:
			rod(mark+d*.124,mark+d*.162+k*s*.06,.018,SILVER,METAL,4)
	jewel(0.,mark.y,mark.z+.029,.084,BRASS)
	frame=old

func _frost_slide():
	travel=U*[.678,-.593,.753,0.,.739][stage]
	var carriage:float=[1.142,1.861,1.009,0.,.756][stage]
	for s:float in S:
		box(.533*s,carriage,0,.143,.228,.174,BLUED,METAL)
		jewel(.533*s,carriage,.103,.057,SILVER)
	box(0,carriage,0,1.086,.118,.139,IRON,METAL)
	match stage:
		0:
			# Fractured blue keystone held by two straps.
			for s:float in S:
				var p:=X*.123*s+U*.657
				_prism(p,p+U*1.042+X*.137*s,.19,GLACIER if s<0 else HOAR)
				rod(Vector3(.433*s,1.155,.053),Vector3(.158*s,.765,.183),.042,BLUED,METAL,6)
			box(0,.847,.146,.489,.141,.058,IRON,METAL)
			jewel(0.,.847,.186,.067,SILVER)
		1:
			# Clutch of hanging icicles. The release drops the comb.
			_drift(U*1.842,.917,5,HOAR)
			for j in 5:
				var p:=Vector3((j-2)*.182,1.877,.035)
				_prism(p,p+U*(.226+.097*cos(j)),.082,GLACIER)
				jewel(p.x,1.863,.099,.063,SILVER)
		2:
			# A battlement with three merlons and a slit over its two keys.
			ashlar(U*.929,Vector3(.461,.196,.134),.056,ICE_CORE,TILE)
			for j in 3:
				var p:=X*.314*(j-1)+U*1.253
				ashlar(p,Vector3(.109,.13,.117),.032,HOAR,TILE)
				_prism(p+U*.129,p+U*(.422 if j==1 else .275),.087,GLACIER)
			for s:float in S:
				box(.268*s,.923,.146,.072,.414,.047,IRON,METAL)
				jewel(.268*s,.923,.185,.053,BRASS)
		4:
			# The vault's first winter crystal hangs between two jaw tips.
			for s:float in S:
				var p:=Vector3(.417*s,.782,.024)
				_prism(p,Vector3(.249*s,1.742,.016),.119,HOAR)
				rod(p,Vector3(0.,1.211,.022),.06,BLUED,METAL,sides)
				rod(p,Vector3(.072*s,.506,.031),.041,BRASS,METAL,sides)
			_prism(U*.488+Z*.038,U*1.274+Z*.064,.204,GLACIER)
			_prism(U*.713+Z*.151,U*.403+Z*.204,.084,HOAR)

# The cape's lens, paddles, breakwater and hood turn around a fixed
# spindle. A brass tooth on the rail indicates the height of the stop.
func _cape_bed():
	var old:=start(CAPE_AXIS)
	rod(U*.285,U*2.579,.062,IRON,METAL,sides)
	for y in [.297,2.572]:
		box(0,y,-.233,.18,.126,.762,BRONZE,METAL)
		band(0,0,y-.097,.142,.197,COAL,TILE,sides)
		band(0,0,y-.037,.151,.044,BRASS,METAL,sides)
	for s:float in S:
		rod(Vector3(.589*s,.293,-.513),Vector3(.589*s,2.342,-.513),.04,BEAM,WOOD,sides)
		rod(Vector3(.589*s,.293,-.513),Vector3(0,.293,-.053),.051,BRONZE,METAL,sides)
		var y_stop:float=[1.676,1.13,1.64,0.,1.833][stage]
		rod(Vector3(.589*s,y_stop,-.513),Vector3(.49*s,y_stop,-.29),.088,BRASS,METAL,sides,.01)
		_kelp(Vector3(.58*s,.023,-.318),.721,3)
	if stage==4:
		# The dark hood slides clear of the suspended amber wick.
		rod(Vector3(.229,1.062,-.539),Vector3(.229,1.811,-.539),.042,LEAD,METAL,sides)
		_prism(Vector3(.229,1.096,-.494),Vector3(.186,1.476,-.482),.082,SUNSET)
	frame=old

func _cape_rotor():
	travel=U*[.526,-.501,.441,0.,.628][stage]
	spindle_turn=[PI*.75,-PI*1.5,PI*.4,0.,-PI*.5][stage]
	var hub:float=[1.15,1.631,1.199,0.,1.205][stage]
	band(0,0,hub-.187,.117,.374,BRONZE,METAL,sides)
	for shift in [-.185,.138]:band(0,0,hub+shift,.143,.047,BRASS,METAL,sides)
	match stage:
		0:
			# Last Watch. A one-sided amber lens and its soot-black reflector.
			for j in 7:
				var a:=(j-3)*PI/7.
				var p:=polar(0,hub,0,.371,PI+a)
				rod(p-U*.378,p+U*.37,.078,COAL,TILE,sides)
				rod(p+U*.35,U*(hub+.51),.045,COPPER,METAL,5)
			for y in [hub-.389,hub+.343]:band(0,0,y,.426,.053,RUSSET,METAL,sides*2)
			stone(Vector3(0,hub,.182),Vector3(.292,.31,.234),SUNSET,GLASS,sides,.014)
			for s:float in S:rod(Vector3(.32*s,hub-.345,.146),Vector3(.32*s,hub+.36,.146),.026,BRASS,METAL,5)
		1:
			# Five cupped tidal paddles twist up the shaft.
			for j in 5:
				var a:=TAU*j/5.
				var d:=Vector3(sin(a),0,cos(a))
				var k:=U.cross(d)
				var tint:=COPPER if j==0 else TIDAL
				var p:=U*(hub-.331)+d*.369
				var q:=U*(hub+.287)+d*.369+k*.106
				var a0:=U*(hub-.135)+d*.068
				var a1:=U*(hub+.132)+d*.068
				face([a0,p,q],tint,METAL)
				face([a0,q,a1],tint.darkened(.16),METAL)
				face([p,p-k*.137+d*.092,q-k*.137+d*.092,q],tint,METAL)
				rod(p,q,.027,BRASS,METAL,5)
				rod(a1,q,.038,LEAD,METAL,6)
		2:
			# A basalt breaker built around a two-level copper cage.
			for j in 7:
				var v:=polar(0,hub-.351,0,.247,TAU*j/7.)
				_prism(v,v+U*(.639+.092*(j%3)),.105,COAL)
				rod(U*hub,v+U*.311,.057,IRON,METAL,sides)
				_prism(v+U*.148,v+U*.382+Vector3(v.x,0,v.z)*.69,.048,LAVA)
			for y in [hub-.196,hub+.157]:band(0,0,y,.362,.069,COPPER,METAL,sides*2)
		4:
			# Half-hood pivots away, leaving an open side facing the aisle.
			for i in 7:
				var p:=polar(0,hub,0,.354,(i-3)*PI/8.)
				rod(p-U*.311,p+U*.295,.084,TAR,TILE,sides)
				rod(p+U*.29,U*(hub+.486),.037,COPPER,METAL,6)
				jewel(p.x*1.19,p.y+.186,p.z*1.19,.042,BRASS)
			for y in [hub-.336,hub+.283]:band(0,0,y,.426,.054,BRONZE,METAL,sides*2)
			rod(Vector3(0,hub-.294,.416),Vector3(0,hub+.313,.416),.05,BRASS,METAL,6)

func _mural():
	if region==22:_copper_bearing()
	elif region==23:_glass_support()
	elif region==24:_reed_support()
	elif region==25:_frost_bed()
	elif region==26:_cape_bed()
	for s:float in S:
		var p:=X*1.056*s
		match region:
			21:
				stock(p,2.653)
				_cable(p+U*2.522,U*2.944,.264,ROPE,.054)
				_net(p+X*(-.218)+U*2.299,.434,1.597)
				_kelp(p+Z*.141,.916,4)
			22:
				_obelisk(p,2.529,.181,RUSSET)
				_coil(p+U*.534,.211,1.619,4)
			23:
				_prism(p,p+U*2.846,.211,SALT)
				for i in 3:_pane(p+Z*.128+U*(.524+.862*i),.234,.351,OPAL)
			24:
				stock(p,2.629)
				_lotus(p+U*2.608,.413)
				_kelp(p+Z*.172,.837,5)
			25:
				_obelisk(p,2.743,.312,ICE_CORE)
				_drift(p+Z*.216+U*2.574,1.237,3,HOAR)
			26:
				_beacon(p,.978,COAL)
				_kelp(p+Z*.183,.817,4)
	if region in [22,23,24,25]:
		ashlar(U*2.733,Vector3(1.42,.121,.137),.042,worn,TILE)
		if region==25:_drift(U*2.647,.576,9,HOAR)

func _cornice():
	for s:float in S:
		var p:=X*s*.981
		match region:
			21:
				stock(p,1.952)
				_fluke(p+U*.568+Z*.111,1.071)
				_cable(p+U*1.914,U*1.936,.552,ROPE,.029)
			22:
				stock(p,2.339)
				rod(p+U*2.227,U*2.787,.103,COPPER,METAL,sides)
				lantern(p.x,.172,1.134,.407)
			23:
				_obelisk(p,1.099,.232,LEAD)
				_pane(p+U*1.969,.357,.878,OPAL)
			24:
				for j in 3:
					var v:=p-X*s*.296*j
					var q:=v+U*(1.648-.321*j)
					rod(v,q,.074,FIR,WOOD,sides)
					_lotus(q,.288)
			25:
				_prism(p,p+U*2.631,.289,GLACIER)
				_prism(p*.711,p*.73+U*1.557,.176,HOAR)
			26:
				for i in 3:
					var v:=p-X*s*.249*i
					_prism(v,v+U*(1.247+.382*i),.176,COAL)

func _spoor(plan):
	frame=Transform3D(Basis.IDENTITY,_xyz(plan.result.start,.034))
	for s:float in S:
		for i in 8:
			var p:=Vector3(s*1.481,.002*i,.344-.431*i)
			match region:
				21:_cable(p,p-Z*.42,.011,ROPE,.027)
				22:
					var d:=Vector3(.173*s,0,-.147)
					face([p,p+d,p-Z*.321],PATINA if i%3 else COPPER,METAL)
				23:
					var d:=X*s*.194
					face([p,p+d,p-Z*.219],OPAL,GLASS)
					face([p+d,p-Z*.219,p+d-Z*.353],LEAD,TILE)
				24:_leaf(p,Vector3(.181*s,.01,-.351),.133,KELP)
				25:
					var q:=p-X*s*.121-Z*.142
					rod(p,q,.044,ICE_CORE,TILE,4)
					rod(q,p-Z*.438,.047,GLACIER,GLASS,4)
				26:
					var k:=Vector3(.167*s,.013,-.237)
					face([p,p+k,p-Z*.417],COAL,TILE)
					face([p+k,p-Z*.41,p+k+X*.047*s],RUSSET,TILE)

func _rubble_at(chip:Vector3,h:float,c:Color,i:int):
	match region:
		21,24,26:_leaf(chip,Vector3(.091*cos(i),h,.137),.044,KELP)
		22:rod(chip,chip+Vector3(.163,.043,.032),.034,c,METAL,5)
		23,25:_prism(chip,chip+Vector3(.091,h,.083),.069,c)

func moving()->ArrayMesh:
	_clear_surface()
	travel=U*(.579 if stage%2==0 else -.467)
	var p:=Vector3(0,1.412,.319)
	match region:
		21:
			if stage==0:_fluke(p-U*.321,1.157)
			else:_net(p-X*.498+U*.731,1.012,1.163)
		22:_copper_shaft()
		23:_glass_dial()
		24:_flower_lift()
		25:_frost_slide()
		26:_cape_rotor()
	return finish()
