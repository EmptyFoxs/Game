extends RefCounted

const PAGE="trail_name27"
const FIRST=28
const LAST=35
const NAMES=["Голос меди","Первая буква","Без караула","Четвёртый огонь","Море под килем","Пропущенная смена","Кто ответил первым","Имя на корме"]
const IVA="Ива"
const PEOPLE=["Вдова","Писец","Караульный","Рита Можжевелова","Тим Сорокин","Мел","Свидетель у брода"]
const LEADS=["Сорвать печать формы","Вставить букву «Я»","Передать список смены","Прикрыть огонь","Осмотреть корму","Сверить жетоны детей","Показать свод записей","Передать мел Иве"]
const ALT=["Проверить клеймо","Осмотреть обратную сторону","Провести смену","Дать сигналы с земли","Проверить рисунок","Провести детей к алтарю","Выслушать добровольца","Поставить фонарь у кормы"]
const RECORDS=["Клеймо сиротского дома","Добровольная присяга","Список смены","Схема сигнала","Рисунок кораблика","Жетоны детей","Копия договора"]
var proof:=0
var called:=0
var heard:=0
var charter:=-1
var signed_name:=false
var assistance:=0
var stage:=-1
var aligned:=false
var donated:=-1
var message:=""

static func covers(i:int)->bool:return i>=FIRST and i<=LAST

func fresh():
	proof=0
	called=0
	heard=0
	charter=-1
	signed_name=false
	assistance=0
	stage=-1
	aligned=false
	donated=-1
	message=""

func read_save(cfg:ConfigFile):
	fresh()
	for field in ["proof","called","heard","assistance"]:
		var v=cfg.get_value("chronicle","name27_"+field,0)
		if v is int and v>=0 and v<128:set(field,v)
	heard&=called
	signed_name=cfg.get_value("chronicle","name27_signed_name",false)==true
	var mode=cfg.get_value("chronicle","name27_charter",-1)
	if mode is int and mode in [0,1,2,3] and signed_name:charter=mode

func write(cfg:ConfigFile):
	for field in ["proof","called","heard","charter","signed_name","assistance"]:
		cfg.set_value("chronicle","name27_"+field,get(field))

func available(t)->int:
	var mask:=0
	if t.imprint.lamp.custody in [2,3]:mask|=1
	if t.imprint.identified:mask|=2
	if t.ford.guard in [1,2] or t.living.ending(t)==2:mask|=4
	if t.house.owner in [1,3]:mask|=8
	if t.house.owner in [2,3]:mask|=16
	if t.company.has(1) and t.company.trust(t,1)>=2:mask|=32
	if t.ford.witness==1 and t.ford.living_witness(t):mask|=64
	return mask

func testimony(t,i:int)->String:
	match i:
		0:return "Я знаю эту ладонь. Мой номер остался в книге, значит, теперь и меня выслушают."
		1:return "Я срезал край листа. Видите петлю у буквы? Я соскоблил имя, чтобы списать детей как долг."
		2:return "Я услышал отбой. Смена вышла по двое. В уставе оставьте право уйти со стены."
		3:return "Печь осталась у нас. В сундуке была детская мерка. Возвращаю её тому, кто вырос."
		4:return "За крышу мы платили сами. Рамы для школы готовы. Я поставлю их после совета."
		5:return "Синий шнурок пришёл от Миры. У сестры был другой знак, кораблик под двумя соснами."
		_:return "Я расписался за серебро. Ива отдала имя, детей я видел у переправы."

func road(t)->String:
	if t.ford.bell==2:
		return "Мост починен. Обоз снова идёт по настилу." if t.g!=null and t.g.world26.works.get(5,0)>0 else "У брода нет колокола. Иди по сухой колее от мельницы."
	return "Сигнал слышен над настилом. Иди по берегу, пока горит фонарь смены." if t.ford.bell==1 else "К стоянке ведут зарубки лодочника."

func counsel(t)->String:
	if t.g.retinue.active>=0 and t.g.souls17.levels.max()>0:return "Камень оставил отклик. Спутник нашёл след у сухого русла."
	if t.g.saga.bond()==1:return "Ветераны передали дозорный знак. С ними можно обойти заставу."
	if t.g.paths.active()>=0:return t.g.paths.title()+" знает, как открыть старый засов."
	return "Копии можно сверить у смотрителя."

func lines(t)->Array:
	match t.index:
		28:return [["Литейщик","В форму вплавили номер сиротского дома. Я оставил клеймо с оборота."],["Лодочник",road(t)]]
		29:return [["Мастер","Приказ без первой буквы. Металл холодный. Где надпись ещё можно прочесть?"],["Смотритель","Верни букву «Я». Добровольцу нельзя было уйти, пока она лежала у литейщика."]]
		30:return [["Капитан","Когда список стал приказом, я вписал туда свою дочь. Смена вправе рассказать, почему вышла из строя."],["Лодочник","Позови тех, кто может прийти. За отсутствующих мы оставим пустые места."]]
		31:return [["Факельщик","Труба повторяет приказ. Отбой передадим огнями, на стене его увидят."],["Капитан","Восьмой удар лишил детей права уйти. Снова звать их по этой книге нельзя."]]
		32:return [[IVA,"Ложку нашла в трюме. А лист с кормой потеряла. Сначала хочу знать, выросли ли те дети."],["Лодочник","У двух сосен мы сменили лодку. Дальше они дошли пешком."]]
		33:
			var testimony:="Спали у мельника. Рита вернула нам детскую мерку." if t.house.owner in [1,3] else "В мастерской Тима сохранилась крышка от коробки, в которой ты спрятала жетоны." if t.house.owner==2 else "У алтаря остался жетон с моим номером. Мы ушли пешком, и нас больше не считали долгом."
			return [["Взрослый ученик",testimony],[IVA,"Я согласилась отдать имя, чтобы вы ушли. Раз вы здесь, могу закончить рисунок."]]
		34:return [["Смотритель",counsel(t)],[IVA,"Если скамьи пусты, я расскажу, на что согласилась сама. Чужого имени прошу не писать."]]
		_:return [[IVA,"Дай мне мел или просто поставь свет. Я сама решу, что будет на корме."],["Собиратель","Оставь последнюю строку пустой. Тогда я прочту её твоим голосом."]]

func beats(t)->Array:
	var out:=[]
	for row in lines(t):
		out.append({"speaker":row[0],"text":row[1],"key":"","duration":maxf(3.,1.5+row[1].length()/13.)})
	return out

func enter(t):
	stage=t.index
	aligned=false
	donated=-1
	t.g.panel(PAGE)
	var row:Array=lines(t)[0]
	say(t,row[1],row[0])

func say(t,line:String,speaker:String):
	message=line
	t.speech.say(t,line,speaker)
	t.g.hud.queue_redraw()

func answer(t,i:int,n:int)->Array:
	var tasks:=[["craft","trace"],["craft","listen"],["ward","escort"],["beacon","infiltrate"],
		["craft","walk"],["listen","escort"],["trace","walk"],["lights","escort"]]
	var receipts:=[
		["Форму открыли со стороны литейщика.","Зарубки привели к клейму сиротского дома."],
		["Буква вернулась на жетон.","На старом металле ещё читается добровольная присяга."],
		["Список укрыли за створкой.","Смена дошла до поста своими ногами."],
		["Четвёртый огонь увидели со стены.","Отбой передали, обойдя дозор."],
		["На корме освободили место для рисунка.","Лодочник привёл нас к двум соснам."],
		["На жетонах уцелели номера детей.","Дети дошли до алтаря вместе с Ивой."],
		["Копия договора у смотрителя.","До совета дошли те, кого ждали."],
		["Ива взяла мел и закончила рисунок сама.","Ива поставила фонарь. На освещённой корме осталось её имя."]]
	var k:=i-FIRST
	if not proof&(1<<mini(k,6)) and not (k==7 and signed_name):return t.Story.JOURNEYS[i].answers[n]
	if k==6 and n==0:
		if assistance&1:return ["Пройти по следу спутника","listen","Камень отозвался у метки. Спутник нашёл копию договора."]
		if assistance&2:return ["Принять знак Ветеранов","infiltrate","Знак клана провёл мимо заставы."]
		if assistance&4:return ["Открыть засов","craft","Специализация помогла достать копию за старым засовом."]
	if k==0 and n==1 and (t.ford.bell==2 or t.house.owner==3):return [ALT[k],"escort","Лесник провёл по запасной дороге. Клеймо нашли у мельницы."]
	return [(LEADS if n==0 else ALT)[k],tasks[k][n],receipts[k][n]]

func command(t,cmd:String)->bool:
	if not cmd.begins_with("name27_"):return false
	if t.g.page!=PAGE or not t.active or t.kind!="meet" or stage!=t.index or not t.can_touch():return true
	var key:=cmd.trim_prefix("name27_")
	var i:=stage-FIRST
	if key.begins_with("call"):
		var person:=key.trim_prefix("call").to_int()
		if key in ["call0","call1","call2","call3","call4","call5","call6"] and i in [2,6] and person in range(PEOPLE.size()) and available(t)&(1<<person):
			called|=1<<person
			say(t,testimony(t,person),PEOPLE[person])
	if key=="inspect":
		if i<7:proof|=1<<i
		aligned=true
		var clue:String=RECORDS[i]+" · принято к делу." if i<7 else "Ива приложила свою ладонь к контуру. Последний штрих она сделает сама."
		say(t,clue,IVA if i==7 else "Смотритель")
	if i==7:
		if key in ["a","b"] and aligned and donated<0:
			donated=int(key=="b")
			say(t,"Я закончила. Меня зовут Ива.",IVA)
		if key=="signed" and donated>=0:
			signed_name=true
			t.commit_answer(donated)
		t.g.save_game()
		t.g.hud.queue_redraw()
		return true
	if key in ["a","b"]:
		if i<7:proof|=1<<i
		if i==6:
			if t.g.retinue.active>=0 and t.g.souls17.levels.max()>0:assistance=1
			elif t.g.saga.bond()==1:assistance=2
			elif t.g.paths.active()>=0:assistance=4
		t.commit_answer(int(key=="b"))
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func called_count(t)->int:
	var count:=0
	for i in PEOPLE.size():count+=int(bool(called&available(t)&(1<<i)))
	return count

func council_modes(t)->Array:
	if not signed_name:return [0,1,2,3]
	var possible:=called&available(t)
	var options:=[3]
	if (possible&67)!=0:options.append(0)
	if (possible&4)!=0 and t.ford.bell!=2:options.append(1)
	if (possible&60)!=0:options.append(2)
	return options

func confirm(t,mode:int)->bool:
	if mode not in council_modes(t):return false
	if signed_name:
		charter=mode
		heard=called&available(t)
	return true

func agreement(t)->String:
	if not signed_name:return "В летописи сохранено прежнее решение совета."
	if charter<0:return "Ива подписала рисунок своим именем. Совет ещё не принял устав."
	if heard==0:return "Ива подписала рисунок. Совет принял договор по вещественным уликам, скамьи остались пусты."
	var lines:=[]
	for i in PEOPLE.size():
		if heard&(1<<i):lines.append(PEOPLE[i])
	return "На договоре %d подписей. Первая — %s."%[lines.size(),lines[0]]

func city(t)->Array:
	if charter<0:return []
	var witness:=heard!=0
	var rows:=[
		["Открытая книга","На площади читают имена пропавших. У старого стола очередь.", "herald"],
		["Второй ключ","У стены сохранили смену и отдали второй ключ горожанам.", "guard"],
		["Скамьи добровольцев","Каждый сам отвечает на новый зов. На стене есть место для отдыха.", "citizen"],
		["Сигналы без голоса","Кузнец поставил волнорез и новые сигнальные створки. Ива учит смену смотреть на огни.", "smith"]]
	return rows[charter]+[witness]

func draw(t,h):
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("07181eea"))
	t.journal._frame(h,Rect2(c-Vector2(584,320),Vector2(1168,640)))
	var i:=stage-FIRST
	h.words("ИМЯ НА КОРМЕ   ·   %02d"%(stage+1),c+Vector2(0,-278),19,h.GOLD)
	h.words(NAMES[i],c+Vector2(0,-218),49,h.IVORY,h.TITLE)
	t.g.wild.atlas._two_lines(h,message,c+Vector2(0,-143),1000.,23,h.IVORY)
	h.button("name27_inspect","Сверить улику" if i<7 else "Совместить ладонь и рисунок",c+Vector2(0,-59),421,false,62)
	if i==6 and available(t)==0:
		h.words(counsel(t),c+Vector2(0,110),21,h.IVORY)
	if i in [2,6]:
		var row:=0
		for person in PEOPLE.size():
			if available(t)&(1<<person):
				var label: String="✓ "+PEOPLE[person] if called&(1<<person) else PEOPLE[person]
				h.button("name27_call%d"%person,label,c+Vector2((row%4-1.5)*260,13+row/4*64),252,false,60)
				row+=1
		if row==0:h.words("Никто не смог прийти. Возьми копии и вещественные улики.",c+Vector2(0,33),22,h.GOLD)
	if i==7 and donated>=0:
		h.button("name27_signed","Дать Иве закончить",c+Vector2(0,159),460,true,70)
	elif i!=7 or aligned:
		h.button("name27_a",LEADS[i],c+Vector2(-245,159),460,true,70)
		h.button("name27_b",ALT[i],c+Vector2(245,159),460,false,70)
	h.button("trail_back","Назад",c+Vector2(-378,252),210,false,58)
	h.button("film23_replay","Сцена",c+Vector2(378,252),210,false,58)
