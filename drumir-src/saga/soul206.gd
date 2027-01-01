extends RefCounted

const ID:=206
const REGION:=30
const KEY:=824
const TRACE:=825
const SITES:=["soul206_balance","soul206_weights","soul206_kiln","soul206_register"]
const AFTER:=[
	"Семь долей на весах. Камень вырос вместе с числом принятых душ.",
	"Оттиск шире старой бирки. В новой грани проступает зал Архангела."
]
const SIGNS:=[
	"Обе половины скреплены. Уцелевшие имена весят две доли.",
	"Шкала размечена до города. Остывающий воск дольше держит форму."
]

# The left pan starts with the family weight. The fourth weight tips it
# too far. Stages 5 and 6 instead describe the wax mould in the brazier.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"dungeon",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	var l=s.g.locals
	if s.tracing:
		if not room(l) or not l.done("secret"):return "Под Инферно на первом ярусе подними решётку тайника."
		return ["У книги собери имена или прокрути шкалу на весах.",
			"В ящике гирь найди обрывок с концами строк.",
			"Вернись к книге и скрепи обрывки.",
			"Шкала на семье. До города ещё два деления.",
			"Шкала на отряде. До города одно деление.",
			"Дошёл до города. Запиши предел в книге."][stage(s,TRACE)]
	if not room(l) or not l.done("chest"):return "Под Инферно на первом ярусе достань бирку из ларя."
	return ["Сравни вес бирки с гирями или сними оттиск у жаровни.",
		"На чаше три доли из семи. В ящике гири по две.",
		"На чаше пять долей из семи. Добавь ещё одну гирю.",
		"Чаши вровень. Прочти вес на коромысле.",
		"Девять долей! У весов сними лишнюю гирю.",
		"Вынь воск, когда синее кольцо сойдётся с ободом.",
		"Приложи слепок к старой бирке на весах."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	var gate:="secret" if s.tracing else "chest"
	if not l.done(gate):return gate
	if s.tracing:return SITES[[3,1,3,0,0,3][stage(s,TRACE)]]
	return SITES[[0,1,1,0,0,2,0][stage(s)]]

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var main:=result(s,KEY)
	var trace:=result(s,TRACE)
	if main<0 and trace<0 and (s.current()!=ID or not s.active):return
	var points:Array=[]
	if not l.sites.has_all(SITES):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos,l.sites.chest.pos],SITES)
		if points.size()!=4:return
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var names:=["Весы Оркуса","Ящик гирь","Залить воск","Книга душ"]
	if main>=0:
		names[0]="Семь долей" if not main else "Две бирки"
		names[2]="Жаровня"
	elif n==3:names[0]="Снять меру"
	elif n==4:names[0]="Снять гирю"
	elif n==6:names[0]="Сравнить бирки"
	elif n in [1,2]:names[1]="Добавить две"
	if trace>=0:names[3]="Список имён" if not trace else "Предел Камня"
	if live(s) and s.tracing:
		names=["Повернуть шкалу","Найти обрывок","Жаровня","Лист с именами"]
		if t==2:names[3]="Соединить листы"
		if t==5:names[3]="Записать предел"
	for i in 4:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[i]
			var node:=MeshInstance3D.new()
			l.root.add_child(node)
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==2:
				var ring:=MeshInstance3D.new()
				node.add_child(ring)
				ring.mesh=Art.new().halo()
				var cue:=StandardMaterial3D.new()
				cue.vertex_color_use_as_albedo=true
				cue.emission_enabled=true
				cue.emission=Color("1886ad")
				ring.material_override=cue
				ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].ring=ring
		var item:Dictionary=l.sites[key]
		var mark:=n+10*t+100*(main+1)+1000*(trace+1)+int(s.tracing)*10000
		if item.state==mark:continue
		item.title=names[i]
		item.state=mark
		item.node.mesh=Art.new().model(i,n,main,t,trace)
		if i==2:
			item.phase=0.
			item.aligned=false
			item.ring.visible=n==5 and not s.tracing and main<0
			item.ring.position.y=1.77

static func tick(l,dt:float):
	if not room(l) or l.g.page!="" or not l.sites.has(SITES[2]):return
	var s=l.g.saga
	if not live(s) or s.tracing or stage(s)!=5:return
	var item:Dictionary=l.sites[SITES[2]]
	item.phase=fmod(item.phase+dt,3.)
	item.ring.position.y=1.27+.50*cos(TAU*item.phase/3.)
	item.aligned=item.ring.position.y<(.995 if result(s,TRACE)==1 else .875)
	item.title="Вынуть воск!" if item.aligned else "Ждать остывания"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	l.g.sound.play("chime" if n==3 else "parry")
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	l.g.sound.play("crystal")
	s.signal_event("chest" if k==KEY else "secret",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Оркус")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):
		var k:=TRACE if i==3 else KEY
		var side:=result(s,k)
		if side>=0:l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not l.done("secret" if s.tracing else "chest"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,job(s))
	if s.tracing:
		if i==3 and n==2:finish_job(l,0)
		elif i==3 and n==5:finish_job(l,1)
		elif i==1 and n==1:advance(l,2)
		elif i==3 and n!=1:advance(l,1)
		elif i==0:advance(l,n+1 if n in [3,4] else 3)
		else:l.g.note(hint(s),6.)
	elif i==0 and n in [3,6]:finish_job(l,int(n==6))
	elif i==0 and n==4:advance(l,3)
	elif i==0 and n in [0,5]:advance(l,2 if result(s,TRACE)==0 else 1)
	elif i==1 and n in [1,2,3]:advance(l,n+1)
	elif i==2 and n<5:advance(l,5)
	elif i==2 and n==5 and l.sites[key].aligned:advance(l,6)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func halo()->Mesh:
		for j in 16:
			var p:=X.rotated(U,j*TAU/16.)*.55
			rod(p,p.rotated(U,TAU/16.),.036,Color("54e9ff"),LIGHT,6)
		return finish()

	func weight(x:float,y:float,z:float):
		band(x,z,y,.146,.19,BRASS,METAL)
		band(x,z,y+.13,.071,.10,IVORY,METAL)

	func model(i:int,n:int,main:int,t:int,trace:int)->Mesh:
		rng.seed=2060+i
		match i:
			0:
				ashlar(U*.16,Vector3(.68,.16,.39),.07,IRON,STONE)
				band(0.,0.,.97,.095,1.34,BRONZE,METAL)
				var count:=3 if main==0 else (n if n<=4 else 0)
				var tilt:=(count-3)*.11
				for a:float in S:
					var p:=Vector3(a*.81,1.54+a*tilt,0.)
					rod(U*1.54,p,.064,BRASS,METAL,8)
					for b:float in S:rod(p,p+Vector3(.26*b,-.65,0.),.016,IVORY,METAL)
					band(p.x,0.,p.y-.65,.32,.07,BRONZE,METAL)
					if a==1.:
						stone(p-U*.45,Vector3(.21,.26,.22),WATER_BLUE,GLASS,9)
					else:
						for j in count:weight(p.x,p.y-.52+j*.20,0.)
				for j in 4:
					var lit:=trace==1 or (t>=3 and j<=t-2)
					jewel((j-1.5)*.22,.39,.34,.071,FIRE if lit else IVORY,LIGHT)
				if main==1:box(.62,.58,.12,.31,.52,.09,FIRE,METAL)
			1:
				box(0.,.33,0.,1.13,.62,.74,OAK,WOOD)
				for a:float in S:
					box(.52*a,.37,0.,.082,.68,.81,IRON,METAL)
					for j in 2:weight(.204*a,.77,(j-.5)*.36)
				if t==1:box(0.,.52,.41,.69,.22,.035,IVORY,CLOTH)
			2:
				band(0.,0.,.37,.37,.7,SOOT,STONE)
				band(0.,0.,.75,.57,.1,BRASS,METAL)
				for j in 8:
					var p:=X.rotated(U,j*TAU/8.)*.29
					stone(p+U*.83,Vector3(.12,.11,.13),FIRE if n==5 else ROSE,LIGHT,7)
				if n==5:box(0.,.92,0.,.42,.048,.48,IVORY,CLOTH)
			3:
				box(0.,.44,0.,1.38,.83,.75,BEAM,WOOD)
				for a:float in S:
					box(a*.32,.88,0.,.61,.08,.76,IVORY,CLOTH)
					var ink:=BRONZE if trace==0 or a<0 else SOOT
					for j in 5:box(a*.32,.93,(j-2)*.12,.46,.024,.038,ink,METAL)
				if trace==1:jewel(.47,1.,.13,.14,FIRE,LIGHT)
				if trace==0:box(0.,.935,0.,.056,.04,.77,ROSE,CLOTH)
		return finish()
