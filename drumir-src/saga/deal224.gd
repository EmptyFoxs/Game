extends RefCounted

const ID:=224
const REGION:=34
const KEY:=896
const TRACE:=897
const SITES:=["deal224_board","deal224_glass","deal224_purse","deal224_bags","deal224_lock","deal224_thread"]
const AFTER:=[
	"Один водяной знак Джу. Авось вывесил оба заказа.",
	"Сборщик унёс обе платы. Авось перехватил его у доски."
]
const SIGNS:=[
	"Выкуп Ланы заперт на два ключа. Один остался у Ава.",
	"Нить цела. На изнанке выткано имя Джу."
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
		if not room(l) or not l.done("chest"):return "В Расколотом нефе открой сундук с платой за оба заказа."
		return [
			"Сравни мешки у сундука. Один вывернут наизнанку.",
			"Убери выкуп в сейф или распусти на шпуле шов с именем.",
			"Замок щёлкнул только раз. Второй ключ в пустом мешке.",
			"Второй ключ у тебя. Запри выкуп в сейфе.",
			"Дай нити провиснуть. На синей метке вытяни имя из шва."
		][stage(s,TRACE)]
	return [
		"Сними с доски у Ава оба заказа на Лану.",
		"Сравни листы на стекле или подложи два кошеля у скамьи.",
		"Подойди к синему следу у стекла. Совмести половины знака.",
		"На просвет виден знак Джу. Верни оба заказа на доску.",
		"Отойди от скамьи. Держись в стороне от сборщика до доски.",
		"Один сборщик забрал оба кошеля. Перехвати его у Ава."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if not s.tracing:return SITES[[0,1,1,0,0,0][stage(s)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[3,4,3,4,5][stage(s,TRACE)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Два заказа" if not side else "Сборщик","Стекло","Скамья","Выкуп" if not side else "Имя Джу","Сейф","Шпуля"][i]
	match i:
		0:return ["Взять заказы","Авось","Авось","Вывесить","Следи","Перехватить"][n]
		1:return "Наложить листы" if n in [1,4] else "К метке" if n==2 else "Стекло"
		2:return "Оставить плату" if n in [1,2] else "В укрытие" if n==4 else "Скамья"
		3:return ["Вывернуть","Мешки","Взять ключ","Пустой мешок","Мешки"][n]
		4:return ["Сейф","Спрятать","Второй ключ","Запереть","Спрятать"][n]
		_:return "Распустить шов" if n==1 else "Шпуля"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	var points:Array=[]
	if k==TRACE and active and not l.sites.has_all(SITES.slice(3)):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos],SITES)
		if points.size()!=3:return
	if k==KEY and active and l.visitor=="Авось" and l.sites.has("companion"):
		if l.target=="companion":l.stop()
		l.sites.companion.node.hide()
		l.sites.companion.node.queue_free()
		l.sites.erase("companion")
		l.visitor=""
	for j in 3:
		var i:=j if k==KEY else j+3
		var key:String=SITES[i]
		if not active or (k==KEY and side>=0 and j>0):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[4,0,2][i]) if k==KEY else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==KEY else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:l.sites[key].person=l.g.castbook.spawn(node,"Авось",Vector2(-.83,-.41))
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
		if i==1:it.part.visible=n==2
		if i==5:it.part.visible=n==4
		if i==2:
			it.part.visible=n in [4,5]
			if n in [4,5]:
				it.path=l.nav.plan(it.pos,l.sites[SITES[0]].pos)
				it.at=it.pos if n==4 else l.sites[SITES[0]].pos
				it.part.position=Vector3(it.at.x-it.pos.x,0.,it.at.y-it.pos.y)

# While the collector can see us he goes back to check the bait. Returning
# to the city starts the watch afresh, but keeps the two purses in place.
static func follow(l,it:Dictionary,dt:float):
	if l._pos().distance_to(it.at)<1.95:
		if it.at!=it.pos:
			it.at=it.pos
			it.part.position=Vector3.ZERO
			it.path=l.nav.plan(it.pos,l.sites[SITES[0]].pos)
			l.g.note("Сборщик тебя заметил. Отойди от его пути.",4.)
		return
	if it.path.is_empty():return
	it.at=it.at.move_toward(it.path[0],dt*2.35)
	it.age+=dt
	it.part.position=Vector3(it.at.x-it.pos.x,.044*absf(sin(it.age*8.)),it.at.y-it.pos.y)
	if it.at==it.path[0]:
		it.path.remove_at(0)
		if it.path.is_empty():advance(l,5)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if not room(l) or stage(s,TRACE)!=4 or not l.sites.has(SITES[5]):return
		var thread:Dictionary=l.sites[SITES[5]]
		thread.age=fmod(thread.age+dt,4.)
		var tension:=.5+.5*cos(TAU*thread.age/4.)
		thread.part.position.y=.67+.68*tension
		thread.ready=tension<.24
		thread.title="Вытянуть имя" if thread.ready else "Нить натянута"
	elif l.kind=="city" and l.sites.has_all(SITES.slice(0,3)):
		if stage(s)==4:follow(l,l.sites[SITES[2]],dt)
		elif stage(s)==2:
			var glass:Dictionary=l.sites[SITES[1]]
			var gap:float=l._pos().distance_to(glass.pos+Vector2.DOWN*.58)
			glass.part.position.x=clampf(gap-.13,0.,.51)
			glass.ready=gap<.28
			glass.title="Прочесть знак" if glass.ready else "К синей метке"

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
	s.signal_event("landmark" if k==KEY else "chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i<3 and l.kind!="city") or (i>=3 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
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
	elif i==1 and n in [1,4]:advance(l,2)
	elif i==1 and n==2 and l.sites[key].ready:advance(l,3)
	elif i==2 and n in [1,2]:advance(l,4)
	elif i==0 and n in [3,5]:finish_job(l,int(n==5))
	elif i==3 and n==0:advance(l,1)
	elif i==4 and n in [1,4]:advance(l,2)
	elif i==3 and n==2:advance(l,3)
	elif i==4 and n==3:finish_job(l,0)
	elif i==5 and n==1:advance(l,4)
	elif i==5 and n==4:
		if l.sites[key].ready:finish_job(l,1)
		else:
			advance(l,1)
			l.g.note("Нить лопнула. Заправь в шпулю новый конец.",5.)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func purse(x:float,y:float,z:float,c:Color):
		band(x,z,y,.143,.24,c,CLOTH)
		band(x,z,y+.24,.078,.096,BRASS,METAL)
		jewel(x,y+.134,z+.126,.058,IVORY,CLOTH)

	func part(i:int)->Mesh:
		rng.seed=22400+i
		match i:
			1:box(.09,1.35,.148,.143,.22,.031,BRASS,METAL)
			2:
				band(0.,0.,.16,.25,.76,SOOT,CLOTH)
				band(0.,0.,.93,.18,.34,BEAM,CLOTH)
				box(0.,1.04,.16,.22,.083,.052,IVORY)
				for d:float in S:
					rod(X*d*.11+U*.22,X*d*.119,.069,IRON,METAL)
					purse(d*.269,.49,0.,ROSE if d>0 else WATER_BLUE)
			5:
				rod(X*-.36,X*.36,.027,BRASS,METAL)
				jewel(0.,0.,0.,.085,IVORY,LIGHT)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2240+i
		match i:
			0:
				for d:float in S:
					rod(X*.56*d,X*.56*d+U*1.69,.067,BEAM,WOOD)
				box(0.,1.14,0.,1.38,1.1,.15,OAK,WOOD)
				if not n and side<0 or side==0:
					for d:float in S:
						box(.29*d,1.16,.09,.5,.75,.035,IVORY,CLOTH)
						for j in 3:box(.29*d,1.35-.091*j,.12,.34,.027,.015,SOOT)
						jewel(.28*d,.96,.125,.082,ROSE if side<0 else BRASS,METAL)
				if side==1:
					for d:float in S:purse(d*.18,.69,.19,ROSE if d>0 else WATER_BLUE)
			1:
				for d:float in S:rod(X*.48*d,X*.48*d+U*1.64,.05,IRON,METAL)
				box(0.,1.15,0.,.91,1.06,.11,WATER_BLUE,GLASS)
				if n==2:
					box(0.,1.31,.08,.71,.58,.037,IVORY,CLOTH)
					box(-.09,1.35,.12,.16,.22,.034,BRASS,METAL)
					band(0.,.58,.02,.26,.031,WATER_BLUE,LIGHT)
			2:
				for d:float in S:box(.45*d,.21,0.,.1,.42,.34,BEAM,WOOD)
				box(0.,.43,0.,1.23,.095,.4,OAK,WOOD)
				if n not in [4,5]:purse(.35,.49,.0,BRASS)
			3:
				box(0.,.28,0.,1.13,.53,.67,OAK,WOOD)
				if side!=0 and (n<2 or n==4):
					purse(-.24,.56,0.,ROSE)
					purse(.24,.56,0.,WATER_BLUE)
				if n==2:rod(U*.65,U*.65+X*.31,.039,BRASS,METAL)
				if side==1:box(0.,.89,0.,.67,.06,.22,IVORY,CLOTH)
			4:
				box(0.,.39,0.,.86,.78,.72,IRON,METAL)
				for d:float in S:
					var locked:=side==0 or (n in [2,3] and d<0)
					band(d*.21,0.,.81,.12,.09,BRASS if locked else SOOT,METAL)
				if side==0:box(0.,.39,.39,.13,.75,.045,BRASS,METAL)
			5:
				for d:float in S:rod(X*.36*d,X*.36*d+U*1.45,.045,OAK,WOOD)
				band(0.,0.,0.,.22,.55,ROSE,CLOTH)
				box(0.,.69,0.,.82,.095,.11,WATER_BLUE,LIGHT)
		return finish()
