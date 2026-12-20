extends RefCounted

# Stable atlas IDs. The order within a row is also used by the market, local
# contracts, workshop hints, dungeon chests and the overlord's tithe.
# The previous contract material remains in the first two places, so an
# already accepted job can always be finished in its home region.
enum { ORE, WOOD, HIDE, FLAX, CRYSTAL, ESSENCE }
const LOCAL=[
	[WOOD,FLAX,ORE],        # Ясный город
	[ORE,HIDE,CRYSTAL],     # Холм Гнолов
	[HIDE,ORE,FLAX],        # Костяная крепость
	[CRYSTAL,ORE,FLAX],     # Потерянный город
	[WOOD,FLAX,HIDE],       # Зелёный лес
	[WOOD,FLAX,CRYSTAL],    # Лесной замок
	[ESSENCE,CRYSTAL,WOOD], # Мрачная долина
	[ORE,HIDE,FLAX],        # Фронтир
	[WOOD,HIDE,ESSENCE],    # Дикий лес
	[FLAX,CRYSTAL,WOOD],    # Соляные топи
	[ORE,CRYSTAL,ESSENCE],  # Терракотовый каньон
	[ORE,CRYSTAL,HIDE],     # Крепость Серебро
	[ORE,CRYSTAL,WOOD],     # Рудники Эльдорадо
	[CRYSTAL,ORE,ESSENCE],  # Пещеры Арха
	[WOOD,ORE,FLAX],        # Фритаун
	[ESSENCE,CRYSTAL,ORE],  # Тёмные земли
	[CRYSTAL,ESSENCE,ORE],  # Изначальный город
	[HIDE,ESSENCE,WOOD],    # Долина Страха
	[ESSENCE,WOOD,FLAX],    # Первохрам
	[ESSENCE,ORE,HIDE],     # Мёртвые земли
	[ESSENCE,CRYSTAL,FLAX], # Склеп Хроноса
	[FLAX,WOOD,HIDE],       # Пенный причал
	[ORE,WOOD,CRYSTAL],     # Медная бухта
	[CRYSTAL,FLAX,ORE],     # Остров стекла
	[FLAX,WOOD,ESSENCE],    # Сад прилива
	[HIDE,CRYSTAL,WOOD],    # Белый дозор
	[ORE,ESSENCE,CRYSTAL],  # Чёрный мыс
	[ORE,WOOD,HIDE],        # Серый Бастион
	[HIDE,WOOD,FLAX],       # Замок Котов
	[ORE,HIDE,WOOD],        # Каменный лес
	[ESSENCE,ORE,CRYSTAL],  # Цитадель Асмодея
	[WOOD,HIDE,ORE],        # Южный замок
	[WOOD,ESSENCE,FLAX],    # Крепость Йаванны
	[CRYSTAL,WOOD,FLAX],    # Нефритовый Столб
	[ESSENCE,CRYSTAL,HIDE], # Цитадель Стоединого
	[CRYSTAL,ORE,WOOD]      # Город Тысячи Статуй
]
const SOURCES=[
	"Берёзовые рощи за стенами","Рудные отвалы гнолов","Охотничьи угодья у вала",
	"Самоцветы разбитого форума","Липовые рощи","Живые ветви замка",
	"Огоньки туманных низин","Обнажения песчаника","Сосны Медвежьего лога",
	"Льняные луга у проток","Железо красных уступов","Серебряные жилы перевала",
	"Золото старых штолен","Синие жеоды разлома","Корабельный лес",
	"Пепел ночных кланов","Звёздный камень","Волчьи тропы у перевала",
	"Свет священной рощи","Следы беспокойных душ","Песок остановленных часов",
	"Приморский лён для сетей","Медные жилы у верфей","Осколки зеркальных призм",
	"Поля льна у лотосов","Мех белых волков","Руда остывшей кальдеры",
	"Железо тюремных шахт","Охотничьи тропы рысей","Руда в окаменелых стволах",
	"Жар подземных врат","Дубравы южных застав","Кроны вековых деревьев",
	"Зелёный нефрит","Разломы на границе Хаоса","Кристаллы каменоломен"
]
const NAMES=[
	"Светлая берёза","Бурый железняк","Шкура костерога","Солнечный кварц",
	"Медовая липа","Башенная ель","Туманный огонь","Песчаник",
	"Смолистая сосна","Солончаковый лён","Красный железняк","Серебряная жила",
	"Золотая жила","Синий хрусталь","Корабельная сосна","Чёрное пламя",
	"Звёздный камень","Шкура сумрака","Свет святилища","Прах забвения",
	"Песок времени","Парусный лён","Медная жила","Морская призма",
	"Лотосовый лён","Белый мех","Вулканический шлак","Магнетит",
	"Рысья шкура","Кремнистый сланец","Жар Инферно","Строевой дуб",
	"Серебристый ясень","Нефрит","Искра Хаоса","Белый кварц"
]
const Geo=preload("res://wild/geo.gd")
const STARTERS=[Vector2(1.6,7.8),Vector2(3.2,9.),Vector2(-2,8.5)]
const ISLAND_COUNT=20
static var _cells:={}

static func primary(i:int)->int:return LOCAL[i][0]
static func label(i:int,n:int)->String:
	return NAMES[i]+" ("+Geo.LABELS[n]+")" if n==primary(i) else Geo.LABELS[n]

static func _clear(p:Vector2,points:Array,min_sq:float)->bool:
	for q in points:
		if p.distance_squared_to(q)<min_sq:return false
	return true

# Reproduce the original 0.12 RNG stream. A retained point keeps its physical
# position and save key. Even culled points still reserve their old scenery
# clearance, leaving existing trees, boulders and quest routes in place.
static func _old(w,k:Vector2i,seed_id:int,spec:Array)->Array:
	var c:Vector2=Vector2(k)*w.CELL
	var hub:bool=k in Geo.CELLS
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_id
	var out:=[]
	for n in (6 if hub else 9):
		var q:=Vector2(rng.randf_range(-20.,20.),rng.randf_range(-20.,20.))
		if hub and q.length()<17.:continue
		if not w.data.land(c+q) or not _clear(q,spec,17.):continue
		rng.randi_range(0,2)
		if n==0 and not hub:rng.randf()
		spec.append(q)
		out.append({"key":"r%d_%d"%[seed_id,n],"pos":c+q})
	return out

static func _inland(w,p:Vector2)->bool:
	if not w.inside(p):return false
	for d in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
		if not w.data.land(p+d*1.25):return false
	return true

# The narrowest island cannot fit all six materials by merely thinning the
# old points. Fill its largest gaps first, away from the beacon, quay, story
# items, lair, and the main road. Each island is surveyed independently.
static func _island(w,i:int,spots:Array,points:Array):
	var center:Vector2=w.center(i)
	var blocked:=[w.packs.lair(i)]
	for s in w.tales.sites():
		if center.distance_squared_to(s.pos)<3600.:blocked.append(s.pos)
	var rng:=RandomNumberGenerator.new()
	rng.seed=w.SEED+191*i
	var candidates:=[]
	for n in 450:
		var d:=Vector2(rng.randf_range(-46.,46.),rng.randf_range(-41.,41.))
		if d.length()<20. or (d.x< -22. and absf(d.y-5.)<6.):continue
		var p:Vector2=center+d
		if not w.data.land(p) or w.region(p)!=i or not _inland(w,p) or not _clear(p,blocked,28.):continue
		var gap:=p.distance_squared_to(center)
		for other in points:gap=minf(gap,p.distance_squared_to(other))
		candidates.append({"key":"coast%d_%d"%[i,n],"pos":p,"gap":gap})
	while spots.size()<ISLAND_COUNT and not candidates.is_empty():
		var best:=-1
		var space:=0.
		for j in candidates.size():
			if candidates[j].gap>space:
				space=candidates[j].gap
				best=j
		if best<0 or space<36.:break
		var site:Dictionary=candidates.pop_at(best)
		spots.append(site)
		# Only the last addition can shrink a previously measured gap.
		for candidate in candidates:
			candidate.gap=minf(candidate.gap,candidate.pos.distance_squared_to(site.pos))

# Use regional quotas, never independent percentage rolls. Every one of the
# five other types must occur even on small islands. A legacy order may need
# a second occurrence of the former main material, so it goes first.
static func _assign(w,i:int,spots:Array):
	var types:Array=LOCAL[i].slice(1)
	for n in Geo.KINDS.size():
		if n not in LOCAL[i]:types.append(n)
	var rng:=RandomNumberGenerator.new()
	rng.seed=w.SEED+479*i
	for j in range(spots.size()-1,0,-1):
		var choice:=rng.randi_range(0,j)
		var tmp=spots[j]
		spots[j]=spots[choice]
		spots[choice]=tmp
	# A player walking out of town should see the same proportions as on
	# the whole chart. Put one of every secondary material in the nine
	# surrounding cells without placing extra sites near the gate.
	var near:=[]
	var far:=[]
	for site in spots:
		var cell:Vector2i=w.cell(site.pos)
		if cell.distance_squared_to(Geo.CELLS[i])<=2:near.append(site)
		else:far.append(site)
	var rare:=maxi(6,roundi(.25*spots.size()))
	var nearby:=clampi(roundi(.25*near.size()),maxi(5,rare-far.size()),rare)
	var ordered:=near.slice(0,nearby)+far.slice(0,rare-nearby)+near.slice(nearby)+far.slice(rare-nearby)
	for j in ordered.size():
		var spot:Dictionary=ordered[j]
		var n:int=types[j%5] if j<rare else primary(i)
		var k:Vector2i=w.cell(spot.pos)
		if not _cells.has(k):_cells[k]=[]
		_cells[k].append({"key":spot.key,"pos":spot.pos,"slot":n,"title":label(i,n),"kind":Geo.KINDS[n]})

# One deterministic survey for the fixed world. Cache only plain data.
# Neither the streaming order nor a new character can reroll the resources.
static func _survey(w):
	var zones:=[]
	var coords:=[]
	var dens:={}
	for i in w.count():
		zones.append([])
		coords.append([])
		var p:Vector2=w.packs.lair(i)
		var tile:Vector2i=w.cell(p)
		if not dens.has(tile):dens[tile]=[]
		dens[tile].append(p)
	var low:Vector2i=w.cell(Geo.LOW)
	var high:Vector2i=w.cell(Geo.HIGH)
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			var k:=Vector2i(x,y)
			var c:Vector2=Vector2(k)*w.CELL
			var hub:bool=k in Geo.CELLS
			var spec:=[]
			for t in w.sites.get(k,[]):spec.append(t.pos-c)
			for p in dens.get(k,[]):spec.append(p-c)
			if hub:spec.append_array([w.g.locals.DOOR,w.g.locals.DEPTH])
			# The western harbour tile has extra pier reservations. Survey
			# those shores geometrically in _island instead of reusing IDs.
			if w.data.port(Geo.CELLS.find(k+Vector2i.RIGHT)):continue
			var seed_id:int=w.SEED+(x+27)*901+(y+27)*82117
			var kept:=0
			for s in _old(w,k,seed_id,spec):
				var i:int=w.region(s.pos)
				if not _clear(s.pos,coords[i],196.) or not _inland(w,s.pos):continue
				if w.data.port(i) and s.pos.distance_squared_to(w.center(i))>46.*46.:continue
				zones[i].append(s)
				coords[i].append(s.pos)
				kept+=1
				if kept>=(1 if hub else 3):break
	for i in w.count():
		if w.data.port(i):_island(w,i,zones[i],coords[i])
		_assign(w,i,zones[i])

static func populate(w,k:Vector2i,seed_id:int,spec:Array,things:Array):
	if _cells.is_empty():_survey(w)
	_old(w,k,seed_id,spec)
	var c:Vector2=Vector2(k)*w.CELL
	if k==Geo.CELLS[0]:
		for j in STARTERS.size():
			spec.append(STARTERS[j])
			things.append({"key":"starter"+str(j),"pos":c+STARTERS[j],"kind":Geo.KINDS[j],"title":Geo.LABELS[j],"slot":j})
	for site in _cells.get(k,[]):
		if site.key.begins_with("coast"):spec.append(site.pos-c)
		things.append(site.duplicate())
