extends RefCounted

const Lore=preload("res://life/lore.gd")
const SUBTITLES={"exports":"Скупщик","relics":"Реликвии","bed":"Теплица","chest":"Домашний сундук","cancel":"Отказ от поручения","skills":"Ремёсла","pack":"Мои реликвии","contracts":"Поручение"}
const TERMS=["Броня","Работа","Сделки"]
const RANKS=["Ученик","Подмастерье","Мастер","Наставник"]
const BADGES=["Принят","Соратник","Старшина","Советник"]
const BUILD_TEXT=[
	"Тёплый очаг позволяет бесплатно отдыхать дома. Утром здоровье, мана и запас зелий восстановятся полностью.",
	"Поставь деревянный стеллаж с кожаными ремнями. В подвале появится ещё 90 мест для материалов.",
	"Посади лён, горную сосну и лунную мяту. Каждая грядка созревает отдельно, пока ты путешествуешь."]
const EMBLEM=-1
const BLADE=-2
const HOUSE=-3
const WHEEL=-4
const LEAF=-5
const SCROLL=-6
const WARES=-7
const SHIELD=-8
const GUILD_ICON=[SHIELD,BLADE,WARES]
const JOB_ICON=[WARES,BLADE,WHEEL,SCROLL]
const WORK_ICON=[0,3,4]

func _row(v,label:String,note:String,icon:=EMBLEM):
	v.rows.append([label,note,icon])

func _body(v,heading:String,text:String,facts:Array,actions:Array=[]):
	v.heading=heading
	v.text=text
	v.facts=facts
	v.actions=actions

func _clock(seconds:float)->String:
	var n:=ceili(seconds)
	return "%d:%02d"%[n/60,n%60]

func _progress(n:int)->String:
	for mark in [3,8,16]:
		if n<mark:return "%d / %d"%[n,mark]
	return "%d   ·   высший ранг"%n

func _crop(l,i:int)->String:
	if l.crops[i]==0.:return "Пустая грядка"
	if l.crops[i]<=.01:return "Пора собирать"
	return "До сбора   "+_clock(l.crops[i])

func make(l)->Dictionary:
	var v={"title":Lore.NAMES.get(l.page,SUBTITLES.get(l.page,"")),"rows":[],"heading":"","text":"","facts":[],"actions":[],"tip":""}
	var i:int=l.selected
	var town:Array=Lore.TOWNS[l.city]
	var g=l.g
	match l.page:
		"inn","temple","citizen","guard","merchant":_people(v,l,i,town)
		"special":l.shop.page(l,v)
		"house_visit26":
			var meeting:Array=g.world26.hearth(l.city)
			if not meeting.is_empty():
				_row(v,"Разговор",meeting[0],HOUSE)
				var choices:=[]
				if g.trail.house.lodging==1 and l.city==g.world26.FOREST:choices=[["rest","Остаться на ночь"]]
				_body(v,meeting[0],meeting[1],[meeting[2],g.trail.house.beds()],choices)
		"house_register26":
			var h=g.trail.house
			_row(v,"Книга адресов",g.wild.hub_name(l.city),SCROLL)
			var entry:String=h.registry() if h.copy==1 else "Запись закрыта. Заверенные копии выдали обеим семьям."
			_body(v,"После переселения",entry,[h.address()] if h.copy==1 else ["Спроси жильцов по новому адресу."])
		"market":
			var market=l.w.trade
			market._refresh()
			v.tip=market.news(l.city)
			for n in 6:_row(v,g.gear.label(n),"В сумке   × %d"%g.gear.stock(n),n)
			var target:int=l.shop.Shops.WORK[l.city][1]
			_row(v,"Скупщик",Lore.GOODS[target]+"  ·  Надбавка +%d"%l.shop.Shops.premium(l.city,target),WARES)
			if g.world26.enabled(l.city):_row(v,"Припасы и дороги",g.world26.news(l.city),WHEEL)
			if i==7 and g.world26.enabled(l.city):
				var name:String=g.gear.label(l.w.resources(l.city)[0])
				_body(v,"Заказы на тракте","Охрана и припасы снижают риск. После ремонта груз снова идёт короткой дорогой.",
					[g.world26.news(l.city),"Ремонт · 3 древесины и 6 серебра   |   Доставка · 2 ед. "+name],
					[["guard26","Нанять охрану · 5"],["repair26","Ремонт дороги"],["deliver26","Сдать груз"]])
			elif i==6:
				_body(v,"Товары ремесленников","Готовые изделия ценятся дороже сырья. Купцы платят больше за работу мастера с хорошей городской репутацией.",["Слитки   %d     ·     Парусина   %d     ·     Руны   %d"%l.goods],[["go_exports","К скупщику"]])
			else:
				var bid:int=market._price(l.city,i,true)
				var ask:int=market._price(l.city,i,false)
				_body(v,g.gear.label(i),"Цена за единицу в серебре. Местный товар в лавке — «"+l.shop.LIST[l.city][4]+"». Запасы сырья общие с рынком за воротами.",
					["Продают   × %d     ·     Покупают   × %d"%[market._left(l.city,i,true),market._left(l.city,i,false)],
					"Новая партия через   "+_clock(market.CYCLE-fmod(l.w.travel_time,market.CYCLE))+" пути"],
					[["buy","Купить за %d"%bid],["sell","Продать за %d"%ask]])
			if g.wheel34.order.available(l):g.wheel34.order.offer(l,v)
		"exports":
			for n in 3:
				var extra:int=l.shop.Shops.premium(l.city,n)+g.wheel34.price(g,l.city,n)
				_row(v,Lore.GOODS[n],"В сумке   × %d"%l.goods[n]+("   ·   Заказ +%d"%extra if extra else ""),WORK_ICON[n])
			var copy:String="Предложи скупщику готовую работу из мастерской. Городская репутация и звание в Союзе купцов повышают цену."
			if l.shop.Shops.premium(l.city,i)>0:copy="«"+l.shop.Shops.WORK[l.city][2]+"»"
			var mill:int=g.wheel34.price(g,l.city,i)
			if mill>0:copy="Заказ с переправы   ·   +%d серебра. "%mill+copy
			_body(v,Lore.GOODS[i],copy,
				["Ставка   %d    ·    Поправка   %+d"%[Lore.PRICES[i],l.price(i)-Lore.PRICES[i]],"В сумке   × %d"%l.goods[i]],
				[["export","Продать за %d серебра"%l.price(i)]])
		"house","cellar","bed","chest":_property(v,l,i)
		"forge","skills","relics","pack":_workshop(v,l,i)
		"castle":_guilds(v,l,i)
		"board":
			if l.order.is_empty():_board(v,l,i,town)
			else:_order(v,l,i)
		"contracts":_order(v,l,i)
		"cancel":
			_row(v,"Отказ","Подтверждение",SCROLL)
			_body(v,"Оставить поручение?","Прогресс будет потерян. Награду не выдадут. Можно сразу выбрать другое задание.",[l.brief()],[["cancel","Подтвердить отказ"]])
		"road":
			var e:Array=Lore.EXPEDITION[l.order.event]
			_row(v,"В пути","Событие на тракте",WHEEL)
			_body(v,e[0],e[1],["Груз до города   ·   "+l.w.hub_name(l.order.to),"Двое противников   ·   Можно обойтись без боя"],[["resolve",e[2]],["fight","Принять бой"]])
			v.tip="Продолжить позже можно в путевом журнале. Его можно открыть в путеводителе."
		"log":_journal(v,l,i)
	return v

func _people(v,l,i:int,town:Array):
	var g=l.g
	var who:String=l.speaker if not l.speaker.is_empty() else town[0]
	match l.page:
		"citizen":
			# Paired local stories need more room than the single-line footer.
			var exchange:bool=false
			for key in ["citizen2","citizen_tale","citizen34"]:
				if not l.greeting.is_empty() and g.locals.sites.get(key,{}).get("say","")==l.greeting:
					exchange=true
					break
			_row(v,"Что здесь случилось?" if exchange else "Как здесь живётся?",who,EMBLEM)
			_row(v,"Чем помочь?","Местные хлопоты",SCROLL)
			_row(v,"Где поселиться?","Свой дом",HOUSE)
			match i:
				0:_body(v,who,"«"+(l.greeting if exchange else town[3])+"»",["Отношение   ·   "+Lore.BADGES[l.reputation_rank()],"Репутация   "+_progress(l.reputation[l.city])])
				1:_body(v,town[1],"«"+town[2]+" Загляни на доску объявлений, там как раз ищут помощника».",["Нужный материал   ·   "+g.gear.label(l.offer(l.city,0).mat)])
				2:_body(v,"Дело хозяйское","«Спроси про свободную усадьбу в жилом доме. Там и сундук есть, и место под теплицу. Переедешь — заберёшь всё с собой».",["Усадьба   ·   "+l.home_name(),"Покупка   35     ·     Переезд   20"])
		"guard":
			_row(v,"Что за стенами?","Местные угрозы",SHIELD)
			_row(v,"Нужна помощь?","Поручения гарнизона",SCROLL)
			if i==0:
				_body(v,who if not l.speaker.is_empty() else "Начальник караула","«Близ ворот дежурят наши. Дальше рассчитывай на оружие. Из подземелья возвращайся к тем же воротам, через которые вошёл».",
					["Уровень местности   ·   %d"%l.w.level(l.city),l.w.monster_names(l.city)])
			else:_body(v,"Служба на заставе","«Хочешь заработать — выбери охоту или защити обоз. Захочешь забрать награду, разыщи меня или доску в нужном городе».",[l.brief() if not l.order.is_empty() else "Поручений пока нет"],[["go_board","Посмотреть задания"]])
		"merchant":
			var keeper:Array=l.shop.LIST[l.city]
			_row(v,keeper[4],"Местный товар",WARES)
			_row(v,"Как продать дороже?","Скупка изделий",EMBLEM)
			if i==0:
				_body(v,l.shop.Shops.nameplate(l.city),"«"+keeper[9]+"»",
					["Внутри   ·   "+l.shop.contents(g,l.city),"Покупатель   ·   "+l.w.hub_name(keeper[6])],[["go_market","Сырьё"],["go_special",l.shop.label(l)]])
			else:
				var work:Array=l.shop.Shops.WORK[l.city]
				_body(v,"Заказ · "+work[0],"«"+work[2]+"»",
					[Lore.GOODS[work[1]]+"   ·   Надбавка +%d серебра"%l.shop.Shops.premium(l.city,work[1]),"Цена с учётом репутации   ·   %d серебра"%l.price(work[1])],[["go_exports","Предложить товар"]])
		"inn":
			_row(v,"Ночлег","Койка, ужин и зелья",HOUSE)
			_row(v,"Местные слухи",who,SCROLL)
			_row(v,"Кто правит городом?",g.politics.clan(g.politics.owner(l.city)),SHIELD)
			if i==2:
				_body(v,"Вести от дозорных",g.politics.rumor(l.city),
					["Гарнизон   %d/5     ·     Разрушения   %d%%"%[g.politics.power(l.city),g.politics.damage[l.city]],"Изменение цены скупки   %+d серебра"%g.politics.subsidy(l.city)],[["council","Совет кланов"]])
				return
			if i==0:_body(v,"Тёплый ужин",g.trail.house.beds() if not g.world26.arrival(l.city).is_empty() else "Отдых полностью восстанавливает здоровье, ману и запас зелий. Для постоянных гостей действует скидка за репутацию.",
				["Здоровье   %d/%d    ·    Мана   %d/%d"%[g.hp,g.max_hp,g.mana,g.max_mana],"Зелья   %d/%d"%[g.potions,3+g.town.data.bag]],[["rest","Отдохнуть за %d серебра"%l.rest_price()]])
			else:_body(v,"Слышал новости?","«"+town[2]+"»",["На доске   ·   "+town[1]],[["go_board","Взять поручение"]])
		"temple":
			_row(v,"Благословение","Усиление в бою",EMBLEM)
			_row(v,"Летопись города","Городская репутация",SCROLL)
			if i==0:_body(v,"Свет над дорогой","Пожертвуй серебро на храмовые свечи. Благословение действует пять минут игрового времени. Повторный обряд обновляет срок.",
				["Урон   +3%","Осталось   "+_clock(l.blessing) if l.blessing>0. else "Обряд доступен"],[["bless","Пожертвовать 6 серебра"]])
			else:_body(v,Lore.BADGES[l.reputation_rank()],"За сдачу поручения город прибавляет две единицы репутации. Каждый новый ранг повышает награду и цены скупщика, снижает плату за ночлег.",
				["Репутация   "+_progress(l.reputation[l.city]),"Ранги открываются при   3   ·   8   ·   16"])

func _property(v,l,i:int):
	var g=l.g
	if l.home!=l.city:
		_row(v,"Купчая",l.w.hub_name(l.city),HOUSE)
		if l.home<0:
			_body(v,"Ключи от усадьбы","Купи этот дом, чтобы хранить материалы в сундуке и выращивать собственный урожай. Позже можно поставить очаг и стеллаж.",
				["Сундук   ·   30 мест","Одна усадьба на героя   ·   Переезд за 20 серебра"],[["deed","Купить за 35 серебра"]])
		else:
			_body(v,"Переезд","После переезда старый дом освободится. Сундук с содержимым, все улучшения и урожай переедут вместе с тобой.",
				["Текущий дом   ·   "+l.home_name(),"Новый дом   ·   "+l.w.hub_name(l.city)],[["move","Переехать за 20 серебра"]])
		return
	if l.page=="bed":
		for n in 3:_row(v,Lore.SEEDS[n],_crop(l,n),Lore.PLANT[n])
		var choices:=[]
		if l.crops[i]==0.:choices=[["plant","Посадить за %d серебра"%l.PRICE[i]]]
		elif l.crops[i]<=.01:choices=[["harvest","Собрать урожай"]]
		_body(v,Lore.SEEDS[i],"Время роста идёт в путешествии и дома. На паузе и в меню время останавливается. Спелый урожай дождётся тебя.",
			["Сбор   ·   %s × %d    ·    Рост   %d с"%[g.gear.label(Lore.PLANT[i]),l.AMOUNT[i],Lore.TIME[i]],_crop(l,i)],choices)
	elif l.page in ["cellar","chest"]:
		for n in 7:_row(v,g.gear.label(n),"В сундуке   × %d"%l.chest[n],n)
		_body(v,g.gear.label(i),"Здесь хранится сырьё со склада. В домашней мастерской его можно взять прямо из сундука. Для других работ переложи материалы в сумку.",
			["В сумке   %d    ·    В сундуке   %d"%[g.gear.stock(i),l.chest[i]],"Всего занято   %d/%d"%[l.chest.reduce(func(a,b):return a+b,0),l.capacity()]],
			[["deposit","Положить 1"],["withdraw","Забрать 1"]])
	else:
		_row(v,"Купчая","Собственность героя",HOUSE)
		for n in 3:_row(v,l.IMPROVEMENTS[n],"Готово" if l.built[n] else "Построить",[EMBLEM,0,LEAF][n])
		_row(v,"Сундук","Хранилище материалов",WARES)
		if i==0:
			_body(v,"Добро пожаловать домой","Дом принадлежит тебе. Построй очаг для отдыха, расширь хранилище и заложи первые грядки.",
				["Владелец   ·   "+g.build.hero_name,"Улучшения   %d/3"%l.built.count(1)],[["estate","Моё владение"]])
		elif i==4:
			_body(v,"Личные запасы","Из дома и подвала можно открыть один и тот же сундук.",["Вместимость   %d"%l.capacity()],[["go_chest","Открыть сундук"]])
		else:
			var n:=i-1
			var actions:=[]
			if not l.built[n]:actions=[["build","Построить"]]
			elif n==0:actions=[["sleep","Отдохнуть бесплатно"]]
			elif n==1:actions=[["go_chest","Открыть сундук"]]
			else:actions=[["go_bed","К грядкам"]]
			_body(v,l.IMPROVEMENTS[n],BUILD_TEXT[n],["Построено" if l.built[n] else l.cost(l.BUILD[n])],actions)

func _workshop(v,l,i:int):
	if l.page in ["pack","relics"]:
		for n in 3:_row(v,l.weapon(n),["Не создано","В сумке","Надето"][l.relics[n]],[BLADE,SHIELD,LEAF][n])
		var actions:=[]
		if l.relics[i]:actions=[["equip","Снять" if l.relics[i]==2 else "Надеть"]]
		elif l.page=="relics":actions=[["forge","Создать и надеть"]]
		_body(v,l.weapon(i),"Редкая работа городских мастеров. Усиливает обычный комплект, сохраняя все его свойства. Для изготовления принеси в мастерскую готовые изделия.",
			[l.POWERS[i],"Создано" if l.relics[i] else l.cost(l.RELICS[i],true)],actions)
		return
	for n in 3:_row(v,Lore.PROFESSIONS[n],"%s   × %d"%[Lore.GOODS[n],l.goods[n]],WORK_ICON[n])
	_row(v,"Реликвии","Создано   %d/3"%(3-l.relics.count(0)),BLADE)
	if i==3:
		_body(v,"Мастер особых заказов","Из ремесленных товаров можно сделать редкое оружие, латы и оберег. Их можно носить вместе и снимать в путевом журнале.",
			["Надето   %d/3"%l.relics.count(2)],[["go_relics" if l.page=="forge" else "go_pack","Реликвии"]])
	else:
		var skill:String=RANKS[l.rank(l.mastery[i])]
		_body(v,Lore.GOODS[i],"Чем выше навык, тем чаще получается двойная партия. Для новых рангов выполни 3, 8 и 16 работ.",
			[l.cost(Lore.RECIPES[i]),"%s   %s    ·    Двойная партия через %d"%[skill,_progress(l.mastery[i]),l.period(i)-l.mastery[i]%l.period(i)]],
			[["craft","Создать × %d"%l.yield_count(i)]] if l.page=="forge" else [])
		v.tip="В рецепте сначала указано, сколько материалов есть в сумке, затем — сколько требуется."

func _guilds(v,l,i:int):
	for n in 3:_row(v,Lore.GUILDS[n],("В гильдии   ·   " if n==l.guild else "")+TERMS[n],GUILD_ICON[n])
	_row(v,"Совет кланов",l.g.politics.clan(l.g.politics.member),EMBLEM)
	if i==3:
		_body(v,"Совет кланов","Здесь решают, кто владеет замками. Вступи в один из восьми кланов или создай свой. Присяга гильдии при этом сохранится.",["Владелец   ·   "+l.g.politics.clan(l.g.politics.owner(l.city))],[["council","Войти в совет"]])
		return
	var powers:=["За каждый ранг получаешь +1% к защите в бою.","С ранга «Соратник» двойная партия в мастерской выпадает на одну работу чаще.","За каждый ранг скупщик платит на 2 серебра больше за товар."]
	var points:int=l.standing[i]
	var member:bool=l.guild==i
	_body(v,Lore.GUILDS[i],powers[i]+" Вступи и сдавай поручения в любом городе, чтобы получить следующий ранг. При смене гильдии звание сохранится.",
		["Заслуги   "+_progress(points),BADGES[l.rank(points)] if member else "Действует только бонус текущей гильдии"],
		[] if member else [["join","Вступить бесплатно" if l.guild<0 else "Перейти за 15 серебра"]])
	v.tip="Одно выполненное поручение даёт одну заслугу. Новые ранги открываются при 3, 8 и 16."

func _board(v,l,i:int,town:Array):
	for n in 4:_row(v,Lore.ORDERS[n],["Помощь горожанам","Дозор на тракте","Доставить обоз","Разведка глубин"][n],JOB_ICON[n])
	var job:Dictionary=l.offer(l.city,i)
	var titles:=[town[1],"Безопасные дороги","Попутный груз","Секретные ходы"]
	var stories:=[town[2]+" Принеси материалы к доске в этом городе.",
		"Победи трёх противников в этом регионе. За наградой возвращайся к местной доске.",
		"Проведи повозку за стенами на суше. В дороге случится происшествие. Реши его и отдай груз у доски в городе назначения.",
		"Зайди в местное подземелье. Открой сундук, найди секрет или победи главаря. Вернись к доске за наградой."]
	var facts:=["Требуется   ·   %s × %d"%[l.g.gear.label(job.mat),job.goal],"Победить   ·   3 противника","Куда   ·   "+l.w.hub_name(job.to),"Подземелье   ·   "+l.w.hub_name(l.city)]
	var waiting:bool=l.cooldown[l.city]>0.
	_body(v,titles[i],stories[i],[facts[i],"Награда   ·   %d серебра    ·    Репутация   +2"%l.reward(job)],
		[] if waiting else [["take","Взять поручение"]])
	v.tip="Новые поручения через "+_clock(l.cooldown[l.city])+" игры. В другом городе можно взять работу сразу." if waiting else "Можно вести одно поручение. Состояние и отметка на карте доступны в путевом журнале."

func _order(v,l,i:int):
	var o:Dictionary=l.order
	var dest:String=l.w.hub_name(o.to)
	var claim:bool=l.page=="board" and l.city==o.to and l.ready()
	_row(v,Lore.ORDERS[o.kind],l.w.hub_name(o.from),JOB_ICON[o.kind])
	_row(v,"Отказаться","Освободить место",SCROLL)
	if i==1:
		_body(v,"Отмена поручения","Потеряешь текущий прогресс и сможешь сразу взять другое поручение.",[l.brief()],[["go_cancel","Отказаться"]])
		return
	var actions:=[["pin","На карте"]]
	var text:String=["Принеси к доске материал из сумки. Его можно собрать в пути или купить на рынке.","Побеждай противников в регионе выдачи поручения.","Двигайся по суше за пределами города. Обоз следует за тобой. Встреча на дороге ждёт на безопасном участке тракта.","Найди сундук или секрет в подземелье этого региона либо победи там главаря."][o.kind]
	if l.ready():
		text="Груз готов к передаче. Подойди к доске или начальнику караула в городе назначения." if o.kind in [0,2] else "Задание выполнено. Забери награду у доски или начальника караула в городе выдачи."
		if claim:actions.push_front(["claim","Сдать задание"])
	elif l.is_escort():
		if o.stage==1:
			text="В дороге случилась беда. Выйди на сушу подальше от города и противников и выбери, как уладить дело."
			actions.push_front(["road","К каравану"])
		elif o.stage==2:text="Разбойники остановили твой обоз. Отметь место на карте и уничтожь всю засаду."
	_body(v,l.brief(),text,["Сдача   ·   "+dest,"Награда   ·   %d серебра    ·    Репутация   +2"%l.reward(o)],actions)

func _journal(v,l,i:int):
	var member:bool=l.guild>=0
	var guild:String=Lore.GUILDS[l.guild] if member else "Нет гильдии"
	_row(v,"Поручение","Нет поручения" if l.order.is_empty() else l.brief(),SCROLL)
	_row(v,"Усадьба",l.home_name(),HOUSE)
	_row(v,"Мастерство","Ремёсла и реликвии",BLADE)
	_row(v,"Гильдия",guild,SHIELD)
	_row(v,"Репутация",l.w.hub_name(l.city),EMBLEM)
	_row(v,"Торговый круг",l.shop.title(l.g),WHEEL)
	match i:
		0:
			if l.order.is_empty():_body(v,"Свободный день","В каждом городе есть доска поручений. Найди её или поговори с караульным. Выбирай поставки, охоту, сопровождение караванов или походы в подземелья.",["Активных поручений нет"])
			elif l.is_escort() and l.order.stage==1:
				_body(v,Lore.EXPEDITION[l.order.event][0],"Реши, как помочь караванщику. Вернуться к повозке можно на суше за городом, когда рядом нет противников.",
					["Сдача   ·   "+l.w.hub_name(l.order.to)],[["road","К каравану"],["go_contracts","К поручению"]])
			else:_body(v,Lore.ORDERS[l.order.kind],"Возвращайся к доске в указанном городе за наградой. Здесь можно прочитать условия, отметить цель на карте или отказаться от задания.",
				[l.brief(),"Сдача   ·   "+l.w.hub_name(l.order.to)],[["go_contracts","К поручению"]])
		1:
			var crops:=[]
			for n in 3:
				if l.crops[n]>0.:crops.append(Lore.SEEDS[n]+"   "+_crop(l,n))
			if crops.is_empty():crops=["Пока ничего не посажено"]
			_body(v,l.home_name(),"Ищи жилой дом внутри города. Купчая за 35 серебра даёт доступ к личному сундуку и обустройству дома." if l.home<0 else "Сундук и теплица доступны в доме. Если надумаешь переехать, обратись за купчей в другом городе.",crops)
		2:_body(v,"Городские мастера","В мастерской делай товары из сырья. Скупщик на рынке платит за изделия. Редкие вещи можно носить вместе с обычным снаряжением.",["Создано реликвий   %d/3"%(3-l.relics.count(0))],[["go_skills","Ремёсла"],["go_pack","Реликвии"]])
		3:_body(v,guild,"Выбери гильдию в замке. Сдавай городские поручения и получай новые звания. Бонус действует, пока состоишь в гильдии.",
			[("Заслуги   "+_progress(l.standing[l.guild])) if member else "Первая присяга бесплатна",["Защита   +%d%%"%l.rank(l.standing[0]),"Чаще двойные партии с ранга «Соратник»","Продажа изделий   +%d серебра"%(2*l.rank(l.standing[2]))][l.guild] if member else "Повторная присяга за 15 серебра"])
		5:
			var point:int=l.shop.destination(l.shop.parcel) if l.shop.parcel>=0 else l.city
			_body(v,l.shop.title(l.g),"В лавке каждого города есть особый груз. Вскрой в рюкзаке, чтобы получить припасы, или довези до покупателя за серебро и печать. Каждые три разные печати дают +3 к здоровью.",
				["Печати   %d/36    ·    Здоровье   +%d"%[l.shop.stamps.size(),l.shop.health()],"Местный рынок   ·   "+l.w.hub_name(point)],[["pin_shop","Отметить рынок"]])
		4:_body(v,Lore.BADGES[l.reputation_rank()],"Мнение горожан влияет на награды, цены скупки и плату за отдых. При сдаче поручения растёт репутация в этом городе.",
			["Репутация   "+_progress(l.reputation[l.city]),"Благословение храма   "+_clock(l.blessing) if l.blessing>0. else "Нет благословения храма"])
