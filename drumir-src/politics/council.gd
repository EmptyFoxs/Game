extends RefCounted

# A separate, per-hero political timeline. Book chapters supply decisions,
# not a forced replay of canonical territorial outcomes.
const LINES=[
	["Дети Ночи","Полумесяц","Стражи Первохрама зовут под знамёна союзников. Врагов у святилища хватает, а у каждого защитника своя причина стоять до конца."],
	["Ветераны","Башня","Ветераны не бросают своих. В их отрядах служат разведчики и закалённые боями воины. Приказы командования здесь привыкли выполнять точно."],
	["Лесные Коты","Лапа","За толстыми стенами у Котов лежит немало золота. Соседи помнят пленников в их замках. Реши сам, стоит ли доверять их печати."],
	["Золотая Сеть","Кольцо","Купцы контролируют торговые пути и держат на жалованье целые армии. Осада для них начинается с переговоров о цене провианта."],
	["Рудокопы","Молот","В шахтах умеют работать вместе и помнят старые обиды. Рудокопы готовы платить за ценное заклинание и сами умеют постоять за рудник."],
	["Несущие Свет","Солнце","Паладины сражаются в Планах Страха и заключают союзы ради доступа к редким землям. Порой за блеском лат трудно разглядеть их расчёт."],
	["Кимхэ","Кристалл","Укрепив родовой замок, Кимхэ двинулись в Инферно за древними сокровищами. Им нужны воины, готовые идти туда, откуда мало кто вернулся."],
	["Шуйфонг","Змея","На Фронтире эта триада заставляла пленников добывать ресурсы. Её ударные отряды умеют держать строй. Многие соседи требуют расплаты."]]
const COLORS=[Color("b898fa"),Color("7ccde8"),Color("e8936d"),Color("f9d263"),Color("d4b28b"),Color("edece5"),Color("6fe0b0"),Color("ef6d7f")]
const INITIAL=[5,1,1,0,2,2,0,7,2,3,7,1,4,4,3,0,5,5,0,0,0,3,4,6,6,1,3,1,2,4,6,5,2,7,6,7]
const TASKS=[
	["Тракт под охраной","kill",3,"Победи трёх врагов в выбранном регионе."],
	["Припасы для отряда","gather",3,"Собери три находки на местности."],
	["Помощь горожанам","contract",1,"Сдай поручение с городской доски в указанном регионе."],
	["Походная кузница","craft",2,"Изготовь два изделия в местной мастерской."],
	["Тайны подземелья","secret",1,"Открой тайный проход в местном подземелье."],
	["Судьба крепости","siege",1,"Выиграй осаду или оборону в указанном регионе."]]
const PROJECTS=[
	["Военный двор","Каждая ступень усиливает гарнизоны клана на один отряд. Предел силы — пять."],
	["Гостиный двор","Скупщики на своих землях платят за изделие ещё по одной монете за ступень."],
	["Лазарет","После победы в осаде на своих землях восстанавливается ещё по 10% города за ступень."]]
const PERIOD=210.
const CUSTOM=8
var g
var w
var page_ui=preload("res://politics/panel.gd").new()
var flag=preload("res://politics/banner.gd").new()
var arsenal=preload("res://politics/quartermaster31.gd").new()
var keyboard
var member:=-1
var house:=""
var sigil:=0
var dye:=0
var owners:=[]
var guard:=[]
var damage:=[]
var danger:=[]
var respect:=[]
var treaties:=[]
var influence:=[]
var projects:=[]
var news:=[]
var task:={}
var turn:=0
var elapsed:=0.
var previous:=""
var tab:=0
var area:=0
var envoy:=0
var project:=0
var quest:=0
var zoom:=false
var draft:=""
var draft_color:=0
var draft_seal:=0
var message:=""
var warning:=false
var confirmation:=""
var _near:=-1
var _refresh:=0.

func setup(game):
	g=game
	w=g.wild
	fresh()

func fresh():
	if keyboard!=null and keyboard.active:keyboard.cancel()
	flag.clear()
	arsenal.fresh()
	_near=-1
	member=-1
	house=""
	dye=0
	sigil=0
	turn=0
	elapsed=0.
	owners=INITIAL.duplicate()
	guard=[]
	damage=[]
	danger=[]
	for i in w.count():
		guard.append(1+mini(3,w.tier(i)/10))
		damage.append(0)
		danger.append(2 if i in [7,18,28] else 0)
	respect=[0,0,-1,0,0,0,0,-2,0]
	treaties=[0,0,0,0,0,0,0,0,0]
	influence=[0,0,0,0,0,0,0,0,0]
	projects=[]
	projects.resize(27)
	projects.fill(0)
	task={}
	news=[]
	previous=""
	confirmation=""
	message=""
	draft=""
	zoom=false

func write(cfg):
	arsenal.write(cfg)
	for key in ["member","house","sigil","dye","owners","guard","damage","danger","respect","treaties","influence","projects","news","task","elapsed","turn"]:
		var x=get(key)
		cfg.set_value("council",key,x.duplicate(true) if x is Array or x is Dictionary else x)

func _values(cfg,key:String,lo:int,hi:int):
	var src=cfg.get_value("council",key,[])
	if not src is Array:return
	var target:Array=get(key)
	for i in mini(src.size(),target.size()):
		if src[i] is int and src[i]>=lo and src[i]<=hi:target[i]=src[i]

func read_save(cfg):
	fresh()
	if not cfg.has_section("council"):return
	var name_value=cfg.get_value("council","house","")
	if name_value is String:house=g.build.clean_name(name_value)
	for key in ["member","sigil","dye","turn"]:
		var value=cfg.get_value("council",key,get(key))
		if value is int:set(key,value)
	if member<0 or member>=count():member=-1
	sigil=clampi(sigil,0,7)
	dye=clampi(dye,0,7)
	turn=clampi(turn,0,10000000)
	var seconds=cfg.get_value("council","elapsed",0.)
	if typeof(seconds) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(seconds)):elapsed=clampf(seconds,0.,PERIOD)
	_values(cfg,"owners",0,count()-1)
	_values(cfg,"guard",1,5)
	_values(cfg,"damage",0,100)
	_values(cfg,"danger",0,3)
	_values(cfg,"respect",-9,9)
	_values(cfg,"treaties",-1,1)
	_values(cfg,"influence",0,1000000)
	_values(cfg,"projects",0,3)
	arsenal.read_save(cfg,self)
	var history=cfg.get_value("council","news",[])
	if history is Array:
		for line in history:
			if line is String and news.size()<8:news.append(line.left(180))
	var active=cfg.get_value("council","task",{})
	if active is Dictionary and member>=0 and active.get("kind") is int and active.get("area") is int and active.get("done") is int:
		if active.kind>=0 and active.kind<TASKS.size() and _valid(active.area):
			task={"kind":active.kind,"area":active.area,"done":clampi(active.done,0,TASKS[active.kind][2])}

func _valid(i:int)->bool:return i>=0 and i<owners.size()
func count()->int:return 8 if house.is_empty() else 9
func owner(i:int)->int:return owners[i] if _valid(i) else -1
func clan(id:int)->String:
	if id==CUSTOM and not house.is_empty():return house
	return LINES[id][0] if id>=0 and id<8 else "Без клана"
func emblem(id:int)->int:return sigil if id==CUSTOM else clampi(id,0,7)
func color(id:int)->Color:return COLORS[dye if id==CUSTOM else clampi(id,0,7)]
func rank(id:int,n:int)->int:return projects[id*3+n] if id>=0 and id<count() else 0
func allied(i:int)->bool:
	var id:=owner(i)
	return id>=0 and (id==member or treaties[id]==1)
func power(i:int)->int:
	if not _valid(i):return 1
	return clampi(guard[i]+rank(owner(i),0)+g.lands21.strength(i)+arsenal.power(self,i)-damage[i]/40,1,5)
func attacker(i:int)->int:
	var chosen:=-1
	var best:=INF
	for j in w.count():
		if owner(i)==owner(j) or allied(j):continue
		var distance:float=w.center(i).distance_to(w.center(j))
		if treaties[owner(j)]<0:distance*=.32
		if distance<best:
			chosen=owner(j)
			best=distance
	if chosen<0:
		for candidate in 8:
			if candidate!=owner(i) and candidate!=member:return candidate
	return chosen

func presentation(i:int)->Dictionary:
	var id:=owner(i)
	return {"siege":_valid(i) and danger[i]>=2,"clan":clan(id),"color":color(id),"damage":damage[i] if _valid(i) else 0,"owner":id,"emblem":emblem(id),"development":g.lands21.used(i),"buildings":g.lands21.buildings(i)}
func subsidy(i:int)->int:
	if not _valid(i):return 0
	var id:=owner(i)
	var result:int=rank(id,1)+2 if id==member else treaties[id]
	return result-int(danger[i]>=2)-damage[i]/50+g.lands21.subsidy(i)
func tariff(i:int)->int:
	if not _valid(i):return 0
	return int(danger[i]>=2)+damage[i]/40+int(treaties[owner(i)]==-1)-int(allied(i))+g.lands21.duty(i)+arsenal.tariff(self,i)
func rumor(i:int)->String:
	if not _valid(i):return ""
	if i==g.trail.marsh32.REGION and g.trail.marsh32.outcome>=0 and danger[i]<2:
		return g.trail.marsh32.afterward()
	if i==g.trail.forge32.REGION and g.trail.forge32.outcome>=0 and danger[i]<2:
		return g.trail.forge32.afterward()
	if i==g.trail.frost32.REGION and g.trail.frost32.outcome>=0 and danger[i]<2:
		return g.trail.frost32.afterward()
	if g.lands21.resistance(i)>0:return "В городе действует подполье. Связь через «Поселения» → «Служба»."
	if g.realm.agent==i and danger[i]>=1:return "Дозор: к тракту подходит клан «%s». Разведка задержит обстрел."%clan(attacker(i))
	if treaties[owner(i)]==1 and respect[owner(i)]<=-1:
		return "Послы грозят разорвать союз. Дар улучшит отношения, помощь укрепит снабжение."
	var current:String=g.world26.compact_news(i)
	if not current.is_empty() and danger[i]<2 and damage[i]<30:return current
	if danger[i]>=2:return "На дороге видели разведку. "+clan(attacker(i))+" собирают войско."
	if damage[i]>=30:return "После боёв подвоз задерживается. За ночлег просят больше."
	if allied(i):return "Наши знамёна у ворот. Союзникам уступают в цене за ночлег."
	return "За стены здесь отвечает клан «%s»."%clan(owner(i))
func _relation(id:int,delta:int):
	respect[id]=clampi(respect[id]+delta,-9,9)
	if respect[id]>-3 or id==member:return
	var broke_pact:bool=treaties[id]==1
	treaties[id]=-1
	if broke_pact:
		for i in w.count():
			if owner(i)!=id:continue
			g.realm._shift(i,-1)
			_mark(i)
		_news("Клан «%s» нарушил союз. На тракте остановлены союзные грузы."%clan(id))
func _news(txt:String):
	news.push_front(txt)
	if news.size()>8:news.pop_back()
func _mark(i:int):
	_refresh=0.
	_near=-1
	if g.locals.active and g.locals.region==i and g.locals.streets!=null and g.locals.streets.has_method("present"):
		g.locals.streets.present(presentation(i))
func _earn(points:int):
	if member>=0:influence[member]+=points

func change(i:int,good:bool,reason:String):
	if not _valid(i) or not g.has_save:return
	var id:=owner(i)
	_relation(id,2 if good else -1)
	if good:
		damage[i]=maxi(0,damage[i]-20)
		danger[i]=maxi(0,danger[i]-1)
		guard[i]=mini(5,guard[i]+1)
	else:
		var rival:=attacker(i)
		_relation(rival,1)
		guard[i]=maxi(1,guard[i]-1)
		danger[i]=mini(3,danger[i]+1)
	_earn(1)
	var consequence:="укреплена стража, отношения +2" if good else "стража отступила, соперники получили поддержку"
	_news("%s · %s — %s"%[w.hub_name(i),reason.left(48),consequence])
	_mark(i)

func siege_result(i:int,won:bool,defense:bool):
	if not _valid(i) or not g.has_save:return
	var old:=owner(i)
	var rival:=attacker(i)
	if defense:
		if not won:
			owners[i]=rival
			if treaties[rival]>0:treaties[rival]=0
		_relation(old,2 if won else -1)
	else:
		if won:owners[i]=member if member>=0 else rival
		if old!=member:
			treaties[old]=-1
			_relation(old,-3)
	if won:
		_earn(4)
		_relation(owner(i),2)
	guard[i]=3 if defense and won else 1
	damage[i]=clampi(damage[i]+(20 if won else 45)-(10*rank(owner(i),2) if won else 0),0,100)
	if defense and not won:g.watch.loss(i)
	danger[i]=0 if won else 1
	var outcome:="Удержали крепость" if defense else "Штурм отражён"
	if owner(i)!=old:outcome="Смена власти"
	_news("%s · %s. Владелец — %s. Разрушения %d%%."%[w.hub_name(i),outcome,clan(owner(i)),damage[i]])
	arsenal.siege(self,i,defense,owner(i)!=old)
	g.lands21.aftermath(i,won,defense,owner(i)!=old,old)
	g.realm.blockade(i,owner(i)!=old)
	if won:signal_event("siege",i,"victory")
	_mark(i)

func signal_event(kind:String,i:int,_detail:String=""):
	if not g.has_save or not _valid(i):return
	g.lands21.event(kind,i)
	if kind=="contract":
		_relation(owner(i),1)
		damage[i]=maxi(0,damage[i]-5)
		_earn(1)
		_mark(i)
	if task.is_empty() or i!=task.area or kind!=TASKS[task.kind][1] or ready():return
	task.done+=1
	if ready():g.note("Приказ выполнен · Совет кланов",2.5)

func ready()->bool:return not task.is_empty() and task.done>=TASKS[task.kind][2]
func _front():
	# Time only passes in play. First a warning, then a siege, then a battle.
	var origin:int=(turn/3*13+28)%w.count()
	var i:=origin
	for offset in w.count():
		var candidate:=posmod(origin+offset,w.count())
		if danger[candidate]>danger[i]:i=candidate
	var incumbent:=owner(i)
	turn+=1
	danger[i]=mini(3,danger[i]+1)
	var rival:=attacker(i)
	var text:="Дозор заметил знамёна клана «%s»."%clan(rival)
	if danger[i]==2:text="Войско клана «%s» осадило стены."%clan(rival)
	if danger[i]>=3:
		if power(i)>=3:
			guard[i]=maxi(1,guard[i]-1)
			text="Гарнизон удержал город, но понёс потери."
		else:
			owners[i]=rival
			guard[i]=2
			text="Ворота пали. Теперь правит клан «%s»."%clan(rival)
		damage[i]=mini(100,damage[i]+20)
		if owner(i)!=incumbent:g.watch.loss(i)
		arsenal.siege(self,i,true,owner(i)!=incumbent)
		g.lands21.aftermath(i,false,true,owner(i)!=incumbent,incumbent)
		danger[i]=0
	g.realm.turn_tick(i,owner(i)!=incumbent)
	_news(w.hub_name(i)+" · "+text)
	_mark(i)
	g.note(news[0],3.)
	g.save_game()

func tick(dt:float):
	if not g.has_save or not g.page.is_empty() or g.hp<=0 or dt<=0.:return
	g.lands21.tick(dt)
	elapsed+=dt
	if elapsed>=PERIOD:
		elapsed=fmod(elapsed,PERIOD)
		_front()
	if not w.active:
		_near=-1
		return
	_refresh-=dt
	if _refresh>0.:return
	_refresh=.4
	var i:int=w.region(w.pos())
	if w.pos().distance_squared_to(w.center(i))>45.*45.:
		if _near>=0:flag.clear()
		_near=-1
		return
	if i!=_near or not flag.attached(w.root):
		_near=i
		flag.place(w.root,w.center(i)+g.locals.DOOR,presentation(i))

func open():
	if not g.has_save:return
	if g.page!="politics":previous=g.page if g.page in ["life","district"] else ""
	area=g.locals.area()
	envoy=owner(area)
	tab=0
	project=0
	quest=task.kind if not task.is_empty() else 0
	draft=house if house!="" else "Дом "+g.build.hero_name
	draft=g.build.clean_name(draft)
	draft_color=dye
	draft_seal=sigil
	_notice("")
	w.stop_walk()
	g.panel("politics")

func back():
	if keyboard!=null and keyboard.active:
		keyboard.cancel()
		return
	if confirmation!="":
		_notice("")
		return
	if tab==5:
		tab=2
		_notice("")
		return
	g.panel(previous)
	previous=""

func _arrange_keyboard():
	if keyboard!=null and keyboard.active:
		keyboard.field.visible=g.hud.size.x>=g.hud.size.y
		keyboard.arrange()

func _named(value:String):
	draft=value
	_notice("")

func draw(h):
	if keyboard!=null and keyboard.active:
		keyboard.arrange()
		keyboard.draw()
		var p:Vector2=(h.size*.5).round()+Vector2(-533,-280)
		h.draw_rect(Rect2(p-Vector2(4,28),Vector2(450,56)),Color("191713"))
		h.words("Название клана",p,40,h.IVORY,h.TITLE,0.)
		return
	page_ui.paint(h,self)

func _notice(txt:String,bad:=false):
	confirmation=""
	message=txt
	warning=bad
	g.hud.queue_redraw()
func _save(txt:String):
	_notice(txt)
	g.sound.play("loot")
	g.save_game()
func _pay(amount:int)->bool:
	if g.town.data.silver<amount:
		_notice("Не хватает серебра. Нужно ещё %d."%(amount-g.town.data.silver),true)
		return false
	g.town.data.silver-=amount
	return true

func join_fee()->int:return 10 if member>=0 else 0
func develop_fee()->int:return 3+rank(member,project)*3
func change_clan(next:int):
	if member>=0 and member!=next:
		_relation(member,-1)
		treaties.fill(0)
	member=next
	treaties[next]=0
	respect[next]=maxi(1,respect[next])
	task={}
	_mark(area)

func command(cmd:String)->bool:
	if g.page!="politics" or not g.has_save:return false
	if keyboard!=null and keyboard.active:
		if cmd.begins_with("nk:"):keyboard.press(cmd)
		return true
	if not cmd.begins_with("pol_"):return false
	var a:=cmd.substr(4)
	if a=="back":
		back()
		return true
	var fields:=a.split("_")
	var was:=confirmation
	_notice("")
	if fields.size()==2 and fields[1].is_valid_int():
		var n:=int(fields[1])
		match fields[0]:
			"tab":
				if n>=0 and n<=4:tab=n
			"loc":
				if _valid(n) and tab==0:area=n
			"envoy":
				if n>=0 and n<8 and tab==1:envoy=n
			"work":
				if n>=0 and n<3 and tab==2:project=n
			"job":
				if n>=0 and n<TASKS.size() and tab==3 and task.is_empty():quest=n
			"seal":
				if n>=0 and n<8 and tab==5:draft_seal=n
			"color":
				if n>=0 and n<8 and tab==5:draft_color=n
		return true
	var options:Array=buttons()
	for option in options:
		if a!=option[0]:continue
		if option.size()>2 and was!=a:
			confirmation=a
			message=option[2]
			warning=true
			return true
		_act(a)
		break
	return true

func buttons()->Array:
	var own:bool=member>=0 and owner(area)==member
	var out:=[]
	match tab:
		0:
			out=[["prev","‹"],["next","›"],["zoom","Обзор" if zoom else "Ближе"],["here","Здесь"],["pin","Отметка"]]
			out.append(["battle","Оборона" if allied(area) else "Штурм","Начать сражение за "+w.hub_name(area)+"?"])
			if allied(area):
				out.append(["reinforce","Стража · 8"])
			else:out.append(["envoys","Посольство"])
			if damage[area]>0:out.append(["repair","Ремонт · 6"])
			if not own and member>=0 and treaties[owner(area)]==1:out.append(["claim","Протекторат","Передать город за 8 влияния? Союз завершится."])
		1:
			if envoy!=member:
				out.append(["join","Вступить" if member<0 else "Перейти · 10","Сменить клан? Прежние договоры и приказы будут отменены."] if member>=0 else ["join","Вступить"])
				out.append(["gift","Дар · 6"])
				if treaties[envoy]<0:out.append(["truce","Мир · 10"])
				elif treaties[envoy]==0:out.append(["ally","Союз"])
				if treaties[envoy]>=0:out.append(["war","Война","Разорвать договоры и объявить войну?"])
			else:out.append(["mine","К развитию"])
		2:
			if member>=0:out.append(["upgrade","Улучшить"])
			if member!=CUSTOM:
				out.append(["found","Основать клан"] if house=="" else ["rejoin","Свой клан","Вернуться в свой клан? Договоры и приказы будут отменены."])
			else:out.append(["found","Изменить знамя"])
			if member>=0:out.append(["leave","Покинуть","Уйти? Договоры и приказ будут отменены. Владения останутся у клана."])
		3:
			if member<0:out.append(["envoys","Вступить в клан"])
			elif task.is_empty():out.append(["take","Принять"])
			elif ready():out.append(["collect","Награда"])
			else:out.append(["track","На карте"])
			if not task.is_empty():out.append(["drop","Отказаться","Отказаться от текущего приказа?"])
		4:out.append(["front","К очагу войны"])
		5:
			out=[["name","Название"],["create","Основать · 20" if house=="" else "Сохранить","Подтвердить знамя и название? При основании прежние договоры и приказ будут отменены."]]
	return out

func _act(a:String):
	var id:=owner(area)
	match a:
		"here":area=g.locals.area()
		"prev","next":area=posmod(area+(-1 if a=="prev" else 1),w.count())
		"zoom":zoom=not zoom
		"pin":
			w.waypoint=w.center(area)
			_save("Цель отмечена в атласе · "+w.hub_name(area))
		"envoys":
			tab=1
			envoy=mini(id,7)
		"mine":tab=2
		"front":
			tab=0
			for i in w.count():
				if danger[i]>=2:
					area=i
					break
		"battle":g.start_siege(area,allied(area))
		"reinforce":
			if power(area)>=5 or guard[area]>=5:
				_notice("Гарнизон укомплектован. Повреждённым стенам поможет ремонт.",true)
				return
			if not _pay(8):return
			guard[area]+=1
			danger[area]=maxi(0,danger[area]-1)
			_mark(area)
			_save("К гарнизону присоединился ещё один отряд.")
		"repair":
			if not _pay(6):return
			damage[area]=maxi(0,damage[area]-25)
			_relation(id,1)
			_mark(area)
			_save("Восстановлены стены. Отношения с кланом улучшились.")
		"claim":
			if influence[member]<8:
				_notice("Для мирной передачи города требуется 8 влияния.",true)
				return
			influence[member]-=8
			owners[area]=member
			arsenal.siege(self,area,false,true)
			g.lands21.change_occupation(area,id)
			treaties[id]=0
			_news(w.hub_name(area)+" · Власть мирно перешла к клану «"+clan(member)+"».")
			_mark(area)
			_save(news[0])
		"gift":
			if not _pay(6):return
			_relation(envoy,2)
			_save("Послы приняли дар. Расположение клана выросло.")
		"war","truce","ally":
			if a=="ally" and respect[envoy]<3:
				_notice("Для союза требуется расположение +3. Пришли дар или помоги на местах.",true)
				return
			if a=="truce" and not _pay(10):return
			treaties[envoy]={"war":-1,"truce":0,"ally":1}[a]
			if a=="war":respect[envoy]=mini(respect[envoy],-3)
			if a=="truce":respect[envoy]=0
			for i in w.count():
				if owner(i)==envoy:
					danger[i]=mini(3,danger[i]+1) if a=="war" else maxi(0,danger[i]-1)
					_mark(i)
			_news(clan(envoy)+" · "+{"war":"Объявлена война.","truce":"Подписано перемирие.","ally":"Союзники открыли ворота."}[a])
			_save(news[0])
		"join","rejoin":
			if a=="join" and (treaties[envoy]<0 or respect[envoy]<-1):
				_notice("Сначала добейся мира и расположения не ниже −1.",true)
				return
			if not _pay(join_fee() if a=="join" else 0):return
			change_clan(envoy if a=="join" else CUSTOM)
			tab=2
			_save("Теперь ты под знаменем клана «"+clan(member)+"».")
		"leave":
			_relation(member,-1)
			member=-1
			task={}
			treaties.fill(0)
			_save("Ты покинул клан.")
		"found":tab=5
		"name":
			if keyboard==null:
				keyboard=preload("res://profiles/keyboard.gd").new()
				keyboard.setup(g.hud)
				g.hud.resized.connect(_arrange_keyboard)
				keyboard.field.placeholder_text="Название клана"
			keyboard.open(draft,_named)
		"create":
			draft=g.build.clean_name(draft)
			if draft.is_empty():return
			for i in 8:
				if clan(i).to_lower()==draft.to_lower():
					_notice("Клан с таким названием уже существует.",true)
					return
			if house=="" and not _pay(20):return
			house=draft
			sigil=draft_seal
			dye=draft_color
			if member!=CUSTOM:change_clan(CUSTOM)
			tab=2
			_mark(g.locals.area())
			_save("Утверждено знамя клана «"+house+"».")
		"upgrade":
			if rank(member,project)>=3:
				_notice("Этот двор уже достиг высшей ступени.",true)
				return
			if influence[member]<develop_fee():
				_notice("Не хватает влияния. Выполняй приказы и городские поручения.",true)
				return
			influence[member]-=develop_fee()
			projects[member*3+project]+=1
			_save("Улучшение действует во всех владениях клана.")
		"take":
			task={"kind":quest,"done":0,"area":area}
			_save("Новый приказ · "+w.hub_name(area))
		"drop":
			task={}
			_save("Приказ отменён.")
		"track":
			area=task.area
			w.waypoint=w.center(area)
			tab=0
			_save("Отметка добавлена в атлас.")
		"collect":
			_earn(3)
			_relation(member,1)
			task={}
			w.gain(18,12,[])
			_notice("Приказ выполнен · +3 влияния · +12 серебра · +18 опыта")
