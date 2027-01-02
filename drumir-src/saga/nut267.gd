extends RefCounted

const ID:=267
const REGION:=0
const KEY:=1068
const TRACE:=1069
const OATH:=1070
const SITES:=["nut267_roots","nut267_shell","nut267_verse"]
const ROOMS:=["house","castle"]
const AFTER:=[
	"Полотно провисло. В целой скорлупе стучат два сердца. Прижми орех к стеклу Миры, пока ещё светло.",
	"В янтарной капле отпечаталась строка о братьях. Буквы гаснут вслед за солнцем. Неси оттиск Мире."
]
const SIGNS:=[
	"Осколок у очага ещё тёплый. Когда Оркус убирает руку, половинка скорлупы сама тянется к окну Миры.",
	"Одна чаша сразу повторяет извещение о смерти. Из другой с опозданием доносится голос Лаита. Он ещё жив."
]
const WATCH:=[
	"В щели под половицей лежит вторая половина пророчества. Жизнь можно вернуть до заката. Мира уже у стекла.",
	"Часовые отвечают за обоих братьев. В копии пророчества обведена строка о том, как разделить один день на двоих."
]
const CHANNEL:=[Vector2(.48,-.45),Vector2(.48,.34),Vector2(.0,.53)]
const COALS:=[Vector2(-.49,.0),Vector2(-.39,-.45),Vector2(.39,-.45),Vector2(.49,.0)]

static func valid(k:int,n:int)->bool:return n>=0 and (n<=4 if k==OATH else k in [KEY,TRACE] and n<=5)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if k==OATH and n and int(n>2)!=s.promise(ID):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else OATH if s.oath else KEY
static func applies(s)->bool:return s.current()==ID and not s.scout and (job(s)!=OATH or s.promise(ID)>=0)
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="temple":return TRACE
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("chest"):return KEY
	if l.kind in ROOMS:return OATH
	return -1

static func destination(s)->String:
	if s.tracing:return "Храм · Скорлупа адаманта"
	if not s.oath:return "Под городом · Корни дерева"
	return "Замок · Перекличка" if s.promise(ID) else "Дом · Половица"

static func hint(s)->String:
	var k:=job(s)
	if k==TRACE:return [
		"В храме у очага отыщи половинку скорлупы.",
		"Слева отогрей осколок. Справа проверь, какой из двух голосов настоящий.",
		"Грей скорлупу над углями слева до золотого свечения. Если перегрел, дай ей остыть в центре.",
		"Обе чаши вспыхнут по очереди. Укажи ту, что ответит второй. Лаит всегда опаздывает на удар.",
		"Перенеси тепло по верхней дуге слева направо. Вода в центре остудит скорлупу.",
		"У противоположной чаши заглуши первый голос, пока не отозвался второй."
	][stage(s,k)]
	if k==OATH:
		if not stage(s,k):return "Иди на перекличку в замок." if s.promise(ID) else "В доме Миры отыщи скрипучую половицу."
		return [
			"Наступи на верхнюю часть доски и дождись, пока приподнимется другой конец.",
			"Снизу зацепи край доски и шагни назад через середину к верхнему краю.",
			"В центре дождись двух взмахов жезла. Назови своё имя в тишине.",
			"Ответь за братьев с обеих сторон в любом порядке. Каждый голос нужен один раз."
		][stage(s,k)-1]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("chest"):return "Открой сундук Оркуса на первом ярусе под Ясным городом."
	return [
		"Подойди к корням рядом с сундуком.",
		"Слева возьми полотно, чтобы спасти орех целиком. Справа сделай оттиск пророчества в смоле.",
		"Закрепи полотно на двух клиньях по бокам. Начни с любого края.",
		"Проложи желоб от верхнего правого корня вниз, затем к нижней лунке в середине.",
		"Встань под прыгающий орех слева или справа. Подхвати его в нижней точке отскока.",
		"Внизу дождись, пока смола заполнит лунку. В центре вдави орех до того, как смола застынет."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var k:=job(s)
	if k==OATH and l.kind!=ROOMS[s.promise(ID)]:return ROOMS[s.promise(ID)] if l.kind=="city" else "exit"
	if room(l)!=k:return ("temple" if s.tracing else "dungeon") if l.kind=="city" else "exit"
	if k==KEY and not l.done("chest"):return "chest"
	return SITES[k-KEY]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[k-KEY]
	var side:=result(s,k)
	if (side<0 and (not live(s) or k!=job(s))) or (k==OATH and ROOMS.find(l.kind)!=(side if side>=0 else s.promise(ID))):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Spark252.place(l,s.witness.Spark252.KEY) if k==KEY else s.witness.Vow253.place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material if k==KEY else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"node":node,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.step=0
	a.age=.0
	a.ready=false
	var castle:bool=k==OATH and l.kind=="castle"
	a.node.mesh=Art.new().build(k,n,side,castle)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	if side>=0:
		a.title=[["Орех","Оттиск"],["Осколок","Голос"],["Тайник","Копия"]][k-KEY][side]
		return
	a.title="Корни" if k==KEY else "Очаг" if k==TRACE else "Дозор" if castle else "Доска"
	a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k,n))
	a.tool.position.y=.84
	a.late=-1 if result(s,1064)==1 else 1
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=room(l)
	if k<0 or not live(s) or k!=job(s) or l.danger():return
	var key:String=SITES[k-KEY]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,k)
	if not n:return
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.95 else 0
	if k!=OATH and n==1:
		a.title=(["Согреть","К краю","Слушать"] if k==TRACE else ["Полотно","К краю","Смола"])[edge+1]
	elif (k==KEY and n==2) or (k==OATH and n==4):
		a.ready=edge!=0 and edge!=a.step
		a.tool.position.x=.51*(edge if a.ready else -a.step)
		a.title=("Крепить" if k==KEY else "Ответить") if a.ready else "Влево" if a.step>0 else "Вправо" if a.step<0 else "К краю"
	elif k==KEY and n==3:
		follow(a,d,CHANNEL,["Право ↑","Вниз","Влево"],"Скрепить")
	elif k==KEY and n==4:
		a.age=fmod(a.age+dt,4.)
		var t:=cos(a.age*TAU/4.)
		a.tool.position=Vector3(.53*t,.78+.78*(1.-t*t),.0)
		a.ready=edge*t>.83
		a.title="Лови" if a.ready else "Жди" if edge else "К краю"
	elif k==KEY:
		if d.distance_to(Vector2.DOWN*.53)<.25:
			a.age=minf(1.15,a.age+dt)
			if a.age>=1.15:a.step=1
		else:
			a.age=maxf(.0,a.age-dt*.62)
			if a.age==.0:a.step=0
		a.tool.scale=Vector3.ONE*(.28+.74*a.age)
		a.ready=a.step==1 and d.length()<.26
		a.title="Вдавить" if a.ready else "В центр" if a.step else "Смола" if a.age else "Вниз"
	elif k==TRACE and n==2:
		a.age=clampf(a.age+dt*(1. if edge<0 else -1.6),.0,3.)
		a.ready=edge<0 and a.age>=1. and a.age<=2.23
		a.tool.position=Vector3(-.49,.72+.12*a.age,.0)
		a.tool.scale=Vector3.ONE*(1.48 if a.ready else 1.)
		a.title="Остуди" if a.age>2.23 else "Сними" if a.ready else "Грей" if edge<0 else "Влево"
	elif k==TRACE and n==4:
		if d.length()<.23:a.step=0
		follow(a,d,COALS,["Влево","Вверх","Вправо","Вниз"],"Передать")
	elif k==TRACE:
		a.age=fmod(a.age+dt,4.)
		var beat:float=a.age-1.45 if a.age>=1.45 else a.age
		a.tool.position=Vector3(.52*a.late*(1 if a.age>=1.45 else -1),.83+beat*.28,.0)
		a.tool.visible=beat<1.
		a.ready=(edge==a.late and a.age>=1.45) if n==3 else (edge==-a.late and a.age<1.45)
		a.title=("Узнать" if n==3 else "Заглуши") if a.ready else "Слушай" if n==3 else "Влево" if a.late>0 else "Вправо"
	elif n==1:
		var top:=d.distance_to(Vector2.UP*.54)<.26
		a.age=clampf(a.age+dt*(1. if top else -1.),.0,1.1)
		a.tool.rotation.x=-.36*a.age
		a.ready=top and a.age>=1.1
		a.title="Подпереть" if a.ready else "Держи" if top else "Вверх"
	elif n==2:
		follow(a,d,[Vector2.DOWN*.54,Vector2.ZERO,Vector2.UP*.54],["Вниз","В центр","Вверх"],"Извлечь")
	else:
		a.age=fmod(a.age+dt,3.6)
		a.tool.rotation.z=sin(a.age*TAU/1.2) if a.age<2.4 else .0
		a.ready=d.length()<.26 and a.age>=2.4
		a.title="Назваться" if a.ready else "В центр" if d.length()>=.26 else "Жди"

static func follow(a:Dictionary,d:Vector2,path:Array,arrows:Array,finish:String):
	if a.step<path.size() and d.distance_to(path[a.step])<.24:a.step+=1
	var p:Vector2=path[mini(a.step,path.size()-1)]
	a.tool.position=Vector3(p.x,.81,p.y)
	a.ready=a.step==path.size() and d.distance_to(p)<.27
	a.title=finish if a.ready else arrows[mini(a.step,path.size()-1)]

static func advance(l,k:int,n:int):
	l.g.saga.witness.progress[k]=n
	install(l)
	l.g.note(hint(l.g.saga),6.)
	l.g.save_game()

static func use(l,key:String):
	var k:=room(l)
	if k<0 or SITES[k-KEY]!=key or not l.sites.has(key) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var line:Array=[AFTER,SIGNS,WATCH][k-KEY]
	var side:=result(s,k)
	if side>=0:
		l.g.note(line[side],6.)
		return
	if not live(s) or k!=job(s):return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if (k==KEY and not l.done("chest")) or (n==1 and k!=OATH and (absf(d.x)<=.31 or d.length()>=.95)) or ((n>1 or (n and k==OATH)) and not a.ready):
		l.g.note(hint(s),6.)
		return
	if ((k==KEY and n==2) or (k==OATH and n==4)) and not a.step:
		a.step=int(signf(d.x))
		tick_local(l,.0)
		l.g.note("Теперь с другой стороны.")
		return
	if k==OATH:
		side=s.promise(ID)
		if not n or n%2:
			advance(l,k,n+1 if n else 1+2*side)
			return
	else:
		if n<4:
			advance(l,k,1 if not n else 2+int(d.x>0.) if n==1 else n+2)
			return
		side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("chest" if k==KEY else "room",REGION,"" if k==KEY else l.kind)
	install(l)
	l.g.note(line[side],6.)
	l.g.trail.speech.say(l.g.trail,line[side],"Оркус")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func nut(at:Vector3):
		stone(at,Vector3(.14,.19,.14),WATER_BLUE,METAL,8)
		band(at.x,at.z,at.y,.15,.035,BRASS,METAL,8)

	func tool(k:int,n:int)->Mesh:
		if k==OATH and n==1:box(.0,.0,.0,.29,.09,1.23,OAK,WOOD)
		elif k==OATH and n==3:
			rod(Vector3.ZERO,U*.68,.045,BRONZE,METAL)
			jewel(.0,.68,.0,.088,ROSE,LIGHT)
		elif k==KEY and n==4:nut(Vector3.ZERO)
		else:jewel(.0,.0,.0,.126,FIRE,LIGHT)
		return finish()

	func build(k:int,n:int,side:int,castle:bool)->Mesh:
		if k==KEY:
			for i in [-1,1]:
				stem([Vector3(.69*i,.0,-.54),Vector3(.49*i,.62,-.34),Vector3(.58*i,.49,.38),Vector3(.33*i,.0,.78)],[.19,.11,.082,.04],OAK,WOOD,7)
				band(.52*i,.0,.0,.064,.72,BRONZE,METAL)
			if n in [3,5] or side==1:
				for i in 2:
					var p:Vector2=CHANNEL[i]
					var q:Vector2=CHANNEL[i+1]
					rod(Vector3(p.x,.53,p.y),Vector3(q.x,.53,q.y),.08,BRASS,METAL)
				band(.0,.53,.37,.2,.15,FIRE,GLASS)
			elif n==4 or side==0:box(.0,.54,.0,1.11,.046,.65,IVORY,CLOTH)
			if side>=0:nut(Vector3(.0,.71,.5*side))
		elif k==TRACE:
			band(.0,.0,.0,.73,.48,IRON,STONE,12)
			band(.0,.0,.48,.34,.1,WATER_BLUE,GLASS,12)
			for i in [-1,1]:
				band(.49*i,.0,.49,.19,.13,BRONZE,METAL)
				band(.49*i,.0,.62,.14,.046,FIRE if i<0 and side!=1 else IVORY,LIGHT)
			if side==0:nut(Vector3(.49,.82,.0))
			if side==1:rod(Vector3(-.49,.68,.0),Vector3(.49,.68,.0),.026,BRASS,METAL)
		else:
			for i in range(-2,3):
				box(.31*i,.31,.0,.29,.58 if i or castle else .39,1.29,BEAM,WOOD)
			if castle:
				for i in [-1,1]:band(.5*i,.0,.61,.15,.19,BRASS,METAL)
			if side>=0:
				box(.0,.66,.0,.62,.05,.9,IVORY,CLOTH)
				for j in 4:box(.0,.7,.15*j-.25,.39,.02,.034,SOOT,CLOTH)
		return finish()
