extends RefCounted

const ID:=223
const REGION:=34
const KEY:=892
const TRACE:=893
const SITES:=["lana223_lana","lana223_coat","lana223_screen","lana223_bone","lana223_bellows","lana223_bowl"]
const PLACES:=[Vector2(0.,1.11),Vector2(-4.08,-1.78),Vector2(4.11,-1.52),Vector2(0.,1.1),Vector2(-2.95,3.95),Vector2(3.84,3.97)]
const SEAM:=[Vector2(-.87,-.19),Vector2(0.,.56),Vector2(.87,-.19)]
const AFTER:=[
	"Свирель в подкладке. Лана оставила адрес писаря.",
	"Под пологом остался договор с печатью Джу."
]
const SIGNS:=[
	"Под сводом стихло эхо. Лана допела до конца.",
	"Под чашей трепещет перо фамилиара. Он жив."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В храме осмотри костяную подставку между скамьями.",
		"Продли выдох мехами слева или ищи источник вздоха с чашей справа.",
		"Закрой клапан на длинном выдохе. Смотри на складки мехов.",
		"Води чашей по полу. Где перо поднимется выше всего, накрой щель.",
		"Принеси перо к костяной подставке."
	][stage(s,TRACE)]
	return [
		"Разыщи Лану между столами в трактире.",
		"Спрячь свирель в плащ слева или подслушай посыльного за правой ширмой.",
		"От синего узла слева веди нить по шву к золотому углу.",
		"От золотого угла веди нить к правому узлу. Затяни шов.",
		"Встань за левый край ширмы. Когда посыльный подойдёт, подслушай его.",
		"Перейди за правый край. Прочти оборот договора, пока посыльный рядом."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var room:="temple" if s.tracing else "inn"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	if s.tracing:return SITES[[3,4,4,5,3][stage(s,TRACE)]]
	return SITES[[0,1,1,1,2,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return ("Адрес писаря" if not side else "Договор Джу") if side>=0 else "Лана"
		1:return "Распороть шов" if n<2 else "Потянуть нить"
		2:return "За ширму"
		3:return ("Тихий свод" if not side else "Перо") if side>=0 else "Вернуть перо" if n==4 else "Подставка"
		4:return "Открыть мехи"
		_:return "Взять чашу"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["inn","temple"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="inn" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=live(s) and k==job(s)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if not active and (side<0 or i%3!=0):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=PLACES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i==0:l.sites[key].person=l.g.castbook.spawn(node,"Лана",Vector2(-.67,-.46))
			if i==2:l.sites[key].person=l.g.castbook.spawn(node,"Посыльный Джу",Vector2(-.73,-1.08))
			if i in [1,4,5]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().moving(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==it.state:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.drawn=-1.
		it.ready=false
		if i==0:
			var flute:Node3D=it.person.find_child("Relic",true,false)
			if flute:flute.visible=side!=0 and n not in [2,3]
		if i==1:
			it.part.visible=n in [2,3]
			var start:Vector2=SEAM[1 if n==3 else 0]
			it.part.position=Vector3(start.x,.11,start.y)
		if i==4:it.part.position=Vector3(0.,.42,-.38)
		if i==5:it.part.position=Vector3(0.,.08,0.)

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лана")
	l.g.save_game()
	if s.ready():s.open()

# Only a completed stitch survives a trip outside. A missed stitch can
# always be restarted on the visible knot without losing the first half.
static func sew(it:Dictionary,d:Vector2,n:int):
	var a:Vector2=SEAM[n-2]
	var b:Vector2=SEAM[n-1]
	var t:=clampf((d-a).dot(b-a)/a.distance_squared_to(b),0.,1.)
	if d.distance_to(a)<.3:it.drawn=0.
	elif d.distance_to(a.lerp(b,t))>.38 or t>it.drawn+.37 or t<it.drawn-.36:it.drawn=-1.
	elif it.drawn>=0.:it.drawn=maxf(it.drawn,t)
	var at:=a.lerp(b,maxf(0.,it.drawn))
	it.part.position=Vector3(at.x,.12,at.y)
	it.ready=it.drawn>.8 and d.distance_to(b)<.31
	it.title=("Стежок" if n==2 else "Затянуть") if it.ready else "Веди нить" if it.drawn>=0. else "Вернись к узлу"

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n<2 or (s.tracing and n==4):return
	var i:=n+2 if s.tracing else 1 if n<=3 else 2
	if not l.sites.has(SITES[i]):return
	var it:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-it.pos
	it.age=fmod(it.age+dt,6.)
	match i:
		1:sew(it,d,n)
		2:
			var x:=clampf(-1.58*cos(it.age*TAU/6.),-1.,1.)*.79
			it.person.position.x=x
			var want:=-.79 if n==4 else .79
			var hidden:=d.distance_to(Vector2(want,0.))<.44
			it.ready=hidden and absf(x-want)<.18
			it.title=("Слушать" if n==4 else "Читать") if it.ready else "Ждать" if hidden else "Влево" if n==4 else "Вправо"
		4:
			var size:=sin(PI*it.age/2.)*.32 if it.age<2. else sin(PI*(it.age-2.)/4.)
			it.part.scale.y=.45+size*1.8
			it.ready=size>.58 and it.age>4.
			it.title="Закрыть клапан" if it.ready else "Короткий вдох" if it.age<2. else "Набор воздуха" if it.age<4. else "Мехи пусты"
		5:
			var at:=d.limit_length(1.09)
			var strength:=clampf(1.-at.distance_to(Vector2(-.69,.61))/1.68,0.,1.)
			it.part.position=Vector3(at.x,.09+strength*.65,at.y-.34)
			it.ready=strength>.79 and d.length()<1.25
			it.title="Накрыть щель" if it.ready else "Перо дрожит" if strength>.45 else "Тихо"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var k:=KEY if i<3 else TRACE
	if l.kind!=("inn" if k==KEY else "temple"):return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	if i in [0,3] and n==0:advance(l,1)
	elif n==1 and i in [1,2,4,5]:advance(l,[0,2,4,0,2,3][i])
	elif i==3 and n==4:finish_job(l,1)
	elif i==1 and n in [2,3] and it.ready:
		if n==2:advance(l,3)
		else:finish_job(l,0)
	elif i==2 and n in [4,5] and it.ready:
		if n==4:advance(l,5)
		else:finish_job(l,1)
	elif i==4 and n==2 and it.ready:finish_job(l,0)
	elif i==5 and n==3 and it.ready:advance(l,4)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func feather(x:float,y:float,z:float):
		rod(Vector3(x,y,z),Vector3(x+.32,y+.71,z),.028,IVORY,WOOD)
		for j in 6:
			var a:=Vector3(x+.05*j,y+.13+.086*j,z)
			for d:float in S:rod(a,a+Vector3(.04+.14*d,.19,.01),.056,WATER_BLUE if d>0 else SNOW,CLOTH,5,.011)

	func moving(i:int)->Mesh:
		match i:
			1:
				rod(Vector3(0.,0.,0.),Vector3(.13,.65,0.),.036,IVORY,METAL)
				jewel(.13,.64,0.,.086,FIRE,GLASS)
			4:
				for j in 4:
					ring(0.,0.,j*.14,.38,j*.14+.07,.49,ROSE,CLOTH)
					ring(0.,0.,j*.14+.07,.49,j*.14+.14,.38,BEAM,CLOTH)
				band(0.,0.,.56,.43,.065,BRASS,METAL)
				jewel(0.,.64,0.,.123,WATER_BLUE,GLASS)
			5:
				ring(0.,0.,0.,.14,.22,.39,BRASS,METAL)
				band(0.,0.,.22,.38,.02,WATER_BLUE,GLASS)
				feather(-.08,.24,0.)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2230+i
		match i:
			0:
				band(.41,-.49,.04,.43,.75,BEAM,WOOD)
				band(.41,-.49,.79,.47,.075,OAK,WOOD)
				if side==0:box(.41,.89,-.49,.48,.047,.46,IVORY,CLOTH)
				elif side==1:
					rod(Vector3(.2,.94,-.49),Vector3(.73,.94,-.49),.102,IVORY,CLOTH,8)
					jewel(.41,1.01,-.49,.093,ROSE)
				else:
					band(.41,-.49,.88,.13,.22,BRASS,METAL)
					feather(.41,1.11,-.49)
			1:
				# Brass loops are the actual steering targets.
				box(0.,.043,.15,2.13,.053,1.18,Color("315883"),CLOTH)
				for j in 3:
					var q:Vector2=SEAM[j]
					band(q.x,q.y,.076,.198,.028,BRASS if j==1 else WATER_BLUE,GLASS)
					if j:
						var p:Vector2=SEAM[j-1]
						rod(Vector3(p.x,.089,p.y),Vector3(q.x,.089,q.y),.042,BRASS if n==3 and j==1 else IVORY,CLOTH)
				if n in [2,3]:
					rod(Vector3(-.58,.13,-.24),Vector3(.58,.13,-.24),.067,IVORY,WOOD,9)
					for j in 6:jewel(-.37+.145*j,.19,-.24,.03,SOOT)
			2:
				for d:float in S:
					var x:=.81*d
					box(x,1.,-.55,.074,2.,.073,BRASS,METAL)
					band(x,0.,.044,.31,.04,WATER_BLUE,GLASS)
					jewel(x,2.02,-.55,.11,BRASS)
				box(0.,.96,-.55,1.62,1.73,.067,Color("3d3769"),CLOTH)
				for j in 5:box(-.66+.33*j,.95,-.5,.048,1.72,.04,BRASS,CLOTH)
			3:
				band(0.,-.5,.035,.55,.26,IRON,METAL)
				ring(0.,-.5,.28,.39,.82,.17,IVORY,STONE)
				band(0.,-.5,.8,.45,.08,BRASS,METAL)
				if side==1:feather(0.,.9,-.5)
				else:
					for j in 6:
						var h:=.29+.12*j
						rod(Vector3(-.33+.13*j,.87,-.5),Vector3(-.33+.13*j,.87+h,-.5),.068,IVORY if side<0 else WATER_BLUE,WOOD,8)
			4:
				band(0.,-.38,.02,.6,.38,OAK,WOOD)
				rod(Vector3(.36,.24,-.38),Vector3(.95,.88,-.38),.079,BRASS,METAL,8,.17)
			5:
				band(0.,0.,.025,1.09,.028,IRON,METAL)
				for j in 8:
					var p:=Vector2.from_angle(j*PI/4.)*.91
					band(p.x,p.y,.058,.18,.04,BRASS,METAL)
		return finish()
