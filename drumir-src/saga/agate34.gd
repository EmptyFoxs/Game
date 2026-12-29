extends RefCounted

# The cut through the roots. Both mechanisms are untimed, including the
# balance and the reply to the man below. Reading the four cuts stays separate.
const Menu=preload("res://saga/watch16.gd")
const ACTOR:="Agate66_Zena"
const SCALES:="agate66_scale"
const BENCH:="agate66_zena"
const WHEELS:=["agate66_oak","agate66_yew","agate66_elm"]
const NAMES:=["Дуб","Тис","Вяз"]
const CRACKS:=[Vector2(-4.35,2.75),Vector2(.25,6.95),Vector2(4.65,2.84)]
const BENCH_AT:=Vector2(-2.28,2.12)
const TITLES:=["Свободный корень","Двойное дно"]
const LORE:=[
	"Зена оставила в корне воздуховод. Дети спорят, куда дует ветер. Теперь любой из них знает, как найти выход из старого хода.",
	"На весах висит распоротый кошель. Теперь Зена проверяет подкладку каждой сумы. Из третьей выпала записка от человека, которого давно не ждут."]
const BELOW:=[
	"Из обрывка верёвки Зена сделала ремешок для фляги. Наёмник теперь сам спускает воду тем, кто внизу.",
	"Зубья капкана расклёпаны. Наёмник вырезал рядом маленькую ладонь с пятью целыми пальцами."]
var way:=-1
var seen:=0
var hook:=0
var stage:=0
var face:=Vector2.ZERO

func reset():
	way=-1
	seen=0
	hook=0
	stage=0
	face=Vector2.ZERO

func write(cfg):
	cfg.set_value("saga","agate66",[way,seen,hook,stage])

func read_save(s,cfg):
	reset()
	if s.current()!=66 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","agate66",[])
	if not a is Array or a.size()!=4:return
	for n in a:
		if not n is int:return
	if a[0] not in [0,1] or a[1] not in range(8) or a[2] not in range(6) or a[3] not in range(3):return
	if a[0]==0 and (a[2]>0 or a[3]==1 or (a[3]==2 and a[1]!=7)):return
	if a[0]==1:
		if a[1]!=0:return
		if a[3]==2 and a[2]!=1+int(sprout(s))+int(not splints(s)):return
	way=a[0]
	seen=a[1]
	hook=a[2]
	stage=a[3]

func echo(s)->String:
	var c:="Оксана рисует корень с отдушиной." if s.field.choice[66]==0 else "Оксана узнаёт шов. Так зашивал деньги Вонг."
	match s.traces.get(66,-1):
		0:return c+" Наёмник отдаёт ей конец верёвки."
		1:return c+" Он кладёт в костёр зубья капкана."
	return c

func active(s)->bool:return s.current()==66 and s.field.playing(s)
func here(l)->bool:return l.active and l.region==29 and l.kind=="city"
func sprout(s)->bool:return s.field.choice.get(65,-1)==0
func splints(s)->bool:return s.traces.get(65,-1)==0
func draft(s)->int:return (int(sprout(s))+2*int(splints(s)))%3
func mass(s)->int:return 2+int(sprout(s))+int(not splints(s))-stage
func begin(s):
	s._locate()
	s.g.note(hint(s),4.)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.annex:return "backdoor"
	if l.kind=="siege":return "battle"
	if not here(l):return "exit"
	if way<0 or stage==2:return BENCH
	if way==1:return SCALES
	for j in 3:
		if not (seen&(1<<j)):return WHEELS[j]
	return WHEELS[draft(l.g.saga)]

func hint(s)->String:
	var key:=route(s.g.locals)
	if key==BENCH:return "Зена  ·  шов под камнем" if stage==2 else "Зена у каменных ветвей"
	if key==SCALES:return "Безмен  ·  кошель" if stage else "Безмен  ·  пробная гиря"
	if key in WHEELS:return "Против ветра  ·  найди отдушину" if seen==7 else "Корни  ·  "+NAMES[WHEELS.find(key)]
	return "Каменный лес  ·  Зена на площади"

func install(l):
	if not here(l):return
	var s=l.g.saga
	var cup=s.field.cup
	var live:=active(s)
	var choice:int=s.field.choice.get(66,-1)
	var actor=l.root.get_node_or_null(ACTOR)
	var stamp:=[live,way,stage,choice,s.decision,s.traces.get(66,-1)]
	if (live or choice>=0) and l.sites.get(BENCH,{}).get("rev")==stamp:return
	for key in [BENCH,SCALES]+WHEELS:
		if not l.sites.has(key):continue
		if l.target==key:l.stop()
		cup._clear(l,key)
	if not live and choice<0:
		if actor:actor.free()
		return
	if not actor:
		actor=l.g.castbook.spawn(l.root,"Зена",BENCH_AT+Vector2(-.73,-.5))
		actor.name=ACTOR
	var title:String=TITLES[choice] if choice>=0 else "Зена у корней"
	cup._prop(l,BENCH,title,BENCH_AT,Vector2.ZERO,Art.new().root_piece(choice,s.traces.get(66,s.decision)))
	l.sites[BENCH].rev=stamp
	if not live or stage==2:return
	if way==0:
		for j in 3:
			var key:String=WHEELS[j]
			cup._prop(l,key,NAMES[j]+" · вертушка",CRACKS[j],Vector2.ZERO,Art.new().crack())
			var wheel:=MeshInstance3D.new()
			wheel.name="Wheel"
			wheel.mesh=Art.new().rotor(draft(s)==j)
			wheel.material_override=l.streets._material._material
			wheel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wheel.position=Vector3(0,1.05,.12)
			l.root.get_node(key).add_child(wheel)
	elif way==1:
		cup._prop(l,SCALES,"Безмен Зены",CRACKS[2],Vector2.ZERO,Art.new().base())
		tilt(l)

func tilt(l):
	if not l.root.has_node(SCALES):return
	var arm=l.root.get_node(SCALES).get_node_or_null("Arm")
	if not arm:
		arm=MeshInstance3D.new()
		arm.name="Arm"
		arm.material_override=l.streets._material._material
		arm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.position=Vector3(0,1.29,.14)
		l.root.get_node(SCALES).add_child(arm)
	arm.mesh=Art.new().arm(hook,stage)
	arm.rotation.z=angle(l.g.saga,hook)

func angle(s,slot:int)->float:return clampf((mass(s)-slot)*.13,-.203,.203)

func tick(l,p:Vector2):
	var s=l.g.saga
	if way!=0 or stage==2 or not active(s) or l.g.page!="":return
	for j in 3:
		var wheel=l.root.get_node_or_null(WHEELS[j]+"/Wheel")
		if not wheel:continue
		wheel.rotation.z=fmod(l.g.elapsed*2.2,TAU)*(-1. if j==draft(s) else 1.)
		if not (seen&(1<<j)) and p.distance_squared_to(CRACKS[j])<.83*.83:
			look(s,j)
			l.g.note(NAMES[j]+"  ·  "+flow(s,j),3.)

func flow(s,j:int)->String:return "Воздух уходит вниз" if draft(s)==j else "Воздух идёт из земли"
func look(s,j:int):
	if seen&(1<<j):return
	seen|=1<<j
	s.g.save_game()
	s.g.hud.queue_redraw()

func panel(s)->String:
	var l=s.g.locals
	if not active(s) or not here(l) or s.g.hp<=0.:return ""
	if way<0 or stage==2:return BENCH if l.near(BENCH) or l.near("landmark") else ""
	if way==1:return SCALES if l.near(SCALES) else ""
	var nearest:=""
	var distance:=9.
	for key in WHEELS:
		if not l.near(key):continue
		var d:float=l._pos().distance_to(l.sites[key].pos)
		if d<distance:
			distance=d
			nearest=key
	return nearest

func use(l,key:String)->bool:
	if not here(l) or (key not in [BENCH,SCALES,"landmark"] and key not in WHEELS) or not l.near(key):return false
	var s=l.g.saga
	if s.field.choice.has(66) and key==BENCH:
		l.g.note(LORE[s.field.choice[66]],6.)
		return true
	if not active(s):return false
	if key=="landmark":key=BENCH
	if panel(s)!=key:
		l.g.note(hint(s),3.)
		return true
	if key in WHEELS:look(s,WHEELS.find(key))
	s.field.note=""
	s.open()
	if key==BENCH:l.g.trail.speech.say(l.g.trail,words(s),"Зена")
	return true

func words(s)->String:
	if way<0:
		return "Четверо ушли за сырьём. Вернулись трое. Говорят, четвёртый сбежал с деньгами. Скажи, Лаит, я зря каждое утро наливаю в его кружку?"
	if way==0:return "Наёмник закрыл за собой лаз. С той стороны остались зарубки. Видишь, под ногтем в каждой застряла медь? Он резал их ребром монеты."
	return "Он прорезал обе подкладки. Монета скатилась по корню. Смотри, где она застряла. Зарубки под самой корой."

func leave(s):
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,k:String):
	var l=s.g.locals
	var f=s.field
	f.note=""
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle" and way<0:
		f.reset()
		s._locate()
		s.g.save_game()
		s.g.panel("")
		return
	if k=="return" and way>=0 and stage==0 and here(l):
		reset()
		leave(s)
		return
	var key:=panel(s)
	if key=="":return
	if key==BENCH:
		if way<0 and k in ["air","balance"]:
			way=int(k=="balance")
			leave(s)
		elif stage==2 and k=="read":
			f.choice[66]=way
			f.reset()
			s.count=s.needed()
			install(l)
			s.g.save_game()
			s.g.hud.queue_redraw()
		return
	if key in WHEELS:
		var j:=WHEELS.find(key)
		look(s,j)
		if k=="open":
			if seen!=7:f.note="Сравни все три корня."
			elif j!=draft(s):f.note="Из этой щели дует наружу. Найди ту, что втягивает воздух."
			else:
				stage=2
				leave(s)
				return
	elif key==SCALES:
		if s.plaza.working==66:return
		match k:
			"less","more":hook=clampi(hook+(1 if k=="more" else -1),0,5)
			"weigh":
				if hook!=mass(s):f.note="Подвинь гирю к тому концу, который поднялся."
				elif stage==0:
					stage=1
					f.note="Гиря снята. Полный кошель оказался легче."
				else:
					stage=2
					leave(s)
					return
			_:return
		tilt(l)
	s.g.save_game()
	s.g.hud.queue_redraw()

func grab(s,pos:Vector2)->bool:
	return panel(s)==SCALES and absf(pos.y-face.y)<=67. and absf(pos.x-face.x-hook*44.)<=31.

func release(s,start:Vector2,delta:Vector2):
	if s.g.page!="saga" or not grab(s,start):return
	hook=preview_slot(delta)
	s.field.note=""
	tilt(s.g.locals)
	s.g.save_game()
	s.g.hud.queue_redraw()

func preview_slot(delta:Vector2)->int:
	if absf(delta.y)>73.:return hook
	return clampi(hook+roundi(delta.x/44.),0,5)

func gauge(h,s,m:Vector2):
	var fulcrum:=m+Vector2(-68,185)
	var current:=preview_slot(s.plaza.arrow) if s.plaza.working==66 else hook
	var tilt_angle:=-angle(s,current)
	var short_arm:=fulcrum+Vector2(-123,0).rotated(tilt_angle)
	var long_arm:=fulcrum+Vector2(272,0).rotated(tilt_angle)
	var far_end:=fulcrum+Vector2(265,0)
	face=fulcrum+Vector2(25,0)
	h.draw_line(Vector2(short_arm.x-43,fulcrum.y),far_end,h.BRASS,2.,true)
	h.draw_line(short_arm,long_arm,h.IVORY,6.,true)
	h.draw_colored_polygon([fulcrum,fulcrum+Vector2(15,57),fulcrum+Vector2(-15,57)],h.BRASS)
	h.draw_circle(fulcrum,7.,h.HIGHLIGHT)
	for d in [-1,1]:
		h.draw_line(short_arm,short_arm+Vector2(d*46,32),h.GOLD,2.)
	h.draw_line(short_arm+Vector2(-46,32),short_arm+Vector2(46,32),h.GOLD,6.)
	if stage:h.draw_circle(short_arm+Vector2(0,17),15.,Color("b56550"))
	else:h.draw_rect(Rect2(short_arm+Vector2(-16,0),Vector2(32,30)),Color("8abac5"))
	for j in 6:
		var slot:=fulcrum+Vector2(25+j*44,0).rotated(tilt_angle)
		h.draw_line(slot-Vector2(0,6),slot+Vector2(0,8),h.GOLD,2.)
		if j==current:
			h.draw_circle(slot,17.,h.HIGHLIGHT)
			h.draw_circle(slot,9.,Color("254553"))
	s.reader._fit(h,("Ровно" if mass(s)==current else ("Тянет влево" if current<mass(s) else "Тянет вправо")),m.x+148,m.y+260,180,h.GOLD,h.BODY,18)
	Menu.button(h,m,"less","Левее",-190,165,308)
	Menu.button(h,m,"weigh","Взвесить",0,184,308)
	Menu.button(h,m,"more","Правее",190,165,308)

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var line:="На площади Зена ставит четыре кружки. Наёмник пропал вместе с жалованьем. В отряде его уже считают вором."
	var height:=171
	var key:=panel(s)
	var heading:=hint(s)
	if key==BENCH:
		line="Зена  ·  "+words(s)
		if way<0:
			Menu.button(h,m,"air","Проверить щели",-148,278)
			Menu.button(h,m,"balance","Взвесить плату",148,278)
		else:
			if s.decision==0:line+=" Снизу тянут за верёвку."
			if s.decision==1:line+=" У входа щёлкнул пустой капкан."
			Menu.button(h,m,"read","Прочесть зарубки",0,333)
	elif key in WHEELS:
		var j:=WHEELS.find(key)
		heading=NAMES[j]+"  ·  "+flow(s,j)
		line="Из целого корня дует. Пролом втягивает воздух. Проверь все три корня."
		if sprout(s):line+=" Живой росток Оксаны гнётся над щелью."
		elif s.field.choice.has(65):line+=" Поставь древко поперёк щели."
		height=120
		for k in 3:
			var x:=m.x+(k-1)*188
			var status:="?"
			if seen&(1<<k):status="вниз" if draft(s)==k else "вверх"
			s.reader._fit(h,NAMES[k]+"  "+status,x,m.y+213,169,h.HIGHLIGHT if j==k else h.IVORY,h.BODY,21)
		Menu.button(h,m,"open","Поднять кору",0,300)
	elif key==SCALES:
		heading="Безмен  ·  "+("проверить кошель" if stage else "запомнить вес платы")
		line="Тяни гирю к поднятому краю. "+("Сравни вес кошеля." if stage else "Слева вес платы.")
		height=86
		gauge(h,s,m)
	elif here(l):
		if way<0:line="Зена ждёт с западной стороны каменных ветвей."
		elif stage==2:line="Вернись к Зене. Дай ей самой прочесть зарубки."
		elif way==0:line="Пройди мимо каждой вертушки или коснись её на плане. Сравни направление воздуха. Подними кору там, где щель тянет воздух вниз."
		else:line="Ищи безмен у восточной кромки площади. Слева контрольный груз, справа медная гиря на подвижном крюке. Запомни вес."
	s.reader._fit(h,heading,m.x,m.y+37,606,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(31,64),598,height)
	s.reader._fit(h,s.field.note,m.x,m.y+365,605,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if way<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif stage==0 and here(l):Menu.button(h,m,"return","Сменить способ",190,235,416,false)

# A coin down the shaft. It ricochets from either bracket; the toothed
# point reverses the direction, a smooth stretcher buckle does not.
func rebound(s,a:Array)->int:
	var col:int=a[2]
	if a[1]==0:return col
	if s.traces.get(65)==1:return 2-col
	if splints(s):return col
	return (col+1)%3

func catch_coin(f,s,a:Array,k:String):
	if k=="reset":a[1]=0
	elif k in ["0","1","2"]:
		if a[1]==0:
			a[2]=int(k)
			a[1]=1
		elif int(k)==rebound(s,a):
			f.finish(s,s.g.locals,a)
			s.g.save_game()
			return
		else:
			a[1]=0
			f.notice="Звякнуло у ног. Брось монету ещё раз."
	else:return
	f.work[133]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw_coin(f,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var a:Array=f.bundle(s)
	var title:="Щель в коре  ·  "+("ответ снизу" if a[1] else "одна монета")
	var line:="Брось монету в один из желобов. Если наёмник жив, он вернёт её. Угадай, куда подставить ладонь."
	if a[1]:
		match s.traces.get(65):
			1:line="На наконечнике монета отскакивает с левого края вправо и наоборот. Средний желоб прямой."
			0:line="Скоба от носилок удерживает каждый желоб на месте. Верни ладонь к тому, откуда послал монету."
			_:line="Косая зарубка уводит монету на один желоб вправо. Из крайнего справа она попадает в левый."
	s.reader._fit(h,title,m.x,m.y+38,581,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,line,p+Vector2(42,69),574,110)
	for j in 3:
		var at:=m+Vector2((j-1)*192,206)
		h.draw_rect(Rect2(at-Vector2(38,27),Vector2(76,91)),Color("142c32"))
		for d in [-1,1]:h.draw_line(at+Vector2(d*34,-26),at+Vector2(d*34,64),h.BRASS,4.)
		if a[1] and a[2]==j:
			h.draw_circle(at,17.,h.GOLD)
			h.draw_circle(at,11.,h.IVORY,false,2.)
		f.btn(h,m,j,3,str(j),("Поймать " if a[1] else "Бросить ")+str(j+1),331)
	s.reader._fit(h,f.notice,m.x,m.y+415,601,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	const AQUA:=Color("4bb6af")
	const CARD:=Color("b14337")
	func coin(at:Vector3):
		rod(at-U*.016,at+U*.016,.104,BRASS,METAL,10)
		rod(at-U*.022,at+U*.022,.073,BRONZE,METAL,8)
		rod(at-X*.04+U*.026,at+X*.04+U*.026,.012,BRASS,METAL,5)

	func crack()->Mesh:
		rng.seed=6601
		for side:float in S:
			var a:=Z*side
			stem([-X*.78+a*.23,X*-.32+U*.08+a*.17,X*.38+U*.13+a*.22,X*.814+a*.54],
				[.047,.18,.196,.081],STONE_GREY,STONE,9,.085)
		rod(U*.097,U*1.09,.057,BEAM,WOOD,7,.043)
		band(0,0,.57,.074,.073,BRASS,METAL)
		return finish()

	func rotor(inlet:bool)->Mesh:
		rng.seed=6602
		var shade:=AQUA if inlet else CARD
		for j in 5:
			var a:=Vector3(cos(j*TAU/5),sin(j*TAU/5),0)
			var b:=Z.cross(a)*(-1. if inlet else 1.)
			var corner:=a*.393+b*.205
			var folded:=a*.33-b*.138+Z*.068
			var mid:=a*.105+b*.05+Z*.124
			face([Vector3.ZERO,folded,corner],shade,CLOTH)
			face([Vector3.ZERO,corner,folded],shade,CLOTH)
			face([folded,corner,mid],IVORY,CLOTH)
			face([folded,mid,corner],IVORY,CLOTH)
			rod(corner,folded,.01,BRASS,METAL)
		rod(-Z*.107,Z*.162,.066,BRASS,METAL,10)
		return finish()

	func base()->Mesh:
		rng.seed=6603
		for i in 3:
			rod(polar(0,.05,0,.56,i*TAU/3.),U*.63,.055,BEAM,WOOD,8)
		ring(0,0,.05,.25,.138,.22,BRONZE,METAL,12)
		rod(U*.148,U*1.355,.091,BEAM,WOOD,10,.067)
		for i in 4:band(0,0,.175+i*.348,.099,.048,BRASS,METAL,10)
		jewel(0,1.423,0,.132,AQUA,GLASS)
		return finish()

	func purse(at:Vector3,opened:bool):
		stone(at+U*.16,Vector3(.235,.184,.18),CARD,CLOTH,10,.092)
		ring(at.x,at.z,at.y+.271,.13,at.y+.398,.213 if opened else .099,BEAM,CLOTH,10)
		band(at.x,at.z,at.y+.297,.161,.032,BRASS,METAL,10)
		if opened:
			rod(at+Z*.172+U*.19,at+Z*.186+U*.12+X*.109,.018,SOOT,CLOTH,6)
			for i in 4:coin(at+X*(.253+i*.083)+U*.055+Z*(.246-.137*(i%2)))

	func arm(slot:int,phase:int)->Mesh:
		rng.seed=6604
		rod(-X*.759,X*1.096,.048,BRONZE,METAL,8)
		rod(Vector3.ZERO,Z*.183,.073,BRASS,METAL,10)
		for j in 6:
			band(.168+j*.172,0,-.049,.052,.101,BRASS,METAL,7)
		var mass_at:=X*(.168+slot*.172)
		rod(mass_at,mass_at-U*.38,.026,BRASS,METAL,6)
		stone(mass_at-U*.361,Vector3(.126,.148,.126),AQUA,METAL,10,.077)
		var plate:=-X*.665-U*.641
		for k in 3:
			rod(-X*.665,plate+polar(0,.006,0,.244,TAU*k/3.),.015,BRASS,METAL,5)
		ring(plate.x,0,plate.y-.064,.14,plate.y+.003,.269,BRASS,METAL,14)
		if phase==0:stone(plate+U*.149,Vector3(.153,.193,.153),IRON,METAL,9,.063)
		else:purse(plate,false)
		return finish()

	func shaft(decision:int)->Mesh:
		rng.seed=6605
		for j in 3:
			var p:=X*(j-1)*.251
			rod(p+U*.053+Z*.17,p+U*.631-Z*.19,.118,STONE_GREY,STONE,8)
			coin(p+U*.161+Z*.254)
		if decision==0:
			for i in 5:
				var y:=.052+i*.036
				for j in 14:rod(polar(.497,y,0,.23,j*TAU/14),polar(.497,y,0,.23,(j+1)*TAU/14),.022,OAK,WOOD,5)
		elif decision==1:
			for j in 6:
				var at:=polar(0,.055,0,.433,j*TAU/6)
				rod(at,at*1.43+U*.051,.092,IRON,METAL,7,.02)
		return finish()

	func trophy(result:int,decision:int)->Mesh:
		rng.seed=6606
		stone(U*.193,Vector3(.454,.259,.31),STONE_GREY,STONE,10,.062)
		if result==0:
			rod(U*.22,U*1.078,.107,BRONZE,METAL,10)
			ring(0,0,1.,.103,1.238,.23,BRASS,METAL,11)
			rod(U*1.213,U*1.231,.202,SOOT,STONE,10)
			stem([U*1.24,X*.237+U*1.401,X*.442+U*1.249,X*.571+U*1.275],[.041,.068,.037,.008],AQUA,CLOTH,7)
		else:
			rod(-X*.385+U*.412,-X*.38+U*1.218,.042,BEAM,WOOD,7)
			rod(-X*.38+U*1.218,X*.19+U*1.218,.042,BRONZE,METAL,8)
			rod(U*1.218,U*.811,.016,BRASS,METAL,5)
			purse(U*.447,true)
		if decision>=0:flag(.159,.931,.132,.208,.328,AQUA if decision==0 else CARD)
		return finish()

	func root_piece(result:int,decision:int)->Mesh:
		rng.seed=6607
		for j in 3:
			var d:=.2*(j-1)
			stem([Vector3(-.787,.038,.24+d),Vector3(-.23,.193,d),Vector3(.156,.219,d),Vector3(.635,.032,d-.33)],[.038,.124,.163,.034],STONE_GREY,STONE,9,.11)
		for j in 4:
			var p:=X*(j-1.5)*.237+U*.327+Z*.11
			var tint:=BRASS if j!=3 else AQUA
			ring(p.x,p.z,p.y,.081,p.y+.19,.106,tint,METAL,10)
			rod(p+U*.185,p+U*.194,.092,SOOT,STONE,9)
			if j<3 or decision>=0:rod(p+U*.19,p+U*.197,.084,BRONZE,WATER,8)
		if result==1:
			for j in 4:coin(X*((j-1.5)*.218)+U*.056+Z*.46)
		elif result==0:flag(-.45,.91,-.01,.28,.452,AQUA)
		return finish()
