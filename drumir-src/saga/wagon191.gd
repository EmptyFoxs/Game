extends RefCounted

const ID:=191
const REGION:=35
const KEY:=764
const TRACE:=765
const SITES:=["wagon191_box","wagon191_line","wagon191_seats","wagon191_knife","wagon191_book","wagon191_bale"]
const POINTS:=[Vector2(-2.1,3.5),Vector2(2.1,3.5),Vector2(0.,1.1),Vector2(-3.94,1.84),Vector2(5.68,-2.73),Vector2(0.,3.37)]
const AFTER:=[
	"Тяжёлая пара под лавкой, лёгкая сумка сбоку. Двое путников сели рядом с раненым возницей.",
	"Багаж поднят в сетке над повозкой. Возница вытянул больную ногу, а рядом поместились оба путника."
]
const SIGNS:=[
	"Мира сняла с лекарств детский жетон. Теперь лёгкую сумку можно сразу отдать ей.",
	"По насечкам возница нашёл бирку лекарств. Он поможет придержать грузовую сетку."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:
		return [
			"В доме возницы возьми нож для шнурка или сверь бирки в описи.",
			"На тюке с лекарствами подрежь шнурок жетона.",
			"Верни жетон Мире у ножа. Лекарства останутся в обозе.",
			"На печати тюка две насечки. В описи одна. Листай до совпадения.",
			"В описи три насечки. На тюке две. Листай дальше.",
			"Две насечки! Сверь номер с печатью на тюке."
		][stage(s,TRACE)]
	return [
		"Из девятнадцати пассажиров двое на руках. Освободи три места. Сними сумки с лавки либо размотай сетку справа.",
		"В руках две связанные сумки. Отнеси их в длинный ящик слева.",
		"Сними с лавки последнюю сумку.",
		"Положи лёгкую сумку в корзину у лебёдки справа.",
		"Все три места свободны. Посади у лавки двух путников и раненого.",
		"Встань у лавки, затем тяни канат по прямой к лебёдке. Если сорвался, вернись к лавке.",
		"Сетка удерживает груз. У лавки усади возницу и двух путников."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	var dest:="house" if s.tracing else "inn"
	if l.kind=="city":return dest
	if l.kind!=dest:return "exit"
	if s.tracing:return SITES[[3,5,3,4,4,5][stage(s,TRACE)]]
	if stage(s)==5 and l.sites.has(SITES[2]) and l.sites[SITES[2]].get("hauling",false):return SITES[1]
	return SITES[[2,0,2,1,2,2,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Убрать пару" if n==1 else "Длинный ящик"
		1:return "Корзина" if n in [1,2,3,4] or side==0 else ("Лебёдка" if n>=5 or side==1 else "Размотать сетку")
		2:return "Три пассажира" if side>=0 else ["Снять сумки","Лавка","Взять сумку","Лавка","Посадить троих","Тянуть сетку","Посадить троих"][n]
		3:return "Вернуть жетон" if n==2 else ("Взять нож" if side<0 else "Мира")
		4:return ["Опись","Опись","Опись","Бирка I","Бирка III","Бирка II"][n]
		_:return "Лекарства" if side>=0 else ("Подрезать шнурок" if n==1 else "Печать II")

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["inn","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="inn" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.position=Vector3(POINTS[i].x,0.,POINTS[i].y)
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(part)
			l.sites[key]={"node":part,"pos":POINTS[i],"key":key,"state":-1}
			if i==2:
				var net:=MeshInstance3D.new()
				net.mesh=Art.new().net()
				net.material_override=part.material_override
				net.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				part.add_child(net)
				l.sites[key].net=net
			if i==3:
				var person:Node3D=l.streets._actor("citizen",POINTS[i]+Vector2(-.7,-.5),.77)
				person.reparent(part)
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.node.mesh=Art.new().build(i,n,side)
		item.title=title(i,n,side)
		if i==2:
			item.hauling=false
			item.net.visible=n>=5 or side==1
			item.net.position.y=.75 if n==5 else 1.93

static func change(l,n:int):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Мира")
	l.g.save_game()
	if s.ready():s.open()

# Only the tied net is durable. Loading a loose one returns it to the bench.
static func tick(l,_dt:float):
	if not l.active or l.region!=REGION or l.kind!="inn" or l.g.page!="" or not l.sites.has(SITES[2]):return
	var s=l.g.saga
	if not live(s) or s.tracing or stage(s)!=5:return
	var item:Dictionary=l.sites[SITES[2]]
	var axis:Vector2=POINTS[1]-POINTS[2]
	var p:Vector2=l._pos()-POINTS[2]
	var width:=1.55 if result(s,TRACE)==1 else .9
	if p.length()<.8:item.hauling=true
	if not item.hauling:return
	if absf(p.cross(axis.normalized()))>width or p.dot(axis)<-axis.length():
		item.hauling=false
		item.net.position.y=.75
		l.g.note("Канат выскользнул. Начни от лавки.",4.)
		return
	var progress:=clampf(p.dot(axis)/axis.length_squared(),0.,1.)
	item.net.position.y=.75+1.18*progress
	if progress>=.82 and l.near(SITES[1],1.15):change(l,6)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("inn" if i<3 else "house") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	match i:
		0:
			if n==1:change(l,2)
			else:l.g.note(hint(s),6.)
		1:
			if n==0:change(l,5)
			elif n==1:l.g.note("Обе сумки в корзину не войдут. Нужен ящик.",5.)
			elif n==3:change(l,4)
			else:l.g.note(hint(s),6.)
		2:
			if n==0:change(l,1)
			elif n==2:change(l,4 if result(s,TRACE)==0 else 3)
			elif n in [4,6]:finish_job(l,int(n==6))
			elif n==5:
				l.sites[key].hauling=true
				l.g.note(hint(s),6.)
			else:l.g.note(hint(s),6.)
		3:
			if n==2:finish_job(l,0)
			else:change(l,1)
		4:
			if n==2:l.g.note(hint(s),6.)
			else:change(l,n+1 if n in [3,4] else 3)
		5:
			if n==1:change(l,2)
			elif n==5:finish_job(l,1)
			else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func sack(x:float,y:float,z:float,col:Color):
		stone(Vector3(x,y,z),Vector3(.22,.24,.27),col,CLOTH,8,.05)
		box(x,y,z,.05,.49,.54,BEAM,CLOTH)
		band(x,z,y+.19,.09,.12,BRASS,METAL)

	func net()->Mesh:
		for j in 3:sack(.5*(j-1),.21,0.,[WATER_BLUE,PINE,ROSE][j])
		for a in S:
			for j in 5:
				var x:float=(j-2)*.36
				rod(Vector3(x,0.,a*.32),Vector3(0.,.8,0.),.023,IVORY,CLOTH,5)
			rod(Vector3(-.76,0.,a*.32),Vector3(.76,0.,a*.32),.035,BRONZE,METAL,6)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1910+i
		if i==2:
			box(0.,.58,0.,1.84,.23,.97,BEAM,WOOD)
			for d:float in S:
				frame=Transform3D(Basis(X,PI*.5),Vector3(d*.65,.38,.51))
				band(0.,0.,-.09,.38,.18,IRON,METAL,14)
				band(0.,0.,-.11,.24,.22,BRONZE,METAL,14)
				band(0.,0.,-.13,.085,.26,BRASS,METAL)
				frame=Transform3D.IDENTITY
				box(.86*d,1.54,-.38,.1,1.99,.11,OAK,WOOD)
			box(0.,2.55,-.38,1.88,.11,.12,OAK,WOOD)
			box(0.,.96,-.36,1.8,.47,.1,PINE,WOOD)
			for j in 3:
				var x:float=(j-1)*.52
				var col:Color=[WATER_BLUE,PINE,ROSE][j]
				if side>=0:
					band(x,0.,.71,.19,.47,col,CLOTH,8)
					stone(Vector3(x,1.32,0.),Vector3(.135,.17,.14),Color("c79572"),CLOTH,9,.03)
					band(x,0.,1.41,.16,.11,IVORY if j==2 else col,CLOTH,9)
					for d:float in S:
						rod(Vector3(x+d*.095,.79,.1),Vector3(x+d*.095,.77,.43),.078,IRON,CLOTH)
						rod(Vector3(x+d*.095,.77,.43),Vector3(x+d*.095,.46,.49),.069,BEAM,WOOD)
						rod(Vector3(x+d*.16,1.09,0.),Vector3(x+d*.21,.8,.22),.058,col,CLOTH)
				elif n==0 or n in [1,2] and j==2:sack(x,.93,0.,col)
		else:
			for d:float in S:box(.43*d,.28,0.,.14,.56,.64,BEAM,WOOD)
			box(0.,.59,0.,1.24,.12,.79,OAK,WOOD)
			match i:
				0:
					for d:float in S:box(0.,.78,.34*d,1.24,.31,.09,BRONZE,WOOD)
					if n in [2,3,4] or side==0:
						sack(-.27,.9,0.,WATER_BLUE)
						sack(.27,.9,0.,PINE)
				1:
					for d:float in S:box(.45*d,.95,0.,.095,.72,.12,BRONZE,METAL)
					rod(Vector3(-.5,1.1,0.),Vector3(.5,1.1,0.),.13,BRASS,METAL)
					rod(Vector3(.52,1.1,0.),Vector3(.52,.84,.24),.045,IRON,METAL)
					if n==4 or side==0:sack(0.,.88,.16,ROSE)
				3:
					rod(Vector3(-.42,.73,0.),Vector3(-.09,.73,0.),.069,BEAM,WOOD)
					box(.17,.73,0.,.53,.06,.14,SNOW,METAL)
					if n==2 or side==0:jewel(.29,.86,.21,.12,BRASS)
				4:
					box(0.,.7,0.,.83,.09,.63,IVORY,CLOTH)
					var count:int=[1,1,1,1,3,2][n] if side!=1 else 2
					for j in count:box(-.2+.18*j,.76,0.,.08,.04,.39,ROSE,CLOTH)
				5:
					box(0.,.98,0.,1.02,.64,.64,IVORY,CLOTH)
					for d:float in S:box(.32*d,.98,0.,.08,.69,.69,ROSE,CLOTH)
					if n!=2 and side!=0:jewel(0.,1.14,.34,.13,BRASS)
					for d:float in S:box(d*.1,1.07,.34,.06,.25,.04,IRON,METAL)
		return finish()
