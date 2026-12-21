extends "res://domain/panel.gd"

const CHART=preload("res://drumir.png")
const OCHRE=Color("e6bc79")
const FLAME=Color("ff9568")

func _map(h,e,p:Vector2):
	var ward:Vector2=e.w.center(e.city)
	var cart=ward
	if e.cargo==e.Cargo.AMBUSH and e._bound():cart=e.r.convoy.site
	if e.cargo==e.Cargo.ESCORT:cart=e.tender
	var zoom:=minf(1.06,minf(130./maxf(1.,absf(cart.y-ward.y)),193./maxf(1.,absf(cart.x-ward.x))))
	var box:=Rect2(p+Vector2(18,88),Vector2(454,284))
	var crop:=box.size/(zoom*1.2)
	var anchor:Vector2=(e.w.data.pixel(ward)-crop*.5).clamp(Vector2.ZERO,CHART.get_size()-crop)
	h.draw_texture_rect_region(CHART,box,Rect2(anchor,crop),Color("c7c3ae"))
	h.draw_rect(box,Color(OCHRE,.6),false,1.)
	var town:Vector2=box.position+(e.w.data.pixel(ward)-anchor)*zoom*1.2
	if cart!=ward:
		var tip:Vector2=box.position+(e.w.data.pixel(cart)-anchor)*zoom*1.2
		if box.grow(-8.).has_point(tip):
			h.draw_line(town,tip,INSET,6.,true)
			h.draw_dashed_line(town,tip,OCHRE,3.,10.)
			h.gem(tip,13,INSET)
			h.gem(tip,9,OCHRE)
	var tint:Color=JADE if e.result==e.Result.VICTORY else FLAME
	if cart==ward:
		h.draw_line(town,town+Vector2.UP*46,INSET,5.)
		h.draw_line(town,town+Vector2.UP*46,tint,2.)
		h.gem(town,5,tint)
		town+=Vector2.UP*46
	h.draw_circle(town,17,Color("191e24"))
	h.draw_arc(town,21,0,TAU,40,Color("080e15"),5.,true)
	h.draw_arc(town,21,0,TAU,40,tint,2.,true)
	for i in [-1,0,1]:
		var post:=town+Vector2(7*i,0 if i==0 else 2)
		h.draw_rect(Rect2(post-Vector2(2.35,10),Vector2(4.7,16 if i==0 else 14)),tint)
	h.draw_rect(Rect2(town-Vector2(9,2),Vector2(18,10)),tint)
	h.draw_rect(Rect2(town+Vector2(-2.4,2),Vector2(4.8,6)),INSET)
	if e.w.active:
		var hero:Vector2=box.position+(e.w.data.pixel(e.w.pos())-anchor)*zoom*1.2
		if box.grow(-10.).has_point(hero):
			h.draw_circle(hero,9,INSET)
			h.draw_circle(hero,6,JADE)

	if e.result==e.Result.OPEN:
		h.zones["events17:map"]=box
		var tag:=Rect2(box.end-Vector2(194,38),Vector2(194,38))
		h.draw_rect(tag,Color("101719eb"))
		h.words("Открыть карту   ›",tag.get_center(),19,h.GOLD)

func _district(h,e,p:Vector2):
	_box(h,Rect2(p,Vector2(490,478)),OCHRE)
	_fit(h,e.w.hub_name(e.city),p.x+245,p.y+36,444,h.IVORY,h.TITLE,34)
	var location:="Ур. %d    ·    Запасы %+d    ·    Стража %d/5"%[e.w.level(e.city),e.r.supply(e.city),e.c.power(e.city)]
	_fit(h,location,p.x+245,p.y+68,450,OCHRE,h.BODY,20)
	_map(h,e,p)
	_fit(h,"Гарнизон    ·    "+e.c.clan(e.c.owner(e.city)),p.x+245,p.y+405,448,JADE,h.BODY,22)
	var report:String="Нападают    ·    "+e.c.clan(e.c.attacker(e.city))
	if e.result!=e.Result.OPEN:report="Разрушения    ·    %d%%"%e.c.damage[e.city]
	_fit(h,report,p.x+245,p.y+441,448,FLAME,h.BODY,22)

func _orders(h,e,p:Vector2):
	for i in 2:
		var selected:bool=e.order==i
		var b:=Rect2(p+Vector2(i*321,0),Vector2(304,73))
		var tint:Color=JADE if selected else MIST
		h.zones["events17:"+("gate" if i==0 else "guard")]=b
		_box(h,b,tint)
		if selected:h.draw_rect(b.grow(-6),Color(JADE,.14))
		h.gem(b.position+Vector2(24,36),7,tint)
		_fit(h,e.ORDERS[i],b.get_center().x+8,p.y+22,242,h.IVORY,h.BODY,21)
		var benefit:="Прочность +%d"%e.gate_bonus() if i==0 else ("Один боец" if e.damaged else "Боец, обстрел позже на 6 с")
		_fit(h,benefit,b.get_center().x+8,p.y+50,244,tint,h.BODY,18)

func _panel(h,e,p:Vector2):
	var done:bool=e.result!=e.Result.OPEN
	var right:Vector2=p+Vector2(347,425)
	_box(h,Rect2(p,Vector2(696,478)),FLAME if not done else OCHRE)
	var open_wagon:bool=e.cargo in [e.Cargo.AMBUSH,e.Cargo.ESCORT]
	var hint:String=e.LOADS[e.story][1]
	if e.cargo==e.Cargo.HOME:hint="Обоз дошёл до стен. Выбери, как использовать уцелевший груз." if e.damaged else "Обоз цел. Реши, что нужнее гарнизону при штурме."
	elif e.cargo==e.Cargo.LOST:hint="Купцы не дошли до ворот. Остаётся дать бой силами гарнизона."
	elif open_wagon:hint=e.objective().detail
	if done:hint=e.last
	_fit(h,e.LOADS[e.story][0],p.x+348,p.y+47,623,h.IVORY,h.TITLE,40)
	_bar(h,p+Vector2(36,84),624)
	_paragraph(h,hint,p+Vector2(36,107),622,113)
	if done:
		_fit(h,e.summary(),p.x+348,p.y+247,625,JADE if e.result==e.Result.VICTORY else FLAME,h.TITLE,35)
		_fit(h,"Следующее донесение через "+e.time_label(),p.x+348,p.y+319,620,MIST,h.BODY,24)
		_fit(h,"Совет кланов получил донесение",p.x+348,p.y+411,620,h.GOLD,h.BODY,22)
		return
	if e.cargo==e.Cargo.HOME:_orders(h,e,p+Vector2(36,231))
	else:
		var banner:String="Успей до штурма" if e.c.turn==e.origin else "Вражеский отряд уже у стен"
		if open_wagon:banner=e.objective().goal
		_fit(h,banner,p.x+348,p.y+257,621,JADE if open_wagon else FLAME,h.TITLE,32)
		if e.cargo==e.Cargo.WAIT:
			_fit(h,"Спасённый груз усилит защиту. Можно сразу принять бой.",p.x+348,p.y+298,625,MIST,h.BODY,20)
	_fit(h,"За оборону    ·    55 серебра, слава +2 и припасы",p.x+348,p.y+355,625,h.GOLD,h.BODY,22)
	if open_wagon:
		var text:="Вести к воротам"
		if e.cargo==e.Cargo.ESCORT and e._return_for_cart():text="К обозу"
		elif e.cargo==e.Cargo.AMBUSH:text="Спасти обоз" if e.r._collected() and e.r._near_wagon() else "К повозке"
		h.button("events17:road",text,right,474,true,66)
	elif not e._near():
		h.button("events17:go","К городу",right,440,true,66)
	elif e.cargo==e.Cargo.WAIT:
		h.button("events17:road","Спасти обоз",right+Vector2(-161,0),304,true,66)
		h.button("events17:battle","Сразу в бой",right+Vector2(161,0),304,false,66)
	else:h.button("events17:battle","Защитить город",right,474,true,66)

func paint(h,e):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("302329"),Color("081521"),true)
	h.draw_texture_rect(h.leather,Rect2(Vector2.ZERO,h.size),true,Color(.8,.72,.63,.10))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Гонцы дозора",o+Vector2(6,32),46,h.IVORY,h.TITLE,0.)
	h.words("Городов отстояли   ·   %d"%e.wins,o+Vector2(8,75),21,h.GOLD,h.BODY,0.)
	_fit(h,"До смены   ·   "+e.time_label(),o.x+549,o.y+50,276,FLAME,h.BODY,25)
	h.button("events17:pin","В журнал",o+Vector2(831,49),237,false,64)
	h.button("heirs","Назад",o+Vector2(1099,49),218,false,64)
	_district(h,e,o+Vector2(3,105))
	_panel(h,e,o+Vector2(516,105))
	var note:String=e.message
	if e.result!=e.Result.OPEN:note="Передышка. Пока гонец в пути, загляни на рынок или помоги жителям починить стены."
	if note=="":note=e.last if e.last!="" else "Один вызов на два хода Совета. Если не успеешь, город потеряет припасы, а стены получат до 5% урона."
	_fit(h,note,o.x+608,o.y+631,1186,RED if e.message!="" else PALE,h.BODY,22)
