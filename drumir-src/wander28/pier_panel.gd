extends RefCounted

const PREFIX="wander28_pier_"
const SEA=Color("19384b")
const LINE=Color("477185")

func _button(h,c:Vector2,op:String,label:String,x:float,y:float,width:float,lit:=false):
	h.button(PREFIX+op,label,c+Vector2(x,y),width,lit,65)

func _gauge(h,p:Vector2,value:int):
	for i in 5:
		var rect:=Rect2(p+Vector2(i*32-78,0.),Vector2(26,25))
		h.draw_rect(rect,h.BLUE if i<value else SEA)
		if i==3:h.draw_rect(rect.grow(3.),h.GOLD,false,2.)

func _ferry(v,h,c:Vector2):
	for i in v.ROCKS.size():
		for lane in 3:
			var p:=c+Vector2((lane-1)*117,66-i*18)
			h.draw_rect(Rect2(p-Vector2(57,8),Vector2(114,16)),SEA if i>=v.step else LINE)
			if lane==v.ROCKS[i]:
				h.draw_colored_polygon(PackedVector2Array([p+Vector2(-17,6),p+Vector2(-3,-7),p+Vector2(8,-4),p+Vector2(18,6)]),Color("cf8966"))
	var bow:=c+Vector2((v.lane-1)*117,83-v.step*18)
	h.draw_colored_polygon(PackedVector2Array([bow+Vector2(-12,5),bow+Vector2(0,-9),bow+Vector2(12,5)]),h.GOLD)
	for i in 3:
		if absi(v.lane+i-2)>1:continue
		_button(h,c,["west","ahead","east"][i],["Влево","Прямо","Вправо"][i],(i-1)*154,133,144,i==1)

func _work(v,h,c:Vector2)->Array:
	_button(h,c,"undo","Начать заново",0,202,350)
	match v.work:
		1:
			_gauge(h,c+Vector2(-113,16),v.left)
			_gauge(h,c+Vector2(113,16),v.right)
			_button(h,c,"port","Левый", -115,115,212)
			_button(h,c,"starboard","Правый",115,115,212)
			return ["Парус ловит ветер и поднимает сходню. Подтяни оба конца до золотых меток.",
				"Тяни за один конец. Он прибавит два деления, второй потеряет одно."]
		2:
			for i in 3:
				var p:=c+Vector2((i-1)*151,28)
				h.draw_circle(p,23,h.BRASS if v.pins&(1<<i) else SEA)
				h.draw_arc(p,25,0.,TAU,32,h.GOLD if i!=1 else LINE,3.,true)
				if v.pins&(1<<i):h.draw_line(p-Vector2(12,0),p+Vector2(12,0),h.IVORY,3.)
				_button(h,c,"pin"+str(i),["Левый","Средний","Правый"][i],(i-1)*151,115,139)
			return ["Закрепи доски по краям. Средний штырь оставь поднятым для петли.",
				"Удар меняет положение штыря и его соседей. Медь видна, когда штырь забит."]
		_:
			_ferry(v,h,c)
			return ["Проведи сходню на тросе между камнями. Золотой нос смотрит к берегу.",
				"Каждое движение ведёт на ряд вверх. Налетишь на камень — снесёт назад."]

func _dock(v,a,h,c:Vector2)->Array:
	if v.repair:
		var order=a.village.fourth
		if order.state==order.PACKED:
			_button(h,c,"deliver","Оставить свёрток у сходни",0,77,452,true)
			return ["На крайней доске вырезаны три зарубки. Рядом свежая, четвёртая.","Свёрток из Медного Лога ждёт своего места."]
		if order.state==order.SENT:
			return ["На доске лежит сухая рубашка. На её вороте вышита синяя ласточка." if a.village.ending==1 else "На доске лежат четыре штыря. Кто-то обвёл их мелом, каждый отдельно.",
				"Детской рукой приписано «Для того, кто ещё на берегу»."]
		var effect:String=["","Ветер наполнил парус. Под синим крылом и в дождь можно разгружать лодки.",
			"Медные стяжки держат доски. У воды уже разложили сети.",
			"Трос упруго тянет сходню к берегу. Мальчишки пробегут по ней первыми."][v.repair]
		if v.answer==1:effect="Рядом с тремя белыми рубашками четвёртая, совсем маленькая. На рукаве имя."
		return [effect,v.hint(a)]
	if v.work:return _work(v,h,c)
	if a.village.ending==1:_button(h,c,"cloth","Поднять сходню парусом",0,27,462,true)
	if a.village.ending==2:_button(h,c,"iron","Скрепить доски штырями",0,27,462,true)
	_button(h,c,"rope","Подтянуть сходню тросом",0,117,462,not a.village.ending)
	return ["Три рубашки сушатся высоко над водой. Удар волны оторвал сходню.",
		["На свае остался трос. Его хватит, чтобы вытащить сходню без помощи мастерской.",
		"Из Медного Лога привезли парус. У самых свай есть ещё старый трос.",
		"По знаку медной рыбы сюда прислали штыри. Можно обойтись и тросом."][a.village.ending]]

func _talk(v,a,h,c:Vector2)->Array:
	if v.answer:
		if v.dawn(a) and not v.paid:_button(h,c,"gift","Взять узелок от Нины",0,70,448,true)
	elif v.found and v.repair:
		_button(h,c,"flag","Подними четвёртую рубашку",0,29,464,true)
		_button(h,c,"pair","Поменяйтесь ласточками",0,113,464)
	elif not v.story:
		_button(h,c,"count","Трое? Как рубашек?",0,29,454,true)
		_button(h,c,"bird","Кому вырезал ласточку?",0,113,454)
	elif not v.beat:_button(h,c,"next","Кто за тобой вернулся?",0,70,454,true)
	return v.line(a)

func draw(v,a,h,c:Vector2):
	var atlas=a.w.atlas
	var title:String=v.LABELS[a.scene-v.DOCK]
	var lines:Array
	match a.scene:
		v.DOCK:
			if v.work or v.repair:title=v.ROUTES[maxi(v.work,v.repair)]
			lines=_dock(v,a,h,c)
		v.BOY:
			lines=_talk(v,a,h,c)
		v.NEST:
			if v.found:
				title="Письмо Нины"
				if v.answer:
					lines=["Дверца всё ещё открыта. Письмо у Лёньки, а здесь остались четыре зарубки.",v.hint(a)]
				else:lines=["«Лёнька, я нас четверых считала. Всю дорогу держала место для тебя. Нинка».",
					"Внутри вторая ласточка. "+("Лёнька в рыжей шапке рядом, на востоке." if v.repair else "Сначала вытяни сходню у трёх рубашек.")]
			else:
				lines=["На столбе под гнездом вырезано перо. Из щели торчит синий лоскут.",
					"Внизу четыре зарубки. Последняя ещё светлая."]
				_button(h,c,"feather","Потянуть за перо",0,71,440,true)
	h.words("СЕТНЫЕ ДВОРЫ     /     "+a.g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	atlas._fit(h,title,c+Vector2(0,-221),492.,43,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),222.)
	atlas._two_lines(h,lines[0],c+Vector2(0,-132),488.,21,h.IVORY)
	atlas._two_lines(h,lines[1],c+Vector2(0,-65),488.,19,h.BLUE)
	if a.note!="":atlas._fit(h,a.note,c+Vector2(0,182),477.,19,h.GOLD)
	h.button("wander28_back","В путь",c+Vector2(0,273),450,false,64)
