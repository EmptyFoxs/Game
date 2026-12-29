extends "res://chronicle/forest34.gd"

const OFFER="Спуститься к оси"
const INTRO="Подобрать слово, которое удержит колесо"
enum {AXLE=1,WEDGE,CHOIR,END}
const WHEEL=Vector3(.0,1.056,.042)
const MALLET=Vector3(-1.22,.77,.32)
const SOCKET=Vector3(0,1.828,.32)
const CALL=[Vector3(-1.17,1.44,.46),Vector3(0,1.44,.46),Vector3(1.17,1.44,.46)]
const PARTS=[1,0,2]
var halt:=0.
var angle:=0.
var rush:=0.

func marker()->String:return "passage41"
func opening(_t)->int:return AXLE
func reset():
	stage=0
	data={"voices":0,"hold":0}
	note=""
	halt=0.
	angle=0.
	rush=0.
	held=false
	drift=0.

func validate(_t):
	if stage==END:stage=AXLE
	data.voices=clampi(data.voices,0,2) if stage==CHOIR else 0
	data.hold=clampi(data.hold,0,1) if stage==WEDGE else 0

func title(t)->String:
	if stage==END:return "Медный голос" if t.choice(41) else "Неизвестное клеймо"
	return ["","Колесо под полом","Между зубцами","Пока слышны все"][stage]
func hint()->String:return "Послушай подмастерье. Ремня нет, но колесо всё ещё идёт."
func coda(t)->Array:
	if t.choice(41):return ["Последний голос медный.","«Я не знаю, где мой дом.","А идти туда можно?»","Голем поднял правую руку.","На месте пальцев пять зубцов."]
	return ["На клине выбито солнце.","«Это моё клеймо. Я обещал ему","показать, как оно садится».","Голем протянул пять зубцов.","В кулаке что-то тикает."]
func speak(t):
	if stage==AXLE:t.speech.say(t,"Он вздрагивает, когда мы прощаемся. Скажи, куда идут после смены.","Подмастерье")
	if stage==END:
		if t.choice(41):t.speech.say(t,"Я не знаю, где мой дом. А идти туда можно?","Голем")
		else:t.speech.say(t,"Это моё клеймо. Я обещал ему показать, как садится солнце.","Кузнец")

func tick34(t,dt:float):
	if stage not in [AXLE,WEDGE]:return
	var n=site(t)
	if n==null or not n.has_node("Wheel"):return
	var step:=minf(dt,.08)
	if halt>0. and not data.hold and not held:
		halt=maxf(0.,halt-step)
		if halt==0.:note="Не успели. Позови его снова."
	if halt<=0.:
		angle=wrapf(angle-(1.537+2.85*rush)*step,-PI,PI)
		rush=maxf(0.,rush-step)
	n.get_node("Wheel").rotation.z=angle
	t.g.hud.queue_redraw()

func _home(t):
	halt=3.6
	angle=0.
	rush=0.
	site(t).get_node("Wheel").rotation.z=0.
	note="Пока слышит, он держит ось."
	t.speech.say(t,"Домой!","Подмастерье")

func press(t,key:String):
	if key=="back":
		data.voices=0
		data.hold=0
		halt=0.
		t.mines.start(t,AXLE)
	elif stage==AXLE:
		if key=="wedge":t.mines.start(t,WEDGE)
		if key=="choir":t.mines.start(t,CHOIR)
	elif stage==WEDGE:
		if key=="home":_home(t)
		if key=="wait":data.hold=1-data.hold
		if key=="work":
			halt=0.
			rush=1.4
			t.g.sound.play("heavy")
			note="На это слово он только ускоряется."
	elif stage==CHOIR and key in ["voice0","voice1","voice2"]:
		var i:=key.right(1).to_int()
		if i!=PARTS[data.voices]:
			data.voices=0
			note="Голоса разошлись. Сначала мастер."
			for j in 3:site(t).get_node("Voice"+str(j)).hide()
			return
		site(t).get_node("Voice"+str(i)).show()
		data.voices+=1
		t.speech.say(t,"Домой!","Мастер" if i==1 else "Подмастерье")
		if data.voices==3:t.mines.resolve(t,1)
		else:note="Теперь слева." if data.voices==1 else "Теперь справа."

func can_drag()->bool:return stage==WEDGE and halt>0.
func handle()->Vector3:return MALLET
func goal()->Vector3:return SOCKET
func complete_drag(t):t.mines.resolve(t,0)

func _wheel(n,tool,fixed:bool):
	var p:=Pieces.new()
	p._wheel(0,0,0,.778,true)
	for j in 12:
		if j==3:continue
		var a:=j*TAU/12.
		var v:=Vector3(cos(a),sin(a),0)
		var u:=Vector3(-v.y,v.x,0)
		var at:=v*.765
		for s in [-1.,1.]:
			var z:Vector3=Vector3.BACK*s*.074
			p.face([at-u*.089+z,at+u*.089+z,at+u*.065+v*.149+z,at-u*.065+v*.149+z],p.COPPER,p.METAL)
		p.rod(at,at+v*.136,.097,p.BRONZE,p.METAL,6,.086)
	p.jewel(0,.705,.082,.048,p.CHALK,p.GLASS)
	var wheel=tool.part(n,p,"Wheel",WHEEL)
	wheel.rotation.z=.0 if fixed else angle
	var q:=Pieces.new()
	q.box(0,.089,-.19,2.378,.171,.673,q.SLATE,q.STONE)
	q.box(0,.627,-.216,.321,1.161,.247,q.BRONZE,q.METAL)
	q.rod(Vector3(.0,1.059,-.256),Vector3(0,1.059,.132),.123,q.IRON,q.METAL,16)
	for x in [-1.,1.]:
		q.box(x,1.,-.241,.177,2.106,.218,q.OAK,q.WOOD)
		q.box(x,1.88,-.184,.204,.133,.282,q.IRON,q.METAL)
	q.box(.0,2.093,-.18,2.278,.166,.281,q.BEAM,q.WOOD)
	tool.part(n,q,"Axle")

func _wedge(n,tool,at:Vector3):
	var p:=Pieces.new()
	p.rod(Vector3(0,-.135,-.19),Vector3(0,.261,-.19),.036,p.BRONZE,p.METAL,7,.152)
	p.box(0,.261,-.095,.354,.208,.233,p.IRON,p.METAL)
	p._hoop(Vector3(.0,.263,.031),.079,.02,.014,p.BRASS,16)
	for i in 8:
		var dir:=Vector3(cos(i*PI/4.),sin(i*PI/4.),0)
		var u:=Vector3(0,.263,.047)
		p.rod(u+dir*.079,u+dir*.117,.009,p.BRASS,p.METAL)
	tool.part(n,p,"Gift",at)

func _voices(n,tool):
	var p:=Pieces.new()
	for i in 3:
		var v:Vector3=CALL[i]
		var x:=v.x
		speaker(n,["courier","smith","mason"][i],"Singer"+str(i),Vector3(x,0,.0),.0)
		for j in PARTS.find(i)+1:p.jewel(x+(j-PARTS.find(i)*.5)*.113,1.996,.23,.042,p.BRASS)
		var q:=Pieces.new()
		q._hoop(Vector3.ZERO,.218,.037,.024,q.PALE,18)
		tool.part(n,q,"Voice"+str(i),v).visible=PARTS.find(i)<data.voices
	tool.part(n,p,"Ranks")

func _golem(n,tool):
	var p:=Pieces.new()
	p.ring(0,0,.0,.448,1.248,.637,p.IRON,p.METAL,12)
	p.band(0,0,1.167,.444,.219,p.BRONZE,p.METAL,15)
	p.ring(0,0,1.318,.371,1.838,.437,p.COPPER,p.METAL,18)
	p.ring(0,0,1.838,.437,2.046,.001,p.BRONZE,p.METAL,18)
	for s in [-1.,1.]:
		p.jewel(s*.154,1.686,.365,.065,p.PALE,p.LIGHT)
		p._hoop(Vector3(s*.553,1.165,.064),.252,.105,.191,p.BRONZE)
	p.box(0,1.502,.403,.404,.05,.083,p.BRASS,p.METAL)
	tool.part(n,p,"Golem")
	var q:=Pieces.new()
	q.box(0,0,0,.409,.108,.105,q.COPPER,q.METAL)
	var lip=tool.part(n,q,"Lip",Vector3(0,1.422,.41))
	var chime=lip.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
	chime.tween_property(lip,"position:y",1.347,.147)
	chime.tween_property(lip,"position:y",1.422,.284)
	chime.tween_interval(.78)

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==CHOIR:_voices(n,tool)
	else:
		_wheel(n,tool,false)
		if stage==WEDGE:_wedge(n,tool,MALLET)
		else:speaker(n,"smith","Master",Vector3(-1.483,.0,.043),.486)

func outcome(t,n):
	var tool=t.weigh.scenery
	if t.choice(41):_golem(n,tool)
	else:
		_wheel(n,tool,true)
		_wedge(n,tool,SOCKET)

func camera(_t)->Array:return [Vector3(0,1.142,0),Vector3(.0,.147,1.),7.461]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage==AXLE:
		j._lines(h,["Двери закрыты. Из-за них слышно" if t.choice(40)==1 else "В тишине отчётливо слышно","«До… мой». Колесо сбилось.","","«Подхвати это слово. Мне хватит","одного пропущенного зубца»."],c+Vector2(0,-103),w,21)
		pair(h,c,w,222,["wedge","choir"],["Взять клин","Позвать смену"])
	elif stage==WEDGE:
		j._lines(h,["Назови конец смены. Сразу веди","клин в выемку наверху.","«Удержать» снимает отсчёт."],c+Vector2(0,-111),w,20)
		ring(h,point(t,MALLET.lerp(SOCKET,drift)))
		if halt>0.:
			var hole:=point(t,SOCKET)
			ring(h,hole,32.)
			if not data.hold:h.draw_arc(hole,43.,-PI*.5,TAU*halt/3.6-PI*.5,38,h.IVORY,5.,true)
		info(t,h,c,w,49)
		pair(h,c,w,117,["home","work"],["Домой!","За работу!"])
		pair(h,c,w,208,["wait","back"],["В ритме" if data.hold else "Удержать","Назад"])
	else:
		j._lines(h,["Коснись певцов в порядке меток.","Мастер первым зовёт домой.","Оба ученика подхватывают слово."],c+Vector2(0,-101),w,20)
		for i in 3:interact(h,"voice"+str(i),point(t,CALL[i]))
		info(t,h,c,w,84)
		h.button("mines34_back","Назад",c+Vector2(0,222),w,false,60)
