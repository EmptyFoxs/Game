extends RefCounted

const BOOK=preload("res://saga/volumes.gd")
const ROOMS={"inn":"Таверна","castle":"Замок","temple":"Храм","market":"Рынок","forge":"Кузница","house":"Дом","cellar":"Подвал"}
const BOND=6
const TOTAL=9*BOOK.STEPS
var g
var reader=preload("res://saga/reader.gd").new()
var trials=preload("res://saga/trials.gd").new()

# The number of recorded answers is the next objective. A receipt shows
# the last result before continuing. Paid is retained across all replays.
var answers:=[]
var paid:=0
var active:=false
var receipt:=false
var awarded:=false
var count:=0
var state:=0
# 0 = direct route, 1 = scouting, 2 = dispatch, 3 = scouting complete.
var scout:=0

var view:="shelf"
var selected:=0
var diary:=0
var message:=""
var suggested:=-1
var return_page:=""

func setup(game):
	g=game

func fresh():
	answers=[]
	paid=0
	active=false
	receipt=false
	awarded=false
	count=0
	scout=0
	state=0
	view="shelf"
	selected=0
	diary=0
	return_page=""
	_clear_tip()

func write(cfg:ConfigFile):
	cfg.set_value("saga","answers",answers.duplicate())
	cfg.set_value("saga","paid",paid)
	cfg.set_value("saga","active",active)
	cfg.set_value("saga","receipt",receipt)
	cfg.set_value("saga","awarded",awarded)
	cfg.set_value("saga","count",count)
	cfg.set_value("saga","scout",scout)
	cfg.set_value("saga","state",state)

func _integer(cfg:ConfigFile,key:String)->int:
	var n=cfg.get_value("saga",key,0)
	return n if n is int else 0

func read_save(cfg:ConfigFile):
	fresh()
	if not cfg.has_section("saga"):return
	paid=clampi(_integer(cfg,"paid"),0,TOTAL)
	var data=cfg.get_value("saga","answers",[])
	if not data is Array:return
	for value in data:
		if answers.size()>=TOTAL or not value is int:break
		if scene(answers.size())[0]=="vow":
			if not value in [0,1]:break
		elif value!=-1:break
		answers.append(value)
	if data.size()!=answers.size():
		# A broken suffix must never credit a pending objective.
		paid=maxi(paid,answers.size())
		_prepare()
		return
	paid=maxi(paid,answers.size())
	receipt=not answers.is_empty() and is_same(cfg.get_value("saga","receipt",false),true)
	awarded=receipt and is_same(cfg.get_value("saga","awarded",false),true)
	active=(receipt or not finished()) and is_same(cfg.get_value("saga","active",false),true)
	if not receipt and not finished():
		count=clampi(_integer(cfg,"count"),0,needed())
		if BOOK.SCOUT.has(current()) and not ready():scout=clampi(_integer(cfg,"scout"),0,3)
		state=trials.restored(encounter(),_integer(cfg,"state")) if ready() else trials.initial(encounter())

func finished()->bool:
	return answers.size()>=TOTAL

func current()->int:
	return mini(answers.size()-int(receipt),TOTAL-1)

func book(i:int)->int:
	@warning_ignore("integer_division")
	return i/BOOK.STEPS

func completed(n:int)->int:
	return clampi(answers.size()-n*BOOK.STEPS,0,BOOK.STEPS)

func scene(i:int)->Array:
	return BOOK.CHAPTERS[i][4]

func encounter()->Array:
	if scout==2:
		var order:Array=BOOK.SCOUT[current()]
		return ["runes",order[2],order[3],order[4],""]
	return scene(current())

func goal()->Array:
	var objective:Array=BOOK.CHAPTERS[current()][3]
	if scout>0:return ["room",objective[1],BOOK.SCOUT[current()][0]]
	return objective

func detail()->String:
	return goal()[2] if goal().size()>2 else ""

func bond()->int:
	return answers[BOND] if answers.size()>BOND else -1

func ally()->String:
	match bond():
		0:return "Напарница Мира"
		1:return "Клан Ветеранов"
	return "Вольный разведчик"

func assisted()->bool:
	return (goal()[0]=="kill" and bond()==1) or (goal()[0]=="gather" and bond()==0)

func needed()->int:
	var base:int=goal()[3] if goal().size()==4 else 1
	return maxi(1,base-int(assisted()))

func ready()->bool:
	return scout>=2 if scout>0 else count>=needed()

func where()->String:
	return g.wild.hub_name(goal()[1])

func destination()->String:
	match goal()[0]:
		"room":return ROOMS[detail()]
		"city":return "Войти в город"
		"dungeon":return "Спуститься в подземелье"
		"kill":return "Победить врагов"
		"gather":return "Собрать ресурсы"
	return ""

func instructions()->String:
	if scout>0:return BOOK.SCOUT[current()][1]+" Восстанови порядок знаков."
	match goal()[0]:
		"room":return "Пройди через ворота и войди в здание с нужной вывеской."
		"city":return "Войди через городские ворота. Когда окажешься внутри, открой книгу."
		"dungeon":return "Найди вход и спустись на первый ярус. За дверью открой книгу."
		"kill":return "Ищи врагов у логова и за стенами. Подойдут и обычные противники в этой области."
		"gather":return "Найди ресурсы на карте мира в этой области. Подойдёт любой вид сырья."
	return ""

func short_goal()->String:
	if not active:return ""
	if receipt:return "Книги · Итог главы"
	if finished():return ""
	if ready():return "Книги · Открыть главу"
	match goal()[0]:
		"kill":return "Книги · Враги %d/%d"%[count,needed()]
		"gather":return "Книги · Сбор %d/%d"%[count,needed()]
		"dungeon":return "Книги · Подземелье"
		"room":return "Книги · "+destination()
	return "Книги · "+where()

func echo(i:int)->String:
	if not BOOK.ECHO.has(i):return ""
	var pair:Array=BOOK.ECHO[i]
	return pair[1+answers[pair[0]]]

func score()->String:
	return "Забота  %d     ·     Дозор  %d"%[answers.count(0),answers.count(1)]

func ending()->String:
	var diff:=answers.count(0)-answers.count(1)
	if diff>2:return "Хранитель имён"
	if diff< -2:return "Картограф миров"
	return "Проводник между мирами"

func epilogue()->String:
	var line:String=g.build.hero_name+", "
	match ending():
		"Хранитель имён":line+="в списках Миры не осталось пустых строк. Теперь каждое утро у твоей двери ждут те, кто ищет родных."
		"Картограф миров":line+="твою карту вывесили в каждом порту. С неё уже срисовывают первые маршруты через Древо."
		_:line+="на твоей карте рядом с переходами стоят имена. На другом берегу каждого путника встретит проводник."
	if bond()==0:line+=" Мира повязывает тебе на запястье синий шнурок."
	else:line+=" Ветераны поднимают твоё знамя над Южным замком."
	if answers.back()==0:return line+" Из окна капсулы снова слышен знакомый стук."
	return line+" В Ясном городе открывается первая общая станция связи."

func reward(i:int,choice:int)->String:
	if choice==0:return "2 льна"
	if choice==1:return "1 кристалл"
	return "1 эссенция" if i%BOOK.STEPS==BOOK.STEPS-1 else ""

func xp(i:int)->int:
	return 60+book(i)*12+10*(i%BOOK.STEPS)

func silver(i:int)->int:
	return 16+book(i)*3+2*(i%BOOK.STEPS)

func _clear_tip():
	message=""
	suggested=-1

func _prepare():
	count=0
	scout=0
	state=0 if finished() else trials.initial(scene(current()))
	_clear_tip()

func _show_page():
	if receipt or not finished():
		active=true
		view="chapter"
		g.save_game()
		_locate()
	else:view="ending"

func _shelf():
	view="shelf"
	selected=book(current())

func open():
	return_page=g.page if g.page!="saga" else ""
	if active:
		view="chapter"
		_locate()
	elif finished() and not receipt:view="ending"
	else:_shelf()
	g.panel("saga")

func back():
	match view:
		"diary":view="shelf"
		"confirm":view="ending"
		"chapter","ending":_shelf()
		_:g.panel(return_page)

func _locate():
	if not active or receipt or finished() or ready() or not g.locals.active:return
	var kind:String=g.locals.kind
	if kind=="city":signal_event("city",g.locals.region,"")
	elif kind=="dungeon":signal_event("dungeon",g.locals.region,"0")
	else:signal_event("room",g.locals.region,kind)

func signal_event(kind:String,region:int,extra:String):
	if not active or receipt or finished() or ready():return
	if goal()[0]!=kind or goal()[1]!=region:return
	if detail()!="" and detail()!=extra:return
	if scout==1:
		scout=2
		state=trials.initial(encounter())
	else:count+=1
	g.save_game()
	if g.page!="saga":
		g.note("Книги   ·   Открой главу" if ready() else short_goal(),3.0)

func _resolve(choice:=-1):
	var i:=current()
	answers.append(choice)
	receipt=true
	awarded=i>=paid
	count=0
	scout=0
	state=0
	_clear_tip()
	if awarded:
		paid=i+1
		var loot:=[0,0,0,0,0,0]
		if choice==0:loot[3]=2
		elif choice==1:loot[4]=1
		elif i%BOOK.STEPS==BOOK.STEPS-1:loot[5]=1
		# gain writes the entire profile, so the chapter and loot commit together.
		g.wild.gain(xp(i),silver(i),loot)
	else:g.save_game()

func _play(n:int):
	var e:=encounter()
	var type:String=e[0]
	_clear_tip()
	match type:
		"vow":
			if n in [0,1]:_resolve(n)
			return
		"read":
			if n==0:_resolve()
			return
		"mind":
			if n==e[3]:_resolve()
			else:message=e[4]
			return
		"runes":
			if n!=trials.hint(e,state):
				message="Узор погас. Начни с первого знака."
				state=0
			else:
				state+=1
				if state==e[3].length():
					if scout==2:
						scout=3
						state=trials.initial(encounter())
						g.save_game()
						return
					_resolve()
					return
		"lights":
			if n<0 or n>=9:return
			state=state^trials.CROSS[n]
			if state==trials.LIGHTS:
				_resolve()
				return
		"bridge":
			var to:int=trials.sail(state,n)
			if to<0:
				message="Эта пара не уживётся без тебя."
				return
			state=to
			if state==trials.FAR_BANK:
				_resolve()
				return
	g.save_game()

func _chapter_command(action:String):
	if receipt:
		if action=="next":
			receipt=false
			awarded=false
			_prepare()
			if finished():
				active=false
				view="ending"
			elif current()%BOOK.STEPS==0:
				active=false
				_shelf()
			else:_locate()
			g.save_game()
		return
	if finished() or not active:return
	if not ready():
		if action in ["scout","fight"] and BOOK.SCOUT.has(current()):
			scout=1 if action=="scout" else 0
			state=trials.initial(encounter())
			_clear_tip()
			g.save_game()
			_locate()
		elif action=="go":
			_locate()
			if not ready():g.saga_route(goal()[0],goal()[1],detail())
		return
	if action.begins_with("pick"):
		var key:=action.trim_prefix("pick")
		if key.is_valid_int():_play(int(key))
	elif action=="hint":
		suggested=trials.hint(encounter(),state)
		message="Подсвечен следующий шаг."
	elif action=="reset":
		_clear_tip()
		state=trials.initial(encounter())
		g.save_game()

func command(cmd:String)->bool:
	if not cmd.begins_with("saga_"):return false
	var action:=cmd.trim_prefix("saga_")
	match action:
		"close":g.panel(return_page)
		"shelf":_shelf()
		"back":back()
		_:
			match view:
				"shelf":
					if action.begins_with("book"):
						var key:=action.trim_prefix("book")
						if key.is_valid_int() and int(key) in range(BOOK.TITLES.size()):selected=int(key)
					elif action=="play" and selected==book(current()):_show_page()
					elif action=="pause" and active:
						active=false
						g.save_game()
					elif action=="history" and completed(selected)>0:
						diary=selected*BOOK.STEPS+completed(selected)-1
						view="diary"
				"chapter":_chapter_command(action)
				"diary":
					if action=="prev" and diary>selected*BOOK.STEPS:diary-=1
					if action=="forward" and diary+1<selected*BOOK.STEPS+completed(selected):diary+=1
				"ending":
					if action=="repeat":view="confirm"
				"confirm":
					if action=="again" and finished():
						var high_water:=paid
						var page:=return_page
						fresh()
						paid=high_water
						return_page=page
						_prepare()
						_show_page()
	return true

func draw(h):
	reader.draw(h,self)
