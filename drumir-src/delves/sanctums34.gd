extends "res://delves/terraces34.gd"

# W4. A room-specific monument on the existing landing plinth. The working
# part belongs to the release lever. No change to collision, loot or HDR.
const W4=[18,19,20,27,28,29]
const MARBLE=Color("d6c8a9")
const OLD_GOLD=Color("a77d4a")
const SMOKE=Color("574654")
const RUST=Color("ad583b")
const BOOK=Color("784535")
const HOROLOGY=Color("498286")
const BARS=Color("404551")
const FUR=Color("da9a5a")
const JADE=Color("4b9477")
const AGATE=Color("a6a77b")
const GLAZE=Color("398b91")

func _palette():
	var group:=W4.find(region)
	worn=[MARBLE,SMOKE,SLATE,BASALT,FUR,AGATE][group]
	pigment=[OLD_GOLD,MARROW,HOROLOGY,SILVER,GLAZE,JADE][group]

func _candle(p:Vector3,h:float):
	band(p.x,p.z,p.y,.073,h,PLASTER,CLOTH,7)
	ring(p.x,p.z,p.y+.011,.092,p.y+.072,.077,OLD_GOLD,METAL,7)
	var q:=p+U*h
	rod(q,q+U*.078,.017,BARK,CLOTH,4)
	stem([q+U*.048,q+U*.101,q+U*.214+X*.047],[.018,.057,.001],TORCH,LIGHT,6)

func _chancel():
	match stage:
		0:
			for s:float in S:
				_column(X*s*.379,1.336+.472*s,MARBLE)
				var tip:=Vector3(.379*s,1.475+.472*s,0)
				for j in (3 if s>0 else 1):
					var v:=tip+Vector3(-s*j*.104,.198*j,0)
					ashlar(v,Vector3(.134,.091,.19),.026,MARBLE,TILE)
			for i in 4:
				var v:=polar(0,.081,0,.334,i*1.571+.785)
				stone(v,Vector3(.157,.089,.164),OLD_GOLD,TILE,6)
		1:
			_obelisk(Vector3.ZERO,1.203,.169,MARBLE)
			for j in 7:
				var p:=polar(0,1.113,0,.438,j*.898)
				var q:=p+U*(.166+.191*(j%3))
				rod(U*.732,p,.044,OLD_GOLD,METAL,sides)
				rod(p,q,.039,BRONZE,METAL,sides)
				_candle(q,.472)
			_candle(U*1.177,1.289)
		2:
			for i in 4:
				var r:=.541-.072*i
				ashlar(U*(.133+.251*i),Vector3(r,.129,r),.041,NIGHT,TILE)
			ashlar(U*1.082,Vector3(.544,.117,.441),.068,MARBLE,TILE)
			for s:float in S:
				for t:float in S:_candle(Vector3(.431*s,1.179,.339*t),.287)
			_obelisk(U*1.171,.883,.227,SMOKE)
			_prism(U*2.,U*2.557,.148,OLD_GOLD)
		4:
			# Two crossing marble plinths with a dark stone censer.
			for i in 2:
				frame=frame.rotated_local(U,PI*.5)
				for s:float in S:_column(X*.473*s,1.638,MARBLE)
				ashlar(U*1.774,Vector3(.718,.099,.184),.044,OLD_GOLD,METAL)
			_basket(U*1.872,1.129,NIGHT,false)
			_candle(U*2.428,.423)

func _funerary_urn(p:Vector3,h:float,c:Color):
	var old:=start(p,.0,h)
	stem([Vector3.ZERO,U*.156,U*.341,U*.637,U*.82,U*.897],[.189,.167,.279,.32,.162,.194],c,TILE,sides*2,.061)
	band(0,0,.83,.199,.067,RUST,METAL,sides)
	ring(0,0,.906,.204,.977,.073,MARROW,TILE,sides)
	for s:float in S:
		var v:=X*.287*s+U*.613
		rod(v,v+X*.116*s+U*.149,.032,COPPER,METAL,5)
		rod(v+X*.116*s+U*.149,U*.8,.031,COPPER,METAL,5)
	frame=old

func _burial():
	match stage:
		0:
			ashlar(U*.336,Vector3(.437,.326,.483),.065,SMOKE,TILE)
			_funerary_urn(U*.645,1.421,BONE_ASH)
			for s:float in S:_chain(X*.406*s+U*.668,1.348,6)
			rod(Vector3(-.406,2.021,0),Vector3(.406,2.021,0),.087,RUST,METAL,sides)
		1:
			for j in 4:
				var p:=polar(0,0,0,.371,j*1.57)
				_funerary_urn(p,.698+.239*j,SMOKE if j%2 else BONE_ASH)
			_tine(Vector3.ZERO,1.,2.573)
			_tine(Vector3.ZERO,-1.,2.218)
		2:
			for i in 6:
				var y:=i*.341+.19
				stone(U*y,Vector3(.134,.201,.117),MARROW,CLOTH,sides)
				for s:float in S:
					stem([U*y,X*.371*s+U*(y+.157),X*.453*s+U*(y+.107)+Z*.209,X*.361*s+U*(y-.123)+Z*.433],[.079,.06,.041,.009],MARROW,CLOTH,sides)
			stone(U*2.27,Vector3(.283,.277,.333),MARROW,TILE,sides)
			for s:float in S:jewel(.118*s,2.28,.29,.069,SMOKE)
		4:
			# Clay boat pulled up between two funerary markers.
			for s:float in S:
				var v:=X*.571*s
				_obelisk(v,1.517,.129,BONE_ASH)
				var keel:=[v+U*1.577,v*.64+U*.596,U*.398]
				stem(keel,[.071,.11,.128],RUST,WOOD,sides)
				for side:float in S:
					var prow:=v+U*1.416
					var stern:=U*.791+Z*side*.364
					face([prow,stern,U*.416,v*.64+U*.578],BARK,WOOD)
					rod(prow,stern,.057,MARROW,CLOTH,sides)
			_funerary_urn(U*.572,.832,SMOKE)

func _clockface(p:Vector3,r:float,c:Color,broken:=false):
	var segments:=24 if rich else 12
	for i in segments:
		if broken and i>=segments*.59 and i<=segments*.84:continue
		var a:=TAU*i/segments
		var b:=TAU*(i+1)/segments
		var v:=Vector3(cos(a),sin(a),0)*r
		var w:=Vector3(cos(b),sin(b),0)*r
		rod(p+v,p+w,r*.092,c,METAL,6)
		if i%(segments/12)==0:rod(p+v*.724,p+v*.951,r*.045,BRASS,METAL,5)
		if not broken:face([p+v,p+w,p-Z*.081],SLATE,TILE)

func _stacks(p:Vector3,wide:int,rows:int):
	# Shaded recesses between books, no mirrored or emissive spines.
	for s:float in S:box(p.x+s*(.102*wide+.048),p.y+.25*rows,p.z,.094,.495*rows,.273,DARKWOOD,WOOD)
	for j in rows+1:
		box(p.x,p.y+.49*j,p.z,.209*wide,.063,.294,BEAM,WOOD)
		if j==rows:continue
		for k in wide:
			if (k+j*5)%7==0:continue
			var height:=.292+.113*absf(sin(k*1.54+j*2.))
			var v:=p+Vector3((k-.5*(wide-1))*.204,j*.49+.038+height*.5,.023)
			box(v.x,v.y,v.z,.177,height,.275,[BOOK,BLUED,BRINE,BARK][(j*3+k)%4],CLOTH)
			if grade>1:box(v.x,v.y+.08,v.z+.142,.163,.036,.011,MARBLE,CLOTH)

func _chronos():
	match stage:
		0:
			_obelisk(Vector3.ZERO,1.77,.287,SLATE)
			var p:=U*1.99+Z*.22
			_clockface(p,.617,BRONZE,true)
			rod(p,p+Vector3(-.212,.419,.018),.029,BRASS,METAL)
			rod(p,p+Vector3(.175,-.318,.028),.044,BRASS,METAL)
			_bell(Vector3(-.251,.049,.32),.451)
		1:
			_stacks(Vector3(.0,.044,.0),5,5)
			for s:float in S:_candle(Vector3(.439*s,2.508,0),.217)
		2:
			for s:float in S:
				_obelisk(X*.493*s,2.622,.158,SLATE)
				rod(X*.493*s+U*2.571,U*2.836,.074,BRASS,METAL,sides)
			for j in 3:
				var p:=Vector3(0,2.657,(j-1)*.315)
				var bob:=Vector3(.212*(j-1),.65+.396*j,p.z)
				rod(p,bob,.037,BRASS,METAL,7)
				stone(bob,Vector3(.178,.185,.109),COPPER,METAL,sides)
				jewel(bob.x,bob.y,bob.z+.092,.068,HOROLOGY)
			box(0,2.7,0,.292,.133,.885,MARBLE,TILE)
		3:
			for s:float in S:
				for t:float in S:_obelisk(Vector3(s*.358,0,t*.364),2.34,.132,SLATE)
			for y in [.07,2.359]:band(0,0,y,.646,.136,OLD_GOLD,METAL,sides*2)
			stem([U*.197,U*.51,U*1.28,U*2.083,U*2.364],[.412,.364,.061,.35,.406],HOROLOGY,GLASS,sides*2)
			rod(U*.389,U*2.12,.021,PLASTER,CLOTH)
		4:
			_obelisk(Vector3.ZERO,1.291,.333,SLATE)
			_clockface(U*1.88,.649,BRASS)
			_clockface(U*1.88+Z*.179,.425,HOROLOGY)
			_chain(Vector3(-.46,.163,.051),1.279,6)
			_chain(Vector3(.46,.163,.051),1.279,6)

func _visor(p:Vector3,size:float,c:Color):
	var old:=start(p,0.,size)
	stem([Vector3.ZERO,U*.278,U*.598,U*.866,U*.933],[.356,.424,.405,.264,.054],c,METAL,sides*2)
	for s:float in S:
		var q:=Vector3(.187*s,.416,.388)
		rod(q-X*.121,q+X*.121,.047,SOOT,CLOTH,4)
	box(0,.293,.438,.073,.543,.073,COPPER,METAL)
	band(0,0,.506,.429,.088,OLD_GOLD,METAL,sides*2)
	frame=old

func _gaol():
	match stage:
		0:
			_obelisk(Vector3.ZERO,1.374,.293,BASALT)
			_visor(U*1.373,1.117,BARS)
			for s:float in S:
				var p:=X*s*.491
				rod(p,p+U*2.299,.054,DARKWOOD,WOOD,6)
				_prism(p+U*2.29,p+U*2.816,.106,SILVER)
		1:
			for j in 9:
				var p:=polar(0,.081,0,.491,j*.698)
				rod(p,p+U*1.781,.036,BARS,METAL,6)
				rod(p+U*1.781,U*2.198,.031,IRON,METAL,6)
			for y in [.034,.261,1.554,1.811]:band(0,0,y,.548,.067,BARS,METAL,sides)
			_chain(U*2.199,.657,4)
			_prism(U*.523,U*1.269,.243,GLACIER)
		4:
			for i in 4:
				frame=frame.rotated_local(U,PI*.5)
				var p:=Vector3(.292,0,.297)
				_obelisk(p,1.224,.135,BASALT)
				_visor(p+U*1.228,.521,BARS)
				ashlar(p+U*.797+Z*.222,Vector3(.258,.394,.056),.055,IRON,METAL)
				jewel(p.x,.777,p.z+.267,.097,BRASS)
			_prism(U*1.071,U*2.448,.247,GLACIER)

func _feline(p:Vector3,size:float):
	var old:=start(p,0.,size)
	stone(U*.561,Vector3(.312,.711,.347),FUR,TILE,sides,.047)
	stone(U*1.298+Z*.088,Vector3(.391,.341,.334),FUR,TILE,sides,.013)
	for s:float in S:
		var q:=Vector3(.217*s,1.423,.091)
		rod(q,q+X*.141*s+U*.412,.154,FUR,TILE,5,.014)
		jewel(.162*s,1.336,.397,.066,JADE,GLASS)
		stone(Vector3(.176*s,.129,.336),Vector3(.111,.143,.183),PLASTER,TILE,6)
		jewel(.085*s,1.216,.397,.094,PLASTER,TILE)
	band(0,0,1.012,.298,.097,GLAZE,METAL,sides)
	stem([X*.244,X*.414+U*.129,X*.47+U*.597,X*.542+U*.767],[.086,.072,.063,.031],FUR,TILE,sides)
	frame=old

func _cats():
	match stage:
		0:
			_obelisk(Vector3.ZERO,1.112,.412,FUR)
			for i in 3:
				var p:=Vector3(.218*(i-1),1.069,0)
				stem([p,p+U*.526,p+X*.081+U*1.114,p+X*.248+U*1.354],[.091,.108,.068,.002],MARBLE,TILE,sides)
		1:
			ashlar(U*.207,Vector3(.519,.204,.518),.036,GLAZE,TILE)
			_feline(U*.434,1.167)
		4:
			for i in 7:
				var a:=i*.898
				var p:=polar(0,.024,0,.46,a)
				rod(p,p+U*(.91+.317*cos(a*3)),.069,GLAZE,TILE,sides,.013)
			_obelisk(Vector3.ZERO,1.175,.334,FUR)
			_feline(U*1.171,.837)
			for j in 3:
				ring(0,0,2.816+j*.184,.701-.195*j,3.031+j*.184,.421-.195*j,GLAZE,TILE,sides*2)
			for s:float in S:rod(X*s*.498+U*.071,X*s*.498+U*2.831,.042,OLD_GOLD,METAL,6)

func _branch(p:Vector3,sign_in:float,c:Color):
	var v:=p+U*.413+X*sign_in*.324
	var tip:=v+Vector3(.22*sign_in,.341,.061)
	stem([p,v,tip,tip+U*.24-X*.073*sign_in],[.108,.091,.041,.017],c,TILE,sides,.132)
	rod(v,v+Vector3(.061*sign_in,.503,-.237),.036,JADE,TILE,6,.011)
	for j in 4:
		var d:=Vector3(sign_in*.177,.091+.034*j,.136*cos(2*j))
		_leaf(v.lerp(tip,j*.25),d,.094,MOSS)

func _quarry():
	if stage==0:
		for s:float in S:
			var p:=X*.166*s
			_prism(p,p+X*s*.243+U*(2.381+.376*s),.241,AGATE)
			for i in 4:
				var v:=p+Z*.198+U*(.217+i*.367)
				rod(v,v+X*s*.182+U*.221,.043,JADE,GLASS,5,.012)
			_branch(p+U*(1.295+.344*s),s,AGATE)
	else:
		stem([Vector3.ZERO,U*.381,U*.741+X*.16,U*1.798,U*2.661],[.397,.279,.191,.158,.021],AGATE,TILE,sides,.167)
		for i in 7:
			frame=frame.rotated_local(U,2.44)
			_branch(U*(1.083+.208*i),1.,AGATE)
			rod(U*.371,polar(0,.036,0,.529,.0),.127,MOSS,TILE,sides,.003)

func _votive():
	match region:
		18:_chancel()
		19:_burial()
		20:_chronos()
		27:_gaol()
		28:_cats()
		29:_quarry()

# The organ has a sliding stop in front of a gilded recess. Its face
# hides the glass until the lever lifts (lowers in the candle gallery).
# Keep the key and the pipes inside the gap of the existing columns.
func _organ():
	var depth:=.16
	var y:=1.526
	box(0,y,.035,1.53,2.72,.085,NIGHT,WOOD)
	for sign_x:float in S:
		var x:=sign_x*.706
		box(x,y,.235,.091,1.92,.184,BRONZE,METAL)
		box(x,y,.333,.044,1.877,.028,BRASS,METAL)
		for end_y in [.55,2.51]:
			box(x,end_y,.247,.207,.106,.218,OLD_GOLD,METAL)
			jewel(x,end_y,.363,.057,MARBLE,GLASS)
	for i in range(-3,4):
		var x:=i*.199
		var length:=1.013-.174*absi(i)
		var tip:=Vector3(x,2.461+length,depth)
		var foot:=Vector3(x,2.373,depth)
		stem([foot,foot+U*.137,tip-U*.074,tip,tip-U*.031],
			[.039,.073,.071,.091,.059],BRASS,METAL,sides)
		ring(x,depth,tip.y-.031,.059,tip.y-.031,0.,SOOT,CLOTH,sides)
		box(x,2.628,depth+.073,.083,.061,.016,SOOT,CLOTH)
		if grade>1:box(x,2.677,depth+.074,.089,.026,.021,MARBLE,METAL)
	box(0,2.391,.192,1.295,.089,.241,OLD_GOLD,METAL)
	for sign_x:float in S:
		var point:=Vector3(.235*sign_x,y,.171)
		for sign_y:float in S:
			var tip:=Vector3(0,y+.172*sign_y,.171)
			rod(point,tip,.03,BRASS,METAL,5)
			var glass:=Vector3(0,y,.258)
			if sign_x==sign_y:face([point,tip,glass],TURQUOISE,GLASS)
			else:face([tip,point,glass],TURQUOISE,GLASS)
	jewel(0,y,.25,.082,JADE,LIGHT)

func _stop():
	var p:=Vector3(0,1.526,.398)
	box(0,p.y,.397,1.262,.454,.112,DARKWOOD,WOOD)
	for sign_x:float in S:
		box(sign_x*.67,p.y,.392,.179,.31,.115,BRONZE,METAL)
		jewel(sign_x*.684,p.y,.452,.062,BRASS)
	for sign_y:float in S:
		box(0,p.y+sign_y*.211,.461,1.32,.051,.054,OLD_GOLD,METAL)
	match stage:
		0:
			# Repaired half arch, with a missing voussoir.
			var centre:=p+Z*.105
			for i in 8:
				if i==2:continue
				var angle:=i*PI/8.
				var a:=Vector3(cos(angle),sin(angle),0.)
				var b:=a.rotated(Z,.365)
				face([centre+a*.358,centre+a*.554,centre+b*.554,centre+b*.358],MARBLE,TILE)
			rod(p+Vector3(-.529,.015,.081),p+Vector3(.529,.015,.081),.037,BRASS,METAL,6)
		1:
			for j in 4:_candle(p+Vector3((j-1.5)*.27,.229,0),.22+.082*j)
			for i in 3:jewel(.293*(i-1),p.y,.469,.119,COPPER)
		2:
			box(0,p.y+.221,.558,.548,.064,.37,OLD_GOLD,METAL)
			_basket(p+U*.249+Z*.181,.65,BRONZE,false)
			for sign_x:float in S:
				rod(p+Vector3(.482*sign_x,0,.089),p+Z*.089,.079,COPPER,METAL,sides,.037)
			jewel(0,p.y,.513,.156,BRASS)
		4:
			# The two tablets echo the two independent chest seals.
			for sign_x:float in S:
				var x:=.277*sign_x
				ashlar(Vector3(x,p.y,.515),Vector3(.201,.349,.071),.026,MARBLE,TILE)
				for i in 3:box(x,p.y-.084*i,.593,.228-.039*i,.032,.014,SOOT,CLOTH)
				jewel(x,p.y+.19,.589,.093,OLD_GOLD)

func _mural():
	if region==18:_organ()
	for s:float in S:
		var p:=X*1.051*s
		match region:
			18:
				_column(p,2.485,MARBLE)
				for i in 4:_candle(p+U*(.372+.548*i)+X*.198*s+Z*.101,.323)
				rod(p+U*2.493,U*3.11,.175,MARBLE,TILE,sides)
			19:
				_tine(p*.761,s,2.736)
				_chain(p+U*.4+Z*.139,1.843,7)
				_funerary_urn(p,.817,SMOKE)
			20:
				if stage==1:_stacks(p-Z*.059,3,6)
				else:
					_obelisk(p,2.881,.199,SLATE)
					_clockface(p+U*2.016+Z*.139,.297,OLD_GOLD)
					_chain(p+U*.139+Z*.164,1.614,6)
			27:
				for j in 3:
					var v:=p+X*.151*j*s
					rod(v,v+U*2.642,.053,BARS,METAL,sides)
					_prism(v+U*2.642,v+U*(2.948+.059*j),.093,SILVER)
			28:
				_column(p,2.225,FUR)
				_feline(p+U*2.339,.556)
			29:
				_obelisk(p,1.548,.226,AGATE)
				for i in 3:_branch(p+U*(1.294+i*.43),s,AGATE)
	if region in [20,27,28]:
		ashlar(U*2.847,Vector3(1.472,.091,.126),.067,pigment,METAL)
		for j in 5:jewel(.519*(j-2),2.836,.151,.059,BRASS)

func _cornice():
	for s:float in S:
		var v:=X*1.052*s
		match region:
			18:
				for j in 4:
					var p:=v-X*s*.23*j
					_obelisk(p,1.751-.222*j,.131,MARBLE)
					_candle(p+U*(1.752-.222*j),.327)
			19:
				_funerary_urn(v,1.43,SMOKE)
				_tine(v*.693,s,2.33)
			20:
				if stage==1:_stacks(v,3,5)
				else:_clockface(v*.764+U*1.484,.559,OLD_GOLD,stage==0)
			27:
				_obelisk(v,2.293,.352,BASALT)
				_visor(v+U*2.291,.831,BARS)
			28:
				_column(v,2.269,FUR)
				for j in 4:
					var p:=v-X*s*.291*j+U*(2.394+.146*j)
					ashlar(p,Vector3(.198,.084,.234),.024,GLAZE,TILE)
			29:
				_obelisk(v,1.313,.289,AGATE)
				for j in 3:_branch(v+U*(.987+.522*j),-s,AGATE)

func _spoor(plan):
	frame=Transform3D(Basis.IDENTITY,_xyz(plan.result.start,.033))
	for s:float in S:
		for i in 7:
			var v:=Vector3(1.512*s,.002*i,.537-.522*i)
			match region:
				18:
					face([v,v+X*.108+Z*.143,v+Z*.354,v-X*.108+Z*.143],OLD_GOLD,METAL)
				19:rod(v,v+Vector3(s*.224,.011,.238),.046,MARROW,CLOTH,5,.014)
				20:
					var a:=s*(.671+.279*i)
					var r:=1.392+(i%2)*.137
					rod(polar(0,.028,0,r,a),polar(0,.032,0,r+.378,a),.029,BRASS,METAL)
				27:
					ashlar(v,Vector3(.183,.029,.087),.017,BARS,METAL)
					jewel(v.x,.038,v.z,.043,SILVER)
				28:
					var p:=v+X*sin(i*2.52)*.134
					band(p.x,p.z,p.y,.113,.011,FUR,CLOTH,sides)
					for k in 3:band(p.x+.105*(k-1),p.z-.129-.048*(k%2),p.y,.046,.011,FUR,CLOTH,6)
				29:_leaf(v,Vector3(s*.173,.011,.311),.127,JADE)

func _rubble_at(chip:Vector3,h:float,c:Color,i:int):
	match region:
		18,20,27:ashlar(chip,Vector3(.082,.041,h*.338),.011,c,TILE)
		19:rod(chip,chip+Vector3(.065,h,.087),.047,c,CLOTH,5,.014)
		28:face([chip,chip+X*.157,chip+Z*h*.733],c,TILE)
		29:_leaf(chip,Vector3(.066*cos(i),h,.147),.048,c)

func moving()->ArrayMesh:
	_clear_surface()
	travel=U*(.621 if stage%2==0 else -.526)
	var p:=Vector3(0,1.526,.316)
	match region:
		18:_stop()
		19:
			if stage==0:_funerary_urn(p-U*.472,1.216,SMOKE)
			elif stage==1:
				for j in 3:_chain(p+X*.292*(j-1)-U*.521,1.341-j*.106,6)
			elif stage==2:
				for s:float in S:_tine(p-U*.466,s,1.365)
			else:
				for s:float in S:rod(p,p+X*.726*s+U*.558,.093,BARK,WOOD,sides)
				_candle(p,.459)
		20:
			if stage==0:_clockface(p,.668,OLD_GOLD,true)
			elif stage==1:_stacks(p-U*.499,5,2)
			elif stage==2:
				travel=X*.531
				rod(p-U*.646,p+U*1.231,.041,BRASS,METAL,sides)
				stone(p-U*.528,Vector3(.238,.267,.152),COPPER,METAL,sides)
			elif stage==3:
				for s:float in S:rod(p,p+U*.619*s,.058,GLACIER,GLASS,sides,.314)
			else:_clockface(p,.726,HOROLOGY)
		27:
			if stage==0:_visor(p-U*.186,.817,SILVER)
			elif stage==1:
				for j in 6:
					var x:=X*(j-2.5)*.225
					rod(p+x-U*.633,p+x+U*1.135,.049,BARS,METAL,6)
			else:
				ashlar(p,Vector3(.426,.576,.063),.059,BARS,METAL)
				jewel(0,p.y,.414,.129,BRASS)
		28:
			if stage==0:
				for i in 3:
					var v:=p+X*(i-1)*.223
					_prism(v,v+Vector3(.134,.761,.041),.099,FUR)
			elif stage==1:_feline(p-U*.529,.734)
			else:
				for i in 7:
					var a:=TAU*i/7.
					_prism(p,p+Vector3(sin(a),cos(a),.062)*.623,.102,GLAZE)
		29:
			if stage==0:_prism(p-U*.732,p+U*.742,.194,JADE)
			else:
				for s:float in S:_branch(p-U*.261,s,MOSS)
	return finish()
