extends RefCounted

const Testimony=preload("res://voices23/testimony.gd")
const DEVICES=["weigh","knock","trial","sluice","oath"]
# Label, action at the wagon, result, next chapter's opening and hint.
const TRAILS=[
	["Вскрыть ящик","craft","Мастер нашёл в ящике копию своего голоса.","ward","Защищай камень, пока мастер разбирает крепление."],
	["Позвать дозор","beacon","Дозор забрал пломбу и арестовал мастера.","rescue","Освободи мастера до суда."],
	["Довериться Мире","walk","Девушка попросила вывести её к брату.","escort","Веди девушку через караул. Не отрывайся от неё."],
	["Проверить её тень","listen","У девушки нет тени. У тебя их теперь две.","trace","Вторая тень ведёт к кузнице. Читай её след."],
	["За подводой","infiltrate","Старый страж у кузницы получил кошель от возчика.","infiltrate","Дозор ищет тебя. После засады пройди за стражем."],
	["Открыть подвал","craft","Ключ с синего шнурка подошёл к двери весовщика.","rescue","Вызволи весовщика после засады. Он опознает стража."],
]
func trail_id(t)->int:
	return (lead-1)*2+t.choice(1) if lead>0 and t.choice(1)>=0 else -1

func answer(t,i:int,option:int)->Array:
	if i==t.frost32.LAST:return t.frost32.answer(t,option)
	if i==t.forge32.LAST:return t.forge32.answer(t,option)
	if t.name27.covers(i):return t.name27.answer(t,i,option)
	if i==1 and lead>0 and new_path(i):return TRAILS[(lead-1)*2+option]
	if i==24 and t.house.owner>0 and option==1:return ["К новому адресу","escort",t.house.address()]
	if i==25 and t.house.owner>0 and option==0:
		if t.ford.bell==2:return ["Провести обоз в обход","escort","Доски прибыли сухой колеёй мимо заставы."]
		return ["Провести обоз по настилу","ward","Доски доставлены к дому через нижний настил."]
	if i==19 and t.ford.route in [1,2] and option==1:
		return ["Снять колокол","escort","Смена вынесла колокол с настила."]
	return t.Story.JOURNEYS[i].answers[option]

const CASES=[
	["Водоспуск","Мел показал трубу. Два коротких удара, затем длинный."],
	["Ночь на весовой","Возница записал в книгу шесть пудов. Проверь груз."],
	["Сборщик меди","Два показания из первых трёх глав позволят обойтись без боя."],
	["Чужая присяга","Только тот, кого отпустили со службы, может подать отбой."],
]
const ENDINGS=[
	["Тысяча шагов оборвалась у рва. На дне остался один шлем.","У ворот никто не спросит твоего имени. Но и помочь некому."],
	["Сотник всё ещё держит меч. Кузнец разжимает ему пальцы.","Знамя опускают у ворот. Выжившие несут раненых в город."],
	["Латы пустеют. От казармы до ворот горят сотни огоньков.","Часовой оставил нам ключ. Теперь он идёт домой."],
]
const RESULTS=["Ров без дна","Последний караул","Отбой"]
var legacy:=-1
var lead:=0
var clues:={}
var trial:=0
var drainage:=0
var oath:=0
var page:=0
var origin:="trail_map"
var mask:=0
var taps:=[]
var pressure:=[6,0,0]
var message:=""

func reset_device():
	mask=0
	taps.clear()
	pressure=[6,0,0]
	message=""

func fresh():
	legacy=-1
	lead=0
	trial=0
	drainage=0
	oath=0
	page=0
	clues.clear()
	reset_device()

func read_save(cfg:ConfigFile):
	# A 0.22 checkpoint addresses its part by ordinal. Finish that one on
	# its original itinerary even if the player visits an expedition first.
	if not cfg.has_section_key("chronicle","legacy23"):
		if cfg.get_value("path","part",0)>0 or cfg.get_value("path","continue",false):
			legacy=clampi(cfg.get_value("path","quest",0),0,36)
	else:
		legacy=clampi(cfg.get_value("chronicle","legacy23",-1),-1,36)
	lead=clampi(cfg.get_value("chronicle","lead23",0),0,3)
	trial=clampi(cfg.get_value("chronicle","trial23",0),0,2)
	drainage=clampi(cfg.get_value("chronicle","drain23",0),0,2)
	oath=clampi(cfg.get_value("chronicle","oath23",0),0,2)
	for i in 12:
		var found:=clampi(cfg.get_value("chronicle","clue23_"+str(i),0),0,2)
		if found:clues[i]=found

func write(cfg:ConfigFile):
	for pair in [["legacy",legacy],["lead",lead],["trial",trial],["drain",drainage],["oath",oath]]:
		cfg.set_value("chronicle",pair[0]+"23",pair[1])
	for i in clues:cfg.set_value("chronicle","clue23_"+str(i),clues[i])

func new_path(index:int)->bool:return index>=0 and index<12 and index!=legacy

func count_clues(end:int)->int:
	var n:=0
	for i in end:
		if clues.get(i,0)>0:n+=1
	return n

func ending(t)->int:
	if t.choice(11)<0 or not new_path(11):return -1
	if t.choice(11)==0:return 0
	return 2 if oath==1 and t.choice(10)==1 else 1

func steps(t)->Array:
	# The length of an accepted chapter is fixed. Outcomes may change the
	# action ahead of us, never the index of a checkpoint behind us.
	if t.index in [12,13,14,15]:return t.imprint.road(t)
	if t.index in [16,17,18,19]:return t.ford.road(t)
	if t.index==t.frost32.LAST:return t.frost32.steps(t)
	if not new_path(t.index):return t.Story.JOURNEYS[t.index].steps
	match t.index:
		0:return ["rescue","meet","fork","trace"]
		1:return ["knock" if t.choice(0)==1 else "weigh","meet","fork"]
		2:
			var branch:=trail_id(t)
			if branch<0:return ["rescue","meet","fork","walk"]
			var task:String=TRAILS[branch][3]
			if lead==3:return ["ambush",task,"meet","fork","escape"]
			if t.evidence(1)==2:return [task,"meet","fork"]
			return [task,"meet","fork","walk" if branch==0 else "beacon" if branch==1 else "craft"]
		3:return ["echo","meet","fork","trial","walk" if trial==1 else "boss"]
		4:return ["echo","trace","meet","fork","walk"] if trial!=1 else ["echo","meet","fork"]
		5:return ["listen","meet","fork"]
		6:return ["echo","sluice","walk" if drainage==1 else "rescue","meet","fork","escape"]
		7:return ["infiltrate","meet","fork","boss"]
		8:return ["echo","meet","fork"]
		9:return ["ward" if t.choice(8)!=1 else "infiltrate","oath","meet","fork"]
		10:return ["trace" if t.evidence(9)==2 else "infiltrate","meet","fork","ambush" if t.choice(10)!=1 else "escape"]
		11:
			var last:String=["ward","boss","walk"][maxi(0,ending(t))]
			return ["echo","meet","fork",last]
	return t.Story.JOURNEYS[t.index].steps

func hint(t)->String:
	if t.index in [12,13,14,15]:return t.imprint.direction(t)
	var ford_hint:String=t.ford.hint(t)
	if not ford_hint.is_empty():return ford_hint
	if not new_path(t.index):return ""
	if t.kind in DEVICES:return t.LABEL[t.kind]+"   ·   Подойди к метке"
	if t.step==0:
		if t.index==2 and lead==3:return "Дозор услышал ошибку. Придётся отбиваться от двух отрядов."
		if t.index==2 and trail_id(t)>=0:return TRAILS[trail_id(t)][4]
		if t.index==4 and trial==1:return "Сборщик дал короткий путь к детям."
		if t.index==10 and t.evidence(9)==2:return "Иди по следам из караульной книги. Дозор остался позади."
	if t.index==2 and lead==3 and t.step==1 and trail_id(t)>=0:return TRAILS[trail_id(t)][4]
	if t.index==3 and t.step==4 and trial==1:return "Сборщик отдал ключ. Проведи свидетеля к выходу."
	if t.index==6 and t.step==2:return "Вода ушла. Выведи смену." if drainage==1 else "Затвор сорвало. Спаси отрезанную смену."
	if t.index==11 and t.step==3:return ["Защити знамя у рва","Сотник не услышал отбой. Останови его.","Проводи последнего часового домой."][ending(t)]
	return ""

func wrap_up(t,old:Array)->Array:
	match t.index:
		0:return [old[0],CASES[1 if t.choice(0)==0 else 0][1]]
		1:
			var branch:=trail_id(t)
			if branch>=0:
				var next:Array=["Мастерская","Под стражей","Переправа","След Тени","Слежка за стражем","Засада"]
				return ["Дальше   ·   "+next[branch],TRAILS[branch][4]]
		3:
			if t.court.active(t):return ["При свидетелях Сборщик открыл нижний спуск." if trial==1 else "Сорванная заслонка легла на обе скобы.",t.court.next_story(t)[2]]
			if trial==1:return ["При свидетелях Сборщик сам открывает нижний спуск.","Он вынимает из-за пазухи детский башмачок и начинает говорить."]
		6:
			if drainage==1:return ["Стоя по щиколотку в воде, смена перекликается.","Все ответили. Из закрытой бочки тоже донёсся стук."]
		9:
			if oath==1:return ["Часовой читает новую строку и впервые снимает шлем.","«Попроси барабанщика сменить дробь. Они услышат отбой»."]
		11:
			if ending(t)>=0:return ENDINGS[ending(t)]
	return old

func back(t):t.g.panel(origin)

func command(t,cmd:String)->bool:
	if cmd=="notes23":
		if t.g.page in ["trail_map","trail_final","pause"] and t.g.has_save:
			origin=t.g.page
			page=clampi(t.progress(0)/4,0,2)
			t.g.panel("trail_notes23")
		return true
	if cmd in ["note_prev23","note_next23"]:
		if t.g.page=="trail_notes23":page=clampi(page+(-1 if cmd=="note_prev23" else 1),0,2)
		return true
	if not cmd.begins_with("device23_"):return false
	if t.g.page!="trail_device" or not t.can_touch() or t.kind not in DEVICES:return true
	var key:=cmd.trim_prefix("device23_")
	match t.kind:
		"weigh":
			if key in ["1","2","4"]:
				mask=mask^key.to_int()
				t.theatre23.update_weight(6+mask)
			elif key=="check":
				if mask==3:
					lead=1
					_done(t)
				else:message="Чаши качаются. Проверь противовес."
		"knock":
			if key in ["long","short"] and taps.size()<3:
				taps.append(key)
				t.theatre23.knock(key=="long")
				t.g.sound.play("signal" if key=="long" else "hit")
				if taps.size()==3:message="Передать сигнал на другой конец трубы?"
			elif key=="reset":reset_device()
			elif key=="send" and taps.size()==3:
				lead=2 if taps==["short","short","long"] else 3
				_done(t)
		"trial":
			if key=="fight" or (key=="testify" and count_clues(3)>=2):
				trial=1 if key=="testify" else 2
				_done(t)
		"sluice":
			if key=="reset":reset_device()
			elif key=="break":
				drainage=2
				_done(t)
			elif key=="clear" and pressure[0]==3:
				drainage=1
				_done(t)
			elif key in ["01","02","12","21","10","20"]:
				var a:=key.left(1).to_int()
				var b:=key.right(1).to_int()
				var flow:=mini(pressure[a],[6,4,1][b]-pressure[b])
				pressure[a]-=flow
				pressure[b]+=flow
				message="Можно открыть затвор." if pressure[0]==3 else "Этот канал пуст или приёмник полон." if flow==0 else ""
		"oath":
			if key in ["release","keep"]:
				oath=1 if key=="release" else 2
				_done(t)
	return true

func _done(t):
	t.g.panel("")
	t.finish()
	t.advance()

func _text(t,h,s:String,at:Vector2,size:=24,color:=Color("f6e8cd"),width:=850.):
	t.g.wild.atlas._fit(h,s,at,width,size,color)

func draw(t,h):
	var c:Vector2=h.size*.5
	var notes:bool=t.g.page=="trail_notes23"
	var live:bool=not notes and t.kind in ["weigh","knock"]
	var w:=minf(h.size.x-64.,944.)
	var high:=578. if notes else 400. if live else 530.
	if live:c.y=h.size.y-high*.5-21.
	else:h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("04081199"))
	var panel:=Rect2(c-Vector2(w,high)*.5,Vector2(w,high))
	h.draw_colored_polygon(h.bevel(panel,18),Color("0b1722f7"))
	h.rim(panel,18,h.GOLD,h.BRASS)
	if notes:
		_notes(t,h,c)
		return
	var title:String={"weigh":"Ночь на весовой","knock":"Водоспуск","trial":"Суд у нижнего спуска","sluice":"Шахта на выдохе","oath":"Присяга без срока"}[t.kind]
	h.words(title,c+Vector2(0,-high*.5+47),36,h.HIGHLIGHT,h.TITLE)
	var line:=c+Vector2(0,-high*.5+95)
	var teal:=Color("9be6d6")
	match t.kind:
		"weigh":
			_text(t,h,"В накладной 6 пудов. Уравновесь подводу и сравни вес.",line)
			_text(t,h,("Чаши вровень" if mask==3 else "Груз тяжелее" if mask<3 else "Гири перевесили")+"    ·    Гири  %d пуд."%(6+mask),line+Vector2(0,45),23,teal)
			for i in 3:
				var weight:=1<<i
				var selected:bool=(mask&weight)!=0
				h.button("device23_"+str(weight),("Снять  " if selected else "Положить  ")+str(weight),c+Vector2((i-1)*237,18),222,selected,62)
			h.button("device23_check","Сверить накладную",c+Vector2(153,137),346,mask==3,64)
		"knock":
			_text(t,h,"Мел стучит дважды коротко, затем протяжно. Ошибка выдаст нас.",line)
			for i in 3:
				var p:=line+Vector2((i-1)*86,47)
				h.draw_line(p-Vector2(34,0),p+Vector2(34,0),Color("394453"),3.)
				if i<taps.size():
					var span:=Vector2(27 if taps[i]=="long" else 7,0)
					h.draw_line(p-span,p+span,teal,8.,true)
			h.button("device23_short","Короткий",c+Vector2(-233,18),218,false,62)
			h.button("device23_long","Длинный",c+Vector2(0,18),218,false,62)
			h.button("device23_reset","Заново",c+Vector2(233,18),218,false,62)
			if taps.size()==3:h.button("device23_send","Передать сигнал",c+Vector2(153,137),346,true,64)
		"trial":
			var n:=count_clues(3)
			_text(t,h,"«Назови двух свидетелей, и я сам открою спуск».",line)
			for i in 3:
				var fact:Dictionary=Testimony.SCENES[i]
				_text(t,h,fact.speaker+"   ·   "+((fact.get("trace",fact.fact) if t.evidence(i)==2 else fact.fact) if t.evidence(i)>0 else "нет показаний"),line+Vector2(0,56+39*i),22,teal if t.evidence(i)>0 else Color("ada79c"))
			h.button("device23_fight","Потребовать ключ силой",c+Vector2(0,62),393,n<2,60)
			if n>=2:h.button("device23_testify","Предъявить улики",c+Vector2(0,133),393,true,60)
			else:_text(t,h,"Улик недостаточно. Проход охраняет Сборщик.",c+Vector2(0,133),21)
		"sluice":
			_text(t,h,"Оставь в шахте 3 меры воды. Перелив идёт до края или до дна.",line)
			for i in 3:
				var at:=c+Vector2((i-1)*252,-103)
				var cap:int=[6,4,1][i]
				_text(t,h,["Шахта","Бак","Чан"][i]+"   %d / %d"%[pressure[i],cap],at,22,teal)
				var well:=Rect2(at+Vector2(-103,13),Vector2(206,12))
				h.draw_rect(well,Color("2c4052"))
				h.draw_rect(Rect2(well.position,Vector2(206.*float(pressure[i])/cap,12)),Color("5ac6dc"))
				h.draw_rect(well.grow(1.),h.BRASS,false,1.)
				for j in 2:
					var other:=(i+j+1)%3
					h.button("device23_"+str(i)+str(other),["В шахту","В бак","В чан"][other],at+Vector2(0,67+67*j),226,false,57)
			h.button("device23_reset","Заново",c+Vector2(-174,126),190,false,58)
			h.button("device23_break","Сорвать затвор и драться",c+Vector2(126,126),382,false,58)
			if pressure[0]==3:h.button("device23_clear","Отвести воду",c+Vector2(149,208),276,true,60)
		"oath":
			_text(t,h,"«Я присягаю до последнего удара…»",line)
			_text(t,h,"Приказ стёрся. На полях ты различаешь два окончания.",line+Vector2(0,46),22,teal)
			h.button("device23_release","…моего сердца",c+Vector2(0,-17),445,true,63)
			_text(t,h,"Часовой сможет покинуть строй и подсказать сигнал отбоя.",c+Vector2(0,36),20)
			h.button("device23_keep","…городского колокола",c+Vector2(0,107),445,false,63)
			_text(t,h,"Часовой останется на посту. Без него полк не услышит отбой.",c+Vector2(0,161),20)
	if message!="":_text(t,h,message,c+Vector2(0,77 if live else 76),20,h.GOLD)
	h.button("trail_back","Отойти",c+Vector2(-172 if live or t.kind=="sluice" else 0,high*.5-60),253,false,60)

func _notes(t,h,c:Vector2):
	h.words("Дело о пропавшей смене",c+Vector2(0,-232),38,h.HIGHLIGHT,h.TITLE)
	_text(t,h,t.Story.REGIONS[page]+"    ·    "+str(page+1)+" / 3",c+Vector2(0,-182),22,h.GOLD)
	for i in 4:
		var id:=page*4+i
		var pos:=c+Vector2(0,-122+i*68)
		var fact:Dictionary=Testimony.SCENES[id]
		var found:bool=t.evidence(id)>0
		var text:String="Свидетель ещё не найден" if t.choice(id)<0 else "Показаний нет"
		if found:text=(fact.get("trace",fact.fact) if t.evidence(id)==2 else fact.fact)+("  ·  хитрость" if t.evidence(id)==2 else "  ·  допрос")
		_text(t,h,"%02d   ·   "%(id+1)+t.Story.JOURNEYS[id].name+"     /     "+text,pos,22,Color("9be6d6") if found else Color("c1b9ae"))
		h.draw_line(pos+Vector2(-380,31),pos+Vector2(380,31),Color("3c4348"),1.)
	var info:String=CASES[2][1] if page==0 else "Сорванный затвор отрежет смену. Отведи воду через бак и чан." if page==1 else CASES[3][1]
	if t.progress(0)>=12 and ending(t)>=0:info="Исход у казарм   ·   "+RESULTS[ending(t)]
	_text(t,h,info,c+Vector2(0,155),21,h.GOLD)
	if page>0:h.button("note_prev23","Раньше",c+Vector2(-315,225),188,false,60)
	h.button("trail_back","Назад",c+Vector2(-108,225),201,true,62)
	h.button("letters23","Письма",c+Vector2(107,225),201,true,62)
	if page<2:h.button("note_next23","Дальше",c+Vector2(315,225),188,false,60)
	elif t.progress(0)>=12:h.button("ink24_file","Оттиск",c+Vector2(315,225),188,false,60)
	if page==2 and t.progress(0)>=20:h.button("ford25_archive","Право на отбой",c+Vector2(-153,293),248,false,54)
	if page==2 and t.progress(0)>=28:h.button("house26_archive","Дом без адреса",c+Vector2(153,293),248,false,54)
