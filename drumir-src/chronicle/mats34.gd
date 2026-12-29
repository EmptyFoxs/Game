extends "res://chronicle/families34.gd"
const OFFER="Приготовить ночлег"
const INTRO="Обустроить спальные места и узнать тень"
enum {GUEST=1,MATS,GIVE,SHADOW,HAND,HEART,END}
const SLOTS=[Vector3(-1.019,.23,-.214),Vector3(.0,.23,-.214),Vector3(1.019,.23,-.214)]
const ROLL=Vector3(0,.199,.791)
const WRIST=Vector3(-1.065,.793,.213)
const ENDPOINT=Vector3(1.065,.793,.213)
const PALM=Vector3(.418,1.313,.422)
const YOUR=Vector3(-.814,.639,.498)
var cursor:=Vector2.ZERO
var holding:=false
var pulse:=0

func reset():
	stage=0
	note=""
	holding=false
	data={"plan":0,"host":0,"shelter":0,"count":0,"line":0}

func opening(t)->int:
	# Leave the stove, workbench, or connecting door accessible.
	data.host=blocked(t)
	return GUEST

func blocked(t)->int:return [1,0,2,1][t.house.owner]
func marker()->String:
	if stage in [SHADOW,HAND,HEART] and data.shelter==2:return "witness27"
	return "passage26"

func validate(t):
	data.plan&=7
	data.host=blocked(t)
	data.plan&=~(1<<data.host)
	data.count=clampi(data.count,0,9)
	data.line=clampi(data.line,0,1)
	data.shelter=t.house.lodging
	if stage==END:stage=GUEST
	if stage>=SHADOW and t.house.owner>0 and not t.house.lodging:stage=GIVE
	if stage>MATS and data.plan!=(7^(1<<data.host)):stage=MATS

func title(t)->String:
	match stage:
		GUEST:return "Две вязанки соломы"
		MATS:return "Оставь проход"
		GIVE:return "Кому отдать запас?"
		SHADOW:return "Мокрые следы"
		HAND:return "Чужая ладонь"
		HEART:return "За стеной шахты"
	return "Ожог" if t.choice(26)==0 else "Восьмой удар"

func hint()->String:
	if marker()=="witness27":return "В трактир за вторым одеялом. Смотри, куда уводит след тени."
	return "Проверь, где уложить путников, чтобы хозяева могли пройти к своим вещам."

func coda(t)->Array:
	var stay:="Семьи оставили свободную лежанку." if t.house.lodging==1 else "В трактире дешевле ночлег." if t.house.lodging==2 else "Ночлег остаётся в трактире."
	return [stay]+(["На ладони остался старый ожог.","Мел называет ширину шахтного рельса."] if t.choice(26)==0 else ["Восьмой удар пришёлся в такт","твоему пульсу. Стена дрогнула."])+["Один след ведёт к Просеке.","Второй обрывается у старой плиты.","Под ней первый язык колокола."]

func speak(t):
	match stage:
		GUEST:say(t,data.line)
		MATS:t.house.say(t,_keep(t),t.house.TIM if t.house.owner==2 else t.house.RITA)
		GIVE:say(t,1)
		SHADOW:t.house.say(t,"У тебя теперь две тени. Видишь, одна протянула руку?","Мел")
		HAND:t.house.say(t,"Я узнаю этот след. Такими рельсами везли руду из шахты.","Мел")
		HEART:t.house.say(t,"За семью шагами слышно сердце. Положи пальцы на запястье.","Мел")
		END:t.house.say(t,"Под этой плитой первый язык колокола.","Мел")

func _keep(t)->String:
	return ["Проход в трактире нужен трактирщице. Оставь середину свободной.","Не перекрывай печь слева. Ночью подброшу поленья.","К верстаку справа нужны проход и место под стружку.","У нас общий двор. Не загороди среднюю дверь."][t.house.owner]

func _full()->bool:return data.plan==(7^(1<<data.host))

func measure(k:int)->Vector3:return WRIST.lerp(ENDPOINT,k/9.)

func grab(t,p:Vector2)->bool:
	if stage==HEART:
		holding=p.distance_to(point(t,measure(data.count)))<69.
		pulse=data.count
		return holding
	if stage==MATS and not _full():holding=p.distance_to(point(t,ROLL))<67.
	elif stage==HAND:holding=p.distance_to(point(t,YOUR))<68.
	else:return false
	cursor=p
	return holding

func drag(t,p:Vector2):
	if stage==HEART:
		var width:=point(t,ENDPOINT).x-point(t,WRIST).x
		var k:=clampi(roundi((p.x-point(t,WRIST).x)*9./width),0,9)
		if k!=pulse:
			pulse=k
			_beat(site(t),pulse)
			t.g.sound.play("reply" if pulse==8 else "step")
		return
	cursor=p
	var base:=ROLL if stage==MATS else YOUR
	var u:=point(t,base+Vector3.RIGHT)-point(t,base)
	var v:=point(t,base+(Vector3.BACK if stage==MATS else Vector3.UP))-point(t,base)
	var d:=Transform2D(u,v,point(t,base)).affine_inverse()*p
	site(t).get_node("Roll" if stage==MATS else "HeroHand").position=base+Vector3(d.x,0 if stage==MATS else d.y,d.y if stage==MATS else 0)

func cancel(t):
	if stage==HEART:
		if site(t)!=null:_beat(site(t),data.count)
		holding=false
		return
	if holding and site(t)!=null:
		var obj=site(t).get_node_or_null("Roll" if stage==MATS else "HeroHand")
		if obj:obj.position=ROLL if stage==MATS else YOUR
	holding=false

func release(t):
	if stage==HEART:
		data.count=pulse
		note="Дрогнули сразу оба следа." if pulse==8 else "Пока слышно только шаги."
		cancel(t)
		return
	cancel(t)
	if stage==HAND:
		if point(t,PALM).distance_to(cursor)<64.:decide(t,0)
		else:note="Протяни свою ладонь к ладони тени."
		return
	for i in 3:
		if point(t,SLOTS[i]).distance_to(cursor)>67.:continue
		if i==data.host:
			note=_keep(t)
			return
		if data.plan&(1<<i):
			note="Здесь уже постелили."
			return
		data.plan|=1<<i
		site(t).get_node("Mat"+str(i)).show()
		site(t).get_node("Roll").visible=not _full()
		t.g.sound.play("step")
		note="Оба гостя помещаются. Проход свободен." if _full() else "Нужна ещё одна лежанка."
		return
	note="Протяни свёрток к свободному месту."

func press(t,key:String):
	match stage:
		GUEST:
			if key=="ask":
				data.line=1
				say(t,1)
			if key=="sleep":t.mines.start(t,MATS)
		MATS:
			if key=="give":
				if _full():t.mines.start(t,GIVE)
				else:note="Сначала постели обоим путникам."
		GIVE:
			if key in ["home","inn"]:
				if t.house.owner>0 and t.house.lodging==0:t.house.lodging=1 if key=="home" else 2
				data.shelter=t.house.lodging
				t.mines.start(t,SHADOW)
		SHADOW:
			if key in ["arm","wall"]:t.mines.start(t,HAND if key=="arm" else HEART)
		HAND,HEART:
			if key=="other":t.mines.start(t,SHADOW)
			elif stage==HEART and key=="check":
				if data.count==8:decide(t,1)
				else:note="Совпадения нет. Дождись двух кругов сразу."

func _bed(n,tool,i:int,occupied:bool):
	var p:=Pieces.new()
	p.box(0,-.113,0,.642,.111,1.226,p.OAK,p.WOOD)
	p.box(0,-.041,0,.598,.107,1.177,p.CHALK,p.CLOTH)
	p.box(0,.041,-.396,.477,.102,.258,p.IVORY,p.CLOTH)
	if occupied:
		p.rod(Vector3(0,.071,-.24),Vector3(.034,.106,.468),.187,p.TEAL,p.CLOTH,14,.127)
		p.jewel(-.034,.163,-.375,.111,p.BEAM,p.WOOD)
		p.jewel(-.047,.19,-.337,.092,p.COPPER,p.WOOD)
		for k in 8:
			var z:=k*.085-.171
			p.rod(Vector3(.002,.092,z),Vector3(.005,.094,z+.081),.214-k*.006,p.WINE if k!=6 else p.BRASS,p.CLOTH,12,.208-k*.006)
	return tool.part(n,p,"Sleeper"+str(i) if occupied else "Mat"+str(i),SLOTS[i])

func _floor(n,tool,t,occupied:bool):
	porch(n,tool)
	var host:=blocked(t)
	var p:=Pieces.new()
	var x:float=SLOTS[host].x
	if t.house.owner==1:
		p.box(x,.392,-.316,.726,.736,.745,p.COPPER,p.STONE)
		p.box(x,.254,.068,.399,.397,.038,p.EBONY,p.STONE)
		_glow(n,tool,Vector3(x,.102,.084),"Heat")
	elif t.house.owner==2:
		for s in [-1.,1.]:p.band(x+.271*s,-.191,.041,.041,.705,p.BEAM,p.WOOD,7)
		p.box(x,.784,-.186,.766,.104,.567,p.OAK,p.WOOD)
	else:
		p.box(.0,.831,-.727,.746,1.657,.116,p.OAK,p.WOOD)
		p.jewel(.219,.739,-.637,.063,p.BRASS,p.METAL)
		for k in 4:p.box(0,.057,.514-k*.339,.566,.029,.239,p.BEAM,p.WOOD)
	tool.part(n,p,["Inn","Oven","Worktable","Common"][t.house.owner])
	for i in 3:
		if i!=host:_bed(n,tool,i,occupied).visible=occupied or bool(data.plan&(1<<i))
	if not occupied:
		var q:=Pieces.new()
		q.rod(Vector3(-.331,.0,.0),Vector3(.331,.0,.0),.13,q.CHALK,q.CLOTH,13)
		for s in [-1.,1.]:q.rod(Vector3(s*.204,0,0),Vector3(s*.241,0,0),.139,q.OAK,q.WOOD,13)
		tool.part(n,q,"Roll",ROLL).visible=not _full()

func _hand(n,tool,hero:bool):
	var p:=Pieces.new()
	var c:=p.COPPER if hero else p.SLATE
	p.box(0,0,0,.393,.391,.083,c,p.CLOTH)
	for i in 4:p.rod(Vector3((i-1.5)*.095,.146,.0),Vector3((i-1.5)*.148,.421+.041*sin(1.663*i),.0),.046,c,p.CLOTH,9,.038)
	var s:=1. if hero else -1.
	p.rod(Vector3(.155*s,-.067,.0),Vector3(.346*s,.163,.022),.065,c,p.CLOTH,8,.048)
	if not hero:
		for v in [-.083,.083]:p.rod(Vector3(-.19,v,.052),Vector3(.19,v+.033,.052),.026,p.FIRE,p.LIGHT,9)
	tool.part(n,p,"HeroHand" if hero else "Scar",YOUR if hero else PALM)

func _beat(n,k:int):
	for i in 9:n.get_node("Beat"+str(i)).visible=i<k
	n.get_node("Pulse").visible=k==8
	n.get_node("Wrist").position=measure(k)

func _pulse(n,tool):
	for k in 9:
		var p:=Pieces.new()
		p.jewel((k-4)*.268,1.574,-.353,.079,p.PALE,p.LIGHT)
		tool.part(n,p,"Beat"+str(k))
	var rail:=Pieces.new()
	rail.rod(WRIST,ENDPOINT,.051,rail.BRONZE,rail.METAL,12)
	for i in 10:rail.rod(measure(i),measure(i)+Vector3.UP*.094,.025,rail.BRASS,rail.METAL,7)
	tool.part(n,rail,"Track")
	var iron:=Pieces.new()
	iron._hoop(Vector3.ZERO,.139,.044,.063,iron.CHALK)
	tool.part(n,iron,"Wrist")
	var cue:=Pieces.new()
	for x in [-.249,.249]:cue._hoop(Vector3(x,.884,-.481),.23,.049,.021,cue.BRASS)
	tool.part(n,cue,"Pulse")
	_beat(n,data.count)

func setup(t,n):
	var tool=t.weigh.scenery
	if stage in [MATS,GIVE]:
		_floor(n,tool,t,stage==GIVE)
		return
	porch(n,tool)
	match stage:
		GUEST:family(n)
		SHADOW:
			mel(n,Vector3(-.919,.058,.183))
			var p:=Pieces.new()
			for i in 7:
				var x:float=.186+i*.097+.061*cos(i*PI)
				p.box(x,.065,.796-i*.211,.086,.033,.143,p.SLATE,p.STONE)
			tool.part(n,p,"Tracks")
			_hand(n,tool,false)
		HAND:
			_hand(n,tool,false)
			_hand(n,tool,true)
		HEART:_pulse(n,tool)

func outcome(t,n):
	var tool=t.weigh.scenery
	_floor(n,tool,t,true)
	if t.choice(26)==0:_hand(n,tool,false)
	else:
		_pulse(n,tool)
		_beat(n,8)

func camera(_t)->Array:
	if stage in [MATS,GIVE,END]:return [Vector3(0,.546,0),Vector3(0,2.01,1.),7.964]
	return [Vector3(0,1.066,.0),Vector3(.0,.272,1.),7.264]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		GUEST:
			caption(t,h,c,w,data.line)
			j._lines(h,["Двое работников промокли в пути.","Ещё есть дорожное одеяло.","Его можно оставить в доме или","передать в трактир для следующего","обоза."],c+Vector2(0,1),w,20)
			pair(h,c,w,227,["ask","sleep"],["Трактирщица","Постелить"])
		MATS:
			t.g.wild.atlas._two_lines(h,_keep(t),c+Vector2(0,-97),w,20,h.IVORY)
			j._lines(h,["Перетащи каждый свёрток с порога","на свободное место."],c+Vector2(0,-19),w,21)
			for i in 3:
				if not data.plan&(1<<i):ring(h,point(t,SLOTS[i]),32.)
			if not _full():ring(h,point(t,ROLL),38.)
			info(t,h,c,w,112)
			h.button("mines34_give","Пригласить гостей",c+Vector2(0,222),w,true,62)
		GIVE:
			caption(t,h,c,w,1)
			j._lines(h,["Если оставить запас семьям, в доме","можно будет ночевать бесплатно.","Если передать трактирщице,","она снизит цену в двух районах."],c+Vector2(0,7),w,20)
			if t.house.owner:pair(h,c,w,223,["home","inn"],["Оставить дома","В трактир"])
			else:h.button("mines34_inn","Ночлег в трактире",c+Vector2(0,217),w,true,64)
		SHADOW:
			t.g.wild.atlas._two_lines(h,t.house.beds(),c+Vector2(0,-94),w,20,h.IVORY)
			j._lines(h,["У очага дрожат две тени. Одна","протягивает тебе руку. Другая","простукивает что-то на стене.","В шахте тоже так стучали."],c+Vector2(0,0),w,20)
			pair(h,c,w,226,["arm","wall"],["Подать руку","Проверить стук"])
		HAND:
			j._lines(h,["Тень держит ладонь раскрытой.","Полосы на ней похожи на ожог.","","Соедини свою руку с её ладонью."],c+Vector2(0,-89),w,21)
			for pt in [YOUR,PALM]:ring(h,point(t,pt),49.)
			info(t,h,c,w,127)
			h.button("mines34_other","К стене",c+Vector2(0,222),w,false,62)
		HEART:
			j._lines(h,["Веди кольцо по рельсу. Каждый","шов отдаётся стуком. Найди место,","где дрогнут оба следа одновременно."],c+Vector2(0,-77),w,21)
			info(t,h,c,w,69)
			ring(h,point(t,site(t).get_node("Wrist").position),36.)
			pair(h,c,w,228,["other","check"],["К тени","Сверить следы"])
