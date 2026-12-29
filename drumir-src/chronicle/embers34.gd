extends "res://chronicle/families34.gd"

const OFFER="Сверить номер дома"
const INTRO="Выслушать семьи у очага"
enum {ROAD=1,FACES,ASH,SHOP,END}
const CELL=Vector3(.216,.0,.243)
const FIRST=Vector3(-1.188,.94,-.605)
var dust:=0

func reset():
	stage=0
	note=""
	dust=0
	data={"heard":0,"line":2,"top":0,"low":0,"read":0}

func opening(_t)->int:return ROAD
func marker()->String:return "witness21" if stage==SHOP else "passage20"

func validate(t):
	data.line=clampi(data.line,0,2)
	data.heard&=3
	data.top&=0x3fffffff
	data.low&=0x3fffffff
	data.read=int(data.read>0 and readable())
	if stage==END:stage=ROAD
	if stage>=ASH and data.heard!=3:stage=FACES
	if stage==SHOP and not data.read:stage=ASH
	if stage>=FACES:t.house.heard|=data.heard

func title(t)->String:
	match stage:
		ROAD:return "Последняя подвода"
		FACES:return "У одного порога"
		ASH:return "Под слоем золы"
		SHOP:return "Отпечаток кровельщика"
	return "Новый изразец" if t.choice(20)==0 else "Памятная мерка"

func hint()->String:
	if stage==SHOP:return "Найди мастерскую Тима у нижней тропы. Сравни две половинки изразца."
	return "У приюта две семьи. Спроси о ключе и найди номер на изразце."

func _arrival(t)->String:
	if t.g.world26.profile(5).get("route",false):return "Обоз пришёл по объездной дороге. Нашёл под мешками осколок печной плитки."
	return "Обоз прошёл нижним настилом. В мешке с глиной нашёлся печной изразец."

func coda(t)->Array:
	var opening_lines:=["Тим придвинул табурет к печке.","У котелка Риты сушатся две пары","башмаков. На меньшей медная латка."] if t.choice(20)==0 else ["Тим дал девочке старую мерку.","Рита позвала её по имени. Соседи","перекинули доску через канаву."]
	return opening_lines+["«Этот дом помнит вас обоих».","Старый страж простёр ладонь","на стене, в кругу огня."]

func speak(t):
	match stage:
		ROAD:t.house.say(t,_arrival(t),"Возница")
		FACES:say(t,data.line)
		ASH:t.house.say(t,"Под копотью сохранился старый номер приюта. Не торопись сколоть глазурь.","Жрица")
		SHOP:t.house.say(t,"Мама не велела в мастерскую. Но там мальчик с медной латкой на башмаке. Он тоже замёрз.","Дочь Риты")
		END:t.house.say(t,"Этот дом помнит вас обоих.","Старый страж")

# 10 × 6 ash patches. A canceled gesture restores the crust.
func spot(i:int)->Vector3:return FIRST+Vector3(i%10*CELL.x+CELL.x,0,(i/10)*CELL.z)

func mask()->int:return data.top|(data.low<<30)
func readable()->bool:
	var cleared:=0
	for i in 60:
		if i%10 in [0,9]:continue
		if mask()&(1<<i):cleared+=1
	return cleared>=34

func _sweep(t,pos:Vector2):
	var radius:=point(t,spot(0)).distance_to(point(t,spot(1)))*1.66
	for i in 60:
		if (dust|mask())&(1<<i):continue
		if point(t,spot(i)).distance_to(pos)<=radius:
			dust|=1<<i
			site(t).get_node("Ash"+str(i)).hide()

func grab(t,p:Vector2)->bool:
	if stage!=ASH or data.read:return false
	for i in 60:
		if point(t,spot(i)).distance_to(p)<49.:
			_sweep(t,p)
			return true
	return false

func drag(t,p:Vector2):_sweep(t,p)
func cancel(t):
	dust=0
	if stage==ASH and site(t)!=null:
		for i in 60:site(t).get_node("Ash"+str(i)).visible=not bool(mask()&(1<<i))

func release(t):
	data.top|=dust&0x3fffffff
	data.low|=dust>>30
	dust=0
	note="Проступили две цифры. В каком порядке они идут?" if readable() else "Смахни ещё немного золы с середины."
	t.g.sound.play("step")

func press(t,key:String):
	match stage:
		ROAD:
			if key=="meet":t.mines.start(t,FACES)
		FACES:
			if key in ["rita","tim"]:
				data.line=int(key=="tim")
				data.heard|=1<<data.line
				t.house.heard|=1<<data.line
				site(t).get_node("Rita" if data.line==0 else "Tim").respond("open")
				say(t,data.line)
			elif key=="wax":
				if data.heard==3:t.mines.start(t,ASH)
				else:note="Выслушай каждого у порога."
		ASH:
			if key in ["old","new"] and readable() and not data.read:
				if key=="old":
					data.read=1
					note="Под номером 71 проступил 17. Один дом, две записи."
					t.g.sound.play("chime")
				else:note="Это новый номер. Смотри на черты под золой."
			if data.read:
				if key=="stove":decide(t,0)
				if key=="shop":t.mines.start(t,SHOP)
		SHOP:
			if key=="pass":decide(t,1)

func _tile(n,tool):
	bench(n,tool)
	var p:=Pieces.new()
	p.box(0,.862,0,2.284,.07,1.574,p.COPPER,p.STONE)
	p.box(0,.906,0,2.179,.025,1.457,p.CHALK,p.STONE)
	for s in [-1.,1.]:
		p.box(s*1.118,.913,.0,.051,.04,1.57,p.WINE,p.STONE)
		p.box(.0,.913,s*.752,2.24,.04,.049,p.WINE,p.STONE)
	for stroke in [[-.813,-.213,-.53,-.455],[-.53,-.455,-.53,.422],[-.748,.422,-.31,.422],[.167,-.46,.829,-.46],[.829,-.46,.292,.447],[.292,-.021,.737,-.021]]:
		p.rod(Vector3(stroke[0],.922,stroke[1]),Vector3(stroke[2],.922,stroke[3]),.036,p.TEAL,p.STONE,8)
	tool.part(n,p,"OldNumber")
	# The same tiny mesh is reused for a row of loose ash. No new
	# textures or image readbacks are required on the phone.
	for k in 3:
		var q:=Pieces.new()
		q.box(0,.025,0,CELL.x+.002,.052,CELL.z+.002,q.SLATE.darkened(.19+.047*k),q.STONE)
		for j in 4:q._slag(.068*cos(j*2.17),.037,.086*sin(j*3.58),.055,.067,q.vary(q.SLATE))
		var first=tool.part(n,q,"Ash"+str(k),spot(k))
		for i in range(k,60,3):
			var ash=first if i==k else first.duplicate()
			if i!=k:
				ash.name="Ash"+str(i)
				n.add_child(ash)
			ash.position=spot(i)
			ash.visible=not bool(mask()&(1<<i))

func _shop(n,tool):
	var p:=Pieces.new()
	for x in [-.545,.545]:
		p.band(x,.147,.075,.055,.829,p.BEAM,p.WOOD,8)
		p.band(x,.548,.075,.055,.829,p.BEAM,p.WOOD,8)
	p.box(.0,.911,.349,1.28,.118,.59,p.OAK,p.WOOD)
	p.rod(Vector3(-.19,1.,.311),Vector3(.496,1.,.366),.042,p.BEAM,p.WOOD,8)
	p.box(.429,1.075,.341,.141,.149,.338,p.IRON,p.METAL)
	p.box(-.363,1.017,.47,.39,.083,.269,p.COPPER,p.STONE)
	p.box(-.36,1.022,.174,.39,.082,.294,p.CHALK,p.STONE)
	tool.part(n,p,"Workshop")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==ASH:
		_tile(n,tool)
		return
	porch(n,tool)
	if stage==ROAD:
		wagon(t,n,tool)
		speaker(n,"courier","Driver",Vector3(-1.156,.05,.236),.494)
	elif stage==FACES:family(n)
	else:
		_shop(n,tool)
		var child=speaker(n,"courier","Daughter",Vector3(-1.03,.054,.322),.776)
		child.scale=Vector3.ONE*.66
		speaker(n,"mason","Tim",Vector3(1.139,.047,.216),-.615)

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	family(n)
	if t.choice(20)==1:
		_shop(n,tool)
		return
	var p:=Pieces.new()
	p.box(0,.128,.343,.675,.128,.587,p.COPPER,p.STONE)
	for i in 9:
		var q:=Vector3(.439,0,0).rotated(Vector3.UP,i*TAU/9.)
		p._slag(q.x,.051,.325+q.z,.19,.179,p.SLATE)
	for x in [-.419,.419]:p.rod(Vector3(x,.069,.334),Vector3(0,1.275,.331),.044,p.BEAM,p.WOOD,9)
	p.rod(Vector3(0,1.243,.33),Vector3(0,.916,.33),.022,p.IRON,p.METAL,8)
	p._hoop(Vector3(0,.739,.33),.256,.024,.027,p.IRON)
	p.ring(0,.33,.387,.177,.598,.283,p.IRON,p.METAL,16)
	p.band(0,.33,.598,.284,.043,p.COPPER,p.METAL,16)
	tool.part(n,p,"Kettle")
	for i in 3:_glow(n,tool,Vector3((i-1)*.112,.107,.473),"Heat"+str(i))

func camera(_t)->Array:
	if stage==ASH:return [Vector3(0,1.048,0),Vector3(.0,2.546,1.),7.68]
	return [Vector3(0,1.124,.072),Vector3(.01,.318,1.),7.79]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		ROAD:
			t.g.wild.atlas._two_lines(h,_arrival(t),c+Vector2(0,-83),w,20,h.IVORY)
			j._lines(h,["Караульного увели в дозорку." if t.ford.guard==3 else "Караульный договорился об охране." if t.ford.guard else "Перевозчик остался с повозками.","На пороге стоят две семьи.","У каждой вещи на целый дом."],c+Vector2(0,18),w,21)
			h.button("mines34_meet","Подойти к семьям",c+Vector2(0,201),w,true,63)
		FACES:
			caption(t,h,c,w,data.line)
			j._lines(h,["Кому нужен очаг? Кто держит ключ?","Уже выслушаны   ·   "+("обе" if data.heard==3 else "одна" if data.heard else "никто")],c+Vector2(0,9),w,20)
			info(t,h,c,w,97)
			pair(h,c,w,161,["rita","tim"],["Рита","Тим"])
			h.button("mines34_wax","Изразец из обоза",c+Vector2(0,236),w,true,63)
		ASH:
			if data.read:
				j._lines(h,["У Риты квитанция за дом № 17.","У Тима тот же адрес под номером 71.","Две таблички вешали на один гвоздь.","","Вставить изразец в печь Риты","или сверить скол в мастерской?"],c+Vector2(0,-103),w,20)
				pair(h,c,w,232,["stove","shop"],["Залатать печь","К Тиму"])
			else:
				j._lines(h,["Над дверью номер 71. На обратной","стороне плитки старое клеймо.","","Потри изразец пальцем.","Какой номер под серой коркой?"],c+Vector2(0,-103),w,20)
				info(t,h,c,w,132)
				if readable():pair(h,c,w,232,["old","new"],["17","71"])
		SHOP:
			j._lines(h,["«Мама не велела в мастерскую.","Но там мальчик с медной латкой","на башмаке. Он тоже замёрз».","","У Тима под верстаком второй осколок.","Изломы подходят друг к другу."],c+Vector2(0,-96),w,21)
			h.button("mines34_pass","Дать Тиму изразец",c+Vector2(0,221),w,true,62)
