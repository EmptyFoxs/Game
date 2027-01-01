extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=193
const REGION:=35
const KEY:=772
const TRACE:=773
const SITES:=["lait193_zena","lait193_crew","lait193_rift","lait193_low","lait193_high","lait193_book"]
const TEMPLE:=[Vector2(-2.95,3.95),Vector2(3.65,3.97),Vector2(0.,1.05)]
const AFTER:=[
	"Зена встала и надела шлем. По её знаку кормчие вывели ладьи из-под удара.",
	"За разрывом остались следы невидимого расчёта. Кормчие приняли людей на борт."
]
const SIGNS:=[
	"По звону двух чаш Лаит вспомнил слова исцеления. Следующий удар сердца будет слышен отчётливее.",
	"Чаша показала запас сил. У разрыва у Лаита хватит времени удержать полог шире."
]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"В храме открой книгу и прочти напев. Или качни малую чашу справа, чтобы измерить силы Лаита.",
		"У нуля видны три знака. Низкий, высокий, низкий. Ударь в большую чашу слева.",
		"Отозвалась первая строка. Теперь в малую чашу справа.",
		"Вернись к большой чаше. Закончишь напев низким звуком.",
		"Пока качается малая чаша, коснись её при равновесии. Золотой отвес должен быть в прорези."
	][stage(s,TRACE)]
	return [
		"Проверь пульс Зены у носилок или укрой расчёт пологом у разрыва. Лаит удержит одно заклинание.",
		"У носилок дождись золотого всплеска. Коснись сердца на первом ударе.",
		"Не торопись. Уложи второе слово исцеления в следующий удар сердца.",
		"Зена открыла глаза. Передай у носилок её приказ кормчим.",
		"Встань на южную метку у разрыва. Останься под обручем, пока он не коснётся земли.",
		"Первый прошёл. Удержи полог на северной метке для второго.",
		"Оба скрыты. У разрыва отправь расчёт к ладьям."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "temple"
		return SITES[[5,3,4,3,4][stage(s,TRACE)]] if l.kind=="temple" else "exit"
	if l.kind!="city":return "exit"
	return SITES[2 if stage(s)>=4 else 0]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Зена" if side==0 else ("Дать приказ" if n==3 else "Проверить пульс")
		1:return "Отпечатки сапог" if side==1 else "Накрыть пологом"
		2:return "Разрыв" if side>=0 else ("Отправить расчёт" if n==6 else "Край разрыва")
		3:return "Большая чаша"
		4:return "Малая чаша"
		_:return "Нулевая строка" if side>=0 else "Открыть книгу"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","temple"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (s.current()!=ID or not s.active or not applies(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,4 if i==2 else i) if i<3 else TEMPLE[i-3]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,2,4]:
				var moving:=MeshInstance3D.new()
				moving.mesh=Art.new().moving(i)
				moving.material_override=node.material_override
				moving.cast_shadow=node.cast_shadow
				node.add_child(moving)
				l.sites[key].moving=moving
			if i<2:
				var folk:=[]
				if i==0:
					var zena:=Figure.new()
					node.add_child(zena)
					zena.make("Зена")
					zena.position=Vector3(-.57,0.,-.73)
					zena.rotation.y=.43
					folk.append(zena)
				else:
					for j in 2:
						var person:Node3D=l.streets._actor("guard",p+Vector2(-.45+.9*j,-.48),.34)
						person.reparent(node)
						folk.append(person)
				l.sites[key].folk=folk
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.age=0.
		item.lit=false
		if i==0:
			item.folk[0].visible=side==0 or n==3
			item.moving.visible=n in [1,2]
		if i==1:
			for j in 2:item.folk[j].visible=side!=1 and n<5+j
		if i==2:
			item.moving.visible=n in [4,5]
			item.moving.position.z=1.35 if n==4 else -1.35
		if i==4:
			item.moving.visible=n==4
			item.moving.position.y=1.68

static func move_to(l,n:int,msg:=""):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(msg if not msg.is_empty() else hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("room",REGION,"temple")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

# A beat cannot be reused. Only a completed word or a safe crewman survives a save.
static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,TRACE if s.tracing else KEY)
	var i:=-1
	if s.tracing and l.kind=="temple" and n==4:i=4
	if not s.tracing and l.kind=="city":
		if n in [1,2]:i=0
		if n in [4,5]:i=2
	if i<0 or not l.sites.has(SITES[i]):return
	var item:Dictionary=l.sites[SITES[i]]
	item.age+=dt
	if i==0:
		var beat:float=fmod(item.age,2.1)
		var on_beat:=absf(beat-1.3)<(.58 if result(s,TRACE)==0 else .36)
		if on_beat and not item.lit and l.near(SITES[0]):l.g.sound.play("heavy")
		item.lit=on_beat
		item.moving.position.y=1.05+.65*maxf(0.,1.-absf(beat-1.3))
		item.moving.scale=Vector3.ONE*(1.55 if item.lit else .69)
		item.title="Исцелить!" if item.lit else "Слушать сердце"
	elif i==4:
		item.moving.rotation.z=.87*cos(item.age*1.78)
		item.lit=absf(item.moving.rotation.z)<.36
		item.title="Замерить!" if item.lit else "Ждать равновесия"
	else:
		var point:Vector2=item.pos+Vector2(0.,item.moving.position.z)
		var radius:=1.12 if result(s,TRACE)==1 else .72
		item.age=fmod(item.age,3.)
		item.moving.position.y=.04+maxf(0.,2.15-item.age)
		if item.age>=2.15 and not item.lit:
			item.lit=true
			if point.distance_to(l._pos())<=radius:move_to(l,n+1)
			elif l.near(SITES[2]):l.g.note("Дозор заметил движение. Встань под опускающийся обруч.",3.)
		elif item.age<2.15:item.lit=false

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<3 else "temple") or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	if i in [3,4]:l.g.sound.play("reply" if i==3 else "chime")
	match i:
		0:
			if n==3:finish_job(l,0)
			elif n in [0,4]:move_to(l,1)
			elif n in [1,2] and l.sites[key].lit:move_to(l,n+1)
			else:l.g.note(hint(s),5.)
		1:
			if n in [0,1]:move_to(l,4)
			else:l.g.note(hint(s),5.)
		2:
			if n==6:finish_job(l,1)
			else:l.g.note(hint(s),5.)
		3:
			if n==3:finish_job(l,0)
			elif n==1:move_to(l,2)
			elif n==2:move_to(l,1,"Два низких подряд. Прочти напев с начала.")
			else:l.g.note(hint(s),5.)
		4:
			if n==4:
				if l.sites[key].lit:finish_job(l,1)
				else:l.g.note(hint(s),5.)
			elif n==2:move_to(l,3)
			elif n==3:move_to(l,1,"Два высоких подряд. Вернись к первой строке.")
			else:move_to(l,4)
		5:move_to(l,1)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		if i==0:jewel(0.,0.,0.,.17,BRASS,LIGHT)
		if i==4:
			rod(Vector3.ZERO,-U*.72,.028,BRONZE,METAL)
			jewel(0.,-.72,0.,.13,BRASS,LIGHT)
		if i==2:
			for j in 24:
				rod(X*cos(TAU*j/24.)*.69+Z*sin(TAU*j/24.)*.69,X*cos(TAU*(j+1)/24.)*.69+Z*sin(TAU*(j+1)/24.)*.69,.037,BRASS,LIGHT,5)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1930+i
		match i:
			0:
				for d:float in S:rod(X*d*1.22+U*.52-Z*.38,X*d*1.22+U*.52+Z*.38,.052,BEAM,WOOD)
				for a:float in S:
					rod(X*1.22+U*.5+Z*.38*a,-X*1.22+U*.5+Z*.38*a,.064,BEAM,WOOD)
					for b:float in S:box(a*.83,.28,.36*b,.09,.56,.09,BRONZE,METAL)
				box(0.,.55,0.,1.94,.1,.73,IVORY,CLOTH)
				if side!=0 and n!=3:
					stone(U*.77+X*.65,Vector3(.19,.19,.19),Color("d6a27c"),CLOTH,9)
					stone(U*.74-X*.18,Vector3(.68,.17,.32),PINE,CLOTH,12)
					for d:float in S:box(.29*d-.12,.8,0.,.083,.29,.67,IVORY,CLOTH)
			1:
				for j in 6:
					box(.28*(j%2)-.15,.045,.3*j-.75,.15,.065,.26,SOOT,STONE)
				if n in [4,5] or side==1:
					for d:float in S:rod(X*.92*d,U*1.88+X*.92*d,.04,BRONZE,METAL)
					box(0.,1.86,0.,1.94,.09,1.37,WATER_BLUE,GLASS)
			2:
				for d:float in S:
					rod(X*d*.85,U*1.83+X*d*.67,.14,IRON,METAL,7)
					rod(U*1.83+X*d*.67,U*2.29,.13,BRASS,METAL,7)
				jewel(0.,2.1,0.,.295,WATER_BLUE,LIGHT)
				if n in [4,5]:box(0.,.022,1.35 if n==4 else -1.35,1.31,.043,1.31,BRONZE,METAL)
			3,4:
				band(0.,0.,.05,.46,.56,BEAM,WOOD)
				band(0.,0.,.61,.56,.08,BRONZE,METAL)
				ring(0.,0.,.69,.27,.42 if i==3 else .29,.25,BRASS,METAL)
				if i==4:
					for d:float in S:rod(X*d*.47+U*.68,X*d*.47+U*1.68,.044,IRON,METAL)
					rod(X*.47+U*1.68,-X*.47+U*1.68,.04,BRONZE,METAL)
			5:
				box(0.,.49,0.,.97,.97,.68,BEAM,WOOD)
				box(0.,1.,0.,1.29,.11,.86,IVORY,CLOTH)
				for j in 3:box(.37*(j-1),1.07,0.,.18,.05,.43 if j==1 else .22,PINE if side==0 else BRONZE,METAL)
				if side==0:
					rod(X*.36+U*1.11,-X*.36+U*1.11,.033,PINE,CLOTH)
				elif side==1:
					jewel(0.,1.18,0.,.18,WATER_BLUE,GLASS)
				elif n in [2,3]:
					jewel((n-3)*.37,1.13,0.,.08,BRASS)
		return finish()
