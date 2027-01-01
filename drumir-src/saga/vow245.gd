extends RefCounted

const ID:=245
const REGION:=35
const KEY:=982
const ROOMS:=["market","house"]
const SITES:=["vow245_mail","vow245_scale","vow245_names"]
const AFTER:=[
	"На весах осталась фальшивая гиря. По квитанции Дурин получил у почты подлинник письма Че.",
	"За второй табличкой Дурина скрывался почтовый ящик. Теперь письма Че идут по верному адресу."
]
const NOTCHES:=[Vector2(-.57,.32),Vector2(0.,-.47),Vector2(.57,.32)]
static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=6
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>3)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func destination(s)->String:
	if stage(s) in [3,6]:return "Площадь · Почта"
	return "Дом · Два имени" if s.promise(ID) else "Рынок · Весы"

static func hint(s)->String:
	if not stage(s):return "В доме осмотри дверь с двумя табличками Дурина." if s.promise(ID) else "Найди на рынке весы скупщика."
	return [
		"Положи жетон слева. Справа сними полую гирю, пока весы перекошены.",
		"Удерживай коромысло у центра. Когда весы успокоятся, забери квитанцию.",
		"Забери у почты письмо по квитанции и передай Дурину.",
		"Сверь засечки сверху вниз. У второй таблички нажми на правую нижнюю метку.",
		"Раздвинь половинки имени. Проведи от верхнего штифта к левому нижнему и обратно.",
		"У почты передай Дурину письмо и уточни его адрес."
	][stage(s)-1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if stage(s) in [3,6]:return SITES[0] if l.kind=="city" else "exit"
	var side:int=s.promise(ID)
	if l.kind==ROOMS[side]:return SITES[1+side]
	return ROOMS[side] if l.kind=="city" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","market","house"] or not l.sites.has("exit"):return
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
		var p:Vector2=s.witness.Ribbon190.place(l,4) if not i else (Vector2(-2.59,2.42) if i==1 else Vector2(0.,1.18))
		if not p.is_finite():return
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
		l.sites[key]={"node":node,"part":part,"key":key,"pos":p,"state":-1}
		if not i:l.sites[key].recipient=l.g.castbook.spawn(node,"Дурин",Vector2(-.69,-.5))
	var a:Dictionary=l.sites[key]
	var mark:=n+7*side+14*int(done)
	if a.state==mark:return
	a.state=mark
	a.node.mesh=Art.new().build(i,side,n,done)
	a.title=["Почта","Весы","Два имени"][i] if not done else ["Дурин","Подлог","Новый адрес"][i]
	a.part.visible=i and not done and n in [1,2,4,5]
	a.open=false
	a.count=0
	a.age=0.
	if a.part.visible:
		a.part.mesh=Art.new().tool(n)
		a.part.position=Vector3(0.,1.38,-.42)
		a.part.rotation=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s)
	var key:String=SITES[ROOMS.find(l.kind)+1]
	if n not in [1,2,4,5] or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if n==1:
		a.age=2.2 if d.distance_to(NOTCHES[0])<.34 else maxf(0.,a.age-dt)
		a.open=a.age>0. and d.distance_to(NOTCHES[2])<.34
		a.part.rotation.z=.2*a.age
		a.title="Снять гирю" if a.open else "Направо!" if a.age>0. else "Жетон слева"
	elif n==2:
		a.age=a.age+dt if d.length()<.34 else 0.
		a.part.rotation.z=.44*maxf(0.,1.-a.age*.65)*cos(a.age*8.)
		a.open=a.age>1.54
		a.title="Квитанция" if a.open else "Замри" if a.age else "В центр"
	elif n==4:
		a.part.position.x=clampf(d.x,-.57,.57)
		a.open=d.distance_to(NOTCHES[2])<.3
		a.title="Второе имя" if a.open else "Первое имя" if d.x<-.3 else "Правее"
	else:
		if d.length()>1.25:a.count=0
		if a.count<3 and d.distance_to(NOTCHES[1-a.count%2])<.28:a.count+=1
		a.open=a.count==3 and d.distance_to(NOTCHES[1])<.31
		a.part.position.x=-.19*a.count
		a.title="Письмо" if a.open else "Влево-вниз" if a.count==1 else "Наверх"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if key!=route(l) or (n in [1,2,4,5] and not l.sites[key].open):
		l.g.note(hint(s),7.)
		return
	if n not in [3,6]:
		s.witness.progress[KEY]=n+1 if n else 1+3*side
		l.g.sound.play("heavy" if n==1 else "hit")
		install(l)
		l.g.note(hint(s),7.)
		l.g.save_game()
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("room",REGION,ROOMS[side])
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Дурин")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(n:int)->Mesh:
		if n<3:
			box(0.,0.,0.,1.44,.07,.1,BRASS,METAL)
			for d:float in S:
				rod(X*d*.61,X*d*.61-U*.46,.025,IRON,METAL)
				band(d*.61,0.,-.46,.2,.058,BRONZE,METAL)
			if n==1:band(.61,0.,-.4,.093,.164,IRON,METAL)
		else:
			box(0.,-.16,0.,.39,.41,.09,BRONZE,METAL)
			for d:float in S:box(.08*d,-.16,.06,.05,.24,.063,BRASS,METAL)
		return finish()

	func build(i:int,side:int,n:int,done:bool)->Mesh:
		if i==0:
			box(.24,.57,-.5,.52,1.14,.49,BEAM,WOOD)
			box(.24,1.26,-.5,.81,.59,.65,ROSE,CLOTH)
			box(.24,1.35,-.16,.51,.09,.03,SOOT,WOOD)
			if done:
				box(.24,1.32,0.,.44,.037,.43,IVORY,CLOTH)
				if side:band(.24,.14,1.34,.062,.03,BRASS,METAL)
			return finish()
		if i==1:
			box(0.,.29,-.44,1.64,.58,.71,OAK,WOOD)
			box(0.,1.,-.46,.11,.84,.12,IRON,METAL)
			if n not in [1,2] and not done:box(0.,1.38,-.42,1.44,.07,.1,BRASS,METAL)
			if done or n==3:ring(.36,-.24,.59,.152,.79,.105,IRON,METAL)
		else:
			box(0.,1.,-.64,1.61,2.,.31,BEAM,WOOD)
			for k in 3:
				var p:Vector2=NOTCHES[k]
				jewel(p.x,1.18-p.y,-.43,.085,BRASS)
				for j in k:box(p.x+.11*j-.056,.65,-.43,.05,.16,.045,IVORY,CLOTH)
			if done or n==6:box(0.,1.19,-.45,.63,.26,.12,ROSE,CLOTH)
		return finish()
