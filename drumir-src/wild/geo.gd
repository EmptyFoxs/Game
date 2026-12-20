extends RefCounted
# Project the painter's chart to a metric grid. Town centres coincide with chunk origins.
const ORIGIN=Vector2(750,470)
const NAMES=["Ясный город","Холм Гнолов","Костяная крепость","Потерянный город","Зелёный лес","Лесной замок","Мрачная долина","Фронтир","Дикий лес","Соляные топи","Терракотовый каньон","Крепость Серебро","Рудники Эльдорадо","Пещеры Арха","Фритаун","Тёмные земли","Изначальный город","Долина Страха","Первохрам","Мёртвые земли","Склеп Хроноса"]
const CELLS=[Vector2i(0,0),Vector2i(6,1),Vector2i(9,-2),Vector2i(2,10),Vector2i(-4,1),Vector2i(12,0),Vector2i(2,-4),Vector2i(0,6),Vector2i(14,3),Vector2i(-5,3),Vector2i(11,6),Vector2i(3,-7),Vector2i(-14,-6),Vector2i(-13,-2),Vector2i(-12,2),Vector2i(-6,-5),Vector2i(-3,-4),Vector2i(9,-6),Vector2i(9,-4),Vector2i(15,-7),Vector2i(13,10)]
const LEVELS=[1,5,9,12,2,15,18,21,24,28,32,36,19,12,7,23,17,26,29,34,38]
const BIOMES=[0,1,2,3,4,5,6,7,8,9,10,11,1,3,0,6,3,8,5,2,3]
const COLORS=[Color("b8ad7a"),Color("c58555"),Color("968e88"),Color("bd8643"),Color("78ad60"),Color("82bc8f"),Color("9d92ad"),Color("dcac60"),Color("548a5c"),Color("5eb6ac"),Color("e0815d"),Color("c5e1fc")]
const RESOURCES=[[1,3,0],[0,4,2],[0,2,3],[4,3,0],[1,2,3],[1,3,4],[4,2,5],[2,1,0],[2,1,5],[3,4,1],[0,4,5],[4,0,5]]
const LABELS=["Руда","Древесина","Шкуры","Лён","Кристалл","Эссенция"]
const KINDS=["ore","wood","hide","fiber","crystal","essence"]
const WEST=[64,297,128,171,254,108,339,180,302,274,337,371,308,451,369,532,328,614,272,667,343,733,244,815,100,776,56,618,88,535,32,442]
const EAST=[370,274,453,213,607,182,740,177,859,110,1011,130,1100,95,1296,128,1426,157,1466,238,1401,323,1475,426,1411,494,1445,601,1378,662,1337,754,1390,816,1310,904,1183,935,1131,846,1062,889,900,936,676,920,571,859,586,791,456,787,393,741,468,681,435,599,470,510,551,487,408,441]
const ISLETS=[Vector3(280,76,26),Vector3(453,95,35),Vector3(547,134,20),Vector3(1180,72,33),Vector3(953,965,16),Vector3(420,842,26),Vector3(181,879,23),Vector3(276,892,18),Vector3(1506,315,14),Vector3(1050,942,20),Vector3(57,828,13)]
const LOW=Vector2(-875,-531)
const HIGH=Vector2(915,605)
var west:=PackedVector2Array()
var east:=PackedVector2Array()
func _init():
	for i in range(0,WEST.size(),2):west.append(Vector2(WEST[i],WEST[i+1]))
	for i in range(0,EAST.size(),2):east.append(Vector2(EAST[i],EAST[i+1]))
func world(px:Vector2)->Vector2:return (px-ORIGIN)*1.2
func pixel(p:Vector2)->Vector2:return ORIGIN+p/1.2
func center(i:int)->Vector2:return Vector2(CELLS[i])*48.
func region(p:Vector2)->int:
	var closest:=0
	var dist:=INF
	for i in CELLS.size():
		var d:=p.distance_squared_to(center(i))
		if d<dist:
			dist=d
			closest=i
	return closest
func land(p:Vector2)->bool:
	var px:=pixel(p)
	var off:=Vector2(sin(px.y*.063)+.33*sin(px.x*.174+px.y*.11),cos(px.x*.071)+.5*sin(px.y*.13+px.x*.11))*6.
	if Geometry2D.is_point_in_polygon(px+off,west) or Geometry2D.is_point_in_polygon(px+off,east):return true
	for item in ISLETS:
		if (px+off*.45).distance_squared_to(Vector2(item.x,item.y))<item.z*item.z:return true
	return false
