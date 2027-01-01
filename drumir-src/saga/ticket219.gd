extends RefCounted

const ID:=219
const REGION:=8
const KEY:=876
const TRACE:=877
const SITES:=["ticket219_cart","ticket219_stump","ticket219_ford","ticket219_oak","ticket219_stub","ticket219_press","ticket219_soot"]
const AFTER:=[
	"Под дубом белеет билет. Спуск к броду видно и в сумерках.",
	"Стрелку к привалу можно нащупать на глиняном слепке."
]
const SIGNS:=[
	"Корешки сошлись. В списке Бэрримора снова есть Умка.",
	"На оттиске три чашки. Бэрримор оставил кружку для Умки."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if not room(l) or not l.done("chest"):return "На первом ярусе под Диким лесом открой багажный сундук."
		return [
			"Поищи второй корешок среди бирок у сундука.",
			"Приложи корешок к угольнику или припудри его сажей.",
			"Прижми створку, когда два края встанут под прямым углом.",
			"На столе с бирками приложи сгиб к левой и правой прорезям.",
			"Края совмещены. Сними оттиск с бирок."
		][stage(s,TRACE)]
	return [
		"Загляни под тележку. Мимин свил гнездо из билетов.",
		"Протри билет на пне или возьми у брода комок глины.",
		"Смой пыль на мелководье. Подержи билет в синем круге.",
		"Стрелка на билете указывает влево. Закрепи его слева от дуба.",
		"На пне выжми слепок. Стой на медной метке до упора.",
		"На слепке стрелка смотрит вправо. Поставь его справа от дуба."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if not s.tracing:return SITES[[0,1,2,3,1,3][stage(s)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[4,5,5,4,4][stage(s,TRACE)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Гнездо","Пень","Брод","Билет" if side==0 else "Стрелка","Корешок" if side==0 else "Три чашки","Угольник","Сажа"][i]
	match i:
		0:return "Взять билет" if n==0 else "Тележка"
		1:return "Протереть" if n==1 else "Дави на глину" if n==4 else "Пень"
		2:return "Взять глину" if n==1 else "Промой билет" if n==2 else "Брод"
		3:return "Слева от дуба" if n==3 else "Справа от дуба" if n==5 else "Дуб"
		4:return ["Взять корешок","Бирки","Бирки","Сведи края","Снять оттиск"][n]
		5:return "Уложить сгиб" if n==1 else "Жди угла" if n==2 else "Угольник"
		_:return "Взять сажу" if n in [1,2] else "Сажа"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	var points:Array=[]
	if k==TRACE and active and not l.sites.has_all(SITES.slice(4)):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos],SITES)
		if points.size()!=3:return
	for i in ([3,1,2,0] if k==KEY else [4,5,6]):
		var key:String=SITES[i]
		if not active:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,1,2,4][i]) if k==KEY else points[i-4]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==KEY else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [1,2,5]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().part(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.ready=false
		it.edge=0
		if i==1:it.part.visible=n==4
		if i==2:it.part.visible=n==2
		if i==5:
			it.part.visible=n==2 or side==0
			it.part.rotation.y=PI*.5 if side==0 else 0.

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing:
		if not room(l) or not l.sites.has(SITES[4]):return
		if n==2:
			var hinge:Dictionary=l.sites[SITES[5]]
			hinge.age=fmod(hinge.age+dt,4.)
			hinge.part.rotation.y=PI*.5*(1.-cos(TAU*hinge.age/4.))
			hinge.ready=absf(hinge.part.rotation.y-PI*.5)<.31
			hinge.title="Прижать!" if hinge.ready else "Жди угла"
		elif n==3:
			var desk:Dictionary=l.sites[SITES[4]]
			var offset:Vector2=l._pos()-desk.pos
			for direction in [-1,1]:
				if offset.distance_to(Vector2.RIGHT*.47*direction)<.24:desk.edge|=1 if direction<0 else 2
			desk.title=["Сведи края","Ещё справа","Ещё слева","Прижать лист"][desk.edge]
		return
	if l.kind!="city" or not l.sites.has(SITES[0]):return
	if n in [2,4]:
		var i:=2 if n==2 else 1
		var bench:Dictionary=l.sites[SITES[i]]
		var pad:=Vector2.DOWN*.51 if n==2 else Vector2.LEFT*.51
		var weight:bool=l._pos().distance_to(bench.pos+pad)<.285
		bench.age=minf(bench.age+dt,1.25) if weight else 0.
		bench.part.position.y=(1.25-bench.age)*.34
		bench.ready=bench.age>=1.25
		bench.title=("Достать билет" if n==2 else "Снять слепок") if bench.ready else title(i,n,-1)
	elif n in [3,5]:
		var oak:Dictionary=l.sites[SITES[3]]
		oak.ready=l._pos().distance_to(oak.pos+Vector2.RIGHT*(-.87 if n==3 else .87))<.36
		oak.title="Оставить знак" if oak.ready else title(3,n,-1)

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
	s.signal_event("city" if k==KEY else "chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Бэрримор")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i<4 and l.kind!="city") or (i>=4 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<4 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	if k==TRACE and not l.done("chest"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if i==0 and n==0:advance(l,1)
	elif i==1 and n==1:advance(l,2)
	elif i==2 and n==2 and l.sites[key].ready:advance(l,3)
	elif i==2 and n==1:advance(l,4)
	elif i==1 and n==4 and l.sites[key].ready:advance(l,5)
	elif i==3 and n in [3,5] and l.sites[key].ready:finish_job(l,0 if n==3 else 1)
	elif i==4 and n==0:advance(l,1)
	elif i==5 and n==1:advance(l,2)
	elif i==5 and n==2 and l.sites[key].ready:finish_job(l,0)
	elif i==6 and n in [1,2]:advance(l,3)
	elif i==4 and n==3 and l.sites[key].edge==3:advance(l,4)
	elif i==4 and n==4:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func part(i:int)->Mesh:
		rng.seed=21900+i
		if i==1:
			band(0.,0.,.7,.34,.12,ROSE,CLOTH)
			box(0.,.91,0.,.73,.14,.51,BEAM,WOOD)
		elif i==2:box(0.,.19,0.,.56,.053,.32,IVORY,CLOTH)
		else:box(.34,.86,0.,.74,.06,.14,IVORY,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2190+i
		match i:
			0:
				box(0.,.61,0.,1.48,.16,.88,OAK,WOOD)
				for d:float in S:
					box(0.,.88,d*.42,1.4,.38,.08,BEAM,WOOD)
					rod(Z*.35*d+U*.39,Z*.58*d+U*.39,.38,OAK,WOOD,12)
					jewel(0.,.39,.59*d,.12,BRASS)
				if not n and side<0:
					for j in 5:box(.14*j-.4,.7+.06*j,0.,.46,.05,.31,IVORY,CLOTH)
			1:
				ring(0.,0.,0.,.54,.72,.37,BEAM,WOOD)
				band(0.,0.,.68,.34,.059,OAK,WOOD)
				if n==4:band(-.51,0.,.05,.23,.042,BRASS,METAL)
			2:
				band(0.,0.,.032,.71,.11,WATER_BLUE,GLASS)
				for j in 7:stone(Vector3(.58*sin(j),.13,-.51*absf(cos(j))),Vector3(.21,.18,.17),STONE_GREY,STONE,8)
				if n==2:band(0.,.51,.14,.23,.052,WATER_BLUE,GLASS)
			3:
				rod(Vector3.ZERO,U*1.96,.26,BEAM,WOOD,9,.17)
				for d:float in S:
					rod(Vector3.ZERO,X*d*.67+Z*.17,.18,BEAM,WOOD,7,.033)
					rod(U*.84,U*1.86+X*.68*d,.13,OAK,WOOD)
					for j in 4:stone(U*(2.+.38*sin(j))+X*d*(.16+j*.19),Vector3(.56,.46,.57),vary(PINE,.87,1.37),CLOTH,8)
					if n in [3,5]:band(.87*d,0.,.035,.29,.065,BRASS,METAL)
				if side>=0:
					var x:=-.82 if side==0 else .82
					rod(X*x,X*x+U*1.23,.063,BEAM,WOOD)
					box(x,1.,0.,.67,.45,.081,IVORY if side==0 else ROSE,CLOTH)
					for d:float in S:rod(Vector3(x-.21*signf(x),1.+.15*d,.059),Vector3(x+.22*signf(x),1.,.059),.042,SOOT,CLOTH)
			4:
				box(0.,.34,0.,1.24,.68,.67,OAK,WOOD)
				box(0.,.72,0.,1.06,.052,.53,IVORY,CLOTH)
				for d:float in S:box(.47*d,.76,0.,.07,.066,.53,SOOT,METAL)
				if side==1 or n==4:
					for j in 3:band(.25*(j-1),0.,.77,.095,.055,SOOT,CLOTH)
			5:
				box(0.,.36,0.,1.4,.73,1.42,BEAM,WOOD)
				box(-.33,.78,0.,.69,.053,.14,BRASS,METAL)
				box(0.,.78,-.36,.14,.053,.69,WATER_BLUE,GLASS)
				jewel(0.,.89,0.,.092,BRASS)
			6:
				ring(0.,0.,0.,.42,.46,.49,STONE_GREY,STONE)
				for j in 7:stone(Vector3(.28*sin(j),.46,.28*cos(j)),Vector3(.2,.15,.18),SOOT,STONE,8)
		return finish()
