extends RefCounted

# State belongs to a hero, not to the app clock. Only chartered settlements
# participate. A 0.20 hero keeps every old price, owner and garrison until
# the first charter is signed. Residents stay when the banner changes.
const PERIOD:=90
const MAX_FOOD:=18
const MAX_CASH:=90
const GARRISON_CARGO:=5
const PROJECTS:=["Мельница","Торговый двор","Бастион"]
const POLICIES:=["Льготы","Пошлина","Ополчение"]
const ORDERS:=["Инженеры","Лекари","Залп клана","Катапульта","Осадная башня"]
const CATAPULT:=3
const TOWER:=4
const People=preload("res://residents/people.gd")
const SERVICE:=["Стража","Ремесло","Торговля"]
const SIGNING_PAY:=6
const IDLE:=1
const CELL_HIDDEN:=1
const CELL_WATCH:=2
const CELL_GATE:=3
const LIMITS:=[3,3,3,24,MAX_FOOD,MAX_CASH,2,1]
const SECTION:="council"
var g
var w
var c
var towns:={}
var works:={}
var workers:={}
var cells:={}
var trip:={}
var order:={}
var elapsed:=0.
var news:=""
var ui=preload("res://lands21/page.gd").new()
var area:=0
var dest:=1
var tab:=0
var site:=0
var plan:=0
var engineering:=false
var previous:=""
var msg:=""
var error:=false
var confirm:=""

func setup(game):
	g=game
	w=g.wild
	c=g.politics
	fresh()

func fresh():
	towns.clear()
	works.clear()
	workers.clear()
	cells.clear()
	order.clear()
	trip.clear()
	elapsed=0.
	news=""
	area=0
	dest=1
	tab=0
	site=0
	plan=0
	engineering=false
	previous=""
	msg=""
	confirm=""
	error=false

func valid(i:Variant)->bool:return i is int and i>=0 and i<w.count()
func _ints(row:Variant,limits:Array)->bool:
	if not row is Array or row.size()!=limits.size():return false
	for k in row.size():
		if not row[k] is int or row[k]<0 or row[k]>limits[k]:return false
	return true

func write(cfg:ConfigFile):
	for key in ["towns21","works21","clock21","trip21","order21","last21","workers31","cells31"]:
		if cfg.has_section_key(SECTION,key):cfg.erase_section_key(SECTION,key)
	if towns.is_empty():return
	var book:={}
	for i in towns:
		var t:Dictionary=towns[i]
		book[i]=[t.rank[0],t.rank[1],t.rank[2],t.homes,t.food,t.cash,t.law,int(t.lock)]
	cfg.set_value(SECTION,"towns21",book)
	cfg.set_value(SECTION,"clock21",elapsed)
	cfg.set_value(SECTION,"works21",works.duplicate(true))
	if not workers.is_empty():cfg.set_value(SECTION,"workers31",workers.duplicate(true))
	if not cells.is_empty():cfg.set_value(SECTION,"cells31",cells.duplicate())
	cfg.set_value(SECTION,"last21",news)
	if not trip.is_empty():
		var dispatch:=[trip.from,trip.to,int(trip.aid),trip.left]
		if trip.has("owners"):dispatch.append_array(trip.owners)
		cfg.set_value(SECTION,"trip21",dispatch)
	if not order.is_empty():cfg.set_value(SECTION,"order21",[order.area,order.clan,order.id])

func read_save(cfg:ConfigFile):
	fresh()
	var book=cfg.get_value(SECTION,"towns21",{})
	if not book is Dictionary:return
	for i in book:
		var row=book[i]
		if not valid(i) or not _ints(row,LIMITS) or row[3]<4:continue
		if row[0]+row[1]+row[2] not in range(1,7):continue
		towns[i]={"rank":row.slice(0,3),"homes":row[3],"food":row[4],"cash":row[5],"law":row[6],"lock":row[7]==1}
	var contracts=cfg.get_value(SECTION,"workers31",{})
	if contracts is Dictionary:
		for i in contracts:
			var row=contracts[i]
			if not towns.has(i) or not _ints(row,[4,4,4,4]):continue
			if row.count(2)<=1 and row.count(3)<=1 and row.count(4)<=1:
				workers[i]=row.duplicate()
	var resistance=cfg.get_value(SECTION,"cells31",{})
	if resistance is Dictionary:
		for i in resistance:
			if towns.has(i) and resistance[i] is int and resistance[i] in [CELL_HIDDEN,CELL_WATCH,CELL_GATE]:
				cells[i]=resistance[i]
	var time=cfg.get_value(SECTION,"clock21",0.)
	if (time is int or time is float) and is_finite(float(time)) and time>=0. and time<PERIOD:elapsed=float(time)
	var text=cfg.get_value(SECTION,"last21","")
	if text is String:news=text.left(124)
	var plans=cfg.get_value(SECTION,"works21",{})
	if plans is Dictionary:
		for i in plans:
			var row=plans[i]
			if not valid(i) or not towns.has(i) or not _ints(row,[2,60]):continue
			if used(i)<6 and rank(i,row[0])<3 and row[1]>0:works[i]=row.duplicate()
	var dispatch=cfg.get_value(SECTION,"trip21",[])
	if _ints(dispatch,[w.count()-1,w.count()-1,1,144]) and towns.has(dispatch[0]) and dispatch[0]!=dispatch[1]:
		trip={"from":dispatch[0],"to":dispatch[1],"aid":dispatch[2]==1,"left":dispatch[3]}
	elif _ints(dispatch,[w.count()-1,w.count()-1,1,144,8,8]) and dispatch[2]==1:
		if towns.has(dispatch[0]) and towns.has(dispatch[1]) and dispatch[0]!=dispatch[1] and dispatch[5]==c.CUSTOM:
			trip={"from":dispatch[0],"to":dispatch[1],"aid":true,"left":dispatch[3],"owners":dispatch.slice(4)}
	var supply=cfg.get_value(SECTION,"order21",[])
	if _ints(supply,[w.count()-1,8,TOWER]) and rank(supply[0],2)>0 and (supply[2]<CATAPULT or supply[1]==c.CUSTOM):
		order={"area":supply[0],"clan":supply[1],"id":supply[2]}

func rank(i:int,n:int)->int:return towns[i].rank[n] if towns.has(i) else 0
func buildings(i:int)->Vector3i:return Vector3i(rank(i,0),rank(i,1),rank(i,2))
func used(i:int)->int:return rank(i,0)+rank(i,1)+rank(i,2)
func slots(i:int)->int:
	if not towns.has(i):return 3
	return 3+clampi((towns[i].homes-6)/4,0,3)
func state(i:int)->String:
	if not towns.has(i):return "Нет грамоты"
	if towns[i].food==0:return "Нужны припасы"
	return ["Слобода","Посад","Город","Столица края"][slots(i)-3]
func hostile(i:int)->bool:return c.treaties[c.owner(i)]<0
func militia(i:int)->bool:return towns.has(i) and towns[i].law==2 and towns[i].food>0 and c.allied(i)
func strength(i:int)->int:
	if not towns.has(i) or towns[i].food==0:return 0
	return int(rank(i,2)>=2)+int(militia(i))+int(on_duty(i,0))
func walls(i:int)->int:return 16*rank(i,2)
func duty(i:int)->int:
	if not towns.has(i):return 0
	return [-1,1,0][towns[i].law]+int(towns[i].food==0)-int(on_duty(i,2) and c.danger[i]<2)
func subsidy(i:int)->int:return int(rank(i,1)>=2 and towns[i].food>0)

func delta(i:int)->int:
	var t:Dictionary=towns[i]
	var harvest:=1+rank(i,0)+int(g.realm.supply(i)>0)
	var need:int=1+floori(float(t.homes)/10.)+int(c.danger[i]>=2)+int(militia(i))+c.arsenal.upkeep(c,i)+int(on_duty(i,0))
	return harvest-need-int(c.damage[i]>=60)
func income(i:int)->int:
	var t:Dictionary=towns[i]
	if c.danger[i]>=2 or t.food+delta(i)<=0:return 0
	var gross:int=1+rank(i,1)*2+floori(float(t.homes)/10.)+[0,3,-1][t.law]
	return maxi(0,gross-c.damage[i]/40)
func _season(i:int):
	var t:Dictionary=towns[i]
	var before:=strength(i)
	var cap:=slots(i)
	var net:=delta(i)
	var silver:=income(i)
	t.food=clampi(t.food+net,0,MAX_FOOD)
	t.cash=mini(MAX_CASH,t.cash+silver)
	t.lock=false
	if t.food==0:
		t.homes=maxi(4,t.homes-2)
		g.realm._shift(i,-1)
	elif c.danger[i]<2 and c.damage[i]<60:
		if t.food>=4:t.homes=mini(24,t.homes+(2 if t.law==0 else 1))
		if t.food>=10 and rank(i,1)>0:g.realm._shift(i,1)
	if strength(i)!=before or cap!=slots(i):c._mark(i)
	if slots(i)>cap:_record(w.hub_name(i)+" · "+state(i)+". Открыто ещё одно место под застройку.")

func _record(line:String):
	news=line.left(124)
	c._news(news)

# An active siege keeps the fighting scene in charge of all clocks. The
# council calls this only in unpaused gameplay. The integer edges make
# construction and caravans end in the same order at 30 and 60 Hz.
func tick(dt:float):
	if towns.is_empty() or dt<=0. or g.page!="" or g.siege.active or g.hp<=0.:return
	var before:=floori(elapsed+.0000001)
	elapsed+=dt
	var steps:=floori(elapsed+.0000001)-before
	if steps<=0:return
	elapsed=fposmod(elapsed+.0000001,float(PERIOD))-.0000001
	if elapsed<0.:elapsed=0.
	var dispatched:=trip.has("owners")
	for second in steps:
		for i in works.keys():
			works[i][1]-=1
			if works[i][1]==0:
				var work:int=works[i][0]
				works.erase(i)
				towns[i].rank[work]+=1
				c._mark(i)
				_record(w.hub_name(i)+" · "+PROJECTS[work]+" готова." if work==0 else w.hub_name(i)+" · "+PROJECTS[work]+" готов.")
				g.note(news,2.4)
		if trip.has("owners") and not convoy_owners_hold():
			_return_garrison()
		elif not trip.is_empty():
			trip.left=maxi(0,trip.left-1)
			if trip.left==0 and convoy_blockade().is_empty():_arrive()
		if (before+second+1)%PERIOD==0:
			for i in towns:_season(i)
	if dispatched and trip.is_empty():g.save_game()

func _post(text:String,bad:=true):
	confirm=""
	msg=text
	error=bad
func _save(text:String):
	_post(text,false)
	g.sound.play("loot")
	g.save_game()

func price(i:int,n:int)->Array:
	var level:=rank(i,n)
	if not towns.has(i):return [6,1,1,0]
	return [8+level*7+used(i)*2,1+level+int(n==2),1+level+int(n==0),30+level*15-10*int(on_duty(i,1))]
func build():
	if works.has(area):return _post("Сначала закончи нынешнюю стройку.")
	if rank(area,site)>=3:return _post("Эта постройка уже достигла III ступени.")
	if used(area)>=slots(area):return _post("Нет места. Увеличь число дворов или разбери ступень другой постройки.")
	var cost:=price(area,site)
	if g.town.data.silver<cost[0] or g.gear.stock(0)<cost[1] or g.gear.stock(1)<cost[2]:
		return _post("Не хватает материалов. Руду и древесину можно купить у городских торговцев.")
	g.town.data.silver-=cost[0]
	g.gear.materials[0]-=cost[1]
	g.gear.materials[1]-=cost[2]
	if not towns.has(area):
		towns[area]={"rank":[0,0,0],"homes":8,"food":6,"cash":0,"law":0,"lock":false}
		towns[area].rank[site]=1
		c._relation(c.owner(area),1)
		c._mark(area)
		_record(w.hub_name(area)+" · Получена грамота. Первая постройка — "+PROJECTS[site]+".")
		return _save(news)
	works[area]=[site,cost[3]]
	_save("Материалы переданы. Стройка займёт %d с игры."%cost[3])
func dismantle():
	if works.has(area) or used(area)<=1 or rank(area,site)==0:return _post("Нельзя разобрать единственную постройку или незавершённый объект.")
	if site==2 and not order.is_empty() and order.area==area:return _post("Бастион готовит отряд. Дождись сражения.")
	if confirm!="remove":
		confirm="remove"
		msg="Разобрать одну ступень без возврата ресурсов? Нажми ещё раз."
		error=true
		return
	towns[area].rank[site]-=1
	c._mark(area)
	_save("Площадка освобождена.")
func enact(n:int):
	var t:Dictionary=towns[area]
	if t.law==n:return _post("Этот указ уже действует.",false)
	if t.lock:return _post("Указ можно изменить после следующего сбора.")
	if n==2 and not c.allied(area):return _post("Для ополчения нужен союз с местным кланом.")
	t.law=n
	t.lock=true
	c._mark(area)
	_save("Новый указ · "+POLICIES[n])
func take():
	var t:Dictionary=towns[area]
	if t.cash==0:return _post("Казна пока пуста.")
	if g.town.data.silver>9223372036854775807-t.cash:return _post("Кошелёк полон.")
	var payout:int=t.cash
	t.cash=0
	g.town.data.silver+=payout
	_save("Из казны получено %d серебра."%payout)
func provision():
	var t:Dictionary=towns[area]
	if t.food>=MAX_FOOD:return _post("Амбар полон.")
	var item:int=w.resources(area)[0]
	if g.gear.stock(item)<1:return _post("Нужен местный материал · "+g.gear.label(item)+".")
	g.gear.materials[item]-=1
	t.food=mini(t.food+4,MAX_FOOD)
	c._mark(area)
	_save("Запас пополнен. В амбаре %d из %d."%[t.food,MAX_FOOD])

func arm_garrison():
	var warning:String=c.arsenal.stock(c,area)
	if warning!="":
		_post(warning)
		return
	_save("Оружейный склад пополнен · %d / %d."%[c.arsenal.arms(area),c.arsenal.MAX_ARMS])

func resident(i:int,n:int)->String:
	return People.who(i*4+n)

func roster(i:int)->Array:
	return workers.get(i,[0,0,0,0])

func has_station(i:int,role:int)->bool:
	return (role!=0 or rank(i,2)>0) and (role!=2 or rank(i,1)>0)

func on_duty(i:int,role:int)->bool:
	return workers.has(i) and c.owner(i)==c.CUSTOM and towns[i].food>=3 and has_station(i,role) and role+2 in workers[i]

func enroll(n:int):
	if not c.arsenal.eligible(c,area):return _post("Набирать жителей можно в своём городе с грамотой.")
	var crew:=roster(area)
	if crew[n]!=0:return _post("Житель уже на службе.",false)
	if g.town.data.silver<SIGNING_PAY:return _post("Для набора нужно %d серебра."%SIGNING_PAY)
	g.town.data.silver-=SIGNING_PAY
	crew[n]=IDLE
	workers[area]=crew
	_save(resident(area,n)+" · в списке добровольцев.")

func assign(n:int,role:int):
	if not c.arsenal.eligible(c,area):return _post("Назначать на службу можно в своём городе с грамотой.")
	var crew:=roster(area)
	if crew[n]==0:return _post("Сначала найми жителя.")
	var station:=role+2
	if crew[n]==station:
		crew[n]=IDLE
		c._mark(area)
		return _save(resident(area,n)+" · в резерве.")
	if station in crew:return _post("Это место уже занято. Сначала переведи назначенного жителя в резерв.")
	if not has_station(area,role):
		return _post("Для стражи нужен бастион." if role==0 else "Для торговли нужен торговый двор.")
	crew[n]=station
	c._mark(area)
	_save("%s · %s."%[resident(area,n),SERVICE[role]])

func resistance(i:int)->int:
	if c.member!=c.CUSTOM or c.owner(i)==c.CUSTOM:return 0
	return cells.get(i,0)

func aid_resistance(method:int):
	if resistance(area)!=CELL_HIDDEN:return _post("Подполье уже получило приказ или распущено.")
	if method==CELL_WATCH:
		var material:int=w.resources(area)[0]
		if g.gear.stock(material)<2:return _post("Нужно 2 местных материала · "+g.gear.label(material)+".")
		g.gear.materials[material]-=2
	else:
		if g.town.data.silver<8:return _post("Для оплаты гонца нужно 8 серебра.")
		g.town.data.silver-=8
	cells[area]=method
	_save("На рассвете дозор присоединится к штурму." if method==CELL_WATCH else "Гонец узнал смену караула. К штурму внутренний засов ослабят.")

func change_occupation(i:int,old:int):
	if workers.has(i):
		for n in workers[i].size():
			if workers[i][n]>IDLE:workers[i][n]=IDLE
	if not order.is_empty() and order.area==i and order.id>=CATAPULT and c.owner(i)!=c.CUSTOM:
		order.clear()
	if c.owner(i)==c.CUSTOM:
		cells.erase(i)
	elif towns.has(i) and (old==c.CUSTOM or cells.has(i)):
		cells[i]=CELL_HIDDEN

func _rivalry(i:int)->int:
	var id:int=c.owner(i)
	return 2 if c.member==id else c.treaties[id]
func journey(i:int,j:int)->int:return 36+mini(108,roundi(w.center(i).distance_to(w.center(j))*.15))
func proceeds(i:int,j:int)->int:
	var demand:=maxi(0,-g.realm.supply(j))
	var distance:=journey(i,j)
	var local:int=w.resources(i)[0]
	var market:=2 if w.trade.wanted(j)==local else (-1 if w.trade.ample(j)==local else 0)
	return 4+2*rank(i,1)+int(distance/18)+demand*3+maxi(0,_rivalry(j))+market
func influence(i:int)->int:return 2 if c.danger[i]>=2 or c.damage[i]>=40 or g.realm.supply(i)<0 else 1
func garrison_destination(i:int)->bool:
	return c.arsenal.active(c,i) and c.allied(i)

func convoy_owners_hold()->bool:
	return trip.owners==[c.owner(trip.from),c.owner(trip.to)]

func convoy_blockade()->String:
	if hostile(trip.from) or hostile(trip.to):
		return "Граница закрыта. Нужен мир с обоими городами."
	if trip.has("owners"):
		for i in [trip.from,trip.to]:
			if c.danger[i]>=2 and g.realm.supply(i)<=-2:
				return "Тракт перекрыт у «%s». Снизь угрозу или восстанови подвоз."%w.hub_name(i)
	return ""

func supply_garrison():
	if not trip.is_empty():return _post("Первый обоз ещё в пути.")
	if not c.allied(area):return _post("Обоз снабжения отправляется из владения своего клана или союзника.")
	if dest==area or not valid(dest) or not garrison_destination(dest):
		return _post("Выбери своё поселение с оружейным складом.")
	if towns[area].food<GARRISON_CARGO:return _post("Для обоза снабжения нужно %d запасов."%GARRISON_CARGO)
	if towns[dest].food>=MAX_FOOD:return _post("Амбар назначения полон.")
	towns[area].food-=GARRISON_CARGO
	trip={"from":area,"to":dest,"aid":true,"left":journey(area,dest),"owners":[c.owner(area),c.owner(dest)]}
	c._mark(area)
	_save("Обоз снабжения отправлен в «%s» · %d запасов."%[w.hub_name(dest),GARRISON_CARGO])

func _return_garrison():
	var i:int=trip.from
	var returned:=0
	if c.owner(i)==trip.owners[0]:
		returned=mini(GARRISON_CARGO-1,MAX_FOOD-towns[i].food)
		towns[i].food+=returned
		c._mark(i)
	trip.clear()
	_record("Обоз снабжения вернулся · в амбар принято %d запасов."%returned if returned>0 else "Обоз снабжения потерял груз.")
	g.note(news,3.8)

func ship(aid:bool):
	if not trip.is_empty():return _post("Первый обоз ещё в пути.")
	if not valid(dest) or dest==area:return _post("Выбери другой город.")
	if hostile(dest):return _post("На границе война. Заключи перемирие в Совете кланов.")
	if not aid and rank(area,1)==0:return _post("Для торговли построй торговый двор. Помощь можно отправлять уже сейчас.")
	var units:=3 if aid else 2
	if towns[area].food<units:return _post("В амбаре недостаточно запасов.")
	if not aid and towns[area].cash+proceeds(area,dest)>MAX_CASH:return _post("Сначала забери серебро из казны.")
	towns[area].food-=units
	trip={"from":area,"to":dest,"aid":aid,"left":journey(area,dest)}
	c._mark(area)
	_save("Обоз отправлен в "+w.hub_name(dest)+". Время в пути · %d с."%trip.left)
func _arrive():
	var i:int=trip.from
	var j:int=trip.to
	var aid:bool=trip.aid
	var garrison:=trip.has("owners")
	trip.clear()
	var label:String=w.hub_name(i)+" → "+w.hub_name(j)
	if garrison:
		var accepted:=mini(GARRISON_CARGO,MAX_FOOD-towns[j].food)
		towns[j].food+=accepted
		var surplus:=mini(GARRISON_CARGO-accepted,MAX_FOOD-towns[i].food)
		towns[i].food+=surplus
		c._mark(i)
		if accepted>0:g.realm.deliver(j)
		_record("%s · Гарнизон принял %d запасов. Возврат в амбар · %d."%[label,accepted,surplus])
	elif aid:
		var points:=influence(j) if c.member>=0 and c.allied(i) else 0
		c._earn(points)
		c._relation(c.owner(j),1)
		g.life.reputation[j]+=1
		g.realm.deliver(j,2)
		c.danger[j]=maxi(0,c.danger[j]-1)
		if towns.has(j):towns[j].food=mini(MAX_FOOD,towns[j].food+3)
		_record("%s · Помощь принята. Слава +1, влияние +%d."%[label,points])
	else:
		var earned:=mini(MAX_CASH-towns[i].cash,proceeds(i,j))
		towns[i].cash+=earned
		g.realm.deliver(j)
		_record("%s · В казну поступило %d серебра."%[label,earned])
	c._mark(j)
	g.note(news,3.8)

func recall():
	if trip.is_empty():return
	if confirm!="recall":
		confirm="recall"
		msg="Вернуть обоз? Один запас уйдёт на обратную дорогу. Нажми ещё раз."
		error=true
		return
	if trip.has("owners"):
		_return_garrison()
		return _save(news)
	var i:int=trip.from
	var units:=2 if trip.aid else 1
	trip.clear()
	towns[i].food=mini(towns[i].food+units,MAX_FOOD)
	c._mark(i)
	_save("Обоз отозван. В амбаре %d запасов."%towns[i].food)

func commission():
	if not order.is_empty():return _post("Сначала используй подготовленный приказ.")
	if c.member<0 or not c.allied(area):return _post("Вступи в местный клан или заключи с ним союз.")
	if rank(area,2)<1:return _post("Для подготовки приказа нужен бастион.")
	var equipment:=plan>=CATAPULT
	var food_cost:=4 if equipment else 3
	if c.influence[c.member]<1 or towns[area].food<food_cost:return _post("Нужно %d запаса и 1 влияние."%food_cost)
	if equipment:
		if not c.arsenal.eligible(c,area) or not on_duty(area,1) or c.arsenal.arms(area)<2:
			return _post("Для орудия нужны свой бастион, работающий ремесленник и 2 оружия на складе.")
		c.arsenal.stores[area]-=2
	towns[area].food-=food_cost
	c.influence[c.member]-=1
	order={"area":area,"clan":c.member,"id":plan}
	c._mark(area)
	_save("Готово · "+ORDERS[plan]+". Во время осады сам выбери момент для приказа.")

func deploy(s):
	s.reserve21=-1
	if order.is_empty() or c.member!=order.clan or not c.allied(order.area):return
	if order.id>=CATAPULT and (s.defending or c.owner(order.area)!=c.CUSTOM):return
	s.reserve21=order.id
	order.clear()
	if s.reserve21==CATAPULT:
		s.use_catapult()
		s.reserve21=-1
		g.note("Катапульта готова. Подойди к орудию для залпа.",3.)
		return
	if s.reserve21==TOWER:s.fort.add_siege_tower()
	g.note("Подготовлен приказ · "+ORDERS[s.reserve21]+". Один раз за бой.",3.)

func aftermath(i:int,won:bool,defense:bool,changed:bool,old:=-1):
	if not towns.has(i):return
	var t:Dictionary=towns[i]
	if changed:
		change_occupation(i,old)
		t.food=maxi(0,t.food-3)
		t.cash=t.cash/2
		t.homes=maxi(4,t.homes-2)
		t.law=0
		t.lock=false
		_record(w.hub_name(i)+" · После смены власти потеряны два двора и половина казны.")
	elif won and defense:
		t.food=mini(MAX_FOOD,t.food+2)
		t.cash=mini(MAX_CASH,t.cash+6)
		_record(w.hub_name(i)+" · Стены устояли. В казну поступило 6 серебра.")
	else:t.food=maxi(0,t.food-1)
func event(kind:String,i:int):
	if kind!="contract" or not towns.has(i):return
	towns[i].food=mini(MAX_FOOD,towns[i].food+2)
