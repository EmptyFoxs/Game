extends "res://domain/panel.gd"

func _medal(h,at:Vector2,i:int,c:Color):
	h.draw_circle(at,35.,h.INK)
	h.draw_arc(at,33.,0.,TAU,54,c,2.,true)
	h.draw_arc(at,29.,0.,TAU,54,Color(c,.4),1.5,true)
	h.words(["I","II"][i],at+Vector2.UP,35,c,h.TITLE)
	for s in [-1,1]:h.gem(at+Vector2(33*s,0),4,c)

func _line(h,p:Vector2,label:String,value:String,c:Color):
	h.words(label,p,20,PALE,h.BODY,0.)
	_fit(h,value,p.x+514.,p.y,249,c,h.BODY,22,1.)

func _card(a,h,i:int,p:Vector2):
	var c:Color=h.GOLD if i==0 else JADE
	var r:Dictionary=a.results[i]
	_box(h,Rect2(p,Vector2(598,447)),c)
	_medal(h,p+Vector2(60,58),i,c)
	_fit(h,a.g.paths.kit_name(i),p.x+115,p.y+22,451,h.IVORY,h.TITLE,27,0.)
	var moves:PackedStringArray=a.kit_text(i).split("  +  ")
	if moves.size()>2:
		for j in 2:
			var row:="   ·   ".join(moves.slice(2*j,2*j+2))
			_fit(h,row,p.x+115,p.y+49+j*20,451,h.IVORY,h.BODY,16,0.)
	else:_fit(h,a.kit_text(i),p.x+115,p.y+60,451,h.IVORY,h.BODY,18,0.)
	_fit(h,a.kit_text(i,true),p.x+115,p.y+93,451,c,h.BODY,17,0.)
	_bar(h,p+Vector2(36,114),526.)
	if r.is_empty() or a.stale(i):
		if r.is_empty():
			h.words("Условия поединка" if i==0 else "Охота на Ловчего",p+Vector2(299,159),31,c,h.TITLE)
			var hint:="Трое противников, одна минута. Судья снимает временные усиления и даёт полный запас сил. Зелья и свитки запрещены. Бои бесплатны, добычи и опыта нет."
			if i==1:hint="Лучник уходит в тень. Ищи голубые следы, подойди ближе и зажги факел. В круге света Ловчий теряет невидимость и замирает на 1,8 секунды."
			_paragraph(h,hint,p+Vector2(41,193),516,136)
		else:
			h.words("Комплект изменился",p+Vector2(299,177),33,c,h.TITLE)
			_paragraph(h,"Пройди испытание ещё раз. Судья запишет результат с новыми умениями.",p+Vector2(43,226),510,100)
	else:
		var x:=p+Vector2(42,151)
		h.words(r.status,x,31,c if r.status=="Победа" else RED,h.TITLE,0.)
		h.words(("%.1f с"%r.time).replace(".",","),x+Vector2(514,0),30,h.IVORY,h.TITLE,1.)
		_line(h,x+Vector2(0,48),"Урон по тройке","%d / %d"%[r.dealt,r.total],h.IVORY)
		_line(h,x+Vector2(0,85),"Потеря здоровья",str(r.lost),h.IVORY)
		_line(h,x+Vector2(0,122),"Потрачено маны",str(r.spent),h.IVORY)
		_line(h,x+Vector2(0,159),"Прервано атак",str(r.broken),h.IVORY)
		_line(h,x+Vector2(0,196),"Раскрыто факелом",str(r.reveals),h.IVORY)
	var ready:bool=a.g.paths.selected>=0
	var play:bool=ready and (r.is_empty() or a.stale(i))
	var label:String=("В бой" if r.is_empty() else "Повторить")+"  ·  "+a.g.paths.kit_name(i)
	h.button("vet_"+str(i) if ready else "vet_choose"+str(i),label if ready else "Выбрать специализацию",p+Vector2(299,397),519,play,59)

func _battle(a,h):
	var g=a.g
	var center:=Vector2(h.size.x*.5,49.)
	if a.trial:g.trials17.ui.field(g.trials17,h)
	h.aim_guide()
	if g.red>0.:h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(.8,.0,.0,minf(g.red,.23)))
	h.grad(Rect2(.0,.0,h.size.x,171),Color(h.INK,.93),Color(h.INK,0.),true)
	h.medallion(Vector2(57,56),34,5,h.BRASS)
	_fit(h,g.paths.title(),99.,34.,160.,h.IVORY,h.TITLE,24,0.)
	h.words("%d / %d"%[ceili(g.hp),int(g.max_hp)],Vector2(347,34),17,h.IVORY,h.BODY,1.)
	h.bar(Vector2(96,59),247,clampf(g.hp/g.max_hp,0.,1.))
	h.draw_rect(Rect2(96,79,246,10),Color("181726"))
	h.grad(Rect2(96,79,246*clampf(g.mana/g.max_mana,0.,1.),10),Color("5279c4"),Color("91dfff"))
	h.words(str(floori(g.mana)),Vector2(349,84),17,h.BLUE,h.BODY,0.)
	_box(h,Rect2(center-Vector2(224,38),Vector2(448,82)),h.BRASS)
	var countdown:=ceili(a.LIMIT-a.seconds)
	if a.trial:g.trials17.ui.banner(g.trials17,h,center,countdown)
	else:
		_fit(h,"Турнир    ·    "+g.paths.kit_name(),center.x,center.y-11.,422,h.IVORY,h.TITLE,29)
		h.words("%d с      ·      Враги  %d / 3      ·      Срывы  %d"%[countdown,g.alive_count(),a.broken],center+Vector2(0,22),18,RED if countdown<=10 else h.GOLD)
	h.menu_icon("pause",Vector2(h.size.x-57,49))
	h.menu_icon("sound",Vector2(h.size.x-130,49))
	if not g.foes[2].dead and (not a.trial or g.trials17.hunting()):
		var text:="Факел" if a.torch<=0 else ("Факел   %.1f с"%a.torch).replace(".",",")
		if a.veil>0. and a.torch<=0.:text="Зажечь факел"
		h.button("vet_light",text,Vector2(h.size.x-145,130),250,a.veil>0. and a.torch<=0.,62)
		if a.veil>0.:
			var range_m:float=g.hero.position.distance_to(g.foes[2].node.position)
			var point:=Vector2(h.size.x-145,185)
			h.draw_colored_polygon(h.bevel(Rect2(point-Vector2(123,17),Vector2(246,34)),7),Color(h.INK,.88))
			h.words(("До следа  %.1f / 6,6 м"%range_m).replace(".",","),point,18,JADE if range_m<=6.6 else RED)
	if g.notice_time>0.:
		h.draw_colored_polygon(h.bevel(Rect2(center+Vector2(-275,60),Vector2(550,45)),8),Color(h.INK,.85))
		_fit(h,g.notice,center.x,center.y+82,520,h.GOLD,h.BODY,20)
	h.controls()
	g.bag.ui.slots(h)

func paint(a,h):
	var c:Vector2=h.size*.5
	if a.active:
		if a.g.page=="":
			_battle(a,h)
			return
		h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("07131bba"))
		_box(h,Rect2(c-Vector2(312,162),Vector2(624,324)),h.GOLD)
		h.words("Поединок приостановлен",c+Vector2.UP*102,38,h.IVORY,h.TITLE)
		h.button("resume","Продолжить",c+Vector2.UP*16,469,true,64)
		h.button("vet_stop","Завершить попытку",c+Vector2.DOWN*73,469,false,61)
		return
	var o:Vector2=(c-Vector2(608,338)).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("172931f8"),Color("091219fe"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Турнир Ветеранов",o+Vector2(5,39),49,h.IVORY,h.TITLE,0.)
	h.words("Восточный замок   ·   «Срыв», главы 23–24",o+Vector2(7,88),22,h.GOLD,h.BODY,0.)
	_fit(h,a.g.paths.title(),o.x+917,o.y+51,420,JADE,h.TITLE,34,1.)
	h.button("vet_skills","Умения",o+Vector2(1089,51),242,false,60)
	for i in 2:_card(a,h,i,o+Vector2(i*616,125))
	var advice:="Каждая кнопка запускает новый бой с теми же противниками."
	if a.g.paths.selected<0:advice="Выбери специализацию и собери два комплекта в разделе «Умения»."
	elif a.kit_text(0)==a.kit_text(1) and a.kit_text(0,true)==a.kit_text(1,true):advice="Комплекты одинаковы. В «Умениях» измени один из них."
	elif not a.results[0].is_empty() and not a.results[1].is_empty() and not a.stale(0) and not a.stale(1):
		var one=a.results[0]
		var two=a.results[1]
		if one.status=="Победа" and two.status=="Победа":
			var faster:="Ничья"
			if absf(one.time-two.time)>.1:faster=a.g.paths.kit_name(0 if one.time<two.time else 1)+" быстрее на "+("%.1f с"%absf(one.time-two.time)).replace(".",",")
			advice=faster+"     ·     Потеря здоровья    %d и %d"%[one.lost,two.lost]
		else:advice="Сравни потерю здоровья и нанесённый урон или повтори бой."
	if a.mistakes!="":advice=a.mistakes
	_fit(h,advice,o.x+8,o.y+627,948,PALE,h.BODY,23,0.)
	h.button("vet_back","Назад",o+Vector2(1089,627),242,false,59)
