extends RefCounted

const ID:=212
const REGION:=18
const KEY:=848
const TRACE:=849
const SITES:=["bowl212_basin","bowl212_clock","bowl212_hand","bowl212_coals","bowl212_font"]
const TEMPLE:=[Vector2(0.,1.05),Vector2(-2.95,3.95),Vector2(3.65,3.97)]
const AFTER:=[
	"Рука Лаита отстала от твоей. Три судьбы померкли. За четвёртой искрой виден дом.",
	"Песок кончился. Чаша больше не требует ответа. В пустых часах зажёгся огонёк."
]
const SIGNS:=[
	"С тёплой ладони сошёл иней. Лаит пробует согнуть мизинец.",
	"Раскрыть ладонь и сжать кулак. Лаит повторяет ваш тайный знак."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В храме возьми горячий ковш или коснись ладони, когда пальцы поднимутся.",
		"Ковш обжигает. Разбавь воду из купели справа.",
		"Согрей ладонь у зеркала тёплой водой.",
		"Теперь ответь, когда пальцы сожмутся в кулак."
	][stage(s,TRACE)]
	return [
		"В Первохраме коснись чаши на площади.",
		"Дождись отражения на левой метке чаши или переверни песочные часы.",
		"Перейди на правую метку и коснись чаши, пока отражение отстаёт.",
		"Останься у часов до последней песчинки. Отойдёшь — придётся ждать заново.",
		"Принеси Лаиту пустые часы к чаше."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind=="city":return "temple"
		return SITES[[2,4,2,2][stage(s,TRACE)]] if l.kind=="temple" else "exit"
	return SITES[int(stage(s)==3)] if l.kind=="city" else "exit"

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Дом в чаше" if side==0 else "Время Лаита","Песочные часы","Тёплая рука" if side==0 else "Тайный знак","Котёл","Купель"][i]
	if i==0:return ["Чаша Лаита","Встань слева","Вправо!","Чаша Лаита","Отдать часы"][n]
	if i==1:return "Песочные часы" if n==0 or n==4 else "Перевернуть"
	if i==2:return "Согреть руку" if n==2 else "Рука Лаита"
	return "Взять ковш" if i==3 else "Холодная вода"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or l.kind not in ["city","temple"]:return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in (range(2) if k==KEY else range(2,5)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[4,5][i]) if k==KEY else TEMPLE[i-2]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i<3:
				var part:=MeshInstance3D.new()
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=2. if i==2 and n==3 else 0.
		if i<3:
			it.part.mesh=Art.new().moving(i,side)
			it.part.visible=i==2 or (side<0 and (n in [1,2] if i==0 else n!=4))
			it.part.position=Vector3(-.55 if i==0 and n==2 else 0.,[1.12,1.07,1.24][i],0.)
			it.part.rotation.x=0.
			it.part.scale=Vector3.ONE

static func advance(l,n:int):
	var s=l.g.saga
	if n:s.witness.progress[job(s)]=n
	else:s.witness.progress.erase(job(s))
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("landmark",REGION,"")
	else:s.signal_event("room",REGION,"temple")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if not l.sites.has(SITES[2]) or stage(s,TRACE) not in [0,3]:return
		var hand:Dictionary=l.sites[SITES[2]]
		hand.age=fmod(hand.age+dt,4.)
		hand.part.rotation.x=clampf(absf(hand.age-2.)*4.-2.,0.,1.66)
		hand.title="Раскрыть ладонь" if hand.age>=1.5 and hand.age<=2.5 else ("Сжать кулак" if absf(hand.age-2.)>1. else "Пальцы дрожат")
		return
	var n:=stage(s)
	if n==3 and l.sites.has(SITES[1]):
		var clock:Dictionary=l.sites[SITES[1]]
		clock.age=clock.age+dt if l.near(SITES[1]) else 0.
		clock.part.scale.y=maxf(.01,1.-clock.age/3.)
		clock.title="Песок · %d%%"%int(clock.part.scale.y*100.)
		if clock.age>=3.:advance(l,4)
	elif n in [1,2] and l.sites.has(SITES[0]):
		var bowl:Dictionary=l.sites[SITES[0]]
		var d:Vector2=l._pos()-bowl.pos
		var speed:=.31 if result(s,TRACE)==1 else .43
		bowl.part.position.x=move_toward(bowl.part.position.x,clampf(d.x,-1.,1.)*.55,speed*dt)
		if n==1 and d.distance_to(Vector2.LEFT)<.5 and bowl.part.position.x<-.37:advance(l,2)
		elif n==2:bowl.title="Показать Лаиту" if lagging(l,bowl) else ("Вернись влево" if bowl.part.position.x>=.28 else "Вправо!")

static func lagging(l,it:Dictionary)->bool:
	return l._pos().distance_to(it.pos+Vector2.RIGHT)<.5 and it.part.position.x<.28

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("city" if i<2 else "temple"):return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	if i==0 and n==0:advance(l,1)
	elif i==0 and n==2 and lagging(l,it):finish_job(l,0)
	elif i==0 and n==4:finish_job(l,1)
	elif i==1 and n in [1,2]:advance(l,3)
	elif i==3 and n in [0,3]:advance(l,1)
	elif i==4 and n==1:advance(l,2)
	elif i==2 and n==2:finish_job(l,0)
	elif i==2 and n==0 and absf(it.age-2.)<=.5:advance(l,3)
	elif i==2 and n==3 and absf(it.age-2.)>1.:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int,side:int)->Mesh:
		if i==1:
			ring(0.,0.,0.,.045,.56,.27,BRASS,METAL)
			band(0.,0.,.55,.27,.02,FIRE,METAL)
		elif i==2:
			var tint:=FIRE if side==0 else WATER_BLUE if side==1 else SNOW
			for j in 4:
				var dx:=(j-1.5)*.153
				rod(X*dx,X*dx*1.17+U*(.66-.075*absi(j-1)),.073,tint,GLASS)
		else:
			jewel(0.,.05,0.,.14,SNOW,GLASS)
			for j in 4:rod(Vector3(.032*j,.1,0.),Vector3(.064*j-.05,.33,0.),.026,IVORY,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2120+i
		match i:
			0:
				band(0.,0.,.02,.65,.16,IRON,METAL)
				ring(0.,0.,.18,.53,.6,.26,BRONZE,METAL)
				ring(0.,0.,.6,.26,.94,.77,BRASS,METAL)
				band(0.,0.,.94,.78,.07,BRONZE,METAL)
				band(0.,0.,1.01,.71,.024,WATER_BLUE,GLASS)
				if side==0:
					box(0.,1.2,0.,.55,.34,.36,IVORY,STONE)
					for d:float in S:
						rod(U*1.62-Z*.16,X*.39*d+U*1.35-Z*.16,.073,ROSE,TILE)
						rod(U*1.62+Z*.16,X*.39*d+U*1.35+Z*.16,.073,ROSE,TILE)
					jewel(0.,1.25,.2,.09,FIRE,LIGHT)
				elif side==1:
					for d:float in S:ring(0.,0.,1.32,.04,1.32+.25*d,.21,IVORY,GLASS)
					jewel(0.,1.37,0.,.14,FIRE,LIGHT)
				else:
					for j in 3:jewel(.34*(j-1),1.08,-.36,.119,IVORY)
					if n in [1,2]:
						for d:float in S:band(d,0.,.022,.37,.05,BRASS if (d<0)==(n==1) else IRON,METAL)
			1:
				band(0.,0.,.03,.44,.39,IRON,METAL)
				for d:float in S:
					band(0.,0.,1.03+.6*d,.45,.09,OAK,WOOD)
					rod(X*.37*d+U*.5,X*.37*d+U*1.63,.049,BRONZE,METAL)
				ring(0.,0.,.53,.3,1.07,.035,BRASS if n==4 or side==1 else WATER_BLUE,GLASS)
				band(0.,0.,1.02,.095,.1,BRONZE,METAL)
			2:
				var tint:=FIRE if side==0 else WATER_BLUE if side==1 else SNOW
				band(0.,0.,0.,.46,.28,IRON,METAL)
				ring(0.,0.,.28,.35,.72,.2,BRONZE,METAL)
				band(0.,0.,.72,.24,.13,BRASS,METAL)
				box(0.,1.,0.,.63,.53,.24,tint,GLASS)
				rod(X*.31+U*.91,X*.57+U*1.27,.101,tint,GLASS)
				if side==1:jewel(0.,1.,.16,.13,BRASS,LIGHT)
			_:
				band(0.,0.,0.,.39,.53,STONE_GREY)
				band(0.,0.,.53,.52,.27,IRON,METAL)
				band(0.,0.,.8,.46,.04,FIRE if i==3 else WATER_BLUE,GLASS)
				if (i==3 and n==0) or (i==4 and n==1):
					rod(X*.07+U*.93,X*.63+U*1.17,.044,OAK,WOOD)
					band(0.,0.,.85,.19,.15,BRASS,METAL)
		return finish()
