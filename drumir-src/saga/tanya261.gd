extends RefCounted

const ID:=261
const REGION:=0
const KEY:=1044
const TRACE:=1045
const SITES:=["tanya261_voice","tanya261_loop"]
const AFTER:=[
	"Таня договорила. «Не стирай нашу встречу, даже если больно». Лаит отпускает рычаг и прикладывает ладонь к окну.",
	"Мира прячет катушку с голосом Тани под печать. Теперь даже поворот рычага Лаита не сотрёт её последние слова."
]
const SIGNS:=[
	"Маятник замер. Таня впервые за целый день отдёрнула руку от задвижки и сама постучала в стекло.",
	"На воске остался знак выхода из петли. Таня ведёт пальцем по стеклу навстречу твоему движению."
]
const BACK:=[Vector2.UP,Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2.UP]
const SIGN:=[Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2.RIGHT]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func square(l)->bool:return l.active and l.region==REGION and l.kind=="city" and l.sites.has("exit")

static func hint(s)->String:
	if s.tracing:return [
		"У памятника на площади всмотрись в повторяющийся жест Тани.",
		"Слева останови маятник. Справа запиши знак на воске.",
		"Лови груз в левой точке. Держись слева от маятника.",
		"Прочерти знак Тани. Слева вверх, затем вниз и направо.",
		"Обойди циферблат против часовой стрелки от верхней риски.",
		"Встань справа. Когда отражение уйдёт влево, сними воск."
	][stage(s,TRACE)]
	return [
		"На площади Ясного города спроси Таню, чего она хочет.",
		"Слева затормози рычаг Лаита. Справа запиши голос Тани.",
		"Потяни рычаг сверху через центр вниз. Удержи тормоз.",
		"Справа натяни ленту до упора. Из центра пиши голос.",
		"Отступи от рычага на шаг вниз. Не перебивай Таню.",
		"У верхнего края запечатай ленту в паузе между словами."
	][stage(s)]

static func route(l)->String:
	if not l.active or l.region!=REGION:return ""
	var s=l.g.saga
	if not live(s):return ""
	if not square(l):return "exit"
	if not stage(s,job(s)):return "landmark" if s.tracing else "companion"
	return SITES[int(s.tracing)]

static func install(l):
	if not square(l):return
	var s=l.g.saga
	for i in 2:
		var k:=KEY+i
		var key:String=SITES[i]
		var side:=result(s,k)
		var n:=stage(s,k)
		if side<0 and (not n or not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,2 if i else 0)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.ready=false
		a.step=0
		a.elapsed=0.
		a.age=0.
		a.node.mesh=Art.new().build(i==1,n,side)
		for child in a.node.get_children():child.queue_free()
		a.erase("tool")
		a.marks=[]
		if side>=0:
			a.title=(["Пауза","Знак Тани"] if i else ["Слова Тани","Запись"])[side]
			continue
		a.title="Маятник" if i else "Голос Тани"
		var evac=s.witness.Evac238
		a.tool=evac.part(a.node,Art.new().tool(i==1))
		a.tool.position=Vector3(0.,1.15,-.36)
		if n in [3,4]:
			var bead:=Art.new().mark()
			for j in (4 if i else 3):
				var gem=evac.part(a.node,bead)
				var point:Vector2=(BACK if n==4 else SIGN)[j]*.58
				gem.position=Vector3(point.x,.33,point.y) if i else Vector3((j-1)*.32,1.86,-.39)
				gem.visible=false
				a.marks.append(gem)
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not square(l) or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	a.elapsed+=dt
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Остановить","К краю","На воск"] if s.tracing else ["Тормоз","К краю","Запись"])[edge+1]
	elif s.tracing:loop(a,n,d)
	else:voice(a,n,d,dt)

static func loop(a:Dictionary,n:int,d:Vector2):
	if n in [2,5]:
		var x:=sin(float(a.elapsed)*2.1)
		a.tool.position=Vector3(x*.58,.78+x*x*.26,-.34)
		var aligned:=d.distance_to(Vector2.RIGHT*(.59 if n==5 else -.59))<.29
		a.ready=aligned and x<-.69
		a.title=("Снять воск" if n==5 else "Поймать") if a.ready else "Жди" if aligned else "Вправо" if n==5 else "Влево"
		return
	var path:Array=BACK if n==4 else SIGN
	if d.length()>1.14:a.step=0
	if a.step<path.size() and d.distance_to(path[a.step]*.58)<.25:a.step+=1
	a.ready=a.step==path.size() and d.distance_to(path.back()*.58)<.28
	for j in 4:a.marks[j].visible=j<a.step
	var target:Vector2=path[mini(a.step,path.size()-1)]
	a.tool.position=Vector3(target.x*.58,.51,target.y*.58)
	a.title=("Разорвать" if n==4 else "Запомнить") if a.ready else ["Вверх","Влево","Вниз","Вправо"][BACK.find(target)]

static func voice(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==2:
		if d.length()>1. or absf(d.x)>.4:a.step=0
		if a.step<3 and d.distance_to(Vector2.DOWN*(a.step-1)*.57)<.25:a.step+=1
		var pulled:bool=a.step==3 and d.distance_to(Vector2.DOWN*.57)<.28
		a.age=minf(.62,a.age+dt) if pulled else .0
		a.ready=a.age>=.6
		a.tool.position.y=1.57-.25*a.step
		a.title="Тормоз" if a.ready else "Держи" if pulled else ["Вверх","В центр","Вниз","Вниз"][a.step]
	elif n==3:
		var tension:=d.distance_to(Vector2.RIGHT*.6)<.27
		if not a.step:
			a.age=clampf(a.age+(dt if tension else -dt),0.,.9)
			a.tool.position.x=.54*a.age
			if a.age>=.89:a.step=1
		else:
			if d.length()>1.12:
				a.step=0
				a.age=.0
			elif d.length()<.29:a.age=minf(2.25,a.age+dt)
			a.tool.rotation.z=a.age*5.
		for i in 3:a.marks[i].visible=a.age>=1.3+.42*i
		a.ready=a.age>=2.14 and d.length()<.29
		a.title="Записать" if a.ready else "Пишу" if a.step and d.length()<.29 else "В центр" if a.step else "Натяни" if tension else "Вправо"
	elif n==4:
		var apart:=d.distance_to(Vector2.DOWN*1.05)<.26
		a.age=minf(2.2,a.age+dt) if apart else .0
		for i in 3:a.marks[i].visible=a.age>=(i+1)*.65
		a.ready=a.age>=1.95
		a.title="Выслушать" if a.ready else "Слушай" if apart else "Шаг вниз"
		a.tool.position.y=.72+.2*absf(sin(float(a.age)*4.8))
	elif n==5:
		var silence:=sin(float(a.elapsed)*3.)<-.34
		a.tool.visible=not silence
		a.ready=silence and d.distance_to(Vector2.UP*.58)<.28
		a.title="Печать" if a.ready else "Жди тишину" if d.y<-.33 else "Вверх"

static func begin(l)->bool:
	if not square(l) or not l.near("companion") or l.visitor!="Таня":return false
	var s=l.g.saga
	if not live(s) or s.tracing or l.danger() or l.g.hp<=0.:return false
	advance(l,KEY,maxi(1,stage(s)))
	return true

static func listen(l)->bool:
	if not square(l) or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or not s.tracing or l.danger() or l.g.hp<=0.:return false
	advance(l,TRACE,maxi(1,stage(s,TRACE)))
	return true

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	if not square(l) or key not in SITES or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY+SITES.find(key)
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if not n or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=3:
		advance(l,k,2+int(d.x>0.) if n==1 else n+2)
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("meet" if k==KEY else "landmark",REGION,s.speaker() if k==KEY else "")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Таня")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func mark()->Mesh:
		jewel(.0,.0,.0,.086,FIRE,LIGHT)
		return finish()

	func tool(trace:bool)->Mesh:
		if trace:
			stone(Vector3.ZERO,Vector3(.12,.19,.12),BRASS,METAL,8)
			jewel(.0,.0,.09,.064,SNOW,LIGHT)
		else:
			rod(-X*.22,X*.22,.065,BRONZE,METAL)
			for d:float in S:jewel(d*.22,.0,.0,.085,FIRE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		band(.0,.0,.0,.79,.17,IRON,METAL,16)
		band(.0,.0,.17,.70,.055,IVORY,STONE,16)
		for d:float in S:
			rod(.66*d*X-.5*Z+.1*U,.66*d*X-.5*Z+1.7*U,.052,BRONZE,METAL)
		box(.0,1.71,-.5,1.51,.094,.12,BRASS,METAL)
		if trace:
			for j in 12:
				var p:=Vector2.from_angle(j*TAU/12.)*.64
				band(p.x,p.y,.225,.044,.03,BRONZE,METAL)
			box(0.,.97,-.5,1.18,1.32,.055,DARK,GLASS)
			if n in [3,5] or side==1:
				for j in 3:
					var a:Vector2=SIGN[j]*.49
					var b:Vector2=SIGN[j+1]*.49
					rod(Vector3(a.x,.26,a.y),Vector3(b.x,.26,b.y),.037,ROSE,CLOTH)
			if side==0:
				rod(1.68*U-.36*Z,.66*U-.36*Z-.58*X,.036,BRASS,METAL)
				jewel(-.58,.66,-.36,.14,SNOW,LIGHT)
		else:
			box(.0,.97,-.5,1.22,1.34,.075,WATER_BLUE,GLASS)
			if n in [3,5] or side==1:
				for d:float in S:
					var hub:=X*.39*d+U*1.1-Z*.32
					rod(hub-Z*.07,hub+Z*.05,.22,BRASS,METAL)
					jewel(.39*d,1.1,-.23,.065,SOOT,WOOD)
				box(.0,.91,-.31,.78,.1,.04,IVORY,CLOTH)
				if side==1:jewel(.0,.91,-.21,.13,ROSE,CLOTH)
			if n in [2,4] or side==0:
				for d:float in S:rod(d*.1*X+.60*U-.34*Z,d*.1*X+1.6*U-.34*Z,.019,BRASS,METAL)
				if side==0:box(.0,.68,-.3,.6,.11,.13,BRONZE,METAL)
		return finish()
