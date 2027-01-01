extends RefCounted

const ID:=216
const REGION:=8
const KEY:=864
const TRACE:=865
const SITES:=["pick216_grip","pick216_spring","pick216_spool","pick216_anvil","pick216_hide","pick216_ore"]
const BENCHES:=[Vector2(-2.74,1.84),Vector2(2.73,.51),Vector2(-2.36,-1.79)]
const AFTER:=[
	"Два корня держат свод. Ав устроил под ними привал для смены.",
	"Ав оставил блок на месте. Шахтёры поднимают вёдра с рудой."
]
const SIGNS:=[
	"Кожаный чехол сидит плотно. Лапы Ава больше не скользят.",
	"В расколе видна серая жилка. Ав обходит её стороной."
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
		"Возьми кожу у дубильной рамы или выбери серую породу для пробы.",
		"Надень кожу на болванку у наковальни.",
		"У наковальни зацепи ремень за синюю скобу слева.",
		"Натяни ремень до медной скобы справа и застегни.",
		"На наковальне ударь по жиле, когда зубило попадёт в светлую щель."
	][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l) or not l.done("secret"):return "В шахте открой решётку тайника на первом ярусе."
	return [
		"Найди рукоять у тайника и посади семечко под корень.",
		"Принеси родниковой воды или сними канат с ворота.",
		"Полей семечко у рукояти.",
		"Когда росток раздвинет камни, выдерни кирку.",
		"Закрепи канат на рукояти.",
		"Обойди ворот кругом, начиная с синей метки. Затем затяни тормоз."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind=="city":return "forge"
		return SITES[[4,3,3,3,3][stage(s,TRACE)]] if l.kind=="forge" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("secret"):return "secret"
	return SITES[[0,1,0,0,0,2][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Привал" if side==0 else "Шахта","Родник","Подъёмник","Чехол" if side==0 else "Раскол","Кожа","Руда"][i]
	match i:
		0:return ["Посадить семечко","Корень","Полить","Жди просвета","Привязать","Канат натянут"][n]
		1:return "Набрать воду" if n in [1,4] else "Родник"
		2:return "Снять канат" if n in [1,2] else "Ворот"
		3:return ["Наковальня","Надеть кожу","Синяя скоба","Медная скоба","Жди щели"][n]
		4:return "Взять кожу" if n in [0,4] else "Рама"
		_:return "Взять породу" if n<2 else "Руда"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="forge" and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="forge" else KEY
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
		if not active:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=BENCHES[j] if k==TRACE else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==TRACE else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,2,3]:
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
		it.turn=0.
		it.following=false
		if i==0:it.tool.visible=side<0
		if i==2:it.tool.visible=n==5 or side==1
		if i==3:it.tool.visible=n==4 and side<0

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing:
		if l.kind!="forge" or not l.sites.has(SITES[3]):return
		var a:Dictionary=l.sites[SITES[3]]
		if n==4:
			a.age=fmod(a.age+dt,3.6)
			a.tool.position.x=sin(TAU*a.age/3.6)*.47
			a.ready=absf(a.tool.position.x)<.18
			a.title="Ударить!" if a.ready else "Жди щели"
		elif n in [2,3]:
			a.ready=l._pos().distance_to(a.pos+Vector2.RIGHT*(-.5 if n==2 else .5))<.26
			a.title=("Зацепить" if n==2 else "Застегнуть") if a.ready else title(3,n,-1)
		return
	if not room(l) or not l.sites.has(SITES[0]):return
	if n==3:
		var root:Dictionary=l.sites[SITES[0]]
		root.age=fmod(root.age+dt,4.)
		root.tool.position.y=.36-.36*cos(TAU*root.age/4.)
		root.ready=root.tool.position.y>.57
		root.title="Выдернуть!" if root.ready else "Жди просвета"
	elif n==5:
		# Follow the handle around the drum. Crossing the axle cannot wind the rope.
		var drum:Dictionary=l.sites[SITES[2]]
		var r:Vector2=l._pos()-drum.pos
		if not drum.ready:
			if r.length()<.24 or r.length()>1.18:
				drum.following=false
			elif not drum.following:
				drum.following=absf(angle_difference(drum.turn,r.angle()))<.33
			else:
				drum.turn=clampf(drum.turn+angle_difference(drum.turn,r.angle()),-TAU,TAU)
				drum.tool.rotation.y=-drum.turn
				drum.ready=absf(drum.turn)>TAU-.32
		drum.title="Затянуть тормоз" if drum.ready else "Ворот · %d%%"%int(absf(drum.turn)*100./TAU)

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
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i>=3 and l.kind!="forge") or (i<3 and not room(l)):return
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
	elif i==1 and n in [1,4]:advance(l,2)
	elif i==0 and n==2:advance(l,3)
	elif i==0 and n==3 and l.sites[key].ready:finish_job(l,0)
	elif i==2 and n in [1,2]:advance(l,4)
	elif i==0 and n==4:advance(l,5)
	elif i==2 and n==5 and l.sites[key].ready:finish_job(l,1)
	elif i==4 and n in [0,4]:advance(l,1)
	elif i==3 and n==1:advance(l,2)
	elif i==3 and n==2 and l.sites[key].ready:advance(l,3)
	elif i==3 and n==3 and l.sites[key].ready:finish_job(l,0)
	elif i==5 and n<2:advance(l,4)
	elif i==3 and n==4 and l.sites[key].ready:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func tool(i:int)->Mesh:
		rng.seed=21600+i
		if i==0:
			rod(-U*.12,U*1.36,.068,OAK,WOOD)
			rod(U*.16-X*.42,U*.16+X*.42,.106,IRON,METAL)
			jewel(.26,.16,.12,.073,STONE_GREY,LIGHT)
		elif i==2:
			rod(U*.91,U*.91+X*.61,.063,BRASS,METAL)
			rod(U*.91+X*.61,U*1.27+X*.61,.08,WATER_BLUE,GLASS)
		else:
			rod(U*.95,U*1.67,.072,IVORY,METAL,7,.117)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2160+i
		match i:
			0:
				for d:float in S:
					stone(U*.24+X*.42*d,Vector3(.35,.31,.39),STONE_GREY,STONE,8)
					rod(Z*.13,X*.78*d+Z*.33,.13,BEAM,WOOD,7,.034)
					if n==3 or side==0:
						rod(X*.16*d+Z*.12,X*.48*d+U*.83,.08,OAK,WOOD)
						stone(X*.48*d+U*.89,Vector3(.3,.14,.19),PINE,CLOTH,7)
				if side==0:box(0.,.55,.36,1.32,.12,.31,OAK,WOOD)
				if n>0 and side<0:jewel(0.,.18,.28,.092,BRASS,LIGHT)
				if n==5:band(0.,0.,1.,.14,.18,BRASS,CLOTH)
			1:
				band(0.,0.,0.,.51,.45,STONE_GREY)
				band(0.,0.,.45,.43,.035,WATER_BLUE,GLASS)
				stone(-Z*.38+U*.33,Vector3(.46,.48,.27),STONE_GREY,STONE,8)
				rod(-Z*.29+U*.71,U*.46,.055,WATER_BLUE,GLASS)
			2:
				band(0.,0.,0.,.35,.88,BEAM,WOOD)
				for j in 4:band(0.,0.,.18+j*.13,.39,.085,BRASS,METAL)
				if n==5:band(.62,0.,.05,.18,.062,WATER_BLUE,GLASS)
				if side==1:ring(-.54,.29,.04,.24,.45,.32,OAK,WOOD)
			3:
				box(0.,.32,0.,.71,.65,.55,BEAM,WOOD)
				box(0.,.66,0.,1.31,.16,.63,IRON,METAL)
				if n==4 or side==1:
					for d:float in S:stone(U*.84+X*d*(.42 if side==1 else .29),Vector3(.25,.17,.22),STONE_GREY,STONE,8)
					box(0.,.78,0.,.27,.065,.47,IVORY,METAL)
				else:
					rod(U*.82-X*.57,U*.82+X*.57,.075,OAK,WOOD)
					for d:float in S:jewel(.5*d,.84,.08,.102,WATER_BLUE if d<0 else BRASS,LIGHT)
					if n>=2 or side==0:
						for j in (6 if side==0 else 3 if n==3 else 1):
							rod(U*.82+X*(-.44+j*.14),U*.82+X*(-.32+j*.14),.125,ROSE,CLOTH)
			4:
				for d:float in S:rod(X*.47*d,X*.47*d+U*1.31,.07,BEAM,WOOD)
				box(0.,.78,0.,.95,.88,.063,ROSE,CLOTH)
			5:
				for j in 4:stone(Vector3(.3*sin(j*2.),.2 if j<3 else .48,.3*cos(j*2.)),Vector3(.31,.29,.28),STONE_GREY,STONE,8)
		return finish()
