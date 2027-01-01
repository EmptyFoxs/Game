extends RefCounted

const ID:=222
const REGION:=34
const KEY:=888
const TRACE:=889
const SITES:=["door222_stairs","door222_pin","door222_ballast","door222_lilac","door222_line","door222_wax"]
const AFTER:=[
	"По ступеням несут свёртки в Канцелярию.",
	"Противовес держит лестницу. По тросу спускают тюки."
]
const SIGNS:=[
	"Сиреневый пропускает крылатых по одному вдоль перил.",
	"На слепке знак писаря. Сиреневый ждёт его у двери."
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
		"В городе встреть Сиреневого у дверцы Канцелярии.",
		"Направь очередь к перилам или подогрей сургуч с петли у жаровни.",
		"Уступи дорогу первому курьеру. Отойди от перил на три шага.",
		"У перил выпусти вслед за курьером остальных.",
		"Постой у жаровни до размягчения сургуча и сними оттиск."
	][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l) or not l.done("secret"):return "На первом ярусе открой решётку служебного входа."
	return [
		"Проверь крепление складной лестницы за решёткой.",
		"Возьми пробойник у колодки или подвесь груз к цепи.",
		"У лестницы выбей штифты у обеих опор в любом порядке.",
		"Выбей правый штифт у медной опоры.",
		"Выбей левый штифт у синей опоры.",
		"У лестницы подхвати цепь, когда груз поднимется к медной черте."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[[3,4,4,4,5][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("secret"):return "secret"
	return SITES[[0,1,0,0,0,0][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Ступени" if side==0 else "Подъёмник","Колодка","Цепь","Сиреневый","Очередь","Оттиск"][i]
	match i:
		0:return ["Осмотреть","Лестница","К опорам","К правой","К левой","Жди черты"][n]
		1:return "Пробойник" if n in [1,5] else "Колодка"
		2:return "Подвесить груз" if n in [1,2] else "Цепь"
		3:return "Сиреневый"
		4:return ["Перила","Направить","Отойди","Пропустить","Направить"][n]
		_:return "Греть сургуч" if n in [1,4] else "Жаровня"

# The clerk leaves his desk for the defence. Keep the result of the
# queue or the seal in place, but never spawn a second copy of him.
static func on_duty(s)->bool:
	return s.current()==238 and s.targets("siege",REGION)

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	if k==TRACE and not on_duty(s) and (applies(s) and s.active or result(s,TRACE)>=0) and l.sites.has("companion") and l.visitor=="Сиреневый":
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
		points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.data.start,l.sites.chest.pos],SITES)
		if points.size()!=3:return
	for j in 3:
		var i:=j if k==KEY else 3+j
		var key:String=SITES[i]
		if not active or (i==3 and on_duty(s)) or (k==TRACE and side>=0 and i not in [3,4+side]):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[3,5,4][j]) if k==TRACE else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==TRACE else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==3:l.sites[key].person=l.g.castbook.spawn(node,"Сиреневый",Vector2(-.65,-.42))
			if i in [0,4,5]:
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
		if i in [0,4,5]:
			it.tool.visible=(side<0 and ((i==0 and n==5) or (i==4 and n==2) or (i==5 and n==4)))
			it.tool.position=Vector3.ZERO

static func pin(l,p:Vector2,n:int)->int:
	if n in [2,4] and l._pos().distance_to(p+Vector2.LEFT*.5)<.26:return 3
	if n in [2,3] and l._pos().distance_to(p+Vector2.RIGHT*.5)<.26:return 4
	return 0

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing:
		if l.kind!="city" or n not in [2,4]:return
		var key:String=SITES[4 if n==2 else 5]
		if not l.sites.has(key):return
		var a:Dictionary=l.sites[key]
		if n==2:
			a.age=minf(1.,a.age+dt) if l._pos().distance_to(a.pos)>2.4 else 0.
			a.tool.position.x=1.6*a.age-.8
			if a.age>=1.:advance(l,3)
		else:
			a.age=minf(1.5,a.age+dt) if l.near(key) else 0.
			a.ready=a.age>=1.5
			a.tool.position.y=a.age*.25
			a.title="Снять оттиск" if a.ready else "Сургуч · %d%%"%int(a.age*100./1.5)
		return
	if not room(l) or not l.sites.has(SITES[0]):return
	var stair:Dictionary=l.sites[SITES[0]]
	if n==5:
		stair.age=fmod(stair.age+dt,4.) if l.near(SITES[0],1.4) else 0.
		stair.tool.position.y=.57-.57*cos(TAU*stair.age/4.)
		stair.ready=stair.tool.position.y>.91
		stair.title="Подхватить!" if stair.ready else "Жди черты"
	elif n in [2,3,4]:
		stair.title="Выбить!" if pin(l,stair.pos,n) else title(0,n,-1)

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
	else:s.signal_event("meet",REGION,"Сиреневый")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый")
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
	if k==KEY and not l.done("secret"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if i==0 and n==0:advance(l,1)
	elif i==1 and n in [1,5]:advance(l,2)
	elif i==0 and n in [2,3,4]:
		var edge:=pin(l,l.sites[key].pos,n)
		if not edge:l.g.note(hint(s),6.)
		elif n==2:advance(l,edge)
		else:finish_job(l,0)
	elif i==2 and n in [1,2]:advance(l,5)
	elif i==0 and n==5 and l.sites[key].ready:finish_job(l,1)
	elif i==3 and n==0:advance(l,1)
	elif i==4 and n in [1,4]:advance(l,2)
	elif i==4 and n==3:finish_job(l,0)
	elif i==5 and n==1:advance(l,4)
	elif i==5 and n==4 and l.sites[key].ready:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func parcel(y:float):
		box(0.,y,0.,.39,.24,.29,OAK,WOOD)
		box(0.,y,0.,.061,.26,.31,IVORY,CLOTH)
		for d:float in S:
			rod(U*y+X*d*.16,U*(y+.27)+X*d*.44,.075,IVORY,CLOTH,6,.026)

	func tool(i:int)->Mesh:
		rng.seed=22200+i
		match i:
			0:band(0.,.27,.12,.16,.32,IRON,METAL)
			4:parcel(.76)
			5:band(0.,0.,.74,.18,.09,ROSE,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2220+i
		match i:
			0:
				for d:float in S:
					rod(X*.5*d,X*.5*d+U*1.54,.07,IRON,METAL)
					if side<0 and n!=(3 if d<0 else 4):
						jewel(.5*d,.51,.07,.124,WATER_BLUE if d<0 else BRASS,LIGHT)
				for j in 6:box(0.,1.39-j*(.233 if side>=0 else .089),j*(.14 if side>=0 else 0.),.94,.085,.24,OAK,WOOD)
				if side==0:parcel(.84)
				if n==5 or side==1:
					rod(U*.21+Z*.27,U*1.66+Z*.27,.025,IRON,METAL)
					box(0.,1.31,.2,.71,.071,.09,BRASS,METAL)
					if side==1:band(0.,.27,1.08,.16,.32,IRON,METAL)
			1:
				band(0.,0.,0.,.36,.55,BEAM,WOOD)
				if side<0 and n not in [2,3,4]:rod(U*.47,U*1.22+X*.33,.062,IRON,METAL)
			2:
				rod(U*.08,U*1.46,.066,BEAM,WOOD)
				rod(U*1.39,U*1.39+X*.43,.066,BEAM,WOOD)
				rod(U*.29+X*.39,U*1.39+X*.39,.033,IRON,METAL)
				if side!=1 and n!=5:band(.39,0.,.02,.21,.36,IRON,METAL)
			3:
				box(0.,.76,0.,1.02,1.52,.12,OAK,WOOD)
				for h:float in [.31,1.23]:box(-.29,h,.08,.52,.091,.079,IRON,METAL)
				if not n and side<0:jewel(-.42,.32,.16,.09,ROSE,LIGHT)
				if side==0:parcel(.56)
			4:
				for d:float in S:
					for dz:float in S:rod(X*.52*d+Z*.31*dz,X*.52*d+Z*.31*dz+U*.51,.05,BRASS,METAL)
					if n in [2,3] or side==0:box(0.,.48,.31*d,1.19,.072,.061,OAK,WOOD)
				if n==3 or side==0:parcel(.73)
			5:
				band(0.,0.,0.,.38,.59,STONE_GREY)
				for j in 4:jewel(.18*cos(j*1.61),.6,.18*sin(j*1.61),.084,BRASS,LIGHT)
				if side==1:
					band(0.,0.,.7,.24,.12,ROSE,CLOTH)
					box(0.,.84,0.,.29,.045,.068,IVORY,METAL)
		return finish()
