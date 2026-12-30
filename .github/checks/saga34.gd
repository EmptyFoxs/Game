extends SceneTree
## Generate a readable inventory without losing manually attached evidence.
const V=preload("res://saga/volumes.gd")
const Saga=preload("res://saga/saga.gd")
const Geo=preload("res://wild/geo.gd")
const Trials=preload("res://saga/ordeals.gd")
const DOCUMENT="../docs/drumir-0.34/Saga34.md"
const PROJECTS=[
	"На пути к Грыму сверять сколы двух жетонов под боковым светом. При неверном совпадении свидетель у ворот вспоминает иной путь. Дать исправить ошибку личной встречей.",
	"На подходах к замку Котов вести пленного в тени настоящих патрулей. Вместо лишнего сбора дать возможность обменять знак отряда на проход. Проверить, кто встречает героя у ворот.",
	"У святилища отмечать, какая нить шевелится при каждом шаге пленника. Одну опору разрешить разрубить, другую укрепить. От выбора зависит путь назад и свидетель у жреца.",
	"В Инферно переносить пламя между жаровнями, прикрывая его щитом от порывов. Освобождённые души помогают удержать одну дверь. Дать возможность вернуться за пропущенной душой.",
	"У Первохрама сравнить печати двух противоречивых приказов с клеймами настоящей обозной артели. Отправка подкрепления меняет уцелевшую стену и доступный проход после боя.",
	"На затопленном берегу Фронтира отыскать людей по течению и следам на отмели. Зацепить оборванный канат лодкой, затем провести людей через безопасный фарватер.",
	"У порталов собрать разлученные семьи по жетонам и родственным рассказам. Дать пройти с последней группой или вернуться за отставшими. Сверить состав лагеря с решением Миры.",
	"У Древа осмотреть ветви с двух высот и направить отражённый свет на живую почку. После возвращения выросшая ветвь открывает путь спутнику.",
	"По дороге из Нулевого яруса вытянуть нить через выбранные опоры. Позывной спутника меняет натяжение и указывает обрыв. В Чертогах показать тех, кто по ней вернулся."
]
var saga:=Saga.new()
var notes:={}
var output:=PackedStringArray()
var accepted:=0
var errors:=PackedStringArray()

func count_key(d:Dictionary,key:String):
	d[key]=d.get(key,0)+1

func totals(d:Dictionary)->String:
	var keys:=d.keys()
	keys.sort()
	var parts:=PackedStringArray()
	for k in keys:parts.append("`%s` × %d"%[k,d[k]])
	return ", ".join(parts)

func safe(value:String)->String:
	return value.replace("|","&#124;").replace("\n"," ")

func name_of(goal:Array)->String:
	var action:=saga.destination()
	if goal[0]=="meet":action="Встреча"
	if goal[0]=="dungeon":action+=" · ярус 1"
	if goal[0] in ["gather","kill"]:action+=" × %d"%(goal[3] if goal.size()==4 else 1)
	return safe(action)

func inventory():
	var goals:={}
	var trials:={}
	var leads:={}
	var runtime:={}
	var legacy:=0
	var sections:=PackedStringArray()
	for b in V.TITLES.size():
		var local:={}
		var scenes:={}
		var more:={}
		var pairs:={}
		var first_pair:={}
		var rows:=PackedStringArray()
		var book=load("res://chapters/book%d.gd"%(b+1))
		var extra:=0
		for j in V.STEPS:
			var i:=b*V.STEPS+j
			var record:Array=V.CHAPTERS[i]
			var original:=V.ORIGINAL.find(j)
			if original>=0:
				if record!=V.LEGACY[legacy] or V.expanded(legacy)!=i:errors.append("LEGACY "+str(i))
				legacy+=1
			else:
				if book.MISSIONS[extra]!=record:errors.append("MISSIONS "+str(i))
				extra+=1
			var lead:=saga.lead(i)
			if lead.size()!=5 or lead!=book.TRAILS[j]:errors.append("TRAILS "+str(i))
			var goal:=saga.goal()
			if goal!=record[3] or saga.current()!=i:errors.append("goal "+str(i))
			var main:=name_of(goal)
			var encounter:String=record[4][0]
			var direct:String=saga.encounter()[0]
			var scene:String="`"+encounter+"`"
			if direct!=encounter:scene+=" → "+(Trials.TITLES[b] if direct=="ordeal" else direct)
			var flags:=PackedStringArray()
			if V.SCOUT.has(i):flags.append("Р")
			if Saga.PATHS.has(i):flags.append("О")
			if Saga.DEEDS.has(i):flags.append("П")
			if not flags.is_empty():scene+=" · "+"/".join(flags)
			saga.tracing=true
			var trace:=saga.trace_goal(i)
			if saga.goal()!=trace or trace[1]!=goal[1]:errors.append("trace "+str(i))
			var variant:=name_of(trace)
			saga.tracing=false
			saga.answers.append(0 if encounter=="vow" else -1)
			count_key(goals,goal[0])
			count_key(local,goal[0])
			count_key(trials,encounter)
			count_key(scenes,encounter)
			count_key(runtime,direct)
			count_key(leads,lead[0])
			count_key(more,lead[0])
			var pair:String=goal[0]+" + "+encounter
			count_key(pairs,pair)
			if not first_pair.has(pair):first_pair[pair]=[]
			first_pair[pair].append("%03d"%i)
			match i:
				74:
					scene="Подпорка и проба резьбы · П"
					variant="Очистить резьбу и снять винт"
				75:
					main="Обычный ярус 1"
					scene="Положение тени и путь к метке · О"
					variant="Дорога · Осмотреть жаровню и дыхало"
				76:
					variant="Сверить прорезь и снять оттиск в замке"
				77:
					main="Обычный ярус 1"
					scene="Осмотреть два ископаемых и выбрать место для ширмы"
				78:
					main="Победить хранителя и подготовить кладку"
				79:
					main="Рынок · Два прилавка и упаковка"
					variant="Дом · Сверить две метки на ручке кувшина"
				80:
					main="Четыре ладони и доска у арки"
				81:
					main="Щиты у воды, зарубка и зеркало на площади"
					scene="Сопоставить два строя и прочитать знаки"
				82:
					main="Встреча у выбранной лестницы"
					variant="Замок · Перевернуть указ и сверить дату"
				83:
					main="Ярус 1 · Мягкое ложе и основание"
					variant="Кузница · Подогнать крышку люльки"
				84:
					main="Колодец · Штифт, стойка и два бурдюка"
					variant="Рынок · Сверить горлышко и карту"
				85:
					main="Оборона · Два укрытия и бой за знамя"
					variant="Дорога · Осмотреть две циновки"
				86:
					main="Площадь · Сопоставить панцирь и осколок"
					variant="У стража · Испытать шов у запястья"
				87:
					main="Площадь · Колья и проход вдоль ступеней"
					variant="Ярус 1 · Расчистить два кольца засова и найти нужное"
				88:
					main="Дорога · Отбить атаку у носилок или на тропе с белой нитью"
					variant="Храм · Проверить дрожание и подложить войлок или натянуть канат"
				89:
					main="Ярус 1 · Проверить штифт и пластину, закрепить осколок"
					scene="Переговоры у Сердца · О/П"
					variant="Площадь · Сверить нить и зарубку на древке"
				90:
					main="Дорога · Сравнить разлом у подпорки и пробу в отвале"
					variant="Кузница · Осмотреть головку, подобрать рукоять или клин"
				91:
					variant="Храм · Смочить глину, выбрать направление валика и снять форму"
				92:
					main="Кузница · Примерить слепок и переставить упор"
					scene="Пробный удар возле формы"
					variant="Ярус 1 · Чаша, контакт с молотом и крошка"
				93:
					main="Сад · Осмотреть вымытую ямку и проём"
					variant="Храм · Проверить грунт и выбрать полив или сток"
				94:
					variant="Замок · Сверить печать с садовым знаком и заверить пропуск"
				95:
					main="Дорога · Отбить дозор на стороне носилок или у моста"
					variant="Ярус 1 · Прочесть узлы, разгрузить ремень или крюк"
				96:
					main="Осада · Позвать клин к проходу или укрепить ворота"
					variant="Город · Сверить два штандарта с показаниями дежурных"
				97:
					main="Замок · Открыть заслонку и показать защиту Кремню"
					variant="Ярус 1 · Найти метку под воском и вырезать запись"
				98:
					variant="Город · Проверить лён и клапан на двух стойках"
				99:
					main="Дорога · Снять мерку с балки и ушка на двух берегах тропы"
					variant="Кузница · Приложить скобу и поставить привязь или трос"
				100:
					main="Ярус 1 · Осмотреть штифт, тягу и закрепить первый пролёт"
					scene="Переход по арке · О/П"
					variant="Город · Сверить тень и отражение с двух сторон"
				101:
					main="Ярус 1 · Осмотреть паз и освободить разведчика"
					scene="Выход разведчиков"
					variant="Ярус 1 · Сравнить отклик колокольчиков"
				102:
					main="Осмотреть пыль и следы у стены, подвести отряд к источнику"
					scene="Два пути и карта Андрея"
					variant="Ярус 1 · Проверить жилы, настроить отвод и открыть затвор"
				103:
					main="Поговорить об отводе или обходе и передать показания"
					variant="Осмотреть водосток и столб, соединить отметки и передать карту"
				104:
					main="Ярус 1 · Сундук или боковой лаз, развести голоса в трубках"
					scene="Выслушать Зену и решить судьбу трубки"
					variant="Разные дозоры на восточной и западной дороге к Цитадели"
				105:
					main="Осмотреть два стекла на площади"
					scene="`vow` · Имя или координаты"
					variant="Храм · Отделить имя или приказ"
				106:
					main="Восточный откос или западный заслон"
					scene="`read` · Позвать Лаита"
					variant="Ярус 1 · Осмотреть швы и примерить маску"
				107:
					main="Выслушать Андрея о носилках или связном"
					variant="Замок · Сверить оттиски и добавить условие к договору"
				108:
					main="Штурм · Провести лекарей или передать общий сигнал"
					variant="Ярус 1 · Осмотреть лаз и поставить подкладку или скобу"
				109:
					main="Замок · Осмотреть обе части и договориться об обмене"
					variant="Кузница · Сравнить отклик и решить, как хранить комплект"
				110:
					variant="Найти курьера, выслушать его или сменить пароль сети"
				111:
					main="Сверить список и ярлык у телеги, передать подсчёт Клопу"
					variant="Рынок · Сверить кухни и оставить заказ или отметку для караула"
				112:
					main="Замок · Сверить проход и заставы, распределить магов"
					variant="Храм · Выслушать двух посланцев и передать один пропуск"
				113:
					variant="Дом · Сверить журнал и записку, дать семье поговорить или сохранить имя"
				114:
					main="Ярус 1 · Осмотреть срез затвора, сверить паз или кольцо"
					scene="Передать зарисовку Стасу"
					variant="Площадь · Сверить ступень и перемычку, оградить проход или оставить стрелку"
				115:
					main="Подвал · Сверить цепь и камень, нанести отметку"
					scene="Показать исправленный снимок Оркусу"
					variant="Ярус 1 · Сравнить край снимка с петлёй и снять оттиск"
				116:
					main="Ярус 1 · Осмотреть прорезь и снять фиксатор футляра"
					variant="Храм · Сверить пробу, заверить письмо или пропуск"
				117:
					main="Дорога · Северные носилки или западный дозор"
					scene="Дать знать Младкору"
					variant="Ярус 1 · Подпереть стойку или стянуть проушины"
				118:
					main="Последний ярус · Победить хранителя, проверить кольцо и найти действующий канал"
					scene="Принять ответ Лаита"
				119:
					main="Ярус 1 · Осмотреть стекло и вывести пленницу через проход или окно"
					scene="Выслушать Лаита и решить судьбу грани"
				120:
					main="Храм · Проверить часы и бирки перед открытием ворот"
					variant="Дом · Проверить плащ и подголовник, подготовить постель или укрыть носилки"
				121:
					variant="Храм · Сравнить холодный и тёплый края чаши, оставить крошку или пробу"
				122:
					main="Ярус 1 · Сравнить чернила и воск трёх пакетов"
					scene="Забрать защитный свиток"
				123:
					main="Ярус 1 · Разобрать обруч и кран, открыть проход за бочкой"
					scene="Отдать кофе Бэрримору"
					variant="Рынок · Сравнить зёрна и перевязь, укрыть мешок или отметить покупателя"
				124:
					main="Парапет · Подать знак связному или помочь мастеру, удержать крепость"
					scene="Доложить о стене"
					variant="Ярус 1 · Осмотреть оправу, повернуть линзу к дороге или обозу"
				125:
					main="Замок · Посчитать подводы и сверить бочки"
					variant="Кузница · Проверить втулку и шплинты, укрепить одну повозку"
				126:
					main="Подвал · Сверить ведомость пуска и запас куполов"
					variant="Ярус 1 · Испытать оболочку и выбрать перевязочную или купол"
				127:
					variant="Площадь · Сравнить след и край тени, выбрать навес или часовых"
				128:
					main="Открытая дорога · Осмотреть холодную и медную жилы"
					variant="Ярус 1 · Осмотреть трещину, подпереть породу или снять оттиск"
				129:
					main="Последний ярус · Победить хранителя и снять скобу Гумунгуса"
					scene="Подойти к Гумунгусу"
					variant="Открытая дорога · Найти мёд в ивовом дупле и у россыпи"
				130:
					main="Ярус 1 · Сравнить два отзвука и проверить опору"
					scene="Передать услышанное"
					variant="Ярус 1 · Сравнить стрелки и удары, оставить сигнал или запись"
				131:
					main="Ярус 1 · Выслушать привод и ответить ритмом"
					scene="Доложить Приблуде"
				132:
					main="Храм · Проверить трещину и платформу, выбрать путь отряда"
					scene="Вывести отряд из Очага"
					variant="Площадь · Осмотреть уголёк и голема, выбрать плиту или нижний ход"
				133:
					main="Ярус 1 · Проверить ключ голема и отозвать приказ"
					scene="Позвать Василька"
					variant="Кузница · Разгрузить тиски и проверить запасной ключ"
				134:
					variant="Замок · Развести тени у цепи или клейма"
				135:
					main="Кузница · Поднять заслонку и подобрать плечо тяги"
					scene="Мехи в доме или муфта в подвале · О/П"
					variant="Рынок · Отделить воду и смазать клеть или сустав"
				136:
					main="Площадь · Найти порез в воске или починить перевязь"
					scene="Принять клятву или пропустить посла"
					variant="Храм · Разоружить свиту и отделить спрятанный нож"
				137:
					main="Дорога · Отвести залп знаменем или разбить засаду"
					scene="Передать Руате стрелу с донесением"
					variant="Колчан · Распустить восьмёрку и спасти шёлк или приказ"
				138:
					main="Таверна · Отпереть парные защёлки или снять слепок"
					scene="Вывести ученика или проследить за сменой"
					variant="Площадь · Выслушать ученика с глашатаем или наедине"
				139:
					main="Осада · Раскрыть купол или перехватить камень"
					scene="Отчёт Дурину по исходу обстрела"
					variant="За воротами · Забить опоры с двух краёв или размыть откос"
				140:
					main="Северная стена · Обвести нить или выманить ткача за стену"
					scene="Отчёт Руате о дозорных или ткаче"
					variant="Подземелье · Уравновесить коромысло для носилок или бойницы"
				141:
					main="Выслушать Павшего у стены"
					scene="Разговор о раненом часовом"
					variant="Дом · Провести раненого на плече или найти две опоры для костыля"
			var prefix:="| %03d | **%s** · %s | %s · %s | %s | %s · %s |"%[i,safe(record[0]),safe(record[1]),Geo.NAMES[goal[1]],main,scene,safe(lead[1]),variant]
			var state:="[○](#подтверждения)"
			if notes.has(i):
				var prior:String=notes[i]
				if not prior.begins_with(prefix):
					errors.append("review changed evidence for "+str(i))
				else:
					state=prior.substr(prefix.length()).trim_suffix("|").strip_edges()
					var marker:=state.left(4)
					if marker not in ["[◐](","[✓](","[↺]("] or not state.ends_with(")") or state.length()<6 or state[4]=="#":
						errors.append("missing proof link for "+str(i))
					elif marker=="[✓](":accepted+=1
			rows.append(prefix+" "+state+" |")
		if extra!=book.MISSIONS.size() or V.STEPS!=book.TRAILS.size():errors.append("book "+str(b))
		var repeated:={}
		var peak:=""
		for k in pairs:
			if pairs[k]>1:
				repeated[k]=pairs[k]
				if peak=="" or pairs[k]>pairs[peak]:peak=k
		sections.append("## %s · %s\n\n[%s](../../drumir-src/chapters/book%d.gd) · %d исходных и %d дополнительных поручения.\n"%[V.ROMAN[b],V.TITLES[b],V.TAGS[b],b+1,V.ORIGINAL.size(),extra])
		sections.append("**Основные цели.** "+totals(local)+".\n")
		sections.append("**Базовые сцены.** "+totals(scenes)+".\n")
		sections.append("**Вторые следы.** "+totals(more)+".\n")
		sections.append("**Повторяющиеся пары цели и сцены.** "+(totals(repeated) if not repeated.is_empty() else "Совпадений нет")+".\n")
		if peak!="":sections.append("Для первого сравнения взять группу `%s` с ID %s. Пройти два соседних в этой группе поручения, сверить фактические действия и проверить, меняется ли способ решения после выбора."%[peak,", ".join(first_pair[peak])]+"\n")
		sections.append("**Предложение для 0.34.** "+PROJECTS[b]+"\n")
		sections.append("| ID | Поручение · собеседник | Регион · цель | Сцена | Второй след · действие | Проверка |")
		sections.append("|---|---|---|---|---|---|")
		sections.append_array(rows)
		sections.append("")
	if legacy!=V.LEGACY.size() or saga.answers.size()!=270:errors.append("expected 270 missions")
	output.append("# 0.34 · Сага в девяти книгах\n")
	output.append("[Общий план](World34.md) · [Районы](Coverage34.md) · [Исходный порядок](../../drumir-src/saga/volumes.gd) · [Игровая логика](../../drumir-src/saga/saga.gd) · [Проверка](../../.github/checks/saga34.gd)\n")
	output.append("**Подтверждено %d из 270.** В каждой книге 30 поручений. В CHAPTERS объединены %d исходные записи LEGACY и %d дополнительных записей MISSIONS из книг. У каждой свой второй след TRAILS. Он не прибавляет ещё одно поручение к итогу. ID начинается с нуля и следует порядку сохранений. Сорок восемь глав кампании учитываются отдельно.\n"%[accepted,legacy,270-legacy])
	output.append("## Где искать повторы\n")
	output.append("- Цели основного пути. "+totals(goals)+".")
	output.append("- Сцены из таблицы CHAPTERS. "+totals(trials)+".")
	output.append("- Виды вторых следов по исходным ключам. "+totals(leads)+".")
	output.append("- Сцены, которые выбирает encounter() при прямом пути с первым вариантом в развилках vow, без разведки, клятв и старых испытаний. "+totals(runtime)+".\n")
	output.append("Ключи основных целей. `room` — здание, `meet` — встреча, `landmark` — памятное место, `city` — вход в город, `dungeon` — спуск, `secret` — решётка, `chest` — сундук, `boss` — хранитель, `gather` — сбор, `kill` — бой, `siege` — осада. Разные цели в одном регионе не требуют переноса героя.\n")
	output.append("Повторы подсчитаны по ключам до запуска. Пара учитывает тип цели и исходный тип сцены, независимо от места и текста. Даже разные здания входят в один тип `room`. Стрелка показывает замену в образце прямого пути. В частности, `lights` и `bridge` могут уступить место [испытанию книги](../../drumir-src/saga/ordeals.gd). Ни встреча, ни сбор, ни наличие испытания сами по себе не подтверждают переработку.\n")
	output.append("Возможные ответвления отмечены буквами. Р — разведка (%d), О — [обещание](../../drumir-src/chapters/promises.gd) (%d), П — дополнительный поступок (%d). В прохождении выбор, поддержка спутников и история героя влияют на путь, число целей и вариант испытания. В таблицах указано базовое количество до помощи. Второй след ведёт в том же регионе к отдельному действию и решению в пользу жителей или дозора.\n"%[V.SCOUT.size(),Saga.PATHS.size(),Saga.DEEDS.size()])
	output.append("## Подтверждения\n")
	output.append("○ открыто · ◐ в работе · ✓ проверено · ↺ повторная проверка. В последнем столбце заменить ссылку на этот раздел ссылкой на сохранённый отчёт о конкретном поручении и меткой состояния. Для ✓ нужны ревизия, стартовое состояние, путь игровым вводом без телепортации, основное действие, второй след, оба решения в отдельных прохождениях, возврат после загрузки, последствия и отсутствие повторной награды. Приложить кадры с интерфейсом телефона. При регрессии оставить ссылку, поменяв знак на ↺.\n")
	output.append("Пересобрать из корня проекта командой `godot --headless --path drumir-src --script \"$PWD/.github/checks/saga34.gd\" -- --write`. Без параметра записи проводится сверка. Ссылки на отчёты сохраняются. При изменении строки с подтверждением требуется повторная сверка. Предложения в книгах относятся к плану разработки.\n")
	output.append_array(sections)

func _initialize():
	var path:=ProjectSettings.globalize_path("res://").path_join(DOCUMENT).simplify_path()
	var before:=FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	for raw in before.split("\n"):
		if raw.begins_with("| ") and raw.substr(2,3).is_valid_int() and not raw.ends_with("[○](#подтверждения) |"):
			var id:=raw.substr(2,3).to_int()
			if id<0 or id>=270 or notes.has(id) or not raw.ends_with(") |"):errors.append("malformed proof "+str(id))
			notes[id]=raw
	inventory()
	var doc:="\n".join(output)
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty() and args!=PackedStringArray(["--write"]):errors.append("expected --write")
	if not errors.is_empty():
		push_error(str(errors))
		quit(1)
		return
	if not args.is_empty():
		var file:=FileAccess.open(path,FileAccess.WRITE)
		if file==null:
			push_error(path)
			quit(1)
			return
		file.store_string(doc)
		file.close()
	if FileAccess.get_file_as_string(path)!=doc:
		push_error("Stale Saga34.md")
		quit(1)
		return
	print("SAGA34 verified 270 primary and 270 supplementary goals, ",accepted," accepted")
	quit()
