extends RefCounted

const ID:=233
const REGION:=34
const KEY:=932
const TRACE:=933
const SITES:=["hour233_gong","hour233_loop","hour233_zero"]
const AFTER:=[
	"Три деления на обратный путь. Дозор вернулся на звук гонга. Под аркой оставили колотушку.",
	"Петля выдернула замыкающего из тумана. Дозор уцелел. На хлысте дрожит капля Хаоса."
]
const SIGNS:=[
	"Иней обвёл след шестого пальца. Сиреневый велел проверять руки на входе.",
	"Маятник встал на нуль. Часы спешили на деление. Смену будут звать раньше."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=3
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals) or not s.g.locals.done("secret"):return "Открой решётку на первом ярусе Расколотого нефа."
		return [
			"У решётки осмотри треснувшее стекло часов.",
			"Слева возьми лёд, справа отомкни маятник.",
			"Стой у центра часов, пока иней не проявит след.",
			"Пройди от синей метки к золотой и замри в центре."
		][stage(s,TRACE)]
	return [
		"У памятника прочти деления на мерной арке.",
		"Вызови дозор гонгом или брось хлыст с помоста.",
		"Дозору нужны три деления из восьми. Бей на пятом.",
		"Накинь петлю справа и отходи по диагонали к узлу."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if not s.tracing:
		if l.kind!="city":return "exit"
		return "landmark" if not stage(s) else SITES[int(stage(s)==3)]
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	return SITES[2] if l.done("secret") else "secret"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var city:bool=l.kind=="city"
	if not city and not room(l):return
	var s=l.g.saga
	var k:=KEY if city else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	for i in [0,1] if city else [2]:
		var key:String=SITES[i]
		if not active or (city and side>=0 and i!=side):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=Vector2.INF
			if city:p=s.witness.Ribbon190.place(l,[1,2][i])
			else:
				for anchor in ["secret","relic","down","exit","draft","chest2"]:
					if not l.sites.has(anchor):continue
					var points:Array=s.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
					if not points.is_empty():
						p=points[0]
						break
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if city else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
		var a:Dictionary=l.sites[key]
		var stamp:=n+4*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.title=["Гонг","Помост","Часы"][i]
		a.node.mesh=Art.new().model(i,n,side)
		a.age=0.
		a.stroke=0
		a.ready=false
		a.tool.visible=side<0 and (n==2+i if city else n>=2)
		if a.tool.visible:
			a.tool.mesh=Art.new().moving(i,n)
			a.tool.position=Vector3.ZERO
			a.tool.rotation=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if not n:return
	var i:=2 if s.tracing else n-2
	if i<0 or not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-a.pos
	if n==1:
		a.title="Взять лёд" if d.x<-.28 else "Отпереть" if d.x>.28 else "Лёд или ключ"
	elif not i:
		a.age=fmod(a.age+dt,8.)
		a.tool.position.x=(a.age-4.)*.175
		a.ready=int(a.age)==4
		a.title="Бей! 5/8" if a.ready else "Отсчёт %d/8"%(1+int(a.age))
	elif i==1:
		if d.distance_to(Vector2(.55,-.42))<.3:a.stroke=1
		if d.length()>1.04 or absf(d.x+d.y)>.46:a.stroke=0
		a.age=clampf((.55-d.x)/1.1,0.,1.)*a.stroke
		a.tool.position=Vector3(.64-.82*a.age,0.,-.59+.81*a.age)
		a.ready=a.stroke and d.distance_to(Vector2(-.55,.42))<.28
		a.title="Принять" if a.ready else "К узлу" if a.stroke else "К петле"
	elif n==2:
		a.age=clampf(a.age+dt*(1. if d.length()<.29 else -2.),0.,1.2)
		a.ready=a.age>=1.2
		a.tool.position.y=a.age*.45
		a.title="Снять след" if a.ready else "Иней %d%%"%int(a.age*100./1.2)
	else:
		if d.distance_to(Vector2.UP*.55)<.26:a.stroke=1
		if d.distance_to(Vector2.DOWN*.55)<.26 and a.stroke==1:a.stroke=2
		if absf(d.x)>.39 or d.length()>1.:a.stroke=0
		a.ready=a.stroke==2 and d.length()<.23
		a.tool.rotation.z=clampf(d.y,-.6,.6) if a.stroke else -.7
		a.tool.position.y=1.43
		a.title="На нуль" if a.ready else ["К синей","К золотой","В центр"][a.stroke]

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func listen(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or s.tracing:return false
	if not stage(s):advance(l,1)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i<2 and l.kind!="city") or (i==2 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	if i==2:
		if not l.done("secret"):
			l.g.note(hint(s),6.)
			return
		if not n:
			advance(l,1)
			return
		if n==1:
			var x:float=l._pos().x-a.pos.x
			if absf(x)>.28:advance(l,2+int(x>0.))
			else:l.g.note(hint(s),6.)
			return
	elif n!=2+i:
		if n:advance(l,2+i)
		else:l.g.note(hint(s),6.)
		return
	if not a.ready:
		if i==0:
			a.age=0.
			l.g.note("Сбей ритм и начни снова. Дай сигнал на пятом делении.",5.)
		else:l.g.note(hint(s),6.)
		return
	side=n-2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("landmark" if k==KEY else "secret",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func print_mark(h:float):
		box(0.,h,.05,.29,.28,.07,SNOW,LIGHT)
		for j in 6:
			box((j-2.5)*.069,h+.17-absf(j-2.5)*.033,.05,.05,.24,.073,SNOW,LIGHT)

	func scout(x:float,z:float):
		for d:float in S:
			rod(X*(x+.1*d)+Z*z,X*(x+.1*d)+Z*z+U*.43,.07,IRON,METAL)
		band(x,z,.43,.24,.46,WATER_BLUE,CLOTH)
		band(x,z,.89,.16,.28,IRON,METAL)
		box(x,1.01,z+.15,.23,.055,.055,IVORY,CLOTH)
		ring(x,z,.68,.21,.07,.28,BRASS,METAL)

	func moving(i:int,n:int)->Mesh:
		match i:
			0:jewel(0.,1.62,0.,.088,SNOW,LIGHT)
			1:scout(0.,0.)
			2:
				if n==2:print_mark(.45)
				else:
					rod(Vector3.ZERO,-U*.71,.03,IRON,METAL)
					jewel(0.,-.71,0.,.13,BRASS,METAL)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		match i:
			0:
				for d:float in S:box(.71*d,.79,-.1,.12,1.56,.17,BEAM,WOOD)
				box(0.,1.48,-.1,1.66,.11,.18,OAK,WOOD)
				for j in 8:box((j-3.5)*.175,1.48,0.,.087,.1,.05,BRASS if j!=4 else FIRE,LIGHT)
				for j in 12:
					var p:=Vector3(cos(j*TAU/12.),sin(j*TAU/12.),0.)*.41
					rod(U*.9-Z*.09,p+U*.9-Z*.09,.087,BRASS,METAL)
				jewel(0.,.9,.01,.125,BRONZE,METAL)
				if side==0:scout(.95,.25)
			1:
				box(0.,.09,-.3,1.6,.18,.92,BEAM,WOOD)
				rod(-X*.52+Z*.41,X*.52-Z*.41,.051,BRONZE,CLOTH)
				band(.55,-.42,.2,.18,.04,WATER_BLUE,LIGHT)
				band(-.55,.42,.01,.18,.04,BRASS,LIGHT)
				if side==1:
					scout(.38,.03)
					jewel(-.55,.21,.42,.11,ROSE,LIGHT)
			2:
				box(0.,.82,-.31,.94,1.64,.32,OAK,WOOD)
				box(0.,1.,-.13,.8,1.,.05,SOOT,GLASS)
				for d:float in S:box(.43*d,.92,-.12,.069,1.21,.08,BRASS,METAL)
				if side==0:print_mark(1.)
				elif side==1:
					rod(U*1.43,U*.72,.03,IRON,METAL)
					jewel(0.,.72,0.,.13,BRASS,METAL)
				elif n==1:
					stone(X*-.46+U*.61,Vector3(.18,.18,.18),WATER_BLUE,GLASS,7)
					rod(X*.46+U*.55,X*.46+U*.88,.05,BRASS,METAL)
				elif n==3:
					band(0.,-.55,.02,.15,.035,WATER_BLUE,LIGHT)
					band(0.,.55,.02,.15,.035,BRASS,LIGHT)
		return finish()
