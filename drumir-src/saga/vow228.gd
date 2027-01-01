extends RefCounted

# The name in the margin (222) decides which document can reach the envoy.
const ID:=228
const REGION:=12
const KEY:=914
const SITES:=["vow228_runner","vow228_register","vow228_stamp"]
const ROOMS:=["castle","forge"]
const AFTER:=[
	"Копия у посланца. В книге осталось твоё отчество.",
	"Под печатью стояла двойная дань. Посланец вычеркнул лишнюю строку."
]
const TYPE:=[Vector2(-.82,.16),Vector2(.82,.16),Vector2(0.,.83)]
const HEAT:=Vector2(-.77,.3)
const COOL:=Vector2(.77,.3)

static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=7
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>=5)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0
static func destination(s)->String:
	if stage(s) in [4,7]:return "Площадь · Гонец"
	return "Кузница · Печать" if s.promise(ID) else "Замок · Писарь"
static func hint(s)->String:
	if not stage(s):return "В кузнице отдай мастеру бланк с пустой строкой." if s.promise(ID) else "В замке назови писарю отчество, вписанное в Цитадели."
	return ["Слева у писаря набери начало отчества на светлой литере.",
		"Справа добавь окончание. Не ставь точку раньше времени.",
		"У ближнего края приложи точку и сними копию договора.",
		"Вынеси копию на площадь. Передай её гонцу Патриарха.",
		"Слева грей печать на углях до золотого блеска. Затем отведи клещи.",
		"Остуди печать справа в воде, пока светится вторая строка.",
		"Покажи гонцу на площади вторую строку дани."][stage(s)-1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	if stage(s) in [4,7]:return SITES[0] if l.kind=="city" else "exit"
	var side:int=s.promise(ID)
	if l.kind==ROOMS[side]:return SITES[side+1]
	return ROOMS[side] if l.kind=="city" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","castle","forge"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	var i:=ROOMS.find(l.kind)+1
	var key:String=SITES[i]
	if (not done and not live(s)) or (i and i!=side+1):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Ribbon190.place(l,3) if not i else (Vector2(-1.65,.35) if i==1 else Vector2(2.02,.17))
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.position=Vector3(p.x,0.,p.y)
		node.name=key
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var part:=MeshInstance3D.new()
		part.material_override=node.material_override
		part.cast_shadow=node.cast_shadow
		node.add_child(part)
		var actor:Node3D=l.streets._actor("citizen",p+Vector2(-.31,-1.1),.84)
		actor.reparent(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"part":part}
	var a:Dictionary=l.sites[key]
	var mark:=n+8*side+16*int(done)
	if a.state==mark:return
	a.state=mark
	a.node.mesh=Art.new().build(i,side,done,n)
	a.part.visible=i==2 and n in [5,6]
	a.open=false
	a.heat=1. if n==6 else 0.
	if a.part.visible:
		a.part.mesh=Art.new().seal()
		a.part.position=Vector3(-.68,1.,-.4)
	if not i:a.title=("Исправлено" if side else "Копия") if done else ("Передать" if n in [4,7] else "Гонец")
	elif i==1:a.title="Книга" if done or n==4 else ["Писарь","Начало","Окончание","Точка"][n]
	else:a.title="Оттиск" if done or n==7 else ("К углям" if n==5 else "Остудить" if n==6 else "Мастер")

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="forge" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s) or not l.sites.has(SITES[2]):return
	var n:=stage(s)
	if n not in [5,6]:return
	var a:Dictionary=l.sites[SITES[2]]
	var off:Vector2=l._pos()-a.pos
	if n==5:
		a.heat=clampf(a.heat+dt*(.65 if off.distance_to(HEAT)<.42 else -.42),0.,1.)
		a.open=a.heat>=.96
		a.title="Взять!" if a.open else "Греется" if a.heat>.05 else "К углям"
	else:
		a.heat=maxf(0.,a.heat-dt*.19)
		a.open=off.distance_to(COOL)<.42 and a.heat>0.
		a.part.position.x=clampf(off.x,-.68,.68)
		a.title="Остудить" if a.open else "К воде"
		if a.heat<=0.:
			s.witness.progress[KEY]=5
			install(l)
			l.g.note("Печать остыла. Подогрей её ещё раз.",4.)
			l.g.save_game()
			return
	a.part.position.y=.99+.46*a.heat
	a.part.scale=Vector3.ONE*(.76+.52*a.heat)

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	var a:Dictionary=l.sites[key]
	if key!=route(l) or (n in [1,2,3] and (l._pos()-a.pos).distance_to(TYPE[n-1])>.43) or (n in [5,6] and not a.open):
		l.g.note(hint(s),7.)
		return
	if n not in [4,7]:
		s.witness.progress[KEY]=n+1 if n else 1+4*side
		l.g.sound.play("hit")
		install(l)
		l.g.note(hint(s),7.)
		l.g.save_game()
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("room",REGION,ROOMS[side])
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Гонец")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func seal()->Mesh:
		band(0.,0.,0.,.19,.13,BRASS,METAL)
		jewel(0.,.17,0.,.14,ROSE,LIGHT)
		return finish()
	func build(i:int,side:int,done:bool,n:int)->Mesh:
		box(0.,.44,-.48,1.66,.88,.61,BEAM,WOOD)
		box(0.,.9,-.48,1.81,.09,.74,OAK,WOOD)
		if i==2:
			for p:Vector2 in [HEAT,COOL]:
				band(p.x,-.47,.96,.27,.09,IRON,METAL)
				band(p.x,-.47,1.05,.22,.04,ROSE if p==HEAT else SNOW,LIGHT)
				if not done and n in [5,6]:band(p.x,p.y,.04,.32,.04,SNOW if (p==HEAT)==(n==5) else IRON,LIGHT)
		if i==1 or done or n in [4,7]:
			box(0.,.98,-.47,.83,.04,.52,IVORY,CLOTH)
			for j in 3:
				if i==1 and not done and n<4:band(TYPE[j].x,TYPE[j].y,.04,.27,.04,SNOW if j==n-1 else BRASS,LIGHT)
				if done or n>j+1:box(-.23+j*.23,1.01,-.47,.15,.025,.08,SOOT,CLOTH)
			if side:band(0.,-.33,1.011,.08,.04,ROSE,CLOTH)
		return finish()
