extends "res://wild/places/atelier.gd"

const JADE=Color("41af9f")
const SALT=Color("dbe0c9")
const ICE=Color("89c5d2")
const CORD=Color("d5b47a")
const PATINA=Color("448579")
const DEEP=Color("124454")
const TINT=[Color("b99067"),Color("688fa2"),Color("71948f"),Color("698288"),
	Color("ae8565"),Color("756c72"),Color("a0957f"),Color("667684")]
var deck:=0
const COLORS=[Color("ca7842"),ICE,JADE,Color("529eb7"),Color("da6b4c"),ROSE,BRASS,Color("d77d5b")]

func _plane(x:float,z:float,y:float,w:float,d:float,c:Color,m:int):
	var p:=Vector3(x-w*.5,y,z-d*.5)
	var a:=Vector3.RIGHT*w
	var b:=Vector3.BACK*d
	face([p,p+b,p+b+a,p+a],c,m)

func _pavement(x:float,z:float,w:float,d:float,tint:Color,timber:bool):
	_plane(x,z,-.046,w,d,SOOT,STONE)
	var nx:=ceili(w/(2.6 if timber else 1.25))
	var nz:=ceili(d/(.47 if timber else 1.14))
	var sx:=w/nx
	var sz:=d/nz
	for j in nz:
		var cut:=.5 if j%2 else 0.
		var left:=x-w*.5
		for i in range(nx+int(cut>0)):
			var right:=minf(x+w*.5,x-w*.5+sx*(i+1.-cut))
			var top:=rng.randf_range(-.016,-.004)
			var color:=vary(tint,.78,1.11)
			box((left+right)*.5,top-.036,z-d*.5+sz*(j+.5),right-left-.018,.072,sz-.018,color,WOOD if timber else STONE)
			left=right

func _perimeter(p:Vector3,length:float,yaw:float,level:int,front:bool):
	var old:=start(p,yaw)
	var tint:Color=TINT[level]
	var accent:Color=COLORS[level]
	var height:=.64 if front else 2.26
	var n:=ceili(length/3.55)
	var span:=length/n
	box(0,height*.5-.22,-.39,length,height+.25,.72,tint)
	box(0,.31,-.35,length,.14,.87,accent.darkened(.26))
	for i in n:
		var x:float=-length*.5+(i+.5)*span
		box(x,height-.044,-.39,span-.02,.165,.82,vary(tint.lightened(.12)))
		var edge:float=x-span*.5
		var h:=height+rng.randf_range(.2,.56)
		band(edge,-.41,-.27,.42,h+.27,vary(tint),STONE,8)
		band(edge,-.41,h-.19,.454,.1,accent,METAL,8)
		if front:continue
		if i%2==0:lantern(edge,-.39,h-.04,.47)
		if level in [1,3,7]:
			for k in 4:
				var t:=x+(k-1.5)*span*.18
				var s:=rng.randf_range(.2,.56)
				rod(Vector3(t,1.72,-.38),Vector3(t+.13,h+s,-.36),s,vary(ICE if level==1 else tint),STONE,7,s*.34)
		elif level==5:
			box(x,1.25,-.042,1.8,1.04,.052,DARK)
			for j in 7:box(x+(j-3)*.247,1.25,.0,.067,1.05,.07,IRON,METAL)
			for y in [.73,1.77]:box(x,y,.01,1.96,.092,.1,BRONZE,METAL)
		elif level==6:
			box(x,1.31,-.043,1.38,1.55,.04,PATINA,GLASS)
			for side in S:box(x+side*.74,1.32,-.09,.13,1.64,.2,BRASS,METAL)
			trim(x,1.31,.0,1.15,1.45,BRASS)
		else:
			rod(Vector3(edge,.47,-.06),Vector3(edge+span,1.96,-.06),.127,BEAM)
			if i%2==1:flag(x,2.06,.068,.87,1.35,accent)
	frame=old

func ground(size:Vector2,level:int,low:bool):
	deck=level
	rng.seed=29000+level
	var tint:Color=TINT[level]
	_plane(0,0,-1.12,110.,110.,DARK,STONE)
	_plane(0,0,-.62,2.*size.x+32,2.*size.y+32,DEEP,WATER)
	if level==3:
		_plane(0,0,-.08,14.54,5.65,Color("247fa0"),WATER)
		for side in S:
			_pavement(side*(size.x+7.25)*.5,0,size.x-7.25,2.*size.y,tint,false)
			box(7.34*side,-.21,0,.18,.38,5.6,BEAM,WOOD)
			for j in 6:
				box((7.27+j*.267)*side,.001,0,.251,.048,1.4,vary(OAK),WOOD)
		if low:
			# Draining water cannot reroll the cliff, pillars or crystal formations.
			var old_seed:=rng.state
			for i in range(-9,10):
				band(i*.78,2.05+rng.randf_range(-.092,.092),-.31,.47,.316,vary(SALT),STONE,8)
			rng.state=old_seed
	else:
		_pavement(0,0,size.x*2.,size.y*2.,tint,level in [0,4])
	for side in S:
		_perimeter(Vector3(0,0,side*size.y),size.x*2.,0. if side<0 else PI,level,side>0)
		_perimeter(Vector3(side*size.x,0,0),size.y*2.,-PI*.5*side,level,side>0)
	if level in [6,7]:
		# Old casting circles worn into the floor, flush with the flagstones.
		for r in [1.72,2.13,2.21,3.47]:
			ring(0,0,.011,r,.011,r-.056,BRASS if level==6 else PATINA,METAL,48)
		for i in 16:
			var old:=start(polar(0,.014,0,2.87,i*TAU/16.),i*TAU/16.)
			_plane(0,0,0,.094,.73,BRONZE,METAL)
			_plane(0,0,.001,.21,.21,COLORS[level],METAL)
			frame=old

func _wheel(x:float,y:float,z:float,r:float):
	var old:=start(Vector3(x,y,z))
	for i in 24:
		var a:=i*TAU/24.
		var b:float=a+TAU/24.
		var v:=Vector3(cos(a),sin(a),0.)*r
		rod(v,Vector3(cos(b),sin(b),0.)*r,.063,BRASS,METAL,6)
		if i%3==0:
			rod(Vector3.ZERO,v*1.22,.041,PATINA,METAL,6)
			jewel(v.x,v.y,.024,.077,BRONZE)
	jewel(0,0,.01,.17,BRASS)
	frame=old

func _brine(r:float,high:float,water:float):
	ring(0,0,0,r*.79,high,r,vary(BRONZE),METAL,22)
	ring(0,0,high,r,high,r-.11,BRASS,METAL,22)
	ring(0,0,high,r-.11,water,r*.78,PATINA,METAL,22)
	band(0,0,water-.085,r*.785,.085,Color("408e8c"),WATER,22)
	for i in 9:
		var p:=polar(0,high+.012,0,r-.05,i*TAU/9.)
		jewel(p.x,high,p.z,.082,SALT,STONE)

func _crystals(x:float,z:float,n:int,s:float,color:Color):
	for j in n:
		var p:=polar(x,-.16,z,s*.5*rng.randf(),j*2.4)
		var q:=p+Vector3((p.x-x)*.8,rng.randf_range(.63,1.97)*s,(p.z-z)*.8)
		rod(p,q,.3*s,vary(color),STONE,6,.15*s)
		rod(q,q+Vector3.UP*.22*s,.15*s,vary(color.lightened(.2)),STONE,6,0.)

func feature(pos:Vector2,span:Vector2,kind:String,low:bool):
	var old:=start(Vector3(pos.x,0,pos.y))
	var x:=span.x
	var z:=span.y
	match kind:
		"vat":
			_brine(x*.46,1.13,.87)
			rod(Vector3(-1.12,1.68,0),Vector3(.49,.8,0),.057,OAK,WOOD,6)
			for s in S:band(s*x*.43,0,0,.12,1.33,BEAM,WOOD,8)
		"salt":
			box(0,.18,0,x,.41,z,BEAM,WOOD)
			for j in 4:_crystals(j-1.5,0,6,.67,SALT)
		"pool","flow":
			box(0,.017,0,x,.086,z,DEEP)
			_plane(0,0,.063,x-.2,z-.2,Color("388597"),WATER)
			for s in S:
				box(s*(x*.5-.052),.13,0,.13,.33,z,PATINA,METAL)
				box(0,.13,s*(z*.5-.052),x,.33,.13,PATINA,METAL)
			# The ten boards now share a sliding mesh, independent of the
			# terrain. Preserve the colour stream of every subsequent prop.
			if kind=="flow":
				for j in 5:vary(BEAM)
			else:
				for j in 5:box(j*.57-1.1,.085,.29*sin(j*1.58),.51,.062,.18,vary(OAK),WOOD)
		"roof":
			# Only the lofts of the sunken houses still break the surface.
			box(0,.03,0,x,.14,z,DEEP,WATER)
			box(0,.39,0,x-.34,.78,z-.31,OAK,WOOD)
			for s in S:
				var a:=Vector3(0,1.68,-z*.5)
				var b:=Vector3(x*.5*s,.72,-z*.5)
				var d:=Vector3.BACK*z
				face([a,a+d,b+d,b] if s>0 else [a,b,b+d,a+d],vary(Color("5b899e")),TILE)
				rod(a+d,b+d,.073,BEAM)
				var e:=Vector3(0,.72,z*.5)
				face([a+d,e,b+d] if s>0 else [a+d,b+d,e],OAK,WOOD)
			rod(Vector3(0,1.71,-z*.5),Vector3(0,1.71,z*.5),.093,BRONZE)
			box(.77,1.41,-.59,.56,1.55,.61,STONE_GREY)
			box(.77,2.14,-.59,.65,.14,.69,BRONZE)
			box(-.87,.39,z*.5-.135,.74,.48,.04,ICE,GLASS)
			for j in 3:box(-.87+j*.22-.22,.39,z*.5-.106,.05,.49,.045,BEAM,WOOD)
		"pipe":
			rod(Vector3(-x*.5,.52,0),Vector3(x*.5,.52,0),.43,PATINA,METAL,14)
			for j in 5:
				var q:float=(j-2)*.94
				rod(Vector3(q-.065,.52,0),Vector3(q+.065,.52,0),.5,BRASS,METAL,14)
		"cliff":
			box(0,.32,0,x,.93,z,STONE_GREY)
			for j in 12:
				var k:=rng.randf_range(.65,1.25)
				var a:=Vector2((j-5.5)*1.17,rng.randf_range(-.51,.51))
				var h:=rng.randf_range(.76,1.73)
				ring(a.x,a.y,.44,k,h,k*.84,vary(Color("4c6771")),STONE,7)
				ring(a.x,a.y,h,k*.84,h,0.,vary(STONE_GREY),STONE,7)
				if j%3==0:_crystals(a.x,a.y,4,.77,ICE)
		"nets":
			for s in S:
				band(s*1.36,0,-.1,.094,1.96,BEAM,WOOD,8)
				barrel(s*.82,.27,0,.85)
			for j in 8:
				var a:=1.65-j*.154
				rod(Vector3(-1.36,a,0),Vector3(0,a-.38,.08),.017,CORD)
				rod(Vector3(1.36,a,0),Vector3(0,a-.38,.08),.017,CORD)
			for j in 11:
				var a:float=(j-5)*.237
				var y:float=.39+absf(a)*.279
				rod(Vector3(a,y,.05),Vector3(a,y+1.1,.05),.014,IVORY)
			for j in 5:jewel((j-2)*.51,1.24+absf(j-2)*.155,.096,.119,BRASS)
		"camp":
			for s in S:
				for j in S:band(s*1.32,j*1.45,-.12,.087,1.96,BEAM,WOOD)
				var awning:=PackedVector3Array([Vector3(0,2.49,-1.6),Vector3(0,2.49,1.6),Vector3(s*1.45,1.81,1.6),Vector3(s*1.45,1.81,-1.6)])
				if s<0:awning.reverse()
				face(awning,Color("c97242"),CLOTH)
			_brine(.7,.67,.52)
			barrel(-.94,.83)
			lantern(1.19,1.27,.04,.71)
		"bars":
			for s in S:box(0,1.08,s*(z*.5-.26),x,2.22,.48,STONE_GREY)
			for j in 18:band(0,(j-8.5)*.37,-.12,.06,2.25,IRON,METAL,6)
			for h in [.28,1.85]:box(0,h,0,.24,.19,z,BRONZE,METAL)
		"pillar":
			band(0,0,-.04,.89,.28,BRONZE,METAL,12)
			ring(0,0,.24,.72,2.5,.49,IVORY,STONE,12)
			for y in [.24,.51,1.36,2.36]:band(0,0,y,.74-y*.067,.11,BRASS,METAL,12)
			band(0,0,2.5,.71,.22,JADE,GLASS,12)
			trim(0,1.41,.69,.45,.82,BRASS)
		"shell":
			_crystals(0,0,10,1.07,Color("be976c"))
			for j in 9:
				var p:=polar(0,.16,0,.93,j*TAU/9.)
				jewel(p.x,.07,p.z,.32,vary(PATINA),STONE)
	frame=old

func sigil(pos:Vector2,key:String,marks:Dictionary):
	var tint:=BRONZE if key=="gaoler" else PATINA
	if key=="trap":
		box(pos.x,.007,pos.y,1.39,.048,1.32,IRON,METAL)
		for i in 5:box(pos.x+(i-2)*.24,.045,pos.y,.113,.025,1.12,BRASS if i==2 else DARK,METAL)
	elif key=="boss":
		ring(pos.x,pos.y,.018,1.42,.018,1.32,tint,METAL,32)
		if marks.has("bell29/slain") or marks.has("bell29/saved"):
			for j in 9:
				var p:=polar(pos.x,0,pos.y,1.33,j*.82)
				jewel(p.x,.05,p.z,.116,ROSE if marks.has("bell29/slain") else JADE)
	else:
		_plane(pos.x,pos.y,.009,1.8,1.5,tint,METAL)
		for j in 7:_plane(pos.x+.23*(j-3),pos.y,.015,.14,1.5,IRON,METAL)

func _arch():
	for side in S:
		var x:float=.75*side
		band(x,0,0,.21,1.56,STONE_GREY,STONE,9)
		for h in [.1,1.42]:band(x,0,h,.26,.17,BRONZE,METAL,8)
	for i in 11:
		var a:=PI*i/11.
		var b:float=a+PI/11.
		rod(Vector3(.75*cos(a),1.56+.75*sin(a),0),Vector3(.75*cos(b),1.56+.75*sin(b),0),.214,vary(IVORY),STONE,8)
	jewel(0,2.25,.21,.18,BRASS)
	box(0,.88,0,1.39,1.78,.15,DARK)
	for i in 4:box(0,.045+i*.11,.41-i*.11,1.32-i*.11,.134,.2,vary(STONE_GREY))

func _pulley(cage:bool):
	for s in S:
		band(s*.74,0,0,.097,2.29,BEAM,WOOD,7)
		box(s*.74,1.17,0,.13,.11,.29,BRASS,METAL)
	box(0,2.28,0,1.74,.18,.23,OAK,WOOD)
	for j in 5:box(0,.038,j*.17-.34,1.25,.114,.167,vary(BEAM),WOOD)
	if cage:
		for i in 7:band((i-3)*.198,-.32,.12,.036,1.74,IRON,METAL,6)
		for s in S:
			for y in [.24,1.58]:box(s*.64,y,0,.074,.096,.9,BRASS,METAL)
			band(s*.64,.38,0,.063,1.78,IRON,METAL)
		box(0,1.86,0,1.38,.17,.96,BEAM,WOOD)
	else:
		for i in 9:
			var t:=i*.24
			rod(Vector3(.12*sin(t*3.),t+.12,.08),Vector3(.12*sin((t+.24)*3.),t+.36,.08),.062,CORD,WOOD,8)
		for j in 4:band(.3,.02,.13+j*.07,.26,.052,CORD,WOOD,12)
		_wheel(0,2.18,.04,.3)

func station(p:Vector2,key:String,marks:Dictionary):
	var old:=start(Vector3(p.x,0,p.y))
	var low:=marks.has("bell29/drain")
	match key:
		"exit","roof","stairs","ladder","steps":
			box(0,1.08,-.23,1.5,2.18,.33,BEAM,WOOD)
			for s in S:
				band(s*.47,.05,-.08,.072,2.48,OAK,WOOD,8)
				band(s*.47,.05,2.28,.087,.14,BRASS,METAL,8)
			for i in 7:box(0,.23+.312*i,.127,1.03,.063,.128,vary(CORD),WOOD)
			lantern(.69,.17,.0,.68)
		"log":
			box(0,.36,0,1.68,.15,.84,BEAM,WOOD)
			for s in S:box(s*.67,.15,0,.15,.4,.76,OAK,WOOD)
			box(-.15,.65,0,.79,.48,.59,BRONZE,WOOD)
			for s in S:box(-.15+s*.27,.65,0,.088,.51,.63,DARK,WOOD)
			box(-.15,.79,.315,.55,.23,.065,OAK,WOOD)
			jewel(-.15,.71,.36,.09,BRASS)
			box(.54,.455,.11,.32,.032,.39,IVORY)
			lantern(.58,-.22,.44,.48)
		"rope","lift":_pulley(key=="lift")
		"arch","upstream","crawl","river":
			if key=="crawl":frame=frame.scaled_local(Vector3(.96,.55,.92))
			_arch()
		"hatch":
			box(0,.07,0,1.74,.18,1.,BRONZE,METAL)
			if low:
				box(0,.174,0,1.54,.033,.84,DARK)
				for i in 5:box((i-2)*.292,.85,-.44,.285,1.47,.12,OAK,WOOD)
			else:
				for i in 5:box((i-2)*.292,.23,0,.285,.14,.83,OAK,WOOD)
				for s in S:box(0,.31,s*.29,1.56,.038,.114,IRON,METAL)
				_plane(0,0,.336,1.6,.83,DEEP,WATER)
		"gate","seal","outlet":
			for side in S:
				band(.61*side,0,-.1,.142,1.66,BEAM,WOOD,8)
				for h in [.2,1.33]:band(.61*side,0,h,.157,.084,BRASS,METAL)
			for i in 5:box(0,.16+i*.287,-.17,1.08,.279,.16,PATINA,METAL)
			# The brass crank now turns independently at the same axle.
			var open:=low if key=="gate" else marks.has("bell29/sea")
			trim(0,1.881,.045,.28,.391,JADE if open else ROSE)
		"boat","bank":
			band(0,0,-.12,.168,1.47,BEAM,WOOD,10)
			for i in 4:band(0,0,.93+i*.071,.217,.064,CORD,WOOD,12)
			band(0,0,1.36,.18,.087,BRASS,METAL)
			lantern(0,0,1.44,.42)
		"keeper":
			barrel(.61,-.03,0,.66)
			lantern(-.64,.05,.0,.87)
		"cells":
			box(0,1.,-1.,4.39,2.28,.18,STONE_GREY)
			for s in S:box(2.13*s,1.,0,.19,2.28,2.07,IRON,METAL)
			for y in [.07,1.99]:
				box(0,y,.98,4.38,.124,.14,BRONZE,METAL)
			for i in range(-8,9):
				if marks.has("bell29/rescue") and absi(i)<4:continue
				band(i*.246,.98,0,.048,2.1,IRON,METAL,7)
			if not marks.has("bell29/rescue"):
				box(0,.96,1.04,.51,.53,.13,BRASS,METAL)
				trim(0,.96,1.13,.29,.44,BRONZE)
				# The narrow hoist stands between the two children behind the bars.
				var lift:=1.17 if marks.has("bell29/hoisted") else .0
				ring(0,0,.03+lift,.36,.6+lift,.47,OAK,WOOD,14)
				for j in 5:band(0,0,.068+.116*j+lift,.392+.022*j,.046,CORD,WOOD,14)
				for s in S:rod(Vector3(s*.42,.54+lift,0),Vector3(0,2.,0),.022,CORD,WOOD,6)
			else:
				# One wet ribbon for each child the player got out.
				for i in 7:
					var x:float=(i-3)*.45
					var h:=1.49+.13*cos(1.7*i)
					var c:=JADE if i%2==0 else CORD
					face([Vector3(x-.072,h,1.13),Vector3(x+.071,h-.08,1.17),Vector3(x+.066,2.04,1.06),Vector3(x-.066,2.04,1.06)],c,CLOTH)
					jewel(x,2.06,1.07,.067,c,CLOTH)
		"wall":
			for j in 5:
				for i in 3:
					if i==1 and deck==1 and marks.has("bell29/breach") and j<4:continue
					box((i-1)*.599,.218+j*.368,-.06+.048*(j%2),.587,.352,.76,vary(STONE_GREY))
				if deck!=1 or not marks.has("bell29/breach"):
					rod(Vector3(.12*(j%2),.03+j*.368,.38),Vector3(.12*((j+1)%2),.4+j*.368,.38),.048,BRASS,METAL)
		"hymn":
			for s in S:band(.82*s,0,0,.092,2.07,BEAM,WOOD,7)
			box(0,2.08,0,1.81,.19,.26,OAK,WOOD)
			ring(0,0,.76,.64,1.13,.405,BRASS,METAL,20)
			ring(0,0,1.13,.405,1.86,.31,BRONZE,METAL,20)
			ring(0,0,1.86,.31,2.04,.091,BRASS,METAL,20)
			# Open bell mouth and a separate clapper, including in Retro.
			ring(0,0,.757,.646,.749,.528,BRONZE,METAL,20)
		"relic","treasury":
			band(0,0,0,.58,.34,STONE_GREY,STONE,12)
			band(0,0,.31,.53,.094,BRASS,METAL,12)
			if key=="treasury":
				box(0,.68,0,1.16,.54,.74,BEAM,WOOD)
				for s in S:box(.4*s,.68,0,.094,.58,.78,BRASS,METAL)
				trim(0,.69,.406,.41,.45,BRASS)
			else:
				band(0,0,.4,.34,.48,IVORY,STONE,12)
				band(0,0,.88,.41,.072,BRONZE,METAL,12)
				if not marks.has("bell29/relic"):
					ring(0,0,.96,.13,1.33,.264,BRASS,METAL,14)
					ring(0,0,1.33,.264,1.33,.216,IVORY,METAL,14)
					ring(0,0,1.33,.216,1.25,.194,JADE,GLASS,14)
					jewel(0,1.18,.209,.067,JADE,GLASS)
		"skiff":
			for j in 5:
				var w:=.79-absf(j-2)*.079
				box(0,.14,j*.17-.34,w*2.,.172,.157,vary(OAK),WOOD)
			for s in S:
				rod(Vector3(-.88,.41,0),Vector3(0,.35,s*.45),.116,BEAM)
				rod(Vector3(.88,.41,0),Vector3(0,.35,s*.45),.116,BEAM)
				box(.34*s,.4,0,.157,.081,.64,OAK,WOOD)
			rod(Vector3(-.69,.52,-.26),Vector3(.69,.52,.26),.043,CORD,WOOD,6)
	frame=old
