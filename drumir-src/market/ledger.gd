extends RefCounted

const Shops=preload("res://market/shops.gd")
const LIST=Shops.LIST
const Face=preload("res://residents/dialogue.gd")
const COST=[3,3,2,3,1,1]
var portrait:=Face.new()
var parcel:=-1
var stamps:={}
var bought:={}
var swapped:={}

func fresh():
	portrait.close()
	parcel=-1
	stamps.clear()
	bought.clear()
	swapped.clear()

func write(cfg):
	# Store only origin IDs. The destination, contents and value are resolved
	# locally, never trusted from a save or a hero imported from another device.
	cfg.set_value("life","parcel",parcel)
	cfg.set_value("life","stamps",stamps.keys())
	cfg.set_value("life","bought",bought.duplicate())
	cfg.set_value("life","swapped",swapped.duplicate())

func valid(i:Variant)->bool:return i is int and i>=0 and i<LIST.size()
func read_save(cfg):
	fresh()
	var origin=cfg.get_value("life","parcel",-1)
	if valid(origin):parcel=origin
	var packed=cfg.get_value("life","stamps",[])
	if packed is Array:
		for i in packed:
			if valid(i):stamps[i]=true
	for key in ["bought","swapped"]:
		var record=cfg.get_value("life",key,{})
		if not record is Dictionary:continue
		for i in record:
			if valid(i) and record[i] is int and record[i]>=0:get(key)[i]=record[i]

func health()->int:return 3*(stamps.size()/3)
func destination(i:int)->int:return LIST[i][6]
func title(g)->String:
	var area:int=g.locals.area()
	return LIST[area][0]+" · "+LIST[area][4] if parcel<0 else "Груз · "+g.wild.hub_name(destination(parcel))

func here(g,i:int)->bool:
	if not g.has_save or g.hp<=0:return false
	if g.in_city:return i==0
	if g.locals.active:return g.locals.region==i and g.locals.kind in ["city","market","estate"]
	if not g.wild.active:return false
	var stall:String="v%d_1"%i
	return g.wild.objs.has(stall) and g.wild.pos().distance_to(g.wild.objs[stall].pos)<=g.wild.DIST+.01

func show(l):
	l.w.trade._refresh()
	if not portrait.setup_view(l.g,Color(Shops.Patterns.STYLES[l.city][3])):return
	var actor:=Shops.Folk.new()
	portrait.view.add_child(actor)
	Shops.dress(actor,l.city)
	actor.rotation.y=.31
	actor.set_process(false)
	var camera:Camera3D=portrait.view.get_camera_3d()
	if camera:
		var stature:float=actor.scale.y*actor._height
		camera.size=1.23*stature
		camera.position.y+=1.61*stature-1.375

func price(l,i:int)->int:
	var surcharge:int=l.g.domain.surcharge(i)+l.g.realm.fee(i)
	var tariff:int=l.g.politics.tariff(i)
	var reduction:int=l.rank(l.reputation[i])*4
	return maxi(1,ceili(LIST[i][5]*(100.+surcharge+5*tariff-reduction)*.01))
func payout(g,i:int)->int:
	var dist:float=g.wild.center(i).distance_to(g.wild.center(destination(i)))
	return LIST[i][5]+7+mini(22,roundi(dist*.044))
func contents(g,i:int)->String:
	return g.crafting.title(LIST[i][7])+"  +  "+g.crafting.title(LIST[i][8])
func ready(i:int)->bool:return parcel>=0 and destination(parcel)==i
func label(l)->String:
	if ready(l.city):return "Сдать груз · "+LIST[l.city][0]
	return "Лавка · "+LIST[l.city][0]
func _pin(g,i:int):
	g.wild.waypoint=g.wild.center(i)+Vector2(4,-2)
	g.save_game()
func _next(l)->int:
	var dest:int=l.city
	for step in LIST.size():
		if not stamps.has(dest):return dest
		dest=destination(dest)
	return -1
func stock(l,source:Dictionary)->bool:return source.get(l.city,-1)!=l.w.trade.epoch
func _remaining(l)->String:
	var t:=ceili(l.w.trade.CYCLE-fmod(l.w.travel_time,l.w.trade.CYCLE))
	return "Следующий подвоз через %d:%02d пути"%[t/60,t%60]

# The seal is lost when unpacked. Check the entire pair before granting
# anything. A nearly full bag must never cause half a delivery to disappear.
func _add(g,ids:Array)->bool:
	var craft=g.crafting
	for id in ids:
		if not craft.recipes.has(id) or craft.group[id]==4 or craft.stock(id)>=craft.LIMIT:return false
	for id in ids:
		craft.bag[id]=craft.stock(id)+1
		craft.unlocked[id]=true
	return true
func item(g)->Dictionary:
	var i:=parcel
	var desc:="Внутри — %s.\nПокупатель — %s, %s.\nЗа целый груз — %d серебра."%[contents(g,i),LIST[destination(i)][0],g.wild.hub_name(destination(i)),payout(g,i)]
	return {"kind":"parcel","id":i,"title":LIST[i][4],"category":"Запечатанный груз","count":1,"color":Color(Shops.Patterns.STYLES[i][3]),"description":desc}
func unpack(g,id:int)->String:
	if id!=parcel or parcel<0 or g.page!="bag" or not g.has_save or g.hp<=0:return "Груз недоступен"
	if not _add(g,[LIST[id][7],LIST[id][8]]):return "Нет места для припасов. Печать на месте."
	parcel=-1
	g.sound.play("loot")
	g.save_game()
	return "Получено   ·   "+contents(g,id)
func pin_parcel(g)->String:
	if parcel<0:return "Груза нет"
	_pin(g,destination(parcel))
	return "На карте отмечен рынок · "+g.wild.hub_name(destination(parcel))

func action(l,key:String):
	var i:int=l.city
	var row:Array=LIST[i]
	var g=l.g
	if key.begins_with("mark_"):
		var to:=int(key.trim_prefix("mark_"))
		if valid(to):
			_pin(g,to)
			l._notice("На карте отмечен рынок · "+l.w.hub_name(to))
		return
	if key in ["show_cargo","show_goods"]:
		l.selected=1 if key=="show_cargo" else 0
		l._notice("")
		return
	if l.page!="special" or not here(g,i):return
	l.w.trade._refresh()
	match key:
		"parcel":
			if parcel>=0 or not stock(l,bought):return
			var charge:=price(l,i)
			if not l._pay(charge):return
			parcel=i
			bought[i]=l.w.trade.epoch
			l.selected=1
			l._emit("trade",row[4])
			l._commit("Груз в рюкзаке · Вскрой для припасов или доставь целиком")
		"deliver":
			if not ready(i):return
			var origin:=parcel
			var fee:=payout(g,origin)
			if g.town.data.silver>9223372036854775807-fee:
				l._notice("Кошелёк полон.",true)
				return
			var old_hp:=health()
			var first:=not stamps.has(origin)
			parcel=-1
			stamps[origin]=true
			l.reputation[i]+=1
			l.reputation[origin]+=1
			g.town.data.silver+=fee
			g.realm.deliver(i)
			if l.guild==2:l.standing[2]+=1
			l.selected=0
			l._emit("trade",LIST[origin][4])
			var report:="+%d серебра   ·   +1 к репутации в обоих городах"%fee
			if first:report+="   ·   Печати %d/36"%stamps.size()
			if health()>old_hp:report+="   ·   Здоровье +3"
			l._commit(report,health()>old_hp)
		"barter":
			if not stock(l,swapped):return
			var n:int=l.w.trade.wanted(i)
			if g.gear.stock(n)<COST[n]:
				l._notice("Не хватает сырья · "+g.gear.label(n)+" × "+str(COST[n]),true)
				return
			if not _add(g,[row[8]]):
				l._notice("В рюкзаке нет места.",true)
				return
			g.gear.materials[n]-=COST[n]
			swapped[i]=l.w.trade.epoch
			l._emit("trade",g.gear.label(n))
			l._commit("Обмен завершён · "+g.crafting.title(row[8])+" в рюкзаке")

func page(l,v):
	var g=l.g
	var i:int=l.city
	var row:Array=LIST[i]
	var to:=destination(i)
	var dest:=destination(parcel) if parcel>=0 else to
	var n:int=l.w.trade.wanted(i)
	var local:=here(g,i)
	var hint:="По торговому пути" if parcel<0 else ("Можно сдать" if ready(i) and local else "В рюкзаке")
	v.title="«"+Shops.WORK[i][0]+"»" if local else "Обзор лавки"
	v.rows=[
		[row[4],"Местный товар   ·   %d серебра"%price(l,i),-7],
		["Доставка",hint+" · "+l.w.hub_name(dest),-4],
		["Обмен",g.gear.label(n)+"   →   "+g.crafting.title(row[8]),n],
		["Торговые печати","Собрано %d из 36"%stamps.size(),-1]]
	v.tip=l.w.trade.news(i) if local else "За покупками зайди в город или подойди к прилавку на карте мира."
	var actions:=[]
	match l.selected:
		0:
			var status:="Прибыль от доставки   ·   %+d серебра"%(payout(g,i)-price(l,i))
			if not local:actions=[["mark_"+str(i),"Местный рынок"]]
			elif parcel>=0:
				actions=[["show_cargo","К доставке"]]
				status="Место для груза занято"
			elif not stock(l,bought):status=_remaining(l)
			else:actions=[["parcel","Купить за %d"%price(l,i)]]
			if parcel<0:actions.append(["mark_"+str(to),"Отметить покупателя"])
			v.heading=row[4]
			v.text="«"+row[9]+"»"
			v.facts=["Внутри   ·   "+contents(g,i),l.w.hub_name(to)+"   ·   Скупка за %d серебра"%payout(g,i),status]
		1:
			var from_city:int=parcel if parcel>=0 else i
			var buyer:String=LIST[dest][0]
			v.heading=LIST[from_city][4]
			v.text="В городе покупателя открой местную лавку через «Приключения» и сдай целый груз. Если припасы нужны тебе, вскрой груз в рюкзаке. Продать его после этого уже не получится."
			v.facts=["Покупатель   ·   "+buyer+"   ·   "+l.w.hub_name(dest),"Выручка   %d серебра   ·   +1 к репутации в обоих городах"%payout(g,from_city)]
			if ready(i) and local:
				v.text="«"+Shops.RECEIPTS[from_city]+"»"
				actions=[["deliver","Сдать за %d"%payout(g,from_city)]]
			else:
				if parcel<0:actions.append(["show_goods","К товару"])
				actions.append(["mark_"+str(dest),"На карте"])
		2:
			v.heading=g.crafting.title(row[8])
			v.text=l.w.trade.EVENTS[n]+". "+g.crafting.description(row[8])
			v.facts=["Нужно   ·   %s   %d/%d"%[g.gear.label(n),g.gear.stock(n),COST[n]],"Один обмен до следующего подвоза" if stock(l,swapped) else _remaining(l)]
			if not local:actions=[["mark_"+str(i),"Местный рынок"]]
			elif stock(l,swapped):actions=[["barter","Обменять сырьё"]]
		3:
			var next:=_next(l)
			v.heading="Торговый круг"
			v.text="За первую доставку из каждой лавки получишь её печать. Каждые три разные печати навсегда дают +3 к здоровью. Покупатель на следующей остановке тоже продаёт свой товар."
			v.facts=["Печати   %d/36    ·    Здоровье   +%d"%[stamps.size(),health()],"Все печати собраны" if next<0 else "Без печати   ·   "+l.w.hub_name(next)]
			if next>=0:actions=[["mark_"+str(next),"Отметить лавку"]]
	v.actions=actions
