extends "res://craft24/geometry.gd"

# The lens and beam remain in Harbours and are the only sources of light.
# These silhouettes surround their lower decks, leaving the doorway clear.
const CREAM=Color("ded6ad")
const COPPER=Color("c57140")
const GREEN=Color("79ba61")
const CORAL=Color("bb5937")
const LENS=Color("558aad")
const JADE=Color("45958a")
var raised:=false
var sides:=8

static func mark(v,id:int)->int:
	var flag:=int(v.lit(id))*256
	match id:
		21:return flag+["","skiff","cargo"].find(v.rescue)
		22:return flag+v.wheels.x+v.wheels.y*6
		23:return flag+v.prisms
		24:return flag+v.garden
		25:return flag+v.echo
		26:return flag+v.outcome
	return flag

func make(id:int,v,tier:int)->ArrayMesh:
	rng.seed=340421+id
	rich=tier==3
	sides=[0,6,8,12][tier]
	raised=v.lit(id)
	# Chamfered masonry with salt efflorescence, then brass flashing.
	for i in 12:
		var a:=TAU*(i+.5)/12.
		var old:=start(polar(0,.133,0,1.207,a),a)
		if i not in [0,11]:
			ashlar(Vector3.ZERO,Vector3(.31,.139,.099),.041,vary(STONE_GREY),STONE)
			if tier>1:
				for k in 4:
					var h:=rng.randf_range(.021,.092)
					var x:=(k-1.5)*.133
					face([Vector3(x-.062,-.066,.102),Vector3(x+.077,-.061,.102),Vector3(x+.055,h,.106)],CREAM,CLOTH)
		frame=old
	for j in 2:ring(0,0,2.96+j*.135,1.331,3.03+j*.135,1.364,BRONZE if j==0 else BRASS,METAL,36)
	for s in S:
		var anchor:=start(Vector3(s*1.182,2.596,.367),s*.51)
		match id:
			21:_end(s,v.rescue)
			22:_clock(v.wheels[0 if s<0 else 1],s<0)
			23:_glass(s,(v.prisms&(1 if s<0 else 2))!=0)
			24:_flower(v.garden)
			25:
				if v.echo==4:_pipes(s)
				else:_fang(s)
			26:_signal(s,v.outcome)
		frame=anchor
	return finish()

func _end(s:float,rescue:String):
	# Tied lifeline or a pair of clamps for a salvaged safe.
	for j in 2:
		var rope:=PackedVector3Array()
		var widths:=PackedFloat32Array()
		for i in 17:
			var a:=TAU*i/16.
			rope.append(Vector3(.249*sin(a),-.51-.409*cos(a),j*.092+.137))
			widths.append(.058)
		stem(rope,widths,CREAM,CLOTH,6,.095)
	rod(Vector3(-.33,.067,0),Vector3(.33,.067,0),.065,OAK)
	for i in 3:
		var x:=(i-1)*.091
		rod(Vector3(x,-.221,.24),Vector3(x,.21,-.068),.037,CORAL,CLOTH)
	if raised and rescue=="skiff":
		flag(.08*s,-.971,.177,.61,.844,JADE)
	elif raised and rescue=="cargo":
		ashlar(Vector3(0,-1.308,.0),Vector3(.327,.26,.21),.046,IRON,METAL)
		for x in S:box(.237*x,-1.312,.218,.058,.517,.046,BRASS,METAL)
	else:rod(Vector3(0,-.78,.1),Vector3(.14*s,-1.91,-.14),.035,BRONZE,CLOTH)

func _clock(step:int,outer:bool):
	frame.origin.y-=.534
	var metal:=BRASS if outer else COPPER
	frame.basis=frame.basis*Basis(X,PI*.5)
	band(0,0,0,.418,.124,IRON,METAL,sides*2)
	ring(0,0,.124,.418,.149,.348,metal,METAL,sides*2)
	for i in 18:
		var a:=TAU*i/18.
		var old:=start(polar(0,0,0,.461,a),a)
		box(0,.074,0,.123,.131,.124,metal,METAL)
		frame=old
		if i%3==0:
			var p:=polar(0,.168,0,.292,a)
			jewel(p.x,p.y,p.z,.045,CREAM if i else GREEN)
	var q:=polar(0,.205,0,.294,PI-step*TAU/6.)
	rod(U*.205,q,.081,GREEN if raised else CREAM,CLOTH,6,.019)
	jewel(0,.219,0,.091,metal)
	frame.basis=frame.basis*Basis(X,-PI*.5)
	rod(Vector3(0,.39,0),Vector3(0,.61,-.046),.055,BRONZE,METAL)

func _glass(s:float,fitted:bool):
	var tint:=LENS if s<0 else BRASS
	for q in S:
		var edge:=Vector3(.389*q,-.55,0)
		for y in [.162,-1.247]:
			rod(Vector3(0,y,0),edge,.044,BRASS,METAL,6)
		if fitted:
			var color:=GREEN if raised else tint
			face([Vector3(0,.137,.0),edge,Vector3(0,-.579,.227)],color,GLASS)
			face([Vector3(0,-.579,.227),edge,Vector3(0,-1.216,.0)],color.darkened(.23),GLASS)
		jewel(edge.x,edge.y,.016,.096,tint)
	for k in 3:
		var x:=(k-1)*.152
		rod(Vector3(x,-.99,.023),Vector3(x,-1.67-.45*sin(k*1.37),0),.019,IRON,METAL)
		jewel(x,-1.67-.45*sin(k*1.37),.014,.088,tint,GLASS)

func _flower(stage:int):
	for j in 3:
		var p:=PackedVector3Array()
		var r:=PackedFloat32Array()
		for i in 9:
			var angle:=TAU*i/8.+j*1.84
			var v:=Vector3(.19*cos(angle),-.225*i,.163*sin(angle))
			p.append(v)
			r.append(.059-.004*i)
			if i>0 and (i+j)%2:
				var wing:=Vector3(.25*cos(angle),.151,.271*sin(angle))
				face([v,v+wing*.56+U*.124,v+wing,v+wing*.48-U*.097],PINE if i>stage+1 else GREEN,CLOTH)
		stem(p,r,PINE,CLOTH,6)
	if stage>=2:
		for j in 9:
			var p:=polar(0,-.673,.141,.42,TAU*j/9.)
			var tip:=Vector3(p.x,p.z-.711,.324 if raised else .568)
			var mid:=Vector3(0,-.711,.24)
			var side:=(tip-mid).cross(Z).normalized()*.112
			face([mid,mid.lerp(tip,.6)+side,tip,mid.lerp(tip,.6)-side],CREAM if raised else CORAL,CLOTH)
		jewel(0,-.711,.285,.123,BRASS)

func _pipes(side:float):
	# Wooden shutter held open, a sleeping lens and the rescued brass
	# horns. Only the hunt's outcome carries a fang over the arch.
	rod(Vector3(-.1,.08,.026),Vector3(.61*side,.08,.15),.078,OAK,WOOD,7)
	for i in 3:
		var x:float=(.06+.22*i)*side
		var drop:=.63+.38*i
		rod(Vector3(x,.06,.11),Vector3(x,-.16,.11),.027,IRON,METAL)
		band(x,.11,-drop,.073,drop-.16,COPPER,METAL,sides)
		ring(x,.11,-drop,.071,-drop-.125,.14,BRASS,METAL,sides)
		ring(x,.11,-drop-.124,.14,-drop-.136,.109,CREAM,METAL,sides)
		band(x,.11,-drop-.134,.107,.014,DARK,STONE,sides)
		jewel(x,-drop-.226,.11,.078,LENS,GLASS)
	for i in 4:
		var a:=i*PI*.5
		var b:=a+PI*.5
		var core:=Vector3(.12*side,.09,.198)
		var p:=core+Vector3(.235*cos(a),.27*sin(a),0)
		var q:=core+Vector3(.235*cos(b),.27*sin(b),0)
		rod(p,q,.023,BRASS,METAL)
		face([p,q,core+Z*.16],JADE if i%2 else LENS,GLASS)
	jewel(.12*side,.09,.377,.046,CREAM)

func _fang(s:float):
	var root:=Vector3(s*.27,.08,.016)
	var n:=4 if raised else 10
	for j in n:
		var p:=root+Vector3(-s*.044*j,-.163*j,0)
		for i in 8:
			var a:=TAU*i/8.
			var side:=X if j%2 else (X*.5+Z*.78)
			rod(p+side*.084*sin(a)+U*.133*cos(a),p+side*.084*sin(a+PI*.25)+U*.133*cos(a+PI*.25),.026,IRON,METAL)
	if raised:
		stem(PackedVector3Array([root-U*.59,root-U*.83,root-U*1.09-X*s*.19,root-U*1.24-X*s*.41]),PackedFloat32Array([.164,.131,.079,.012]),CREAM,CLOTH,sides)
	else:
		for j in 4:
			var x:=(j-1.5)*.182
			rod(Vector3(x,.33,0),Vector3(x,-.39-.235*sin(2.2*j),.044),.079,LENS,GLASS,sides,.008)

func _signal(s:float,ending:int):
	var on:=ending==3 or (ending==1 if s<0 else ending==2)
	rod(Vector3(-s*.49,.027,-.37),Vector3(s*.389,.027,.044),.062,OAK,WOOD)
	var tint:=CORAL if s<0 else JADE
	for j in 3:
		var y:=-.268-.43*j
		var point:=Vector3(.229*s,y,.059)
		rod(point-U*.27,point+U*.26,.024,BRASS,METAL)
		ring(point.x,point.z,y-.172,.093,y,.212,tint if on else IRON,GLASS,sides)
		ring(point.x,point.z,y,.212,y+.157,.093,tint if on else DARK,GLASS,sides)
		for v in S:band(point.x,point.z,y+v*.147,.139,.028,BRASS,METAL,sides)
		if on:jewel(point.x,y,.271,.068,CREAM,GLASS)
