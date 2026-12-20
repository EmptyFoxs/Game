extends RefCounted

# Outdoor ecology in Geo.NAMES order. Dungeon lineups, scripted parties,
# guardian skins and their assistants remain in Bestiary.DENS.
# Native, neighbour, local specialist, visiting species, native display name,
# formation, behaviour, anatomical detail, accent. An island's smaller fields
# carry two resident species so the pier and its quest paths stay clear.
enum { FAN, FILE, RANK, WEDGE, FLANK, DRIFT, ORBIT, NEST }
enum { GRAZE, MARCH, WATCH, LURK, PROWL, SHOAL, SWARM, CIRCLE, BOUND, RELAY }
const NOTES:=[
	"Пасутся, отходят при сближении","Патрулируют в строю","Сторожат подступы",
	"Подпускают и бросаются","Заходят с флангов","Смещаются вдоль берега",
	"Кружат вокруг гнезда","Сжимают кольцо","Атакуют короткими рывками","Атакуют по очереди"
]
const SHORT:={
	"boar":"Секач","stag":"Олень","sting":"Скорпион","marsh":"Краб","ember":"Голем",
	"frost":"Инеевый волк","shade":"Сборщик душ","weaver":"Ткач","drake":"Виверна",
	"prism":"Призма","treant":"Древень","mantis":"Богомол","moth":"Мотылёк",
	"drummer":"Барабанщик","lantern":"Фонарь","jelly":"Медуза","blossom":"Лотос",
	"lynx":"Рысь","bison":"Зубр","toad":"Жаба","cobra":"Кобра","tortoise":"Черепаха",
	"owl":"Филин","ray":"Скат","worker":"Гнол","scout":"Разведчик","guard":"Страж",
	"archer":"Стрелок","shaman":"Шаман","stalker":"Ловчий"
}
const DENIZENS:=[
	["moth","boar","stag","lynx","Садовый мотылёк",FAN,GRAZE,"sun","ffe27f"],
	["worker","scout","drummer","tortoise","Гнол-рудокоп",FILE,MARCH,"pick","ffae3c"],
	["guard","shade","archer","lantern","Костяной страж",RANK,WATCH,"bones","ffe3b6"],
	["prism","shaman","sting","jelly","Призма руин",ORBIT,CIRCLE,"halo","ffe864"],
	["stag","blossom","treant","moth","Олень семи лип",DRIFT,GRAZE,"bough","a6eb54"],
	["archer","treant","lynx","stalker","Лесной стрелок",FLANK,RELAY,"quiver","a7ed73"],
	["weaver","moth","shade","ember","Туманный ткач",NEST,LURK,"bloom","cba6ff"],
	["bison","boar","scout","drummer","Степной зубр",WEDGE,BOUND,"quills","f2b347"],
	["lynx","mantis","boar","treant","Чащобная рысь",FLANK,PROWL,"quills","f5ce70"],
	["marsh","toad","sting","ray","Соляной краб",RANK,SHOAL,"salt","adffe5"],
	["cobra","sting","tortoise","drake","Медная кобра",FAN,LURK,"spurs","ffa344"],
	["frost","owl","archer","bison","Серебряный волк",WEDGE,PROWL,"salt","9ce2ff"],
	["drummer","worker","tortoise","prism","Златобой",FILE,RELAY,"pick","ffdb43"],
	["sting","weaver","prism","cobra","Скорпион Арха",FLANK,LURK,"salt","80cfff"],
	["toad","marsh","scout","jelly","Портовая жаба",DRIFT,SHOAL,"bloom","33edbe"],
	["shade","drake","cobra","weaver","Пепельная тень",FILE,LURK,"bones","ee7afa"],
	["lantern","prism","ember","shade","Первый свет",ORBIT,WATCH,"sun","ffe18a"],
	["frost","shade","weaver","owl","Волчий призрак",FAN,PROWL,"spurs","cc9dfd"],
	["blossom","treant","stag","lantern","Храмовый лотос",NEST,SWARM,"sun","ffca50"],
	["shade","sting","stalker","cobra","Могильная тень",FLANK,CIRCLE,"halo","88e8e1"],
	["lantern","shade","prism","shaman","Часовой огонь",RANK,RELAY,"dial","eac985"],
	["ray","marsh",null,"jelly","Пенный скат",DRIFT,SHOAL,"spurs","b4efff"],
	["tortoise","worker",null,"drummer","Медный панцирь",FILE,WATCH,"spurs","f48d43"],
	["jelly","prism",null,"ray","Стеклянная медуза",ORBIT,SWARM,"salt","82f3ff"],
	["blossom","ray",null,"mantis","Морской лотос",NEST,SHOAL,"coral","ff9eb8"],
	["owl","frost",null,"lynx","Белый филин",RANK,PROWL,"quills","d7f9ff"],
	["drake","tortoise",null,"ember","Виверна пепла",WEDGE,CIRCLE,"spurs","ff9133"],
	["guard","stalker","archer","lantern","Тюремный страж",FILE,MARCH,"standard","b1c3cd"],
	["lynx","stalker","scout","owl","Дворцовая рысь",DRIFT,PROWL,"diadem","ffb24a"],
	["treant","tortoise","bison","mantis","Кремневый древень",NEST,WATCH,"salt","d9a666"],
	["drake","ember","drummer","shade","Инфернальная виверна",FAN,BOUND,"bones","ff7744"],
	["boar","bison","archer","lynx","Южный секач",WEDGE,MARCH,"quills","e9b369"],
	["treant","stag","blossom","weaver","Древень Йаванны",ORBIT,GRAZE,"bough","97ef76"],
	["mantis","prism","toad","moth","Нефритовый клинок",FLANK,BOUND,"diadem","7fe89f"],
	["shaman","guard","shade","drummer","Шаман разлома",FAN,RELAY,"standard","d39bf8"],
	["ember","prism","lantern","tortoise","Ожившая статуя",RANK,LURK,"diadem","f9cf70"]
]
const ALERT:=[5.75,6.74,7.39,4.61,6.81,6.06,6.73,6.59,7.12,6.94]
const WALK_SPEED:=[.72,1.11,.7,.58,1.28,1.06,1.41,1.08,1.35,.89]
const WAIT:=[3.8,4.1,3.2,5.7,2.1,2.7,1.47,1.94,2.5,3.71]

static func names(i:int)->String:
	var row:Array=DENIZENS[i]
	var list:PackedStringArray=[row[4],SHORT[row[1]].to_lower()]
	if row[2]!=null:list.append(SHORT[row[2]].to_lower())
	return ", ".join(list)

static func guest(i:int)->String:return SHORT[DENIZENS[i][3]]
static func habits(i:int)->String:return NOTES[DENIZENS[i][6]]

static func encounter(a:Dictionary,cell:Vector2i,delta:Vector2,rng:RandomNumberGenerator):
	var i:int=a.area
	var row:Array=DENIZENS[i]
	var local:String=row[0]
	var secondary:String=row[1]
	var visitor:String=row[3]
	var island:bool=row[2]==null
	# One visitor per wide diagonal belt. On islands align visits with
	# a headland so both residents remain present even on two-cell coasts.
	var rare:=posmod(5*cell.x+3*cell.y+i,12)==0
	var roll:=rng.randi_range(0,99)
	if island:
		match i:
			21:rare=delta.y< -24.
			22:rare=posmod(cell.x+3*cell.y,7)==2
			23:rare=delta.x>26.
			24:rare=delta.x< -80. and delta.y< -70.
			25:rare=delta.x<0.
			26:rare=delta.x>22.
		a.roles=[local,visitor if rare else secondary]
	elif rare:a.roles=[local,visitor]
	elif i==0:
		a.roles=[local,secondary] if roll<76 else [local,row[2]]
	elif roll<23:a.roles=[local]
	elif roll<50:a.roles=[local,secondary]
	elif roll<63:a.roles=[secondary]
	elif roll<82:a.roles=[local,row[2]]
	elif roll<90:a.roles=[secondary,row[2]]
	elif roll<96 or i==4:a.roles=[local,local]
	else:a.roles=[local,secondary,row[2]]
	a.guest=rare
	a.line=row[5]
	a.habit=row[6]
	a.dir=delta.normalized()
	a.seed=rng.randf_range(0.,TAU)
	if a.habit==SHOAL or a.line==RANK:a.dir=a.dir.orthogonal()
	if a.line in [WEDGE,FLANK,ORBIT]:a.dir=a.dir.rotated(a.seed)
	if a.habit in [WATCH,LURK]:a.dir=-a.dir

static func offset(a:Dictionary,j:int)->Vector2:
	var dir:Vector2=a.dir
	var side:=dir.orthogonal()*(1. if j%2 else -1.)
	var count:int=a.roles.size()
	if count<2:return Vector2.ZERO
	var spread:float=float(j)-.5*(count-1)
	match a.line:
		FILE:return -dir*(j*1.93)
		RANK:return dir.orthogonal()*spread*2.07
		WEDGE:return Vector2.ZERO if j==0 else side*1.47-dir*1.74
		FAN:return Vector2.ZERO if j==0 else side*2.18+dir*.65
		FLANK:return Vector2.ZERO if j==0 else side*2.92-dir*.73
		DRIFT:return (dir*.95+dir.orthogonal()*1.71)*spread
		ORBIT:return dir.rotated(j*TAU/count)*1.44
		NEST:return Vector2.ZERO if j==0 else dir.rotated(j*2.4)*1.72
	return Vector2.ZERO

static func assign(f:Dictionary,a:Dictionary,j:int):
	var pack:Dictionary=f.pack
	var row:Array=DENIZENS[a.area]
	pack.habit=a.habit
	pack.line=a.line
	pack.guest=a.guest and j==1
	pack.native=pack.role==row[0]
	pack.heading=a.dir
	pack.pace=WALK_SPEED[a.habit]
	pack.wait=.48+a.seed*.17
	pack.phase=a.seed
	pack.beat=0
	if a.habit==RELAY:
		f.cool=.57+.56*j
		f.hunt.delay=maxf(f.cool,f.hunt.delay)
	elif a.habit==LURK:
		f.cool=.27+.19*j
		f.hunt.delay=f.cool
	elif a.habit==WATCH:f.cool+=.25
	if pack.native:
		f.title=("◆ " if pack.elite else "")+row[4]+" · "+str(f.level)
	elif pack.guest:f.title="Гость · "+f.title

# Patrol targets are relative to each formation slot. Group members march in
# step but an obstructed one can wait instead of clipping a cliff or a wall.
static func next_goal(a:Dictionary)->Vector2:
	a.beat+=1
	var stride:float=1. if a.beat%2 else -1.
	var dir:Vector2=a.heading
	var side:=dir.orthogonal()
	var phase:float=a.phase+a.beat*1.126
	var alternating:float=1. if a.member%2 else -1.
	a.wait=WAIT[a.habit]
	match a.habit:
		GRAZE:return a.home+Vector2.from_angle(phase+a.member)*1.63
		MARCH:return a.home+dir*stride*2.23
		WATCH:return a.home+side*stride*.82
		LURK:return a.home+dir*stride*.33
		PROWL:return a.home+side*alternating*stride*1.51+dir*sin(phase)*1.42
		SHOAL:return a.home+dir*stride*1.64+side*cos(phase)*.59
		SWARM:return a.home+Vector2.from_angle(phase+a.member*PI)*1.18
		CIRCLE:return a.home+dir.rotated(phase)*1.79
		BOUND:return a.home+dir*stride*1.74+side*sin(phase)*1.27
		RELAY:return a.home+side*stride*1.48+dir*alternating*.53
	return a.home

static func contact(g,f:Dictionary,dt:float,pos:Vector2,hero:Vector2,d:float):
	if f.stun>0. or f.wind>0. or d<1.21 or d>7.66:return
	var a:Dictionary=f.pack
	var dir:=pos.direction_to(hero)
	var flank:=dir.orthogonal()*(1. if a.member%2 else -1.)
	var shift:=Vector2.ZERO
	match a.habit:
		GRAZE:
			if f.cool>.3 and d<2.97:shift=-dir*1.61
		MARCH:
			if d>2.95 and a.member>0:shift=-dir*.62
		WATCH:
			if d>4.2 and f.cool>.21:shift=-dir*1.13
		LURK:
			if f.cool>.1 and d>2.12:shift=dir*.77
		PROWL:
			if d>2.12:shift=flank*1.61
		SHOAL:
			shift=dir.orthogonal()*1.12*(1. if sin(f.clock*1.86)>0. else -1.)
		SWARM:
			if d<3.6:shift=flank*1.31
		CIRCLE:
			if d>1.92:shift=dir.orthogonal()*1.24
		BOUND:
			if d>2.4 and f.cool>.18 and sin(f.clock*4.0)>.22:shift=dir*1.03
		RELAY:
			if f.cool>.46:shift=flank*.91
	if not shift.is_zero_approx():g.move_unit(f.node,shift*dt)

# A resident guards the first room on every stratum. Alternate it with
# members of existing hunting parties so replay patrols keep their variety.
# Entries follow Strata.BOOK, then the separate one-floor expedition.
const UNDERGROUND:=[
	"toad lantern moth","drummer worker","guard shade lantern shade",
	"shaman prism ember jelly","moth blossom","archer treant lynx",
	"weaver moth weaver","bison scout","lynx mantis lynx",
	"marsh toad toad","cobra drake ember cobra","owl worker frost frost",
	"drummer worker prism ember tortoise","weaver ray prism lantern drake","toad guard ray",
	"drake shade cobra shade","lantern prism ember prism","weaver owl shade frost",
	"blossom lantern shaman treant","shade cobra sting lantern","lantern shade prism shaman prism",
	"ray marsh","tortoise ember drummer","jelly prism jelly",
	"blossom ray","owl frost archer owl","tortoise ray drake drake",
	"guard shade stalker","lynx stalker lynx","treant bison",
	"drake drummer shade ember","bison archer guard","treant blossom stag",
	"mantis prism toad","guard shade shaman shade","ember prism lantern"
]
static func dungeon(i:int,level:int,n:int,fallback:String,layout:=0)->String:
	if n%4!=0:return fallback
	var residents:PackedStringArray=UNDERGROUND[i].split(" ")
	return residents[-1 if layout==13 else level]
