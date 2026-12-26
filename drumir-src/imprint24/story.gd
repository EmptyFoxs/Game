extends RefCounted
## The evidence is independent of the two route answers stored in the
## original campaign. An old save can recover the evidence in the archive
## without changing its old answers, checkpoint, seals, or reward.
const Lamp=preload("res://imprint24/lamp.gd")
const Desk=preload("res://imprint24/desk.gd")
const PAGE="trail_imprint24"
const FILE="trail_archive24"
const NAMES=["Оттиск","Цена двух слов","Тупое перо","Строка на свету"]
const OWNER=["На столе писца","У Мела","На площади","В книге копий"]
const PASSAGE=["Дверь показал служитель","Щит повернул герой","Носилки сбили строй","Часовой держит дверь"]
const HOLDERS=["","Мел прячет лист под куртку. Вдове выдают новый номер.","За вдову поручилась вся очередь. Лист на площади.","Вдова сохранила номер. Копия в книге, подлинник у свидетеля."]
var lamp=Lamp.new()
var desk=Desk.new()
var coin:=0
var stroke:=-1
var identified:=false
var mirror:=0
var entry:=0
var asked:=0
var record:=0
var chapter:=-1
var archive:=false
var line:=""
var speaker:=""

func fresh():
	lamp.fresh()
	coin=0
	stroke=-1
	identified=false
	mirror=0
	entry=0
	asked=0
	record=0
	chapter=-1
	archive=false
	line=""
	speaker=""

func write(cfg:ConfigFile):
	lamp.write(cfg)
	for key in ["coin","stroke","identified","mirror","entry","asked","record"]:
		cfg.set_value("chronicle","imprint24_"+key,get(key))

func read_save(cfg:ConfigFile):
	fresh()
	lamp.read_save(cfg)
	for key in ["coin","stroke","mirror","entry","asked","record"]:
		var v=cfg.get_value("chronicle","imprint24_"+key,get(key))
		if v is int and v>=0 and v<={"coin":3,"stroke":2,"mirror":7,"entry":4,"asked":255,"record":15}[key]:set(key,v)
	identified=cfg.get_value("chronicle","imprint24_identified",false)==true and stroke==1
	for i in 4:
		if not solved(i+12):record&=~(1<<i)

func solved(i:int)->bool:
	match i:
		12:return lamp.custody!=0
		13:return coin==3
		14:return stroke>=0
		15:return entry!=0
	return false

func road(t)->Array:
	# Reuse the original checkpoint numbers. The wax bypass and the earlier
	# petition echo remain intact even with no information about the lamp.
	var path:Array=t.Story.JOURNEYS[t.index].steps.duplicate()
	match t.index:
		12:
			if lamp.copied:path[4]="infiltrate"
		13:
			if lamp.custody:path[0]=["","infiltrate","walk","trace"][lamp.custody]
		14:
			if coin==3 and t.choice(13)==0:path[0]="trace"
		15:
			if identified:path[0]="walk"
	return path

func direction(t)->String:
	if t.index==12 and t.step==4 and lamp.copied:return "Выведи свидетеля мимо дозора, пока писец сверяет копию."
	if t.step!=0:return ""
	match t.index:
		13:return ["","Мел прячет улику. Пройди под окнами мимо дозора.","Очередь расступается. Проводи вдову к серебряной двери.","Свидетель ронял кусочки воска. Иди по следу."][lamp.custody]
		14:
			if coin==3:
				if t.choice(13)==0:return "На серебре след иглы. Найди другие проколы на ободе."
				if t.choice(13)==1:return "Свидетель повторяет два слова на площади. Прислушайся."
		15:
			if identified:return "Писца задержали. Служитель проведёт тебя мимо засады."
	return ""

func widow()->String:
	if lamp.custody==0:return "Пустая скамья у окна."
	if lamp.returned_ticket:return "Номерок у вдовы. На скамье свободное место."
	return "Под столом ещё одна рыба."

func mel(t)->bool:return t.company.has(1) and t.company.trust(t,1)>=2

func post(t)->String:
	var s:Array=t.letters.status
	if s[9]<3:return "В корешке книги зажат синий шнурок."
	var crowd:=int(s[2]==3)+int(s[5]==3)+int(s[8]==3)>=2
	if s[9]==3:return "На конверте штемпель новой почты Миры." if crowd else "Мира прислала записку прямо из зала суда."
	return "Лиса переправила весть из-за реки." if crowd else "В узелке с чужим бельём записка от Лисы."

func cue(t,i:int)->String:
	match i:
		12:return "Мел просит украсть лист. Заберёшь бумагу — меня опять поставят в конец."
		13:return ["На столе две половины клейма. За них мне заплатили.","Узнаю лист. Мел дал мне подержать его всего на миг.","Я слышал, как читали у ворот. Кто из вас читал за девочку?","Копия на месте. Значит, за мной сегодня не придут."][lamp.custody]
		14:return ["На ободе короны кто-то соскоблил одно слово.","Игла подошла к борозде. Кто научил писца так владеть пером?","Свидетель видел, как он держал перо. Говорит, остриём к себе."][t.choice(13)+1]
		15:return ["Бумага дрожит. Из-за двери тянет сквозняком.","У рва никто не уцелел. Поймай луч щитом. Я прикрою.","Носилки в дверь не проходят. Раненые просят открыть вторую створку.","Бывший часовой уже у двери. Он ждёт от тебя знак отбоя."][t.living.ending(t)+1]
	return ""

func dialogue(t)->Array:
	var friend:bool=t.company.has(1)
	match t.index:
		12:return [["Писец","Кто следующий? Лампу не трогайте. Бумага старая."],
			["Вдова","Этот номер ещё отец брал. Я тогда под столом рыбу нарисовала."],
			["Мел" if friend else "Смотритель","Целый косяк. По одной за каждую весну?"],
			["Вдова","За каждого, кто так и не дождался. Эту вчера вырезала. Мужу."]]
		13:return [["Свидетель",cue(t,13)],["Торговка","Под языком шов. Ты что, проглотил серебро?"],
			["Свидетель","Два слова. «Деньги получил». Они сделали из них купчую."],
			["Торговка","Дай ему глину. На ребре монеты что-то есть."]]
		14:return [["Жрица",cue(t,14)],["Незнакомец","Я только читаю. Вот. «Пока звонит колокол, живые хранят Ясный город»."],
			["Жрица","Если ты только читаешь, зачем тебе перо?"],
			["Незнакомец","Поправить букву. Вы сами видите, здесь рука дрогнула."]]
		_:return [["Эрд","Твоя тень пришла раньше тебя. У неё даже прошение с собой."],
			["Служитель",cue(t,15)],["Эрд","Хороший почерк. А подписи нет. Чем заполним восьмую строку?"],
			["Служитель","Подними лист на свет. Сквозь него виден весь зал."]]

func beats(t)->Array:
	var list:=[]
	for row in dialogue(t):
		list.append({"speaker":row[0],"text":row[1],"key":"","duration":maxf(3.,.95+row[1].length()/12.2)})
	return list

func _say(t,name:String,msg:String):
	line=msg
	speaker=name
	t.speech.say(t,msg,name)
	t.g.hud.queue_redraw()

func enter(t,i:int,from_file:=false):
	chapter=i
	archive=from_file
	t.g.panel(PAGE)
	if solved(i):_say(t,"Книга прошений",result(t,i))
	else:_say(t,["Вдова","Свидетель","Жрица","Служитель"][i-12],cue(t,i))

func result(t,i:int)->String:
	if not solved(i):return "След ещё не изучен."
	match i:
		12:return HOLDERS[lamp.custody]
		13:return "Герб приюта. На ребре след иглы, которой зашили мне рот."
		14:return "Писец вздрогнул и выронил перо. На колпачке его инициалы." if identified else "Пока ты спорил, писец соскоблил подпись. В борозде остался воск."
		15:return PASSAGE[entry-1]+". "+widow()
	return ""

func can_return(t,i:int)->bool:
	if i<12 or i>15:return false
	return t.progress(0)>i or t.progress(0)==i and (t.choice(i)>=0 or t.step>t.Story.JOURNEYS[i].steps.find("meet") and t.route==0)

func back(t):
	if t.g.page==FILE:t.g.panel("trail_notes23")
	elif archive:t.g.panel(FILE)
	else:t.g.panel("")

func _ask(t,which:int):
	asked|=1<<((chapter-12)*2+which)
	match chapter:
		12:
			if which==0:
				_say(t,"Вдова","Я первой за неё просила. Отец разрешил расписаться самой. Я и сейчас у «д» рисую петлю.")
			elif mel(t):
				if lamp.custody==0:lamp.fragment=1
				_say(t,"Мел","Я подвинул край. Положи лампу набок. Внизу справа — ладошка сестры. Забери лист для меня.")
			else:_say(t,"Мел" if t.company.has(1) else "Смотритель","Забери лист для Мела. Потри край углём, сдвинь на деление вправо. От ладони остался вдавленный след." if not t.company.has(1) else "Отдай мне лист. Уголь там, у лампы. Я подожду у выхода.")
		13:
			if which==0:_say(t,"Свидетель","Девочка встала перед сборщиком. «Бери моё имя вместо их имён». Сколько мне теперь за это отдать?")
			else:_say(t,"Торговка",post(t)+" Ещё там глина. Положи серебро гербом вниз.")
		14:
			if which==0:_say(t,"Жрица","Первую присягу писала моя мать. Выводила буквы остриём. А этот скребёт тупым концом.")
			else:_say(t,"Незнакомец","Я работаю здесь всю жизнь. Если отрывать каждую ошибку, к зиме у нас не будет книги.")
		15:
			if which==0:_say(t,"Эрд","Пока в списке есть живые, стена стоит. Убери имя. Только сперва скажи, кто встретит первый удар.")
			else:_say(t,"Служитель",["Допиши пропуск светом.","Сталь отразит свет вверх. Поверни щит на три деления.","Носилки упрутся в косяк. Пусть двое с правой стороны отпустят ручки.","У рва мы услышали два коротких и один долгий. Повтори дробь."][t.living.ending(t)+1])


func _inspect(t,key:String):
	match chapter:
		12:
			match key:
				"left","right":lamp.turn(1 if key=="right" else -1)
				"up":lamp.tilt()
				"pull","push":lamp.slide(1 if key=="push" else -1)
				"find":
					var trace:int=lamp.examine()
					if trace!=0 and (lamp.found&6)==6:
						_say(t,"Вдова","Узнаёшь петлю у «д»? Обе подписи мои. Ладонь — сестры Мела. Я просила за неё ещё девочкой.")
					elif trace!=0:
						_say(t,"Вдова",lamp.NOTES[trace])
					else:_say(t,"Вдова",hint(t,true))
				"mel","hall","copy":
					if lamp.give(["","mel","hall","copy"].find(key)):_say(t,"Вдова",result(t,12))
		13:
			if key=="wax" and coin==0:
				coin=1
				_say(t,"Свидетель","Видишь крышу с трубой? Так на деньгах приюта метили сирот. Переверни монету.")
			elif key=="turn" and coin==1:
				coin=2
				_say(t,"Торговка","Теперь прижми ребром. Вон там, где светлая точка.")
			elif key=="edge" and coin==2:
				coin=3
				_say(t,"Свидетель",result(t,13))
			elif key in ["wax","turn","edge"]:_say(t,"Торговка",hint(t))
		14:
			if key in ["nib","heel","knife"]:
				stroke=["nib","heel","knife"].find(key)
				identified=stroke==1
				_say(t,"Жрица",result(t,14))
		15:
			var watch:int=t.living.ending(t)
			if watch==0 and key in ["left","right"]:mirror=posmod(mirror+(1 if key=="right" else -1),8)
			if watch==2 and key=="tap":
				mirror=mini(2,mirror+1)
			if key in ["beam","porter","beat","reed","lift"]:
				if (watch<0 and key=="lift") or (watch==0 and key=="beam" and mirror==3) or (watch==1 and key=="porter") or (watch==2 and key=="beat" and mirror==2):
					entry=watch+2
					_say(t,"Служитель",result(t,15))
				else:
					if watch==2:mirror=0
					_say(t,"Служитель",hint(t))

func hint(t,detail:=false)->String:
	match chapter:
		12:
			if (lamp.found&2)==0:return "Набок, на девять часов. Теперь прояви парус." if detail else "У левого края проступит парус. Дай боковой свет и прояви."
			if (lamp.found&4)==0:return "Боковой свет на пять часов. Сдвиг +1. Прояви ладонь." if detail else "Свет внизу справа. Совмести края листов и прояви след."
			if (lamp.found&1)==0:return "Подними лампу к двум часам. Прояви печать." if detail else "Можно оставить копию. Ищи печать под верхним светом."
			return "Две подписи одной рукой. С копией можно вывести свидетеля."
		13:return ["Оттисни герб на глине.","Теперь переверни монету.","Прокатай ребро по сырой глине.","Прокол совпал."][coin]
		14:return "Чем исправили надпись? Ошибка даст писцу время стереть подпись."
		15:return ["Подними лист против света.","Поверни щит к третьей риске и поймай луч.","Кто откроет вторую створку?","Два коротких удара, затем один долгий."][t.living.ending(t)+1]
	return ""

func command(t,cmd:String)->bool:
	if not cmd.begins_with("ink24_"):return false
	var key:=cmd.trim_prefix("ink24_")
	if not t.g.has_save:return true
	if key=="file" and t.g.page=="trail_notes23" and t.progress(0)>=12:
		t.g.panel(FILE)
		return true
	if t.g.page==FILE and key in ["12","13","14","15"]:
		if can_return(t,key.to_int()):enter(t,key.to_int(),true)
		return true
	if t.g.page!=PAGE or chapter not in [12,13,14,15]:return true
	if not archive and (chapter!=t.index or t.kind!="meet" or not t.can_touch()):return true
	if key in ["ask","reply"]:_ask(t,int(key=="reply"))
	elif key=="record" and archive and solved(chapter):
		record|=1<<(chapter-12)
		t.g.panel(FILE)
	elif key in ["a","b"] and not archive and solved(chapter) and t.choice(chapter)<0:
		record|=1<<(chapter-12)
		t.commit_answer(int(key=="b"))
		return true
	elif not solved(chapter):_inspect(t,key)
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func draw(t,h):
	desk.draw(t,h,self)
