extends "res://lands21/ledger.gd"

func here()->bool:
	if g.hp<=0 or not g.has_save or g.siege.active or g.trail.active or g.expedition.active or g.hunts14.active:return false
	if area!=g.locals.area() or not g.domain.near_city():return false
	return not g.locals.active or g.locals.kind!="memory"

func _aim(i:int):
	area=posmod(i,w.count())
	dest=g.life.shop.destination(area)
	if not trip.is_empty() and trip.from==area:dest=trip.to
	site=works[area][0] if works.has(area) else 0
	if not order.is_empty():plan=order.id
	engineering=plan>=CATAPULT
func open():
	if not g.has_save or g.hp<=0. or g.arena14.active or g.page not in ["pause","politics"]:return
	if g.page=="politics" and c.keyboard!=null and c.keyboard.active:return
	previous=g.page
	if previous=="politics" and c.previous=="lands21":
		previous="pause"
		c.previous=""
	_aim(c.area if previous=="politics" else g.locals.area())
	_post("",false)
	tab=0
	g.panel("lands21")
func back():
	if confirm!="":
		_post("",false)
		g.hud.queue_redraw()
		return
	g.panel(previous)
func draw(h):ui.paint(h,self)
func _next(d:int):
	dest=posmod(dest+d,w.count())
	if dest==area:dest=posmod(dest+d,w.count())
func _best(aid:bool):
	var best:=-INF
	for i in w.count():
		if i==area or hostile(i):continue
		var appeal:=float(proceeds(area,i))/journey(area,i)
		if aid:appeal=c.danger[i]*100.+c.damage[i]-g.realm.supply(i)*5.-journey(area,i)*.01
		if appeal>best:
			best=appeal
			dest=i
	if best==-INF:_post("Все пути закрыты. Для отправки обоза заключи перемирие.")
func _focus(i:int):
	w.waypoint=w.center(i)+g.locals.DOOR
	_save("Ворота отмечены в атласе · "+w.hub_name(i))
func _local(cmd:String):
	if not here():return _post("Доберись до поселения или его ворот. В атласе можно поставить отметку.")
	if tab==4 and cmd in ["cell_watch","cell_gate"]:
		return aid_resistance(CELL_WATCH if cmd=="cell_watch" else CELL_GATE)
	if hostile(area):return _post("Владелец объявил войну. Заключи перемирие в Совете кланов.")
	if cmd=="build":
		build()
		return
	if not towns.has(area):return _post("Сначала выбери первую постройку во вкладке «Стройка».")
	if tab==4:
		if cmd.begins_with("hire") and cmd.trim_prefix("hire") in ["0","1","2","3"]:
			enroll(int(cmd.right(1)))
		elif cmd.begins_with("serve") and cmd.length()==7 and cmd[5] in ["0","1","2","3"] and cmd[6] in ["0","1","2"]:
			assign(int(cmd[5]),int(cmd[6]))
		return
	match cmd:
		"take":take()
		"food":provision()
		"arms":
			if tab==1:arm_garrison()
		"remove":dismantle()
		"law0","law1","law2":enact(int(cmd.right(1)))
		"trade","aid":ship(cmd=="aid")
		"garrison":
			if tab==2:supply_garrison()
		"recruit":commission()

func command(cmd:String)->bool:
	if cmd=="lands21":
		open()
		return true
	if g.page!="lands21" or not cmd.begins_with("land:"):return false
	if not g.has_save or g.hp<=0.:return true
	var action:=cmd.trim_prefix("land:")
	if action!="back" and confirm!=action:confirm=""
	msg=""
	error=false
	match action:
		"back":back()
		"tab0","tab1","tab2","tab3","tab4":tab=int(action.right(1))
		"site0","site1","site2":site=int(action.right(1))
		"plan0","plan1","plan2":plan=int(action.right(1))
		"plan3","plan4":
			if tab==3 and engineering:plan=int(action.right(1))
		"machines":
			if tab==3 and order.is_empty():
				engineering=not engineering
				plan=CATAPULT if engineering else 0
		"prev","next":_aim(area+(-1 if action=="prev" else 1))
		"here":_aim(g.locals.area())
		"pin":_focus(area)
		"alliance":
			if g.siege.active or g.trail.active or g.expedition.active or g.hunts14.active or g.locals.hostile() or (w.active and w.danger()):
				_post("Для переговоров выйди из боя и вернись на поверхность.")
			else:
				if previous=="politics":g.panel("politics")
				else:
					c.open()
					c.previous="lands21"
				c.area=area
				c.envoy=c.owner(area)
				c.tab=0
				c._notice("")
		"destination":_aim(trip.to if not trip.is_empty() else dest)
		"source":_aim(trip.from if not trip.is_empty() else area)
		"west","east":
			if trip.is_empty():_next(-1 if action=="west" else 1)
		"need","best":
			if trip.is_empty():_best(action=="need")
		"hungry":
			if tab==2 and trip.is_empty():
				var least:=MAX_FOOD
				for i in w.count():
					if i!=area and garrison_destination(i) and towns[i].food<least:
						dest=i
						least=towns[i].food
				if least==MAX_FOOD:_post("Нужен другой свой город с оружейным складом и местом в амбаре.")
		"recall":recall()
		"cancel":
			if not order.is_empty():
				if confirm!="cancel":
					confirm="cancel"
					error=true
					msg="Распустить отряд без возврата припасов? Нажми ещё раз."
				else:
					order.clear()
					_save("Отряд распущен.")
		_:_local(action)
	g.hud.zones.clear()
	g.hud.queue_redraw()
	return true
