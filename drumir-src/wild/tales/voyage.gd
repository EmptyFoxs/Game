extends RefCounted

# Six independent lamps. The selected story controls navigation only.
# Keys use permanent hub IDs. Progress is separate from the city campaign.
const START=21
const LAST=26
const PILOT="naya"
const NAMES=["Последний канат","Шестерни отлива","Отражение","Цветок прибоя","Зуб на цепи","Фарватер"]
const ENDINGS=["","Большая вода","Тропа огней","Два сигнала"]
const STATIONS=[
	["naya",0,-3.15,5.96,"npc","Штурман Ная","herald"],
	["skiff",21,18,0,"npc","Боцман Эльс","gravekeeper"],
	["cargo",21,-18,0,"chest","Капитанский сейф",""],
	["prism_w",23,-18,0,"rune","Западная призма",""],
	["prism_e",23,18,0,"rune","Восточная призма",""],
	["bloom",24,0,18,"lamp","Лунная лилия",""],
	["dew",24,18,0,"rune","Солёный ключ",""]
]
const RACE_TIME=18.
# A log of landfalls, independent of accepting the lighthouse quest.
const MARKS=["Обшивка шхуны","Медные раструбы","Осколки линзы","Старый якорь","Чёрный очаг","Рваный невод","Коралловые ветви","Соляные иглы","Кости кита","Бухта каната"]
const LOG=[
	"У шхуны уцелела доска с выемкой под ставню.",
	"Раструбы у берега отвечают друг другу в тумане.",
	"В трещинах стекла виден луч Белого дозора.",
	"Каменные лапы якоря держат дно у южного берега.",
	"Угли пекаря до сих пор пахнут ржаным хлебом.",
	"Поплавки невода выстроились вдоль старой косы.",
	"В кораллах прячутся мальки цвета рябины.",
	"Вода уходит, оставляя на скалах иглы соли.",
	"В рёбрах кита поёт южный ветер.",
	"Мокрый канат тянется к затопленной причальной свае."
]
var soundings:=0
var recent:=-1
func found(i:int)->bool:return i>=0 and i<MARKS.size() and bool(soundings&(1<<i))
func record(i:int):
	if i<0 or i>=MARKS.size() or found(i):return
	soundings|=1<<i
	recent=i
func islets()->int:
	var total:=0
	for j in MARKS.size():total+=int(found(j))
	return total

# The three items on the northern shoals form a pilot signal. A defeated
# White Maw is a separate, permanent combat receipt (never granted here).
var echo:=0
const CHIMES=["horn_echo","lens_echo","board_echo"]
func pilot()->bool:return found(0) and found(1) and found(2)

var selected:=false
var started:=false
var route:=START
var lit_mask:=0
var rescue:=""
var wheels:=Vector2i(2,3)
var turns:=0
var prisms:=0
var garden:=0
var expiry:=0.
var hunt:=false
var outcome:=0

func locations()->Array:
	var rows:=STATIONS.duplicate()
	for i in range(START,LAST+1):
		rows.append([lamp(i),i,0,-7,"beacon","Маяк",""])
	return rows

func lamp(i:int)->String:return "beacon"+str(i)
func owns(key:String)->bool:
	if key.begins_with("beacon"):
		var i:=key.substr(6).to_int()
		return i>=START and i<=LAST and key==lamp(i)
	for row in STATIONS:
		if row[0]==key:return true
	return false
func lit(i:int)->bool:
	return i>=START and i<=LAST and bool(lit_mask & (1<<(i-START)))
func count()->int:
	var n:=0
	for i in range(START,LAST+1):
		if lit(i):n+=1
	return n
func unlocked(i:int)->bool:
	if not started or lit(i):return false
	if i==START:return true
	if i>START and i<LAST:return lit(START)
	return i==LAST and count()==5

func read_save(cfg):
	var r=cfg.get_value("beacons","voyage",{})
	if not r is Dictionary:return
	echo=0
	soundings=clampi(int(r.get("islets",0)),0,(1<<MARKS.size())-1)
	recent=int(r.get("recent",-1))
	if not found(recent):recent=-1
	selected=r.get("selected",false)==true
	started=r.get("started",false)==true
	if not started:return
	lit_mask=int(r.get("lit",0))&31
	if not lit(START):lit_mask=0
	if lit_mask==31:outcome=clampi(int(r.get("outcome",0)),0,3)
	if outcome!=0:lit_mask|=32
	if pilot() and lit(21):
		if lit(25):echo=4 if int(r.get("echo",0))==4 else 0
		else:echo=clampi(int(r.get("echo",0)),0,3)
	route=clampi(int(r.get("route",START)),START,LAST)
	if not unlocked(route):_next()
	rescue=r.get("rescue","") if r.get("rescue","") in ["skiff","cargo"] else ""
	hunt=r.get("hunt",false)==true and rescue=="skiff" and unlocked(LAST)
	var state=r.get("wheels")
	if state is Vector2i:wheels=state.clamp(Vector2i.ZERO,Vector2i(5,5))
	turns=clampi(int(r.get("turns",0)),0,6)
	prisms=int(r.get("prisms",0))&3
	garden=clampi(int(r.get("garden",0)),0,3)
	expiry=maxf(0.,float(r.get("expiry",0.)))
func write(cfg):
	cfg.set_value("beacons","voyage",{"selected":selected,"started":started,"route":route,
		"islets":soundings,"echo":echo,"recent":recent,"lit":lit_mask,"rescue":rescue,"wheels":wheels,"turns":turns,
		"prisms":prisms,"garden":garden,"expiry":expiry,"hunt":hunt,"outcome":outcome})

func active(key:String)->bool:
	match key:
		"naya":return true
		"skiff","cargo":return unlocked(21) and rescue==key
		"prism_w","prism_e":return unlocked(23) and (prisms & (1 if key=="prism_w" else 2))==0
		"bloom":return unlocked(24) and garden==1
		"dew":return unlocked(24) and garden==2
	return key.begins_with("beacon") # A tower never vanishes after being lit.

func _next():
	for i in range(START,LAST+1):
		if unlocked(i):
			route=i
			return
	route=LAST

func _key()->String:
	if not started or outcome!=0:return PILOT
	match route:
		21:if rescue!="":return rescue
		23:
			if (prisms&1)==0:return "prism_w"
			if (prisms&2)==0:return "prism_e"
		24:
			if garden==1:return "bloom"
			if garden==2:return "dew"
	return lamp(route)

func target(t)->Variant:
	if outcome!=0:return null
	if ((route==25 and not pilot()) or (route==26 and hunt)) and not t.w.packs.guardian_defeated(route):
		return t.w.packs.lair(route)
	return t.point(_key())

func label()->String:
	if not started:return "Пропавший караван"
	return ENDINGS[outcome] if outcome else NAMES[route-START]

func brief(t)->String:
	if not started:return "Найди штурмана Наю"
	if outcome:return ENDINGS[outcome]
	match route:
		21:
			if rescue=="skiff":return "Вытащи боцмана"
			if rescue=="cargo":return "Подними сейф"
		22:return "Настрой шестерни"
		23:if prisms!=3:return "Собери призмы  ·  %d/2"%int(prisms!=0)
		24:
			if garden==1:return "Сорви лунную лилию"
			if garden==2:return "К ключу  ·  %d с"%maxi(0,ceili(expiry-t.w.travel_time))
		25:
			if not t.w.packs.guardian_defeated(25):return "Дай сигнал у маяка" if pilot() else "Белая пасть или три отмели"
		26:return "Добудь Сердце кальдеры" if hunt else "Выбери путь каравана"
	return "Зажги маяк  ·  %d/6"%count()

func detail(t)->String:
	if not started:return "Штурман Ная ищет команду для похода к шести маякам."
	if outcome:return "Караван пришёл в порт. Ная ждёт у ворот Ясного города."
	match route:
		21:
			if rescue=="skiff":return "На востоке причала держится за борт боцман. Брось ему конец."
			if rescue=="cargo":return "К западу от маяка подними капитанский сейф с отмели."
			return "Осмотри первый маяк. У причала терпит бедствие шлюпка."
		22:return "Установи обе стрелки на верхнюю отметку медного циферблата."
		23:
			if prisms==3:return "Сложи обе призмы в фонаре. Вспомни цвета на солнце."
			return "Сними призмы на западе и востоке. Порядок любой."
		24:return ["Спроси садовника, почему в башне вместо фитиля корни.","Лилия растёт к югу от башни. Сорви её, когда будешь готов.","За 18 секунд донеси цветок до солёного ключа на востоке.","Вернись к маяку с распустившейся лилией."][garden]
		25:
			if t.w.packs.guardian_defeated(25):return "Сломай цепь на маяке клыком хранителя."
			if pilot():return "Смотритель Белого дозора узнает по твоей лоции старый сигнал. Подай его у маяка."
			return "Добудь клык в логове или открой на карте лоцию и найди розы 1, 2 и 3 у северных островков."
		_:return "Победи хранителя Чёрного мыса и отнеси Эльсу второй огонь." if hunt else "Подними линзу у Чёрного мыса. Пятый огонь указал два пути."

func tick(t):
	if garden!=2 or lit(24) or t.w.travel_time<expiry:return
	garden=1
	t._stamp(t.w.waypoint==t.point("dew"))
	t.g.note("Лилия закрылась. На юге распустилась новая",3.)

func guardian_down(t,i:int):
	if i<START or i>LAST:return
	# The encounter code stores the defeat and commits both rewards together.
	if outcome in [1,3]:t.g.town.data.silver+=24
	if outcome in [2,3]:t.g.gear.add_pearl(1)
	if i==26:hunt=false
	if route==i and selected and t.w.waypoint==t.w.packs.lair(i):
		t.w.waypoint=null
	t.revision+=1

func _light(t,i:int):
	if not unlocked(i):return
	lit_mask|=1<<(i-START)
	t.g.emit_event("beacon",i)
	_next()
	t.g.gear.add_pearl(3 if i==LAST else 1)
	t.g.ring(t.point(lamp(i)),2.8,Color("79f6fc"),.9)
	var silver:=95 if i==21 and rescue=="cargo" else (110 if i==LAST else 24)
	var line:="Огни %d/6  ·  Жемчуг ×1"%count() if i!=LAST else "Шесть огней  ·  Жемчуг ×3"
	t._award(240+115*(i-START),silver,[1,1,0,1,1,0],line)
	if i==LAST:t._open("naya")

func choose(t,id:String):
	if t.here=="log":
		route=id.substr(4).to_int()
		t._stamp()
		t.back()
		return
	selected=true
	if t.here!=PILOT:route=t.zones[t.here]
	match id:
		"accept":
			started=true
			t._award(90,8,[0,2,0,1,0,0],"Ная дала карту отмелей")
		"resume":
			t.back()
			t._stamp()
		"skiff","cargo":
			rescue=id
			t.back()
			t._stamp()
			t.g.note(brief(t),2.5)
		"pull":_light(t,21)
		"gear_a","gear_b","reset":
			if id=="reset":wheels=Vector2i(2,3)
			else:
				var move:=Vector2i(1,2) if id=="gear_a" else Vector2i(2,-1)
				wheels=Vector2i(posmod(wheels.x+move.x,6),posmod(wheels.y+move.y,6))
				turns=mini(turns+1,6)
			if wheels==Vector2i.ZERO:
				_light(t,22)
				return
			t.hint="Сбрось стрелки, дважды поверни латунь, затем медь" if turns>=6 else "Обе стрелки должны смотреть вверх"
			t.g.sound.play("rune")
			t._stamp()
		"prism":
			prisms|=1 if t.here=="prism_w" else 2
			t.back()
			t._stamp()
			t.g.sound.play("signal")
			t.g.note("Обе призмы у тебя. Вернись к башне" if prisms==3 else "Найди вторую призму")
		"green":_light(t,23)
		"purple","orange":
			t.hint="Туман густеет. Смешай синюю и жёлтую краски"
			t.g.sound.play("heavy")
		"garden","pluck","water":
			garden+=1
			if garden==2:expiry=t.w.travel_time+RACE_TIME
			t.back()
			t._stamp()
			t.g.note(brief(t))
		"flower":_light(t,24)
		"fang":
			echo=0
			_light(t,25)
		"echo":
			echo=1
			t._stamp()
		"horn_echo","lens_echo","board_echo":
			if id!=CHIMES[echo-1]:
				echo=1
				t.hint="Караул не ответил. Начни со звука над водой."
				t.g.sound.play("heavy")
			else:
				echo+=1
				if echo==4:
					_light(t,25)
					return
				t.hint="На льду проступил след. Теперь укажи путь." if echo==2 else "Зверь повернул к морю. Закрепи ставню."
				t.g.sound.play("signal")
			t._stamp()
		"hunt":
			hunt=true
			t.back()
			t._stamp()
			t.g.note("Логово отмечено на карте",2.5)
		"fleet","boats","both":
			hunt=false
			outcome=["","fleet","boats","both"].find(id)
			_light(t,26)

func ocean_page(t)->bool:
	return selected if t.here=="log" else owns(t.here)

func subtitle(t)->String:
	if t.here=="log":return "ОГНИ   %d / 6      ·      МАЛЫЕ ОСТРОВА   %d / 10"%[count(),islets()]
	if t.here=="naya":return "ЯСНЫЙ ГОРОД    /    ШТУРМАН НАЯ" if not outcome else "ПОСЛЕСЛОВИЕ    /    ПИСЬМО НАИ"
	return t.land(t.here).to_upper()+"    /    ШЕСТЬ МАЯКОВ"

func head(t)->String:
	match t.here:
		"log":return "Шесть маяков"
		"naya":return ENDINGS[outcome] if outcome else "Корабль в бутылке"
		"skiff":return "Голос из воды"
		"cargo":return "Плата за груз"
		"prism_w","prism_e":return "След на ладони"
		"bloom":return "Руки в пыльце"
		"dew":return "Первый лепесток"
	return NAMES[t.zones[t.here]-START]

func ending()->String:
	match outcome:
		1:return "«В гавань вошли все три сухогруза. На первом стояла сестра. В лавке снова есть мука, но по ночам я всё ещё считаю огоньки лодок за рифом». За каждого хранителя островов купцы платят ещё 24 серебра."
		2:return "«Лодки пришли до рассвета. На них целая школа и учитель со своей доской. Сестра осталась на рейде с грузом. Мы видим её парус». Ловцы дарят жемчужину за каждого хранителя островов."
		3:return "«Я узнала руку Эльса. Две вспышки, пауза. Мы вывели грузовые суда по глубокому фарватеру, а лодки провели мимо рифов. Сестра уже дома». За каждого хранителя островов ты получаешь ещё 24 серебра и жемчужину."
	return ""

func text(t)->String:
	match t.here:
		"log":
			var survey:String="\n\nПоследняя отметка  ·  "+MARKS[recent] if recent>=0 else "\n\nНа малых островах ищи розу ветров у кромки воды."
			if outcome:return ending()+survey
			var desc:String=label()+"\n"+detail(t)+"\n\nМесто   ·   "+t.w.hub_name(route if started else 0)
			if unlocked(22) or unlocked(23) or unlocked(24) or unlocked(25):
				desc+="\nВыбирай любой из оставшихся огней."
			return desc+survey
		"naya":
			if outcome:return ending()
			if started:return "«Из тумана уже видно %d из шести огней. Я держу сигнальную ракету наготове».\n\n"%count()+detail(t)
			return "Ная показывает маленький корабль под стеклом. На парусе свежая соль.\n\n«Эту бутылку я оставила на борту у сестры. Вчера море вернуло её одну. Три судна с мукой и рыбацкие семьи застряли у рифов. Пойдём за ними?»"
		"skiff":return "«Бросай канат! Я семь лет служил на Чёрном мысу. У башни два глаза. Если добудешь сердце кальдеры, я открою второй».\n\nЭльс держит над водой сухой фитиль."
		"cargo":return "В сейфе запасной фитиль и кошель с гербом судовладельца. Когда ты оборачиваешься, на месте шлюпки плавают щепки."
		"prism_w":return "На ладони вспыхивает синяя полоска. Пигмент с западной призмы смывается дождём. Запомни цвет."
		"prism_e":return "На ладони остаётся жёлтая краска от восточной призмы. Потри пальцы, и с них посыплется золотая пыль."
		"bloom":return "Как только стебель оторвётся от корня, начнётся отсчёт. У тебя 18 секунд до ключа на востоке. Не успеешь — здесь вырастет новая лилия."
		"dew":return "Капля солёной воды попадает на лепесток. Под кожицей стебля бежит серебряная искра. Теперь цветок не погаснет."
	var i:int=t.zones[t.here]
	if i==25 and echo==4:return "Белая пасть обошла бухту стороной. На месте звеньев ветер перебирает медные трубки. Смотритель научил детей встречать корабли тем же напевом."
	if lit(i):return "На стене башни высечено число спасённых кораблей. Рядом появилась новая зарубка.\n\n"+(ending() if outcome else detail(t))
	if not started:return "На двери записка для штурмана Наи. Найди её в Ясном городе у арки и узнай, почему погасли маяки."
	if not unlocked(i):return "Фонарь холодный. "+("Для последнего огня нужны все пять остальных." if lit(21) else "Сигнал должен прийти с Пенного причала.")+"\n\n"+detail(t)
	match i:
		21:
			if rescue!="":return detail(t)
			return "На востоке боцман держится за перевёрнутую шлюпку. На западной отмели уходит под воду капитанский сейф. У тебя один канат.\n\nВыбери, кому его бросить. Прилив унесёт другое."
		22:return "Связанные стрелки ходят по кругу из шести делений. Совмести их вверху, на нуле. Латунь и медь двигают обе стрелки сразу."
		23:
			if prisms!=3:return "Фонарь разбит на две части. Осмотри призмы с двух сторон острова. Чтобы закрасить трещину, надо смешать пигменты с обеих."
			return "На стекле осталась полоска синей краски с запада и жёлтой с востока. Какой краской закроешь трещину на стыке?"
		24:
			if garden==0:return "Садовник поливает корни под лестницей. «У нас огонь цветёт раз в год. Отнеси лилию с юга к солёному ключу на востоке, и она прогорит до следующей весны»."
			return ["","Сорви лилию к югу от площади.","Беги к солёному ключу на востоке.","Ты ставишь цветок в чашу. Всё вокруг заливает жемчужный свет."][garden]
		25:
			if t.w.packs.guardian_defeated(25):return "Ты вставляешь клык Белой пасти между звеньями. Мороз пробегает по цепи, железо хрустит. Ещё один нажим, и пламя вырвется наружу."
			if echo>0:
				return "«Их было трое. Слепой звал из тумана, немой показывал путь лучом, плотник подпирал ставню. В этом порядке».\n\n"+["","Смотритель ждёт первого знака.","Вдали прозвучал ответ. Рядом с лодкой блестят глаза.","Зверь идёт вслед за бликом. Створка ползёт вниз!"][echo]
			if pilot():return "«Вот стёртые знаки из лоции отца! Он умел увести зверя за рифы. Помоги мне повторить сигнал, и я сниму цепи с огня».\n\nСмотритель протягивает медную трубу, линзу и доску."
			return "«Цепь накинули мы. Белая пасть идёт на свет. Если знаешь старый сигнал, я сам открою ставни».\n\nДобудь клык в логове или открой на карте лоцию и найди розы 1, 2 и 3."
		_:
			var note:="Боцман мог бы открыть второй фонарь, но шлюпка ушла под воду."
			if rescue=="skiff":note="Эльс уже в башне. Для второго фонаря добудь Сердце кальдеры в логове на мысе." if not t.w.packs.guardian_defeated(26) else "Эльс вставил Сердце кальдеры во второй фонарь. Теперь можно спасти всех."
			return "Лучи расходятся. Глубиной пройдут суда с мукой, отмелью — семьи на лодках. Выбор останется навсегда.\n\n"+note

func choices(t)->Array:
	match t.here:
		"log":
			var list:=[]
			if lit(START) and not unlocked(LAST):
				for i in range(22,26):
					if unlocked(i):list.append(["port"+str(i),t.w.hub_name(i),"Ур. %d  ·  "%t.w.level(i)+NAMES[i-START]])
			return list
		"naya":
			if outcome:return []
			return [["resume","Продолжить поиски",t.w.hub_name(route)]] if started else [["accept","Взять лоцию","К Пенному причалу  ·  Ур. 4"]]
		"skiff":return [["pull","Бросить канат","Спасти Эльса и зажечь маяк"]]
		"cargo":return [["pull","Поднять сейф","95 серебра и первый огонь"]]
		"prism_w","prism_e":return [["prism","Снять призму","Сохранить для фонаря"]]
		"bloom":return [["pluck","Сорвать лилию","18 секунд до ключа"]]
		"dew":return [["water","Напоить лилию","Ограничение времени снято"]]
	var i:int=t.zones[t.here]
	if not unlocked(i):return []
	match i:
		21:
			if rescue!="":return [["resume","Взять след",t.w.hub_name(i)]]
			return [["skiff","Выбрать восток","Спасти боцмана  ·  второй фонарь"],["cargo","Выбрать запад","Спасти сейф  ·  95 серебра"]]
		22:return [["gear_a","Латунь","Внешняя +1   ·   внутренняя +2"],["gear_b","Медь","Внешняя +2   ·   внутренняя −1"],["reset","Сбросить стрелки","Начать с отметок 2 и 3"]]
		23:
			if prisms==3:return [["orange","Оранжевой",""],["green","Зелёной",""],["purple","Фиолетовой",""]]
		24:
			if garden==0:return [["garden","Найти цветок","К югу от площади"]]
			if garden==3:return [["flower","Посадить лилию","Зажечь маяк"]]
		25:
			if t.w.packs.guardian_defeated(25):return [["fang","Разбить цепь","Зажечь маяк"]]
			if echo>0:return [["lens_echo","Поймать блик","Поднять линзу"],["board_echo","Вставить упор","Подложить доску"],["horn_echo","Дать гудок","Подуть в раструб"]]
			if pilot():return [["echo","Сигнал лоцманов","Отвести зверя за рифы"],["resume","Вернуться позже","Можно добыть клык в логове"]]
		26:
			var choices_list:=[["fleet","Провести суда","За хранителя  ·  24 серебра"],["boats","Вывести лодки","За хранителя  ·  жемчужина"]]
			if rescue=="skiff":
				if t.w.packs.guardian_defeated(26):choices_list.append(["both","Позвать Эльса","Оба пути и обе награды"])
				else:choices_list.append(["hunt","Найти хранителя","Открыть второй фонарь"])
			return choices_list
	return [["resume","Взять след",t.w.hub_name(i)]]
