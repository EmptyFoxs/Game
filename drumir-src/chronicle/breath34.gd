extends "res://chronicle/minepiece34.gd"
const LINE=preload("res://voices23/testimony.gd").SCENES[7]
const OFFER="Проверить бочки"
const INTRO="Погрузка на Холме или старый проход"
enum {BREATH=1, ROUTE, SWITCH, DIVE, END}
const CHANNELS=[Vector2(-1.184,.794),Vector2(-.487,.252),Vector2(-1.174,-.489),Vector2(.149,-.752),Vector2(.517,.486),Vector2(1.257,-.169)]
const LINKS=[[1],[0,2,4],[1,3],[2,5],[1,5],[3,4]]
var target:=0

class Bubbles extends Node3D:
	var mode:=0
	var now:=0.
	func _process(dt:float):
		now+=dt
		for i in get_child_count():
			var b=get_child(i)
			var t:=fposmod(now*.34-float(i)*.077,1.)
			b.visible=t<.46
			if b.visible:
				b.position.y=1.105+(.13 if mode==1 else .0)+t
				b.position.x=(i-1)*.049+sin(t*29.)*.021
				b.scale=Vector3.ONE*(1.1-.87*t)

func reset():
	stage=0
	note=""
	data={"look":-1,"touched":0,"switch":0,"cart":0,"air":3,"at":0,"rope":1}

func opening(t)->int:
	target=2 if t.choice(6)==0 else 1
	return BREATH

func marker()->String:return "passage7"

func validate(t):
	target=2 if t.choice(6)==0 else 1
	data.look=clampi(data.look,-1,2)
	data.touched=clampi(data.touched,0,7)
	data.switch=clampi(data.switch,0,1)
	data.cart=clampi(data.cart,0,1)
	data.at=clampi(data.at,0,4)
	data.rope=clampi(data.rope,1,63)
	data.air=clampi(data.air,1,3)
	if stage==END:stage=ROUTE
	if stage>BREATH and (data.look!=target or t.evidence(7)==0):stage=BREATH

func title(t)->String:
	match stage:
		BREATH:return "Тихая бочка"
		ROUTE:return "Куда уходит груз?"
		SWITCH:return "Стрелка у весов"
		DIVE:return "Сетка под настилом"
	return "Две графы" if t.choice(7)==0 else "Мокрая половина"

func hint()->String:return "Вернись к погрузке у отстойника. В одной из бочек ещё дышат."

func coda(t)->Array:
	if t.choice(7)==0:return ["Грузчик откидывает крышку и подаёт","человеку руку. Тот молча показывает","на накладную. В двух графах тесно.","«Имя» и «Срок службы». Внизу стоит","печать часового Костяной крепости."]
	return ["На сетке лоскут бумаги. Грузчик толкает","спасённого к лестнице, сам держит сеть.","Читается только «Срок службы».","А имена унесло по каналу к казармам.","У ворот Костяной крепости ждёт часовой."]

func speak(t):
	if stage==ROUTE:t.speech.say(t,LINE.trick if t.evidence(7)==2 else LINE.yes,LINE.speaker)
	elif stage in [BREATH,SWITCH,DIVE]:
		var index:=1 if stage==BREATH else (2 if stage==SWITCH else 0)
		var b:Dictionary=t.speech.scene(t)[index]
		t.speech.play(t,b.key,b.text,b.speaker)

func _air(t,j:int):
	if j not in LINKS[data.at]:return
	data.air-=1
	data.at=j
	data.rope|=1<<j
	if j==5:
		if data.rope&8:
			t.mines.resolve(t,1)
			return
		note="У сетки тугой узел. Нужен нож с дна."
		_surface()
	elif data.air==0:
		note="Воздух вышел. Ты у берега. Ныряй снова."
		_surface()
	else:
		if j==2:data.air=3
		note="Воздух под досками. Вдохни." if j==2 else "Нож в руке. К сетке!" if j==3 else "Ищи пузырь воздуха под доской."
	_stream(site(t))

func _surface():
	data.air=3
	data.at=0
	data.rope=1

func press(t,key:String):
	match stage:
		BREATH:
			if key in ["cask0","cask1","cask2"]:
				data.look=int(key.right(1))
				data.touched|=1<<data.look
				note="Слышно «воды», а пробка сухая." if data.look==0 else ("Тёплая медь. Три пузырька и тишина." if data.look==target else "Пробка сухая. На дне перекатился камень.")
				_watch(site(t))
			elif key=="open" and data.look>=0:
				if data.look!=target:
					note="Это эхо. Ищи след дыхания на меди."
					t.speech.say(t,note,LINE.speaker)
				else:
					t.living.clues[7]=1
					t.mines.start(t,ROUTE)
		ROUTE:
			if key=="stall" and t.evidence(7)==1:
				t.living.clues[7]=2
				speak(t)
			elif key in ["rails","below"]:t.mines.start(t,SWITCH if key=="rails" else DIVE)
		SWITCH:
			if key=="change":
				data.switch=1-data.switch
				note="К короткой ветке." if data.switch else "К весам."
			elif key=="push":
				if not data.switch:note="Колёса уйдут к весам. Переведи стрелку."
				else:
					data.cart=1
					note="Вагон под уклоном. Закрепи колёса."
			elif key=="stop" and data.cart:
				if data.switch:
					t.mines.resolve(t,0)
					return
				data.cart=0
				note="Без стрелки вагон ушёл назад."
			elif key=="return":
				t.mines.start(t,ROUTE)
				return
			_position(site(t))
		DIVE:
			if key in ["node0","node1","node2","node3","node4","node5"]:_air(t,int(key.right(1)))
			elif key=="surface":
				_surface()
				_stream(site(t))
				note=""
			elif key=="return":t.mines.start(t,ROUTE)

func _watch(n):
	for i in 3:
		n.get_node("Stopper"+str(i)).position.y=.087 if data.look==i else 0.
		n.get_node("Trace"+str(i)).visible=bool(data.touched&(1<<i))

func _casks(n,tool):
	var p:=Pieces.new()
	for i in 6:p.box(0,.11,(i-2.5)*.259,3.39,.142,.253,p.vary(p.BEAM),p.WOOD)
	for i in 3:
		var x:float=(i-1)*1.024
		p.barrel(x,.0,.182)
		var plug:=Pieces.new()
		plug.band(x,.0,1.005,.115,.099,plug.COPPER,plug.METAL,14)
		plug.band(x,.0,1.092,.063,.024,plug.IRON,plug.METAL,14)
		tool.part(n,plug,"Stopper"+str(i))
		var trace:=Pieces.new()
		if i==target:
			for j in 5:trace.jewel(x-.135+j*.052,1.039,.136+j*.027,.034,trace.PALE,trace.GLASS)
		else:trace.box(x,1.035,.161,.217,.025,.035,trace.IVORY,trace.CLOTH)
		tool.part(n,trace,"Trace"+str(i))
	tool.part(n,p,"Casks")
	var breath:=Bubbles.new()
	breath.name="Breath"
	n.add_child(breath)
	breath.position=Vector3((target-1)*1.024,0,.021)
	for i in 3:
		var bubble:=Pieces.new()
		bubble._hoop(Vector3.ZERO,.047+.013*i,.017,.013,bubble.PALE,10)
		bubble.jewel(.035,.027,.0,.013,bubble.CHALK,bubble.LIGHT)
		tool.part(breath,bubble,"Air"+str(i))
	_watch(n)

func _rails(n,tool):
	var p:=Pieces.new()
	for i in 9:p.box((i-4)*.384,.074,.0,.159,.115,1.783,p.OAK,p.WOOD)
	for s in [-1.,1.]:
		p.box(0,.186,.252*s,3.28,.111,.075,p.IRON,p.METAL)
		p.rod(Vector3(.0,.186,.251*s),Vector3(1.313,.186,-.799+.251*s),.052,p.IRON,p.METAL,7)
	tool.part(n,p,"Rail")
	var switch:=Pieces.new()
	switch.rod(Vector3.ZERO,Vector3(.776,0,0),.061,switch.BRASS,switch.METAL)
	switch.rod(Vector3(.51,0,0),Vector3(.79,0,0),.154,switch.WINE,switch.WOOD,6,.004)
	tool.part(n,switch,"Point",Vector3(-.24,.298,.21))
	var wagon:=Pieces.new()
	wagon.box(.0,.319,.0,.921,.17,.713,wagon.BEAM,wagon.WOOD)
	for s in [-1.,1.]:
		wagon.box(0,.49,s*.299,.946,.277,.1,wagon.OAK,wagon.WOOD)
		for d in [-1.,1.]:wagon._wheel(d*.264,.155,s*.248,.16,true)
	tool.part(n,wagon,"Cart")
	_position(n)

func _position(n):
	n.get_node("Point").rotation.y=.57*data.switch
	var wagon=n.get_node("Cart")
	wagon.position=Vector3(.875,.24,-.526) if data.cart else Vector3(-1.094,.24,.0)
	wagon.rotation.y=.554 if data.cart else .0

func _stream(n):
	n.get_node("Rope").position=_dock(data.at)
	n.get_node("Blade").visible=not (data.rope&8)

func _dock(i:int)->Vector3:return Vector3(CHANNELS[i].x,.35,CHANNELS[i].y)

func _drain(n,tool):
	var p:=Pieces.new()
	p.box(0,.061,0,3.5,.173,2.454,p.TEAL,p.WATER)
	for i in CHANNELS.size():
		var a:=_dock(i)
		for j in LINKS[i]:
			if j>i:p.rod(a,_dock(j),.036,p.OAK,p.WOOD,8)
		p.band(a.x,a.z,.14,.153,.17,p.BRONZE,p.METAL,12)
	for i in 8:
		var d:float=(i-3.5)*.205
		p.rod(Vector3(1.197,.211,d),Vector3(1.62,.211,d),.021,p.OAK,p.CLOTH,6)
	for i in 4:
		var x:=1.197+i*.142
		p.rod(Vector3(x,.211,-.709),Vector3(x,.211,.735),.018,p.CHALK,p.CLOTH,6)
	tool.part(n,p,"Net")
	var hand:=Pieces.new()
	hand.jewel(0,0,0,.127,hand.FIRE,hand.LIGHT)
	tool.part(n,hand,"Rope")
	var knife:=Pieces.new()
	knife.rod(Vector3(.0,.0,.0),Vector3(.0,.0,-.44),.052,knife.IVORY,knife.METAL,6,.001)
	tool.part(n,knife,"Blade",_dock(3))
	_stream(n)

func setup(t,n):
	var tool=t.weigh.scenery
	match stage:
		BREATH:_casks(n,tool)
		ROUTE:
			_casks(n,tool)
			tool.actor(n,"citizen","Worker",-1.44,-.828)
			mel(n,Vector3(1.19,.0,-.925))
		SWITCH:_rails(n,tool)
		DIVE:_drain(n,tool)

func outcome(t,n):
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	if t.choice(7)==0:
		_rails(n,tool)
		n.get_node("Cart").position=Vector3(.875,.24,-.526)
		n.get_node("Cart").rotation.y=.554
		n.get_node("Point").rotation.y=.57
		tool.actor(n,"citizen","Loader",-.567,.21)
		p.box(-.535,1.12,.613,.861,.596,.036,p.IVORY,p.CLOTH)
		for i in 2:
			for j in 5:p.box(-.747+i*.407,1.297-j*.081,.643,.271-.018*j,.019,.023,p.EBONY,p.CLOTH)
		tool.part(n,p,"Ledger")
	else:
		_drain(n,tool)
		n.get_node("Rope").hide()
		n.get_node("Blade").hide()
		p.box(1.294,.324,-.08,.43,.02,.736,p.IVORY,p.CLOTH)
		for i in 5:p.box(1.273,.342,-.319+i*.099,.321-.021*i,.02,.023,p.EBONY,p.CLOTH)
		tool.part(n,p,"Scrap")

func camera(t)->Array:
	if stage==DIVE or (stage==END and t.choice(7)==1):return [Vector3(0,.257,0),Vector3(0,1.839,1.),7.39]
	if stage==SWITCH:return [Vector3(0,.384,.0),Vector3(-.08,1.183,1.),7.02]
	if stage==ROUTE:return [Vector3(0,.978,0),Vector3(0,.693,1.),8.46]
	return [Vector3(0,.823,0),Vector3(.0,.547,1.),7.39]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		BREATH:
			j._lines(h,["Мира   ·   Слышишь в бочке стук? Это смена.","Они там живые!","Коснись пробки. Ищи дыхание в пузырьках","и влагу на меди. Голос может обмануть."],c+Vector2(0,-121),w,21)
			for i in 3:
				var at:=point(t,Vector3((i-1)*1.024,.986,.013))
				ring(h,at)
				h.zones["mines34_cask"+str(i)]=Rect2(at-Vector2(58,51),Vector2(116,102))
			j.fit(h,note,c+Vector2(0,84),20,w,h.GOLD,h.BODY)
			if data.look>=0:h.button("mines34_open","Снять обруч",c+Vector2(0,199),w,true,65)
		ROUTE:
			t.g.wild.atlas._two_lines(h,LINE.trick if t.evidence(7)==2 else LINE.yes,c+Vector2(0,-89),w,21,h.IVORY)
			j._lines(h,["Стрелка направит вагон под бочку.","Под настилом сеть. В ней белеет бумага."],c+Vector2(0,5),w,21)
			if t.evidence(7)==1:h.button("mines34_stall",LINE.tricks[t.g.build.job],c+Vector2(0,124),w,false,59)
			pair(h,c,w,220,["rails","below"],["К стрелке","Нырнуть в сток"])
		SWITCH:
			j._lines(h,["Мастер   ·   Держитесь! Подгоню вагон","к самому краю.","Переведи стрелку. Подтолкни вагон","к уклону и закрепи его башмаком."],c+Vector2(0,-126),w,21)
			j.fit(h,note,c+Vector2(0,65),20,w,h.GOLD,h.BODY)
			pair(h,c,w,128,["change","push"],["Перевести стрелку","Толкнуть"])
			if data.cart:h.button("mines34_stop","Подставить башмак",c+Vector2(0,199),w,true,60)
			h.button("mines34_return","К развилке",c+Vector2(0,269),w,false,56)
		DIVE:
			j._lines(h,["Капитан   ·   Открывай сток. Всё должно уйти","до рассвета.","Нырни по верёвке за ножом и к сетке.","Под доской возьми воздух. Шаг стоит вдох."],c+Vector2(0,-123),w,21)
			for i in 3:h.gem(c+Vector2((i-1)*46,68),13,h.GOLD if i<data.air else h.BRASS)
			for i in CHANNELS.size():
				var q:=point(t,_dock(i))
				if i==data.at:ring(h,q)
				elif i in LINKS[data.at]:
					h.button("mines34_node"+str(i),["Берег","Узел","Вдох","Нож","Сток","Сеть"][i],q,102,false,59)
			j.fit(h,note,c+Vector2(0,152),21,w,h.GOLD,h.BODY)
			pair(h,c,w,242,["surface","return"],["Всплыть","К развилке"])
