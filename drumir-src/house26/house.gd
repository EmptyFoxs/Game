extends RefCounted

const PAGE="trail_house26"
const FIRST=20
const LAST=27
const NAMES=["Две семьи","Ночная опись","Свидетель и ключ","Дом без адреса","Новый адрес","Дорога за досками","Гости у очага","Запись у писца"]
const FAMILIES=["","Семья Можжевеловых","Семья Сорокиных","Обе семьи"]
const CLERK="Ночной писец"
const RITA="Рита Можжевелова"
const TIM="Тим Сорокин"
const TAPS=[
	[["a","Расспросить Риту"],["b","Расспросить Тима"]],
	[["a","Следовать за фонарём"],["b","Сверить запись у окна"]],
	[["a","Выслушать свидетеля"],["b","Испытать ключ"]],
	[["a","Дом Можжевеловым"],["b","Дом Сорокиным"],["c","Общая пристройка"]],
	[["a","Провести к дверям"],["b","Оставить записку"]],
	[["a","Взять заказ на доски"],["b","Договориться с лесником"]],
	[["a","Открыть ночлег"],["b","Передать запас трактиру"]],
	[["a","Открыть запись всем"],["b","Оставить копию семьям"]]
]
var heard:=0
var ledger:=0
var proof:=0
var owner:=0
var lodging:=0
var copy:=0
var entries:=0
var lumber:=0
var archive:=false
var lantern:=0
var scene:=FIRST
var message:=""

func fresh():
	for key in ["heard","ledger","proof","owner","lodging","copy","entries","lumber"]:set(key,0)
	archive=false
	scene=FIRST
	lantern=0
	message=""

func read_save(cfg:ConfigFile):
	fresh()
	var limits:={"heard":3,"ledger":3,"proof":3,"owner":3,"lodging":2,"copy":2,"entries":255,"lumber":2}
	for key in limits:
		var value=cfg.get_value("chronicle","house26_"+key,0)
		if value is int and value>=0 and value<=limits[key]:set(key,value)
	if not (ledger==3 and proof==3):owner=0
	if owner==0:
		lodging=0
		copy=0

func write(cfg:ConfigFile):
	for key in ["heard","ledger","proof","owner","lodging","copy","entries","lumber"]:
		cfg.set_value("chronicle","house26_"+key,get(key))

static func covers(i:int)->bool:return i>=FIRST and i<=LAST

func occupant()->String:
	return FAMILIES[owner] if owner>0 else "Решение о доме ещё не принято"

func address()->String:
	match owner:
		1:return "Можжевеловы у старого очага. Сорокины в доме при мельнице."
		2:return "Сорокины у старого очага. Можжевеловы в доме смотрительницы."
		3:return "Можжевеловы в доме, Сорокины в пристройке. Двор общий."
	return "Семьи ждут у трактира. Старый дом заперт."

func registry()->String:
	var entry:="Писец записал: "+occupant()+"."
	if owner==3:entry="Писец разделил жилые комнаты и записал общий двор."
	if copy==1:return entry+" Запись можно прочесть на площади."
	if copy==2:return entry+" Копия у каждой семьи."
	return entry

func beds()->String:
	match lodging:
		1:return "Семьи держат свободное место для путника."
		2:return "Семьи отвезли запас к трактирщице."
	return "Ночлег можно найти в трактире."

func dialogue(t)->Array:
	match t.index:
		20:return [[RITA,"Мать жила в этом доме. Ключ пропал после обыска. Соседка помнит, кому мы платили за печь."],
			[TIM,"Мы чинили крышу десять зим. Вот ключ. Если уйдём, оставьте нам право забрать верстак."],
			[CLERK,"В книге одна фамилия. Поговорите с обоими, пока обоз ещё распрягают."]]
		21:
			var route_cue:="После закрытия брода писец идёт к объездной будке." if t.ford.bell==2 else "После отбоя писец идёт к нижнему настилу."
			if t.ford.bell==0:route_cue="Фонарщик сказал, что писец сверяет книгу после вечерней смены."
			return [[CLERK,"Дневной список останется на столе. Ночной поведу сам."],
				["Фонарщица",route_cue], [RITA,"Дождись, когда фонарь погаснет. На подоконнике есть копия записи."]]
		22:return [["Свидетельница","В первой книге мать Риты записана как хозяйка. Знаю её подпись по плате за дрова."],
			[TIM,"Этот ключ открывает дверь. В ночной описи есть наши платежи за крышу."],
			[CLERK,"Одна запись о владении. Другая о найме с правом остаться после ремонта. Обе настоящие."]]
		23:return [[RITA,"Я соглашусь, если мне оставят доступ к печи и к материнским вещам."],
			[TIM,"Отдам комнату, если у меня будет мастерская. На общий двор согласен, если есть доски."],
			[CLERK,"Выбери дом и второй адрес. Пристройку начнём, только когда лесник получит заказ."]]
		24:return [[CLERK,address()],[RITA,"Если пойдёшь в следующий район, ищи нас по новому адресу. Я оставлю записку у печи."]]
		25:
			var guard:="Отставной караульный договаривается об охране." if t.ford.guard in [1,2] else "Перевозчик ведёт обоз в обход караулки."
			return [[TIM,guard],["Лесник","Могу выдать доски по лесному заказу. Если пойдёшь с обозом, проверь настил на повороте."]]
		26:return [[TIM if owner==2 else RITA,"На новом месте хватает места на ночь. Запас можно оставить здесь или передать в трактир."],
			["Трактирщица","В трактире место найдётся и для тех, кто не согласен с записью."]]
		_:return [[CLERK,registry()],["Фонарщица","За новым адресом люди теперь идут к нам. В другой стороне леса им не придётся начинать всё заново."]]

func beats(t)->Array:
	var rows:=[]
	for row in dialogue(t):
		rows.append({"speaker":row[0],"text":row[1],"key":"","duration":maxf(2.8,1.+row[1].length()/12.)})
	return rows

func result(i:int)->Array:
	match i:
		23:return [address(),registry()]
		24:return [address(),"На старой двери оставили записку для тех, кто вернётся."]
		26:return [beds(),address()]
		27:return [registry(),"Новый адрес внесён в книгу. Лесная дорога открыта."]
	return []

func say(t,line:String,speaker:=CLERK):
	message=line
	t.speech.say(t,line,speaker)
	t.g.hud.queue_redraw()

func enter(t,old:=false):
	archive=old
	lantern=0
	scene=FIRST if old else t.index
	t.g.panel(PAGE)
	if old:say(t,"Семьи ждут у нового двора. Можно осмотреть копии и внести решение, если его ещё нет.")
	else:
		var row:Array=dialogue(t)[0]
		say(t,row[1],row[0])

func _claim(t,id:int)->bool:
	if owner>0:return false
	if heard!=3 or ledger!=3 or proof!=3:
		say(t,"Сначала нужны показания обеих семей, обе записи и оба доказательства.")
		return false
	if id==3:
		if t.g.gear.stock(1)<3:
			say(t,"Нужно три доски для отдельной комнаты. Возьми лесной заказ или добудь древесину.")
			return false
		t.g.gear.materials[1]-=3
		lumber=1
	owner=id
	say(t,address())
	return true

func _documents(t,stage:int,key:String)->bool:
	var bit:=1 if key=="a" else 2
	var before:=0
	match stage:
		20:
			before=heard
			heard|=bit
			say(t,"Рита: мне нужна материнская печь и сундук." if bit==1 else "Тим: оставьте мастерскую и верстак, я отдам ключ.")
		21:
			if bit==1 and lantern<2:
				lantern+=1
				var detour:bool=t.ford.bell==2
				say(t,["Писец погасил фонарь возле будки." if detour else "Писец свернул к настилу.",
					"Из-за двери видно, как он снимает ночной список с крюка."][lantern-1])
				return false
			if bit==2 and (ledger&1)==0:
				say(t,"Подоконник пуст. Проследи за писцом до двери, где он оставит список.")
				return false
			before=ledger
			ledger|=bit
			say(t,"На дневном списке подпись матери Риты." if bit==1 else "У ночной копии штамп о ремонте за счёт жильцов.")
		22:
			before=proof
			proof|=bit
			say(t,"Свидетельница узнала подпись по расписке." if bit==1 else "Ключ подходит к замку. Под ручкой метка кровельщика.")
	if before==3:return true
	return (heard if stage==20 else ledger if stage==21 else proof)==3

func _complete(t,answer:int):
	entries|=1<<(scene-FIRST)
	if archive:
		scene=mini(LAST,scene+1)
		t.g.save_game()
		return
	t.commit_answer(answer)

func command(t,cmd:String)->bool:
	if not cmd.begins_with("house26_"):return false
	var key:=cmd.trim_prefix("house26_")
	if key=="archive" and t.g.page=="trail_notes23" and t.progress(0)>=28:
		enter(t,true)
		return true
	if t.g.page!=PAGE:return true
	if not archive and (not t.active or scene!=t.index or not t.can_touch() or t.kind!="meet"):return true
	if key=="prev" and archive:
		scene=maxi(FIRST,scene-1)
		return true
	if key=="next" and archive:
		scene=mini(LAST,scene+1)
		return true
	if key=="records" and scene==23 and owner==0:
		heard=3
		ledger=3
		proof=3
		say(t,"В копиях есть подпись матери Риты и расходы Тима на крышу. Свидетельница подтвердила подпись, ключ проверен при писце.")
		t.g.save_game()
		return true
	if key=="boards" and scene==23 and owner==0 and lumber==0:
		t.g.gear.materials[1]+=3
		lumber=2
		say(t,"Лесник выдал три доски. Плата — помощь с доставкой к новому двору.")
		t.g.save_game()
		return true
	if key not in ["a","b","c"]:return true
	var answer:=0 if key!="b" else 1
	if scene<=22:
		if key!="c" and _documents(t,scene,key):_complete(t,answer)
	elif scene==23:
		if _claim(t,1 if key=="a" else (2 if key=="b" else 3)) or owner>0:_complete(t,answer)
	elif key!="c":
		if scene==25 and lumber==0:lumber=2
		if scene==26 and owner>0 and lodging==0:lodging=1+answer
		if scene==27 and owner>0 and copy==0:copy=1+answer
		say(t,beds() if scene==26 else (registry() if scene==27 else address()))
		_complete(t,answer)
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func draw(t,h):
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("07181eec"))
	t.journal._frame(h,Rect2(c-Vector2(588,323),Vector2(1176,646)))
	h.words("ДОМ БЕЗ АДРЕСА   ·   %02d"%(scene+1),c+Vector2(0,-272),19,h.GOLD)
	h.words(NAMES[scene-FIRST],c+Vector2(0,-216),48,h.IVORY,h.TITLE)
	t.g.wild.atlas._two_lines(h,message,c+Vector2(0,-130),940.,23,h.IVORY)
	if scene==23:
		h.words("Печь и семейные вещи  ·  Мастерская и верстак  ·  Пристройка за три доски",c+Vector2(0,-61),22,h.GOLD)
		if owner==0 and (heard!=3 or ledger!=3 or proof!=3):
			h.button("house26_records","Прочесть копии",c+Vector2(-231,118),312,false,61)
		if owner==0 and lumber==0 and t.g.gear.stock(1)<3:
			h.button("house26_boards","Взять лесной заказ",c+Vector2(231,118),312,false,61)
	if scene==21:
		h.words(["Фонарь у заставы","Фонарь за углом","Писец у двери"][lantern],c+Vector2(0,-64),22,h.GOLD)
	var row:Array=TAPS[scene-FIRST]
	for i in row.size():
		h.button("house26_"+row[i][0],row[i][1],c+Vector2((i-(row.size()-1)*.5)*349,22),321,i==0,69)
	if archive:
		h.button("house26_prev","Раньше",c+Vector2(-148,190),220,false,60)
		h.button("house26_next","Дальше",c+Vector2(148,190),220,false,60)
	else:h.button("film23_replay","Сцена",c+Vector2(370,254),206,false,60)
	h.button("trail_back","Назад",c+Vector2(-370,254),206,false,60)
