extends "res://chronicle/families34.gd"
const OFFER="Проверить колею"
const INTRO="Доставить доски и сверить память Камней Душ"
enum {CARAVAN=1,CART,STONE,SHOWER,BOAT,END}
const HIGH=[Vector3(-1.167,.412,.0),Vector3(-.607,.412,-.631),Vector3(.167,.412,-.652),Vector3(.781,.412,-.451),Vector3(1.197,.412,.013)]
const LOW=[Vector3(-1.167,.412,.0),Vector3(-.636,.412,.159),Vector3(.087,.412,.132),Vector3(.656,.412,.073),Vector3(1.197,.412,.013)]
const RIPPLES=[Vector3(-.813,.19,-.527),Vector3(-.023,.19,-.546),Vector3(.751,.19,-.518),Vector3(1.051,.19,.114),Vector3(.693,.19,.668),Vector3(-.174,.19,.672),Vector3(-.993,.19,.371)]
const PALM=Vector3(.694,.233,.523)
# A short automatic observation, never a timing test. Manual mode
# traverses precisely the same ripples with no deadline.
class Shower extends Node:
	var owner_trail:WeakRef
	var site_ref:WeakRef
	var elapsed:=0.
	func _ready():process_mode=Node.PROCESS_MODE_ALWAYS
	func _process(dt:float):
		var t=owner_trail.get_ref()
		var n=site_ref.get_ref()
		if t==null or n==null or not n.is_visible_in_tree() or not t.mines.close_up(t):return
		var room=t.mines.room
		if t.index!=25 or room.stage!=room.SHOWER or room.site(t)!=n or room.data.manual or room.data.drops>=8:return
		elapsed+=dt
		if elapsed<.595:return
		elapsed=0.
		room.observe(t)
		t.g.hud.queue_redraw()

var progress:=0
var wrong:=false

func reset():
	stage=0
	note=""
	data={"lane":0,"axle":0,"drops":0,"manual":0,"repaired":0,"seen":0}
	progress=0
	wrong=false

func opening(t)->int:
	_track(t)
	return CARAVAN

func _track(t):
	data.lane=int(t.g.world26.profile(6).get("route",false))
	data.repaired=int(t.g.world26.works.get(6,0)>0)

func marker()->String:
	if stage in [STONE,SHOWER,BOAT]:return "witness26"
	return "passage25"

func validate(_t):
	data.lane=clampi(data.lane,0,1)
	data.axle=clampi(data.axle,0,4)
	data.drops=clampi(data.drops,0,8)
	data.manual=clampi(data.manual,0,1)
	data.repaired=clampi(data.repaired,0,1)
	data.seen=clampi(data.seen,0,1)
	if stage> CART and data.axle!=4:stage=CART
	if stage==END:stage=CARAVAN
	progress=data.axle

func title(t)->String:
	match stage:
		CARAVAN:return "Ось под грузом"
		CART:return "Сухая колея" if data.lane else "По настилу"
		STONE:return "Чьё это утро?"
		SHOWER:return "Дождь по кругу"
		BOAT:return "Рука на воде"
	return "Семь капель" if t.choice(25)==0 else "Чужая печать"

func hint()->String:
	if marker()=="witness26":return "Иди за повозкой к смотрителю алтаря. Проверь, что запомнил камень."
	return "У кромки леса ждёт обоз с досками. Помоги ему выбраться из колеи."

func coda(t)->Array:
	var road:="Доски приехали сухой колеёй." if t.mines.wagon26==2 else "Обоз прошёл по настилу."
	var sound:="На переправе по-прежнему тихо." if t.ford.bell==2 else "Отбой ещё слышен из-за поворота." if t.ford.bell==1 else "Сторож проводил обоз к дому."
	return [road,sound]+(["Дождь в камне повторяется.","Значит, кто-то спрятал остаток","утра после седьмой капли."] if t.choice(25)==0 else ["В отражении видна чужая печать.","Кто-то приложил к воде руку,","пока Ива смотрела на лодку."])

func speak(t):
	match stage:
		CARAVAN:say(t,0)
		CART:say(t,1)
		STONE:t.house.say(t,"В камне каждое утро начинается одинаково. Найди, кто его замкнул.","Смотритель")
		SHOWER:t.house.say(t,"Я запомнил первую каплю. Дальше слушай глазами. Куда вернётся дождь?","Мел")
		BOAT:t.house.say(t,"На лодке никого. Присмотрись к воде под бортом.","Смотритель")
		END:t.house.say(t,"Сосны качаются. Под килем плывёт целый лес.","Мел")

func lane()->Array:return HIGH if data.lane else LOW

func _finish(t,answer:int):
	t.mines.wagon26=1+data.lane
	if t.house.lumber==0:t.house.lumber=2
	decide(t,answer)

func observe(t):
	data.drops=mini(8,data.drops+1)
	_rain(site(t))
	t.g.sound.play("echo")
	note="Первая капля оставила след у левого берега." if data.drops==1 else "На воде двойной круг." if data.drops==8 else ""

func press(t,key:String):
	match stage:
		CARAVAN:
			if key=="road":
				_track(t)
				t.mines.start(t,CART)
		CART:
			if key=="haul":
				if data.axle!=4:note="Оба колеса должны пройти развилку."
				else:t.mines.start(t,STONE)
			if key=="reset":
				data.axle=0
				progress=0
				_track(t)
				_axle(site(t),0)
				note=""
		STONE:
			if key in ["rain","shore"]:t.mines.start(t,SHOWER if key=="rain" else BOAT)
		SHOWER:
			if key in ["manual","play"]:
				data.manual=int(key=="manual")
				data.drops=0
				site(t).get_node("Shower").elapsed=0.
				note=""
				_rain(site(t))
			if key=="drop" and data.manual:observe(t)
			if key in ["seven","eight"]:
				if data.drops<8:note="Продолжай, пока капля не вернётся на первое место."
				elif key=="eight":note="Восьмая капля упала туда же, куда первая. Считай только разные следы."
				else:_finish(t,0)
			if key=="other":t.mines.start(t,STONE)
		BOAT:
			if key=="palm":
				data.seen=1
				site(t).get_node("Signet").show()
				note="На пальце печатка. Чья рука чужая?"
			if key=="hull":note="В лодке только вёсла. Чья тогда ладонь в воде?"
			if key=="seal":
				if data.seen:_finish(t,1)
				else:note="Коснись отражения под бортом."
			if key=="other":t.mines.start(t,STONE)

func grab(t,p:Vector2)->bool:
	if stage!=CART or data.axle==4:return false
	if point(t,lane()[data.axle]).distance_to(p)>66.:return false
	progress=data.axle
	wrong=false
	return true

func drag(t,p:Vector2):
	if progress==4:return
	var path:=lane()
	var next:=point(t,path[progress+1])
	var here:=point(t,path[progress])
	if p.distance_to(next)<42.:
		progress+=1
		_axle(site(t),progress)
		return
	if Geometry2D.get_closest_point_to_segment(p,here,next).distance_to(p)>65.:wrong=true

func cancel(t):
	if stage==CART and site(t)!=null:_axle(site(t),data.axle)
	progress=data.axle
	wrong=false

func release(t):
	if wrong:
		note="Ступица задела край. Веди от следа к следу, без срезов."
		cancel(t)
		return
	if progress>data.axle:t.g.sound.play("step")
	else:note="Веди за ось к ближайшей белой отметке."
	data.axle=progress
	if progress==4:note="Груз цел. У алтаря ждёт смотритель."

func _axle(n,k:int):
	var cart=n.get_node("Cart")
	var line:=lane()
	cart.position=line[k]
	var delta:Vector3=line[mini(4,k+1)]-line[maxi(0,k-1)]
	cart.rotation.y=atan2(-delta.z,delta.x)
	for i in 4:n.get_node("Ruts"+str(i)).visible=k>i

func _tracks(n,tool,detour:bool,all:bool):
	var path:=HIGH if detour else LOW
	for i in 4:
		var p:=Pieces.new()
		for s in [-1.,1.]:
			var shift:=Vector3(.0,-.127,.089*s)
			p.rod(path[i]+shift,path[i+1]+shift,.018,p.EBONY,p.WOOD,7)
		tool.part(n,p,"Ruts"+str(i)).visible=all
	var ground:=Pieces.new()
	for i in 11:
		var x:float=(i-5)*.226
		if not (detour and i in [4,5,6]):ground.box(x,.212,.147,.217,.094,.676,ground.vary(ground.OAK),ground.WOOD)
	for i in 4:
		var a:Vector3=HIGH[i]-Vector3.UP*.271
		var b:Vector3=HIGH[i+1]-Vector3.UP*.271
		ground.rod(a,b,.119,ground.COPPER,ground.STONE,9)
	for v in path:
		ground.jewel(v.x,.312,v.z,.048,ground.CHALK,ground.LIGHT)
	tool.part(n,ground,"SideRoad" if detour else "Planks")

func _cart(n,tool):
	var p:=Pieces.new()
	p.box(0,0,0,.524,.084,.301,p.BEAM,p.WOOD)
	for k in 3:p.box(0,.066+k*.069,0,.651-.029*k,.055,.197,p.OAK,p.WOOD)
	for s in [-1.,1.]:
		var at:=Vector3(0,-.016,.166*s)
		p._hoop(at,.146,.033,.021,p.BRONZE)
		for i in 6:p.rod(at,at+Vector3(.113,0,0).rotated(Vector3.BACK,i*PI/3.),.014,p.BEAM,p.WOOD,6)
	tool.part(n,p,"Cart")
	_axle(n,data.axle)

func _rain(n):
	for i in 7:
		n.get_node("Circle"+str(i)).visible=data.drops>i
		n.get_node("Drop"+str(i)).visible=data.drops>0 and i==(data.drops-1)%7
	n.get_node("Return").visible=data.drops==8

func _rainset(n,tool):
	for i in 7:
		var p:=Pieces.new()
		p._hoop(Vector3.ZERO,.202,.023,.011,p.PALE)
		tool.part(n,p,"Circle"+str(i),RIPPLES[i]).rotation.x=PI*.5
		var q:=Pieces.new()
		q.jewel(0,.07,0,.104,q.PALE,q.LIGHT)
		tool.part(n,q,"Drop"+str(i),RIPPLES[i])
	var extra:=Pieces.new()
	extra._hoop(Vector3.ZERO,.288,.035,.019,extra.BRASS)
	tool.part(n,extra,"Return",RIPPLES[0]).rotation.x=PI*.5
	_rain(n)

func _boat(n,tool):
	var p:=Pieces.new()
	p.box(-.321,.212,-.374,1.453,.134,.49,p.OAK,p.WOOD)
	for s in [-1.,1.]:
		p.rod(Vector3(-1.223,.445,-.374),Vector3(-.772,.362,-.374+s*.254),.074,p.BEAM,p.WOOD,8)
		p.rod(Vector3(-.772,.362,-.374+s*.254),Vector3(.387,.362,-.374+s*.254),.074,p.BEAM,p.WOOD,8)
		p.rod(Vector3(.387,.362,-.374+s*.254),Vector3(.711,.481,-.374),.074,p.BEAM,p.WOOD,8)
	for k in 3:p.box(-.816+.437*k,.342,-.374,.113,.054,.496,p.CHALK,p.WOOD)
	tool.part(n,p,"Hull")
	var palm:=Pieces.new()
	palm.box(.0,0,0,.353,.051,.313,palm.PALE,palm.GLASS)
	for j in 4:
		var a:=Vector3((j-1.5)*.098,0,-.088)
		palm.rod(a,a+Vector3((j-1.5)*.041,0,-.289-.055*cos(j*.99)),.043,palm.PALE,palm.GLASS,7,.025)
	palm.rod(Vector3(-.141,0,-.064),Vector3(-.314,0,-.166),.059,palm.PALE,palm.GLASS,8,.032)
	tool.part(n,palm,"Hand",PALM)
	var ring_=Pieces.new()
	ring_.band(-.061,-.226,.014,.082,.056,ring_.BRASS,ring_.METAL,11)
	ring_.jewel(-.061,.096,-.226,.058,ring_.WINE,ring_.CLOTH)
	tool.part(n,ring_,"Signet",PALM).visible=bool(data.seen)

func setup(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	match stage:
		CARAVAN:
			wagon(t,n,tool)
			speaker(n,"mason","Tim",Vector3(-1.106,.183,.039),.356)
		CART:
			_tracks(n,tool,bool(data.lane),false)
			_cart(n,tool)
		STONE:
			boards(n,tool)
			speaker(n,"gravekeeper","Keeper",Vector3(-.882,.227,.028),.588)
			mel(n,Vector3(.914,.227,-.096))
			var p:=Pieces.new()
			for k in 3:p.jewel((k-1)*.164,.35,.522,.108,p.PALE,p.LIGHT)
			tool.part(n,p,"Memories")
		SHOWER:
			_rainset(n,tool)
			var rain:=Shower.new()
			rain.name="Shower"
			rain.owner_trail=weakref(t)
			rain.site_ref=weakref(n)
			n.add_child(rain)
		BOAT:_boat(n,tool)

func outcome(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	_tracks(n,tool,t.mines.wagon26==2,true)
	var p:=Pieces.new()
	for k in 4:p.box(.027,.299+k*.087,.78,1.277,.079,.151,p.OAK,p.WOOD)
	tool.part(n,p,"Delivery")

func camera(_t)->Array:
	if stage in [CART,SHOWER,BOAT,END]:return [Vector3(0,.312,.0),Vector3(0,3.861,1.),7.923]
	return [Vector3(0,1.15,.011),Vector3(0,.338,1.),7.691]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		CARAVAN:
			caption(t,h,c,w,0)
			j._lines(h,[t.g.world26.profile(6).get("name","Лесная дорога"),"Колокол снят." if t.ford.bell==2 else "Отбой слышен вдали." if t.ford.bell else "В лесу тихо.","Ось под повозкой прогнулась.","Поведи её по следам старых колёс."],c+Vector2(0,11),w,21)
			h.button("mines34_road","Взяться за ось",c+Vector2(0,215),w,true,63)
		CART:
			caption(t,h,c,w,1)
			j._lines(h,["Перетяни повозку вдоль белых меток.","Можно остановиться на повороте.","Настил починен. Колокол ещё снят." if data.repaired and t.ford.bell==2 else "Через воду не срезать." if data.lane else "Колёса держи на досках."],c+Vector2(0,7),w,20)
			ring(h,point(t,lane()[data.axle]),39.)
			for i in range(data.axle+1,5):h.draw_circle(point(t,lane()[i]),9.,h.GOLD,true)
			info(t,h,c,w,141)
			pair(h,c,w,226,["reset","haul"],["К развилке","К алтарю"])
		STONE:
			j._lines(h,["«В камне каждое утро начинается","одинаково. Найди, кто его замкнул».","","Камни Душ в ладони смотрителя","сохранили по голосу Ивы.","Как узнать, кто здесь был?"],c+Vector2(0,-94),w,21)
			pair(h,c,w,217,["rain","shore"],["По дождю","По отражению"])
		SHOWER:
			j._lines(h,["Дождь вернётся к первой капле.","Сколько разных следов останется?","Капли   ·   "+str(data.drops)],c+Vector2(0,-118),w,20)
			info(t,h,c,w,27)
			if data.manual:pair(h,c,w,96,["play","drop"],["Сначала","Капля"])
			else:pair(h,c,w,96,["play","manual"],["Сначала","По капле"])
			h.button("mines34_other","Другой способ",c+Vector2(0,165),w,false,55)
			pair(h,c,w,235,["seven","eight"],["Семь","Восемь"])
		BOAT:
			j._lines(h,["На лодке никого. Кто оставил","отражение под бортом?","Коснись того, чему не место в воде."],c+Vector2(0,-95),w,21)
			interact(h,"hull",point(t,Vector3(-.365,.367,-.361)))
			interact(h,"palm",point(t,PALM))
			info(t,h,c,w,94)
			pair(h,c,w,210,["other","seal"],["Другой способ","Печать"])
