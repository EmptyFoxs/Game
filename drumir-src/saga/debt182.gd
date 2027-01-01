extends RefCounted

const ID:=182
const REGION:=22
const KEY:=728
const TRACE:=729
const SITES:=["debt182_scales","debt182_three","debt182_five","debt182_spool","debt182_frame","debt182_chest","debt182_wax"]
const SPOTS:=[Vector2(.0,1.4),Vector2(-3.,-.45),Vector2(2.84,-.52),Vector2(-2.65,3.62),Vector2(2.56,3.96)]
const AFTER:=[
	"Весы сошлись. Бэрримор заплатил за сорок скоб по одной накладной. В расписке указан номер самоходной повозки.",
	"Скобы уложены в мерную рамку. На ленте проступил номер повозки без лошадей."
]
const SIGNS:=[
	"В ларе казны звенит возвращённая переплата. На донышке выжжена метка в три десятка.",
	"На векселе красный оттиск. Для проверки скоб торговец разметил ленту."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=6) or (k==TRACE and n>=0 and n<=2)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func hint(s)->String:
	if s.tracing:
		return [
			"Отыщи торговца на улице. У него осталась копия счёта со второй подписью.",
			"Лишний платёж! Верни деньги в ларь казны или возьми красную печать, чтобы погасить вексель.",
			"Догони торговца и погаси вексель красной печатью. Ларь пока открыт."
		][stage(s,TRACE)]
	return [
		"На рынке уравновесь 80 монет гирями. Или протяни мерную ленту от катушки через рамку.",
		"На чаше 30. Справа гиря в пять десятков. Добери 80 и опечатай расчёт.",
		"На чаше 50. Слева гиря в три десятка. Добери 80 и опечатай расчёт.",
		"Весы в равновесии. Закрепи расчёт у коромысла.",
		"Веди ленту вдоль медных рисок от катушки вправо через рамку. Не уходи в сторону.",
		"Первая риска совпала! Натяни ленту до последней скобы у рамки.",
		"Десять рядов по четыре скобы. Зажми мерную рамку."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind!="city":return "exit"
		return SITES[5] if stage(s,TRACE)==1 else "merchant1"
	if l.kind=="city":return "market"
	if l.kind!="market":return "exit"
	return SITES[[1,2,1,0,4,4,4][stage(s)]]

static func place(l,i:int)->Vector2:
	if i<5:return SPOTS[i]
	var anchor:Vector2=l.sites["castle" if i==5 else "market"].pos
	var best:=Vector2.INF
	var score:=INF
	for radius in [3.1,4.8,6.5,8.2,9.9]:
		for j in 24:
			var p:Vector2=anchor+Vector2.from_angle(TAU*j/24.)*radius
			var distance:float=p.distance_to(l.data.start)
			if distance>=score or not l.valid(p,.7):continue
			var clear:=true
			for key in l.sites:
				if key.begins_with("citizen") or key.begins_with("guard") or key.begins_with("neighbor_") or key=="merchant1":continue
				if p.distance_to(l.sites[key].pos)<2.42:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():
				best=p
				score=distance
		if best.is_finite():break
	return best

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Счёт оплачен" if side>=0 else ("Запечатать счёт" if n==3 else "Весы · 80")
		1:return "Снять 30" if side<0 and n in [1,3] else "Гиря · 30"
		2:return "Снять 50" if side<0 and n in [2,3] else "Гиря · 50"
		3:return "Катушка" if side>=0 else "Протянуть ленту"
		4:return "Номер повозки" if side==1 else ("Зажать рамку" if n==6 else "Мерная рамка")
		5:return "Возврат в казну" if side==0 else "Ларь казны"
		_:return "Вексель погашен" if side==1 else "Красная печать"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","market"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	var marked:bool=s.witness.history.get(TRACE)==[REGION,"city",1]
	for i in (range(5,7) if k==TRACE else range(5)):
		var key:String=SITES[i]
		if side<0 and (job(s)!=k or not live(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":[]}
		var item:Dictionary=l.sites[key]
		var state:=[side,n,marked]
		if item.state==state:continue
		item.state=state
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side,marked)

static func change(l,n:int,msg:=""):
	var s=l.g.saga
	if n:s.witness.progress[job(s)]=n
	else:s.witness.progress.erase(job(s))
	install(l)
	l.g.note(hint(s) if msg.is_empty() else msg,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==TRACE:
		if not side and not s.witness.history.has(KEY) and stage(s)<4:s.witness.progress[KEY]=stage(s)|1
		s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("room",REGION,"market")
	install(l)
	var text:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(text,6.)
	l.g.trail.speech.say(l.g.trail,text,"Бэрримор")
	l.g.save_game()
	if s.ready():s.open()

static func listen(l)->bool:
	if not l.active or l.kind!="city" or l.region!=REGION or not l.near("merchant1") or l.g.hp<=0.:return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	match stage(s,TRACE):
		0:change(l,1)
		1:l.g.note(hint(s),6.)
		2:finish_job(l,1)
	return true

# A stretched ribbon is measured by the player's position, never by elapsed time.
static func tick(l,_dt:float):
	if l.kind!="market" or not l.active or l.region!=REGION or l.g.page!="":return
	var s=l.g.saga
	var n:=stage(s)
	if n not in [4,5] or s.tracing or not live(s):return
	var delta:Vector2=l._pos()-SPOTS[3]
	var axis:Vector2=(SPOTS[4]-SPOTS[3]).normalized()
	var along:=delta.dot(axis)
	var margin:=1.96 if s.witness.history.get(TRACE)==[REGION,"city",1] else 1.42
	if absf(delta.cross(axis))>margin or along< -1.43:
		change(l,0,"Лента соскочила. Начни заново у катушки или проверь счёт на весах.")
	elif n==4 and along>=2.2:change(l,5)
	elif n==5 and along>=3.65:change(l,6)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0.:return
	if l.kind!=("city" if i>=5 else "market"):return
	var k:=TRACE if i>=5 else KEY
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if k==TRACE:
		if i==5 and n:finish_job(l,0)
		elif i==6 and n==1:change(l,2)
		else:l.g.note(hint(s),5.)
		return
	match i:
		0:
			if n==3:finish_job(l,0)
			else:l.g.note(hint(s),5.)
		1,2:change(l,(n if n<4 else 0)^i)
		3:change(l,4)
		4:
			if n==6:finish_job(l,1)
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,marked:bool)->Mesh:
		rng.seed=1820+i
		var weights:=3 if side==0 else (n if n<4 else 0)
		var use_wire:=side==1 or n>=4
		if i==0:
			band(0.,0.,.01,.41,.16,BEAM,WOOD)
			band(0.,0.,.17,.075,1.36,BRASS,METAL)
			var pitch:float=.025*(8.-(3 if weights&1 else 0)-(5 if weights&2 else 0))
			rod(U*(1.43-pitch)-X*.76,U*(1.43+pitch)+X*.76,.044,BRONZE,METAL,9)
			for sign_x in [-1.,1.]:
				var x:float=sign_x*.67
				var h:float=.91+sign_x*pitch
				for z in [-.22,.22]:rod(Vector3(x,h,z),Vector3(x,h+.52,0),.012,BRASS,METAL)
				band(x,0.,h,.24,.05,BRASS,METAL)
				if x<0:
					box(x,h+.10,0.,.32,.08,.29,IVORY,CLOTH)
					if side>=0:band(x,0.,h+.14,.09,.04,ROSE,CLOTH)
				else:
					for j in 2:
						if weights&(1<<j):band(x+.1-.2*j,0.,h+.05,.087,.14+.09*j,IRON,METAL)
		elif i in [1,2]:
			box(0.,.32,0.,.76,.64,.68,BEAM,WOOD)
			if (weights&i)==0:
				ring(0.,0.,.64,.24,.9+.1*i,.145,BRONZE,METAL,9)
				band(0.,0.,.88+.1*i,.16,.08,BRASS,METAL)
			for j in [3,5][i-1]:box(-.12+.064*j,.47,.35,.032,.14,.023,IVORY,CLOTH)
		elif i==3:
			band(0.,0.,0.,.36,.77,BRASS,METAL)
			band(0.,0.,.09,.39,.57,IVORY,CLOTH)
			var axis:Vector2=SPOTS[4]-SPOTS[3]
			for j in 11:
				var p:Vector2=axis*j*.1
				box(p.x,.024,p.y,.043,.028,.63,BRASS,METAL)
				if use_wire and (j<=4 or n==6 or side==1 or (n==5 and j<8)):
					box(p.x,.055,p.y,.51,.03,.16,ROSE if marked else IVORY,CLOTH)
		elif i==4:
			for z in [-.41,.41]:box(0.,.47,z,.14,.94,.14,OAK,WOOD)
			box(0.,.9,0.,.15,.13,1.,BRASS,METAL)
			if n==6 or side==1:
				box(0.,.67,0.,.54,.035,.64,IVORY,CLOTH)
				for j in 4:box(0.,.71,-.2+.13*j,.34,.012,.049,SOOT,WOOD)
		elif i==5:
			box(0.,.34,0.,1.06,.68,.79,BEAM,WOOD)
			for x in [-.34,.34]:box(x,.35,0.,.09,.71,.81,BRONZE,METAL)
			if side==0:
				for j in 4:band(-.33+.22*j,0.,.69,.119,.21,BRASS,METAL)
		else:
			band(0.,0.,0.,.43,.74,BEAM,WOOD)
			box(0.,.771,0.,.61,.03,.57,IVORY,CLOTH)
			if n!=2:band(0.,0.,.79,.14,.05 if side==1 else .31,ROSE,CLOTH)
		return finish()
