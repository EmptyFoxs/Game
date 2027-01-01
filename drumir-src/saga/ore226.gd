extends RefCounted

const ID:=226
const REGION:=12
const KEY:=904
const TRACE:=905
const SITES:=["ore226_share","ore226_cutter","ore226_rail","ore226_sample","ore226_magnet","ore226_quench"]
const PLACES:=[Vector2(0.,1.04),Vector2(-2.59,2.42),Vector2(2.73,.04),Vector2(0.,1.04),Vector2(-2.68,.19),Vector2(2.69,.17)]
const AFTER:=[
	"Казне десять граммов, кузнецу два. Осталось восемь.",
	"Казна получила вагонетку. Вторую Авось увёз в штольню."
]
const SIGNS:=[
	"Шлак остался на магните. Шахтёры за него не платят.",
	"Под слоем серебра проступила медь Канцелярии."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В кузнице сравни слитки на столике пробирщика.",
		"Слева сними шлак магнитом или справа закали пробу.",
		"От красного круга проведи магнит к обеим кучкам шлака.",
		"Как проба посинеет, опусти её в воду. Нагрев повторится.",
		"Отнеси закалённый слиток к образцу в центре. Сравни излом."
	][stage(s,TRACE)]
	return [
		"На рынке спроси Сиреневого, как разделить мифрил.",
		"Слева раздели пруток или справа развези руду.",
		"На синем круге отсеки десять граммов для Канцелярии.",
		"На золотом круге оставь восемь граммов. Два на починку.",
		"Встань слева. У развилки пошли вагонетку шахтёрам.",
		"Встань справа. У развилки пошли вагонетку в казну."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var room:="forge" if s.tracing else "market"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	if s.tracing:return SITES[[3,4,4,5,3][stage(s,TRACE)]]
	return SITES[[0,1,1,1,2,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return ("Починка" if not side else "Две доли") if side>=0 else "Сиреневый"
		1:return "Взять резец"
		2:return "К вагонеткам"
		3:return ("Чёрный шлак" if not side else "Медь") if side>=0 else "Сравнить" if n==4 else "Пробирщик"
		4:return "Взять магнит"
		_:return "Нагреть пробу"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["market","forge"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="market" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=live(s) and k==job(s)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if not active and (side<0 or i%3!=0):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=PLACES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i in [0,3]:l.sites[key].person=l.g.castbook.spawn(node,"Сиреневый" if i==0 else "Пробирщик",Vector2(-.64,-.55))
			else:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().moving(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
				if i==5:
					l.sites[key].hot=part.mesh
					l.sites[key].blue=Art.new().moving(6)
				if i==4:
					l.sites[key].chips=[]
					for u in 2:
						var chip:=MeshInstance3D.new()
						chip.mesh=Art.new().chips()
						chip.material_override=node.material_override
						chip.cast_shadow=node.cast_shadow
						node.add_child(chip)
						l.sites[key].chips.append(chip)
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==it.state:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.armed=false
		it.mask=0
		it.ready=false
		if i==1:it.part.position=Vector3(0.,.73,-.53)
		if i==2:it.part.position=Vector3(0.,.16,.59)
		if i==4:
			it.part.position=Vector3(0.,.69,-.51)
			for u in 2:it.chips[u].position=Vector3(-.74+u*1.48,.55,-.51)
		if i==5:it.part.position=Vector3(0.,.64,-.52)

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
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый" if k==KEY else "Пробирщик")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n<2 or (s.tracing and n==4):return
	var i:=n+2 if s.tracing else 1 if n<=3 else 2
	if not l.sites.has(SITES[i]):return
	var it:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-it.pos
	it.age=fmod(it.age+dt,5.)
	match i:
		1:
			# Ten divisions. The remaining half is clamped again at the same scale.
			var teeth:=clampi(roundi(d.x/.21)+5,0,10)
			# Two detents in the bed catch the blade even on a small touchscreen.
			if absf(d.x)<.20:teeth=5
			elif absf(d.x-.63)<.20:teeth=8
			var grams:=teeth*(2 if n==2 else 1)
			it.part.position.x=(teeth-5)*.18
			it.ready=grams==(10 if n==2 else 8)
			it.title=(("Отсечь " if n==2 else "Оставить ") if it.ready else "Метка ")+str(grams)+" г"
		2:
			var rail:=clampf((it.age-2.5)*1.1,-1.,1.)
			it.part.position=Vector3(0.,.16,-rail*.61)
			var left:=n==4
			it.ready=absf(rail)<.7 and (d.x<-.41 if left else d.x>.41)
			it.title=("К шахтёрам" if left else "В казну") if it.ready else "Левый путь" if left else "Правый путь"
		4:
			if d.length()<.35:it.armed=true
			it.part.position.x=clampf(d.x,-.85,.85)
			for u in 2:
				var x:float=-.74+1.48*u
				if it.armed and absf(d.x-x)<.32 and d.length()<1.2:it.mask|=1<<u
				if it.mask&(1<<u):it.chips[u].position=it.part.position+Vector3((u-.5)*.25,.02,0.)
			it.ready=it.mask==3
			it.title="Снять шлак" if it.ready else "Шлак слева" if it.mask==2 else "Шлак справа" if it.mask==1 else "Веди магнит" if it.armed else "Встань в центр"
		5:
			it.ready=it.age>2. and it.age<3.6
			it.part.position.y=.64+.14*sin(it.age*TAU/5.)
			it.part.rotation.y=it.age*TAU/5.
			if it.ready!=(it.part.mesh==it.blue):it.part.mesh=it.blue if it.ready else it.hot
			it.title="В воду!" if it.ready else "Ещё горячо" if it.age<2. else "Остыла"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var k:=KEY if i<3 else TRACE
	if l.kind!=("market" if k==KEY else "forge"):return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	if i in [0,3] and n==0:advance(l,1)
	elif n==1 and i in [1,2,4,5]:advance(l,[0,2,4,0,2,3][i])
	elif i==3 and n==4:finish_job(l,1)
	elif i==1 and n in [2,3] and it.ready:
		if n==2:advance(l,3)
		else:finish_job(l,0)
	elif i==2 and n in [4,5] and it.ready:
		if n==4:advance(l,5)
		else:finish_job(l,1)
	elif i==4 and n==2 and it.ready:finish_job(l,0)
	elif i==5 and n==3 and it.ready:advance(l,4)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func chips()->Mesh:
		for j in 5:stone(Vector3(j*.046-.1,.069,.04*(j%2)),Vector3(.086,.091,.076),SOOT,STONE,6)
		return finish()

	func moving(i:int)->Mesh:
		match i:
			1:
				box(0.,.27,0.,.065,.54,.43,IVORY,METAL)
				box(0.,.62,0.,.18,.23,.24,BRASS,WOOD)
			2:
				box(0.,.18,0.,.41,.31,.48,BRASS,METAL)
				for x:float in S:
					for z:float in S:jewel(x*.2,.04,z*.19,.08,IRON)
				jewel(0.,.36,0.,.16,WATER_BLUE)
			4:
				for d:float in S:box(d*.14,.18,0.,.09,.35,.14,ROSE,METAL)
				box(0.,.39,0.,.38,.12,.16,ROSE,METAL)
			5,6:
				ashlar(Vector3(0.,.12,0.),Vector3(.35,.089,.17),.035,FIRE if i==5 else WATER_BLUE,GLASS)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2260+i
		match i:
			0,3:
				band(.49,-.46,.04,.4,.63,BEAM,WOOD)
				band(.49,-.46,.67,.43,.065,OAK,WOOD)
				if side<0:
					for d:float in S:ashlar(Vector3(.49+d*.16,.81,-.46),Vector3(.114,.069,.26),.026,IVORY,METAL)
				elif i==3 and side==0:
					stone(Vector3(.46,.88,-.46),Vector3(.29,.21,.21),SOOT,STONE,8)
				elif i==0 and side==1:
					for d:float in S:jewel(.48+d*.21,.91,-.46,.185,BRASS if d<0. else WATER_BLUE)
				else:
					ashlar(Vector3(.49,.85,-.46),Vector3(.27,.086,.15),.032,BRONZE if i==3 else WATER_BLUE,METAL)
					if i==0:jewel(.49,.86,-.18,.09,IVORY)
			1:
				box(0.,.35,-.53,2.,.62,.56,BEAM,WOOD)
				box(0.,.685,-.53,1.89,.111,.23,WATER_BLUE,METAL)
				for j in 11:
					var x:float=(j-5)*.18
					box(x,.68,-.35,.037,.196 if j==5 else .115,.124,BRASS if j==5 else SNOW,METAL)
				for j in [0,3]:band(.21*j,.03,.029,.19,.023,WATER_BLUE if j==0 else BRASS,GLASS)
			2:
				for j in 6:box(0.,.068,.69-j*.286,.52,.069,.09,BEAM,WOOD)
				for d:float in S:
					box(d*.16,.115,0.,.044,.064,1.52,IRON,METAL)
					rod(Vector3(0.,.145,-.12),Vector3(d*.76,.145,-.5),.04,BRASS,METAL)
					band(d*.76,.07,.04,.21,.041,WATER_BLUE if d>0 else BRASS,GLASS)
					box(d*.79,.21,-.59,.48,.39,.42,OAK,WOOD)
				if n==5:jewel(-.79,.51,-.59,.19,WATER_BLUE)
			4:
				box(0.,.28,-.51,2.05,.52,.58,IRON,METAL)
				box(0.,.54,-.51,1.98,.06,.52,IVORY,STONE)
				band(0.,.07,.04,.2,.041,ROSE,GLASS)
				for d:float in S:band(.74*d,.07,.04,.2,.041,WATER_BLUE,GLASS)
			5:
				ring(0.,-.52,.05,.37,.56,.51,IRON,METAL)
				band(0.,-.52,.55,.5,.06,WATER_BLUE,GLASS)
		return finish()
