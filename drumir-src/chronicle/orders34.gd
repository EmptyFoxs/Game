extends "res://chronicle/river34.gd"

const OFFER="Выслушать два приказа"
const INTRO="Провести обоз через корни"
enum {ORDERS=1,COUNTER,PARRY,FLAG,HOLD,BELL,END}
const HILT=Vector3(-.919,.714,.586)
const CLASH=Vector3(.0,1.438,.586)
const EDGE=Vector3(-.866,.844,.561)
const WATER=Vector3(.853,1.694,.561)
const ROOTS=[Vector3(-.913,1.145,.568),Vector3(.923,1.145,.568)]
const POST=Vector3(0,1.145,.568)
const ROPE=Vector3(.373,.667,.658)
const HOOK=Vector3(-.492,1.662,.68)

# Same armour, different articulation. The wrist, shoulders and head still
# give the order away with the low-detail head or with sound disabled.
class Sentry extends "res://folk/npc.gd":
	var false_order:=false
	var speaking:=false
	func _pose()->void:
		var wave:=.5+.5*sin(_time*11.3)
		timed_voice=true
		voice28=((.71+.29*wave) if false_order else (.045+.132*wave)) if speaking else 0.
		mood28=-.92 if false_order else .24
		super._pose()
		if false_order:
			_rot(2,-.159-.057*wave,-.236,.105)
			_rot(5,-1.38-.248*wave,.28,.35)
			_rot(6,-.396)
		else:
			_rot(2,.17+.071*wave,.165,-.07)
			_rot(5,-.85,.18,-.42)
			_rot(6,-1.273)

var hold:=-1
var start_at:=Vector2.ZERO
var cursor:=Vector2.ZERO
var lifting:=0.

func reset():
	stage=0
	hold=-1
	lifting=0.
	note=""
	data={"line":0,"heard":1,"bolts":0}

func marker()->String:return "passage19"
func opening(_t)->int:return ORDERS

func validate(t):
	data.line=clampi(data.line,0,3)
	data.heard&=7
	data.bolts&=3
	if stage==ORDERS and data.line==3:data.line=0
	if stage==FLAG and not t.ford.knows_flag(t):stage=COUNTER
	if t.ford.route>0:stage=BELL
	elif stage in [BELL,END]:stage=ORDERS

func title(t)->String:
	match stage:
		ORDERS:return "Два одинаковых голоса"
		COUNTER:return "Петля ловчего"
		PARRY:return "Встречный клинок"
		FLAG:return "Смена видит воду"
		HOLD:return "Под ударом"
		BELL:return "Кому нужен колокол?"
	return "Отбой" if t.ford.bell==1 else "Тихая переправа"

func hint()->String:
	if stage==BELL:return "Остался колокол. Реши, кто услышит отбой у настила."
	return "Иди к бродовой доске. Сравни движения губ и край каждого флага."

func coda(t)->Array:
	var a:Array=[["Караульный сдал клинок.","Теперь он может дать показания."],["Смена увидела белый край.","Караульный вывел людей по двое."],["Смена унесла раненого в дозорку.","Караульный будет жить."]][t.ford.guard-1]
	return a+(["Звук меди достиг обоих берегов.","Обоз вышел на прямую дорогу."] if t.ford.bell==1 else ["Язык колокола у перевозчика.","Обоз пойдёт по долгой дороге."])+["Петля лопнула. По реке поплыли","тени тех, кто пришёл с обозом."]

func speak(t):
	match stage:
		ORDERS:say(t,data.line)
		COUNTER:say(t,3)
		PARRY:t.speech.say(t,"Подбей его клинок снизу, пока петля тянет руку вперёд.","Мел")
		FLAG:t.speech.say(t,"Подними белый край над водой. Смена увидит его.","Перевозчик")
		HOLD:t.speech.say(t,"Заведи оба корня под скобу! Я задержу стрелков.","Караульный")
		BELL:t.speech.say(t,_price(t),"Перевозчик")
		END:t.speech.say(t,t.ford.BELLS[t.ford.bell],"Перевозчик")

func _price(t)->String:return t.ford.WATCH[t.ford.guard]

func _slot(t,side:int)->int:
	# Keep the identifying details, but swap the bank depending on how
	# the birch chart was read. Neither left nor right is a fixed answer.
	return side^int(t.choice(16)==1)

func _focus(t):
	site(t).get_node("Witness" if t.ford.living_witness(t) else "Boatman").visible=data.line==2
	for i in 2:
		var actor=site(t).get_node("Order"+str(i))
		actor.speaking=data.line==i
		actor._pose()

func press(t,key:String):
	match stage:
		ORDERS:
			if key in ["first","second","proof"]:
				data.line=["first","second","proof"].find(key)
				data.heard|=1<<data.line
				note=""
				_focus(t)
				speak(t)
			elif key in ["l","r"]:
				if data.heard!=7:note="Сравни оба приказа и спроси о печати."
				elif _slot(t,int(key=="r"))==0:note="Шепчет, прикрыв рот рукой. Другой крикнул раньше, чем разжал губы."
				else:t.mines.start(t,COUNTER)
		COUNTER:
			if key=="parry":t.mines.start(t,PARRY)
			elif key=="flag" and t.ford.knows_flag(t):t.mines.start(t,FLAG)
			elif key=="hold":t.mines.start(t,HOLD)
		PARRY,FLAG,HOLD:
			if key=="again" and data.bolts==0:t.mines.start(t,COUNTER)

func _origin(i:int)->Vector3:
	match stage:
		PARRY:return HILT
		FLAG:return EDGE
		HOLD:return ROOTS[i]
	return ROPE if i==0 else HOOK

func _target(i:int)->Vector3:
	match stage:
		PARRY:return CLASH
		FLAG:return WATER
		HOLD:return POST
	return ROPE+Vector3.DOWN*.337 if i==0 else HOOK+Vector3.RIGHT*.746

func grab(t,p:Vector2)->bool:
	if not stage in [PARRY,FLAG,HOLD,BELL]:return false
	for i in (2 if stage in [HOLD,BELL] else 1):
		if stage==HOLD and data.bolts&(1<<i):continue
		if p.distance_to(point(t,_origin(i)))<67.:
			hold=i
			start_at=p
			cursor=p
			lifting=0.
			return true
	return false

func drag(t,p:Vector2):
	cursor=p
	var path:=point(t,_target(hold))-point(t,_origin(hold))
	lifting=clampf((p-start_at).dot(path)/maxf(1.,path.length_squared()),0.,1.)
	_motion(site(t),hold,lifting)

func _motion(n,i:int,q:float):
	match stage:
		PARRY:
			var sword=n.get_node("Counter")
			sword.rotation.z=lerpf(-1.035,-.386,q)
			sword.position=HILT.lerp(Vector3(-.373,.51,.596),q)
		FLAG:
			var cloth=n.get_node("Signal")
			cloth.position=Vector3(-1.103,-.41,.5).lerp(Vector3(.587,.373,.5),q)
		HOLD:
			var branch=n.get_node("Root"+str(i))
			branch.rotation.z=(1. if i else -1.)*q*.792
			branch.scale.y=lerpf(1.,1.373,q)
		BELL:
			if i==0:n.get_node("Cord").position.y=-.31*q
			else:n.get_node("Pin").position.x=.713*q

func cancel(t):
	if hold>=0 and site(t)!=null:_motion(site(t),hold,0.)
	hold=-1
	lifting=0.

func release(t):
	if hold<0:return
	var i:=hold
	var path:=point(t,_target(i))-point(t,_origin(i))
	var missed:=lifting<.72 or absf(path.normalized().cross(cursor-start_at))>62.
	cancel(t)
	if missed:
		note="Начни в кольце и проведи по стрелке."
		return
	if stage==BELL:
		t.ford.bell=i+1
		t.g.sound.play("chime" if i==0 else "heavy")
		t.mines.resolve(t,i)
		return
	if stage==HOLD:
		data.bolts|=1<<i
		_motion(site(t),i,1.)
		if data.bolts!=3:
			note="Заведи второй корень. Стрелки уже на берегу."
			return
	t.ford.route=stage-PARRY+1
	t.ford.guard=t.ford.route
	t.g.sound.play(["parry","signal","arrow"][t.ford.route-1])
	t.mines.start(t,BELL)

func _orders(t,n,tool):
	for i in 2:
		var side:=1 if _slot(t,i) else -1
		var body:=Sentry.new()
		body.name="Order"+str(i)
		body.false_order=bool(i)
		body.speaking=data.line==i
		n.add_child(body)
		body.position=Vector3(.78*side,.222,.088)
		body.rotation.y=-.181*side
		body.setup("guard")
		Costume.free_hands(body,true)
		body.process_mode=Node.PROCESS_MODE_ALWAYS
		flag34(n,tool,i==0,Vector3(1.332*side-.381,.235,-.396),"Cloth"+str(i))
	var p:=Pieces.new()
	p.make("letter")
	tool.part(n,p,"Seal",Vector3(.012,.766,.533))
	var person=speaker(n,"mason","Witness" if t.ford.living_witness(t) else "Boatman",Vector3(.019,.225,-.561),.057)
	person.visible=data.line==2 or stage==COUNTER

func _gallows(n,tool,bell:bool):
	var p:=Pieces.new()
	for s in [-1.,1.]:
		p.band(.717*s,.16,.224,.062,1.694,p.BEAM,p.WOOD,12)
		p.band(.717*s,.16,1.688,.077,.165,p.BRONZE,p.METAL,14)
	p.box(0,1.868,.16,1.617,.118,.141,p.OAK,p.WOOD)
	p.rod(Vector3(.0,1.824,.17),Vector3(.0,1.655,.447),.047,p.IRON,p.METAL,9)
	tool.part(n,p,"Frame")
	if not bell:return
	var b:=Pieces.new()
	b.ring(0,.433,.897,.427,1.081,.297,b.BRONZE,b.METAL,26)
	b.ring(0,.433,1.081,.297,1.451,.236,b.BRONZE,b.METAL,26)
	b.ring(0,.433,1.451,.236,1.59,.113,b.BRONZE,b.METAL,26)
	for h in [.926,1.142,1.397]:b.band(0,.433,h,.421 if h<1 else (.297 if h<1.3 else .258),.038,b.BRASS,b.METAL,24)
	b._hoop(Vector3(0,1.651,.431),.098,.044,.067,b.IRON)
	b.rod(Vector3(0,.911,.434),Vector3(.0,.739,.434),.031,b.IRON,b.METAL)
	b.jewel(0,.724,.434,.086,b.BRASS,b.METAL)
	tool.part(n,b,"Bell")
	var pin:=Pieces.new()
	pin.rod(Vector3(-.491,1.659,.547),Vector3(.449,1.659,.547),.038,pin.BRASS,pin.METAL,12)
	pin.jewel(-.491,1.659,.547,.072,pin.ROSE,pin.CLOTH)
	tool.part(n,pin,"Pin")
	var cord:=Pieces.new()
	cord.rod(Vector3(.0,.711,.443),ROPE,.023,cord.CHALK,cord.CLOTH,9)
	cord.jewel(ROPE.x,ROPE.y,ROPE.z,.085,cord.PALE,cord.GLASS)
	tool.part(n,cord,"Cord")

func _roots(n,tool):
	var p:=Pieces.new()
	p._hoop(POST,.157,.047,.066,p.IRON,15)
	p.rod(Vector3(0,.226,.534),POST,.089,p.BEAM,p.WOOD,8)
	tool.part(n,p,"Staple")
	for i in 2:
		var v:=Pieces.new()
		for k in 7:
			var a:=Vector3(.027*sin(k*2.18),.142*k,.035*cos(k*.974))
			var b:=Vector3(.027*sin((k+1)*2.18),.142*(k+1),.035*cos((k+1)*.974))
			v.rod(a,b,.108-.009*k,v.BEAM,v.WOOD,9,.103-.009*k)
			if k>2:v.rod(a,a+Vector3(.121*cos(k*3.2),.226,.014),.036,v.OAK,v.WOOD,7,.005)
		v.jewel(0,.93,0,.074,v.BRASS,v.METAL)
		tool.part(n,v,"Root"+str(i),ROOTS[i]-Vector3.UP*.895)
		_motion(n,i,float(bool(data.bolts&(1<<i))))

func _watch(n,route:int):
	var body=speaker(n,"guard","Watch",Vector3(-1.19,.224,-.112),.279)
	if route==1:Costume.free_hands(body,true)
	elif route==2:body.rotation.y=2.973
	else:
		body.position.y=.563
		body.rotation.z=-1.271
		body.position.x=-1.557
		body.rotation.y=1.473

func setup(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	boards(n,tool)
	match stage:
		ORDERS,COUNTER:_orders(t,n,tool)
		PARRY:
			for i in 2:
				var sword:=Pieces.new()
				sword.make("blade")
				var handle=tool.part(n,sword,"Attacker" if i else "Counter",Vector3(.818,1.901,.574) if i else HILT)
				handle.rotation.z=2.218 if i else -1.035
			speaker(n,"guard","Watch",Vector3(.881,.224,-.436),-.425)
		FLAG:
			flag34(n,tool,true,Vector3(-1.103,-.41,.5),"Signal")
			speaker(n,"guard","Watch",Vector3(.93,.224,-.299),-.277)
		HOLD:_roots(n,tool)
		BELL:
			_gallows(n,tool,true)
			_watch(n,t.ford.guard)

func outcome(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	boards(n,tool)
	_gallows(n,tool,t.ford.bell==1)
	_watch(n,t.ford.guard)
	if t.ford.guard==2:flag34(n,tool,true,Vector3(.898,.222,-.432),"White")
	if t.ford.bell==2:speaker(n,"mason","Boatman",Vector3(1.06,.224,.258),-.351)

func camera(_t)->Array:
	if stage==ORDERS and data.line<2:
		var side:=1 if _slot(_t,data.line) else -1
		return [Vector3(.675*side,1.607,.01),Vector3(.0,.124,1.),4.184]
	if stage==BELL:return [Vector3(0,1.124,.291),Vector3(.0,.165,1.),7.77]
	return [Vector3(0,1.165,.056),Vector3(.0,.265,1.),7.625]

func _arrow(h,a:Vector2,b:Vector2):
	ring(h,a,37.)
	var d:=(b-a).normalized()
	h.draw_line(a+d*32.,b,Color(h.INK,.86),8.,true)
	h.draw_line(a+d*32.,b,h.GOLD,3.,true)
	for s in [-1.,1.]:h.draw_line(b,b-d.rotated(.59*s)*18.,h.GOLD,4.,true)

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		ORDERS:
			var line:Array=text(t,data.line)
			var side:="Слева" if _slot(t,mini(1,data.line))==0 else "Справа"
			j.fit(h,line[0] if data.line==2 else side+(" · Шёпот" if data.line==0 else " · Крик"),c+Vector2(0,-122),22,w,h.GOLD,h.BODY)
			t.g.wild.atlas._two_lines(h,line[1],c+Vector2(0,-72),w,20,h.IVORY)
			j.fit(h,["Прикрыл рот рукой. Губы едва дрогнули.","Разжал губы уже после крика.","На одном флаге затянут красный узел."][data.line],c+Vector2(0,-9),19,w,h.IVORY,h.BODY)
			info(t,h,c,w,48)
			pair(h,c,w,111,["first","second"],["Шёпот","Крик"])
			h.button("mines34_proof","Сверить печать",c+Vector2(0,176),w,false,55)
			pair(h,c,w,242,["l","r"],["Слева копия","Справа копия"])
		COUNTER:
			caption(t,h,c,w,3)
			j._lines(h,["Красная нить идёт к руке караульного.","Ловчий тянет её, как кукловод.","Можно успеть до выстрела." if t.ford.knows_flag(t) else "Знак скрыт. Белый край не опознать."],c+Vector2(0,1),w,20)
			pair(h,c,w,153,["parry","hold"],["Парировать","Держать брод"])
			if t.ford.knows_flag(t):h.button("mines34_flag","Белую кромку к воде",c+Vector2(0,233),w,true,64)
		PARRY,FLAG,HOLD:
			var lines:=[["«Подбей его клинок снизу, пока","петля тянет руку вперёд».","","Веди рукоять по стрелке."],["«Подними белый край над водой.","Смена увидит его».","","Протяни флаг от доски к воде."],["«Заведи оба корня под скобу!","Я задержу стрелков».","","Стрелки увидят караульного.","Его могут ранить."]]
			j._lines(h,lines[stage-PARRY],c+Vector2(0,-86),w,21)
			for i in (2 if stage==HOLD else 1):
				if stage!=HOLD or not data.bolts&(1<<i):_arrow(h,point(t,_origin(i)),point(t,_target(i)))
			info(t,h,c,w,113)
			if not data.bolts:h.button("mines34_again","Выбрать другой способ",c+Vector2(0,223),w,false,62)
		BELL:
			j.fit(h,"Перевозчик",c+Vector2(0,-119),22,w,h.GOLD,h.BODY)
			t.g.wild.atlas._two_lines(h,_price(t),c+Vector2(0,-65),w,20,h.IVORY)
			j._lines(h,["Дёрни за шнур вниз. Отбой услышат","на другом берегу, обоз срежет путь.","","Или вытяни штырь вправо. Тогда","колокол придётся снять. Обоз","пойдёт в обход."],c+Vector2(0,13),w,20)
			for i in 2:_arrow(h,point(t,_origin(i)),point(t,_target(i)))
			info(t,h,c,w,241)
