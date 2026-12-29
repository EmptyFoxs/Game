extends "res://delves/terraces34.gd"

# W6. The nave's split returns in the oath chamber, bridged by bronze
# sutures. A separate dark/light band lives on each real trap (Mason).
const W6=[30,31,32,33,34,35]
const SCORIA=Color("473737")
const EMBERS=Color("b7532b")
const HONEY=Color("c89f67")
const CANVAS=Color("d7c2a0")
const BRIAR=Color("63553a")
const FROND=Color("719249")
const NEPHRITE=Color("3e846c")
const REED=Color("999460")
const ABYSS=Color("353047")
const AMPARO=Color("828392")
const PORCELAIN=Color("c5c0b1")
const GRANITE=Color("49474f")

func _palette():
	var group:=W6.find(region)
	worn=[SCORIA,HONEY,BRIAR,NEPHRITE,ABYSS,GRANITE][group]
	pigment=[EMBERS,CANVAS,FROND,REED,AMPARO,PORCELAIN][group]

func _cleaver(p:Vector3,side:float,h:float):
	var old:=start(p,0.,h)
	rod(Vector3.ZERO,U,.027,DARKWOOD,WOOD,sides)
	for v:float in S:
		var shoulder:=Z*.016*v
		var a:=U*.761+shoulder
		var b:=U*.679+X*.166*side
		var c:=U*.969+X*.183*side
		var d:=U*.933+shoulder
		face([a,d,c,b],IRON,METAL)
		if v>0:rod(b,c,.014,SILVER,METAL,5)
	frame=old

func _brand(p:Vector3,w:float,c:Color):
	for i in 6:
		var a:=TAU*i/6.
		var b:=TAU*(i+1)/6.
		var v:=Vector3(cos(a),sin(a),0.)*w
		var q:=Vector3(cos(b),sin(b),0.)*w
		face([p+v,p+q,p-Z*.061],c.darkened(.17),TILE)
		rod(p+v,p+q,.029,c,METAL,5)
		rod(p+v*.317,p+q*.541,.018,BRASS,METAL,4)

func _inferno():
	match stage:
		0:
			stem([Vector3.ZERO,U*.244,U*.937,U*1.437,U*1.619],[.479,.554,.371,.436,.263],SCORIA,TILE,sides*2,.173)
			for i in 7:
				var v:=polar(0,.066,0,.491,i*.898)
				stem([v,v+U*.372,v*.627+U*1.114,v*.757+U*1.543],[.034,.017,.041,.012],EMBERS,GLASS,5)
				_prism(v*.387+U*1.327,v*.674+U*(1.724+.223*(i%3)),.133,SCORIA)
			_prism(U*1.624,U*2.51,.173,EMBERS)
		1:
			for s:float in S:
				stock(X*.408*s,2.369)
				_cleaver(Vector3(s*.363,0,.252),-s,1.858)
			box(0,2.217,0,1.211,.173,.317,DARKWOOD,WOOD)
			_chain(U*.822,1.353,6)
			ashlar(U*.284,Vector3(.416,.311,.416),.062,SCORIA,TILE)
		2:
			for i in 7:
				var x:=(i-3)*.161
				var v:=Vector3(x,0,-.339+.061*absf(i-3))
				var q:=v+U*(2.683-.277*absf(i-3))
				rod(v,q,.098,SCORIA,TILE,sides)
				_prism(q,q+U*.429,.108,EMBERS)
			ashlar(U*.662,Vector3(.413,.248,.464),.047,TAR_STONE,TILE)
			for s:float in S:_tine(X*.317*s+U*.726+Z*.284,s,1.251)
		4:
			_obelisk(Vector3.ZERO,2.757,.361,SCORIA)
			for i in 5:
				var p:=Vector3(.184*(-1 if i%2 else 1),.351+.486*i,.324)
				_brand(p,.265,EMBERS)

const TAR_STONE=Color("2b262b")
func _parapet(p:Vector3,w:float,h:float):
	var old:=start(p)
	for i in 5:
		var r:=w*(1.-i*.034)
		ashlar(U*(i+.5)*h*.2,Vector3(r,.099*h,r*.711),.021,HONEY.darkened(i*.033),TILE)
	for j in 3:ashlar(Vector3((j-1)*.651*w,h+.127,0),Vector3(.214*w,.114,.235),.016,HONEY,TILE)
	box(0,h*.591,w*.71,.105,h*.49,.066,NIGHT,CLOTH)
	frame=old

func _buckler(p:Vector3,r:float,c:Color):
	var tip:=p-U*r*1.193
	for s:float in S:
		var v:=p+X*s*r+U*r*.691
		var q:=p+X*s*r*.818-U*r*.433
		var t:=p+U*r
		face([p+Z*.085,t,v,q],c,METAL)
		face([p+Z*.085,q,tip],c.darkened(.117),METAL)
		rod(t,v,.041,BRASS,METAL,5)
		rod(v,q,.038,BRONZE,METAL,5)
		rod(q,tip,.039,BRASS,METAL,5)
	jewel(p.x,p.y,p.z+.071,r*.253,BRASS)

func _fort():
	match stage:
		0:
			for i in 6:
				var p:=Vector3(0,.121+i*.211,.527-.212*i)
				ashlar(p,Vector3(.44,.119,.117),.022,HONEY,TILE)
				for s:float in S:rod(p+X*.442*s,p+X*.442*s+U*.377,.051,CEDAR,WOOD,sides)
			_parapet(Vector3(0,.016,-.349),.367,2.212)
			for s:float in S:rod(Vector3(s*.439,.519,.548),Vector3(s*.439,1.601,-.558),.05,OLD_BRASS,METAL,6)
		1:
			for j in 5:
				var v:=Vector3(.237*(j-2),0,.03)
				var q:=v+Vector3(.119*sin(j),1.413+.281*(j%3),.367)
				rod(v,q,.109,BEAM,WOOD,sides)
				rod(q,q+U*.334,.108,OAK,WOOD,6,.005)
			for s:float in S:_buckler(Vector3(s*.297,.861,.417),.304,ROSE if s>0 else IRON)
		4:
			_parapet(Vector3.ZERO,.518,1.357)
			rod(U*1.341,U*2.926,.063,CEDAR,WOOD,sides)
			flag(.0,2.913,.073,1.043,.968,CANVAS)
			_buckler(U*1.257+Z*.363,.454,ROSE)
const OLD_BRASS=Color("a78352")

func _arbor(p:Vector3,d:float,h:float):
	var knee:=p+X*d*.131+U*h*.418
	var elbow:=p+X*d*.046+U*h*.849
	var top:=p-X*d*.326+U*h
	stem([p,knee,elbow,top],[.193,.107,.088,.046],BRIAR,WOOD,sides,.164)
	var branch:=knee.lerp(elbow,.684)
	for i in 6:
		var a:=branch.lerp(top,i*.181)
		_leaf(a,Vector3(.231*d*cos(i*2.1),.248,.128),.077,FROND if i%2 else PINE)
	if grade>=2:_fern(knee,d)

func _yavanna():
	if stage==0:
		for s:float in S:
			_arbor(X*s*.381,s,2.683)
			_arbor(X*s*.263-Z*.249,s,1.942)
			_fern(X*.147*s,s)
			for j in 3:
				var v:=Vector3(.291*s,.421+.178*j,.136)
				stone(v,Vector3(.146,.047,.143),HONEY,TILE,6)
	elif stage==1:
		_mirror(Vector3.ZERO,.611,.618,BRIAR)
		for i in 3:
			frame=frame.rotated_local(U,2.094)
			_arbor(X*.361,1.,2.176)
			rod(U*1.716+X*.284,U*.622+X*.114,.026,TURQUOISE,GLASS,5)
		_bloom(U*2.188,.365)
	else:
		_obelisk(Vector3.ZERO,1.247,.296,BRIAR)
		for s:float in S:
			for j in 7:
				var v:=U*(1.222+j*.206)
				_leaf(v,Vector3(s*(.249+.392*sin(.496*j)),.464,.096),.134,FROND if j%2 else PINE)
		rod(U*1.189,U*2.852,.031,LIME,WOOD,6)

func _bamboo(p:Vector3,h:float,s:float):
	var last:=p
	for j in 5:
		var q:=p+Vector3(s*.037*j,h*.2*(j+1),.081*sin(j*.918))
		rod(last,q,.069,REED,WOOD,7)
		rod(q,q.lerp(last,.119),.083,PINE,WOOD,7)
		if j>=2:
			for c:float in S:_leaf(q,Vector3(c*.214,.093,.042),.043,FROND)
		last=q

func _jade():
	match stage:
		0:
			for i in 5:
				var p:=polar(0,0,0,.352,i*1.257)
				_prism(p,p*1.493+U*(1.162+.493*(i%3)),.196,NEPHRITE)
			_bamboo(Vector3(-.254,.046,-.196),2.62,-1.)
			_bamboo(Vector3(.283,.043,.045),2.437,1.)
		1:
			for j in 3:
				var p:=U*(j*.849)
				_obelisk(p,.784,.346,NEPHRITE)
				ring(0,0,p.y+.729,.573,p.y+.897,.247,REED,TILE,8)
			_prism(U*2.617,U*3.161,.149,NEPHRITE)
		4:
			for s:float in S:_bamboo(X*.331*s,2.83,s)
			rod(Vector3(-.512,2.817,0),Vector3(.512,2.817,0),.061,BRONZE,METAL,sides)
			_chain(U*1.539,1.293,6)
			_prism(U*1.526,U*.337,.284,NEPHRITE)

func _vow():
	match stage:
		0,2:
			for s:float in S:
				var p:=X*.281*s
				_obelisk(p,2.236+.278*s,.212,AMPARO)
				if stage==2:rod(p+U*(2.236+.278*s),U*2.858,.083,BRASS,METAL,sides)
			for i in 5:
				var v:=Vector3(.071*cos(i*2.412),.277+i*.391,.222)
				rod(v,v+Vector3(.109*sin(i),.327,.006),.039,ABYSS,TILE,5)
				if stage==2:rod(v-X*.239,v+X*.183,.024,BRASS,METAL,5)
		1:
			for j in 4:
				var v:=polar(0,.022,0,.317,j*1.571)
				_prism(v,v*1.221+U*(1.016+.256*j),.207,ABYSS)
				stone(v*.793+U*(1.69+.273*j),Vector3(.247,.23,.163),AMPARO,TILE,sides)
		4:
			_obelisk(Vector3.ZERO,1.81,.367,ABYSS)
			_buckler(U*1.822+Z*.166,.626,AMPARO)
			for s:float in S:_prism(X*.286*s,X*.466*s+U*2.848,.206,ABYSS)

func _effigy(p:Vector3,h:float,c:Color):
	var old:=start(p,0.,h)
	# Carved robe with a continuous fold from the collar to the plinth.
	stem([U*.016,U*.102,U*.447,U*.651,U*.733,U*.761],[.221,.213,.104,.175,.179,.091],c,TILE,sides*2,.185)
	stone(U*.857+Z*.021,Vector3(.106,.132,.118),PORCELAIN,TILE,sides,.014)
	for s:float in S:
		var hand:=Vector3(.066*s,.471,.154)
		stem([Vector3(.141*s,.693,0),Vector3(.168*s,.534,.064),hand],[.068,.06,.043],c,TILE,sides)
		stone(hand,Vector3(.051,.049,.054),PORCELAIN,TILE,6)
	for j in 5:
		var a:=.631*(j-2)
		rod(polar(0,.077,0,.211,a),polar(0,.433,0,.106,a),.011,GRANITE,TILE,4,.001)
	frame=old

func _statues():
	match stage:
		0:
			ashlar(U*.206,Vector3(.441,.203,.416),.072,GRANITE,TILE)
			_effigy(U*.414,2.148,PORCELAIN)
			rod(Vector3(.409,0,.33),Vector3(.409,2.761,.33),.039,BRONZE,METAL,6)
			_prism(Vector3(.409,2.761,.33),Vector3(.409,3.146,.33),.079,SILVER)
		1:
			for s:float in S:
				_obelisk(X*.293*s,1.112,.286,GRANITE)
				_effigy(X*.293*s+U*1.111,1.336,AMPARO)
		4:
			for i in 4:
				var p:=polar(0,.0,0,.424,i*1.571)
				_effigy(p,1.218+.427*i,PORCELAIN if i%2 else AMPARO)

func _votive():
	match region:
		30:_inferno()
		31:_fort()
		32:_yavanna()
		33:_jade()
		34:_vow()
		35:_statues()

func _mural():
	for s:float in S:
		var p:=X*1.084*s
		match region:
			30:
				_obelisk(p,2.559,.294,SCORIA)
				for j in 3:_brand(p+U*(.623+j*.737)+Z*.186,.239,EMBERS)
			31:
				_parapet(p,.326,2.363)
				_buckler(p+U*1.751+Z*.17,.289,ROSE)
			32:
				_arbor(p,s,2.927)
				_arbor(p*.874,s,2.321)
				_fern(p,s)
			33:
				_bamboo(p,2.814,s)
				_bamboo(p*.821,2.296,s)
				_obelisk(p*.946,1.141,.281,NEPHRITE)
			34:
				if stage==1:
					for j in 4:
						var v:=p+U*(j*.703+.417)
						stone(v,Vector3(.298,.227,.201),ABYSS,TILE,sides)
				else:
					_column(p,2.409,AMPARO)
					rod(p+U*2.392,U*2.863+X*s*(.058 if stage==2 else .327),.149,ABYSS,TILE,sides)
			35:
				_obelisk(p,1.17,.277,GRANITE)
				_effigy(p+U*1.154,1.512,PORCELAIN)
	if region in [31,33,35]:
		ashlar(U*2.726,Vector3(1.446,.116,.156),.067,pigment,TILE)
	if region==34 and stage==2:
		for j in 3:rod(Vector3(-.393,2.667+j*.081,.119),Vector3(.391,2.667+j*.072,.138),.026,BRASS,METAL,6)

func _cornice():
	for s:float in S:
		var p:=X*s*1.117
		match region:
			30:
				for j in 3:
					var v:=p-X*s*.258*j
					_prism(v,v+U*(2.54-.624*j),.166,SCORIA)
					rod(v+Z*.111,v+U*(1.887-.518*j)+Z*.1,.026,EMBERS,GLASS,5)
			31:
				_column(p,2.319,HONEY)
				flag(p.x,2.311,.226,.521,1.223,CANVAS)
			32:
				_arbor(p,-s,2.511)
				_fern(p,-s)
			33:
				_bamboo(p,2.423,-s)
				_bamboo(p*.741,1.86,s)
				_cable(p+U*2.167,U*2.547,.274,REED,.018)
			34:
				for j in 3:
					var v:=p-X*s*.313*j
					_prism(v,v+U*(2.221-.428*j),.161,AMPARO if j%2 else ABYSS)
			35:
				for j in 2:_column(p-X*s*j*.548,2.214+.364*j,PORCELAIN)

func _spoor(plan):
	frame=Transform3D(Basis.IDENTITY,_xyz(plan.result.start,.037))
	for s:float in S:
		var last:=Vector3(1.381*s,.0,.697)
		for i in 10:
			var p:=Vector3(s*(1.528+.152*cos(i*2.431)),.002*i,.317-.397*i)
			match region:
				30:
					face([p,last,last+X*s*.114,p+X*s*.113],SCORIA,TILE)
					if i%2:rod(p,last,.024,EMBERS,GLASS,4)
				31:face([p,p-X*.113-Z*.166,p-Z*.362,p+X*.114-Z*.147],HONEY,TILE)
				32:_leaf(p,Vector3(.271*s,.029,-.362),.186,FROND)
				33:
					face([p,p+X*s*.198,p+X*s*.117-Z*.339],NEPHRITE,TILE)
					if i%2==0:rod(p,p+X*.211*s,.023,BRASS,METAL,5)
				34:
					# The same broken seam on floors I and III. Pale staples
					# only after the crossing. The central lane stays clear.
					var d:=X*.103*s
					face([last,p,p+d,last+d],ABYSS,TILE)
					if stage==1:rod(p,last,.033,AMPARO,GLASS,5)
					if stage==2 or stage==4:
						rod(p-d,p+d*2.,.041,BRASS,METAL,5)
						for v:Vector3 in [p-d,p+d*2.]:jewel(v.x,.037,v.z,.051,BRONZE)
				35:
					var v:=Vector3(1.449*s,.007,p.z)
					face([v,v-Z*.36,v-Z*.359+X*s*.153,v+X*s*.153],PORCELAIN if i%3 else GRANITE,TILE)
			last=p

func _rubble_at(chip:Vector3,h:float,c:Color,i:int):
	match region:
		30:rod(chip,chip+Vector3(.104,h*.516,.067),.069,SCORIA,TILE,4,.019)
		31,35:rod(chip,chip+Vector3(.123,.021,h*.483),.072,c,TILE,5,.034)
		32,33:_leaf(chip,Vector3(.092*sin(i),h,.094),.066,c)
		34:_prism(chip,chip+Vector3(.081,h*.647,.066),.063,c)

func moving()->ArrayMesh:
	_clear_surface()
	var p:=Vector3(0,1.517,.336)
	travel=U*(.639 if stage%2==0 else -.507)
	match region:
		30:
			if stage==0:
				for s:float in S:_prism(p+X*s*.197,p+U*.781+X*s*.398,.179,SCORIA)
			elif stage==1:_cleaver(p-U*.517,1.,1.647)
			elif stage==2:
				for s:float in S:_tine(p-U*.552,s,1.367)
			else:
				for i in 5:_brand(p+Vector3(.447*cos(i*1.257),.447*sin(i*1.257),0),.219,EMBERS)
		31:
			if stage==0:flag(0,2.009,.276,.721,1.207,CANVAS)
			elif stage==1:
				for s:float in S:_buckler(p+X*s*.329,.287,ROSE)
			else:_buckler(p,.543,IRON)
		32:
			if stage==0:
				for s:float in S:_fern(p-U*.382,s)
			elif stage==1:_bloom(p,.544)
			else:
				for j in 6:_leaf(p-U*.574+U*j*.176,Vector3(.522*(-1 if j%2 else 1),.362,.073),.123,FROND)
		33:
			if stage==0:_bamboo(p-U*.467,1.141,1.)
			elif stage==1:_obelisk(p-U*.566,1.147,.249,NEPHRITE)
			else:
				_chain(p,1.087,5)
				_prism(p,p-U*.782,.138,NEPHRITE)
		34:
			if stage==0:
				for s:float in S:_prism(p+X*.312*s-U*.536,p+X*.149*s+U*.628,.147,AMPARO)
			elif stage==1:
				for i in 4:stone(p+U*(.357*i-.533)+X*.161*cos(i*2.),Vector3(.216,.184,.147),ABYSS,TILE,sides)
			elif stage==2:
				for j in 4:rod(p+X*.454+U*(.262*j-.337),p-X*.451+U*(.262*j-.337),.073,BRASS,METAL,sides)
			else:_buckler(p,.611,AMPARO)
		35:
			if stage==0:_effigy(p-U*.546,1.298,PORCELAIN)
			elif stage==1:
				for s:float in S:_effigy(p+X*.237*s-U*.341,.821,AMPARO)
			else:
				for j in 3:_effigy(p+X*(j-1)*.366-U*.418,.661+.164*(j%2),PORCELAIN)
	return finish()

# The hazard radius in Locations.tick is squared. Use the actual edge,
# with a pale inside bevel and dark outside border against either floor.
const DANGER_RADIUS=.8485281374

func hazard()->ArrayMesh:
	var mason=preload("res://delves/mason.gd").new()
	mason.ring(0,0,.027,DANGER_RADIUS+.078,.028,DANGER_RADIUS-.044,NIGHT,CLOTH,32)
	mason.ring(0,0,.032,DANGER_RADIUS,.035,DANGER_RADIUS-.036,PORCELAIN,CLOTH,32)
	for j in 8:
		var a:=TAU*j/8.
		var p:=polar(0,.043,0,DANGER_RADIUS-.044,a-.093)
		var q:=polar(0,.043,0,DANGER_RADIUS-.044,a+.093)
		var tip:=polar(0,.034,0,DANGER_RADIUS-.163,a)
		mason.face([p,q,tip],EMBERS,GLASS)
	return mason.spikes()
