extends "res://domain/panel.gd"
const TABS:=["Караваны","Земли","Стаи","Замок","Военный совет"]
const TEAL:=Color("83d9ca")
const CORAL:=Color("ff9f76")
const WOOD:=Color("dfbc81")
const PALETTE:=[TEAL,WOOD,Color("a4cda1"),Color("91c6e8"),Color("e2abb3")]

func _button(h,key:String,label:String,point:Vector2,width:int,accent:=false):
	h.button("realm15_"+key,label,point,width,accent,59.)

func _row(h,o:Vector2,width:int,key:String,title:String,subtitle:String,selected:bool,ink:Color,height:=74):
	var b:=Rect2(o,Vector2(width,height))
	h.zones["realm15_"+key]=b
	h.draw_colored_polygon(h.bevel(b,6),Color("294a4b") if selected else Color("182933"))
	h.rim(b,6,ink.darkened(.2) if selected else Color("3a4543"),Color("172733"))
	h.gem(o+Vector2(21,height*.5),7,ink if selected else Color("56666c"))
	var y:=b.get_center().y
	_fit(h,title,o.x+43,y-(13 if subtitle!="" else 0),width-63,h.IVORY,h.BODY,22,0)
	if subtitle!="":_fit(h,subtitle,o.x+43,y+15,width-63,ink,h.BODY,18,0)

func _heading(h,o:Vector2,text:String,sub:String,col:Color):
	_fit(h,text,o.x+349,o.y+45,638,h.IVORY,h.TITLE,38)
	_fit(h,sub,o.x+349,o.y+91,638,col,h.BODY,22)
	_bar(h,o+Vector2(40,122),618)

func _stats(h,p:Vector2,txt:String,value:String,ink:Color):
	h.words(txt,p,20,PALE,h.BODY,0.)
	_fit(h,value,p.x+393,p.y,208,ink,h.BODY,21,1.)

func _town(h,r,o:Vector2):
	var w=r.w
	var c=r.c
	var i:int=r.area
	var g=r.g
	var owner:int=c.owner(i)
	var col:Color=c.color(owner)
	_fit(h,w.hub_name(i),o.x+245,o.y+45,313,h.IVORY,h.TITLE,34)
	_button(h,"prev","‹",o+Vector2(53,47),67)
	_button(h,"next","›",o+Vector2(437,47),67)
	_fit(h,c.clan(owner)+"   ·   ур. "+str(w.level(i)),o.x+245,o.y+94,446,col,h.BODY,21)
	_bar(h,o+Vector2(44,122),402)
	var p:=o+Vector2(47,157)
	var danger:int=c.danger[i]
	_stats(h,p,"Гарнизон",str(c.power(i))+" / 5   ·   "+["Мир","Дозор","Осада","Штурм"][danger],CORAL if danger>=2 else TEAL)
	_stats(h,p+Vector2(0,39),"Разрушения","%d%%"%c.damage[i],CORAL if c.damage[i]>0 else TEAL)
	_stats(h,p+Vector2(0,78),"Запасы","%+d   ·   цены %+d%%"%[r.supply(i),r.fee(i)] if r.supply(i)!=0 else "В норме",TEAL if r.supply(i)>=0 else CORAL)
	_stats(h,p+Vector2(0,117),"Слава",str(g.life.reputation[i]),h.GOLD)
	_stats(h,p+Vector2(0,156),"Розыск","%d / 3"%[g.domain.surcharge(i)/10],CORAL if g.domain.surcharge(i)>0 else TEAL)
	_button(h,"here","Здесь",o+Vector2(130,383),196)
	_button(h,"mark","Отметить",o+Vector2(356,383),196)

func _road(h,r,o:Vector2):
	var w=r.w
	var i:int=r.area
	var life=r.g.life
	var next:int=life.destination(i)
	if not r.convoy.is_empty():
		i=r.convoy.region
		var raid:bool=r.convoy.task==r.RAID
		var stage:int=r.convoy.stage
		_heading(h,o,"Засада на купцов" if raid else "Обоз под ударом",w.hub_name(i)+"   ·   "+["По следу","Бой","У повозки"][stage],CORAL if raid else TEAL)
		var tips:=["Выйди за ворота. На подходе к повозке появится отряд. Заверши бой и вернись к грузу.","Зачисти тракт. Противники могут отступить к повозке, если увести их слишком далеко от неё.","Вернись к повозке, встань рядом и коснись её названия. Можно также завершить дело здесь."]
		tips[1]="Купцы трубят в рог. Через 20 секунд к охране присоединится дозорный. Перехвати груз до его прихода." if raid else "Сражайся рядом с повозкой. Если отойти, налётчики начнут портить товар. Потеря груза уменьшает плату вдвое."
		if r.risk>=20.:tips[1]="На помощь охране прибежал дозорный. Одолей его и остальных стражников." if raid else "Часть товара испорчена. Расправься с налётчиками и спаси купцов."
		_paragraph(h,tips[stage],o+Vector2(45,157),605,138)
		_fit(h,"Груз под охраной. Стража уже знает твоё имя." if raid else "За спасение купцы поручатся перед стражей.",o.x+349,o.y+310,627,h.GOLD,h.BODY,20)
		_button(h,"follow","Забрать груз" if r._near_wagon() and stage==2 else "К повозке",o+Vector2(205,383),315,true)
		_button(h,"leave","Бросить обоз",o+Vector2(515,383),269)
	elif life.is_escort():
		_heading(h,o,"Охрана каравана",w.hub_name(life.order.from)+"   →   "+w.hub_name(life.order.to),TEAL)
		_paragraph(h,"Повозка повторяет твой путь. На тракте могут встретиться дозорные или грабители. Разберись с ними и сдай заказ у доски города назначения.",o+Vector2(45,151),608,151)
		_fit(h,life.brief(),o.x+349,o.y+313,606,h.GOLD,h.BODY,22)
		_button(h,"service","Продолжить",o+Vector2(349,383),430,true)
	else:
		_heading(h,o,"Торговый тракт",w.hub_name(i)+"   →   "+w.hub_name(next),TEAL)
		var info:="Вступи в охрану и доведи обоз до доски в соседнем городе. Можно отбить повозку у разбойников или самому ограбить купцов. Подвоз снижает цены и помогает чинить стены."
		if i!=r.g.locals.area():info="Выбран другой город. Поставь отметку в атласе и доберись до его площади. Чтобы наняться здесь, нажми «Здесь»."
		elif r.jobs[i]==r.c.turn:info="Местные повозки уже ушли. Через %d с игрового времени прибудут новые. До тех пор можно взять на доске заказ на сопровождение."%ceili(r.c.PERIOD-r.c.elapsed)
		_paragraph(h,info,o+Vector2(40,144),617,153)
		_fit(h,"Спасение   +%d серебра     /     Налёт   +%d и розыск"%[17+w.level(i),29+w.level(i)],o.x+349,o.y+316,637,h.GOLD,h.BODY,21)
		_button(h,"escort","Охранять",o+Vector2(130,383),201)
		_button(h,"rescue","Спасти",o+Vector2(349,383),207,true)
		_button(h,"raid","Напасть" if r.confirm=="raid" else "Ограбить",o+Vector2(568,383),201)

func _lands(h,r,o:Vector2):
	var c=r.c
	var i:int=r.area
	_heading(h,o,"Донесения с границы","До следующего хода   ·   %d с"%ceili(c.PERIOD-c.elapsed),WOOD)
	var text:String=c.rumor(i)
	if c.damage[i]>0:text+=" Для ремонта нужно 5 серебра, 2 древесины и 1 руда. Ты восстановишь до 35% города."
	else:text+=" Запасы уходят на ремонт стен после осады. Падение крепости ударит и по соседнему рынку."
	_paragraph(h,text,o+Vector2(43,144),613,124)
	var report:String=c.news[0] if not c.news.is_empty() else "Вступи в клан, создай своё знамя или заключи союз через совет."
	_fit(h,report,o.x+344,o.y+292,623,TEAL,h.BODY,20)
	_button(h,"front","К осаде",o+Vector2(106,381),157)
	_button(h,"repair","Ремонт",o+Vector2(273,381),154)
	_button(h,"council","Кланы",o+Vector2(440,381),154,true)
	_button(h,"law","Закон",o+Vector2(599,381),135)

func _herds(h,r,left:Vector2,right:Vector2):
	var k:int=r.cycle()
	for j in r.HERDS.size():
		var zone:int=r.herd_region(j,k)
		var status:String=r.w.hub_name(zone)+"  ·  ур. "+str(mini(40,r.w.level(zone)+2))
		if r.marks[j]>=k:status="Вожак побеждён"
		_row(h,left+Vector2(23,25+j*100),444,"pack_%d"%j,r.HERDS[j][0],status,r.pack==j,PALETTE[2],88)
	var i:int=r.pack
	_heading(h,right,r.HERDS[i][0],r.SCENTS[i],PALETTE[2])
	_paragraph(h,r.COUNTERS[i]+" Через пять минут пути стая сменит угодья. Следующая область — «"+r.w.hub_name(r.herd_region(i,k+1))+"».",right+Vector2(42,146),613,149)
	_fit(h,"До перехода   ·   %d с    /    За вожака   +9 серебра"%ceili(r.CYCLE-fmod(r.w.travel_time,r.CYCLE)),right.x+349,right.y+314,618,h.GOLD,h.BODY,21)
	_button(h,"track","По следу",right+Vector2(183,383),294,true)
	_button(h,"titans","Мировые боссы",right+Vector2(508,383),303)

func _keep_page(h,r,left:Vector2,right:Vector2):
	var d=r.g.domain
	for j in r.WINGS.size():
		var p:=left+Vector2(22,20+j*68)
		_row(h,p,446,"wing_%d"%j,r.WINGS[j],"",r.wing==j,PALETTE[3],60)
		for a in 3:h.gem(p+Vector2(361+27*a,30),7,h.GOLD if r.ranks[j]>a else Color("40565f"))
	var i:int=r.wing
	var home:String=d.label(d.home) if d.home>=0 else "Сначала выбери город и подпиши грамоту"
	_heading(h,right,r.WINGS[i],home,PALETTE[3])
	_paragraph(h,r.WORK[i],right+Vector2(44,148),611,123)
	var price:Array=r.cost()
	var line:="Высшая ступень" if r.ranks[i]==3 else "Серебро %d/%d   ·   Дерево %d/%d   ·   Руда %d/%d"%[r.g.town.data.silver,price[0],r.g.gear.stock(1),price[1],r.g.gear.stock(0),price[2]]
	if d.home<0:line="Для грамоты нужно 45 серебра, 4 древесины и 3 руды"
	_fit(h,line,right.x+349,right.y+302,635,h.GOLD,h.BODY,22)
	if d.home<0:
		_button(h,"keep","Основать замок",right+Vector2(349,383),408,true)
	elif i==5 and r.ranks[5]>0:
		_button(h,"keep","Во двор",right+Vector2(119,383),177)
		_button(h,"vault","Спуститься",right+Vector2(339,383),228,true)
		if r.ranks[i]<3:_button(h,"build","Улучшить",right+Vector2(565,383),188)
	else:
		_button(h,"keep","Замок и казна",right+Vector2(192,383),298)
		if r.ranks[i]<3:_button(h,"build","Улучшить" if r.ranks[i] else "Строить",right+Vector2(505,383),288,true)

func _orders(h,r,left:Vector2,right:Vector2):
	var c=r.c
	for i in r.NAMES.size():
		_row(h,left+Vector2(22,22+86*i),446,"officer_%d"%i,r.NAMES[i],"Командует" if r.officer==i else "Назначить за 10 серебра",r.captain==i,PALETTE[4],75)
	_fit(h,"Нужны казармы в личном замке" if r.ranks[4]==0 else "Казармы   ·   ступень %d из 3"%r.ranks[4],left.x+246,left.y+306,434,h.GOLD,h.BODY,20)
	_button(h,"appoint","Служит" if r.captain==r.officer else "Назначить",left+Vector2(245,383),368,true)
	var p:=right+Vector2(349,49)
	_fit(h,r.w.hub_name(r.area),p.x,p.y,444,h.IVORY,h.TITLE,34)
	_button(h,"prev","‹",p+Vector2(-289,0),69)
	_button(h,"next","›",p+Vector2(289,0),69)
	_fit(h,c.clan(c.owner(r.area))+"  ·  гарнизон %d/5"%c.power(r.area),p.x,p.y+46,531,TEAL,h.BODY,21)
	_bar(h,right+Vector2(38,122),622)
	_paragraph(h,r.TACTICS[r.captain],right+Vector2(40,143),617,93)
	_fit(h,"Дозор   ·   "+(r.w.hub_name(r.agent) if r.agent>=0 else "при обороне задержит обстрел на 8 с"),p.x,p.y+215,617,TEAL,h.BODY,21)
	_fit(h,"Шпион   ·   "+(r.w.hub_name(r.siege_intel) if r.siege_intel>=0 else "при штурме ослабит ворота на 25%"),p.x,p.y+256,617,CORAL,h.BODY,21)
	_button(h,"scout","Дозор · 7",right+Vector2(182,383),284)
	_button(h,"spy","Шпион · 12",right+Vector2(509,383),284)

func paint(h,r):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("10272cfb"),Color("070e17fd"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Кланы и дороги",o+Vector2(7,28),48,h.IVORY,h.TITLE,0.)
	_fit(h,r.c.clan(r.c.member),o.x+742,o.y+34,389,TEAL,h.BODY,24)
	_fit(h,"%d серебра"%r.g.town.data.silver,o.x+1208,o.y+34,243,h.GOLD,h.BODY,23,1.)
	for j in TABS.size():
		var b:=Rect2(o+Vector2(3+j*244,81),Vector2(233,58))
		var tint:Color=PALETTE[j]
		var chosen:bool=j==r.tab
		h.zones["realm15_tab_%d"%j]=b
		h.draw_colored_polygon(h.bevel(b,8),tint.darkened(.76 if chosen else .9))
		h.rim(b,8,tint if chosen else Color("37413e"),Color("24393c"))
		_fit(h,TABS[j],b.get_center().x,b.get_center().y,208,tint if chosen else h.IVORY,h.BODY,22)
		if chosen:h.gem(b.get_center()+Vector2.DOWN*29,6,tint)
	var left:=o+Vector2(2,158)
	var right:=o+Vector2(516,158)
	_box(h,Rect2(left,Vector2(490,440)),PALETTE[r.tab])
	_box(h,Rect2(right,Vector2(698,440)),PALETTE[r.tab])
	if r.tab<2:_town(h,r,left)
	match r.tab:
		0:_road(h,r,right)
		1:_lands(h,r,right)
		2:_herds(h,r,left,right)
		3:_keep_page(h,r,left,right)
		4:_orders(h,r,left,right)
	var tip:String=[
		"В каждом городе за ход Совета можно спасти или ограбить одну повозку.",
		"Кланы решают судьбу земель. На площади можно восстановить город после боя.",
		"Запасы снижают цены. Если победить мирового босса, город получит два обоза.",
		"Строить можно в родном городе без розыска. Сначала оформи грамоту.",
		"Можно держать по одному дозору и шпиону. Новый приказ заменяет старый."
	][r.tab]
	_fit(h,r.msg if r.msg!="" else tip,o.x+5,o.y+642,952,CORAL if r.warning else (TEAL if r.msg!="" else PALE),h.BODY,20,0.)
	_button(h,"back","Назад",o+Vector2(1094,640),232)
