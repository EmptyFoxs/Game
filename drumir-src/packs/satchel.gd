extends RefCounted

# A view over each existing stock, never a second inventory.
const BenchUI=preload("res://workshop/bench.gd")
const Display=preload("res://packs/satchel_ui.gd")
const TAGS=["Все","Припасы","Материалы","Экипировка"]
const PAGE=12
var g
var skin=BenchUI.new()
var ui=Display.new()
var selected:=0
var category:=0
var message:=""
var belt:=""
var return_to:=""
var lock:=0.
var opening:=-1

func setup(game):g=game
func fresh():
	opening=-1
	selected=0
	category=0
	belt=""
	lock=0.
	message=""
	return_to=""
func read_save(cfg):
	var id=cfg.get_value("bag","belt","")
	belt=id if id is String and g.crafting.recipes.has(id) and g.crafting.group[id]<4 and g.crafting.stock(id)>0 else ""
	var delay=cfg.get_value("bag","lock",0.)
	lock=clampf(float(delay),0.,3.) if (delay is float or delay is int) and is_finite(float(delay)) else 0.
func write(cfg):
	cfg.set_value("bag","belt",belt)
	cfg.set_value("bag","lock",lock)
func open():
	if not g.has_save or g.hp<=0 or g.page not in ["","pause"]:return
	opening=-1
	return_to=g.page
	if g.wild.active:g.wild.stop_walk()
	if g.in_city:g.town.stop()
	if g.locals.active:g.locals.stop()
	selected=0
	category=0
	message=""
	g.panel("bag")
func back():g.panel(return_to)

func _piece(place:int,id:int)->Dictionary:
	var gear=g.gear
	var worn:bool=gear.worn[place]==id
	var rarity:int=g.relics.rarity(place,id)
	return {"kind":"piece","title":gear.item_name(place,id),"id":id,"slot":place,"count":1,"worn":worn,
		"category":g.relics.label(place,rarity)+"   ·   "+gear.LINES[gear.line(id)],"color":g.relics.HUE[rarity]}

# Compute one preview for the selected entry, not one per inventory item.
# The equipped pieces stay untouched until "Надеть" or "Снять".
func compare(entry:Dictionary)->Dictionary:
	var gear=g.gear
	var preview:Array=gear.worn.duplicate()
	preview[entry.slot]=0 if entry.worn else entry.id
	var before:Array=gear.bonuses(gear.worn)
	var after:Array=gear.bonuses(preview)
	var old_pairs:Array=gear.pairs(gear.worn)
	var new_pairs:Array=gear.pairs(preview)
	before.append(10*floori(old_pairs[2]*.5))
	after.append(10*floori(new_pairs[2]*.5))
	var changed:=0
	var line:=-1
	for i in gear.LINES.size():
		if (old_pairs[i]==4)!=(new_pairs[i]==4):
			changed=1 if new_pairs[i]==4 else -1
			line=i
			break
	return {"before":before,"after":after,"original":gear.item_name(entry.slot,gear.worn[entry.slot]),
		"line":line,"changed":changed}

func list_items()->Array:
	var rows:=[]
	if category in [0,1]:
		rows.append({"kind":"heal","title":"Зелье лечения","count":g.potions,"category":"Быстрое лечение",
			"description":"Восстанавливает до 74 ед. здоровья. В бою можно нажать на красный флакон рядом с кнопкой атаки.","color":Color("f2997d")})
		if g.life.shop.parcel>=0:rows.append(g.life.shop.item(g))
		for d in g.crafting.items():
			var item:Dictionary=d.duplicate()
			item.kind="craft"
			rows.append(item)
	if category in [0,2]:
		for i in 7:
			if category==0 and g.gear.stock(i)<=0:continue
			var txt:String=BenchUI.HINT[i].get_slice(" • ",1)
			if g.life.chest[i]:txt+="\nВ сундуке дома ещё "+str(g.life.chest[i])+" шт."
			rows.append({"kind":"raw","title":g.gear.label(i),"id":i,"count":g.gear.stock(i),
				"category":"Сырьё","description":txt,"color":BenchUI.RESOURCE[i]})
		for i in 3:
			if not g.life.goods[i]:continue
			rows.append({"kind":"stock","title":g.life.Lore.GOODS[i],"count":g.life.goods[i],"id":i,
				"category":"Мастерская города","description":"Материал для реликвий. Можно продать на рынке в городском квартале.","color":BenchUI.LINES[i]})
	if category in [0,3]:
		for i in 4:
			for n in 3:
				var tier:int=g.gear.made[g.gear.design(i,n)]
				if tier==0:continue
				var worn:int=g.gear.worn[i]
				if worn>0 and g.gear.line(worn)==n and g.gear.rank_of(worn)<tier:rows.append(_piece(i,worn))
				rows.append(_piece(i,n*3+tier))
		for i in 3:
			if not g.life.relics[i]:continue
			rows.append({"kind":"relic","title":g.life.weapon(i),"count":1,"worn":g.life.relics[i]==2,"id":i,"slot":i,
				"category":"Реликвия","description":g.life.POWERS[i]+". Реликвия действует вместе с экипировкой.","color":BenchUI.LINES[i]})
	selected=clampi(selected,0,maxi(0,rows.size()-1))
	return rows

func _use(id:String)->String:
	if lock>0:return "Подожди ещё %.1f сек."%lock
	for item in g.crafting.items():
		if item.id!=id or not item.usable:continue
		var text:String=g.crafting.use(id)
		var count:=0
		for other in g.crafting.items():
			if other.id==id:count=other.count
		if count<item.count:
			lock=2.
			if count==0 and belt==id:belt=""
			g.save_game()
		return text
	belt=""
	return "Запас закончился"
func _act(item:Dictionary):
	match item.kind:
		"parcel":
			if opening==item.id:
				opening=-1
				message=g.life.shop.unpack(g,item.id)
				selected=0
			else:
				opening=item.id
				message="Открыть груз? После этого его нельзя будет продать."
		"heal":
			if g.potions<=0:message="Зелья закончились"
			elif g.hp>=g.max_hp:message="Здоровье уже полное"
			elif g.cooldown[4]>0.:message="Зелье ещё восстанавливается"
			else:
				var previous:float=g.hp
				g.heal_flask()
				message="Здоровье +%d"%roundi(g.hp-previous)
				g.save_game()
		"piece":
			g.gear.slot=item.slot
			g.gear._change(0 if item.worn else item.id)
			message=("Снято   ·   " if item.worn else "Надето   ·   ")+item.title
		"relic":
			g.life.relics[item.id]=1 if item.worn else 2
			g.refresh_gear()
			g.life.dress(g.hero)
			g.save_game()
			message=("Снято   ·   " if item.worn else "Надето   ·   ")+item.title
		"craft":
			if item.usable:message=_use(item.id)
			else:g.crafting.open(item.id)
		_:g.crafting.open()
func command(cmd:String)->bool:
	if cmd=="bag_open" and g.page in ["","pause"]:
		open()
		return true
	if cmd=="belt_use" and g.page=="" and g.hp>0 and belt!="":
		g.note(_use(belt))
		return true
	if g.page!="bag" or not cmd.begins_with("bag_"):return false
	message=""
	if cmd!="bag_use":opening=-1
	var rows:=list_items()
	match cmd:
		"bag_back":back()
		"bag_craft":g.crafting.open()
		"bag_equip","bag_equip_empty":g.command("gear_open")
		"bag_paths":g.command("talents")
		"bag_prev":selected=maxi(0,(floori(float(selected)/PAGE)-1)*PAGE)
		"bag_next":
			var offset:int=(floori(float(selected)/PAGE)+1)*PAGE
			if offset<rows.size():selected=offset
		"bag_use":
			if rows.size():_act(rows[selected])
		"bag_buyer":
			if rows.size() and rows[selected].kind=="parcel":message=g.life.shop.pin_parcel(g)
		"bag_pin":
			if rows.size() and rows[selected].get("usable",false):
				belt="" if belt==rows[selected].id else rows[selected].id
				message="Снято с пояса" if belt=="" else "На поясе   ·   "+rows[selected].title
				g.save_game()
		_:
			if cmd.begins_with("bag_tab"):
				category=clampi(cmd.substr(7).to_int(),0,3)
				selected=0
			elif cmd.begins_with("bag_item"):selected=clampi(cmd.substr(8).to_int(),0,maxi(0,rows.size()-1))
	g.hud.queue_redraw()
	return true
func draw(h):ui.draw(self,h)
