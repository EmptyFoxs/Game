extends RefCounted

const ID:=180
const REGION:=22
const KEY:=720
const TRACE:=721
const SITES:=["frame180_reel","frame180_fork","frame180_arch","frame180_rail","frame180_seal","frame180_tag"]
const BENCHES:=[Vector2(-2.74,1.84),Vector2(2.73,.51),Vector2(-2.36,-1.79)]
const AFTER:=[
	"Десятая рама замкнула сеть Ауле. Эрик ведёт семьи прямо к Белому дозору.",
	"Эрик слышит ответ Белого дозора. Рама держит отдельный ход для разведчиков."
]
const SIGNS:=[
	"Список семей закреплён на бирке. Две петли удержат мерную нить.",
	"К бирке приклёпан медный голосок. Он дольше держит ноту камертона."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=8) or (k==TRACE and n>=0 and n<=6)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and (s.tracing or not s.oath) and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="forge":return KEY
	if l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has("chest"):return TRACE
	return -1

# A short copper wire physically crosses the two floor guides, in order.
# The second solution tunes a portable fork to the marks on Mira's chart.
const PINS:=[Vector2(-2.74,.75),Vector2(-2.36,-.55)]
static func tag(s)->int:return s.witness.history.get(TRACE,[22,"dungeon",-1])[2]
static func pitch(s)->int:return 2+maxi(0,s.answers[179]) if s.answers.size()>179 else 2
static func hint(s)->String:
	var n:=stage(s,job(s))
	if s.tracing:
		var l=s.g.locals
		if room(l)!=TRACE or not l.done("chest"):return "Открой сундук на первом ярусе Медных выработок."
		return ["Вдень шнур в левое ушко или забери язычок у пресса.",
			"У бирки пропусти шнур за списком Миры.",
			"На рельсе верни шнур через второе ушко.",
			"Стяни петли у бирки и повесь список семей.",
			"У бирки примерь язычок к отверстиям.",
			"Подожди, пока пресс опустится, и зажми язычок.",
			"Сними готовый опознаватель и повесь на бирку."][n]
	if n==0:return "В кузнице слева возьми медную нить, справа — камертон."
	if n==1:return "С катушки веди нить по медным меткам к раме. Начни с ближней."
	if n==2:return "Через дальнюю метку протяни нить к раме у горна."
	if n==3:return "Проверь оба штыря и закрепи нить на раме."
	if n==4:return "Петля соскочила. Вернись к катушке и пройди ближе к штырям."
	if n==8:return "Отклик пойман! Подтверди переход у рамы."
	if n-4==pitch(s):return "Зубцы совпали с рисками на плане. Проверь звук у рамы."
	return "Рисок на плане — %d. У камертона выбери столько же зубцов. Сейчас %d."%[pitch(s),n-4]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "dungeon" if s.tracing else "forge"
	if room(l)!=job(s):return "exit"
	var n:=stage(s,job(s))
	if s.tracing:
		if not l.done("chest"):return "chest"
		return SITES[[3,5,3,5,5,4,5][n]]
	if n>=5:return SITES[2 if n==8 or n-4==pitch(s) else 1]
	return SITES[0 if n in [0,4] else 2]

static func labels(k:int,n:int,side:int)->Array:
	if k==TRACE:
		if side>=0:return ["Рельс","Пресс","Список семей" if side==0 else "Опознаватель"]
		return [["Вдеть шнур","Шнур натянут","Второе ушко","Петли готовы","Вдеть шнур","Рельс","Рельс"][n],
			["Взять язычок","Взять язычок","Пресс","Пресс","Язычок снят","Ждать пресса","Знак готов"][n],
			["Бирка","Обернуть список","Список Миры","Стянуть петли","Вставить язычок","Бирка","Закрепить знак"][n]]
	if side>=0:return ["Катушка","Камертон","Створ семей" if not side else "Створ дозора"]
	return ["Начать заново" if n in [1,2,3] else "Взять нить",
		"Зубцов · "+str(n-4) if n in [5,6,7] else "Камертон",
		"Закрепить нить" if n==3 else ("Открыть створ" if n==8 else ("Проверить звук" if n>=5 else "Рама Эрика"))]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	var keys:=SITES.slice(0,3) if k==KEY else SITES.slice(3)
	var points:Array=BENCHES
	if k==TRACE and not l.sites.has_all(keys):
		if side<0 and (s.current()!=ID or not s.active):return
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.exit.pos],SITES)
		if points.size()!=3:return
	var names:=labels(k,n,side)
	for j in 3:
		var key:String=keys[j]
		var i:=j if k==KEY else j+3
		# Leave the finished arch in the smithy without blocking the next
		# chapter's benches. The rail tools in the mine remain accessible.
		if (side>=0 and i<2) or (side<0 and (s.current()!=ID or not s.active or (s.oath and k==KEY))):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=points[j]
			var obj:=MeshInstance3D.new()
			obj.name=key
			obj.position=Vector3(p.x,0.,p.y)
			obj.material_override=l.streets._material._material if k==KEY else l.hollows._material
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(obj)
			l.sites[key]={"node":obj,"pos":p,"key":key,"state":-1}
			if i==4:
				var ram:=MeshInstance3D.new()
				obj.add_child(ram)
				ram.mesh=Art.new().hammer()
				ram.material_override=obj.material_override
				ram.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].ram=ram
		var item:Dictionary=l.sites[key]
		var mark:=n+(side+1)*10
		if item.state==mark:continue
		item.state=mark
		item.title=names[j]
		item.node.mesh=Art.new().build(i,n,side)
		if i==4:
			item.phase=0.
			item.down=false
			item.ram.position.y=1.45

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
	if k==KEY:s.signal_event("room",REGION,"forge")
	else:s.signal_event("chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Эрик")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	var k:=room(l)
	if k<0 or l.g.page!="":return
	var s=l.g.saga
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if k==TRACE:
		if n!=5 or not l.sites.has(SITES[4]):return
		var press:Dictionary=l.sites[SITES[4]]
		press.phase=fmod(press.phase+dt,3.)
		press.ram.position.y=1.18+.27*cos(press.phase*TAU/3.)
		press.down=press.ram.position.y<1.04
		press.title="Клепать!" if press.down else "Ждать пресса"
	elif n in [1,2]:
		var p:Vector2=l._pos()
		if p.distance_to(PINS[n-1])<(.96 if tag(s)==0 else .68):
			advance(l,n+1)
		elif tag(s)!=0 and (absf(p.x+2.55)>2.3 or p.y< -1.64):
			advance(l,4)

static func use(l,key:String):
	var i:=SITES.find(key)
	var k:=room(l)
	if i<0 or k<0 or (i>=3)!=(k==TRACE) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	if k==TRACE:
		if not l.done("chest"):l.g.note(hint(s),6.)
		elif i==3 and n==2:advance(l,3)
		elif i==3 and n in [0,4]:advance(l,1)
		elif i==4 and n in [0,1]:advance(l,4)
		elif i==4 and n==5 and l.sites[key].down:advance(l,6)
		elif i==5 and n in [1,4]:advance(l,n+1)
		elif i==5 and n in [3,6]:finish_job(l,int(n==6))
		else:l.g.note(hint(s),6.)
	elif i==0:advance(l,1)
	elif i==1:
		if n in [5,6]:advance(l,n+1)
		else:advance(l,5)
	elif n==3:finish_job(l,0)
	elif n==8:finish_job(l,1)
	elif n>=5 and n-4==pitch(s):
		if tag(s)==1:finish_job(l,1)
		else:advance(l,8)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func hammer()->Mesh:
		rod(U*.53,Vector3.ZERO,.11,IRON,METAL,8)
		box(0.,0.,0.,.58,.15,.42,BRONZE,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1800+i
		if i==2:
			for d:float in S:
				box(.78*d,1.,0.,.15,2.,.16,BRONZE,METAL)
				box(.78*d,.09,0.,.43,.18,.64,IRON,METAL)
				rod(X*.78*d+U*1.98,X*d*.36+U*2.38,.105,BRASS,METAL,8)
			box(0.,2.38,0.,.81,.16,.21,BRONZE,METAL)
			for j in 9:
				var a:=PI*(j+.5)/9.
				jewel(.73*cos(a),1.68+.55*sin(a),.1,.076,BRASS)
			if side>=0:
				var c:=WATER_BLUE if side else BRASS
				for j in 9:
					var row:=j*.2+.1
					rod(U*row-X*.68,U*row+X*.68,.029,c,GLASS,6)
				flag(.77,2.78,0.,.59,.38,c)
			elif n in [5,6,7,8]:
				for j in (3 if n==8 else n-4):
					box(.43+j*.13,1.46,.11,.064,.42,.06,WATER_BLUE,GLASS)
			return finish()
		for d:float in S:box(d*.37,.4,0.,.14,.8,.52,BEAM,WOOD)
		box(0.,.76,0.,1.17,.14,.73,OAK,WOOD)
		match i:
			0:
				band(0.,0.,.83,.32,.11,IRON,METAL)
				band(0.,0.,.94,.25,.36,BRASS,METAL)
				band(0.,0.,1.3,.32,.11,IRON,METAL)
				var start:=U*1.02
				for j in 2:
					var d:Vector2=PINS[j]-BENCHES[0]
					var p:=Vector3(d.x,0.,d.y)
					var tied:=n in [2,3] and n>j+1
					var col:=BRASS if not tied else WATER_BLUE
					band(d.x,d.y,.02,.28,.04,col,METAL)
					rod(p,p+U*.27,.073,col,METAL,6)
					if tied:rod(start,p+U*.26,.032,BRASS,METAL,5)
					start=p+U*.26
			1:
				for d:float in S:rod(X*.18*d+U*1.2,X*.18*d+U*1.93,.07,BRASS,METAL,6)
				box(0.,1.18,0.,.51,.12,.16,IRON,METAL)
				rod(U*.8,U*1.2,.08,IRON,METAL,6)
				if n in [5,6,7]:
					for j in n-4:box((j-1)*.19,.87,.24,.12,.09,.13,WATER_BLUE,GLASS)
			3:
				for d:float in S:rod(X*d*.33+U*.88-Z*.38,X*d*.33+U*.88+Z*.38,.085,IRON,METAL)
				for j in 2:
					var x:float=(j-.5)*.67
					band(x,0.,.93,.17,.08,BRASS,METAL)
					if side==0 or n in [1,2,3] and n>=1+j*2:rod(X*x+U*1.03,X*x+U*.48+Z*.54,.043,ROSE,CLOTH)
			4:
				for d:float in S:box(d*.42,1.3,0.,.13,1.12,.17,IRON,METAL)
				box(0.,1.89,0.,1.01,.15,.38,BRASS,METAL)
			5:
				box(0.,1.22,0.,.84,.71,.08,BRONZE,METAL)
				if side==0 or n in [2,3]:
					box(0.,1.16,.065,.6,.48,.04,IVORY,CLOTH)
					for j in 4:box(0.,1.01+.085*j,.1,.41,.029,.024,SOOT,CLOTH)
				if side==1 or n in [5,6]:box(0.,1.16,.11,.19,.64,.08,BRASS,METAL)
				for d:float in S:jewel(.24*d,1.46,.073,.055,SOOT)
		return finish()
