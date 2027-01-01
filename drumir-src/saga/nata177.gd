extends RefCounted

const ID:=177
const REGION:=21
const KEY:=708
const TRACE:=709
const SITES:=["nata177_guest","nata177_scroll","nata177_hound","nata177_sack","nata177_flour","nata177_cloth"]
const SPOTS:={
	"inn":[Vector2(-2.1,3.5),Vector2(2.1,3.5),Vector2(0.,1.1)],
	"cellar":[Vector2(0.,1.),Vector2(6.,-3.),Vector2(-6.,-5.)]
}
const AFTER:=[
	"У сходней висит платок Наты. Главгончая нашла лодку по запаху и вывела хозяйку.",
	"На ковре мерцает двойник. Пока Главгончая сторожит тень, Ната успела к шлюпке."
]
const SIGNS:=[
	"У ступеньки две пустые миски. Ожидающим лодки раздали сухари.",
	"Невидимый мешок привязан к бочке. Запас укрыт до следующего рейса."
]
const STEPS:=[
	"В таверне возьми у Наты платок или разверни свиток справа.",
	"Дай Главгончей на ковре обнюхать платок.",
	"Иди вправо к свитку. Оставайся рядом с гончей, пока она не найдёт след.",
	"След у сходней! Привяжи платок к свитку справа.",
	"У свитка поймай момент появления синей тени.",
	"Гончая ушла за тенью. Выведи Нату слева."
]
const CARGO:=[
	"В подвале зачерпни муку справа или возьми полог слева.",
	"Припороши пустую ступеньку в середине подвала.",
	"Виден мешок! Отмерь две миски сухарей на ступеньке.",
	"Ещё одну миску сухарей на ступеньке.",
	"Обе миски полны. Отнеси их к бочке с мукой.",
	"Обтяни пустую ступеньку пологом. Верёвка выдаст узел мешка."
]

static func valid(k:int,n:int)->bool:
	return k in [KEY,TRACE] and n>=0 and n<=5

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func in_room(l)->bool:
	return l.active and l.region==REGION and SPOTS.has(l.kind) and l.sites.has("exit")

static func hint(s)->String:
	if s.tracing:return CARGO[stage(s,TRACE)]
	if stage(s)==4 and s.witness.history.get(TRACE)==[21,"cellar",1]:
		return "Полог держит тень дольше. Коснись свитка, когда она проявится."
	return STEPS[stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	var room:="cellar" if s.tracing else "inn"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	var n:=stage(s,job(s))
	return SITES[[4,3,3,3,4,3][n]] if s.tracing else SITES[[0,2,1,1,1,0][n]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["След Наты","Сходни","Главгончая","Ступенька","Миски","Полог"][i]
	match i:
		0:return "Вывести Нату" if n==5 else ("Платок Наты" if n==0 else "Ната")
		1:return "Свиток" if n==0 else ("Привязать платок" if n==3 else "Сходни")
		2:return "Дать платок" if n==1 else "Главгончая"
		3:
			if n==1:return "Присыпать мукой"
			if n in [2,3]:return "Отмерить сухари"
			if n==5:return "Закрепить полог"
			return "Пустая ступенька"
		4:return "Раздать сухари" if n==4 else "Зачерпнуть муку"
		_:return "Взять полог"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="cellar" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	for j in 3:
		var i:=j+3 if k==TRACE else j
		var key:String=SITES[i]
		if side<0 and (job(s)!=k or not live(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=SPOTS[l.kind][j]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"phase":0.,"lit":false}
			if i==0:
				var guest:Node3D=l.streets._actor("citizen",p+Vector2(-.28,0.),1.08)
				guest.reparent(node)
				l.sites[key].guest=guest
			elif i in [1,2]:
				var prop:=MeshInstance3D.new()
				node.add_child(prop)
				prop.mesh=Art.new().spirit() if i==1 else Art.new().hound()
				prop.material_override=node.material_override
				prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].prop=prop
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i==0:item.guest.visible=side<0
		if i==1:
			item.phase=0.
			item.lit=false
			item.prop.visible=n==5 or side==1
			if n==4:item.title="Ждать тени"
		if i==2:
			item.prop.visible=side!=0
			item.prop.position=Vector3(1.38,.0,1.86) if n in [3,5] or side==1 else Vector3.ZERO
			item.prop.rotation.y=.67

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
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ната")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not in_room(l) or l.kind!="inn" or not l.sites.has(SITES[2]):return
	var s=l.g.saga
	if not live(s) or s.tracing or l.g.page!="":return
	var n:=stage(s)
	var scroll:Dictionary=l.sites[SITES[1]]
	if n==4:
		scroll.phase=fmod(scroll.phase+dt,3.8)
		var lit:bool=absf(scroll.phase-2.)<(.99 if s.witness.history.get(TRACE)==[21,"cellar",1] else .68)
		if lit!=scroll.lit:
			scroll.lit=lit
			scroll.prop.visible=lit
			scroll.title="Отпустить тень!" if lit else "Ждать тени"
			if lit and l.near(SITES[1]):l.g.note("Тень видна! Коснись свитка.",1.3)
	elif n==2:
		var dog:Dictionary=l.sites[SITES[2]]
		var at:Vector2=dog.pos+Vector2(dog.prop.position.x,dog.prop.position.z)
		var toward:Vector2=scroll.pos-dog.pos
		# Follow the hero's projection onto the scent trail. A wait at
		# the starting rug or a detour behind the bar cannot lead the dog.
		var progress:float=clampf((l._pos()-dog.pos).dot(toward.normalized()),0.,2.)
		if at.distance_to(l._pos())>2.65 or not l.clear_path(at,l._pos(),.15):return
		var next:=at.move_toward(dog.pos+toward.normalized()*progress,dt*(3.8 if s.witness.history.get(TRACE)==[21,"cellar",0] else 2.8))
		dog.prop.position=Vector3(next.x-dog.pos.x,absf(sin(11.*next.y))*.034,next.y-dog.pos.y)
		if next.distance_to(dog.pos)>1.62:change(l,3)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or (i>=3)!=(l.kind=="cellar") or not l.near(key) or l.g.hp<=0.:return
	var k:=TRACE if i>=3 else KEY
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if k==TRACE:
		if i==4 and n==4:finish_job(l,0)
		elif i==4 and n in [0,5]:change(l,1)
		elif i==5 and n in [0,1]:change(l,5)
		elif i==3 and n in [1,2,3]:change(l,n+1)
		elif i==3 and n==5:finish_job(l,1)
		else:l.g.note(hint(s),5.)
		return
	if i==0 and n==5:finish_job(l,1)
	elif i==0 and n in [0,4]:change(l,1)
	elif i==2 and n==1:change(l,2)
	elif i==1 and n==3:finish_job(l,0)
	elif i==1 and n in [0,1]:change(l,4)
	elif i==1 and n==4 and l.sites[key].lit:change(l,5)
	else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func spirit()->Mesh:
		var blue:=Color("38ddec")
		ring(.28,0.,.7,.31,1.47,.19,blue,GLASS,10)
		stone(Vector3(.28,1.69,0.),Vector3(.19,.21,.17),blue,GLASS,9)
		for d:float in S:rod(X*(.28+d*.18)+U*1.42,X*(.28+d*.37)+U*1.05,.06,blue,GLASS,7)
		return finish()

	func hound()->Mesh:
		stone(U*.45,Vector3(.22,.24,.48),BEAM,CLOTH,10)
		for d:float in S:
			for z:float in [-.29,.27]:
				rod(X*d*.13+U*.45+Z*z,X*d*.16+Z*(z+.05),.064,OAK,CLOTH,6)
			rod(Vector3(d*.11,.76,.44),Vector3(.18*d,.96,.36),.085,BEAM,CLOTH,6,.012)
			stone(Vector3(.09*d,.738,.57),Vector3.ONE*.029,BRASS,METAL,5)
		rod(U*.46-Z*.38,U*.72-Z*.72,.06,BEAM,CLOTH,6,.02)
		stone(U*.7+Z*.44,Vector3(.2,.216,.22),OAK,CLOTH,9)
		stone(U*.645+Z*.65,Vector3(.12,.091,.17),IVORY,CLOTH,7)
		stone(U*.66+Z*.8,Vector3.ONE*.052,SOOT,CLOTH,6)
		band(0.,.32,.5,.218,.064,ROSE,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1770+i
		if i<=2:
			if i==2:
				band(0.,0.,.02,.64,.03,ROSE,CLOTH)
				band(0.,0.,.05,.53,.02,BRASS,CLOTH)
			else:
				box(.18,.36,0.,.56,.72,.47,BEAM,WOOD)
				if i==1:
					for d:float in S:rod(Vector3(.18,.78,d*.19)-X*.35,Vector3(.18,.78,d*.19)+X*.35,.07,IVORY,CLOTH,8)
					box(.18,.77,0.,.57,.03,.38,IVORY,CLOTH)
				if (i==0 and n in [0,4] and side<0) or (i==1 and side==0):
					box(.18,.79,.18,.34,.07,.33,ROSE,CLOTH)
					box(.18,.55,.33,.32,.5,.04,ROSE,CLOTH)
		elif i==3:
			box(0.,.12,0.,1.2,.24,.81,OAK,WOOD)
			if n>=2 and n<=4:
				stone(U*.61,Vector3(.33,.43,.3),IVORY,CLOTH,8)
				band(0.,0.,.96,.133,.087,BRASS,METAL)
			for d:float in S:
				ring(.47*d,0.,.24,.11,.42,.18,BRONZE,WOOD)
				if n==4 or (n==3 and d<0):band(.47*d,0.,.42,.148,.045,BRASS,CLOTH)
		else:
			band(0.,0.,0.,.46,.93,BEAM,WOOD)
			for h:float in [.07,.83]:band(0.,0.,h,.48,.075,IRON,METAL)
			if i==4:band(0.,0.,.93,.43,.06,IVORY,CLOTH)
			elif side==1:
				for d:float in S:rod(U*.92+X*d*.44,U*1.33,.036,BRASS,CLOTH)
			elif n!=5:box(0.,.99,0.,.82,.09,.77,WATER_BLUE,CLOTH)
		return finish()
