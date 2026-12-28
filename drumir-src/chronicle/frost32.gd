extends RefCounted

const FIRST:=44
const LAST:=47
const REGION:=11
const Arts=preload("res://talents/techniques.gd")
const ANSWERS=[
	["Бросить вызов","listen","Тень повторяет знакомый ритм и берётся за оружие."],
	["Протянуть ладонь","walk","Тень берёт твою ладонь. Вожак опускает голову и отходит от трона."],
]

var pending:=false
var outcome:=-1
var combo:=0
var magic:=false
var skill:=-1

func fresh():
	pending=false
	outcome=-1
	combo=0
	magic=false
	skill=-1

func read_save(cfg:ConfigFile):
	pending=cfg.get_value("chronicle","frost32_pending",false)==true
	var saved=cfg.get_value("chronicle","frost32_outcome",-1)
	outcome=saved if saved is int and saved in [0,1] else -1
	var rhythm=cfg.get_value("chronicle","frost32_combo",0)
	combo=rhythm if rhythm is int and rhythm in [0,1,2] else 0
	magic=cfg.get_value("chronicle","frost32_magic",false)==true
	var move=cfg.get_value("chronicle","frost32_skill",-1)
	skill=move if move is int and move>=0 and move<Arts.MOVES.size() else -1

func write(cfg:ConfigFile):
	if pending:cfg.set_value("chronicle","frost32_pending",true)
	if outcome>=0:cfg.set_value("chronicle","frost32_outcome",outcome)
	if combo>0:cfg.set_value("chronicle","frost32_combo",combo)
	if magic:cfg.set_value("chronicle","frost32_magic",true)
	if skill>=0:cfg.set_value("chronicle","frost32_skill",skill)

func answer(t,option:int)->Array:
	if pending or outcome>=0 or t.choice(LAST)<0:return ANSWERS[option]
	return t.Story.JOURNEYS[LAST].answers[option]

func steps(t)->Array:
	if not pending and t.choice(LAST)>=0:return t.Story.JOURNEYS[LAST].steps
	if pending and t.choice(LAST)==1:return ["trace","listen","meet","fork","beacon","walk"]
	return ["trace","listen","meet","fork","ward","boss"]

func observe_combo(n:int,cast:bool):
	combo=maxi(combo,n)
	magic=magic or cast

func testimony(t)->String:
	match t.index:
		FIRST:
			if t.g.locals.marks.has("bell29/rescue"):return "Подо льдом отпечатались ладони детей, которых ты вывел из Звонницы."
			if t.g.locals.marks.has("bell29/spillway"):return "У кромки льда виден канал Звонницы. Вода в нём течёт следом за дозором."
			return "У первого следа на потолке страж оставил оловянную пуговицу."
		45:
			return "На восьмой звезде проступило имя Ивы." if t.name27.signed_name else "Восьмая звезда вспыхивает там, где на стекле нет подписи."
		46:
			match t.name27.charter:
				0,1:return "Дозор отвечает на звон, как записано в городском уставе."
				2:return "Вольный дозор ждёт у разлома тех, кто согласился вернуться."
				3:return "Дозор у разлома подаёт сигнал створками, как научила Ива."
			return "На дальней стороне моста кто-то отбивает шаги дозора."
		LAST:
			if t.g.locals.marks.has("bell29/rescue"):return "Я помню, как вы поднимали детей из Звонницы. Вспомни, как ты протянул руку."
			if t.g.locals.marks.has("bell29/spillway"):return "Я слышала, как ушла вода. Из-под затвора так и не прозвучало ответа."
			return "Я шла рядом. В тех местах, где мы разошлись, на льду осталась одна пара следов."
	return ""

func beats(t)->Array:
	var memory:String=testimony(t)
	if memory.is_empty():return []
	var reply:="Ты можешь забрать звезду силой. Или мы перейдём лёд вместе." if t.index==LAST else str(t.Story.JOURNEYS[t.index].scene)
	return [
		{"speaker":"Тень","text":memory,"key":"","duration":maxf(3.,1.5+memory.length()/13.)},
		{"speaker":"Тень","text":reply,"key":"","duration":maxf(3.,1.5+reply.length()/13.)},
	]

func complete(t):
	if t.index!=LAST or not pending or outcome>=0:return
	var choice:int=t.choice(LAST)
	if choice not in [0,1]:return
	outcome=choice
	pending=false
	t.g.politics._news(afterward())

func afterward()->String:
	match outcome:
		0:return "Ледяной предел · Вожак побеждён. Дозор проводит путников через разлом."
		1:return "Ледяной предел · Тень вернулась. Дозор и вожак держатся по разные стороны моста."
	return ""

func attack_name()->String:
	if skill>=0:return "Эхо · "+Arts.MOVES[skill][0]
	if combo>0:return "Эхо · %d удара"%[combo+1]
	return "Эхо посоха" if magic else "Эхо клинка"

func attacks(here:Vector2,hero:Vector2,axis:Vector2,sequence:int)->Array:
	var side:=axis.orthogonal()
	if skill>=0 and sequence%2==0:
		var icon:int=Arts.MOVES[skill][1]
		if icon in [3,6]:return [PackedVector2Array([-axis*1.8,Vector2.ZERO,axis*1.8]),1.15]
		if icon in [0,7,8]:return [PackedVector2Array([-side*2.,Vector2.ZERO,side*2.]),1.3]
		return [PackedVector2Array([here-hero,Vector2.ZERO]),1.55]
	var points:=PackedVector2Array([Vector2.ZERO])
	for i in combo:points.append(axis*(i+1)*1.8 + side*(.6 if i==0 else -.6))
	return [points,1.1 if magic else 1.4]
