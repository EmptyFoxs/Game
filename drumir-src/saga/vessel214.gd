extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=214
const REGION:=16
const KEY:=856
const TRACE:=857
const SITES:=["vessel214_gem","vessel214_red","vessel214_blue","vessel214_child","vessel214_tube","vessel214_bellows"]
const BELOW:=[0,1,2,5]
const AFTER:=[
	"В сосуде сошлись два луча. На одной ветке Древа птица отразилась дважды.",
	"Под крышкой осталось тепло первого очага. Из искр сложились крылья птицы."
]
const SIGNS:=[
	"Алёнка слушает у медной трубки. С той стороны Глеб тоже прижался к стене.",
	"Три удара, пауза. Алёнка отметила ритм белыми камешками."
]

# 1 + a bit for each prism facing the vessel, or 5..7 for the bellows.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:return [
		"У Алёнки сосчитай удары между вспышками или принеси слуховую трубку.",
		"Поднеси раструб трубки к синей метке возле Алёнки.",
		"Дождись ответа у синей метки и передай трубку Алёнке.",
		"Сколько ударов между вспышками? Встань у такого числа камней и ответь Алёнке.",
		"Ритм совпал. Покажи Алёнке, как стучит Глеб."
	][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l) or not l.done("chest"):return "В Изначальном городе спустись на первый ярус и открой ларь."
	return [
		"Поставь сосуд на подставку у ларя.",
		"Поверни обе призмы к сосуду в любом порядке или раздуй мехи.",
		"Красный луч на месте. Доверни синюю призму.",
		"Синий луч на месте. Доверни красную призму.",
		"Лучи сошлись. Подними крышку сосуда.",
		"Надави на мехи, когда они расправятся.",
		"Ещё один нажим. Если поторопишься, огонь опадёт.",
		"Мехи полны. Запечатай жар под крышкой сосуда."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[3] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[0,1,2,1,0,5,5,0][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if i==0:
		if side>=0:return "Две птицы" if side==0 else "Крылья"
		return "Поставить сосуд" if not n else "Открыть" if n==4 else "Запечатать" if n==7 else "Сосуд Веры"
	if i in [1,2]:return "Красная призма" if i==1 else "Синяя призма"
	if i==3:
		if side>=0:return "Ответ Глеба" if side==0 else "Три удара"
		return ["Слушать пульс","Примерить","Передать","Считать","Показать ритм"][n]
	if i==4:return "Слуховая трубка" if side<0 and n not in [1,2] else "Стойка"
	return "Мехи"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=KEY if l.kind=="dungeon" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (s.current()!=ID or not s.active):return
	var points:Array=[]
	if k==KEY and not l.sites.has(SITES[0]):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.sites.chest.pos,l.sites.chest.pos,l.data.start],SITES)
		if points.size()!=4:return
	for i in (BELOW if k==KEY else [3,4]):
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[BELOW.find(i)] if k==KEY else s.witness.Ribbon190.place(l,4 if i==3 else 5)
			if not p.is_finite():return
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.hollows._material if k==KEY else l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==3:
				var child:=Figure.new()
				node.add_child(child)
				child.make("Алёнка")
				child.position=Vector3(-.58,0.,-.76)
				child.rotation.y=.79
			if i in [3,5]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().moving(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		var aim:Vector2=l.sites[SITES[0]].pos-it.pos if i in [1,2] else Vector2.ZERO
		it.node.mesh=Art.new().build(i,n,side,aim)
		it.age=0.
		it.heard=false
		if i in [3,5]:
			it.part.visible=side<0 and (n==3 if i==3 else n in [5,6])
			it.part.position.y=1.16 if i==3 else .66
			it.part.scale=Vector3.ONE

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
	if k==KEY:s.signal_event("chest",REGION,"")
	else:s.signal_event("meet",REGION,s.speaker())
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Алёнка")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing and l.sites.has(SITES[3]):
		var child:Dictionary=l.sites[SITES[3]]
		if n==2:
			child.age=minf(child.age+dt,1.8) if l._pos().distance_to(child.pos+Vector2.RIGHT)<.48 else 0.
			child.title="Передать трубку" if child.age>=1.8 else "Слушай · %d%%"%int(child.age*100./1.8)
		if n==3:
			var old:=int(child.age)
			child.age=fmod(child.age+dt,4.) if l.near(SITES[3]) else 0.
			var beat:=int(child.age)
			if old!=beat and l.near(SITES[3]):
				l.g.sound.play("parry" if beat else "crystal")
				if old==3 and beat==0:child.heard=true
			child.part.scale=Vector3.ONE*(1.7 if beat==0 else 1.-.7*fmod(child.age,1.))
			child.title="Вспышка" if beat==0 else ("Тук" if fmod(child.age,1.)<.5 else "Слушай")
			if child.heard and absf(l._pos().x-child.pos.x)>.52:
				child.title="Три удара?" if l._pos().x<child.pos.x else "Два удара?"
	elif not s.tracing and n in [5,6] and room(l) and l.sites.has(SITES[5]):
		var pump:Dictionary=l.sites[SITES[5]]
		pump.age=minf(pump.age+dt,1.2)
		pump.part.position.y=.66+.55*pump.age
		pump.title="Нажать" if pump.age>=1.2 else "Мехи вбирают воздух"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var k:=KEY if i in BELOW else TRACE
	if (k==KEY and not room(l)) or (k==TRACE and l.kind!="city"):return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	if k==KEY:
		if not l.done("chest"):l.g.note(hint(s),6.)
		elif i==0 and not n:advance(l,1)
		elif i==0 and n in [4,7]:finish_job(l,int(n==7))
		elif i in [1,2] and n in [1,2,3,4]:advance(l,1+((n-1)^i))
		elif i==5 and n in [1,2,3,4]:advance(l,5)
		elif i==5 and n in [5,6]:
			if it.age>=1.2:advance(l,n+1)
			else:
				it.age=0.
				advance(l,5)
		else:l.g.note(hint(s),6.)
		return
	var d:Vector2=l._pos()-it.pos
	if i==4 and n in [0,3]:advance(l,1)
	elif i==3 and not n:advance(l,3)
	elif i==3 and n==1 and d.distance_to(Vector2.RIGHT)<.48:advance(l,2)
	elif i==3 and n==2 and d.distance_to(Vector2.RIGHT)<.48 and it.age>=1.8:finish_job(l,0)
	elif i==3 and n==3 and not it.heard:l.g.note("Выслушай весь ритм до следующей вспышки.",5.)
	elif i==3 and n==3 and d.distance_to(Vector2.LEFT)<.48:advance(l,4)
	elif i==3 and n==3 and d.distance_to(Vector2.RIGHT)<.48:l.g.note("Два? После второго удара слышно ещё один.",5.)
	elif i==3 and n==4:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		if i==3:jewel(0.,0.,0.,.2,FIRE,LIGHT)
		else:
			box(0.,0.,0.,.83,.12,.74,OAK,WOOD)
			rod(Z*.28,Z*.76,.052,BRASS,METAL)
		return finish()

	func bird(at:Vector3):
		stone(at,Vector3(.12,.14,.22),BRASS,METAL,8)
		for d:float in S:rod(at,at+X*.41*d+U*.23,.074,FIRE,LIGHT)

	func build(i:int,n:int,side:int,aim:Vector2)->Mesh:
		rng.seed=2140+i
		match i:
			0:
				band(0.,0.,.02,.59,.52,IRON,METAL)
				band(0.,0.,.54,.66,.11,BRASS,METAL)
				if n or side>=0:
					ring(0.,0.,.65,.22,1.19,.42,WATER_BLUE,GLASS)
					band(0.,0.,1.19,.45,.13,FIRE if n==7 or side==1 else BRASS,METAL)
					jewel(0.,1.35,0.,.17,FIRE,LIGHT)
				if side>=0:
					bird(U*1.82-X*.27)
					if not side:bird(U*1.82+X*.3)
			1,2:
				var tint:=ROSE if i==1 else WATER_BLUE
				band(0.,0.,.03,.23,.92,BRONZE,METAL)
				jewel(0.,1.24,0.,.34,tint,GLASS)
				var to_gem:=X*aim.x+Z*aim.y
				var aligned:=side==0 or (n in [1,2,3,4] and bool((n-1)&i))
				if side!=1:rod(U*1.24,U*1.24+(to_gem if aligned else to_gem.normalized().rotated(U,.94)*1.31),.035,tint,LIGHT)
			3:
				band(0.,0.,.04,.28,.68,OAK,WOOD)
				if n in [1,2]:band(1.,0.,.03,.47,.07,WATER_BLUE,GLASS)
				if n==2 or side==0:
					rod(U*.78,X*.71+U*.93,.084,BRASS,METAL)
					ring(.71,0.,.93,.1,1.27,.29,BRASS,METAL)
				if n in [3,4] or side==1:
					for d:float in S:
						if d>0 and (side==1 or n==4):continue
						for j in (3 if d<0 else 2):stone(X*d+Z*.28*(j-1)+U*.11,Vector3.ONE*.124,SNOW,STONE,8)
			4:
				band(0.,0.,.05,.42,.56,BRONZE,METAL)
				if n in [0,3] and side<0:ring(0.,0.,.61,.13,1.34,.36,BRASS,METAL)
			5:
				box(0.,.28,0.,.93,.56,.8,BEAM,WOOD)
				for d:float in S:rod(X*.37*d+U*.52,X*.37*d+U*1.4,.048,IRON,METAL)
				for j in 2:jewel(.21*j-.12,.31,.43,.089,FIRE if n>=6+j or side==1 else SOOT,METAL)
		return finish()
