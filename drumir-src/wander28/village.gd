extends RefCounted

const Site=preload("res://wander28/log_site.gd")
const Yard=preload("res://wander28/log_yard.gd")
const House=preload("res://wander28/log_house.gd")
const Return=preload("res://wander28/log_return.gd")
const SEAM=1
const MOULD=2
const NEEDLE=[0,2,1,2]
const SPEAKERS=["Домна","Стеша"]
const TRAIL="Обойди водопад справа. За скалой иди за медными рыбками до синей ставни."
var house:=House.new()
var fourth=preload("res://wander28/fourth.gd").new()
var family:=Return.new()
var evidence:=0
var stitches:=0
var die:=0
var ending:=0
var day:=0
var told:=false
var promised:=0
var paid:=false
var workday:=-1
var beat:=0
var brake:=false
var _root:Node3D
var _plots:=[]
var _quality:=-1
var _cut:=false
var framing:=0.

func reset():
	fourth.reset()
	evidence=0
	stitches=0
	die=0
	ending=0
	day=0
	told=false
	promised=0
	paid=false
	workday=-1
	beat=0
	brake=false
	_cut=false
	framing=0.

func read_save(cfg:ConfigFile):
	reset()
	evidence=_int(cfg,"signs_log28",3)
	stitches=4 if evidence&SEAM else _int(cfg,"seam28",3)
	die=3 if evidence&MOULD else _int(cfg,"die28",2)
	if evidence!=3:return
	var mark:=_int(cfg,"signal28",2)
	var sent:=_int(cfg,"sent28",999999999)
	if not mark or sent==0:return
	ending=mark
	day=sent
	told=is_same(cfg.get_value("explore","told28",false),true)
	promised=_int(cfg,"answer28",2)
	paid=promised!=0 and is_same(cfg.get_value("explore","pair28",false),true)
	var last:=_int(cfg,"workday28",999999999)
	if paid and last>day:workday=last

func _int(cfg:ConfigFile,key:String,limit:int)->int:
	var x=cfg.get_value("explore",key,0)
	return x if x is int and x>=0 and x<=limit else 0

func write(cfg:ConfigFile):
	fourth.write(cfg)
	for row in [["signs_log28",evidence],["seam28",stitches],["die28",die],
		["signal28",ending],["sent28",day],["told28",told],["answer28",promised],
		["pair28",paid],["workday28",workday]]:
		cfg.set_value("explore",row[0],row[1])

func reunited(a)->bool:
	return ending!=0 and a.g.watch.day()>day

func site(a)->int:
	return 1 if a.grotto.choice==1 else 0

func meeting(a)->bool:
	return ending!=0 and a.scene==site(a)

func anchors(w,k:Vector2i,items:Array):
	if k!=w.cell(Site.HOME):return
	for i in 3:
		items.append({"kind":"log28","key":Site.KEYS[i],"title":Site.LABELS[i],
			"site":i+9,"pos":Site.HOME+Site.STOPS[i]})

func _plot(w,parent:Node3D,p:Vector2,kind:int,angle:float):
	var base:=Node3D.new()
	parent.add_child(base)
	base.global_position=w.g.floor_pos(p)
	base.rotation.y=angle
	_plots.append([base,kind])

func plant(w,k:Vector2i,section:Node3D,solid:Array):
	if k!=Vector2i.ZERO and k!=w.cell(Site.HOME):return
	# Don't change the generation seed or move existing resource nodes.
	_plots=_plots.filter(func(row):return is_instance_valid(row[0]) and row[0].is_visible_in_tree())
	for i in Site.SIGNS.size():
		var p:Vector2=Site.SIGNS[i]
		if k!=w.cell(p):continue
		var goal:Vector2=Site.SIGNS[i+1] if i<2 else Site.HOME+Vector2(0,5)
		_plot(w,section,p,2,Vector2.UP.angle_to(goal-p)*-1.)
		solid.append(Vector3(p.x,p.y,.2))
	if k==w.cell(Site.HOME):
		for i in 2:
			var p:Vector2=Site.RUINS[i]
			_plot(w,section,p,i,.35 if i==0 else -.56)
			solid.append(Vector3(p.x,p.y,3.18))
		_root=Node3D.new()
		_root.name="CopperHollow28"
		section.add_child(_root)
		_root.global_position=Vector3(Site.HOME.x,w.scenery.relief.elevation(Site.HOME),Site.HOME.y)
		house.build(_root,w.g.detail_quality())
		Site.collision(solid)
		_cut=false
	_quality=-1
	update(w,0.)

func _refresh(w):
	_quality=w.g.detail_quality()
	var model:=Yard.new()
	model.district=w.places._material
	for row in _plots:
		var parent=row[0]
		if not is_instance_valid(parent) or not parent.is_visible_in_tree():continue
		for child in parent.get_children():
			parent.remove_child(child)
			child.queue_free()
		model.build(parent,_quality,row[1])
	house.set_quality(_quality)

func update(w,dt:float):
	if _quality!=w.g.detail_quality():_refresh(w)
	if not is_instance_valid(_root) or not _root.is_visible_in_tree():return
	var p:Vector2=w.pos()-Site.HOME
	if p.length_squared()>48.*48.:
		framing=0.
		return
	# Enter across the sill, never from the porch or the back of the kiln.
	# Hysteresis only affects the view. Interactions use the physical walls.
	_cut=Site.inside(w.pos()) or (_cut and absf(p.x)<1.12 and p.y>=3.1 and p.y<3.33)
	house.set_focus(w.g.hero.position+Vector3.UP if w.g.hero.visible else House.FAR)
	house.tick(dt,_cut,not brake,ending,reunited(w.wander))
	house.display_token(fourth.at_home())
	# Couple zoom to actual depth in the room. Crossing the same patch from
	# outside the side wall should never move the camera.
	framing=house.opening*(1.-smoothstep(1.23,3.32,p.y))


func reaches(w,id:int)->bool:
	if not w.active or w.sail() or id<9 or id>11:return false
	var p:Vector2=w.pos()
	var target:Vector2=Site.HOME+Site.STOPS[id-9]
	if not w.objs.has(Site.KEYS[id-9]) or target.distance_squared_to(p)>3.35:return false
	if id==Site.BELL:
		if p.y<Site.HOME.y+3.46:return false
	elif not Site.inside(p):return false
	return w.clear(p,target,.04)

func _camera(a,at:Vector3,eye:Vector3):
	var camera:Camera3D=a.g.camera
	var target:=_root.global_position+at
	camera.position=_root.global_position+eye
	camera.look_at(target)
	camera.translate_object_local(Vector3(camera.position.distance_to(target)*tan(deg_to_rad(camera.fov*.5))*.78,0,0))

func open(a):
	a.hide_rider()
	fourth.active=false
	beat=0
	brake=false
	_station(a)
	update(a.w,0.)
	if fourth.available(a):
		fourth.enter(a)
	else:_read(a)

func _station(a):
	match a.scene:
		Site.BENCH:_camera(a,Vector3(-2.70,1.07,-.75),Vector3(-.72,2.98,.14))
		Site.KILN:_camera(a,Vector3(2.6,1.2,-1.68),Vector3(1.,2.74,-.36))
		Site.BELL:_camera(a,Vector3(3.1,1.61,3.33),Vector3(5.96,2.59,6.99))

func close(a):
	fourth.active=false
	if a.scene==Site.FAMILY:family.release(a)
	brake=false
	beat=0
	a.g.trail.speech.stop()

func _read(a):
	var line:=clue(a.scene)
	if not line.is_empty():a.g.trail.speech.say(a.g.trail,line,"Стеша")

func clue(id:int)->String:
	if id==Site.BENCH and evidence&SEAM:
		return "Мам, я отвезла ребят с горевшей верфи на остров. Сушу им рубашки на мачте."
	if id==Site.KILN and evidence&MOULD:
		return "Лью штыри на острове. Если дорога открыта, подними парус или поставь медную рыбу."
	return ""

func destination(a)->String:
	return "у будки" if site(a)==1 else "у весла"

func hint(a)->String:
	if paid and fourth.state==fourth.PACKED:
		if a.pier.repair:return "В Сетных Дворах оставь свёрток на крайней доске у сходни."
		return "Отнеси свёрток в Сетные Дворы. Сначала почини сходню у трёх рубашек."
	if paid and not fourth.state:return fourth.invitation(ending)
	if ending:
		if paid:return "Мастерская "+destination(a)+". Раз в сутки можно обменять материалы."
		return ("Стеша вернулась. Поговори с ней " if reunited(a) else "Жди Стешу завтра ")+destination(a)+"."
	if evidence==3:return "Снаружи у синей ставни ухватись за цепь колокольчика."
	if evidence==SEAM:return "На полях выкройки отпечаталась копоть. Осмотри печь."
	if evidence==MOULD:return "Один край формы опутан синей нитью. Осмотри парус на столе."
	return TRAIL

func _ring(a,option:int):
	if ending or evidence!=3 or not brake:return
	ending=option
	day=a.g.watch.day()
	brake=false
	a.g.sound.play("chime")
	a.rebuild()
	update(a.w,0.)
	a.g.save_game()
	a.note="Жди ответа после смены суток."

func command(a,cmd:String):
	if a.scene==Site.FAMILY:
		_conversation(a,cmd)
		return
	if a.g.stable.is_mounted() or not reaches(a.w,a.scene):return
	if fourth.available(a):
		if cmd=="wander28_memory" and fourth.active:
			fourth.active=false
			_station(a)
			a.note=""
			_read(a)
			return
		if cmd=="wander28_return" and not fourth.active:
			fourth.enter(a)
			return
		if fourth.active:
			fourth.command(a,cmd)
			return
	match a.scene:
		Site.BENCH:
			if evidence&SEAM:return
			var hole:=["wander28_eye0","wander28_eye1","wander28_eye2"].find(cmd)
			if hole<0:return
			if hole!=NEEDLE[stitches]:
				stitches=0
				a.note="Складка затянулась. Начни с одного стежка."
			else:
				stitches+=1
				a.note=""
				if stitches==4:
					evidence|=SEAM
					_read(a)
			a.g.save_game()
		Site.KILN:
			if evidence&MOULD or cmd not in ["wander28_rotate","wander28_reverse"]:return
			die=posmod(die+(1 if cmd=="wander28_rotate" else -1),4)
			if die==3:
				evidence|=MOULD
				a.g.sound.play("rune")
				_read(a)
			a.g.save_game()
		Site.BELL:
			if ending:return
			if cmd=="wander28_brake":
				brake=not brake
				a.note=""
				if not brake:a.g.sound.play("chime")
			if cmd=="wander28_sail":_ring(a,1)
			if cmd=="wander28_cart":_ring(a,2)

# An actor may stand well outside the inspection radius of the ferry prop.
# Talking to her must not unlock an unrelated interaction at that prop.
func by_actor(a,tap:=Vector2.INF)->bool:
	if not ending or not a.w.active or a.w.sail() or a.g.hp<=0:return false
	var p:Vector2=a.w.pos()
	if p.distance_squared_to(a.POINTS[site(a)])>49.:return false
	var group=family._family(a)
	if not group:return false
	for actor in [group.mother(),group.get_node_or_null("Stesha")]:
		if not actor or not actor.is_visible_in_tree():continue
		var point:Vector3=actor.global_position
		if p.distance_squared_to(Vector2(point.x,point.z))>3.24:continue
		if tap==Vector2.INF:return true
		point.y+=1.03
		if a.g.camera.is_position_in_frustum(point) and a.g.camera.unproject_position(point).distance_to(tap)<57.:return true
	return false

func approach(a):
	if a.g.page!="" or not by_actor(a):return
	a.w.stop_walk()
	a._before=a.g.camera.transform
	a.g.panel(a.PAGE)
	_begin_talk(a)

func start_family(a):
	if not meeting(a) or not _near(a):return
	if a.reunion.audience(a):a.cue(-1)
	a.reunion.close()
	_begin_talk(a)

func _begin_talk(a):
	a.hide_rider()
	a.scene=Site.FAMILY
	a.note=""
	beat=0
	_speak(a)

func _near(a)->bool:
	return ending!=0 and a.w.active and not a.w.sail() and (a.w.pos().distance_to(a.POINTS[site(a)])<=a.w.DIST or by_actor(a))

func _dialogue(a)->Array:
	var water:int=a.grotto.choice
	if not reunited(a):
		return [0,"Колокольчик звонил и вчера. Как мне узнать, что сегодня его тронула она?" if not told else "На острове… Значит, то бельё на мачте было детским. Я думала, чайки.","[Домна всматривается в дальний берег.]"]
	if beat==0:
		return [0,"Пока я ждала, что ты позвонишь, за тебя звонила вода." if told else "Я на каждый звон выходила на порог. Сколько раз я тебя так встретила?","[Домна поворачивается к дочери.]"]
	if beat==1:
		var line:String=["Шла на синюю ленту. Дома на воде нет, а наше весло я и в тумане узнаю.",
			"У водопоя сменили лошадей. Последнего малыша довезли спящим.",
			"На поле рвали лён, а дети считали цветы. Насчитали сто, потом начали заново."][water]
		if a.reunion.tied and a.result==1:line="Савел меня узнал. Две ложки стукнули о борт, и я доверила ему детей."
		if a.reunion.tied and a.result==2:line="Ярина вела нас по синему знаку. Мальчишка на моих плечах высматривал следующий."
		return [1,line,"[Стеша отматывает с челнока синюю нить.]"]
	if beat==2:
		var line:="Кто-то должен был остаться на острове. Я обещала ребятам, что не уплыву одна."
		if promised==1:line="Мам, держи конец. Я всё боялась, что ты отпустишь, когда вырасту."
		if promised==2:line="Мам, пойдём со мной. Если опять сорвёт мостки, починим их вдвоём."
		return [1,line,"[Стеша протягивает матери конец нити.]" if promised==1 else "[Стеша раскрывает ладонь.]"]
	if beat==3:
		return [0,"Да я его с твоих семи лет не выпускала. Давай сюда иголку." if promised==1 else "Подай сапоги. Только колокольчик сними. Больше я у двери ждать не буду.","[Домна зажимает конец нити пальцами.]" if promised==1 else "[Домна кивает и поднимает руку к груди.]"]
	if fourth.state==fourth.HOME:
		return [0,"Раньше я считала, сколько всего у нас осталось. Теперь считаю, скольких ещё ждём.","Домна оставила свёрток для следующей лодки."]
	if fourth.state==fourth.PACKED:
		return [1,"На узле я оставила длинный хвостик. У Нины пальцы ещё маленькие, а развязывать она любит сама.","[Стеша приподнимает челнок.] Свёрток ждут на пристани."]
	if fourth.state==fourth.SENT:
		return [1,"Видела, как Нина учила младших считать? Начинает с того, кто ещё на берегу.","На пристани берегут твою работу."]
	return [1,"Ребята натянули парус над верфью. Теперь мы шьём под ним даже в дождь." if ending==1 else "В телеге целая связка штырей. Хватит на все мостки до пристани.",
		"Мастерская открыта. Здесь можно менять припасы раз в день."]

func _speak(a):
	var row:=_dialogue(a)
	family.frame(a,row[0])
	a.g.trail.speech.say(a.g.trail,row[1],SPEAKERS[row[0]])

func _conversation(a,cmd:String):
	if not _near(a):return
	if not reunited(a):
		if not told and cmd=="wander28_news":
			told=true
			a.g.save_game()
			_speak(a)
		return
	if cmd=="wander28_trade" and beat==4 and paid:
		if a.w.danger():a.note="Отойди от погони.";return
		var source:=1 if ending==1 else 3
		var reward:=3 if ending==1 else 0
		if workday==a.g.watch.day():return
		if a.g.gear.stock(source)<1:a.note="Не хватает материала для обмена.";return
		workday=a.g.watch.day()
		a.g.gear.materials[source]-=1
		a.g.gear.materials[reward]+=2
		a.g.save_game()
		a.note="Получено два мотка льна." if ending==1 else "Получено две порции руды."
		return
	if beat==1 and not promised and cmd in ["wander28_stay","wander28_join"]:
		promised=1 if cmd=="wander28_stay" else 2
		a.g.save_game()
	elif cmd!="wander28_kin_next" or beat>=4 or (beat==1 and not promised):return
	beat+=1
	if beat==4 and not paid:
		paid=true
		a.w.gain(15,6,[0,0,0,1] if promised==1 else [0,1])
		a.note="15 опыта, 6 серебра и "+("моток льна от Домны." if promised==1 else "доска для мостков.")
	_speak(a)

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var title:=""
	var body:=""
	var sub:=""
	var strip:="МЕДНЫЙ ЛОГ"
	if a.scene==Site.FAMILY:
		var row:=_dialogue(a)
		title=SPEAKERS[row[0]]
		body=row[1]
		sub=row[2]
		strip="У БУДКИ" if site(a)==1 else "У ВЕСЛА"
		if not reunited(a):
			if not told:h.button("wander28_news","Рассказать об острове",c+Vector2(0,63),450,true,66)
			else:sub="Загляни завтра. Можно дождаться утра у костра."
		elif beat==1 and not promised:
			h.button("wander28_stay","Дай маме конец нити  ·  лён",c+Vector2(0,39),463,true,65)
			h.button("wander28_join","Позови её с собой  ·  доска",c+Vector2(0,120),463,false,65)
		elif beat<4:
			h.button("wander28_kin_next","Дальше",c+Vector2(0,66),450,true,68)
		else:
			if workday!=a.g.watch.day():
				h.button("wander28_trade","Отдать доску за 2 мотка льна" if ending==1 else "Отдать лён за 2 руды",c+Vector2(0,61),456,true,66)
			else:sub="Мастерская откроется завтра."
			if not fourth.state:sub=fourth.invitation(ending)
			elif fourth.state==fourth.PACKED:sub=hint(a)
			elif not a.pier.repair:sub=a.pier.TRAIL
	elif a.scene==Site.BELL:
		title="Кто звонил?"
		body="Цепь уходит от языка колокольчика за ставню. Оттуда доносится скрип." if not brake else "Колесо замерло. Всё это время за Стешу звонил ручей."
		if ending:
			title="Парус над крышей" if ending==1 else "Рыба на ветру"
			body="С острова махнули белым рукавом. Внизу колокольчик снова качнулся."
			sub=hint(a)
		else:
			sub="Как передать весть на остров?" if evidence==3 else "В доме остались стол с парусом и остывшая печь."
			if brake and evidence==3:
				h.button("wander28_sail","Поднять парус  ·  шитьё",c+Vector2(0,32),460,true,65)
				h.button("wander28_cart","Поставить рыбу  ·  литьё",c+Vector2(0,114),460,false,65)
			else:h.button("wander28_brake","Отпустить цепь" if brake else "Придержать цепь",c+Vector2(0,65),450,true,66)
	elif fourth.active and fourth.available(a):
		var page:Array=fourth.draw(a,h,c)
		title=page[0]
		body=page[1]
		sub=page[2]
	elif not clue(a.scene).is_empty():
		if fourth.available(a):h.button("wander28_return","К работе",c+Vector2(0,70),396,true,64)
		title="Стеша"
		body=clue(a.scene)
		sub=hint(a)
	elif a.scene==Site.BENCH:
		title="Подшитый край"
		body="На подоле четыре группы стежков. Выбери ушки с таким же числом точек слева направо."
		sub="Проведи нить по узору, чтобы распустить потайной шов."
		for i in 4:
			var p:=c+Vector2((i-1.5)*93,20)
			if i==stitches:h.draw_rect(Rect2(p-Vector2(42,27),Vector2(84,54)),h.GOLD,false,2.)
			for j in NEEDLE[i]+1:h.gem(p+Vector2((j-NEEDLE[i]*.5)*21,0),7,h.BLUE if i<stitches else h.IVORY)
		for j in 3:
			h.button("wander28_eye"+str(j),str(j+1),c+Vector2((j-1)*153,116),139,false,66)
	else:
		title="След в золе"
		body="Поверни верхнюю половину формы. Когда прорези совпадут, проступят буквы."
		sub="Совмести медную метку с синей выемкой слева."
		var p:=c+Vector2(0,28)
		h.draw_arc(p,46,0.,TAU,48,h.BRASS,5.,true)
		h.draw_circle(p,24,Color("402819"))
		h.gem(p+Vector2(-56,0),11,h.BLUE)
		var pin:=Vector2.UP.rotated(die*PI*.5)
		h.draw_line(p,p+pin*39,h.GOLD,7.,true)
		h.gem(p+pin*39,8,h.GOLD)
		h.button("wander28_reverse","Влево",c+Vector2(-160,46),172,false,64)
		h.button("wander28_rotate","Вправо",c+Vector2(160,46),172,false,64)
	h.words(strip+"     /     "+a.g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	atlas._fit(h,title,c+Vector2(0,-221),492.,43,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),222.)
	atlas._two_lines(h,body,c+Vector2(0,-128),485.,21,h.IVORY)
	atlas._two_lines(h,sub,c+Vector2(0,-62),485.,19,h.BLUE)
	if a.note!="":atlas._fit(h,a.note,c+Vector2(0,193),477.,19,h.GOLD)
	h.button("wander28_back","В путь",c+Vector2(0,255),450,false,65)
