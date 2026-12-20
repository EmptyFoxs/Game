extends "res://districts/crests.gd"

# Streets in a province use the same roof construction on a stable, shop
# or inn. The doors stay centred on the original interaction positions.
func _roof(a:float,b:float,y:float,h:float):
	if a<1.292:
		super._roof(a,b,y,h)
		return
	match school:
		"stave","lodge","pier":_gable(a,b,y,h)
		"pagoda","garden":_pagoda(a,b,y,h)
		"grove":_leaves(a,b,y,h)
		"camp","caravan":_canopy(a,b,y,h)
		"bone","infernal","spire","chapel":_lancets(a,b,y,h)
		"terrace","forum","court":_pediment(a,b,y,h)
		"foundry","gaol":_parapet(a,b,y)
		"prism":_glass(a,b,y,h)
		_:super._roof(a,b,y,h)

func _gable(a:float,b:float,y:float,h:float):
	var deep:=school=="stave"
	var high:=h*(1.46 if deep else .955)
	var c:=SNOW if deep else roof
	for s in S:
		var eave:float=s*a
		var apex:=Vector3(0,y+high,b)
		var lower:=Vector3(eave,y,b)
		var ridge:=Vector3.FORWARD*(2.*b)
		_inlay([lower,apex,apex+ridge,lower+ridge],c,STONE if deep else TILE)
		rod(lower,lower+ridge,.114,BEAM)
		for edge in S:
			var z:float=b*edge
			var from:=Vector3(eave,y,z)
			var to:=Vector3(0,y+high,z)
			var base:=Vector3(0,y,z)
			face([base,from,to] if s==edge else [base,to,from],OAK,WOOD)
			rod(from+Vector3.BACK*.041*edge,to+Vector3.BACK*.041*edge,.113,BEAM)
			var p:=from.lerp(to,.46)
			rod(Vector3(p.x,y,z),p,.061,BEAM)
			if deep:
				var tip:=to+Vector3(-.413*s,.546,.082*edge)
				rod(to,tip,.126,BRONZE,METAL,5,.052)
				jewel(tip.x,tip.y,tip.z,.118,BRASS)
				for j in 9:
					p=from.lerp(to,.068+j*.104)
					rod(p,p-Vector3.UP*rng.randf_range(.17,.519),.065,Color("98d1ec"),GLASS,4,.008)
		for i in 7:
			var q:Vector3=lower+ridge*(i+.33)/7.
			rod(q,q-Vector3.UP*(.17+.218*float(i%2)),.057,c,STONE,5,.018)
	rod(Vector3(0,y+high,-b-.093),Vector3(0,y+high,b+.093),.136,BRONZE,METAL)
	if high>1.:
		_portal(0,y+.142,b+.064,minf(.434,a*.21),high*.544)
		if school=="pier":_wheel(Vector3(0,y+.51,-b-.066),.364)

func _pagoda(a:float,b:float,y:float,h:float):
	# A curved sweep between a raised corner and the centre of each eave.
	var rise:=.621 if school=="pagoda" else .346
	var panels:=8
	for side in 4:
		var old:=start(Vector3.ZERO,PI*.5*side)
		var w:=a if side%2==0 else b
		var z:=b if side%2==0 else a
		for j in panels:
			var u:=(j*2.-panels)/panels
			var v:=u+2./panels
			var p:=Vector3(u*w,y+rise*u*u*u*u,z)
			var q:=Vector3(v*w,y+rise*v*v*v*v,z)
			var up:=Vector3(u*w*.56,y+h*.287,z*.56)
			var uq:=Vector3(v*w*.56,y+h*.287,z*.56)
			var tip:=Vector3(u*w*.183,y+h,z*.183)
			var end:=Vector3(v*w*.183,y+h,z*.183)
			face([p,q,uq,up],roof,TILE)
			face([up,uq,end,tip],roof.lightened(.087),TILE)
			rod(p,q,.072,BRONZE,METAL)
			if j%2==0:
				rod(p,up,.047,BRASS,METAL)
				rod(up,tip,.047,BRASS,METAL)
		var corner:=Vector3(w,y+rise,z)
		var drop:=corner-Vector3.UP*(.68+rise)
		rod(corner,drop,.019,BRONZE,METAL)
		jewel(drop.x,drop.y,drop.z,.158,ROSE if school=="pagoda" else aura,GLASS)
		frame=old
	box(0,y+h,0,.4*a,.173,.4*b,BRONZE,METAL)
	ring(0,0,y+h,.179,y+h+.577,.017,BRASS,METAL,6)
	# Fascia closes off the space below the curved overhang.
	box(0,y+.047,0,a*1.684,.18,b*1.684,wall)
	box(0,y+.154,0,a*1.726,.079,b*1.726,BRASS,METAL)

func _leaves(a:float,b:float,y:float,h:float):
	var r:=maxf(a,b)*1.023
	band(0,0,y-.024,r*.962,.216,BEAM,WOOD,12)
	for i in 12:
		var angle:=i*TAU/12.
		var old:=start(Vector3.ZERO,angle)
		var top:=Vector3(0,y+h,0)
		var mid:=Vector3(0,y+h*.769,r*.542)
		var tip:=Vector3(0,y-.267,r*(1. if i%2==0 else 1.142))
		var c:=vary(roof,.855,1.321)
		for s in S:
			var rib:=Vector3(.34*s*r,y+h*.483,r*.774)
			_inlay([top,rib,mid],c,STONE)
			_inlay([mid,rib,tip],c.lightened(.129),STONE)
		rod(mid,tip,.037,BRASS,METAL)
		if i%2==0:
			_spray(tip,angle,PINE)
			jewel(tip.x,tip.y-.133,tip.z,.093,aura,GLASS)
		frame=old
	jewel(0,y+h+.06,0,.238,aura,GLASS)

func _canopy(a:float,b:float,y:float,h:float):
	var w:=maxf(a,b)
	var c:=cloth if school=="caravan" else Color("b48e61")
	for i in 16:
		var p:=polar(0,y,0,w,i*TAU/16.)
		var q:=polar(0,y,0,w,(i+1)*TAU/16.)
		var top:=Vector3(0,y+h,0)
		var mid:=p.lerp(top,.432)-Vector3.UP*.172
		var edge:=q.lerp(top,.432)-Vector3.UP*.172
		var tint:=c if i%2 else IVORY
		face([p,q,edge,mid],tint,CLOTH)
		face([mid,edge,top],tint,CLOTH)
		face([p,q,(p+q)*.5-Vector3.UP*.309],tint,CLOTH)
		if i%2==0:
			rod(p,mid,.036,BEAM)
			rod(mid,top,.036,BEAM)
	band(0,0,y+h-.092,.272,.211,BRONZE,METAL,8)
	rod(Vector3(0,y+h,0),Vector3(0,y+h+.741,0),.044,BRASS,METAL)
	flag(.337,y+h+.719,0,.583,.436,cloth)

func _lancets(a:float,b:float,y:float,h:float):
	var height:=h*(1.662 if school=="spire" else 1.331)
	for side in 4:
		var old:=start(Vector3.ZERO,PI*.5*side)
		var w:=a if side%2==0 else b
		var z:=b if side%2==0 else a
		for s in S:
			var p:=Vector3(s*w,y,z)
			var crest:=Vector3(0,y+height,0)
			var fold:=Vector3(0,y+height*.527,z)
			var base:=Vector3(0,y,z)
			face([p,base,fold] if s<0. else [p,fold,base],wall,STONE)
			_inlay([p,fold,crest],roof,TILE)
			rod(p,fold,.073,BRONZE,METAL)
			rod(p,crest,.05,IRON,METAL)
			var tip:=p+Vector3(s*.163,height*.559,.089)
			rod(p,tip,.144,IVORY if school=="bone" else IRON,METAL,5,.013)
		if height>1.063:_portal(0,y+.145,z+.053,.287,height*.32)
		frame=old
	ring(0,0,y+height-.16,.236,y+height+.855,.011,BRONZE,METAL,6)
	jewel(0,y+height+.448,0,.136,aura,GLASS)

func _pediment(a:float,b:float,y:float,h:float):
	if school=="terrace":
		for j in 4:
			var t:=1.-j*.178
			var k:=y+j*h*.23
			box(0,k+h*.101,0,a*t*2.,h*.218,b*t*2.,wall)
			box(0,k+h*.219,0,a*t*2.+.057,.069,b*t*2.+.057,BRONZE,METAL)
		band(0,0,y+h,.403,.27,roof,STONE,8)
		jewel(0,y+h+.411,0,.171,aura,GLASS)
		return
	for s in S:
		var z:float=s*b
		var q:=Vector3(0,y+h*.801,z)
		face([Vector3(-a*s,y,z),Vector3(a*s,y,z),q],wall,STONE)
		_inlay([Vector3(s*a,y,b),Vector3(s*a,y,-b),Vector3(0,y+h*.801,-b),Vector3(0,y+h*.801,b)],roof,TILE)
		for i in S:rod(Vector3(a*i,y,z),q,.098,IVORY,STONE)
		_medal(Vector3(0,y+h*.306,z+.037*s),h*.188,BRASS,METAL)
	_frieze(0,y,0,2.*a,2.*b)

func _parapet(a:float,b:float,y:float):
	box(0,y+.094,0,a*2.,.249,b*2.,SOOT)
	for s in S:
		box(0,y+.316,b*s,a*2.,.382,.19,IRON,METAL)
		box(a*s,y+.316,0,.194,.382,b*2.,IRON,METAL)
		for j in 6:
			var u:=(j-2.5)*.367
			box(a*u,y+.677,b*s,.193*a,.427,.212,wall)
			box(a*s,y+.677,b*u,.21,.427,.206*b,wall)
	if school=="foundry":
		for j in 2:
			var x:=(j-.5)*a*.84
			var top:=y+1.166+j*.826
			ring(x,0,y+.156,.428,top,.243,wall,STONE,8)
			band(x,0,top,.303,.151,BRONZE,METAL,8)
			band(x,0,top+.151,.232,.014,FIRE,GLASS,8)

func _glass(a:float,b:float,y:float,h:float):
	var r:=maxf(a,b)
	for i in 10:
		var p:=polar(0,y,0,r,i*TAU/10.)
		var q:=polar(0,y,0,r,(i+1)*TAU/10.)
		var top:=Vector3(0,y+h*1.44,0)
		var mid:=p.lerp(top,.48)+Vector3.UP*.291
		var edge:=q.lerp(top,.48)+Vector3.UP*.291
		face([p,q,edge,mid],vary(roof),TILE)
		face([mid,edge,top],aura.darkened(.46),GLASS)
		rod(mid,edge,.065,BRASS,METAL)
		rod(p,top,.061,IRON,METAL)
	jewel(0,y+h*1.44,0,.169,light,LIGHT)

func _lodge(inn:bool):
	if school in ["camp","caravan","grove","prism"]:
		_rotunda(inn)
	else:
		super._lodge(inn)
		_frontage(inn)

func _rotunda(inn:bool):
	var r:=1.949 if inn else 1.729
	var h:=4.216 if inn else 2.898
	var m:=WOOD if school in ["grove","camp"] else STONE
	var c:=OAK if school=="grove" else wall
	band(0,0,0,r+.158,.258,STONE_GREY,STONE,12)
	band(0,0,.257,r,h-.257,c,m,12)
	band(0,0,h-.136,r+.113,.164,BRONZE,METAL,12)
	for i in 8:
		var angle:=(i+.5)*TAU/8.
		var p:=polar(0,.154,0,r,angle)
		rod(p,p+Vector3.UP*(h-.189),.108,BEAM)
		if i%2==0:
			var old:=start(polar(0,.858,0,r+.021,(i+1)*TAU/8.),(i+1)*TAU/8.)
			_portal(0,0,0,.288,1.477)
			frame=old
		if school=="grove":
			rod(p+Vector3.UP*1.912,p+Vector3(p.x*.22,.016,p.z*.22),.216,BEAM,WOOD,6,.053)
	_portal(0,.19,r+.039,.617,2.389,true)
	if inn:
		band(0,0,2.655,r+.16,.125,BRONZE,METAL,12)
		flag(0,4.109,r+.123,1.037,1.431,cloth)
		barrel(r-.631,r-.267,.01,.891)
	for s in S:lantern(s*.976,r+.059,0.,.816)
	_roof(r+.392,r+.392,h,1.351 if inn else .997)

func _frontage(inn:bool):
	var d:=2.05 if inn else 1.77
	var h:=4.86 if inn else 2.81
	for s in S:
		var x:float=1.749*s
		if school in ["spire","bone","chapel","infernal","gaol"]:
			rod(Vector3(x,.08,d+.201),Vector3(x,h,d+.153),.185,STONE_GREY,STONE,7,.116)
			rod(Vector3(x,h,d+.136),Vector3(x+.181*s,h+1.063,d+.231),.139,IVORY if school=="bone" else SOOT,STONE,6,.016)
			if school=="gaol":
				for j in 4:box(x*.698+(j-1.5)*.139,1.532,d+.136,.049,1.281,.097,IRON,METAL)
		elif school in ["forum","court","terrace"]:
			band(x,d+.163,.186,.142,h-.23,IVORY,STONE,8)
			for y in [.18,h-.297]:band(x,d+.163,y,.224,.252,BRASS,METAL,8)
		elif school in ["stave","lodge","pier","foundry"]:
			rod(Vector3(x,.233,d+.126),Vector3(x*.441,2.546,d+.118),.091,BEAM)
			box(x,h*.5,d+.137,.179,h,.22,OAK,WOOD)
			for j in 3:box(x,.391+j*.769,d+.253,.257,.117,.052,IRON,METAL)
		elif school in ["pagoda","garden"]:
			var top:=Vector3(x,h*.8,d+.337)
			rod(top,top+Vector3.UP*(h*.2),.034,BEAM)
			jewel(top.x,top.y,top.z,.183,light,GLASS)

func _spire(r:float,h:float,battlement:=false):
	if school in ["spire","bone","gaol","infernal","chapel","terrace"]:
		super._spire(r,h,battlement)
		return
	var wood:=school in ["stave","lodge","pier","camp"]
	var m:=WOOD if wood else STONE
	var c:=OAK if wood else wall
	var sides:=8 if school in ["prism","pagoda","foundry"] else 12
	ring(0,0,.026,r,h,r*.927,c,m,sides)
	band(0,0,0,r+.107,.392,STONE_GREY,STONE,sides)
	band(0,0,.392,r+.129,.116,BRONZE,METAL,sides)
	for j in 8:
		var a:=TAU*(j+.5)/8
		var p:=polar(0,.381,0,r-.036,a)
		if school=="grove":
			rod(p,p+Vector3.UP*h*.774,.134,BEAM)
			var q:=polar(0,h+.191,0,r*1.231,a+.476)
			rod(p+Vector3.UP*h*.493,q,.104,BEAM,WOOD,5,.052)
		elif school in ["foundry","stave","pier","pagoda","lodge"]:
			rod(p,p+Vector3.UP*(h-.416),.09,BEAM)
		elif school=="prism":
			rod(p,p+Vector3.UP*(h-.693),.061,aura,GLASS)
		if j%2==0:
			var old:=start(polar(0,h-2.161,0,r,a),a)
			_portal(0,0,.015,.261,1.31)
			frame=old
	band(0,0,h-.426,r+.217,.236,c,m,sides)
	band(0,0,h-.191,r+.303,.171,BRASS,METAL,sides)
	match school:
		"court","forum":
			for j in 6:
				var p:=j*PI/12.
				var q:=(j+1)*PI/12.
				ring(0,0,h+sin(p)*r,cos(p)*(r+.213),h+sin(q)*r,cos(q)*(r+.213),roof,TILE,12)
			jewel(0,h+r+.188,0,.178,light,GLASS)
		"stave","pagoda","garden":
			_roof(r+.362,r+.362,h,1.028)
			band(0,0,h+.611,r*.711,1.101,c,m,8)
			_roof(r+.131,r+.131,h+1.714,1.012)
		"foundry":
			ring(0,0,h,r+.114,h+.655,r*.67,IRON,METAL,8)
			band(0,0,h+.657,r*.669,1.183,wall,STONE,8)
			band(0,0,h+1.84,r*.813,.146,BRASS,METAL,8)
			band(0,0,h+1.986,r*.596,.028,FIRE,GLASS,8)
		_:_roof(r+.437,r+.437,h,1.859)

func _temple():
	if school in ["garden","court","forum","chapel"]:
		super._temple()
		return
	for j in 3:band(0,0,.133*j,2.371-.106*j,.137,BRASS if j==2 else wall,STONE,12)
	var wood:=school in ["lodge","stave","grove","pier"]
	var hewn:=school in ["camp","caravan","pagoda"]
	var tall:=school in ["infernal","spire","bone","gaol"]
	var h:=4.325 if tall else 3.481
	band(0,0,.402,1.828,h-.4,OAK if wood else wall,WOOD if wood else STONE,12)
	for i in 10:
		var a:=TAU*(i+.5)/10
		var p:=polar(0,.403,0,1.943,a)
		if wood:
			rod(p,p+Vector3.UP*(h-.4),.178,BEAM)
			if school=="grove":
				_spray(p+Vector3.UP*h*.825,a,PINE)
				jewel(p.x,h*.923,p.z,.191,aura,GLASS)
		elif tall:
			var q:=p+Vector3.UP*(h-.329)
			rod(p,q,.212,SOOT,STONE,7,.116)
			rod(q,q+Vector3.UP*.982,.114,BRASS,METAL,5,.012)
		else:
			band(p.x,p.z,.39,.166,h-.399,BRONZE if hewn else IVORY,STONE,7)
			band(p.x,p.z,h*.845,.237,.186,BRASS,METAL,7)
		if i%2==1 and i!=9:
			var old:=start(polar(0,.826,0,1.864,(i+1)*TAU/10.),(i+1)*TAU/10.)
			_portal(0,.041,.092,.331,1.664)
			frame=old
	band(0,0,h-.147,2.252,.183,BRONZE,METAL,12)
	_roof(2.613,2.613,h,1.722)
	if tall:
		for i in 6:
			var p:=polar(0,h-.074,0,1.272,i*TAU/6.)
			rod(p,p+Vector3.UP*2.561,.404,roof,TILE,6,.007)
	elif school=="pagoda":
		band(0,0,h+1.181,.836,1.113,wall,STONE,8)
		_pagoda(1.663,1.663,h+2.291,1.21)

func _vault(cave:bool):
	super._vault(cave)
	if not cave:return
	match school:
		"grove","garden","lodge":
			for s in S:
				var p:=Vector3(s*2.258,0,1.338)
				var q:=Vector3(s*1.712,2.843,1.387)
				rod(p,q,.227,BEAM,WOOD,6,.128)
				rod(q,Vector3(0,3.126,1.178),.184,BEAM,WOOD,6,.103)
				for i in 4:_spray(q-Vector3.UP*.511*i,i*.611,PINE)
		"prism","stave","infernal":
			for i in 8:
				var p:=polar(0,.043,0,1.866,(i+.5)*TAU/8.)
				rod(p,p+Vector3(p.x*.282,1.353+i*.317,-.141),.234,aura,GLASS,5,.009)
		"foundry","gaol":
			for s in S:
				rod(Vector3(s*1.473,0,1.547),Vector3(s*1.296,3.517,1.446),.164,BEAM)
			box(0,3.339,1.434,3.481,.347,.337,OAK,WOOD)
			_wheel(Vector3(0,3.386,1.649),.559)
		"bone":_chain(Vector3(-2.141,.441,1.658),Vector3(-1.609,3.072,1.671),8)

func _fence():
	if school not in ["pagoda","garden","grove","spire","stave","infernal"]:
		super._fence()
		return
	if school=="grove":
		for i in 8:
			var x:=(i-3.5)*1.25
			band(x,0,-.038,.251,1.512,BEAM,WOOD,7)
			for s in S:
				var p:=Vector3(x,.23,.053)
				rod(p,p+Vector3(1.235*s,1.256,0),.067,OAK)
			jewel(x,1.731,.036,.189,PINE,CLOTH)
		return
	box(0,.464,0,10,.994,.461,wall)
	box(0,.993,0,10,.138,.526,BRONZE,METAL)
	if school in ["pagoda","garden"]:
		for i in 2:
			var x:=(i-.5)*5.
			box(x,1.529,0,4.987,1.046,.317,wall)
			for j in 6:
				box(x+(j-2.5)*.833,1.521,.178,.194,1.147,.117,BEAM,WOOD)
			var old:=start(Vector3(x,0,0))
			_pagoda(2.481,.697,2.01,.389)
			frame=old
	else:
		for i in 20:
			var x:=(i-9.5)*.5
			var h:=1.798+.428*(i%3)
			rod(Vector3(x,1.069,0),Vector3(x,h,0),.097,IRON,METAL)
			rod(Vector3(x,h,0),Vector3(x,h+.352,0),.141,SNOW if school=="stave" else BRONZE,METAL,5,.007)
		box(0,1.713,0,10,.088,.169,BRONZE,METAL)

# The streamed district has just the plaza mesh at hamlets. Reconcile its
# scale and bearing with the three fixed sockets used by wild/places.gd.
var roadside:=true
func _square():
	super._square()
	if roadside and province in [1,2,4,6,7,8,12,13,15,17,19,20]:
		var plan:Array=preload("res://districts/plans.gd").PLANS[province]
		var old:=start(Vector3.ZERO,-plan[2],1./.831)
		_road_posts()
		frame=old
