extends "res://hunt/sculpt.gd"

# The skeleton, wing membranes, armour and pavements use the same cached,
# vertex-painted material as the game's bestiary. Only joints move in combat.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const BONE=Color("f7deb3")
const BRONZE=Color("b5743c")
const GOLD=Color("f7bc5c")
const SKY=Color("79eff5")
const CYAN=Color("46bfd1")
const NIGHT=Color("203140")
const SOOT=Color("342c30")
const GREY=Color("596272")
const RUST=Color("be523c")
const ICE=Color("a8ffff")
const IRIS=Color("ac8af8")
var root:Node3D
var dragon:Dictionary
var young:=[]
var seals:=[]
var bells:=[]
var towers:=[]
var relays:=[]
var batteries:=[]
var dome:Node3D
var cone:Node3D
var fence:Node3D
var bolt:Node3D
var barrier:Node3D
var cog:Node3D
var portal:Node3D
var dial:Node3D

func _at(p:Vector2,y:=.0)->Vector3:return Vector3(p.x,y,p.y)
func _put(key:String,fn:Callable,p:Vector2,y:=.0):
	var item:=part(root,"Exp15"+key,fn)
	item.position=_at(p,y)
	return item

func build(g,q,crypt:bool):
	root=Node3D.new()
	g.units.add_child(root)
	_put("Crypt" if crypt else "Plaza",_ground.bind(crypt),Vector2.ZERO)
	_put("Galleries" if crypt else "Pens",_surround.bind(crypt),Vector2.ZERO)
	if crypt:
		for i in 2:relays.append(_put("Relay",_relay,q.PYLONS[i]))
		barrier=_put("BlastDoor",_barrier,Vector2.ZERO)
		_put("Console",_console,q.REMOTE)
		cog=_put("Escapement",_cog,q.REMOTE,.046)
		dial=_put("Chronometer",_hands,q.REMOTE+Vector2(0.,-1.43),1.58)
		portal=_put("ExtractionRing",_portal,q.REMOTE)
		portal.hide()
		return
	dragon=_dragon(false)
	dragon.body.position=_at(q.DOME)
	dragon.body.rotation.y=-.7
	for side in [-1,1]:
		var chick:=_dragon(true)
		chick.body.position=_at(q.BELLS[2]+Vector2(1.42*side,-1.27))
		chick.body.rotation.y=2.55*side
		young.append(chick)
	dome=_put("GildedCage",_dome,q.DOME)
	cone=_put("Patrol",_cone,Vector2(0,7.))
	fence=_put("Hurdle",_fence,Vector2(0.,2.55))
	for i in 2:seals.append(_put("Lock",_lock,q.SEALS[i]))
	for i in 3:
		bells.append(_put("Bell",_bell,q.BELLS[i]))
		towers.append(_put("Launcher",_tower,q.TOWERS[i]))
		aim_tower(i,q.TOWERS[i],q.BELLS[i])
	bolt=_put("Bolt",_bolt,Vector2.ZERO)
	bolt.hide()

func flyby(g):
	root=Node3D.new()
	g.units.add_child(root)
	dragon=_dragon(false)
	dragon.eyes.show()
	dragon.body.scale*=1.38
	dragon.body.position=Vector3(0.,30.,0.)

func _rim(p:Vector3,r:float,c:Color,w:float,glow:=0.,n:=24):
	for i in n:
		var a:=p+X.rotated(U,i*TAU/n)*r
		var b:=p+X.rotated(U,(i+1)*TAU/n)*r
		shaft(a,b,w,w,c,.2,glow,5)

func _sheet(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color,glow:=0.):
	var col:=tint.srgb_to_linear()
	col.a=1.-glow
	var n:Vector3=(c-a).cross(b-a).normalized()
	_face(a,b,c,n,n,n,col,.08)
	_face(a,c,d,n,n,n,col,.08)

func _box(p:Vector3,size:Vector3,col:Color,glow:=0.):
	var a:=p-size*.5
	var x:=X*size.x
	var y:=U*size.y
	var z:=Z*size.z
	_sheet(a+y,a+y+x,a+y+x+z,a+y+z,col,glow)
	_sheet(a,a+z,a+x+z,a+x,col,glow)
	_sheet(a,a+x,a+x+y,a+y,col,glow)
	_sheet(a+z,a+z+y,a+z+x+y,a+z+x,col,glow)
	_sheet(a,a+y,a+y+z,a+z,col,glow)
	_sheet(a+x,a+z+x,a+z+x+y,a+x+y,col,glow)

func _ground(crypt:bool):
	var grout:=NIGHT if crypt else SOOT
	_sheet(Vector3(-30.,-.13,-30.),Vector3(30.,-.13,-30.),Vector3(30.,-.13,30.),Vector3(-30.,-.13,30.),grout)
	for x in range(-9,9):
		for z in range(-14,14):
			var c:=Color("243847").lerp(Color("354959"),_rand.randf()) if crypt else Color("805a49").lerp(Color("bc9771"),_rand.randf())
			if absf(x+.5)<2.:c=c.lerp(Color("496779") if crypt else Color("662a38"),.72)
			if absf(x+.5)>7. or absi(z)>12:c=c.darkened(.19)
			var v:=Vector3(x+.012,0.,z+.012)
			_sheet(v,v+X*.976,v+X*.976+Z*.976,v+Z*.976,c)
			if crypt and (z+14)%4==1 and x%3==0:
				for i in 4:_box(v+Vector3(.16+.211*i,.005,.49),Vector3(.1,.012,.63),NIGHT)
	for s in [-1.,1.]:
		for x in [2.,7.87]:
			_box(Vector3(x*s,.021,0.),Vector3(.07,.02,28.),CYAN if crypt else GOLD,.19)
		for j in range(-12,14,2):
			var v:=Vector3(2.*s,.03,j)
			if crypt:
				_box(v,Vector3(.4,.036,.14),SKY,.5)
				_box(v+s*.22*X,Vector3(.1,.036,.68),CYAN,.5)
			else:
				fang(v,v+X*.42*s,.1,GOLD,.14)
				fang(v,v-X*.42*s,.1,GOLD,.14)
	if not crypt:
		for p in [Vector3(0.,.044,5.55),Vector3(0.,.044,-10.4)]:
			_rim(p,2.52,BONE,.046)
			_rim(p,2.69,GOLD,.026,.21)
			for i in 16:
				var axis:=X.rotated(U,i*TAU/16.)
				fang(p+axis*2.66,p+axis*3.04,.081,GOLD,.4)
	else:
		for s in [-1.,1.]:
			for i in range(-3,4):
				var v:=Vector3(6.*s,.021,i*.31)
				_box(v,Vector3(5.6,.013,.098),BRONZE if i%2 else GOLD,.24)
	for k in 190:
		var x:=_rand.randf_range(-8.9,8.9)
		if absf(x)<4.:continue
		var p:=Vector3(x,.015,_rand.randf_range(-13.98,13.9))
		oval(p,Vector3(.08,.035,.11)*_rand.randf_range(.42,1.22),GREY if crypt else BONE,.91,0.,5)

func _surround(crypt:bool):
	for side in range(4):
		var edge:=X.rotated(U,side*PI*.5)
		var axis:=Z.rotated(U,side*PI*.5)
		var half:=14 if side%2==0 else 9
		var tint:=GREY if crypt else SOOT
		var glow:=CYAN if crypt else GOLD
		for i in range(-half,half):
			var p:=edge*(9.32 if side%2==0 else 14.34)+axis*(i+.5)
			var h:=.67 if edge.dot(Vector3(.54,0.,.83))>0 else (2.9 if crypt else 1.96)
			var d:=edge.abs()*.6+axis.abs()*.99
			_box(p+U*h*.5,d+U*h,tint.darkened(.34))
			_box(p+U*h,d*1.07+.12*U,tint)
			if i%3==0:
				_box(p+U*h*.68,Vector3(.78,h*1.36,.78),tint)
				_box(p+U*(h*1.36),Vector3(.81,.12,.81),glow,.48)
				if crypt:
					for off in [-.15,.15]:
						shaft(p-edge*.42+axis*off,p-edge*.42+axis*off+U*h*1.28,.076,.078,CYAN,.31,.27)
				else:
					fang(p+U*h*1.36,p+U*(h*1.36+.62),.16,GOLD,.48)
					if h>1:
						for n in range(4):
							var v:Vector3=p+axis*n*.75-edge*.36
							shaft(v,v+U*3.45,.047,.048,BRONZE)
						shaft(p+U*3.44-edge*.36,p+axis*3.+U*3.44-edge*.36,.12,.13,BRONZE)
			var beyond:=p+edge*1.48
			if h>1.:
				_box(beyond+U,axis.abs()*1.4+edge.abs()*1.87+U*_rand.randf_range(4.,8.),tint.darkened(.47))
			else:oval(beyond,Vector3(1.,.5,.96),tint,.92)

func _dome():
	_rim(.08*U,2.28,BRONZE,.12)
	_rim(1.76*U,1.96,GOLD,.036,.64)
	for i in 12:
		var axis:=X.rotated(U,i*TAU/12.)
		var a:=axis*2.28
		for k in 7:
			var theta:float=(k+1)*PI/14.
			var b:=axis*2.28*cos(theta)+U*3.49*sin(theta)
			shaft(a,b,.039,.037,GOLD,.2,.7,5)
			a=b
	oval(3.55*U,Vector3(.24,.39,.24),GOLD,.38,.72)

func _cone():
	for j in 12:
		var v:=Z.rotated(U,(j-6)*.06)
		var w:=Z.rotated(U,(j-5)*.06)
		shaft(v*7.25+U*.07,w*7.25+U*.07,.04,.04,GOLD,.34,.95,5)
		if j in [0,11]:shaft(U*.06,(w if j else v)*7.25+.06*U,.04,.05,GOLD,.35,.91)
		for k in 3:
			var a:float=2.16+k*2.04
			_sheet(v*a+.052*U,w*a+.052*U,w*(a+.2)+.052*U,v*(a+.2)+.052*U,GOLD,.5)

func _fence():
	for i in range(-9,10):
		var p:=X*i
		shaft(p,p+1.06*U,.098,.087,BRONZE)
		fang(p+.96*U,p+1.38*U,.145,GOLD,.49)
	for y in [.32,.83]:_box(U*y,Vector3(18.,.085,.087),GOLD,.31)

func _bell():
	_rim(U*.055,1.23,GOLD,.053,.52)
	var base:=Z*-.83
	for s in [-1.,1.]:
		var p:Vector3=base+X*s*.62
		shaft(p,U*1.86+p,.126,.089,BRONZE)
		fang(p+U*1.8,p+U*2.3,.131,GOLD,.31)
	shaft(base+.81*X+1.8*U,base-.81*X+1.8*U,.12,.12,BRONZE)
	shaft(base+1.12*U,base+1.81*U,.45,.16,GOLD,.19,.13,12)
	_rim(base+1.12*U,.39,BONE,.065,.34,16)
	oval(base+.98*U,Vector3(.12,.19,.12),SKY,.14,.7)

func _tower():
	_rim(U*.067,1.22,RUST,.056,.53)
	shaft(Vector3.ZERO,.86*U,.55,.32,SOOT)
	for s in [-1.,1.]:
		shaft(.82*U,.89*U+Z*.22+X*1.1*s,.114,.071,BRONZE)
		shaft(.89*U+Z*.22+X*1.1*s,.87*U+Z*.76,.028,.026,BONE)
		shaft(Vector3(.72*s,.0,.64),Vector3(.0,.72,.0),.153,.088,SOOT)
	_box(.77*U,Vector3(.31,.19,2.16),BRONZE)
	shaft(U*.96+Z,U*.96-Z,.059,.059,GOLD)
	fang(U*.96-Z,U*.96-1.45*Z,.15,RUST,.76)

func _bolt():
	shaft(Z*.8,-Z*.46,.066,.054,BRONZE)
	fang(-Z*.38,-Z*.87,.14,GOLD,.86)
	oval(.57*Z,Vector3(.1,.12,.22),RUST,.64,.44)

func aim_tower(i:int,a:Vector2,b:Vector2):towers[i].rotation.y=atan2(a.x-b.x,a.y-b.y)
func fire(p:Vector2,a:Vector2,b:Vector2,t:float):
	bolt.show()
	bolt.position=_at(p,.92+.53*sin(t*PI))
	bolt.rotation=Vector3(.24*cos(t*PI),atan2(a.x-b.x,a.y-b.y),0.)

func _lock():
	_rim(U*.05,1.13,GOLD,.071,.7)
	for k in 4:
		var v:=X.rotated(U,k*PI*.5)
		fang(v*.52,v*.3+U*.92,.18,BRONZE)
	oval(U*1.06,Vector3(.33,.57,.33),GOLD,.78,.88,6)

func _dragon(small:bool)->Dictionary:
	var body:=Node3D.new()
	root.add_child(body)
	var torso:=part(body,"Exp15Ribs",_ribs)
	var head:=part(torso,"Exp15Skull",_head)
	head.position=Vector3(0,.67,-1.04)
	var eyes:=part(head,"Exp15Eyes",_eyes)
	eyes.visible=small
	var wings:=[]
	for s in [-1.,1.]:
		var wing:=part(torso,"Exp15Wing"+str(s),_wing.bind(s))
		wing.position=Vector3(s*.31,.28,-.26)
		wings.append(wing)
	var tail:=[]
	for i in 5:
		var segment:=part(torso,"Exp15Tail",_vertebra)
		tail.append(segment)
	if small:body.scale=Vector3.ONE*.43
	return {"body":body,"torso":torso,"skull":head,"eyes":eyes,"wings":wings,"tail":tail}

func _ribs():
	shaft(-Z*.87,Z*.88,.27,.16,GREY)
	shaft(-Z*.47,Z*.56,.37,.31,CYAN,.32,.32)
	shaft(Vector3(0.,.01,-.5),Vector3(0.,.68,-1.01),.21,.15,BONE)
	for j in 5:
		var v:=Vector3(0,.68,-1.01).lerp(Vector3(0,.01,-.5),j*.21)
		fang(v,v+Z*.23+U*.27,.11,SKY,.37)
	for i in 7:
		var p:=Z*(i*.211-.62)
		var thick:=1.-.047*absf(i-2.)
		oval(p+U*.31,Vector3(.16,.13,.13),BONE)
		fang(p+U*.39,p+U*.67+Z*.11,.087,BRONZE)
		for s in [-1.,1.]:
			var q:Vector3=p+U*.32
			for j in range(1,6):
				var t:=j*.55
				var r:Vector3=p+Vector3(s*.49*sin(t),.36*cos(t),.032*j)*thick
				shaft(q,r,.072,.053,BONE,.35,0.,5)
				q=r
	for k in [-1.,1.]:
		for s in [-1.,1.]:
			var hip:=Vector3(s*.38,.12,k*.56)
			var knee:Vector3=hip+Vector3(s*.18,-.28,.17*k)
			var foot:Vector3=knee+Vector3(-s*.06,-.22,-.21)
			shaft(hip,knee,.17,.124,BONE)
			shaft(knee,foot,.11,.083,BRONZE)
			for n in [-1.,0.,1.]:fang(foot,foot+Vector3(.081*n,-.08,-.2),.045,BONE)

func _head():
	oval(Vector3.ZERO,Vector3(.37,.29,.48),BONE)
	oval(Vector3(0,-.07,-.42),Vector3(.26,.16,.32),BONE)
	oval(Vector3(0,-.197,-.41),Vector3(.218,.084,.31),SOOT)
	for s in [-1.,1.]:
		oval(Vector3(s*.265,.06,-.288),Vector3(.119,.126,.159),NIGHT)
		fang(Vector3(s*.19,.16,.08),Vector3(s*.49,.58,.52),.149,BRONZE)
		fang(Vector3(s*.22,-.08,-.49),Vector3(s*.207,-.36,-.53),.059,BONE)
		fang(Vector3(s*.23,-.12,.04),Vector3(s*.51,-.04,.32),.096,BONE)
		fang(Vector3(s*.074,.21,-.4),Vector3(s*.35,.22,-.17),.076,BONE)
		oval(Vector3(.11*s,.02,-.665),Vector3(.044,.041,.075),SOOT)
	oval(U*.286,Vector3(.09,.077,.15),SKY,.32,.8)

func _eyes():
	for s in [-1.,1.]:oval(Vector3(s*.323,.065,-.332),Vector3(.069,.075,.092),ICE,.1,.93)

func _vertebra():
	shaft(-.18*Z,.21*Z,.129,.105,BONE)
	oval(Vector3.ZERO,Vector3(.16,.145,.136),BRONZE)
	fang(.05*U,.37*U+.093*Z,.078,CYAN,.36)

func _wing(s:float):
	var joint:=Vector3(.76*s,.4,-.37)
	var wrist:=Vector3(1.45*s,.46,-.7)
	var fan:=[Vector3(2.65*s,.19,-.24),Vector3(2.33*s,.1,.27),Vector3(1.84*s,.04,.71),Vector3(1.21*s,-.07,.94),Vector3(.56*s,-.11,.71)]
	shaft(Vector3.ZERO,joint,.14,.086,BONE)
	shaft(joint,wrist,.104,.066,BONE)
	fang(wrist,wrist+Vector3(s*.35,.24,-.35),.094,GOLD)
	for i in fan.size():
		fang(wrist,fan[i],.076,BONE)
		if i==0:continue
		var mid:Vector3=fan[i].lerp(fan[i-1],.5).lerp(wrist,.2)
		var c:=CYAN.lerp(NIGHT,i*.13)
		_sheet(wrist,fan[i],mid,fan[i-1],c,.16)
		_sheet(wrist,fan[i-1],mid,fan[i],c,.16)
		shaft(mid,fan[i],.022,.022,SKY,.4,.72,5)
		shaft(mid,fan[i-1],.022,.022,SKY,.4,.72,5)

func look(a:Vector2,b:Vector2):dragon.body.rotation.y=atan2(a.x-b.x,a.y-b.y)
func animate_dragon(t:float,p:Vector2,flying:bool,height:=.0):
	dragon.body.position=_at(p,height)
	_pose(dragon,t,flying)
	for i in young.size():_pose(young[i],1.5*t+i,false)

func _pose(rig:Dictionary,t:float,flying:bool):
	rig.torso.position.y=(1.27+.12*sin(5.5*t) if flying else .64+.044*sin(2.7*t))
	rig.skull.rotation=Vector3(-.17+.17*sin(t*2.2),.21*sin(t*1.6),.07*sin(t*2.04))
	for i in 2:
		var side:=2.*i-1.
		rig.wings[i].rotation.z=side*(.18+.48*sin(t*5.5) if flying else .89+.069*sin(2.*t))
		rig.wings[i].rotation.y=side*(-.06 if flying else -.46)
	var joint:=Vector3(0,0,.81)
	for i in rig.tail.size():
		var alpha:=sin(t*2.-i*.46)*.53
		rig.tail[i].rotation.y=alpha
		rig.tail[i].scale=Vector3.ONE*(1.-i*.13)
		joint+=Vector3(sin(alpha),-.15,cos(alpha))*(.33-i*.035)
		rig.tail[i].position=joint

func _barrier():
	_box(U*.47,Vector3(12.2,.94,1.34),GREY)
	for x in range(-5,6):
		_box(Vector3(x,.87,0.),Vector3(.85,.18,1.33),NIGHT)
		_box(Vector3(x,.97,0.),Vector3(.78,.04,.15),IRIS,.81)
		for s in [-1.,1.]:_box(Vector3(x,.5,s*.68),Vector3(.22,.77,.09),CYAN,.18)

func place_batteries(sites:Array):
	for body in batteries:
		body.hide()
		body.queue_free()
	batteries.clear()
	for p in sites:batteries.append(_put("Capacitor",_capacitor,p))

func _capacitor():
	_box(.34*U,Vector3(1.72,.68,1.56),NIGHT)
	for s in [-1.,1.]:
		for z in [-1.,1.]:
			var p:=Vector3(s*.37,0.,z*.35)
			shaft(p+.46*U,p+U*1.66,.34,.28,GREY,.14,0.,8)
			for y in [.83,1.12,1.35]:
				shaft(p+y*U,p+(y+.091)*U,.318,.318,SKY,.21,.7,8)
			oval(p+1.62*U,Vector3(.19,.11,.18),BRONZE)

func _relay():
	_rim(U*.071,1.33,IRIS,.061,.66)
	for k in 3:
		var v:=X.rotated(U,k*TAU/3.)
		shaft(v*.52,v*.78+U*.88,.176,.104,GREY)
		oval(v*.78+U*.92,Vector3.ONE*.104,IRIS,.13,.81)
	oval(U*.98,Vector3(.34,.63,.34),IRIS,.73,.74,6)

func _console():
	var v:=-1.43*Z
	_box(v+U*.78,Vector3(1.37,1.56,.68),GREY)
	_box(v+U*1.53+.33*Z,Vector3(1.32,.83,.07),NIGHT)
	for side in [-1.,1.]:
		var p:Vector3=v+side*X*1.02
		shaft(p,p+U*2.4,.31,.29,GREY)
		shaft(p+U*1.82,p+U*2.04,.312,.31,IRIS,.1,.78)
	for i in 16:
		var c:=v+.44*Z+U*1.58+X.rotated(Z,i*PI/8.)*.38
		oval(c,Vector3.ONE*.039,SKY,.23,.86,5)

func _hands():shaft(.51*Z,.51*Z+.31*U,.042,.037,GOLD,.19,.84)

func _cog():
	_rim(Vector3.ZERO,1.42,SKY,.061,.8)
	for i in 24:
		var d:=X.rotated(U,i*PI/12.)
		shaft(d*1.44,d*(1.8 if i%3 else 2.),.078,.057,IRIS,.13,.63,5)

func _portal():
	_rim(U*.081,2.75,IRIS,.097,.75)
	for i in 12:
		var p:=X.rotated(U,i*TAU/12.)*2.74
		fang(p,p+.6*U,.105,SKY,.63)
		oval(p+U*(1.6+.37*sin(i)),Vector3(.05,.13,.05),IRIS,.35,.89,6)

func _machine(ranged:bool,guard:bool):
	var plate:=Color("98714a") if guard else Color("668297")
	oval(Vector3.ZERO,Vector3(.55,.47,.43),NIGHT,.77)
	_box(U*.23,Vector3(1.04,.55,.81),plate)
	_box(U*.23-Z*.42,Vector3(.92,.25,.12),NIGHT)
	_box(U*.25-Z*.51,Vector3(.48,.09,.09),RUST,.94)
	for s in [-1.,1.]:
		var v:Vector3=X*.53*s+U*.17
		oval(v,Vector3(.25,.3,.26),plate,.72)
		if ranged:
			shaft(v-Z*.11,v-Z*.82,.132,.144,GREY)
			shaft(v-Z*.79,v-Z*.86,.119,.11,IRIS,.77,.81)
		else:
			shaft(v,v+X*.26*s-U*.45,.146,.11,BRONZE)
			fang(v+X*.26*s-U*.42,v+X*.19*s-U*.38-.71*Z,.153,BONE)
		for k in [-1.,1.]:
			var knee:=Vector3(.52*s,-.48,.45*k)
			shaft(v-.24*U,knee,.113,.09,GREY)
			shaft(knee,knee-.39*U,.09,.065,BRONZE)
			oval(knee-.39*U,Vector3(.146,.115,.14),SOOT)
	if guard:_box(U*.51,Vector3(1.26,.13,.98),BRONZE)
	oval(U*.58,Vector3(.12,.14,.13),ORANGE_LIGHT,.29,.86)
const ORANGE_LIGHT=Color("ff9068")
func droid(actor,ranged:bool,guard:bool):
	actor._model.hide()
	return part(actor,"Exp15Machine"+str(ranged)+str(guard),_machine.bind(ranged,guard))
func animate_droid(f:Dictionary,t:float):
	var wind:=clampf(f.wind/.8,0.,1.)
	f.rig15.position=Vector3(0,1.04+.037*sin(t*7.+f.clock),.23*wind)
	f.rig15.rotation=Vector3(.36*wind,.09*sin(t*3.),.24 if f.stun>0 else .06*sin(t*5.))
