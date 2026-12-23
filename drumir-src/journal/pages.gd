extends "res://wild/tales/panel.gd"

const INK=Color("0a141bf5")
const JADE=Color("88ded1")
const DIM=Color("b6c7c7")
const ROAST=Color("a68a58")

func panel(h,box:Rect2,focus:=false):
	var fill:=Color("182f34f5") if focus else INK
	h.draw_colored_polygon(h.bevel(box,9),fill)
	h.rim(box,9,JADE if focus else Color("977245"),Color("366464") if focus else Color("45311f"))

func xp(t,h,p:Vector2,width:float):
	var town=t.g.town
	var fill:float=town.xp_ratio()*width
	h.draw_rect(Rect2(p-Vector2(1,1),Vector2(width+2,10)),Color("060c14eb"))
	h.draw_rect(Rect2(p,Vector2(width,8)),Color("303330"))
	if fill>0:h.grad(Rect2(p,Vector2(fill,8)),ROAST,Color("ffdd87"))
	for i in range(1,10):h.draw_rect(Rect2(p.x+width*i*.1,p.y,1,8),Color("0b12189c"))

func _chevron(h,p:Vector2,fold:bool):
	var s:=1 if fold else -1
	h.draw_polyline(PackedVector2Array([p+Vector2(-5*s,-10),p+Vector2(5*s,0),p+Vector2(-5*s,10)]),h.GOLD,3.,true)

func short(h,at:Vector2):
	var plate:=Rect2(at,Vector2(164,59))
	panel(h,plate)
	h.words("Задания",at+Vector2(65,30),20,h.IVORY)
	_chevron(h,at+Vector2(138,30),true)
	h.zones["track16_fold"]=plate

func card(t,h,y:float):
	var g=t.g
	var origin:=Vector2(22,y)
	if t.collapsed():
		short(h,origin)
		return
	var id:int=t.active()
	var item:Dictionary=t.info(id)
	var b:=Rect2(origin,Vector2(322,100))
	panel(h,b)
	var pick:=Rect2(origin,Vector2(261,100))
	h.zones["track16_open"]=pick
	h.zones["track16_fold"]=Rect2(origin+Vector2(262,0),Vector2(60,100))
	h.draw_line(origin+Vector2(262,13),origin+Vector2(262,87),Color("91744883"),1.)
	_chevron(h,origin+Vector2(292,50),false)
	var a=g.wild.atlas
	var label:String=t.caption(id)
	var dest=t.point(id)
	var extra:=""
	if item.done:extra="Завершено"
	elif g.wild.active and dest!=null:extra=str(ceili(g.wild.pos().distance_to(dest)))+" м"
	elif g.in_city and id in t.LISTS[1]:extra=g.town.PLACES[t.city_key(id)]
	h.gem(origin+Vector2(17,20),5,JADE)
	a._fit(h,label,origin+Vector2(30,20),110.,16,JADE,false,0.)
	a._fit(h,extra,origin+Vector2(248,20),103.,16,h.GOLD,false,1.)
	a._fit(h,item.title,origin+Vector2(14,48),235.,23,h.IVORY,true,0.)
	a._fit(h,item.goal,origin+Vector2(14,78),235.,18,h.GOLD,false,0.)

func draw(t,h):
	var g=t.g
	var a=g.wild.atlas
	var left:Vector2=(h.size*.5-Vector2(585,324)).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("070e14"))
	h.draw_texture_rect(h.leather,Rect2(Vector2.ZERO,h.size),true,Color(.65,.72,.72,.09))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Журнал заданий",left+Vector2(7,36),47,h.IVORY,h.TITLE,0.)
	var life:String=g.town.progress_title()+"     ·     Опыт   "+g.town.xp_label()
	h.button("heirs","Наследие",left+Vector2(558,36),224,true,61)
	h.words(life,left+Vector2(1165,38),21,h.GOLD,h.BODY,1.)
	for i in t.TABS.size():
		var key:="track16_tab%d"%i
		var box:=Rect2(left+Vector2(i*131,84),Vector2(123,62))
		panel(h,box,t.tab==i)
		h.zones[key]=box
		a._fit(h,t.TABS[i],box.get_center(),114,20,JADE if t.tab==i else h.IVORY)
		if t.tab==i:h.draw_rect(Rect2(box.position+Vector2(8,58),Vector2(107,3)),JADE)
	var items:Array=t.LISTS[t.tab]
	for i in items.size():
		var id:int=items[i]
		var row:Dictionary=t.info(id)
		var at:Vector2=left+Vector2(0,167+i*98.)
		var box:=Rect2(at,Vector2(409,88))
		panel(h,box,id==t.choice)
		h.zones["track16_row%d"%i]=box
		var is_pin:bool=t.active()==id and (t.tab!=5 or t._page_area==t._dungeon_area())
		var color:Color=JADE if is_pin else DIM
		if is_pin:h.gem(at+Vector2(21,44),8,JADE)
		elif row.done:h.draw_polyline(PackedVector2Array([at+Vector2(12,44),at+Vector2(18,50),at+Vector2(29,37)]),JADE,2.,true)
		else:h.gem(at+Vector2(20,44),4,ROAST)
		a._fit(h,row.title,at+Vector2(42,27),350,25,h.IVORY,true,0.)
		a._fit(h,row.goal,at+Vector2(42,60),350,19,color,false,0.)
	if t.tab==5:
		h.button("track16_prev","‹",left+Vector2(35,401),70,false,63)
		h.button("track16_next","›",left+Vector2(374,401),70,false,63)
		a._fit(h,g.wild.hub_name(t._page_area),left+Vector2(205,401),248,22,h.GOLD)
		h.words("Область %d / %d"%[t._page_area+1,g.wild.count()],left+Vector2(204,464),18,DIM)
	var entry:Dictionary=t.info(t.choice)
	var origin:=left+Vector2(426,167)
	var b:=Rect2(origin,Vector2(744,382))
	panel(h,b)
	var focus:bool=t.choice==t.active() and (t.tab!=5 or t._page_area==t._dungeon_area())
	var title:String=t.caption(t.choice)
	var point=t.point(t.choice)
	var where:=""
	if point!=null:
		var region:int=g.wild.region(point)
		where=g.wild.hub_name(region)+"     ·     Ур. %d"%g.wild.level(region)
		if g.wild.active:where+="     ·     %d м"%ceili(g.wild.pos().distance_to(point))
	h.words(("Закреплено   ·   " if t.pin==t.choice else "Сейчас   ·   ")+title if focus else title,origin+Vector2(28,30),18,JADE,h.BODY,0.)
	a._fit(h,where,origin+Vector2(717,30),445,18,DIM,false,1.)
	a._fit(h,entry.title,origin+Vector2(27,80),679,39,h.IVORY,true,0.)
	a._fit(h,entry.goal,origin+Vector2(28,126),679,25,h.GOLD,false,0.)
	_bar(h,origin+Vector2(29,156),686)
	_paragraph(h,entry.detail,origin+Vector2(28,179),684,111)
	var actions:=[]
	if entry.action!="" and (t.choice not in t.LISTS[2] or g.wild.active):actions.append(["read",entry.action])
	if entry.allow and not entry.done:
		if point!=null and g.wild.active:actions.append(["map","На карте"])
		if point!=null and (t.choice!=t.Pin.TRAIL or not g.trail.road.near()):
			var label:="Идти"
			if t.choice==t.Pin.SAGA:label=g.saga.route_label() if g.saga.active else "Начать главу"
			elif t.choice==t.Pin.TRAIL and g.in_city:label="К стражу" if g.trail.road.guard() else "К воротам"
			elif t.choice==t.Pin.TRAIL and g.locals.active:label="К выходу"
			elif g.in_city and t.choice not in t.LISTS[0] and t.choice not in t.LISTS[1]:label="К воротам"
			actions.append(["go",label])
		elif entry.action=="":actions.append(["go","Продолжить"])
	var step:float=695./maxi(1,actions.size())
	for i in actions.size():
		var option:Array=actions[i]
		h.button("track16_"+option[0],option[1],origin+Vector2(24+step*(i+.5),333),step-13,option[0]=="go",64)
	h.button("track16_back","К игре",left+Vector2(125,613),250,false,65)
	if g.wild.active or g.locals.active:h.button("track16_guide","Путеводитель" if not g.locals.hostile() else "План этажа",left+Vector2(409,613),284,false,65)
	if focus and t.pin==t.choice:
		h.button("track16_clear","Снять закрепление",left+Vector2(1012,613),316,false,65)
	elif entry.allow and not entry.done:
		h.button("track16_pin","Закрепить",left+Vector2(1012,613),316,true,65)
	else:h.words("Выполнено" if entry.done else "Справка",left+Vector2(1162,613),21,DIM,h.BODY,1.)
