extends RefCounted

const ID:=225
const REGION:=34
const KEY:=900
const TRACE:=901
const SITES:=["petition225_clerk","petition225_press","petition225_tube","petition225_gap","petition225_queue","petition225_soot"]
# The old roll of honour (Jean) remains in the middle of this room.
const STATIONS:=[Vector2(-2.64,.25),Vector2(2.57,.25),Vector2(1.56,3.32)]
const AFTER:=[
	"Под двумя оттисками Джу красуется допуск к жиле.",
	"Из трубы выпал латунный пропуск в рудники."
]
const SIGNS:=[
	"Проситель вернулся на своё место. Его номер 34.",
	"Под копотью видна подмена. Номер 34 перебили на 84."
]
const LEFT:=Vector2(-.72,.18)
const RIGHT:=Vector2(.72,.18)

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"У памятника прочти отказы на вывеске Канцелярии.",
		"Верни просителю его место в очереди или сними копоть с таблички.",
		"Встань в пустой круг и позови просителя, когда он подойдёт.",
		"Протри табличку углём от синей метки к золотой и обратно.",
		"Отнеси оттиск к вывеске и сравни номера."
	][stage(s,TRACE)]
	return [
		"В замке забери у Джу четвёртый отказ.",
		"Заверь имя и номер на прессе или отправь бланк по трубе.",
		"Именную строку прижми на одно деление. Жди синюю черту.",
		"Подпись с печатью глубже. Прижми на двух делениях.",
		"Слева направь капсулу вверх, справа отправь её в окошко.",
		"Капсула дошла. Забери у Джу пропуск в рудники."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind!="city":return "exit"
		return SITES[[3,4,4,5,3][stage(s,TRACE)]]
	if l.kind!="castle":return "castle" if l.kind=="city" else "exit"
	return SITES[[0,1,1,1,2,0][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Допуск к жиле" if side>=0 else "Взять пропуск" if n==5 else "Джу"
		1:return "Заложить лист"
		2:return "Перевести" if n==4 else "Вложить в трубу"
		3:return ("Номер 34" if not side else "Подмена") if side>=0 else "Сличить" if n==4 else "Отказы Джу"
		4:return "Занять место"
		_:return "Снять копоть" if n==3 else "Взять уголь"

# Reserve several clear patches around the actual monument. Other quests
# may already have permanently installed the board and the service door.
static func street(l,i:int)->Vector2:
	var anchor:Vector2=l.sites.landmark.pos
	for r in [2.75,3.75,5.,6.5,8.25,10.5,13.]:
		for a in 24:
			var p:Vector2=anchor+Vector2.from_angle(TAU*(a/24.+(i-3)/3.))*r
			if not l.valid(p,1.46):continue
			var clear:=true
			for k in l.sites:
				if k.begins_with("citizen") or k.begins_with("guard") or k.begins_with("neighbor_") or k=="merchant1":continue
				if p.distance_to(l.sites[k].pos)<2.59:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return l.g.saga.witness.Ribbon190.place(l,[1,3,5][i-3])

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","castle"] or not l.sites.has("exit"):return
	if l.kind=="city" and not l.sites.has("landmark"):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	var side:=result(s,k)
	var n:=stage(s,k)
	var active:bool=live(s) and job(s)==k
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if not active and (side<0 or i%3!=0):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=STATIONS[i] if k==KEY else street(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i==0:l.sites[key].person=l.g.castbook.spawn(node,"Джу",Vector2(.62,-.55))
			if i in [1,2,4,5]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().moving(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==it.state:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.line=0
		it.stroke=0
		if i==1:it.part.position=Vector3(0,1.65,-.58)
		if i==2:it.part.position=Vector3(-.66,.75,-.57)
		if i==4:it.part.position=Vector3(-1.09,0.,-.81)
		if i==5:it.part.position=Vector3(-.68,1.05,-.65)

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
	if k==KEY:s.signal_event("room",REGION,"castle")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Джу")
	l.g.save_game()
	if s.ready():s.open()

# Only completed impressions, the loaded capsule and the finished rubbing
# persist. A traveller returning mid-stroke must still do the whole pass.
static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if not s.tracing and n in [2,3] and l.sites.has(SITES[1]):
		var press:Dictionary=l.sites[SITES[1]]
		press.age=fmod(press.age+dt,6.)
		press.line=floori(press.age/2.)
		press.part.position.y=1.65-.34*press.line
		press.title=["Плита вверху","Прижать · 1","Прижать · 2"][press.line]
	elif s.tracing and n==2 and l.sites.has(SITES[4]):
		var queue:Dictionary=l.sites[SITES[4]]
		var in_place:bool=l._pos().distance_to(queue.pos)<.46
		queue.age=minf(queue.age+dt,1.65) if in_place else 0.
		queue.part.position.x=-1.09+.66*queue.age
		queue.title="Позвать" if queue.age>=1.65 else "Встать в круг"
	elif s.tracing and n==3 and l.sites.has(SITES[5]):
		var soot:Dictionary=l.sites[SITES[5]]
		var d:Vector2=l._pos()-soot.pos
		if absf(d.y-.18)>.39 or absf(d.x)>1.12:soot.stroke=0
		if d.distance_to(LEFT)<.24:
			if soot.stroke==2:
				advance(l,4)
				return
			soot.stroke=1
		if soot.stroke==1 and d.distance_to(RIGHT)<.24:soot.stroke=2
		soot.part.position.x=clampf(d.x,-.72,.72) if soot.stroke else -.72
		soot.title=["К синей","Вправо","Обратно"][soot.stroke]

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var k:=KEY if i<3 else TRACE
	if l.kind!=("castle" if k==KEY else "city"):return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-it.pos
	if i in [0,3] and n==0:advance(l,1)
	elif i==0 and n==5:finish_job(l,1)
	elif i==1 and n==1:advance(l,2)
	elif i==1 and n in [2,3]:
		if it.line!=n-1:l.g.note(hint(s),5.)
		elif n==2:advance(l,3)
		else:finish_job(l,0)
	elif i==2 and n==1:advance(l,4)
	elif i==2 and n==4:
		if d.distance_to(LEFT)<.29:
			it.line=1
			it.part.position=Vector3(0.,1.64,-.57)
			it.title="Справа пустить"
			l.g.note("Стрелка поднята. Теперь к правому рычагу.",5.)
		elif it.line and d.distance_to(RIGHT)<.29:advance(l,5)
		else:l.g.note(hint(s),5.)
	elif i==3 and n==4:finish_job(l,1)
	elif i==4 and n==1:advance(l,2)
	elif i==4 and n==2 and it.age>=1.65 and d.length()<.46:finish_job(l,0)
	elif i==5 and n==1:advance(l,3)
	else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		match i:
			1:
				box(0.,0.,0.,.89,.14,.61,IRON,METAL)
				band(0.,0.,.06,.18,.42,BRASS,METAL)
			2:
				band(0.,0.,0.,.12,.27,IVORY,CLOTH)
				band(0.,0.,.11,.14,.07,ROSE,CLOTH)
			4:
				ring(0.,0.,.08,.36,.19,.91,PINE,CLOTH)
				box(0.,1.04,0.,.52,.36,.32,BEAM,CLOTH)
				jewel(0.,1.41,0.,.215,IVORY)
				band(0.,0.,1.5,.28,.16,IRON,CLOTH)
				box(.18,1.,.19,.31,.28,.085,IVORY,CLOTH)
			5:
				box(0.,0.,0.,.21,.15,.36,SOOT,STONE)
				box(0.,.09,0.,.23,.06,.38,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2250+i
		match i:
			0:
				box(-.35,.42,-.43,1.07,.84,.67,OAK,WOOD)
				box(-.35,.89,-.43,1.19,.1,.82,BEAM,WOOD)
				box(-.35,.98,-.43,.66,.06,.51,IVORY,CLOTH)
				if side==0:
					for x in [-.5,-.2]:band(x,-.43,1.02,.12,.05,ROSE,CLOTH)
				elif side==1:
					box(-.35,1.06,-.43,.48,.09,.32,BRASS,METAL)
					jewel(-.35,1.15,-.43,.082,WATER_BLUE)
				else:
					for j in 4:box(-.35,1.02,-.6+j*.11,.47,.024,.029,IRON,WOOD)
			1:
				box(0.,.44,-.58,1.42,.87,.78,BEAM,WOOD)
				for sign:float in S:
					band(.57*sign,-.58,.86,.078,1.17,BRASS,METAL)
				box(0.,2.,-.58,1.43,.16,.32,OAK,WOOD)
				box(.57,1.31,-.58,.21,.08,.19,WATER_BLUE,GLASS)
				box(.57,.98,-.58,.21,.08,.19,ROSE,GLASS)
				if n in [2,3]:
					box(0.,.92,-.58,.8,.06,.51,IVORY,CLOTH)
					if n==3:jewel(.29,.97,-.58,.07,ROSE)
			2:
				for sign:float in S:
					band(sign*.72,.18,.045,.27,.07,BRASS if sign>0 else WATER_BLUE,METAL)
					band(sign*.66,-.73,0.,.14,1.63,BRONZE,METAL)
					for h in [.24,.74,1.37]:band(sign*.66,-.73,h,.158,.09,BRASS,METAL)
					rod(Vector3(sign*.66,1.58,-.73),Vector3(0.,1.74,-.73),.135,BRONZE,METAL,10)
				box(0.,.9,-.73,.49,.76,.25,OAK,WOOD)
			3:
				for sign:float in S:box(.87*sign,1.,-.78,.11,2.,.13,BEAM,WOOD)
				box(0.,1.49,-.78,1.89,.88,.13,OAK,WOOD)
				for j in 5:
					var x:=(j-2)*.328
					if j!=3 or side>=0:
						box(x,1.51,-.69,.28,.54,.05,BRASS if j==3 else IVORY,CLOTH)
						jewel(x,1.57,-.63,.064,ROSE if j==3 and side==1 else IRON)
			4:
				for j in 3:
					band(float(j-1)*.93,0.,.04,.45,.06,BRASS if j==1 else IRON,METAL)
					if j!=1:band(float(j-1)*.93,0.,.11,.18,.29,BEAM,WOOD)
			5:
				box(0.,.45,-.69,1.84,.9,.64,BEAM,WOOD)
				box(0.,.93,-.69,1.64,.08,.58,IVORY,CLOTH)
				for j in 5:box(-.53+.27*j,.99,-.69,.115,.044,.26,SOOT,STONE)
				band(-.72,.18,.03,.23,.06,WATER_BLUE,GLASS)
				band(.72,.18,.03,.23,.06,BRASS,METAL)
		return finish()
