extends "res://hunt/sculpt.gd"

# Joint-local meshes face -Z. Repeated scales and whole banks share single
# vertex-coloured surfaces. No node, material or mesh allocations per frame.
const JADE=Color("219478")
const DARK=Color("0d3d43")
const EYE=Color("9afdec")
const IVORY=Color("ffe4a6")
const COPPER=Color("cf672d")
const GOLD=Color("ffb643")
const AMBER=Color("fb8129")
const INK=Color("2e1324")
const SAND=Color("cf9356")
const WATER=Color("36c8d0")
const SHALE=Color("414955")
const TOP=Vector3.UP
var root:Node3D
var worm:=false
var wave:Node3D
var gems:Node3D
var spring:Node3D
var vault:Node3D
var trove:Node3D
var trail:Node3D
var lure:Node3D
var tide:Node3D

func build(parent:Node3D,is_worm:bool,pier:Vector2,pool:Vector2,den:Vector2):
	root=Node3D.new()
	parent.add_child(root)
	worm=is_worm
	var ground:=part(root,"HuntingFord"+str(worm),_ground)
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://legends/hunts_floor.gdshader")
	stone.set_shader_parameter("dunes",worm)
	ground.material_override=stone
	part(root,"GuardRails"+str(worm),_rails)
	part(root,"HuntingBanks"+str(worm),_banks)
	tide=part(root,"HuntingTide"+str(worm),_tide)
	if not worm:return
	lure=part(root,"WormTrap",_beacon)
	lure.position=Vector3(pier.x,0.,pier.y)
	spring=part(root,"PhantomSpring",_water)
	spring.position=Vector3(pool.x,0.,pool.y)
	gems=part(spring,"Mirage",_mirage)
	vault=part(root,"HiddenBurrow",_cave)
	vault.position=Vector3(den.x,.01,den.y-2.)
	trove=part(root,"MoltedScales",_treasure)
	trove.position=Vector3(den.x,.02,den.y)
	trove.hide()
	wave=part(root,"WormWake",_wave)
	trail=part(root,"TrackingTrail",_trail)
	trail.hide()

func _ground():
	# The gameplay bridge narrows from both banks at z = +/-6.25 m.
	# Use a continuous triangulated floor with etched annuli and paving seams.
	for row in 44:
		var z:float=row-23.5
		var w:=3. if absf(z)<6. else (10.7 if z<0 else 8.7)
		for i in ceili(w):
			var span:=2.*w/ceili(w)
			var x:float=-w+i*span
			var c:Color
			if absf(z)<6.:c=Color("ab773f") if worm else Color("598181")
			elif worm:c=Color("e3ad67").lerp(SAND,_rand.randf())
			else:c=Color("33484e").lerp(Color("698984"),_rand.randf())
			if not worm or absf(z)<6.:
				c=c.lightened(.088) if (row+i)%2 else c
			var a:=Vector3(x,0,z-.5)
			var b:=Vector3(x+span,0,z-.5)
			var d:=a+Vector3.BACK
			var k:=b+Vector3.BACK
			_face(a,b,k,TOP,TOP,TOP,c.srgb_to_linear(),.1)
			_face(a,k,d,TOP,TOP,TOP,c.srgb_to_linear(),.1)

func _rails():
	for s in [-1.,1.]:
		for z in range(-6,7):
			shaft(Vector3(s*3.,.025,z-.55),Vector3(s*3.,.025,z+.55),.19,.18,Color("744d36") if worm else SHALE,.8)
			if absi(z)==6:
				var p:=Vector3(3.*s,0,z)
				shaft(p,p+TOP*2.,.42,.34,Color("734529") if worm else SHALE,.6)
				for y in [.34,1.55,1.9]:
					shaft(p+TOP*y,p+TOP*(y+.19),.49,.45,COPPER if worm else JADE,.24)
				oval(p+TOP*2.12,Vector3(.19,.42,.19),GOLD if worm else EYE,.55,.95)
	for i in 230:
		var p:=Vector3(_rand.randf_range(-8.,8.),0,_rand.randf_range(-21.,19.))
		if absf(p.z)<6.25 and absf(p.x)>2.82:continue
		var r:=_rand.randf_range(.02,.105)
		oval(p,Vector3(1.5*r,r*.42,r),Color("f8c97e") if worm else Color("849b94"),.83,0.,5)
	if not worm:
		for k in [1.65,2.88]:
			_rim(Vector3(0,.012,12.),k,Color("9be8d8"),.018,.29,40)

func _banks():
	for side in [-1.,1.]:
		for i in 38:
			var z:float=-24.+i*1.24
			var w:=4.8 if absf(z)<5.9 else (11.8 if z<0. else 9.88)
			var p:=Vector3(w*side,0.,z)
			var high:=_rand.randf_range(.42,1.88)*(1. if side<0 else .5)
			var tint:=Color("b26640") if worm else SHALE
			oval(p,Vector3(1.25,high,1.4),tint,.94,0.,6)
			if i%3:continue
			if worm:
				var t:=p+TOP*high
				shaft(t-TOP*.4,t+TOP*1.66,.21,.17,Color("4e8b53"))
				for s in [-1.,1.]:
					var k:Vector3=t+Vector3(s*.42,.38+.15*s,0)
					shaft(k-Vector3(s*.49,.08,0),k,.15,.19,Color("609447"))
					shaft(k,k+TOP*(.69-.23*s),.15,.11,Color("84a84b"))
					oval(k+TOP*(.69-.23*s),Vector3.ONE*.095,Color("ff782a"),.44,.7)
			else:
				for s in [-1.,0.,1.]:
					var k:=p+TOP*high
					fang(k-TOP*.42,k+Vector3(.54*s,1.77-absf(s)*.56,0),.28,WATER if s==0. else JADE,.61)
		for z in [-6.65,6.65]:
			for i in 9:
				var p:=Vector3(side*(3.5+.91*i),-.11,z)
				oval(p,Vector3(.61,.42,.45),Color("a46842") if worm else SHALE,.88,0.,6)
	if not worm:
		for i in 13:
			var p:=Vector3(-5.+.35*(i%4),.15,8.8+.41*(i/4))
			oval(p,Vector3(.2,.32,.2),Color("b2e3ba"),.34,.11)

func _tide():
	oval(Vector3(0,-.75,0),Vector3(34,.42,39),Color("a36633") if worm else Color("076579"),.13,.17,26)
	for s in [-1.,1.]:
		for j in 24:
			var pos:=Vector3(s*_rand.randf_range(3.4,12.),-.35,_rand.randf_range(-6.,6.))
			oval(pos,Vector3(.6,.05,.08),SAND if worm else WATER,.6,.3,6)

func _rim(p:Vector3,r:float,c:Color,thick:float,glow:float,n:=24):
	for i in n:
		var a:=p+Vector3.RIGHT.rotated(TOP,i*TAU/n)*r
		var b:=p+Vector3.RIGHT.rotated(TOP,(i+1)*TAU/n)*r
		shaft(a,b,thick,thick,c,.12,glow,5)

func _beacon():
	_rim(Vector3(0,.05,0),1.44,GOLD,.047,.8)
	for i in 8:
		var off:=Vector3.RIGHT.rotated(TOP,i*PI/4.)
		fang(off*1.15+TOP*.056,off*.77+TOP*.056,.089,AMBER,.6)
func _water():
	shaft(Vector3(0,-.1,0),TOP*.4,1.47,1.48,Color("b48b6f"),.43,0.,18)
	_rim(TOP*.41,1.42,IVORY,.105,.15)
	oval(TOP*.45,Vector3(1.4,.06,1.4),WATER,.11,.47,23)
	shaft(TOP*.24,TOP*1.54,.33,.16,SHALE)
	shaft(TOP*1.15,TOP*1.55,.15,.79,Color("e3a25f"))
	for i in 8:
		var p:=Vector3.RIGHT.rotated(TOP,i*TAU/8.)
		shaft(TOP*1.51+p*.63,TOP*.49+p*1.09,.028,.054,WATER,.22,.48,5)
func _mirage():
	oval(TOP*1.92,Vector3(.23,.45,.23),EYE,.45,.96)
	for i in 12:
		var p:=Vector3.RIGHT.rotated(TOP,i*TAU/12.)
		oval(p*.64+TOP*(1.9+.16*sin(i)),Vector3.ONE*.039,EYE,.17,.92,5)
func _cave():
	oval(Vector3(0,.85,-.78),Vector3(2.2,1.96,.64),INK,.46)
	for i in 12:
		var a:=i*PI/11.
		var p:=Vector3(cos(a)*2.24,sin(a)*2.86,.04)
		oval(p,Vector3(.85,.79,.85),Color("8b543f") if i%2==0 else Color("62333a"),.89)
		fang(p*.89,p*.64,.21,IVORY,.08)
func _treasure():
	for i in 7:
		var k:=Vector3(_rand.randf_range(-.7,.7),0.,_rand.randf_range(-.4,.4))
		fang(k,k+Vector3(k.x*.58,_rand.randf_range(.5,1.17),k.z*.6),.21,EYE,.55)
	_rim(TOP*.04,1.17,WATER,.04,.81)
func _trail():
	for n in 19:
		var p:=Vector3(sin(n*1.3)*.35,.09,8.-n*1.42)
		oval(p,Vector3(.112,.089,.112),EYE,.43,.86,6)
		for s in [-1.,1.]:shaft(p+Vector3(s*.33,0.,.32),p,.032,.041,WATER,.6,.75,5)
func _wave():
	for j in 7:
		var p:=Vector3(0,.05,j*.42)
		var k:=1.-j*.11
		oval(p,Vector3(.54,.62,.7)*k,Color("b96a36"),.92)
		for s in [-1.,1.]:
			var t:=p+Vector3((.48+j*.14)*s,.04,0)
			oval(t,Vector3(.25,.37*k,.29),SAND,.76,0.,6)
			oval(t+Vector3(s*.24,.37*k,.09),Vector3.ONE*.081,IVORY,.75,.15,5)

func _serpent(skull:bool):
	if skull:
		oval(Vector3(0,.02,-.16),Vector3(.39,.31,.48),JADE)
		oval(Vector3(0,-.02,-.54),Vector3(.37,.19,.29),DARK)
		for s in [-1.,1.]:
			var eye:=Vector3(.278*s,.138,-.47)
			oval(eye,Vector3(.083,.096,.119),GOLD,.24,.85)
			oval(eye+Vector3(.049*s,.042,-.079),Vector3(.028,.081,.047),INK)
			fang(Vector3(.19*s,.14,.04),Vector3(.55*s,.58,.23),.117,IVORY)
			fang(Vector3(.18*s,-.11,-.66),Vector3(.19*s,-.32,-.72),.046,IVORY)
			for n in 5:
				var a:=PI*(n-2)*.21
				var b:=Vector3(.13*s,.15,.03)
				fang(b,b+Vector3(.78*cos(a)*s,sin(a)*.68,.36),.145,JADE if n%2 else GOLD,.09)
		for s in [-1.,1.]:
			shaft(Vector3(.15*s,-.07,-.74),Vector3(.22*s,-.12,-.8),.043,.026,DARK)
			shaft(Vector3(.12*s,.25,-.55),Vector3(.34*s,.2,-.36),.059,.084,JADE,.36)
		for s in [-1.,0.,1.]:
			fang(Vector3(s*.114,.27,-.25),Vector3(s*.18,.68-.14*absf(s),-.18),.079,GOLD,.24)
	else:
		oval(Vector3.ZERO,Vector3(.33,.293,.39),DARK)
		oval(Vector3(0,.09,-.05),Vector3(.31,.244,.32),JADE,.51)
		oval(Vector3(0,-.11,-.06),Vector3(.295,.155,.29),Color("c4b470"),.63)
		fang(Vector3(0,.18,.08),Vector3(0,.47,.26),.097,IVORY)
		for s in [-1.,1.]:oval(Vector3(.275*s,.09,-.07),Vector3(.064,.088,.166),GOLD,.65)
func _mouth():
	oval(Vector3(0,0,-.15),Vector3(.91,.88,.43),Color("b94220"),.7)
	oval(Vector3(0,.02,-.39),Vector3(.78,.73,.21),INK,.43)
	oval(Vector3(0,.02,-.53),Vector3(.35,.34,.12),AMBER,.26,.67)
	for i in 18:
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/18.)
		fang(v*.8+Vector3.FORWARD*.4,v*.38+Vector3.FORWARD*(.79 if i%2 else .66),.11,IVORY)
		fang(v*.53+Vector3.FORWARD*.5,v*.22+Vector3.FORWARD*.71,.061,GOLD,.1)
		fang(v*.79+Vector3.FORWARD*.07,v*1.18+Vector3.BACK*.32,.117,COPPER)
func _segment():
	oval(Vector3.ZERO,Vector3(.875,.853,.67),Color("6e3326"),.44)
	oval(Vector3(0,0,.13),Vector3(.93,.95,.46),COPPER,.69)
	for i in 9:
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/9.)
		fang(v*.87,v*.99+Vector3.BACK*.36,.125,GOLD,.13)
func _stone():
	for i in 17:
		var p:=Vector3.RIGHT.rotated(TOP,i*TAU/17.)*.86
		shaft(p-TOP*.27,p+TOP*_rand.randf_range(1.62,2.56),.43,.33,SHALE,.83)
		fang(p*1.39+TOP*.53,p*1.48+TOP*1.66,.077,WATER,.46)
	oval(TOP*1.34,Vector3(1.22,1.12,1.23),Color("334449"),.89)

func rig(actor,young:=false)->Dictionary:
	actor._model.hide()
	var skin:=Node3D.new()
	actor.add_child(skin)
	if not worm:skin.scale=Vector3.ONE*(.75 if young else 1.18)
	var head:Node3D=part(skin,"DuneMaw",_mouth) if worm else part(skin,"ArkhCrown",_serpent.bind(true))
	var spine:=[]
	for i in (6 if worm else 12):
		var joint:=part(skin,"DunePlate",_segment) if worm else part(skin,"ArkhSpine",_serpent.bind(false))
		spine.append(joint)
	var stone=part(actor,"ArkhShell",_stone) if not young else null
	if stone:stone.hide()
	return {"body":skin,"head":head,"spine":spine,"stone":stone}

func animate(parts:Dictionary,t:float,warning:float,snap:float):
	var k:=1.+.05*sin(2.8*t)+.37*warning-.26*snap
	if worm:
		parts.head.position=Vector3(.13*sin(3.*t),1.63*k,-.21-snap*.46)
		parts.head.rotation=Vector3(.14-.41*snap,.17*sin(t*2.),t*.88)
		for i in 6:
			var r:float=(i+1)/6.
			var j:Node3D=parts.spine[i]
			j.position=Vector3(.155*sin(3.*t-2.4*r),1.63*k-r*2.06,.46*sin(2.4*r)-.04-.46*snap*(1.-r))
			j.rotation.x=1.51*r
			j.rotation.z=sin(t*3.-r)*.23
	else:
		parts.head.position=Vector3(.11*sin(2.6*t),1.31*k,-.3-.61*snap)
		parts.head.rotation=Vector3(-.11-.27*snap,.13*sin(3.*t),.12*cos(t*2.))
		for i in 12:
			var r:=float(i)/11.
			var j:Node3D=parts.spine[i]
			j.position=Vector3((.11+.52*r)*sin(2.6*t-7.1*r),maxf(.13,1.25*k-i*.247),-.14+.179*i-.43*snap*(1.-r))
			j.rotation.x=1.34*(1.-smoothstep(.09,.46,r))
			j.rotation.y=-.46*cos(2.6*t-7.1*r)*r
			j.scale=Vector3.ONE*(1.-smoothstep(.38,1.33,r))
