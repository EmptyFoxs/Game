extends "res://chronicle/forest34.gd"

const OFFER="У наковальни"
const INTRO="Отогреть шарниры или услышать бой часов"
enum {FIST=1,HEAT,CHIME,END}
const KNUCKLES=[Vector3(-1.25,.92,.2),Vector3(-.71,.92,-.39),Vector3(.0,.92,-.17),Vector3(.72,.92,-.39),Vector3(1.25,.92,.2)]
const BELLS=[Vector3(-.914,.924,.042),Vector3(.914,.924,.042)]
const SCORE=[0,1,1,0]
var missed:=false

func marker()->String:return "passage42"
func opening(_t)->int:return FIST
func reset():
	stage=0
	note=""
	data={"link":0,"heard":0}
	held=false
	drift=0.
	missed=false

func validate(_t):
	if stage==END:stage=FIST
	data.link=clampi(data.link,0,3) if stage==HEAT else 0
	data.heard=clampi(data.heard,0,3) if stage==CHIME else 0

func title(t)->String:
	if stage==END:return "На запад" if t.mines.smith43 else "Рисунок на меди"
	return ["","Кулак часового","Не урони уголёк","Часы в ладони"][stage]

func hint()->String:return "Шарниры свело от холода. Изнутри слышно, как тикают часы."

func coda(t)->Array:
	var lines:=["Под пальцем старая шестерёнка." if t.choice(42)==0 else "В ответ рука отбила четыре такта."]
	if t.mines.smith43:lines.append_array(["Кузнец узнал руку. Она указала","на запад. «Там гора. Я обещал","посмотреть с ним на закат»."])
	else:lines.append_array(["В кулаке сложенный лист.","Солнце садится за каньон.","Под рисунком рукой Кузнеца","выведено «после смены»."])
	return lines+["Из ладони выпал заводной ключ."]

func speak(t):
	if stage==FIST:t.speech.say(t,"Ты обещал, что мы увидим закат. Скажи, смена уже кончилась?","Голем")
	if stage==END:t.speech.say(t,"Я обещал посмотреть с ним на закат." if t.mines.smith43 else "Он нёс этот рисунок в кулаке все эти годы.","Кузнец" if t.mines.smith43 else "Горновой")

func press(t,key:String):
	if stage==FIST:
		if key=="ember":t.mines.start(t,HEAT)
		if key=="bell":t.mines.start(t,CHIME)
	elif key=="back":
		data.link=0
		data.heard=0
		t.mines.start(t,FIST)
	elif stage==CHIME and key in ["note0","note1"]:
		var i:=key.right(1).to_int()
		var head=site(t).get_node("Rod"+str(i))
		head.position.y=BELLS[i].y-.126
		head.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(head,"position:y",BELLS[i].y,.23)
		t.g.sound.play("rune" if i else "heavy")
		if SCORE[data.heard]==i:
			data.heard+=1
			note="Голем отбивает в ответ."
			if data.heard==4:
				t.mines.resolve(t,1)
				return
		else:
			data.heard=0
			note="Тиканье смолкло. Начни сначала."
		for j in 4:site(t).get_node("Tick"+str(j)).visible=j<data.heard

func can_drag()->bool:return stage==HEAT
func handle()->Vector3:return KNUCKLES[data.link]
func goal()->Vector3:return KNUCKLES[data.link+1]

func grab(t,p:Vector2)->bool:
	missed=false
	return super.grab(t,p)

func drag(t,p:Vector2):
	if Geometry2D.get_closest_point_to_segment(p,point(t,handle()),point(t,goal())).distance_to(p)>65.:missed=true
	super.drag(t,p)

func complete_drag(t):
	if missed:
		note="Не уходи с медной полосы."
		return
	if data.link==3:
		t.mines.resolve(t,0)
		return
	data.link+=1
	site(t).get_node("Gift").position=handle()
	site(t).get_node("Heat"+str(data.link)).show()
	t.g.sound.play("rune")
	note="Медь нагрелась. Веди дальше."

func _fingers(n,tool,open:bool,west:bool):
	var p:=Pieces.new()
	p.box(-.04,.98,.0,.992,.839,.264,p.IRON,p.METAL)
	for i in 5:
		var x:float=-.466+i*.221
		var high:float=.424+.182*sin(i*.847)
		var joint:=Vector3(x,1.399,.0)
		p.rod(joint-Vector3.UP*.612,joint,.093,p.BRONZE,p.METAL,10)
		p._hoop(joint,.111,.046,.104,p.BRASS,13)
		var tip:=joint+Vector3(0,.118,.316)
		if open:
			if west and i==0:tip=joint+Vector3(-.617,.0,.105)
			else:tip=joint+Vector3(.046*(i-2),high,.022)
		p.rod(joint,tip,.088,p.COPPER,p.METAL,11,.078)
		p.jewel(tip.x,tip.y,tip.z,.088,p.BRASS)
		var last:=tip+Vector3(0,-.48,.043)
		if open:last=tip+(Vector3(-.475,.0,0) if west and i==0 else Vector3(.036*(i-2),.235,.0))
		p.rod(tip,last,.084,p.BRONZE,p.METAL,10,.055)
		p.jewel(last.x,last.y,last.z,.059,p.COPPER)
	for j in 6:p.band(0,0,.078*j,.371-j*.018,.076,p.IRON if j%2 else p.COPPER,p.METAL,18)
	p._wheel(0,.578,.135,.206,true)
	if open and not west:
		p.box(-.025,1.056,.192,.848,.613,.019,p.CHALK,p.CLOTH)
		var horizon:=Vector3(0,.99,.214)
		for j in 10:
			var a:=PI*j/10.
			var b:=PI*(j+1)/10.
			p.face([horizon,horizon+Vector3(cos(a),sin(a),0)*.218,horizon+Vector3(cos(b),sin(b),0)*.218],p.ROSE,p.CLOTH)
		for j in 3:p.rod(Vector3(-.359,.977-j*.053,.225),Vector3(.339,.977-j*.053,.225),.012,p.WINE,p.CLOTH)
	tool.part(n,p,"West" if west else ("Sunset" if open else "Fist"))

func _heat(n,tool):
	press_plate(n,tool)
	var p:=Pieces.new()
	for i in 5:
		var at:Vector3=KNUCKLES[i]
		if i>0:p.rod(KNUCKLES[i-1],at,.061,p.BRONZE,p.METAL,8)
		p.band(at.x,at.z,.829,.181,.116,p.COPPER,p.METAL,15)
		p.band(at.x,at.z,.945,.121,.025,p.EBONY,p.METAL,15)
		var q:=Pieces.new()
		q.band(.0,.0,.035,.097,.031,q.FIRE,q.LIGHT,12)
		tool.part(n,q,"Heat"+str(i),at).visible=i<=data.link
	tool.part(n,p,"Conduit")
	var coal:=Pieces.new()
	coal._slag(.0,.055,.0,.137,.109,coal.WINE)
	coal.jewel(0,.151,.0,.089,coal.FIRE,coal.LIGHT)
	tool.part(n,coal,"Gift",handle())

func _anvil(n,tool):
	press_plate(n,tool)
	var p:=Pieces.new()
	p.box(0,.862,.01,2.435,.08,.718,p.IRON,p.METAL)
	p.rod(Vector3(1.168,.856,.0),Vector3(1.468,.856,.0),.162,p.SLATE,p.METAL,12,.011)
	for i in 2:
		var q:=Pieces.new()
		q.box(0,.023,.0,.51,.091,.671 if i==0 else .362,q.BRONZE if i==0 else q.BRASS,q.METAL)
		for j in range(i+1):q.box((j-i*.5)*.133,.078,0,.046,.023,.218,q.CHALK,q.CLOTH)
		tool.part(n,q,"Rod"+str(i),BELLS[i])
	for j in 4:
		var q:=Pieces.new()
		q.jewel((j-1.5)*.194,.89,.619,.061,q.PALE,q.LIGHT)
		tool.part(n,q,"Tick"+str(j)).visible=j<data.heard
		p.box((j-1.5)*.194,.861,-.547,.114,.029,.156 if SCORE[j] else .407,p.BRASS,p.METAL)
	tool.part(n,p,"Anvil")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==HEAT:_heat(n,tool)
	elif stage==CHIME:_anvil(n,tool)
	else:_fingers(n,tool,false,false)

func outcome(t,n):
	var tool=t.weigh.scenery
	_fingers(n,tool,true,t.mines.smith43)
	if t.mines.smith43:speaker(n,"smith","Smith",Vector3(.997,0,-.014),-.49)
	var key:=Pieces.new()
	key._hoop(Vector3(.0,.0,.0),.12,.034,.022,key.BRASS,15)
	key.rod(Vector3(.112,0,0),Vector3(.461,0,0),.039,key.COPPER,key.METAL,9)
	for x in [.342,.435]:key.rod(Vector3(x,.0,0),Vector3(x,-.105,.0),.035,key.BRASS,key.METAL)
	tool.part(n,key,"SpringKey",Vector3(.524,.157,.351))

func camera(_t)->Array:
	if stage in [HEAT,CHIME]:return [Vector3(.0,.894,.0),Vector3(.0,2.67,1.),7.064]
	return [Vector3(0,1.148,0),Vector3(0,.297,1.),7.326]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage==FIST:
		j._lines(h,["«Ты обещал, что мы увидим закат.","Скажи, смена уже кончилась?»","","Кузнец узнал свою руку." if 2 in t.company.party else "На ладони клеймо Кузнеца.","Внутри всё ещё тикают часы."],c+Vector2(0,-108),w,21)
		pair(h,c,w,228,["ember","bell"],["Перенести жар","Отбить такт"])
	elif stage==HEAT:
		j._lines(h,["Соедини шарниры жаром.","Веди уголёк вдоль полосы.","Отпускай на каждом кольце."],c+Vector2(0,-109),w,21)
		guides(t,h,c,w)
	else:
		j._lines(h,["Слушай часы или смотри на риски.","Длинная пластина слева.","Коснись обеих в нужном порядке.","Долгий, два коротких, долгий."],c+Vector2(0,-108),w,20)
		for i in 2:interact(h,"note"+str(i),point(t,BELLS[i]))
		info(t,h,c,w,104)
		h.button("mines34_back","Назад",c+Vector2(0,222),w,false,60)
