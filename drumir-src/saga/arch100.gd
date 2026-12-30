extends RefCounted

const ID:=100
const REGION:=17
const KEY:=400
const REFLECTION:=401
const VIEWS:=["arch100_west_view","arch100_east_view"]
const VIEWS_TITLE:=["Край тени с запада","Ступня в отражении"]
const VIEWS_CLUE:=[
	"Две тени лежат у кромки, но на плиту опирается только одна пара ног.",
	"В глубине арки видно отражение сапога. Оно движется позже шага, значит, там идёт живой человек."
]
const VIEWS_REPORT:=[
	"Мира оставила ткань у края настоящей плиты. Отставшие идут на этот знак.",
	"Караул нанёс на арку две насечки и пересчитал идущих следом легионеров."
]
const SITES:=["arch100_pin","arch100_rope"]
const TITLES:=["Штифт настила","Натяжение под аркой"]
const CLUES:=[
	"Под первым стыком сохранился узкий паз. Хомут надо положить поперёк, чтобы не смять кромку.",
	"Трос снизу идёт к правой опоре. Натяни его вдоль кладки, иначе он сдвинет первую плиту."
]
const REPORT:=[
	"Дурин зажал стык хомутом. Мира провела отставших по закреплённой плите.",
	"Запасной трос удержал арку. Анунах выставил караул над нижней галереей."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.oath and not s.receipt and not s.ready() and not s.passed

static func side(s)->int:
	return s.witness.history.get(s.witness.Span99.BOLT,[REGION,"forge",s.witness.Span99.route_side(s)])[2]

static func mask(s)->int:
	return s.witness.progress.get(KEY,0)&3

static func install(l):
	if l.region!=REGION or l.kind!="dungeon" or l.level!=0 or l.vault or l.annex:return
	var s=l.g.saga
	var working:=live(s)
	var picked:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	var used:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var status:=2 if picked==i else (int(bool(mask(s)&(1<<i))) if working else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			at=old.pos
			if status==old.state:
				used.append(at)
				continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if status<0:continue
		if not at.is_finite():at=s.witness.Heart89.anchor(l,i,used)
		used.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(at.x,0.,at.y)
		node.mesh=Art.new().bridge_foot(i,status)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=s.g.wild.scenery._style(true)
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":["Новый хомут настила","Караульная тяга"][i] if status==2 else TITLES[i],"pos":at,"node":node,"state":status}

static func route(l)->String:
	for key in SITES:
		if l.sites.has(key) and l.sites[key].state==0:return key
	return "witness34"

static func tracing(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready()

static func views_found(s)->int:return s.witness.progress.get(REFLECTION,0)&3

static func install_views(l):
	if l.kind!="city" or l.region!=REGION or not l.sites.has("landmark"):return
	var s=l.g.saga
	var working:=tracing(s)
	var picked:int=s.traces.get(ID,s.decision if s.current()==ID else -1)
	var used:Array[Vector2]=[]
	for i in VIEWS.size():
		var key:String=VIEWS[i]
		var status:=int(bool(views_found(s)&(1<<i))) if working else (2 if picked==i else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			at=old.pos
			if status==old.state:
				used.append(at)
				continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if status<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i,used,VIEWS)
		used.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(at.x,0.,at.y)
		node.mesh=Art.new().mirror(i,status)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":["Знак Миры","Насечки караула"][i] if status==2 else VIEWS_TITLE[i],"node":node,"pos":at,"state":status}

static func look(l,key:String)->bool:
	var i:=VIEWS.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(VIEWS_REPORT[i],6.)
	elif tracing(s):
		s.witness.progress[REFLECTION]=views_found(s)|(1<<i)
		l.g.note(VIEWS_CLUE[i],6.)
		l.g.save_game()
		install_views(l)
	return true

static func compare(p,s,cmd:String):
	if cmd!="arch":return
	if views_found(s)!=3:
		p.problem="Нужно взглянуть с обеих сторон арки."
	else:
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
	s.g.hud.queue_redraw()

static func compare_draw(p,h,s,a:Vector2):
	var m:=a+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Бесцветная арка",m.x,m.y+43,574,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Проверь край тени и задержку отражения. Настоящий шаг оставляет след после касания плиты.",a+Vector2(42,75),574,95)
	for i in 2:
		r._paragraph(h,VIEWS_CLUE[i] if views_found(s)&(1<<i) else VIEWS_TITLE[i]+" · ещё не осмотрено",a+Vector2(42,171+i*71),571,69)
	p.button(h,m,"arch","Сопоставить шаг и отражение",0,374,450,views_found(s)==3)
	r._fit(h,p.problem,m.x,m.y+433,575,h.GOLD,h.BODY,18)

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:l.g.note(REPORT[i],5.)
	elif live(s) and not l.danger():
		s.witness.progress[KEY]=mask(s)|(1<<i)
		l.g.note(CLUES[i],6.)
		l.g.trail.speech.say(l.g.trail,CLUES[i],"Анунах")
		l.g.save_game()
		install(l)
	return true

static func act(w,s,cmd:String):
	if cmd not in ["clamp","stay"]:return
	var mode:=int(cmd=="stay")
	w.notice=""
	if mask(s)!=3:
		w.notice="Пройди под аркой и проверь оба крепления."
	elif mode!=side(s):
		w.notice="На стыке остаётся просвет. Вспомни мерки Дурина."
	else:
		w.history[KEY]=[REGION,"dungeon",mode]
		w.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		w.install(s.g.locals)
		install(s.g.locals)
		s.g.trail.speech.say(s.g.trail,REPORT[mode],"Анунах")
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Крепления Радужного моста",m.x,m.y+42,574,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Под настилом видны крепления Дурина. Осмотри паз и тягу, прежде чем дать Анунаху знак.",p+Vector2(42,78),574,97)
	for i in 2:
		r._paragraph(h,CLUES[i] if mask(s)&(1<<i) else TITLES[i]+" · ещё не осмотрено",p+Vector2(42,171+i*66),570,62)
	r._fit(h,["Дурин подогнал поперечный хомут.","Дурин приготовил запасную тягу."][side(s)],m.x,m.y+312,574,h.IVORY,h.BODY,20)
	w.button(h,m,"clamp","Зажать хомут",-146,381,273)
	w.button(h,m,"stay","Натянуть тягу",146,381,273)
	r._fit(h,w.notice,m.x,m.y+442,574,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func bridge_foot(i:int,status:int)->Mesh:
		rng.seed=1000+i
		for j in 4:
			ashlar(Vector3(0.,.075,-.60+.38*j),Vector3(1.19,.14,.39),.043,STONE_GREY,STONE)
		var base:=Vector3(-.51,.15,.08)
		rod(base,base+Vector3.UP*1.11,.089,OAK,WOOD,11)
		rod(Vector3(.48,.18,.32),Vector3(-.43,1.02,.10),.076,BEAM,WOOD,11)
		var metal:=Color("7ab5a6") if status==2 else IRON
		if i==0:
			ashlar(Vector3(-.01,.304,.11),Vector3(.74,.09,.25),.027,metal,METAL)
			if status==2:ashlar(Vector3(-.02,.358,.11),Vector3(.28,.072,.241),.021,BRASS,METAL)
		else:
			rod(Vector3(-.53,1.17,.095),Vector3(.71,.21,-.21),.052,IVORY if status==2 else BEAM,CLOTH,11)
		return finish()


	func mirror(i:int,status:int)->Mesh:
		rng.seed=1009+i
		ashlar(Vector3(0.,.145,.02),Vector3(.86,.29,.69),.055,STONE_GREY,STONE)
		for j in [-1.,1.]:
			rod(Vector3(j*.36,.21,-.12),Vector3(j*.34,1.03,-.12),.073,OAK,WOOD,10)
		var tint:=Color("5e928e") if status==2 else Color("617d85")
		ashlar(Vector3(.0,.77,-.14),Vector3(.61,.45,.11),.048,tint,GLASS)
		if status==2:
			if i==0:flag(-.27,1.03,-.04,.30,.38,Color("9ccfbe"))
			else:
				for offset:float in [-.08,.12]:rod(Vector3(offset,.53,-.035),Vector3(offset+.15,.97,-.035),.023,IVORY,STONE,6)
		return finish()
