extends RefCounted
# The testimony register and the two 3D grab points all belong to passage3.
# Only completed pawl stops are persisted. A cancelled drag never spends money.
const Scene=preload("res://chronicle/courtset34.gd")
const TESTS=preload("res://voices23/testimony.gd").SCENES
const LINE=TESTS[3]
const TOLL="passage3"
const FEE=8
const DENIALS=[
	["В шахте нет водоспуска.","Из трубы никто не мог ответить."],
	["Телега даже не была в городе.","Возницу я в глаза не видел."],
	["У меня не было списка детей.","Все платили безымянными жетонами."]]
const REBUTTALS=[
	["Мастер показал поворот трубы.","Мастер слышал засов в трубе."],
	["На пломбе щербинка городского жетона.","Возница побежал за пломбой в город."],
	["Первую строку закрыли жетоном Миры.","Подпись капитана есть на втором листе."]]
enum {OFF,HEARING,WINCH,TAGS,DRAWER,END}
var stage:=OFF
var after:=false
var record:=0
var allegation:=-1
var teeth:=0
var reply:=""
var art:=Scene.new()
var pointer:=-20
var origin:=Vector2.ZERO
var motion:=0.
var angle:=0.

func fresh():
	stage=OFF
	after=false
	record=0
	allegation=-1
	teeth=0
	reply=""
	pointer=-20
	motion=0.

func write(cfg:ConfigFile):
	for pair in [["stage",stage],["after",after],["proof",record],["claim",allegation],["pawl",teeth]]:
		cfg.set_value("chronicle","court34_"+pair[0],pair[1])

func read_save(t,cfg:ConfigFile):
	fresh()
	after=t.progress(0)>3 and t.choice(3)>=0 and cfg.get_value("chronicle","court34_after",false)==true
	var n=cfg.get_value("chronicle","court34_stage",0)
	if not n is int or n<HEARING or n>END or t.index!=3 or not t.road.agreed or t.resume_trail or not t.living.new_path(3):return
	var proof=cfg.get_value("chronicle","court34_proof",0)
	var pawl=cfg.get_value("chronicle","court34_pawl",0)
	var who=cfg.get_value("chronicle","court34_claim",-1)
	teeth=clampi(pawl,0,3) if pawl is int else 0
	if proof is int and proof>=0:
		for i in 3:
			if t.evidence(i)>0 and proof&(1<<i):record|=1<<i
	stage=n
	if t.choice(3)>=0:stage=END
	else:
		t.reward=false
		t.step=0
		if stage>=TAGS and not ((t.living.trial==1 and verified()) or (t.living.trial==2 and teeth==3)):stage=HEARING
		if stage==END or (stage==DRAWER and t.evidence(3)==0):stage=TAGS
		if stage==WINCH and teeth==3:teeth=2
		if stage==HEARING and who is int and who in [0,1,2] and not (record&(1<<who)):allegation=who

func active(t)->bool:
	return stage>OFF and t.index==3 and t.road.agreed and not t.active and not t.resume_trail

func offered(t)->bool:
	return stage==OFF and t.index==3 and not t.active and t.step==0 and t.choice(3)<0 and t.road.agreed and t.living.new_path(3) and not t.resume_trail and t.parent_page!="title" and t.road.near()

func on_site(t)->bool:
	if t.parent_page=="title" or not t.g.wild.active or not t.road.near():return false
	var spot=t.g.wild.objs.get(TOLL)
	return spot!=null and is_instance_valid(spot.node) and spot.node.is_visible_in_tree() and not t.g.tracker._danger()

func close_up(t)->bool:
	return active(t) and t.g.page=="trail_map" and t.parent_page!="title" and t.road.near()

func verified()->bool:
	# Two different contradictions. Repeating one statement cannot add a vote.
	return record in [3,5,6,7]

func title(t)->String:
	match stage:
		HEARING:return "Слово против слова"
		WINCH:return "Ворот заслонки"
		TAGS:return "Цена за улыбку"
		DRAWER:return "Щель под лотком"
	return "Родные у спуска" if t.choice(3)==0 else "Счёт за молочные зубы"

func hint()->String:
	match stage:
		HEARING:return "У кассы опровергни два заявления Сборщика. Без улик можно поднять заслонку силой."
		WINCH:return "Возвращайся к кассе. На вороте осталось поднять зубцов — %d."%(3-teeth)
		DRAWER:return "Под кассой есть вторая ручка. Вернись и открой ящик."
		TAGS:return "Узнай у стража, почему на бирках две разные цены."
	return "Вернись к нижнему спуску за наградой."

func next_story(t)->Array:
	return [t.Story.JOURNEYS[3].answers[t.choice(3)][2],
		"Мать узнала узелок на ручке корзины." if t.choice(3)==0 else "На обороте счёта нарисована корзина с мелом.",
		"Сборщик указал короткую дорогу к детям." if t.living.trial==1 else "Теперь в обход. Ищи белые ладони у клети."]

func greet(t):
	if not close_up(t):return
	if stage==HEARING and allegation>=0:t.speech.say(t," ".join(DENIALS[allegation]),"Сборщик")
	if stage==TAGS:t.speech.say(t,_line(t),LINE.speaker)

func _line(t)->String:
	if t.evidence(3)==2:return LINE.trick
	if t.evidence(3)==1:return LINE.yes
	return LINE.tell if reply.is_empty() else LINE.no

func _next(t,n:int):
	stage=n
	allegation=-1
	reply=""
	t.g.wild.refresh()
	t.g.panel("trail_map")
	greet(t)

func _settle(t,peaceful:bool):
	t.living.trial=1 if peaceful else 2
	t.g.sound.play("loot")
	_next(t,TAGS)

func _challenge(t,k:String):
	match k:
		"claim0","claim1","claim2":
			var i:=int(k.right(1))
			if not (record&(1<<i)):
				allegation=i
				reply=""
				greet(t)
		"evidence0","evidence1","evidence2":
			var i:=int(k.right(1))
			if allegation<0 or t.evidence(i)==0 or record&(1<<i):return
			if allegation!=i:
				reply="Страж ищет связь с этими словами."
				return
			record|=1<<i
			allegation=-1
			reply=REBUTTALS[i][t.evidence(i)-1]
			t.speech.say(t,reply,TESTS[i].speaker)
			t.g.sound.play("reply")
			art.pose(t)
		"return":
			allegation=-1
			reply=""
		"verdict":
			if verified():_settle(t,true)
		"force":_next(t,WINCH)

func command(t,cmd:String)->bool:
	if cmd!="trail_court34" and not cmd.begins_with("court34_"):return false
	if t.g.page!="trail_map" or pointer!=-20:return true
	if not active(t) and not (cmd=="trail_court34" and offered(t)):return true
	if not on_site(t):
		if t.g.tracker._danger():
			t.g.panel("")
			t.g.note("Сначала оторвись от врагов")
		return true
	var k:=cmd.trim_prefix("court34_")
	match stage:
		OFF:_next(t,HEARING)
		HEARING:_challenge(t,k)
		WINCH:
			if k=="court":_next(t,HEARING)
		TAGS:
			if not t.evidence(3):
				if k=="years":reply=LINE.no
				elif k in ["tooth","trick"]:t.living.clues[3]=2 if k=="trick" else 1
				else:return true
				greet(t)
			elif k=="redeem" and t.choice(3)<0:
				# Assignment against the reward keeps this route open at zero silver.
				t.decisions[3]=0
				_next(t,END)
			elif k=="pry":_next(t,DRAWER)
		DRAWER:
			if k=="leave":_next(t,TAGS)
		END:
			if k=="finish":
				t.step=t.parts()
				t.seal(false)
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

# Grab the projected crank knob or drawer pull itself. The scene mesh follows
# the finger until release. The wheel ratchets so a full turn is never needed.
func grab(t,id:int,pos:Vector2)->bool:
	if pointer!=-20:return true
	if stage not in [WINCH,DRAWER] or not close_up(t) or not on_site(t):return false
	var grip:Vector2=art.grip(t)
	if pos.distance_to(grip)>49.:return false
	pointer=id
	origin=pos
	angle=(pos-art.axle(t)).angle()
	motion=0.
	reply=""
	return true

func drag(t,id:int,pos:Vector2)->bool:
	if pointer!=id:return false
	if not close_up(t) or not on_site(t):
		cancel_grip(t)
		return true
	if stage==WINCH:
		var axis:Vector2=pos-art.axle(t)
		if axis.length()>32.:
			var a:=axis.angle()
			motion=clampf(motion+angle_difference(angle,a),0.,float(3-teeth)*PI/3.)
			angle=a
	else:
		var rail:Vector2=art.rail(t)
		motion=clampf((pos-origin).dot(rail)/maxf(rail.length_squared(),1.),0.,1.)
	art.pose(t)
	return true

func cancel_grip(t):
	if pointer==-20:return
	pointer=-20
	motion=0.
	if active(t) and t.g.wild.active:art.pose(t)

func drop(t,id:int,cancel:bool)->bool:
	if pointer!=id:return false
	if cancel or not close_up(t) or not on_site(t):
		cancel_grip(t)
		return true
	var travel:=motion
	cancel_grip(t)
	if stage==WINCH:
		var ticks:=floori((travel+.16)/(PI/3.))
		teeth=mini(3,teeth+ticks)
		if teeth==3:_settle(t,false)
		else:
			if ticks:t.g.sound.play("reply")
			else:reply="Веди ручку по дуге до следующей риски."
			art.pose(t)
	elif stage==DRAWER and t.choice(3)<0:
		if travel>=.78:
			t.decisions[3]=1
			t.g.sound.play("loot")
			_next(t,END)
		else:reply="Тяни за кольцо к себе, вдоль полозьев."
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func _hearing(t,h,c:Vector2,w:float):
	var j=t.journal
	var n:=0
	for i in 3:
		if record&(1<<i):n+=1
	if allegation<0:
		var line:="Опровергни два заявления Сборщика."
		if t.living.count_clues(3)<2:line="Улик мало. Подними заслонку сам."
		elif verified():line="Двух показаний хватит для суда."
		j.fit(h,line,c+Vector2(0,-124),22,w,h.IVORY,h.BODY)
		for i in 3:
			var at:=c+Vector2(0,-62+i*73)
			if record&(1<<i):
				h.gem(at-Vector2(w*.5-21,0),9,h.GOLD)
				j.fit(h,REBUTTALS[i][t.evidence(i)-1],at,21,w-78,h.HIGHLIGHT,h.BODY)
			else:h.button("court34_claim"+str(i),DENIALS[i][0],at,w,false,60)
		j.fit(h,reply if reply!="" else ("Суд готов заслушать свидетелей." if verified() else "Показаний для суда   ·   %d / 2"%n),c+Vector2(0,145),20,w,h.GOLD,h.BODY)
		if verified():h.button("court34_verdict","Огласить показания",c+Vector2(0,206),w,true,60)
		h.button("court34_force","Поднять заслонку силой",c+Vector2(0,273),w,false,57)
	else:
		j._lines(h,DENIALS[allegation],c+Vector2(0,-132),w,22)
		j.fit(h,"Что ему противоречит?",c+Vector2(0,-47),22,w,h.GOLD,h.BODY)
		for i in 3:
			var id:int=(i+1)%3
			var at:=c+Vector2(0,9+i*64)
			var proof:int=t.evidence(id)
			if not proof or record&(1<<id):
				j.fit(h,TESTS[id].speaker+("   ·   учтено" if record&(1<<id) else "   ·   нет улики"),at,20,w,t.journal.DIM,h.BODY)
			else:h.button("court34_evidence"+str(id),TESTS[id].trace if proof==2 else TESTS[id].fact,at,w,false,54)
		j.fit(h,reply,c+Vector2(0,196),21,w,h.GOLD,h.BODY)
		h.button("court34_return","К другим показаниям",c+Vector2(0,263),w,false,61)

func _guide(t,h):
	var a:Vector2=art.grip(t)
	var b:Vector2
	var points:=PackedVector2Array()
	if stage==WINCH:
		var pivot:Vector2=art.axle(t)
		for i in 18:points.append(pivot+(a-pivot).rotated(.067*i))
	else:
		points.append(a)
		points.append(a+art.rail(t)*(1.-motion))
	b=points[-1]
	var d:Vector2=(b-points[-2]).normalized()
	h.draw_polyline(points,Color(h.INK,.82),9.,true)
	h.draw_polyline(points,h.GOLD,4.,true)
	for s in [-1.,1.]:h.draw_line(b,b-d.rotated(s*.55)*20.,h.GOLD,5.,true)
	h.draw_circle(a,35.,Color(h.INK,.72),false,8.,true)
	h.draw_circle(a,35.,h.HIGHLIGHT,false,3.,true)

func draw(t,h,c:Vector2,w:float):
	var j=t.journal
	if not close_up(t):
		j.fit(h,title(t),c+Vector2(0,-116),32,w,h.HIGHLIGHT,h.TITLE)
		t.g.wild.atlas._two_lines(h,hint(),c,w,22,h.IVORY)
		h.button("trail_begin",t.road.label(),c+Vector2(0,222),w,true,66)
		return
	j.fit(h,title(t),c+Vector2(0,-181),31,w,h.HIGHLIGHT,h.TITLE)
	match stage:
		HEARING:_hearing(t,h,c,w)
		WINCH,DRAWER:
			var words:=["Проведи ручку по часовой стрелке.","За каждый зубец цепляется стопор.","Отпусти ручку и возьмись за неё снова.","Сборщик скроет короткий путь. Пойдёшь","в обход, по меловым следам."] if stage==WINCH else ["Положи палец на латунное кольцо.","Потяни ящик на себя, до конца.","Тогда Сборщик заберёт бирки.","У тебя останется его счёт."]
			j._lines(h,words,c+Vector2(0,-115),w,22)
			if stage==WINCH:
				for i in 3:h.gem(c+Vector2((i-1)*48,92),12,h.HIGHLIGHT if i<teeth else h.BRASS)
			j.fit(h,reply,c+Vector2(0,154),20,w,h.GOLD,h.BODY)
			var cmd:="court" if stage==WINCH else "leave"
			h.button("court34_"+cmd,"Вернуться к суду" if stage==WINCH else "Оставить ящик",c+Vector2(0,240),w,false,62)
			_guide(t,h)
		TAGS:
			j.fit(h,"Сборщик открыл спуск." if t.living.trial==1 else "Заслонка поднята. Сборщик отступил.",c+Vector2(0,-123),22,w,h.GOLD,h.BODY)
			j.fit(h,LINE.speaker,c+Vector2(0,-76),22,w,h.IVORY,h.TITLE)
			t.g.wild.atlas._two_lines(h,_line(t),c+Vector2(0,-6),w,21,h.IVORY)
			if not t.evidence(3):
				h.button("court34_tooth",LINE.guess[0],c+Vector2(0,108),w,false,58)
				h.button("court34_years",LINE.guess[1],c+Vector2(0,182),w,false,58)
				h.button("court34_trick",LINE.tricks[t.g.build.job],c+Vector2(0,256),w,false,58)
			else:
				j.fit(h,"За бирки из награды вычтут %d серебра."%FEE,c+Vector2(0,99),20,w,h.GOLD,h.BODY)
				h.button("court34_redeem","Выкупить бирки",c+Vector2(0,175),w,true,64)
				h.button("court34_pry","Осмотреть дно кассы",c+Vector2(0,257),w,false,64)
		END:
			var lines:=next_story(t)
			lines.push_front("Мать крутит бирку, как детский волчок." if t.choice(3)==0 else "Страж проводит ногтем по строчке.")
			lines.push_front("«У моего тоже щербинка. Дай взглянуть»." if t.choice(3)==0 else "«С утра у сына под подушкой пусто».")
			j._lines(h,lines,c+Vector2(0,-116),w,22)
			h.button("court34_finish","К белым ладоням",c+Vector2(0,204),w,true,68)

func side34(t,h):
	var w:float=t.rescue.width34(h.size)
	var c:=Vector2(h.size.x-w*.5-24.,h.size.y*.5)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false,Color(1.,1.,1.,.39))
	t.journal._frame(h,Rect2(c-Vector2(w*.5,312),Vector2(w,624)))
	h.words("ПОШЛИНА ЗА ВХОД   ·   НИЖНИЙ СПУСК",c+Vector2(0,-263),20,h.GOLD)
	h.linework(c+Vector2(0,-224),150)
	draw(t,h,c,w-48.)
	h.button("trail_back","Осмотреться",Vector2(164,h.size.y-66),264,false,66)
