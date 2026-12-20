extends RefCounted

# In chart order. Sets are encounters, not a random draw of unrelated monsters.
# The same biome may have very different ecology on opposite shores.
const DENS := [
	["Остроклык","boar",30,18,"Секачи, гнолы","worker","boar","worker scout"],
	["Камнелом","",30,18,"Рудокопы, стрелки","worker worker","archer","scout worker"],
	["Сотник","",30,-18,"Стражи, сборщики душ","guard archer","shade","guard scout"],
	["Владыка гнолов","",18,30,"Шаманы, призмы","shaman scout","prism","scout scout"],
	["Янтарный рог","stag",-30,18,"Олени, древни, секачи","stag","boar boar","treant boar"],
	["Костяной рог","",-18,-30,"Стрелки, древни","archer stalker","treant guard","stalker archer"],
	["Старый корень","",18,-30,"Шаманы, ткачи, големы","shaman guard","ember","weaver guard"],
	["Зовущий бурю","",18,30,"Разведчики, секачи","scout scout","boar","scout archer"],
	["Хозяин чащи","stag",30,18,"Волки, олени, богомолы","stag boar","mantis","stalker frost"],
	["Матка отмелей","",30,18,"Крабы, скорпионы","marsh marsh","sting","marsh"],
	["Литейщик","",18,30,"Големы, скорпионы","ember sting","ember","sting sting"],
	["Лютый вожак","",30,18,"Волки, стрелки","frost frost","archer frost","frost"],
	["Златожил","ember",-30,18,"Големы, рудокопы, призмы","prism","worker worker guard","ember archer"],
	["Глухое жало","sting",30,-18,"Ткачи, скорпионы, виверны","weaver sting","drake","sting sting"],
	["Сборщик пошлин","",-30,18,"Стрелки, караульные","archer guard","scout scout","guard"],
	["Пепельная пасть","boar",-30,-18,"Виверны, големы, секачи","drake","ember","ember boar"],
	["Первый страж","ember",-30,18,"Призмы, големы, часовые","ember guard","guard guard","prism guard"],
	["Бледная охота","frost",18,-30,"Волки, ткачи, сборщики душ","weaver frost","shade","frost frost"],
	["Золотая ветвь","stag",18,30,"Древни, стражи, шаманы","treant guard","stag","guard shaman"],
	["Костяная игла","sting",30,-18,"Сборщики душ, скорпионы","sting stalker","shade stalker","sting"],
	["Последний час","",30,18,"Стражи, призмы, големы","guard shaman","prism","shade ember"],
	["Панцирь прибоя","marsh",30,14,"Крабы, стражи, ткачи","marsh","guard","weaver scout"],
	["Медный клык","boar",30,-16,"Секачи, рудокопы","boar","worker worker","worker boar"],
	["Зеркальное жало","sting",32,11,"Призмы, скорпионы, шаманы","sting","prism","sting shaman"],
	["Коралловый рог","stag",30,-8,"Олени, богомолы, ловчие","stalker","stag","mantis scout"],
	["Белая пасть","frost",31,-9,"Волки, стрелки","archer frost","frost frost","frost scout"],
	["Сердце кальдеры","ember",29,12,"Големы, шаманы, виверны","shaman ember","drake","guard shaman"],
	["Серый капитан","",30,-18,"Стражи, сборщики душ","guard archer","shade","scout archer"],
	["Хранитель ключей","",-18,30,"Разведчики, ловчие","scout stalker","archer","scout guard"],
	["Кремневый рог","stag",-30,18,"Древни, големы, богомолы","stag ember","treant mantis","ember stalker"],
	["Кузнец бездны","ember",30,18,"Виверны, големы, ткачи","drake","shaman ember","weaver guard"],
	["Южный барон","",30,-18,"Стрелки, секачи","archer boar","guard archer","boar"],
	["Древний страж","stag",-30,-18,"Древни, олени, ткачи","treant guard","weaver stag","guard stag"],
	["Нефритовый клык","boar",18,-30,"Богомолы, секачи, призмы","mantis boar","prism","boar scout"],
	["Безликий рыцарь","",-30,18,"Стражи, сборщики душ","guard shaman","shade","shaman archer"],
	["Оживший колосс","ember",30,18,"Призмы, стражи, големы","guard prism","ember","ember shaman"]
]
const RIG := {"stag":"frost","boar":"frost","sting":"marsh"}
const NAMES := {"stag":"Янтарный олень","boar":"Лесной секач","sting":"Чёрный скорпион"}
const VITALITY := {"drake":86,"weaver":62,"prism":72,"treant":94,"shade":71,"mantis":76,
	"worker":52,"scout":63,"guard":103,"archer":56,"stalker":75,
	"shaman":69,"marsh":88,"ember":119,"frost":73,"boar":80,"stag":67,"sting":77,"warden":340}
const DROPS := {"drake":2,"weaver":1,"prism":4,"treant":3,"shade":4,"mantis":2,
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
	var n:float=f.level-1.
	f.maximum=roundi(VITALITY[role]*(1.+n*(.081+.00083*n))*(1.60 if elite else 1.))
	f.hp=f.maximum
	f.mult=(1.+n*(.075+.00096*n))*(1.21 if elite else 1.)
	f.title+=" · "+str(f.level)
