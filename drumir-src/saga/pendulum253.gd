extends RefCounted

const ID:=253
const REGION:=34
const KEY:=1012
const TRACE:=1013
const SITES:=["pendulum253_escapement","pendulum253_shadow"]
const WIND:=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
const CRACK:=[Vector2(-.51,-.31),Vector2.DOWN*.54,Vector2(.51,-.31)]
const AFTER:=[
	"Клин держит груз в стороне от зубцов. За аркой неподвижна пыль, но выше по стене всё ещё ползут тени.",
	"Гиря опустилась до красной риски. Часы внизу молчат. На зубцах стены ещё слышно, как заводят чужие."
]
const SIGNS:=[
	"На стене сошлись два отражения. Между ними дозор видит, откуда подойдёт следующая смена.",
	"На воске отпечаталась трещина. Она проходит ровно через миг, когда две башни ответили одним голосом."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or not s.oath) and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return TRACE
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"На площади у памятника прочти деления арки. Её тень ещё движется.",
		"У солнечных часов слева возьми два зеркала для дозора. Справа сними слепок первой трещины.",
		"Встань сверху у северного зеркала. Закрепи его, когда тень закроет риску.",
		"Проведи воском по трещине. Слева сверху спустись вниз и поднимись вправо.",
		"Отойди вниз к южному зеркалу. Дождись блика и сведи лучи.",
		"Встань в центр и прижми воск. Дождись, пока остынет слепок."
	][stage(s,TRACE)]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("secret"):return "Открой рычагом решётку на первом ярусе Расколотого нефа."
	return [
		"Осмотри ход часов рядом с рычагом.",
		"Подойди слева, чтобы перехватить груз. Справа можно завести противовес.",
		"Дождись груза у левого края и поймай его в момент разворота.",
		"Обойди ворот по часовой стрелке. Сверху иди вправо, вниз и влево, затем взведи тормоз.",
		"Подхвати клин у левого края и подведи под зубцы в центре.",
		"Из центра следи за гирей. Когда она пройдёт красную риску, останови ход."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "dungeon" if l.kind=="city" else "exit"
	if s.tracing and not stage(s,TRACE):return "landmark"
	if not s.tracing and not l.done("secret"):return "secret"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if k==KEY:
		for anchor in ["secret","down","chest2","exit","draft","chest"]:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
			if not picks.is_empty():return picks[0]
		return Vector2.INF
	if not l.sites.has("landmark"):return Vector2.INF
	for r:float in [3.,4.5,6.,7.5,9.,10.5,12.,15.]:
		for j in 24:
			var p:Vector2=l.sites.landmark.pos+Vector2.from_angle(TAU*j/24.)*r
			if not l.valid(p,1.32):continue
			var clear:=true
			for tag in l.sites:
				if tag.begins_with("citizen") or tag.begins_with("guard") or tag.begins_with("neighbor_") or tag=="merchant1":continue
				if l.sites[tag].pos.distance_to(p)<2.88:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l,k)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material if k==KEY else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.ready=false
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.erase("god")
	if side>=0:
		a.title=(["Зеркала","Слепок"] if k==TRACE else ["Клин","Гиря"])[side]
		return
	a.title="Тень арки" if k==TRACE else "Ход часов"
	if k==TRACE:a.god=l.g.castbook.spawn(a.node,"Хронос",Vector2(-1.06,-.71))
	a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if d.length()>1.05:a.step=0
	if s.tracing:shadow(a,n,d,dt)
	else:escapement(a,n,d,dt)
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Зеркала","К краю","Воск"] if s.tracing else ["Груз","К краю","Ворот"])[1+edge]

static func shadow(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==3:
		if a.step<3 and d.distance_to(CRACK[a.step])<.3:a.step+=1
		a.tool.position=Vector3(clampf(d.x,-.54,.54),.38,clampf(d.y,-.54,.54))
		a.ready=a.step==3 and d.distance_to(CRACK[2])<.3
		a.title=["Вверх влево","Вниз","Вверх вправо","Снять воск"][a.step]
	elif n==5:
		var still:=d.length()<.26
		a.age=clampf(a.age+dt*(1. if still else -2.),.0,1.25)
		a.tool.position=Vector3(.0,.66-a.age*.26,.0)
		a.ready=still and a.age>=1.25
		a.title="Забрать" if a.ready else "Остывает" if still else "К центру"
	else:
		a.age+=dt
		a.tool.position.y=.32
		a.tool.rotation.y=PI*a.age
		if n<2:return
		var north:=n==2
		var at_mark:=d.distance_to((Vector2.UP if north else Vector2.DOWN)*.56)<.29
		a.ready=at_mark and cos(a.tool.rotation.y)*(1. if north else -1.)>.78
		a.title=("Закрепить" if north else "Свести") if a.ready else "Жди тень" if at_mark else "Вверх" if north else "Вниз"

static func escapement(a:Dictionary,n:int,d:Vector2,dt:float):
	a.age+=dt
	if n<=2:
		a.tool.position=Vector3(0.,1.69,-.54)
		a.tool.rotation.z=.59*cos(PI*a.age/1.2)
		if n<2:return
		var left:=d.distance_to(Vector2.LEFT*.56)<.29
		a.ready=left and a.tool.rotation.z<-.49
		a.title="Поймать" if a.ready else "Жди груз" if left else "Влево"
	elif n==3:
		if a.step<4 and d.distance_to(WIND[a.step]*.56)<.29:a.step+=1
		a.tool.position.y=.54
		a.tool.rotation.y=-PI*.5*a.step
		a.ready=a.step==4 and d.distance_to(Vector2.LEFT*.56)<.29
		a.title=["Вверх","Вправо","Вниз","Влево","Взвести"][a.step]
	elif n==4:
		if d.distance_to(Vector2.LEFT*.56)<.29:a.step=1
		a.tool.position=Vector3(clampf(d.x,-.56,.0) if a.step else -.56,.51,-.44)
		a.ready=a.step==1 and d.length()<.28
		a.title="Забить" if a.ready else "В центр" if a.step else "К клину"
	else:
		a.tool.position=Vector3(.36,.9+.59*cos(PI*a.age/1.68),-.44)
		a.ready=d.length()<.28 and absf(a.tool.position.y-.9)<.19
		a.title="Остановить" if a.ready else "Жди риску" if d.length()<.28 else "К центру"

static func listen(l)->bool:
	if room(l)!=TRACE or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	if not stage(s,TRACE) and not l.danger() and l.g.hp>0.:
		s.witness.progress[TRACE]=1
		install(l)
		l.g.save_game()
	l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if (k==KEY and not l.done("secret")) or (k==TRACE and not n) or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=3:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("secret" if k==KEY else "landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Хронос")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n in [3,5]:
				band(.0,.0,.0,.15,.13,BRASS,METAL)
				jewel(.0,.19,.0,.103,ROSE,CLOTH)
			else:
				rod(U*.04,U*.04-Z*.61,.035,SOOT,METAL)
				jewel(.0,.04,-.61,.088,FIRE,LIGHT)
		elif n<=2:
			rod(Vector3.ZERO,-U*1.06,.04,BRASS,METAL)
			jewel(.0,-1.06,.0,.22,BRASS,METAL)
			jewel(.0,-1.06,.15,.097,WATER_BLUE,GLASS)
		elif n==3:
			rod(Vector3.ZERO,-Z*.51,.066,OAK,WOOD)
			rod(-Z*.51,U*.24-Z*.51,.061,BRASS,METAL)
		elif n==4:rod(-X*.22,X*.22,.146,BRASS,METAL,4,.02)
		else:
			band(.0,.0,-.19,.145,.38,IRON,METAL)
			band(.0,.0,-.04,.16,.08,FIRE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			band(.0,.0,.0,.72,.24,BEAM,WOOD,16)
			band(.0,.0,.24,.68,.07,IVORY,STONE,16)
			for i in 12:
				var p:Vector3=Z.rotated(U,i*TAU/12.)*.59
				jewel(p.x,.32,p.z,.055,BRONZE,METAL)
			if side==0 or n in [2,4]:
				for d:float in S:
					box(.0,.47,d*.55,.36,.35,.07,BRASS,METAL)
					box(.0,.48,d*.55+.044,.31,.3,.03,SNOW if side==0 or (d<0 and n==4) else WATER_BLUE,GLASS)
			else:
				for i in 2:
					var p:Vector2=CRACK[i]
					var q:Vector2=CRACK[i+1]
					rod(Vector3(p.x,.33,p.y),Vector3(q.x,.33,q.y),.036,ROSE if side==1 else SOOT,STONE)
				if side==1:band(.0,.0,.32,.22,.057,ROSE,CLOTH)
		else:
			for d:float in S:
				box(d*.73,.85,-.57,.127,1.7,.14,BEAM,WOOD)
				band(d*.73,-.57,.0,.19,.24,BRONZE,METAL)
			box(.0,1.71,-.57,1.63,.157,.16,OAK,WOOD)
			jewel(.0,1.69,-.44,.12,BRASS,METAL)
			if n==4 or side==0:
				rod(U*1.68-Z*.54,-X*.56+U*.81-Z*.54,.052,BRASS,METAL)
				jewel(-.56,.81,-.54,.22,BRASS,METAL)
				if side==0:box(.0,.51,-.44,.56,.16,.19,BRASS,METAL)
			if n in [3,5] or side==1:
				rod(U*1.66+X*.36-Z*.57,U*.19+X*.36-Z*.57,.03,BRONZE,METAL)
				box(.55,.9,-.44,.41,.072,.08,ROSE,CLOTH)
				if side==1:band(.36,-.44,.74,.145,.32,IRON,METAL)
				if n==3:
					band(.0,.0,.0,.16,.56,OAK,WOOD)
					for p:Vector2 in WIND:jewel(p.x*.56,.08,p.y*.56,.1,BRASS,METAL)
		return finish()
