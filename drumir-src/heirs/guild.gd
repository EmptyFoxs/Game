extends "res://wild/tales/panel.gd"

# The guild records fieldwork, a demonstrable recipe and an expedition.
# All three can be earned in any order, before or after meeting the guild.
const TRADES=["Кристалловед","Артефактор","Ритуалист"]
const PATHS=[
	["Гранитный страж","Щит Ауле","Хранитель печати"],
	["Чтец граней","Магистр рун","Ловец отголосков"],
	["Лезвие льда","Механик гильдии","Танцующий с Тенью"]]
const GIFTS=["При здоровье до 45% получаешь на 9% меньше урона.","По цели с полным здоровьем нанесёшь на 8% больше урона.","Победа над врагом сокращает восстановление умений на 0,45 с."]
const HINTS=[
	"Проверь огранку на свету в сокровищнице. Кристаллы часто встречаются в Потерянном городе.",
	"Оправе нужен жар кузницы. На Холме Гнолов много руды. Образец проверь в бою с главарём.",
	"Заполни трещины печати эфиром. Ищи эссенцию в Мрачной долине, затем отыщи тайник в подземелье."]
const RARE=["Каждый помол даёт ещё одну порцию звёздной пыли.","Скидка на закалку — 15%. Кузнец округляет цену вверх.","Если зелье или чары действуют от минуты, получишь ещё 20 с."]
const REGION=[3,1,6]
const MATERIAL=[4,0,5]
const TARGET=[3,5,3]
const PROOF=["dust","stone","aether"]
const DEED=["chest","boss","secret"]
const QUEST=["Открой сундук","Победи главаря","Найди тайник"]
const TINT=[Color("8bd9ef"),Color("ffc782"),Color("dfa6fb")]
var g
var counts:=[0,0,0]
var sample:=[false,false,false]
var deed:=[false,false,false]
var learned:=[false,false,false]
var current:=0
var equipped:=-1
var notice:=""
# Coordinates only, no references to streamed scenes. Respawn clocks
# are read from the selected profile, not cached with the deposit.
var deposits:={}

func deposit(region:int,material:int)->Vector2:
	var w=g.wild
	if region<0 or region>=w.count():return w.START
	var center:Vector2=w.center(region)
	var key:=Vector2i(region,material)
	if not deposits.has(key):
		var found:=[]
		if material==g.gear.PEARL:
			for dx in range(-4,5):
				for dy in range(-4,5):
					var chest:Dictionary=w.salvage_site(w.cell(center)+Vector2i(dx,dy))
					if not chest.is_empty():found.append(chest)
		else:
			if w.Deposits._cells.is_empty():w.Deposits._survey(w)
			for cell in w.Deposits._cells.values():
				for node in cell:
					if node.slot==material and w.region(node.pos)==region:found.append(node)
		found.sort_custom(func(a,b):return center.distance_squared_to(a.pos)<center.distance_squared_to(b.pos))
		deposits[key]=found
	for node in deposits[key]:
		if w.available(node):return node.pos
	return center+w.START

func open():notice=""

func setup(world):g=world

func fresh():
	counts.fill(0)
	sample.fill(false)
	deed.fill(false)
	learned.fill(false)
	current=0
	equipped=-1
	notice=""

func write(cfg):
	for key in ["counts","sample","deed","learned","current","equipped"]:
		var value=get(key)
		cfg.set_value("guild17",key,value.duplicate() if value is Array else value)

func read_save(cfg):
	fresh()
	# Previously looted chambers stay cleared. Their marks prove the deed,
	# but never grant a title, a recipe sample, or any silver by themselves.
	if not cfg.has_section("guild17"):
		var marks=cfg.get_value("district","marks",{})
		if marks is Dictionary:
			for key in marks:
				if not key is String or not marks[key] is bool or not marks[key]:continue
				var pieces:PackedStringArray=key.trim_prefix("v").split("/")
				if pieces.size()!=3 or not pieces[0].is_valid_int() or not pieces[1].is_valid_int():continue
				if int(pieces[0]) not in range(g.wild.count()) or int(pieces[1]) not in range(6):continue
				match pieces[2]:
					"chest","chest2","relic":deed[0]=true
					"boss":deed[1]=true
					"secret":deed[2]=true
		return
	for key in ["counts","sample","deed","learned"]:
		var a=cfg.get_value("guild17",key,[])
		if a is Array and a.size()==3:
			for i in 3:
				if key=="counts":
					if a[i] is int:counts[i]=clampi(a[i],0,TARGET[i])
				elif a[i] is bool:get(key)[i]=a[i]
	for i in 3:learned[i]=learned[i] and complete(i)
	for key in ["current","equipped"]:
		var n=cfg.get_value("guild17",key,-1)
		if n is int and n in range(3) and (key=="current" or learned[n]):set(key,n)

func event(kind:String,_area:int,detail:String):
	for i in 3:
		if learned[i]:continue
		if kind=="gather" and detail==str(MATERIAL[i]):counts[i]=mini(TARGET[i],counts[i]+1)
		if kind=="craft" and detail==PROOF[i]:sample[i]=true
		if kind==DEED[i]:deed[i]=true

func complete(i:int)->bool:return counts[i]>=TARGET[i] and sample[i] and deed[i]

func mask(i:int)->String:return PATHS[g.build.job][i]

func progress(i:int)->int:
	return int(counts[i]==TARGET[i])+int(sample[i])+int(deed[i])

func summary()->String:
	return mask(equipped) if equipped>=0 else "Учения гильдии   ·   %d / 3"%learned.count(true)

func _task(i:int,n:int)->String:
	if n==0:return "Места сбора  ·  %s   %d / %d"%[g.gear.label(MATERIAL[i]),counts[i],TARGET[i]]
	if n==1:return "Создай  ·  "+g.crafting.title(PROOF[i])
	return QUEST[i]

func objective()->Dictionary:
	var i:=current
	var dest=null
	var goal:="Вступи в гильдию"
	var detail:String=HINTS[i]
	if learned[i]:
		goal=mask(i)
		detail=RARE[i]
	elif counts[i]<TARGET[i]:
		goal=_task(i,0)
		dest=deposit(REGION[i],MATERIAL[i])
		detail="Каждый успешный сбор засчитывается один раз независимо от объёма добычи. "+HINTS[i]
	elif not sample[i]:
		goal=_task(i,1)
		detail="Открой ремесло и нажми «К рецепту». Для зачёта изготовь образец отдельным заказом."
	elif not deed[i]:
		goal=QUEST[i]
		dest=g.wild.center(REGION[i])+g.locals.DEPTH
		detail="Подойдёт любое подземелье. На карте отмечен вход возле места добычи материала."
	elif not g.folio.allowed():
		dest=g.wild.center(g.locals.area())+g.locals.DOOR
		detail="Вернись в мирный город и прими звание через журнал."
	return {"title":TRADES[i],"goal":goal,"detail":detail,"point":dest,"done":learned[i]}

# A hidden school modifies one tactic. It never replaces the four
# specializations of the base class and never grants a fifth active slot.
func active()->bool:return equipped>=0 and g.paths.selected>=0 and learned[equipped]
func mitigation()->float:return .09 if active() and equipped==0 and g.hp<=.45*g.max_hp else 0.
func opener(f)->float:return .08 if active() and equipped==1 and f.hp>=f.maximum else 0.
func fallen():
	if active() and equipped==2:
		for i in 4:g.paths.cd[i]=maxf(0.,g.paths.cd[i]-.45)
		for id in g.paths.ready_at:g.paths.ready_at[id]=maxf(g.paths.clock,g.paths.ready_at[id]-.45)

func act(action:String):
	if g.page!="guild17" or not g.has_save or g.hp<=0.:return
	notice=""
	var i:=current
	match action:
		"guild17:0","guild17:1","guild17:2":
			current=action.right(1).to_int()
			if g.tracker.pin==g.tracker.Pin.GUILD17:
				g.wild.stop_walk()
				g.save_game()
		"guild17:recipe":g.crafting.open(PROOF[i])
		"guild17:enroll":
			if not g.folio.allowed():notice="За званием вернись в город."
			elif not learned[i] and complete(i):
				learned[i]=true
				g.town.data.silver+=18
				g.sound.play("rune")
				notice="Открыта школа «%s»   ·   +18 серебра. Нажми «Выбрать школу», чтобы начать обучение."%mask(i)
				g.save_game()
		"guild17:use":
			if not learned[i]:return
			if g.paths.selected<0:notice="Сначала выбери специализацию в «Умениях»."
			elif g.paths.swap_lock>0. or not g.folio.allowed():notice="Смени школу в городе вне боя."
			else:
				equipped=-1 if i==equipped else i
				notice="Школа снята. Ремесленные навыки сохраняются." if equipped<0 else "Активная школа «%s»   ·   %s"%[mask(i),GIFTS[i]]
				g.save_game()

func _status(i:int)->String:
	if notice!="":return notice
	if learned[i]:
		if i==equipped:return "Школа действует. В городе можно сменить её без потери ремесла."
		return "Ремёсла действуют вместе. В городе выбери одну школу в дополнение к своей специализации."
	if complete(i):
		return "Испытания пройдены. В мирном городе прими звание и получи 18 серебра."
	return "Порядок не важен. Засчитываются успешные сборы и образцы, сделанные отдельным заказом."

func render(h):
	var o:Vector2=((h.size-Vector2(1176,648))*.5).round()
	var i:=current
	var tint:Color=TINT[i]
	h.grad(Rect2(Vector2.ZERO,h.size),Color("142831"),Color("080f18"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Редкие ремёсла",o+Vector2(6,33),48,h.IVORY,h.TITLE,0.)
	var tag:String="Школа   ·   "+mask(equipped) if equipped>=0 else "Ремёсла   ·   %d / 3"%learned.count(true)
	_fit(h,tag,o.x+1170,o.y+36,580,tint,h.BODY,23,1.)
	for k in 3:
		var p:=o+Vector2(k*396,84)
		var b:=Rect2(p,Vector2(384,72))
		h.zones["guild17:"+str(k)]=b
		h.draw_colored_polygon(h.bevel(b,9),Color(TINT[k],.18 if k==i else .04))
		h.rim(b,9,TINT[k] if i==k else h.BRASS,Color(TINT[k],.35))
		g.crafting.icon(h,PROOF[k],p+Vector2(42,36),26.)
		_fit(h,TRADES[k],p.x+85,p.y+36,269,TINT[k],h.TITLE,30,0.)
		if learned[k]:
			h.gem(p+Vector2(347,36),14,h.GOLD)
			if equipped!=k:h.gem(p+Vector2(347,36),10,BACK)
		else:h.words("%d/3"%progress(k),p+Vector2(344,36),20,TINT[k])
	var x:=o+Vector2(14,202)
	h.words("Заказ гильдии" if not learned[i] else "Звание получено",x,32,tint,h.TITLE,0.)
	for j in 3:
		var ok:bool=[counts[i]==TARGET[i],sample[i],deed[i]][j]
		var p:=x+Vector2(7,58+53*j)
		h.gem(p,9,tint if ok else h.BRASS)
		if not ok:h.gem(p,6,BACK)
		_fit(h,_task(i,j),p.x+27,p.y,497,tint if ok else h.IVORY,h.BODY,23,0.)
	_paragraph(h,HINTS[i],x+Vector2(0,203),528,116)
	h.draw_line(o+Vector2(571,193),o+Vector2(571,534),h.BRASS,1.)
	x=o+Vector2(607,202)
	h.words("Скрытая школа   ·   "+g.build.JOBS[g.build.job],x,32,tint,h.TITLE,0.)
	_fit(h,mask(i) if learned[i] or complete(i) else "Имя откроется за три дела",x.x,x.y+57,549,h.GOLD,h.TITLE,32,0.)
	_paragraph(h,GIFTS[i],x+Vector2(0,95),551,92)
	_bar(h,x+Vector2(6,200),530)
	_paragraph(h,RARE[i],x+Vector2(0,226),548,93)
	_fit(h,_status(i),o.x+588,o.y+548,1150,tint,h.BODY,20)
	h.button("heirs","Назад",o+Vector2(115,613),228,false,66)
	h.button("guild17:pin","В журнал",o+Vector2(368,613),242,false,66)
	h.button("guild17:recipe","К рецепту",o+Vector2(636,613),258,false,66)
	if learned[i]:h.button("guild17:use","Снять школу" if equipped==i else "Выбрать школу",o+Vector2(981,613),383,true,66)
	elif complete(i):h.button("guild17:enroll","Принять звание",o+Vector2(981,613),383,true,66)
	else:_fit(h,"Школа и 18 серебра",o.x+979,o.y+613,377,h.GOLD,h.BODY,20)
