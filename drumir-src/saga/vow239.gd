extends RefCounted

# The rescued miner (230) remembers the two bells. The rubbing instead
# gets through a counterweighted hatch at the back of the inn.
const ID:=239
const REGION:=34
const KEY:=958
const ROOMS:=["forge","inn"]
const SITES:=["vow239_stair","vow239_bells","vow239_hatch"]
const AFTER:=[
	"У горна смолкли оба колокола. Рудокопы с кирками держат нижнюю лестницу.",
	"За дверью таверны остался натянутый шнур. Ноль Пятый сверил подпись Че и провёл людей через двор."
]
const LEFT:=Vector2(-.76,.18)
const RIGHT:=Vector2(.76,.18)
const KNOT:=Vector2(0.,-.23)
const PULL:=Vector2(0.,.94)

static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=6
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>3)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func destination(s)->String:
	if stage(s) in [3,6]:return "Площадь · Лестница"
	return "Таверна · Задняя дверь" if s.promise(ID) else "Кузница · Горн"

static func hint(s)->String:
	if not stage(s):return "У задней двери таверны достань копию росчерка Че." if s.promise(ID) else "У горна раскачай молот. Рудокопы ждут двух ударов."
	return [
		"Встань слева. Ударь, когда молот качнётся к большому колоколу.",
		"Перейди вправо. Ударь по малому колоколу на взмахе молота.",
		"Проведи рудокопов на площадь. Покажи им нижнюю лестницу.",
		"Справа подними заслонку. Пока она не упала, слева просунь копию.",
		"Возьмись за шнур у двери по центру. Отступи прямо назад и закрепи узел.",
		"На площади передай дозорному у лестницы ответ из таверны."
	][stage(s)-1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if stage(s) in [3,6]:return SITES[0] if l.kind=="city" else "exit"
	var side:int=s.promise(ID)
	if l.kind==ROOMS[side]:return SITES[1+side]
	return ROOMS[side] if l.kind=="city" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","forge","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	var i:=ROOMS.find(l.kind)+1
	var key:String=SITES[i]
	if (not done and not live(s)) or (i and i!=side+1):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		# Reuse the footprints of the dismantled vise (236) and screen (223).
		var p:Vector2=s.witness.Ribbon190.place(l,4) if not i else (s.witness.Saw236.BENCHES[0] if i==1 else s.witness.Lana223.PLACES[2])
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var part:=MeshInstance3D.new()
		part.material_override=node.material_override
		part.cast_shadow=node.cast_shadow
		node.add_child(part)
		l.sites[key]={"node":node,"part":part,"key":key,"pos":p,"state":-1}
		if not i:
			var guard:Node3D=l.streets._actor("guard",p+Vector2(.94,-.68),-.47)
			guard.reparent(node)
			var miner:Node3D=l.streets._actor("citizen",p+Vector2(-.88,-.64),.54)
			miner.reparent(node)
			l.sites[key].miner=miner
	var a:Dictionary=l.sites[key]
	var mark:=n+7*side+14*int(done)
	if a.state==mark:return
	a.state=mark
	a.node.mesh=Art.new().build(i,side,n,done)
	a.part.visible=i and not done and n in [1,2,4,5]
	a.open=false
	a.held=false
	a.age=0.
	if a.part.visible:
		a.part.mesh=Art.new().tool(n)
		a.part.position=Vector3(0.,2.,-.47) if n<3 else Vector3(-.57,1.11,-.6) if n==4 else Vector3(0.,1.21,-.57)
		a.part.rotation=Vector3.ZERO
	if not i:
		a.miner.visible=not side and (done or n==3)
		a.title=("Копия Че" if side else "Караул") if done else ("Передать" if n==6 else "Прикрыть" if n==3 else "Дозорный")
	elif i==1:a.title="Колокола" if done or n==3 else "Молот" if n else "У горна"
	else:a.title="Проход" if done or n==6 else "Заслонка" if n==4 else "Шнур" if n==5 else "Задняя дверь"

# Keep finished strikes and the delivered copy across saves. The pendulum,
# falling shutter and grip depend on the player's current position.
static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s)
	var key:String=SITES[ROOMS.find(l.kind)+1]
	if n not in [1,2,4,5] or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if n<=2:
		a.age=fmod(a.age+dt,4.)
		var swing:=sin(a.age*PI*.5)
		a.part.rotation.z=.9*swing
		var left:=n==1
		a.open=d.distance_to(LEFT if left else RIGHT)<.43 and (swing<-.68 if left else swing>.68)
		a.title="Удар!" if a.open else "К большому" if left else "К малому"
	elif n==4:
		a.age=1. if d.distance_to(RIGHT)<.44 else maxf(0.,a.age-dt*.28)
		a.part.position.y=1.11+.5*a.age
		a.open=a.age>.38 and d.distance_to(LEFT)<.44
		a.title="Вложить!" if a.open else "Влево!" if a.age>.38 else "Вправо"
	else:
		if d.distance_to(KNOT)<.36:a.held=true
		if absf(d.x)>.46 or d.length()>1.32:a.held=false
		a.part.rotation.x=-clampf(d.y+.23,0.,1.22) if a.held else 0.
		a.open=a.held and d.distance_to(PULL)<.36
		a.title="Закрепить" if a.open else "Назад" if a.held else "К узлу"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if key!=route(l) or (n in [1,2,4,5] and not l.sites[key].open):
		l.g.note(hint(s),7.)
		return
	if n not in [3,6]:
		s.witness.progress[KEY]=n+1 if n else 1+3*side
		l.g.sound.play("heavy" if n==1 else "hit")
		if n==2:l.g.trail.speech.say(l.g.trail,"Это наш знак! Веди, мы за тобой.","Рудокоп")
		if n==5:l.g.trail.speech.say(l.g.trail,"Копию получил. Скажи дозорному, двор свободен.","Ноль Пятый")
		install(l)
		l.g.note(hint(s),7.)
		l.g.save_game()
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("room",REGION,ROOMS[side])
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Дозорный")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(n:int)->Mesh:
		if n<3:
			box(0.,-.4,0.,.1,.8,.1,OAK,WOOD)
			box(0.,-.83,0.,.42,.24,.22,IRON,METAL)
			for d:float in S:box(.2*d,-.83,0.,.07,.25,.23,BRASS,METAL)
		elif n==4:
			box(0.,0.,0.,.63,.34,.09,BRONZE,METAL)
			box(0.,-.15,0.,.71,.07,.11,BRASS,METAL)
		else:
			rod(Vector3.ZERO,Vector3.DOWN*1.04,.039,IVORY,CLOTH,6)
			jewel(0.,-1.,0.,.14,BRASS,METAL)
		return finish()

	func mark(p:Vector2,col:Color):
		band(p.x,p.y,.02,.35,.035,BRONZE,METAL)
		band(p.x,p.y,.055,.29,.02,col,LIGHT)

	func build(i:int,side:int,n:int,done:bool)->Mesh:
		if not i:
			for j in 3:box(0.,.12+j*.12,-.25-j*.35,1.48,.24+j*.24,.36,STONE_GREY,STONE)
			if done and side:
				box(0.,.75,-.94,.59,.04,.32,IVORY,CLOTH)
				for x:float in [-.11,.11]:box(x,.78,-.96,.044,.03,.13 if x<0. else .23,SOOT,CLOTH)
				box(0.,.78,-.91,.24,.03,.044,SOOT,CLOTH)
			elif done or n==3:
				for x:float in [-.38,.38]:
					rod(Vector3(x,.23,-.11),Vector3(x,1.29,-.74),.053,OAK,WOOD)
					rod(Vector3(x-.32,1.19,-.74),Vector3(x,1.29,-.74),.022,IRON,METAL,6,.11)
					rod(Vector3(x+.32,1.19,-.74),Vector3(x,1.29,-.74),.022,IRON,METAL,6,.11)
			return finish()
		for d:float in S:
			box(d*1.1,1.,-.83,.16,2.,.22,BEAM,WOOD)
			box(d*1.1,.12,-.83,.29,.24,.43,IRON,METAL)
		box(0.,2.05,-.83,2.53,.18,.31,OAK,WOOD)
		if i==1:
			band(0.,-.84,.05,.57,.43,IRON,METAL)
			band(0.,-.84,.48,.52,.05,FIRE,LIGHT)
			for d:float in S:
				var r:=.41 if d<0. else .28
				var x:=d*.73
				box(x,1.79,-.83,.08,.56,.09,IRON,METAL)
				ring(x,-.83,1.09,r,1.63,r*.4,BRONZE,METAL)
				band(x,-.83,1.06,r+.03,.09,BRASS,METAL)
				jewel(x,.99,-.83,.107,BRASS,METAL)
			if n in [1,2]:mark(LEFT if n==1 else RIGHT,SNOW)
		elif done or n==6:
			for d:float in S:box(d*.96,.93,-1.33,.15,1.86,1.08,OAK,WOOD)
			rod(Vector3(1.,1.13,-.66),Vector3(.91,.1,.8),.042,IVORY,CLOTH,6)
			jewel(.91,.1,.8,.12,BRASS,METAL)
		else:
			for j in 7:box((j-3)*.29,.98,-.83,.28,1.96,.16,OAK,WOOD)
			for y:float in [.31,1.76]:box(0.,y,-.72,2.,.11,.09,IRON,METAL)
			box(-.57,1.11,-.72,.65,.27,.09,DARK,WOOD)
			jewel(.67,1.11,-.65,.13,BRASS,METAL)
			if n==4:
				mark(RIGHT,BRASS)
				mark(LEFT,SNOW)
			elif n==5:
				mark(KNOT,SNOW)
				mark(PULL,BRASS)
		return finish()
