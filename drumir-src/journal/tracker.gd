extends RefCounted

# A pin identifies a quest line, never a static world coordinate. Its next
# step is looked up afresh after a hand-in, area change or game restore.
enum Pin { AUTO, SAGA, TRAIL, GUARD, SEAL, SOUL, LAND, SEA, ORDER, FRIEND, CLAN,
	BEAST0, BEAST1, BEAST2, BEAST3, DEPTHS, VAULT, ARCHIVE, REPORT, SOULS17, ESTATE17, EVENTS17, REPUTE17, GUILD17, TRIALS17, EVOLVE17, FORGE17 }
const TABS=["Сюжет","Город","Мир и море","Поручения","Охота","Глубины","Итоги","Край","Развитие"]
const LISTS=[[Pin.SAGA,Pin.TRAIL],[Pin.GUARD,Pin.SEAL,Pin.SOUL],[Pin.LAND,Pin.SEA],
	[Pin.ORDER,Pin.FRIEND,Pin.CLAN],[Pin.BEAST0,Pin.BEAST1,Pin.BEAST2,Pin.BEAST3],
	[Pin.DEPTHS,Pin.VAULT],[Pin.ARCHIVE,Pin.REPORT],
	[Pin.EVENTS17,Pin.REPUTE17,Pin.ESTATE17,Pin.FORGE17],[Pin.SOULS17,Pin.GUILD17,Pin.TRIALS17,Pin.EVOLVE17]]
const CITY=["Один в ответ","Печать на тюке","Тёмное братство"]
const ORDERS=["Припасы","Охота в округе","Сопровождение","Забытый тайник"]
const FIELD=preload("res://journal/pages.gd")
var ui=FIELD.new()
var g
var pin:=Pin.AUTO
var folded:=false
var _minimal_open:=false
var tab:=0
var choice:=Pin.SAGA
var area:=0
var _page_area:=0
var _route_step:=-1
var _route_point:=Vector2.INF

func setup(game):
	g=game

func fresh():
	tab=0
	choice=Pin.SAGA
	_page_area=0
	pin=Pin.AUTO
	folded=false
	_minimal_open=false
	area=0
	_route_step=-1
	_route_point=Vector2.INF

func read_save(cfg):
	fresh()
	var key=cfg.get_value("game","pin16",0)
	if key is int and ((key>=Pin.AUTO and key<Pin.ARCHIVE) or (key>=Pin.SOULS17 and key<=Pin.FORGE17)):pin=key
	var saved=cfg.get_value("game","area16",0)
	if saved is int and saved>=0 and saved<g.wild.count():area=saved
	folded=cfg.get_value("game","fold16",0)==1

func write(cfg):
	cfg.set_value("game","pin16",pin)
	cfg.set_value("game","area16",area)
	cfg.set_value("game","fold16",int(folded))

func note_saga():
	if _danger():return
	pin=Pin.SAGA
	_route_step=-1

func _city_default()->int:
	match g.town.objective():
		"smith","priest","merchant":return Pin.SEAL
		"gravekeeper":return Pin.SOUL
	if g.town.data.patrol==3:return Pin.SAGA
	return Pin.GUARD

func active()->int:
	if pin!=Pin.AUTO:return pin
	if g.saga.active:return Pin.SAGA
	if g.in_city:return _city_default()
	if g.locals.hostile():return Pin.VAULT if g.locals.vault else Pin.DEPTHS
	if g.life.brief()!="":return Pin.ORDER
	return Pin.SEA if g.wild.tales.voyage.selected else Pin.LAND

func city_key(id:int)->String:
	var t=g.town.data
	match id:
		Pin.GUARD:return ["guard","gate","herald","gate"][t.patrol]
		Pin.SEAL:return ["merchant","smith","priest","merchant","merchant"][t.courier]
		Pin.SOUL:return "gravekeeper" if t.souls or t.oath else "gate"
	return "gate"

func quarter()->bool:
	var s=g.saga
	return active()==Pin.SAGA and s.active and not s.finished() and not s.ready() and not s.receipt and s.goal()[0]=="city" and s.goal()[1]==0

func _old_trail(id:int)->bool:
	return (id==Pin.GUARD and g.town.data.patrol==1) or (id==Pin.SOUL and not g.town.data.souls and not g.town.data.oath)

func _dungeon_area()->int:
	return g.locals.area() if pin==Pin.AUTO else area

func _saga_point():
	var s=g.saga
	if s.receipt or s.finished() or s.ready():return null
	var task:Array=s.goal()
	var origin:Vector2=g.wild.center(task[1])
	match task[0]:
		"dungeon","secret","chest","boss":return origin+g.locals.DEPTH
		"kill","gather":
			# The narrative route can spawn a distinct tactical patrol. Prefer
			# its actual position over the ordinary den while this step lasts.
			if _route_step==step_key() and _route_point.is_finite():return _route_point
			if task[0]=="kill":return g.wild.packs.lair(task[1])
			return origin+g.wild.START
	return origin+g.locals.DOOR

func step_key()->int:
	var s=g.saga
	return s.current()*20+int(s.tracing)*10+s.scout

func capture_route():
	if pin==Pin.SAGA and g.wild.active and not _danger() and g.wild.travel_target is Vector2:
		_route_step=step_key()
		_route_point=g.wild.travel_target
		g.wild.guarded_route=true

func point(id:=-1):
	if id==-1:id=active()
	if id>=Pin.SOULS17:return g.heirs.objective(id).get("point")
	var w=g.wild
	var l=g.locals
	match id:
		Pin.SAGA:return _saga_point()
		Pin.TRAIL,Pin.GUARD,Pin.SEAL,Pin.SOUL:return w.center(0)+(Vector2(0,-5) if _old_trail(id) else Vector2.ZERO)
		Pin.LAND:return w.tales.land_target()
		Pin.SEA:return w.tales.voyage.target(w.tales)
		Pin.ORDER:
			var job:Dictionary=g.life.order
			if job.is_empty():return null
			if g.life.is_escort() and job.stage==2:return job.site
			if not g.life.ready() and job.kind==1:return w.packs.lair(job.from)
			return w.center(job.to)+(l.DEPTH if job.kind==3 and not g.life.ready() else l.DOOR)
		Pin.FRIEND:
			if g.residents.active<0:return null
			return w.center(g.residents.region(g.residents.active))+l.DOOR
		Pin.CLAN:
			var order:Dictionary=g.politics.task
			if order.is_empty() or g.politics.ready():return null
			if order.kind==0:return w.packs.lair(order.area)
			return w.center(order.area)+(l.DEPTH if order.kind==4 else l.DOOR)
		Pin.DEPTHS,Pin.VAULT:
			var dest:int=_page_area if g.page=="tracker" and choice==id else _dungeon_area()
			return w.center(dest)+l.DEPTH+(Vector2(0,4.3) if id==Pin.VAULT else Vector2.ZERO)
	if id in LISTS[4]:
		var n:int=id-Pin.BEAST0
		if g.dangers.ready(n):return g.dangers.spot(n,g.dangers.cycle())
	return null

func _data(title:String,goal:String,detail:String,action:="",done:=false,allow:=true)->Dictionary:
	return {"title":title,"goal":goal,"detail":detail,"action":action,"done":done,"allow":allow}

func info(id:int)->Dictionary:
	if id>=Pin.SOULS17:
		var record:Dictionary=g.heirs.objective(id)
		return _data(record.title,record.goal,record.detail,"Открыть",record.get("done",false),record.get("allow",true))
	var w=g.wild
	var t=g.town.data
	var s=g.saga
	var d=g.dangers
	match id:
		Pin.SAGA:
			var i:int=s.current()
			if s.finished() and not s.receipt:return _data("Девять книг",s.ending(),"Судьбы спутников сохранены в дневнике. Открой эпилог и узнай, каким стал мир после возвращения.","Эпилог",true)
			var name:String=s.lead(i)[1] if s.tracing else s.BOOK.CHAPTERS[i][0]
			var goal:String=s.short_goal().trim_prefix("Книги · ") if s.active else "Начать главу"
			var hint:String=s.instructions() if s.active else s.BOOK.INTRO[s.book(i)]
			if s.active and not s.receipt and not s.ready() and s.goal()[0]=="city":
				goal="К воротам · "+s.where()
				if g.in_city and s.goal()[1]==0:
					goal="Зайди в кварталы"
					hint="В кварталах Ясного города тебя ждёт донесение о двух жетонах. Войди и открой главу слева." if i==0 else "Открой «Кварталы города», затем вернись к главе через карточку слева."
			if s.receipt:hint="Награда за главу учтена. Прочитай итог и переходи к следующей главе."
			elif s.ready():hint="Цель достигнута. Открой главу и реши, что делать дальше."
			return _data(name,goal,hint,"К главе")
		Pin.TRAIL:
			var tr=g.trail
			var name:String=tr.Story.JOURNEYS[tr.index].name if tr.index<tr.limit() else "Путь пройден"
			return _data("Кампания",name,"Боевые главы со своими маршрутами, испытаниями и замками. Путь начинается в Ясном городе.","Маршруты" if g.in_city else "",tr.index>=tr.limit())
		Pin.GUARD:
			var goal:String=["Расспроси стража","К Старой тропе" if not g.in_city else "Выйди за ворота","К глашатаю за наградой","Шахтёры спасены"][t.patrol]
			return _data(CITY[0],goal,"Дозору нужна помощь. От стража пройди через восточные ворота и найди Старую тропу у Ясного города. После боя вернись на площадь.","",t.patrol==3)
		Pin.SEAL:
			return _data(CITY[1],["Поговори с Миррой","Отнеси печать кузнецу","Освяти печать в храме","Вернись на рынок","Заказ доставлен"][t.courier],"Возьми заказ у торговки, восстанови печать на тюке и принеси её обратно на рынок.","",t.courier==4)
		Pin.SOUL:
			return _data(CITY[2],"Поглощение изучено" if t.oath else ("К смотрителю" if t.souls else "Добудь Камень Душ"),"Отправляйся на Старую тропу. Отнеси Камень Душ смотрителю на кладбище в Ясном городе.","",t.oath>0)
		Pin.LAND:return _data(w.tales.land_label(),w.tales.land_brief(),w.tales.land_detail(),"Летопись",w.tales.act=="home")
		Pin.SEA:
			var v=w.tales.voyage
			return _data(v.label(),v.brief(w.tales),v.detail(w.tales),"Маяки",v.outcome!=0)
		Pin.ORDER:
			var a=g.life
			if a.order.is_empty():return _data("Доска заказов","Нет поручения","Загляни к доске в городе. Выбирай поставку, охоту, охрану каравана или поиск тайника.","Журнал",false,false)
			return _data(ORDERS[a.order.kind],a.brief(),"Заказ выдан в области «"+w.hub_name(a.order.from)+"». Сдать его можно у доски в области «"+w.hub_name(a.order.to)+"».","Журнал")
		Pin.FRIEND:
			var a=g.residents
			if a.active<0:return _data("Просьбы жителей","Нет поручения","Поговори с жителями в кварталах. Выполняя их просьбы, ты завоюешь доверие и откроешь новые поручения.","",false,false)
			return _data(a.brief(),a.objective(a.active) if not a.ready() else "Вернись за наградой",a.location(a.active)+"   ·   "+a.reward(a.active),"Просьба")
		Pin.CLAN:
			var a=g.politics
			if a.task.is_empty():return _data("Приказы клана","Нет приказа","В совете выбери клан и открой список приказов. Вступление в клан и задания меняют отношения между городами.","Совет",false,false)
			var row:Array=a.TASKS[a.task.kind]
			return _data(row[0],"Сдать приказ" if a.ready() else "%s · %d/%d"%[w.hub_name(a.task.area),a.task.done,row[2]],row[3],"Совет")
		Pin.DEPTHS,Pin.VAULT:
			var i:int=_page_area if g.page=="tracker" and choice==id else _dungeon_area()
			var vault:bool=id==Pin.VAULT
			var inside:bool=g.locals.hostile() and g.locals.region==i and g.locals.vault==vault
			var end:bool=g.locals.vault_done(i) if vault else false
			var name:String=g.locals.vault_name(i) if vault else g.locals.Plan.BOOK[i][0]
			var goal:String="Войти в зал" if vault else "Спуститься под землю"
			if inside:goal=g.locals.vault_goal() if vault or g.locals.annex else ("Следующий ярус" if g.locals.sites.has("down") else "Найди хранителя")
			if end:goal="Реликвия найдена"
			return _data(name,goal,"Найди рычаг и забери реликвию. Порядок открытия зала указан на плане этажа." if vault else "Спускайся по ярусам, открывай сундуки и победи хранителя. Повороты и тайники отмечены на плане этажа.","План этажа" if inside else "",end)
		Pin.ARCHIVE:
			var n:int=s.answers.size()
			return _data("Книжный дневник","Пройдено %d из %d глав"%[n,s.TOTAL],"В дневнике сохраняются решения и их последствия. Выбери том, чтобы перечитать завершённые главы.","Дневник" if n else "Книги",false,false)
		Pin.REPORT:
			var n:=int(t.patrol==3)+int(t.courier==4)+int(t.oath>0)
			return _data("Итоги путешествия","Ясный город   ·   %d / 3"%n,"Завершено глав кампании — %d из 48. Зажжено маяков — %d из 6. Повержено мировых боссов — %d. Открыто областей — %d из %d."%[g.trail.overall(),w.tales.voyage.count(),d.wins.reduce(func(a,b):return a+b,0),w.known.size(),w.count()],"",false,false)
	var n:int=id-Pin.BEAST0
	return _data(d.NAMES[n],"Охота · ур. %d"%d.rank(n,d.cycle()) if d.ready(n) else "Босс повержен",d.COUNTER[n]+"  Побед — %d. После смены стоянки можно выйти на охоту снова."%d.wins[n],"Охота",not d.ready(n))

func caption(id:int)->String:
	if id==Pin.SAGA:
		var s=g.saga
		var i:int=s.current()
		return ("След" if s.tracing else "Том")+" "+s.BOOK.ROMAN[s.book(i)]+" · "+str(i%s.BOOK.STEPS+1)+"/30"
	if id==Pin.LAND:return "Земли"
	if id==Pin.SEA:return "Маяки"
	for i in LISTS.size():
		if id in LISTS[i]:return TABS[i]
	return ""

func _select(id:int):
	choice=id
	for i in LISTS.size():
		if id in LISTS[i]:tab=i

func open():
	_page_area=area if pin in LISTS[5] else g.locals.area()
	_select(active())
	g.panel("tracker")

func back():
	g.panel("")

func _pin():
	if choice!=pin or (choice in LISTS[5] and _page_area!=area):
		g.wild.stop_walk()
		if g.in_city:g.town.stop()
		elif g.locals.active:g.locals.stop()
		_route_step=-1
	pin=choice
	if pin in LISTS[5]:area=_page_area
	if pin in LISTS[2]:g.wild.tales.voyage.selected=pin==Pin.SEA
	if pin==Pin.SAGA and not g.saga.active and not g.saga.finished():g.saga._show_page()
	g.save_game()

func _danger()->bool:
	return (g.locals.hostile() and g.locals.danger()) or (g.wild.active and g.wild.danger())

func _surface()->bool:
	if g.wild.active:return true
	if g.locals.hostile():
		g.note("Сначала вернись на поверхность.")
		return false
	if g.in_city:g.command("world_open")
	elif g.locals.active:
		var w=g.wild
		w.last_hp=g.hp/g.max_hp
		w.last_mp=g.mana/g.max_mana
		w.remaining=g.potions
		w.enter(w.center(g.locals.region)+w.START,true)
	return g.wild.active

func _action(id:int):
	if id>=Pin.SOULS17:
		g.heirs.open_id(id)
		return
	g.panel("")
	match id:
		Pin.SAGA:g.saga.open()
		Pin.TRAIL:g.command("trail_map")
		Pin.LAND,Pin.SEA:
			if _surface():
				g.wild.tales.voyage.selected=id==Pin.SEA
				g.command("tale_log")
		Pin.ORDER:g.life.open("log",g.locals.area())
		Pin.FRIEND:g.residents.journal()
		Pin.CLAN:
			g.politics.open()
			g.politics.tab=3
		Pin.DEPTHS,Pin.VAULT:g.command("guide_open")
		Pin.ARCHIVE:
			var s=g.saga
			s.open()
			s.command("saga_shelf")
			if s.answers.size():
				s.selected=s.book(s.answers.size()-1)
				s.command("saga_history")
		_:
			if id in LISTS[4]:
				g.dangers.open()
				g.dangers.selected=id-Pin.BEAST0

func _go_world(id:int):
	if not _surface():return
	var w=g.wild
	var dest=point(id)
	if dest==null:return
	w.navigate(dest,true)
	if id==Pin.SAGA:
		var task:Array=g.saga.goal()
		if dest==w.center(task[1])+g.locals.DOOR:w.auto_interact="door"+str(task[1])
		elif dest==w.center(task[1])+g.locals.DEPTH:w.auto_interact="depth"+str(task[1])
	elif id in LISTS[1] or id==Pin.TRAIL:w.auto_interact="v0_4" if _old_trail(id) else "v0_3"
	elif id in LISTS[2]:
		var key:String=w.tales._key() if id==Pin.LAND else w.tales.voyage._key()
		if dest==w.tales.point(key):w.auto_interact="t_"+key
	elif id in LISTS[5]:w.auto_interact=("vault" if id==Pin.VAULT else "depth")+str(area)
	elif id in LISTS[3] or id>=Pin.SOULS17:
		var i:int=w.region(dest)
		if dest==w.center(i)+g.locals.DOOR:w.auto_interact="door"+str(i)
		elif dest==w.center(i)+g.locals.DEPTH:w.auto_interact="depth"+str(i)

func route():
	var id:=active()
	var l=g.locals
	g.panel("")
	if _danger():
		g.note("Сначала заверши бой.")
		return
	if id==Pin.SAGA:
		var s=g.saga
		if not s.active or s.receipt or s.ready() or s.finished():s.open()
		elif g.wild.active and s.goal()[0] not in ["kill","gather","siege"]:_go_world(id)
		else:
			s.open()
			s.command("saga_go")
		return
	if id in LISTS[1] and g.in_city:
		g.town.visit(city_key(id))
		return
	if id==Pin.TRAIL and g.in_city:
		g.command("trail_map")
		return
	if id in LISTS[5] and l.hostile() and area==l.region and l.vault==(id==Pin.VAULT):
		if l.vault or l.annex:l.lead()
		else:l._menu("sites")
		return
	if id==Pin.FRIEND and g.residents.active>=0 and l.active and l.kind=="city" and g.residents.region(g.residents.active)==l.region:
		g.residents.journal()
		return
	if point(id)==null:
		_action(id)
		return
	_go_world(id)

func _map():
	g.panel("")
	if choice in LISTS[1] and g.in_city:g.panel("journal")
	elif g.locals.hostile():g.command("guide_open")
	elif _surface():
		g.command("world_map")
		g.wild.atlas.command("chart_quest")

func collapsed()->bool:
	if "touchpad" in g and g.touchpad.minimal:return not _minimal_open
	return folded

func command(cmd:String)->bool:
	if not g.has_save or g.hp<=0:return true
	if g.page=="":
		if cmd=="track16_fold":
			if "touchpad" in g and g.touchpad.minimal:_minimal_open=not _minimal_open
			else:folded=not folded
			g.save_game()
		elif cmd=="track16_open" and (g.in_city or g.wild.active or g.locals.active) and not g.siege.active:open()
		elif cmd=="track16_go" and (g.in_city or g.wild.active or g.locals.active) and not g.siege.active:route()
		return true
	if cmd=="track16_go" and g.page=="journal":route()
	if g.page=="atlas" and cmd=="track16_open":open()
	if g.page!="tracker":return true
	var action:=cmd.trim_prefix("track16_")
	if action=="back":back()
	elif action=="clear" and pin==choice:
		pin=Pin.AUTO
		_route_step=-1
		g.wild.stop_walk()
		if g.in_city:g.town.stop()
		if g.locals.active:g.locals.stop()
		g.save_game()
		back()
		g.note("Цель снова выбирается автоматически.")
	elif action=="guide" and (g.locals.active or g.wild.active):
		g.panel("")
		g.command("guide_open")
	elif action.begins_with("tab"):
		var i:=int(action.trim_prefix("tab"))
		if i in range(LISTS.size()):_select(LISTS[i][0])
	elif action.begins_with("row"):
		var i:=int(action.trim_prefix("row"))
		if i in range(LISTS[tab].size()):_select(LISTS[tab][i])
	elif action in ["prev","next"] and tab==5:_page_area=posmod(_page_area+(1 if action=="next" else -1),g.wild.count())
	elif action=="read" and not info(choice).action.is_empty():_action(choice)
	elif action in ["pin","go","map"]:
		var entry:=info(choice)
		if entry.allow and not entry.done:
			_pin()
			if action=="pin":back()
			elif action=="map" and point()!=null:_map()
			else:route()
	g.hud.zones.clear()
	g.hud.queue_redraw()
	return true

func draw(h):
	ui.draw(self,h)

func xp(h,p:Vector2,width:float):
	ui.xp(self,h,p,width)

func card(h,y:float):
	ui.card(self,h,y)
