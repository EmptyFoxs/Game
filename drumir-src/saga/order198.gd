extends RefCounted

const ID:=198
const REGION:=25
const KEY:=792
const TRACE:=793
const SITES:=["order198_board","order198_turn","order198_wedge","order198_arch"]
const AFTER:=[
	"Конь увёл повозку Кравченко. Носилки миновали сходни, стража опустила створ.",
	"Повозка Кравченко уже под навесом. Носилки прошли свободно, боковой проезд оставили лекарям."
]
const SIGNS:=[
	"Клин под притолокой. К носильщикам снова можно пройти короткой тропой.",
	"Обломки ушли в жёлоб. На тропе теперь пройдёт даже повозка."
]

static func valid(k:int,n:int)->bool:
	return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=2))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"dungeon",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or not s.oath) and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func city(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("exit")

static func hint(s)->String:
	var l=s.g.locals
	if s.tracing:
		if not s.witness.Crystal194.room(l) or not l.done("secret"):return "За указателем Белого дозора спустись в Ледяные катакомбы. Подними решётку."
		return ["Вынь клин из распорки или раскачай завал над жёлобом.",
			"Подопри клином свод над завалом.",
			"Дождись, когда камень окажется над жёлобом. Сбрось его или подопри свод клином."][stage(s,TRACE)]
	if not city(l):return "Вернись к указателям на площади Белого дозора."
	return ["Выпусти коня перед повозкой Кравченко или поверни стрелку на боковой проезд.",
		"Когда повозка минует золотую черту, выпусти носилки следом.",
		"Дождись прохода носилок и опусти створ за ними.",
		"Проведи коня на боковой проезд у щита.",
		"Встань у левого золотого следа. Отсюда подтолкни повозку.",
		"Веди повозку вдоль следов через среднюю метку.",
		"Доведи её до правого следа. Не отпускай на склоне.",
		"Повозка у навеса. Переведи стрелку обратно для носильщиков."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if not s.tracing:return SITES[1 if stage(s)==7 else 0] if city(l) else "exit"
	if city(l):return "dungeon"
	if not s.witness.Crystal194.room(l):return "exit"
	if not l.done("secret"):return "secret"
	return SITES[3 if stage(s,TRACE) else 2]

static func install(l):
	var s=l.g.saga
	var plaza:=city(l)
	if not plaza and not s.witness.Crystal194.room(l):return
	var k:=KEY if plaza else TRACE
	var side:=result(s,k)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,k)
	var names:=["Выпустить коня","Боковая стрелка","Снять клин","Поднять завал"]
	if plaza:
		if side>=0:
			names[0]="Створ закрыт" if not side else "У навеса"
			names[1]="К лекарям" if side else "На пристань"
		elif n==3:names[0]="Взять повод"
		elif n>=4:
			names[0]="У навеса" if n==7 else "Вести повозку"
			names[1]="Для носилок" if n==7 else "Сбросить"
	else:
		if side>=0:
			names[2]="Распорка"
			names[3]="Короткая тропа" if not side else "Широкая тропа"
		elif n==1:names[3]="Вбить клин"
	var points:Array=[]
	if not plaza and not l.sites.has(SITES[2]):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.sites.secret.pos],SITES.slice(2))
		if points.size()!=2:return
	for i in ([0,1] if plaza else [2,3]):
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,1 if i else 5) if plaza else points[i-2]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material if plaza else l.hollows._material
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"phase":0.,"aligned":false,"parts":[]}
			if i in [0,3]:
				var cue:=StandardMaterial3D.new()
				cue.vertex_color_use_as_albedo=true
				for j in (2 if plaza else 1):
					var part:=MeshInstance3D.new()
					node.add_child(part)
					part.material_override=cue
					part.cast_shadow=node.cast_shadow
					part.mesh=Art.new().part(j if plaza else 2)
					l.sites[key].parts.append(part)
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(1+side)
		if item.state==mark:continue
		item.title=names[i]
		item.state=mark
		item.phase=0.
		item.aligned=false
		item.node.mesh=Art.new().model(i,n,side)
		if i==0:
			item.parts[0].position=Vector3(.99 if side>=0 or n in [2,7] else 0. if n==6 else -.99,.0,-.42 if side==1 or n>=3 else -.13)
			item.parts[1].position=Vector3(.91 if side>=0 else -.91,0.,.44)
		if i==3:
			item.parts[0].position=Vector3(-.91 if side==1 else 0.,1.75 if not side else .46,0.)

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="":return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var key:String=SITES[3 if s.tracing else 0]
	if not l.sites.has(key):return
	var item:Dictionary=l.sites[key]
	if not s.tracing and n in [4,5,6]:
		var d:Vector2=l._pos()-item.pos
		if n>4 and (absf(d.y-1.)>.62 or absf(d.x) > 1.55):
			advance(l,4)
			return
		if n>4:item.parts[0].position.x=clampf(d.x,-1.,1.)
		if d.distance_to(Vector2(n-5,1.))<.39:advance(l,n+1)
	elif (s.tracing and n==2) or (not s.tracing and n in [1,2]):
		item.phase=fmod(item.phase+dt,3.6)
		var fraction:=clampf(item.phase/1.9,0.,1.)
		item.parts[0 if s.tracing else n-1].position.x=lerpf(-.96,.96,fraction)
		item.aligned=fraction>=(.68 if not s.tracing and result(s,TRACE)>=0 else .8)
		var callout:="Сбросить!" if s.tracing else "Пустить носилки!" if n==1 else "Закрыть створ!"
		item.title=callout if item.aligned else "Ждать у черты"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	if s.tracing and n==1:l.g.sound.play("chime")
	if not s.tracing and n==2:l.g.sound.play("parry")
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:
		l.g.sound.play("crystal")
		s.signal_event("landmark",REGION,"")
	else:
		l.g.sound.play("chime" if not side else "echo")
		s.signal_event("secret",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Эрик")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if i<2 else SIGNS[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if s.tracing:
		if not l.done("secret"):l.g.note(hint(s),6.)
		elif i==2:advance(l,1)
		elif n==0:advance(l,2)
		elif n==1:finish_job(l,0)
		elif l.sites[key].aligned:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif i==1:
		if n==7:finish_job(l,1)
		else:advance(l,0 if n>=3 else 3)
	elif n==0:advance(l,1)
	elif n==3:advance(l,4)
	elif n==1 and l.sites[key].aligned:advance(l,2)
	elif n==2 and l.sites[key].aligned:finish_job(l,0)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func part(j:int)->Mesh:
		if j==0:
			box(0.,.46,0.,1.01,.22,.54,OAK,WOOD)
			box(0.,.81,0.,.91,.51,.48,ROSE,CLOTH)
			for a:float in S:
				for b:float in S:rod(Vector3(a*.33,.23,b*.25),Vector3(a*.33,.23,b*.36),.22,BRONZE,METAL,9)
		elif j==1:
			for a:float in S:box(0.,.41,.16*a,1.24,.08,.08,BEAM,WOOD)
			box(0.,.45,0.,.86,.14,.35,IVORY,CLOTH)
			box(0.,.54,0.,.17,.04,.35,ROSE,CLOTH)
		else:stone(Vector3.ZERO,Vector3(.43,.49,.4),WATER_BLUE,GLASS,13)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		match i:
			0:
				box(0.,.1,0.,3.18,.14,1.24,BEAM,WOOD)
				box(.58,.19,0.,.095,.06,1.25,BRASS,METAL)
				for a:float in S:box(.59,.86,.57*a,.085,1.4,.085,BRONZE,METAL)
				if side==0:box(.59,.71,0.,.1,.28,1.28,ROSE,WOOD)
				if n>=4 and n<7:
					for j in 3:band(j-1.,1.,.09,.29,.11,BRASS if j==n-4 else IVORY,METAL)
			1:
				box(0.,.89,0.,.18,1.78,.18,BEAM,WOOD)
				box(0.,1.42,0.,1.23,.34,.14,OAK,WOOD)
				var a:=1. if side==1 or n>=3 else -1.
				for b:float in S:rod(Vector3(.31*a,1.42+.13*b,.11),Vector3(.54*a,1.42,.11),.051,BRASS,METAL,6)
			2:
				box(0.,.44,0.,.55,.81,.55,BEAM,WOOD)
				if n!=1 and side!=0:stone(U*.99,Vector3(.18,.39,.24),BRASS,METAL,7)
			3:
				for a:float in S:box(.73*a,.68,0.,.19,1.36,.24,IRON,METAL)
				box(0.,1.38,0.,1.72,.21,.44,BEAM,WOOD)
				box(.96,.075,0.,.65,.15,.9,BRASS if side<0 else SOOT,METAL)
				if side==0:rod(Vector3(-.74,.06,0.),U*1.37,.12,BRASS,METAL,6)
		return finish()
