extends "res://wild/places/atelier.gd"

# The two bays on either side of the work aisle replace existing models.
# Column pairs are workshop fittings and stores, in Wards.LIST order.
const RACKS=[
	["bell","press",   "jar","cloth"],     # painters
	["pikes","wheel",  "timber","pikes"],
	["pikes","shield", "shield","pikes"],
	["press","bell",   "jar","scale"],
	["wheel","timber", "herb","jar"],
	["timber","bell",  "timber","herb"],
	["still","prism",  "prism","still"],
	["wheel","scale",  "cloth","wheel"],   # caravan crossroads
	["timber","pikes", "pikes","timber"],
	["anchor","scale", "jar","anchor"],
	["kiln","jar",     "jar","kiln"],
	["shield","wheel", "timber","shield"],
	["press","scale",  "scale","press"],   # Eldorado
	["prism","press",  "prism","scale"],
	["anchor","bell",  "scale","jar"],
	["prism","pikes",  "cloth","prism"],
	["bell","prism",   "bell","jar"],
	["wheel","shield", "herb","timber"],
	["bell","still",   "cloth","bell"],
	["shield","pikes", "pikes","shield"],
	["still","scale",  "still","scale"],
	["anchor","wheel", "anchor","cloth"],  # fishing quarter
	["wheel","anchor", "anchor","timber"],
	["press","prism",  "scale","prism"],
	["timber","anchor","herb","anchor"],
	["pikes","press",  "shield","press"],
	["kiln","anchor",  "anchor","kiln"],
	["press","cage",   "cage","jar"],
	["wheel","bell",   "cloth","herb"],
	["press","timber", "timber","prism"],
	["kiln","pikes",   "cage","pikes"],
	["shield","bell",  "shield","bell"],
	["still","timber", "herb","still"],
	["prism","bell",   "prism","herb"],
	["cage","shield",  "cage","shield"],
	["bell","kiln",    "bell","scale"]
]

static func bay(kind:String,entry:Array)->int:
	if kind=="forge":
		if entry[0]=="ore_pile" and entry[2]<0.:return 0
		if entry[0]=="grind":return 1
	if kind=="cellar":
		if entry[0]=="stock" and entry[1]>-4. and entry[1]<0.:return 2
		if entry[0]=="kegs" and entry[2]>-2. and entry[2]<0.:return 3
	return -1

var enamel:Color
var edge:Color
var beam:Color

func build(id:int,slot:int,colours:Array)->ArrayMesh:
	enamel=Color(colours[1])
	beam=Color(colours[2]).lerp(OAK,.47)
	edge=Color(colours[3]).lerp(IVORY,.24)
	rng.seed=1059+id*17+slot
	# The narrowest original bay is the grindstone, 1.73 by 1.62 m.
	# Turn toward the aisle rather than facing the rear wall.
	start(Vector3.ZERO,.19 if slot%2==0 else -.19,[1.05,.91,1.02,1.08][slot])
	match RACKS[id][slot]:
		"wheel":_wheel()
		"anchor":_anchor()
		"bell":_bell()
		"press":_press()
		"prism":_prism()
		"pikes":_pikes()
		"shield":_shields()
		"scale":_balance()
		"timber":_logs()
		"jar":_pottery()
		"kiln":_kiln()
		"cloth":_cloth()
		"herb":_dry()
		"cage":_cage()
		"still":_still()
	return finish()

func _posts(h:float):
	for sign_x in S:
		var x:float=sign_x*.626
		box(x,.08,0,.212,.16,1.14,beam,WOOD)
		box(x,h*.5,0,.14,h,.156,beam,WOOD)
		rod(Vector3(x,.123,.485),Vector3(x,.71,0),.07,OAK,WOOD)
		box(x,h-.17,0,.173,.148,.183,BRONZE,METAL)
	box(0,h,0,1.46,.136,.174,beam,WOOD)

func _wheel():
	# Iron tyre on a wooden cartwheel. A separate, thick hub holds the axle.
	for s in S:box(s*.37,.14,0,.23,.28,.79,beam,WOOD)
	var hub:=Vector3(0,.83,0)
	for j in 12:
		var a:=TAU*j/12.
		var b:=TAU*(j+1)/12.
		var p:=Vector3(sin(a),cos(a),0)
		var q:=Vector3(sin(b),cos(b),0)
		rod(hub,hub+.635*p,.046,OAK,WOOD,5)
		rod(hub+.63*p,hub+.63*q,.091,beam,WOOD,6)
		rod(hub+.699*p,hub+.699*q,.042,IRON,METAL,5)
	rod(hub-Vector3.BACK*.23,hub+Vector3.BACK*.23,.184,BRONZE,METAL,10)
	jewel(0,.83,.225,.135,edge)

func _anchor():
	_posts(2.19)
	box(0,1.08,.157,.148,1.38,.17,IRON,METAL)
	box(0,1.58,.161,1.122,.16,.177,BRONZE,METAL)
	for s in S:
		var tip:=Vector3(.535*s,.758,.16)
		rod(Vector3(0,.414,.16),tip,.114,IRON,METAL,7,.078)
		rod(tip-Vector3.UP*.062,tip+Vector3.UP*.328,.181,edge,METAL,4,0.)
	for i in 10:
		var a:=TAU*i/10.
		var b:=TAU*(i+1)/10.
		rod(Vector3(.176*sin(a),1.936+.176*cos(a),.16),Vector3(.176*sin(b),1.936+.176*cos(b),.16),.046,BRASS,METAL,5)
	rod(Vector3(0,2.05,.16),Vector3(0,2.19,0),.052,OAK)

func _bell():
	_posts(1.93)
	# Flared lip, moulding, cast crown and clapper.
	ring(0,0,.55,.534,.69,.417,BRONZE,METAL,14)
	band(0,0,.528,.548,.053,BRASS,METAL,14)
	ring(0,0,.69,.417,1.426,.286,BRONZE,METAL,14)
	for y in [.79,1.27]:band(0,0,y,.557-.175*y,.054,BRASS,METAL,14)
	ring(0,0,1.426,.286,1.57,.173,BRONZE,METAL,14)
	box(0,1.725,0,.171,.38,.174,IRON,METAL)
	rod(Vector3(0,.54,0),Vector3(0,.38,.05),.041,IRON,METAL)
	jewel(0,.337,.05,.105,BRASS)

func _press():
	_posts(2.35)
	box(0,.214,0,1.27,.405,.753,IRON,METAL)
	for i in 4:box(0,.452+i*.105,0,.875-i*.085,.106,.497,BRONZE if i%2 else OAK,WOOD)
	box(0,1.175,0,1.128,.271,.485,BRONZE,METAL)
	band(0,0,1.293,.11,1.381,IRON,METAL,9)
	for j in 6:band(0,0,1.37+.149*j,.17,.053,BRASS,METAL,9)
	box(0,2.554,0,1.157,.081,.091,OAK,WOOD)
	for s in S:jewel(.583*s,2.554,0,.113,enamel)

func _prism():
	band(0,0,0,.587,.278,SOOT,STONE,8)
	for i in 6:
		var p:=polar(0,.24,0,.372,i*TAU/6.)
		var q:=p*1.42+Vector3.UP*(.61+.293*(i%3))
		rod(p,q,.175,edge if i%2 else enamel,GLASS,5)
		rod(q,q+Vector3.UP*.44,.175,SNOW.lerp(edge,.61),GLASS,5,0.)
	ring(0,0,.261,.23,1.848,.174,edge,GLASS,6)
	ring(0,0,1.848,.174,2.279,0.,SNOW,GLASS,6)

func _pikes():
	box(0,.138,0,1.33,.262,.77,beam,WOOD)
	box(0,.936,0,1.26,.15,.26,enamel,WOOD)
	for i in 5:
		var x:float=(i-2)*.272
		var h:float=2.231-absf(x)*.848
		band(x,0,.249,.053,h-.249,OAK,WOOD,6)
		band(x,0,h-.104,.084,.126,BRASS,METAL,6)
		rod(Vector3(x,h,0),Vector3(x,h+.562,0),.14,edge,METAL,4,0.)

func _shields():
	_posts(1.464)
	for i in 2:
		var x:float=-.25+.49*i
		var y:float=.659+.536*i
		var z:float=.279-.14*i
		rod(Vector3(x,y,z-.102),Vector3(x,y,z),.429,BRASS,METAL,12)
		rod(Vector3(x,y,z),Vector3(x,y,z+.022),.429,enamel if i else beam,METAL,12,0.)
		jewel(x,y,z+.042,.174,edge)
		trim(x,y,z+.062,.434,.66,BRASS)

func _balance():
	box(0,.25,0,1.398,.5,.837,beam,WOOD)
	band(0,0,.506,.078,1.52,BRASS,METAL,7)
	jewel(0,2.073,0,.121,edge)
	for s in S:
		var p:=Vector3(.469*s,1.879+s*.168,0)
		rod(Vector3(0,1.879,0),p,.052,BRASS,METAL,6)
		for j in 3:rod(p,polar(p.x,p.y-.747,0,.232,j*TAU/3.),.018,IRON,METAL)
		ring(p.x,0,p.y-.84,.121,p.y-.747,.235,BRONZE,METAL,9)
		band(p.x,0,p.y-.746,.223,.026,BRASS,METAL,9)
		for i in (1 if s>0 else 3):band(p.x,0,p.y-.72+i*.106,.16,.106,enamel,METAL,8)

func _logs():
	for s in S:box(.571*s,.289,0,.155,.574,1.11,beam,WOOD)
	for j in 3:
		for i in 3-j:
			var x:float=.437*(i+.5*j-1.)
			var y:=.226+j*.383
			rod(Vector3(x,y,-.594),Vector3(x,y,.594),.229,vary(beam),WOOD,9)
			rod(Vector3(x,y,.593),Vector3(x,y,.601),.217,IVORY.lerp(OAK,.41),WOOD,9,0.)
			jewel(x,y,.601,.086,OAK,WOOD)

func _pottery():
	for i in 3:
		var x:float=(i-1)*.419
		var z:=.267 if i==1 else -.212
		var h:float=1.26+.377*i
		var c:=enamel if i==1 else OAK
		ring(x,z,0,.172,.451*h,.305,c,TILE,10)
		ring(x,z,.451*h,.305,.738*h,.263,c,TILE,10)
		ring(x,z,.738*h,.263,.937*h,.111,c,TILE,10)
		band(x,z,.611*h,.296,.063,edge,TILE,10)
		band(x,z,.937*h,.157,.108,BRONZE,METAL,9)
		band(x,z,.937*h+.108,.108,.009,SOOT,STONE,9)

func _kiln():
	band(0,0,.012,.655,.762,SOOT,STONE,12)
	ring(0,0,.772,.655,1.48,.392,BRONZE,STONE,12)
	band(0,0,1.481,.401,.093,IRON,METAL,12)
	band(0,0,1.574,.259,.51,BRONZE,STONE,10)
	band(0,0,2.087,.307,.109,IRON,METAL,10)
	band(0,0,2.198,.217,.01,DARK,STONE,10)
	box(0,.401,.613,.517,.484,.081,IRON,METAL)
	for j in 4:box((j-1.5)*.113,.387,.659,.053,.282,.046,FIRE,TILE)

func _cloth():
	for j in 3:
		for i in 3-j:
			var x:=.475*(i+j*.5-1.)
			var y:=.25+.422*j
			rod(Vector3(x,y,-.515),Vector3(x,y,.515),.248,[enamel,beam,edge][(i+j)%3],CLOTH,10)
			rod(Vector3(x,y,.515),Vector3(x,y,.52),.229,IVORY,CLOTH,10,0.)
			jewel(x,y,.527,.084,SOOT,WOOD)
			for s in S:rod(Vector3(x,y,.358*s-.058),Vector3(x,y,.358*s+.018),.255,BRASS,METAL,10)

func _dry():
	_posts(1.622)
	for i in 5:
		var x:float=(i-2)*.244
		var y:=1.32-.122*(i%3)
		rod(Vector3(x,1.619,0),Vector3(x,y,0),.034,OAK)
		for j in 5:
			var p:=polar(x,y-.351,0,.116,TAU*j/5.)
			rod(Vector3(x,y,0),p,.026,PINE,CLOTH,4,.076)
			jewel(p.x,p.y,p.z,.082,edge if i%2 else FIRE,CLOTH)

func _cage():
	for y in [0.,1.259]:band(0,0,y,.639,.12,beam,WOOD,10)
	for j in 10:
		var p:=polar(0,.087,0,.591,j*TAU/10.)
		rod(p,p+Vector3.UP*1.231,.044,IRON,METAL,6)
		rod(p+Vector3.UP*1.231,Vector3(0,1.939,0),.04,BRONZE,METAL,6)
	jewel(0,1.939,0,.129,BRASS)

func _still():
	band(-.19,0,0,.435,.321,SOOT,STONE,12)
	ring(-.19,0,.32,.396,.874,.519,BRONZE,METAL,12)
	ring(-.19,0,.874,.519,1.409,.149,BRONZE,METAL,12)
	band(-.19,0,1.409,.156,.232,BRASS,METAL,9)
	rod(Vector3(-.19,1.59,0),Vector3(.466,1.431,0),.058,BRASS,METAL,7)
	band(.466,0,0,.192,.416,edge,TILE,9)
	var p:=Vector3(.466,1.431,0)
	for j in 25:
		var q:=polar(.466,1.4-.038*j,0,.135,j*TAU/8.)
		rod(p,q,.036,BRASS,METAL,6)
		p=q
