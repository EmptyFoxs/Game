extends RefCounted

# The final mooring. Ratchet teeth and selected tide marks survive a save.
# The moving bar and the gap between calls require fresh physical input.
const ID:=179
const REGION:=21
const KEY:=716
const TRACE:=717
const SITES:=["call179_drum","call179_horn","call179_post"]
const AFTER:=[
	"Гумунгус держит лодку у сходней. Мира передала список спасённых.",
	"Запеленгована вторая переправа. Мира нанесла её на оборот списка."
]
const SIGNS:=[
	"На звук жетона пришли грузчики. Лодку теперь тянуть легче.",
	"Красная метка показывает высоту прибоя. Рупор слышно даже в пене."
]
const HORN:=8
const MOOR:=6

static func valid(k:int,n:int)->bool:
	return (k==KEY and (n>=0 and n<=MOOR or n==HORN)) or (k==TRACE and n>=0 and n<=4)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

static func here(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("landmark")

static func interval(s)->float:
	return 1.7 if s.witness.history.get(712)==[REGION,"city",1] else 1.35

static func teeth(s)->int:
	return 3 if s.witness.history.get(TRACE)==[REGION,"city",0] else 5

static func notch(s)->int:
	return 2 if s.witness.history.get(705)==[REGION,"city",0] else 3

static func hint(s)->String:
	if s.tracing:
		var t:=stage(s,TRACE)
		if not t:return "У Последнего каната осмотри след когтей на свае."
		var cut:="второй" if notch(s)==2 else "третьей"
		if t==1:return "Жетон Миры! Позови грузчиков у рупора или подними мерку до "+cut+" риски."
		if t-1==notch(s):return "Мерка у царапины. Закрепи её у Последнего каната."
		return "Сейчас риска %d. Нужна %d. После третьей мерка опустится."%[t-1,notch(s)]
	var n:=stage(s)
	if n==MOOR:return "Лодка рядом! Закрепи трос на вороте."
	if n==HORN:return "У рупора повтори промежуток после отзвука. Бей при надписи «Ответить!»."
	if n:return "Иди вокруг ворота в одну сторону. Зубья %d из %d."%[n-1,teeth(s)]
	return "На Пенном причале возьмись за ворот или подай голос в рупор."

static func route(l)->String:
	if not here(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if s.tracing:
		var t:=stage(s,TRACE)
		if not t or t-1==notch(s):return "landmark"
		return SITES[1] if t==1 else SITES[2]
	return SITES[int(stage(s)==HORN)]

static func spot(l,i:int)->Vector2:
	var target:Vector2=[Vector2(-7,7),Vector2(8,5),l.sites.landmark.pos][i]
	var best:=Vector2.INF
	var score:=INF
	for r in [4.,7.,10.,13.,16.,19.,22.]:
		for j in 32:
			var p:Vector2=l.data.start+Vector2.RIGHT.rotated(TAU*j/32.)*r
			var d:=p.distance_squared_to(target)
			if d>=score or not l.valid(p,2.12 if not i else .75):continue
			var gap:=INF
			for k in l.sites:
				if k.begins_with("neighbor_") or k.begins_with("guard") or k.begins_with("citizen") or k=="merchant1":continue
				gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
			if gap<7.3 or l.nav.plan(l.data.start,p).is_empty():continue
			best=p
			score=d
	return best

static func haul(item:Dictionary,n:int,count:int,arrived:bool):
	var portion:=1. if arrived or n==MOOR else (0. if n in [0,HORN] else clampf((n-1+absf(item.phase)/(PI*.5))/count,0.,1.))
	item.skiff.position.z=item.pos.y-3.05+portion*1.61
	item.line.scale.z=3.05-portion*1.61

static func install(l):
	if not here(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var trace:int=s.witness.history.get(TRACE,[REGION,"city",-1])[2]
	if side<0 and trace<0 and not live(s):return
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var labels:=["Взяться за ворот","Подать голос","Мерная рейка"]
	if n>0 and n<=MOOR:labels[0]="Закрепить трос" if n==MOOR else "Ворот · %d/%d"%[n-1,teeth(s)]
	if n==HORN:labels[1]="Начать вновь"
	if side>=0:labels=["Список Миры","Второй створ","Мерная рейка"]
	if trace>=0:labels[2]="Встречающие" if not trace else "Метка прибоя"
	if s.tracing and live(s):
		labels=["Ворот","Созвать грузчиков","Поднять мерку · %d"%maxi(0,t-1)]
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:=spot(l,i)
			if not p.is_finite():continue
			var obj:=MeshInstance3D.new()
			obj.name=key
			obj.position=Vector3(p.x,0.,p.y)
			obj.material_override=l.streets._material._material
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(obj)
			l.sites[key]={"node":obj,"pos":p,"key":key,"phase":0.,"elapsed":-1.,"state":[]}
		var item:Dictionary=l.sites[key]
		var marker:=[n,t,side,trace,s.tracing]
		if item.state==marker:continue
		item.state=marker
		item.title=labels[i]
		item.node.mesh=Art.new().build(i,n,t,side,trace,notch(s))
		if i==1:item.elapsed=-1.
		if i==0:
			if not item.has("skiff"):
				for part in ["skiff","line"]:
					var node:=MeshInstance3D.new()
					node.name=key+"_"+part
					node.mesh=Art.new().boat(part=="line")
					node.material_override=item.node.material_override
					node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					node.position=item.node.position
					l.root.add_child(node)
					item[part]=node
			item.node.rotation.y=0.
			haul(item,n,teeth(s),side>=0)
		if i==0 and side>=0 and not item.has("mira"):
			var mira=l.streets._actor("citizen",item.pos,.4)
			mira.reparent(item.node)
			mira.position=Vector3(.97,0.,.62)
			item.mira=mira

static func tell(l,line:String):
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Серафим")

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	tell(l,hint(s))
	l.g.save_game()

static func finish(l,k:int,side:int):
	var s=l.g.saga
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,"city",side]
	s.signal_event("landmark" if k==TRACE else "city",REGION,"")
	install(l)
	tell(l,SIGNS[side] if k==TRACE else AFTER[side])
	l.g.save_game()
	if s.ready():s.open()

static func listen(l)->bool:
	if not here(l) or not l.near("landmark") or l.g.hp<=0.:return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	var t:=stage(s,TRACE)
	if not t:advance(l,TRACE,1)
	elif t-1==notch(s):finish(l,TRACE,1)
	else:tell(l,hint(s))
	return true

static func window(s)->float:
	return .79 if s.witness.history.get(TRACE)==[REGION,"city",1] else .46

static func tick(l,dt:float):
	if not here(l) or not l.sites.has_all(SITES):return
	var s=l.g.saga
	if not live(s) or s.tracing or l.g.hp<=0.:return
	var n:=stage(s)
	if n==HORN:
		var horn:Dictionary=l.sites[SITES[1]]
		if horn.elapsed<0.:return
		if not l.near(SITES[1]):
			horn.elapsed=-1.
			horn.title="Начать вновь"
			horn.node.rotation.y=0.
			return
		var gap:=interval(s)
		var old:float=horn.elapsed
		horn.elapsed+=dt
		var now:float=horn.elapsed
		if old<gap and now>=gap:
			horn.title="Слушай эхо"
			l.g.sound.play("reply")
			l.g.note("Эхо! Отсчитай ещё столько же.",gap)
		if now>=2.*gap-window(s):
			if horn.title!="Ответить!":l.g.note("Ответь Серафиму сейчас!",window(s)*2.)
			horn.title="Ответить!"
			horn.node.rotation.y=.46
		if now>2.*gap+window(s):
			horn.elapsed=-1.
			horn.title="Начать вновь"
			horn.node.rotation.y=0.
		return
	if n<=0 or n>=MOOR:return
	var drum:Dictionary=l.sites[SITES[0]]
	var p:Vector2=l._pos()-drum.pos
	var prev:Vector2=drum.get("last",p)
	drum.last=p
	if p.length()<.48 or prev.length()<.48 or p.length()>2.25 or prev.length()>2.25 or prev.distance_to(p)>.61:
		drum.phase=0.
		haul(drum,n,teeth(s),false)
		return
	drum.phase+=prev.angle_to(p)
	drum.node.rotation.y=-drum.phase
	haul(drum,n,teeth(s),false)
	if absf(drum.phase)>=PI*.5:
		drum.phase=0.
		l.g.sound.play("heavy")
		advance(l,KEY,MOOR if n>=teeth(s) else n+1)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not here(l) or not l.near(key) or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):
		if i==2 and s.witness.history.has(TRACE):tell(l,SIGNS[s.witness.history[TRACE][2]])
		elif s.witness.history.has(KEY):tell(l,AFTER[s.witness.history[KEY][2]])
		return
	var item:Dictionary=l.sites[key]
	if s.tracing:
		var t:=stage(s,TRACE)
		if t and i==1:finish(l,TRACE,0)
		elif t and i==2:advance(l,TRACE,1+t%4)
		else:tell(l,hint(s))
		return
	var n:=stage(s)
	if not i:
		if n==MOOR:finish(l,KEY,0)
		elif not n or n==HORN:
			item.last=l._pos()-item.pos
			item.phase=0.
			advance(l,KEY,1)
		else:tell(l,hint(s))
	elif i==1:
		if n==HORN and absf(item.elapsed-2.*interval(s))<=window(s):
			item.node.rotation.y=0.
			finish(l,KEY,1)
			return
		advance(l,KEY,HORN)
		item.elapsed=0.
		item.title="Жди отзвук"
		item.node.rotation.y=0.
		l.g.sound.play("signal")
	else:tell(l,hint(s))

class Art extends "res://craft24/geometry.gd":
	func boat(line:bool)->Mesh:
		rng.seed=1795
		if line:
			rod(U*.53,U*.53-Z,.028,IVORY,CLOTH,6)
			return finish()
		for i in 4:box((i-1.5)*.42,.24,0.,.4,.13,.83,OAK,WOOD)
		for d:float in S:
			rod(-X*.9+U*.4+Z*d*.4,X*.9+U*.4+Z*d*.4,.13,BEAM,WOOD,7)
			for e:float in S:rod(X*.9*d+U*.4+Z*e*.4,X*1.28*d+U*.52,.13,OAK,WOOD,7)
			box(.49*d,.49,0.,.19,.09,.84,IVORY,WOOD)
		rod(-X*.75+U*.35,-X*.75+U*1.43,.048,BEAM,WOOD)
		flag(-.75,1.45,0.,.62,.44,ROSE)
		return finish()

	func build(i:int,n:int,t:int,side:int,trace:int,cut:int)->Mesh:
		rng.seed=1790+i
		if i==0:
			band(0.,0.,0.,.57,.18,STONE_GREY,STONE)
			band(0.,0.,.18,.3,.83,BEAM,WOOD)
			for j in 5:band(0.,0.,.23+.075*j,.33,.051,IVORY if j<n or side==0 else BRONZE,CLOTH)
			band(0.,0.,.91,.39,.13,BRASS,METAL)
			for d in [X,Z]:rod(U*.82-d*.78,U*.82+d*.78,.055,OAK,WOOD,8)
			if side>=0:
				box(.74,.83,-.49,.73,.11,.94,IVORY,CLOTH)
				for j in 5:box(.74,.91,-.77+.14*j,.5,.014,.033,IRON,METAL)
				if side:flag(-.46,1.66,.12,.6,.31,ROSE)
		elif i==1:
			band(0.,0.,0.,.42,.17,STONE_GREY,STONE)
			band(0.,0.,.17,.14,.92,BEAM,WOOD)
			rod(U*1.08-X*.45,U*1.08+X*.48,.11,BRASS,METAL,12,.42)
			rod(U*1.08+X*.48,U*1.08+X*.5,.36,DARK,METAL,12)
			if trace==0:flag(.35,1.64,.45,.57,.34,IVORY)
		else:
			box(0.,.96,0.,.25,1.92,.24,BEAM,WOOD)
			for j in range(1,4):
				var h:=.29+.4*j
				box(0.,h,.15,.49,.06,.06,IVORY,CLOTH)
				if j==cut:
					for a in 3:box(-.08+.08*a,h,.2,.033,.18,.06,SOOT,WOOD)
				if j==t-1 or (trace==1 and j==cut):band(0.,0.,h,.24,.12,ROSE,CLOTH)
			if trace==0:flag(0.,2.,0.,.74,.5,BRASS)
		return finish()
