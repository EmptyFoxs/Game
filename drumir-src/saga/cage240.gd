extends RefCounted

const ID:=240
const REGION:=34
const KEY:=960
const TRACE:=961
const SITES:=["cage240_bear","cage240_trader","cage240_neighbour"]
const AFTER:=[
	"Петли вырваны с мясом. За твой жетон торговец снял замки и с остальных рыночных клеток.",
	"У пустой клетки прибиты обе накладные на Гумунгуса. За одной красной лапой дважды приходили сборщики."
]
const SIGNS:=[
	"Из соседней клетки тянутся следы маленьких лап. У решётки лежит разгрызенный ошейник.",
	"На воске видна вторая скважина. Торговец запирал замок с обеих сторон."
]
const TURN:=[Vector2.LEFT*.61,Vector2.UP*.61,Vector2.RIGHT*.61]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=6
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has_all(["exit","chest"])

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals) or not s.g.locals.done("chest"):return "Открой торговый сундук на первом ярусе Расколотого нефа."
		return [
			"Проверь, подходит ли лишний ключ к соседней клетке.",
			"Слева отомкни решётку. Справа достань воск для оттиска.",
			"Встань на плиту слева и подними решётку до упора. Зацепи её крюком.",
			"Отнеси воск к жаровне справа. Когда размякнет, прижми его к замку.",
			"Отойди от огня в центр и вдави бородку ключа в мягкий воск.",
			"Освободи проход. Отступи вниз и позови зверька.",
			"Остуди слепок на плите слева и забери его."
		][stage(s,TRACE)]
	return [
		"На рынке осмотри клетку с красным медведем.",
		"Слева от торговца отдай жетон за ключ. Справа потребуй накладные.",
		"У клетки поверни ключ. Иди по дуге слева через верх вправо и открой замок.",
		"Найди две накладные с номером на ошейнике медведя. Сверь листы у торговца.",
		"Левый лист у тебя. Найди тот же номер на другом листе и предъяви оба.",
		"Вернись к клетке и сорви торговую печать.",
		"Правый лист у тебя. Найди тот же номер на другом листе и предъяви оба."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if l.kind=="city":return "dungeon" if s.tracing else "market"
	if s.tracing:
		if not room(l):return "exit"
		return SITES[2] if l.done("chest") else "chest"
	return SITES[int(stage(s) in [1,3,4,6])] if l.kind=="market" else "exit"

static func place(l,i:int)->Vector2:
	if i<2:return [Vector2(-2.59,2.42),Vector2(2.73,.04)][i]
	for anchor in ["chest","secret","relic","down","exit","draft","chest2"]:
		if not l.sites.has(anchor):continue
		var points:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not points.is_empty():return points[0]
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var market:bool=l.kind=="market"
	if not market and not room(l):return
	var s=l.g.saga
	var k:=KEY if market else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in ([0,1] if market else [2]):
		var key:String=SITES[i]
		if (side>=0 and i==1) or (side<0 and (not live(s) or job(s)!=k)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if market else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
			if i==1:l.sites[key].person=l.g.castbook.spawn(node,"Торговец",Vector2(.0,-.96))
		var a:Dictionary=l.sites[key]
		var mark:=n+10*(1+side)
		if a.state==mark:continue
		a.state=mark
		a.age=0.
		a.stroke=0
		a.ready=false
		a.title=["Гумунгус","Торговец","Лишний ключ"][i] if side<0 else (["Следы","Слепок"] if i==2 else ["Петли","Два листа"])[side]
		a.node.mesh=Art.new().build(i,n,side)
		a.tool.visible=side<0 and ((i==0 and n==2) or (i==1 and n in [3,4,6]) or (i==2 and n>=2))
		if a.tool.visible:
			a.tool.position=Vector3.ZERO
			a.tool.rotation=Vector3.ZERO
			a.tool.scale=Vector3.ONE
			a.tool.mesh=Art.new().moving(i,n)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:=route(l)
	if key not in SITES or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	var left:=d.distance_to(Vector2.LEFT*.6)<.3
	var right:=d.distance_to(Vector2.RIGHT*.6)<.3
	var center:=d.length()<.29
	if n==1:
		a.title=("Открыть" if s.tracing else "Жетон") if left else ("Воск" if s.tracing else "Накладные") if right else "Выбери край"
	elif not s.tracing:
		if n==2:
			if d.length()<.22 or d.length()>1.05:a.stroke=0
			if a.stroke<3 and d.distance_to(TURN[a.stroke])<.28:a.stroke+=1
			a.ready=a.stroke==3 and right
			a.tool.position=Vector3(0.,1.11,.13)
			a.tool.rotation.z=PI-minf(2.,maxf(0.,a.stroke-1))*PI*.5
			a.title=["Влево","Вверх","Вправо","Открыть"][a.stroke]
		elif n in [3,4,6]:
			a.tool.position=Vector3(clampf(d.x,-.6,.6),.89,-.26)
			a.ready=(left and n!=4) or (right and n!=6)
			a.title="№17" if left or right else "№71" if center else "Сверить"
		elif n==5:a.title="Сорвать"
	elif n in [2,3,6]:
		var on:bool=right if n==3 else left
		a.age=clampf(a.age+dt*(1. if on else -2.),0.,1.25)
		a.ready=a.age>=1.2 and on
		if n==2:
			a.tool.position.y=a.age
			a.title="Зацепить" if a.ready else "Поднять"
		else:
			a.tool.position=Vector3(.6 if n==3 else -.6,1.1,-.23)
			a.tool.scale.y=(1.45-a.age) if n==3 else .25+.5*a.age
			a.title=("Приложить" if n==3 else "Забрать") if a.ready else "Нагреть" if n==3 else "Остудить"
	elif n==4:
		a.ready=center
		a.tool.position=Vector3(clampf(d.x,-.6,.6),1.,.11)
		a.title="Вдавить" if center else "К замку"
	elif n==5:
		a.ready=d.distance_to(Vector2.DOWN*.61)<.29
		a.tool.position.z=clampf(d.y,0.,.6)
		a.title="Позвать" if a.ready else "Отступи"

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
	if k==KEY:s.signal_event("room",REGION,"market")
	else:s.signal_event("chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Элкил")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i==2 and not room(l)) or (i<2 and l.kind!="market"):return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,k)
	if key!=route(l):l.g.note(hint(s),6.)
	elif not n:
		advance(l,1)
		if i==0:l.g.note("У Гумунгуса на ошейнике №17. "+hint(s),7.)
	elif n==1:
		if d.distance_to(Vector2.LEFT*.6)<.3:advance(l,2)
		elif d.distance_to(Vector2.RIGHT*.6)<.3:advance(l,3)
		else:l.g.note(hint(s),6.)
	elif k==KEY and n==5:finish_job(l,1)
	elif not a.ready:l.g.note(hint(s),6.)
	elif k==KEY:
		if n==2:finish_job(l,0)
		elif n==3:advance(l,4 if d.x<0 else 6)
		else:advance(l,5)
	elif n in [5,6]:finish_job(l,n-5)
	else:advance(l,[5,4,6][n-2])

class Art extends "res://craft24/geometry.gd":
	func animal(small:bool):
		var prior:=start(Vector3(0.,.08,-.62),.17,.5 if small else 1.)
		var fur:=BRONZE if small else Color("b3351d")
		stone(Vector3(0.,.58,-.1),Vector3(.54,.58,.5),fur,CLOTH,12)
		stone(Vector3(0.,1.08,.15),Vector3(.39,.36,.34),fur.lightened(.08),CLOTH,12)
		for d:float in S:
			stone(Vector3(.3*d,1.35,.13),Vector3(.132,.15,.106),fur,CLOTH,9)
			stone(Vector3(.3*d,1.35,.21),Vector3(.08,.091,.049),SOOT,CLOTH,8)
			stone(Vector3(.155*d,1.16,.44),Vector3.ONE*.051,SOOT,CLOTH,7)
			stone(Vector3(.32*d,.15,.19),Vector3(.21,.15,.26),fur,CLOTH,9)
			var paw:=Vector3(.44*d,.54+.14*d,.47+.19*d)
			rod(Vector3(.38*d,.7,0.),paw,.17,fur,CLOTH,9)
			stone(paw,Vector3(.17,.18,.16),fur,CLOTH,9)
			for j in 3:
				var toe:=paw+X*(j-1)*.085+Z*.12
				rod(toe,toe+Z*.085-U*.049,.027,IVORY,CLOTH,5,.008)
		stone(Vector3(0.,1.,.48),Vector3(.22,.16,.2),OAK,CLOTH,10)
		stone(Vector3(0.,1.08,.648),Vector3(.109,.074,.075),DARK,CLOTH,8)
		band(0.,.05,.797,.458,.08,DARK,CLOTH)
		jewel(0.,.77,.519,.087,BRASS)
		frame=prior

	func grille(y:float):
		for j in range(-2,3):box(.27*j,.87+y,-.064,.047,1.46,.047,IRON,METAL)
		box(0.,.19+y,-.064,1.3,.08,.073,BRASS,METAL)

	func leaf(x:float,y:float,z:float,ruby:bool):
		box(x,y,z,.413,.046,.53,IVORY,CLOTH)
		for j in 3:
			box(x,y+.03,z-.17+.087*j,.27-.05*j,.012,.027,SOOT,CLOTH)
		band(x+.08,z+.12,y+.033,.065,.032,ROSE if ruby else PINE,CLOTH,8)

	func moving(i:int,n:int)->Mesh:
		if i==0:
			rod(Vector3.ZERO,X*.56,.046,BRASS,METAL,7)
			jewel(.55,0.,0.,.11,BRASS)
			for j in 2:box(.07+j*.135,.075,0.,.064,.17,.052,BRASS,METAL)
		elif i==1:box(0.,0.,0.,.31,.044,.065,FIRE,METAL)
		elif n==2:grille(0.)
		elif n==5:animal(true)
		else:
			stone(Vector3.ZERO,Vector3(.23,.19,.09),FIRE,CLOTH,11)
			if n==6:box(0.,0.,.09,.18,.086,.036,DARK,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=240+i
		if i==1:
			box(0.,.7,-.49,1.92,.11,.83,BEAM,WOOD)
			for d:float in S:box(d*.71,.34,-.49,.153,.68,.52,OAK,WOOD)
			for j in 3:
				leaf(.6*(j-1),.791+.1*int((n==4 and j==0) or (n==6 and j==2)),-.51,j!=1)
			band(-.68,-.13,.79,.13,.034,BRASS,METAL)
			return finish()
		box(0.,.067,-.61,1.68,.126,1.27,OAK,WOOD)
		for d:float in S:
			for z:float in [-1.19,-.08]:
				box(.78*d,.84,z,.11,1.68,.11,BEAM,WOOD)
				box(.78*d,1.55,z,.135,.1,.135,BRASS,METAL)
			box(.78*d,1.61,-.61,.12,.13,1.24,OAK,WOOD)
			for j in 3:box(.78*d,.82,-.35-.27*j,.043,1.46,.043,IRON,METAL)
		box(0.,1.65,-1.19,1.64,.14,.14,BEAM,WOOD)
		if i==0:
			if side<0:
				animal(false)
				grille(0.)
				jewel(.60,.92,.014,.108,ROSE)
				if n==2:
					for p:Vector2 in TURN:band(p.x,p.y,.02,.12,.03,BRASS,METAL)
			elif side==0:
				for d:float in S:rod(Vector3(d*.72,.16,0.),Vector3(d*.38,.39,.53),.047,IRON,METAL)
				band(0.,-.35,.15,.19,.045,BRASS,METAL)
			else:
				for d:float in S:leaf(.34*d,.16,-.37,true)
		else:
			if side!=0 and n!=5:animal(true)
			if n!=2 and side!=0:grille(1.23 if n==5 else 0.)
			if side<0:
				band(-.6,.05,.009,.29,.054,IRON,METAL)
				band(.6,-.26,.11,.23,.56,BRONZE,METAL)
				stone(Vector3(.6,.746,-.26),Vector3(.157,.23,.155),FIRE,LIGHT,8)
			elif side==0:
				for j in 5:band(.12 if j%2 else -.12,-.43+.235*j,.15 if j<3 else .014,.071,.023,SOOT,CLOTH)
				for d:float in S:rod(Vector3(.37,.16,-.37),Vector3(.57,.16,-.37+d*.18),.033,BRONZE,CLOTH)
			else:
				box(0.,1.,.02,.56,.45,.077,FIRE,CLOTH)
				for d:float in S:jewel(.117*d,1.,.07,.071,DARK)
		return finish()
