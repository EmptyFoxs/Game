extends RefCounted

const ID:=98
const REGION:=17
const KEY:=393
const SITES:=["courier98_linen","courier98_leather"]
const NAMES:=["Мягкий лён у навеса","Кожаная обвязка у дороги"]
const LABELS:=["Перевязь фамилиара","Карман для донесений"]
const CLUES:=[
	"Лён не режет лапку. Под навесом можно перевязать её, прежде чем посылать гонца.",
	"Кожаный клапан держит письмо даже в полёте. Край надо прошить, иначе за него зацепится лента."
]
const REPORT:=[
	"Дракончик вернулся с мягкой перевязью. Оркус оставил запас льна возле навеса.",
	"Донесения дошли сухими. На стойке у дороги висит образец потайного кармана."
]

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt

static func mask(s)->int:
	return s.witness.progress.get(KEY,0)&3

# Values 0..3 are the original observations. Old saves with two credits
# can still settle their promise in the journal.
const PERCH:="courier98_perch"
const LINEN:=7
const POCKET:=11
const SETTLE:=15
const FLIGHT:=19
const WRAPPED:=23
const SEWN:=27
const ALL:=[SITES[0],SITES[1],PERCH]

static func state(s)->int:
	return s.witness.progress.get(KEY,0)

static func result(s)->int:
	return [WRAPPED,SEWN].find(state(s))

static func hint(s)->String:
	match state(s):
		0:return "Осмотри лён и кожу у двух стоек в городе. Оркус держит дракончика на насесте."
		1:return "Лён мягкий. Проверь ещё кожаный клапан."
		2:return "Клапан удержит письмо. Проверь ещё лён."
		3:return "Возьми лён на перевязь или клапан для почты. На насесте ждёт дракончик."
		LINEN,POCKET:return "Подойди к насесту с тканью. До примерки можно сменить материал на другой стойке."
		SETTLE:return "Остановись рядом с насестом. Когда дракончик успокоится, он даст перевязать лапку."
		FLIGHT:return "Клапан зацепился за ленту. Дракончик у кожевника. Догони его там и подшей край."
	return "Дракончик готов. Подтверди помощь Оркусу в книге."

static func install(l):
	if l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var picked:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var working:bool=tracing(s) and not s.ready()
	var work:=state(s)
	var taken:Array[Vector2]=[]
	for i in ALL.size():
		var key:String=ALL[i]
		var phase:=-1
		var title:=""
		if picked==i or (tracing(s) and result(s)==i):
			phase=2
			title=LABELS[i]
		elif working:
			if i==2:
				if work==FLIGHT:
					phase=5
					title="Пустой насест"
				else:
					phase=3
					title="Насест дракончика" if work not in [LINEN,POCKET] else ("Успокоить" if work==LINEN else "Пробный полёт")
			else:
				phase=int(bool(mask(s)&(1<<i)))
				title=NAMES[i] if mask(s)!=3 else ["Взять лён","Взять клапан"][i]
				if work==FLIGHT and i:
					phase=4
					title="Подшить карман"
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			at=old.pos
			if old.state==phase:
				old.title=title
				taken.append(at)
				continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if phase<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,[1,3,0][i],taken,ALL)
		taken.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Art.new().sewing(i,phase)
		node.position=Vector3(at.x,0.,at.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":title,"pos":at,"node":node,"state":phase,"quiet":0.,"last":l._pos()}

static func route(l)->String:
	var s=l.g.saga
	if state(s) in [LINEN,POCKET,SETTLE]:return PERCH
	if state(s)==FLIGHT:return SITES[1]
	return SITES[1] if mask(s)==1 else SITES[0]

static func remember(l,n:int):
	var s=l.g.saga
	s.witness.progress[KEY]=n
	var choice:=result(s)
	if choice>=0:s.signal_event("gather",REGION,SITES[choice])
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func tick(l,dt:float):
	var s=l.g.saga
	if not tracing(s) or state(s)!=SETTLE or not l.sites.has(PERCH):return
	var site:Dictionary=l.sites[PERCH]
	var pos:Vector2=l._pos()
	if l.g.page!="" or l.g.hp<=0 or not l.near(PERCH) or l.target!="" or pos.distance_to(site.last)>.007:
		site.quiet=0.
		site.last=pos
		return
	site.quiet+=dt
	site.title="Тише…"
	if site.quiet>=.9:
		l.g.trail.speech.say(l.g.trail,"Уже не боится. Лапка больше не натёрта.","Оркус")
		remember(l,WRAPPED)

static func use(l,key:String)->bool:
	var i:=ALL.find(key)
	if i<0 or not l.sites.has(key):return false
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near(key):return true
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(REPORT[i],6.)
		return true
	if not tracing(s) or s.ready():return true
	var work:=state(s)
	if work==FLIGHT:
		if i==1:
			l.g.trail.speech.say(l.g.trail,"Край прошит. Теперь ленту не затянет под клапан.","Оркус")
			remember(l,SEWN)
		else:l.g.note(hint(s),6.)
	elif i==2:
		if work in [LINEN,POCKET]:remember(l,SETTLE if work==LINEN else FLIGHT)
		else:l.g.note(hint(s),6.)
	elif mask(s)==3:
		remember(l,POCKET if i else LINEN)
	elif not mask(s)&(1<<i):
		var first:=mask(s)==0
		s.witness.progress[KEY]=mask(s)|(1<<i)
		if first:s.signal_event("gather",REGION,key)
		l.g.trail.speech.say(l.g.trail,CLUES[i],"Оркус")
		l.g.note(hint(s),6.)
		install(l)
		l.g.save_game()
	else:l.g.note(hint(s),6.)
	return true

static func finish(s):
	s.witness.history[KEY]=[REGION,"city",s.decision]
	s.witness.progress.erase(KEY)

class Art extends "res://craft24/geometry.gd":
	func sewing(side:int,stage:int)->Mesh:
		rng.seed=985+side
		for x:float in [-.5,.5]:
			rod(Vector3(x,.03,-.08),Vector3(x,.69,-.02),.079,OAK,WOOD,10)
		ashlar(Vector3(0.,.66,0.),Vector3(1.28,.18,.69),.057,BEAM,WOOD)
		if side==2:
			for a:float in [-.4,.4]:
				rod(Vector3(a,.75,0),Vector3(a,1.,0),.045,BRASS,METAL,8)
			rod(Vector3(-.54,.95,0),Vector3(.54,.95,0),.063,BEAM,WOOD,8)
			if stage==5:return finish()
		if stage in [3,4]:
			# Small perched familiar, with folded wings at the sewing bench.
			rod(Vector3(-.34,.86,0),Vector3(.23,1.09,0),.18,Color("418b81"),CLOTH,10,.125)
			jewel(.26,1.17,0.,.18,Color("58b5a0"),CLOTH)
			for side_z:float in [-1.,1.]:
				jewel(.35,1.22,side_z*.097,.043,BRASS,LIGHT)
				rod(Vector3(.17,1.24,.06*side_z),Vector3(.04,1.41,.12*side_z),.048,IVORY,WOOD,6,.01)
				var wing:=Vector3(-.39,1.54 if stage==3 else 1.15,side_z*.45)
				for j in 4:
					rod(Vector3(-.06,1.,.1*side_z),wing+Vector3(-.086*j,-.09*j,0),.062,[Color("456e9d"),Color("7c69a3"),Color("ac5964"),BRASS][j],CLOTH,6,.021)
			rod(Vector3(-.29,.92,0),Vector3(-.68,.75,.32),.082,PINE,CLOTH,8,.012)
			if stage==4:box(.09,.88,.18,.28,.18,.16,OAK,CLOTH)
			return finish()
		var color:=IVORY if side==0 else Color("976952")
		box(-.16,.779,.066,.56,.071,.42,color,CLOTH)
		for j in 5:
			rod(Vector3(-.42+.11*j,.816,-.135),Vector3(-.38+.11*j,.817,-.051),.014,BEAM,CLOTH,6)
		if stage==2:
			var roll:=Vector3(.30,.848,.154)
			if side==0:
				rod(roll-Vector3.RIGHT*.19,roll+Vector3.RIGHT*.19,.091,IVORY,CLOTH,12)
				jewel(roll.x,roll.y+.07,roll.z,.065,Color("91b78e"),CLOTH)
			else:
				ashlar(roll,Vector3(.34,.13,.23),.035,color,CLOTH)
				jewel(roll.x,.936,roll.z,.067,BRASS,METAL)
		return finish()
