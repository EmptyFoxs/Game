extends "res://hunt/sculpt.gd"

# Additional species share limb solvers with the salt crab and the ice wolf.
# Replacing *meshes* leaves their articulated contact transforms in use.
const BARK := Color("593129")
const CHEST := Color("ab6633")
const WINE := Color("562228")
const HIDE := Color("6b4338")
const MANE := Color("271a22")
const IVORY := Color("e5d6a2")
const IRIS := Color("ffd365")
const HORN := Color("bd8b46")
const PALE := Color("eaad64")
const LEAF := Color("62d686")
const BLUE := Color("163243")
const JADE := Color("05c7bd")
const PLATE := Color("4c354b")
const COAL := Color("141224")
const AMBER := Color("e97723")

# Every geometry key is shared by all members of that species.
func swap(node, key:String, recipe:Callable) -> void:
	var shape:=part(node,"Wild"+key,recipe)
	node.mesh=shape.mesh
	shape.free()

func equip(f:Dictionary, skin:String, regal:bool) -> void:
	var c=f.node.creature
	if skin=="sting":
		swap(c._trunk,"Scorpion",chitin)
		c._height=.535
		c._stride=1.36
		c._tail=part(c._trunk,"WildVenom",venom)
		c._tail.position=Vector3(0,.068,.542)
		for arm in c._limbs:
			var key:=str(arm[0])
			swap(arm[3],"Scissor"+key,claw.bind(arm[0]))
			swap(arm[4],"Barb"+key,barb.bind(arm[0]))
			swap(arm[1],"ChitinArm",shin.bind(COAL))
			swap(arm[2],"ChitinArm",shin.bind(COAL))
		for pair in c._legs:
			swap(pair[5],"ChitinArm",shin.bind(COAL))
			swap(pair[6],"ScorpionHeel",thorn)
	elif skin=="stag" or skin=="boar":
		var deer:=skin=="stag"
		c._height=1.06 if deer else .72
		c._stride=1.68 if deer else 1.24
		swap(c._trunk,skin+"Body",trunk.bind(deer))
		swap(c._head,skin+"Skull",muzzle.bind(deer))
		swap(c._jaw,skin+"Lip",lip.bind(deer))
		swap(c._tail,skin+"Tail",tuft.bind(deer))
		c._jaw.position=Vector3(0,.04 if deer else -.327,-.119)
		c._tail.position=Vector3(0,.183,.522)
		c._base=Vector3(0,.095 if deer else -.284,-.15)
		c._end=Vector3(.158,.304 if deer else -.217,-.515)
		for pair in c._legs:
			pair[3]=.573 if deer else .393
			swap(pair[5],skin+"Hip",hip.bind(deer))
			swap(pair[6],skin+"Shin",shin.bind(CHEST if deer else HIDE))
			swap(pair[7],"SplitHoof",hoof)
	if regal:
		if c:
			part(c._trunk,"WildRuby" if f.kind=="boss" else "WildSun",seal.bind(f.kind=="boss"))
		else:
			var anchor:=BoneAttachment3D.new()
			f.node._rig.add_child(anchor)
			anchor.bone_name="chest"
			var pennant:=part(anchor,"WildFlag" if f.kind=="boss" else "WildBadge",badge.bind(f.kind=="boss"))
			pennant.transform=f.node._rig.get_bone_global_rest(anchor.bone_idx).affine_inverse()
	if c:
		c._surfaces=c.find_children("*","MeshInstance3D",true,false)
		c.update(0.,"idle",0.)

func sting_pose(f):
	var t:float=1.-f.wind/f.duration if f.wind>0 else 0.
	var c=f.node.creature
	var raise:=smoothstep(.06,.38,t)
	var strike:=smoothstep(.47,.67,t)*(1.-smoothstep(.7,1.,t))
	c._tail.rotation=Vector3(.08*sin(f.clock*3)+.27*raise*(1.-t)-.73*strike,.147*sin(f.clock*2.),.05)

func trunk(deer:bool) -> void:
	var hide:=CHEST if deer else HIDE
	var dark:=BARK if deer else MANE
	var coat:=Vector3(.278,.315,.628) if deer else Vector3(.375,.406,.662)
	oval(Vector3.ZERO,coat,hide,.28,0.,12,.08)
	oval(Vector3(0,.005,.35),Vector3(coat.x*.98,coat.y*.96,.323),hide,.28)
	oval(Vector3(0,.034,-.315),Vector3(coat.x*1.12,coat.y*1.19,.42),dark,.29)
	oval(Vector3(0,.020,-.384),Vector3(coat.x*1.07,coat.y*.94,.388),hide,.22)
	shaft(Vector3(0,.072,-.348),Vector3(0,.509 if deer else .203,-.581),.301,.171,hide,.26)
	oval(Vector3(0,-.157,-.057),Vector3(coat.x*.81,.162,.502),PALE if deer else BARK,.19)
	for s in [-1.,1.]:
		for i in 6:
			var p:=Vector3(s*(coat.x-.03),.169-.052*i,-.41)
			fang(p,p+Vector3(s*.088,.064-.042*i,.239),.1,dark,.0,.35)
		for i in 5:
			var p:=Vector3(s*coat.x*.939,.132-.107*(i%2),-.117+.121*i)
			if deer:oval(p,Vector3(.024,.043,.058),IVORY,.2,.04,6)
			else:fang(p,p+Vector3(.062*s,-.193,.064),.087,CHEST,0.,.42)
	for i in 9:
		var p:=Vector3(0,coat.y*1.078-.018*i,-.507+.109*i)
		fang(p,p+Vector3(0,(.156 if deer else .244)-.013*i,.219),.095,dark,.0,.32,7)
		if not deer:fang(p+Vector3(.029,.03,0),p+Vector3(-.018,.289-.012*i,.205),.039,PALE,.0,.31)

func muzzle(deer:bool) -> void:
	var h:=.274 if deer else -.121
	var base:=Vector3(0,h,0)
	var hide:=CHEST if deer else HIDE
	oval(base,Vector3(.216,.255,.278),hide,.31,0.,11)
	shaft(base+Vector3(0,.007,-.048),base+Vector3(0,-.138,-.452),.187,.096 if deer else .14,hide,.23)
	oval(base+Vector3(0,-.136,-.436),Vector3(.118 if deer else .151,.113,.074),MANE if deer else WINE,.26)
	for s in [-1.,1.]:
		for j in 3:
			var hair:=base+Vector3(s*.159,.113-.079*j,-.062)
			fang(hair,hair+Vector3(.091*s,-.091,.163),.083,PALE if deer else BARK,.0,.51)
			if not deer:
				var bristle:=Vector3(s*(.021+.032*j),.133,-.072+.018*j)
				fang(bristle,bristle+Vector3(s*.031,.169,.162),.045,MANE,.0,.64)
		var eye:=base+Vector3(s*.172,.018,-.133)
		oval(eye,Vector3(.058,.048,.045),MANE)
		oval(eye+Vector3(s*.025,.005,-.032),Vector3(.041,.032,.029),LEAF if deer else IRIS,.2,.97)
		oval(base+Vector3(s*.053,-.119,-.495),Vector3(.032,.036,.012),COAL,.21,0.,6)
		shaft(base+Vector3(s*.089,.093,-.126),base+Vector3(s*.24,.046,-.057),.071,.041,BARK)
		var pin:=base+Vector3(s*.143,.138,.049)
		var tip:=pin+Vector3(s*.191,.19,.147)
		fang(pin,tip,.097,BARK,.0,.34)
		fang(pin+Vector3(0,.04,-.061),tip,.068,PALE,.0,.33)
		if deer:
			var foot:=base+Vector3(s*.109,.201,-.047)
			var bend:=foot+Vector3(s*.22,.207,-.064)
			var last:=bend+Vector3(s*.124,.179,.208)
			shaft(foot,bend,.062,.047,HORN,.4)
			shaft(bend,last,.049,.043,HORN,.4)
			fang(last,last+Vector3(s*.014,.281,.14),.049,IVORY,.13)
			for k in 4:
				var root:=bend.lerp(last,k*.29)
				var end:=root+Vector3(s*(.161-.063*k),.208+.05*k,-.152+.018*k)
				shaft(root,root.lerp(end,.53),.041,.033,HORN)
				fang(root.lerp(end,.48),end,.034,IVORY,.12)
				oval(root+Vector3(0,-.085,.024),Vector3(.031,.051,.035),LEAF,.4,.65,6)
		else:
			var foot:=base+Vector3(s*.102,-.207,-.296)
			var mid:=foot+Vector3(s*.152,-.013,-.118)
			var last:=mid+Vector3(s*.043,.154,-.065)
			shaft(foot,mid,.089,.059,HORN)
			shaft(mid,last,.066,.049,IVORY,.24)
			fang(last,last+Vector3(-.057*s,.18,-.021),.052,IVORY,.04,.3)
			shaft(foot,foot.lerp(mid,.53),.094,.088,AMBER,.14)
			fang(base+Vector3(s*.12,-.132,-.252),mid+Vector3(s*.086,.221,.039),.065,PALE)
	shaft(base+Vector3(0,.173,-.08),base+Vector3(0,.024,-.295),.052,.031,IVORY,.48,.06)

func lip(deer:bool):
	oval(Vector3(0.,-.017,-.115),Vector3(.108,.076,.181),IVORY if deer else BARK)
func hip(deer:bool):
	var r:=.126 if deer else .174
	shaft(Vector3(0,-.12,0),Vector3.UP,r,.078,CHEST if deer else HIDE,.27)
	oval(Vector3(0,.098,0),Vector3(r*1.08,.379,r*1.01),CHEST if deer else HIDE,.38)
func shin(c:Color):
	shaft(Vector3(0,-.06,0),Vector3.UP,.086,.055,c,.27)
	shaft(Vector3(0,.65,0),Vector3.UP,.068,.048,MANE)
	shaft(Vector3(0,.598,0),Vector3(0,.685,0),.074,.065,HORN)
func hoof():
	for s in [-1,1]:
		oval(Vector3(.041*s,-.012,-.014),Vector3(.049,.073,.119),MANE,.51,0.,6)
func tuft(deer:bool):
	shaft(Vector3.ZERO,Vector3(0,.023,.174),.076,.042,IVORY if deer else MANE,.23)
	fang(Vector3(0,.027,.154),Vector3(0.,.045 if deer else -.133,.328),.087,IVORY if deer else BARK)

func chitin():
	oval(Vector3.ZERO,Vector3(.438,.246,.699),COAL,.31)
	for i in 6:
		var p:=Vector3(0,.083,-.297+i*.162)
		var r:=.433-.013*i
		oval(p,Vector3(r,.224,.165),PLATE if i%2 else BLUE,.4)
		oval(p+Vector3(0,-.043,.016),Vector3(r*1.044,.106,.129),HORN,.31)
		fang(p+Vector3(0,.18,0),p+Vector3(0,.379,.078),.068,AMBER,.52)
		for s in [-1.,1.]:
			fang(p+Vector3(.339*s,.006,0),p+Vector3(.556*s,.086,.119),.095,COAL)
	for s in [-1.,1.]:
		for j in 3:
			var p:=Vector3(s*(.117+.081*j),.076,-.561+.065*j)
			oval(p,Vector3(.084,.092,.081),COAL,.24)
			oval(p+Vector3(0,.04,-.047),Vector3(.061,.049,.052),JADE,.15,.94)
		fang(Vector3(s*.125,-.054,-.51),Vector3(.024*s,-.137,-.819),.069,AMBER)

func claw(s:float):
	oval(Vector3.ZERO,Vector3(.221,.167,.211),PLATE,.52)
	shaft(Vector3.ZERO,Vector3(.141*s,0,-.206),.135,.069,BLUE)
	fang(Vector3(.141*s,0,-.204),Vector3(-.047*s,.012,-.543),.082,AMBER,.29)
	fang(Vector3(s*.151,.083,.01),Vector3(s*.264,.184,.259),.089,HORN)
func barb(s:float):
	fang(Vector3(-.09*s,0,0),Vector3(.026*s,.05,-.342),.081,AMBER,.36)
func thorn():
	shaft(Vector3.ZERO,Vector3(0,.592,0),.086,.059,PLATE)
	fang(Vector3(0,.408,0),Vector3.UP,.079,HORN)
func venom():
	var p:=Vector3.ZERO
	for i in 7:
		var a:=.16+.407*i
		var q:=p+Vector3(0,sin(a),cos(a))*.233
		shaft(p,p.lerp(q,.61),.086,.093,HORN,.44)
		oval(p.lerp(q,.63),Vector3(.141,.143,.152),PLATE,.45)
		p=q
	var tip:=p+Vector3(0,-.009,-.296)
	shaft(p,tip,.118,.128,BLUE,.31)
	oval(tip,Vector3(.149,.141,.182),JADE,.41,.62)
	fang(tip,tip+Vector3(0,-.276,-.236),.087,IVORY,.27)
func seal(boss:bool):
	for s in [-1.,1.]:
		var p:=Vector3(.251*s,.296,.028)
		oval(p,Vector3(.134,.147,.233),HORN,.5)
		fang(p,p+Vector3(.269*s,.32,-.047),.093,IRIS,.23)
		if boss:fang(p,p+Vector3(.19*s,.444,.228),.097,AMBER,.27)
		var pin:=p+Vector3(s*.078,.033,-.126)
		oval(pin,Vector3(.092,.086,.084),AMBER if boss else JADE,.18,.75)
		shaft(p,p+Vector3(.188*s,-.193,.171),.101,.07,HORN,.41)
func badge(boss:bool):
	for s in [-1.,1.]:
		var p:=Vector3(.246*s,1.493,.03)
		oval(p,Vector3(.227,.138,.158),HORN,.42)
		var q:=p+Vector3(s*.153,.102,.016)
		oval(q,Vector3(.095,.076,.084),AMBER if boss else JADE,.23,.69)
		for j in 3:
			var a:=p+Vector3(s*j*.058,.049,-.096+.051*j)
			fang(a,a+Vector3(s*.119,.271-.044*j,-.116),.063,IVORY,.09)
