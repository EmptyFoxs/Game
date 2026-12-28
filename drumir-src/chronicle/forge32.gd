extends RefCounted

const FIRST:=40
const LAST:=43
const REGION:=10
const ANSWERS=[
	["Заглушить горн","craft","Горновой вынул сердечник. Печь больше не загорится."],
	["Освободить смену","rescue","Рабочие вышли за ворота. Горн опечатан до их возвращения."],
	["Отдать цех смене","beacon","Рабочие зажгли три сигнальных огня и приняли ключи от цеха."],
]
const NEWS=[
	"Пепельная кузня · Горн погашен. Задержались поставки металла и ремонт крепостных ворот.",
	"Пепельная кузня · Рабочие ушли из цеха. Опечатанный горн ждёт их решения.",
	"Пепельная кузня · Смена сама ведёт цех. Поставки и ремонт ворот возобновились.",
]

var pending:=false
var outcome:=-1

func fresh():
	pending=false
	outcome=-1

func read_save(cfg:ConfigFile):
	pending=cfg.get_value("chronicle","forge32_pending",false)==true
	var saved=cfg.get_value("chronicle","forge32_outcome",-1)
	outcome=saved if saved is int and saved in [0,1,2] else -1

func write(cfg:ConfigFile):
	if pending:cfg.set_value("chronicle","forge32_pending",true)
	if outcome>=0:cfg.set_value("chronicle","forge32_outcome",outcome)

func answer(t,option:int)->Array:
	if pending or outcome>=0 or t.choice(LAST)<0 or option==2:return ANSWERS[option]
	return t.Story.JOURNEYS[LAST].answers[option]

func testimony(t)->String:
	match t.index:
		FIRST:
			return "На засове выбиты те же сменные метки, что на гирях солеварни." if t.marsh32.pond else "За решёткой рабочие пересчитывают удары печи до отбоя."
		41:
			return "Колесо сбавило ход, когда из цеха выводили первую смену."
		42:
			return "Голем узнал Кузнеца и поднял руку, чтобы показать на запад." if 2 in t.company.party else "Голем узнал клеймо Кузнеца. В медной ладони застрял рисунок заката."
		LAST:
			return "Горновой помнит обещанный закат. Отбой всё ещё в твоих руках."
	return ""

func beats(t)->Array:
	var witness:String=testimony(t)
	if witness.is_empty():return []
	var who:="Подмастерье" if t.index<FIRST+2 else "Горновой" if t.index==LAST else "Голем"
	var quote:String=t.Story.JOURNEYS[t.index].scene
	if t.index==42:
		quote="Ты обещал, что мы увидим закат. Скажи, смена уже кончилась?"
	elif t.index==LAST:
		quote="Смени хозяина горна, погаси огонь или выпусти смену. Ключ у тебя."
	return [
		{"speaker":who,"text":witness,"key":"","duration":maxf(3.,1.5+witness.length()/13.)},
		{"speaker":who,"text":quote,"key":"","duration":maxf(3.,1.5+quote.length()/13.)},
	]

func complete(t):
	if t.index!=LAST or not pending or outcome>=0:return
	var choice:int=t.choice(LAST)
	if choice not in [0,1,2]:return
	pending=false
	outcome=choice
	var g=t.g
	g.realm._shift(REGION,[-2,-1,2][outcome])
	g.politics._mark(REGION)
	g.politics._news(afterward())

func wall_bonus(i:int)->float:
	return [-18.,0.,18.][outcome] if i==REGION and outcome>=0 else 0.

func afterward()->String:
	return NEWS[outcome] if outcome>=0 else ""
