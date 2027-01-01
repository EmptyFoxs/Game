extends RefCounted

const ID:=197
const REGION:=25
const KEY:=788
const TRACE:=789
const SITES:=["family197_father","family197_list","family197_head","family197_tail","family197_wax","family197_slate","family197_pin"]
const MARKET:=[Vector2(-3.,-.45),Vector2(2.84,-.52),Vector2(0.,1.4)]
const AFTER:=[
	"У списка на хлеб отец узнал почерк Светланы. Мира отвела Кравченко к тёплому входу.",
	"Из очереди ответили, что Светлана с Олесей сели в девятую повозку. Мира задержала вылет."
]
const SIGNS:=[
	"На воске остались оба имени. Отец пойдёт к спискам увереннее.",
	"У торговца висит знак розыска. В очереди уже знают, куда передавать ответ."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"На рынке нагрей дощечку, чтобы вписать два имени. Или возьми стрелку и обозначь место розыска.",
		"Дождись янтарного блеска. Сними мягкий воск с жаровни, пока не растаял.",
		"Прижми мягкую дощечку к именам на вывеске справа.",
		"Указатель смотрит на прилавок. Поверни его у стойки к выходу.",
		"Закрепи стрелку справа на вывеске, чтобы семьи нашли друг друга."
	][stage(s,TRACE)]
	return [
		"Проводи отца к хлебным спискам или попроси людей в начале очереди передать фамилию.",
		"Иди к хлебным спискам. Дождись отца, прежде чем развернуть лист. После остановки он выйдет к тебе.",
		"Кравченко рядом. Покажи ему список на хлеб.",
		"От хвоста очереди узнай номер повозки. Другой ряд ответит на фамилию.",
		"В начале очереди попроси задержать девятую повозку.",
		"У хвоста очереди прими ответ Светланы."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "market"
		return SITES[[4,4,5,6,5][stage(s,TRACE)]] if l.kind=="market" else "exit"
	return SITES[[0,1,1,3,2,3][stage(s)]] if l.kind=="city" else "exit"

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Отец" if side>=0 or n in [1,2] else "Повести отца"
		1:return "Список на хлеб" if n!=2 else "Показать лист"
		2:return "Передать фамилию" if n!=4 else "Задержать вылет"
		3:return "Ответ Светланы" if n==5 or side==1 else "Хвост очереди"
		4:return "Дощечка" if side>=0 else "Нагреть воск"
		5:return "Два имени" if side==0 or n==2 else ("Прибить стрелку" if n==4 else "Вывеска")
		_:return "Повернуть стрелку" if n==3 else "Указатель"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","market"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(4) if k==KEY else range(4,7)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,i) if i<4 else MARKET[i-4]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i<4:
				var actor:Node3D=l.streets._actor("citizen",p+Vector2(-.65,-.56),.7)
				actor.reparent(node)
				l.sites[key].person=actor
				if i>=2:
					var next:Node3D=l.streets._actor("guard",p+Vector2(.66,-.38),-.4)
					next.reparent(node)
			if i==4:
				var bulb:=MeshInstance3D.new()
				bulb.mesh=Art.new().glow()
				bulb.material_override=node.material_override
				bulb.cast_shadow=node.cast_shadow
				node.add_child(bulb)
				l.sites[key].bulb=bulb
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.age=0.
		item.lit=false
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i==0:
			item.person.position=Vector3(-.44,0.,-.24)
			item.person.visible=n!=2 and side!=0
			item.path=[]
			item.last=Vector2.INF
		if i==1:item.person.visible=n==2 or side==0
		if i==4:item.bulb.visible=false

static func change(l,n:int,msg:=""):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s) if msg.is_empty() else msg,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("room",REGION,"market")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Мира")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if l.kind=="market" and s.tracing and stage(s,TRACE)==1 and l.sites.has(SITES[4]):
		var wax:Dictionary=l.sites[SITES[4]]
		wax.age+=dt
		wax.lit=wax.age>=1.35 and wax.age<2.75
		wax.bulb.visible=wax.lit
		wax.title="Снять воск!" if wax.lit else "Ждать блеска"
		if wax.age>=2.75:change(l,0,"Воск растёкся. Собери его и нагрей ещё раз.")
	if l.kind!="city" or s.tracing or stage(s)!=1 or not l.sites.has_all(SITES.slice(0,2)):return
	var item:Dictionary=l.sites[SITES[0]]
	var actor:Node3D=item.person
	var here:Vector2=item.pos+Vector2(actor.position.x,actor.position.z)
	var hero:Vector2=l._pos()
	if here.distance_to(hero)>.64 and item.last.distance_to(hero)>.5:
		item.last=hero
		item.path=Array(l.nav.plan(here,hero))
	if here.distance_to(hero)>.64 and not item.path.is_empty():
		var point:Vector2=item.path[0]
		var p:=here.move_toward(point,dt*(5.8 if result(s,TRACE)==0 else 3.2))
		actor.position=Vector3(p.x-item.pos.x,0.,p.y-item.pos.y)
		actor.rotation.y=atan2(point.x-here.x,point.y-here.y)
		if p.distance_to(point)<.05:item.path.pop_front()
	if l.near(SITES[1]) and here.distance_to(l.sites[SITES[1]].pos)<2.8:change(l,2)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<4 else "market") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<4 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	match i:
		0:
			if n in [0,3]:change(l,1)
			else:l.g.note(hint(s),5.)
		1:
			if n==2:finish_job(l,0)
			else:l.g.note(hint(s),5.)
		2:
			if n in [0,1]:change(l,3)
			elif n==4:change(l,5)
			else:l.g.note(hint(s),5.)
		3:
			if n==3:change(l,5 if result(s,TRACE)==1 else 4)
			elif n==5:finish_job(l,1)
			else:l.g.note(hint(s),5.)
		4:
			if n==1:
				if l.sites[key].lit:change(l,2)
				else:l.g.note("Пока холодный. Дождись янтарного блеска.",4.)
			else:change(l,1)
		5:
			if n in [2,4]:finish_job(l,int(n==4))
			else:l.g.note(hint(s),5.)
		6:change(l,4 if n==3 else 3)

class Art extends "res://craft24/geometry.gd":
	func glow()->Mesh:
		jewel(0.,1.22,0.,.19,FIRE,LIGHT)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1970+i
		match i:
			0,2,3:
				for j in 2:box(0.,.18+j*.3,0.,.69,.29,.46,OAK,WOOD)
				if i==3 and side==1:
					rod(U*.62,U*2.09,.04,IRON,METAL)
					box(.32,1.84,0.,.68,.48,.07,ROSE,CLOTH)
					for j in 9:box(.09+.18*(j%3),1.68+.14*int(j/3),.05,.09,.09,.05,SNOW,CLOTH)
			1,5:
				for d:float in S:rod(X*.58*d,X*.58*d+U*1.86,.05,OAK,WOOD)
				box(0.,1.28,0.,1.45,1.02,.14,BEAM,WOOD)
				if side==1 and i==5:
					rod(U*1.61+Z*.13,U*.91+Z*.13,.067,BRASS,METAL)
					for d:float in S:rod(U*.91+Z*.13,U*1.18+Z*.13+X*d*.29,.06,BRASS,METAL)
				else:
					box(0.,1.28,.08,1.12,.79,.06,IVORY,CLOTH)
					for j in 5:box(-.02,1.55-j*.14,.13,.71+.05*(j%3),.044,.04,ROSE if side==0 and j in [1,2] else SOOT,CLOTH)
			4:
				band(0.,0.,.02,.38,.56,IRON,METAL)
				band(0.,0.,.58,.44,.12,BRONZE,METAL)
				box(0.,.76,0.,.52,.09,.46,FIRE if n==1 else IVORY,CLOTH)
			6:
				rod(Vector3.ZERO,U*1.44,.05,BEAM,WOOD)
				var axis:=Z if n==4 or side==1 else X
				rod(U*1.43-axis*.64,U*1.43+axis*.64,.066,BRASS,METAL)
				for d:float in S:rod(U*1.43+axis*.64,U*1.43+axis*.31+Vector3(-axis.z,0.,axis.x)*.22*d,.058,BRASS,METAL)
		return finish()
