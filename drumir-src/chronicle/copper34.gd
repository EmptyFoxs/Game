extends RefCounted

# This chapter has no arena checkpoint. Keep every address on existing,
# reserved world anchors, including the two approaches to the arsenal.
const Bench=preload("res://chronicle/copperset34.gd")
const LINE=preload("res://voices23/testimony.gd").SCENES[2]
const PATH=["passage1","passage3","passage0","witness1","passage1","passage3"]
const LEAD=[
	["Камень с голосом","Мастер называет имя сына. Камень вторит.","Голос пропадает под тканью. Укутай камень,","пока кузнец освобождает медную оправу.","Накрыть сукном","Ударить молотком"],
	["Караульная","В камере двое. Мастер и копия его голоса.","Спросишь имя, отзовутся оба. Камень слышит","только речь. Как узнать живого?","Позвать по имени","Попросить сжать руку"],
	["Мостки Миры","Старую трещину в мостках закрыл лёд.","Мира просит оставить ей свободной левую","руку, чтобы подхватить брата за локоть.","Подать правую","Подать левую"],
	["След без хозяина","Одна тень повторяет твой шаг. Другая","продолжает идти, когда ты стоишь.","Как узнать, куда она ведёт?","Бежать дальше","Замереть"],
	["Кошель дозорного","Капитан поставил засаду у весовой.","Старый страж прячет кошель. Под навесом","темно. На дороге нас выдаст блеск меди.","Идти под крышей","Выйти к стражу"],
	["Весовщик в подвале","В засаде ждут звона ключа. У тебя остался","синий шнурок. Весовщик стучит снизу.","Нужно поднять кольцо, не задев скобу.","Повернуть ключ","Протянуть петлю"],
	["Старое клеймо","Под воском видны маленькие зубцы.","Горячий металл оставит только кляксу.","Как освободить пластину?","Остудить в воде","Разогреть в горне"]]
const FOUND=[
	"Из оправы выпала полоска с тремя зубцами.",
	"Мастер вытолкнул медную полоску из-под решётки.",
	"У мостков Мира отдала полоску с жетона.",
	"Вторая тень остановилась над медной полоской.",
	"Из кошеля выпало клеймо со сломанным краем.",
	"Весовщик отдал сколотую часть клейма.",
	"Воск треснул. На меди сохранились три зубца."]
const CAUTION=[
	"Молоток расколет камень вместе с голосом.",
	"Оба отозвались. Кто может ответить без слов?",
	"«А чем я брата подхвачу?»",
	"Теперь обе тени бегут в ногу с тобой.",
	"Дозор поднял головы. Под навесом темнее.",
	"Ключ звякнул. Дождись, пока шаги стихнут.",
	"Край уже плывёт. Нужно охладить металл."]
const IMPRINTS=[[0,2,3],[0,1,2],[1,2,3]]
const NAMES=["Строка без имени","Вторая строка","Третья строка"]
const GATE="passage2"
enum {OFF, CALL, RESCUE, PRINT, CHOICE, END}
var stage:=OFF
var row:=1
var turn:=0
var side:=0
var fact:=false
var notice:=""
var after:=false
var art:=Bench.new()

func fresh():
	stage=OFF
	row=1
	turn=0
	side=0
	fact=false
	notice=""
	after=false

func active(t)->bool:
	return stage>0 and t.index==2 and t.road.agreed and not t.active and not t.resume_trail

func offered(t)->bool:
	return stage==OFF and t.index==2 and t.step==0 and t.road.agreed and not t.resume_trail and not t.active and t.choice(2)<0 and t.living.new_path(2) and t.parent_page!="title" and t.road.near()

func write(cfg:ConfigFile):
	for pair in [["stage",stage],["row",row],["turn",turn],["side",side],["copy",fact],["square",after]]:
		cfg.set_value("chronicle","copper34_"+pair[0],pair[1])

func read_save(t,cfg:ConfigFile):
	fresh()
	after=cfg.get_value("chronicle","copper34_square",false)==true and t.progress(0)>2 and t.choice(2)>=0
	var n=cfg.get_value("chronicle","copper34_stage",0)
	if not n is int or n<CALL or n>END or t.index!=2 or not t.road.agreed or t.resume_trail or not t.living.new_path(2):return
	stage=n
	var r=cfg.get_value("chronicle","copper34_row",1)
	var a=cfg.get_value("chronicle","copper34_turn",0)
	var s=cfg.get_value("chronicle","copper34_side",0)
	row=r if r is int and r in [0,1,2] else 1
	turn=a if a is int and a in [0,1] else 0
	side=s if s is int and s in [-1,0,1] else 0
	fact=cfg.get_value("chronicle","copper34_copy",false)==true
	if t.choice(2)>=0:stage=END
	elif stage==END:stage=CHOICE
	if stage==CHOICE and not t.evidence(2):stage=PRINT
	if stage!=END:
		t.reward=false
		t.step=0

func lead(t)->int:
	var idx:int=t.living.trail_id(t)
	return idx if idx>=0 else 6

func marker(t)->String:
	if stage==RESCUE:return PATH[lead(t)] if lead(t)<6 else "passage1"
	if stage in [PRINT,CHOICE]:return "witness2"
	return GATE

func title(t)->String:
	match stage:
		CALL:return "Зубец на меди"
		RESCUE:return LEAD[lead(t)][0]
		PRINT:return "Список на воске"
		CHOICE:return "Чьё молчание?"
	return "Родные у ворот" if t.choice(2)==0 else "Ключ капитана"

func hint(t)->String:
	match stage:
		CALL:return "Спроси у арсенала, кто выдал капитану мастера."
		RESCUE:return LEAD[lead(t)][0]+" · Забери остатки клейма."
		PRINT:return "Кузнец оставил список на верстаке. Приложи к нему медь."
		CHOICE:return "У верстака реши, кому достанется улика."
	return "Встреться с родными у арсенала." if t.choice(2)==0 else "Получить ключ у ворот арсенала."

func close_up(t)->bool:
	return t.g.page=="trail_map" and active(t) and t.parent_page!="title" and t.g.wild.active and t.road.near()

func greet(t):
	if not close_up(t):return
	if stage==PRINT:t.speech.say(t,FOUND[lead(t)],LINE.speaker)
	if stage==CHOICE:t.speech.say(t,LINE.trick if fact else LINE.yes,LINE.speaker)

func _next(t,n:int):
	stage=n
	notice=""
	t.g.wild.refresh()
	if t.road.near():
		t.g.panel("trail_map")
		greet(t)
	else:t.road.depart()

# The impression is asymmetric. A half-turn reverses all four positions.
# The plate hangs over the edge until the metal guides centre it.
func teeth()->Array:
	var pins:=[]
	for x in IMPRINTS[0]:pins.append((x if turn else 3-x)+side)
	pins.sort()
	return pins

func fits()->bool:
	return side==0 and teeth()==IMPRINTS[row]

func command(t,cmd:String)->bool:
	if cmd!="trail_copper34" and not cmd.begins_with("copper34_"):return false
	var g=t.g
	if not close_up(t) and not (cmd=="trail_copper34" and g.page=="trail_map" and offered(t)):return true
	var it=g.wild.objs[t.road.marker()]
	if not is_instance_valid(it.node) or not it.node.is_visible_in_tree():return true
	if g.tracker._danger():
		g.panel("")
		g.note("Сначала оторвись от врагов")
		return true
	var key:=cmd.trim_prefix("copper34_")
	notice=""
	match stage:
		OFF:
			if cmd=="trail_copper34":_next(t,CALL)
		CALL:
			if key=="seek":_next(t,RESCUE)
		RESCUE:
			if key in ["a","b"]:
				if int(key=="b")==lead(t)%2:
					side=1 if t.evidence(1)==2 else -1
					row=2 if lead(t) in [2,3,5] else 1
					_next(t,PRINT)
				else:notice=CAUTION[lead(t)]
		PRINT:
			match key:
				"row0","row1","row2":row=int(key.right(1))
				"turn":turn=1-turn
				"left","right":side=clampi(side+(1 if key=="right" else -1),-1,1)
				"press":
					if fits():
						t.living.clues[2]=1
						g.sound.play("loot")
						_next(t,CHOICE)
					else:notice="Край задевает бортик." if side else "Зубцы не совпали с воском."
			if stage==PRINT:art.pose(it,self)
		CHOICE:
			if key=="copy" and not fact:
				fact=true
				t.living.clues[2]=2
				greet(t)
			elif key in ["kin","key"] and t.choice(2)<0:
				t.decisions[2]=int(key=="key")
				_next(t,END)
		END:
			if key=="finish":
				t.step=t.parts()
				t.seal(false)
	g.save_game()
	g.hud.queue_redraw()
	return true

func _stamp(t,h,c:Vector2,w:float):
	var ochre:=Color("eeba75")
	var text:=[FOUND[lead(t)],"Выбери строку без имени. Совмести зубцы с лунками."]
	for i in 2:t.journal.fit(h,text[i],c+Vector2(0,-129+28*i),19,w,h.IVORY,h.BODY)
	for i in 3:
		var at:=c+Vector2(0,-47+61*i)
		var box:=Rect2(at-Vector2(w*.5,27),Vector2(w,54))
		h.zones["copper34_row"+str(i)]=box
		h.draw_rect(box,Color("1a373c") if row==i else Color("101f28"))
		h.draw_rect(box,h.GOLD if row==i else h.BRASS,false,2.)
		t.journal.fit(h,NAMES[i],at-Vector2(107,0),20,w-236.,h.IVORY,h.BODY)
		var p:=at+Vector2(w*.5-192,0)
		for j in 4:
			var q:=p+Vector2(j*44,0)
			h.draw_circle(q,12.,Color("9cd6c9") if j in IMPRINTS[i] else Color("39464c"),false,2.,true)
			if j in IMPRINTS[i]:h.draw_line(q-Vector2(0,8.),q+Vector2(0,8.),Color("9cd6c9"),2.)
		if i==row:
			var marks:=teeth()
			for j in marks:
				var q:=p+Vector2(j*44,0)
				h.gem(q,7,ochre)
			h.draw_line(p+Vector2(marks[0]*44,-14),p+Vector2(marks[-1]*44,-14),ochre,3.)
	h.words(notice if notice!="" else ("Три совпадения. Прижми пластину." if fits() else "Поверни клеймо или сдвинь его на один паз."),c+Vector2(0,136),19,h.GOLD)
	for i in 3:h.button("copper34_"+["left","turn","right"][i],["Влево","Перевернуть","Вправо"][i],c+Vector2((i-1)*w/3.,192),w/3.-8,false,58)
	h.button("copper34_press","Снять слепок",c+Vector2(0,263),w,true,60)

func draw(t,h,c:Vector2,w:float):
	var j=t.journal
	if not close_up(t):
		j.fit(h,title(t),c+Vector2(0,-116),32,w,h.HIGHLIGHT,h.TITLE)
		t.g.wild.atlas._two_lines(h,hint(t),c,w,22,h.IVORY)
		h.button("trail_begin",t.road.label(),c+Vector2(0,222),w,true,66)
		return
	j.fit(h,title(t),c+Vector2(0,-178),32,w,h.HIGHLIGHT,h.TITLE)
	var lines:=[]
	var i:=lead(t)
	match stage:
		CALL:
			lines=[t.living.TRAILS[i][2] if i<6 else "Старое клеймо ещё можно спасти.","Капитан ищет человека, который вёл список.","Первую строку залили воском. От подписи","остался только ободок с тремя вмятинами.","«Помоги выбраться. Покажу, чья это медь»."]
			h.button("copper34_seek","Идти по следу",c+Vector2(0,217),w,true,66)
		RESCUE:
			lines=LEAD[i].slice(1,4)
			j.fit(h,notice,c+Vector2(0,76),20,w,h.GOLD,h.BODY)
			for k in 2:h.button("copper34_"+["a","b"][k],LEAD[i][k+4],c+Vector2((k*2-1)*w*.25,207),w*.5-8,false,65)
		PRINT:
			_stamp(t,h,c,w)
			return
		CHOICE:
			if fact:
				lines=["«Ладно, забирай второй список! Только не читай","вслух. За дверью слушают, кого ещё можно","увезти».","Капитан удерживает ключ от арсенала.","Позовёшь семьи, он запрёт ворота."]
			else:
				lines=["«Её жетон. Мира своей рукой закрыла первую","строку. А меня попросила сделать оттиск","для родных. Вот, держи».","Капитан удерживает ключ от арсенала.","Позовёшь семьи, он запрёт ворота."]
			if not fact:h.button("copper34_copy",LINE.tricks[t.g.build.job],c+Vector2(0,122),w,false,60)
			for k in 2:h.button("copper34_"+["kin","key"][k],["Созвать родных","Молчать за ключ"][k],c+Vector2((k*2-1)*w*.25,223),w*.5-8,false,65)
		END:
			lines=[t.Story.JOURNEYS[2].answers[t.choice(2)][2],"За воротами кто-то пересчитывает бирки.","Одна за другой они падают в железную чашу.","За углом у спуска ждёт страж.","У него можно потребовать открытого суда." if t.living.count_clues(3)>=2 else "Спроси его, сколько стоит имя."]
			h.button("copper34_finish","Сохранить улику",c+Vector2(0,216),w,true,66)
	j._lines(h,lines,c+Vector2(0,-104),w,22)

func side34(t,h):
	var w:float=t.rescue.width34(h.size)
	var c:=Vector2(h.size.x-w*.5-24.,h.size.y*.5)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false,Color(1.,1.,1.,.42))
	t.journal._frame(h,Rect2(c-Vector2(w*.5,312),Vector2(w,624)))
	h.words("МЕДЬ НА ЗУБАХ   ·   %d / 5"%stage,c+Vector2(0,-263),20,h.GOLD)
	h.linework(c+Vector2(0,-224),150)
	draw(t,h,c,w-48.)
	h.button("trail_back","Осмотреться",Vector2(164,h.size.y-66),264,false,66)
