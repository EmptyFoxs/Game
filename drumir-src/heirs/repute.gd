extends RefCounted

# Local standing already affects trade, lodging and contracts. Keep its single
# source of truth in life. A warrant, a grudge and a personal friendship are
# three different things. Paying the guard will not win over a robbed family.
const People=preload("res://residents/people.gd")
const SECTION:="repute17"
enum Memory { UNKNOWN, FRIEND, JOB, RESCUE, RAID, DEFEND, DEFEAT, FORGIVEN }
# Four distinct offers, with alternatives appropriate to each trade.
const TRADE:=[
	[4,1,3,0],[2,3,1,4],[0,1,4,2],[3,5,4,1],[5,1,0,3],[0,4,5,1],
	[1,3,2,0],[4,2,5,3],[5,4,3,1],[2,1,3,5],[4,0,5,2],[3,1,2,4]]
const GRATITUDE:=[
	"С утра рисую тебя на стене у рынка. Дети уже узнали.",
	"От почтового двора до ворот только о тебе и говорят.",
	"Буду менять камни над аркой. Высеку там и твоё имя.",
	"Приберегла для тебя лучшие травы. Урожай нынче щедрый.",
	"Я зажгу первый фонарь у твоего окна.",
	"Покажу, как отличить богатую жилу по цвету искры.",
	"Место у руля твоё. Остальным придётся подвинуться.",
	"Здесь за тебя поручатся даже свидетели с разных концов улицы.",
	"В храме за тебя горят четыре свечи. От каждой семьи по одной.",
	"Звериной тропой к нам добрались даже старики. Звали тебя на пир.",
	"С этой печатью тебе поверят у любого прилавка.",
	"Видишь нить на знамени? Золотая полоса в твою честь."]
const INCIDENT:=[
	"В квартале ещё не знают твоих дел.",
	"О твоей помощи уже рассказали соседям.",
	"Твой заказ принят. На доске скоро будет новая работа.",
	"Обоз вернулся! Купцы рассказали, кто их спас.",
	"Семьи возниц опознали налётчика. Нам есть что тебе сказать.",
	"Вместе удержали ворота. Улицы снова полны людей.",
	"После боя мы собираем уцелевшее. Нужна любая помощь.",
	"Возницы поручились за тебя. Давай начнём сначала."]
var g
var ui=preload("res://heirs/repute_panel.gd").new()
var stock_ids:=[]
var claimed:=[]
var memory:=[]
var debt:=[]
var area:=0
var slot:=0
var meeting:=-1

func setup(world):
	g=world
	stock_ids.clear()
	for crew in People.CREWS:
		var used:=[]
		for job in crew:
			for item in TRADE[job]:
				if item not in used:
					used.append(item)
					break
		stock_ids.append_array(used)
	fresh()

func fresh():
	for a in [claimed,memory,debt]:
		a.resize(g.wild.count())
		a.fill(0)
	area=0
	slot=0
	meeting=-1

func write(cfg:ConfigFile):
	for key in ["claimed","memory","debt"]:cfg.set_value(SECTION,key,get(key).duplicate())
	cfg.set_value(SECTION,"area",area)
	cfg.set_value(SECTION,"slot",slot)

func read_save(cfg:ConfigFile):
	fresh()
	# Only progress markers, never reward amounts or strings, cross saves.
	var limits:={"claimed":3,"memory":Memory.FORGIVEN,"debt":2}
	for key in limits:
		var a=cfg.get_value(SECTION,key,[])
		if a is Array:
			var out:Array=get(key)
			for i in mini(a.size(),out.size()):
				if a[i] is int and a[i]>=0 and a[i]<=limits[key]:out[i]=a[i]
	for key in ["area","slot"]:
		var value=cfg.get_value(SECTION,key,0)
		if value is int and value>=0 and value<(4 if key=="slot" else claimed.size()):set(key,value)

func event(kind:String,i:int,detail:String):
	if i<0 or i>=memory.size() or not g.has_save:return
	var what:=Memory.UNKNOWN
	match kind:
		"caravan":
			if detail=="rescue":what=Memory.RESCUE
			elif detail=="raid":what=Memory.RAID
		"siege":
			if detail=="defend":what=Memory.DEFEND
		"watch17":
			if detail=="defeat":what=Memory.DEFEAT
		"friend":what=Memory.FRIEND
		"contract":what=Memory.JOB
	if what==Memory.UNKNOWN:return
	if what==Memory.RAID:debt[i]=2
	elif debt[i]>0 and what!=Memory.DEFEAT:
		debt[i]=maxi(0,debt[i]-(2 if what in [Memory.RESCUE,Memory.DEFEND] else 1))
		if debt[i]==0:what=Memory.FORGIVEN
	memory[i]=what

func rank(i:int)->int:return g.life.rank(g.life.reputation[i])
func wanted(i:int)->bool:return g.domain.surcharge(i)>0
func mood(i:int)->int:
	if wanted(i) or debt[i]>0:return -1
	return rank(i)
func badge(i:int)->String:
	if wanted(i):return "Розыск"
	if debt[i]>0:return "Недоверие"
	return g.life.Lore.BADGES[rank(i)]
func summary()->String:
	var i:int=g.locals.area()
	return "%s  ·  слава %d"%[badge(i),g.life.reputation[i]]
func pending(i:int)->bool:return mood(i)>claimed[i]
func next_rank(i:int)->int:return mini(3,claimed[i]+1)
func minimum(i:int)->int:return g.life.RENOWN[next_rank(i)]

func incident(i:int)->String:
	if debt[i]>0:return INCIDENT[Memory.RAID]
	if wanted(i):return "Смотритель вывесил твоё имя у ворот. Стража уже здесь."
	if memory[i]==Memory.UNKNOWN and g.life.reputation[i]>0:
		return "Жители помнят, как ты помогал городу. Твоё имя в списках ратуши."
	return INCIDENT[memory[i]]

func voice(id:int)->String:
	var i:=id/4
	if wanted(i):return "Стража ищет тебя. Я выслушаю, но припасы под замком."
	if debt[i]>0:
		if g.residents.trust[id]==2:return "Мы друзья, но за обоз отвечу и я. Помоги семьям возниц."
		return "От тебя прячут товар. Докажи делом, что на тракте снова безопасно."
	if memory[i] in [Memory.RESCUE,Memory.DEFEND]:return incident(i)
	if memory[i]==Memory.DEFEAT:return "Ворота разбиты. Если каждый принесёт по доске, к утру управимся."
	if memory[i]==Memory.FORGIVEN:return "Тебя снова ждут за общим столом. Возницы тоже придут."
	if rank(i)>0:return GRATITUDE[People.job(id)]
	if memory[i]!=Memory.UNKNOWN:return incident(i)
	if i==0:return "У отшельника Грыма уважение делом заслуживают. У нас тоже."
	return "Хочешь, чтобы тебе здесь верили? Спроси, чем помочь."

func advice(i:int)->String:
	if debt[i]>0:return "Дел до прощения — %d. Или спаси обоз, защити город."%debt[i]
	if wanted(i):return "Сними розыск в разделе «Закон и тени» или дождись отбоя."
	if pending(i):return "Выбери одного мастера. В разговоре открой «Доверие»."
	if claimed[i]>=3:return "Все три дара получены. Скидки зависят от текущей славы."
	return "Выполняй просьбы жителей и поручения с местной доски."

func amount(id:int)->int:return next_rank(id/4)+int(stock_ids[id]<4)
func gift(id:int)->String:return "%s × %d"%[g.gear.label(stock_ids[id]),amount(id)]

func _can_supply(i:int)->bool:return g.realm.stores[i]<3 or g.politics.damage[i]>0
func _supply_note(crates:int,repair:int)->String:
	var changes:=[]
	if crates>0:changes.append("запасы +%d"%crates)
	if repair>0:changes.append("ремонт +%d%%"%repair)
	return "Городу   ·   "+"    ·    ".join(changes)
func _can_claim(l)->bool:
	return g.has_save and g.page=="residents" and g.hp>0. and l.current>=0 and l.current<claimed.size()*4 and not l.remote and l.subject==3 and l.message.is_empty() and l._near(l.current) and pending(l.current/4)
func options(l)->Array:
	var id:int=l.current
	if not _can_claim(l):return [["offer","О просьбе"]]
	# Bind buttons to the presented artisan and rank. A delayed second tap
	# must never consume the next tier of a returning high-level hero.
	var token:="_%d_%d"%[id,next_rank(id/4)]
	var actions:=[["pledge"+token,"Взять дар"]]
	if _can_supply(id/4):actions.append(["stock"+token,"Передать городу"])
	return actions

func claim(l,action:String):
	if not _can_claim(l):return
	var id:int=l.current
	var i:=id/4
	var token:="_%d_%d"%[id,next_rank(i)]
	if action=="pledge"+token:
		l.message=People.who(id)+"   ·   "+gift(id)+" в рюкзаке."
		g.gear.materials[stock_ids[id]]+=amount(id)
	elif action=="stock"+token and _can_supply(i):
		var old:int=g.realm.stores[i]
		var damage:int=g.politics.damage[i]
		g.realm.deliver(i,next_rank(i))
		l.message=_supply_note(g.realm.stores[i]-old,damage-g.politics.damage[i])
	else:return
	claimed[i]+=1
	g.sound.play("loot")
	g.save_game()

func conversation(l)->Array:
	var id:int=l.current
	var i:=id/4
	var rep:int=g.life.reputation[i]
	var line:=voice(id)
	if not l.message.is_empty():
		return ["Дар принят",l.message,["Получено даров   %d / 3"%claimed[i],"Снова нажми «Доверие» для следующего дара." if pending(i) else advice(i)]]
	if _can_claim(l):
		var n:=next_rank(i)
		var supply:="Городские склады полны, все здания целы."
		if _can_supply(i):
			var crates:=mini(n,3-g.realm.stores[i])
			var repair:=mini(5*n,g.politics.damage[i])
			supply=_supply_note(crates,repair)
		return ["Дар квартала  ·  %d / 3"%n,line+" За эту ступень можно принять только один дар на весь город.",["Тебе   ·   "+gift(id),supply]]
	return [badge(i),line+" "+advice(i),["Слава   %d   ·   Получено даров   %d / 3"%[rep,claimed[i]],
		"Только при встрече" if l.remote else ("Все дары получены" if claimed[i]==3 else "Следующий дар при %d славы"%minimum(i))]]

func open():
	# An existing marked destination must not drift as the hero travels.
	if g.locals.area()!=area and not pinned():_select(g.locals.area())
	meeting=-1
func pinned()->bool:
	return g.tracker.pin==g.tracker.Pin.REPUTE17
func _select(i:int):
	area=posmod(i,claimed.size())
	slot=0
func selected()->int:return area*4+slot
func nearby()->bool:
	return (g.in_city and area==0) or (g.locals.active and g.locals.kind=="city" and g.locals.region==area)

func act(action:String):
	if not g.has_save or g.page!="repute17" or g.hp<=0.:return
	match action:
		"repute17:prev":_select(area-1)
		"repute17:next":_select(area+1)
		"repute17:here":_select(g.locals.area())
		"repute17:meet":
			if not nearby():return
			g.panel("")
			if g.in_city:g.locals.enter(0,"city")
			meeting=selected()
			g.locals._approach("neighbor_%d"%slot)
		_:
			for n in 4:
				if action=="repute17:select%d"%n:slot=n

func objective()->Dictionary:
	var i:int=area if pinned() or g.page=="repute17" else g.locals.area()
	var id:=i*4+(slot if i==area else 0)
	var done:bool=claimed[i]==3 and mood(i)>=0
	var who:=People.who(id)
	var goal:="Слава %d / %d"%[g.life.reputation[i],minimum(i)]
	if debt[i]>0:goal="Верни доверие · дел %d"%debt[i]
	elif wanted(i):goal="Сними розыск"
	elif done:goal="Все три дара получены"
	elif pending(i):goal=who+" · Доверие"
	return {"title":"Доверие · "+g.wild.hub_name(i),"goal":goal,
		"detail":People.label(id)+". "+advice(i),
		"point":null if done else g.wild.center(i)+g.locals.DOOR,"done":done}

func draw(h):ui.paint(h,self)
