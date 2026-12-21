extends "res://domain/panel.gd"

const NOTES:=["Очаг, стеллаж, теплица","Общий сундук дома","Сырьё и заказы","Выездка скакунов"]
const USE:=["Отдохнуть","На склад","К грядкам"]
const HELP:=[
	"Огонь возвращает здоровье и ману. Утром в сумке снова есть лечебные зелья.",
	"Стеллаж добавит 90 мест к запасам сырья. Склад, сундук и подвал общие.",
	"Выращивай лён, горную сосну и лунную мяту. Пока ты в пути, на грядках созревает урожай."]

func _button(h,p:Vector2,x:int,y:int,w:int,id:String,title:String,main:=false):
	h.button("estate17:"+id,title,p+Vector2(x,y),w,main,62.)

func _caption(h,p:Vector2,y:int,s:String,ink:Color,px:=22):
	_fit(h,s,p.x+402,p.y+y,761,ink,h.BODY,px)

func _icon(h,p:Vector2,id:int,c:Color):
	h.draw_circle(p,33,INSET)
	h.draw_arc(p,32,-PI,PI,40,c.darkened(.5),2.,true)
	match id:
		0:
			h.draw_polyline(PackedVector2Array([p+Vector2(-20,0),p+Vector2(0,-17),p+Vector2(20,0)]),c,4.,true)
			h.draw_rect(Rect2(p+Vector2(-14,0),Vector2(28,15)),c)
			h.draw_rect(Rect2(p+Vector2(-4,5),Vector2(8,10)),INSET)
			h.gem(p+Vector2(0,-4),4,c)
		1:
			h.draw_rect(Rect2(p+Vector2(-18,-11),Vector2(36,25)),c,false,3.)
			h.draw_line(p+Vector2(-18,-2),p+Vector2(18,-2),c,3.)
			for s in [-10,10]:h.draw_line(p+Vector2(s,-12),p+Vector2(s,14),c,2.)
			h.gem(p,5,h.GOLD)
		2:
			h.draw_line(p+Vector2(-13,16),p+Vector2(10,-9),c,5.,true)
			h.draw_line(p+Vector2(-3,-19),p+Vector2(19,2),c,11.,true)
			h.gem(p+Vector2(-11,-7),5,h.GOLD)
		3:
			h.draw_arc(p,16,-.79,PI+.79,26,c,7.,true)
			for s in [-1,1]:
				h.draw_rect(Rect2(p+Vector2(s*13-6,-16),Vector2(12,7)),c)
				for a in [.1,.7]:h.draw_circle(p+Vector2(s*16*cos(a),16*sin(a)),1.9,INSET)

func _room(h,e,p:Vector2,i:int):
	var box:=Rect2(p,Vector2(376,115))
	var tint:Color=e.TINT[i]
	var active:bool=e.tab==i
	h.zones["estate17:tab%d"%i]=box
	_box(h,box,tint if active else Color("50636b"))
	if active:
		h.draw_rect(box.grow(-7),Color(tint,.1))
		h.gem(p+Vector2(374,57),8,tint)
	_icon(h,p+Vector2(53,56),i,tint)
	_fit(h,e.TITLES[i],p.x+102,p.y+31,234,tint,h.BODY,25,0.)
	_fit(h,NOTES[i],p.x+102,p.y+63,246,h.IVORY,h.BODY,18,0.)
	for j in 3:
		h.draw_rect(Rect2(p+Vector2(103+j*79,88),Vector2(72,5)),tint if e.rank(i)>j else Color("445157"))

func _items(h,e,p:Vector2,labels:Array,y:int):
	var w:int=764/labels.size()
	for i in labels.size():
		var code:int=i+1 if e.tab==3 else i
		var b:=Rect2(p+Vector2(25+i*w,y),Vector2(w-12,65))
		var c:Color=e.TINT[e.tab]
		h.zones["estate17:item%d"%code]=b
		h.draw_colored_polygon(h.bevel(b,6),c.darkened(.71) if code==e.selected else Color("142229"))
		h.rim(b,6,c if code==e.selected else Color("445158"),c.darkened(.67))
		_fit(h,labels[i],b.get_center().x,b.get_center().y,b.size.x-26,c if code==e.selected else PALE,h.BODY,23)

func _house(h,e,p:Vector2):
	var life=e.g.life
	var id:int=e.selected
	_items(h,e,p,life.IMPROVEMENTS,94)
	_paragraph(h,HELP[id],p+Vector2(39,184),725,90)
	var made:bool=life.built[id]==1
	_caption(h,p,281,"Построено" if made else life.cost(life.BUILD[id]),h.GOLD)
	_button(h,p,213,347,352,"enter","Войти в дом")
	_button(h,p,591,347,352,"use" if made else "build",USE[id] if made else "Построить",true)
	_bar(h,p+Vector2(36,401),732)
	if e.can_claim():
		_caption(h,p,431,"Гильдия мастеров отмечает твой труд",JADE,20)
		_button(h,p,402,478,431,"claim","Жемчуг × %d"%(e.awarded+1),true)
	elif e.awarded==3:
		_caption(h,p,457,"Все здания обустроены. Дары гильдии получены.",JADE)
	else:
		_caption(h,p,443,"Доведи все четыре постройки до ступени %d."%(e.awarded+1),PALE)
		_caption(h,p,480,"Подарок гильдии   ·   Жемчуг × %d"%(e.awarded+1),JADE)

func _store(h,e,p:Vector2):
	var g=e.g
	var c:Color=e.TINT[1]
	for i in 7:
		var box:=Rect2(p+Vector2(25+(i%4)*191,96+floori(i/4.)*89),Vector2(181,80))
		h.zones["estate17:item%d"%i]=box
		_box(h,box,c if e.selected==i else Color("47575d"))
		if e.selected==i:h.draw_rect(box.grow(-6),Color(c,.14))
		_fit(h,g.gear.label(i),box.get_center().x,box.position.y+25,160,h.IVORY,h.BODY,20)
		_fit(h,"%d  /  %d"%[g.gear.stock(i),g.life.chest[i]],box.get_center().x,box.position.y+55,158,c,h.BODY,21)
	_button(h,p,687,225,175,"batch","До %d ед."%e.STORAGE[e.batch])
	_caption(h,p,295,"Рюкзак / Склад     ·     На складе занято %d из %d мест"%[e.stored(),g.life.capacity()],PALE)
	_button(h,p,213,355,352,"put","Положить")
	_button(h,p,591,355,352,"take","Забрать")

func _work(h,e,p:Vector2):
	var l=e.g.life
	var i:int=e.selected
	_items(h,e,p,l.Lore.GOODS,94)
	_caption(h,p,197,"%s   ·   Навык %d   ·   Готовых изделий %d"%[l.Lore.PROFESSIONS[i],l.mastery[i],l.goods[i]],PALE)
	_caption(h,p,241,e.recipe_line(),h.GOLD,23)
	_caption(h,p,284,"Скидка на ковку в этом городе   ·   %d%%"%[e.rank(2)*5],JADE,20)
	_button(h,p,149,354,239,"source","Со склада" if e.source else "Из рюкзака")
	if e.rank(2)>1:_button(h,p,382,354,191,"batch","Заказ × %d"%e.BATCH[e.batch])
	else:_fit(h,"Заказ × 1",p.x+382,p.y+354,190,PALE,h.BODY,22)
	_button(h,p,632,354,274,"craft","Создать × %d"%e.product(),true)

func _stable(h,e,p:Vector2):
	var s=e.g.stable
	var id:int=e.selected
	var grade:int=e.lessons[id]
	_items(h,e,p,[s.NAMES[1],s.NAMES[2]],94)
	var owned:bool=s.levels[id]>=0
	var active:bool=s.saddle==id
	_caption(h,p,197,("В седле" if active else "В стойле" if owned else "У конюха")+"    ·    Выездка %d / 3"%grade,h.GOLD)
	_caption(h,p,240,"С каждой ступенью скакун быстрее разгоняется и увереннее поворачивает.",PALE,20)
	var text:="Выездка завершена"
	if grade<3:
		text="Проехано %d м из %d м   ·   Шкуры %d/%d"%[floori(e.ridden[id]),e.RIDES[grade],e.g.gear.stock(2),grade+1]
		if grade>=e.rank(3):text+="   ·   Расширь конюшню"
	_caption(h,p,282,text,JADE)
	if not active:_button(h,p,213,354,352,"ride","Оседлать" if owned else "Купить за %d"%s.COST[id],true)
	else:_fit(h,"Выбран для пути",p.x+213,p.y+354,346,JADE,h.BODY,22)
	if owned and grade<e.rank(3):_button(h,p,591,354,352,"train","Обучить",true)
	else:_fit(h,"Нужен скакун" if not owned else "Открой стойло %d"%(grade+1) if grade<3 else "Мастер пути",p.x+591,p.y+354,341,PALE,h.BODY,22)

func _extension(h,e,p:Vector2):
	var i:int=e.tab
	var n:int=e.rank(i)
	_bar(h,p+Vector2(36,408),732)
	if n>=3:
		_caption(h,p,463,"Высшая ступень   ·   "+["","180 дополнительных мест","Партии по 5 заготовок","Доступны все три урока"][i],JADE)
	else:
		_fit(h,["","+60 мест","Заказ × %d"%e.BATCH[n],"Выездка %d"%(n+1)][i],p.x+272,p.y+444,470,h.IVORY,h.BODY,22)
		_fit(h,e.price_line(i),p.x+272,p.y+482,482,h.GOLD,h.BODY,20)
		_button(h,p,655,463,236,"build","Построить" if n==0 else "Улучшить",true)

func paint(h,e):
	var g=e.g
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("142c32fc"),Color("090f18fd"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Владение",o+Vector2(8,33),49,h.IVORY,h.TITLE,0.)
	_fit(h,g.wild.hub_name(e.region()),o.x+466,o.y+36,396,JADE,h.BODY,24)
	_fit(h,"Серебро %d   ·   Древесина %d   ·   Руда %d"%[g.town.data.silver,g.gear.stock(1),g.gear.stock(0)],o.x+1204,o.y+36,517,h.GOLD,h.BODY,21,1.)
	for i in 4:_room(h,e,o+Vector2(5,91+i*132),i)
	var p:=o+Vector2(406,84)
	var tint:Color=e.TINT[e.tab]
	_box(h,Rect2(p,Vector2(804,525)),tint)
	_fit(h,e.TITLES[e.tab]+"     ·     %d / 3"%e.rank(e.tab),p.x+402,p.y+44,714,tint,h.TITLE,38)
	_bar(h,p+Vector2(35,77),734)
	if g.life.home<0 or not e.here():
		var tips:=["Поставь очаг и отдыхай бесплатно. Посади растения в теплице. Урожай дождётся тебя, даже если поход затянется.","Материалы не пропадают при переезде. Каждый навес добавляет 60 мест. Жемчуг тоже можно хранить дома.","Выплавляй слитки, тки парусину и вырезай руны. Для заказа можно взять сырьё со склада, не перекладывая его в рюкзак.","Оседлай коня или лунного оленя. Счёт пройденных метров у каждого свой. Выездка открывается на 120, 380 и 900 м."]
		_paragraph(h,tips[e.tab],p+Vector2(46,112),716,171)
		if not e.here():
			_paragraph(h,"Вернись к воротам своего города без погони." if g.life.home>=0 else "У ворот мирного города можно купить дом за 35 серебра.",p+Vector2(46,303),716,94)
			_button(h,p,402,455,413,"pin","Закрепить цель",true)
		else:
			_paragraph(h,"Купчая на один дом. При переезде за 20 серебра все постройки и запасы останутся с тобой. Замок сохранит прежний адрес.",p+Vector2(46,273),716,134)
			_button(h,p,402,455,472,"buy","Купить дом за 35 серебра",true)
	elif e.tab==0:_house(h,e,p)
	else:
		if e.tab==1:_store(h,e,p)
		elif e.rank(e.tab)==0:
			var intro:="Поставь верстак гномов для слитков, парусины и рун. Улучшения откроют партии по три и пять заготовок. Каждая ступень снижает плату за ковку в родном городе на 5%." if e.tab==2 else "Поставь стойла для гнедого коня и лунного оленя. Конюх обучает их после 120, 380 и 900 метров в седле. Пройденный путь учитывается и до постройки."
			_paragraph(h,intro,p+Vector2(46,138),716,218)
			_caption(h,p,357,"Стройматериалы берутся из рюкзака.",JADE)
		elif e.tab==2:_work(h,e,p)
		else:_stable(h,e,p)
		_extension(h,e,p)
	var tip:String=e.msg
	if tip=="":
		tip="Доступ из замка открыт. Найди нужную постройку во дворе." if e.linked() else "Если дом и замок в одном городе, постройки появятся во дворе."
	_fit(h,tip,o.x+6,o.y+646,796,RED if e.warning else JADE,h.BODY,20,0.)
	if g.life.home>=0 and e.here() and e.awarded<3:_button(h,o,918,646,189,"pin","Закрепить")
	h.button("heirs","Назад",o+Vector2(1121,646),178,false,62.)
