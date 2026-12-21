extends RefCounted

# A seal is attached to a move, not a slot. Changing a path permutes the
# four signature moves. The same book serves both kits and all four paths.
const FORCE:=0
const BIND:=1
const ALTER:=2
const COLORS=[Color("ffad81"),Color("91dcff"),Color("a5edba")]
const NAMES=["Урон","Контроль","Новая форма"]
const SUPPORT=[0,3,6,9,10,12,14,17,19,23]
# Index by stable MOVES id. Text in the right-hand page is deliberately
# concrete so that investing a seal never requires a speculative cast.
const FORMS=[
	["Зеркальный щит","Следующий удар за 2 с сильнее на 50%."],
	["Землетрясение","Разбросай обычных врагов от центра удара."],
	["Четвёртая искра","Молния переходит на четвёртую цель."],
	["Под покровом","Пока ставишь печать, ты неуязвим 0,8 с."],
	["Кровь в ману","Вместе со здоровьем верни 9 маны."],
	["Отход","Под прикрытием картечи сразу готов перекат."],
	["Полевой лекарь","Верни все 24% здоровья сразу, без ожидания."],
	["Суд охотника","Казнь удвоит урон уже ниже 55% здоровья."],
	["Ледяной панцирь","На 1,5 с получай на 45% меньше урона."],
	["Избыток","Каждые 2 маны сверх запаса вернут 1 здоровье."],
	["Короткий фитиль","За ложный выпад откат пороха сокращается на 5 с."],
	["Быстрый яд","Все пять порций яда сработают за 2,25 с."],
	["Обновление","Верни 12% здоровья за первые 3 с."],
	["Пролом","Стяни двух и более врагов и получи контрудар на 2 с."],
	["Сбор войска","Восстанови ещё 4 маны за врага в 5 м, до 16."],
	["Двойная звезда","Луч заденет второго врага в 2,5 м на 24 урона."],
	["Горючая смесь","Оставь горящее масло под ближайшей целью на 4 с."],
	["Призыв","Тень сама повторит недавние удары, если есть место."],
	["Рикошет","За выпад по оглушённой цели сразу верни перекат."],
	["Дымная настойка","Под завесой верни 8% здоровья за 2 с."],
	["Сбор росы","Каждое попадание вернёт ещё 2 маны, до 10."],
	["Удар щитом","От удара страдает и сосед в 2 м, получая 18 урона."],
	["Широкая дуга","Ширина взмаха 3 м, до четырёх целей в ряд."],
	["Крепость","При здоровье от 50% верни 10% вместо нуля."],
	["Ледяной след","Создай скользкий лёд у цели даже на сухой земле."],
	["Залп","Три сферы разом разлетятся по ближайшим целям."],
	["Сжатие","Взрыв стянет обычных врагов к центру."],
	["Ловчий трос","Крюк не тратит ману при захвате главаря."],
	["Растяжка","Срабатывает уже в 2,3 м. Радиус взрыва вырастет до 3 м."],
	["Последнее слово","При гибели цели верни 12 маны и подготовь перекат."]
]
var g
var seals:={}
var focus:=-1

func setup(world):
	g=world

func fresh():
	seals.clear()
	focus=-1

func ids()->Array:
	var job:int=g.build.job
	var result:=[]
	if g.paths.selected>=0:
		for index in 10:result.append(g.paths.id_for(index))
	else:
		for branch in 4:result.append(g.paths.branch_id(branch))
		for base in [12,21]:
			for n in 3:result.append(base+3*job+n)
	return result

func capacity()->int:
	return clampi(g.trials17.won(),0,5)

func mode(id:int)->int:
	return seals.get(id,-1)

func execution(foe:Dictionary)->bool:
	return foe.hp<foe.maximum*(.55 if mode(7)==ALTER else .4)

func read_save(cfg:ConfigFile):
	fresh()
	var job=cfg.get_value("evolve17","job",-1)
	var stored=cfg.get_value("evolve17","seals",{})
	if not job is int or job!=g.build.job or not stored is Dictionary:return
	for id in ids():
		if seals.size()>=capacity():break
		var kind=stored.get(id,-1)
		if kind is int and kind>=FORCE and kind<=ALTER:seals[id]=kind

func write(cfg:ConfigFile):
	cfg.set_value("evolve17","job",g.build.job)
	cfg.set_value("evolve17","seals",seals.duplicate())

func summary()->String:
	if capacity()==0:return "Первая печать за испытание 20 ур."
	return "Печатей на умениях  ·  %d из %d"%[seals.size(),capacity()]

func objective()->Dictionary:
	var won:=capacity()
	var goal:="Выбери умение и поставь печать"
	if seals.size()>=won:goal="Пройди испытание %d ур."%((won+1)*20) if won<5 else "Все пять печатей в книге"
	return {"title":"Книга умений","goal":goal,"detail":"Каждая победа даёт одну печать. Вне боя её можно бесплатно перенести на другое умение. Выбор общий для обоих комплектов.","point":null,"done":seals.size()==5}

func current()->int:
	var available:=ids()
	if focus in available:return focus
	return g.paths.skill_id(0) if g.paths.equipped(0) else available[0]

func editable(id:int)->bool:
	return g.paths.selected>=0 and g.paths.swap_lock<=0. and (seals.has(id) or seals.size()<capacity())

func act(action:String):
	if g.page!="evolve17":return
	if action=="evolve17:skills":
		g.path_return="evolve17"
		g.panel("talents")
		return
	if action.begins_with("evolve17:pick:"):
		var raw:=action.trim_prefix("evolve17:pick:")
		if raw.is_valid_int() and raw.to_int() in ids():focus=raw.to_int()
		g.hud.queue_redraw()
		return
	var id:=current()
	if not editable(id):return
	if action=="evolve17:remove" and seals.has(id):
		seals.erase(id)
	elif action in ["evolve17:ink:0","evolve17:ink:1","evolve17:ink:2"]:
		var ink:=action.right(1).to_int()
		if mode(id)==ink:return
		seals[id]=ink
	else:return
	g.sound.play("rune")
	g.save_game()
	g.hud.queue_redraw()

func _description(id:int,n:int)->String:
	if n==ALTER:return FORMS[id][1]
	if n==FORCE:
		if id==3:return "Печать также ударит отмеченную цель на 16 урона."
		if id in SUPPORT:return "Ударь ближайшего врага в 4 м на 16 урона."
		return "Урон самого умения выше на 18%."
	if id==3 or id==11:return "Оглуши цель на 0,7 с. Не действует на главарей."
	if id in SUPPORT:return "Оглуши обычных врагов в 3 м на 0,9 с."
	if id==25:return "Каждая сфера оглушает обычного врага на 0,35 с."
	if id in [1,8,21,24,27,28]:return "Оглушение или заморозка обычной цели дольше на 0,7 с."
	return "Оглуши обычные цели при попадании на 0,7 с."

func _label(h,s:String,pos:Vector2,size:int,tint:Color,w:float,font,align:=0.):
	g.paths.sheet._text(h,s,pos,size,tint,font,w,align)

func _book(h,base:Vector2,id:int):
	var p=g.paths
	var list:=ids()
	for i in list.size():
		var key:int=list[i]
		var at:=base+Vector2((i%2)*264,(i>>1)*93)
		var box:=Rect2(at,Vector2(252,82))
		var seal:=mode(key)
		var ink:Color=COLORS[seal] if seal>=0 else h.GOLD
		p.sheet._panel(h,box,ink,key==id)
		h.zones["evolve17:pick:"+str(key)]=box
		p.medallion(h,at+Vector2(37,41),21,key,p.TINT[key] if key<12 else p.Arts.COLORS.get(key,h.GOLD))
		_label(h,p.Arts.MOVES[key][0],at+Vector2(73,25),20,h.IVORY,168,h.BODY)
		var kits:=[]
		if p.selected>=0:
			for k in 2:
				for slot in 4:
					if p.ready_move(k,slot) and p.id_for(p.moves_for(k)[slot])==key:kits.append(["I","II"][k])
		var label:String=NAMES[seal] if seal>=0 else "Без печати"
		if not kits.is_empty():label+="  ·  "+" / ".join(kits)
		_label(h,label,at+Vector2(73,55),17,ink if seal>=0 else Color("c2bba9"),169,h.BODY)

func draw(h):
	var p=g.paths
	var id:=current()
	var data:Array=p.Arts.MOVES[id]
	var c:Vector2=(h.size*.5).round()
	var rect:=Rect2(Vector2.ZERO,h.size)
	h.draw_texture_rect(p.MAP,rect,false)
	h.draw_rect(rect,Color("07111adb"))
	h.draw_texture_rect(h.vignette,rect,false)
	h.words("Эволюция умений",c+Vector2(-600,-304),43,h.IVORY,h.TITLE,0.)
	_label(h,p.title(),c+Vector2(-74,-302),23,h.GOLD,270,h.BODY,1.)
	h.words("Свободно печатей",c+Vector2(16,-302),22,h.IVORY,h.BODY,0.)
	for n in 5:
		var pos:=c+Vector2(278+52*n,-302)
		h.gem(pos,16,h.GOLD if n<capacity() else Color("6c6354"))
		h.gem(pos,12,h.INK)
		if n<capacity():h.gem(pos,8,Color("a5edba") if n>=seals.size() else Color("a47851"))
	h.words("%d / %d"%[capacity()-seals.size(),capacity()],c+Vector2(600,-302),22,h.GOLD,h.BODY,1.)
	_book(h,c+Vector2(-600,-241),id)
	var base:=c+Vector2(-59,-241)
	p.sheet._panel(h,Rect2(base,Vector2(659,107)),h.GOLD)
	p.medallion(h,base+Vector2(59,54),33,id,h.GOLD)
	_label(h,data[0],base+Vector2(119,33),34,h.IVORY,405,h.TITLE)
	_label(h,data[5],base+Vector2(119,75),18,h.GOLD,515,h.BODY)
	h.words("Основа",base+Vector2(628,33),17,Color("c2bba9"),h.BODY,1.)
	var enabled:=editable(id)
	for n in 3:
		var at:=base+Vector2(0,122+115*n)
		var box:=Rect2(at,Vector2(659,102))
		var color:Color=COLORS[n]
		var chosen:=n==mode(id)
		p.sheet._panel(h,box,color,chosen)
		if enabled and not chosen:h.zones["evolve17:ink:"+str(n)]=box
		var icon:=at+Vector2(49,51)
		h.draw_circle(icon,23,Color(color,.13))
		h.draw_arc(icon,23,-PI*.5,TAU-PI*.5,32,color,1.5,true)
		for k in n+1:h.gem(icon+Vector2((k-n*.5)*11,0),7,color)
		var label:String=NAMES[n] if n!=ALTER else "Форма  ·  "+FORMS[id][0]
		_label(h,label,at+Vector2(94,30),29,color,389,h.TITLE)
		var status:="Выбрано" if chosen else ("Выбрать" if enabled else "")
		h.words(status,at+Vector2(631,30),18,color,h.BODY,1.)
		_label(h,_description(id,n),at+Vector2(94,70),19,h.IVORY,543,h.BODY)
	var hint:="I и II обозначают комплекты. Печати действуют в обоих. Сменить их можно бесплатно."
	if p.selected<0:hint="Сначала выбери специализацию в меню «Умения»."
	elif p.swap_lock>0.:hint="Изменения доступны через 4 с без урона. Выйди из меню, чтобы продолжить бой."
	elif capacity()==0:hint="Первую печать даст классовое испытание на 20-м уровне. Каждое следующее добавит ещё одну."
	elif not enabled:hint="Все печати заняты. Выбери отмеченное умение и коснись «Снять печать»."
	_label(h,hint,c+Vector2(0,246),20,h.IVORY,1190,h.BODY,.5)
	h.button("heirs","Назад",c+Vector2(-495,306),210,false,64)
	h.button("evolve17:pin","В журнал",c+Vector2(-241,306),242,false,64)
	if enabled and seals.has(id):h.button("evolve17:remove","Снять печать",c+Vector2(45,306),265,false,64)
	else:h.button("evolve17:skills","Умения",c+Vector2(45,306),265,false,64)
	h.button("trials17","Испытания",c+Vector2(415,306),370,capacity()==0,64)
