extends RefCounted

const ID:=185
const REGION:=31
const KEY:=740
const TRACE:=741
const SITES:=["refuge185_desk","refuge185_files","refuge185_model","refuge185_stone","refuge185_roll","refuge185_gate"]
const AFTER:=[
	"На развороте Миры две половины печати сложились в одну. Дети Ветровых встретили родителей на выходе.",
	"В разрыве между двумя секторами Умка выставил сменный караул. На схеме Стаса появилась третья башенка."
]
const SIGNS:=[
	"Под засечками на камне вписаны имена прибывших. Ветровы прошли через шестой выход.",
	"Между створками свободен второй проход. Стража впускает по двое за один удар."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=6) or (k==TRACE and n>=0 and n<=4)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func hint(s)->String:
	if s.tracing:
		return [
			"Сними оттиск с камня под башней или открой мерную створку для пробного пропуска.",
			"На глине три засечки, потом одна. Оттиск зеркальный! Разверни список у писаря.",
			"На свитке сначала трое, потом один. Переверни свиток или сравни с камнем.",
			"Один и трое. Приложи список к камню и впиши фамилии.",
			"Створка опускается! Успей дойти до камня и отметить вторую пару. Створку можно поднять снова."
		][stage(s,TRACE)]
	return [
		"В делах найди родителей детей Ветровых из шестого убежища. Или заведи дозор на макете и скопируй схему.",
		"Ветровы, выход IV. Листай дела дальше или неси лист к столу Стаса.",
		"Ветровы, выход VI. Сверь половинки печатей на столе Стаса.",
		"Ветровы, выход IX. Продолжай листать или сверяй печати за столом.",
		"Дозор движется. Встань у стола Стаса на два оборота, чтобы перенести оба сектора обзора.",
		"Первый сектор нанесён. Побудь у стола ещё один оборот, чтобы найти мёртвую зону.",
		"Между секторами остался разрыв. Отметь его на макете для Умки."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind!="city":return "exit"
		return SITES[[3,4,4,3,3][stage(s,TRACE)]]
	if l.kind=="city":return "cellar"
	if l.kind!="cellar":return "exit"
	return SITES[[1,1,0,1,0,0,2][stage(s)]]

static func place(l,i:int)->Vector2:
	var anchor:Vector2=[Vector2(0.,1.),Vector2(-5.,-4.),Vector2(5.,-4.)][i] if i<3 else l.sites[["landmark","castle","exit"][i-3]].pos
	var best:=Vector2.INF
	var score:=INF
	for radius in ([0.,1.,2.,3.,4.,5.,6.,7.,8.,9.] if i<3 else [3.1,4.8,6.5,8.2,9.9]):
		for j in 24:
			var p:Vector2=anchor+Vector2.from_angle(TAU*j/24.)*radius
			var distance:float=p.distance_to(l.data.start)
			if distance>=score or not l.valid(p,.7):continue
			var clear:=true
			for key in l.sites:
				if key.begins_with("citizen") or key.begins_with("guard") or key.begins_with("neighbor_") or key=="merchant1":continue
				if p.distance_to(l.sites[key].pos)<(2.1 if i<3 else 2.7):
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():
				best=p
				score=distance
		if best.is_finite():break
	return best

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Семья в сборе" if side==0 else ("Схема дозора" if side==1 else "Стол Стаса")
		1:return "Личные дела" if side>=0 else "Листать дела"
		2:return "Пост Умки" if side==1 else ("Отметить разрыв" if n==6 else "Макет дозора")
		3:return "Шестая метка" if side>=0 else ("Приложить свиток" if n in [2,3] else ("Сосчитать пары" if n==4 else "Снять оттиск"))
		4:return "Список прибытия" if side>=0 else "Повернуть свиток"
		_:return "Двойной проход" if side==1 else "Поднять створку"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","cellar"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	var marked:bool=s.witness.history.get(TRACE)==[REGION,"city",1]
	for i in (range(3,6) if k==TRACE else range(3)):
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
		item.elapsed=0.
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side,marked)
		if i in [2,5] and not item.has("arm"):
			var arm:=MeshInstance3D.new()
			arm.mesh=Art.new().arm(i)
			arm.material_override=item.node.material_override
			arm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			item.node.add_child(arm)
			item.arm=arm
		if i==5:item.arm.position.y=1.35 if side==1 or n==4 else 0.
		if i==4:item.node.rotation.y=PI if n==3 or side==0 else 0.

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
		if not side and not s.witness.history.has(KEY) and stage(s)==0:s.witness.progress[KEY]=2
		s.signal_event("landmark",REGION,"")
	else:s.signal_event("room",REGION,"cellar")
	install(l)
	var text:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(text,6.)
	l.g.trail.speech.say(l.g.trail,text,"Стас")
	l.g.save_game()
	if s.ready():s.open()

# Only complete sweeps are inked. A raised gate gets a fresh interval on re-entry.
static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if l.kind!="city" or stage(s,TRACE)!=4 or not l.sites.has(SITES[5]):return
		var gate:Dictionary=l.sites[SITES[5]]
		gate.elapsed+=dt
		gate.arm.position.y=maxf(0.,1.35*(1.-gate.elapsed/12.))
		if gate.elapsed>=12.:change(l,0,"Створка закрылась. Подними её для нового замера или сними оттиск.")
	elif l.kind=="cellar" and stage(s) in [4,5] and l.sites.has(SITES[2]):
		var model:Dictionary=l.sites[SITES[2]]
		var period:=1.3 if s.witness.history.get(TRACE)==[REGION,"city",1] else 2.
		if not l.near(SITES[0],1.9):model.elapsed=0.
		else:model.elapsed+=dt
		model.arm.rotation.y=TAU*model.elapsed/period
		if model.elapsed>=period:change(l,stage(s)+1)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0.:return
	if l.kind!=("city" if i>=3 else "cellar"):return
	var k:=TRACE if i>=3 else KEY
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	match i:
		0:
			if n==2:finish_job(l,0)
			elif n in [1,3]:change(l,0,"Края печати не совпали. В деле детей стоит VI. Найди тот же номер у взрослых.")
			else:l.g.note(hint(s),6.)
		1:change(l,n+1 if n in [1,2] else 1)
		2:
			if n==6:finish_job(l,1)
			elif n<4:change(l,4)
			else:l.g.note(hint(s),6.)
		3:
			if n in [3,4]:finish_job(l,n-3)
			elif n==2:change(l,1,"Оттиск смотрит в другую сторону. Переверни свиток.")
			else:change(l,1)
		4:
			if n in [1,2,3]:change(l,3 if n==2 else 2)
			else:l.g.note(hint(s),6.)
		5:
			if n==4:l.sites[key].elapsed=0.
			change(l,4)

class Art extends "res://craft24/geometry.gd":
	func arm(i:int)->Mesh:
		if i==2:
			rod(Vector3(0,1.45,0),Vector3(.73,1.45,0),.04,BRASS,METAL)
			band(.73,0.,1.4,.1,.1,ROSE,CLOTH)
		else:
			for j in 5:box(-.6+.3*j,.76,0.,.064,1.35,.08,IRON,METAL)
			box(0.,.23,0.,1.58,.13,.12,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int,marked:bool)->Mesh:
		rng.seed=1850+i
		if i==5:
			for x in [-.83,.83]:box(x,1.,0.,.18,2.,.26,BEAM,WOOD)
			box(0.,2.,0.,1.93,.18,.29,BRONZE,METAL)
			if side==1:
				for x in [-.4,.4]:box(x,.025,0.,.12,.04,1.4,IVORY,CLOTH)
			return finish()
		if i==3:
			ring(0.,0.,0.,.56,1.23,.41,IRON,METAL,6)
			for j in 4:box(-.30+.15*j+(.15 if j==3 else 0.),1.25,0.,.06,.04,.33,IVORY,CLOTH)
			if side==0:band(0.,0.,1.27,.21,.05,BRASS,METAL)
			return finish()
		box(0.,.71,0.,1.48,.13,1.05,BEAM,WOOD)
		for x in [-.57,.57]:
			for z in [-.34,.34]:box(x,.34,z,.13,.68,.12,OAK,WOOD)
		box(0.,.8,0.,1.23,.04,.86,IVORY,CLOTH)
		if i==2:
			band(0.,0.,.83,.2,.61,IRON,METAL)
			for x in [-.45,.45]:band(x,.2,.83,.12,.29,BRONZE,METAL)
			if side==1:band(0.,-.28,.83,.12,.39,BRASS,METAL)
		elif i==0 and (n>=4 or side==1):
			for j in (2 if n==6 or side==1 else int(n==5)):
				for a in 8:
					var p:=Vector2.from_angle(a*.31+PI*j)*.34
					band(p.x,p.y,.83,.044,.035,ROSE if marked else SOOT,WOOD)
		elif i==4:
			for x in [-.61,.61]:rod(Vector3(x,.89,-.46),Vector3(x,.89,.46),.076,BRASS,METAL)
			for j in 4:
				var x:float=-.42+.21*j+(.21 if j==3 else 0.)
				box(x,.84,0.,.057,.04,.35,SOOT,WOOD)
				band(x,.27,.84,.068,.04,ROSE,CLOTH)
		elif i==1:
			# The ink on the open file reads IV, VI or IX even after a reload.
			var number:=n if n in [1,2,3] else 2
			box(-.26 if number!=2 else .26,.84,0.,.065,.04,.5,SOOT,WOOD)
			var x:=.09 if number!=2 else -.09
			for sign_x in [-1.,1.]:
				var foot:float=x-.18*sign_x if number==3 else x
				rod(Vector3(x+.18*sign_x,.85,-.25),Vector3(foot,.85,.25),.035,SOOT,WOOD)
			band(.46,.24,.84,.103,.05,ROSE,CLOTH)
		else:
			for j in 2:
				var x:float=(j-.5)*.57
				for a in 4:box(x,.83,-.23+.11*a,.4,.02,.045,SOOT,WOOD)
				if side==0 or j==0:band(x,.26,.84,.088,.052,ROSE,CLOTH)
		return finish()
