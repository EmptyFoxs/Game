extends RefCounted

const ID:=241
const REGION:=34
const KEY:=964
const TRACE:=965
const SITES:=["bear241_paws","bear241_sleeve","bear241_moss"]
const PAWS:=[Vector2(-.66,.35),Vector2(0.,-.42),Vector2(.66,.35)]
const AFTER:=[
	"Красная лапа легла точно в последний след. Гумунгус вспомнил, кто ходил с ним за мёдом.",
	"Узнав запах рукава, Гумунгус ткнулся носом в ладонь Лаита. На манжете осталась красная шерсть."
]
const SIGNS:=[
	"На мокром мху заблестела капля мёда. Таким мёдом пахло у самой берлоги.",
	"В гребне осталась шерсть Гамми. Длинные волокна тянутся к щели за кладкой."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Найди у стены Цитадели мох из воспоминаний Гумунгуса.",
		"Слева подставь мох под капель. Справа можно вычесать из него шерсть.",
		"Стой под капелью слева. Когда мох напитается, выжми его.",
		"Вытяни шерсть из шва. Веди гребень от стены прямо на себя и сними прядь."
	][stage(s,TRACE)]
	return [
		"Подойди к Гумунгусу и дай ему обнюхать ладонь.",
		"Повтори следы у горшка с мёдом или попроси у Лаита рукав.",
		"Наступи в следы от левого к дальнему и к правому. Оставь там медовую метку.",
		"Вернись к Гумунгусу. Дождись, пока ветер понесёт запах к нему, и протяни рукав.",
		"Позови Гумунгуса. Веди его обратно к мёду. У последнего следа дождись медведя и отдай горшок."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return SITES[2]
	if stage(s)==4 and l.sites.has(SITES[0]) and l.sites[SITES[0]].leading:return SITES[0]
	return SITES[0] if stage(s) in [1,2] else "companion"

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	# A gust changes the visitor's action only while the sleeve is in hand.
	if l.visitor=="Гумунгус" and l.sites.has("companion") and (not live(s) or s.tracing or stage(s)!=3):
		l.sites.companion.title=l.visitor
	for i in 3:
		var key:String=SITES[i]
		var k:=TRACE if i==2 else KEY
		var n:=stage(s,k)
		var side:=result(s,k)
		if not ((side>=0 and i in [2,side]) or (live(s) and k==job(s))):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,3,2][i])
			if not p.is_finite():continue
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
			l.sites[key]={"node":node,"pos":p,"key":key,"part":part,"state":-1}
			if i==1:l.sites[key].person=l.g.castbook.spawn(node,"Лаит",Vector2(-.65,-.42))
		var a:Dictionary=l.sites[key]
		var tag:=n+10*(side+1)
		if a.state==tag:continue
		a.state=tag
		a.node.mesh=Art.new().build(i,n,side)
		a.title=["Следы","Рукав Лаита","Мох"][i] if side<0 else ["Мёд","Лаит","Мёд во мху" if not side else "Шерсть"][i]
		a.leading=false
		a.age=0.
		a.count=0
		a.ready=false
		a.part.visible=side<0 and (n==[2,3,2][i] or (i==2 and n==3))
		if a.part.visible:
			a.part.mesh=Art.new().tool(i,n)
			a.part.position=Vector3.ZERO

# The mark survives travel. The call lasts for one walk in this district.
static func follow(l,dt:float):
	if l.visitor!="Гумунгус" or not l.sites.has_all(["companion",SITES[0]]):return
	var trail:Dictionary=l.sites[SITES[0]]
	if not trail.leading:return
	var bear:Dictionary=l.sites.companion
	var here:Vector2=bear.pos
	var goal:Vector2=trail.pos if l.near(SITES[0]) else l._pos()
	var gap:=here.distance_to(goal)
	trail.ready=gap<.36 and l.near(SITES[0])
	trail.title="Отдать мёд" if trail.ready else "Подожди"
	if gap<(.27 if l.near(SITES[0]) else 1.23):return
	if trail.last.distance_to(goal)>.52 or trail.path.is_empty():
		trail.path=Array(l.nav.plan(here,goal))
		trail.last=goal
	if trail.path.is_empty():return
	var point:Vector2=trail.path[0]
	var step:=here.move_toward(point,dt*3.65)
	bear.node.position=Vector3(step.x,0.,step.y)
	bear.node.rotation.y=atan2(point.x-here.x,point.y-here.y)
	bear.pos=step
	if step.distance_to(point)<.025:trail.path.pop_front()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n==4:
		follow(l,dt)
		return
	var i:=2 if s.tracing else n-2
	if n not in [2,3] or not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var p:Vector2=l._pos()-a.pos
	if i==0:
		if p.length()>1.3:a.count=0
		if a.count<3 and p.distance_to(PAWS[a.count])<.32:a.count+=1
		a.ready=a.count==3 and p.distance_to(PAWS[2])<.34
		var next:Vector2=PAWS[mini(a.count,2)]
		a.part.position=Vector3(next.x,.105,next.y)
		a.title=["К левому","К дальнему","К правому","Метка"][a.count]
	elif i==1 and l.visitor=="Гумунгус" and l.sites.has("companion"):
		var bear:Dictionary=l.sites.companion
		a.age=a.age+dt if l.near("companion",1.34) else 0.
		var wind:=sin(a.age*2.)
		a.part.global_position=l.g.hero.global_position+Vector3(.51,.94,.33+wind*.43)
		a.part.rotation.x=wind*.7
		a.ready=wind<-.42
		bear.title="Протянуть" if a.ready else "Жди ветра"
	elif i==2 and n==2:
		a.age=minf(a.age+dt,1.6) if p.distance_to(Vector2.LEFT*.61)<.36 else 0.
		a.ready=a.age>=1.6
		a.part.position=Vector3(-.61,1.45-fmod(a.age,.4)*2.4,-.24)
		a.part.scale=Vector3.ONE*(1.+a.age)
		a.title="Выжать" if a.ready else "К капели"
	elif i==2:
		if p.distance_to(Vector2.UP*.56)<.31:a.count=1
		if absf(p.x)>.36 or absf(p.y)>.91:a.count=0
		a.ready=a.count==1 and p.y>.31
		a.part.position=Vector3(0.,.72,clampf(p.y,-.56,.56) if a.count else -.56)
		a.title="Снять" if a.ready else "На себя" if a.count else "К шву"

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
	if k==KEY:
		l.sites.companion.title=l.visitor
		s.signal_event("meet",REGION,"Гумунгус")
	else:s.signal_event("gather",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func begin(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("companion") or l.visitor!="Гумунгус":return false
	var s=l.g.saga
	if not live(s) or s.tracing or l.danger() or l.g.hp<=0.:return false
	var n:=stage(s)
	if not n:advance(l,1)
	elif n==4 and l.sites.has(SITES[0]):
		var a:Dictionary=l.sites[SITES[0]]
		a.leading=true
		a.last=Vector2.INF
		a.path=[]
		l.g.note("Гумунгус идёт по следу. У горшка с мёдом подожди, пока он доберётся до метки.",6.)
	elif n==3 and l.sites.has(SITES[1]) and l.sites[SITES[1]].ready:finish_job(l,1)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.kind!="city" or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	if i==2:
		if not n:advance(l,1)
		elif a.ready:finish_job(l,n-2)
		else:
			var x:float=l._pos().x-a.pos.x
			if absf(x)>.35:advance(l,2 if x<0. else 3)
			else:l.g.note(hint(s),6.)
	elif n in [1,2,3] and n!=i+2:
		if l.visitor=="Гумунгус" and l.sites.has("companion"):l.sites.companion.title=l.visitor
		advance(l,i+2)
	elif i==0 and n==2 and a.ready:advance(l,4)
	elif i==0 and n==4 and a.leading:
		if a.ready:finish_job(l,0)
		else:l.g.note("Подожди. Гумунгус ещё ищет медовый след.",4.)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func tool(i:int,n:int)->Mesh:
		match i:
			0:
				ring(0.,0.,0.,.23,.036,.29,BRASS,METAL,16)
			1:
				box(0.,.0,.0,.26,.07,.69,Color("4c83bb"),CLOTH)
				for d:float in S:box(0.,.0,.27*d,.28,.084,.042,IVORY,CLOTH)
				rod(Vector3(-.11,.05,-.15),Vector3(0.,.05,-.27),.025,BRASS,CLOTH)
				rod(Vector3(.11,.05,-.15),Vector3(0.,.05,-.27),.025,BRASS,CLOTH)
			2:
				if n==2:jewel(0.,0.,0.,.064,Color("70dcff"),GLASS)
				else:
					box(0.,.0,.0,.55,.14,.082,BEAM,WOOD)
					for j in 7:box(.074*(j-3),-.12,.0,.026,.23,.037,IVORY,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=241+i
		match i:
			0:
				for j in 3:
					var p:Vector2=PAWS[j]
					var c:=Color("b44632") if side==0 else BRASS if n==4 else BEAM
					band(p.x,p.y,.015,.146,.042,c,CLOTH)
					for t in 4:
						var toe:=Vector2.from_angle(-PI*.5+.54*(t-1.5))*.212
						band(p.x+toe.x,p.y+toe.y,.02,.055,.046,c,CLOTH)
				band(.68,-.56,.0,.22,.35,OAK,WOOD)
				ring(.68,-.56,.35,.22,.48,.16,OAK,WOOD)
				band(.68,-.56,.48,.153,.035,BRASS,METAL)
				rod(Vector3(.68,.5,-.56),Vector3(.93,.81,-.56),.038,BEAM,WOOD)
				if side==0:stone(Vector3(.68,.54,-.56),Vector3(.23,.09,.15),IVORY,CLOTH,10)
			1:
				box(.43,.42,-.53,.14,.86,.18,BEAM,WOOD)
				box(.43,.86,-.53,.78,.11,.23,OAK,WOOD)
				if n!=3:
					box(.43,.71,-.38,.35,.53,.12,Color("4c83bb"),CLOTH)
					box(.43,.47,-.38,.39,.1,.13,IVORY,CLOTH)
					if side==1:
						for j in 5:rod(Vector3(.31+.055*j,.45,-.31),Vector3(.38+.055*j,.53,-.31),.021,Color("b44632"),CLOTH)
			2:
				for row in 4:
					for col in 3:box(.59*(col-1),.18+.36*row,-.72,.57,.34,.32,STONE_GREY if row%2 else IRON,STONE)
				for j in 11:
					stone(Vector3(-.8+.16*j,.48+.14*sin(j),-.48),Vector3(.19,.23,.14),Color("6a8c42") if j%2 else Color("476737"),CLOTH,9)
				rod(Vector3(-.61,1.39,-.68),Vector3(-.61,1.39,-.21),.078,IRON,METAL)
				if side==0:
					for j in 3:jewel(-.62+.126*j,.51+.076*j,-.3,.095,BRASS,GLASS)
				elif side==1 or n in [0,1]:
					for j in 5:rod(Vector3(.38+.042*j,.69,-.34),Vector3(.67+.04*j,.97,-.52),.023,IVORY,CLOTH)
		return finish()
