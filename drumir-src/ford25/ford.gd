extends RefCounted
## These outcomes supplement the original two answers and never move a checkpoint.
const PAGE="trail_ford25"
const NAMES=["Знак на бересте","Отпустить должника","Не разбивай колокол","Право на отбой"]
const GUARD="Караульный"
const COPY="Дубликат приказа"
const PATHS=["","Парировать","Сменить флаг","Защитить брод"]
const BELLS=["Колокол ещё не осмотрен.","Колокол цел. Отбой слышен с обеих сторон.","Колокол снят. Его язык хранится у перевозчика."]
const WATCH=["Караульный ещё держит брод.","Караульный сдал клинок и остался свидетелем.","Караульный увёл смену по сигналу.","Караульный ранен. Его укрыли в дозорке."]
var sign:=0
var witness:=0
var letter:=0
var route:=0
var bell:=0
var guard:=0
var line:=""
var armed:=false
var elapsed:=0.
var archive:=false

func fresh():
	sign=0
	witness=0
	letter=0
	route=0
	bell=0
	guard=0
	line=""
	armed=false
	elapsed=0.
	archive=false

func read_save(cfg:ConfigFile):
	fresh()
	for key in {"sign":2,"witness":2,"letter":2,"route":3,"bell":2,"guard":3}:
		var value=cfg.get_value("chronicle","ford25_"+key,0)
		if value is int and value>=0 and value<={"sign":2,"witness":2,"letter":2,"route":3,"bell":2,"guard":3}[key]:
			set(key,value)
	if route==0:
		bell=0
		guard=0
	else:guard=route

func write(cfg:ConfigFile):
	for key in ["sign","witness","letter","route","bell","guard"]:
		cfg.set_value("chronicle","ford25_"+key,get(key))

func living_witness(t)->bool:
	return t.imprint.coin==3 and (t.imprint.lamp.copied or t.choice(13)==1)

func proof(t)->bool:
	return t.imprint.lamp.custody>0 and (t.imprint.coin==3 or t.imprint.identified)

func knows_flag(t)->bool:
	return sign==1 or witness==1 or (witness==2 and letter==2) or proof(t)

func road(t)->Array:
	var script:Array=t.Story.JOURNEYS[t.index].steps.duplicate()
	if t.index==19 and route in [1,2]:script[5]="walk"
	return script

func hint(t)->String:
	if t.index==19 and route in [1,2]:
		if t.step==3 and bell==2:return "Прикрой смену, пока она выносит колокол с настила."
		if t.step==5:return "Проводи смену к дальней вехе. Приказ остановлен."
	if t.index==20 and bell>0:return BELLS[bell]+" "+WATCH[guard]
	return ""

func outcome()->Array:
	return [BELLS[bell],WATCH[guard]]

func dialogue(t)->Array:
	match t.index:
		16:return [["Разведчица","Над рекой висит флаг. На бересте он нарисован обратной стороной."],
			[GUARD,"При отступлении поднимают белую кромку. Красной зовут стрелков."],
			["Разведчица","Посмотри, куда легла зарубка. Этот знак ещё пригодится."]]
		17:
			var message:="На площади я сказал: деньги получил. Приказ я подписывать не стал."
			if not living_witness(t):
				message="Свидетель погиб у реки. Его знак остался на доске." if proof(t) else "Свидетель до брода не дошёл. На доске ещё виден его знак."
			return [["Смотритель","Выкуп вырезан на коре. Сестру Мела звали Ива."],
				["Свидетель" if living_witness(t) else "Смотритель",message],
				[GUARD,"Отбой начинают с белой кромки. В копии приказа вместо кромки нарисован узел."]]
		18:return [["Лодочник","На светлой бутылке зарубка, как на доске у брода."],
			["Письмо Ивы","Не разбивай колокол. Пока он цел, смена слышит отбой."],
			["Лодочник","Это речная почта Ивы. Письмо с синим шнурком пришло другой дорогой."]]
		_:
			var evidence:="Печать похожа. На оттиске от края к центру тянется след иглы." if proof(t) else "Оригинал до нас не дошёл. Придётся сверять приказ по знакам."
			return [[GUARD,"Белый край к воде. Отходите по двое."],
				[COPY,"Красный край к воде. Стреляйте в первого."],
				["Свидетель" if living_witness(t) else "Перевозчик",evidence],
				[GUARD,"Он говорит моим голосом. Посмотри на мою руку. Не давай ему поднять флаг."]]

func beats(t)->Array:
	var result:=[]
	for row in dialogue(t):
		result.append({"speaker":row[0],"text":row[1],"key":"","duration":maxf(3.,1.+row[1].length()/12.)})
	return result

func say(t,message:String,speaker:="Переправа"):
	line=message
	t.speech.say(t,message,speaker)
	t.g.hud.queue_redraw()

func enter(t,revisit:=false):
	archive=revisit
	armed=false
	elapsed=0.
	t.g.panel(PAGE)
	if revisit:
		say(t,"Осмотри доску. Принятый у брода приказ останется в летописи.")
	else:
		var cue:Array=dialogue(t)[0]
		say(t,cue[1],cue[0])

func tick(t,dt:float):
	if not armed:return
	elapsed+=dt
	if elapsed>=1.45:
		armed=false
		say(t,"Караульный отвёл клинок. Вызови новый замах.")
	else:t.g.hud.queue_redraw()

func can_answer(i:int)->bool:
	match i:
		16:return sign!=0
		17:return witness!=0
		18:return letter!=0
		19:return route!=0 and bell!=0
	return false

func command(t,cmd:String)->bool:
	if not cmd.begins_with("ford25_"):return false
	var action:=cmd.trim_prefix("ford25_")
	if action=="archive" and t.g.page=="trail_notes23" and t.progress(0)>=20:
		enter(t,true)
		return true
	if t.g.page!=PAGE:return true
	if archive:
		if action=="mark" and sign==0:
			sign=2
			say(t,"На доске под чёрной краской остался белый край.")
			t.g.save_game()
		return true
	if t.index<16 or t.index>19 or not t.active or t.kind!="meet" or not t.can_touch():return true
	match action:
		"mark":
			if t.index==16 and sign==0:
				sign=1 if proof(t) else 2
				say(t,"След иглы совпал. На правильном знаке белая кромка к воде." if sign==1
					else "Рисунок перевёрнут. Уточни, какой край поднимал караул.")
		"witness":
			if t.index==17 and witness==0:
				var survived:=living_witness(t)
				witness=1 if survived else 2
				say(t,"Я видел, как он развернул белый край." if survived else "Перевозчик назвал знак за поручительство. Мел не рад рисковать за чужого.")
		"letter_a","letter_b":
			if t.index==18 and letter==0:
				letter=1 if action=="letter_a" else 2
				say(t,"Не разбивай колокол. Ива." if letter==1 else "Подпись Ивы. На обороте знак белой кромки.","Письмо Ивы")
		"arm":
			if t.index==19 and route==0:
				elapsed=0.
				armed=true
				say(t,"Следи за клинком. Парируй, когда загорится белая метка.",GUARD)
		"parry":
			if t.index==19 and armed and route==0:
				armed=false
				if elapsed>=.65 and elapsed<=1.02:
					route=1
					say(t,"Клинок упал между досок. Караульный поднял пустую руку.",GUARD)
				else:say(t,"Клинки не встретились. Перехвати стойку и попробуй снова.")
		"flag":
			if t.index==19 and route==0 and knows_flag(t):
				route=2
				armed=false
				say(t,"Из камышей видна белая кромка. Смена выходит из-под обстрела.")
		"defend":
			if t.index==19 and route==0:
				route=3
				armed=false
				say(t,"Стрелки заметили движение. Смена укроет раненого, пока ты держишь настил.")
		"a","b":
			if t.index==19 and route>0 and bell==0:
				bell=1 if action=="a" else 2
				guard=route
			if can_answer(t.index):t.commit_answer(int(action=="b"))
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func draw(t,h):
	var center:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("08161be8"))
	h.words("ПРАВО НА ОТБОЙ",center+Vector2(0,-274),20,h.GOLD)
	h.words("Следы у переправы" if archive else NAMES[t.index-16],center+Vector2(0,-230),42,h.IVORY,h.TITLE)
	var words:String=line
	if not archive and t.index==19 and route==0:
		var clue:=("Печать сверена. " if proof(t) else "")
		clue+=("Белый флаг известен." if knows_flag(t) else "Белый флаг ещё не опознан.")
		h.words(clue,center+Vector2(0,-104),18,h.GOLD)
	if archive and route>0:words=BELLS[bell]+" "+WATCH[guard]
	t.g.wild.atlas._two_lines(h,words,center+Vector2(0,-138),860.,22,h.IVORY)
	if archive:
		h.button("ford25_mark","Осмотреть доску",center+Vector2(0,35),270,false,60)
	elif t.index==19:
		if route==0:
			h.button("ford25_arm","Вызвать замах",center+Vector2(-335,-42),285,false,63)
			if knows_flag(t):h.button("ford25_flag","Сменить флаг",center+Vector2(0,-42),285,false,63)
			h.button("ford25_defend","Защитить брод",center+Vector2(335,-42),285,false,63)
			if armed:
				var ready:=elapsed>=.65 and elapsed<=1.02
				h.draw_rect(Rect2(center+Vector2(-165,19),Vector2(330,8)),Color("395050"))
				h.draw_rect(Rect2(center+Vector2(-165,19),Vector2(330*elapsed/1.45,8)),h.GOLD if ready else h.BRASS)
				h.button("ford25_parry","Парировать",center+Vector2(0,82),294,ready,78)
		else:
			h.button("ford25_a","Оставить колокол",center+Vector2(-187,58),328,true,68)
			h.button("ford25_b","Снять колокол",center+Vector2(187,58),328,false,68)
	else:
		match t.index:
			16:h.button("ford25_mark","Сверить зарубку",center+Vector2(0,-38),318,sign==0,64)
			17:h.button("ford25_witness","Выслушать показание",center+Vector2(0,-38),318,witness==0,64)
			18:
				h.button("ford25_letter_a","Вскрыть тёмную бутылку",center+Vector2(-187,-38),328,letter==0,64)
				h.button("ford25_letter_b","Прочесть светлую",center+Vector2(187,-38),328,letter==0,64)
		if can_answer(t.index):
			var answers:Array=t.Story.JOURNEYS[t.index].answers
			h.button("ford25_a",answers[0][0],center+Vector2(-187,82),328,true,68)
			h.button("ford25_b",answers[1][0],center+Vector2(187,82),328,false,68)
	h.button("trail_back","Назад",center+Vector2(-370,265),226,false,62)
	if not archive:h.button("film23_replay","Сцена",center+Vector2(370,265),226,false,62)
