extends RefCounted

# Coordinates in the horizontal plane. The lip is z=0. Positive z faces the ford.
const ORIGIN=Vector2(-23.,-8.2)
const ANGLE=-.41
const BOWLS="grotto28_bowls"
const CACHE="grotto28_cache"
const KINDS=[BOWLS,CACHE]
const SMALL=3
const LARGE=5
const MARK=4
const Resident=preload("res://folk/npc.gd")
const Keepsakes=preload("res://wander28/keepsakes.gd")
const TITLE=["Три медные чаши","Ларец за водой"]
var opened:=false
var choice:=0
var small:=0
var large:=0
var claimed:=-1
var reading:=false
var dialogue:=0
var _root:Node3D
var _view=preload("res://wander28/falls_view.gd").new()
var _seal:=[]

func point(x:float,z:float)->Vector2:
	return ORIGIN+Vector2(x,z).rotated(-ANGLE)

func local(p:Vector2)->Vector2:
	return (p-ORIGIN).rotated(ANGLE)

func reset():
	opened=false
	choice=0
	small=0
	large=0
	claimed=-1
	close()

func close():
	reading=false
	dialogue=0

func read_save(cfg:ConfigFile):
	reset()
	opened=is_same(cfg.get_value("explore","sluice28",false),true)
	if opened:
		large=MARK
		var route=cfg.get_value("explore","spring28",0)
		if route is int and route in [1,2]:
			choice=route
			var day=cfg.get_value("explore","water_day28",-1)
			if day is int and day>=1 and day<1000000000:claimed=day
	else:
		var left=cfg.get_value("explore","cup28",0)
		var right=cfg.get_value("explore","jug28",0)
		if left is int and left>=0 and left<=SMALL:small=left
		if right is int and right>=0 and right<=LARGE and right!=MARK:large=right

func write(cfg:ConfigFile):
	for pair in [["sluice28",opened],["cup28",small],["jug28",large],["spring28",choice],["water_day28",claimed]]:
		cfg.set_value("explore",pair[0],pair[1])

func anchors(w,k:Vector2i,items:Array):
	if k!=w.cell(ORIGIN):return
	# Both actions and the whole wall share a lifetime on either side of the
	# chunk boundary. Reuse the naturally clear bank, preserving the road's seed.
	for i in 2:
		items.append({"kind":"grotto28","key":KINDS[i],"title":TITLE[i],"site":i+6,
			"pos":point(1.7,1.65) if i==0 else point(0.,-3.1)})

func circle(x:float,z:float,r:float)->Vector3:
	var p:=point(x,z)
	return Vector3(p.x,p.y,r)

func build(w,item:Dictionary,parent:Node3D,solid:Array):
	if item.key!=BOWLS:return
	_root=Node3D.new()
	_root.name="Cascade28"
	parent.add_child(_root)
	_root.global_position=w.g.floor_pos(ORIGIN)
	# Walls, footing and closed spillway participate in the same queries as
	# trees, including path finding, sliding, thrown attacks and dodges.
	for sign_x in [-1.,1.]:
		for z in [-3.9,-2.05,-.2]:
			for x in [2.41,3.54]:
				solid.append(circle(x*sign_x,z,1.09))
	for i in range(-2,3):solid.append(circle(i*.9,-4.41,.63))
	_seal.clear()
	if not opened:
		for i in range(-1,2):_seal.append(circle(i*.96,-.05,.57))
		solid.append_array(_seal)
	_view.build(w,_root,ORIGIN,ANGLE)
	update(w,0.)

func update(w,dt:float):
	if is_instance_valid(_root) and _root.is_visible_in_tree() and w.pos().distance_squared_to(ORIGIN)<48.*48.:
		_view.tick(w,dt,opened,choice!=0,small,large)

func reaches(w,id:int)->bool:
	if id not in [6,7] or not w.active or w.sail():return false
	var item=w.objs.get(KINDS[id-6])
	if not item or w.pos().distance_to(item.pos)>w.DIST:return false
	var here:=local(w.pos())
	if id==6:return here.y>.38 and here.x>-.98
	return opened and here.y> -3.88 and here.y<-.93 and absf(here.x)<1.33 and w.clear(w.pos(),item.pos,.08)

func runs(a)->bool:
	return a.g.watch.night() or a.w.climate._rain>.35

func begin(a):
	var camera:Camera3D=a.g.camera
	var basis:=Basis(Vector3.UP,ANGLE)
	var at:Vector3=a.g.floor_pos(ORIGIN)
	var bowls:bool=a.scene==6
	var center:=at+basis*(Vector3(2.55,1.21,1.05) if bowls else Vector3(0.,.53,-3.35))
	camera.position=center+basis*(Vector3(.32,1.36,4.52) if bowls else Vector3(.49,1.08,2.38))
	camera.look_at(center)
	camera.translate_object_local(Vector3(1.17 if bowls else .60,0.,0.))
	update(a.w,0.)

func _move(a,cmd:String):
	if opened or not runs(a):return
	match cmd:
		"wander28_fill":
			if small==SMALL:
				a.note="Левая чаша уже полна."
				return
			small=SMALL
		"wander28_pour":
			var amount:=mini(small,LARGE-large)
			if amount<=0:
				a.note="Опорожни правую чашу." if large==LARGE else "Сначала набери воду в левую чашу."
				return
			large+=amount
			small-=amount
		"wander28_drain":
			large=0
		_:return
	a.note=""
	if large==MARK:
		opened=true
		var solid:Array=a.w.chunks[a.w.cell(ORIGIN)].solid
		for seal in _seal:solid.erase(seal)
		_seal.clear()
		a.g.sound.play("rune")
	update(a.w,0.)
	a.g.save_game()

func command(a,cmd:String):
	if not reaches(a.w,a.scene) or a.g.stable.is_mounted():return
	if a.scene==6:_move(a,cmd)
	elif a.scene==7 and choice==0:
		if cmd=="wander28_read" and not reading:
			reading=true
			a.g.trail.speech.say(a.g.trail,letter(),"Стеша")
		elif reading and cmd in ["wander28_give","wander28_keep"]:
			choice=1 if cmd=="wander28_give" else 2
			a.g.trail.speech.stop()
			a.rebuild()
			update(a.w,0.)
			a.g.sound.play("rune")
			a.w.gain(12,7,[0,0,0,1])

func letter()->String:
	return "Мам, я починила затвор. Два жёлоба, а штырь один. Без воды кони падут. Без льна чем зашивать паруса?"

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var title:String=TITLE[a.scene-6]
	var body:=""
	var sub:=""
	var strip:="ВОДОПАД"
	if a.scene==6:
		if opened:
			title="Тихий проход"
			body="Чаша накренилась. Вода уходит в сторону. Сквозь брызги видно ларец."
			sub=a.village.TRAIL if choice else "Выйди из осмотра. Пройди между струями до задней стенки грота."
		elif not runs(a):
			title="Сухой жёлоб"
			body="На камне вырезаны полумесяц и капля. В сухой день вода не достаёт до чаш."
			sub="Приходи в дождь или после заката. У костра можно дождаться сумерек."
		else:
			body="Средняя чаша треснула. Набери ровно четыре меры в правую, используя левую."
			_draw_levels(h,c)
			h.button("wander28_fill","Наполнить левую",c+Vector2(-119,60),227,false,61)
			h.button("wander28_pour","Перелить",c+Vector2(119,60),227,true,61)
			h.button("wander28_drain","Вылить всё из правой",c+Vector2(0,132),465,false,61)
			atlas._fit(h,a.note if a.note!="" else tip(),c+Vector2(0,198),475.,18,h.BLUE)
	else:
		strip="ПОД СКАЛОЙ"
		if choice:
			title="Вода пошла"
			body=outcome()
			sub=a.village.TRAIL
		elif not reading:
			title="Письмо на льне"
			body="В крышке медный штырь. Под ним лоскут, исписанный углём."
			sub="«Маме в Медный Лог. Если там ещё есть кому читать»."
			h.button("wander28_read","Развернуть лоскут",c+Vector2(0,73),451,true,68)
		else:
			title="Стеша"
			body=letter()
			sub="Куда направить воду? Штырь застрянет в пазу."
			h.button("wander28_give","К будке  ·  водопой",c+Vector2(0,42),450,true,66)
			h.button("wander28_keep","К веслу  ·  поле льна",c+Vector2(0,122),450,false,66)
	h.words(strip+"     /     "+a.g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	atlas._fit(h,title,c+Vector2(0,-221),492.,43,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),222.)
	atlas._two_lines(h,body,c+Vector2(0,-126),492.,21,h.IVORY)
	if sub!="":atlas._two_lines(h,sub,c+Vector2(0,-53),483.,20,h.BLUE)
	h.button("wander28_back","В путь",c+Vector2(0,255),450,false,65)

func tip()->String:
	if large==LARGE:return "В левой остался излишек. Освободи правую."
	if small>0:return "Жёлоб остановит воду, когда правая заполнится."
	if large==1:return "Одна мера уже есть. Сколько добавить?"
	if large==3:return "В правой осталось место для двух мер."
	return "Кран наполняет левую чашу до края."

func outcome()->String:
	return "У будки на пошлине теперь есть водопой. Там можно наполнить одну флягу в сутки." if choice==1 else "Ручей дошёл до весла с лентой. Там можно срезать лён раз в сутки."

func _draw_levels(h,c:Vector2):
	for left in [true,false]:
		var val:=small if left else large
		var cap:=SMALL if left else LARGE
		var base:=c+Vector2(-118 if left else 118,-18)
		h.words(("Левая" if left else "Правая")+"   %d / %d"%[val,cap],base-Vector2(0,39),21,h.IVORY)
		for j in cap:
			var p:=base+Vector2((j-(cap-1)*.5)*37,0)
			h.draw_rect(Rect2(p-Vector2(16,12),Vector2(32,24)),Color("45b9ca" if j<val else "223c49"))
			if not left and j==MARK-1:
				h.draw_rect(Rect2(p-Vector2(16,12),Vector2(32,24)),h.GOLD,false,2.)
				h.gem(p+Vector2(0,18),4,h.GOLD)
	h.words("→",c-Vector2(0,22),28,h.GOLD)

# The sign, the old lamp dialogue and the spring can share the same spot.
# A second button opens the conversation without advancing the lamp story.
const MOTHER=["Штырь вошёл? Моя Стеша всё-таки сдержала слово. Даже засечки на жёлобе её.",
	"В Медном Логу кони таскали фляги на себе. По глотку на двор. А сами на обратном пути жевали снег.",
	"Для парусных дел мастеров. Стеша в детстве держала нить за кончик. Боялась, что ветер утащит парус."]

func plant(w,channel:Node3D):
	var actor:=Resident.new()
	actor.name="Domna"
	actor.position=Vector3(1.13,0.,-.105) if choice==1 else Vector3(-1.11,0.,-.26)
	var at:=channel.global_position+actor.position
	actor.position.y+=w.scenery.elevation(Vector2(at.x,at.z))-at.y
	actor.rotation.y=-.51 if choice==1 else .54
	var prev:=Resident._resident
	Resident._resident=3
	actor.setup("citizen")
	actor._look24="citizen_free"
	Resident._resident=prev
	actor._time=2.2
	actor.process_mode=Node.PROCESS_MODE_ALWAYS
	actor.walking(false)
	actor.distant=true
	actor.attend(0.,false,false,"market")
	Keepsakes.new().dress(actor,4)
	channel.add_child(actor)

func channel_at(a):
	var item=a.w.objs.get("ferry28_"+str(2-choice))
	if choice==0 or item==null or not is_instance_valid(item.node):return null
	return item.node.get_node_or_null("Spring28")

func _line(a)->String:
	if a.village.ending:
		if a.village.reunited(a):
			return ["Издали она такая же маленькая, как в день, когда пошла в первый раз на верфь.","Я эту воду теперь по звуку узнаю. А раньше принимала за её шаги.","Слышишь? Даже когда она рядом, мне всё чудится звон."][dialogue]
		return ["За рекой что-то белеет. Ты тоже видишь?","Там на крыше новый знак. Стеша знает, что он значит.","Хоть бы на рассвете не было тумана. Я хочу её первая заметить."][dialogue]
	if dialogue==1:return MOTHER[choice]
	if dialogue==2:
		if a.result==choice and a.reunion.tied:
			return ("Савел обещал отнести письмо в деревню. Аксинья уже вынула вёсла." if choice==1 else "Ярина срисовала тропу к нашему дому. На её старой карте была только река.")
		return "Ищи в Медном Логу синюю ставню. Стеша привязала к ней колокольчик, чтобы я услышала, как она вернётся."
	return MOTHER[0]

func _say(a):
	var speaker:Resident=channel_at(a).get_node("Domna")
	speaker.distant=false
	speaker.attend(.13 if choice==1 else -.13,dialogue!=1,dialogue==1,"inn" if dialogue==2 else "")
	a.g.trail.speech.say(a.g.trail,_line(a),"Домна")

func at_source(a)->bool:
	return choice!=0 and a.scene==2-choice

func _near(a)->bool:
	return choice!=0 and a.w.active and not a.w.sail() and a.w.pos().distance_to(a.POINTS[2-choice])<=a.w.DIST and channel_at(a)!=null

func meet(a):
	if not at_source(a) or not _near(a):return
	var actor:Resident=channel_at(a).get_node("Domna")
	if a.reunion.audience(a):a.cue(-1)
	a.reunion.close()
	a.hide_rider()
	a.scene=8
	a.note=""
	dialogue=0
	var center:=actor.global_position+Vector3(.34 if choice==2 else -.34,1.04,0)
	var camera:Camera3D=a.g.camera
	camera.position=center+Vector3(.86 if choice==2 else -.88,1.01,3.98)
	camera.look_at(center)
	camera.translate_object_local(Vector3(.97,0.,0.))
	_say(a)

func collect(a,cmd:String):
	if a.scene!=8 or not _near(a):return
	if cmd=="wander28_listen" and dialogue<2:
		dialogue+=1
		_say(a)
		return
	if cmd!="wander28_water" or dialogue!=2:return
	if claimed==a.g.watch.day():
		a.note="На сегодня хватит. Загляни завтра."
		return
	if a.w.danger():
		a.note="Сначала оторвись от погони."
		return
	if choice==1 and a.g.potions>=3+a.g.town.data.bag:
		a.note="Фляги полны. Вернись, когда освободится место."
		return
	claimed=a.g.watch.day()
	if choice==1:a.g.potions+=1
	else:a.g.gear.materials[3]+=1
	a.note="Наполнена одна фляга." if choice==1 else "Лён собран. Один моток в рюкзаке."
	a.g.save_game()

func draw_spring(a,h,c:Vector2):
	var atlas=a.w.atlas
	h.words(("ВОДОПОЙ" if choice==1 else "ЛЬНЯНОЕ ПОЛЕ")+"     /     "+a.g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	atlas._fit(h,"Домна",c+Vector2(0,-221),492.,43,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),222.)
	atlas._two_lines(h,_line(a),c+Vector2(0,-118),485.,22,h.IVORY)
	if dialogue<2:
		atlas._two_lines(h,"[Старуха разглаживает мокрый лоскут.]" if dialogue==0 else "[Она вытягивает из подола синюю нить.]",c+Vector2(0,-22),481.,19,h.BLUE)
		var prompt:="А для кого эта вода?" if dialogue==0 else "А где ваш дом?"
		if a.village.ending:prompt="Что вы слышите?" if dialogue==0 and a.village.reunited(a) else "Дальше"
		h.button("wander28_listen",prompt,c+Vector2(0,100),448,true,69)
	else:
		atlas._two_lines(h,a.note if a.note!="" else ("Приходи завтра." if claimed==a.g.watch.day() else "Можно взять раз в сутки."),c+Vector2(0,-23),483.,20,h.BLUE)
		if claimed!=a.g.watch.day():h.button("wander28_water","Наполнить флягу" if choice==1 else "Срезать лён",c+Vector2(0,103),448,true,67)
	h.button("wander28_back","В путь",c+Vector2(0,255),450,false,65)

func bottom(a,h,c:Vector2):
	if a.village.meeting(a):
		var who:String="Семья" if a.village.reunited(a) else "Домна"
		if at_source(a):
			h.button("wander28_source","Вода" if choice==1 else "Лён",c+Vector2(-161,255),148,false,65)
			h.button("wander28_family",who,c+Vector2(0,255),150,true,65)
			h.button("wander28_back","В путь",c+Vector2(161,255),148,false,65)
		else:
			h.button("wander28_family",who,c+Vector2(-116,255),215,true,65)
			h.button("wander28_back","В путь",c+Vector2(116,255),215,false,65)
	elif at_source(a):
		h.button("wander28_source","Водопой" if choice==1 else "Лён",c+Vector2(-116,255),215,false,65)
		h.button("wander28_back","В путь",c+Vector2(116,255),215,false,65)
	else:
		h.button("wander28_back","К карте" if a.scene==4 else "В путь",c+Vector2(0,255),450,false,65)
