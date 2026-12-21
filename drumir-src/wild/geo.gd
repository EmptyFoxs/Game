extends RefCounted
# Project the painter's chart to a metric grid. Town centres coincide with chunk origins.
const ORIGIN=Vector2(750,470)
const PORT_START=21
const PORT_END=27 # exclusive, mainland regions resume after the islands
const NAMES=["Ясный город","Холм Гнолов","Костяная крепость","Потерянный город","Зелёный лес","Лесной замок","Мрачная долина","Фронтир","Дикий лес","Соляные топи","Терракотовый каньон","Крепость Серебро","Рудники Эльдорадо","Пещеры Арха","Фритаун","Тёмные земли","Изначальный город","Долина Страха","Первохрам","Мёртвые земли","Склеп Хроноса",
	"Пенный причал","Медная бухта","Остров стекла","Сад прилива","Белый дозор","Чёрный мыс",
	"Серый Бастион","Замок Котов","Каменный лес","Цитадель Асмодея","Южный замок","Крепость Йаванны","Нефритовый Столб","Цитадель Стоединого","Город Тысячи Статуй"]
const CELLS=[Vector2i(0,0),Vector2i(6,1),Vector2i(9,-2),Vector2i(2,10),Vector2i(-4,1),Vector2i(12,0),Vector2i(2,-4),Vector2i(0,6),Vector2i(14,3),Vector2i(-5,3),Vector2i(11,6),Vector2i(3,-7),Vector2i(-14,-6),Vector2i(-13,-2),Vector2i(-12,2),Vector2i(-6,-5),Vector2i(-3,-4),Vector2i(9,-6),Vector2i(9,-4),Vector2i(15,-7),Vector2i(13,10),
	Vector2i(-9,5),Vector2i(-8,-9),Vector2i(-6,-8),Vector2i(-7,12),Vector2i(11,-10),Vector2i(-6,9),
	Vector2i(0,-6),Vector2i(3,1),Vector2i(-16,-3),Vector2i(-15,6),Vector2i(-2,9),Vector2i(-5,6),Vector2i(9,2),Vector2i(13,-4),Vector2i(7,8)]
# Travel awards use their original tiers so raising the endgame level
# never makes the discovery XP cut pay more than the original award.
const LEVELS=[1,5,12,21,2,17,18,24,14,35,38,42,70,27,13,33,15,57,46,81,97,4,15,32,50,65,88,9,12,23,41,48,53,55,83,92]
const DISCOVERY_TIERS=[1,5,9,12,2,15,18,21,24,28,32,36,19,12,7,23,17,26,29,34,38,4,9,14,19,25,32,8,11,14,24,26,28,31,34,38]
const BIOMES=[0,1,2,3,4,5,6,7,8,9,10,11,1,3,0,6,3,8,5,2,3,9,1,3,4,11,10,2,7,8,10,0,5,4,6,3]
const COLORS=[Color("b8ad7a"),Color("c58555"),Color("968e88"),Color("bd8643"),Color("78ad60"),Color("82bc8f"),Color("9d92ad"),Color("dcac60"),Color("548a5c"),Color("5eb6ac"),Color("e0815d"),Color("c5e1fc")]
const RESOURCES=[[1,3,0],[0,4,2],[0,2,3],[4,3,0],[1,2,3],[1,3,4],[4,2,5],[2,1,0],[2,1,5],[3,4,1],[0,4,5],[4,0,5]]
const LABELS=["Руда","Древесина","Шкуры","Лён","Кристалл","Эссенция"]
const KINDS=["ore","wood","hide","fiber","crystal","essence"]
const WEST=[64,297,128,171,254,108,339,180,302,274,337,371,308,451,369,532,328,614,272,667,343,733,244,815,100,776,56,618,88,535,32,442]
const EAST=[370,274,453,213,607,182,740,177,859,110,1011,130,1100,95,1296,128,1426,157,1466,238,1401,323,1475,426,1411,494,1445,601,1378,662,1337,754,1390,816,1310,904,1183,935,1131,846,1062,889,900,936,676,920,571,859,586,791,456,787,393,741,468,681,435,599,470,510,551,487,408,441]
const ISLETS=[Vector3(280,76,26),Vector3(453,95,19),Vector3(547,134,13),Vector3(953,965,16),Vector3(420,842,26),Vector3(181,879,23),Vector3(276,892,18),Vector3(1506,315,14),Vector3(1050,942,20),Vector3(57,828,13)]
const LOW=Vector2(-875,-531)
const HIGH=Vector2(915,605)
# Keep the channels open between the harbour shores and both continents.
# These ellipse radii are in metres. Only the rocks in ISLETS use map pixels.
const RADIUS=[Vector2(45,39),Vector2(44,40),Vector2(43,38),Vector2(46,25),Vector2(44,28),Vector2(43,30)]
var anchors:=PackedVector2Array()
var west:=PackedVector2Array()
var east:=PackedVector2Array()
func _init():
	for c in CELLS:anchors.append(Vector2(c)*48.)
	for i in range(0,WEST.size(),2):west.append(Vector2(WEST[i],WEST[i+1]))
	for i in range(0,EAST.size(),2):east.append(Vector2(EAST[i],EAST[i+1]))
func world(px:Vector2)->Vector2:return (px-ORIGIN)*1.2
func pixel(p:Vector2)->Vector2:return ORIGIN+p/1.2
func center(i:int)->Vector2:return anchors[i]
func port(i:int)->bool:return i>=PORT_START and i<PORT_END
func region(p:Vector2)->int:
	var closest:=0
	var dist:=INF
	for i in CELLS.size():
		if port(i):continue
		var d:=p.distance_squared_to(anchors[i])
		if d<dist:
			dist=d
			closest=i
	var shore:=closest
	for i in range(PORT_START,PORT_END):
		var d:=p.distance_squared_to(anchors[i])
		if d<dist:
			dist=d
			closest=i
	# At sea, show the nearest port. On land, keep pre-existing mainland
	# encounters and quests in their original regions even near the islands.
	if closest!=shore:
		var px:=pixel(p)
		if _mainland(px+_offset(px)):return shore
	return closest
func _offset(px:Vector2)->Vector2:
	return Vector2(sin(px.y*.063)+.33*sin(px.x*.174+px.y*.11),cos(px.x*.071)+.5*sin(px.y*.13+px.x*.11))*6.
func _mainland(px:Vector2)->bool:
	return Geometry2D.is_point_in_polygon(px,west) or Geometry2D.is_point_in_polygon(px,east)
func land(p:Vector2)->bool:
	var px:=pixel(p)
	var off:=_offset(px)
	if _mainland(px+off):return true
	var coast:=p+off*.45
	for i in RADIUS.size():
		var delta:=coast-anchors[PORT_START+i]
		if absf(delta.x)<RADIUS[i].x and (delta/RADIUS[i]).length_squared()<1.:return true
	for item in ISLETS:
		if (px+off*.45).distance_squared_to(Vector2(item.x,item.y))<item.z*item.z:return true
	return false
