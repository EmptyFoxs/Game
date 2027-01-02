extends "res://wild/tales/panel.gd"

const BOOK=preload("res://saga/volumes.gd")
const ICON=[3,0,4,5,1,2,8,6,7]
const SUBTITLES={"lights":"Световой замок","bridge":"Переправа","runes":"Порядок знаков","mind":"Найди ответ","vow":"Твоё решение","read":"Последний шаг"}
const DIM=Color("c0b9a6")
const PAPER=Color("141717")
const JADE=Color("76c8b3")
const GOLDEN=Color("ebcc8e")

# 40..290 is the Books button. Links starts at 784.5. A centred
# heading on the original 1280 canvas ran beneath Links on small screens.
const HEADING_X=537
const HEADING_WIDTH=460

func _accent(b:int)->Color:
	return Color(BOOK.COLORS[b])

func _plate(h,box:Rect2,accent:Color):
	h.draw_leather(box,.07)
	h.grad(box,Color(accent,.08),Color(BACK,.32),true)
	h.rim(box,9,Color(accent,.76),Color(h.BRASS,.82))
	h.rim(box.grow(-6),5,Color(accent,.25),Color(accent,.2))

func _cover(h,saga,b:int,p:Vector2):
	var c:=_accent(b)
	var done:int=saga.completed(b)
	var current:int=saga.book(saga.current())
	var center:=p.x+342
	_plate(h,Rect2(p,Vector2(684,468)),c)
	h.draw_rect(Rect2(p+Vector2(22,8),Vector2(8,452)),Color(c,.4))
	for y in [34,41,427,434]:
		h.draw_rect(Rect2(p+Vector2(13,y),Vector2(27,2)),c)
	h.medallion(p+Vector2(342,84),48,ICON[b],c)
	h.words("К Н И Г А    "+BOOK.ROMAN[b],p+Vector2(342,162),21,c)
	_fit(h,BOOK.TITLES[b],center,p.y+211,570,h.IVORY,h.TITLE,53)
	_bar(h,p+Vector2(78,255),528)
	for n in BOOK.STEPS:
		var edge:=c if n<done else Color(c,.2)
		var at:=p+Vector2(110+n*16,294)
		if n==done and current==b:h.gem(at,7,h.HIGHLIGHT)
		else:h.draw_circle(at,4.,edge,true,-1,true)
	var line:="Книга завершена" if done==BOOK.STEPS else "Глава %d из %d"%[done+1,BOOK.STEPS]
	if saga.receipt and current==b:line="Итог главы"
	h.words(line,p+Vector2(342,337),22,c)
	if b>0:h.button("saga_book"+str(b-1),"‹  Предыдущая",p+Vector2(189,412),261,false,65)
	if b<current:h.button("saga_book"+str(b+1),"Следующая  ›",p+Vector2(495,412),261,false,65)
	if current==0:
		_fit(h,"Новые книги откроются по ходу истории",center,p.y+412,560,DIM,h.BODY,21)

func _shelf(h,saga,p:Vector2):
	var b:int=saga.selected
	var c:=_accent(b)
	var id:int=saga.book(saga.current())
	var current:=id==b
	var done:int=saga.completed(b)
	_fit(h,"К Н И Ж Н А Я   К А М П А Н И Я",p.x+HEADING_X,p.y+28,HEADING_WIDTH,h.GOLD,h.BODY,16)
	_fit(h,"Играть, чтобы жить",p.x+HEADING_X,p.y+73,HEADING_WIDTH,h.IVORY,h.TITLE,46)
	if not current:h.button("saga_shelf","К текущей книге",p+Vector2(165,60),250)
	elif saga.active:h.button("saga_pause","Отложить",p+Vector2(165,60),250)
	_cover(h,saga,b,p+Vector2(38,122))
	var aside:=p+Vector2(745,122)
	_plate(h,Rect2(aside,Vector2(497,468)),c)
	h.medallion(aside+Vector2(65,64),35,ICON[b],c)
	h.words("Книга "+BOOK.ROMAN[b],aside+Vector2(121,42),18,c,h.BODY,0.)
	_fit(h,BOOK.TAGS[b],aside.x+121,aside.y+75,348,h.IVORY,h.TITLE,32,0.)
	_bar(h,aside+Vector2(30,120),437)
	_paragraph(h,BOOK.INTRO[b],aside+Vector2(30,144),437,188)
	var line:String="Завершено глав   %d  /  %d"%[done,BOOK.STEPS]
	if current and not saga.imported.is_empty():line="Сохранённые главы пропускаются · ещё %d"%saga.imported.size()
	_fit(h,line,aside.x+249,aside.y+353,438,c,h.BODY,20)
	var at:=aside+Vector2(249,413)
	if current:
		var action:="Продолжить"
		if saga.receipt:action="Итог главы"
		elif saga.finished():action="Эпилог"
		elif done==0 and not saga.active:action="Начать книгу"
		h.button("saga_play",action,at,402,true,66)
	else:h.button("saga_history","Открыть записи",at,402,true,66)
	_footer(h,saga,p)
	if current and done>0:h.button("saga_history","Записи книги",p+Vector2(1045,654),322)
	else:h.words("Пройдено  %d  /  %d"%[saga.answers.size(),saga.TOTAL],p+Vector2(1045,654),22,h.GOLD)

func _footer(h,saga,p:Vector2):
	_bar(h,p+Vector2(54,606),1172)
	h.words(saga.ally(),p+Vector2(52,654),27,h.IVORY,h.TITLE,0.)
	h.gem(p+Vector2(369,654),6,h.GOLD)
	h.words(saga.score(),p+Vector2(400,654),21,GOLDEN,h.BODY,0.)

func _left(h,saga,i:int,p:Vector2):
	var ch:Array=BOOK.CHAPTERS[i]
	var c:=_accent(saga.book(i))
	_plate(h,Rect2(p,Vector2(526,468)),c)
	h.medallion(p+Vector2(59,60),32,ICON[saga.book(i)],c)
	h.button("saga_cast","Облик",p+Vector2(443,59),132,false,63)
	_fit(h,ch[1],p.x+108,p.y+47,256,h.IVORY,h.TITLE,31,0.)
	_fit(h,saga.g.wild.hub_name(ch[3][1]),p.x+108,p.y+79,256,c,h.BODY,19,0.)
	_bar(h,p+Vector2(30,116),466)
	if saga.view=="chapter" and saga.tracing:
		var entry:Array=saga.lead(i)
		_fit(h,entry[1],p.x+30,p.y+153,465,c,h.TITLE,31,0.)
		_paragraph(h,entry[2],p+Vector2(30,188),465,163)
		_bar(h,p+Vector2(30,363),466)
		_paragraph(h,"Отдельная цель. Можно вернуться к главе, сохранив оба задания.",p+Vector2(30,383),465,66)
		return
	var recorded:bool=saga.view=="diary" or saga.receipt
	var label:String="Письма домой   ·   "+saga.g.build.hero_name
	var echo:String=saga.NOTES[i]
	if i==162 and saga.witness.history.get(649)==[10,"dungeon",0]:echo="Пашка узнал голос Макарии. Слышу в раструбе, как он дышит."
	if not recorded:
		var memory:String=saga.echo(i)
		if saga.oath:
			label="Ты выбрал   ·   "+saga.memory_of(i)
			echo="Новый путь   ·   "+saga.path(i)[1]
		elif memory!="":
			label="Ранее в пути"
			echo=memory
		elif BOOK.VOICE.has(i):
			label=ch[1]
			echo="— "+BOOK.VOICE[i]
		elif saga.promise(i)>=0:
			label="Открыт путь   ·   "+saga.path(i)[1]
			echo="Ранее ты выбрал «"+saga.memory_of(i)+"»."
		elif not saga.ready() and saga.decision<0:
			var lead:Array=saga.lead(i)
			label="По следу   ·   "+lead[1]
			echo=lead[2].get_slice(".",0)+"."
		if saga.trace_count>=saga.trace_needed() and saga.decision<0:
			label="По следу   ·   "+saga.lead(i)[1]
			echo="Улика найдена. Реши, кому помочь, пока глава открыта."
		if saga.scout==3:
			label="Донесение"
			echo="Разведка завершена. Отряд прошёл без боя."
	_bar(h,p+Vector2(30,330),466)
	var text:String=ch[2].replace("{имя}",saga.g.build.hero_name)
	if i==saga.witness.Heart89.ID and saga.view=="chapter" and not saga.oath and not saga.receipt:
		text="Седой поднял белый платок. У Сердца Храма проверь штифт и железную тягу. Осколок из Потерянного города нужно закрепить, прежде чем послы сядут за общий стол."
	if (not recorded and saga.oath) or saga.used_paths.has(i):text=saga.path(i)[2]
	_paragraph(h,text,p+Vector2(30,143),465,182)
	_fit(h,label,p.x+30,p.y+353,465,c,h.BODY,19,0.)
	_paragraph(h,echo,p+Vector2(30,378),465,70)

func _objective(h,saga,p:Vector2):
	var count:="   %d / %d"%[saga.count,saga.needed()] if saga.goal()[0] in ["kill","gather"] else ""
	if saga.tracing:
		h.words("По следу   ·   дополнительная цель",p+Vector2(329,52),23,h.GOLD)
	elif saga.promise(saga.current())>=0:
		var can_scout:bool=BOOK.SCOUT.has(saga.current())
		h.button("saga_fight","Сражение" if can_scout else "Прямой путь",p+Vector2(123 if can_scout else 172,51),188 if can_scout else 278,not saga.oath and saga.scout==0)
		if can_scout:h.button("saga_scout","Разведка",p+Vector2(320,51),188,saga.scout==1)
		h.button("saga_oath",saga.path(saga.current())[1],p+Vector2(527 if can_scout else 486,51),206 if can_scout else 286,saga.oath)
	elif BOOK.SCOUT.has(saga.current()):
		h.button("saga_fight","Сражение",p+Vector2(190,51),245,saga.scout==0)
		h.button("saga_scout","Разведка",p+Vector2(468,51),245,saga.scout==1)
	else:h.words("Задание",p+Vector2(329,52),23,h.GOLD)
	_fit(h,saga.destination()+count,p.x+329,p.y+115,592,h.IVORY,h.TITLE,43)
	_fit(h,saga.where(),p.x+329,p.y+168,592,JADE,h.BODY,23)
	_bar(h,p+Vector2(55,207),548)
	_paragraph(h,saga.instructions(),p+Vector2(55,219),548,95)
	_fit(h,saga.next_step(),p.x+329,p.y+329,590,GOLDEN,h.BODY,20)
	if saga.assisted():
		h.words(saga.assistance(),p+Vector2(329,355),19,JADE)
	if saga.current()!=36 and saga.field.PLACES.has(saga.current()) and not saga.tracing and (not saga.oath or saga.current() in [5,14,61,65]) and saga.scout==0:
		h.button("saga_go",saga.route_label(),p+Vector2(165,414),277,false,69)
		h.button("saga_field_begin",saga.field.OFFER[saga.current()],p+Vector2(482,414),310,true,69)
	else:h.button("saga_go",saga.route_label(),p+Vector2(329,414),476,true,69)

func _trace(h,saga,i:int,p:Vector2):
	if i==0 and saga.token.visited and (not saga.token.compared or not saga.token.here(saga)):
		saga.token.draw(h,saga,p)
		return
	var entry:Array=saga.lead(i)
	if i==saga.witness.Courier98.ID and saga.witness.Courier98.result(saga)>=0:
		var done:int=saga.witness.Courier98.result(saga)
		h.words("Крылатый почтальон",p+Vector2(329,54),32,h.HIGHLIGHT,h.TITLE)
		_paragraph(h,saga.witness.Courier98.REPORT[done],p+Vector2(44,116),570,140)
		_fit(h,"Дозор   ·   помощь в бою" if done else "Забота   ·   помощь при сборе",p.x+329,p.y+277,570,GOLDEN,h.BODY,21)
		h.button("saga_watch" if done else "saga_care","Подтвердить помощь Оркусу",p+Vector2(329,365),550,false,77)
		return
	var recorded:bool=i in [168,177,182] and saga.witness.history.has(i*4+1)
	h.words(("Слив открыт" if i==168 else ("Судьба припасов" if i==177 else "Двойная строка")) if recorded else "Кому помочь?",p+Vector2(329,42),36,h.HIGHLIGHT,h.TITLE)
	var effects:="Решение влияет на финал"
	if i+1<saga.TOTAL:effects+="   ·   помощь на %d гл."%mini(saga.TOTAL-1-i,saga.SUPPORT_SPAN)
	_fit(h,effects,p.x+329,p.y+86,600,DIM,h.BODY,21)
	var awarded:bool=not saga.rewarded(i)
	for n in 2:
		if recorded and n!=saga.witness.history[i*4+1][2]:continue
		var y:=208 if recorded else 141+158*n
		var label:="Забота   ·   помощь при сборе" if n==0 else "Дозор   ·   помощь в бою"
		if i+1==saga.TOTAL:label="Забота" if n==0 else "Дозор"
		if awarded:label+=("   +1 древесина" if n==0 else "   +1 руда")
		_fit(h,label,p.x+329,p.y+y,600,JADE if n==0 else GOLDEN,h.BODY,21)
		var action:String=entry[3+n]
		if i==186 and saga.witness.history.has(745):action=["Помочь семье у очага","Снарядить дозор на поиски"][n]
		if i==187 and saga.witness.history.has(749):action=["Отнести ткань родным","Показать ткань дозору"][n]
		if i==188 and saga.witness.history.has(753):action=["Оставить корм для молодняка","Пополнить запас для разъездов"][n]
		if i==183 and saga.witness.history.has(733):action=["Отдать находку лекарям","Передать находку дозору"][n]
		if i in [204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222] and saga.witness.history.has(4*i+1):action=["Передать запись семьям","Отдать запись дозору"][n]
		if i==240 and saga.witness.history.has(961):action=["Взять корм у зверолова","Показать замок дозору"][n]
		if i==241 and saga.witness.history.has(965):action=["Поделиться мёдом с Лаитом","Позвать следопытов"][n]
		if i==242 and saga.witness.history.has(969):action=["Укрыть Элкила","Выследить людей Шада"][n]
		if i==243 and saga.witness.history.has(973):action=["Проводить раненых","Предупредить дозор"][n]
		if i==244 and saga.witness.history.has(977):action=["Отнести запись родным","Передать список Стражам"][n]
		if i==246 and saga.witness.history.has(985):action=["Позвать семью Гамми","Указать путь дозору"][n]
		if i==247 and saga.witness.history.has(989):action=["Помочь ученикам Ава","Передать выкройку дозору"][n]
		if i==249 and saga.witness.history.has(997):action=["Отдать семена Лане","Показать ростки дозору"][n]
		if i==251 and saga.witness.history.has(1005):action=["Передать находку семьям","Показать находку дозору"][n]
		if i==253 and saga.witness.history.has(1013):action=["Выиграть секунду для дозора","Засечь миг первой трещины"][n]
		if i==260 and saga.witness.history.has(1041):action=["Вернуть обращение","Прочесть обратный путь"][n]
		if i==261 and saga.witness.history.has(1045):action=["Прервать повтор","Запомнить знак"][n]
		if i==263 and saga.witness.history.has(1053):action=["Просеять золу","Собрать чашу"][n]
		if i==264 and saga.witness.history.has(1057):action=["Ответить посыльному","Предупредить караул"][n]
		if i==266 and saga.witness.history.has(1065):action=["Сопроводить раненых","Оставить дозор у люка"][n]
		if i==267 and saga.witness.history.has(1069):action=["Позвать Миру","Дать знак Оркусу"][n]
		if i==268 and saga.witness.history.has(1073):action=["Сказать Лаиту","Сказать его брату"][n]
		if i==269 and saga.witness.history.has(1077):action=["Написать родным","Позвать путников"][n]
		if i==265 and saga.witness.history.has(1061):action=["Снять растяжку","Вывести стрелка"][n]
		if i==262 and saga.witness.history.has(1049):action=["Согреть ладонь","Сличить узоры"][n]
		if i==259 and saga.witness.history.has(1037):action=["Снять слепок","Достать обломок"][n]
		if i==256 and saga.witness.history.has(1025):action=["Предупредить посёлок","Передать границу"][n]
		if i==257 and saga.witness.history.has(1029):action=["Подать знак","Сверить показания"][n]
		if i==258 and saga.witness.history.has(1033):action=["Угостить Бранку","Сверить с медяком"][n]
		if i==255 and saga.witness.history.has(1021):action=["Предупредить рабочих","Передать чертёж"][n]
		if i==254 and saga.witness.history.has(1017):action=["Позвать смену","Опознать чужака"][n]
		if i==252 and saga.witness.history.has(1009):action=["Предупредить жителей","Предупредить стражу"][n]
		if i==250 and saga.witness.history.has(1001):action=["Напоить фею","Указать трещину мастерам"][n]
		if i==248 and saga.witness.history.has(993):action=["Увести зверей к воде","Выставить дозор"][n]
		if i==245 and saga.witness.history.has(981):action=["Послать весть семье","Послать разведчиков"][n]
		if i==238 and saga.witness.history.has(953):action=["Позвать носильщиков","Отправить подкрепление"][n]
		if i==239 and saga.witness.history.has(957):action=["Передать знак семьям","Предупредить заставу"][n]
		if i==235 and saga.witness.history.has(941):action=["Поделиться с торговцами","Показать долг дозору"][n]
		if i==236 and saga.witness.history.has(945):action=["Оставить полотно Аву","Отдать образцы страже"][n]
		if i==237 and saga.witness.history.has(949):action=["Подсветить лестницу","Сберечь заряд для дозора"][n]
		if i==232 and saga.witness.history.has(929):action=["Отнести паёк детям","Передать список дозору"][n]
		if i==233 and saga.witness.history.has(933):action=["Позвать лекаря","Предупредить смену"][n]
		if i==234 and saga.witness.history.has(937):action=["Отдать образец мастеру","Предупредить стражу"][n]
		if i==229 and saga.witness.history.has(917):action=["Отдать медь рудокопам","Оставить запас дозору"][n]
		if i==230 and saga.witness.history.has(921):action=["Позвать смену","Показать росчерк дозору"][n]
		if i==231 and saga.witness.history.has(925):action=["Позвать кормильцев","Предупредить дозор"][n]
		if i==226 and saga.witness.history.has(905):action=["Отдать пробу рудокопам","Передать пробу дозору"][n]
		if i==227 and saga.witness.history.has(909):action=["Позвать смену на помощь","Сообщить дозору о ходе"][n]
		if i==228 and saga.witness.history.has(913):action=["Вернуть письмо Лаиту","Показать печать дозору"][n]
		if i==223 and saga.witness.history.has(893):action=["Передать Лане ответ","Дать дозору послушать"][n]
		if i==224 and saga.witness.history.has(897):action=["Предупредить семью Ланы","Показать улику дозору"][n]
		if i==225 and saga.witness.history.has(901):action=["Вернуть номер просителю","Передать номер дозору"][n]
		if i==179 and saga.witness.history.has(717):action=["Передать жетон лекарю","Передать жетон дозору"][n]
		h.button("saga_care" if n==0 else "saga_watch",action,p+Vector2(329,y+62),572,false,77)
	h.words("Заверши основную главу, чтобы закрепить решение",p+Vector2(329,431),18,DIM)

func _result(h,saga,i:int,p:Vector2,history:bool):
	var e:Array=saga.scene(i)
	var choice:int=saga.answers[i]
	var head:String=e[1+2*choice] if choice>=0 else ("Запись разведчика" if history else "Глава пройдена")
	var body:String=e[2+2*choice] if choice>=0 else e.back()
	if i in [164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269] and (saga.witness.history.has(4*i) or (i==180 and saga.witness.history.has(722)) or (i==194 and saga.witness.history.has(778)) or (i==204 and saga.witness.history.has(818)) or (i==210 and saga.witness.history.has(842)) or (i==212 and saga.witness.history.has(850)) or (i==220 and saga.witness.history.has(882)) or (i==222 and saga.witness.history.has(890)) or (i==228 and saga.witness.history.has(914)) or (i==239 and saga.witness.history.has(958)) or (i==245 and saga.witness.history.has(982)) or (i==260 and saga.witness.history.has(1042)) or (i==264 and saga.witness.history.has(1058)) or (i==267 and saga.witness.history.has(1070)) or (i==269 and saga.witness.history.has(1078)) or (i==253 and saga.witness.history.has(1014)) or (i==246 and saga.witness.history.has(986))):body=saga.echo(i+1)
	if i==163 and (saga.witness.history.has(saga.witness.Glass163.KEY) or saga.witness.history.has(saga.witness.Twin.KEY)):body=saga.echo(164)+" "+body
	if i==162 and saga.witness.history.has(saga.witness.Leash.KEY):body=saga.echo(163)
	if i==161 and saga.witness.history.has(saga.witness.Pin.KEY):body=saga.echo(162)
	elif i==161 and saga.witness.history.has(saga.witness.Acid.KEY):body=saga.echo(162)+" "+body
	if i==160 and saga.witness.history.has(saga.witness.Cradle160.KEY):body=saga.echo(161)+" "+body
	if i==159 and saga.witness.history.has(saga.witness.Winch.KEY):body=saga.echo(160)+" "+body
	if i==158 and saga.witness.history.has(saga.witness.Smith.KEY):body=saga.witness.Smith.AFTER[saga.witness.history[saga.witness.Smith.KEY][2]]+" "+body
	if i==157 and saga.witness.history.has(saga.witness.Sluice.KEY):body=saga.echo(158)+" "+body
	if i==156 and saga.witness.history.has(saga.witness.Manifest.KEY):body=saga.echo(157)+" "+body
	if i==155 and saga.witness.history.has(saga.witness.Snare.KEY):body=saga.echo(156)+" "+body
	if i==154 and saga.witness.history.has(saga.witness.Trail154.KEY):body=saga.echo(155)
	if i==153 and saga.witness.history.has(saga.witness.Paw.KEY):
		head="Знак охоты снят" if choice==0 else "Тропа свободна"
		body=saga.echo(154)
	if i==152 and saga.witness.history.has(saga.witness.Ring.KEY):body=saga.echo(153)
	if i==151 and saga.witness.history.has(saga.witness.Relief.KEY):body=saga.echo(152)
	if i==150 and saga.witness.history.has(saga.witness.Chrono.KEY):body=saga.echo(151)
	if i==149 and saga.witness.history.has(saga.witness.Pillar.KEY):body=saga.echo(150)
	if i==148 and saga.witness.history.has(saga.witness.Lock148.KEY):body=saga.echo(149)
	if i==143 and saga.witness.history.has(saga.witness.Jade.RECORD):body=saga.echo(144)
	if i==144 and saga.witness.history.has(saga.witness.Reserve.RECORD):body=saga.echo(145)
	if i==145 and saga.witness.Price.result(saga)>=0:body=saga.echo(146)
	if i==142 and saga.witness.history.has(saga.witness.Nest.CORE):body=saga.witness.Nest.EXIT[saga.witness.history[saga.witness.Nest.CORE][2]]
	if i==140 and saga.witness.history.has(saga.witness.Loom.KEY):body=saga.echo(141)+" "+body
	if i==139 and saga.witness.history.has(saga.witness.Ward.KEY):body=saga.echo(140)
	if i==138 and saga.witness.history.has(saga.witness.Keyring.KEY):body=saga.echo(139)+" "+body
	if i==102 and saga.witness.history.has(saga.plaza.Gates102.KEY):
		var gates=saga.plaza.Gates102
		head=gates.CHANNELS[gates.choice(saga)]
		body=gates.REPORT[gates.choice(saga)]
	if i==104 and saga.fittings.archive.has(saga.fittings.Pipes104.CORE):
		body=saga.echo(105)
	if i==105 and saga.witness.history.has(saga.witness.Voice105.MAIN):
		body=saga.echo(106)
	if i==106 and saga.traces.has(saga.fittings.Nerve106.ID):
		body=saga.echo(107)
	if i==97 and saga.witness.history.has(saga.witness.Walls97.KEY):
		var pact:int=saga.witness.history[saga.witness.Walls97.KEY][2]
		head=saga.witness.Walls97.AFTER[pact]
		body=saga.witness.Walls97.REPORT[pact]
	if i==96 and saga.witness.Wedge96.record(saga)>=0:
		var wedge=saga.witness.Wedge96
		var support:int=wedge.record(saga)
		head=["Клин вывел раненых","Караул удержал ворота"][support]
		body=wedge.REPORT[support]
		if saga.traces.has(i):body+=" "+wedge.TRACE_REPORT[saga.traces[i]]
	if i==75 and saga.witness.history.has(saga.witness.Mirror75.KEY):
		var corridor:int=saga.witness.history[saga.witness.Mirror75.KEY][2]
		head=saga.witness.Mirror75.AFTER[corridor]
		body=saga.witness.Mirror75.REPORT[corridor]
	if i==52 and saga.witness.history.has(208):
		var tool:int=saga.witness.history[208][2]
		head=saga.witness.Durin.AFTER[tool]
		body=saga.witness.Durin.STORY[tool]
	if i==58 and saga.witness.history.has(saga.witness.Throne.CASE):
		var plan:int=saga.witness.history[saga.witness.Throne.CASE][2]
		body=("Обод уловил голос Ллос. " if plan==0 else "На воске имя Лаита. ")+body
	if i==53 and saga.witness.history.has(saga.witness.Freight.DEPOT):
		var freight:int=saga.witness.Freight.DEPOT
		var work:int=saga.witness.history[freight][2]
		head=saga.witness.Freight.AFTER[freight][work]
		body=saga.witness.Freight.LORE[freight][work]+" "+body
	if i==35 and saga.witness.history.has(140):
		var dest:int=saga.witness.history[140][2]
		head=saga.witness.Night.AFTER[140][dest]
		body=saga.witness.Night.RETURN[140][dest]
	if i==26 and saga.witness.history.has(104):
		var way:int=saga.witness.history[104][2]
		head=saga.witness.Circle.NAME_END[way]
		body=saga.witness.Circle.RESULT[way]
	if saga.field.choice.has(i):
		var result:=saga.field.result(i) as Array
		if i in [30,33,34,36,38,39,40,41,62]:body=result[1]+" "+body
		else:
			head=result[0]
			body=result[1]
	if saga.deeds.has(i):
		var decision:Array=saga.DEEDS[i]
		var side:int=saga.deeds[i]
		head=decision[1+2*side]
		body+=" "+decision[2+2*side]
	if saga.used_paths.has(i):head=saga.path(i)[1]+"  ·  "+head
	_fit(h,head,p.x+329,p.y+51,586,h.HIGHLIGHT,h.TITLE,35)
	_bar(h,p+Vector2(45,93),568)
	_paragraph(h,body,p+Vector2(45,112),568,134 if saga.traces.has(i) else 180)
	if saga.traces.has(i):
		var act:int=saga.traces[i]
		var entry:Array=saga.lead(i)
		_fit(h,entry[1]+"   ·   "+entry[3+act],p.x+329,p.y+275,582,JADE if act==0 else GOLDEN,h.BODY,20)
	if history:
		h.words("Запись  %d  /  %d"%[i%BOOK.STEPS+1,saga.completed(saga.book(i))],p+Vector2(329,328),21,JADE)
		if i%BOOK.STEPS>0:h.button("saga_prev","Раньше",p+Vector2(178,406),258)
		if i%BOOK.STEPS+1<saga.completed(saga.book(i)):h.button("saga_forward","Дальше",p+Vector2(480,406),258)
		return
	var prize:="Награда уже получена"
	if saga.awarded:
		prize="+%d опыта     +%d серебра"%[saga.xp(i),saga.silver(i)]
		var loot:String=saga.reward(i,choice)
		if loot!="":prize+="     +"+loot
	_fit(h,prize,p.x+329,p.y+330,572,JADE,h.BODY,23)
	var btn:="Следующая глава"
	if saga.finished():btn="Эпилог"
	elif i%BOOK.STEPS==BOOK.STEPS-1:btn="К следующей книге"
	h.button("saga_next",btn,p+Vector2(329,407),446,true,68)

func _tile(h,saga,n:int,label:String,p:Vector2,w:float,height:=62.0,enabled:=true):
	var r:=Rect2(p-Vector2(w,height)*.5,Vector2(w,height))
	var hint:bool=n==saga.suggested
	if enabled:h.zones["saga_pick"+str(n)]=r
	var active:bool=enabled and r.has_point(h.hover) and not h.touch
	var edge:=JADE if hint else (GOLDEN if active else Color("8d744c"))
	if not enabled:edge=edge.darkened(.55)
	var top:=Color("2a655c") if hint else (Color("534330") if active else Color("302b25"))
	h.grad(r,top if enabled else Color("131b1c"),Color("141312"),true)
	h.rim(r,6,edge,Color(edge,.66))
	if hint:h.rim(r.grow(-4),4,edge,edge)
	_fit(h,label,p.x,p.y,w-18,h.IVORY if enabled else DIM,h.BODY,23)

func _bridge(h,saga,e:Array,p:Vector2):
	var state:int=saga.state
	var side:=int(bool(state&8))
	for k in 2:
		var names:=[]
		for n in 3:
			if int(bool(state&(1<<n)))==k:names.append(e[2][n])
		var pos:=p+Vector2(170+k*318,182)
		var title:="Здесь" if k==0 else "Цель"
		if k==side:title+="   ·   ты"
		h.words(title,pos,20,JADE if k==side else h.GOLD)
		_fit(h,"   ·   ".join(names) if not names.is_empty() else "Пусто",pos.x,pos.y+35,285,h.IVORY,h.BODY,21)
	h.gem(p+Vector2(329,201),7,h.GOLD)
	for n in 4:
		var enabled:=n==3 or int(bool(state&(1<<n)))==side
		_tile(h,saga,n,"Без груза" if n==3 else e[2][n],p+Vector2(94+157*n,290),147,73,enabled)

func _lights(h,saga,p:Vector2):
	for n in 9:
		var pos:=p+Vector2(153+99*(n%3),165+floori(n/3.)*68)
		var on:=bool(saga.state&(1<<n))
		var hint:bool=saga.suggested==n
		var r:=Rect2(pos-Vector2(45,30),Vector2(90,60))
		h.zones["saga_pick"+str(n)]=r
		h.grad(r,Color("d9a64a") if on else Color("263338"),Color("79512e") if on else BACK,true)
		h.rim(r,7,JADE if hint else h.BRASS,JADE if hint else Color(h.BRASS,.66))
		h.gem(pos,16,h.HIGHLIGHT if on else Color("5e7779"))
		if not on:h.gem(pos,12,BACK)
		if hint:
			h.rim(r.grow(-4),4,JADE,JADE)
			h.draw_circle(pos,22.,JADE,false,3.,true)
	h.words("Зажги все",p+Vector2(505,176),20,h.GOLD)
	h.words("Нажатие",p+Vector2(505,218),19,DIM)
	h.words("меняет знак",p+Vector2(505,244),19,DIM)
	h.words("и соседей",p+Vector2(505,270),19,DIM)
	h.words("по кресту",p+Vector2(505,296),19,DIM)

func _ordeal(h,saga,p:Vector2,e:Array):
	var board=saga.trials.ordeal
	var volume:int=saga.book(saga.current())
	var rows:Array=board.display(e,saga.state)
	h.words(board.TITLES[volume],p+Vector2(329,36),30,h.HIGHLIGHT,h.TITLE)
	_paragraph(h,board.RULES[volume],p+Vector2(28,66),602,80)
	_fit(h,rows[0],p.x+329,p.y+159,598,GOLDEN,h.BODY,21)
	_fit(h,rows[1],p.x+329,p.y+198,590,JADE,h.BODY,23)
	var labels:Array=board.labels(e,saga.state)
	var multi:bool=labels.size()>4
	var columns:int=3 if multi else labels.size()
	var width:float=606./columns
	for n in labels.size():
		var count:int=columns if n<columns else labels.size()-columns
		var at:=p+Vector2(329+(n%columns-(count-1)*.5)*width,254+66*floori(float(n)/columns) if multi else 279)
		var enabled:bool=labels[n] not in ["Сверен","Спасён","На берегу","В ладье"]
		_tile(h,saga,n,labels[n],at,width-10,61 if multi else 78,enabled)
	_fit(h,saga.message,p.x+329,p.y+367,590,JADE,h.BODY,18)
	h.button("saga_reset","Сначала",p+Vector2(191,418),222)
	h.button("saga_hint","Подсказка",p+Vector2(467,418),222)

func _encounter(h,saga,p:Vector2):
	var e:Array=saga.encounter()
	var kind:String=e[0]
	if kind=="ordeal":
		_ordeal(h,saga,p,e)
		return
	if kind=="deed":
		h.words("Твоё решение",p+Vector2(329,39),33,h.HIGHLIGHT,h.TITLE)
		_paragraph(h,e[1],p+Vector2(36,80),586,138)
		for n in 2:
			_tile(h,saga,n,e[2+n*2],p+Vector2(329,270+91*n),564,77)
		h.words("Запись останется в этой истории",p+Vector2(329,431),18,DIM)
		return
	h.words("Донесение разведки" if saga.scout==2 else SUBTITLES[kind],p+Vector2(329,38),31,h.HIGHLIGHT,h.TITLE)
	if kind=="vow":
		if saga.current()==58 and saga.witness.history.has(saga.witness.Throne.CASE):
			_fit(h,saga.witness.Throne.PRICE,p.x+329,p.y+93,597,JADE,h.BODY,22)
		elif not saga.rewarded(saga.current()):h.words("Решение повлияет на земли и отношения кланов",p+Vector2(329,83),18,DIM)
		for n in 2:
			var at:=p+Vector2(329,137+166*n)
			var line:="Забота   ·   2 льна" if n==0 else "Дозор   ·   1 кристалл"
			if saga.current()==140:
				line=["Вернуть дозор на стену","Закрыть лаз за прядильщиком"][n]
			if saga.current()==138:
				line=["Мальчик укажет проход к стене","Дурин задержит подъёмник"][n]
			if saga.current()==32:
				line=["Пойдут те, кто вызовется сам","Знак сломан. Придёт один маг"][n]
				if saga.decision==0 and n==0:line="Младшая вольна. Решение за ней."
				if saga.decision==1 and n==1:line="Вызов уйдёт без имени проводника."
			if saga.current()==saga.BOND:line+="   ·   "+("Помощь при сборе" if n==0 else "Помощь в бою")
			h.words(line,at,21,JADE if n==0 else GOLDEN)
			_tile(h,saga,n,e[1+2*n],at+Vector2(0,59),455,73)
		if saga.field.wardrobe.offer(saga):h.button("saga_field_begin",saga.field.OFFER[36],p+Vector2(329,439),448,true,62)
		return
	if kind=="read":
		h.medallion(p+Vector2(329,196),72,ICON[saga.book(saga.current())])
		h.button("saga_pick0","Передать Вжик" if saga.current()==43 and saga.field.choice.has(43) else e[1],p+Vector2(329,351),508,true,70)
		return
	var allowed:={"mind":115,"lights":68,"runes":110,"bridge":93}
	_paragraph(h,e[1],p+Vector2(30,65),598,allowed[kind])
	match kind:
		"mind":
			for n in 3:_tile(h,saga,n,e[2][n],p+Vector2(329,214+69*n),510)
		"lights":_lights(h,saga,p)
		"bridge":_bridge(h,saga,e,p)
		"runes":
			for n in 4:
				var pos:=p+Vector2(94+n*157,221)
				h.gem(pos,15,JADE if n<saga.state else h.BRASS)
				if n>=saga.state:h.gem(pos,12,BACK)
				else:h.words(str(n+1),pos,16,h.IVORY)
				_tile(h,saga,n,e[2][n],pos+Vector2(0,73),147,73)
	if saga.message!="":
		if kind=="mind":_fit(h,saga.message,p.x+225,p.y+422,387,JADE,h.BODY,19)
		else:_fit(h,saga.message,p.x+329,p.y+356,590,JADE,h.BODY,19)
	if kind!="mind":h.button("saga_reset","Сначала",p+Vector2(191,418),222)
	h.button("saga_hint","Подсказка",p+Vector2(531 if kind=="mind" else 467,418),190 if kind=="mind" else 222)

func _chapter(h,saga,p:Vector2):
	var history:bool=saga.view=="diary"
	var i:int=saga.diary if history else saga.current()
	var b:int=saga.book(i)
	h.button("saga_shelf" if not history else "saga_back","Мои книги",p+Vector2(165,60),250)
	var head:="%s. %s    ·    Глава %d из %d"%[BOOK.ROMAN[b],BOOK.TITLES[b],i%BOOK.STEPS+1,BOOK.STEPS]
	_fit(h,head,p.x+HEADING_X,p.y+29,HEADING_WIDTH,_accent(b),h.BODY,20)
	_fit(h,BOOK.CHAPTERS[i][0],p.x+HEADING_X,p.y+78,HEADING_WIDTH,h.IVORY,h.TITLE,44)
	_left(h,saga,i,p+Vector2(38,122))
	var right:=p+Vector2(584,122)
	_plate(h,Rect2(right,Vector2(658,468)),_accent(b))
	if history or saga.receipt:_result(h,saga,i,right,history)
	elif saga.field.playing(saga):saga.field.draw(h,saga,right)
	elif saga.plaza.Landing.active(saga) and saga.plaza.Landing.near(saga)>=0:saga.plaza.Landing.draw(h,saga,right)
	elif saga.plaza.Arena71.here(saga):saga.plaza.Arena71.draw_alarm(h,saga,right)
	elif saga.plaza.Portal70.here(saga):saga.plaza.Portal70.draw(h,saga,right)
	elif saga.plaza.Clay86.tracing(saga) and saga.g.locals.near(saga.plaza.Clay86.REPAIR):saga.plaza.Clay86.trace_draw(saga.plaza,h,saga,right)
	elif saga.plaza.here(saga):saga.plaza.draw(h,saga,right)
	elif saga.witness.Bear129.ready_at(saga):saga.witness.Bear129.draw(saga,h,right)
	elif saga.fittings.here(saga):saga.fittings.draw(h,saga,right)
	elif saga.witness.Pledge100.near(saga):saga.witness.Pledge100.draw(saga.witness,h,saga,right)
	elif saga.witness.here(saga):saga.witness.draw(h,saga,right)
	elif not saga.ready():_objective(h,saga,right)
	elif saga.tracing:_trace(h,saga,i,right)
	else:_encounter(h,saga,right)
	_footer(h,saga,p)
	if history:h.words("Записи разведчика",p+Vector2(1045,654),24,h.GOLD)
	elif saga.field.playing(saga) and (i not in [24,30,31,33,34,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,54,55,56,57,59,60,61,62,63,64,65,66] or saga.decision>=0):_fit(h,"Полевой путь · "+saga.where(),p.x+1019,p.y+654,422,JADE,h.BODY,20)
	elif not saga.receipt and saga.decision<0:
		var caption:String="К основной главе" if saga.tracing else "По следу  ·  "+saga.lead(i)[1]
		h.button("saga_trace",caption,p+Vector2(1019,654),421,not saga.tracing,67)
	elif not saga.receipt:
		var side:int=saga.decision
		_fit(h,saga.lead(i)[3+side],p.x+1019,p.y+654,426,JADE if side==0 else GOLDEN,h.BODY,20)
	else:
		var seen:bool=saga.rewarded(saga.current())
		var line:="Итог главы" if saga.receipt else ("Повторное прохождение" if seen else "+%d опыта   ·   +%d серебра"%[saga.xp(i),saga.silver(i)])
		_fit(h,line,p.x+1048,p.y+654,350,JADE,h.BODY,21)

func _ending(h,saga,p:Vector2):
	var check:bool=saga.view=="confirm"
	h.button("saga_shelf","Мои книги",p+Vector2(165,60),250)
	h.words("Эпилог",p+Vector2(HEADING_X,60),51,h.IVORY,h.TITLE)
	_plate(h,Rect2(p+Vector2(130,124),Vector2(1020,455)),_accent(8))
	for n in 9:
		h.medallion(p+Vector2(288+88*n,192),28,ICON[n],_accent(n))
	var heading:String=[saga.ending(),"Письмо от Миры","Записка Багиры","Почта у окна"][saga.postscript]
	h.words("Начать новый путь?" if check else heading,p+Vector2(640,280),45,h.HIGHLIGHT,h.TITLE)
	var body:String="Записи и решения девяти книг заменятся новым прохождением. Герой сохранит уровень, имущество и награды. За повторные главы наград нет." if check else saga.epilogue()
	if not check and saga.postscript>0:body=saga.last_letter()
	_paragraph(h,body,p+Vector2(206,331),866,136)
	if check:
		h.button("saga_back","Отмена",p+Vector2(432,514),342)
		h.button("saga_again","Начать заново",p+Vector2(840,514),342,true)
	else:
		h.button("saga_postscript",["Ответные письма","Следующее   2 / 3","Следующее   3 / 3","К эпилогу"][saga.postscript],p+Vector2(427,514),372,true)
		h.button("saga_repeat","Пройти ещё раз",p+Vector2(851,514),372)
	_footer(h,saga,p)

func draw(h,saga):
	var p:Vector2=h.size*.5-Vector2(640,360)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(BACK,.91))
	h.draw_leather(Rect2(p+Vector2(16,8),Vector2(1248,704)),.045)
	h.rim(Rect2(p+Vector2(16,8),Vector2(1248,704)),13,h.BRASS,Color("473b2b"))
	h.button("saga_close","К игре",p+Vector2(1115,60),250)
	h.button("links27_open","Кампания ↔ сага",p+Vector2(883,60),197,false,62)
	match saga.view:
		"chapter","diary":_chapter(h,saga,p)
		"ending","confirm":_ending(h,saga,p)
		_:_shelf(h,saga,p)
