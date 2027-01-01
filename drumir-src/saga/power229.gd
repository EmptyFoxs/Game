extends RefCounted

const ID:=229
const REGION:=12
const KEY:=916
const TRACE:=917
const SITES:=["power229_rotor","power229_race","power229_coin"]
const PLATE:=Vector2(0.,.52)
const AFTER:=[
	"Маховик гудит. На плите под жилой проступила буква Ч.",
	"Струя крутит турбину. В воде отражается чей-то росчерк."
]
const SIGNS:=[
	"Перемычка из обрезков держится. Талисман остался у Авося.",
	"На медном ободке виден год чеканки. Авось забрал сердцевину."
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
	if s.tracing:return [
		"В кузнице найди медную монету Авося на верстаке.",
		"Слева возьми обрезки провода или справа положи монету под пресс.",
		"Закрепи медный провод на левом штифте.",
		"Натяни провод на правый штифт. Монета останется целой.",
		"Выбей сердцевину, когда пуансон опустится к монете."
	][stage(s,TRACE)]
	if not room(s.g.locals) or not s.g.locals.done("secret"):return "В шахте открой решётку у распределителя."
	return [
		"Осмотри колесо распределителя.",
		"Запусти маховик вручную или отведи воду из желоба.",
		"Обойди маховик по кругу. Прямой путь через ось гасит разгон.",
		"Включи сцепление, чтобы зарядить накопитель.",
		"Нажми на плиту перед желобом. Перекрой воду на золотой полосе.",
		"Включи турбину у распределителя."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return "forge" if s.tracing else "dungeon"
	if s.tracing:return SITES[2] if l.kind=="forge" else "exit"
	if not room(l):return "exit"
	if not l.done("secret"):return "secret"
	return SITES[int(stage(s)==4)]

static func title(i:int,n:int,side:int)->String:
	if i==0:
		if side>=0:return "Турбина" if side else "Сцепление"
		return ["Распределитель","За рукоять","По кругу","Сцепление","За рукоять","Пустить воду"][n]
	if i==1:return "На плиту" if n==4 else "Водовод"
	if side>=0:return "Ободок" if side else "Провод"
	return ["Монета","За провод","Левый штифт","Правый штифт","Жди пресс"][n]

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var forge:bool=l.kind=="forge"
	if not forge and not room(l):return
	var s=l.g.saga
	var k:=TRACE if forge else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=live(s) and k==job(s)
	var points:Array[Vector2]=[]
	for i in (range(2,3) if forge else range(2)):
		var key:String=SITES[i]
		if not active and (side<0 or i==1):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=Vector2(-2.15,.17)
			if not forge:
				if points.is_empty():points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.data.start],SITES)
				if points.size()!=2:return
				p=points[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if forge else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.cast_shadow=node.cast_shadow
			tool.material_override=node.material_override
			node.add_child(tool)
			l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
		var a:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if a.state==mark:continue
		a.state=mark
		a.title=title(i,n,side)
		a.node.mesh=Art.new().build(i,n,side)
		a.tool.mesh=Art.new().moving(i,n)
		a.tool.position=Vector3.ZERO
		a.tool.rotation=Vector3.ZERO
		a.tool.visible=i==0 or i==1 or (side<0 and n>=2)
		a.ready=false
		a.level=0.
		a.last=Vector2.ZERO
		a.turn=0.

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var i:=2 if s.tracing else int(n==4)
	if not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-a.pos
	if i==0 and n==2:
		if not a.ready:
			# Require a continuous orbit. Reversing direction unwinds the spring.
			if d.length()<.27 or d.length()>1.12:
				a.turn=0.
				a.last=Vector2.ZERO
			else:
				if a.last!=Vector2.ZERO:
					var angle:float=a.last.angle_to(d)
					a.turn=a.turn+angle if absf(angle)<.66 else 0.
				a.last=d
			a.ready=absf(a.turn)>=5.68
		a.tool.rotation.y=-a.turn
		a.title="Зафиксировать" if a.ready else "Разгон %d%%"%int(100.*absf(a.turn)/5.68)
	elif i==1:
		var on_plate:=d.distance_to(PLATE)<.32
		a.level=clampf(a.level+dt*(.58 if on_plate else -.47),0.,1.)
		a.tool.position.y=.72*a.level
		a.ready=a.level>=.53 and a.level<=.87
		a.title="Перекрыть" if a.ready else "Отойди" if a.level>.87 else "Набирается" if on_plate else "На плиту"
	elif i==2:
		if n==1:a.title="Под пресс" if d.x>.25 else "За провод"
		if n in [2,3]:
			a.ready=d.distance_to(Vector2.RIGHT*(.62 if n==3 else -.62))<.35
			a.tool.position.x=clampf(d.x,-.62,.62)
			a.title="Закрепить" if a.ready else title(i,n,-1)
		if n==4:
			a.level=fmod(a.level+dt,2.8)
			a.tool.position.y=.34*(1.+cos(TAU*a.level/2.8))
			a.ready=a.tool.position.y<.091
			a.title="Выбить!" if a.ready else "Жди пресс"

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
	if k==KEY:s.signal_event("secret",REGION,"")
	else:s.signal_event("room",REGION,"forge")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i==2 and l.kind!="forge") or (i!=2 and not room(l)):return
	var s=l.g.saga
	var side:=result(s,TRACE if i==2 else KEY)
	if side>=0:
		l.g.note(SIGNS[side] if i==2 else AFTER[side],6.)
		return
	if not live(s) or s.tracing!=(i==2):return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,job(s))
	if i==2:
		if n==0:advance(l,1)
		elif n==1:advance(l,4 if l._pos().x-a.pos.x>.25 else 2)
		elif n==2 and a.ready:advance(l,3)
		elif n in [3,4] and a.ready:finish_job(l,int(n==4))
		else:l.g.note(hint(s),6.)
	elif not l.done("secret"):l.g.note(hint(s),6.)
	elif i==0 and not n:advance(l,1)
	elif i==0 and n in [1,4]:advance(l,2)
	elif i==0 and n==2 and a.ready:advance(l,3)
	elif i==1 and n in [1,2]:advance(l,4)
	elif i==1 and n==4 and a.ready:advance(l,5)
	elif i==0 and n in [3,5]:finish_job(l,int(n==5))
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int,n:int)->Mesh:
		if not i:
			for j in 6:
				var ray:=X.rotated(U,TAU*j/6.)
				rod(U*.89,ray*.45+U*.89,.032,BRASS,METAL)
				rod(ray*.45+U*.89,ray.rotated(U,TAU/6.)*.45+U*.89,.055,BRONZE,METAL)
			rod(X*.42+U*.89,X*.42+U*1.19,.053,IVORY,WOOD)
		elif i==1:box(0.,.26,-.36,.77,.13,.4,WATER_BLUE,GLASS)
		elif n==4:band(0.,-.39,.82,.16,.33,IRON,METAL)
		else:band(0.,-.39,1.03,.135,.08,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		if not i:
			band(0.,0.,.0,.39,.61,STONE_GREY,STONE)
			band(0.,0.,.61,.52,.14,IRON,METAL)
			band(0.,0.,.75,.1,.23,BRASS,METAL)
			if n==2:
				for j in 12:band(.63*sin(j*PI/6.),.63*cos(j*PI/6.),.04,.07,.04,IVORY,LIGHT)
			if side>=0:
				jewel(0.,1.09,0.,.14,IVORY,LIGHT)
				if side:rod(-X*.78+U*.51,U*.51,.15,WATER_BLUE,METAL)
				else:band(0.,0.,.45,.44,.11,BRASS,METAL)
		elif i==1:
			box(0.,.12,-.36,1.04,.24,.67,BEAM,WOOD)
			for d:float in S:
				box(.45*d,.69,-.36,.1,.98,.67,OAK,WOOD)
				box(.45*d,.76,-.36,.12,.24,.7,BRASS,METAL)
			band(0.,.52,.04,.22,.05,BRASS,METAL)
		else:
			box(0.,.36,-.39,1.55,.72,.65,OAK,WOOD)
			for d:float in S:band(.62*d,-.39,.72,.085,.32,IRON,METAL)
			if n==3 or side==0:band(-.62,-.39,1.03,.135,.08,BRASS,METAL)
			if side==0:rod(-X*.62-Z*.39+U*1.07,X*.62-Z*.39+U*1.07,.04,BRASS,METAL)
			if side==1:band(.62,-.39,1.03,.135,.08,BRASS,METAL)
			band(0.,-.39,.72,.17 if side!=1 else .105,.07,BRASS,METAL)
			if side<0 and n in [1,2,3]:band(.62 if n==3 or n==1 else -.62,0.,.04,.16,.04,IVORY,LIGHT)
		return finish()
