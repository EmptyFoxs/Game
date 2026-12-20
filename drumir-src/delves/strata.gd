extends RefCounted

# Lower-case names here describe the local craft used to build the room.
# The same complex can cross several strata; each step has its own route.
const BOOK=[
 ["Колодцы Ясного города","Дозорная цистерна|Палата ключника","canal crypt"],
 ["Норы падальщиков","Костяной лог","bone"],
 ["Костяные казематы","Сухой ров|Галерея рёбер|Чёрный трон","keep bone crypt"],
 ["Подземный город","Западная арка|Площадь теней|Сгоревший дворец","keep vault ember"],
 ["Родники под корнями","Роща светляков","grove"],
 ["Ходы Лесного замка","Разбитый бастион|Сердце дуба","keep grove"],
 ["Залы эха","Слепое озеро|Серый лабиринт","karst crystal"],
 ["Форт на рубеже","Старая застава","keep"],
 ["Логово древней чащи","Капище зверя|Подземный бор","bone grove"],
 ["Грот солеваров","Каменная соль|Рассольный колодец","salt canal"],
 ["Провал красных скал","Гончарные печи|Река огня|Чертог пепла","mine ember keep"],
 ["Серебряное подгорье","Ледяной пост|Серебряная жила|Свод хранителя","rime mine frost"],
 ["Золотые рудники Эльдорадо","Надшахтный двор|Вагонная штольня|Золотая жила|Чёрное ущелье","mine mine gold ember"],
 ["Пещеры Арха","Пасть горы|Подземное озеро|Хрустальный лес|Собор под скалой","karst lake crystal vault"],
 ["Подполье Фритауна","Склад у причала|Сборный двор","wreck keep"],
 ["Чертоги сумерек","Тропа пепла|Чёрный алтарь|Око бездны","ember crypt void"],
 ["Подземья Изначального","Арки дроу|Ювелирные своды|Портальный зал","drow crystal vault"],
 ["Провал Страха","Расселина|Гнездовье|Омут шёпота","void bone lake"],
 ["Подклеть Первохрама","Обваленный придел|Галерея свечей|Предел алтаря","keep shrine vault"],
 ["Курганы забвения","Зал погребения|Могильник|Пустошь костей","crypt bone void"],
 ["Склеп Хроноса","Сломанные куранты|Архив веков|Маятниковый зал|Хранилище времени","clock crypt clock clock"],
 ["Контрабандный ход","Разбитая шхуна","wreck"],
 ["Медные выработки","Старый рудовоз|Сердце плавильни","mine ember"],
 ["Стеклянный лабиринт","Песчаная форма|Гранёные зеркала","salt crystal"],
 ["Сад под водой","Затопленная оранжерея","grove"],
 ["Ледяные катакомбы","Синяя трещина|Морозный грот|Холодный бастион","rime frost keep"],
 ["Маяк без огня","Последняя вахта|Логово прилива|Чёрный прибой","wreck lake void"],
 ["Темница Серого Бастиона","Караульный пост|Камеры узников","keep crypt"],
 ["Тайники Замка Котов","Тропа когтей|Зал клана","drow vault"],
 ["Окаменелые корни","Разлом в скалах","grove"],
 ["Бездна Асмодея","Жерло Инферно|Двор палачей|Чертог Асмодея","ember bone void"],
 ["Редут ветеранов","Лестница стражи|Последняя баррикада","keep mine"],
 ["Сады Йаванны","Лесные залы|Источник жизни","grove lake"],
 ["Подножие Столба","Зелёные копи|Нефритовый зал","gold crystal"],
 ["Щит Стоединого","Расколотый неф|Край Хаоса|Зал обета","shrine void vault"],
 ["Усыпальница статуй","Застывший караул|Спящий пантеон","crypt vault"]]
# wall, passage, beacon, water or seam
const PALETTE={
 "karst":["575c78","abb3a6","52ffff","136e79"],
 "lake":["496583","939db5","84ffc0","007fa0"],
 "crystal":["6c6188","b3b0d0","b799ff","264cb3"],
 "mine":["81716b","afa188","ffbe43","244955"],
 "gold":["846b54","b29a70","ffe168","194646"],
 "crypt":["6b6271","b3ac9d","9feff2","15394c"],
 "bone":["746a67","afa795","ff8052","832629"],
 "clock":["675581","bcb6ba","60dbc6","3e2d71"],
 "grove":["455652","a5ba8e","a9f853","176767"],
 "canal":["566174","acaca7","ffe597","127984"],
 "keep":["786975","bbb2ad","ff8143","1a4051"],
 "vault":["6b6581","b9b3a5","7cceff","244b83"],
 "shrine":["674850","b5a286","ffcc62","97352d"],
 "salt":["8c938f","c5c6b6","7edacd","148a94"],
 "ember":["684b49","a87765","ff962e","ea491a"],
 "rime":["7489a7","c7dce1","90ffff","246097"],
 "frost":["628bb2","bddeff","b2feff","0b6587"],
 "drow":["514461","8f87a9","d97fff","57267e"],
 "void":["464262","9997ac","e877fb","592495"],
 "wreck":["516872","a09e83","e9ba62","137b90"]}

# Rooms branch off at real junctions. A is the stairhead, the last point
# of the first arm is the main encounter. The barred side room is separate.
const PLANS=[
 ["ABCEHJ","BDFI","EGF","IJ"],
 ["ACBGFI","CEH","BD","GJ"],
 ["ADFGEH","BGC","BC","BD","CJ","FJ"],
 ["ABGJ","BCEH","BDFI","EGF"],
 ["ACEDFI","CB","DGJH","EG"],
 ["ADBEHJ","DFG","BG","CE","AC","FI"],
 ["ACBGJH","CE","EF","GDF","FI"],
 ["ABDFIJ","BCEH","EH","GI","CG"],
 ["ACEDFGJ","BE","GH","BI","BD"],
 ["ADFCHE","ABG","CG","FJ","HJ"],
 ["ABGEHJ","BDIF","BC","GJ","CE"],
 ["ADFJH","FB","BC","CEG","JI"],
 ["ACBDFIGJ","BG","CEH"],
 ["ABCEHGFI","DB","DG","HJ"],
 ["ADBGFIJ","BC","CEH","EH","EG"],
 ["ABEGIJH","BC","BD","CE","DF","GJ"],
 ["ACGFDIJ","CE","BG","BH","JG"],
 ["ADBEHGI","DF","CE","FG","HJ"],
 ["ABGHJ","GE","GF","AC","AD","CE","DF","FI"]]
const ANCHORS={"A":Vector2i(0,17),"B":Vector2i(0,6),"C":Vector2i(-11,9),"D":Vector2i(11,9),
 "E":Vector2i(-12,-4),"F":Vector2i(12,-4),"G":Vector2i(0,-5),"H":Vector2i(-11,-16),
 "I":Vector2i(11,-16),"J":Vector2i(0,-17)}
const SIZE=54
const HALF=27
var half:=HALF
var span:=SIZE
var cells:=PackedByteArray()
var halls:={}
var routes:=[]
var pools:={}
var theme:=""
var colors:=[]
var seed_value:=0
var rng:=RandomNumberGenerator.new()
var region_id:=0
var floor_id:=0
var natural:=false
var flooded:=false
var mine:=false
var result:Dictionary
var gate_side:=1

# Seed zero is exactly the 0.11 floor. Replay layouts are stable across
# loads, deaths and stair travel. Only a confirmed restart changes the seed.
const LAYOUTS:=12
const Vault=preload("res://delves/vaults.gd")
const MODES:=["","Гвардия","Частокол","Казна"]
const RULES:=["","Элитный боец на каждом этаже. Награда за него — 2 кристалла.",
	"Больше ловушек. В каждом тайнике с реликвией лежит жемчужина.",
	"Дополнительный дозор. Перебей всех врагов на этаже до открытия сундуков, чтобы получить по 20 серебра сверху."]
func _init(id:int,level:int,layout:=0):
	var is_vault:=layout==Vault.ID
	if not is_vault:layout=clampi(layout,0,LAYOUTS)
	var mode:=1+(layout-1)%3 if layout else 0
	region_id=id
	floor_id=level
	seed_value=id*1777+level*761+407+layout*53681
	rng.seed=seed_value
	var volume:Array=BOOK[id]
	var chapters:PackedStringArray=volume[1].split("|")
	var last:=level==chapters.size()-1
	theme=Vault.BOOK[id][1] if is_vault else volume[2].split(" ")[level]
	for hue in PALETTE[theme]:colors.append(Color(hue))
	natural=theme in ["karst","lake","salt","crystal","grove","rime","frost","bone","void","ember"]
	flooded=theme in ["canal","lake","wreck","salt","ember","frost","void","rime","grove"]
	mine=theme in ["mine","gold"]
	if is_vault:
		half=45
		span=half*2
		cells.resize(span*span)
		Vault.build(self)
		return
	cells.resize(SIZE*SIZE)
	var plan:Array=PLANS[(id*11+level*7+layout*5)%PLANS.size()]
	var finale:String=plan[0].right(1)
	var path:String="".join(plan)
	var mirror:int=-1 if (id+level+layout)%3==1 else 1
	for label in ANCHORS:
		if not path.contains(label):continue
		var point:Vector2i=ANCHORS[label]
		point.x*=mirror
		if label!="A":point+=Vector2i(rng.randi_range(-1,1),rng.randi_range(-1,1))
		halls[label]=point
		var radius:int=5 if label==finale else (4 if label=="A" else rng.randi_range(3,4))
		_chamber(point,radius,natural)
	var passages:={}
	for strand in plan:
		for i in range(1,strand.length()):
			var l:String=strand[i-1]
			var r:String=strand[i]
			if passages.has(l+r) or passages.has(r+l):continue
			passages[l+r]=true
			var start:Vector2i=halls[l]
			var end:Vector2i=halls[r]
			_passage(start,end,rng.randi_range(1,2))
	# Keep the release lever on the other side of the complex whenever possible.
	var side_key:String="E" if (id+level+layout)%2==0 else "F"
	if side_key==finale:side_key="F" if side_key=="E" else "E"
	var near:Vector2i=halls[side_key]
	gate_side=signi(near.x)
	# No random corridor may skirt the gate or touch a vault corner.
	if layout:
		for y in range(-HALF,HALF):
			for x in range(18,HALF):cells[(y+HALF)*SIZE+gate_side*x+HALF]=0
	var vault:=Vector2i(gate_side*22,near.y)
	_chamber(vault,3,false)
	_tunnel(near,vault,1)
	var gate:=Rect2(Vector2(gate_side*18-.5,near.y-1.5),Vector2(1,3))
	var free:=[]
	for name in halls:
		if name!="A" and name!=finale:free.append(name)
	var lever:String=free[0]
	for label in free:
		if halls[label].distance_squared_to(vault)>halls[lever].distance_squared_to(vault):lever=label
	free.erase(lever)
	if layout:
		for j in range(free.size()-1,0,-1):
			var alt:=rng.randi_range(0,j)
			var save=free[j]
			free[j]=free[alt]
			free[alt]=save
	var first:String=free[0]
	var second:String=free[-1]
	var sites:=[]
	_site(sites,"exit","На поверхность" if level==0 else "Подняться",halls.A+Vector2i(0,2))
	_site(sites,"boss" if last else "down","Страж глубин" if last else "Спуститься",halls[finale])
	_site(sites,"secret","Повернуть рычаг",halls[lever])
	_site(sites,"relic","Реликвия",vault)
	_site(sites,"chest","Открыть сундук",halls[first]+Vector2i(-1,0))
	_site(sites,"chest2","Взять добычу",halls[second]+Vector2i(1,0))
	var enemies:=[]
	for hall in free:
		var at:Vector2i=halls[hall]
		enemies.append(Vector2(at+Vector2i(0,-2)))
	if enemies.size()>5:enemies.resize(5)
	if mode==3:
		enemies.append(Vector2(halls[lever]+Vector2i(0,-2)))
		enemies.append(Vector2(halls[finale]+Vector2i(2,1)))
	var traps:=[]
	for route in routes:
		if traps.size()>=2+level+(2 if mode==2 else 0):break
		if route.size()<7:continue
		var pos:=Vector2(route[floori(route.size()*.5)])
		if pos.distance_to(Vector2(halls.A))<7.:continue
		var ok:=true
		for site in sites:
			if pos.distance_to(site.pos)<3.:ok=false
		for old in traps:
			if pos.distance_to(old)<4.:ok=false
		if ok:traps.append(pos)
	if layout:
		# A short route can miss every midpoint. Fall back to other clear
		# passage tiles, never a stair, spawn or interaction position.
		var want:=4+level if mode==2 else 1
		for path_tiles in routes:
			if traps.size()>=want:break
			for cell in path_tiles:
				var tile:=Vector2(cell)
				if not open(cell) or tile.distance_to(Vector2(halls.A))<7.:continue
				var free_tile:=true
				for site in sites:
					if tile.distance_to(site.pos)<2.5:free_tile=false
				for old in traps:
					if tile.distance_to(old)<3.:free_tile=false
				if free_tile:traps.append(tile)
				if traps.size()>=want:break
	# Some walls border natural waterways. Segments attached to the vault
	# remain solid all the way up to the portcullis.
	if flooded or theme=="karst":
		for z in range(-23,23):
			for x in range(-23,23):
				if x*gate_side>=16:continue
				var p:=Vector2i(x,z)
				var wave:=cos(z*.22+x*.14+id)*.6+sin(x*.26-z*.22+level)*.4
				if not open(p) and (wave>-.15 or (theme=="lake" and wave>-.68)):pools[p]=true
	var title:=chapters[level] if chapters.size()==1 else "%s  ·  %d/%d"%[chapters[level],level+1,chapters.size()]
	result={"title":title,"layout":layout,"mode":mode,"start":Vector2(halls.A),"bounds":Rect2(-27.,-27.,54.,54.),"walls":_walls(),
	 "sites":sites,"gate":gate,"enemies":enemies,"traps":traps}
func _site(out:Array,key:String,title:String,v:Vector2i):
	out.append({"key":key,"title":title,"pos":Vector2(v)})
func open(p:Vector2i)->bool:
	return abs(p.x)<half and abs(p.y)<half and cells[(p.y+half)*span+p.x+half]==1
func _floor_at(p:Vector2i):
	if abs(p.x)<half and abs(p.y)<half:cells[(p.y+half)*span+p.x+half]=1
func _chamber(c:Vector2i,r:int,organic:bool):
	for z in range(-r,r+1):
		for x in range(-r,r+1):
			if organic and Vector2(x,z).length()>r+rng.randf_range(-.42,.85):continue
			if not organic and abs(x)+abs(z)>2*r-2:continue
			_floor_at(c+Vector2i(x,z))
func _passage(a:Vector2i,b:Vector2i,r:int):
	if natural:
		var bend:=Vector2(a).direction_to(Vector2(b)).orthogonal()
		var mid:=Vector2i(((Vector2(a)+Vector2(b))*.5+bend*rng.randf_range(-2.8,2.8)).round())
		routes.append(_tunnel(a,mid,r)+_tunnel(mid,b,r))
	elif a.x==b.x or a.y==b.y:routes.append(_tunnel(a,b,r))
	else:
		var elbow:=Vector2i(a.x,b.y) if rng.randi()%2==0 else Vector2i(b.x,a.y)
		routes.append(_tunnel(a,elbow,r)+_tunnel(elbow,b,r))
func _tunnel(a:Vector2i,b:Vector2i,r:int)->Array:
	var distance:=maxi(absi(a.x-b.x),absi(a.y-b.y))
	var route:=[]
	for i in distance+1:
		var p:=Vector2i(Vector2(a).lerp(Vector2(b),float(i)/maxi(1,distance)).round())
		route.append(p)
		for y in range(-r,r+1):
			for x in range(-r,r+1):_floor_at(p+Vector2i(x,y))
	return route
func _walls()->Array[Rect2]:
	var walls:Array[Rect2]=[]
	var seen:={}
	for z in range(-half,half+1):
		var x:=-half
		while x<=half:
			if open(Vector2i(x,z)):
				x+=1
				continue
			var a:=x
			while x<=half and not open(Vector2i(x,z)):x+=1
			var key:=Vector2i(a,x)
			var n:int=seen.get(key,-1)
			if n!=-1 and walls[n].end.y==z-.5:
				walls[n].size.y+=1.
			else:
				seen[key]=walls.size()
				walls.append(Rect2(a-.5,z-.5,x-a,1.))
	return walls
