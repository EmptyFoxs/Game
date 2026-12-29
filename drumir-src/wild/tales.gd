extends RefCounted

# Город без имени. Каждый узел живёт в мире, шаги ветвей независимы.
const Smoke = preload("res://wild/tales/smoke34.gd")
const Voyage = preload("res://wild/tales/voyage.gd")
const Pages = preload("res://wild/tales/pages.gd")
const TalePanel = preload("res://wild/tales/panel.gd")
# id, land, local x/z, visual, label, character
const LOCATIONS = [
	["post",0,3,3,"npc","Рада","merchant"],
	["axle",4,32,-8,"chest","Перевёрнутый фургон",""],
	["run",4,-16,-31,"npc","Беглый писец","herald"],
	["pump",1,-30,3,"gate","Рудничный шлюз",""],
	["guard",2,-36,4,"npc","Десятник Орт","guard"],
	["judge",3,3,3,"npc","Судья Ильва","priest"],
	["fire",5,26,12,"npc","Сигнальщик Дым","guard"],
	["pine",6,-30,21,"lamp","Сосновый огонь",""],
	["oak",6,-12,39,"lamp","Дубовый огонь",""],
	["ash",6,6,25,"lamp","Ясеневый огонь",""],
	["wind",7,-24,-8,"npc","Звонарь Гонт","gravekeeper"],
	["note0",7,-35,-16,"rune","Низкий голос",""],
	["note1",7,-25,-30,"rune","Высокий голос",""],
	["note2",7,-10,-22,"rune","Шёпот",""],
	["bark",8,15,-26,"npc","Смотрительница Вей","priest"],
	["salt",9,12,-36,"npc","Лоцман Яр","citizen"],
	["metal",10,-31,10,"npc","Литейщик Мель","smith"],
	["cold",11,-33,1,"lamp","Угасшая жаровня",""],
	["shelter",11,-16,-29,"lamp","Сухое укрытие",""],
	["iron",11,12,-35,"lamp","Железный навес",""],
	["bell",11,35,-32,"gate","Колокол забвения",""],
	["wharf",14,3,3,"npc","Шкипер Ждан","herald"],
	["cave",13,-17,27,"rune","Голос скалы",""],
	["mine",12,3,3,"npc","Мастер Грей","smith"],
	["moon",15,3,3,"npc","Беглянка Сойка","merchant"],
	["base",16,24,-14,"chest","Первый кирпич",""],
	["whisper",17,-21,23,"npc","Страж без тени","guard"],
	["font",18,-25,-12,"rune","Пустая купель",""],
	["mast",19,9,25,"npc","Последний вахтенный","gravekeeper"],
	["time",20,-8,-24,"chest","Часы Хроноса",""],
	# Optional discoveries stay available irrespective of plot order.
	["flute",0,-28,-14,"chest","Резная дудочка",""],
	["fossil",1,35,-20,"rune","След великана",""],
	["east",2,3,3,"npc","Извозчица Лея","merchant"],
	["black",3,-23,27,"chest","Чёрная касса",""],
	["stones",5,-26,20,"rune","Камень корней",""],
	["well",8,-21,14,"npc","Слепой углежог","smith"],
	["cup",10,17,-22,"chest","Тигель",""],
]
const EXTRAS = ["flute","fossil","east","black","stones","well","cup","moon","base","whisper","font","mast","time"]
const TRACKS = ["Сигнальный дым","Голос леса","Соляная лоция","Имя на борту"]
const NODES = [["fire","pine","ash","oak"],["wind","note0","note1","note2","bark"],["salt","salt"],["wharf","cave","mine"]]
const ACTS = ["post","axle","run","pump","guard","judge","threads","metal","cold","bell","home"]
const EMPTY = [0,0,0,0,0,0]
const MILESTONE = {
	"post":"Письмо без адреса", "axle":"Кого спасать?", "run":"Догнать писца", "pump":"Шлюз под холмом",
	"guard":"Ложный караул", "judge":"Суд над мёртвыми", "metal":"Обратная отливка",
	"cold":"Тепло в ладонях", "bell":"Право на имя", "home":"После звона"
}
const ENDINGS = ["","Вольные имена","Цена дороги","Двенадцать хранителей"]
var w
var g
var revision:=0
var act:="post"
var steps:=[0,0,0,0]
var path:=0
var facts:={}
var side:={}
var outcome:=0
var vessels:=[0,0]
var race:=0.
var heat:=-1.
var stop:=0
var hold:=0.
var bell_clock:=0.
var here:=""
var before:=""
var hint:=""
var voyage:=Voyage.new()
var book:=Pages.new()
var panel:=TalePanel.new()
var anchors:={}
var zones:={}
var speakers:={}
var built:Array=[]
var beat_started:=0
var strikes:=0

func fresh():
	voyage=Voyage.new()
	act="post"
	steps=[0,0,0,0]
	path=0
	facts={}
	side={}
	outcome=0
	vessels=[0,0]
	race=0.
	heat=-1.
	stop=0
	hold=0.
	bell_clock=0.
	here=""
	hint=""
	before=""
	strikes=0
	revision+=1

func read_save(cfg):
	fresh()
	voyage.read_save(cfg)
	if not cfg.has_section("voices"):return
	var record=cfg.get_value("voices","story",{})
	if not record is Dictionary:return
	if record.get("act","") in ACTS:act=record.act
	var saved=record.get("steps",[])
	if saved is Array and saved.size()==4:
		for i in 4:steps[i]=clampi(int(saved[i]),0,NODES[i].size())
	facts=record.get("facts",{}).duplicate() if record.get("facts",{}) is Dictionary else {}
	side=record.get("side",{}).duplicate() if record.get("side",{}) is Dictionary else {}
	path=clampi(int(record.get("path",0)),0,3)
	outcome=clampi(int(record.get("outcome",0)),0,3)
	vessels=[clampi(int(record.get("small",0)),0,3),clampi(int(record.get("big",0)),0,5)]
	race=clampf(float(record.get("race",0.)),0.,42.)
	heat=clampf(float(record.get("heat",-1.)),-1.,40.)
	stop=clampi(int(record.get("stop",0)),0,2)
	strikes=clampi(int(record.get("strikes",0)),0,3)
	_adjust()

func write(cfg):
	voyage.write(cfg)
	cfg.set_value("voices","story",{"act":act,"steps":steps.duplicate(),"facts":facts.duplicate(),"side":side.duplicate(),
		"path":path,"outcome":outcome,"small":vessels[0],"big":vessels[1],"race":race,
		"heat":heat,"stop":stop,"strikes":strikes})

func sites()->Array:
	if built.is_empty():
		for row in LOCATIONS+voyage.locations():
			var p:Vector2=w.center(row[1])+Vector2(row[2],row[3])
			anchors[row[0]]=p
			zones[row[0]]=row[1]
			if row[4]=="npc":speakers[row[0]]=row[5]
			built.append({"key":"t_"+row[0],"pos":p,"kind":row[4],"title":row[5],"model":row[6]})
	return built

func point(key:String)->Vector2:
	if built.is_empty():sites()
	return anchors[key]

func land(key:String)->String:
	if built.is_empty():sites()
	return w.hub_name(zones.get(key,0))

func done(i:int)->bool:
	return steps[i]>=NODES[i].size()

func _adjust():
	if act!="threads":return
	if done(0) and done(1) and done(2) and done(3):
		act="metal"
		return
	for i in 4:
		if not done(path):return
		path=(path+1)%4

func _key()->String:
	if act=="threads":return NODES[path][steps[path]]
	if act=="cold" and heat>0:return ["shelter","iron","bell"][stop]
	if act=="home":return "post"
	return act

func _thread(site:String)->int:
	for i in 4:
		if site in NODES[i]:return i
	return -1

func _exists(key:String)->bool:
	if voyage.owns(key):return voyage.active(key)
	if key in EXTRAS:return not side.has(key)
	if act=="threads":
		var i:=_thread(key)
		if i<0 or done(i):return false
		if i==0 and steps[0]>0:return key in ["pine","ash","oak"]
		return NODES[i][steps[i]]==key
	if act=="cold" and heat>0:return key in ["shelter","iron","bell"]
	return key==_key()

func optional(key:String)->bool:
	return key.trim_prefix("t_") in EXTRAS

func active(key:String)->bool:
	return key.begins_with("t_") and _exists(key.substr(2))

func lit(i:int)->bool:return voyage.lit(i)
func guardian_down(i:int):voyage.guardian_down(self,i)

func target()->Variant:
	if voyage.selected:return voyage.target(self)
	return land_target()

func land_target()->Variant:
	if act=="home":return null
	return point(_key())

func label()->String:
	if voyage.selected:return voyage.label()
	return land_label()

func land_label()->String:
	return TRACKS[path] if act=="threads" else MILESTONE[act]

func brief()->String:
	if voyage.selected:return voyage.brief(self)
	return land_brief()

func land_brief()->String:
	match act:
		"post":return "Поговори с Радой"
		"axle":return "Осмотри разбитый фургон"
		"run":return "Перехвати писца  ·  %d с"%ceili(race)
		"pump":return "Отведи воду из штольни"
		"guard":return "Разоблачи десятника" if not facts.has("riot") else "Отбей нападение  ·  %d/2"%mini(2,facts.riot)
		"judge":return "Приведи свидетеля к судье" if facts.has("boy") else "Узнай правду у судьи"
		"threads":
			if path==0 and Smoke.watching(self):return ["Найди сигнальщика","Разыщи отклик у сосны","Повтори сигнал у ясеня","Направь дозор у дуба"][steps[0]]
			if path==0:return ["Найди сигнальщика","Подожги сосновый огонь","Подожги ясеневый огонь","Подожги дубовый огонь"][steps[0]]
			if path==1:
				if steps[1]==0:return "Найди звонаря Гонта"
				if steps[1]==4:return "Встреться со смотрительницей"
				return "Слушай  ·  %d/3  ·  %d%%"%[steps[1]-1,int(hold*50.)]
			if path==3:return ["Найди шкипера","Заговори со скалой","Найди мастера рудников"][steps[3]]
			if steps[2]==0:return "Уговори лоцмана"
			return "Соляная охота  ·  %d/2"%mini(2,facts.get("claws",0))
		"metal":return "Отлей новый язык колокола"
		"cold":
			if heat<0:return "Добудь живой уголь"
			return "Уголь  ·  %d с  ·  %s"%[ceili(heat),["Укрытие","Навес","Колокол"][stop]]
		"bell":return "Победи вожака у колокола" if facts.has("duel") and not facts.has("won") else "Реши судьбу города"
		_:return ENDINGS[outcome]

func detail()->String:
	if voyage.selected:return voyage.detail(self)
	return land_detail()

func land_detail()->String:
	match act:
		"post":return "У заставы ждёт посыльная с письмом без адреса."
		"axle":return "На фургоне у кромки леса висит такая же синяя печать."
		"run":return "Догони писца. Если опоздаешь, его записи сгорят."
		"pump":return "Сбрось давление шлюза до четырёх мер. Можно укрепить его рудой."
		"guard":return "Здесь солдатам выдали деньги мёртвых. Найди поддельную печать."
		"judge":return "Судья Ильва хранит список тех, кто ещё помнит город."
		"threads":
			if path==0 and Smoke.watching(self):return ["Найди Дыма.","Поймай три вспышки среди окон у сосны.","Передай отклик детей ясеневым фонарём.","У дуба дождись ответа дозора."][steps[0]]
			if path==0:return "Узнай порядок огней у Дыма." if steps[0]==0 else "Зажигай по порядку. Сосна, ясень, дуб."
			if path==1:return "Послушай звонаря, он бережёт последнюю ноту." if steps[1]==0 else ("Отдай песню смотрительнице." if steps[1]==4 else "Замри у камня на две секунды. Не бей и не перекатывайся.")
			if path==3:return ["Расспроси Ждана о погибшем судне.","Вспомни цифры на борту шхуны. Восемь, три, один.","Ждан попросил выковать табличку с именем корабля."][steps[3]]
			return "Принеси кристаллы или выследи двух крабов в топях."
		"metal":return "Попадай молотом в светлую полосу. Есть и холодная ковка."
		"cold":return "Жаровни восстанавливают жар. Согрей колокол живым углём."
		"bell":return "Поговори с хранителями через бронзу. Решение навсегда."
		_:return "Судьба города решена. У Рады можно перечитать развязку."

func _stamp(_clear_pin:=true):
	revision+=1
	# Keep the player’s independent map pin when changing journal tabs.
	g.save_game()

func _award(xp:int,silver:int,loot:Array,text:String):
	revision+=1
	if g.page=="tale":back()
	xp=g.town.Growth.side_reward(xp)
	w.gain(xp,silver,loot.duplicate())
	g.sound.play("reply")
	g.note(text+"   ·   +%d опыта"%xp,3.8)

func _advance(to:String,xp:int,silver:int,loot:Array,text:String):
	act=to
	_adjust()
	_award(xp,silver,loot,text)

func _part(i:int,n:int,xp:int,loot:Array,text:String):
	path=i
	steps[i]=n
	_adjust()
	hold=0.
	_award(xp,12,loot,text)

func _ambush(key:String,roles:Array):
	w.ambush(point(key),roles)

func _fight_line(success:String,reward:int):
	facts["innocent"]=success
	_advance("judge",reward,15,[2,0,2,0,0,0],"Улика у тебя. Судья ждёт")

func kills(region:int,role:String,boss:bool,story:=true):
	# A wandering party or a nearby den must never clear a scripted encounter.
	if not story and outcome==0:return
	if act=="guard" and region==2 and facts.has("riot"):
		facts.riot+=1
		if facts.riot>=2:_fight_line("бой",430)
		else:_stamp()
	elif act=="threads" and region==9 and role=="marsh" and steps[2]==1:
		facts.claws+=1
		if facts.claws>=2:_part(2,2,620,[0,0,3,0,2,0],"Лоцман отдал лоцию")
		else:_stamp()
	elif act=="bell" and region==11 and boss and facts.has("duel") and not facts.has("won"):
		facts["won"]=true
		_award(400,85,[0,0,1,1,2,2],"Стража стихла. Вернись к колоколу")
	elif outcome>0 and boss:
		if outcome==1:
			g.potions=mini(g.potions+1,4+g.town.data.bag)
			g.note("Дар освобождённых   ·   Зелье",2.5)
		elif outcome==2:
			g.town.data.silver+=12
			g.note("Доход гильдии   ·   12 серебра",2.5)
		else:
			g.gear.materials[5]+=1
			g.note("Дар двенадцати   ·   Эссенция",2.5)
		g.save_game()

func tick(dt:float):
	if g.hp<=0:return
	voyage.tick(self)
	if act=="run":
		race=maxf(0.,race-dt)
		if race<=0.:
			_advance("pump",95,0,EMPTY,"Писец сжёг тетрадь. Ищи шлюз")
	elif act=="threads" and steps[1] in [1,2,3]:
		var aim_pt:=point(NODES[1][steps[1]])
		var standing:bool=g.xz(g.hero.position).distance_to(aim_pt)<2.9 and g.state=="idle" and g.move_dir.length_squared()<.05
		if standing:
			path=1
			hold+=dt
			bell_clock-=dt
			if bell_clock<=0:
				bell_clock=.5
				g.ring(aim_pt,2.9,Color("65ecdb"),.5)
			if hold>=2.:
				var heard:int=steps[1]
				g.sound.play("signal")
				_part(1,heard+1,100,EMPTY,["","Гул воды","Перезвон льда","Шёпот коры"][heard])
		else:hold=0.
	elif act=="cold" and heat>0:
		heat-=dt
		if heat<=0.:
			stop=0
			heat=-1.
			_stamp()
			g.note("Уголь погас. Вернись за новым",3.)

func _open(key:String):
	here=key
	before=g.page if g.page!="tale" else ""
	hint=""
	if key=="metal":beat_started=Time.get_ticks_msec()
	g.panel("tale")

func use(key:String):
	if not active(key) or g.page!="":return
	var id:=key.substr(2)
	if _thread(id)==0 and not Smoke.near(self,id):return
	if voyage.owns(id):
		_open(id)
		return
	if voyage.selected and not id in EXTRAS:
		voyage.selected=false
		_stamp()
	if act=="threads" and _thread(id)>=0 and path!=_thread(id):
		path=_thread(id)
		_stamp()
	if id in ["note0","note1","note2"]:
		g.note("Замри в круге на две секунды",2.)
		return
	if id in Smoke.FIRES:
		if Smoke.watching(self):
			Smoke.use(self,id)
			return
		if id==_key():
			g.ring(point(id),3.,Color("ffc266"),.7)
			var award_key:="lit_"+id
			if facts.has(award_key):
				# A wrong order resets the sequence, never the rewards.
				steps[0]+=1
				_adjust()
				_stamp()
				g.note("Огонь зажжён снова",2.)
			else:
				facts[award_key]=true
				_part(0,steps[0]+1,175,[0,1,0,0,0,0],"Сигнал принят" if id!="oak" else "Дым передал высоту башни")
		elif NODES[0].find(id)>steps[0]:
			steps[0]=1
			_stamp()
			g.note("Огни сбились. Начни с сосны",2.5)
		else:g.note("Этот огонь уже горит",2.)
		return
	if id in ["shelter","iron"]:
		if id==_key():
			stop+=1
			heat=32.
			_stamp()
			g.sound.play("rune")
			g.note("Уголь снова раскалён",2.)
		else:g.note(brief(),2.5)
		return
	if id=="bell" and act=="cold":
		if stop<2:
			g.note("Нужны обе жаровни",2.)
			return
		heat=-1.
		act="bell"
		_stamp()
	_open("end" if act=="home" and id=="post" else id)

func back():
	if g.page!="tale":return
	var resume:=before
	here=""
	hint=""
	before=""
	g.panel(resume)

func _pay(slot:int,n:int)->bool:
	if g.gear.materials[slot]<n:
		hint="В сумке не хватает материалов"
		return false
	g.gear.materials[slot]-=n
	return true

func _silver(n:int)->bool:
	if g.town.data.silver<n:
		hint="Не хватает серебра"
		return false
	g.town.data.silver-=n
	return true

func beat()->float:
	return 1.-absf(fmod(float(Time.get_ticks_msec()-beat_started)/1800.,2.)-1.)

func _sluice(id:String):
	match id:
		"fill":vessels[1]=5
		"drain":vessels[0]=0
		"pour":
			var amount:=mini(vessels[1],3-vessels[0])
			vessels[0]+=amount
			vessels[1]-=amount
		"brace":
			if not _pay(0,2):return
	if vessels[1]==4 or id=="brace":
		_advance("guard",340,18,[0,1,0,2,1,0],"Сухая штольня. Найдены жетоны")
		return
	hint="В большом должно остаться ровно четыре меры"
	g.sound.play("rune")
	g.save_game()

func _forge(id:String):
	if id=="strike":
		if absf(beat()-.5)>.16:
			hint="Мимо. Ударь в середине хода"
			g.sound.play("heavy")
			return
		strikes+=1
		beat_started=Time.get_ticks_msec()
		g.sound.play("parry")
		if strikes<3:
			hint="Верно. Осталось ударов  ·  %d"%(3-strikes)
			g.save_game()
			return
	elif id=="temper":
		if not _pay(0,4):return
	elif id=="hire":
		if not _silver(25):return
	_advance("cold",650,40,[4,0,0,0,1,1],"Язык готов. Теперь нужен жар")

func concord()->bool:
	return (facts.has("boy") or facts.has("proof")) and facts.has("kept") and facts.has("roots") and facts.has("peace")

func command(cmd:String)->bool:
	if cmd=="tale_log" and g.has_save and g.page!="tale":
		_open("log")
		return true
	if not cmd.begins_with("tale_"):return false
	if g.page!="tale":return true
	if cmd=="tale_close":
		back()
		return true
	var id:=cmd.trim_prefix("tale_")
	if here=="log" and id in ["city","sea"]:
		if voyage.selected!=(id=="sea"):
			voyage.selected=id=="sea"
			if g.tracker.pin in g.tracker.LISTS[2]:g.tracker.pin=g.tracker.Pin.SEA if voyage.selected else g.tracker.Pin.LAND
			w.stop_walk()
			_stamp()
			g.hud.zones.clear()
			g.hud.queue_redraw()
		return true
	var allowed:=false
	for entry in book.options(self):
		if entry[0]==id:allowed=true
	if not allowed:return true
	if _thread(here)==0:
		if not Smoke.near(self,here):
			back()
			return true
		if here in Smoke.FIRES:
			Smoke.choose(self,id)
			return true
	if voyage.ocean_page(self):
		voyage.choose(self,id)
		return true
	if here=="log":
		path=int(id.right(1))
		_stamp()
		back()
		return true
	if here in EXTRAS:
		var action:Dictionary=book.EXTRA[here]
		if id.begins_with("guess"):
			hint="Игла пошла вспять. Царапины исчезают" if here=="time" else "Вода уходит сквозь пальцы. Кого ты забыл?"
			g.sound.play("heavy")
		elif id=="gift":
			var cost:Array=action.cost
			if cost[0]>=0 and not _pay(cost[0],cost[1]):return true
			if cost[0]==-2 and not _silver(cost[1]):return true
			side[here]=1
			_award(98,14,action.loot,action.line)
		elif id=="deliver":
			side[here]=3
			_award(145,35,[1,0,0,0,3,2],"Старый долг возвращён")
		else:
			side[here]=2
			_award(85,26,EMPTY,"Доля продана")
		return true
	match here:
		"post":
			facts["promise"]=id
			_advance("axle",95,6,[2,1,0,1,0,0],"Подсказка у фургона")
		"axle":
			if id=="rescue":
				facts["boy"]=true
				_advance("pump",230,9,[1,3,0,0,0,0],"Савва жив. Вода прибывает")
			else:
				race=42.
				_advance("run",50,2,EMPTY,"У писца тетрадь. Догони его!")
		"run":
			facts["proof"]=true
			_advance("pump",190,24,[0,0,1,2,0,0],"В тетради оттиск якоря")
		"pump":_sluice(id)
		"guard":
			if id=="bribe":
				if _silver(22):
					if facts.has("riot"):w.packs.pacify(point("guard"))
					_fight_line("выкуп",320)
			elif id=="anchor":_fight_line("улика",485)
			else:
				if not facts.has("riot"):facts["riot"]=0
				back()
				_stamp()
				_ambush("guard",["guard","scout"])
				g.note("Удержи караул   ·   Победи двоих",3.)
		"judge":
			facts["verdict"]=id
			if id=="keep":facts["kept"]=true
			path=0
			_advance("threads",520,12 if id=="keep" else 85,[0,0,0,0,2,0],"Четыре следа. Выбери в дневнике")
		"fire":
			if id=="watch34":facts["smoke_watch"]=true
			_part(0,1,140,[0,0,0,2,0,0],"Ищи три вспышки у сосны" if Smoke.watching(self) else "Сосна, ясень, дуб")
		"wind":_part(1,1,200,[0,0,3,0,0,0],"Три голоса. Замри у первого")
		"bark":
			if id=="root":facts["roots"]=true
			_part(1,5,320,[0,3,0,0,0,1] if id=="root" else [0,6,4,0,3,0],"Вей передала ноту колокола")
		"salt":
			if id=="peace":
				if not _pay(4,2):return true
				if steps[2]==1:w.packs.pacify(point("salt"))
				facts["peace"]=true
				_part(2,2,600,[1,0,0,0,0,1],"Тихая вода. Лоция у тебя")
			else:
				steps[2]=1
				if not facts.has("claws"):facts["claws"]=0
				back()
				_stamp()
				_ambush("salt",["marsh","marsh"])
				g.note("Выследи двух соляных крабов",3.)
		"wharf":
			facts["ship"]=id
			_part(3,1 if id=="wreck" else 2,190,[0,1,1,0,0,0],"Курс проложен")
		"cave":
			if id!="hull831":
				hint="Скала молчит. Вспомни номер шхуны"
				return true
			facts["heard"]=true
			_part(3,3,430,[1,1,0,3,2,0],"В скале откликнулся весь экипаж")
		"mine":
			if id=="minepay" and not _pay(0,3):return true
			_part(3,3,390,[0,1,3,0,1,1] if id=="minepay" else [0,1,1,0,1,0],"Сталь запомнит имена")
		"metal":_forge(id)
		"cold":
			stop=0
			heat=40.
			back()
			_stamp()
			g.note("Сохрани жар. Беги к укрытию",3.)
		"bell":
			if id in ["tribute","lull"]:
				if id=="tribute" and not _pay(5,1):return true
				if facts.has("duel"):w.packs.pacify(point("bell"))
				facts["lull"]=true
				hint="Стая расступается"
				_stamp()
			elif id=="duel":
				facts["duel"]=true
				back()
				_stamp()
				_ambush("bell",["warden","frost"])
				g.note("Срази вожака у колокола",3.)
			else:
				outcome=int(id.right(1))
				var bonus:=0
				if (outcome==2 and facts.get("promise")=="fee") or (outcome!=2 and facts.get("promise")=="vow"):bonus=45
				_advance("home",860,85+bonus,[[0],[4,2,3,4,1,2],[0,2,1,0,6,1],[3,3,3,3,4,4]][outcome],ENDINGS[outcome])
				_open("end")
	return true

func draw(h):
	panel.draw(h,self)
	if here in ["pine","ash"] and Smoke.watching(self):Smoke.draw(h,self)
	if here=="metal":h.queue_redraw()
