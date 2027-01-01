extends RefCounted

const ID:=235
const REGION:=34
const KEY:=940
const TRACE:=941
const SITES:=["bench235_share","bench235_echo","bench235_vendor","bench235_slices","bench235_tally"]
const MARKET:=[Vector2(0.,1.04),Vector2(-2.59,2.42),Vector2(2.73,.04)]
const AFTER:=[
	"На скамейке осталась половина каравая. Ноль Пятый открыл нижнему дозору убежище в кладке.",
	"На скамейке вычерчен ход под купол. Глухой камень рядом с пустотой отмечен мелом."
]
const SIGNS:=[
	"У разносчика пахнет свежими ломтиками. Долг за сегодняшнюю порцию он вычеркнул.",
	"Две тысячи зим на одной дощечке. Таких дощечек в связке пятьдесят."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"На рынке найди разносчика хрустящих ломтиков.",
		"Отработай порцию у жаровни или разбери старые долги на счётной доске.",
		"Переверни ломтик, как подрумянится. На второй стороне сними с огня.",
		"Сведи зарубки на двух половинках. От самой длинной слева иди к двойной справа."
	][stage(s,TRACE)]
	return [
		"Расспроси Ноля Пятого о следах зубов на опоре.",
		"Раздели хлеб на скамье или простучи надкушенную стену.",
		"У скамьи отломи горбушку слева и отнеси на правый край.",
		"Сравни звук камней. Сначала постучи по цельному справа, потом найди пустоту.",
		"Отнеси угольный оттиск Нолю Пятому на скамью."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind=="city":return "market"
		return SITES[[2,3,3,4][stage(s,TRACE)]] if l.kind=="market" else "exit"
	if l.kind!="city":return "exit"
	return "companion" if not stage(s) else SITES[int(stage(s)==3)]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","market"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var city:bool=l.kind=="city"
	var k:=KEY if city else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=live(s) and k==job(s)
	for i in ([0,1] if city else [2,3,4]):
		var key:String=SITES[i]
		var keep:bool=side>=0 and (i in [0,2] or (i==1 and side==1))
		if not keep and not active:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,2][i]) if city else MARKET[i-2]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var part:=MeshInstance3D.new()
			part.material_override=node.material_override
			part.cast_shadow=node.cast_shadow
			node.add_child(part)
			l.sites[key]={"node":node,"pos":p,"key":key,"part":part,"state":-1}
			if i==2:l.sites[key].person=l.g.castbook.spawn(node,"Разносчик",Vector2(-.66,-.49))
		var a:Dictionary=l.sites[key]
		var tag:=n+10*(side+1)
		if a.state==tag:continue
		a.state=tag
		a.node.mesh=Art.new().build(i,n,side)
		a.title=["Разделить хлеб","Кладка","Разносчик","Жарить","Зарубки"][i]
		if i==0 and n==4:a.title="Начертить"
		if side>=0:a.title=["Укрытие" if side==0 else "План","Пустота","Ломтики" if side==0 else "Счёт"][i]
		a.age=0.
		a.first=false
		a.ready=false
		a.part.visible=active and n==[2,3,-1,2,3][i]
		if a.part.visible:
			if i==3:
				if not a.has("crusts"):
					a.crusts=[Art.new().moving(i,0),Art.new().moving(i,1),Art.new().moving(i,2)]
				a.part.mesh=a.crusts[0]
			else:a.part.mesh=Art.new().moving(i)
			a.part.position=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n not in [2,3]:return
	var i:=n+1 if s.tracing else n-2
	if not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var p:Vector2=l._pos()-a.pos
	var left:=p.distance_to(Vector2.LEFT*.62)<.32
	var right:=p.distance_to(Vector2.RIGHT*.62)<.32
	match i:
		0:
			if left:a.first=true
			if p.length()>1.18:a.first=false
			var x:=clampf(p.x,-.62,.62) if a.first else -.62
			a.part.position=Vector3(x,.77+(.62-absf(x))*.6,-.42)
			a.ready=right and a.first
			a.title="Поделиться" if a.ready else "К тарелке" if a.first else "К хлебу"
		1:
			a.part.position=Vector3(clampf(p.x,-.62,.62),.98,-.17)
			a.ready=left if a.first else right
			a.title=("Оттиск" if a.first else "Постучать") if a.ready else "Пустой звук" if left else "Вправо" if not a.first else "Влево"
		3:
			a.age+=dt
			if a.age>=4.:
				a.first=false
				a.age=0.
			a.ready=a.age>=1.65 and a.age<3.12
			a.part.rotation.z=(PI if a.first else 0.)+.08*sin(a.age*8.)
			a.part.position=Vector3(.0,.87+absf(sin(a.age*6.))*.065,-.48)
			a.part.scale=Vector3.ONE*(.8+minf(1.,a.age/1.65)*.28)
			var crust:Mesh=a.crusts[1 if a.ready else 2 if a.age>=3.12 else 0]
			if a.part.mesh!=crust:a.part.mesh=crust
			a.title=("Готово" if a.first else "Перевернуть") if a.ready else "Горит!" if a.age>=3.12 else "Шипит"
		4:
			if left:a.first=true
			if a.first and (absf(p.y)>.38 or absf(p.x)>1.08):a.first=false
			a.ready=a.first and right
			var x:=clampf(p.x,-.62,.62) if a.first else -.62
			a.part.position=Vector3(x,1.14,-.39)
			a.title="Свести" if a.ready else "Веди вправо" if a.first else "К длинной"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func listen(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("companion") or l.visitor!="Ноль Пятый":return false
	var s=l.g.saga
	if not live(s) or s.tracing:return false
	if not stage(s):advance(l,1)
	else:l.g.note(hint(s),6.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Ноль Пятый")
	return true

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,"Ноль Пятый")
	else:s.signal_event("room",REGION,"market")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ноль Пятый" if k==KEY else "Разносчик")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("city" if i<2 else "market"):return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	if i==2 and not n:advance(l,1)
	elif n>=1 and n<=3 and i!=2 and n!=[2,3,-1,2,3][i]:advance(l,[2,3,-1,2,3][i])
	elif i==0 and n==4:finish_job(l,1)
	elif not a.ready:l.g.note(hint(s),6.)
	elif i==1:
		if a.first:advance(l,4)
		else:
			a.first=true
			a.ready=false
			l.g.note("Справа глухо. Где камень отзовётся эхом, приложи уголь.",5.)
	elif i==3 and not a.first:
		a.first=true
		a.ready=false
		a.age=0.
		l.g.note("Теперь обжарь вторую сторону до золотистой корочки.",5.)
	else:finish_job(l,int(i==4))

class Art extends "res://craft24/geometry.gd":
	func moving(i:int,tone:=0)->Mesh:
		match i:
			0:stone(Vector3.ZERO,Vector3(.26,.15,.15),Color("f5b659"),CLOTH,12)
			1:
				rod(-X*.25-U*.32,U*.02,.04,OAK,WOOD)
				stone(Vector3.ZERO,Vector3(.18,.1,.11),IRON,METAL,9)
			3:
				band(0.,0.,-.028,.31,.065,[IVORY,FIRE,SOOT][tone],CLOTH)
				for j in 3:rod(-X*.18+Z*(j-1)*.1+U*.02,X*.18+Z*(j-1)*.1+U*.02,.017,OAK,CLOTH)
			4:
				box(0.,0.,0.,.32,.8,.068,BRASS,METAL)
				for j in 2:box(.11*j-.05,.0,.04,.035,.62,.045,SOOT,CLOTH)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=235+i
		match i:
			0:
				for d:float in S:
					box(.62*d,.29,-.49,.13,.59,.44,BEAM,WOOD)
					box(.62*d,.6,-.48,.56,.042,.42,IVORY,CLOTH)
				box(0.,.54,-.5,1.94,.11,.6,OAK,WOOD)
				if side==1 or n==4:
					box(0.,.65,-.47,1.41,.047,.55,IVORY,CLOTH)
					for d:float in S:rod(Vector3(.6*d,.69,-.33),Vector3(.0,.69,-.64),.027,SOOT,CLOTH)
					jewel(.62,.71,-.31,.066,ROSE)
				else:
					stone(Vector3(-.62,.74,-.48),Vector3(.24,.125,.16),OAK,CLOTH,10)
					if side==0:stone(Vector3(.62,.74,-.48),Vector3(.24,.125,.16),BRASS,CLOTH,10)
					elif n!=2:stone(Vector3(-.32,.74,-.48),Vector3(.19,.125,.16),BRASS,CLOTH,10)
			1:
				for row in 4:
					for col in 3:
						if not col and row==3:continue
						box(.59*(col-1),.18+.36*row,-.51,.57,.34,.45,STONE_GREY if col else IRON,STONE)
				if side==1 or n==4:
					for d:float in S:rod(Vector3(-.62+.16*d,.66,-.26),Vector3(-.62-.16*d,1.03,-.26),.033,IVORY,CLOTH)
			2:
				band(.4,-.43,.0,.43,.75,BEAM,WOOD)
				band(.4,-.43,.75,.49,.07,OAK,WOOD)
				if side==0:
					ring(.4,-.43,.82,.22,.96,.37,ROSE,CLOTH)
					for j in 4:band(.4,-.43,.91+.056*j,.27,.04,FIRE,CLOTH)
					rod(Vector3(.18,1.14,-.44),Vector3(.62,1.14,-.44),.052,IVORY,CLOTH)
				elif side==1:
					for j in 6:box(.19+.08*j,.91,-.44,.055,.23,.53,IVORY if j%2 else OAK,WOOD)
					rod(Vector3(.15,.96,-.44),Vector3(.71,.96,-.44),.034,ROSE,CLOTH)
				else:
					ring(.4,-.43,.82,.22,.96,.37,ROSE,CLOTH)
					for j in 5:band(.4,-.43,.91+.042*j,.255,.04,BRASS,CLOTH)
			3:
				band(0.,-.46,.1,.49,.48,IRON,METAL)
				for j in 7:jewel(.325*cos(j*TAU/7.),.625,-.46+.325*sin(j*TAU/7.),.11,FIRE,GLASS)
				ring(0.,-.46,.68,.39,.79,.51,SOOT,METAL)
				rod(X*.37+Vector3(0.,.76,-.46),X*.94+Vector3(0.,.95,-.46),.06,BEAM,WOOD)
			4:
				for d:float in S:box(.63*d,.83,-.5,.075,1.63,.085,BRONZE,METAL)
				box(0.,1.15,-.53,1.69,.82,.092,OAK,WOOD)
				for j in 11:box(-.6+.12*j,1.36,-.47,.043,.6 if j==0 or j>8 else .33,.031,IVORY,CLOTH)
		return finish()
