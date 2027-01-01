extends RefCounted

const ID:=209
const REGION:=30
const KEY:=836
const TRACE:=837
const SITES:=["thread209_halo","thread209_spool","thread209_load","thread209_fallen","thread209_drum","thread209_compass"]
const AFTER:=[
	"На ладони отпечаток Камня. Лаит не вернулся, но из-за закрытого прохода кто-то тянет нить.",
	"Гири удержали обгоревший список над провалом. Лаит не вернулся. Катушка дёрнулась уже после вспышки."
]
const SIGNS:=[
	"Из-за черты ответили двойным стуком Лаита. Павший держит второй конец вместе с тобой.",
	"Павший отметил направление рывка. На диске осталась риска, по ней легче поймать натяжение."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func cleared(l)->bool:
	if not room(l):return false
	for i in l.data.enemies.size():
		if l.done("mob"+str(i)):return true
	return false

static func hint(s)->String:
	if s.tracing:
		return ["На улице Цитадели возьми конец нити у Павшего.",
			"Ответь Лаиту двумя ударами в барабан или взведи стрелку на диске.",
			"Ещё один удар в барабан. Два удара — условный знак Лаита.",
			"У Павшего проверь, есть ли ответ с той стороны.",
			"Поймай стрелку у золотой риски на диске.",
			"Передай направление рывка Павшему."][stage(s,TRACE)]
	if not cleared(s.g.locals):return "На первом ярусе под Инферно одолей стража у ларя."
	return ["Подними нить у кольца. Её можно удержать самому или натянуть гирями.",
		"Держись на синей окружности до вспышки или закрепи нить на катушке.",
		"Вспышка прошла. Сожми нить в ладони у кольца.",
		"На катушке провисла нить. Подвесь к ней две гири на стойке.",
		"Одной гири мало. Подвесь вторую.",
		"Нить натянута. Запри храповик у кольца, пока не добавил лишнего."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if s.tracing:return SITES[[3,4,4,3,5,3][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	return SITES[2] if stage(s) in [3,4] else SITES[0]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["След ладони" if side==0 else "Нить натянута","Катушка","Гири","Павший","Двойной стук" if side==0 else "Барабан","Риска Лаита" if side==1 else "Диск"][i]
	match i:
		0:return ["Поднять нить","Держи нить","Сжать ладонь","Провисание","Мало веса","Запереть храповик"][n]
		1:return "Привязать нить"
		2:return "Подвесить гирю"
		3:return "Павший"
		4:return "Стукнуть" if n!=2 and n!=3 else ("Второй удар" if n==2 else "Знак подан")
		_:return "Взвести стрелку" if n<4 else ("Ждать риски" if n==4 else "Направление")

static func install(l):
	if not l.active or l.region!=REGION or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="city" else KEY
	var side:=result(s,k)
	if side<0 and (not applies(s) or not s.active):return
	var n:=stage(s,k)
	var start:=3 if k==TRACE else 0
	var points:Array=[]
	if k==KEY and not l.sites.has_all(SITES.slice(0,3)):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos],SITES)
		# Old stations can occupy every socket near one anchor. Reuse
		# navigable anchors and reserve each new socket as we place it.
		if points.size()!=3:
			points=[]
			var anchors:Array=[l.sites.chest.pos,l.data.start,l.sites.secret.pos,l.sites.exit.pos]
			for name in ["chest2","draft","down"]:
				if l.sites.has(name):anchors.append(l.sites[name].pos)
			for anchor in anchors:
				var next:Array=s.witness.Lock148.around(l,[anchor],SITES,points)
				if not next.is_empty():points.append(next[0])
				if points.size()==3:break
		if points.size()!=3:return
	for j in 3:
		var i:=start+j
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[j] if k==KEY else s.witness.Ribbon190.place(l,[0,1,3][j])
			if not p.is_finite():return
			var node:=MeshInstance3D.new()
			l.root.add_child(node)
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material if k==KEY else l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==3:l.streets._actor("herald",p+Vector2(-.54,-.31),.42)
			if i in [0,5]:
				var part:=MeshInstance3D.new()
				node.add_child(part)
				part.mesh=Art.new().motion(i)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().model(i,n,side,result(s,824),result(s,832))
		item.age=0.
		item.aligned=false
		if i==0:
			item.part.visible=n==1
			item.part.position.y=.8
		if i==5:item.part.rotation.y=0. if n==5 or side==1 else PI

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing and stage(s,TRACE)==4 and l.sites.has(SITES[5]):
		var dial:Dictionary=l.sites[SITES[5]]
		dial.part.rotate_y(-dt*1.85)
		var close:bool=absf(dial.part.rotation.y)<.52
		if close!=dial.aligned:
			dial.aligned=close
			dial.title="Запомнить!" if close else "Ждать риски"
			l.g.hud.queue_redraw()
	elif not s.tracing and stage(s)==1 and l.sites.has(SITES[0]):
		var hoop:Dictionary=l.sites[SITES[0]]
		var offset:Vector2=l._pos()-hoop.pos
		var dist:=offset.length()
		var tolerance:=.46 if result(s,TRACE)==1 else .30
		hoop.part.rotation.y=-offset.angle()
		hoop.part.scale.x=clampf(dist,.14,2.12)
		if absf(dist-1.26)>tolerance or not l.near(SITES[0]):
			hoop.age=0.
			return
		hoop.age+=dt
		hoop.part.position.y=.8+hoop.age*.37
		if hoop.age>=(1. if result(s,TRACE)==0 else 1.6):advance(l,2)

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	l.g.sound.play("parry")
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	l.g.sound.play("crystal")
	if k==KEY:s.signal_event("dungeon",REGION,"0")
	else:s.signal_event("meet",REGION,"Павший")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Павший")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	if (i<3 and not room(l)) or (i>=3 and l.kind!="city"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s) or (k==KEY and not cleared(l)):
		if live(s):l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if s.tracing:
		if i==3 and n==0:advance(l,1)
		elif i==3 and n in [3,5]:finish_job(l,int(n==5))
		elif i==4 and n in [1,2]:advance(l,n+1)
		elif i==5 and n in [1,2]:advance(l,4)
		elif i==5 and n==4 and l.sites[key].aligned:advance(l,5)
		else:l.g.note(hint(s),6.)
	elif i==0 and n in [2,5]:finish_job(l,int(n==5))
	elif i==0 and n in [0,3,4]:advance(l,1)
	elif i==1 and n in [1,2]:advance(l,3)
	elif i==2 and n>=3:advance(l,n+1 if n<5 else 3)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func motion(i:int)->Mesh:
		if i==0:
			rod(Vector3.ZERO,X,.035,IVORY,LIGHT)
			jewel(1.,0.,0.,.09,FIRE,LIGHT)
		else:
			rod(U*.98,U*.98+X*.58,.046,FIRE,LIGHT)
			jewel(.55,.98,0.,.081,IVORY,LIGHT)
		return finish()

	func model(i:int,n:int,side:int,soul:int,list:int)->Mesh:
		rng.seed=2090+i
		match i:
			0:
				band(0.,0.,0.,.44,.54,IRON,METAL)
				band(0.,0.,.54,.61,.13,BRASS,METAL)
				stone(U*.86,Vector3(.28,.44,.28),WATER_BLUE if soul==0 else FIRE,GLASS,9)
				if n==1 or n==2 or side==0:
					for j in 20:
						var p:=U*.085+X.rotated(U,j*TAU/20.)*1.26
						rod(p,p.rotated(U,TAU/20.),.039,WATER_BLUE if n==1 else IVORY,LIGHT)
				if side==1:box(0.,.84,.45,.56,.68,.05,IVORY,CLOTH)
			1:
				band(0.,0.,0.,.56,.17,OAK,WOOD)
				band(0.,0.,.17,.31,.75,ROSE if n>=3 or side==1 else BEAM,CLOTH)
				for j in 5:band(0.,0.,.25+.13*j,.34,.041,BRASS,METAL)
				band(0.,0.,.92,.56,.13,OAK,WOOD)
			2:
				for a:float in S:box(a*.56,.79,0.,.13,1.56,.21,IRON,METAL)
				box(0.,1.58,0.,1.39,.12,.27,BEAM,WOOD)
				for j in 2:
					var h:=.45 if side==1 or n>=4+j else 1.04
					var x:float=(j-.5)*.58
					rod(Vector3(x,h,0.),Vector3(x,1.54,0.),.022,BRASS,METAL)
					band(x,0.,h-.19,.23,.38,BRONZE,METAL)
			3:
				box(.34,.39,0.,.91,.77,.62,BEAM,WOOD)
				box(.34,.82,0.,.72,.072,.56,IVORY,CLOTH)
				for j in (4 if list==0 else 2):box(.30,.87,.094*(j-1.5),.43,.018,.032,SOOT,METAL)
				if list==1:jewel(.59,.91,.11,.072,ROSE,LIGHT)
			4:
				band(0.,0.,.03,.51,.81,ROSE,CLOTH)
				band(0.,0.,.84,.54,.1,IVORY,CLOTH)
				for j in 2:
					var h:=1. if n>=2+j and n<=3 or side==0 else 1.5
					rod(Vector3(.35,.97,(j-.5)*.35),Vector3(-.39,h,(j-.5)*.35),.043,BRASS,METAL)
			5:
				band(0.,0.,.02,.43,.72,IRON,METAL)
				band(0.,0.,.74,.69,.13,WATER_BLUE,GLASS)
				box(.59,.9,0.,.17,.05,.43,BRASS,METAL)
		return finish()
