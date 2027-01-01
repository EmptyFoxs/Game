extends RefCounted

const ID:=227
const REGION:=12
const KEY:=908
const TRACE:=909
const SITES:=["vein227_rock","vein227_scree","vein227_sieve","vein227_vent"]
const AFTER:=[
	"В сите блестит мифрил. Авось разметил безопасную кромку жилы.",
	"Оба керна целы. Авось оставил трещину под защитой деревянной крепи."
]
const SIGNS:=[
	"Из-за заслонки ответили тремя ударами. У шахтёра снова есть воздух.",
	"Перо затянуло под осыпь. Авось пометил синими лентами обход к шахтёру."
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
		if not room(l) or not l.done("secret"):return "На первом ярусе открой решётку и послушай, откуда стучат."
		return [
			"Осмотри заслонку у бокового хода.",
			"У заслонки возьми перо слева или подойди к медной педали, чтобы подать воздух.",
			"Придави педаль перед заслонкой. Когда створки поднимутся, закрепи их.",
			"Проверь пером сухую жилу. Куда тянет воздух?",
			"Отнеси перо к мокрой осыпи и выпусти над щелью."
		][stage(s,TRACE)]
	return [
		"На первом ярусе возьми по пробе из сухой жилы и мокрой осыпи в любом порядке.",
		"Керн из жилы добыт. Возьми вторую пробу у мокрой осыпи.",
		"Песок с осыпи в мешке. Найди сухую жилу.",
		"Засыпь обе пробы в сито. Или на синей метке за ним уложи целые керны под крепь.",
		"Раскачай сито шагами между ручками. Начни слева. Подними со дна мифрил.",
		"Закрой футляр, когда обе скобы сойдутся над кернами."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if s.tracing:
		if not l.done("secret"):return "secret"
		return SITES[[3,3,3,0,1][stage(s,TRACE)]]
	return SITES[[0,1,0,2,2,2][stage(s)]]

static func positions(l)->Array[Vector2]:
	return l.g.saga.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.data.start,l.sites.secret.pos],SITES)

static func title(i:int,n:int,side:int,wind:bool)->String:
	if i<2:
		if wind:return "Проверить тягу" if not i else "Выпустить перо"
		if n>=3 or n==i+1:return "Проба взята"
		return "Сухая жила" if not i else "Мокрая осыпь"
	if i==2:
		if side>=0:return "Мифрил" if not side else "Футляр"
		return ["Сито","Одна проба","Одна проба","Просеять","К левой ручке","Жди скоб"][n]
	if side>=0:return "Стук в ответ" if not side else "Обход"
	return ["Слушать","Открыть клапан","На педаль","Перо","Сквозняк"][n]

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var key_live:bool=live(s) and not s.tracing
	var trace_live:bool=live(s) and s.tracing
	var wind:bool=trace_live and stage(s,TRACE)>=3
	var points:Array[Vector2]=[]
	for i in 4:
		var key:String=SITES[i]
		var k:=TRACE if i==3 else KEY
		var side:=result(s,k)
		var show_it:=key_live or wind if i<2 else (key_live if i==2 else trace_live) or side>=0
		if not show_it:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			if points.is_empty():points=positions(l)
			if points.size()!=4:return
			var p:Vector2=points[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i>=2:
				var tool:=MeshInstance3D.new()
				tool.cast_shadow=node.cast_shadow
				tool.material_override=node.material_override
				node.add_child(tool)
				l.sites[key].tool=tool
		var item:Dictionary=l.sites[key]
		var n:=stage(s,k)
		var mark:=n+10*(side+1)+int(i<2 and wind)*100
		if item.state==mark:continue
		item.state=mark
		item.node.mesh=Art.new().build(i,n,side,wind)
		item.title=title(i,n,side,wind)
		item.age=0.
		item.strokes=0
		item.ready=false
		if i>=2:
			item.tool.mesh=Art.new().moving(i,n)
			item.tool.position=Vector3.ZERO
			item.tool.rotation=Vector3.ZERO
			item.tool.visible=side<0 and ((i==3 and n<3) or (i==2 and n>=4))

static func tick_local(l,dt:float):
	if not room(l) or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var i:=3 if s.tracing else 2
	if not l.sites.has(SITES[i]):return
	var item:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-item.pos
	var n:=stage(s,job(s))
	if s.tracing:
		if n==1:item.title="Взять перо" if d.x<-.25 else "Открыть клапан"
		if n==2:
			var pushed:=d.distance_to(Vector2.DOWN*.5)<.31
			item.age=clampf(item.age+dt*(1. if pushed else -2.),0.,1.72)
			item.tool.position.y=item.age*.43
			item.ready=item.age>=1.7
			item.title="Закрепить" if item.ready else "Тяга %d%%"%int(item.age*100./1.72) if pushed else "На педаль"
	elif n==3:
		item.title="Уложить керны" if d.y<-.25 else "Просеять"
	elif n==4:
		# A single long stride must not count as three passes through the sieve.
		var target:=.5 if item.strokes==1 else -.5
		if not item.ready and d.distance_to(Vector2.RIGHT*target)<.29:item.strokes+=1
		item.ready=item.strokes>=3
		item.tool.rotation.z=clampf(d.x*.39,-.21,.21) if d.length()<.95 else 0.
		item.title="Уложить керны" if d.y<-.25 else "Взять мифрил" if item.ready else "Вправо" if item.strokes==1 else "Влево"
	elif n==5:
		item.age=fmod(item.age+dt,3.4)
		item.tool.position.x=.32+.32*cos(TAU*item.age/3.4)
		item.ready=item.tool.position.x<.11
		item.title="Просеять" if d.y>.25 else "Защёлкнуть" if item.ready else "Жди скоб"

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
	if k==KEY:s.signal_event("dungeon",REGION,"0")
	else:s.signal_event("secret",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	if i>=2:
		var prior:=result(s,KEY if i==2 else TRACE)
		if prior>=0:
			l.g.note(AFTER[prior] if i==2 else SIGNS[prior],6.)
			return
	if not live(s):return
	var n:=stage(s,job(s))
	var item:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-item.pos
	if s.tracing:
		if not l.done("secret"):l.g.note(hint(s),6.)
		elif i==3 and not n:advance(l,1)
		elif i==3 and n==1:advance(l,3 if d.x<-.25 else 2)
		elif i==3 and n==2 and item.ready:finish_job(l,0)
		elif i==0 and n==3:advance(l,4)
		elif i==1 and n==4:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif i<2 and n<3 and n!=i+1:advance(l,n+i+1)
	elif i==2 and n==3:advance(l,5 if d.y<-.25 else 4)
	elif i==2 and n==4 and d.y<-.25:advance(l,5)
	elif i==2 and n==5 and d.y>.25:advance(l,4)
	elif i==2 and n>=4 and item.ready:finish_job(l,n-4)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int,n:int)->Mesh:
		if i==3:
			for j in 4:box(0.,.32+j*.19,.08,.81,.16,.08,IRON,METAL)
			rod(-X*.48+U*.98,X*.48+U*.98,.054,BRASS,METAL)
		elif n==4:
			band(0.,0.,.7,.48,.14,BEAM,WOOD)
			for j in 7:box(.108*(j-3),.84,0.,.04,.028,.58,BRASS,METAL)
			for d:float in S:box(.54*d,.73,0.,.26,.085,.14,IVORY,WOOD)
			jewel(0.,.87,0.,.096,WATER_BLUE,GLASS)
		else:box(.1,.91,0.,.14,.14,.68,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int,wind:bool)->Mesh:
		rng.seed=2270+i
		if i<2:
			for j in 4:
				var p:=X*.33*cos(j*2.)+Z*.31*sin(j*2.)
				stone(p+U*.19,Vector3(.29,.23,.31),STONE_GREY,STONE,7)
			if i==0:stone(U*.49,Vector3(.36,.54,.34),IRON,STONE,9)
			else:band(0.,0.,.05,.57,.09,WATER_BLUE,GLASS)
			if wind:
				rod(U*.24,U*1.57,.032,OAK,WOOD)
				stone(U*1.31+X*.21,Vector3(.24,.051,.083),IVORY,CLOTH,6)
			elif n<3 and n!=i+1:
				rod(U*.24+X*.17,U*(1.05 if i==0 else .69)-X*.12,.12,IVORY,METAL,7,.04)
		elif i==2:
			box(0.,.31,0.,1.06,.58,.76,OAK,WOOD)
			if side==0:
				for j in 6:jewel(.23*sin(j),.71,.21*cos(j),.095,IVORY,METAL)
			elif n==5 or side==1:
				for d:float in S:rod(X*.41+U*.69+Z*.13*d,-X*.41+U*.69+Z*.13*d,.12,IVORY,STONE)
				box(-.1,.91,0.,.14,.14,.68,BRASS,METAL)
				if side==1:box(.1,.91,0.,.14,.14,.68,BRASS,METAL)
			elif n<4:
				band(0.,0.,.6,.49,.14,BEAM,WOOD)
				band(0.,-.51,.04,.19,.05,WATER_BLUE,GLASS)
				for j in (2 if n==3 else 1 if n else 0):jewel(-.14+.28*j,.79,0.,.11,IVORY,METAL)
			if n==4:
				for d:float in S:band(d*.5,0.,.04,.16,.04,BRASS,METAL)
		else:
			for d:float in S:box(d*.49,.61,0.,.15,1.22,.21,BEAM,WOOD)
			box(0.,1.24,0.,1.18,.17,.28,OAK,WOOD)
			box(0.,.1,.5,.54,.12,.33,BRASS,METAL)
			if n==1 or side==1:
				rod(-X*.49+U*.7,-X*.72+U*1.46,.046,OAK,WOOD)
				stone(-X*.64+U*1.28,Vector3(.13,.28,.07),WATER_BLUE,CLOTH,6)
			if side==0:
				for j in 3:rod(-X*.45+U*(1.12+.12*j),X*.45+U*(1.12+.12*j),.053,BRASS,METAL)
			elif side==1:
				for d:float in S:box(d*.49,1.,0.,.12,.86,.37,WATER_BLUE,CLOTH)
		return finish()
