extends RefCounted

const ID:=97
const KEY:=388
const PLATE:=195
const TITLE:="Заслонка княжеской защиты"
const AFTER:=["Открытый свод при личном поручительстве","Открытый свод с журналом караула"]
const REPORT:=[
	"Кремень увидел свод. Анунах подписал поручительство в присутствии людей Оркуса.",
	"Кремень увидел свод. Караул оставил сроки доступа в журнале и никому не передал ключ."
]
const SIGNS:=[
	"За заслонкой виден знак клина: широкий паз с двумя зарубками.",
	"За заслонкой виден знак опоры: узкий паз с одной зарубкой."
]

# Values 0..3 retain the original shutter. The warrant, including an unfinished
# clock setting, is portable and can be replaced until the actual shield test.
const SITES:=["walls97_seal","walls97_clock","walls97_left","walls97_right"]
const NAMES:=["Печать у карты","Часы караула","Левый поручитель","Правый поручитель"]
const POS:=[Vector2(-4.18,1.97),Vector2(4.18,1.97),Vector2(-2.36,-1.40),Vector2(2.36,-1.40)]
const SEAL:=4
const SIGNED:=8
const CLOCK:=12
const TIMED:=16
const HAND:=Vector2(4.18,2.59)
const NOTCH:=.81

static func live(s)->bool:
	return s.active and s.current()==ID and not s.oath and not s.scout and not s.tracing and not s.receipt and not s.ready()

static func side(s)->int:
	return maxi(0,s.witness.Wedge96.record(s))

static func state(s)->int:
	var value:int=s.witness.progress.get(KEY,0)
	return value if value>=0 and value<=TIMED+3 else 0

static func warrant(s)->int:return state(s)&~3

static func route(l)->String:
	var s=l.g.saga
	match warrant(s):
		SEAL:return SITES[2+plate_side(s)]
		CLOCK:return SITES[1]
		SIGNED,TIMED:return "witness34"
	return "witness34" if (state(s)&3)!=2+side(s) else SITES[side(s)]

static func hint(s)->String:
	match warrant(s):
		SEAL:return "С печатью от карты иди к "+("левому" if not plate_side(s) else "правому")+" стражу у трона. Он дежурил у знамени."
		CLOCK:return "Встань на "+("левую" if not plate_side(s) else "правую")+" метку перед часами. Остановись до записи в журнале."
		SIGNED,TIMED:return "Вернись к заслонке в центре замка. Подними щит при Кремне."
	return "В замке возьми печать слева у карты для раненых или выставь часы у стола справа для обоза."

static func clear_tools(l):
	for key in SITES:
		if not l.sites.has(key):continue
		if l.target==key:l.stop()
		l.sites[key].node.queue_free()
		l.sites.erase(key)

static func part(l,node:Node3D,mesh:Mesh)->MeshInstance3D:
	var prop:=MeshInstance3D.new()
	prop.mesh=mesh
	prop.material_override=l.streets._material._material
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(prop)
	return prop

static func install(l):
	var s=l.g.saga
	if l.sites.witness34.result>=0:return
	for i in SITES.size():
		var key:String=SITES[i]
		var prop:=part(l,l.root,Art.new().station(i))
		prop.name=key
		prop.position=Vector3(POS[i].x,0.,POS[i].y)
		l.sites[key]={"key":key,"title":NAMES[i],"node":prop,"pos":POS[i]}
	var clock:Dictionary=l.sites[SITES[1]]
	clock.hand=part(l,clock.node,Art.new().hand())
	clock.marks=part(l,clock.node,Art.new().marks(plate_side(s)))
	clock.hold=0.
	update_tools(l)

static func update_tools(l):
	var s=l.g.saga
	var choice:=warrant(s)
	var clock:Dictionary=l.sites[SITES[1]]
	clock.hold=0.
	clock.marks.visible=choice==CLOCK
	clock.hand.rotation.y=0. if choice!=TIMED else (2.*plate_side(s)-1.)*.89
	clock.title="Срок записан" if choice==TIMED else NAMES[1]
	l.sites[SITES[0]].title="Печать взята" if choice==SEAL else NAMES[0]
	for i in 2:
		l.sites[SITES[i+2]].title="Свидетель у знамени" if choice==SEAL and i==plate_side(s) else NAMES[i+2]

static func remember(l,choice:int):
	var s=l.g.saga
	s.witness.progress[KEY]=(state(s)&3)|choice
	update_tools(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if not live(s) or not l.near(key):return true
	var choice:=warrant(s)
	if i==0:
		if choice==SIGNED:l.g.note(hint(s),4.)
		else:remember(l,SEAL)
	elif i==1:
		if choice==TIMED:l.g.note(hint(s),4.)
		else:remember(l,CLOCK)
	elif choice!=SEAL:l.g.note("Для поручительства нужна печать у карты слева.",4.)
	elif i!=2+plate_side(s):l.g.note("Я был на стене. За знамя отвечал напарник.",4.)
	else:
		l.g.trail.speech.say(l.g.trail,"Подтверждаю печать Анунаха. За раненых поручусь.","Страж")
		remember(l,SIGNED)
	return true

static func tick(l,dt:float):
	var s=l.g.saga
	if warrant(s)!=CLOCK or not live(s) or not l.sites.has(SITES[1]):return
	var clock:Dictionary=l.sites[SITES[1]]
	var offset:Vector2=l._pos()-HAND
	var target:=(2.*plate_side(s)-1.)*NOTCH
	clock.hand.rotation.y=clampf(offset.x/NOTCH,-1.,1.)*.89
	if l.g.page!="" or l.target!="" or l.g.hp<=0. or offset.distance_to(Vector2(target,0.))>.35:
		clock.hold=0.
		return
	clock.hold+=dt
	if clock.hold>=.46:
		l.g.trail.speech.say(l.g.trail,"Проход открою на одну смену. Остальное время ворота закрыты.","Писарь")
		remember(l,TIMED)

static func act(w,s,cmd:String):
	if not live(s) or not w.here(s):return
	var shutter:=state(s)&3
	var choice:=warrant(s)
	w.notice=""
	match cmd:
		"uncover":shutter=maxi(1,shutter)
		"wedge","brace":
			if shutter==0:w.notice="Сначала подними заслонку и осмотри паз."
			else:shutter=2+int(cmd=="brace")
		"test":
			if shutter!=2+side(s):w.notice="Защита молчит. Проверь метку под заслонкой."
			elif choice not in [SIGNED,TIMED]:w.notice="Нужно поручительство или запись в журнале."
			else:
				var pact:=int(choice==TIMED)
				w.Night.close(w,s,pact)
				s.g.trail.speech.say(s.g.trail,REPORT[pact],"Кремень")
				return
		_:return
	w.progress[KEY]=shutter|choice
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var shutter:=state(s)&3
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+42,582,h.GOLD,h.TITLE,29)
	var explanation:=hint(s)
	if warrant(s)==SIGNED:explanation="Страж поручился за раненых. Покажи Кремню щит. До проверки можно выбрать журнал у часов справа."
	if warrant(s)==TIMED:explanation="Обозу выделили одну смену. Покажи Кремню щит. До проверки можно взять печать у карты слева."
	r._paragraph(h,explanation,p+Vector2(42,74),574,110)
	r._fit(h,SIGNS[side(s)] if shutter>0 else "Княжеская заслонка опущена",m.x,m.y+208,574,h.IVORY,h.BODY,20)
	w.button(h,m,"uncover","Поднять заслонку",0,269,419,shutter>0)
	w.button(h,m,"wedge","Широкий упор",-145,336,273,shutter==2)
	w.button(h,m,"brace","Узкий упор",145,336,273,shutter==3)
	w.button(h,m,"test","Проверить свод",0,411,419)
	r._fit(h,w.notice,m.x,m.y+450,584,h.GOLD,h.BODY,18)

static func plate_side(s)->int:
	var mark:int=s.traces.get(96,-1)
	return mark if mark in [0,1] else side(s)

static func plate(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"warm":
			a[1]=1
		"house","gate":
			if a[1]>0:a[1]=2+int(cmd=="gate")
			else:f.notice="Сначала согрей пластину, чтобы проступила метка."
		"engrave":
			if a[1]==2+plate_side(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Упор оставляет чужую метку. Сверь назначение пластины."
		_:return
	f.work[PLATE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func plate_draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Пароль пустого замка",m.x,m.y+42,585,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Одна чистая пластина уцелела. Над огнём проступает черта прежнего писца. По ней можно выбрать держатель и нанести новую запись.",p+Vector2(42,73),574,97)
	var trace:String=["Метка отведена жильцам у стены.","Метка отведена воротному караулу."][plate_side(s)]
	r._fit(h,trace if a[1]>0 else "Метка ещё под воском",m.x,m.y+215,582,h.IVORY,h.BODY,20)
	f.btn(h,m,0,3,"warm","Согреть воск")
	f.btn(h,m,1,3,"house","Упор для дома")
	f.btn(h,m,2,3,"gate","Упор для ворот")
	f.btn(h,m,0,1,"engrave","Вырезать запись",362)
	r._fit(h,f.notice,m.x,m.y+426,584,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func station(i:int)->Mesh:
		rng.seed=970+i
		if i>=2:
			rod(Vector3(-.26,.09,0.),Vector3(.26,.09,0.),.074,OAK,WOOD)
			for j in i-1:band(-.10+.20*j,0.,.12,.091,.09,BRASS,METAL,12)
			return finish()
		band(0.,0.,0.,.42,.12,STONE_GREY,STONE,10)
		band(0.,0.,.12,.25,.74,OAK,WOOD,10)
		band(0.,0.,.86,.43,.12,BRASS,METAL,12)
		if i:
			band(0.,0.,.98,.39,.035,IVORY,STONE,18)
			for a:float in [-.89,.89]:band(.29*sin(a),.29*cos(a),1.016,.051,.045,ROSE,CLOTH)
		else:
			box(0.,1.,0.,.49,.032,.5,IVORY,CLOTH)
			band(0.,0.,1.02,.16,.07,ROSE,CLOTH,12)
			band(0.,0.,1.09,.085,.24,BRASS,METAL,12)
			jewel(0.,1.34,0.,.115,ROSE,GLASS)
		return finish()

	func marks(index:int)->Mesh:
		for i in 2:
			var x:=(2.*i-1.)*NOTCH
			band(x,.62,.03,.32,.033,BRASS if i==index else IRON,METAL,12)
			band(x,.62,.064,.235,.02,BEAM,WOOD,12)
			for j in i+1:box(x+.14*j-.07*i,.091,.62,.065,.024,.29,IVORY,CLOTH)
		return finish()

	func hand()->Mesh:
		rod(Vector3(0.,1.065,0.),Vector3(0.,1.065,.36),.056,IRON,METAL,6,.016)
		jewel(0.,1.09,0.,.075,BRASS)
		return finish()

	func shield(result:int)->Mesh:
		rng.seed=974
		ashlar(Vector3(0.,.29,.06),Vector3(1.19,.57,.72),.071,STONE_GREY,STONE)
		ashlar(Vector3(0.,.62,.06),Vector3(1.12,.13,.72),.048,IRON,METAL)
		for side_x:float in [-.46,.46]:
			rod(Vector3(side_x,.61,-.23),Vector3(side_x,1.28,-.23),.064,BRASS,METAL,10)
		var bottom:=.68 if result<0 else .94
		ashlar(Vector3(0.,bottom+.17,-.242),Vector3(.76,.34,.13),.052,OAK,WOOD)
		if result>=0:
			var width:=.45 if result==0 else .26
			ashlar(Vector3(0.,.77,-.60),Vector3(width,.16,.35),.036,BRASS,METAL)
			var plank_color:=Color("598d89") if result==0 else Color("96564b")
			flag(-.57,1.29,-.24,.38,.35,plank_color)
			jewel(.03,bottom+.20,-.157,.08,IVORY,CLOTH)
		return finish()


	func plate(result:int)->Mesh:
		rng.seed=979
		ashlar(Vector3(0.,.255,.04),Vector3(1.14,.51,.72),.047,STONE_GREY,STONE)
		ashlar(Vector3(0.,.54,.04),Vector3(1.19,.14,.75),.052,BEAM,WOOD)
		ashlar(Vector3(-.20,.66,.13),Vector3(.52,.10,.46),.032,IRON,METAL)
		ashlar(Vector3(.32,.68,.126),Vector3(.24,.14,.35),.04,OAK,WOOD)
		if result>=0:
			for j in 2+result:
				rod(Vector3(-.36+.14*j,.737,-.03),Vector3(-.30+.14*j,.738,.23),.029,BRASS,METAL,7)
			jewel(-.20,.745,.253,.045,IVORY,CLOTH)
		return finish()
