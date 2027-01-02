extends RefCounted

const ID:=257
const REGION:=19
const KEY:=1028
const TRACE:=1029
const SITES:=["shard257_mirror","shard257_wraith"]
const CORNERS:=[Vector2(-.44,-.44),Vector2(.44,-.44),Vector2(.44,.44),Vector2(-.44,.44)]
const AFTER:=[
	"«Бранка!» Из осколка донёсся стук ложки. Дверь в конце улицы приоткрылась, и служанка Чертогов узнала своё имя.",
	"Под четырьмя рассказами проступил пятый. За столом сидит Бранка. Её ладонь сжимает медяк, а сухарь так и остался за щекой."
]
const SIGNS:=[
	"Пятая тень вышла за порог одна. За ней на камне остались следы. Спутники узнали походку Лаита.",
	"Четыре оттиска совпали со свечами. Под печатью дрожит пятая тень. Кто-то подложил в рассказ Лаита чужую смерть."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	return KEY if l.kind=="city" else TRACE if l.kind=="temple" else -1

static func hint(s)->String:
	if s.tracing:return [
		"В храме у четырёх свечей отыщи пятую тень.",
		"Слева позови тень к выходу. Справа сверь четыре оттиска.",
		"Встань снизу у порога. Когда тень приблизится, позови её.",
		"Обойди углы плиты в любом порядке. Жди оттиска у каждой свечи.",
		"Веди тень вправо к полосе. Когда догонит, отпусти.",
		"Жди в центре. Тень у левой верхней свечи? Прижми печать."
	][stage(s,TRACE)]
	return [
		"Найди Лаита с обломком на площади Мёртвых земель.",
		"Слева слушай голос. Справа сними четыре ложных отражения.",
		"Замри в центре оправы до отклика всех трёх струн.",
		"Коснись створок слева и справа по очереди. Повтори ещё раз.",
		"Снизу у раструба назови имя в паузе между вспышками.",
		"Держи зеркало сверху до пятого слоя. Спеши в центр."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "temple" if l.kind=="city" else "exit"
	if not s.tracing and not stage(s):return "companion"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if k==KEY:return l.g.saga.witness.Ribbon190.place(l,1)
	return l.g.saga.witness.Bloom250.place(l,l.g.saga.witness.Bloom250.TRACE)

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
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
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.ready=false
	a.age=0.
	a.step=0
	a.elapsed=0.
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.marks=[]
	if side>=0:
		a.title=(["Следы","Печать"] if k==TRACE else ["Имя","Пятый слой"])[side]
		return
	a.title="Пять теней" if k==TRACE else "Оправа"
	var evac=s.witness.Evac238
	a.tool=evac.part(a.node,Art.new().tool(k==TRACE))
	if k==TRACE:
		a.tool.position=Vector3(.0,.23,.56)
	else:
		a.tool.position=Vector3(.0,1.28,-.27)
	if k==TRACE and n==3 or k==KEY and n==2:
		var bead:=Art.new().mark()
		for i in (4 if k==TRACE else 3):
			var gem=evac.part(a.node,bead)
			gem.position=Vector3(CORNERS[i].x,.73,CORNERS[i].y) if k==TRACE else Vector3((i-1)*.27,1.75,-.31)
			gem.visible=false
			a.marks.append(gem)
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
	a.elapsed+=dt
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Позвать","К краю","Сверить"] if s.tracing else ["Слушать","К краю","Раскрыть"])[edge+1]
	if s.tracing:shadow(a,n,d,dt)
	else:glass(a,n,d,dt)

static func shadow(a:Dictionary,n:int,d:Vector2,dt:float):
	var p:=Vector2.from_angle(a.elapsed*1.72)*.59
	if n==4:
		var here:=Vector2(a.tool.position.x,a.tool.position.z)
		p=here.move_toward(d.limit_length(.56),dt*.53) if d.length()<1. else here.move_toward(Vector2.DOWN*.56,dt*.94)
		a.ready=d.distance_to(Vector2.RIGHT*.56)<.25 and p.distance_to(Vector2.RIGHT*.56)<.22
		a.title="Отпустить" if a.ready else "Жди тень" if d.x>.33 else "Вправо"
	elif n==2:
		var call:=d.distance_to(Vector2.DOWN*.56)<.28
		a.ready=call and p.y>.45
		a.title="Позвать" if a.ready else "Жди тень" if call else "Вниз"
	elif n==3:
		var at_mark:=false
		for i in 4:
			if d.distance_to(CORNERS[i])>.29 or a.step&(1<<i):continue
			at_mark=true
			a.age+=dt
			if a.age>=.35:
				a.step|=1<<i
				a.marks[i].visible=true
				a.age=.0
		if not at_mark:a.age=.0
		a.ready=a.step==15 and d.length()<1.
		a.title="Сравнить" if a.ready else "Держи" if at_mark else "Следы %d/4"%a.marks.filter(func(gem):return gem.visible).size()
	elif n==5:
		a.ready=d.length()<.27 and p.distance_to(CORNERS[0])<.30
		a.title="Прижать" if a.ready else "Жди тень" if d.length()<.27 else "В центр"
	a.tool.position=Vector3(p.x,.224,p.y)
	a.tool.rotation.y=-p.angle()

static func glass(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==2:
		a.age=minf(1.35,a.age+dt) if d.length()<.25 else .0
		for i in 3:a.marks[i].visible=a.age>=(i+1)*.43
		a.ready=a.age>=1.29
		a.title="Услышать" if a.ready else "Не двигайся" if a.age else "В центр"
		a.tool.scale=Vector3.ONE*(1.+a.age*.22)
	elif n==3:
		if d.length()>1.1:a.step=0
		if a.step<4 and d.distance_to(Vector2.RIGHT*(.56 if a.step%2 else -.56))<.27:a.step+=1
		a.ready=a.step==4 and d.x>.31 and d.length()<1.
		a.title="Развести" if a.ready else "Влево" if a.step<4 and a.step%2==0 else "Вправо"
		a.tool.rotation.y=PI*a.step*.23
	elif n==4:
		a.tool.visible=sin(a.elapsed*3.)>-.46
		a.ready=d.distance_to(Vector2.DOWN*.56)<.28 and not a.tool.visible
		a.title="Бранка!" if a.ready else "Пауза" if d.y>.31 else "Вниз"
	elif n==5:
		var above:=d.distance_to(Vector2.UP*.56)<.28
		a.age=clampf(a.age+dt*(1. if above else -1.3),.0,1.3)
		a.tool.position.y=1.28+.43*a.age
		a.ready=d.length()<.26 and a.age>.55 and a.step==1
		if a.age>=1.24:a.step=1
		if not a.age:a.step=0
		a.title="Закрепить" if a.ready else "В центр" if a.step else "Держи" if above else "Вверх"

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func begin(l)->bool:
	if room(l)!=KEY or not l.near("companion") or l.visitor!="Лаит":return false
	var s=l.g.saga
	if not live(s) or s.tracing or l.danger() or l.g.hp<=0.:return false
	if not stage(s):
		advance(l,KEY,1)
		l.g.note("Лаит отдаёт тебе обломок. "+hint(s),7.)
	else:l.g.note(hint(s),6.)
	return true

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
	if (not n and k==KEY) or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=3:
		advance(l,k,1 if not n else 2+int(d.x>0.) if n==1 else n+2)
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("meet" if k==KEY else "room",REGION,s.speaker() if k==KEY else "temple")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func mark()->Mesh:
		jewel(.0,.0,.0,.079,FIRE,LIGHT)
		return finish()

	func tool(trace:bool)->Mesh:
		if trace:
			box(.0,.0,.0,.45,.012,.097,SOOT,STONE)
			band(.15,.0,.0,.078,.013,DARK,STONE)
			jewel(-.19,.018,.0,.048,WATER_BLUE,LIGHT)
		else:
			stone(Vector3.ZERO,Vector3(.23,.35,.10),WATER_BLUE,GLASS,7)
			jewel(.0,.04,.11,.089,SNOW,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			band(.0,.0,.0,.88,.20,STONE_GREY,STONE,16)
			band(.0,.0,.2,.77,.02,IVORY,STONE,16)
			for p:Vector2 in CORNERS:
				band(p.x,p.y,.22,.085,.32,BRASS,METAL)
				jewel(p.x,.58,p.y,.063,FIRE,LIGHT)
				rod(Vector3(p.x,.224,p.y),Vector3(p.x*.34,.224,p.y*.34),.04,SOOT,STONE)
			if side==1 or n==5:band(-.44,-.44,.22,.19,.052,ROSE,CLOTH)
			if side==0 or n==4:
				rod(.22*U+.7*X-.35*Z,.22*U+.7*X+.35*Z,.037,BRASS,METAL)
				for i in 4:box(.16*i,.232,.09*(-1 if i%2 else 1),.117,.015,.072,DARK,STONE)
		else:
			band(.0,-.33,.0,.71,.17,BRONZE,METAL)
			for d:float in S:
				rod(X*.54*d-Z*.33+U*.14,X*.54*d-Z*.33+U*1.8,.062,BRASS,METAL)
				rod(X*.54*d-Z*.33+U*1.8,U*1.94-Z*.33,.074,BRONZE,METAL)
			box(.0,.95,-.41,1.09,1.51,.08,SOOT,STONE)
			for i in 4:box((i-1.5)*.25,1.04,-.33,.21,1.23,.06,WATER_BLUE,GLASS)
			if side==1 or n==5:box(.0,1.07,-.25,.32,1.10,.10,IVORY,LIGHT)
			if side==0 or n in [2,4]:
				for i in 3:rod(X*(i-1)*.27+U*.52-Z*.25,X*(i-1)*.27+U*1.74-Z*.25,.019,BRASS,METAL)
				ring(.0,.46,.27,.10,.24,.42,BRASS,METAL)
		return finish()
