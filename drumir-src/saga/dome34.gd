extends RefCounted

# 031. The real-time dial is opt-in. A single-step dial uses the same
# readings; a second, completely static route measures the wax instead.
const WEST="dome34_west"
const EAST="dome34_east"
const WAX="dome34_wax"
const STAND="dome34_stand"
const TITLES=["Колокол под щитом","Восковая дуга"]
const LORE=[
	"За стеной дважды отозвались. Пленные живы! За шестнадцать часов Коты дождутся Олдеров. Стас прячет язык колокола. Нужен портал под купол.",
	"На воске осталась тонкая полоса. Бурый поставит там метку для портала. На пролом уйдёт шестнадцать часов, а Олдеры подойдут уже к утру."
]
const PLACE=[Vector2(-4.51,-2.78),Vector2(5.62,-1.11)]
const WAX_ROOM=Vector2(-2.19,2.05)
const STAND_AT=Vector2(-3.32,4.36)
const BEAT=.87
enum {BEGIN, FIRST, SECOND, PLATE, GAUGE, READOUT}
var phase:=BEGIN
var track:=-1
var cursor:=0
var running:=false
var elapsed:=0.
var wax:=0

func reset():
	phase=BEGIN
	track=-1
	cursor=0
	running=false
	elapsed=0.
	wax=0

# Pause on a visible mark after a resume, never charge for time away.
func write(cfg):
	cfg.set_value("saga","dome34",[phase,track,cursor,wax])

func read_save(s,cfg):
	reset()
	if s.current()!=31 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","dome34",[])
	if not a is Array or a.size()!=4 or not a.all(func(n):return n is int):return
	if a[0] not in range(1,6) or a[1] not in [0,1] or a[2] not in range(7) or a[3] not in range(5):return
	if a[0]!=READOUT and (a[0] in [FIRST,SECOND])!=(a[1]==0):return
	if a[1]==0 and a[3]!=0:return
	if a[1]==1 and (a[2]!=0 or (a[0]==PLATE and a[3]!=0) or (a[0]==READOUT and a[3]!=2)):return
	phase=a[0]
	track=a[1]
	cursor=a[2]
	wax=a[3]

func echo(s)->String:
	var word:="Стражница Дома отбила наш звон." if s.field.choice[31]==0 else "У трона Руаты лежит слепок щита."
	if s.traces.get(31)==0:return word+" Дроу узнали белый платок пленных."
	if s.traces.get(31)==1:return word+" Бурый отметил слабую грань на карте."
	return word

func active(s)->bool:return s.current()==31 and s.field.playing(s)
func exchanged(s)->bool:return s.field.choice.get(30)==1
func wall(s)->int:return int(exchanged(s))^int(phase==SECOND)
func post(s)->String:return WEST if wall(s)==0 else EAST

func hint(s)->String:
	match phase:
		BEGIN:return "Коты · часы у памятника"
		FIRST,SECOND:return "Западный колокол" if wall(s)==0 else "Восточный колокол"
		PLATE:return "Кузница · снять воск"
		GAUGE:return "Восточная грань щита"
	return "Часы · время пролома"

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=28 or l.vault:return "exit"
	if phase==PLATE:
		if l.kind=="city":return "forge"
		return WAX if l.kind=="forge" else "exit"
	if l.kind!="city":return "exit"
	if phase in [FIRST,SECOND]:return post(l.g.saga)
	if phase==GAUGE:return EAST
	return STAND if phase==READOUT else "landmark"

func start(s):
	s.plaza.decorate(s.g.locals)
	install(s.g.locals)
	s.g.note(hint(s),3.)

func _clear(l,key:String):
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func _put(l,key:String,title:String,pos:Vector2,piece:Mesh):
	l.g.saga.field.cup._prop(l,key,title,pos,Vector2.ZERO,piece)

func install(l):
	if not l.active or l.region!=28 or l.kind not in ["city","forge"]:return
	var s=l.g.saga
	var result:int=s.field.choice.get(31,-1)
	var playing:=active(s)
	if not playing:running=false
	var names:=[WEST,EAST,WAX,STAND]
	var present:=[]
	if l.kind=="city":
		if result>=0:present=[STAND]
		elif playing:
			present=[STAND]
			if phase in [FIRST,SECOND]:present.append(post(s))
			elif phase==GAUGE:present.append(EAST)
	elif playing and phase==PLATE:present=[WAX]
	for key in names:
		if key not in present or l.sites.get(key,{}).get("stamp")!=[phase,result,s.traces.get(31,-1)]:
			if l.sites.has(key):_clear(l,key)
	for key in present:
		if l.sites.has(key):continue
		match key:
			STAND:
				if result>=0:
					_put(l,key,TITLES[result],STAND_AT,Art.new().result(result,s.traces.get(31,-1)))
				else:
					# This prop sits by the landmark. Both touch targets lead
					# to the same timepiece and share the chapter state.
					_put(l,key,"Песочные часы",STAND_AT,Art.new().dial(exchanged(s)))
			WAX:_put(l,key,"Тёплый воск",WAX_ROOM,Art.new().press())
			_:
				var n:=int(key==EAST)
				_put(l,key,hint(s),PLACE[n],Art.new().post(phase==GAUGE,n))
				if phase in [FIRST,SECOND]:
					var ticker:=Escapement.new()
					ticker.setup(l,key)
		l.sites[key].stamp=[phase,result,s.traces.get(31,-1)]

func near(s)->bool:
	if not active(s):return false
	var l=s.g.locals
	if not l.active or l.region!=28:return false
	var key:=route(l)
	if key in ["landmark",STAND]:return l.near("landmark") or l.near(STAND)
	return key in [WEST,EAST,WAX] and l.near(key)

func use(l,key:String)->bool:
	var s=l.g.saga
	if key==STAND and s.field.choice.has(31):
		l.g.note(LORE[s.field.choice[31]],5.)
		return true
	if not active(s) or key not in [WEST,EAST,WAX,STAND,"landmark"]:return false
	if not near(s):
		l.g.note(hint(s),3.)
		return true
	running=false
	s.field.note=""
	s.open()
	var line:=speech(s)
	if not line.is_empty():l.g.trail.speech.say(l.g.trail,line,"Стас")
	return true

func speech(s)->String:
	match phase:
		BEGIN:return "Стас  ·  Двое остались внутри. Звоном скажем им, что мы здесь. Воск надёжнее, но тогда они услышат только стражу."
		PLATE:return "Стас  ·  Под медной пластиной воск. Сними его по краю с меткой. Узнаешь, чья метка на горячем краю?"
		GAUGE:return "Стас  ·  На слепке четыре вмятины от удара. Маги залили свежим воском две из них. Закрой столько же на шкале."
		READOUT:return "Стас  ·  Мы бы пробили щит за восемь часов. Из каждой пары трещин маги закрывают одну. Сколько часов нам теперь нужно?"
	if s.decision==1:return "Стас  ·  Дозорный показал слабую грань. Подойдёт и следующий вдох."
	return "Стас  ·  Нажми на звон, когда белая рамка поймает свет. Можно вести часы по одному вдоху."

func beat(s)->int:
	# A veteran reads the end of the pulse. Mira recognises its first edge.
	return (3 if s.bond()==0 else 4) if phase==FIRST else 6

func aligned(s)->bool:
	return cursor==beat(s) or (s.decision==1 and cursor==(beat(s)+1)%7)

func _advance(s,to:int):
	running=false
	cursor=0
	elapsed=0.
	phase=to
	s.field.note=""
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),3.)

func _finish(s):
	s.field.choice[31]=track
	s.field.reset()
	s.plaza.stages.erase(31)
	s._resolve()
	install(s.g.locals)

func act(s,key:String):
	if key=="map":
		s.field.briar.preview(s)
		return
	if phase==BEGIN and key=="battle":
		s.field.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	s.field.note=""
	match phase:
		BEGIN:
			if key not in ["ring","mould"]:return
			track=int(key=="mould")
			_advance(s,FIRST if track==0 else PLATE)
		FIRST,SECOND:
			match key:
				"hold":
					running=not running
					elapsed=0.
				"advance":
					running=false
					cursor=(cursor+1)%7
				"strike":
					running=false
					if not aligned(s):s.field.note="Слишком далеко от рамки. Передвинь метку на один вдох."
					else:
						if not s.g.muted:s.g.sound.play("chime")
						_advance(s,SECOND if phase==FIRST else READOUT)
						return
		PLATE:
			if key not in ["seal","shackle"]:return
			if (key=="seal")==exchanged(s):
				_advance(s,GAUGE)
				return
			s.field.note="Гладкая сторона. Переверни пластину."
		GAUGE:
			if key=="raise":wax=mini(4,wax+1)
			elif key=="lower":wax=maxi(0,wax-1)
			elif key=="press":
				if wax==2:
					_advance(s,READOUT)
					return
				s.field.note="Две черты должны остаться открытыми."
		READOUT:
			if key=="sixteen":_finish(s)
			elif key in ["four","eight"]:s.field.note="На каждый шаг к пролому придётся сделать ещё один."
	s.g.save_game()

func _button(h,m:Vector2,name:String,label:String,k:int,y:=283):
	h.button("saga_field_"+name,label,m+Vector2(k*193,y),181,true,67)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var clue:=""
	var text:=speech(s)
	var title:=hint(s)
	var lines:=134
	if not near(s):
		text="Пока даёшь Стасу время, можно открыть след «Передышка магов». Поговори с ним и дозорным. Вернувшись, продолжишь с той же отметки." if s.decision<0 else "Стас ждёт замера. Подойди к отмеченному месту."
		clue=s.g.locals.saga_hint()
	else:
		match phase:
			BEGIN:
				h.button("saga_field_ring","Два колокола",m+Vector2(-145,281),273,true,67)
				h.button("saga_field_mould","Восковая мерка",m+Vector2(145,281),273,true,67)
				clue="Знак ушёл страже · начинай с востока" if exchanged(s) else "Кузнец ждёт у западной стены"
			FIRST,SECOND:
				lines=100
				title+="  ·  "+("I" if phase==FIRST else "II")
				for n in 7:
					var at:=m+Vector2((n-3)*71,190)
					if n==beat(s) or (s.decision==1 and n==(beat(s)+1)%7):h.draw_arc(at,26,0,TAU,28,h.IVORY,3.,true)
					h.gem(at,19,h.GOLD if cursor==n else Color("356376"))
					h.words(str(n+1),at,17,Color("2a100e") if cursor==n else h.IVORY)
				_button(h,m,"hold","Пауза" if running else "Пуск",-1)
				_button(h,m,"advance","Один вдох",0)
				_button(h,m,"strike","Звон",1)
			PLATE:
				clue="Вмятина от знака Ветеранов." if exchanged(s) else "Две канавки от кандалов кузнеца."
				h.button("saga_field_seal","Снять с герба",m+Vector2(-145,281),270,true,67)
				h.button("saga_field_shackle","Снять с канавок",m+Vector2(145,281),270,true,67)
			GAUGE:
				lines=100
				for n in 4:
					var at:=m+Vector2((n-1.5)*82,193)
					h.draw_rect(Rect2(at-Vector2(31,20),Vector2(62,40)),Color("efbc67") if n<wax else Color("694540"))
					h.draw_line(at-Vector2(8,13),at+Vector2(8,13),h.IVORY,3.)
				_button(h,m,"lower","Соскоблить",-1)
				_button(h,m,"press","Приложить",0)
				_button(h,m,"raise","Залить",1)
			READOUT:
				_button(h,m,"four","4 часа",-1)
				_button(h,m,"eight","8 часов",0)
				_button(h,m,"sixteen","16 часов",1)
				if s.decision==0:clue="За стеной ответили белым платком."
				elif s.decision==1:clue="Стражник нашёл слабую грань для Бурого."
	s.reader._fit(h,title,m.x,m.y+36,596,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,text,p+Vector2(44,62),570,lines)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+220,589,Color("98e2d4"),h.BODY,20)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+348,595,h.GOLD,h.BODY,20)
	h.button("saga_field_resume","К герою",m+Vector2(-193,415),191,false,66)
	if phase==BEGIN:h.button("saga_field_battle","Прямой путь",m+Vector2(197,415),194,false,66)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",0,415)

# Only the active striker receives a frame callback. The district owns this
# node, so pausing the book, taking a clue or walking away stops the dial.
class Escapement extends Node3D:
	var game
	func setup(l,key:String):
		name="Pendulum"
		game=l.g
		l.root.get_node(key).add_child(self)
		position=Vector3(0,1.55,.0)
		var bob:=MeshInstance3D.new()
		bob.mesh=Art.new().tongue()
		bob.material_override=l.streets._material._material
		add_child(bob)
		process_mode=Node.PROCESS_MODE_ALWAYS
	func _process(dt:float):
		var s=game.saga
		var work=s.field.dome
		if game.page=="":rotation.z=.14*sin(Time.get_ticks_msec()*.004)
		if not work.running:return
		if game.page!="saga" or s.view!="chapter" or not work.near(s):
			work.running=false
			return
		work.elapsed+=minf(dt,.095)
		if work.elapsed<BEAT:return
		work.elapsed-=BEAT
		work.cursor=(work.cursor+1)%7
		if work.aligned(s) and not game.muted:game.sound.play("chime")
		game.hud.queue_redraw()

class Art extends "res://wild/places/atelier.gd":
	func dial(exchanged:bool)->Mesh:
		rng.seed=3134
		band(0,0,0,.42,.11,IRON,METAL)
		ring(0,0,.11,.39,.22,.30,BRONZE,METAL)
		for y in [.22,1.46]:
			band(0,0,y,.33,.08,BRASS,METAL)
			band(0,0,y+.08,.27,.045,IRON,METAL)
		for i in 4:
			var a:=i*TAU/4.+PI*.25
			rod(polar(0,.24,0,.31,a),polar(0,1.48,0,.31,a),.031,BRASS,METAL,7)
			var v:=polar(0,1.57,0,.31,a)
			jewel(v.x,v.y,v.z,.068,ROSE if exchanged else WATER_BLUE)
		ring(0,0,.34,.25,.84,.04,WATER_BLUE,GLASS)
		ring(0,0,.84,.04,1.46,.25,DARK,GLASS)
		ring(0,0,.34,.26,.48,.20,BRASS,METAL)
		ring(0,0,.84,.042,1.24,.185,FIRE,LIGHT)
		jewel(0,1.66,0,.125,IVORY)
		return finish()

	func _frame():
		for hand in S:
			var x:float=.48*hand
			band(x,0,0,.19,.16,IRON,METAL)
			rod(Vector3(x,0,0),Vector3(x,1.95,0),.113,BEAM,WOOD,7,.077)
			for y in [.24,1.48,1.75]:band(x,0,y,.12,.061,BRASS,METAL,7)
			rod(Vector3(x,1.74,0),Vector3(0,2.16,0),.075,BRONZE,METAL)
		box(0,1.62,0,1.35,.135,.195,OAK,WOOD)
		jewel(0,2.14,0,.132,FIRE,LIGHT)

	func _bell():
		ring(0,0,1.04,.36,1.18,.245,BRONZE,METAL,16)
		ring(0,0,1.18,.245,1.44,.205,BRASS,METAL,16)
		ring(0,0,1.44,.205,1.59,.052,BRONZE,METAL,16)
		band(0,0,1.02,.374,.057,BRASS,METAL,16)
		band(0,0,1.18,.253,.036,DARK,METAL,16)
		trim(0,1.31,.23,.155,.19,IVORY)

	func post(gauge:bool,n:int)->Mesh:
		rng.seed=3135+n
		_frame()
		if gauge:
			box(0,1.02,0,.82,.83,.14,DARK,METAL)
			for j in 4:
				var x:float=.17*(j-1.5)
				box(x,1.02,.092,.113,.71,.062,BRONZE,METAL)
				jewel(x,1.24,.15,.071,BRASS,METAL)
				rod(Vector3(x-.05,.91,.13),Vector3(x+.05,1.07,.13),.022,FIRE,LIGHT)
		else:
			_bell()
			flag((1-n*2)*.52,1.48,.13,.29,.98,WATER_BLUE if n==0 else ROSE)
		return finish()

	func tongue()->Mesh:
		rod(Vector3.ZERO,Vector3(0,-.6,0),.037,IRON,METAL,8)
		jewel(0,-.65,0,.112,BRASS,METAL)
		return finish()

	func press()->Mesh:
		rng.seed=3136
		band(0,0,0,.43,.17,IRON,METAL,8)
		ring(0,0,.17,.41,.73,.33,BEAM,WOOD,8)
		band(0,0,.73,.39,.13,BRONZE,METAL,8)
		band(0,0,.86,.315,.05,FIRE,LIGHT)
		for x in [-.34,.34]:
			rod(Vector3(x,.26,0),Vector3(x,1.36,0),.059,IRON,METAL,6)
		box(0,1.32,0,.87,.106,.14,BRASS,METAL)
		band(0,0,.99,.215,.083,BRONZE,METAL)
		band(0,0,1.07,.068,.49,IRON,METAL)
		rod(Vector3(-.27,1.55,0),Vector3(.27,1.55,0),.047,BRASS,METAL,6)
		return finish()

	func result(side:int,trace:int)->Mesh:
		rng.seed=3137
		_frame()
		if side==0:
			_bell()
			band(0,0,.12,.31,.105,IRON,METAL)
			rod(Vector3(-.27,.23,0),Vector3(.21,.23,0),.056,OAK)
			jewel(.24,.23,0,.079,BRASS)
		else:
			flag(0,1.54,0,.76,1.38,ROSE)
			for j in 4:
				var y:=1.27-.193*j
				box(0,y,.069,.51,.147,.025,BRASS if j<2 else IVORY,METAL)
				rod(Vector3(-.13,y-.06,.092),Vector3(.01,y+.06,.092),.022,BRONZE,METAL)
		if trace==0:flag(.54,1.66,.15,.33,.94,SNOW)
		if trace==1:trim(0,1.81,.112,.37,.41,BRASS)
		return finish()
