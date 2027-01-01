extends RefCounted

const ID:=228
const REGION:=12
const KEY:=912
const TRACE:=913
const SITES:=["tribute228_envoy","tribute228_cheese","tribute228_cat","tribute228_lait","tribute228_fold","tribute228_frost"]
const AFTER:=[
	"Посланец делит сыр с караулом. Путь под плитой открыт.",
	"Кот спит в корзине. Посланец оставил карту обхода."
]
const SIGNS:=[
	"В письме просят сыр для детей. Лаит переписал просьбу.",
	"Чужой воск осыпался. Лаит сохранил печать Патриарха."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:return [
		"Найди Лаита у стола с обрывками письма.",
		"Собери письмо на диске или опусти обе печати в ледяную купель.",
		"Обойди диск. Прижми уголок, когда обе капли воска совпадут.",
		"Отнеси восстановленную просьбу Лаиту.",
		"Вынь печать, когда красный воск лопнет, а золотой ещё цел."
	][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l) or not l.done("chest"):return "Открой сундук с данью на первом ярусе рудников."
	return [
		"Раскрой дар посланца у сундука с данью.",
		"Отрежь посланцу сыр или отвлеки кота заводной мышью у корзины.",
		"Пройди по дуге от синей к золотой метке, не задевая сыр. Сними ломоть.",
		"Отдай ломоть посланцу Патриарха.",
		"Отойди на два шага, дай коту запрыгнуть за мышью и прикрой корзину."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[[3,4,4,3,5][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[0,1,1,0,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Посланец","Сыр","Корзина","Лаит","Просьба","Печать"][i]
	match i:
		0:return "Отдать сыр" if n==3 else "Принять дар" if not n else "Посланец"
		1:return "Взять нож" if n in [1,4] else "По дуге" if n==2 else "Сыр"
		2:return "Завести мышь" if n in [1,2] else "Отойди" if n==4 else "Корзина"
		3:return "Вернуть письмо" if n==3 else "Лаит"
		4:return "На диск" if n in [1,4] else "Диск"
		_:return "Охладить" if n in [1,2] else "Купель"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	if k==TRACE and (applies(s) and s.active or result(s,TRACE)>=0) and l.sites.has("companion") and l.visitor=="Лаит":
		if l.target=="companion":l.stop()
		l.sites.companion.node.hide()
		l.sites.companion.node.queue_free()
		l.sites.erase("companion")
		l.visitor=""
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	var points:Array=[]
	if k==KEY and active and not l.sites.has_all(SITES.slice(0,3)):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos],SITES)
		if points.size()!=3:return
	for j in 3:
		var i:=j if k==KEY else 3+j
		var key:String=SITES[i]
		if not active or (k==TRACE and side>=0 and i not in [3,4+side]):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,5,4][j]) if k==TRACE else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==TRACE else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==3:l.sites[key].person=l.g.castbook.spawn(node,"Лаит",Vector2(-.65,-.42))
			if i in [1,2,4,5]:
				var tool:=MeshInstance3D.new()
				tool.mesh=Art.new().tool(i)
				tool.material_override=node.material_override
				tool.cast_shadow=node.cast_shadow
				node.add_child(tool)
				l.sites[key].tool=tool
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.ready=false
		if i in [1,2,4,5]:
			it.tool.visible=side<0 and ((i in [1,4] and n==2) or (i in [2,5] and n==4))
			it.tool.position=Vector3.ZERO
			it.tool.rotation=Vector3.ZERO
			it.turn=-1.

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n not in [2,4] or (s.tracing and l.kind!="city") or (not s.tracing and not room(l)):return
	var i:=(4 if s.tracing else 1)+int(n==4)
	if not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var delta:Vector2=l._pos()-a.pos
	match i:
		1:
			# Move the knife through a half-circle. Reaching the end by
			# walking across the wheel loses the cut.
			var angle:=atan2(delta.y,-delta.x)
			if not a.ready:
				if delta.length()<.34 or delta.length()>1.08 or angle<-.33:a.turn=-1.
				elif angle<.37:a.turn=0.
				elif a.turn>=0. and absf(angle-a.turn)<.57:a.turn=angle
				a.ready=a.turn>2.72
			a.tool.rotation.y=maxf(0.,a.turn)
			a.title="Снять ломоть" if a.ready else "Веди нож" if a.turn>=0. else "К синей метке"
		2:
			if not a.ready:
				a.age=clampf(a.age+(dt if delta.length()>2.1 else -dt),0.,1.6)
				a.ready=a.age>=1.6
			var t:float=a.age/1.6
			a.tool.position=Vector3(.93*(1.-t),.84*sin(t*PI)+.17*t,0.)
			a.title="Прикрыть" if a.ready else "Отойди"
		4:
			a.tool.rotation.y=-delta.angle()
			a.ready=delta.normalized().dot(Vector2(-1.,-1.).normalized())>.96 and delta.length()>.52
			a.title="Склеить" if a.ready else "Сведи капли"
		5:
			a.age+=dt
			a.tool.position.y=-minf(a.age*.16,.43)
			a.ready=a.age>=1.34 and a.age<3.34
			a.tool.visible=a.age<1.34
			a.title="Достать!" if a.ready else "Воск стынет"
			if a.age>=3.34:
				advance(l,1)
				l.g.note("Обе печати остыли. Отогрей их в ладонях и повтори.",5.)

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
	if k==KEY:s.signal_event("chest",REGION,"")
	else:s.signal_event("meet",REGION,s.speaker())
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i>=3 and l.kind!="city") or (i<3 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	if k==KEY and not l.done("chest"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var j:=i%3
	if j==0 and n==0:advance(l,1)
	elif j==1 and n in [1,4]:advance(l,2)
	elif j==2 and n in [1,2]:advance(l,4)
	elif j==1 and n==2 and l.sites[key].ready:advance(l,3)
	elif j==0 and n==3:finish_job(l,0)
	elif j==2 and n==4 and l.sites[key].ready:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	const Cat=preload("res://saga/table220.gd")
	func tool(i:int)->Mesh:
		rng.seed=22800+i
		match i:
			1:
				box(-.26,.88,0.,.52,.23,.048,IVORY,METAL)
				rod(X*-.47+U*.95,X*-.72+U*.95,.056,IRON,METAL)
			2:return Cat.Art.new().part(0)
			4:
				box(.24,.94,0.,.46,.042,.21,IVORY,CLOTH)
				jewel(.48,.978,0.,.074,ROSE)
			5:jewel(-.14,1.08,0.,.153,ROSE)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2280+i
		match i:
			0:
				box(0.,.31,0.,1.12,.6,.69,BEAM,WOOD)
				stone(U*.88,Vector3(.32,.26,.27),STONE_GREY,CLOTH,10)
				stone(U*1.09+Z*.18,Vector3(.22,.19,.24),SOOT,CLOTH,10)
				for d:float in S:
					jewel(.16*d,1.26,.11,.113,STONE_GREY,CLOTH)
					jewel(.10*d,1.15,.379,.033,BRASS)
				jewel(0.,1.053,.41,.052,ROSE)
				stem([U*.82,-X*.44+U*.75,-X*.7+U*.46,-X*.65+U*.21],[.039,.031,.021,.012],ROSE,CLOTH,7)
				if side==0:box(.41,.73,0.,.3,.21,.36,FIRE,CLOTH)
				if side==1:box(.36,.66,.23,.39,.07,.5,IVORY,CLOTH)
			1:
				band(0.,0.,0.,.53,.55,OAK,WOOD)
				band(0.,0.,.55,.46,.24,FIRE,CLOTH)
				for d:float in S:band(d*.74,0.,.01,.12,.04,WATER_BLUE if d<0 else BRASS,LIGHT)
				for j in 9:
					var a:=j*PI/8.
					band(-.72*cos(a),.72*sin(a),.018,.049,.04,WATER_BLUE,LIGHT)
				if n==3 or side==0:box(0.,.798,.24,.24,.02,.44,BEAM,WOOD)
			2:
				ring(0.,0.,.02,.39,.53,.58,OAK,WOOD)
				band(0.,0.,.51,.58,.055,BRASS)
				if side==1:band(0.,0.,.58,.63,.08,BEAM,WOOD)
				else:
					stone(U*.46,Vector3(.23,.15,.13),IRON,METAL,8)
					rod(U*.5,U*.8,.029,BRASS,METAL)
					box(0.,.8,0.,.23,.04,.05,BRASS,METAL)
			3:
				box(0.,.4,0.,1.34,.8,.89,OAK,WOOD)
				if side!=1:
					for d:float in S:box((.246 if side==0 else .37)*d,.84,0.,.49,.064,.66,IVORY,CLOTH)
				jewel(0.,.904,.26,.11,BRASS if side==1 else ROSE)
			4:
				band(0.,0.,0.,.36,.75,OAK,WOOD)
				band(0.,0.,.75,.66,.11,IRON,METAL)
				box(.11,.89,-.21,.97,.04,.24,IVORY,CLOTH)
				jewel(-.34,.929,-.34,.088,ROSE)
				band(-.69,-.69,.02,.17,.022,BRASS,LIGHT)
			5:
				ring(0.,0.,.01,.41,.79,.63,IRON,METAL)
				band(0.,0.,.78,.59,.04,WATER_BLUE,GLASS)
				if side<0:jewel(.18,.86,0.,.12,BRASS)
		return finish()
