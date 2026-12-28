extends RefCounted
## Each favour has its own route, choice and tool, separate from the original ledger.
const NAMES=["Пустая клеть","Третий удар","Свободное клеймо","Три полосы","До отбоя"]
const PLACES=["у весла с синей лентой","у будки старой пошлины","у бронзового колокола"]
const START=[1,0,1,0,1]
const DEST=[[2,0],[1,2],[0,2],[2,1],[0,2]]
const TALES=[
	["На дне клети остались чьи-то рукавицы. Если дёрнуть за старый трос, вместе с клетью уйдёт отвес.",
	 "Проверим страховку у бронзового колокола или позовём лодочника за новой верёвкой?",
	 ["Проверить страховку","Договориться о новом тросе"],
	 ["Пустая клеть дошла до уступа. Засов держит. Теперь можно поднимать людей по одному.",
	  "Лодочник поставил на трос красную метку. До неё крепь выдержит даже носилки."],
	 ["Противовес","Размеченный трос"]],
	["[Мел рисует две сосны. Между ними ставит имя Ивы и три черты, одну перечёркивает.]",
	 "[Показывает на доски у будки и дальше, на бронзу. Ждёт, какой сигнал ты выберешь.]",
	 ["Оставить зарубку у будки","Ответить звоном издалека"],
	 ["[Мел находит под скамьёй встречную зарубку. Ива читает его знаки без голоса.]",
	  "[Мел глушит третий удар рукавом. В ответ кто-то дважды стучит со стороны леса.]"],
	 ["Мелок Ивы","Мягкий набатник"]],
	["Сын уже может держать ложку. Просит выбить на обухе своё клеймо. Справа снова оставил место.",
	 "Довести пробу на пристани или отнести обух туда, где остывает бронза?",
	 ["Испытать обух у весла","Сверить оттиск у колокола"],
	 ["Сын отвернул клинок мягкой стороной. Три раза подряд. Палец больше не дрожит.",
	  "На холодной бронзе остались два клейма. Старое глубже, но новое видно дальше."],
	 ["Обух с двумя клеймами","Мерная пластина"]],
	["Третья полоса бинта уходит на узел. Остаток можно держать под рукой для следующего раненого.",
	 "Перевяжем раненых у колокола или оставим перевязочный узел у старой пошлины?",
	 ["Выйти к раненым","Открыть перевязочную у будки"],
	 ["Первый раненый подал бинт второму. Пока у них дрожат руки, можно учить простому узлу.",
	  "Возчики уже знают, где сухие полосы. Один принёс чистое полотно взамен израсходованного."],
	 ["Быстрая перевязь","Запасной свёрток"]],
	["Дозор требует сигналить об отряде. У них мой старый ученик. Если я промолчу, его обвинят.",
	 "Я могу провести его с лодочником или передать дозору условный сигнал. Только сигнал, больше ничего.",
	 ["Вывести ученика к лодочнику","Разрешить условный сигнал"],
	 ["Ученик ушёл на лодке. Теперь он знает, что пауза может спасти караул.",
	  "Я обещал только условный сигнал, но назвал им дорогу. Думал, они отпустят мальчика. Он бежал сам."],
	 ["Тихий обод","Ремень ученика"]]
]
var progress:=[0,0,0,0,0]
var choices:=[-1,-1,-1,-1,-1]
var opened:=false
var selected:=-1

func fresh():
	progress.fill(0)
	choices.fill(-1)
	opened=false
	selected=-1

func write(cfg:ConfigFile):
	for i in progress.size():
		if progress[i]<=0:continue
		cfg.set_value("chronicle","vow30_progress%d"%i,progress[i])
		cfg.set_value("chronicle","vow30_choice%d"%i,choices[i])

func read_save(cfg:ConfigFile,known:Array):
	fresh()
	for i in progress.size():
		if not known[i]:continue
		var step=cfg.get_value("chronicle","vow30_progress%d"%i,0)
		var choice=cfg.get_value("chronicle","vow30_choice%d"%i,-1)
		if step is int and step in [1,2,3] and choice is int and choice in [0,1]:
			progress[i]=step
			choices[i]=choice

func absent(i:int)->bool:
	return i==4 and progress[4]==1 and choices[4]==1

func item(i:int)->String:
	if progress[i]!=3:return ""
	return TALES[i][4][choices[i]]

func brisk(i:int)->bool:
	return progress[i]==3 and choices[i]==0

func spare(i:int)->bool:
	return progress[i]==3 and choices[i]==1

func accessible(c,i:int)->bool:
	return progress[i]>0 or (c.has(i) and (c.requests[i]>=3 or i==3 and c.mercy.chapter==3))

func can_open(c)->bool:
	for i in progress.size():
		if accessible(c,i):return true
	return false

func _place(i:int)->int:
	return DEST[i][choices[i]] if progress[i]==1 else START[i]

func _near(a,i:int)->bool:
	return a.w.pos().distance_to(a.POINTS[_place(i)])<=5.

func _lines(a,i:int)->Array:
	var story:Array=TALES[i]
	var step:int=progress[i]
	var t=a.g.trail
	if step==0:
		if i==1 and t.choice(5)>=0:return ["Знак Ивы — лодка под двумя соснами. Третий удар она пропускала.", "Она услышит бронзу. А у будки её наверняка найдёт моя зарубка."]
		if i==2 and t.company.mercy.chapter==3 and t.company.mercy.route==1:
			return ["Лекарь пришёл к сыну на рассвете. Теперь он просит выбить на обухе своё клеймо.",story[1]]
		return [story[0],story[1]]
	if step==1:
		var line:String=story[3][choices[i]]
		if i==1 and t.choice(5)>=0:
			line="Это нож Ивы. Она царапает слева направо." if choices[i]==0 else "Я пропустил третий удар. Из леса ответили дважды. Ива меня услышала."
		return [line,"Вернись к первому костру. Решим, что взять с собой."]
	var ending:="Инструмент остаётся у спутника. Помощь будет доступна чаще." if choices[i]==0 else "Инструмент остаётся у спутника. Помощь доступна издалека, рана заживает быстрее."
	return ["Теперь в дорогу берём «%s»."%story[4][choices[i]],ending]

func _show(a,i:int):
	var t=a.g.trail
	selected=i
	if not _near(a,i):return
	if t.company.has(i) or absent(i):
		t.company.embers.stage(a,[i])
		t.company.embers.cue(a,i)
		if i!=1 or t.choice(5)>=0:
			var line:String=_lines(a,i)[0]
			t.speech.say(t,line,t.company.name_of(i))

func _list(a):
	if selected>=0:a.g.trail.company.embers.release(a)
	selected=-1

func close(a):
	_list(a)
	opened=false

func command(a,key:String)->bool:
	var c=a.g.trail.company
	if not opened:
		if key!="wander28_vows" or not can_open(c):return false
		opened=true
		a.note=""
	elif key=="wander28_back":
		if selected>=0:_list(a)
		else:close(a)
	elif selected<0:
		for i in progress.size():
			if key=="wander28_vow_read"+str(i) and accessible(c,i):
				_show(a,i)
				break
	else:
		var i:=selected
		var step:int=progress[i]
		if _near(a,i):
			if step==0 and c.has(i):
				for n in 2:
					if key!="wander28_vow_choice%d_%d"%[i,n]:continue
					choices[i]=n
					progress[i]=1
					if absent(i):
						c.detach(i)
						a.companion=c.party[0] if not c.party.is_empty() else -1
					close(a)
					a.note="Барабанщик выдал дорогу дозору и ушёл. Ищи его "+PLACES[_place(i)]+"." if absent(i) else "Разбей лагерь "+PLACES[_place(i)]+"."
					a.g.save_game()
					break
			elif step in [1,2] and key=="wander28_vow_continue%d_%d"%[i,step]:
				progress[i]+=1
				close(a)
				var next:String="Разбей лагерь "+PLACES[_place(i)]+"." if step==1 else "Взяли в дорогу  ·  "+item(i)
				if i==4 and choices[i]==1 and step==1:next+=" Барабанщик снова доступен для набора."
				a.note=next
				a.g.save_game()
	a.g.hud.queue_redraw()
	return true

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var company=a.g.trail.company
	h.words("БРАТСТВО    /    "+a.g.watch.clock(),c+Vector2(0,-274),18,h.GOLD)
	atlas._fit(h,"Личные главы" if selected<0 else NAMES[selected],c+Vector2(0,-217),484.,42,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),216.)
	if selected<0:
		var row:=0
		for i in progress.size():
			if not accessible(company,i):continue
			var suffix:String="  ·  Завершено" if progress[i]==3 else "  ·  "+company.name_of(i)
			h.button("wander28_vow_read"+str(i),NAMES[i]+suffix,c+Vector2(0,-126+row*65),464,i==4,57)
			row+=1
	else:
		var i:=selected
		var step:int=progress[i]
		if _near(a,i):
			var lines:=_lines(a,i)
			atlas._two_lines(h,lines[0],c+Vector2(0,-104),485.,21,h.IVORY)
			atlas._two_lines(h,lines[1],c+Vector2(0,-28),485.,19,h.BLUE)
			if step==0:
				for n in 2:
					h.button("wander28_vow_choice%d_%d"%[i,n],TALES[i][2][n],c+Vector2(0,62+n*75),454,n==1,64)
			elif step in [1,2]:
				var label:="Взять с собой" if step==2 else ("Принять извинение" if absent(i) else "Продолжить")
				h.button("wander28_vow_continue%d_%d"%[i,step],label,c+Vector2(0,94),454,true,64)
		else:
			atlas._two_lines(h,"Разбей лагерь "+PLACES[_place(i)]+".",c+Vector2(0,-106),485.,22,h.IVORY)
			if absent(i):atlas._two_lines(h,"Там можно поговорить с Барабанщиком.",c+Vector2(0,-31),485.,19,h.BLUE)
	h.button("wander28_back","К костру" if selected<0 else "К списку",c+Vector2(0,255),450,false,65)
