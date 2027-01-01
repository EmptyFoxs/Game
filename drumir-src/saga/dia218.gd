extends RefCounted

const ID:=218
const REGION:=8
const KEY:=872
const TRACE:=873
const SITES:=["dia218_pick","dia218_cart","dia218_bench","dia218_purse","dia218_lamp","dia218_owner"]
const PLACES:=[Vector2(-2.72,.06),Vector2(2.72,.06),Vector2(-2.14,3.18),Vector2(0.,.91),Vector2(-2.03,3.22),Vector2(2.08,3.19)]
const AFTER:=[
	"Кирка на тележке. Диа оставила катки у прилавка для тех, кому ноша не по силам.",
	"Обух и рукоять стянуты разными ремнями. Диа положила в тележку запасной клин."
]
const SIGNS:=[
	"Продавец узнал свой шов. На вырученную медь он купил хлеб для постояльцев.",
	"Мимин разжал пальцы. Под лавкой осталась целая связка краденых билетов."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Поищи кошелёк на лавке в трактире.",
		"Рассмотри шов у окна слева или оставь кошель на лавке как приманку.",
		"В подкладке медная нить. Верни кошель продавцу справа.",
		"Отойди от лавки на три шага. Вернись и перехвати руку Мимина."
	][stage(s,TRACE)]
	return [
		"В лавке Диа осмотри медную кирку слева.",
		"Возьми канат у кирки или выбей клин на верстаке у двери.",
		"Иди от кирки вправо вдоль настила. Не уходи в сторону, иначе канат ослабнет.",
		"Неси медный обух к правой тележке. Рукоять останется в тисках.",
		"Вернись к верстаку. Вынь рукоять из тисков.",
		"Уложи рукоять рядом с обухом на тележке.",
		"Половина пути позади. Дотяни кирку по настилу и закрепи у борта."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var room:="inn" if s.tracing else "market"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	return SITES[[3,4,5,3][stage(s,TRACE)] if s.tracing else [0,0,1,1,2,1,1][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Катки" if side==0 else "Пустой настил","Кирка Диа" if side==0 else "Обух и рукоять","Тиски","Лавка" if side==0 else "Тайник Мимина","Окно","Хлеб для гостей" if side==0 else "Продавец"][i]
	match i:
		0:return ["Осмотреть кирку","Взять канат","Катки","Настил","Настил","Настил","Катки"][n]
		1:return ["Тележка","Тележка","Тяни до борта","Уложить обух","Обух","Закрепить рукоять","Тяни до борта"][n]
		2:return ["Тиски","Выбить клин","Тиски","Рукоять","Вынуть рукоять","Тиски","Тиски"][n]
		3:return ["Поднять кошель","Оставить приманку","Лавка","Отойди от лавки"][n]
		4:return "Изучить шов" if n==1 else "Окно"
		_:return "Вернуть кошель" if n==2 else "Продавец"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["market","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="market" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or k!=job(s)):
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
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:l.sites[key].person=l.g.castbook.spawn(node,"Диа",Vector2(-.55,-1.08))
			if i==5:
				var seller:Node3D=l.streets._actor("merchant",p+Vector2(.17,-.63),-.51)
				seller.reparent(node)
			if i in [0,3]:
				var part:=MeshInstance3D.new()
				var tool:=StandardMaterial3D.new()
				tool.vertex_color_use_as_albedo=true
				part.material_override=tool
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.aligned=false
		if i in [0,3]:
			item.part.visible=side<0 and n in ([2,3,5,6] if i==0 else [1,2])
			item.part.position=Vector3(2.6,0.,0.) if i==0 and n==6 else Vector3.ZERO
			if item.part.visible or (i==3 and n==3):item.part.mesh=Art.new().part(i,n)

static func tick_local(l,_dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[3 if s.tracing else 0]
	if not l.sites.has(key):return
	var item:Dictionary=l.sites[key]
	var delta:Vector2=l._pos()-item.pos
	var n:=stage(s,job(s))
	if s.tracing and n==3:
		if delta.length()>2.61:
			item.aligned=true
			item.part.visible=true
			item.title="Перехватить руку"
		return
	if not item.part.visible:return
	if not s.tracing and n in [2,6]:
		# The rope goes slack off the track. Return to the load to resume.
		var cart:Dictionary=l.sites[SITES[1]]
		var span:float=cart.pos.x-item.pos.x
		var travel:float=item.part.position.x
		var taut:=absf(delta.y)<.86 and absf(delta.x-travel)<1.55
		if taut:
			travel=clampf(delta.x-.79,travel,span-.83)
			item.part.position.x=travel
			if n==2 and travel>=2.6:
				advance(l,6)
				return
		item.aligned=travel>=span-1.39
		cart.title="Закрепить кирку" if item.aligned else "Тяни до борта" if taut else "Вернись к кирке"
	else:
		item.part.position=Vector3(delta.x+.58,1.,delta.y+.09)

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
	l.g.trail.speech.say(l.g.trail,line,"Диа")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("market" if i<3 else "inn"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	if i==0 and n in [0,1]:advance(l,n+1)
	elif i==1 and n==6 and l.sites[SITES[0]].aligned:finish_job(l,0)
	elif i==2 and n==1:advance(l,3)
	elif i==1 and n==3:advance(l,4)
	elif i==2 and n==4:advance(l,5)
	elif i==1 and n==5:finish_job(l,1)
	elif i==3 and n==0:advance(l,1)
	elif i==3 and n==1:advance(l,3)
	elif i==3 and n==3 and l.sites[key].aligned:finish_job(l,1)
	elif i==4 and n==1:advance(l,2)
	elif i==5 and n==2:finish_job(l,0)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	const COPPER_TONE:=Color("e4834d")

	func pick(h:float,head:bool,shaft:bool):
		if head:
			for d:float in S:
				stem([U*h,U*h+Z*.33*d,U*h+Z*.58*d-X*.17],[.17,.103,.019],COPPER_TONE,METAL,8)
			box(0.,h,0.,.28,.32,.27,BRASS,METAL)
		if shaft:
			rod(U*h-X*.91,U*h+X*.16,.071,OAK,WOOD)
			rod(U*h-X*.88,U*h-X*.52,.084,BEAM,WOOD)

	func purse(h:float):
		stone(U*h,Vector3(.25,.24,.18),ROSE,CLOTH,9)
		band(0.,0.,h+.14,.166,.053,BRASS,METAL)
		ring(0.,0.,h+.19,.12,h+.32,.21,ROSE,CLOTH)

	func rollers():
		for d:float in S:rod(X*.34*d+U*.149-Z*.61,X*.34*d+U*.149+Z*.61,.125,BEAM,WOOD)

	func part(i:int,n:int)->Mesh:
		if i==0:
			if n in [2,6]:
				rollers()
				rod(U*.48,X*.76+U*.87,.034,IVORY,CLOTH)
			pick(.45 if n in [2,6] else 0.,n!=5,n!=3)
		elif n==3:
			rod(X*.86+U*.25,X*.39+U*.74,.116,SOOT,CLOTH)
			for j in 4:rod(X*.39+U*.74+Z*.055*j,X*.18+U*.8+Z*.069*j,.037,OAK,WOOD)
		else:purse(0.)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2180+i
		match i:
			0:
				for d:float in S:box(2.6,.03,.39*d,6.45,.054,.19,OAK,WOOD)
				if side==0 or (side<0 and n<2):rollers()
				if side<0 and n<2:pick(.45,true,true)
			1:
				for d:float in S:
					rod(Z*.58*d+U*.31,Z*.74*d+U*.31,.31,BEAM,WOOD,11)
					box(.58*d,.53,0.,.1,.32,1.26,OAK,WOOD)
				box(0.,.41,0.,1.33,.14,1.21,BEAM,WOOD)
				if side>=0 or n in [4,5]:pick(.68,true,side==0)
				if side==1:
					rod(-X*.28+U*.63-Z*.54,-X*.28+U*.63+Z*.54,.078,OAK,WOOD)
					for d:float in S:box(-.17,.82,.26*d,.82,.046,.072,ROSE,CLOTH)
					box(.37,.59,.14,.14,.22,.09,BRASS,METAL)
			2,3,4,5:
				for d:float in S:box(.49*d,.31,0.,.14,.62,.56,BEAM,WOOD)
				box(0.,.58,0.,1.29,.13,.65,OAK,WOOD)
				if i==2:
					for d:float in S:box(.14,.78,.16*d,.42,.29,.128,IRON,METAL)
					if n in [3,4]:pick(.82,false,true)
				elif i==3:
					if (side<0 and n in [0,3]) or side==1:purse(.85)
					if side==1:
						for j in 5:box(.1*j,.035+.036*j,.27,.41,.032,.29,IVORY if j%2 else BRASS,CLOTH)
				elif i==4:
					box(0.,1.15,-.19,.87,1.,.07,IVORY,LIGHT)
					for d:float in [-1.,0.,1.]:box(.47*d,1.15,-.14,.082,1.13,.09,BEAM,WOOD)
					for d:float in S:box(0.,1.15+.54*d,-.12,1.03,.1,.1,OAK,WOOD)
				elif side==0:
					for j in 3:stone(Vector3(-.39+.37*j,.77,0.),Vector3(.157,.148,.27),BRASS,CLOTH,8)
		return finish()
