extends RefCounted

# Each intact prop uses one shared mesh and one draw call. Alpha in the
# metalwork shader controls the intensity of the enamel, not transparency.
const Joinery=preload("res://signs/metalwork.gd")
const PLANK:=[Color("ad7145"),Color("995739"),Color("c38b50"),Color("885233")]
const DARK:=Color("533527")
const IRON:=Color("53616d")
const BRASS:=Color("e1b461")
const BLUE:=Color("41cbf986")
const AMBER:=Color("ff933e76")
var cache:={}

func timber(kind:String)->ArrayMesh:
	if cache.has(kind):return cache[kind]
	var m=Joinery.new()
	match kind:
		"water","oil":_cask(m,kind=="water")
		"crate":_crate(m)
		"powder","rime":_cache(m,kind=="rime")
		"crystal":m.gem(Vector3.ZERO,.063,.35,Color("98edf998"))
		"door":_door(m)
		"fence":_fence(m)
		"chip":m.box(Vector3.ZERO,Vector3(.07,.47,.092),PLANK[2])
		"hoop":m.box(Vector3.ZERO,Vector3(.072,.37,.063),IRON)
	cache[kind]=m.mesh()
	return cache[kind]

func _cask(m,water:bool):
	var color:=BLUE if water else AMBER
	for i in 12:
		var first:=TAU*(i-.484)/12.
		var last:=TAU*(i+.484)/12.
		var a:=Vector3(sin(first),0,cos(first))
		var b:=Vector3(sin(last),0,cos(last))
		var belt:=Vector3.UP*.55
		m.quad(a*.398,b*.398,b*.48+belt,a*.48+belt,PLANK[i%4])
		m.quad(a*.48+belt,b*.48+belt,b*.398+belt*2,a*.398+belt*2,PLANK[i%4])
		if i%3==0:
			var t:=TAU*i/12.
			var along:=Vector3(sin(t),0,cos(t))
			m.gem(along*.493+belt,.099,.25,color)
	m.drum(.035,.085,.426,.44,DARK,12)
	m.drum(.206,.082,.444,.456,IRON,12)
	m.drum(.505,.085,.486,.486,color,12)
	m.drum(.809,.085,.456,.444,IRON,12)
	m.drum(.997,.099,.44,.426,DARK,12)
	m.drum(1.096,.02,.419,.416,PLANK[2],12)
	m.drum(1.114,.021,.322,.313,color,12)
	m.drum(1.135,.022,.247,.24,DARK,12)
	if water:
		m.box(Vector3(0,1.157,0),Vector3(.15,.018,.15),color,Basis(Vector3.UP,PI*.25))
	else:
		for i in [-1,1]:
			m.box(Vector3(i*.074,1.157,0),Vector3(.061,.018,.29),color)
	m.drum(1.11,.065,.053,.044,BRASS,8,Vector3(.23,0,.247))

func _crate(m):
	m.box(Vector3(0,.43,0),Vector3(.92,.84,.92),DARK)
	for i in 5:
		m.box(Vector3(0,.103+i*.166,0),Vector3(.96,.156,.96),PLANK[(i+2)%4])
		m.box(Vector3((i-2)*.18,.875,0),Vector3(.17,.058,.93),PLANK[i%4])
	for s in [-1.,1.]:
		for j in [-1.,1.]:
			var x:float=s*.435
			var z:float=j*.435
			m.box(Vector3(x,.465,z),Vector3(.147,.93,.147),PLANK[2])
			for y:float in [.1,.81]:
				m.box(Vector3(x,y,z),Vector3(.169,.086,.169),IRON)
		m.beam(Vector3(-.43,.074,s*.487),Vector3(.43,.85,s*.487),.109,PLANK[2],.054)
		m.beam(Vector3(s*.487,.074,-.43),Vector3(s*.487,.85,.43),.071,PLANK[2],.117)

func _fence(m):
	for i in 7:
		var x:float=(i-3)*.28
		var h:float=.86+.09*cos(i*6.8)
		m.drum(-.095,h,.142,.118,PLANK[i%4],6,Vector3(x,0,0))
		m.drum(h-.095,.213,.119,0.,PLANK[2],6,Vector3(x,0,0))
	for s:float in [-1.,1.]:
		m.box(Vector3(0,.55,s*.119),Vector3(1.94,.145,.084),DARK)
		m.beam(Vector3(s*.645,.58,0),Vector3(s*.645,.024,s*.43),.115,PLANK[3])
		for i in [-1.,0.,1.]:m.gem(Vector3(i*.84,.546,s*.161),.036,.068,IRON)

func _door(m):
	for i in 6:
		var x:float=(i-2.5)*.228
		var h:float=1.45+.16*cos(x*2.2)
		m.box(Vector3(x,h*.5,.0),Vector3(.219,h,.15),PLANK[(i+1)%4])
	for s:float in [-1.,1.]:
		var x:float=s*.796
		m.box(Vector3(x,.934,0),Vector3(.192,1.946,.235),DARK)
		m.box(Vector3(x,1.76,0),Vector3(.236,.156,.269),IRON)
		m.drum(1.907,.155,.137,0.,BRASS,4,Vector3(x,0,0))
		for i:float in [-1.,1.]:
			m.beam(Vector3(x,.58,0),Vector3(x,.022,i*.47),.13,DARK)
		m.beam(Vector3(-.6,.38,s*.09),Vector3(.6,1.156,s*.09),.128,DARK,.077)
		for y:float in [.31,1.228]:
			m.box(Vector3(0,y,s*.083),Vector3(1.526,.122,.102),IRON)
			for j:float in [-1.,0.,1.]:m.gem(Vector3(j*.57,y,s*.14),.041,.068,BRASS)
		m.arc(Vector3(.406,.734,s*.15),.112,0,TAU,.041,BRASS,.068,12)

# Both props read from above. Copper X and a bright fuse on the powder
# crock, three hexagonal points and a frost rune on the shattered geode.
func _cache(m,rime:bool):
	var tint:=Color("9deaff90") if rime else Color("ff4a3086")
	var casing:=Color("396990") if rime else Color("91372e")
	m.drum(-.046,.23,.47,.525,DARK,8)
	m.drum(.18,.37,.49,.468,casing,8)
	m.drum(.5,.086,.519,.529,IRON,8)
	m.drum(.572,.064,.521,.496,tint,8)
	if rime:
		m.drum(.64,.12,.43,.328,Color("4bb8ea92"),8)
		for j in 3:
			var a:=TAU*j/3.+.24
			var base:=Vector3(sin(a)*.249,.0,cos(a)*.249)
			var h:=.225+.114*j
			m.drum(.57,h,.176,.151,Color("73ceef"),6,base)
			m.drum(.57+h,.266,.151,.005,tint,6,base)
		m.gem(Vector3(0,1.067,0),.191,.872,Color("b8f5ffa1"))
	else:
		m.drum(.63,.332,.49,.403,casing,8)
		m.drum(.962,.107,.416,.41,IRON,8)
		m.drum(1.034,.058,.402,.393,DARK,8)
		for side in [-1,1]:
			m.beam(Vector3(-.25,1.09,.25*side),Vector3(.25,1.09,-.25*side),.093,tint)
		m.drum(1.114,.105,.099,.085,BRASS,8)
		m.beam(Vector3(0.,1.183,0.),Vector3(.164,1.365,0.),.062,Color("f9d179"))
		m.gem(Vector3(.164,1.365,0.),.083,.177,tint)
	for i in 4:
		var a:=TAU*i/4.+PI/8.
		var v:=Vector3(sin(a),0,cos(a))
		var w:=Vector3(-v.z,0,v.x)
		for s in [-1,1]:
			m.beam(v*.465+Vector3.UP*.206+w*.129*s,v*.465+Vector3.UP*.487-w*.129*s,.057,tint)
		if rime:m.beam(v*.466+Vector3.UP*.164,v*.466+Vector3.UP*.485,.065,tint)
