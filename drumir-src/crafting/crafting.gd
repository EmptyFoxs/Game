extends RefCounted

const P=preload("res://crafting/patterns.gd")
const GOODS=["Слиток","Парусина","Руна"]
const LIMIT=9999
var ui=preload("res://crafting/panel.gd").new()
var art=preload("res://crafting/artwork.gd").new()
var g
var recipes:={}
var group:={}
var slot:={}
var bag:={}
var unlocked:={}
var buffs:={}
var medicine:=0.
var shield:=0.
var parent:=""
var selected:="tea"
var batch:=1
var offset:=0
var chain:=true
var only_ready:=false
var stack:=[]
var message:=""
var bad:=false

func _init():
	for i in P.ROWS.size():
		for j in P.ROWS[i].size():
			var row:Array=P.ROWS[i][j]
			recipes[row[0]]=row
			group[row[0]]=i
			slot[row[0]]=j

func setup(game):
	g=game

func fresh():
	bag.clear()
	unlocked.clear()
	buffs.clear()
	medicine=0.
	shield=0.
	parent=""
	selected="tea"
	chain=true
	only_ready=false
	batch=1
	offset=0
	stack.clear()
	message=""
	bad=false

func write(cfg):
	cfg.set_value("crafting","bag",bag.duplicate())
	cfg.set_value("crafting","made",unlocked.keys())
	cfg.set_value("crafting","buffs",buffs.duplicate())
	cfg.set_value("crafting","medicine",medicine)
	cfg.set_value("crafting","shield",shield)

func _seconds(value,maximum:float)->float:
	if typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)):
		return clampf(float(value),0.,maximum)
	return 0.

func read_save(cfg):
	fresh()
	if not cfg.has_section("crafting"):return
	var owned=cfg.get_value("crafting","bag",{})
	var known=cfg.get_value("crafting","made",[])
	var timed=cfg.get_value("crafting","buffs",{})
	for id in recipes:
		if known is Array and known.has(id):unlocked[id]=true
		if owned is Dictionary and owned.get(id) is int and owned[id]>0:
			bag[id]=mini(owned[id],1 if group[id]==4 else LIMIT)
			unlocked[id]=true
	if timed is Dictionary:
		for id in recipes:
			if not timed.has(id) or duration(id)==0:continue
			var seconds:=_seconds(timed[id],duration(id))
			if seconds>0 and _active(recipes[id][4])=="":buffs[id]=seconds
	medicine=_seconds(cfg.get_value("crafting","medicine",0.),5.)
	shield=maxf(_seconds(cfg.get_value("crafting","shield",0.),60.),buffs.get("mist",0.))

func stock(id:String)->int:
	if id in P.RAW:return g.gear.stock(P.RAW.find(id))
	if id in P.GOODS:return g.life.goods[P.GOODS.find(id)]
	return bag.get(id,0)

func title(id:String)->String:
	if id in P.RAW:return g.gear.label(P.RAW.find(id))
	if id in P.GOODS:return GOODS[P.GOODS.find(id)]
	return recipes[id][1] if recipes.has(id) else ""

func icon(h,id:String,at:Vector2,radius:float):
	if recipes.has(id):
		art.draw(h,at,radius,group[id],slot[id],Color(recipes[id][7]))
	else:art.draw(h,at,radius,5,0,Color("d9b677"))

func duration(id:String)->int:
	var n:int=recipes[id][6]
	if n>0 and ((group[id]==1 and stock("bellows")>0) or (group[id]==2 and stock("compass")>0)):n+=30
	if n>=60 and g.guild17.learned[2]:n+=20
	return n

func output(id:String)->int:
	var extra:bool=(id=="bandage" and stock("needle")>0) or (id=="dust" and stock("mortar")>0) or (id=="aether" and stock("lens")>0)
	return recipes[id][3]+int(extra)+int(id=="dust" and g.guild17.learned[0])

func description(id:String)->String:
	if not recipes.has(id):return ""
	var text:String=recipes[id][8]
	if duration(id)>0 and id!="mist":text=text.trim_suffix(".")+"  ·  %d с"%duration(id)
	if group[id]==4:text=text.trim_suffix(".")+"  ·  Навсегда"
	return text

func items()->Array:
	var result:=[]
	for id in recipes:
		var n:=stock(id)
		if n==0:continue
		result.append({"id":id,"title":title(id),"count":n,"description":description(id),"category":P.GROUPS[group[id]],"usable":group[id]<4,"color":Color(recipes[id][7])})
	return result

func effects()->Array[String]:
	var rows:Array[String]=[]
	for id in buffs:rows.append("%s  ·  %d с"%[title(id),ceili(buffs[id])])
	if medicine>0:rows.append("Лекарства через %d с"%ceili(medicine))
	if shield>0 and not buffs.has("mist"):rows.append("Завеса через %d с"%ceili(shield))
	return rows

func _active(kind:String)->String:
	for id in buffs:
		if recipes[id][4]==kind:return id
	return ""

func _stat(kind:String)->int:
	var id:=_active(kind)
	return 0 if id=="" else recipes[id][5]

func power()->float:return _stat("power")*.01
func armor()->float:return _stat("armor")*.01
func speed()->float:return _stat("speed")*.01
func harvest_bonus()->int:return _stat("harvest")

func tick(dt:float):
	if dt<=0 or g.page!="" or g.hp<=0:return
	medicine=maxf(0.,medicine-dt)
	shield=maxf(0.,shield-dt)
	if buffs.is_empty():return
	for id in buffs.keys():
		var row:Array=recipes[id]
		var part:float=minf(dt,buffs[id])
		match row[4]:
			"veil":g.invulnerable=maxf(g.invulnerable,.04)
			"focus":g.mana=minf(g.max_mana,g.mana+part*row[5])
			"regen":g.hp=minf(g.max_hp,g.hp+part*row[5])
			"haste":_recover(part*row[5]*.01)
		buffs[id]-=dt
		if buffs[id]<=0:buffs.erase(id)

func _recover(delta:float):
	g.powder_cd=maxf(0.,g.powder_cd-delta)
	for i in g.cooldown.size():g.cooldown[i]=maxf(0.,g.cooldown[i]-delta)

func _allowed()->bool:
	return g!=null and g.has_save and g.hp>0 and g.page in ["","bag","crafting"]

func use(id:String)->String:
	bad=true
	if not _allowed():return "Сейчас предметы недоступны"
	if not recipes.has(id) or stock(id)<1:return "В рюкзаке нет этого предмета"
	var row:Array=recipes[id]
	var kind:String=row[4]
	var pct:float=row[5]*.01
	if group[id]==0 and medicine>0:return "Лекарства через %d с"%ceili(medicine)
	match kind:
		"part":return "Это заготовка для других рецептов"
		"tool":return "Инструмент уже действует"
		"hp","mp","both":
			var heal:bool=kind!="mp" and g.hp<g.max_hp
			var restore:bool=kind!="hp" and g.mana<g.max_mana
			if not heal and not restore:return "Запас уже полон"
			if heal:g.hp=minf(g.max_hp,g.hp+ceilf(g.max_hp*pct))
			if restore:g.mana=minf(g.max_mana,g.mana+ceilf(g.max_mana*pct))
		"flask":
			var limit:int=3+g.town.data.bag
			if g.potions>=limit:return "Все ячейки зелий заполнены"
			g.potions=mini(limit,g.potions+row[5])
		"powder":
			if g.powder_cd<=0:return "Порох уже готов"
			g.powder_cd=0.
		"echo":
			if g.cooldown[3]<=0:return "Тень уже готова"
			g.cooldown[3]=0.
		"reset":
			if g.powder_cd<=0 and g.cooldown.max()<=0:return "Все умения уже готовы"
			_recover(100000.)
		_:
			if kind=="veil" and shield>0:return "Завеса через %d с"%ceili(shield)
			var old:=_active(kind)
			if old!="":
				if recipes[old][5]>=row[5]:return "%s ещё %d с"%[title(old),ceili(buffs[old])]
				buffs.erase(old)
			buffs[id]=float(duration(id))
			if kind=="veil":
				g.invulnerable=maxf(g.invulnerable,.04)
				shield=60.
	if group[id]==0:medicine=3. if stock("flaskbag")>0 else 5.
	bag[id]-=1
	if bag[id]<=0:bag.erase(id)
	g.sound.play("rune")
	g.save_game()
	bad=false
	return title(id)+"  ·  "+("%d с"%duration(id) if duration(id)>0 else "Использовано")

# Reserve owned ingredients first. Recursive demand shares the same surplus
# across branches so a single packet can supply several sub-recipes.
func _reserve(id:String,n:int,auto:bool,plan:Dictionary):
	var surplus:int=mini(n,plan.extra.get(id,0))
	if surplus>0:
		plan.extra[id]-=surplus
		n-=surplus
	if n<=0:return
	var available:int=maxi(0,stock(id)-plan.cost.get(id,0))
	if not auto or not recipes.has(id) or available>=n:
		plan.cost[id]=plan.cost.get(id,0)+n
		return
	if available>0:
		plan.cost[id]=plan.cost.get(id,0)+available
		n-=available
	var times:=ceili(float(n)/output(id))
	for key in recipes[id][2]:_reserve(key,recipes[id][2][key]*times,true,plan)
	plan.extra[id]=times*output(id)-n
	plan.parts[id]=plan.parts.get(id,0)+times

func plan(id:String,n:int,auto:bool)->Dictionary:
	var result:={"cost":{},"extra":{},"parts":{},"error":"","amount":0}
	if not recipes.has(id) or n<1 or n>10:
		result.error="Проверь количество"
		return result
	result.amount=output(id)*n
	if group[id]==4 and (n>1 or stock(id)>0):result.error="Инструмент уже есть или заказан дважды"
	elif result.amount+stock(id)>LIMIT:result.error="В рюкзаке уже много таких вещей"
	for key in recipes[id][2]:_reserve(key,recipes[id][2][key]*n,auto,result)
	for key in result.cost:
		if result.cost[key]>stock(key) and result.error=="":
			result.error="Не хватает · %s ×%d"%[title(key),result.cost[key]-stock(key)]
	return result

func _change(id:String,n:int):
	if id=="pearl":g.gear.pearls+=n
	elif id in P.RAW:g.gear.materials[P.RAW.find(id)]+=n
	elif id in P.GOODS:g.life.goods[P.GOODS.find(id)]+=n
	else:
		bag[id]=bag.get(id,0)+n
		if bag[id]<=0:bag.erase(id)

func make(id:String,n:=1,auto:=true)->bool:
	if not _allowed() or g.page!="crafting":return false
	var result:=plan(id,n,auto)
	if result.error!="":
		message=result.error
		bad=true
		return false
	for key in result.cost:_change(key,-result.cost[key])
	for key in result.extra:
		if result.extra[key]>0:_change(key,result.extra[key])
		unlocked[key]=true
	_change(id,result.amount)
	if g.bag.belt!="" and stock(g.bag.belt)==0:g.bag.belt=""
	unlocked[id]=true
	bad=false
	message="Создано · %s ×%d"%[title(id),result.amount]
	if not result.parts.is_empty():message+="   ·   С заготовками"
	g.sound.play("loot")
	g.emit_event("craft",g.locals.area(),id)
	g.save_game()
	return true

func source(id:String)->String:
	if id=="pearl":return "Жемчуг ищи в плавучих сундуках у морских причалов."
	if id in P.GOODS:
		return "Городская мастерская · "+["Слиток из 2 руды и 1 древесины.","Парусина из 1 шкуры и 2 льна.","Руна из кристалла и эссенции."][P.GOODS.find(id)]
	if id in P.RAW:
		var material:=P.RAW.find(id)
		var best:=-1
		for i in g.wild.count():
			if g.wild.resources(i)[0]==material and (best<0 or g.wild.level(i)<g.wild.level(best)):best=i
		if best>=0:return "%s · Много в области «%s», ур. %d. Понемногу есть везде."%[title(id),g.wild.hub_name(best),g.wild.level(best)]
	return ""

func _choose(id:String):
	selected=id
	batch=1
	offset=0
	message=""
	bad=false

func open(id:=""):
	if not g.has_save or g.hp<=0:return
	if g.page!="crafting":parent=g.page
	stack.clear()
	only_ready=false
	_choose(id if recipes.has(id) else selected)
	g.panel("crafting")

func back():
	if stack.is_empty():
		g.panel(parent)
	else:
		var prev:Array=stack.pop_back()
		_choose(prev[0])
		batch=prev[1]
		chain=prev[2]

func command(cmd:String)->bool:
	if not cmd.begins_with("craft_") or g.page!="crafting":return false
	var key:=cmd.trim_prefix("craft_")
	match key:
		"more":
			var pages:=ceili(plan(selected,batch,chain).cost.size()/6.)
			if pages>1:offset=(offset+1)%pages
		"back":back()
		"exit":g.panel(parent)
		"chain":
			chain=not chain
			offset=0
			message=""
		"filter":
			only_ready=not only_ready
			message=""
			if only_ready:
				for r in P.ROWS[group[selected]]:
					if plan(r[0],1,chain).error=="":
						_choose(r[0])
						break
		"make":make(selected,batch,chain)
		"use":
			var count:=stock(selected)
			if count>0 and group[selected]<4:
				message=g.bag._use(selected)
				bad=stock(selected)==count
		_:
			var value:=key.get_slice(":",1)
			match key.get_slice(":",0):
				"row":
					if recipes.has(value):
						stack.clear()
						_choose(value)
				"group":
					if value.is_valid_int() and int(value) in range(P.ROWS.size()):
						stack.clear()
						var rows:Array=P.ROWS[int(value)]
						_choose(rows[0][0])
						if only_ready:
							for r in rows:
								if plan(r[0],1,chain).error=="":
									_choose(r[0])
									break
				"need":
					if recipes.has(value) and plan(selected,batch,chain).cost.has(value):
						stack.append([selected,batch,chain])
						_choose(value)
					elif value in P.RAW or value in P.GOODS:
						message=source(value)
						bad=false
				"qty":
					if value in ["1","5","10"] and group[selected]!=4:
						batch=int(value)
						offset=0
						message=""
	return true

func draw(h):
	ui.paint(h,self)
