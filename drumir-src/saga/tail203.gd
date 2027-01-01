extends RefCounted

const ID:=203
const REGION:=7
const KEY:=812
const TRACE:=813
const STANDS:=["tail203_west","tail203_east","tail203_pen"]
const SITES:=["tail203_stone","tail203_cord","tail203_beat"]
const PLACES:=[Vector2(14.,286.),Vector2(21.,286.),Vector2(17.5,280.)]
const CROSS:=Vector2(17.5,286.)
const AFTER:=[
	"Обе сети сомкнулись. Кормчий донёс отставшего мальчика до стены.",
	"Стая ушла за приманкой в загон. Дети миновали развилку без потерь."
]
const SIGNS:=[
	"На камне две зарубки под детский шаг. Ловцы дольше держат сеть открытой.",
	"Барабан отбивает шаг младшего. По этому ритму дозор выманит стаю к перекрёстку."
]

# Main 1 and 2 are independent nets, 3 means both are closed.
# 4 take bait, 5 draw the pair together, 6 lead them, 7 shut the pen.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=6))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:
		return ["У пограничного камня возьми мерный шнур или задай ритм барабану.",
			"На шнуре один узел. Для детского шага завяжи второй или проверь мерку у камня.",
			"Два узла на шнуре. У камня наложи их на отпечатки сапог.",
			"Три узла слишком широко. Развяжи их или сверь шаг у камня.",
			"Ударь, когда колотушка коснётся кожи.",
			"Пропусти взмах и поймай следующий удар барабана.",
			"Вернись к камню. Отметь шаг замыкающего."][stage(s,TRACE)]
	return ["Обойди ворота с юга. На востоке захлопни сети над зверями или возьми мясо у загона.",
		"Западная сеть закрыта. Жди прыжка у восточной.",
		"Восточная сеть закрыта. Жди прыжка у западной.",
		"Звери пойманы. Отвяжи заграждение у загона к северу.",
		"С мясом выйди между двумя сетями. Стой у вешки, пока стая не сбежится.",
		"Подожди между сетями, пока оба зверя не подойдут.",
		"Веди зверей прямо на север к загону. Не отрывайся и не сворачивай.",
		"Звери в загоне. Опусти решётку."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if not s.tracing or l.kind!="city":return "exit"
	return SITES[[1,1,0,1,2,2,0][stage(s,TRACE)]]

static func target(w)->Vector2:
	return [PLACES[0],PLACES[1],PLACES[0],PLACES[2],CROSS,CROSS,PLACES[2],PLACES[2]][stage(w.g.saga)]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for i in 3:
		w.spawn_site(k,{"key":STANDS[i],"kind":"tail203","title":"Хвост обоза","pos":PLACES[i],"job":i})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,it:Dictionary,node:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,node,"Stockade")
	if it.job==2:return
	it.beast=art.piece(w,node,"Hunter")
	it.beast.mesh=Art.new().hunter()
	it.net=art.piece(w,node,"Net")
	it.net.mesh=Art.new().net()
	it.time=w.travel_time
	it.phase=it.job*PI*.5
	it.inside=false

static func refresh(s,it:Dictionary):
	var n:=stage(s)
	var side:=result(s,KEY)
	var mark:=n+10*(side+1)
	if it.get("mark",-1)==mark:return
	it.mark=mark
	var i:int=it.job
	it.node.get_node("Stockade").mesh=Art.new().stockade(i,n,side)
	if i==2:
		it.title="Путь свободен" if side>=0 else ["Взять мясо","Загон","Загон","Снять заслон","Вернуть мясо","Загон","Замани обоих","Опустить решётку"][n]
		return
	var caught:=side==0 or (n<=3 and (n&(1<<i))!=0)
	it.title="В сети" if caught else ("Пустая сеть" if side==1 or n>3 else "Ждать прыжка")
	it.net.position.y=.08 if caught else 1.84
	it.beast.position=Vector3.ZERO
	it.beast.rotation.y=0.
	if n in [5,6,7] or side==1:
		var point:Vector2=PLACES[2] if n==7 or side==1 else CROSS
		it.beast.position=Vector3(point.x-it.pos.x+(-.63 if i==0 else .63),0.,point.y-it.pos.y+.46)
		it.beast.rotation.y=PI
		if n==5:it.beast.position.x*=.35

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:=result(s,TRACE)
	if side<0 and (not applies(s) or not s.active):return
	var n:=stage(s,TRACE)
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=s.witness.Refuge185.place(l,3+i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":p}
			if i==2:
				var stick:=MeshInstance3D.new()
				stick.material_override=node.material_override
				stick.cast_shadow=node.cast_shadow
				stick.position.y=1.11
				stick.mesh=Art.new().mallet()
				node.add_child(stick)
				l.sites[key].stick=stick
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.get("mark",-1)==mark:continue
		it.mark=mark
		it.title=["Камень","Мерный шнур","Барабан"][i] if side>=0 else ["Сверить шаг","Завязать узел" if n!=3 else "Развязать узлы","Задать ритм"][i]
		it.node.mesh=Art.new().town(i,n,side)
		if i==2:
			it.phase=0.
			it.hit=false
			it.stick.rotation.z=1.05

static func change(g,k:int,n:int,side:=-1):
	var s=g.saga
	var line:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"field" if k==KEY else "city",side]
		line=(AFTER if k==KEY else SIGNS)[side]
		s.signal_event("kill" if k==KEY else "landmark",REGION,"")
		g.trail.speech.say(g.trail,line,"Череп")
	else:
		if n:s.witness.progress[k]=n
		else:s.witness.progress.erase(k)
		line=hint(s)
	if k==KEY:g.wild.refresh()
	else:install_local(g.locals)
	g.note(line,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or not l.sites.has(SITES[2]):return
	var s=l.g.saga
	if not live(s) or not s.tracing or stage(s,TRACE) not in [4,5]:return
	var it:Dictionary=l.sites[SITES[2]]
	it.phase=fmod(it.phase+dt,1.8)
	it.stick.rotation.z=.55+.55*cos(TAU*it.phase/1.8)
	it.hit=it.stick.rotation.z<.22
	it.title="Ударить!" if it.hit else "Ждать удара"

static func tick(w,p):
	if not p is Vector2 or not w.active or w.g.page!="" or w.g.hp<=0.:return
	var s=w.g.saga
	if not live(s) or s.tracing or not w.objs.has_all(STANDS):return
	var n:=stage(s)
	if n==4:
		if p.distance_to(CROSS)<.91:change(w.g,KEY,6 if result(s,TRACE)==1 else 5)
		return
	if n in [5,6] and (absf(p.x-CROSS.x)>1.45 or p.y>CROSS.y+1.45 or p.y<PLACES[2].y-1.56 or (n==5 and p.distance_to(CROSS)>1.32)):
		change(w.g,KEY,4)
		w.g.note("Звери потеряли след мяса. Встань у вешки ещё раз.",5.)
		return
	var together:=true
	for i in 2:
		var it:Dictionary=w.objs[STANDS[i]]
		var dt:=clampf(w.travel_time-it.time,0.,.1)
		it.time=w.travel_time
		if n<3 and not (n&(1<<i)):
			it.phase=fmod(it.phase+dt,3.)
			var z:float=1.74*cos(it.phase*TAU/3.)
			it.beast.position=Vector3(0.,.28*absf(z),z)
			it.beast.rotation.y=PI if it.phase<1.5 else 0.
			it.inside=absf(z)<(.99 if result(s,TRACE)==0 else .72)
			it.title="Сбросить сеть!" if it.inside else "Ждать прыжка"
		elif n in [5,6]:
			var z:float=(CROSS.y if n==5 else maxf(PLACES[2].y,p.y))-it.pos.y+.46
			var goal:=Vector3(CROSS.x-it.pos.x+(-.63 if i==0 else .63),0.,z)
			it.beast.position=it.beast.position.move_toward(goal,dt*4.5)
			if it.beast.position.distance_to(goal)>.16:together=false
	if n==5 and together:change(w.g,KEY,6)
	elif n==6 and together and p.distance_to(PLACES[2])<.8:change(w.g,KEY,7)

static func use(w,it):
	if not w.active or w.g.hp<=0.:return
	var s=w.g.saga
	if it is String:
		if w.kind!="city" or w.region!=REGION or not w.near(it) or w.danger():return
		if result(s,TRACE)>=0:
			w.g.note(SIGNS[result(s,TRACE)],5.)
			return
		if not live(s) or not s.tracing:return
		var t:=stage(s,TRACE)
		match SITES.find(it):
			0:
				if t in [2,6]:change(w.g,TRACE,0,int(t==6))
				else:w.g.note(hint(s),5.)
			1:change(w.g,TRACE,t+1 if t in [1,2] else 1)
			2:
				if t in [4,5]:
					if w.sites[it].hit:change(w.g,TRACE,t+1)
					else:w.g.note(hint(s),5.)
				elif t!=6:change(w.g,TRACE,4)
		return
	if w.pos().distance_to(it.pos)>w.DIST:return
	if result(s,KEY)>=0:
		w.g.note(AFTER[result(s,KEY)],5.)
		return
	if not live(s) or s.tracing:return
	var n:=stage(s)
	if it.job==2:
		if n==3 or n==7:change(w.g,KEY,0,int(n==7))
		elif n in [0,4]:change(w.g,KEY,4-n)
		else:w.g.note(hint(s),5.)
	elif n<3 and it.inside and not (n&(1<<int(it.job))):
		change(w.g,KEY,n|(1<<int(it.job)))
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func hunter()->Mesh:
		stone(U*.67,Vector3(.31,.37,.72),Color("83503b"),CLOTH,10)
		stone(U*.92+Z*.61,Vector3(.31,.31,.28),Color("4b363a"),CLOTH,8)
		for d:float in S:
			jewel(.14*d,1.,.84,.06,FIRE,LIGHT)
			rod(Vector3(d*.18,1.1,.54),Vector3(d*.26,1.41,.44),.14,IRON,CLOTH,6,.024)
			for v:float in S:rod(Vector3(d*.19,.68,v*.38),Vector3(d*.29,.075,v*.52),.12,BEAM,CLOTH,6,.066)
		rod(-Z*.57+U*.72,-Z*1.21+U*1.16,.11,BEAM,CLOTH,6,.04)
		return finish()

	func net()->Mesh:
		for i in 7:
			var a:float=(i-3)*.32
			rod(Vector3(a,1.29,-1.),Vector3(a,1.29,1.),.025,IVORY,CLOTH)
			rod(Vector3(-1.,1.29,a),Vector3(1.,1.29,a),.025,IVORY,CLOTH)
			for d:float in S:
				rod(Vector3(d,1.29,a),Vector3(d,.06,a),.024,IVORY,CLOTH)
		return finish()

	func stockade(i:int,n:int,side:int)->Mesh:
		if i<2:
			for d:float in S:
				band(d*1.13,0.,0.,.088,3.36,OAK,WOOD)
				band(d*1.13,0.,3.36,.11,.16,BRASS,METAL)
			if n==4 and i==0:
				band(3.5,0.,0.,.09,1.62,OAK,WOOD)
				flag(3.86,1.6,0.,.72,.43,ROSE)
			return finish()
		for d:float in S:
			for t in 8:
				box(d*1.56,.62,(t-3.5)*.41,.18,1.3,.27,OAK,WOOD)
				box((t-3.5)*.41,.62,-1.6,.27,1.3,.18,OAK,WOOD)
			box(d*1.56,.94,0.,.17,.17,3.41,BEAM,WOOD)
		if side==1:
			for t in 8:box((t-3.5)*.41,.62,1.6,.27,1.3,.18,IRON,METAL)
		if side==0:flag(.24,1.84,-1.6,.84,.49,IVORY)
		if n<4 and side<0:stone(U*.33,Vector3(.57,.32,.41),ROSE,CLOTH,8)
		return finish()

	func mallet()->Mesh:
		rod(Vector3.ZERO,X*.57,.047,OAK,WOOD)
		stone(X*.59,Vector3.ONE*.11,IVORY,CLOTH,8)
		return finish()

	func town(i:int,n:int,side:int)->Mesh:
		if i==2:
			band(0.,0.,.01,.64,.89,OAK,WOOD)
			band(0.,0.,.9,.68,.079,IVORY,CLOTH)
			band(0.,0.,.77,.68,.1,BRASS,METAL)
		elif i==1:
			for d:float in S:band(.74*d,0.,0.,.081,1.42,BEAM,WOOD)
			rod(-X*.74+U*1.2,X*.74+U*1.2,.048,IVORY,CLOTH)
			for j in (2 if side==0 else (n if n<4 else 0)):jewel(.39*(j-1),1.2,0.,.118,ROSE,CLOTH)
		else:
			stone(U*.74,Vector3(.51,.93,.39),IRON,STONE,10)
			if side==0:
				for j in 2:box(0.,1.28-.4*j,.34,.58,.079,.064,BRASS,METAL)
			if side==1:flag(.46,1.92,.06,.78,.48,ROSE)
		return finish()
