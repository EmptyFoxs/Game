extends RefCounted

# In chart order. Sets are encounters, not a random draw of unrelated monsters.
# The same biome may have very different ecology on opposite shores.
const Growth=preload("res://progression/growth.gd")
const DENS := [
	["Остроклык","boar",30,18,"Секачи, гнолы, мотыльки","worker","moth boar","worker scout"],
	["Камнелом","",30,18,"Гнолы, горные барабанщики","worker worker","archer","drummer scout"],
	["Сотник","",30,-18,"Стражи, сборщики душ, фонари","guard archer","shade","lantern scout"],
	["Владыка гнолов","",18,30,"Шаманы, призмы, медузы","shaman scout","prism","jelly scout"],
	["Янтарный рог","stag",-30,18,"Олени, древни, секачи, цветы","stag","blossom boar","treant boar"],
	["Костяной рог","",-18,-30,"Стрелки, древни, рыси","archer stalker","treant guard","lynx archer"],
	["Старый корень","",18,-30,"Шаманы, ткачи, мотыльки","shaman guard","moth ember","weaver guard"],
	["Зовущий бурю","",18,30,"Разведчики, секачи, зубры","scout scout","bison","boar archer"],
	["Хозяин чащи","stag",30,18,"Волки, олени, богомолы, рыси","stag boar","mantis","lynx frost"],
	["Матка отмелей","",30,18,"Крабы, скорпионы, жабы","marsh marsh","sting","toad marsh"],
	["Литейщик","",18,30,"Големы, кобры, скорпионы","ember sting","cobra","tortoise sting"],
	["Лютый вожак","",30,18,"Волки, стрелки, филины","frost frost","archer frost","owl"],
	["Златожил","ember",-30,18,"Големы, призмы, черепахи","prism","worker drummer guard","tortoise ember"],
	["Глухое жало","sting",30,-18,"Ткачи, виверны, кобры","weaver sting","drake","cobra sting"],
	["Сборщик пошлин","",-30,18,"Стрелки, стражи, жабы","archer guard","toad scout","guard"],
	["Пепельная пасть","boar",-30,-18,"Виверны, големы, кобры","drake","cobra ember","ember boar"],
	["Первый страж","ember",-30,18,"Призмы, големы, фонари","ember guard","lantern guard","prism guard"],
	["Бледная охота","frost",18,-30,"Волки, ткачи, филины","weaver frost","shade","owl frost"],
	["Золотая ветвь","stag",18,30,"Древни, олени, цветы","treant guard","stag blossom","guard shaman"],
	["Костяная игла","sting",30,-18,"Сборщики душ, кобры, скорпионы","sting stalker","shade stalker","cobra"],
	["Последний час","",30,18,"Стражи, призмы, фонари","guard shaman","prism","shade lantern"],
	["Панцирь прибоя","marsh",30,14,"Крабы, скаты, ткачи","marsh","ray","weaver scout"],
	["Медный клык","boar",30,-16,"Секачи, черепахи, рудокопы","boar","worker worker","tortoise boar"],
	["Зеркальное жало","sting",32,11,"Призмы, медузы, скорпионы","sting","prism","jelly shaman"],
	["Коралловый рог","stag",30,-8,"Олени, богомолы, скаты","ray","stag","mantis scout"],
	["Белая пасть","frost",31,-9,"Волки, стрелки, филины","archer frost","owl frost","frost scout"],
	["Сердце кальдеры","ember",29,12,"Големы, виверны, черепахи","shaman ember","drake","tortoise shaman"],
	["Серый капитан","",30,-18,"Стражи, сборщики душ, скаты","guard archer","shade","ray archer"],
	["Хранитель ключей","",-18,30,"Разведчики, рыси, ловчие","scout stalker","lynx","scout guard"],
	["Кремневый рог","stag",-30,18,"Древни, зубры, богомолы","stag bison","treant mantis","ember stalker"],
	["Кузнец бездны","ember",30,18,"Виверны, големы, барабанщики","drake","drummer ember","weaver guard"],
	["Южный барон","",30,-18,"Стрелки, секачи, зубры","archer boar","guard archer","bison"],
	["Древний страж","stag",-30,-18,"Древни, олени, цветы","treant blossom","weaver stag","guard stag"],
	["Нефритовый клык","boar",18,-30,"Богомолы, жабы, призмы","mantis boar","prism","toad scout"],
	["Безликий рыцарь","",-30,18,"Стражи, сборщики душ, медузы","guard shaman","shade","jelly archer"],
	["Оживший колосс","ember",30,18,"Призмы, големы, фонари","guard prism","lantern","ember shaman"]
]
const RIG := {"stag":"frost","boar":"frost","sting":"marsh"}
const NAMES := {"stag":"Янтарный олень","boar":"Лесной секач","sting":"Чёрный скорпион"}
const VITALITY := {
	"moth":47,"drummer":81,"lantern":57,"jelly":64,
	"blossom":72,"lynx":65,"bison":101,"toad":72,
	"cobra":67,"tortoise":99,"owl":65,"ray":69,
	"drake":86,"weaver":62,"prism":72,"treant":94,"shade":71,"mantis":76,
	"worker":52,"scout":63,"guard":103,"archer":56,"stalker":75,
	"shaman":69,"marsh":88,"ember":119,"frost":73,"boar":80,"stag":67,"sting":77,"warden":340}
const DROPS := {
	"moth":3,"drummer":1,"lantern":4,"jelly":4,
	"blossom":3,"lynx":2,"bison":2,"toad":2,
	"cobra":4,"tortoise":0,"owl":2,"ray":3,
	"drake":2,"weaver":1,"prism":4,"treant":3,"shade":4,"mantis":2,
	"worker":0,"scout":3,"guard":0,"archer":1,"stalker":2,
	"shaman":4,"marsh":2,"ember":0,"frost":2,"boar":2,"stag":2,"sting":4,"warden":5}

static func outfit(g,art,f:Dictionary,role:String,region:int,zone:int,elite:bool,story:bool):
	var boss:=role=="warden"
	var skin:String=DENS[region][1] if boss else role
	var rig:String=RIG.get(role,role)
	g.trail.ai.configure(f,rig,zone)
	if boss:
		if skin!="":f.node.change_species(RIG.get(skin,skin),true)
		f.title="Страж колокола" if story else DENS[region][0]
	elif NAMES.has(role):
		f.title=NAMES[role]
		match role:
			"stag":
				f.hunt.role="stalker"
				f.speed=3.65
				f.hunt.color=Color("82ec8d")
			"boar":
				f.speed=2.79
				f.hunt.color=Color("ffab41")
				f.hunt.delay=.33
			"sting":
				f.speed=3.11
				f.hunt.color=Color("4df6c2")
	if elite:
		f.title="◆ "+f.title
		f.speed*=1.08
	f.skin=skin
	art.equip(f,skin,elite or boss)
	var n:=Growth.rank(f.level)
	var bulk:=Growth.warden_scale(f.level) if boss else (1.60 if elite else 1.)
	f.maximum=roundi(VITALITY[role]*(1.+n*(.081+.00083*n))*bulk)
	f.hp=f.maximum
	f.mult=(1.+n*(.075+.00096*n))*(1.21 if elite else 1.)
	f.title+=" · "+str(f.level)
