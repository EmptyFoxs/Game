extends "res://domain/panel.gd"

const ATLAS=preload("res://drumir.png")
const TABS:=["Стройка","Указы","Обозы","Осада","Служба"]
const HUES:=[Color("90dfbe"),Color("f4c578"),Color("85c9f8")]
const INK:=Color("0a141c")
const POLICY_HELP:=[
	"−5% к цене покупки. При четырёх запасах и более в поселение приезжают две семьи за сбор.",
	"+3 серебра в казну за сбор. Покупки на местном рынке дороже на 5%.",
	"В союзном городе гарнизон усилит один отряд. На его содержание уходит запас за сбор."]
const ORDER_HELP:=[
	"При штурме выбивают 65 прочности ворот. При обороне чинят их на 65 до пролома.",
	"Восстанавливают герою 32% здоровья, живым бойцам отряда — 50%.",
	"Два снаряда по ближайшему врагу. Взрыв через 0,91 с. Подгадай, когда враги скучатся."]
const DISTRICT_HELP:=[
	"За каждую ступень мельница добавляет один запас при сборе. В сытое поселение переселяются новые семьи.",
	"Открывает торговые обозы. Каждая ступень даёт +2 серебра в казну за сбор и за рейс. Со II ступени скупщики платят больше.",
	"Каждая ступень даёт воротам +16 прочности. Со II ступени сытая стража получает отряд. Открывает приказы в осаде."]
var controls=preload("res://workshop/bench.gd").new()

func _chip(h,key:String,label:String,p:Vector2,w:float,selected:=false,tint:=JADE):
	controls._chip(h,"land:"+key,p,Vector2(w,56),label,tint,selected)
func _label(h,text:String,p:Vector2,w:float,tint:=PALE,size:=21,align:=0.):
	_fit(h,text,p.x,p.y,w,tint,h.BODY,size,align)
func _title(h,text:String,p:Vector2,w:float,tint:=LIGHT,size:=32,align:=0.):
	_fit(h,text,p.x,p.y,w,tint,h.TITLE,size,align)
func _text(h,s:String,p:Vector2,w:float,rows:int,tint:=PALE,px:=20):
	var parts:=_lines(s,h.BODY,w,px)
	while parts.size()>rows and px>16:
		px-=1
		parts=_lines(s,h.BODY,w,px)
	for j in parts.size():_label(h,parts[j],p+Vector2.DOWN*j*(px+5),w,tint,px)
func _bar21(h,p:Vector2,width:float,amount:float,tint:Color):
	h.draw_rect(Rect2(p,Vector2(width,5)),Color("31414d"))
	if amount>0.:h.grad(Rect2(p,Vector2(width*minf(1.,amount),5)),tint.darkened(.28),tint)

func _icon(h,p:Vector2,n:int,tint:Color):
	h.draw_circle(p,30.,INK,true,-1,true)
	h.draw_arc(p,29.,.13,TAU-.13,48,Color(tint,.52),1.6,true)
	match n:
		0:
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-10,18),p+Vector2(-4,-6),p+Vector2(4,-6),p+Vector2(10,18)]),tint.darkened(.3))
			var hub:=p+Vector2.UP*5
			for i in 4:
				var axis:=Vector2.from_angle(PI*.18+i*PI*.5)
				var d:=axis.orthogonal()
				h.draw_colored_polygon(PackedVector2Array([hub,hub+axis*16.,hub+axis*17.+d*6.,hub+axis*7.+d*4.]),tint)
			h.gem(hub,5.,INK)
			h.gem(hub,3.,h.GOLD)
		1:
			h.draw_rect(Rect2(p+Vector2(-14,-4),Vector2(28,18)),tint,false,2.,true)
			h.draw_rect(Rect2(p+Vector2(-17,7),Vector2(34,7)),tint)
			for i in 5:
				var start:=p+Vector2(-13+6.5*i,-6)
				var col:=tint if i%2==0 else tint.darkened(.4)
				h.draw_circle(start,3.8,col,true,-1,true)
				h.draw_line(start,p+Vector2(-10+5*i,-15),col,6.,true)
		2:
			h.draw_rect(Rect2(p+Vector2(-12,-10),Vector2(24,25)),tint)
			for i in 3:h.draw_rect(Rect2(p+Vector2(-15+12*i,-17),Vector2(6,12)),tint)
			h.draw_circle(p+Vector2(0,7),4.,INK)
			h.draw_rect(Rect2(p+Vector2(-4,7),Vector2(8,10)),INK)
			h.draw_rect(Rect2(p+Vector2(-2,-6),Vector2(4,5)),INK)

func _map(h,s,p:Vector2):
	var i:int=s.area
	var b:=Rect2(p,Vector2(354,120))
	var focus:Vector2=s.w.data.pixel(s.w.center(i))
	var tex:=ATLAS.get_size()
	var extent:=b.size*.77
	var source:=Rect2((focus-extent*.5).clamp(Vector2.ZERO,tex-extent),extent)
	h.draw_texture_rect_region(ATLAS,b,source,Color("d4d7d0"))
	h.draw_rect(b,Color("0b182c3f"))
	h.grad(b,Color("08151a00"),Color("08151ae8"),true)
	h.draw_rect(b,h.BRASS,false,1.3)
	var at:Vector2=b.position+(focus-source.position)*b.size/source.size
	var hue:Color=s.c.color(s.c.owner(i))
	h.draw_circle(at,16.,INK,true,-1,true)
	h.draw_circle(at,15.,hue,false,1.9,true)
	h.gem(at,8,hue)
	var status:String="Осада" if s.c.danger[i]>=2 else ("Война" if s.hostile(i) else ("Союз" if s.c.allied(i) else "Мир"))
	_label(h,s.c.clan(s.c.owner(i)),p+Vector2(12,99),227,Color.WHITE,19)
	_label(h,status,p+Vector2(342,99),94,RED if s.hostile(i) or s.c.danger[i]>=2 else JADE,19,1.)

func _region(h,s,p:Vector2):
	var i:int=s.area
	_box(h,Rect2(p,Vector2(398,500)),h.BRASS)
	_chip(h,"prev","‹",p+Vector2(46,45),58)
	_chip(h,"next","›",p+Vector2(352,45),58)
	_title(h,s.w.hub_name(i),p+Vector2(199,36),230,h.IVORY,31,.5)
	_label(h,"%d / %d    ·    ур. %d"%[i+1,s.w.count(),s.w.level(i)],p+Vector2(199,64),215,MIST,17,.5)
	_map(h,s,p+Vector2(22,87))
	_title(h,s.state(i),p+Vector2(23,236),260,h.GOLD,28)
	_label(h,"%d / %d мест"%[s.used(i),s.slots(i)],p+Vector2(375,236),124,MIST,19,1.)
	if s.towns.has(i):
		var t:Dictionary=s.towns[i]
		var records:=[["Дворы",t.homes,24],["Запасы",t.food,s.MAX_FOOD],["Казна",t.cash,s.MAX_CASH]]
		for j in 3:
			var q:=p+Vector2(24,280+j*38)
			var col:Color=[HUES[2],HUES[0],HUES[1]][j]
			if j==1 and t.food<4:col=RED
			_label(h,records[j][0],q,105,col,19)
			_bar21(h,q+Vector2(110,-2),146,float(records[j][1])/records[j][2],col)
			_label(h,"%d/%d"%[records[j][1],records[j][2]],q+Vector2(348,0),87,col,19,1.)
		_label(h,"Сбор через %d с    ·    %+d зап.    ·    +%d сер."%[ceili(s.PERIOD-s.elapsed),s.delta(i),s.income(i)],p+Vector2(199,397),361,PALE,19,.5)
	else:
		_text(h,"Приди к городским воротам. Выбери первую постройку и получи грамоту на развитие этой земли.",p+Vector2(24,280),350,4,h.IVORY,21)
		_label(h,"В начале 8 дворов и 6 запасов",p+Vector2(199,397),350,JADE,19,.5)
	_chip(h,"here","Где я",p+Vector2(96,452),150)
	_chip(h,"pin","В атлас",p+Vector2(282,452),190)

func _build(h,s,p:Vector2):
	var i:int=s.area
	_label(h,"Серебро   %d         Руда   %d         Древесина   %d"%[s.g.town.data.silver,s.g.gear.stock(0),s.g.gear.stock(1)],p+Vector2(398,36),749,h.IVORY,22,.5)
	for j in 3:
		var b:=Rect2(p+Vector2(21+j*255,74),Vector2(242,146))
		var tint:Color=HUES[j]
		_box(h,b,tint if j==s.site else tint.darkened(.43))
		h.zones["land:site"+str(j)]=b
		if j==s.site:h.draw_colored_polygon(h.bevel(b.grow(-6),6),Color(tint,.11))
		var q:=b.get_center()
		_icon(h,q-Vector2(0,29),j,tint)
		_title(h,s.PROJECTS[j],q+Vector2(0,22),223,tint,26,.5)
		for k in 3:
			var m:=q+Vector2(25*(k-1),49)
			h.gem(m,7,tint)
			if k>=s.rank(i,j):h.gem(m,5,INK)
	_text(h,DISTRICT_HELP[s.site],p+Vector2(26,252),747,3,h.IVORY,21)
	var cost:Array=s.price(i,s.site)
	var full:bool=s.rank(i,s.site)>=3 or s.used(i)>=s.slots(i)
	var status:="Нужно %d серебра, %d руды и %d древесины"%[cost[0],cost[1],cost[2]]
	if full:status="Для новых мест нужно 10, 14 или 18 дворов." if s.slots(i)<6 else "Все места заняты. Можно разобрать одну ступень."
	if s.rank(i,s.site)>=3:status="Высшая ступень. Выбери другую постройку."
	if s.works.has(i):
		var project:Array=s.works[i]
		status="В работе · %s    ·    осталось %d с"%[s.PROJECTS[project[0]],project[1]]
		_bar21(h,p+Vector2(26,392),745,1.-float(project[1])/s.price(i,project[0])[3],JADE)
	_label(h,status,p+Vector2(26,355),747,JADE,22)
	if not s.works.has(i):
		if s.used(i)>1 and s.rank(i,s.site)>0:
			h.button("land:remove","Подтвердить" if s.confirm=="remove" else "Разобрать",p+Vector2(160,441),263,false,61)
		if not full:
			var name:="Получить грамоту" if cost[3]==0 else ("Строить · %d с" if s.rank(i,s.site)==0 else "Улучшить · %d с")%cost[3]
			h.button("land:build",name,p+Vector2(548,441),438,true,61)

func _policies(h,s,p:Vector2):
	var i:int=s.area
	var town:Dictionary=s.towns.get(i,{})
	for j in 3:
		var b:=Rect2(p+Vector2(22,19+j*96),Vector2(753,85))
		var current:bool=town.get("law",-1)==j
		var tint:Color=HUES[j]
		_box(h,b,tint if current else tint.darkened(.46))
		h.zones["land:law"+str(j)]=b
		h.gem(b.position+Vector2(28,42),9,tint)
		if not current:h.gem(b.position+Vector2(28,42),6,INK)
		_title(h,s.POLICIES[j],b.position+Vector2(49,41),160,tint,25)
		_text(h,POLICY_HELP[j],b.position+Vector2(213,22),518,3,h.IVORY,18)
	var item:int=s.w.resources(i)[0]
	var good:String=s.g.gear.label(item)
	_label(h,"%s в рюкзаке · %d    /    1 ед. даёт 4 запаса"%[good,s.g.gear.stock(item)],p+Vector2(398,335),733,JADE,21,.5)
	var line:="На этот сбор указ принят." if town.get("lock",false) else "Коснись указа, чтобы ввести его до следующего сбора."
	_label(h,line,p+Vector2(398,376),733,MIST,19,.5)
	if s.c.arsenal.eligible(s.c,i):
		var arsenal=s.c.arsenal
		line="Оружие %d / %d · Амбар %d · Расход гарнизона %d за сбор"%[arsenal.arms(i),arsenal.MAX_ARMS,town.food,arsenal.upkeep(s.c,i)]
		_label(h,line,p+Vector2(398,402),733,JADE,19,.5)
		h.button("land:food","Амбар",p+Vector2(144,453),225,false,57)
		if arsenal.delivery(i)>0:
			h.button("land:arms","Оружие · %d руды"%arsenal.delivery(i),p+Vector2(398,453),251,true,57)
		else:_label(h,"Оружейный склад полон",p+Vector2(398,453),242,MIST,19,.5)
		h.button("land:take","Забрать серебро",p+Vector2(652,453),225,false,57)
	else:
		h.button("land:food","Пополнить амбар",p+Vector2(213,442),374,false,61)
		h.button("land:take","Забрать серебро",p+Vector2(595,442),352,true,61)

func _caravan(h,s,p:Vector2):
	if not s.trip.is_empty():
		var a:Dictionary=s.trip
		var garrison:=a.has("owners")
		var heading:="Обоз помощи" if a.aid else "Торговый обоз"
		if garrison:heading="Обоз снабжения"
		_title(h,heading,p+Vector2(398,49),750,h.GOLD,37,.5)
		var total:int=s.journey(a.from,a.to)
		var progress:=clampf(1.-float(a.left)/total,0.,1.)
		_chip(h,"source",s.w.hub_name(a.from),p+Vector2(204,146),330)
		_chip(h,"destination",s.w.hub_name(a.to),p+Vector2(593,146),330)
		_title(h,"→",p+Vector2(398,146),45,JADE,36,.5)
		_bar21(h,p+Vector2(44,219),708,progress,JADE)
		h.gem(p+Vector2(44+708*progress,221),10,h.GOLD)
		var blockade:String=s.convoy_blockade()
		var waiting:=not blockade.is_empty()
		var state:=blockade if waiting else "Прибытие через %d с игры"%a.left
		_text(h,state,p+Vector2(42,269),711,2,RED if waiting else JADE,22)
		var details:String="В месте назначения запасы пополнятся, а угроза снизится." if a.aid else "Казна отправителя получит до %d серебра по текущему спросу."%s.proceeds(a.from,a.to)
		if garrison:details="Гарнизону отправлено %d запасов. При смене владельца обоз вернётся с остатком груза."%s.GARRISON_CARGO
		_text(h,details,p+Vector2(42,333),711,2)
		h.button("land:recall","Подтвердить" if s.confirm=="recall" else "Отозвать обоз",p+Vector2(398,442),372,false,60)
		return
	var i:int=s.area
	var j:int=s.dest
	_title(h,"Куда отправить обоз",p+Vector2(398,39),741,h.GOLD,33,.5)
	_chip(h,"west","‹",p+Vector2(70,114),85)
	_chip(h,"east","›",p+Vector2(726,114),85)
	_title(h,s.w.hub_name(j),p+Vector2(398,103),533,h.IVORY,31,.5)
	_label(h,"%s    ·    Путь %d с    ·    Подвоз %+d"%[s.c.clan(s.c.owner(j)),s.journey(i,j),s.g.realm.supply(j)],p+Vector2(398,140),540,RED if s.hostile(j) else MIST,19,.5)
	if s.c.allied(i) and s.towns.has(i):
		_chip(h,"need","Нужна помощь",p+Vector2(144,199),221)
		_chip(h,"best","Выгодный путь",p+Vector2(398,199),240)
		_chip(h,"hungry","Голодный гарнизон",p+Vector2(652,199),221)
	else:
		_chip(h,"need","Где нужна помощь",p+Vector2(209,199),359)
		_chip(h,"best","Выгодный путь",p+Vector2(586,199),359)
	_bar(h,p+Vector2(33,259),734)
	var points:int=s.influence(j) if s.c.member>=0 and s.c.allied(i) else 0
	_text(h,"За 3 запаса снизь угрозу на 1, помоги с ремонтом и получи +1 к славе. Влияние +%d."%points,p+Vector2(31,295),342,5,JADE,20)
	_text(h,"За 2 запаса получи до %d серебра в казну. Цена зависит от спроса в день прибытия. Нужен торговый двор."%s.proceeds(i,j),p+Vector2(417,295),351,5,h.IVORY,20)
	if s.c.allied(i) and s.towns.has(i) and s.garrison_destination(j):
		h.button("land:aid","Помощь",p+Vector2(144,444),221,false,61)
		h.button("land:trade","Продать груз",p+Vector2(398,444),231,false,61)
		h.button("land:garrison","Снабдить · %d"%s.GARRISON_CARGO,p+Vector2(652,444),221,true,61)
	else:
		h.button("land:aid","Отправить помощь",p+Vector2(209,444),359,false,61)
		h.button("land:trade","Продать груз",p+Vector2(586,444),359,true,61)

func _battle(h,s,p:Vector2):
	var i:int=s.area
	var c=s.c
	var points:int=c.influence[c.member] if c.member>=0 else 0
	_label(h,"Гарнизон %d/5   ·   Ворота +%d   ·   Разрушения %d%%   ·   Влияние %d"%[c.power(i),s.walls(i),c.damage[i],points],p+Vector2(398,35),750,h.GOLD,21,.5)
	if s.engineering or (not s.order.is_empty() and s.order.id>=s.CATAPULT):
		_machines(h,s,p)
		return
	for j in 3:
		var b:=Rect2(p+Vector2(22,71+j*92),Vector2(753,81))
		var tint:Color=HUES[j]
		var active:bool=j==s.plan if s.order.is_empty() else j==s.order.id
		_box(h,b,tint if active else tint.darkened(.45))
		if s.order.is_empty():h.zones["land:plan"+str(j)]=b
		h.gem(b.position+Vector2(27,40),9,tint)
		if not active:h.gem(b.position+Vector2(27,40),6,INK)
		_title(h,s.ORDERS[j],b.position+Vector2(49,39),164,tint,26)
		_text(h,ORDER_HELP[j],b.position+Vector2(225,26),507,2,h.IVORY,18)
	if s.order.is_empty():
		_label(h,"Бастион союзника    ·    3 запаса    ·    1 влияние",p+Vector2(398,373),738,JADE,22,.5)
		h.button("land:recruit","Подготовить приказ",p+Vector2(210,443),345,true,61)
		_chip(h,"machines","Осадные орудия",p+Vector2(584,443),345)
	else:
		var valid:bool=c.member==s.order.clan and c.allied(s.order.area)
		var rule:String="Отряд из области «%s» готов к следующей осаде."%s.w.hub_name(s.order.area) if valid else "Нужны клан «%s» и союз с областью «%s»."%[c.clan(s.order.clan),s.w.hub_name(s.order.area)]
		_label(h,rule,p+Vector2(398,373),741,JADE if valid else RED,20,.5)
		h.button("land:cancel","Подтвердить" if s.confirm=="cancel" else "Распустить отряд",p+Vector2(398,443),380,false,61)

func _machines(h,s,p:Vector2):
	var details:=["В штурме заменяет баллисту. Тяжёлый снаряд наносит 94 урона воротам и бьёт по большой площади.",
		"В штурме подведи башню к стене. Один союзник попадёт во двор, а гарнизон получит удар по воротам изнутри."]
	for n in 2:
		var j:int=s.CATAPULT+n
		var b:=Rect2(p+Vector2(22,71+n*113),Vector2(753,98))
		_box(h,b,HUES[n] if s.plan==j else h.BRASS)
		if s.order.is_empty():h.zones["land:plan%d"%j]=b
		_title(h,s.ORDERS[j],b.position+Vector2(19,49),232,h.IVORY,25)
		_text(h,details[n],b.position+Vector2(259,30),474,3,PALE,19)
	if s.order.is_empty():
		_text(h,"Свой бастион, ремесленник, 4 запаса, 2 оружия и 1 влияние.",p+Vector2(32,348),733,2,JADE)
		h.button("land:recruit","Подготовить орудие",p+Vector2(211,443),345,true,61)
		_chip(h,"machines","Приказы отряду",p+Vector2(584,443),345)
	else:
		_label(h,"Готово к следующему штурму · "+s.w.hub_name(s.order.area),p+Vector2(398,365),734,JADE,20,.5)
		h.button("land:cancel","Подтвердить" if s.confirm=="cancel" else "Разобрать орудие",p+Vector2(398,443),380,false,61)

func _service(h,s,p:Vector2):
	var i:int=s.area
	_title(h,"Жители на службе",p+Vector2(397,42),729,h.GOLD,33,.5)
	var cell:int=s.resistance(i)
	if cell>0:
		var occupying:String=s.c.clan(s.c.owner(i))
		_title(h,"Город под властью «%s»"%occupying,p+Vector2(397,114),716,h.IVORY,25,.5)
		if cell==s.CELL_HIDDEN:
			var resource:String=s.g.gear.label(s.w.resources(i)[0])
			_text(h,"Добровольцы оставили знак на старой двери. Они согласятся провести дозор к воротам или узнать, когда меняется караул.",p+Vector2(45,181),708,3)
			_text(h,"Дозор даст одного союзника. Гонец ослабит ворота на 24 прочности.",p+Vector2(45,280),708,2,JADE)
			h.button("land:cell_watch","Дозор · 2 (%s)"%resource,p+Vector2(205,415),329,false,61)
			h.button("land:cell_gate","Гонец · 8 серебра",p+Vector2(590,415),329,true,61)
		else:
			var assignment:="Дозор ждёт за воротами. Присоединится при штурме." if cell==s.CELL_WATCH else "Гонец узнал смену караула. К штурму ослабят ворота."
			_text(h,assignment,p+Vector2(45,181),708,2,JADE)
		return
	if not s.c.arsenal.eligible(s.c,i):
		_text(h,"Набирать жителей можно в городе своего клана после получения грамоты.",p+Vector2(45,105),708,2)
		return
	var crew:Array=s.roster(i)
	for n in crew.size():
		var top:=75+84*n
		var b:=Rect2(p+Vector2(22,top),Vector2(753,76))
		_box(h,b,h.BRASS)
		var role:int=crew[n]-2
		_title(h,s.resident(i,n),b.position+Vector2(18,33),224,h.IVORY,26)
		var duty:="Доброволец" if crew[n]==0 else "В резерве"
		if role>=0:duty=s.SERVICE[role] if s.on_duty(i,role) else s.SERVICE[role]+" · ждёт"
		_label(h,duty,b.position+Vector2(18,58),224,JADE if role>=0 else MIST,18)
		if crew[n]==0:
			_chip(h,"hire%d"%n,"Нанять · %d серебра"%s.SIGNING_PAY,b.position+Vector2(555,38),313)
			continue
		for j in s.SERVICE.size():
			var name:String="Снять" if role==j else s.SERVICE[j]
			var tint:Color=HUES[j] if role==j or (s.has_station(i,j) and j+2 not in crew) else MIST
			_chip(h,"serve%d%d"%[n,j],name,b.position+Vector2(336+162*j,38),150,role==j,tint)
	_text(h,"Стража · +1 к гарнизону, −1 запас за сбор. Ремесло · стройка быстрее на 10 с. Торговля · −5% к закупке при открытом рынке.",p+Vector2(39,437),715,2,PALE)

func paint(h,s):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	var full:=Rect2(Vector2.ZERO,h.size)
	h.grad(full,Color("152936"),Color("080f16"),true)
	h.draw_texture_rect(h.leather,full,true,Color(.65,.48,.33,.15))
	h.draw_texture_rect(h.vignette,full,false)
	_title(h,"Земли Друмира",o+Vector2(4,38),390,h.IVORY,45)
	for j in TABS.size():_chip(h,"tab"+str(j),TABS[j],o+Vector2(491+165*j,39),155,s.tab==j,h.GOLD)
	_region(h,s,o+Vector2(0,87))
	var p:=o+Vector2(418,87)
	_box(h,Rect2(p,Vector2(798,500)),h.BRASS)
	match s.tab:
		0:_build(h,s,p)
		1:_policies(h,s,p)
		2:_caravan(h,s,p)
		3:_battle(h,s,p)
		4:_service(h,s,p)
	var hint:String=[
		"По одной грамоте на каждую из 36 областей. Строить можно на месте, в мирном поселении.",
		"Сбор каждые 90 с игры. При пустом амбаре уходят две семьи, и казна не получает доход.",
		"Помощь из владения своего клана или союзника приносит влияние. В осаде оно удваивается.",
		"Приказ действует один раз. В бою нажми его название рядом с командой отряду.",
		"Стража служит в бастионе. Торговцу нужен торговый двор. Для работы всех служб в амбаре нужно 3 запаса."][s.tab]
	if s.news!="" and s.tab==0:hint=s.news
	if s.msg!="":hint=s.msg
	_text(h,hint,o+Vector2(7,623),754,2,RED if s.error else JADE if s.msg!="" else PALE,19)
	h.button("land:alliance","Совет кланов",o+Vector2(894,636),233,false,59)
	h.button("land:back","Назад",o+Vector2(1119,636),181,false,59)
