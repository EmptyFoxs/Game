extends "res://chronicle/minepiece34.gd"
const OFFER="К барабанщику"
const INTRO="Плац или старый проход"
const LINE=preload("res://voices23/testimony.gd").SCENES[10]
const FILM=preload("res://dub23/lines.gd")
const HAIR=Vector3(-.549,1.436,-.083)
const ENDHAIR=Vector3(.325,.923,.525)
enum {MOVE=1,ASK,RESCUE,BEAT,CUT,END}
var cursor:=Vector2.ZERO
var cut:=false

# One bar is four strokes. The fourth falls on the wooden rim, holding
# the ranks still. Manual mode advances the identical animation by stages.
class Clock extends Node3D:
	var pulse:=0
	var spent:=0.
	var manual:=false
	func _ready():
		process_mode=Node.PROCESS_MODE_ALWAYS
	func open()->bool:return pulse==3
	func advance():
		pulse=(pulse+1)%4
		spent=0.
		pose()
	func pose():
		for i in 2:
			var stick=get_child(i)
			stick.rotation.x=(.097 if open() else .84) if i==pulse%2 else -.533
			if open():stick.rotation.x=-.15
			stick.rotation.y=(-.49 if i==1 else .49) if open() else .0
		for i in 4:get_node("Beat"+str(i)).visible=i<=pulse
	func _process(dt:float):
		if manual or not is_visible_in_tree():return
		spent+=dt
		if spent>(1.31 if open() else .56):advance()

func reset():
	stage=0
	note=""
	data={"steps":0,"manual":0,"pulse":0,"beats":0}
	cut=false

func marker()->String:return "passage10"
func opening(t)->int:
	data.steps=1 if t.evidence(9)==2 else 0
	return MOVE

func validate(t):
	data.steps=clampi(data.steps,0,2)
	data.manual=clampi(data.manual,0,1)
	data.pulse=clampi(data.pulse,0,3)
	data.beats=clampi(data.beats,0,2)
	if stage==END or (stage>ASK and not t.evidence(10)):stage=ASK

func title(t)->String:
	match stage:
		MOVE:return "Между взмахами"
		ASK:return "Четвёртый удар"
		RESCUE:return "Зацепилась коса"
		BEAT:return "Дробь отбоя"
		CUT:return "Острый край"
	return "Свободен" if t.choice(10)==0 else "К знамени"

func hint()->String:return "Вернись к оружейной на западе крепости. На четвёртом ударе полк замирает."

func coda(t)->Array:
	var line:String=FILM.ACTS[10][2][1]
	if t.choice(10)==0:return ["Мира   ·   "+line,"«Мама так стучала, когда шла со смены».","Он сам отводит косу с лица и уходит.","Вместе с ним уходит и дробь отбоя.","Сотник поднимает знамя."]
	return ["Мира   ·   "+line,"Ты бьёшь за него. Два коротких и долгий.","Передние ряды отступают на шаг.","Между ними видно синий шнурок.","Осталось позвать свободного часового."]

func speak(t):
	if stage in [MOVE,ASK,END]:
		var i:=0 if stage==MOVE else 1 if stage==ASK else 2
		var b:Dictionary=t.speech.scene(t)[i]
		t.speech.play(t,b.key,b.text,b.speaker)
	elif stage==RESCUE:t.speech.say(t,LINE.trick if t.evidence(10)==2 else LINE.yes,LINE.speaker)
	else:t.speech.say(t,LINE.open,LINE.speaker)

func press(t,key:String):
	match stage:
		MOVE:
			var n=site(t)
			var clock=n.get_node("Clock")
			if key=="mode":
				clock.manual=not clock.manual
				data.manual=int(clock.manual)
			elif key=="stroke" and clock.manual:
				clock.advance()
				t.g.sound.play("step" if clock.open() else "heavy")
			elif key=="advance":
				if clock.open():
					data.steps+=1
					if data.steps==3:
						t.mines.start(t,ASK)
						return
					clock.advance()
					note="За щитом. Дождись следующей паузы."
				else:
					data.steps=maxi(0,data.steps-1)
					note="Удар по коже. Строй оттеснил тебя."
				_cover(n)
			data.pulse=clock.pulse
		ASK:
			if key=="third":
				note=LINE.no
				t.speech.say(t,note,LINE.speaker)
			elif key in ["fourth","trick"]:
				t.living.clues[10]=1 if key=="fourth" else 2
				t.mines.start(t,RESCUE)
		RESCUE:
			if key in ["free","signal"]:t.mines.start(t,CUT if key=="free" else BEAT)
		BEAT,CUT:
			if key=="back":t.mines.start(t,RESCUE)
			elif stage==BEAT and key in ["short","long"]:
				if (key=="long")!=(data.beats==2):
					note="Полк сжал кулаки. Начни заново."
					data.beats=0
				else:
					data.beats+=1
					note="Дерево. Теперь прочти следующую метку."
					t.g.sound.play("step")
				if data.beats==3:t.mines.resolve(t,1)
				else:_signal(site(t))

func grab(t,p:Vector2)->bool:
	if stage!=CUT:return false
	var at:=point(t,HAIR.lerp(ENDHAIR,.5))
	if absf(p.x-at.x)>132 or absf(p.y-at.y)>114:return false
	cut=false
	cursor=p
	return true

func drag(t,p:Vector2):
	var a:=point(t,HAIR.lerp(ENDHAIR,.19))
	var b:=point(t,HAIR.lerp(ENDHAIR,.83))
	if Geometry2D.segment_intersects_segment(cursor,p,a,b)!=null:cut=true
	cursor=p

func cancel(_t):cut=false

func release(t):
	if cut:
		t.g.sound.play("swing")
		t.mines.resolve(t,0)
	else:note="Проведи поперёк светлой пряди."

func _cover(n):
	for i in 3:n.get_node("Rank"+str(i)).rotation.y=-1.23 if i<data.steps else .0

func _ranks(n,tool):
	for i in 3:
		var p:=Pieces.new()
		p._shield(0,.478,.0)
		p._helmet(0,.854,.0)
		tool.part(n,p,"Rank"+str(i),Vector3((i-1)*1.067,.0,.824))

func _plate(n,tool):
	var p:=Pieces.new()
	p.band(.38,0,.0,.52,.907,p.WINE,p.WOOD,24)
	p.band(.38,0,.91,.544,.056,p.IVORY,p.CLOTH,24)
	for y in [.081,.781]:p.band(.38,0,y,.551,.075,p.BRASS,p.METAL,24)
	for i in 12:
		var a:=TAU*i/12.
		for s in [-1.,1.]:p.rod(p.polar(.38,.841,0,.552,a),p.polar(.38,.122,0,.552,a+.249*s),.021,p.IVORY,p.CLOTH,6)
	tool.part(n,p,"Skin")

func _rope(n,tool):
	var braid:=Pieces.new()
	for k in 3:
		for j in 16:
			var a:=k*TAU/3.+j*1.21
			var p:=HAIR.lerp(ENDHAIR,j/16.)+Vector3(.025*cos(a),.052*cos(a),.053*sin(a))
			var q:=HAIR.lerp(ENDHAIR,(j+1)/16.)+Vector3(.025*cos(a+1.21),.052*cos(a+1.21),.053*sin(a+1.21))
			braid.rod(p,q,.035,[braid.BEAM,braid.BRASS,braid.IVORY][k],braid.CLOTH,6)
	tool.part(n,braid,"Braid")

func _signal(n):
	for i in 3:n.get_node("Flash"+str(i)).visible=i<data.beats

func _drill(n,tool):
	var clock:=Clock.new()
	clock.name="Clock"
	n.add_child(clock)
	clock.manual=bool(data.manual)
	clock.pulse=data.pulse
	for i in 2:
		var stick:=Pieces.new()
		stick.rod(Vector3.ZERO,Vector3(.0,.0,.742),.034,stick.OAK,stick.WOOD,8)
		stick.jewel(.0,.0,.752,.079,stick.BRASS)
		tool.part(clock,stick,"Stick"+str(i),Vector3(.185+i*.387,1.559,-.394))
	for i in 4:
		var b:=Pieces.new()
		b.jewel((i-1.5)*.306,2.033,.043,.098,b.FIRE if i<3 else b.PALE,b.LIGHT)
		tool.part(clock,b,"Beat"+str(i))
	clock.pose()

func setup(t,n):
	var tool=t.weigh.scenery
	_plate(n,tool)
	tool.actor(n,"citizen","Child",-.614,-.258)
	n.get_node("Child").rotation.y=.45
	if stage==MOVE:
		_ranks(n,tool)
		_drill(n,tool)
		_cover(n)
	else:
		_rope(n,tool)
		if stage==BEAT:
			for i in 3:
				var p:=Pieces.new()
				p.rod(Vector3(-.067,.0,0),Vector3(.067 if i<2 else .279,.0,0),.048,p.PALE,p.LIGHT,9)
				tool.part(n,p,"Flash"+str(i),Vector3(-.678+i*.589,1.194,.762))
			_signal(n)

func outcome(t,n):
	var tool=t.weigh.scenery
	_plate(n,tool)
	if t.choice(10)==0:
		tool.actor(n,"citizen","Leaving",-.62,-.258)
		var child=n.get_node("Leaving")
		child.rotation.y=-1.14
		child.process_mode=Node.PROCESS_MODE_ALWAYS
		child.walking(true)
		var walk=child.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		walk.tween_property(child,"position",Vector3(-1.606,0,.241),1.06)
		walk.tween_callback(child.walking.bind(false))
	else:
		_ranks(n,tool)
		for i in 3:
			var shield=n.get_node("Rank"+str(i))
			shield.rotation.y=1.28
			shield.position.x=-1.173 if i==0 else 1.394
			shield.position.z=.879-i*.541

func camera(_t)->Array:
	if stage==CUT:return [Vector3(0,1.054,.0),Vector3(.0,.21,1.),4.411]
	return [Vector3(0,1.018,.0),Vector3(.08,.444,1.),7.91]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		MOVE:
			var clock=site(t).get_node("Clock")
			j.fit(h,"Мира   ·   "+FILM.ACTS[10][0][1],c+Vector2(0,-111),22,w,h.IVORY,h.BODY)
			j._lines(h,["Три удара по коже. Четвёртый глохнет.","Шагай на паузе, когда руки разведены.","Можно вести счёт без спешки."],c+Vector2(0,-65),w,21)
			j.fit(h,("Пауза" if clock.open() else "Удар "+str(clock.pulse+1))+"    ·    За щитами "+str(data.steps)+" / 3",c+Vector2(0,61),24,w,h.GOLD,h.BODY)
			j.fit(h,note if note!="" else ("В книге есть обход первого ряда." if t.evidence(9)==2 else "Писарь видит весь плац."),c+Vector2(0,113),20,w,h.IVORY,h.BODY)
			h.button("mines34_mode","В ритме" if clock.manual else "Без спешки",c+Vector2(0,176),w,false,58)
			if clock.manual:pair(h,c,w,251,["stroke","advance"],["Взмах","Шаг"])
			else:h.button("mines34_advance","Шаг",c+Vector2(0,251),w,true,62)
		ASK:
			j.fit(h,"Мастер   ·   "+FILM.ACTS[10][1][1],c+Vector2(0,-111),21,w,h.GOLD,h.BODY)
			t.g.wild.atlas._two_lines(h,LINE.tell if note=="" else note,c+Vector2(0,-22),w,21,h.IVORY)
			for i in 3:h.button("mines34_"+["third","fourth","trick"][i],[LINE.guess[1],LINE.guess[0],LINE.tricks[t.g.build.job]][i],c+Vector2(0,85+73*i),w,false,62)
		RESCUE:
			t.g.wild.atlas._two_lines(h,LINE.trick if t.evidence(10)==2 else LINE.yes,c+Vector2(0,-76),w,21,h.IVORY)
			j._lines(h,["Срезать косу — и он уйдёт домой.","Подменить дробь — и полк расступится.","Но у барабана останется мальчишка."],c+Vector2(0,7),w,21)
			pair(h,c,w,222,["free","signal"],["Срезать косу","Подменить дробь"])
		CUT,BEAT:
			t.g.wild.atlas._two_lines(h,LINE.open,c+Vector2(0,-73),w,21,h.IVORY)
			if stage==CUT:
				ring(h,point(t,HAIR.lerp(ENDHAIR,.5)),60.)
				j.fit(h,"Проведи пальцем поперёк косы.",c+Vector2(0,43),22,w,h.GOLD,h.BODY)
			else:
				j.fit(h,"Повтори зарубки на палочке.",c+Vector2(0,18),21,w,h.IVORY,h.BODY)
				for i in 3:
					var x:float=c.x-85.+i*76.
					h.draw_line(Vector2(x,c.y+62),Vector2(x+(24 if i<2 else 69),c.y+62),h.GOLD if i<data.beats else h.BRASS,11.)
				pair(h,c,w,177,["short","long"],["Короткий","Долгий"])
			j.fit(h,note,c+Vector2(0,113),20,w,h.GOLD,h.BODY)
			h.button("mines34_back","Назад",c+Vector2(0,255),w,false,58)
