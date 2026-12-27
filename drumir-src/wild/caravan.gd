extends RefCounted

# A market refreshes on the world clock. Its remaining orders are saved, so
# reopening the stall, taking a coach or reloading cannot renew a trade.
const Shops=preload("res://market/shops.gd")
const EVENTS=["Кузнецы куют оружие","Плотники чинят настил","Мастера шьют сёдла","Лазарет закупает бинты","Ювелиры готовят печати","В храме зажигают вечный огонь"]
const VALUES:=[5,4,5,4,12,22]
const LOTS:=[10,12,10,12,5,3]
const CYCLE:=180.
const BRANCH:=["Выносливость","Мастерство","Сбор"]
const EFFECT:=["+10 к запасу здоровья","+1% к урону","+3% к шансу добыть ещё 1 ед."]
const TINT:=[Color("f49e8c"),Color("eac277"),Color("8fd3ac")]
const GOOD:=Color("8ce1bc")
const BAD:=Color("ffa589")
const PALE:=Color("c4d2d3")
var g
var w
var skin=preload("res://workshop/bench.gd").new()
var points:=[0,0,0]
var draft:=[0,0,0]
var orders:={}
var epoch:=-1
var kind:=""
var hub:=-1
var item:=0
var amount:=1
var message:=""
var color:=PALE

func fresh():
	points=[0,0,0]
	draft=points.duplicate()
	orders={}
	epoch=-1
	hub=-1
	kind=""

func read_save(cfg):
	fresh()
	var budget:=earned()
	for j in 3:
		points[j]=clampi(int(cfg.get_value("caravan","branch%d"%j,0)),0,mini(30,budget))
		budget-=points[j]
	draft=points.duplicate()
	epoch=int(cfg.get_value("caravan","epoch",-1))
	var saved=cfg.get_value("caravan","orders",{})
	if saved is Dictionary:
		for key in saved:
			if key is int and key>=0 and key<12*w.count() and saved[key] is int:
				orders[key]=clampi(saved[key],0,18)
	_refresh()

func write(cfg):
	_refresh()
	for j in 3:cfg.set_value("caravan","branch%d"%j,points[j])
	cfg.set_value("caravan","epoch",epoch)
	cfg.set_value("caravan","orders",orders)

func earned()->int:
	var lv:int=g.town.level()
	return clampi(lv-10,0,30)+floori(maxi(0,lv-40)/5.)
func free_points()->int:return maxi(0,earned()-points[0]-points[1]-points[2])
func health()->int:return points[0]*10
func power()->float:return points[1]*.01
func gather_bonus()->bool:return points[2]>0 and randf()<.03*points[2]

func _refresh():
	var tick:=floori(w.travel_time/CYCLE)
	if tick!=epoch:
		epoch=tick
		orders.clear()

# Each incoming caravan brings one surplus and a different local order.
# Town sieges, alliances, reputation and the player's trades also affect
# the quotes. Keep the entire bid curve below the lowest ask at this stall.
func wanted(i:int)->int:return posmod(i*3+w.biome(i)+epoch*5,6)
func ample(i:int)->int:return (wanted(i)+2+i%3)%6
func event(i:int)->String:return EVENTS[wanted(i)]+"   ·   "+w.data.LABELS[wanted(i)]+" ↑    "+w.data.LABELS[ample(i)]+" ↓"
func news(i:int)->String:
	var fee:int=g.domain.surcharge(i)
	var tax:int=g.politics.tariff(i)
	var text:="Розыск +%d%%   ·   "%fee if fee else ""
	if tax:text+="Пошлина %+d%%   ·   "%(tax*5)
	var supply:int=g.realm.fee(i)
	if supply:text+="Подвоз %+d%%   ·   "%supply
	var route:String=g.world26.news(i)
	return text+(event(i) if route.is_empty() else route)
func _demand(i:int,n:int)->int:
	var index:int=w.resources(i).find(n)
	var base:=(-2 if index==0 else -1) if index>=0 else (0 if (i+n)%3==0 else 1)
	if wanted(i)==n:return mini(1,base+2)
	if ample(i)==n:return maxi(-2,base-2)
	return base
func _key(i:int,n:int,buy:bool)->int:return i*12+n*2+int(buy)
func _lot(i:int,n:int,buy:bool)->int:
	var demand:=_demand(i,n)
	var limit:int=LOTS[n]
	if (demand>0 and buy) or (demand<0 and not buy):limit=maxi(1,limit/2)
	if (n==ample(i) and buy) or (n==wanted(i) and not buy):limit+=maxi(1,limit/2)
	if g.politics.tariff(i)>0 and buy:limit=maxi(1,limit-limit/4)
	if buy:limit=clampi(limit+g.realm.supply(i)-g.world26.shortage(i),1,18)
	return limit
func _left(i:int,n:int,buy:bool)->int:
	return maxi(0,_lot(i,n,buy)-int(orders.get(_key(i,n,buy),0)))
func _price(i:int,n:int,buy:bool)->int:
	var demand:=_demand(i,n)
	var unit:float=VALUES[n]*[.65,.85,1.18,1.67][demand+2]
	var sold:float=float(orders.get(_key(i,n,true),0))/_lot(i,n,true)
	var received:float=float(orders.get(_key(i,n,false),0))/_lot(i,n,false)
	# Up to 9% either way as stock drains or the buyer fills the order.
	var pressure:=1.+clampf(sold-received,-1.,1.)*.09
	var premium:=1.12 if wanted(i)==n else (.9 if ample(i)==n else 1.)
	var ask:=unit*premium*pressure
	if buy:
		var fee:int=g.domain.surcharge(i)+5*g.politics.tariff(i)-2*g.life.rank(g.life.reputation[i])
		fee=maxi(-11,fee+g.realm.fee(i)+g.world26.shortage(i)*5)
		return maxi(2,ceili(ask*(1.+fee*.01)))
	var ceiling:=ceili(unit*premium*.89*.91)-1
	return clampi(floori(ask*.79),1,maxi(1,ceiling))

func _best()->int:
	var best:=-1
	var high:=0
	var distance:=INF
	for i in w.count():
		if i==hub or _left(i,item,false)<amount:continue
		var price:=_price(i,item,false)
		var metres:float=w.center(i).distance_to(w.center(hub))
		if price>high or (price==high and metres<distance):
			best=i
			high=price
			distance=metres
	return best

func _near()->bool:
	if not w.active or g.hp<=0 or hub<0 or hub>=w.count():return false
	var key:="v%d_%d"%[hub,1 if kind=="market" else 2]
	return w.objs.has(key) and w.pos().distance_to(w.objs[key].pos)<=w.DIST+.01

func open(service:String,i:int):
	if service not in ["market","inn"] or g.page!="":return
	kind=service
	hub=i
	if not _near():return
	_refresh()
	draft=points.duplicate()
	amount=1
	item=w.resources(hub)[0]
	message=""
	g.panel("caravan")

func _notice(txt:String,tint:Color=GOOD):
	message=txt
	color=tint

func _commit(txt:String):
	_notice(txt)
	g.sound.play("loot")
	g.save_game()

func _deal(buy:bool):
	if amount not in [1,3,5] or item<0 or item>5:return
	if _left(hub,item,buy)<amount:
		_notice("На этом рынке доступно меньше. Выбери меньшую партию.",BAD)
		return
	var total:=amount*_price(hub,item,buy)
	var purse:int=g.town.data.silver
	var stock:int=g.gear.materials[item]
	if purse<0 or stock<0 or (buy and stock>9223372036854775807-amount) or (not buy and purse>9223372036854775807-total):
		_notice("В сумке или кошельке нет места.",BAD)
		return
	if buy and purse<total:
		_notice("Не хватает %d серебра."%(total-purse),BAD)
		return
	if not buy and stock<amount:
		_notice("В сумке только %d. Выбери меньшую партию."%stock,BAD)
		return
	var key:=_key(hub,item,buy)
	orders[key]=int(orders.get(key,0))+amount
	g.gear.materials[item]+=amount if buy else -amount
	g.town.data.silver+=-total if buy else total
	var text:="Куплено" if buy else "Продано"
	_commit("%s   •   %s × %d     %s%d серебра"%[text,g.gear.MATERIALS[item],amount,"−" if buy else "+",total])

func _cost()->int:return g.world26.rest_fee(hub,2+floori(w.tier(hub)/8.))
func _needs_rest()->bool:return g.hp<g.max_hp or g.mana<g.max_mana or g.potions<3+g.town.data.bag

func _rest():
	if not _needs_rest():
		_notice("Ты полон сил. Зелья уже пополнены.",PALE)
		return
	if g.town.data.silver<_cost():
		_notice("Не хватает серебра на ночлег.",BAD)
		return
	g.town.data.silver-=_cost()
	g.hp=g.max_hp
	g.mana=g.max_mana
	g.potions=maxi(g.potions,3+g.town.data.bag)
	_commit("Здоровье, мана и зелья восстановлены.  −%d серебра"%_cost())

func _spare()->int:return earned()-draft[0]-draft[1]-draft[2]

func _train(cmd:String):
	if cmd=="cv_rest":_rest()
	elif cmd=="cv_clear":draft=[0,0,0]
	elif cmd=="cv_save":
		if draft==points or _spare()<0:return
		points=draft.duplicate()
		g.refresh_gear()
		_commit("Наставник принял твой выбор.  Очков в запасе • %d"%free_points())
	elif cmd in ["cv_add0","cv_add1","cv_add2"]:
		var idx:=int(cmd.right(1))
		if draft[idx]>=30:_notice("В эту ветку вложены все 30 очков. Выбери другую.",PALE)
		elif _spare()>0:draft[idx]+=1
		else:_notice("Снимай очки с других навыков или повышай уровень.",PALE)
	elif cmd in ["cv_sub0","cv_sub1","cv_sub2"]:
		var idx:=int(cmd.right(1))
		draft[idx]=maxi(0,draft[idx]-1)

func command(cmd:String)->bool:
	if g.page!="caravan" or not cmd.begins_with("cv_"):return false
	message=""
	if cmd=="cv_back" or not _near():
		g.panel("")
		return true
	_refresh()
	if kind=="inn":_train(cmd)
	elif kind=="market":
		match cmd:
			"cv_guard","cv_repair","cv_deliver":
				var line:String=g.world26.supply(hub,cmd.trim_prefix("cv_"))
				if not line.is_empty():_notice(line)
			"cv_item0","cv_item1","cv_item2","cv_item3","cv_item4","cv_item5":
				item=int(cmd.right(1))
				amount=1
			"cv_qty1","cv_qty3","cv_qty5":amount=int(cmd.right(1))
			"cv_buy":_deal(true)
			"cv_sell":_deal(false)
			"cv_special":
				g.life.open_shop()
				return true
			"cv_pin":
				var dst:=_best()
				if dst>=0:
					w.waypoint=w.center(dst)+Vector2(4,-2)
					g.save_game()
					_notice("На карте отмечен рынок • "+w.hub_name(dst))
	g.hud.queue_redraw()
	return true

func _market(h,u:Vector2):
	var left:=u+Vector2(0,84)
	var right:=left+Vector2(668,0)
	skin._panel(h,Rect2(left,Vector2(650,510)),h.BRASS)
	skin._panel(h,Rect2(right,Vector2(548,510)),skin.RESOURCE[item].darkened(.35))
	var columns:=[90,268,385,490,588]
	for i in 5:
		h.words(["Товар","Спрос","В сумке","Купить","Продать"][i],left+Vector2(columns[i],34),18,PALE)
	for n in 6:
		var b:=Rect2(left+Vector2(16,65+72*n),Vector2(618,66))
		var y:=b.get_center().y
		var active:=n==item
		var tone:Color=skin.RESOURCE[n]
		h.draw_colored_polygon(h.bevel(b,8),Color(tone,.16 if active else .045))
		if active:h.rim(b,8,tone,h.BRASS)
		skin._resource(h,Vector2(left.x+46,y),n)
		h.words(g.gear.MATERIALS[n],Vector2(left.x+77,y),22,h.IVORY,h.BODY,0.)
		var d:=_demand(hub,n)
		h.words(["Избыток","Низкий","Средний","Высокий"][d+2],Vector2(left.x+columns[1],y),19,GOOD if d>0 else (h.GOLD if d<0 else PALE))
		h.words(str(g.gear.materials[n]),Vector2(left.x+columns[2],y),23,PALE)
		for j in 2:
			var price:=str(_price(hub,n,j==0)) if _left(hub,n,j==0)>0 else "—"
			h.words(price,Vector2(left.x+columns[3+j],y),23,h.GOLD if j==0 else GOOD)
		h.zones["cv_item"+str(n)]=b
	var c:=right+Vector2(274,0)
	h.words(g.gear.MATERIALS[item],c+Vector2(0,40),39,h.IVORY,h.TITLE)
	for j in 3:
		var qty:int=[1,3,5][j]
		skin._chip(h,"cv_qty"+str(qty),c+Vector2((j-1)*164,102),Vector2(155,57),"× "+str(qty),h.GOLD,amount==qty)
	for j in 2:
		var buy:=j==0
		var x:=(j-.5)*250
		var left_qty:=_left(hub,item,buy)
		var total:=amount*_price(hub,item,buy)
		var enough:bool=left_qty>=amount and (g.town.data.silver>=total if buy else g.gear.materials[item]>=amount)
		var title:String=("В продаже   " if buy else "Скупают   ")+str(left_qty)
		h.words(title,c+Vector2(x,165),20,PALE if left_qty>=amount else BAD)
		h.button("cv_buy" if buy else "cv_sell",("Купить за " if buy else "Продать за ")+str(total),c+Vector2(x,226),234,enough,72)
	h.draw_line(right+Vector2(28,286),right+Vector2(520,286),Color(h.BRASS,.55),1.)
	var dest:=_best()
	if g.world26.enabled(hub):
		var commands:=[["cv_guard","Охрана · 5"],["cv_repair","Ремонт моста"],["cv_deliver","Сдать груз"]]
		for n in commands.size():
			h.button(commands[n][0],commands[n][1],c+Vector2((n-1)*166,379),156,false,63)
		var brief:String=g.world26.news(hub)
		skin._fitted(h,brief,c+Vector2(0,460),24,h.HIGHLIGHT,h.BODY,501)
	elif dest>=0:
		var unit:=_price(dest,item,false)
		var gain:=amount*(unit-_price(hub,item,true))
		var same:=gain<=0
		var delta:="Везти отсюда невыгодно" if gain<0 else ("Без наценки" if gain==0 else "+%d за партию до расходов"%gain)
		var place:String=w.hub_name(dest)
		h.words("Где продать дороже" if not same else "Другие рынки",c+Vector2(0,317),20,PALE)
		skin._fitted(h,place+"  •  %d за ед."%unit,c+Vector2(0,357),28,h.HIGHLIGHT,h.TITLE,490)
		h.words(delta,c+Vector2(0,397),19,PALE if same else GOOD)
		var d:=roundi(w.center(hub).distance_to(w.center(dest)))
		h.button("cv_pin","Отметить на карте  •  %d м"%d,c+Vector2(0,458),477,false,64)
	else:
		h.words("Нет покупателей на такую партию.",c+Vector2(0,366),22,PALE)
		h.words("Выбери меньше товара.",c+Vector2(0,409),20,h.GOLD)

func _inn(h,u:Vector2):
	var left:=u+Vector2(0,84)
	var right:=left+Vector2(458,0)
	var c:=left+Vector2(220,0)
	skin._panel(h,Rect2(left,Vector2(440,510)),h.BRASS)
	skin._panel(h,Rect2(right,Vector2(758,510)),h.BRASS)
	h.words("У очага",c+Vector2(0,45),38,h.IVORY,h.TITLE)
	var values:=[g.hp,g.mana,g.potions]
	var maxima:=[g.max_hp,g.max_mana,3+g.town.data.bag]
	var shades:=[TINT[0],skin.COLD,TINT[2]]
	for j in 3:
		var p:=left+Vector2(34,108+87*j)
		h.words(["Здоровье","Мана","Зелья"][j],p,23,PALE,h.BODY,0.)
		h.words("%d / %d"%[floori(values[j]),maxima[j]],p+Vector2(372,0),23,h.IVORY,h.BODY,1.)
		var width:float=minf(values[j]/float(maxima[j]),1.)*372.
		h.draw_rect(Rect2(p+Vector2(0,28),Vector2(372,9)),Color(shades[j],.17))
		h.draw_rect(Rect2(p+Vector2(0,28),Vector2(width,9)),shades[j])
	h.words("Ночлег восполняет все запасы.",c+Vector2(0,366),20,PALE)
	h.button("cv_rest","Отдохнуть   •   %d серебра"%_cost() if _needs_rest() else "Ты полон сил",c+Vector2(0,446),376,_needs_rest(),76)
	h.words("Наставник",right+Vector2(38,45),37,h.IVORY,h.TITLE,0.)
	h.words("Свободно очков   %d"%_spare(),right+Vector2(718,45),22,GOOD if _spare()>0 else PALE,h.BODY,1.)
	for j in 3:
		var b:=Rect2(right+Vector2(25,92+100*j),Vector2(708,91))
		var p:=b.position
		var tone:Color=TINT[j]
		h.draw_colored_polygon(h.bevel(b,8),Color(tone,.061))
		h.gem(p+Vector2(27,30),7,tone)
		h.words(BRANCH[j],p+Vector2(49,29),23,tone,h.BODY,0.)
		h.words(EFFECT[j],p+Vector2(49,63),18,PALE,h.BODY,0.)
		var bonus:="+%d"%(draft[j]*[10,1,3][j])+("" if j==0 else "%")
		h.words(bonus,p+Vector2(428,46),22,tone)
		skin._chip(h,"cv_sub"+str(j),p+Vector2(504,46),Vector2(60,58),"−",tone,draft[j]>0)
		h.words(str(draft[j]),p+Vector2(585,46),24,h.IVORY)
		skin._chip(h,"cv_add"+str(j),p+Vector2(665,46),Vector2(60,58),"+",tone,_spare()>0 and draft[j]<30)
	h.button("cv_clear","Сбросить выбор",right+Vector2(194,446),331,false,76)
	h.button("cv_save","Применить" if draft!=points else "Сохранено",right+Vector2(566,446),331,draft!=points,76)

func draw(h):
	var u:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050910cf"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	var market:=kind=="market"
	var title:="Торговые ряды" if market else "Гостиница"
	if market:h.button("cv_special","Лавка  ·  "+Shops.LIST[hub][0],u+Vector2(175,40),340,true,62)
	else:h.words(title,u+Vector2(7,40),46,h.IVORY,h.TITLE,0.)
	skin._fitted(h,w.hub_name(hub),u+Vector2(615,39),32,h.HIGHLIGHT,h.TITLE,480.)
	h.words("Серебро   %d"%g.town.data.silver,u+Vector2(1201,38),25,h.GOLD,h.BODY,1.)
	if market:_market(h,u)
	else:_inn(h,u)
	var tip:="С 11-го по 40-й по очку за уровень, затем за каждые 5. До 30 очков в ветке."
	if market:
		var t:=ceili(CYCLE-fmod(w.travel_time,CYCLE))
		tip=news(hub)+"   ·   Подвоз через %d:%02d пути"%[t/60,t%60]
	if not message.is_empty():tip=message
	skin._fitted(h,tip,u+Vector2(7,637),21,PALE if message.is_empty() else color,h.BODY,956.,0.)
	h.button("cv_back","Назад",u+Vector2(1106,637),216,false,62)
