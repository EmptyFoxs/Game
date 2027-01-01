extends RefCounted

const ID:=221
const REGION:=34
const KEY:=884
const TRACE:=885
const SITES:=["jean221_sergeant","jean221_list","jean221_watch","jean221_registry","jean221_wheel","jean221_wire"]
const SPOTS:=[Vector2(0.,1.),Vector2(-2.79,.26),Vector2(2.79,.26)]
const AFTER:=[
	"Под жалобой Жана появились имена пропавшей смены.",
	"На посту остался приказ об утилизации. Жан снял слепок печати."
]
const SIGNS:=[
	"В строке № 79 снова видна подпись Жана.",
	"Шнур от ведомости идёт к надсмотрщику № 12."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В замке разверни реестр на странице безымянных.",
		"Слева запусти печатное колесо, чтобы вернуть Жану имя. Или справа распутай шнур приказа.",
		"Останови колесо на номере Жана. Под перчаткой у него 79.",
		"Встань на синий узел и оттяни шнур к себе до золотой скобы. Не сходи с дорожки.",
		"Покажи писарю у реестра, чья печать на приказе."
	][stage(s,TRACE)]
	return [
		"У стены Цитадели найди Жана с двумя шевронами.",
		"Собери обе части жалобы на доске, начни с любой. Или смени Жана у караульной будки.",
		"Правый обрывок ещё свободен. Приколи его к правому краю доски.",
		"Слева нет списка имён. Приколи его у левого края доски.",
		"Встань напротив шва и прижми печать сразу к двум листам.",
		"Стой на круге у будки. Первый взмах флага пропусти, на второй ответь караулу.",
		"Отнеси принятую жалобу Жану."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind!="castle":return "castle" if l.kind=="city" else "exit"
		return SITES[[3,4,4,5,3][stage(s,TRACE)]]
	if l.kind!="city":return "exit"
	return SITES[[0,1,1,1,1,2,0][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return ("Имена смены" if not side else "Приказ") if side>=0 else "Подать жалобу" if n==6 else "Жан"
		1:return "Скрепить" if n==4 else "Список" if n==6 else "Приколоть лист"
		2:return "На пост" if n==5 else "Сменить Жана"
		3:return ("Сержант № 79" if not side else "Печать № 12") if side>=0 else "Сдать печать" if n==4 else "Реестр"
		4:return "Колесо" if n==2 else "Пустить набор"
		_:return "К синему узлу" if n==3 else "Найти шнур"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","castle"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	var active:bool=live(s) and k==job(s)
	if k==KEY and (active or side>=0) and l.visitor=="Жан" and l.sites.has("companion"):
		if l.target=="companion":l.stop()
		l.sites.companion.node.hide()
		l.sites.companion.node.queue_free()
		l.sites.erase("companion")
		l.visitor=""
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if not active and (side<0 or i%3!=0):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,4,5][i]) if k==KEY else SPOTS[i-3]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i==0:l.sites[key].person=l.g.castbook.spawn(node,"Жан",Vector2(-.7,-.51))
			if i in [2,4,5]:
				var tip:=MeshInstance3D.new()
				tip.mesh=Art.new().moving(i)
				tip.material_override=node.material_override
				tip.cast_shadow=node.cast_shadow
				node.add_child(tip)
				l.sites[key].tip=tip
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==it.state:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.pulse=0
		it.drawn=-1.
		if i in [2,4,5]:
			it.tip.visible=(i==2 and n==5) or (i==4 and n==2) or (i==5 and n==3)
			it.tip.position=Vector3(-.71,1.4,-.98) if i==2 else Vector3(0.,.86,-.49) if i==4 else Vector3(0.,.28,-.26)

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
	if k==KEY:s.signal_event("meet",REGION,"Жан")
	else:s.signal_event("room",REGION,"castle")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Жан")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if not s.tracing and n==5 and l.sites.has(SITES[2]):
		var post:Dictionary=l.sites[SITES[2]]
		var on_watch:bool=l._pos().distance_to(post.pos)<.7
		post.age=fmod(post.age+dt,5.) if on_watch else 0.
		post.pulse=1 if post.age>=.8 and post.age<1.73 else 2 if post.age>=2.64 and post.age<4.31 else 0
		post.tip.position.y=1.24+.52*post.pulse
		post.title="В круг" if not on_watch else ["Ждать","Первый флаг","Сдать пост"][post.pulse]
	elif s.tracing and n==2 and l.sites.has(SITES[4]):
		var wheel:Dictionary=l.sites[SITES[4]]
		wheel.age=fmod(wheel.age+dt,5.4)
		wheel.pulse=floori(wheel.age/1.8)
		wheel.tip.rotation.y=TAU*wheel.age/5.4-5.*PI/6.
		wheel.title="Отпечатать № "+str(78+wheel.pulse)
	elif s.tracing and n==3 and l.sites.has(SITES[5]):
		var wire:Dictionary=l.sites[SITES[5]]
		var d:Vector2=l._pos()-wire.pos
		if absf(d.x)>.4 or d.y<wire.drawn-.34 or d.y>wire.drawn+.36:wire.drawn=-1.
		if d.distance_to(Vector2(0.,-.26))<.23:wire.drawn=-.26
		if wire.drawn>=-.26:
			wire.drawn=maxf(wire.drawn,d.y)
			wire.title="Вытянуть"
			wire.tip.position.z=wire.drawn
			if wire.drawn>=.87:advance(l,4)
		else:
			wire.title="К синему узлу"
			wire.tip.position.z=-.26

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var k:=KEY if i<3 else TRACE
	if l.kind!=("city" if k==KEY else "castle"):return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-it.pos
	if i in [0,3] and n==0:advance(l,1)
	elif i==0 and n==6:finish_job(l,0)
	elif i==1 and n in [1,2,3,4]:
		if absf(d.y)>.61:l.g.note("Подойди к доске.",4.)
		elif n==4:
			if absf(d.x)<.33:advance(l,6)
			else:l.g.note("Печать должна лечь на стык.",4.)
		elif absf(absf(d.x)-.82)>.31:l.g.note("Встань на один из боковых знаков.",5.)
		else:
			var piece:=2 if d.x<0. else 3
			if piece==n:l.g.note("Здесь уже есть лист.",4.)
			else:advance(l,piece if n==1 else 4)
	elif i==2 and n==1:advance(l,5)
	elif i==2 and n==5:
		if it.pulse==2 and d.length()<.7:finish_job(l,1)
		else:l.g.note(hint(s),5.)
	elif i==3 and n==4:finish_job(l,1)
	elif i==4 and n==1:advance(l,2)
	elif i==4 and n==2:
		if it.pulse==1:finish_job(l,0)
		else:l.g.note("Чужой номер. Дождись строки 79.",5.)
	elif i==5 and n==1:advance(l,3)
	else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		if i==2:
			box(.36,0.,0.,.72,.43,.054,ROSE,CLOTH)
			for h in [-.1,.1]:box(.36,h,.036,.64,.053,.032,BRASS,METAL)
		elif i==4:
			band(0.,0.,0.,.52,.15,IRON,METAL)
			for j in 3:
				var p:=Vector2.from_angle(TAU*j/3.)*.34
				band(p.x,p.y,.15,.16,.09,BRASS if j==1 else IVORY,METAL)
				for h in j+1:jewel(p.x+.087*(h-j*.5),.26,p.y,.04,SOOT)
		else:
			band(0.,0.,0.,.18,.1,BRASS,METAL)
			jewel(0.,.12,0.,.095,ROSE)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2210+i
		match i:
			0,3:
				box(.12,.41,-.34,1.16,.78,.72,OAK,WOOD)
				box(.12,.84,-.34,1.38,.1,.85,BEAM,WOOD)
				box(.12,.91,-.34,.93,.05,.72,IVORY,CLOTH)
				for j in 4:box(.09,.95,-.59+.13*j,.71,.03,.046,SOOT,WOOD)
				if side==0:
					for j in 4:box(-.16+.14*j,.96,-.1,.08,.038,.11,WATER_BLUE,GLASS)
					rod(Vector3(.38,.96,-.41),Vector3(.69,1.68,-.56),.04,BRASS,METAL)
					rod(Vector3(.51,1.28,-.47),Vector3(.69,1.68,-.56),.13,IVORY,CLOTH,7,.016)
				if side==1:
					band(.25,-.22,.97,.23,.092,ROSE,CLOTH)
					band(.25,-.22,1.06,.155,.09,BRASS,METAL)
					for sign:float in S:jewel(.25+sign*.07,1.14,-.22,.042,SOOT)
			1:
				for sign:float in S:
					box(.91*sign,.95,-.88,.14,1.89,.16,BEAM,WOOD)
					band(.82*sign,0.,.05,.31,.055,WATER_BLUE,GLASS)
				box(0.,1.2,-.88,2.21,1.11,.12,OAK,WOOD)
				for j in 2:
					if n==2+j or n in [4,6]:
						var x:=(j-.5)*.86
						box(x,1.22,-.77,.86,.87,.064,IVORY,CLOTH)
						for h in 5:box(x,.965+.121*h,-.72,.65,.046,.034,SOOT,WOOD)
						jewel(x,1.59,-.71,.07,BRASS)
				if n==4:band(0.,0.,.06,.28,.057,BRASS,METAL)
				if n==6:jewel(0.,1.22,-.66,.2,ROSE)
			2:
				band(0.,0.,.04,.68,.06,BRASS,METAL)
				for sign:float in S:
					box(.71*sign,1.21,-.98,.15,2.42,.15,BEAM,WOOD)
					jewel(.71*sign,2.46,-.98,.127,BRASS)
				box(0.,2.02,-1.34,1.88,.21,1.07,OAK,WOOD)
				box(0.,1.08,-1.8,1.42,2.03,.16,IRON,METAL)
				for j in 2:box(0.,.76+j*.34,-1.63,1.08,.18,.16,BRASS,METAL)
			4:
				band(0.,-.49,.04,.67,.28,IRON,METAL)
				band(0.,-.49,.32,.31,.49,BEAM,WOOD)
				band(0.,-.49,.81,.62,.06,BRASS,METAL)
				if n!=2:band(0.,-.49,.87,.48,.1,IRON,METAL)
				rod(Vector3(0.,.97,.1),Vector3(0.,1.11,-.07),.069,ROSE,CLOTH,6,.016)
			5:
				box(0.,.37,-.94,1.13,.72,.8,OAK,WOOD)
				for sign:float in S:
					box(.43*sign,.37,-.94,.09,.79,.86,IRON,METAL)
					band(.41*sign,-.54,.56,.09,.13,BRASS,METAL)
				rod(Vector3(0.,.45,-.52),Vector3(0.,.13,1.),.041,BRASS,WOOD)
				band(0.,-.26,.04,.21,.076,WATER_BLUE,GLASS)
				band(0.,1.,.04,.21,.076,BRASS,METAL)
		return finish()
