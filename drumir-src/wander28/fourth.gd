extends RefCounted
# A voluntary return to the house after the family scene. Leave a reserve
# on the bench or carry it on foot to the pier. No stock, daily trade,
# gangway choice or quest reward is consumed by the return.
const HOME=1
const PACKED=2
const SENT=3
const SEAM=[0,1,1,0]
const TARGET=[2,1,2]
var active:=false
var pending:=0
var state:=0
var progress:=0
var fill:=[0,0,0]

func reset():
	pending=0
	active=false
	state=0
	progress=0
	fill=[0,0,0]

func read_save(cfg:ConfigFile,v,pier):
	reset()
	if not v.paid:return
	state=v._int(cfg,"fourth28",3)
	if state==SENT and not pier.repair:state=PACKED
	if v.ending==1:
		progress=4 if state else v._int(cfg,"hem28",4)
	else:
		for j in 3:fill[j]=TARGET[j] if state else v._int(cfg,"pour28_"+str(j),2)

func write(cfg:ConfigFile):
	cfg.set_value("explore","fourth28",state)
	cfg.set_value("explore","hem28",progress)
	for j in 3:cfg.set_value("explore","pour28_"+str(j),fill[j])

func invitation(mark:int)->String:
	return "Загляни домой, в Медный Лог. На столе синий лоскут." if mark==1 else "В Медном Логу у печи осталась вторая форма."

func available(a)->bool:
	var v=a.village
	return v.paid and v.reunited(a) and a.scene==(v.Site.BENCH if v.ending==1 else v.Site.KILN)

func ready(mark:int)->bool:
	return progress==4 if mark==1 else fill==TARGET

func at_home()->bool:
	return state==HOME or (not state and (progress==4 or fill==TARGET))

func enter(a):
	pending=0
	active=true
	a.note="Середина перелита. Слей металл." if fill[1]>1 else ""
	_frame(a)
	_read(a)

func _frame(a):
	var v=a.village
	var shirt:bool=v.ending==1
	if at_home():
		var p:Vector3=v.House.Trade.SHIRT_AT if shirt else v.House.Trade.PINS_AT
		v._camera(a,p,p+(Vector3(.67,.74,.55) if shirt else Vector3(-.69,.81,.71)))
	elif shirt:v._camera(a,Vector3(-2.73,1.26,-.74),Vector3(-.61,2.36,.40))
	else:v._camera(a,Vector3(2.57,1.41,-1.60),Vector3(.47,2.56,-.26))

func _read(a):
	a.g.trail.speech.say(a.g.trail,lines(a)[1],"Стеша")

func lines(a)->Array:
	var shirt:bool=a.village.ending==1
	if state==HOME:return ["Запас на берегу","Сюда порой заходят насквозь мокрые. Наконец есть во что переодеться." if shirt else "В прошлый раз за штырями пришлось идти в метель. Теперь они под рукой.",
		"Стеша оставила рубашку на столе." if shirt else "Связка ждёт того, кто придёт за штырями."]
	if state==PACKED:return ["Под синей нитью","Оставь свёрток на крайней доске. Там садятся те, кто ждёт второй лодки.",
		"На запад, в Сетные Дворы. Сначала почини сходню." if not a.pier.repair else "Отнеси свёрток к старой пристани в Сетных Дворах."]
	if state==SENT:return ["Пустое место","Вчера на доске мелом написали «трое». Сегодня кто-то исправил на «четверо».",
		"Свёрток остался на пристани в Сетных Дворах."]
	if pending:
		return ["У порога", "Я зажгу свечу у окна. В темноте наш дом с воды не разглядеть." if pending==HOME else "До пристани далеко. Давай я завяжу потуже, а то ещё выронишь по дороге.",
			"После подтверждения изменить решение нельзя."]
	if ready(a.village.ending):
		return ["Четвёртое место","Я не стану вышивать имя. Пусть будет для того, кто придёт последним." if shirt else "Три штыря держат доску. А если один выпадет, кто полезет за ним в воду?",
			"Оставь запас дома или сам отнеси к сходне. Решение останется в силе."]
	if shirt:return ["Шов ласточки","Мама говорила, у ласточки два крыла. Я сперва всё время шила одно.",
		"Веди иглу по меткам слева направо. Стежок можно распустить."]
	return ["Медные каналы","Отец лил по краям, а я придерживала середину. Вдвоём ровнее.",
		"Заполни лунки до рисок. Полная лунка больше не принимает металл."]

func command(a,cmd:String):
	if state or not cmd.begins_with("wander28_craft_"):return
	var op:=cmd.trim_prefix("wander28_craft_")
	var mark:int=a.village.ending
	a.note=""
	if ready(mark):
		if not pending:
			if op not in ["home","carry"]:return
			pending=HOME if op=="home" else PACKED
			_read(a)
			return
		if op=="change":
			pending=0
			_read(a)
			return
		if op!="confirm":return
		state=pending
		pending=0
	elif mark==1:
		# The embroidered trail is a stitched route, not a timed prompt.
		if op=="undo":progress=maxi(0,progress-1)
		elif op in ["left","right"]:
			if SEAM[progress]!=int(op=="right"):
				a.note="Нить тянет край. Попробуй другую сторону."
				return
			progress+=1
		else:return
	else:
		if op=="empty":fill=[0,0,0]
		elif op in ["west","east","outer"]:
			for j in [[0,1],[1,2],[0,2]][["west","east","outer"].find(op)]:
				fill[j]=mini(2,fill[j]+1)
			if fill[1]>1:a.note="Середина перелита. Слей металл."
		else:return
	a.g.save_game()
	if ready(mark):
		a.village.update(a.w,0.)
		_frame(a)
		_read(a)
		a.g.sound.play("chime")

func draw(a,h,c:Vector2)->Array:
	var mark:int=a.village.ending
	if pending:
		h.button("wander28_craft_change","Выбрать иначе",c+Vector2(0,38),402,false,65)
		h.button("wander28_craft_confirm","Оставить дома" if pending==HOME else "Взять с собой",c+Vector2(0,161),461,true,65)
	elif not state and ready(mark):
		h.button("wander28_craft_home","Оставить в мастерской",c+Vector2(0,9),461,true,65)
		h.button("wander28_craft_carry","Отнести на пристань",c+Vector2(0,90),461,false,65)
	elif not state and mark==1:
		var prev:=c+Vector2(-190,17)
		for k in SEAM.size():
			var pos:=c+Vector2(-138+92*k,-4 if SEAM[k]==0 else 38)
			var tint:Color=h.BLUE if k<progress else h.GOLD if k==progress else h.BRASS
			h.draw_line(prev,pos,tint,4.,true)
			h.gem(pos,10,tint)
			h.words("Л" if SEAM[k]==0 else "П",pos+Vector2(25,0),21,tint)
			prev=pos
		for j in 3:h.button("wander28_craft_"+["left","undo","right"][j],["Лево","Снять","Право"][j],c+Vector2((j-1)*154,109),145,j!=1,65)
	elif not state:
		for j in 3:
			var p:=c+Vector2((j-1)*153,4)
			for k in 2:
				h.draw_rect(Rect2(p+Vector2(-46,-16*k),Vector2(92,13)),h.GOLD if k<fill[j] else h.BRASS)
			h.draw_rect(Rect2(p+Vector2(-52,12-16*TARGET[j]),Vector2(104,3)),h.IVORY)
			h.button("wander28_craft_"+["west","outer","east"][j],["1 + 2","1 + 3","2 + 3"][j],p+Vector2(0,57),144,true,63)
		h.button("wander28_craft_empty","Слить металл",c+Vector2(0,133),368,false,60)
	if state:
		h.button("wander28_memory","Перечитать записку",c+Vector2(0,60),435,false,65)
	return lines(a)
