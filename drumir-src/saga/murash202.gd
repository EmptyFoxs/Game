extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=202
const REGION:=7
const KEY:=808
const TRACE:=809
const SITES:=["murash202_snow","murash202_coal","murash202_wagon","murash202_broth","murash202_glass","murash202_cup"]
const TABLES:=[Vector2(-2.1,3.5),Vector2(2.1,3.5),Vector2(0.,1.1)]
const AFTER:=[
	"На стекле проступила карта. Кормчий ушёл к обозу.",
	"Мураш нашёл перчатку. За обозом следы когтей."
]
const SIGNS:=[
	"Чашка согрела руки. Одного камня хватит.",
	"След перенесён на карту. Начни обход у колеса."
]
const TRACKS:=[Vector2(-1.35,0.),Vector2(0.,1.34),Vector2(1.35,0.)]

# 1..5 encode zero to four units of heat. 6..9 track the patrol.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=9) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"Налей отвар или сними отпечаток со стекла.",
		"Сними ковш с огня на второй риске.",
		"Отнеси отвар в чашку Мураша у стола.",
		"Встань на золотую метку у стекла и наклони его.",
		"Теперь наклони стекло с другой стороны.",
		"След совпал. Приложи стекло к карте у чашки."
	][stage(s,TRACE)]
	return [
		"Найди Мураша в сугробе на площади.",
		"Грелке нужно 3 деления. Очаг даёт 2. Или иди к обозу.",
		"Тепло 1 из 3. Подогрей у очага ещё на два.",
		"Тепло 2 из 3. Добавь два, потом остуди в снегу.",
		"Грелка готова. Укутай Мураша у сугроба.",
		"Слишком горячо. Остуди грелку в сугробе.",
		"Обойди обоз. Начни со следа у левого колеса.",
		"След идёт к дышлу. Пройди по отпечатку перед ним.",
		"Проверь снег у правого колеса.",
		"Вернись к Мурашу в дозор. Подними перчатку у обоза."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "inn"
		return SITES[[3,3,5,4,4,5][stage(s,TRACE)]] if l.kind=="inn" else "exit"
	if l.kind!="city":return "exit"
	return SITES[[0,1,1,1,0,0,2,2,2,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:
			if n>=6:return "Следы Мураша"
			if side>=0:return "Карта на стекле" if side==0 else "Пустой сугроб"
			if n==5:return "Остудить  −1"
			return "Укутать Мураша" if n==4 else "Мураш"
		1:return "Камни  +2" if side<0 else "Жаровня"
		2:
			if side>=0:return "Следы когтей" if side==1 else "Обоз"
			return "Поднять перчатку" if n==9 else ("Дозор" if n>=6 else "Идти в дозор")
		3:return "Налить отвар" if side<0 else "Котелок"
		4:return "Повернуть стекло" if n in [3,4] else "Отпечаток"
		_:return "Чашка Мураша" if side>=0 else ("Перенести след" if n==5 else "Подать чашку")

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[1,3,5][i]) if i<3 else TABLES[i-3]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,2]:
				var npc:=Figure.new()
				node.add_child(npc)
				npc.make("Мураш")
				npc.position=Vector3(-.54,0.,.47)
				npc.rotation.y=.52
				l.sites[key].scout=npc
			if i==3:
				var fill:=MeshInstance3D.new()
				fill.mesh=Art.new().soup()
				fill.material_override=node.material_override
				fill.cast_shadow=node.cast_shadow
				node.add_child(fill)
				l.sites[key].fill_bar=fill
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.age=0.
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i in [0,2]:item.scout.visible=(i==2)==(n>=6 or side==1)
		if i==3:
			item.fill_bar.visible=n==1
			item.portion=0

static func change(l,n:int):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,"Мураш")
	else:s.signal_event("room",REGION,"inn")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Мураш")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if l.kind=="city" and not s.tracing and stage(s) in [6,7,8] and l.sites.has(SITES[2]):
		var step:=stage(s)-6
		var at:Vector2=l._pos()-l.sites[SITES[2]].pos
		if at.distance_to(TRACKS[step])<.48:
			l.g.sound.play("reply")
			change(l,stage(s)+1)
	if l.kind=="inn" and s.tracing and stage(s,TRACE)==1 and l.sites.has(SITES[3]):
		var pan:Dictionary=l.sites[SITES[3]]
		pan.age=fmod(pan.age+dt,4.8)
		pan.portion=int(pan.age/1.2)
		pan.fill_bar.scale.y=maxf(.01,.18*pan.portion)
		pan.fill_bar.position.y=.89+.5*pan.fill_bar.scale.y
		pan.title="Снять ковш  ·  %d/3"%pan.portion

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<3 else "inn") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	match i:
		0:
			if n==4:finish_job(l,0)
			elif n==5:change(l,4)
			elif n==0:change(l,2 if result(s,TRACE)==0 else 1)
			elif n>=6:l.g.note("Мураш в дозоре. Подойди к обозу.",5.)
			else:l.g.note(hint(s),6.)
		1:
			if n in [1,2,3]:change(l,n+2)
			else:l.g.note(hint(s),6.)
		2:
			if n==9:finish_job(l,1)
			elif n>=1 and n<6:change(l,7 if result(s,TRACE)==1 else 6)
			else:l.g.note(hint(s),6.)
		3:
			if n==1:
				if l.sites[key].portion==2:change(l,2)
				else:l.g.note("Ковш нужен до второй риски.",4.)
			elif n!=2:change(l,1)
		4:
			if n in [3,4]:
				var delta:Vector2=l._pos()-TABLES[1]
				if delta.distance_to(Vector2(0.,-.94 if n==3 else .94))<.55:change(l,n+1)
				else:l.g.note(hint(s),5.)
			elif n==5:l.g.note(hint(s),5.)
			else:change(l,3)
		5:
			if n in [2,5]:finish_job(l,int(n==5))
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func soup()->Mesh:
		band(0.,0.,0.,.21,1.,BRASS,METAL)
		return finish()

	func print_at(p:Vector3,col:Color):
		stone(p,Vector3(.13,.038,.2),col,CLOTH,8)
		stone(p+Z*.28,Vector3(.1,.038,.085),col,CLOTH,8)

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2020+i
		match i:
			0:
				stone(U*.11,Vector3(.97,.45,.68),SNOW,CLOTH,14)
				if side==0:
					box(.36,.92,.15,.94,.83,.07,WATER_BLUE,CLOTH)
					for j in 4:box(.09+.17*j,.78+.1*(j%2),.2,.18,.062,.04,IVORY,CLOTH)
			1:
				band(0.,0.,0.,.52,.71,IRON,METAL)
				for j in 4:
					var lit:=n in [1,2,3,4,5] and j<n-1
					box(.23*j-.35,.74,-.06,.2,.14,.43,ROSE if lit else SOOT,WOOD)
				for j in 3:box(.23*j-.35,.62,.49,.12,.1,.065,BRASS,METAL)
			2:
				box(0.,.63,0.,1.76,.51,.93,BEAM,WOOD)
				for d:float in S:
					stone(X*d*.86+U*.41,Vector3(.095,.44,.43),OAK,WOOD,14)
					rod(X*d*.31+U*.5,Z*1.03+X*d*.32+U*.32,.063,BEAM,WOOD)
				for j in 3:
					var p:Vector2=TRACKS[j]
					if n>=6 or side==1:print_at(Vector3(p.x,.063,p.y),BRASS if n==6+j else SNOW)
				if side==1:
					for j in 3:box(.17*j,.62,.48,.061,.4,.035,SOOT,WOOD)
				elif n==9:
					box(.26,.98,0.,.38,.13,.44,ROSE,CLOTH)
					for j in 4:box(.12+.091*j,.98,.29,.067,.1,.19,ROSE,CLOTH)
			3:
				band(0.,0.,0.,.47,.89,IRON,METAL)
				band(0.,0.,.89,.44,.028,BRONZE,METAL)
				for j in 3:box(.23,1.07+.18*j,0.,.22,.035,.06,BRASS,METAL)
			4:
				box(0.,.46,0.,.32,.93,.32,OAK,WOOD)
				box(0.,.95,0.,1.15,.077,1.03,WATER_BLUE,CLOTH)
				if n in [3,4]:band(0.,-.94 if n==3 else .94,.07,.4,.05,BRASS,METAL)
				if n==4:print_at(Vector3(0.,1.,-.23),ROSE)
				elif n==5 or side==1:print_at(Vector3(0.,1.,-.23),BRASS)
				else:stone(U,Vector3(.18,.037,.22),SNOW,CLOTH,9)
			5:
				box(0.,.45,0.,1.66,.87,.98,BEAM,WOOD)
				box(.31,.91,0.,.74,.04,.8,IVORY,CLOTH)
				if side==1:print_at(Vector3(.31,.98,-.16),SOOT)
				band(-.43,0.,.9,.22,.28,BRONZE,METAL)
				if side==0:band(-.43,0.,1.18,.18,.033,BRASS,METAL)
		return finish()
