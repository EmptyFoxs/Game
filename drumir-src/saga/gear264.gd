extends RefCounted

const ID:=264
const REGION:=0
const KEY:=1056
const TRACE:=1057
const OATH:=1058
const SITES:=["gear264_shaft","gear264_comb","gear264_record"]
const ROOMS:=["house","castle"]
const WATCH:=[
	"Мать Миры остановила барабан на пустом такте. Между шипами остался клочок записки из Бастиона. Под ним шевелится тёмная жила.",
	"Тюремщик узнал свой росчерк. Спрятанный в нём шип выпал из барабана. В описи проступило имя Элкила."
]
const AFTER:=[
	"Масло обволокло зубья. Шкатулка снова идёт тихо. Из-под крышки тянется тёмная жила, она ползёт против хода вала.",
	"Ржавая мана уходит сквозь медную петлю в отстойник. На сухом валу видно, как тёмная жила тянется к ключу Элкила."
]
const SIGNS:=[
	"Войлок глушит треснувший язычок. Из-за переборки слышно, как посыльный просит Элкила открыть дверь.",
	"Новая пружина держит строй. Между щелчками посыльный отстучал просьбу о помощи. Ключ у Элкила."
]
const LOOP:=[Vector2(-.52,.0),Vector2(-.49,-.5),Vector2(.49,-.5),Vector2(.52,.0)]
static func valid(k:int,n:int)->bool:return n in range(5) if k==OATH else k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if k==OATH and n and int(n>2)!=s.promise(ID):return 0
	return n
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else OATH if s.oath else KEY
static func applies(s)->bool:return s.current()==ID and not s.scout and (job(s)!=OATH or s.promise(ID)>=0)
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="castle" and job(l.g.saga)!=OATH:return TRACE
	if l.kind in ROOMS and ROOMS.find(l.kind)==l.g.saga.promise(ID):return OATH
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return KEY
	return -1

static func destination(s)->String:
	if s.tracing:return "Замок · Гребёнка Шкатулки"
	if not s.oath:return "Под городом · Вал Шкатулки"
	return "Замок · Опись караула" if s.promise(ID) else "Дом · Записка из Бастиона"

static func hint(s)->String:
	if job(s)==OATH:
		var n:=stage(s,OATH)
		if not n:return "Ищи в замке опись тюремщика." if s.promise(ID) else "В доме Миры достань записку у барабана."
		return [
			"Подложи записку под край барабана. От нижнего края проведи лист через середину наверх.",
			"Встань справа. Останови барабан в паузе после двух взмахов руки матери.",
			"Оттиск шипов в описи идёт по диагонали. Веди линейку из левого верхнего угла через центр в правый нижний.",
			"Поддень ложный шип слева. Нажимай, пока шип не поднимется, затем вытяни его из центра."
		][n-1]
	if s.tracing:return [
		"В замке Ясного города найди гребёнку Шкатулки.",
		"Слева возьми войлок. Справа можно натянуть пружину заново.",
		"Прижми войлок к дрожащему язычку. Он слева от центра." if result(s,1052)!=1 else "На пластине след воска. Прижми войлоком правый язычок.",
		"От центра тяни пружину вниз. У нижней риски держи один счёт, не перетяни.",
		"Ударь по двум целым язычкам. Начни с любого, пропусти тот, что под войлоком.",
		"Сверху придержи стопор. Отпусти его, когда стрелка пройдёт через середину слева направо."
	][stage(s,TRACE)]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("secret"):return "На первом ярусе под Ясным городом открой рычагом кожух Шкатулки."
	return [
		"Загляни под кожух у рычага.",
		"Слева маслёнка. Справа медная трубка для отвода ржавой маны.",
		"Снизу подставь маслёнку к валу. Дождись, пока метка на колесе пройдёт между зубьями.",
		"Обведи трубку вокруг колеса по скобам от левой через две верхние к правой. Вал посередине рвёт трубку.",
		"Переведи муфту из центра кверху. Удерживай, пока вал не промаслится.",
		"Качай помпу вправо и влево, пока не пойдёт мана. Сделай четыре хода. Начни с правого."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if job(s)==OATH:
		if l.kind=="city":return ROOMS[s.promise(ID)]
		return SITES[2] if room(l)==OATH else "exit"
	if room(l)!=job(s):return ("castle" if s.tracing else "dungeon") if l.kind=="city" else "exit"
	if not s.tracing and not l.done("secret"):return "secret"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if l.kind=="house":return l.g.saga.witness.Vow253.place(l)
	if l.kind=="castle":
		# Reserve the comb before the inventory, whichever the hero follows first.
		var seats:Array[Vector2]=[]
		for i in 240:
			var p:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
			if not l.valid(p,1.01) or l.nav.plan(l.data.start,p).is_empty():continue
			if not seats.is_empty() and p.distance_to(seats[0])<1.91:continue
			var clear:=true
			for tag in l.sites:
				if tag not in SITES and p.distance_to(l.sites[tag].pos)<1.91:
					clear=false
					break
			if not clear:continue
			if seats.size()==k-TRACE:return p
			seats.append(p)
		return l.g.saga.witness.spot(l)
	for anchor in ["secret","down","draft","chest2","exit","chest"]:
		if not l.sites.has(anchor):continue
		var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not picks.is_empty():return picks[0]
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var s=l.g.saga
	var keys:=[]
	if room(l)==KEY:keys.append(KEY)
	if l.kind=="castle":keys.append(TRACE)
	if l.kind in ROOMS and ROOMS.find(l.kind)==(result(s,OATH) if result(s,OATH)>=0 else s.promise(ID)):keys.append(OATH)
	for k:int in keys:
		var key:String=SITES[k-KEY]
		if l.sites.has(key) and result(s,k)<0 and (not live(s) or k!=job(s)):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
	for k:int in keys:
		if result(s,k)>=0 or (live(s) and k==job(s)):station(l,k)

static func station(l,k:int):
	var s=l.g.saga
	var key:String=SITES[k-KEY]
	var side:=result(s,k)
	if not l.sites.has(key):
		var p:=place(l,k)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,.0,p.y)
		node.material_override=l.hollows._material if k==KEY else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var crack:=1 if result(s,1052)==1 else -1
	var stamp:=n+10*(1+side)+100*(1+crack)
	if a.state==stamp:return
	a.state=stamp
	a.age=.0
	a.step=0
	a.ready=false
	a.crack=crack
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.node.mesh=Art.new().record(l.kind=="house",side>=0) if k==OATH else Art.new().build(k==TRACE,n,side,crack)
	if side>=0:
		a.title=(["Записка","Росчерк"] if k==OATH else ["Войлок","Пружина"] if k==TRACE else ["Вал","Отвод"])[side]
		return
	a.title=("Барабан" if l.kind=="house" else "Опись") if k==OATH else "Гребёнка" if k==TRACE else "Кожух"
	a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,5 if k==OATH and n==2 else 4 if k==OATH else n))
	a.tool.position=Vector3(.0,.68,.0)
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=room(l)
	if k<0 or not live(s) or k!=job(s):return
	var key:String=SITES[k-KEY]
	if not l.sites.has(key) or l.danger():return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,k)
	if k==OATH:
		record_tick(a,n,d,dt)
	elif n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
		a.title=(["Войлок","К краю","Пружина"] if k==TRACE else ["Масло","К краю","Трубка"])[edge+1]
	elif n>1:
		if k==TRACE:comb(a,n,d,dt)
		else:shaft(a,n,d,dt)

static func record_tick(a:Dictionary,n:int,d:Vector2,dt:float):
	if n in [1,3]:
		var start:=Vector2.DOWN*.56 if n==1 else Vector2(-.45,-.45)
		var target:Vector2=[start,Vector2.ZERO,-start][mini(a.step,2)]
		if a.step<3 and d.distance_to(target)<.235:a.step+=1
		a.tool.position=Vector3(target.x,.87,target.y)
		a.ready=a.step==3 and d.distance_to(-start)<.265
		a.title=("Вложить" if n==1 else "Совместить") if a.ready else (["Вниз","В центр","Вверх","Вверх"] if n==1 else ["Влево ↑","В центр","Вправо ↓","Вправо ↓"])[a.step]
	elif n==2:
		a.age=fmod(a.age+dt,3.4)
		a.tool.rotation.z=.91*sin(a.age*TAU/1.2) if a.age<2.4 else .0
		var right:=d.distance_to(Vector2.RIGHT*.56)<.27
		a.ready=right and a.age>=2.4
		a.title="Останови" if a.ready else "Жди" if right else "Вправо"
	elif n==4:
		if d.distance_to(Vector2.LEFT*.56)<.27:a.age=minf(1.4,a.age+dt)
		a.tool.position=Vector3(-.55+.39*a.age,.79+.32*a.age,.0)
		a.ready=a.age>=1.4 and d.length()<.26
		a.title="Вынуть" if a.ready else "В центр" if a.age>=1.4 else "Влево"

static func shaft(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:
			a.age=fmod(a.age+dt,3.2)
			a.tool.rotation.y=TAU*a.age/3.2
			var under:=d.distance_to(Vector2.DOWN*.56)<.27
			a.ready=under and cos(a.tool.rotation.y)<-.68
			a.title="Смазать" if a.ready else "Жди" if under else "Вниз"
		3:
			if d.length()<.245:a.step=0
			if a.step<4 and d.distance_to(LOOP[a.step])<.26:a.step+=1
			var p:Vector2=LOOP[mini(3,a.step)]
			a.tool.position=Vector3(p.x,.72,p.y)
			a.ready=a.step==4 and d.distance_to(p)<.28
			a.title="Соединить" if a.ready else ["Влево","Вверх","Вправо","Вниз","Справа"][a.step]
		4:
			if d.length()<.26:a.step=1
			var engage:bool=a.step and d.distance_to(Vector2.UP*.56)<.27
			a.age=clampf(a.age+dt*(1. if engage else -2.),.0,1.5)
			a.tool.position.z=-a.age*.34
			a.ready=engage and a.age>=1.5
			a.title="Отпустить" if a.ready else "Держи" if engage else "Вверх" if a.step else "В центр"
		5:
			var dir:=1 if a.step%2==0 else -1
			if a.step<4 and d.distance_to(Vector2.RIGHT*.56*dir)<.27:a.step+=1
			a.tool.rotation.z=clampf(-d.x,-.52,.52)
			a.ready=a.step==4 and d.distance_to(Vector2.LEFT*.56)<.28
			a.title="Слить" if a.ready else "Влево" if a.step%2 or a.step==4 else "Вправо"

static func comb(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:
			var contact:=d.distance_to(Vector2.RIGHT*.56*a.crack)<.26
			a.age=minf(1.,a.age+dt) if contact else .0
			a.tool.position=Vector3(.52*a.crack,.72+.14*sin(Time.get_ticks_msec()*.02)*(1.-a.age),.0)
			a.ready=a.age>=1.
			a.title="Прижать" if a.ready else "Держи" if contact else "Вправо" if a.crack>0 else "Влево"
		3:
			if d.length()<.24:a.step=1
			var pull:bool=a.step and d.distance_to(Vector2.DOWN*.56)<.26
			a.age=a.age+dt if pull else .0
			if a.age>1.93:
				a.step=0
				a.age=.0
			a.tool.scale.z=.38+a.age*.66
			a.ready=a.age>=.86
			a.title="Натянуть" if a.ready else "Держи" if pull else "Вниз" if a.step else "В центр"
		4:
			var center:=d.length()<.23
			var other:=d.distance_to(Vector2.LEFT*.56*a.crack)<.26
			a.ready=(center and a.step!=1) or (other and a.step!=2)
			a.tool.position.x=clampf(d.x,-.52,.52)
			a.title="Ударить" if a.ready else "В центр" if a.step!=1 else "Влево" if a.crack>0 else "Вправо"
		5:
			a.age=fmod(a.age+dt,4.)
			var angle:float=a.age*TAU/4.
			a.tool.rotation.z=sin(angle)
			var hold:=d.distance_to(Vector2.UP*.56)<.27
			a.ready=hold and absf(a.tool.rotation.z)<.55 and cos(angle)<.0
			a.title="Отпусти" if a.ready else "Жди" if hold else "Вверх"

static func use(l,key:String):
	var k:=KEY+SITES.find(key)
	if k<KEY or not l.sites.has(key) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note([AFTER,SIGNS,WATCH][k-KEY][side],6.)
		return
	if not live(s) or k!=job(s) or room(l)!=k:return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if k==OATH:
		side=s.promise(ID)
		if n and not a.ready:
			l.g.note(hint(s),6.)
			return
		if not n or n%2:
			s.witness.progress[k]=n+1 if n else 1+2*side
			install(l)
			l.g.note(hint(s),6.)
			l.g.save_game()
			return
	else:
		if (k==KEY and not l.done("secret")) or (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>1 and not a.ready):
			l.g.note(hint(s),6.)
			return
		if k==TRACE and n==4 and not a.step:
			a.step=1 if d.length()<.23 else 2
			tick_local(l,.0)
			l.g.note("Теперь второй целый язычок.")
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
	s.signal_event("secret" if k==KEY else "room",REGION,"" if k==KEY else l.kind)
	install(l)
	var line:String=[AFTER,SIGNS,WATCH][k-KEY][side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func record(home:bool,done:bool)->Mesh:
		box(.0,.31,.0,1.44,.61,1.35,OAK,WOOD)
		box(.0,.64,.0,1.19,.042,1.18,IVORY,CLOTH)
		if home:
			rod(Vector3(-.65,.81,-.23),Vector3(.65,.81,-.23),.184,BRONZE,METAL,12)
			for i in 7:box(.14*(i-3),.98,-.23,.06,.16 if i!=4 else .025,.06,BRASS,METAL)
			if done:box(.0,.68,.26,.45,.032,.36,WATER_BLUE,CLOTH)
		else:
			for j in 5:box(.0,.68,j*.17-.34,.89,.034,.036,SOOT,CLOTH)
			rod(Vector3(-.45,.71,-.45),Vector3(.45,.71,.45),.039,BRASS,METAL)
			if done:jewel(.4,.77,-.43,.103,ROSE,LIGHT)
		return finish()

	func cog():
		band(.0,.0,.0,.348,.12,BRASS,METAL,16)
		for i in 10:
			var prev:=start(Vector3.ZERO,TAU*i/10.)
			box(.0,.06,-.377,.116,.11,.117,BRONZE,METAL)
			frame=prev
		jewel(.0,.155,-.32,.085,IVORY,LIGHT)

	func tool(trace:bool,n:int)->Mesh:
		if not trace and n<=2:cog()
		elif trace and n==3:
			for i in 9:box(.0,.0,-.42+i*.105,.23,.085,.046,BRASS,METAL)
		elif n==5:
			rod(Vector3.ZERO,U*.78,.048,BRASS,METAL)
			jewel(.0,.78,.0,.094,FIRE,LIGHT)
		else:jewel(.0,.0,.0,.108,FIRE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int,crack:int)->Mesh:
		box(.0,.29,.0,1.47,.52,1.33,BEAM,WOOD)
		box(.0,.56,.0,1.53,.062,1.38,IRON,METAL)
		if trace:
			for i in range(-1,2):
				box(.52*i,.61,.0,.24,.065,1.-i*.17,BRASS,METAL)
				band(.52*i,-.36,.645,.066,.044,BRONZE,METAL)
			if n==4 or side==0:box(.52*crack,.68,.0,.32,.11,.43,ROSE,CLOTH)
			if side==1:
				for i in 8:rod(Vector3(-.4,.72,i*.1-.35),Vector3(.4,.72,i*.1-.35),.028,IVORY,METAL)
		else:
			if n>=3 or side>=0:
				var old:=start(U*.6)
				cog()
				frame=old
			if n in [3,5] or side==1:
				for p:Vector2 in LOOP:band(p.x,p.y,.59,.076,.086,IVORY,METAL)
				if side==1 or n==5:
					for i in 3:rod(Vector3(LOOP[i].x,.7,LOOP[i].y),Vector3(LOOP[i+1].x,.7,LOOP[i+1].y),.053,BRASS,METAL,8)
			if side==0 or n==4:band(.0,.0,.73,.185,.036,WATER_BLUE,GLASS)
			if n==2:box(.0,.65,.54,.21,.12,.14,IVORY,LIGHT)
		return finish()
