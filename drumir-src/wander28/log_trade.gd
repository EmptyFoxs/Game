extends "res://wander28/log_house_form.gd"

# The same battens stay with the house after the fire. New tools hang on the
# old hooks. Everything sits on existing fixtures or in the wall clearance.
const SEA=Color("134f79")
const JADE=Color("189a9b")
const RUST=Color("ac4530")
const EMBER=5

func trade(ending:int,detailed:bool)->ArrayMesh:
	fine=detailed
	rng.seed=110728
	var old:=start(Vector3(-3.46,0.,-.75),PI*.5)
	box(0.,2.52,.035,2.72,.14,.14,BEAM,WOOD)
	for s:float in S:
		box(s*1.23,2.34,.04,.11,.60,.13,OAK,WOOD)
		rod(Vector3(s*1.23,2.49,.09),Vector3(s*1.23,2.49,.29),.044,BRONZE,METAL,6)
		jewel(s*1.23,2.49,.29,.062,PALE)
	match ending:
		1:_loft()
		2:_catch()
		_:_wreck()
	frame=old
	_line(ending)
	_stores(ending)
	old=start(Vector3(3.482,0.,-.30),-PI*.5)
	var first:=_vert.size()
	box(0.,2.36,.008,1.46,.099,.121,BEAM,WOOD)
	for i in 3:rod(Vector3((i-1)*.53,2.36,.04),Vector3((i-1)*.53,2.36,.18),.039,BRASS,METAL,6)
	if ending==1:_skeins()
	elif ending==2:_bellows()
	else:_tongs(.04,2.34,.126,SOOT)
	# Wall-mounted tools stay within the same reach as the original hooks.
	for i in range(first,_vert.size()):
		_vert[i].x=lerpf(3.482,_vert[i].x,.51)
		_norm[i]=(_norm[i]*Vector3(1./.51,1.,1.)).normalized()
	frame=old
	if ending==2:_coals()
	return finish()

func _wreck():
	# Half a spar salvaged from the jetty. The burned fringe leads to
	# the undamaged corner with blue binding on the table beneath it.
	var a:=Vector3(-1.23,2.46,.202)
	var b:=Vector3(.63,1.42,.202)
	rod(a,b,.061,OAK,WOOD,8,.038)
	rod(b,b+Vector3(.18,-.079,0),.046,SOOT,WOOD,6,.002)
	var corner:=Vector3(-.926,1.456,.173)
	var last:=corner
	var edge:=last.lerp(a,.135)
	for i in 14:
		var u:=(i+1.)/14.
		var left:=a.lerp(b,u-1./14.)
		var right:=a.lerp(b,u)
		var tip:=corner.lerp(b,u)
		tip.y+=sin(u*PI)*(.078*sin(i*4.8)+.079*sin(1.41*i))
		tip.z+=.033*sin(6.*u*PI)
		var seam:=tip.lerp(right,.135)
		var split:=Vector3.BACK*.015
		if i==13:
			face([left,edge,right],TIMBER,CLOTH)
			face([edge,last,right],SOOT,CLOTH)
		else:
			face([left,edge,seam,right],vary(CANVAS,.62,.82),CLOTH)
			face([edge,last,tip,seam],vary(SOOT),CLOTH)
		if fine and i in [1,3,5,6,10]:
			rod(tip+split,tip+split+Vector3(.018,-.11+.05*cos(i),.018),.012,SOOT,CLOTH,4,.003)
		last=tip
		edge=seam
	rod(a,corner,.023,SEA,CLOTH,5)
	rod(Vector3(1.23,2.48,.19),b,.023,SLATE,CLOTH)
	if fine:
		for i in 3:
			var p:=a.lerp(b,.088+.026*i)
			rod(p,p.lerp(corner,.32+.08*i),.009,CANVAS,CLOTH)

func _panel(t:float,v:float)->Vector3:
	var x:=lerpf(-1.218,1.218,t)
	var y:=2.476-.14*sin(PI*t)
	var billow:=sin(PI*t)*(.115+.09*sin(v*PI))
	return Vector3(lerpf(x,x*.83-.113,v),y-v*(1.20-.28*t-.16*sin(PI*t)),.139+billow+.026*cos(6.*PI*t+v))

func _loft():
	# Follow the billow of the canvas for the blue binding and embroidery.
	var n:=24 if fine else 12
	var heights:=[0.,.082,.51,.83,.87,.96,1.]
	var tones:=[JADE,SNOW,IVORY,BRASS,SEA,JADE]
	for i in n:
		var u:=float(i)/n
		var v:=(i+1.)/n
		for j in heights.size()-1:
			var c:Color=tones[j]
			if i==0 or i==n-1:c=SEA
			var a:=_panel(u,heights[j])
			var b:=_panel(v,heights[j])
			var d:=_panel(u,heights[j+1])
			var e:=_panel(v,heights[j+1])
			face([a,d,e,b],c*(.935+.064*sin(u*TAU*3.)),CLOTH)
		if fine and i>0 and i<n-1:
			var p:=_panel(u+.01,.914)+Vector3.BACK*.009
			var q:=_panel(v-.01,.914)+Vector3.BACK*.009
			rod(p,q,.006,IVORY,CLOTH)
	for s:float in S:
		rod(Vector3(s*1.23,2.49,.205),_panel(.5+s*.43,.098),.021,CANVAS,CLOTH)
		var h:=_panel(.5+s*.439,.088)
		jewel(h.x,h.y,h.z+.006,.054,BRASS)
	# Forked tail and two swept wings. All points lie on the cloth.
	var body:=_panel(.5,.481)+Vector3.BACK*.022
	var points:=[Vector2(.705,.425),Vector2(.57,.422),Vector2(.472,.195),
		Vector2(.308,.133),Vector2(.438,.386),Vector2(.347,.379),
		Vector2(.236,.254),Vector2(.297,.535),Vector2(.227,.736),
		Vector2(.405,.59),Vector2(.472,.582),Vector2(.365,.811),
		Vector2(.539,.659),Vector2(.6,.55),Vector2(.646,.501)]
	for i in points.size():
		var p:Vector2=points[i]
		var q:Vector2=points[(i+1)%points.size()]
		face([body,_panel(p.x,p.y)+Vector3.BACK*.023,_panel(q.x,q.y)+Vector3.BACK*.023],RUST if i==14 else SEA,CLOTH)

func _catch():
	# Pins cooled in pairs, their T-shaped heads match the mould on the hearth.
	for s:float in S:
		box(1.014*s,1.889,.053,.442,1.115,.119,BEAM,WOOD)
		for y in [1.728,2.278]:
			box(1.014*s,y,.20,.53,.075,.214,SLATE,METAL)
			box(1.014*s,y,.317,.512,.036,.021,BRASS,METAL)
		for i in 3:
			var x:float=(.854+i*.162)*s
			var end:=Vector3(x,1.350+.058*cos(i*3.),.194)
			var top:=Vector3(x,2.355,.194)
			rod(end,top,.041,COPPER,METAL,7)
			rod(end,end+Vector3.DOWN*.074,.042,PALE,METAL,7,.005)
			rod(top+Vector3(-.075,0.,0.),top+Vector3(.075,0.,0.),.047,PALE,METAL,7)
	var eye:=Vector3(.258,1.962,.219)
	for s:float in S:
		rod(Vector3(s*.58,2.51,.09),Vector3(s*.253,2.09,.18),.016,BRASS,METAL)
	var spine:=Vector3(-.023,1.92,.271)
	var edge:=[Vector2(.572,0.),Vector2(.31,.207),Vector2(.048,.291),Vector2(-.211,.241),
		Vector2(-.494,.062),Vector2(-.71,.235),Vector2(-.639,.0),Vector2(-.71,-.23),
		Vector2(-.494,-.062),Vector2(-.21,-.24),Vector2(.056,-.268),Vector2(.321,-.16)]
	for i in edge.size():
		var p:Vector2=edge[i]
		var q:Vector2=edge[(i+1)%edge.size()]
		var a:=Vector3(p.x,1.92+p.y,.136)
		var b:=Vector3(q.x,1.92+q.y,.136)
		var tint:=COPPER if i>4 else PALE
		if i>=4 and i<8:
			if i==4:face([a,Vector3(-.494,1.858,.136),spine],COPPER,METAL)
			face([Vector3(-.572,1.92,.174),a,b],tint,METAL)
		else:face([spine,a,b],tint,METAL)
		rod(a,b,.016,BRASS,METAL)
	face([Vector3(-.14,2.119,.142),Vector3(.048,2.203,.141),Vector3(-.23,2.321,.14)],TEAL,METAL)
	if fine:
		for i in 3:
			for j in 3:
				var x:=.071-.122*i
				var y:=1.91+.091*(j-1)
				var z:=.288-.024*i-.036*absf(j-1)
				face([Vector3(x-.07,y,z-.014),Vector3(x,y-.045,z),Vector3(x-.031,y,z+.008),Vector3(x,y+.045,z)],TEAL,METAL)
	jewel(eye.x,eye.y,eye.z,.061,SLATE)
	jewel(eye.x,eye.y,.254,.038,JADE)

func _rope(t:float)->Vector3:
	return Vector3(-3.25+3.49*t,2.659-.155*sin(PI*t),-2.405+.017*sin(PI*t))

func _line(ending:int):
	for side in 2:
		var hook:=_rope(side)
		rod(hook-Vector3.BACK*.628,hook+Vector3.BACK*.08,.042,IRON,METAL,6)
		jewel(hook.x,hook.y,hook.z+.08,.057,BRASS)
	for i in 12:
		var a:=_rope(i/12.)
		var b:=_rope((i+1.)/12.)
		if ending==0:
			# Two loose ends, the second still holding the last peg.
			if i==5:continue
			var s:=0. if i<5 else 1.
			a.y-=pow(absf(i/12.-s)*2.,4.)
			b.y-=pow(absf((i+1.)/12.-s)*2.,4.)
		rod(a,b,.022,SOOT if ending==0 else CANVAS,CLOTH)
	if ending==1:
		# Stesha's three shirts. The fourth stays at the landing.
		for i in 3:
			var p:=_rope(.188+i*.311)
			var old:=start(p,(i-1)*-.066,[.93,1.095,.81][i])
			_shirt([JADE,SEA,RUST][i])
			frame=old
	elif ending==2:
		for i in 3:
			var p:=_rope(.172+i*.296)
			var old:=start(p,0.,[.785,.92,.675][i])
			_dish()
			frame=old
	else:
		box(-2.935,2.572,-2.398,.044,.133,.055,BRONZE,WOOD)
		box(-2.868,2.566,-2.398,.044,.133,.055,BRONZE,WOOD)

func _shirt(thread:Color):
	for s:float in S:
		var shoulder:=Vector3(.264*s,-.032,-.024)
		var neck:=Vector3(.118*s,-.044,.0)
		var arm:=Vector3(.242*s,-.244,.021)
		var cuff:=Vector3(.443*s,-.278,.076)
		var hand:=Vector3(.351*s,-.344,.079)
		var skirt:=Vector3(.267*s,-.699,.059)
		var low:=Vector3(.107*s,-.666,.103)
		var centre:=Vector3(.014,-.70,.073)
		face([neck,arm,shoulder],SNOW,CLOTH)
		face([neck,Vector3(0.,-.181,.062),arm],IVORY,CLOTH)
		face([arm,hand,cuff,shoulder],IVORY,CLOTH)
		rod(hand,cuff,.02,thread,CLOTH)
		face([arm,low,skirt],IVORY,CLOTH)
		face([arm,Vector3(0.,-.181,.062),low],SNOW,CLOTH)
		face([Vector3(0.,-.181,.062),centre,low],IVORY,CLOTH)
		rod(neck,Vector3(.0,-.181,.071),.017,thread,CLOTH)
		rod(centre,low,.013,thread,CLOTH)
		rod(low,skirt,.013,thread,CLOTH)
		box(shoulder.x,-.025,-.003,.051,.14,.104,OAK,WOOD)
		if fine:jewel(shoulder.x,-.016,.065,.022,BRASS)
	jewel(0.,-.228,.071,.025,BRASS)

func _dish():
	var hub:=Vector3(0.,-.68,.035)
	rod(Vector3.UP*.026,hub,.036,BRONZE,WOOD,6,.044)
	box(0.,-.245,.027,.091,.19,.079,SLATE,METAL)
	var n:=18 if fine else 10
	for i in n:
		var a:=i*TAU/n
		var b:=(i+1)*TAU/n
		var u:=Vector3(cos(a),sin(a),0.)
		var v:=Vector3(cos(b),sin(b),0.)
		var lip:=hub+Vector3.BACK*.049
		face([hub,hub+.242*u,hub+.242*v],COPPER,METAL)
		face([hub+.242*u,lip+.344*u,lip+.344*v,hub+.242*v],BRONZE if u.y>0 else PALE,METAL)
		face([lip+.344*u,lip+.38*u,lip+.38*v,lip+.344*v],BRASS,METAL)

func _skeins():
	# Twisted loops of newly dyed flax, with short linen ties.
	for i in 3:
		var x:=(i-1)*.53
		var c:Color=[SEA,RUST,JADE][i]
		var size:=.90+.13*cos(i*4.)
		var n:=20 if fine else 11
		var tangent:=Vector3(x,2.37,.126)
		for j in n:
			var a:=TAU*(j+1)/n
			var d:=.037*cos(a*4.)
			var pos:=Vector3(x+sin(a)*.134,2.37+size*(cos(a)-1.)*.5,.126+d)
			rod(tangent,pos,.074,c,CLOTH,6 if fine else 4)
			if fine:
				rod(tangent+Vector3.BACK*.058,pos+Vector3.BACK*.058,.029,c*1.22,CLOTH,5)
			tangent=pos
		box(x,2.37-size*.5,.143,.418,.118,.213,CANVAS,CLOTH)
		box(x,2.37-size*.5,.251,.418,.035,.012,BRASS,CLOTH)
		jewel(x,2.37-size*.5,.271,.044,TEAL)

func _bellows():
	var f:=Vector3(0.,2.021,.108)
	var rings:=[Vector2(0.,.0),Vector2(.087,.13),Vector2(.15,-.04),Vector2(.206,.15),Vector2(.27,.0)]
	var n:=18 if fine else 10
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var u:=Vector3(cos(a)*.28,sin(a)*(.29 if sin(a)>0. else .5),0.)
		var v:=Vector3(cos(b)*.28,sin(b)*(.29 if sin(b)>0. else .5),0.)
		for j in rings.size()-1:
			var d:Vector2=rings[j]
			var e:Vector2=rings[j+1]
			var p:=f+Vector3.BACK*d.x
			var q:=f+Vector3.BACK*e.x
			face([p+u*(1.+d.y),p+v*(1.+d.y),q+v*(1.+e.y),q+u*(1.+e.y)],RUST if j%2 else BEAM,CLOTH)
		var top:=f+Vector3.BACK*.27
		face([top,top+u,top+v],OAK,WOOD)
		face([top+.87*u+Vector3.BACK*.005,top+u+Vector3.BACK*.005,top+v+Vector3.BACK*.005,top+.87*v+Vector3.BACK*.005],COPPER,METAL)
		if fine and i%2==0:jewel(top.x+u.x*.93,top.y+u.y*.93,top.z+.01,.017,PALE)
	box(0.,2.308,.233,.082,.226,.281,BEAM,WOOD)
	rod(Vector3(0.,1.638,.241),Vector3(0.,1.168,.241),.095,BRASS,METAL,9,.033)
	trim(0.,2.,.408,.279,.427,SLATE)
	_tongs(-.53,2.36,.149,SLATE)
	rod(Vector3(.53,2.379,.12),Vector3(.53,1.533,.158),.038,OAK,WOOD,6)
	rod(Vector3(.32,1.52,.159),Vector3(.698,1.52,.159),.103,IRON,METAL,6,.072)
	box(.648,1.52,.16,.129,.197,.189,SLATE,METAL)

func _tongs(x:float,y:float,z:float,c:Color):
	var eye:=Vector3(x,y,z)
	var hinge:=eye+Vector3.DOWN*.655
	for s:float in S:
		var p:=hinge+Vector3(.123*s,-.216,0.)
		var q:=eye+Vector3(-.131*s,-.14,0.)
		rod(eye,q,.022,c,METAL)
		rod(q,hinge,.024,c,METAL)
		rod(hinge,p,.025,c,METAL)
		rod(p,hinge+Vector3(.061*s,-.316,0.),.027,c,METAL,4,.018)
	jewel(hinge.x,hinge.y,hinge.z+.029,.053,COPPER)

func _coals():
	var old:=start(Vector3(2.60,.426,-1.254))
	# Incandescent clinker between charred billets, below the casting mould.
	for i in 7:
		var x:=(i-3)*.082
		var y:=.067+.029*sin(i*2.6)
		var z:=.011-.035*cos(i*.71)
		jewel(x,y,z,.071,Color("ea5520"),EMBER)
		var h:=.097+.194*(1.-absf(x)*3.)+.065*cos(i*4.1)
		var p:=Vector3(x,y,z-.076)
		var q:=p+Vector3(.041,h*.38,0.)
		rod(p,q,.082,Color("ff9826"),EMBER,5,.061)
		rod(q,p+Vector3(-.02,h,0.),.061,Color("d94c14"),EMBER,5,.002)
		if fine:
			jewel(x-.017,y+.028,z+.024,.053,Color("ffd575"),EMBER)
			jewel(x,y+h*.86,z-.07,.018,Color("ff9826"),EMBER)
	frame=old

func _stores(ending:int):
	# Spare stock tucked beneath the shelf, wholly inside the plinth.
	var old:=start(Vector3(.44,.08,-2.829))
	for i in 3:
		var y:=.089+.164*i
		var x:=.03*cos(i*3.2)
		if ending==1:
			var c:Color=[SEA,JADE,IVORY][i]
			box(x,y,-.018,1.402,.161,.176,c,CLOTH)
			rod(Vector3(x-.701,y,.067),Vector3(x+.701,y,.067),.081,c,CLOTH,10 if fine else 6)
		else:
			var tint:=COPPER if ending else (SOOT if i==2 else BEAM)
			var m:=METAL if ending else WOOD
			box(x,y,0.,1.41,.156,.236,tint,m)
			box(x,y+.048,.119,1.38,.018,.007,PALE if ending else TIMBER,m)
	for s:float in S:
		box(s*.494,.252,.015,.072,.52,.281,BRASS if ending==2 else CANVAS,METAL if ending==2 else CLOTH)
		if ending>0:jewel(s*.494,.27,.165,.046,PALE)
	if ending==2:
		for i in 5:
			var p:=Vector3(-.403-.043*sin(i*4.),.528+.072*i,.0)
			rod(p,p+Vector3(.926,-.008,.0),.036,COPPER,METAL,6)
	frame=old

# The player leaves one of two keepsakes on the existing work surface.
# The dry fold clears both the aft eyelet and the last spool. The cooled
# pins sit atop the raised stone cheek, never across the mould.
const SHIRT_AT=Vector3(-2.394,1.046,.37)
const PINS_AT=Vector3(1.98,1.503,-1.775)

func token(mark:int)->ArrayMesh:
	if mark==1:
		var old:=start(SHIRT_AT)
		_fold()
		frame=old
	elif mark==2:
		var old:=start(PINS_AT)
		_bundle()
		frame=old
	else:return ArrayMesh.new()
	return finish()

# Two rounded layers with a close-set fold at the right and a double hem.
func _fold():
	var cream:=Color("f8e6bd")
	var linen:=Color("d4ab77")
	for j in 2:
		var y:= -.101+.048*j
		var x0:= -.197+.008*j
		var x1:= .201-.009*j
		var z0:= -.164-.007*j
		var z1:= .168+.009*j
		var cloth:=cream if j==1 else IVORY
		var prev:=Vector3.ZERO
		for k in 15:
			var a:=PI*k/14.
			var edge:=x0 if k<7 else x1
			var rim:=Vector3(edge-.021*cos(a),y+.022+.025*sin(a),.0)
			var p:=Vector3(rim.x,y,.0)
			if k>0:
				face([prev+Vector3.BACK*z0,prev+Vector3.BACK*z1,rim+Vector3.BACK*z1,rim+Vector3.BACK*z0],cloth,CLOTH)
				for z:float in [z0,z1]:
					var at:=Vector3.BACK*z
					var q:=Vector3(prev.x,y,.0)
					var join:=prev.lerp(q,.64)
					var here:=rim.lerp(p,.64)
					face([prev+at,rim+at,here+at,join+at],cloth,CLOTH)
					face([join+at,here+at,p+at,q+at],linen,CLOTH)
			prev=rim
		for s:float in S:
			var x:=x0-.021 if s<0 else x1+.021
			var high:=x
			face([Vector3(x,y,z0),Vector3(x,y,z1),Vector3(high,y+.022,z1),Vector3(high,y+.022,z0)],cloth,CLOTH)
	# Blue sailor collar and folded cuffs.
	var collar:=Vector3(0.,.006,-.043)
	for s:float in S:
		var throat:=Vector3(0.,.004,-.169)
		var tip:=Vector3(.085*s,.016,-.169)
		var edge:=Vector3(.145*s,.007,-.17)
		face([throat,tip,collar],SEA,CLOTH)
		face([tip,edge,collar],BLUE,CLOTH)
		rod(collar,edge,.005,SKY,CLOTH,5)
		var p:=Vector3(.189*s,.002,-.096)
		var q:=Vector3(.149*s,.012,.032)
		var z:=Vector3(.19*s,.004,.139)
		face([p,q,z],IVORY,CLOTH)
		rod(p,q,.006,PALE,CLOTH)
		rod(q,z,.006,PALE,CLOTH)
	jewel(0.,.003,-.034,.011,BRASS)
	# Embroidered swallow, smaller than its twin on the loft sail.
	var edges:=[Vector2(.132,.037),Vector2(.087,.029),Vector2(.03,.007),Vector2(-.038,-.029),
		Vector2(-.076,-.024),Vector2(-.028,.014),Vector2(.002,.035),Vector2(-.058,.044),
		Vector2(-.143,.019),Vector2(-.081,.068),Vector2(-.142,.113),Vector2(-.057,.083),
		Vector2(.002,.077),Vector2(-.043,.134),Vector2(.047,.105),Vector2(.064,.074),Vector2(.091,.061)]
	var shape:=Geometry2D.triangulate_polygon(PackedVector2Array(edges))
	for i in range(0,shape.size(),3):
		var tri:=PackedVector3Array()
		var thread:=SEA
		for j in 3:
			var pt:Vector2=edges[shape[i+j]]
			tri.append(Vector3(pt.x,.002,pt.y))
			if shape[i+j]==0:thread=RUST
		face(tri,thread,CLOTH)
	for j in 12:
		var p:=Vector3(-.181+j*.03,.001,.155)
		rod(p,p+Vector3.RIGHT*.016,.003,SEA,CLOTH)
	_blue_loop(Vector3(.191,.011,.086),.042)

func _blue_loop(c:Vector3,r:float):
	var p:=c
	for i in 14:
		var a:=TAU*(i+1)/14.
		var q:=c+Vector3(r*.85*sin(a),r*1.31*sin(a*.5),r*1.78*(1.-cos(a))*.5)
		rod(p,q,.008,BLUE if i<8 else SEA,CLOTH,5)
		p=q
	jewel(c.x,c.y,c.z,.019,SKY,CLOTH)

func _bundle():
	# A small cooling board lifts the four pins off the rough brick edge.
	box(.031,-.0785,0.,.302,.035,.58,BEAM,WOOD)
	for side:float in S:
		box(.032,-.054,side*.138,.284,.021,.034,OAK,WOOD)
	for i in 4:
		var x:= -.074+i*.071
		var p:=Vector3(x,-.017,-.237+.012*sin(1.9*i))
		var tip:=p+Vector3.BACK*.49
		rod(p,tip,.027,COPPER if i%2 else Color("ec9954"),METAL,10)
		rod(tip,tip+Vector3.BACK*.051,.027,PALE,METAL,10,.003)
		rod(p-Vector3.BACK*.016,p+Vector3.BACK*.035,.035,BRASS,METAL,8)
		rod(p+Vector3.BACK*.066,p+Vector3.BACK*.079,.029,PALE,METAL,8)
		rod(p+Vector3.BACK*.035,p+Vector3.BACK*.038,.035,COPPER,METAL,8,.027)
		rod(p-Vector3.BACK*.016,p-Vector3.BACK*.02,.035,PALE,METAL,8,.0)
	for j in 3:
		var z:=(j-1)*.022
		var c:=SKY if j==1 else SEA
		var a:=Vector3(-.08,.018,z)
		var b:=Vector3(.141,.018,z)
		rod(a,b,.012,c,CLOTH,6)
		rod(a+Vector3.DOWN*.075,b+Vector3.DOWN*.075,.011,c,CLOTH,6)
		for s:float in S:
			var p:=a if s<0 else b
			var last:=p
			for k in 5:
				var angle:=PI*(k+1.)/5.
				var q:=p+Vector3(s*.039*sin(angle),.0375*(cos(angle)-1.),0.)
				rod(last,q,.012,c,CLOTH,5)
				last=q
	_blue_loop(Vector3(.023,.032,0.),.063)
