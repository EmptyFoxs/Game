extends RefCounted

const ID:=269
const REGION:=0
const KEY:=1076
const TRACE:=1077
const SITES:=["window269_prism","window269_token"]
const AFTER:=[
	"Мира узнала стук. Родные отвечают по очереди, и каждый слышит тебя одного.",
	"По стеклу расходятся дороги. На первой появляется имя пропавшего путника."
]
const SIGNS:=[
	"Мира носит первый жетон на синей ленте. Под медью слышен голос брата.",
	"В камне у дороги остался оттиск. Путники узнают по нему путь домой."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="house":return KEY
	if l.kind=="city":return TRACE
	return -1

# The amplifier can hang on either hinge. Old saves have the left hinge.
static func hinge(s)->int:return 1 if result(s,1072)==1 else -1

static func hint(s)->String:
	if s.tracing:return [
		"У памятника на площади отыщи выемку от первого жетона.",
		"Слева лента Миры. Справа камень у дороги.",
		"Продень ленту по дуге снизу через левое ушко наверх.",
		"Стой в центре. Ударь, когда молоток пойдёт вниз.",
		"Затяни концы. Потяни за один край, затем за другой.",
		"Сними матрицу вниз. Не отпускай, пока не проявится знак."
	][stage(s,TRACE)]
	return [
		"Подойди к призме в доме Миры. У памятника ещё можно забрать жетон.",
		"Слева канал для семьи. Справа карта для всех.",
		"Закрой боковые створки с двух сторон. Начни с любой.",
		"Из центра к краю и назад. Повтори с другой стороны.",
		"Держи справа до голоса. Ответь из центра." if hinge(s)>0 else "Держи слева до голоса. Ответь из центра.",
		"Держись сверху, пока дороги не сойдутся."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return (SITES[1] if stage(s,TRACE) else "landmark") if s.tracing else "house"
	return SITES[0] if l.kind=="house" and not s.tracing else "exit"

static func listen(l)->bool:
	if room(l)!=TRACE or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	if not stage(s,TRACE) and not l.danger() and l.g.hp>0.:
		s.witness.progress[TRACE]=1
		install(l)
		l.g.save_game()
	l.g.note(hint(s),6.)
	return true

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not live(s) or k!=job(s) or (k==TRACE and not n)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Pendulum253.place(l,1013) if k==TRACE else s.witness.Map256.press_site(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.ready=false
	a.age=.0
	a.step=0
	a.last=0
	a.node.mesh=Art.new().build(k==TRACE,n,side,hinge(s))
	if a.has("tool"):
		a.tool.queue_free()
		a.erase("tool")
	if side>=0:
		a.title=(["Лента","Камень"] if k==TRACE else ["Семья","Дороги"])[side]
		return
	a.title="Жетон" if k==TRACE else "Призма"
	if n>1:a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	tick_local(l,.0)


static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if not n:return
	if d.length()>1.32:
		a.step=0
		a.last=0
		a.age=.0
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
	if n==1:
		a.title=(["Лента","К краю","Камень"] if s.tracing else ["Семья","К краю","Все"])[1+edge]
		return
	var centre:=d.length()<.26
	var top:=d.distance_to(Vector2.UP*.56)<.28
	var bottom:=d.distance_to(Vector2.DOWN*.56)<.28
	a.ready=false
	a.tool.position=Vector3(clampf(d.x,-.47,.47),1.15-clampf(d.y,-.42,.42),.1)
	if s.tracing:
		match n:
			2:
				if bottom:a.step=1
				elif edge<0 and a.step==1:a.step=2
				elif edge>0:a.step=0
				a.ready=a.step==2 and top
				a.title="Продеть" if a.ready else ["Вниз","Влево","Вверх"][a.step]
			3:
				a.age=fmod(a.age+dt,2.4)
				a.tool.position=Vector3(.0,2.08+.57*sin(a.age*PI/2.4),-.24)
				a.ready=centre and a.age>1.65 and a.age<2.32
				a.title="Ударить" if a.ready else "Жди" if centre else "В центр"
			4:
				if edge and not a.last:a.last=edge
				a.ready=a.last!=0 and edge==-a.last
				a.title="Завязать" if a.ready else "Смени край" if a.last else "К краю"
			5:
				a.age=minf(1.3,a.age+dt) if bottom else .0
				a.tool.position=Vector3(.0,1.25,.08+a.age*.27)
				a.ready=a.age>=1.15
				a.title="Оттиск" if a.ready else "Держи" if bottom else "Вниз"
	else:
		match n:
			2:
				a.ready=edge!=0 and (not a.last or edge==-a.last)
				a.title="Закрыть" if a.ready else "К другой" if a.last else "К краю"
			3:
				if centre:a.last=1
				elif edge and a.last:
					a.step|=1 if edge<0 else 2
					a.last=0
				a.ready=a.step==3 and centre
				a.title="Связать" if a.ready else "В центр" if not a.last else ["К краю","Вправо","Влево","В центр"][a.step]
			4:
				if edge==hinge(s):a.age=minf(1.1,a.age+dt)
				elif a.age<1.1:a.age=.0
				a.tool.position.y=2.27
				a.tool.position.z=-.26
				a.tool.scale=Vector3.ONE*(.55+.6*a.age)
				a.ready=a.age>=1.1 and centre
				a.title="Ответить" if a.ready else "В центр" if a.age>=1.1 else "Держи" if a.age else "Вправо" if hinge(s)>0 else "Влево"
			5:
				a.age=minf(1.2,a.age+dt) if top else .0
				a.tool.rotation.z=1.2-a.age
				a.tool.position=Vector3(.0,2.27,-.26)
				a.ready=a.age>=1.1
				a.title="Открыть" if a.ready else "Держи" if top else "Вверх"

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>1 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if k==KEY and n==2 and not a.last:
		a.last=int(signf(d.x))
		tick_local(l,.0)
		l.g.note("Одна створка закрыта. Перейди к другой.",4.)
		return
	if n<4:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("landmark" if k==TRACE else "room",REGION,l.kind if k==KEY else "")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит" if k==KEY else "Мира")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool,n:int)->Mesh:
		if trace and n==3:
			box(.0,.0,.0,.36,.19,.17,BRONZE,METAL)
			rod(Vector3.ZERO,Vector3(.19,.45,.0),.046,OAK,WOOD)
		elif trace:
			rod(Vector3(.0,.0,-.04),Vector3(.0,.0,.04),.16,BRASS,METAL)
		else:
			for i in 3:
				var t:=i*TAU/3.
				rod(Vector3.ZERO,Vector3(.37*cos(t),.37*sin(t),.0),.028,SNOW,LIGHT)
			jewel(.0,.0,.0,.12,FIRE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int,hinge_side:int)->Mesh:
		if trace:
			box(.0,.41,-.09,.7,.82,.56,BRONZE,METAL)
			box(.0,.86,-.09,1.06,.1,.68,IVORY,METAL)
			if side!=1:
				for d:float in S:
					rod(Vector3(.43*d,1.54,-.05),Vector3(.0,1.07,-.03),.05,WATER_BLUE,CLOTH)
					box(.43*d,1.2,-.07,.095,.74,.1,BEAM,WOOD)
			rod(Vector3(.0,1.07,-.15),Vector3(.0,1.07,.0),.19,BRASS,METAL)
			if side==1:
				for i in 5:jewel((i-2)*.11,.62 if i<3 else .45,.206,.041,SNOW,LIGHT)
		else:
			for d:float in S:
				box(.66*d,.87,-.22,.11,1.74,.14,BEAM,WOOD)
				box(.66*d,.06,-.22,.38,.12,.58,BRONZE,METAL)
				box(.0,1.15+.54*d,-.22,1.46,.09,.12,BRASS,METAL)
				if side==0:box(.45*d,1.15,-.09,.39,.98,.11,OAK,WOOD)
			box(.0,1.15,-.22,1.22,1.04,.044,WATER_BLUE,GLASS)
			if side==1:
				for i in 7:
					var v:=Vector3(.53*cos(i*.91),1.15+.41*sin(i*.91),-.09)
					rod(Vector3(.0,1.15,-.11),v,.018,SNOW,LIGHT)
					jewel(v.x,v.y,v.z,.057,BRASS,LIGHT)
			if n>=4:
				for d:float in S:rod(Vector3(.66*d,1.74,-.22),Vector3(.0,2.27,-.34),.034,BRASS,METAL)
			if n==4:jewel(.56*hinge_side,1.85,-.16,.105,FIRE,LIGHT)
			jewel(.0,1.15,-.073,.155,FIRE if side==0 else SNOW,LIGHT)
		return finish()
