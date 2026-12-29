extends "res://wild/places/atelier.gd"

# Passes, W3. In each province the emblem on the inn, a detail of the
# existing landmark and the indoor workstations all refer to the same tale.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const FROST=Color("99d7e7")
const SILVER=Color("bbccde")
const BLUE=Color("244565")
const TAR=Color("3d3031")
const GOLD=Color("f7b632")
const CHALK=Color("d9d2b9")
const LAKE=Color("209eb2")
const JADE=Color("81decb")
const COPPER=Color("cb6d39")
const OXIDE=Color("268c7f")
const INK=Color("37214b")
const MAUVE=Color("9553ad")
const AMETHYST=Color("d88bea")
const BONE=Color("d5b781")
const BARK=Color("6e493b")
const REED=Color("b58349")
const CINDER=Color("a65029")

func build(hall:Node3D)->ArrayMesh:
	var id:int=hall.area
	rng.seed=345121+id
	if hall.indoor:
		frame.origin=hall.rug
		_inlay(id)
		frame.origin=Vector3(0,.577,-2.102)
		_frieze(id)
		for j in hall.bays.size():
			frame=hall.bays[j]
			_bay(id,j)
	else:
		frame=hall.get_parent().get_node("Landmark").transform
		frame.origin+=U*.29
		_relic(id)
		frame=hall.get_parent().get_node("Front_inn").transform
		start(Vector3(0,3.49,2.65))
		_lintel(id)
	return finish()

func _bay(id:int,j:int):
	match id:
		11:_winter(j)
		12:_pit(j)
		13:_fault(j)
		14:_teahouse(j)
		16:_silk(j)
		17:_cradle(j)

# Smaller scales are baked into the same mesh, including the signs.
func _lathe(p:Vector3,outline:Array,colors:Array,surface:int,n:=12):
	for i in range(0,outline.size()-2,2):
		ring(p.x,p.z,p.y+outline[i+1],outline[i],p.y+outline[i+3],outline[i+2],colors[(i/2)%colors.size()],surface,n)

func _bow(a:Vector3,b:Vector3,c:Vector3,w:float,tip:float,col:Color,mat:=WOOD,n:=6):
	var p:=a
	for j in n:
		var t:=(j+1.)/n
		var q:=a.lerp(b,t).lerp(b.lerp(c,t),t)
		rod(p,q,lerpf(w,tip,j/float(n)),col,mat,6,lerpf(w,tip,t))
		p=q

func _crest(id:int)->Array:
	match id:
		11:return [BLUE,SILVER,FROST]
		12:return [TAR,BRONZE,GOLD]
		13:return [LAKE,CHALK,JADE]
		14:return [OXIDE,COPPER,IVORY]
		16:return [INK,BRASS,AMETHYST]
		_:return [PINE,BONE,REED]

func _frieze(id:int):
	var palette:=_crest(id)
	box(0,0,-.057,4.969,.903,.095,palette[0],WOOD)
	for s:float in S:
		box(0,s*.401,.004,5.,.081,.059,palette[1],METAL)
	for j in 7:
		var p:=X*(j-3)*.7
		var tip:=U*(.32 if j%2 else .249)
		for side:float in S:
			var a:=p+tip*side
			for e:float in S:rod(a,p+X*e*.326,.031,palette[1],METAL)
		jewel(p.x,0,.011,.118 if j%2 else .159,palette[2],GLASS)

func _inlay(id:int):
	match id:
		11:
			band(0,0,.009,2.35,.013,BLUE,WOOD,36)
			ring(0,0,.024,2.31,.024,2.209,SILVER,METAL,36)
			ring(0,0,.025,2.111,.025,2.065,FROST,METAL,36)
			for i in 6:
				var old:=start(U*.038,TAU*i/6.)
				box(0,0,1.,.106,.018,2.,FROST,METAL)
				for j in 3:
					for s:float in S:
						var a:=Z*(.444+.415*j)
						rod(a,a+(X*s+Z)*(.337+.066*j),.05,SILVER,METAL,4,.029)
				frame=old
		12:
			# A narrow gauge line with inset brass keys. Each sleeper has a
			# worn outside edge. The timber never stands above the hero's feet.
			for j in 16:
				var z:=(j-6.)*.368
				box(.035*sin(j),.018,z,3.024+.119*sin(j),.024,.312,vary(TAR),WOOD)
				for s:float in S:
					box(1.18*s,.039,z,.223,.025,.122,BRONZE,METAL)
					if j%3==0:box(.677*s,.04,z,.409,.019,.084,GOLD,METAL)
			for s:float in S:
				box(s, .043,.551,.178,.019,5.84,IRON,METAL)
				box(s, .062,.551,.072,.019,5.84,SILVER,METAL)
		13:
			var last:=Vector3.ZERO
			for j in 19:
				var p:=Vector3(.58*sin(.572*j)+rng.randf_range(-.164,.164),.023,-2.136+j*.327)
				if j:
					var left:=X*(.201+.087*cos(j))
					face([last-X*.189,p-left,p+left,last+X*.189],LAKE,METAL)
					rod(last,p,.048,JADE,GLASS)
					for s:float in S:
						var q:=p+X*s*(.413+.259*sin(j*1.3))
						var edge:=p+X*s*(1.914+.63*cos(j))
						face([q,q+Z*.268,edge+Z*.244,edge],vary(CHALK),STONE)
				last=p
		14:
			# A clockmaker's plan with interleaved teeth.
			_gear(Vector3(-.47,.023,-.36),1.61,20,OXIDE)
			_gear(Vector3(1.22,.021,1.53),.925,12,COPPER)
			_gear(Vector3(-.926,.025,1.954),.624,9,BRASS)
		16:
			band(0,0,.006,2.453,.009,INK,WOOD,12)
			_web(Vector3(0,.033,0),2.415,0.,5,12)
			for i in 12:
				var p:=polar(0,.029,0,2.43,i*PI/6.)
				ring(p.x,p.z,.029,.144,.031,0.,AMETHYST,GLASS,8)
		17:
			for j in 15:
				var z:=(j-5.681)*.366
				var q:=Vector3(.178*sin(j*.541),.025,z)
				for s:float in S:
					var edge:=q+X*(1.688+.308*cos(j))*s-Z*.63
					face([q,edge,edge+Z*.352,q+Z*.352],vary(PINE if j%3 else BARK),WOOD)
					rod(q,edge,.025,BONE,METAL)
					rod(edge+Z*.077,edge+Z*.297,.039,REED,WOOD)

func _gear(p:Vector3,r:float,n:int,col:Color):
	var old:=start(p,.09,r)
	ring(0,0,0,1.,0,.756,col,METAL,n*2)
	ring(0,0,.004,.923,.004,.882,IVORY,METAL,n*2)
	for j in n:
		var shift:=start(Vector3.ZERO,j*TAU/n)
		box(0,0,1.028,2.674/n,.012,.176,col,METAL)
		frame=shift
	for j in 6:
		rod(U*.004,polar(0,.004,0,.782,j*PI/3.),.046,col,METAL)
	band(0,0,0,.247,.023,BRASS,METAL,14)
	frame=old

func _bell(p:Vector3,r:float):
	var old:=start(p,0.,r)
	_lathe(Vector3.ZERO,[.593,0,.609,.099,.436,.232,.363,.74,.318,.842,.123,.949,.122,1.022,0.,1.053],[SILVER,BRASS,SILVER,BLUE,SILVER,BRASS,IRON],METAL,16)
	jewel(0,-.096,0,.172,BRASS)
	for i in 8:
		var stud:=polar(0,.372,0,.431,i*PI/4.)
		jewel(stud.x,stud.y,stud.z,.068,BLUE)
	frame=old

func _winter(j:int):
	if j==0 or j==2:
		# Serrated fur hood around a day bed. The ropes run over the top,
		# leaving an open front towards the aisle.
		var h:=2.12 if j==0 else 1.218
		box(0,.255,0,2.653,.517,1.686,TAR,WOOD)
		for i in 11:
			var x:=(i-5)*.226
			rod(Vector3(x,.571,-.764),Vector3(x,.571,.867),.147,vary(SILVER),WOOD,8)
			rod(Vector3(x,.591,.825),Vector3(x,.35+.113*sin(i),.914),.131,vary(IVORY),WOOD,6,.032)
		for s:float in S:
			box(s*1.23,h*.5,-.72,.189,h,.179,BLUE,WOOD)
			rod(Vector3(s*1.23,h-.538,-.714),Vector3(s*1.23,h,.346),.061,SILVER,METAL,6)
		for i in 15:
			var a:=Vector3((i-7.5)*.187,h+.559*sin(PI*i/15.),-.896)
			var b:=Vector3(a.x+.187,h+.559*sin(PI*(i+1)/15.),a.z)
			var d:=Vector3(0,-.176,1.48)
			face([a,b,b+d,a+d],vary(BLUE),CLOTH)
			face([a+d,b+d,b+d-U*.196,(a+b)*.5+d-U*.284],FROST,CLOTH)
			if i%3==1:rod(a,a+d,.049,IVORY,WOOD,6)
		box(0,1.018,-.718,2.422,.66,.102,BLUE,WOOD)
		for s:float in S:box(0,.251+s*.142,.86,2.678,.061,.04,SILVER,METAL)
	else:
		# Bell racks with shields and padded mallets.
		var h:=1.975 if j==1 else 1.431
		for side:float in S:
			var x:=1.17*side
			box(x,h*.5,0,.233,h,.284,TAR,WOOD)
			box(x,.088,0,.343,.183,1.917,TAR,WOOD)
			for s:float in S:
				rod(Vector3(x,.079,.837*s),Vector3(x,h*.396,0),.098,BLUE,WOOD)
				box(x,h*(.5+.293*s),0,.277,.079,.308,SILVER,METAL)
		box(0,h,0,2.723,.184,.249,BLUE,WOOD)
		for k in 3:
			var r:=[.394,.637,.471][k] as float
			_bell(Vector3((k-1)*.696,h-r-.063,0),r)
		for k in 4:
			var x:=(k-1.5)*.469
			var p:=Vector3(x,.443,.718)
			for side:float in S:
				face([p+U*.407,p+X*.217*side+U*.32,p+X*.198*side-U*.166,p-U*.431],BLUE if k%2 else ROSE,METAL)
				rod(p-U*.431,p+X*.198*side-U*.166,.033,SILVER,METAL)
			jewel(x,.45,.722,.122,BRASS)

func _lift(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for s:float in S:
		var x:=s*1.16
		box(x,1.224,0,.213,2.463,.249,TAR,WOOD)
		for sign_z:float in S:
			rod(Vector3(x,.041,.809*sign_z),Vector3(x,.855,0),.127,BEAM,WOOD)
		for y in [.133,1.869,2.452]:box(x,y,0,.268,.136,.313,IRON,METAL)
		rod(Vector3(x,1.844,0),Vector3(.544*s,2.446,0),.117,OAK)
		rod(Vector3(x,2.31,.296),Vector3(x,2.36,-.153),.042,BRASS,METAL)
	box(0,2.498,0,2.87,.211,.268,BEAM,WOOD)
	rod(Vector3(0,2.397,-.281),Vector3(0,2.397,.25),.319,IRON,METAL,12)
	for i in 8:
		var a:=i*PI*.25
		var v:=X*cos(a)+U*sin(a)
		face([U*2.397+Z*.249,v*.32+U*2.397+Z*.249,v.rotated(Z,PI*.25)*.32+U*2.397+Z*.249],BRASS if i%2 else IRON,METAL)
	jewel(0,2.397,.265,.088,GOLD)
	for s:float in S:rod(Vector3(.276*s,2.43,.246),Vector3(.009*s,1.599,.201),.033,REED,WOOD,6)
	frame=old

func _pan(p:Vector3,r:float):
	var old:=start(p,0.,r)
	_lathe(Vector3.ZERO,[.31,0,.611,.216,.539,.216,.313,.077,0.,.077],[BRONZE,BRASS,IRON,SOOT],METAL)
	for k in 8:
		var nugget:=polar(0,.135,0,.239*rng.randf(),k*PI*.251)
		jewel(nugget.x,nugget.y,nugget.z,.077,vary(GOLD))
	frame=old

func _pit(j:int):
	if j==0 or j==3:
		if j==0:_lift(Vector3(0,0,-.226),1.1)
		for s:float in S:
			box(.972*s,.454,0,.284,.897,1.414,TAR,WOOD)
			for z:float in S:box(.972*s,.157,z*.61,.336,.21,.272,IRON,METAL)
		box(0,.951,0,2.272,.159,1.286,BEAM,WOOD)
		for k in 3:_pan(Vector3((k-1)*.65,1.039,.291),.529)
		if j==0:
			rod(U*1.731,U*1.38,.038,BRASS,METAL,6)
			rod(U*1.38,U*1.149,.11,GOLD,LIGHT,8,.156)
		else:barrel(1.187,.754,0.,.773)
	else:
		# A pair of scales, then the smaller washing table.
		if j==1:
			_lathe(Vector3.ZERO,[.468,0,.377,.244,.107,.287,.078,1.831,.155,2.057,0.,2.164],[TAR,BRASS,BRONZE,BRASS,GOLD],METAL)
			rod(Vector3(-1.173,1.624,0),Vector3(1.173,1.963,0),.062,BRASS,METAL,8)
			for s:float in S:
				var top:=Vector3(.889*s,1.795+s*.129,0)
				var tray:=top-U*1.044
				_pan(tray,.847)
				for i in 3:
					rod(top,polar(tray.x,tray.y+.18,0,.486,i*TAU/3.),.026,BRASS,METAL)
				jewel(top.x,top.y,0,.108,IRON)
		else:
			for i in 7:
				var x:=(i-3)*.351
				box(x,.47-.102*x,0,.343,.948-.204*x,1.488,vary(OAK),WOOD)
				box(x,.975-.102*x,0,.062,.112,1.485,IRON,METAL)
				for k in 4:jewel(x+.145,1.01-.102*x,rng.randf_range(-.681,.603),.129,GOLD if k==0 else STONE_GREY)
			for s:float in S:rod(Vector3(-1.325,1.199,s*.716),Vector3(1.325,.896,s*.716),.12,TAR,WOOD)

func _sail(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for s:float in S:
		for side:float in S:
			var x:=s*1.163
			var z:=side*.828
			var top:=Vector3(x,2.221+.22*s,z)
			rod(Vector3(x,0,z),top,.061,BEAM,WOOD,6,.044)
			band(x,z,.007,.152,.212,CHALK,STONE,6)
			jewel(x,top.y,z,.097,BRASS)
	for i in 16:
		var a:=i*.125-1.
		var b:=a+.125
		var left:=Vector3(a*1.179,1.828+.22*a+.393*a*a,-.85)
		var right:=Vector3(b*1.179,1.828+.22*b+.393*b*b,-.85)
		var d:=Z*1.696
		face([left,left+d,right+d,right],vary(LAKE if i%4==0 else CHALK),CLOTH)
		for side:float in S:
			var dz:=d*(.5+.5*side)
			face([left+dz,(left+right)*.5+dz-U*.178,right+dz],JADE if i%4==0 else CHALK,CLOTH)
	frame=old

func _prism(p:Vector3,w:float,h:float):
	var cap:=p+U*h
	rod(p,cap,w,LAKE,GLASS,6,w*.776)
	rod(cap,cap+U*w*1.684,w*.776,JADE,GLASS,6,0.)

func _fault(j:int):
	if j==0 or j==3:_sail(Vector3.ZERO,1.034 if j==0 else .809)
	for i in 3:
		var p:=Vector3((i-1)*.646,.048,(i%2-.5)*.594)
		var h:=.281+(i%2)*.224+.067*j
		var r:=.614 if i!=1 else .772
		_lathe(p,[r*.653,-.066,r*.997,h*.687,r*.858,h,r*.73,h,r*.647,h*.509,0.,h*.509],[CHALK,IVORY,CHALK,STONE_GREY,JADE],STONE,8)
		ring(p.x,p.z,p.y+h*.816,r*.724,p.y+h*.819,0.,LAKE,WATER,8)
		for k in 3:
			var q:=polar(p.x,p.y+h*.725,p.z,r*.49,k*TAU/3.+j*.624)
			_prism(q,.114+.088*rng.randf(),.192+.21*k+(.562 if j==1 and i==1 else 0.))

func _tea(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.463,.016,.372,.182,.241,.263,.291,.487,.612,.687,.657,.813,.633,1.149,.429,1.423,.542,1.478,.541,1.551,.376,1.614,.156,1.634,.127,1.966,.195,1.977,0.,2.133],[OXIDE,COPPER,OXIDE,BRASS,COPPER,COPPER,COPPER,BRASS,OXIDE,COPPER,BRASS,COPPER,OXIDE,BRASS],METAL,16)
	for s:float in S:
		_bow(X*.567*s+U*1.211,X*1.161*s+U*1.319,X*.588*s+U*.744,.069,.054,OXIDE,METAL)
	_bow(U*.869+Z*.481,U*.67+Z*.946,U*.533+Z*.934,.072,.033,BRASS,METAL)
	for i in 10:
		var q:=polar(0,.881,0,.637,i*PI*.2)
		jewel(q.x,q.y,q.z,.084,OXIDE)
	frame=old

func _teahouse(j:int):
	if j==0 or j==2:
		var height:=.527 if j==0 else .889
		_lathe(Vector3.ZERO,[.835,0,.936,.143,.662,height-.109,.937,height,.93,height+.073,0.,height+.073],[OXIDE,COPPER,OXIDE,BRASS,OXIDE],METAL,16)
		_tea(U*(height+.06),1.225 if j==0 else .635)
		for s:float in S:
			_lathe(X*1.216*s,[.217,0,.151,.297,.239,.419,0.,.439],[COPPER,OXIDE,COPPER],METAL,8)
	else:
		# The tiny pressure valve on the first table echoes the kettle.
		for s:float in S:
			for t:float in S:
				var a:=Vector3(1.012*s,.049,.718*t)
				_bow(a,a-X*.412*s+U*.589,a+U*.791,.127,.071,COPPER,METAL,4)
		box(0,.911,0,2.52,.153,1.736,OXIDE,METAL)
		for i in 8:
			var x:=(i-3.5)*.302
			box(x,.996,0,.282,.027,1.64,vary(CHALK),STONE)
		for k in 3:
			var p:=Vector3((k-1)*.794,1.025,.483)
			band(p.x,p.z,p.y,.22,.03,BRASS,METAL)
			_lathe(p,[.087,.029,.166,.239,.127,.241,.132,.199,0.,.199],[OXIDE,IVORY,IVORY,TAR],METAL,8)
		if j==1:_tea(Vector3(.309,1.024,-.274),.409)

func _web(p:Vector3,r:float,h:float,layers:int,n:int):
	for k in n:
		var a:=TAU*k/n
		var b:=TAU*(k+1)/n
		rod(p,polar(p.x,p.y+h,p.z,r,a),.019,BRASS,METAL)
		for j in layers:
			var f:=(j+1.)/layers
			var edge:=polar(p.x,p.y+h*f,p.z,r*f,a)
			var next:=polar(p.x,p.y+h*f,p.z,r*f,b)
			var mid:=polar(p.x,p.y+h*f,p.z,r*f*.857,(a+b)*.5)
			for end:Vector3 in [edge,next]:
				rod(mid,end,.015,AMETHYST if j%2 else MAUVE,METAL)

func _limbs(p:Vector3,k:float,n:int):
	var old:=start(p,0.,k)
	for i in n:
		var a:=i*TAU/n
		var foot:=polar(0,0,0,1.,a)
		var joint:=polar(0,1.752,0,.841,a+.428)
		_bow(foot,foot*1.347+U*.683,joint,.053,.117,INK,METAL,5)
		jewel(joint.x,joint.y,joint.z,.156,BRASS)
		_bow(joint,joint*.478+U*1.316,U*2.494,.127,.052,MAUVE,METAL,4)
		rod(joint,U*.946,.02,BRASS,METAL)
	band(0,0,2.421,.17,.093,BRASS,METAL,10)
	jewel(0,2.51,0,.179,AMETHYST,GLASS)
	frame=old

func _silk(j:int):
	var r:=1.113 if j==0 else (.892 if j!=2 else .626)
	if j%2==0:
		_limbs(Vector3.ZERO,r,6)
		rod(U*.934,U*(2.418*r),.018,BRASS,METAL)
		jewel(0,1.152*r,0,.254,AMETHYST,GLASS)
		_web(U*.911*r,r*.798,.664*r,2,6)
		band(0,0,.01,r,.111,INK,STONE,12)
	else:
		_lathe(Vector3.ZERO,[.653,0,.505,.149,.169,.247,.291,.786,.961,.861,.953,.948,0.,.948],[INK,BRASS,MAUVE,INK,BRASS,INK],STONE,12)
		_web(U*.98,.928,0.,3,8)
		for k in 4:
			var p:=polar(0,1.,0,.668,k*PI*.5+j)
			_lathe(p,[.122,0,.108,.081,.103,.27,.159,.339,0.,.348],[BRASS,MAUVE,BRASS,BRONZE],METAL,8)
		if j==1:
			rod(U*.978,U*1.833,.041,BRASS,METAL)
			rod(U*1.821-X*.717,U*1.821+X*.717,.032,BRASS,METAL)
			for i in 5:
				var p:=U*1.821+X*(i-2)*.318
				var q:=p-U*(.317+.162*cos(i))
				rod(p,q,.014,BRASS,METAL)
				rod(q,q-U*.13,.076,IVORY if i==1 else AMETHYST,METAL,6,.015)

func _nest(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for j in 4:
		var r:=.611+.087*j
		var y:=j*.116
		for i in 11:
			var a:=(i+.231*j)*TAU/11.
			rod(polar(0,y,0,r,a),polar(0,y+.093,0,r,a+.72),.067,vary(REED if j%2 else BARK),WOOD,5,.035)
	for i in 3:
		var egg:=polar(0,.047,0,.351,i*TAU/3.)
		_lathe(egg,[.154,0,.306,.328,.264,.546,.131,.719,0.,.749],[CHALK,IVORY,IVORY,CHALK],STONE,10)
		for j in 5:
			var q:=polar(egg.x,.568,egg.z,.259,j*TAU/5.)
			jewel(q.x,q.y,q.z,.043,BARK)
	frame=old

func _frame(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for i in 3:
		var x:=(i-1)*.895
		for s:float in S:
			var foot:=Vector3(x,0,.816*s)
			var top:=Vector3(x,2.333-.197*i,.106*s)
			_bow(foot,foot+U*2.243+Z*.456*s,top,.138,.073,BONE,WOOD)
			jewel(top.x,top.y,top.z,.13,IVORY)
	rod(Vector3(-1.182,2.436,0),Vector3(1.204,1.89,0),.122,BARK,WOOD,7)
	frame=old

func _cradle(j:int):
	if j==0 or j==3:
		_frame(Vector3.ZERO,1.182 if j==0 else .832)
		for s:float in S:
			rod(Vector3(.57*s,0,-.422),Vector3(.57*s,.681,.514),.076,BARK)
			rod(Vector3(.57*s,0,.422),Vector3(.57*s,.681,-.514),.076,BARK)
		box(0,.573,0,1.782,.119,1.174,PINE,WOOD)
		if j==0:_nest(U*.667,1.)
	else:
		# A quiet corner, muffled boots and braids drying on the rail.
		for s:float in S:
			box(s*1.084,.692,0,.166,1.378,.189,BARK,WOOD)
			box(s*1.084,.054,0,.269,.12,1.722,BARK,WOOD)
		rod(Vector3(-1.255,1.354,0),Vector3(1.257,1.354,0),.066,BONE,WOOD,6)
		for i in 6:
			var x:=(i-2.5)*.336
			var y:=.613+sin(i)*.121
			rod(Vector3(x,1.354,0),Vector3(x,y,0),.018,BONE,WOOD)
			_lathe(Vector3(x,y-.327,0),[.137,0,.109,.312,.144,.357,.111,.392,0.,.392],[TAR,PINE,BONE,TAR],WOOD,7)
			rod(Vector3(x,y-.236,0),Vector3(x,y-.213,.259),.138,BARK,WOOD,8,.051)

func _ice(p:Vector3,w:float):
	for i in 16:
		var a:=p+X*w*(i-7.5)/16.
		rod(a,a-U*rng.randf_range(.128,.483),.063,vary(FROST),GLASS,6,.002)

func _wheel(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for i in 18:
		var a:=i*TAU/18.
		var b:=a+TAU/18.
		var q:=(X*cos(a)+U*sin(a))
		var t:=(X*cos(b)+U*sin(b))
		rod(q,t,.1,OXIDE,METAL,6)
		rod(q,q*1.133,.092,BRASS,METAL,5)
		if i%3==0:rod(Vector3.ZERO,q,.076,COPPER,METAL,6)
	jewel(0,0,0,.239,COPPER)
	frame=old

func _relic(id:int):
	match id:
		11:
			# Snow cap over the original bell; the rope ends in a collar.
			_ice(Vector3(0,2.552,.551),2.222)
			for s:float in S:
				var a:=Vector3(1.156,2.522,s*.585)
				face([a,-X*1.156+U*a.y+Z*a.z,Vector3(-1.17,2.937,0),Vector3(1.17,2.937,0)],SNOW,STONE)
				for j in 5:box(s*.832,.282+j*.438,0,.218,.079,.318,SILVER,METAL)
			_bow(Vector3(-.838,1.38,.145),Vector3(-.624,.137,.292),Vector3(.228,.049,.572),.037,.052,BONE)
			ring(.376,.586,.019,.219,.132,.216,BLUE,WOOD)
			jewel(.381,.089,.817,.088,BRASS)
		12:
			_lift(Vector3(0,0,-.504),1.019)
			for s:float in S:
				box(0,.021,s*.463,2.621,.052,.085,SILVER,METAL)
			_pan(Vector3(-.457,0,.785),.473)
			_pan(Vector3(.197,0,.808),.344)
		13:
			_sail(Vector3.ZERO,1.153)
			for i in 7:
				var x:=(i-3)*.266
				_prism(Vector3(x,.023,.682+.134*cos(i)),.136,.192+.257*sin(i*.726)*sin(i*.726))
		14:
			_wheel(Vector3(0,2.101,-.468),1.168)
			for s:float in S:
				_bow(Vector3(s*.483,1.267,-.287),Vector3(s*1.459,3.21,-.232),Vector3(s*.322,2.543,-.16),.091,.048,COPPER,METAL)
				for y in [.226,.586,.873]:box(.338*s,y,.371,.454,.07,.109,OXIDE,METAL)
				jewel(.159*s,2.338,.389,.072,GOLD,GLASS)
			_wheel(Vector3(0,1.554,.578),.367)
		16:
			_limbs(Vector3.ZERO,1.163,8)
			_web(U*1.143,.976,.906,3,8)
			rod(U*1.183,U*2.921,.034,BRASS,METAL)
		17:
			_frame(Vector3.ZERO,1.165)
			for i in 9:
				var a:=i*TAU/9.
				var p:=polar(0,0,0,.816,a)
				rod(p,p+U*.913,.091,vary(BARK),WOOD,6)
				rod(p+U*.828,polar(0,.445,0,.906,a+.652),.066,REED,WOOD)

func _lintel(id:int):
	var palette:=_crest(id)
	for s:float in S:
		rod(Vector3(1.184*s,-.214,-.784),Vector3(1.184*s,.081,0),.107,palette[0],WOOD)
		box(s*1.151,.067,-.317,.108,.143,.74,palette[1],METAL)
	box(0,.054,0,2.689,.137,.278,palette[0],WOOD)
	match id:
		11:
			_bow(-X*1.282,U*2.372,X*1.282,.093,.093,SILVER,METAL,13)
			_bell(U*.334,.831)
			_ice(Z*.132,2.681)
		12:
			_lift(Vector3.ZERO,.606)
			_pan(U*.121,.946)
		13:
			for i in 9:
				var x:=(i-4)*.314
				_prism(Vector3(x,.139,0),.164,.293+.637*cos(x))
		14:
			_tea(U*.098,.707)
			for s:float in S:_wheel(Vector3(.986*s,.466,0),.454)
		16:
			for s:float in S:
				_bow(X*s*1.269,X*s*1.266+U*1.327,U*.992,.079,.017,BRASS,METAL)
			rod(U*.964,U*.521,.027,BRASS,METAL)
			jewel(0,.54,0,.288,AMETHYST,GLASS)
			_web(U*.297,.817,.478,2,8)
		17:
			_nest(U*.11,.929)
			for s:float in S:
				_bow(X*s*.692,U*.211+X*s*1.32,U*1.32+X*s*1.563,.097,.018,BONE)
