extends RefCounted

# The lever opens the grille and the chest contains a wedge. Neither
# action frees the trapped soldier. Keep both jobs on the same floor,
# including when the player switches objectives midway through a lift.
const ID:=167
const REGION:=16
const KEY:=668
const TRACE:=669
const SITES:=["shoring167_slab","shoring167_bench","shoring167_winch"]
const AFTER:=[
	"Скамья и доска держат свод. Боец выполз на свет. Из-под алтаря сочится солёная вода.",
	"Ворот держит плиту на тросе. Руата вывела бойца. В проломе шумит солёная вода."
]
const SIGNS:=[
	"Клин под плитой держит щель открытой. Руата может перевести дух.",
	"Клин зафиксировал настил. По нему к алтарю уже несут носилки."
]
const LIFT:=[
	"У станка возьми скамью, а у ворота — трос. Выбирай, чем держать плиту.",
	"Подведи скамью под плиту. До свода три локтя.",
	"Скамья закрыла один локоть. У станка осталась доска в два.",
	"Вставь доску между сиденьем и сводом.",
	"Распорка держит. Вытащи бойца из-под плиты.",
	"Зацепи крюк за кольцо в плите.",
	"Вернись к вороту и натяни трос.",
	"Трос натянут. Запри ворот стопором у станка.",
	"Храповик заперт. Вытащи бойца из-под плиты."
]
const BRACE:=[
	"Бронзовый клин один. Возьми молоток у станка или подними настил воротом.",
	"Забей клин под плиту у рычага.",
	"Опусти ворот. Проверь, держит ли клин вес камня.",
	"Настил поднят. У станка подгони клин к пазу.",
	"Закрепи настил у основания плиты."
]

static func valid(k:int,n:int)->bool:
	return n>=0 and ((k==KEY and n<LIFT.size()) or (k==TRACE and n<BRACE.size()))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and l.level==0 and not l.vault and not l.annex and l.sites.has_all(["secret","chest","exit"])

static func needed(k:int)->String:return "chest" if k==TRACE else "secret"

static func braced(s)->bool:return s.witness.history.get(TRACE)==[REGION,"dungeon",0]

static func hint(s)->String:
	var k:=job(s)
	if not in_room(s.g.locals) or not s.g.locals.done(needed(k)):
		return "На первом ярусе достань бронзовый клин из сундука." if k==TRACE else "На первом ярусе подними решётку рычагом у плиты."
	var n:=stage(s,k)
	if k==TRACE:return BRACE[n]
	if n==7 and braced(s):return "Клин страхует плиту. Можно сразу вытащить бойца или запереть ворот."
	return LIFT[n]

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga):return ""
	var s=l.g.saga
	var k:=job(s)
	if not l.done(needed(k)):return needed(k)
	if not l.sites.has_all(SITES):return ""
	var n:=stage(s,k)
	if k==TRACE:return SITES[[1,0,2,1,0][n]]
	if n==7 and braced(s):return SITES[0]
	return SITES[[1,0,1,0,0,0,2,1,0][n]]

static func positions(l)->Array[Vector2]:
	# The replay layouts move both the lever and the chest. Keep all
	# three footprints clear of traps, exits and the other installations.
	var anchor:=[l.sites.secret.pos,l.data.start,l.sites.chest.pos]
	for a in [anchor[0],l.sites.exit.pos,anchor[2]]:
		for b in [anchor[1],l.sites.exit.pos,anchor[0]]:
			for c in [anchor[2],anchor[1],anchor[0]]:
				if a==b or a==c or b==c:continue
				var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[a,b,c],SITES)
				if points.size()==3:return points
	return []

static func titles(s)->Array:
	if not live(s):return ["Освобождённый проход","Станок у входа","Ворот у сундука"]
	if s.tracing:
		match stage(s,TRACE):
			1:return ["Забить клин","Вернуть молоток","Поднять настил"]
			2:return ["Извлечь клин","Вернуть молоток","Опустить ворот"]
			3:return ["Примерить клин","Подогнать клин","Опустить настил"]
			4:return ["Закрепить настил","Станок","Опустить настил"]
		return ["Осмотреть паз","Взять молоток","Поднять настил"]
	var n:=stage(s)
	var base:="Плита над бойцом"
	if n==1:base="Поставить скамью"
	if n==3:base="Вставить доску"
	if n==5:base="Зацепить крюк"
	if n in [4,8] or (n==7 and braced(s)):base="Вытащить бойца"
	var bench:="Взять скамью"
	if n==1:bench="Вернуть скамью"
	if n==2:bench="Взять доску"
	if n==3:bench="Вернуть доску"
	if n==7:bench="Запереть ворот"
	if n in [4,8]:bench="Стопор"
	var winch:="Взять трос"
	if n==5:winch="Вернуть трос"
	if n==6:winch="Натянуть трос"
	if n==7:winch="Ослабить трос"
	if n in [4,8]:winch="Ворот"
	return [base,bench,winch]

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	var wedge:int=s.witness.history.get(TRACE,[REGION,"dungeon",-1])[2]
	if not live(s) and side<0 and wedge<0:
		for name in SITES:
			if l.sites.has(name):
				if l.target==name:l.stop()
				l.sites[name].node.queue_free()
				l.sites.erase(name)
		return
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=3:return
		for i in 3:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var state:=n+16*t+128*(side+1)+512*(wedge+1)+2048*int(s.tracing)+4096*int(live(s))
	var labels:=titles(s)
	for i in 3:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==state:continue
		item.state=state
		item.title=labels[i]
		item.node.mesh=Art.new().build(i,n,t,side,wedge)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var book:Dictionary=s.witness.history
	if not live(s):
		if book.has(TRACE) and (i!=0 or not book.has(KEY)):l.g.note(SIGNS[book[TRACE][2]],6.)
		elif book.has(KEY):l.g.note(AFTER[book[KEY][2]],6.)
		return
	var k:=job(s)
	if not l.done(needed(k)):
		l.g.note(hint(s),5.)
		return
	var n:=stage(s,k)
	var side:=-1
	if k==TRACE:
		# The wedge can be recovered while its tip still carries no load.
		if i==0:
			if n==1:n=2
			elif n==2:n=1
			elif n==4:side=1
		elif i==1:
			if n in [1,2]:n=0
			elif n==3:n=4
			elif not n:n=1
		elif n==2:side=0
		else:n=0 if n>=3 else 3
	elif i==0:
		if n in [1,3,5]:n+=1
		elif n==4:side=0
		elif n==8 or (n==7 and braced(s)):side=1
	elif n not in [4,8]:
		if i==1:
			if n==7:n=8
			elif n==1:n=0
			elif n==2:n=3
			elif n==3:n=2
			else:n=1
		else:
			if n==5:n=0
			elif n==6:n=7
			elif n==7:n=6
			else:n=5
	if side>=0:
		s.witness.progress.erase(k)
		book[k]=[REGION,"dungeon",side]
		s.signal_event(needed(k),REGION,"chest" if k==TRACE else "")
	elif n:s.witness.progress[k]=n
	else:s.witness.progress.erase(k)
	install(l)
	var msg:String=hint(s) if side<0 else (SIGNS[side] if k==TRACE else AFTER[side])
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Руата")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,t:int,side:int,wedge:int)->Mesh:
		rng.seed=1670+i
		if not i:
			var high:=side>=0 or n in [4,7,8]
			var h:=1.42 if high else (.83 if n in [2,3] or t==2 or wedge==0 else .53)
			for d:float in S:
				box(.58*d,.16,-.26,.39,.32,.61,STONE_GREY,STONE)
				rod(Vector3(.56*d,.04,-.35),Vector3(.56*d,h,-.35),.16,STONE_GREY,STONE,6)
			box(0.,h,0.,1.62,.28,1.26,STONE_GREY,STONE)
			for j in 4:
				box((j-1.5)*.32,h+.15,0.,.08,.035,.84,BRASS,METAL)
			rod(U*(h+.14),U*(h+.32),.1,BRONZE,METAL,6)
			if side==0 or n in [2,3,4]:
				for d:float in S:box(.31*d,.18,.4,.12,.36,.32,OAK,WOOD)
				box(0.,.39,.4,.92,.09,.39,OAK,WOOD)
				if high:box(.31,.86,.4,.16,.89,.27,OAK,WOOD)
			if side==1 or n in [6,7,8]:
				for d:float in S:
					rod(Vector3(.68*d,h,.39),U*(h+.83),.043,BRASS,CLOTH,6)
				rod(U*(h+.8),U*(h+1.),.079,IRON,METAL,6)
			if wedge==0 or t==2:rod(Vector3(-.58,h-.3,-.17),Vector3(-.58,h-.3,.51),.044,BRASS,METAL,5,.172)
			if wedge==1:
				for j in 4:box(0.,.072,.67+j*.16,1.19,.105,.14,OAK,WOOD)
			if side>=0:
				for j in 3:box(.1*j,.036,.1+j*.28,.34,.035,.33,WATER_BLUE,WATER)
		elif i==1:
			for d:float in S:
				box(.49*d,.43,0.,.15,.84,.74,OAK,WOOD)
			box(0.,.87,0.,1.35,.15,.85,OAK,WOOD)
			if side!=0 and n not in [1,2,3,4]:
				for d:float in S:box(.33*d,1.12,0.,.1,.35,.3,OAK,WOOD)
				box(0.,1.3,0.,.94,.09,.38,OAK,WOOD)
			if side!=0 and n not in [3,4]:box(-.56,1.36,0.,.17,.9,.24,OAK,WOOD)
			if t not in [1,2]:
				box(.46,1.07,.31,.27,.19,.18,IRON,METAL)
				box(.14,1.03,.31,.58,.08,.08,OAK,WOOD)
		else:
			band(0.,0.,.11,.67,.22,STONE_GREY,STONE,10)
			for d:float in S:box(.43*d,.68,0.,.12,1.03,.27,OAK,WOOD)
			rod(-X*.57+U,X*.68+U,.145,BRONZE,METAL,8)
			for j in (7 if n>=7 or side==1 else 4):
				var p:=U+X*(j-3)*.092
				rod(p,p+X*.084,.251,IVORY,CLOTH,8)
			rod(X*.62+U,X*.62+U*1.43,.05,BRASS,METAL)
			rod(X*.62+U*1.43,X*.82+U*1.43,.073,OAK,WOOD)
			if t>=3 or wedge==1:box(0.,.49,.32,1.12,.1,.25,OAK,WOOD)
		return finish()
