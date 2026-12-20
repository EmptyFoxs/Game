extends RefCounted

# The first column identifies the district, not the label of the surrounding
# region. New settlements share only a palette with the original 27 regions.
# quarter, palette, street plan, terrain, gallery pieces, resident, local rumour
const LIST = [
	["Квартал Художников",0,0,"city","spire cottage pavilion easel", "Ирма", "Вчера у западных ворот рисовала караван. На моём рисунке один всадник лишний."],
	["Застава Следопытов",1,3,"steppe","tent stockade pit mill", "Тисс", "В стае всегда двое бегут по следу. Третий прячется на холме."],
	["Двор Белых копий",2,4,"bones","stockade bastion skull ruin", "Оден", "На крепостном валу кости уложены остриём наружу. Ночью в них воет ветер."],
	["Разбитый форум",3,1,"ruins","ruin spire stars clock", "Юта", "Здесь две площади. Та, что под нами, старше этого города на целую эпоху."],
	["Посёлок Семь лип",4,2,"wood","tree tent croft mill", "Тали", "На рассвете ставни открывает сама лоза. Попробуй-ка тут проспать."],
	["Ветвистый двор",5,0,"wood","tree pavilion temple spire", "Айрис", "У наших башен живые корни. Весной стены покрываются белыми цветами."],
	["Сумеречный посад",6,4,"shade","ruin shrine tree stockade", "Морн", "Если ляжет туман, держись фонарей. Голосам из оврага не отвечай."],
	["Перекрёсток караванов",7,5,"steppe","mill tent croft stockade", "Сим", "Вчера пришёл обоз из Ясного. Соль и тёплые сапоги разобрали с колёс."],
	["Деревня Медвежий лог",8,3,"wood","tree tent stockade shrine", "Злата", "У кузнеца новые топоры. Теперь главное уговорить лес разрешить рубку."],
	["Соляная пристань",9,2,"dock","barge mill nets cottage", "Юн", "Если сапоги за ночь побелели, значит, вода поднялась до самого порога."],
	["Красные уступы",10,5,"clay","pit forge derrick bastion", "Лорх", "Печи тут топят сухим кустарником, а глина у нас краснее огня."],
	["Северный редут",11,4,"ice","bastion spire cottage belfry", "Сольви", "На перевале лавины. Увидишь трещины в снегу — носки сапог разворачивай домой."],
	["Артель старателей",12,3,"mine","pit derrick ore forge", "Крел", "Раньше золото таскали вёдрами. Теперь хороший пласт ищут по звуку породы."],
	["Стоянка у разлома",13,1,"crystal","geode ruin prism shrine", "Илви", "В глубине Арха горят синие камни. Самые яркие растут у воды."],
	["Двор Райна Мудрого",14,0,"dock","beacon barge hall nets", "Финн", "Сегодня в порту спорят, кому достанется место на приёме у правителя."],
	["Двор ночных кланов",15,2,"shade","spire skull shrine geode", "Наэль", "У нас каждый клан вешает на ворота свою печать. Без печати ворота считаются чужими."],
	["Площадь Изначальных",16,1,"temple","stars spire pavilion temple", "Велис", "В центре площади камни не знают времени. А вот мы успели состариться."],
	["Приют у перевала",17,3,"shade","tent ruin tree shrine", "Лин", "В долине эхо страшнее любого зверя. На привале мы говорим шёпотом."],
	["Двор паломников",18,0,"temple","temple shrine pavilion tree", "Ори", "К стенам Первохрама идут сразу со всех дорог. Видел сегодня три разных знамени."],
	["Последний караул",19,5,"bones","skull bastion stockade ruin", "Фар", "Часовые здесь меняются каждые два часа. Мертвецы терпеливее живых."],
	["Площадь песочных часов",20,4,"shade","clock stars ruin shrine", "Иса", "Вчера у склепа я услышала бой часов. Сегодня смотрю — у них и стрелок нет."],
	["Рыбацкая слобода",21,3,"dock","nets barge watchlight mill", "Летта", "К берегу прибивает доски с печатью каравана. Вчера подобрали целый сундук."],
	["Верфи медников",22,2,"dock","derrick barge forge nets", "Орс", "Самые точные шестерни выходят у тех, кто успевает остыть раньше металла."],
	["Галерея призм",23,5,"crystal","prism geode pavilion stars", "Элина", "Смотри под ноги. Осколки призм здесь блещут даже в пыли."],
	["Лотосовый берег",24,1,"wood","lotus pavilion tree temple", "Нама", "После отлива у ключа остаётся соль. Цветы там не приживаются надолго."],
	["Дозорная стена",25,0,"ice","belfry bastion watchlight barge", "Сван", "В метель колокол ведёт корабли надёжнее огня. Хоть бы цепь выдержала."],
	["Угольная гавань",26,4,"ash","vent barge forge ruin", "Астрид", "Рыбаки метят вёсла белой краской. На этом берегу всё чернеет от пепла."],
	["Тюремная слобода",2,2,"fort","bastion stockade pit skull", "Эрт", "За каждой решёткой Серого Бастиона кто-то считает дни. А кое-кто считает только шаги стражи."],
	["Кошачий двор",5,1,"city","spire cottage tree cat", "Яр", "Попробуй сосчитать всех котов на крыше. Один из них обязательно спрыгнет тебе за спину."],
	["Воротная роща",13,3,"mine","stone_tree ruin geode shrine", "Дар", "У здешних деревьев каменная кора. Издалека слышно, как ветер шуршит по трещинам."],
	["Врата Инферно",26,5,"ash","vent spire skull forge", "Сарна", "Внизу под цитаделью даже скалы плавятся. Видишь дым? Это открыли нижние ворота."],
	["Двор Ветеранов",7,0,"clay","stockade tent bastion mill", "Самур", "Ветераны точат клинки даже перед праздником. В нашей крепости это добрая примета."],
	["Чертог Йаванны",5,4,"wood","tree temple pavilion lotus", "Ясса", "Под ветвями вековых деревьев слышно, как в караульной башне растут молодые побеги."],
	["Нефритовый двор",16,2,"jade","prism temple geode stars", "Шэн", "После дождя у подножия Столба видно тонкое зелёное сияние."],
	["Граница Хаоса",15,3,"fort","belfry bastion shrine stars", "Маар", "Если на бастионе прозвучат сразу все трубы, не отставай от стражи."],
	["Аллея изваяний",18,5,"temple","statue temple stars spire", "Рия", "Среди тысячи статуй есть одна, чья тень всегда ложится в сторону заката."],
]
# Lots run clockwise from the citadel. The vectors give X, Z and quarter
# turns of the facade. Irregular lots are offset to keep front doors clear.
const BLOCKS = [
	[[0,-15,0],[-10,-14,0],[11,-14,0],[-13,-5,1],[14,-5,3],[-13,3,1],[13,3,3],[-11,12,1],[10,12,3]],
	[[-8,-15,0],[2,-15,0],[13,-13,0],[-15,-7,1],[13,-4,3],[-15,3,1],[9,4,3],[-8,10,0],[9,13,2]],
	[[8,-15,0],[-7,-15,0],[15,-8,3],[-15,-9,1],[15,0,3],[-11,-1,1],[15,9,3],[-12,8,1],[7,14,2]],
	[[0,-13,0],[14,-14,0],[-14,-12,0],[11,-5,3],[-12,-3,1],[14,5,3],[-11,5,1],[8,14,2],[-8,14,2]],
	[[-12,-10,1],[13,-11,3],[0,-15,0],[-13,-1,1],[12,-2,3],[-14,9,1],[13,7,3],[-7,14,2],[8,15,2]],
	[[0,-16,0],[-10,-15,0],[10,-15,0],[-10,-6,0],[10,-6,0],[-10,4,0],[10,4,0],[-11,14,2],[10,14,2]]
]
const LOTS = [
	["castle","temple","dungeon","inn","forge","market","house","stable","cellar"],
	["castle","dungeon","temple","market","inn","forge","stable","cellar","house"],
	["castle","temple","dungeon","forge","market","stable","house","inn","cellar"],
	["castle","temple","dungeon","stable","inn","forge","market","house","cellar"],
	["castle","temple","dungeon","market","forge","inn","stable","cellar","house"],
	["castle","dungeon","temple","house","inn","forge","market","cellar","stable"]
]
const LABEL = {
	"exit":"За ворота", "castle":"Замок", "temple":"Храм", "dungeon":"В подземелье",
	"inn":"Таверна", "market":"Рынок", "forge":"Кузница", "house":"Дом",
	"cellar":"Подвал", "portal":"Портал", "board":"Доска поручений",
	"stable":"Конюшня", "saga":"Летописец"
}
const HOST = {
	"inn":["Трактирщик","merchant"],"market":["Купец","merchant"],
	"forge":["Кузнец","smith"],"house":["Домашний очаг","citizen"],
	"temple":["Жрец","priest"],"castle":["Управитель","herald"],
	"cellar":["Тайник","gravekeeper"]
}
# Full footprints, including market awnings, stairs and counters.
const SIZE = {
	"castle":Vector2(7.86,4.52), "temple":Vector2(5.2,5.02), "dungeon":Vector2(5.82,4.1),
	"inn":Vector2(4.62,4.8), "market":Vector2(5.86,3.8), "forge":Vector2(5.62,4.66),
	"house":Vector2(4.35,4.28), "cellar":Vector2(3.96,3.55),
	"portal":Vector2(3.72,1.56), "board":Vector2(2.17,1.05), "stable":Vector2(5.36,4.04),
	"saga":Vector2(2.48,1.88)
}

# Civic centre landmarks in the same order as LIST. The third value is
# the walking radius before scaling. Districts share a heraldic tradition,
# but a miner's yard, a sanctuary and a jetty have different focal points.
const HEARTS = [
	["",1.,0.],["banner",1.01,.26],["skull",1.07,1.08],["ruin",.56,1.87],
	["tree",.68,1.23],["tree",.81,1.23],["shrine",.69,1.54],["wagon",.87,1.38],
	["timber_heap",1.14,.91],["nets",.71,1.64],["forge",.63,1.95],["frost",1.,1.069],
	["wagon",.953,1.38],["geode",.818,1.42],["hearth",1.31,.939],["skull",1.11,1.08],
	["stars",.609,1.829],["ruin",.597,1.87],["statue",.936,1.08],["skull",1.083,1.08],
	["clock",.533,1.84],["nets",.691,1.64],["derrick",.684,1.81],["prism",.575,1.84],
	["lotus",.647,1.91],["belfry",.61,1.74],["vent",.673,1.81],["cage",1.09,1.028],
	["cat",1.236,1.08],["stone_tree",.803,1.08],["vent",.723,1.81],["banner",1.216,.267],
	["tree",.83,1.23],["jade",1.,1.15],["belfry",.657,1.74],["statue",.983,1.08]
]
# Portal, notice board and chronicler face the approach in each street plan.
const PLAZAS = [
	[Vector2(0,-4),Vector2(-4,1),Vector2(4,1)],
	[Vector2(-3.76,-1.29),Vector2(3.89,.34),Vector2(.23,-4.47)],
	[Vector2(3.89,-1.44),Vector2(-.37,-4.08),Vector2(-3.99,.886)],
	[Vector2(0,-4),Vector2(4.06,1.32),Vector2(-4.33,1.01)],
	[Vector2(3.81,-.871),Vector2(-3.97,1.21),Vector2(-.81,-4.52)],
	[Vector2(-3.94,-.253),Vector2(.39,-4.29),Vector2(4.21,.45)]
]
