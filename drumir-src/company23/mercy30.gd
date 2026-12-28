extends RefCounted
## The supply belongs to this encounter. The hero's bag and older favours are separate.
const PRIEST=3
const SMITH=2
const DESTINATION=[0,2,0]
const DESTINATION_TEXT=["у весла с синей лентой","у бронзового колокола","у весла с синей лентой"]
const ROUTES=["Отнести лекарство сыну","Вывести пленного по канаве","Попросить Жрицу разделить настой"]
const NEXT=[
	["Лодочник держит причальный канат. Он знает, в каком доме ждёт сын Кузнеца.","Передай флакон и забери записку для старой пошлины."],
	["Пленный в канаве под колоколом. Цепь зацепилась за корень. В стороне скрипят вёсла.","Помоги снять цепь. По тропе за колоколом он уйдёт к возчикам."],
	["После половины настоя пленный смог встать. Лодочник протягивает руку за второй половиной.","Жрица отмерила ровно столько, чтобы обоим хватило до утра."]]
const ENDINGS=[
	["К утру сын Кузнеца смог пить сам.","Пленный пережил ночь, но дозор увёл его со старой пошлины."],
	["Пленный ушёл с возчиками и пообещал рассказать, кто приковал его к столбу.","К утру за сыном пришёл лекарь. Он просит Кузнеца остаться с ним ещё на день."],
	["Сын сбил жар, а бывший пленный помог лекарю донести сумку.","На мокром настиле у будки теперь две новые пары следов."]]

var route:=-1
var chapter:=0
var beat:=-1
var speaker:=-1

func fresh():
	route=-1
	chapter=0
	beat=-1
	speaker=-1

func write(cfg:ConfigFile):
	if chapter==0:return
	cfg.set_value("chronicle","mercy30_route",route)
	cfg.set_value("chronicle","mercy30_chapter",chapter)

func read_save(cfg:ConfigFile,known:bool):
	fresh()
	if not known:return
	var way=cfg.get_value("chronicle","mercy30_route",-1)
	var step=cfg.get_value("chronicle","mercy30_chapter",0)
	if way is int and way in [0,1,2] and step is int and step in [1,2,3]:
		route=way
		chapter=step

func trust(i:int)->int:
	if chapter!=3:return 0
	return int((i==PRIEST and route==2) or (i==SMITH and route in [0,2]))

func can_open(a)->bool:
	var t=a.g.trail
	return a.clues&2!=0 and t.company.unlocked(t,PRIEST)

func _place()->int:
	return DESTINATION[route] if chapter==1 else 1

func _near(a)->bool:
	return a.w.pos().distance_to(a.POINTS[_place()])<=5.

func _lines(a)->Array:
	if chapter==3 and _near(a):return ENDINGS[route]
	if not _near(a):
		return ["Вернись к старой пошлине." if _place()==1 else "След ведёт "+DESTINATION_TEXT[route]+".",
			"Разбей лагерь "+("у будки старой пошлины." if _place()==1 else DESTINATION_TEXT[route]+".")]
	if chapter==1:
		return NEXT[route]
	if chapter==2:
		return ENDINGS[route]
	match beat:
		0:
			return ["У будки дозор приковал перевозчика. У него жар и дрожат пальцы.",
				"В кармане сторожа один флакон. На пробке два клейма — его ждёт сын Кузнеца."]
		1:
			return ["У весла ждёт лодочник. Из канавы к колоколу ведут следы беглых.",
				"До рассвета есть время только на один путь." if speaker!=PRIEST else "Настаивал сам лекарь. Я знаю меру. Хватит двоим, если не пролить ни капли."]
	return ["К рассвету дозор вернётся. Решай сейчас.","Когда уходят по канаве, их не видно с дороги."]

func _speak(a):
	var t=a.g.trail
	t.speech.stop()
	if speaker<0:return
	t.company.embers.cue(a,speaker)
	t.speech.say(t,_lines(a)[0],t.company.name_of(speaker))

func close(a):
	if beat<0:return
	a.g.trail.company.embers.release(a)
	beat=-1
	speaker=-1

func command(a,key:String)->bool:
	var c=a.g.trail.company
	if beat<0:
		if key!="wander28_mercy" or not can_open(a):return false
		beat=0
		a.note=""
		if _near(a):
			# The third route remembers the priest's contribution even if she leaves later.
			if c.has(PRIEST):speaker=PRIEST
			elif c.has(SMITH):speaker=SMITH
			if speaker>=0:c.embers.stage(a,[speaker])
		_speak(a)
	elif key=="wander28_back":close(a)
	elif _near(a):
		if chapter==0:
			if beat<2 and key=="wander28_mercy_line"+str(beat):
				beat+=1
				_speak(a)
			elif beat==2:
				for i in ROUTES.size():
					if key!="wander28_mercy_route"+str(i):continue
					if i==2 and not c.has(PRIEST):break
					route=i
					chapter=1
					close(a)
					a.note="Разбей лагерь "+DESTINATION_TEXT[route]+"."
					a.g.save_game()
					break
		elif chapter in [1,2] and key=="wander28_mercy_next"+str(chapter):
			chapter+=1
			close(a)
			a.note="Ответ ждёт у старой пошлины." if chapter==2 else "До рассвета  ·  Запись завершена."
			a.g.save_game()
	a.g.hud.queue_redraw()
	return true

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var row:=_lines(a)
	h.words("БРАТСТВО    /    "+a.g.watch.clock(),c+Vector2(0,-274),18,h.GOLD)
	atlas._fit(h,"До рассвета",c+Vector2(0,-217),484.,42,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),216.)
	if speaker>=0:
		h.words(a.g.trail.company.name_of(speaker),c+Vector2(0,-147),19,h.GOLD)
	atlas._two_lines(h,row[0],c+Vector2(0,-101),485.,22,h.IVORY)
	atlas._two_lines(h,row[1],c+Vector2(0,-39),485.,19,h.BLUE)
	if _near(a):
		if chapter==0:
			if beat<2:
				h.button("wander28_mercy_line"+str(beat),"Дальше",c+Vector2(0,95),450,true,65)
			else:
				for i in ROUTES.size():
					if i==2 and not a.g.trail.company.has(PRIEST):break
					h.button("wander28_mercy_route"+str(i),ROUTES[i],c+Vector2(0,26+i*70),464,i==2,62)
		elif chapter in [1,2]:
			var label:String=["Передать флакон","Снять цепь","Передать половину"][route] if chapter==1 else "Запомнить ответ"
			h.button("wander28_mercy_next"+str(chapter),label,c+Vector2(0,95),450,true,65)
	h.button("wander28_back","К костру",c+Vector2(0,255),450,false,65)
