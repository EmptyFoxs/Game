extends "res://chronicle/forest34.gd"
const OFFER="К алтарю выкупа"
const INTRO="Сопоставить номера или привести учеников к Иве"
enum {ALTAR=1,PAIRS,LANE,WALK,VOICE,END}
const SOURCE=[Vector3(-.848,.942,.585),Vector3(.0,.942,.585),Vector3(.848,.942,.585)]
const GOAL=[Vector3(.0,.943,-.494),Vector3(.848,.943,-.494),Vector3(-.848,.943,-.494)]
var chosen:=-1
var over:=-1
func reset():
	data={"mode":0,"linked":0,"trip":0,"heard":0}
	stage=0
	note=""
	chosen=-1
	over=-1
func marker()->String:return "witness33" if stage==LANE else "passage33"
func opening(_t)->int:return ALTAR
func validate(_t):
	for key in ["mode","heard"]:data[key]=clampi(data[key],0,1)
	data.linked&=7
	data.trip=clampi(data.trip,0,10000)
	if stage==END:stage=ALTAR
	if stage in [PAIRS,LANE,WALK]:data.mode=int(stage!=PAIRS)
	if stage==PAIRS and data.linked==7:stage=VOICE
	if stage==VOICE:
		if data.mode and data.trip<10000:stage=WALK
		if not data.mode and data.linked!=7:stage=PAIRS
	else:data.heard=0
func title(_t)->String:return ["","Сколько осталось?","Старые номера","Двое у воды","Дойти вместе","Номер три","Место встречи"][stage]
func hint()->String:return "Проводи учеников от отмели до алтаря." if stage in [LANE,WALK] else "Дай одному из выросших детей слово у алтаря."
func coda(t)->Array:return ["На камне шесть половинок." if not t.choice(33) else "На камне три пары ладоней.","Ива вытаскивает белый камешек.","«Я согласилась отдать имя, чтобы","вы ушли. Раз вы здесь, могу","закончить рисунок»."]
func speak(t):
	if stage==END:say(t,1)
	elif stage==VOICE and data.heard:say(t,0)
	else:t.name27.say(t,"Я знала их только по номерам.","Ива")
func press(t,key:String):
	match stage:
		ALTAR:
			if key in ["match","walk"]:
				data.mode=int(key=="walk")
				t.mines.start(t,LANE if data.mode else PAIRS)
		PAIRS,LANE:
			if key=="back":t.mines.start(t,ALTAR)
			elif stage==LANE:
				if key=="orders":note="Он хочет спросить сам. Предложи идти с ним."
				if key=="escort":t.mines.start(t,WALK)
		WALK:
			if key=="hands" and data.trip==10000:t.mines.start(t,VOICE)
		VOICE:
			if key=="listen":
				data.heard=1
				say(t,0)
			elif key=="iva" and data.heard:decide(t,data.mode)
func grab(t,p:Vector2)->bool:
	if stage!=PAIRS:return false
	for i in 3:
		if data.linked&(1<<i) or p.distance_to(point(t,SOURCE[i]))>53.:continue
		chosen=i
		origin=p
		over=-1
		return true
	return false
func drag(t,p:Vector2):
	var land:=point(t,SOURCE[chosen])+p-origin
	over=-1
	for i in 3:
		if land.distance_to(point(t,GOAL[i]))<54.:over=i
	var a:=point(t,SOURCE[2])-point(t,SOURCE[0])
	var b:=point(t,SOURCE[1])-point(t,GOAL[0])
	var d:=land-point(t,SOURCE[1])
	site(t).get_node("Tag"+str(chosen)).position=Vector3(clampf(d.dot(a)*1.696/a.length_squared(),-1.23,1.23),1.064,clampf(.585+d.dot(b)*1.079/b.length_squared(),-.823,.826))
func cancel(t):
	if chosen>=0 and site(t)!=null:site(t).get_node("Tag"+str(chosen)).position=SOURCE[chosen]
	chosen=-1
	over=-1
func release(t):
	if chosen<0 or chosen!=over:
		cancel(t)
		note="Риски не совпали с точками."
		return
	data.linked|=1<<chosen
	site(t).get_node("Tag"+str(chosen)).position=GOAL[chosen]
	chosen=-1
	note=""
	if data.linked==7:t.mines.start(t,VOICE)
func _place(t,n):
	var fraction:float=data.trip*.0001
	for k in 2:
		var unit=n.get_node("Pupil"+str(k))
		var x:float=k*1.88-.94
		var a:Vector2=t.g.wild.center(8)+t.road.CONTACT[1]+Vector2(x,0.)
		var b:Vector2=t.g.wild.center(8)+t.road.ENTRY[1]+Vector2(x,.17)
		unit.global_position=t.g.floor_pos(a.lerp(b,fraction))
		unit.rotation.y=atan2(b.x-a.x,b.y-a.y) if fraction<1. else -.52*x
		unit.walking(fraction<1.)
func walk_kin(t,dt:float):
	if stage!=WALK or data.trip>=10000 or dt<=0.:return
	var n=site(t)
	if not is_instance_valid(n):return
	var distance:float=t.road.ENTRY[1].distance_to(t.road.CONTACT[1])
	data.trip=mini(10000,data.trip+ceili(67000.*minf(dt,.06)/distance))
	_place(t,n)
func _pupils(n):
	for k in 2:speaker(n,"mason" if k else "courier","Pupil"+str(k),Vector3(k*1.88-.94,.051,.08),.56-k*1.12)
func _tokens(n,tool,done:bool):
	press_plate(n,tool)
	var p:=Pieces.new()
	for i in 3:
		var v:Vector3=GOAL[i]
		p.band(v.x,v.z,.839,.269,.059,p.BRONZE,p.METAL,20)
		p.band(v.x,v.z,.898,.213,.023,p.EBONY,p.WOOD,20)
		var q:=Pieces.new()
		q.band(0,0,-.032,.189,.066,q.COPPER,q.METAL,18)
		for j in i+1:
			var x:float=.092*(j-.5*i)
			p.band(x+v.x,v.z,.915,.033,.019,p.PALE,p.GLASS,9)
			q.box(x,.045,0,.033,.023,.179,q.CHALK,q.CLOTH)
		tool.part(n,q,"Tag"+str(i),v if done or data.linked&(1<<i) else SOURCE[i])
	tool.part(n,p,"Altar")
func setup(t,n):
	if stage==PAIRS:_tokens(n,t.weigh.scenery,false)
	elif stage==LANE:_pupils(n)
	elif stage==WALK:
		iva(n,Vector3(0,.029,-.123))
		_pupils(n)
		_place(t,n)
	else:
		iva(n,Vector3(.667,.051,.043))
		speaker(n,"courier" if stage==VOICE else "priest","NumberThree",Vector3(-.693,.057,.074),.631)
func outcome(t,n):
	if t.choice(33):_pupils(n)
	else:_tokens(n,t.weigh.scenery,true)
	iva(n,Vector3(0,.047,-.181) if t.choice(33) else Vector3(1.081,.028,.938))
func camera(_t)->Array:
	if stage==PAIRS:return [Vector3(0,.903,.02),Vector3(.0,3.31,1.),7.026]
	return [Vector3(.0,.94,.19),Vector3(.0,.584,1.),7.482]
func controls(t,h,c:Vector2,w:float):
	var lines:Array=[[],["«Я знала их только по номерам».","Двое на берегу узнали Иву.","Третий пока не подходит."],["Перетащи жетоны к гнёздам.","Сколько черт, столько точек."],["«Скажете ей, что я помню,","кто грел мне руки?»"],["«Покажите ей мои руки»."],["Он раскрывает ладони.","«Третий. Ты не потерялся»."]][stage]
	if data.heard:caption(t,h,c,w,0)
	else:t.journal._lines(h,lines,c+Vector2(0,-97),w,21)
	info(t,h,c,w,86)
	match stage:
		ALTAR:pair(h,c,w,232,["match","walk"],["Свести жетоны","К людям"])
		PAIRS:h.button("mines34_back","К Иве",c+Vector2(0,227),w,false,60)
		LANE:pair(h,c,w,191,["orders","escort"],["Повторить зов","Идти вместе"])
		WALK:
			if data.trip==10000:h.button("mines34_hands","Дать им встретиться",c+Vector2(0,189),w,true,62)
			else:t.journal.fit(h,"Закрой окно и дождись учеников.",c,19,w,h.GOLD,h.BODY)
		VOICE:h.button("mines34_iva" if data.heard else "mines34_listen","Выслушать Иву" if data.heard else "Дать слово ученику",c+Vector2(0,207),w,true,62)
