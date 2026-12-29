extends RefCounted

const Lore=preload("res://life/lore.gd")
const IMPROVEMENTS=["Очаг","Стеллаж","Теплица"]
const BUILD=[{1:3,0:1},{1:4,2:2},{1:3,3:2}]
const RELICS=[{0:2,2:1},{0:1,1:2},{1:1,2:2}]
const POWERS=["+6% к урону","+4% к защите","+24 к здоровью"]
const AMOUNT=[3,3,1]
const PRICE=[2,2,4]
const FEE=35
const SWITCH=15
const RENOWN=[0,3,8,16]
const COOLDOWN=90.
const BLESS_TIME=300.
const QUEST_TYPES=["supply","hunt","escort","ruins"]
var g
var w
var panel=preload("res://life/panel.gd").new()
var pages=preload("res://life/pages.gd").new()
var art=preload("res://life/relics.gd").new()
var cart=preload("res://life/convoy.gd").new()
var city:=0
var page:=""
var selected:=0
var stack:=[]
var message:=""
var greeting:=""
var speaker:=""
var bad:=false
var home:=-1
var built:=[0,0,0]
var chest:=[0,0,0,0,0,0,0]
var crops:=[0.,0.,0.]
var goods:=[0,0,0]
var mastery:=[0,0,0]
# 0 = unknown, 1 = forged, 2 = worn. Relics complement the workshop set.
var relics:=[0,0,0]
var guild:=-1
var standing:=[0,0,0]
var reputation:=[]
var cooldown:=[]
var blessing:=0.
var order:={}
var shop=preload("res://market/ledger.gd").new()
var shop_origin:=""

func setup(game):
	g=game
	w=g.wild
	fresh()

func fresh():
	shop.fresh()
	shop_origin=""
	home=-1
	guild=-1
	blessing=0.
	order.clear()
	cart.clear()
	for a in [built,chest,goods,mastery,relics,standing]:a.fill(0)
	crops.fill(0.)
	reputation.resize(w.count())
	reputation.fill(0)
	cooldown.resize(w.count())
	cooldown.fill(0.)
	stack.clear()
	page=""
	greeting=""
	speaker=""
	message=""
	bad=false

func write(cfg):
	shop.write(cfg)
	for key in ["home","built","chest","crops","goods","mastery","relics","guild","standing","reputation","cooldown","blessing","order"]:
		var value=get(key)
		cfg.set_value("life",key,value.duplicate(true) if value is Array or value is Dictionary else value)

func _read_list(cfg,key:String,limit:int,timer:=false):
	var target:Array=get(key)
	var saved=cfg.get_value("life",key,[])
	if not saved is Array:return
	for i in mini(target.size(),saved.size()):
		var n=saved[i]
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(n)):continue
		target[i]=clampf(n,0.,limit) if timer else clampi(int(n),0,limit)

func _num(src:Dictionary,key:String,low:int,high:int,fallback:int)->int:
	var n=src.get(key)
	if typeof(n)==TYPE_INT and n>=low and n<=high:return n
	return fallback

func read_save(cfg):
	fresh()
	if not cfg.has_section("life"):return
	shop.read_save(cfg)
	var id=cfg.get_value("life","home",-1)
	if id is int and id>=0 and id<w.count():home=id
	var group=cfg.get_value("life","guild",-1)
	if group is int and group>=0 and group<3:guild=group
	var grace=cfg.get_value("life","blessing",0.)
	if typeof(grace) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(grace)):blessing=clampf(grace,0.,BLESS_TIME)
	if home>=0:
		_read_list(cfg,"built",1)
		_read_list(cfg,"chest",300) # 30 base + 90 rack + 3 warehouse wings
		if built[2]:
			_read_list(cfg,"crops",130,true)
			for i in 3:crops[i]=minf(Lore.TIME[i],crops[i])
	for key in ["goods","mastery","standing","reputation"]:_read_list(cfg,key,1000000000)
	_read_list(cfg,"relics",2)
	_read_list(cfg,"cooldown",int(COOLDOWN),true)
	var saved=cfg.get_value("life","order",{})
	if not saved is Dictionary or saved.is_empty():return
	var area:=_num(saved,"from",0,w.count()-1,-1)
	var kind:=_num(saved,"kind",0,3,-1)
	if area<0 or kind<0:return
	order=offer(area,kind)
	# A pre-0.12.1 delivery keeps its original requirements after the
	# local deposits change. Never import the reward or an arbitrary quota.
	if kind==0:
		var former:int=w.data.RESOURCES[w.biome(area)][0]
		if _num(saved,"mat",0,5,-1)==former:
			order.mat=former
			order.goal=_quota(former)
	order.done=_num(saved,"done",0,order.goal,0)
	if kind==2:
		order.to=_num(saved,"to",0,w.count()-1,order.to)
		if order.to==area:order.to=destination(area)
		order.event=_num(saved,"event",0,Lore.EXPEDITION.size()-1,0)
		order.stage=_num(saved,"stage",0,3,0)
		var metres=saved.get("metres",0.)
		if typeof(metres) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(metres)):order.metres=clampf(metres,0.,cart.MIN_ROUTE)
		var p=saved.get("site")
		if p is Vector2 and p.is_finite() and w.inside(p):order.site=p
		elif order.stage==2:order.stage=0

func dress(body,clear:=false):
	art.wear(body,[0,0,0] if clear else relics)

func decorate():
	if not g.locals.active or g.locals.kind!="house" or not is_instance_valid(g.locals.root):return
	var nodes:=["HouseStove","HouseRack","HouseTray"]
	var walls:Array=g.locals.data.walls
	for i in 3:
		var obj=g.locals.root.get_node_or_null(nodes[i])
		if not is_instance_valid(obj):continue
		obj.visible=home==g.locals.region and bool(built[i])
		# The interior supplies the exact furniture footprints. Empty space
		# should be walkable until the player builds that piece.
		if not obj.has_meta("footprint"):
			for wall:Rect2 in walls:
				if wall.get_center().is_equal_approx(g.xz(obj.position)):
					obj.set_meta("footprint",wall)
					break
		if not obj.has_meta("footprint"):continue
		var footprint:Rect2=obj.get_meta("footprint")
		if not obj.visible:walls.erase(footprint)
		elif not walls.has(footprint):walls.append(footprint)
	g.locals.nav.setup(g.locals.data)

func health()->int:return shop.health()+(24 if relics[2]==2 else 0)
func power()->float:return (.06 if relics[0]==2 else 0.)+(.03 if blessing>0. else 0.)
func armor()->float:return (.04 if relics[1]==2 else 0.)+(.01*rank(standing[0]) if guild==0 else 0.)
func rank(value:int)->int:
	for i in [3,2,1]:
		if value>=RENOWN[i]:return i
	return 0
func reputation_rank()->int:return rank(reputation[city])
func capacity()->int:return (120 if built[1] else 30)+g.estate17.capacity_bonus()
func home_name()->String:return w.hub_name(home) if home>=0 else "Нет усадьбы"
func price(i:int)->int:
	return Lore.PRICES[i]+g.wheel34.price(g,city,i)+shop.Shops.premium(city,i)+g.politics.subsidy(city)+reputation_rank()+(rank(standing[2])*2 if guild==2 else 0)
func weapon(i:int)->String:
	if i==0:return ["Клинок рассвета","Посох глубин","Шип сумерек"][g.build.job]
	return ["","Латы дозорного","Сердце дуба"][i]
func rest_price()->int:
	return g.world26.rest_fee(city,maxi(1,2+g.wheel34.lodging(city)+g.politics.tariff(city)+floori(w.tier(city)/8.)-reputation_rank()))
func period(i:int)->int:return maxi(2,6-rank(mastery[i])-(1 if guild==1 and rank(standing[1])>=1 else 0))
func yield_count(i:int)->int:return 2 if (mastery[i]+1)%period(i)==0 else 1
func cost(recipe:Dictionary,processed:=false)->String:
	var needs:=[]
	for key in recipe:
		var label:String=Lore.GOODS[key] if processed else g.gear.label(key)
		var n:int=goods[key] if processed else g.gear.stock(key)
		needs.append("%s  %d/%d"%[label,n,recipe[key]])
	return "    ·    ".join(needs)
func _use(recipe:Dictionary,processed:=false)->bool:
	var stock:Array=goods if processed else g.gear.materials
	for i in recipe:
		if stock[i]<recipe[i]:
			_notice("Не хватает материалов. В рецепте указано, сколько есть и сколько нужно.",true)
			return false
	for i in recipe:stock[i]-=recipe[i]
	return true
func _pay(amount:int)->bool:
	if g.town.data.silver<amount:
		_notice("Не хватает серебра   ·   Нужно ещё %d"%(amount-g.town.data.silver),true)
		return false
	g.town.data.silver-=amount
	return true

func _emit(event:String,detail:=""):
	g.emit_event(event,city,detail)

func _notice(txt:String,error:=false):
	message=txt
	bad=error
	g.hud.queue_redraw()

func _commit(txt:String,refresh:=false):
	if refresh:
		g.refresh_gear()
		dress(g.hero)
	_notice(txt)
	g.sound.play("loot")
	g.save_game()

func open_shop():
	if not g.has_save or g.hp<=0 or g.page not in ["adventure","talk","caravan"]:return
	var origin:String=g.page
	var area:int=w.trade.hub if origin=="caravan" else g.locals.area()
	if origin=="talk" and (not g.in_city or g.town.speaker!="merchant"):return
	if origin=="caravan" and (w.trade.kind!="market" or not w.trade._near()):return
	open("market",area)
	shop_origin=origin
	_show("special",1 if shop.ready(area) else 0)

func open(kind:String,region:int):
	if kind not in Lore.NAMES or region<0 or region>=w.count():return
	w.stop_walk()
	shop_origin=""
	city=region
	stack.clear()
	_show(kind)
	speaker=""
	if kind in ["guard","merchant","citizen"] and not greeting.is_empty():
		for site in g.locals.sites.values():
			if site.get("say","")==greeting:
				speaker=site.title
				break
		_notice(greeting)
	else:greeting=""
	g.panel("life")

func _show(kind:String,row:=0):
	if page=="special":shop.portrait.close()
	if kind=="special":shop.show(self)
	page=kind
	selected=row
	_notice("")

func _go(kind:String,row:=0):
	stack.push_back([page,selected])
	_show(kind,row)

func back():
	if stack.is_empty():
		if page=="special":shop.portrait.close()
		page=""
		greeting=""
		speaker=""
		g.panel(shop_origin)
		shop_origin=""
	else:
		var prev=stack.pop_back()
		_show(prev[0],prev[1])

func draw(h):
	panel.paint(h,self,pages.make(self))

func command(cmd:String)->bool:
	if g.page!="life" or not cmd.begins_with("life_"):return false
	var action:=cmd.trim_prefix("life_")
	if action=="back":
		back()
		return true
	if action=="go_special" and page in ["market","merchant"]:
		_go("special",1 if shop.ready(city) else 0)
		return true
	var view:Dictionary=pages.make(self)
	if action.begins_with("row"):
		var n:=action.trim_prefix("row")
		if n.is_valid_int() and int(n)>=0 and int(n)<view.rows.size():
			selected=int(n)
			_notice("")
		return true
	# Validate against current choices as touch-up can arrive after a panel change.
	for option in view.actions:
		if option[0]!=action:continue
		if page=="special":shop.action(self,action)
		elif action.begins_with("go_"):_go(action.trim_prefix("go_"))
		else:_act(action,selected)
		break
	return true

func _act(action:String,i:int):
	match action:
		"mill_supply","mill_sleep":g.wheel34.order.trade(self,action)
		"guard26","repair26","deliver26":
			var message:String=g.world26.supply(city,action.trim_suffix("26"))
			if not message.is_empty():_notice(message)
		"council":g.politics.open()
		"estate":g.heirs.command("estate17")
		"pin_shop":
			if shop.parcel>=0:_notice(shop.pin_parcel(g))
			else:
				shop._pin(g,city)
				_notice("На карте отмечен рынок · "+w.hub_name(city))
		"buy","sell":
			var market=w.trade
			market.hub=city
			market.item=i
			market.amount=1
			market._refresh()
			market._deal(action=="buy")
			_notice(market.message,market.color==market.BAD)
			if not bad:_emit("trade",g.gear.label(i))
		"export":
			if goods[i]<=0:
				_notice("Сначала загляни к мастеру за ремесленным товаром.",true)
				return
			goods[i]-=1
			g.town.data.silver+=price(i)
			_emit("trade",Lore.GOODS[i])
			_commit("%s   ·   Выручено %d серебра"%[Lore.GOODS[i],price(i)])
		"rest","sleep":
			if g.hp>=g.max_hp and g.mana>=g.max_mana and g.potions>=3+g.town.data.bag:
				_notice("Ты уже полон сил. Зелья пополнены.")
				return
			if action=="rest" and not _pay(rest_price()):return
			g.hp=g.max_hp
			g.mana=g.max_mana
			g.potions=3+g.town.data.bag
			_commit("Отдых восстановил здоровье, ману и все зелья.")
		"bless":
			if not _pay(6):return
			blessing=BLESS_TIME
			_commit("Благословение   ·   Урон +3% на 5 минут игры",true)
		"join":
			if guild==i or (guild>=0 and not _pay(SWITCH)):return
			guild=i
			_emit("guild",str(i))
			_commit("Гильдия приняла твою присягу   ·   "+Lore.GUILDS[guild],true)
		"deed","move":
			if not _pay(FEE if home<0 else 20):return
			home=city
			decorate()
			_emit("house",str(city))
			_commit("Твой дом   ·   "+home_name())
		"build":
			var upgrade:=i-1
			if built[upgrade] or not _use(BUILD[upgrade]):return
			built[upgrade]=1
			decorate()
			_commit(IMPROVEMENTS[upgrade]+"   ·   Обустройство завершено")
		"plant":
			if crops[i]!=0. or not _pay(PRICE[i]):return
			crops[i]=Lore.TIME[i]
			_commit("Посажено   ·   "+Lore.SEEDS[i])
		"harvest":
			if crops[i]!=.0 and crops[i]<=.01:
				crops[i]=0.
				g.gear.materials[Lore.PLANT[i]]+=AMOUNT[i]
				_emit("harvest",str(i))
				_commit("Собрано   ·   %s × %d"%[g.gear.label(Lore.PLANT[i]),AMOUNT[i]])
		"deposit","withdraw":
			var add:=action=="deposit"
			if add and chest.reduce(func(a,b):return a+b,0)>=capacity():
				_notice("Сундук заполнен.",true)
				return
			if (add and g.gear.stock(i)<=0) or (not add and chest[i]<=0):
				_notice("В сумке нет этого материала." if add else "В сундуке нет этого материала.",true)
				return
			var change:=1 if add else -1
			chest[i]+=change
			if i==6:g.gear.pearls-=change
			else:g.gear.materials[i]-=change
			_commit(("В сундук   ·   " if add else "В сумку   ·   ")+g.gear.label(i))
		"craft":
			if not _use(Lore.RECIPES[i]):return
			var n:=yield_count(i)
			goods[i]+=n
			mastery[i]+=1
			_emit("craft",["ingot","cloth","rune"][i])
			_commit("Изготовлено   ·   %s × %d    ·    %s   +1"%[Lore.GOODS[i],n,Lore.PROFESSIONS[i]])
		"forge":
			if relics[i] or not _use(RELICS[i],true):return
			relics[i]=2
			_emit("craft","relic")
			_commit("Надето   ·   "+weapon(i),true)
		"equip":
			if not relics[i]:return
			relics[i]=1 if relics[i]==2 else 2
			_commit(("Надето   ·   " if relics[i]==2 else "Снято   ·   ")+weapon(i),true)
		"take":
			if not order.is_empty() or cooldown[city]>0.:return
			order=offer(city,i)
			if i==2:order.event=randi_range(0,Lore.EXPEDITION.size()-1)
			_commit("Поручение принято   ·   "+brief())
		"claim":_claim()
		"cancel":
			if escort_pack(_key()):w.packs.pacify(order.site)
			cart.clear()
			order.clear()
			back()
			if page=="contracts":back()
			selected=0
			_commit("Поручение отменено. Доска снова доступна.")
		"pin":
			w.waypoint=order.site if is_escort() and order.stage==2 else w.center(order.to)
			_commit("Цель отмечена на карте мира.")
		"resolve","fight":_event(action)
		"road":
			if cart.safe(w):
				w.stop_walk()
				_go("road")
			else:_notice("Найди спокойное место на суше за пределами городских стен.",true)

func destination(area:int)->int:
	var nearest:=-1
	var best:=INF
	for i in w.count():
		if i==area:continue
		var distance:float=w.center(area).distance_to(w.center(i))+maxi(0,w.level(i)-w.level(area))*10.
		if distance<best:
			best=distance
			nearest=i
	return nearest

func _quota(material:int)->int:return 2 if material>=4 else 3

func offer(area:int,kind:int)->Dictionary:
	var mat:int=w.resources(area)[0]
	var target:int=destination(area) if kind==2 else area
	var goal:int=[_quota(mat),3,1,1][kind]
	return {"kind":kind,"from":area,"to":target,"done":0,"goal":goal,"mat":mat,"event":0,"stage":0,"site":Vector2.ZERO,"metres":0.}

func reward(job:Dictionary)->int:
	var base:int=[job.goal*w.trade.VALUES[job.mat]+6,15,34,22][job.kind]
	return base+floori(w.tier(job.from)*.4)+rank(reputation[job.from])*2

func is_escort()->bool:return not order.is_empty() and order.kind==2
func _key()->String:return w.packs._quest_key(order.site) if is_escort() and order.stage==2 else ""
func escort_pack(key:String)->bool:return not key.is_empty() and key==_key()
func progress()->int:
	if order.is_empty():return 0
	if order.kind==0:return mini(order.goal,g.gear.stock(order.mat))
	if is_escort():return int(order.stage==3)
	return order.done
func ready()->bool:return not order.is_empty() and progress()>=order.goal

func _claim():
	if not ready() or city!=order.to:return
	if order.kind==0 and not _use({order.mat:order.goal}):return
	var money:=reward(order)
	var kind:int=order.kind
	var xp:int=[10,18,26,24][kind]
	reputation[city]+=2
	if order.from!=city:reputation[order.from]+=1
	if guild>=0:standing[guild]+=1
	cooldown[order.from]=COOLDOWN
	cart.clear()
	order.clear()
	selected=0
	g.refresh_gear()
	_emit("contract",QUEST_TYPES[kind])
	w.gain(xp,money,[])
	g.sound.play("loot")
	_notice("Поручение сдано   ·   +%d серебра   ·   +%d опыта   ·   +2 к репутации"%[money,xp])

func brief()->String:
	if order.is_empty():return ""
	if ready():return "К доске · "+w.hub_name(order.to)
	match order.kind:
		0:return "%s · %d/%d"%[g.gear.label(order.mat),progress(),order.goal]
		1:return "Охота · %d/%d"%[order.done,order.goal]
		2:
			if order.stage==1:return "Караван · происшествие"
			if order.stage==2:return "Караван · отбей засаду"
			return "Караван · "+w.hub_name(order.to)
		_:return "Подземелье · найди тайник"

func signal_event(kind:String,region:int,_detail:String=""):
	if order.is_empty() or region!=order.from or ready():return
	if order.kind==1 and kind=="kill":order.done+=1
	elif order.kind==3 and kind in ["chest","secret","boss"] and g.locals.active and g.locals.kind=="dungeon":order.done=1
	else:return
	g.note(brief(),2.3)

func _event(action:String):
	if not is_escort() or order.stage!=1 or not cart.safe(w):
		_notice("Нужен безопасный участок тракта вдали от стен.",true)
		return
	if action=="fight":
		order.stage=2
		order.site=w.pos()
		w.ambush(order.site,["scout","archer"])
		if not w.packs._ambushes.has(_key()):
			order.stage=1
			_notice("На этом тракте уже неспокойно. Отъедь подальше.",true)
			return
	else:
		match order.event:
			0:
				if not _pay(8):return
			1:
				if not _use({1:1}):return
			2:
				if not _use({3:2}):return
			3:
				if g.gear.stock(4)<1:
					_notice("Нужен кристалл. Покажи его дозорным или прими бой.",true)
					return
		order.stage=3
		g.save_game()
	stack.clear()
	back()
	g.note(brief(),2.5)

func tick(dt:float):
	if dt<=0. or not g.page.is_empty() or g.hp<=0.:return
	if blessing>0.:
		blessing=maxf(0.,blessing-dt)
		if blessing==0.:g.refresh_gear()
	for i in cooldown.size():
		if cooldown[i]>0.:cooldown[i]=maxf(0.,cooldown[i]-dt)
	for i in 3:
		if crops[i]>.01:
			crops[i]=maxf(.01,crops[i]-dt)
			if crops[i]<=.01:g.note("Созрел урожай   ·   "+Lore.SEEDS[i],2.2)
	if not is_escort():return
	if order.stage==2 and not w.packs._ambushes.has(_key()):
		order.stage=3
		g.note("Караван спасён   ·   "+brief(),2.8)
		g.save_game()
	if not w.active:
		cart.hide()
		return
	var travelled:float=cart.follow(g,w,dt)
	if order.stage!=0 or travelled==0.:return
	order.metres=minf(cart.MIN_ROUTE,order.metres+travelled)
	if order.metres>=cart.MIN_ROUTE and cart.safe(w):
		order.stage=1
		open("road",w.region(w.pos()))
		g.save_game()
