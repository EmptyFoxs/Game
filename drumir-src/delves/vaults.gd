extends RefCounted

# A separate expedition. Routes are drawn on a five by five lattice, a..e
# across the north to u..y in the south. Each word traces a connected arm.
# The first word leads from the stair to the final gallery, always at the
# eastern rim before mirroring. Other arms add circuits, shortcuts and wings.
# Title, material, objective, paths, switch and two caches, relic.
const ID=13
enum {KEY,PAIR,DUEL,RAID,ORDER,WARDEN}
const BOOK=[
 # Two water mains connected by locks
 ["Шлюзы полудня","canal",PAIR,"wrmhcde vqlgb bx xsnid glmn vwx","gsi","Золотой поплавок"],
 # A burrow with a fork at every den
 ["Нора Красноуха","bone",DUEL,"wrlfbgmnit lkpu gabc ihd sno","bpu","Зуб вожака"],
 # Spinal canal, ribs and cranium
 ["Хребет великана","bone",WARDEN,"wrmhcde rqpu rst lmn kfghij gbd ijo","fql","Позвонок титана"],
 # Broken street grid around a hollow plaza
 ["Рынок забытых имён","vault",KEY,"vqlgbcde lkpqrsnigh ntsx di vwx","xcg","Реестр горожан"],
 # Root, trunk, boughs
 ["Корни первоцвета","grove",ORDER,"wrmhij rfka hgb hmno ruv rxyt hcd","ayg","Живое семя"],
 ["Потайная куртина","keep",RAID,"uqkfabcdijo klt qrsmh higl dx tu","cmb","Лесной штандарт"],
 ["Гул колокольной ямы","karst",WARDEN,"wqkfaghnsto hcdin qrs lmg gb","asr","Камертон эха"],
 ["Колючий кордон","keep",DUEL,"upkglmrsnit vqgbc wmh ijde sto","kbd","Печать пограничья"],
 ["Три звериные тропы","grove",RAID,"uqmhdiot qlfabch rsnm gh rxwv","afd","Клык праматери"],
 ["Рассольная спираль","salt",KEY,"upkfabcde ejo tsrqlghinm oty","mgi","Соляная роза"],
 ["Горло красной печи","ember",PAIR,"uqgcdint qrlfbcri lmno gh rsx","obx","Огненная глина"],
 ["Серебряный бастион","frost",ORDER,"wqlgbchide qpkfgh rsni xstj wmx","fsc","Звезда дозора"],
 ["Веер золотых жил","gold",RAID,"vmhijo mkfa mgb mhc mid mnrst","ado","Слиток основателя"],
 ["Собор озёр","lake",WARDEN,"wpkghcino pkfa glrs niht cr","asl","Слеза Арха"],
 ["Верфи вольных капитанов","wreck",KEY,"uqlmnode pqrs kfghij lgab mhs xts","bxj","Вольная грамота"],
 ["Крылья затмения","void",DUEL,"wrmgbainj pklhmno iq srst di","kds","Осколок ночи"],
 ["Паутина матриарха","drow",ORDER,"wrnicde rqlgbhi glmn mhsnr qpk","kcg","Первая нить"],
 ["Провал немого крика","void",RAID,"xspkfgcijnt sxwrqlm gbad mh","adq","Хрустальный голос"],
 ["Крестовый придел","shrine",PAIR,"wrmhcde fghij klmno abl rd ni pqrs","agp","Скрижаль клятвы"],
 ["Дорога погребальных лодок","crypt",WARDEN,"upqlmhide fklghb pqrsx so","fbx","Монета перевозчика"],
 ["Часы без стрелок","clock",ORDER,"wpkfbcdjot kmocm chw rgisqwp","gbs","Нулевая минута"],
 ["Киль затонувшей шхуны","wreck",KEY,"wmhij wqkfchg hnsw lmn rs","fqn","Карта мелей"],
 ["Медный водоворот","mine",RAID,"wpkfbhdjnt lmghin qrsn ph sx","ibq","Сердце горна"],
 ["Призма рассвета","crystal",PAIR,"vlgchino lmpqrsn glbn di hm","pbd","Солнечная грань"],
 ["Лилия прилива","grove",WARDEN,"wrmgahnjo mlfhm nhid rsx mhc","adx","Жемчужный бутон"],
 ["Зубцы ледника","rime",DUEL,"upflbmhcnie qrm vkp stn hij","fts","Лёд первой зимы"],
 ["Тень маяка","wreck",ORDER,"wqgbcde qpkfhc lmnid tsrql nx","fxt","Последний фитиль"],
 ["Каре молчаливой стражи","keep",PAIR,"upkfabcdijo pqrs ok ghimlg rn","bms","Жезл коменданта"],
 ["Следы семи когтей","drow",KEY,"vqlgbhmno pkfa wrhc xsid ytjio srm pq","ady","Кошачий глаз"],
 ["Окаменелая крона","karst",RAID,"wrlgcdiot lgfa lmhn cef hi rsx","afx","Янтарное кольцо"],
 ["Пять печатей Инферно","ember",WARDEN,"wkcdtfo wmhd mkp nsrm ri","pds","Печать Асмодея"],
 ["Щит южных ворот","keep",DUEL,"wqkfabchij wsot tnsr mhlq nmid","adr","Орден ветерана"],
 ["Лист Йаванны","grove",PAIR,"wplgcdino wrmhc fghij qmns wst","fqs","Капля жизни"],
 ["Зелёный отвес","crystal",ORDER,"vqlhdiot mhcbgfkl nmsx rq ni","fxd","Диск из нефрита"],
 ["Предел Стоединого","shrine",WARDEN,"wrgcino rpklghcd jmhn qstn hmr","kdq","Осколок щита"],
 ["Шествие безликих","vault",DUEL,"upqlghcde ghij lmn pkfabc rsnt yxwv qv","fny","Лик из мрамора"]]

static func title(i:int)->String:return BOOK[i][0]
static func rule(i:int)->int:return BOOK[i][2]

static func build(p):
	var id:int=p.region_id
	var spec:Array=BOOK[id]
	var rule_id:int=spec[2]
	var paths:PackedStringArray=spec[3].split(" ")
	var chosen:String=spec[4]
	var stair:String=paths[0][0]
	var end:String=paths[0].right(1)
	var side:int=1 if id%2==0 else -1
	p.gate_side=side
	var points:={}
	var free:=[]
	for label in "".join(paths):
		if points.has(label):continue
		var n:=label.unicode_at(0)-97
		var c:=Vector2i((n%5-2)*12*side,(floori(n/5.)-2)*17)
		if label!=stair and label!=end:
			c+=Vector2i(p.rng.randi_range(-1,1),p.rng.randi_range(-2,2))
		points[label]=c
		p.halls["A" if label==stair else label]=c
		var radius:int=5 if label==stair else (4 if label==end else p.rng.randi_range(3,5))
		if not p.natural and n%3==0:
			# Long halls broken up by two pairs of piers.
			for x in range(-4,5):
				for y in range(-6,7):
					if absi(x)!=3 or absi(y)!=3:p._floor_at(c+Vector2i(x,y))
		else:
			p._chamber(c,radius,p.natural)
			if p.natural:
				# A ragged circle can leave a lone, diagonally connected tile.
				# Join it directly to the inner ring along the larger axis.
				for y in range(-radius,radius+1):
					for x in range(-radius,radius+1):
						if not x or not y or not p.open(c+Vector2i(x,y)):continue
						if p.open(c+Vector2i(x-signi(x),y)) or p.open(c+Vector2i(x,y-signi(y))):continue
						p._floor_at(c+(Vector2i(x-signi(x),y) if absi(x)>=absi(y) else Vector2i(x,y-signi(y))))
		if label!=stair and label!=end and not chosen.contains(label):free.append(label)
	for path in paths:
		for k in range(1,path.length()):
			var a:Vector2i=points[path[k-1]]
			var b:Vector2i=points[path[k]]
			if p.natural:p._passage(a,b,1)
			else:p.routes.append(p._tunnel(a,b,2 if k%4==0 else 1))
	# Keep one unbroken strip of rock between the gallery and the vault.
	for y in range(-p.half,p.half):
		for x in range(31,p.half):p.cells[(y+p.half)*p.span+side*x+p.half]=0
	var near:Vector2i=points[end]
	var chamber:=Vector2i(side*38,near.y)
	p._chamber(chamber,5,false)
	p._tunnel(near,chamber,1)
	var gate:=Rect2(Vector2(side*31-.5,near.y-1.5),Vector2(1,3))
	var sites:=[]
	var origin:Vector2i=points[stair]
	p._site(sites,"exit","На поверхность",origin+Vector2i(0,3))
	p._site(sites,"secret","Поднять решётку",points[chosen[0]])
	p._site(sites,"chest",["Ключ от решётки","Лунная печать","Трофеи","Забрать припасы","Первая руна","Дар стража"][rule_id],points[chosen[1]])
	p._site(sites,"chest2",["Забрать припасы","Солнечная печать","Запас вожака","Военный сундук","Вторая руна","Сундук"][rule_id],points[chosen[2]])
	p._site(sites,"relic",spec[5],chamber+Vector2i(2*side,0))
	if rule_id==DUEL:p._site(sites,"boss","Хранитель ключа",points[free.pop_front()])
	if rule_id==WARDEN:p._site(sites,"boss","Страж реликвии",chamber+Vector2i(-2*side,0))
	var enemies:=[]
	for label in free+[chosen[1],chosen[2],end]:
		if enemies.size()>=8:break
		var here:Vector2=Vector2(points[label])+Vector2.UP*2.
		if here.distance_to(Vector2(origin))>10.:enemies.append(here)
	var traps:=[]
	for route in p.routes:
		if traps.size()>=5:break
		var spot:=Vector2(route[floori(route.size()*.5)])
		if spot.distance_to(Vector2(origin))<8.:continue
		var safe:=true
		for site in sites:
			if spot.distance_to(site.pos)<3.:safe=false
		for old in traps:
			if spot.distance_to(old)<6.:safe=false
		if safe:traps.append(spot)
	if p.flooded or p.theme=="karst":
		for y in range(-41,42):
			for x in range(-40,41):
				var cell:=Vector2i(x,y)
				if x*side<30 and not p.open(cell) and sin(x*.21+y*.14+id)+cos(y*.16)>.1:p.pools[cell]=true
	p.result={"title":spec[0],"layout":ID,"mode":0,"start":Vector2(origin),"bounds":Rect2(-p.half,-p.half,p.span,p.span),
		"walls":p._walls(),"sites":sites,"gate":gate,"enemies":enemies,"traps":traps}
