extends RefCounted

const CHAPTER:=36
const WEIGHTS:=37
const BELL:=38
const GATE:=39
const REGION:=9
const KEY:="marsh32_clues"
const SCALES:="bell29/beam"
const RESCUE:="bell29/rescue"
const SPILLWAY:="bell29/spillway"
var clues:=0
var pond:=false
var outcome:=-1

func fresh():
	clues=0
	pond=false
	outcome=-1

func read_save(cfg:ConfigFile):
	var value=cfg.get_value("chronicle",KEY,0)
	clues=value if value is int and value>=0 and value<8 else 0
	pond=cfg.get_value("chronicle","marsh32_pond",false)==true
	var result=cfg.get_value("chronicle","marsh32_outcome",-1)
	outcome=result if result is int and result in [0,1] else -1

func write(cfg:ConfigFile):
	if clues!=0:cfg.set_value("chronicle",KEY,clues)
	if pond:cfg.set_value("chronicle","marsh32_pond",true)
	if outcome>=0:cfg.set_value("chronicle","marsh32_outcome",outcome)

func inspect(n:int,night:bool,marks:Dictionary)->String:
	if n<0 or n>=3:return ""
	clues|=1<<n
	match n:
		0:return "Лодку положило на крышу изнутри бухты. Под килем остались сорванные стропила."
		1:return "Под лунным светом полоса мокнет выше крыши. Прилив всё ещё идёт из-под солеварни." if night else "Белая соль на стропилах отмечает ночную воду. Море снаружи до крыши не дошло."
		2:return weight(marks)
	return ""

func weight(marks:Dictionary)->String:
	if marks.has(SCALES):return "Та же насечка, что на коромысле в солеварне. Из полой гири капает вода."
	return "Гиря стучит как пустая, но сочится солёной водой. На боку метка солеварни."

func witness(marks:Dictionary)->String:
	if marks.has(RESCUE):return "Лодочник узнал метку на гире. Один из спасённых в Звоннице держал такую же у камер."
	if marks.has(SPILLWAY):return "Лодочник видел, как после открытия водосброса вода ушла из гирь в старый канал."
	if clues==7:return "Лодочник сопоставил стропила, полосу соли и гирю. Поток пришёл снизу, от солеварни."
	return ""

func inspect_pond(n:int,night:bool)->String:
	if n<0 or n>=3:return ""
	if n==2:pond=true
	return [
		"На дне пустого чана проступил берег. Вода внутри гири поднимается выше обода.",
		"В воде на миг отразился ночной причал." if night else "Вода внутри гири темна, хотя над солеварней светло.",
		"Приказчик не помнит, кто поставил гири. На чаше выцарапано его имя.",
	][n]

func testimony(t,marks:Dictionary)->String:
	match t.index:
		CHAPTER:return witness(marks)
		WEIGHTS:
			if clues&4:return "Насечка на гире с крыши совпадает с насечками на весах. Все гири принесли из одного места."
		BELL:
			if pond:return "Звонарь назвал имя с чаши. Остальные жители помнят только два медных удара."
		GATE:
			if marks.has(RESCUE):return "Спасённые из камер показали, куда ведёт запасной канал."
			if pond:return "В отражении внутри гири виден сухой канал за вторым затвором."
	return ""

func beats(t)->Array:
	if t.index<CHAPTER or t.index>GATE:return []
	# The journal reports the evidence. On camera, the witness speaks directly.
	var marks:Dictionary=t.g.locals.marks
	var record:String=testimony(t,marks)
	var who:String=["Лодочник","Приказчик","Звонарь","Смотритель"][t.index-CHAPTER]
	var second:String=t.Story.JOURNEYS[t.index].scene
	match t.index:
		CHAPTER:
			if marks.has(RESCUE):record="Я узнал метку на гире. Один из спасённых в Звоннице держал такую же у камер."
			elif marks.has(SPILLWAY):record="Я видел, как открыли водосброс. Вода из гирь ушла в старый канал."
			elif clues==7:record="Видишь соль на стропилах? Точно такая же на гире. Поток пришёл снизу, от солеварни."
			else:record="Ночью я привязал лодку к причалу. Утром очнулся на крыше."
			second="Тише! У меня под ногами черепица ползёт. Держусь за уключину."
		WEIGHTS:
			second="Отойди от весов! Чаши пустые, а стрелка упёрлась в край."
		BELL:
			record="Я вслух назвал имя с чаши. А люди слышали только два медных удара." if pond else "Я звонил, пока не оборвался канат. Ладони до сих пор горят."
			second="Там, под водой! Сестра моя. Обеими руками держится за верёвку набата."
	if record.is_empty():record=t.Story.JOURNEYS[t.index].intro[0]
	return [
		{"speaker":who,"text":record,"key":"","duration":maxf(3.,1.5+record.length()/13.)},
		{"speaker":who,"text":second,"key":"","duration":maxf(3.,1.5+second.length()/13.)},
	]

func complete(t):
	if t.index!=GATE or outcome>=0:return
	var choice:int=t.choice(GATE)
	if choice not in [0,1]:return
	outcome=choice
	var g=t.g
	g.realm._shift(REGION,-1 if outcome==0 else 1)
	var council=g.politics
	council.damage[REGION]=clampi(council.damage[REGION]+(12 if outcome==0 else -8),0,100)
	council._mark(REGION)
	council._news(afterward())

func afterward()->String:
	match outcome:
		0:return "Соляные топи · Пристань повреждена. На рынок приходит меньше припасов."
		1:return "Соляные топи · Поток ушёл в канал. Лодочник снова возит припасы на рынок."
	return ""
