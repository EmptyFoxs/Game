extends RefCounted

const ID:=208
const REGION:=30
const KEY:=832
const TRACE:=833
const SITES:=["ember208_brazier","ember208_felt","ember208_tongs","ember208_coal","ember208_board","ember208_glass"]
const SPOTS:=[Vector2(0.,1.),Vector2(-2.79,.26),Vector2(2.79,.26)]
const VALVES:=[Vector2(-1.06,.56),Vector2(1.06,.56)]
const AFTER:=[
	"Имена уцелели под войлоком. Узников ведут к воротам.",
	"Печать цела. Караул впускает беглецов в замок."
]
const SIGNS:=[
	"Имя вернулось. Кочегар закрыл левое поддувало.",
	"Приказ сжечь список раскрыт. Стража убрала меха."
]

# 1..4 wet felt with neither, left, right or both vents shut.
# 5..7 tongs in hand, gripping the list, then resting on the sand.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=4))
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
		if not room(l) or not l.done("chest"):return "На первом ярусе под Инферно открой сундук. Там шкатулка с углём."
		return ["Возьми уголь из шкатулки рядом с ларём.",
			"Натри доску с именами или закопти зеркало, чтобы прочесть оборот.",
			"Уголь лёг в бороздки. Прижми лист к доске, чтобы вернуть имя.",
			"Приложи закопчённое стекло к доске с именами.",
			"Буквы идут справа налево. Прочти приказ у зеркала."][stage(s,TRACE)]
	return ["В замке смочи войлок в кадке или возьми щипцы со стойки.",
		"Встань на обе медные педали по бокам жаровни в любом порядке.",
		"Левая заслонка закрыта. Наступи на правую педаль.",
		"Правая заслонка закрыта. Наступи на левую педаль.",
		"Тяги нет. Укрой список мокрым войлоком у жаровни.",
		"Подцепи лист щипцами, когда языки пламени опадут.",
		"Тяни от жаровни к выходу по прямой до полосы песка.",
		"Лист на песке. У жаровни разожми щипцы."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "dungeon" if s.tracing else "castle"
	if not s.tracing:
		if l.kind!="castle":return "exit"
		return SITES[1] if not stage(s) else SITES[0]
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[3,4,4,4,5][stage(s,TRACE)]]

static func install(l):
	if not l.active or l.region!=REGION or (l.kind!="castle" and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if room(l) else KEY
	var side:=result(s,k)
	if side<0 and (not applies(s) or not s.active):return
	var n:=stage(s,k)
	var start:=3 if k==TRACE else 0
	var keys:=SITES.slice(start,start+3)
	var points:Array=SPOTS
	if k==TRACE and not l.sites.has_all(keys):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.sites.secret.pos,l.data.start],keys)
		if points.size()!=3:return
	var names:=["Жаровня","Смочить войлок","Взять щипцы","Взять уголь","Натереть доску","Закоптить стекло"]
	if k==KEY:
		if n==4:names[0]="Укрыть список"
		if n==6:names[0]="Тянуть к песку"
		if n==7:names[0]="Разжать щипцы"
		if side>=0:names=["Имена уцелели" if not side else "Печать Асмодея","Кадка","Стойка"]
	else:
		if n==2:names[4]="Прижать лист"
		if n==3:names[4]="Снять оттиск"
		if n==4:names[5]="Прочесть приказ"
		if side>=0:
			names[3]="Шкатулка"
			names[4]="Имя кочегара" if not side else "Доска"
			names[5]="Приказ демона" if side else "Зеркало"
	for j in 3:
		var i:=start+j
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[j]
			var node:=MeshInstance3D.new()
			l.root.add_child(node)
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material if k==TRACE else l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:
				for part in ["Flame","Sheet"]:
					var child:=MeshInstance3D.new()
					child.name=part
					child.material_override=node.material_override
					child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					child.mesh=Art.new().moving(part)
					node.add_child(child)
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=names[i]
		item.node.mesh=Art.new().model(i,n,side)
		if i==0:
			item.phase=0.
			item.low=false
			item.flame=item.node.get_node("Flame")
			item.flame.visible=side<0 and n!=4
			item.flame.position.y=.83
			item.flame.scale.y=1.
			item.sheet=item.node.get_node("Sheet")
			item.sheet.position=Vector3(.69,.15,1.67) if n==7 or side==1 else Vector3(0.,.94,0.)
			item.sheet.visible=side!=0

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="castle" or l.g.page!="" or l.g.hp<=0. or not l.sites.has(SITES[0]):return
	var s=l.g.saga
	if not live(s) or s.tracing:return
	var n:=stage(s)
	var item:Dictionary=l.sites[SITES[0]]
	var delta:Vector2=l._pos()-item.pos
	item.phase=fmod(item.phase+dt,3.2)
	item.flame.scale.y=(.62+.51*cos(TAU*item.phase/3.2))*(.6 if result(s,TRACE)==1 else 1.)
	if n in [1,2,3]:
		for j in 2:
			if ((n-1)&(1<<j))==0 and delta.distance_to(VALVES[j])<.46:
				advance(l,n+(1<<j))
				return
	if n==5:
		var low:bool=item.flame.scale.y<.32
		if low!=item.low or item.title=="Жаровня":
			item.low=low
			item.title="Подцепить лист!" if low else "Ждать затишья"
			l.g.hud.queue_redraw()
	if n==6:
		if absf(delta.x)>1.46 or delta.y< -1.44:
			advance(l,5)
			return
		var t:=clampf(delta.y/1.6,0.,1.)
		item.sheet.position=Vector3(.69*t+delta.x*.32,.94-.79*t*t,1.67*t)
		if delta.y>=1.6 and absf(delta.x)<.64:advance(l,7)

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	l.g.sound.play("parry")
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	l.g.sound.play("crystal")
	if k==KEY:s.signal_event("room",REGION,"castle")
	else:s.signal_event("chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Асмодей")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	if (i<3 and l.kind!="castle") or (i>=3 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s) or (s.tracing and not l.done("chest")):
		if live(s):l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if s.tracing:
		if i==3 and n==0:advance(l,1)
		elif i==4 and n==1:advance(l,2)
		elif i==4 and n==2:finish_job(l,0)
		elif i==5 and n in [1,2]:advance(l,3)
		elif i==4 and n==3:advance(l,4)
		elif i==5 and n==4:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif i==0 and n in [4,7]:finish_job(l,int(n==7))
	elif i==0 and n==5 and l.sites[key].low:advance(l,6)
	elif i==1 and n in [0,5,6]:advance(l,2 if result(s,TRACE)==0 else 1)
	elif i==2 and n<5:advance(l,5)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func moving(part:String)->Mesh:
		rng.seed=208
		if part=="Flame":
			for j in 8:
				var p:=X.rotated(U,j*TAU/8.)*.39
				stem([p,p+U*.32,p*1.22+U*(.56+.28*(j%3))],[.15,.095,.01],FIRE if j%2 else ROSE,LIGHT,6)
		else:
			box(0.,0.,0.,.76,.046,.54,IVORY,CLOTH)
			for j in 4:box(-.08,.03,.09*(j-1.5),.44,.02,.026,SOOT,METAL)
			jewel(.24,.06,.12,.09,ROSE,LIGHT)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		rng.seed=2080+i
		match i:
			0:
				band(0.,0.,.06,.42,.68,IRON,METAL)
				band(0.,0.,.74,.65,.16,BRONZE,METAL)
				for j in 2:
					var p:Vector2=VALVES[j]
					var shut:=side==0 or (n in [1,2,3,4] and ((n-1)&(1<<j))!=0)
					rod(U*.26,Vector3(p.x,.12,p.y),.052,IRON,METAL)
					band(p.x,p.y,.01,.38,.12,BRASS,METAL)
					band(p.x,p.y,.13,.29,.064,WATER_BLUE if shut else FIRE,LIGHT)
				ashlar(Vector3(.29,.05,1.67),Vector3(.87,.046,.37),.028,Color("e0b764"),STONE)
				if side==0:box(0.,.92,0.,1.11,.18,.88,WATER_BLUE,CLOTH)
			1:
				band(0.,0.,.02,.51,.72,OAK,WOOD)
				for h:float in [.16,.64]:band(0.,0.,h,.53,.076,IRON,METAL)
				band(0.,0.,.75,.47,.03,WATER_BLUE,WATER)
				if n not in [1,2,3,4] and side!=0:box(-.27,.81,0.,.51,.11,.76,IVORY,CLOTH)
			2:
				for a:float in S:
					box(.49*a,.62,0.,.12,1.24,.35,BEAM,WOOD)
					if n<5:rod(Vector3(a*.29,1.42,.14),Vector3(-a*.12,.37,.14),.063,BRASS,METAL,8)
				box(0.,1.18,0.,1.26,.16,.18,OAK,WOOD)
			3:
				box(0.,.38,0.,.97,.72,.66,BRONZE,METAL)
				box(0.,.94,-.32,.98,.48,.09,OAK,WOOD)
				if not n and side<0:
					for j in 3:stone(Vector3(.27*(j-1),.82,0.),Vector3(.16,.15,.19),SOOT,STONE,8)
			4:
				box(0.,.46,0.,1.25,.91,.73,BEAM,WOOD)
				box(0.,.96,0.,1.14,.09,.65,IVORY,CLOTH)
				for j in (5 if side==0 or n==2 else 4):box(.0,1.02,.12*(j-2),.85,.026,.04,SOOT,METAL)
			5:
				band(0.,0.,.01,.51,.29,IRON,METAL)
				box(0.,.99,0.,1.12,1.48,.14,BRASS,METAL)
				box(0.,1.,.087,.89,1.24,.046,SOOT if n==3 else WATER_BLUE,GLASS)
				if side==1 or n==4:
					for j in 4:box(.0,.83+j*.14,.128,.63,.06,.039,FIRE,LIGHT)
		return finish()
