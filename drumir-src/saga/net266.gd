extends RefCounted

const ID:=266
const REGION:=0
const KEY:=1064
const TRACE:=1065
const SITES:=["net266_snare","net266_knot"]
const STRANDS:=[Vector2(-.53,.22),Vector2(.0,-.51),Vector2(.53,.22)]
const CROSS:=[Vector2(-.51,.43),Vector2(.51,-.43),Vector2(-.51,-.43),Vector2(.51,.43)]
const AFTER:=[
	"Дурин подбил клин под сеть. Под ней проходит даже телега. Наёмники ушли за холм. С верхней развилки Лаит машет, а его тень запаздывает на удар.",
	"Ловцы висят в своей сети. Один кивает на развилку. Тень Лаита там повторяет каждое его движение через удар."
]
const SIGNS:=[
	"Из обрезков сети пленник сплёл перевязь. На изнанке виден знак Шада. Пленник согласился провести раненых через нижний ход.",
	"Петля сорвала с ловца перчатку. В подкладке приказ Шада закрыть нижний ход. Дурин поставил у люка двух часовых."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return TRACE
	return -1

static func gated(s)->bool:return live(s) and (s.tracing or stage(s)>0)

static func harvest(s,extra:String):
	if not live(s) or s.tracing or stage(s) or s.g.locals.active:return
	var w=s.g.wild
	if not w.active:return
	var h=w.harvest
	if not h.active() or not h.final or h.rounds<=0 or h.stage!=h.rounds or extra!=str(h.item):return
	if not w.objs.has(h.key) or w.region(w.objs[h.key].pos)!=REGION:return
	s.witness.progress[KEY]=1

static func destination(s)->String:
	if s.tracing:return "Под городом · Узел Шада"
	return "У ворот · Сеть Дурина" if stage(s) else "За воротами · Упор для сети"

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if room(l)!=TRACE or not l.done("secret"):return "На первом ярусе под Ясным городом открой решётку рычагом."
		return [
			"Найди под решёткой узел Шада. В сети запутался пленный.",
			"Слева нож для строп. Справа крюк, чтобы вернуть петлю ловцу.",
			"Подрежь три стропы в любом порядке. Задержись у каждой метки слева, вверху и справа.",
			"Перехлестни концы. От левой нижней скобы к правой верхней, затем от левой верхней к правой нижней.",
			"Поддержи пленника в центре. Когда сеть опустится, шагни с ним вниз и подхвати его.",
			"Отойди вверх. Дёрни крюк, когда рука ловца окажется внутри кольца."
		][stage(s,TRACE)]
	return [
		"Добудь сырьё за воротами Ясного города. Дурину нужен упор для сети.",
		"У ворот с левого края подведи упор под сеть. Справа можно выбить кол и поймать самих ловцов.",
		"Подведи рычаг снизу. Проведи его через центр к верхней перекладине.",
		"Столкни ловцов. Встань в центре и выбей кол, когда оба сойдутся у сети.",
		"Надави слева и заклинь рычаг, пока сеть поднята." if result(s,1060)!=1 else "Нить от памятника ведёт к правой стойке. Надави справа и заклинь рычаг, пока сеть поднята.",
		"Подхвати свободный конец справа и оттяни его влево. Удерживай, пока петля не затянется."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if not gated(s):return "exit"
	if room(l)!=job(s):return "dungeon" if l.kind=="city" else "exit"
	if s.tracing and not l.done("secret"):return "secret"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if k==TRACE:
		for anchor in ["secret","relic","chest","exit","down","draft","chest2"]:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
			if not picks.is_empty():return picks[0]
		return Vector2.INF
	return l.g.saga.witness.Gear247.gate(l)

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not gated(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l,k)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material if k==TRACE else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.ready=false
	a.step=0
	a.clock=0.
	a.parts=[]
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	if side>=0:
		a.title=(["Перевязь","Перчатка"] if k==TRACE else ["Клин","Ловцы"])[side]
		return
	var evac=s.witness.Evac238
	if k==KEY:
		l.g.castbook.spawn(a.node,"Дурин",Vector2(-.84,-.87))
		a.anchor=1 if result(s,1060)==1 else -1
	a.title="Узел Шада" if k==TRACE else "Сеть Дурина"
	if n<2:return
	a.tool=evac.part(a.node,Art.new().tool(k==TRACE,n))
	if k==TRACE and n==2:
		for point in STRANDS:
			var mark=evac.part(a.node,Art.new().marker())
			mark.position=Vector3(point.x,.21,point.y)
			a.parts.append(mark)
	elif k==KEY and n==3:
		for i in 2:a.parts.append(l.g.castbook.spawn(a.node,"Наёмник",Vector2.ZERO))
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not gated(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
		a.title=(["Нож","К краю","Крюк"] if s.tracing else ["Рычаг","К краю","Выбить кол"])[1+edge]
	elif n>=2:
		a.clock+=dt
		if d.length()>1.26:
			a.age=.0
			a.step=0
			for mark in a.parts:mark.visible=true
		if s.tracing:knot(a,n,d,dt)
		else:snare(a,n,d,dt)

static func snare(a:Dictionary,n:int,d:Vector2,dt:float):
	a.tool.position=Vector3(.0,.63,-.18)
	if n==2:
		if a.step<3 and d.distance_to(Vector2.DOWN*.55*(1-a.step))<.27:a.step+=1
		a.tool.position.z=.62-.32*a.step
		a.ready=a.step==3
		a.title=["Снизу","В центр","Кверху","Поддеть"][a.step]
	elif n==3:
		var gap:=.25+.96*absf(cos(a.clock*1.13))
		for i in 2:a.parts[i].position=Vector3((2*i-1)*gap,.0,.43)
		a.ready=d.length()<.29 and gap<.57
		a.title="Выбить!" if a.ready else "В центр" if d.length()>=.29 else "Жди обоих"
	elif n==4:
		var weight:=d.distance_to(Vector2.RIGHT*.56*a.anchor)<.3
		a.age=clampf(a.age+dt*(1. if weight else -2.),.0,1.55)
		a.tool.rotation.z=-.63*a.age*a.anchor
		a.ready=a.age>=1.55
		a.title="Вбить клин" if a.ready else "Дави %d%%"%int(a.age*64.) if weight else "Справа" if a.anchor>0 else "Слева"
	else:
		if d.distance_to(Vector2.RIGHT*.56)<.29:a.step=1
		var taut:bool=a.step and d.distance_to(Vector2.LEFT*.56)<.29
		a.age=minf(1.1,a.age+dt) if taut else .0
		a.tool.position.x=clampf(d.x,-.56,.56) if a.step else .56
		a.tool.scale.x=1.-a.age*.64
		a.ready=a.age>=1.1
		a.title="Связать" if a.ready else "Держи" if taut else "Влево" if a.step else "Справа"

static func knot(a:Dictionary,n:int,d:Vector2,dt:float):
	a.tool.position=Vector3(clampf(d.x,-.58,.58),.51,clampf(d.y,-.51,.51))
	if n==2:
		var near:=-1
		for i in 3:
			if d.distance_to(STRANDS[i])<.24 and a.parts[i].visible:near=i
		a.age=a.age+dt if near>=0 else .0
		if a.age>.48:
			a.parts[near].visible=false
			a.age=.0
			a.step+=1
		a.ready=a.step==3
		a.title="Ослабить" if a.ready else "Стропы %d/3"%a.step
	elif n==3:
		if a.step<4 and d.distance_to(CROSS[a.step])<.26:a.step+=1
		a.ready=a.step==4
		a.title=["Снизу слева","Вверх вправо","Влево","Вниз вправо","Замкнуть"][a.step]
	elif n==4:
		if d.length()<.28:a.age=minf(1.34,a.age+dt)
		elif a.age<1.34:a.age=.0
		a.tool.position.y=1.45-.8*a.age
		a.ready=a.age>=1.34 and d.distance_to(Vector2.DOWN*.56)<.28
		a.title="Подхватить" if a.ready else "Шаг вниз" if a.age>=1.34 else "Держи" if d.length()<.28 else "В центр"
	else:
		a.tool.position=Vector3(.81*cos(a.clock*1.35),.85,-.06)
		a.ready=absf(a.tool.position.x)<.29 and d.distance_to(Vector2.UP*.56)<.3
		a.title="Дёрнуть!" if a.ready else "Жди руку" if d.distance_to(Vector2.UP*.56)<.3 else "Кверху"

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not gated(s) or k!=job(s):return
	if k==TRACE and not l.done("secret"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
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
	s.signal_event("secret" if k==TRACE else "gather",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дурин")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func marker()->Mesh:
		band(.0,.0,.0,.16,.07,BRASS,METAL)
		jewel(.0,.11,.0,.078,FIRE,LIGHT)
		return finish()

	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n==2:
				rod(-X*.22,X*.05,.061,OAK,WOOD)
				rod(X*.05,X*.36+U*.08,.084,IVORY,METAL,6,.01)
			elif n==3:
				rod(-U*.22,U*.2,.045,BRASS,METAL)
				rod(U*.2,X*.18+U*.2,.046,BRASS,METAL)
				rod(X*.18+U*.2,X*.18+U*.04,.043,BRASS,METAL)
			elif n==4:
				box(.0,.0,.0,.78,.12,.28,IVORY,CLOTH)
				for d:float in S:rod(X*.31*d,X*.37*d+U*.29,.032,OAK,WOOD)
			else:glove()
		elif n==3:
			rod(-U*.45,U*.76,.075,OAK,WOOD)
			jewel(.0,.79,.0,.11,FIRE,LIGHT)
		elif n==5:band(.0,.0,.0,.31,.086,BRASS,METAL)
		else:
			rod(-X*.69,X*.69,.083,OAK,WOOD)
			for d:float in S:rod(X*.62*d,X*.74*d,.094,BRASS,METAL)
		return finish()

	func glove():
		box(.0,.0,.0,.22,.31,.15,BRONZE,CLOTH)
		box(.0,.15,.0,.28,.075,.18,BRASS,METAL)
		for i in 4:rod(X*(i-1.5)*.063-U*.12,X*(i-1.5)*.057-U*.29,.031,BRONZE,CLOTH)

	func weave(y:float,h:float):
		for i in 7:
			var x:float=(i-3)*.23
			rod(Vector3(x,y,-.36),Vector3(x,y+h,-.36),.022,OAK,WOOD)
		for j in 5:
			var line:=Vector3(0.,y+h*j*.25,-.36)
			rod(line-X*.74,line+X*.74,.023,BRASS,CLOTH)

	func build(trace:bool,n:int,side:int)->Mesh:
		for d:float in S:
			box(.74*d,.82,-.36,.12,1.64,.13,BEAM,WOOD)
			jewel(.74*d,1.65,-.36,.087,BRASS,LIGHT)
			stone(Vector3(.74*d,.11,-.36),Vector3(.21,.16,.19),STONE_GREY,STONE,7)
		if trace:
			if side==0:
				for d:float in S:rod(X*.59*d+U*1.36-Z*.36,U*.89-Z*.36,.083,IVORY,CLOTH)
				jewel(.0,.89,-.36,.11,FIRE,LIGHT)
			elif side==1:
				frame.origin=Vector3(.0,.93,-.23)
				glove()
			else:
				weave(.52,.88)
				if n==5:
					for i in 16:
						var a:=TAU*i/16.
						var b:=TAU*(i+1)/16.
						rod(Vector3(.32*cos(a),.85+.32*sin(a),.045),Vector3(.32*cos(b),.85+.32*sin(b),.045),.034,FIRE,LIGHT)
				elif n==3:
					for point in CROSS:band(point.x,point.y,.04,.13,.055,BRASS,METAL)
		elif side==0:
			weave(1.28,.37)
			rod(-X*.63-Z*.33,X*.41+U*1.36-Z*.33,.071,BRASS,METAL)
		elif side==1:
			for d:float in S:
				stone(X*.33*d+U*.96-Z*.48,Vector3(.22,.24,.23),IRON,METAL,8)
				rod(X*.33*d+U*1.12-Z*.48,X*.33*d+U*1.31-Z*.48,.046,FIRE,CLOTH)
			weave(.57,.83)
		else:weave(.21,1.04)
		return finish()
