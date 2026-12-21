extends RefCounted

# The deed and the cellar remain those of the original town house. Moving
# brings the extensions along, without moving a separately chartered fort.
const TITLES:=["Дом","Склад","Мастерская","Конюшня"]
const TASKS:=["Обставь комнату","Расширь склад","Улучши верстак","Расширь конюшню"]
const PRICES:=[[0,0,0],[9,3,1],[14,2,3],[12,4,1]]
const RIDES:=[120,380,900]
const BATCH:=[1,3,5]
const STORAGE:=[1,5,20]
const TINT:=[Color("efc177"),Color("91debe"),Color("88c7ec"),Color("eaa38a")]
var g
var ui=preload("res://heirs/estate_panel.gd").new()
var ranks:=[0,0,0]
var lessons:=[0,0,0]
var ridden:=[0.,0.,0.]
var awarded:=0
var tab:=0
var selected:=0
var batch:=0
var source:=0
var msg:=""
var warning:=false

func setup(world):
	g=world
	fresh()

func fresh():
	ranks=[0,0,0]
	lessons=[0,0,0]
	ridden=[0.,0.,0.]
	awarded=0
	select(0)

func write(cfg):
	cfg.set_value("estate17","ranks",ranks.duplicate())
	cfg.set_value("estate17","awarded",awarded)
	cfg.set_value("estate17","lessons",lessons.duplicate())
	cfg.set_value("estate17","ridden",ridden.duplicate())

func read_save(cfg):
	fresh()
	if not cfg.has_section("estate17"):return
	var owned:bool=g.life.home>=0
	var level=cfg.get_value("estate17","ranks",[])
	if owned and level is Array:
		for i in mini(3,level.size()):
			if level[i] is int:ranks[i]=clampi(level[i],0,3)
	var claim=cfg.get_value("estate17","awarded",0)
	if claim is int:awarded=clampi(claim,0,3)
	var grade=cfg.get_value("estate17","lessons",[])
	var dist=cfg.get_value("estate17","ridden",[])
	for i in [1,2]:
		if g.stable.levels[i]<0:continue
		if dist is Array and dist.size()>i and (dist[i] is int or dist[i] is float) and is_finite(float(dist[i])):
			ridden[i]=clampf(float(dist[i]),0.,RIDES[2])
		if grade is Array and grade.size()>i and grade[i] is int:
			lessons[i]=clampi(grade[i],0,ranks[2])
			while lessons[i]>0 and ridden[i]<RIDES[lessons[i]-1]:lessons[i]-=1

func ride(id:int,distance:float):
	# Stable.tick only passes real strides. No credit for a teleport,
	# changing saddle, sailing, walking, or crossing the world map.
	if id in [1,2] and distance>0. and g.stable.levels[id]>=0:
		ridden[id]=minf(RIDES[2],ridden[id]+distance)

func rank(i:int)->int:
	if g.life.home<0:return 0
	return g.life.built.count(1) if i==0 else ranks[i-1]

func capacity_bonus()->int:return rank(1)*60
func stored()->int:return g.life.chest.reduce(func(a,b):return a+b,0)
func total()->int:return rank(0)+rank(1)+rank(2)+rank(3)
func region()->int:return g.life.home if g.life.home>=0 else g.locals.area()
func linked()->bool:return g.life.home>=0 and g.domain.home==g.life.home

func here()->bool:
	if not g.has_save or g.hp<=0. or g.siege.active or g.arena14.active:return false
	if g.locals.area()!=region():return false
	if g.locals.active:return g.locals.kind in ["city","estate","house","cellar","forge"]
	return g.in_city or (g.wild.active and g.domain.near_city())

func summary()->String:
	return "%s · %d/12"%[g.life.home_name(),total()] if g.life.home>=0 else "Купчая за 35 серебра"

func objective()->Dictionary:
	var area:=region()
	var town:String=g.wild.hub_name(area)
	var goal:="Купи дом за 35 серебра"
	var detail:="У ворот любого мирного города открой владение, чтобы приобрести дом. В городском доме можно сменить адрес за 20 серебра."
	if g.life.home>=0:
		if awarded==3:
			goal="Все постройки готовы"
			detail="На складе %d из %d мест. Можно собрать партию товаров или заняться выездкой."%[stored(),g.life.capacity()]
		else:
			for i in 4:
				if rank(i)<=awarded:
					goal=TASKS[i]+" · "+str(awarded+1)
					detail="Дом в городе «"+town+"». "+("Поставь очаг, стеллаж или теплицу в доме." if i==0 else price_line(i)+".")+" Когда все четыре здания достигнут этой ступени, забери жемчуг в доме."
					break
			if can_claim():
				goal="Забери жемчуг в доме"
				detail="Все четыре здания достигли ступени %d. Награду можно получить только один раз."%(awarded+1)
	return {"title":"Владение · "+town,"goal":goal,"detail":detail,"point":g.wild.center(area),"done":awarded==3}

func select(i:int):
	tab=i
	selected=maxi(1,g.stable.favorite()) if i==3 else 0
	batch=0
	source=0
	msg=""
	warning=false

func open():select(0)

func draw(h):ui.paint(h,self)

func _say(text:String,bad:=true):
	msg=text
	warning=bad
	g.hud.queue_redraw()

func _commit(text:String,refresh:=false):
	if refresh and g.locals.active and g.locals.kind=="estate":g.locals.streets.refresh(g.domain)
	g.save_game()
	g.sound.play("loot")
	_say(text,false)

func price(i:int)->Array:
	var step:=rank(i)+1
	return [PRICES[i][0]*step,PRICES[i][1]*step,PRICES[i][2]*step]

func price_line(i:int)->String:
	var cost:=price(i)
	return "Серебро %d   ·   Древесина %d   ·   Руда %d"%cost

func _buy():
	if g.life.home>=0:return
	if g.domain.surcharge(region())>0:return _say("Сначала погаси розыск в этом городе.")
	if g.town.data.silver<g.life.FEE:return _say("Нужно ещё %d серебра. Проверь поручения у доски."%(g.life.FEE-g.town.data.silver))
	g.town.data.silver-=g.life.FEE
	g.life.home=region()
	g.wild.known[g.life.home]=true
	g.life.decorate()
	g.emit_event("house",g.life.home,str(g.life.home))
	if g.locals.active and g.locals.kind=="estate":
		# Re-enter after the deed to lay out four new footprints. The old
		# position might otherwise be inside one of the new buildings.
		g.locals.enter(region(),"estate")
		g.heirs.command("estate17")
	select(0)
	_commit("Купчая у тебя. Выбери, что поставить в доме.",true)

func _build():
	if tab==0:
		if g.life.built[selected]:return
		var recipe:Dictionary=g.life.BUILD[selected]
		for k in recipe:
			if g.gear.stock(k)<recipe[k]:return _say("Не хватает материалов в рюкзаке.")
		for k in recipe:g.gear.materials[k]-=recipe[k]
		g.life.built[selected]=1
		g.life.decorate()
		_commit("Дом   ·   "+g.life.IMPROVEMENTS[selected],true)
		return
	if rank(tab)>=3:return
	var p:=price(tab)
	if g.town.data.silver<p[0] or g.gear.stock(1)<p[1] or g.gear.stock(0)<p[2]:
		return _say("Не хватает серебра или материалов в рюкзаке.")
	g.town.data.silver-=p[0]
	g.gear.materials[1]-=p[1]
	g.gear.materials[0]-=p[2]
	ranks[tab-1]+=1
	_commit("%s   ·   Ступень %d"%[TITLES[tab],rank(tab)],true)

func can_claim()->bool:return awarded<3 and rank(0)>awarded and ranks.min()>awarded

func _store(add:bool):
	var id:=selected
	var amount:int=STORAGE[batch]
	var n:=mini(amount,mini(g.gear.stock(id),g.life.capacity()-stored()) if add else g.life.chest[id])
	if n<=0:return _say("Не осталось места или материала в рюкзаке." if add else "На складе нет этого материала.")
	if not add and g.gear.stock(id)>9223372036854775807-n:return _say("Нет места в рюкзаке.")
	var delta:=n if add else -n
	g.life.chest[id]+=delta
	if id==g.gear.PEARL:g.gear.pearls-=delta
	else:g.gear.materials[id]-=delta
	_commit(("На склад" if add else "В рюкзак")+"   ·   %s × %d"%[g.gear.label(id),n])

func recipe_line()->String:
	var notes:=[]
	for k in g.life.Lore.RECIPES[selected]:
		var n:int=g.life.Lore.RECIPES[selected][k]*BATCH[batch]
		notes.append("%s %d/%d"%[g.gear.label(k),g.life.chest[k] if source else g.gear.stock(k),n])
	return "   ·   ".join(notes)

func product()->int:
	var n:int=BATCH[batch]
	var period:int=g.life.period(selected)
	return n+floori(float(g.life.mastery[selected]%period+n)/period)

func _craft():
	if rank(2)<=batch:return
	var recipe:Dictionary=g.life.Lore.RECIPES[selected]
	var inventory:Array=g.life.chest if source else g.gear.materials
	var count:int=BATCH[batch]
	var amount:=product()
	if g.life.goods[selected]+amount>1000000000:return _say("Продай часть запаса готовых изделий.")
	for k in recipe:
		if inventory[k]<recipe[k]*count:return _say("Не хватает сырья. Смени источник или уменьши партию.")
	for k in recipe:inventory[k]-=recipe[k]*count
	g.life.goods[selected]+=amount
	g.life.mastery[selected]=mini(1000000000,g.life.mastery[selected]+count)
	# One order gives one journal event, even for a five-item batch.
	g.emit_event("craft",g.life.home,["ingot","cloth","rune"][selected])
	_commit("%s × %d   ·   %s +%d"%[g.life.Lore.GOODS[selected],amount,g.life.Lore.PROFESSIONS[selected],count])

func _train(id:int):
	var grade:int=lessons[id]
	if g.stable.levels[id]<0 or grade>=rank(3):return
	if ridden[id]<RIDES[grade]:return _say("Выбери скакуна и проедь ещё %d м по открытой местности."%ceili(RIDES[grade]-ridden[id]))
	if g.gear.stock(2)<grade+1:return _say("Для выездки нужны шкуры на новую сбрую.")
	g.gear.materials[2]-=grade+1
	lessons[id]+=1
	_commit("%s · Выездка %d. Быстрее набирает ход и меньше теряет на поворотах."%[g.stable.NAMES[id],lessons[id]])

func act(action:String):
	if g.page!="estate17" or not action.begins_with("estate17:"):return
	var key:=action.trim_prefix("estate17:")
	if key in ["tab0","tab1","tab2","tab3"]:
		select(key.right(1).to_int())
		g.hud.queue_redraw()
		return
	if key in ["item0","item1","item2","item3","item4","item5","item6"]:
		var i:=key.right(1).to_int()
		if i<[3,7,3,3][tab] and (tab!=3 or i>0):selected=i
		_say("",false)
		return
	if not here():return _say("Для этого нужно вернуться домой, вне боя.")
	if g.life.home<0:
		if key=="buy":_buy()
		return
	if key=="build":
		_build()
		return
	match tab:
		0:
			if key=="enter":
				if g.locals.active and g.locals.kind=="house":g.panel("")
				else:g.locals.enter(region(),"house")
			elif key=="claim" and can_claim():
				if g.gear.pearls>9223372036854775807-(awarded+1):return _say("Освободи место для жемчуга.")
				awarded+=1
				g.gear.add_pearl(awarded)
				_commit("Гильдия мастеров   ·   Жемчуг × %d"%awarded)
			elif key=="use" and g.life.built[selected]:
				if selected==0:
					g.hp=g.max_hp
					g.mana=g.max_mana
					g.potions=maxi(g.potions,3+g.town.data.bag)
					_commit("У очага восстановлены здоровье, мана и запас зелий.")
				elif selected==1:
					select(1)
					g.hud.queue_redraw()
				else:
					g.life.open("house",region())
					g.life._go("bed")
		1:
			if key=="batch":
				batch=(batch+1)%3
				_say("",false)
			elif key=="put" or key=="take":_store(key=="put")
		2:
			if rank(2)==0:return
			if key=="batch":
				batch=(batch+1)%rank(2)
				_say("",false)
			elif key=="source":
				source=1-source
				_say("",false)
			elif key=="craft":_craft()
		3:
			if rank(3)==0:return
			if key=="ride":
				g.stable.selected=selected
				g.stable.notice=""
				g.stable.error=false
				g.stable._choose()
				_say(g.stable.notice,g.stable.error)
				if not g.stable.error and g.locals.active and g.locals.kind=="estate":g.locals.streets.refresh(g.domain)
			elif key=="train":_train(selected)
