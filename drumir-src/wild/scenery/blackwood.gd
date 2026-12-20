extends "res://wild/places/atelier.gd"
# Twisted blackwood, ash pines and drowned willows. Use the open-world
# shader slots directly to retain the same wind and hero cutaway as shrubs.
const GLAZE=7
const LIGHT_SLOT=5
const BARK=Color("28212f")
const LEAVES=Color("242237")
const ROOT=Color("34253b")
const LICHEN=Color("826698")
const EMBER=Color("ff6317")
const GILL=Color("63e2eb")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK

func tree(key:String)->ArrayMesh:
	rng.seed=key.hash()*71+131
	roots()
	match key:
		"fir":pine()
		"witch":branches(true)
		"willow":branches(false)
	for i in _uv.size():
		if _uv[i].x==GLAZE:
			_uv[i].y=1.-.45*smoothstep(1.89,4.5,_vert[i].y)
	return finish()

func roots():
	for i in 7:
		var a:=TAU*i/7.
		var base:=polar(0,.28,0,.62,a)
		var tail:=polar(0,.06,0,rng.randf_range(.93,1.56),a+.21)
		rod(U*.98,base,.27,ROOT,GLAZE,5,.21)
		rod(base,tail,.23,BARK,GLAZE,5,.12)
		rod(tail,tail-U*.58,.149,ROOT,GLAZE,4,.03)
	for i in 6:
		var at:=polar(0,.39+i*.15,0,.45,i*.74)
		ring(at.x,at.z,at.y,.24,at.y+.084,.0,LICHEN,GLAZE,6)
		if i%2:ring(at.x,at.z,at.y-.037,.22,at.y,.24,GILL,LIGHT_SLOT,6)

# Horizontal fans of drooping needles, with interrupted outlines.
func pine():
	rod(-U*.46,U*6.4,.42,BARK,GLAZE,7,.02)
	for i in 6:
		var origin:=U*(1.97+i*.73)
		var radius:=1.74-i*.178
		var crown:Vector3=origin+U*(1.34+.43*cos(i))
		for j in 12:
			var t:=j*TAU/12.+i
			var p:=polar(0,0,0,radius,t)
			var q:=polar(0,0,0,radius,t+TAU/12.)
			var tip:=origin+(p+q)*rng.randf_range(.48,.65)-U*rng.randf_range(.3,.83)
			var r1:=origin+p*.67
			var r2:=origin+q*.67
			var col:=vary(LEAVES,.83,1.37)
			face([crown,r1,r2],col,GLAZE)
			face([r1,tip,r2],col.darkened(.13),GLAZE)
			face([r1,origin,r2],BARK,GLAZE)
			if j%3==0:
				rod(origin-U*.18,tip,.091,ROOT,GLAZE,4,.0)
				face([r1,r1+U*.94,tip],LEAVES,GLAZE)
				face([r2,tip,r2+U*.89],ROOT,GLAZE)
		if i%2:
			var end:=polar(0,origin.y-.32,0,radius,i)
			rod(end,end-U*.57,.025,BARK,GLAZE,3)
			jewel(end.x,end.y-.63,end.z,.092,EMBER,LIGHT_SLOT)

func branches(bare:bool):
	var spine:=[-U*.48,U*1.41,U*2.39-X*.28,U*3.85+X*.21,U*4.84-Z*.24]
	for i in 4:
		rod(spine[i],spine[i+1],.59-i*.106,BARK,GLAZE,8,.48-i*.104)
		if i:jewel(spine[i].x,spine[i].y,spine[i].z,.57-i*.079,BARK,GLAZE)
	for i in 7:
		var phase:=2.39*i
		var start_at:Vector3=spine[1+i%3]
		var elbow:=polar(0,start_at.y+.45,0,1.07,phase)
		var end:=polar(0,elbow.y+.83,0,1.49,phase+.29)
		var tip:=polar(0,end.y+.72,0,1.91,phase+.12)
		rod(start_at,elbow,.246,BARK,GLAZE,6,.191)
		rod(elbow,end,.196,BARK,GLAZE,6,.114)
		rod(end,tip,.122,ROOT,GLAZE,5,.033)
		var spur:=polar(0,elbow.y-.12,0,1.81,phase-.17)
		rod(elbow,spur,.14,ROOT,GLAZE,5,.076)
		rod(spur,polar(0,elbow.y+.91,0,2.22,phase-.38),.083,BARK,GLAZE,4,.004)
		if bare:
			var tip2:=polar(0,end.y+.37,0,1.72,phase+.55)
			rod(end,tip2,.088,ROOT,GLAZE,4,.061)
			rod(tip2,tip2+U*.76,.062,ROOT,GLAZE,4,.0)
			rod(tip,tip+X*.27+U*.59,.054,ROOT,GLAZE,4,.0)
			if i%3==1:
				rod(end,end-U*.94,.024,BARK,GLAZE,4)
				jewel(end.x,end.y-1.04,end.z,.129,EMBER,LIGHT_SLOT)
		else:
			hanging(tip,rng.randf_range(.61,1.04))
			if i%3==0:hanging(spur,.48)
	if bare:
		# Hot coals within the cleft. The surrounding bark forms a brow.
		for side in S:
			var eye:=Vector3(side*.151,1.56,.469)
			var brow:=eye+Vector3(side*.18,.185,-.094)
			rod(eye-X*side*.106,eye+Vector3(side*.141,.073,-.036),.072,EMBER,LIGHT_SLOT,5,.028)
			rod(eye+U*.065-X*side*.112,brow,.088,ROOT,GLAZE,6,.037)
		for i in 3:
			var at:=Vector3(.12*sin(i*4.),.67*i+.32,.52)
			rod(at,at+Vector3(.116,.29,-.03),.021,LICHEN,GLAZE,4,.0)
	else:hanging(U*5.57,1.13)

# Broken lobes and pendant lashings keep a willow distinct from a pine.
func hanging(pos:Vector3,r:float):
	var peak:=pos+U*r*.64+X*rng.randf_range(-.34,.34)
	var shape:=PackedVector3Array()
	var phase:=rng.randf_range(0.,TAU)
	for i in 9:
		shape.append(pos+polar(0,rng.randf_range(-.41,.24),0,r*rng.randf_range(.59,1.16),i*TAU/9.+phase))
	for i in 9:
		var p:=shape[i]
		var q:=shape[(i+1)%9]
		var c:=vary(LEAVES,.66,1.19)
		face([peak,p,q],c,GLAZE)
		face([pos-U*.44,q,p],BARK,GLAZE)
		# Uneven tufts follow the downwind edge and break its silhouette.
		var angle:=TAU*(i+.5)/9.+phase
		var root:=peak.lerp(p,rng.randf_range(.18,.62))
		var lobe:=(p+q)*.5+polar(0,.28,0,r*.46,angle)
		var width:=polar(0,.036,0,r*.28,angle+PI*.5)
		var lower:=lobe-U*r*rng.randf_range(.39,.97)
		face([root,lobe-width,lobe+width],vary(c),GLAZE)
		face([lobe-width,lower,lobe+width],c,GLAZE)
		face([p,q,lower],vary(c),GLAZE)
		for j in 3:
			var leaf:=lower.lerp(p,rng.randf_range(.14,.93))
			var last:=leaf+polar(0,-r*rng.randf_range(.47,1.39),0,.22,angle+float(j))
			var edge:=width*rng.randf_range(.17,.41)
			face([leaf-edge,last,leaf+edge],vary(BARK,.77,1.49),GLAZE)
		if i%3==0:
			var wisp:=lower-U*r*.83
			face([p,lower,wisp],c,GLAZE)
			face([wisp+U*.19,wisp+width*.24,wisp-U*.38],LICHEN,GLAZE)
