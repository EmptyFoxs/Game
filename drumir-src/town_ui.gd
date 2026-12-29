extends RefCounted

const WORLD=preload("res://drumir.png")
const DARK=Color("0a141bee")
const TEAL=Color("9ee8e7")
var h

func plate(rect:Rect2,edge:=Color("957049")):
	h.draw_colored_polygon(h.bevel(rect,10),DARK)
	h.rim(rect,10,edge,Color("614834"))

func street():
	var g=h.game
	var t=g.town
	var s:Vector2=h.size
	var c:=s*.5
	h.grad(Rect2(0,0,s.x,178),Color("09111bd1"),Color("09111b00"),true)
	h.grad(Rect2(0,s.y-144,s.x,144),Color("03080e00"),Color("03080e99"),true)
	var active:String="" if g.tracker.quarter() else g.tracker.city_key(g.tracker.active())
	if t.target!="":active=t.target
	if t.route.size()>0:
		var at:Vector2=g.camera.unproject_position(g.hero.position)
		for point in t.route:
			var now:Vector2=g.camera.unproject_position(g.floor_pos(point,.1))
			if at.distance_to(now)>1:h.draw_dashed_line(at,now,Color("ffe7a99a"),2.6,9)
			at=now
	var in_range:String=t.nearest()
	# Keep both UI columns clear of city labels and their padded touch areas.
	var left:=Rect2(12,10,340,278)
	var right:=Rect2(s.x-290,99,280,340)
	var occupied:=[]
	h.button("world_open","Открытый мир",Vector2(s.x-153,136),250,true,59)
	h.button("gear_open","Снаряжение",Vector2(s.x-153,203),250,false,55)
	h.button("trail_map","Кампания",Vector2(107,249),166,false,56)
	var spare:int=g.paths.available()
	h.button("talents","Умения"+("  +%d"%spare if spare>0 else ""),Vector2(271,249),146,false,55)
	for key in t.SPOTS:
		var pos:Vector2=t.SPOTS[key]
		var point:Vector2=g.camera.unproject_position(g.floor_pos(pos,2.48))
		if not Rect2(95,124,s.x-190,s.y-280).has_point(point):
			if key==active:
				var delta:Vector2=(point-c).normalized()
				var pin:Vector2=c+delta*minf((c.x-72)/maxf(absf(delta.x),.01),(c.y-175)/maxf(absf(delta.y),.01))
				var hit:=Rect2(pin-Vector2.ONE*34,Vector2.ONE*68)
				if hit.intersects(left):pin.x=left.end.x+36.
				elif hit.intersects(right):pin.x=right.position.x-36.
				h.draw_circle(pin,20,DARK)
				h.draw_circle(pin,19,h.GOLD,false,1.3,true)
				h.draw_colored_polygon(PackedVector2Array([pin+delta*14,pin-delta*8+delta.orthogonal()*8,pin-delta*8-delta.orthogonal()*8]),h.HIGHLIGHT)
				h.zones["go_"+key]=Rect2(pin-Vector2.ONE*34,Vector2.ONE*68)
			continue
		var text:String=t.LABELS[key]
		var w:float=h.BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+36.
		var box:=Rect2(point-Vector2(w*.5,18),Vector2(w,36))
		var near_menu:=box.grow_individual(4,14,4,50).intersects(left) or box.grow_individual(4,14,4,50).intersects(right)
		if near_menu:box.position.y=(right.end.y if box.end.x>right.position.x else left.end.y)+14.
		for taken in occupied:
			if taken.intersects(box):box.position.y+=42. if near_menu else -42.
		if box.grow_individual(4,14,4,50).intersects(left):box.position.x=left.end.x+5.
		if box.grow_individual(4,14,4,50).intersects(right):box.position.x=right.position.x-5.-box.size.x
		occupied.append(box)
		plate(box,h.GOLD if key==active else Color("78786e"))
		if key==active:
			h.gem(box.get_center()+Vector2.UP*29,12,h.GOLD)
			h.words("!",box.get_center()+Vector2.UP*29,17,h.INK)
		h.words(text,box.get_center(),18,h.HIGHLIGHT if key==active else h.IVORY)
		h.zones["go_"+key]=box.grow_individual(4,14,4,50)
	h.words("Ясный город",Vector2(24,33),36,h.IVORY,h.TITLE,0)
	g.wild.atlas._fit(h,"%s   ·   %s   ·   %d серебра"%[g.build.hero_name,t.progress_title(),t.data.silver],Vector2(25,68),321.,18,TEAL,false,0.)
	g.tracker.xp(h,Vector2(24,88),318.)
	g.tracker.card(h,110.)
	h.menu_icon("pause",Vector2(s.x-57,51))
	h.menu_icon("sound",Vector2(s.x-130,51))
	h.button("journal","Карта города",Vector2(s.x-292,52),208,false,58)
	if g.notice_time>0:
		var box:=Rect2(c.x-235,103,470,40)
		h.draw_colored_polygon(h.bevel(box,12),Color("0b0f14bb"))
		h.words(g.notice,box.get_center(),18,h.IVORY)
	h.controls()
	var focus:String=in_range if in_range!="" else active
	var label:String=t.LABELS.get(focus,"Ясный город")
	var btn:String="Говорить" if in_range!="" else "Подойти"
	if focus=="":btn="В кварталы"
	if focus=="gate":btn="К воротам" if in_range=="" else "Выйти"
	h.words(label,Vector2(s.x-171,s.y-145),19,h.IVORY)
	h.button("quarter_hud" if focus=="" else "approach_"+focus,btn,Vector2(s.x-171,s.y-88),256,true,71)
	t.charter.label(h)
	if t.target!="":
		h.words("Путь к цели   ·   Стик прервёт движение",Vector2(c.x,s.y-46),18,h.IVORY)
	elif t.data.patrol==0:
		h.words("Нажми на задание слева, чтобы открыть журнал",Vector2(c.x,s.y-46),19,h.IVORY)

func overlay():
	var g=h.game
	var t=g.town
	var s:Vector2=h.size
	var c:=s*.5
	if t.charter.shown(g):
		t.charter.draw(h)
		return
	if g.page=="talk" and t.hearing.active:
		t.hearing.draw(g,h)
		return
	h.draw_rect(Rect2(Vector2.ZERO,s),Color("050910ab"))
	if g.page=="atlas":
		var w:=minf(s.y*1.5,s.x-178.)
		var dim:=Vector2(w,w*2./3.)
		h.draw_texture_rect(WORLD,Rect2(c-dim*.5,dim),false)
		h.button("journal" if g.in_city else "pause","Назад",Vector2(s.x-84,53),147,false,60)
		return
	if g.page=="talk":
		if not t.hand34.is_empty() and not t.Herbs.available(t).is_empty():
			t.Herbs.draw(t,h)
			return
		if t.speaker=="smith" and t.data.courier!=1:
			_smith(t,c)
			return
		if t.speaker=="guard" and g.trail.road.guard():
			h.button("trail_offer","Кампания  ·  За завалом",Vector2(c.x,s.y-466),442,true,66)
		var info:Dictionary=t.choices()
		var base:=Vector2(c.x,s.y-221)
		var panel:=Rect2(base-Vector2(489,194),Vector2(978,388))
		plate(panel,h.GOLD)
		h.rim(panel.grow(-7),9,Color("50422d"),Color("463629"))
		h.words(t.LABELS[t.speaker],base+Vector2(0,-144),44,h.HIGHLIGHT,h.TITLE)
		h.words("%d серебра"%t.data.silver,base+Vector2(447,-141),18,TEAL,h.BODY,1.0)
		h.words(t.PLACES[t.speaker].to_upper(),base+Vector2(-447,-141),15,h.GOLD,h.BODY,0.)
		h.linework(base+Vector2(0,-106),202)
		for i in info.text.size():g.trail.journal.fit(h,info.text[i],base+Vector2(0,-64+39*i),23,894,h.IVORY,h.BODY)
		var msg:String=t.reply if not t.reply.is_empty() else info.hint
		if msg=="":msg="Камни Душ    %d     ·     Опыт    %d     ·     Уровень    %d"%[t.data.souls,t.data.xp,t.level()]
		g.trail.journal.fit(h,msg,base+Vector2(0,49),20,910.,TEAL,h.BODY)
		var n:int=info.actions.size()+1
		var step:=minf(338.,920./n)
		for i in n:
			var at:=base+Vector2((i-(n-1)*.5)*step,122)
			if i==n-1:h.button("resume","Закрыть",at,step-16,false,70)
			else:h.button("buy_"+info.actions[i][0],info.actions[i][1],at,step-16,i==0,70)
		return
	journal(c,t,g)

func journal(c:Vector2,t,g):
	var panel:=Rect2(c-Vector2(582,322),Vector2(1164,644))
	plate(panel,h.GOLD)
	h.rim(panel.grow(-8),8,Color("4e4438"),Color("47392d"))
	var base:=c+Vector2(-264,19)
	var map:=Rect2(base-Vector2(279,244),Vector2(558,488))
	h.draw_rect(map,Color("253641"))
	h.draw_texture_rect(h.leather,map,true,Color(.76,.67,.61,.09))
	h.words("Ясный город",base-Vector2(0,289),39,h.IVORY,h.TITLE)
	for rect in t.root.solids:
		var r:=Rect2(base+rect.position*11.5,rect.size*11.5).intersection(map)
		if r.has_area():
			h.draw_rect(r,Color("12212b"))
			h.draw_rect(r,Color("5d6866"),false,1)
	h.rim(map,5,Color("84745d"),h.BRASS)
	h.words("С",base-Vector2(0,226),16,h.HIGHLIGHT)
	h.draw_circle(base,23,Color("367787"))
	h.draw_circle(base,23,TEAL,false,1.2,true)
	var goal:String="" if g.tracker.quarter() else g.tracker.city_key(g.tracker.active())
	for key in t.SPOTS:
		var pin:Vector2=base+t.SPOTS[key]*11.5
		h.gem(pin,8,h.HIGHLIGHT if key==goal else h.GOLD)
		var at:Vector2=pin+Vector2(0,-26)
		if key=="guard":at+=Vector2(-30,-18)
		if key=="gate":at+=Vector2(-42,58)
		if key=="herald":at+=Vector2(-12,-7)
		var label:=Rect2(at-Vector2(55,18),Vector2(110,36))
		h.draw_colored_polygon(h.bevel(label,6),Color("0b161fe9"))
		h.words(t.PLACES[key],at,17,h.HIGHLIGHT if key==goal else h.IVORY)
		h.zones["go_"+key]=label.grow(6)
		h.draw_line(pin,at+Vector2(0,16 if at.y<pin.y else -16),h.GOLD,1.3,true)
	var hero:Vector2=base+g.xz(g.hero.position)*11.5
	h.draw_circle(hero,11,h.INK)
	h.draw_circle(hero,8,TEAL)
	h.words("Коснись названия, чтобы проложить путь",base+Vector2(0,270),17,TEAL)
	var x:=c.x+294
	h.words("Путевой журнал",Vector2(x,c.y-269),39,h.IVORY,h.TITLE)
	h.linework(Vector2(x,c.y-227),191)
	var quests=[
		["Один в ответ",["Поговори со стражем","Выйди за восточные ворота","Награда у глашатая","Шахтёры спасены"][t.data.patrol]],
		["Печать на тюке",["Узнай о заказе на рынке","Выбери кузницу или храм","Исследуй трещину в храме","Вернись к торговке","Заказ доставлен"][t.data.courier]],
		["Тёмное братство","Поглощение изучено" if t.data.oath else ("Иди на кладбище" if t.data.souls else "Нужен Камень Душ")]]
	if g.wheel34.stage!=g.wheel34.WAIT:
		var id:int=g.wheel34.outcome
		quests.append([g.wheel34.TITLE,g.wheel34.HEAD[id] if id else "Вернись на тропу шахтёров"])
	for i in quests.size():
		var at:=Vector2(x-223,c.y-181+i*(76 if quests.size()==4 else 97))
		h.gem(at+Vector2(0,12),7,TEAL if [t.data.patrol==3,t.data.courier==4,t.data.oath>0,g.wheel34.outcome>0][i] else h.GOLD)
		h.words(quests[i][0],at+Vector2(24,0),27,h.HIGHLIGHT,h.TITLE,0.)
		h.words(quests[i][1],at+Vector2(24,32),19,h.IVORY,h.BODY,0.)
	h.words("Ур. %d   ·   %d опыта   ·   %d серебра"%[t.level(),t.data.xp,t.data.silver],Vector2(x,c.y+115),19,TEAL)
	h.button("guide" if g.tracker.pin==g.tracker.Pin.AUTO and goal==t.objective() else "track16_go","Идти к цели",Vector2(x,c.y+185),469,true,62)
	h.button("atlas","Карта Друмира",Vector2(x-120,c.y+259),229,false,55)
	h.button("resume","Закрыть",Vector2(x+120,c.y+259),229,false,55)

func _smith(t,c:Vector2):
	var g=h.game
	var p:=c-Vector2(561,318)
	plate(Rect2(p,Vector2(1122,636)),h.GOLD)
	h.words("Кузница Ясного города",p+Vector2(561,46),42,h.HIGHLIGHT,h.TITLE)
	h.words("Уровень  %d"%t.level(),p+Vector2(42,45),22,TEAL,h.BODY,0.)
	h.words("%d серебра"%t.data.silver,p+Vector2(1080,45),22,TEAL,h.BODY,1.)
	var note:="Слитки, парусину и руны делай в мастерской квартала."
	if t.smith_step("weapon")==0:note="Первую закалку выбери сам. Я дам материалы на один предмет."
	h.words(note,p+Vector2(561,99),22,h.IVORY)
	for i in 2:
		var key:String=["weapon","armor"][i]
		var origin:=p+Vector2(33+537*i,135)
		var box:=Rect2(origin,Vector2(518,337))
		var stage:int=t.data[key]
		var tier:int=t.smith_step(key)
		var title:String=t.weapon() if i==0 else "Броня"
		var bonus:int=[12,9][i]
		var tint:=Color("ecbf84") if i==0 else Color("8dccda")
		plate(box,tint.darkened(.3))
		h.words(title,origin+Vector2(37,41),35,tint,h.TITLE,0.)
		for j in 3:h.gem(origin+Vector2(404+32*j,42),10,tint if j<stage else Color("464b4f"))
		var label:String=["Урон","Защита"][i]
		var stat:="%s    +%d%%"%[label,bonus*stage]
		if stage<3:stat+="    →    +%d%%"%(bonus*(stage+1))
		h.words(stat,origin+Vector2(37,87),23,h.IVORY,h.BODY,0.)
		if stage==3:
			h.linework(origin+Vector2(259,158),120)
			h.words("Закалка завершена",origin+Vector2(259,224),29,TEAL,h.TITLE)
			continue
		var parts:Dictionary=t.smith_parts(key)
		var stock:Array=t.smith_stock(key)
		var line:=0
		var missing:String=t.smith_missing(key)
		if parts.is_empty():h.words("Материалы кузнеца",origin+Vector2(37,175),22,TEAL,h.BODY,0.)
		for id in parts:
			var y:=139+33*line
			var item:String=g.life.Lore.GOODS[id] if tier>=2 else g.gear.label(id)
			h.words(item,origin+Vector2(37,y),22,h.IVORY,h.BODY,0.)
			h.words("%d / %d"%[stock[id],parts[id]],origin+Vector2(479,y),22,TEAL if stock[id]>=parts[id] else Color("ffa382"),h.BODY,1.)
			line+=1
		var action:String="Подтвердить" if t.smith_order==key else ("Закалить" if missing=="" else "Нужно")
		h.button("buy_"+key,"%s  ·  ур. %d  ·  %d с."%[action,t.smith_level(key),t.price(key)],origin+Vector2(259,278),450,missing=="",66)
	h.words(t.reply if t.reply!="" else "Закалка усиливает любое снаряжение. Новые вещи создавай в разделе «Снаряжение».",p+Vector2(561,510),21,TEAL)
	h.button("resume","Закрыть",p+Vector2(561,580),346,false,65)
