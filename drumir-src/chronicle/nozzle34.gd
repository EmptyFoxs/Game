extends "res://chronicle/forest34.gd"

const OFFER="Войти к горну"
const INTRO="Остановить тягу или снять со смены рабочие фартуки"
enum {DOOR=1,FLUES,COATS,END}
const PERIOD=3.6
const PORTS=[Vector3(-.71,1.24,.317),Vector3(.71,1.24,.317)]
const CLOTH=[Vector3(-.791,.984,.369),Vector3(.791,.984,.369)]
const RISE=Vector3(0,.742,0)
var beat:=0.
var picked:=-1

func reset():
	stage=0
	data={"plug":0,"off":0,"slow":0,"pulse":0}
	note=""
	beat=0.
	picked=-1
	drift=0.

func marker()->String:return "passage40"
func opening(_t)->int:return DOOR
func validate(_t):
	if stage==END:stage=DOOR
	for key in ["plug","off"]:data[key]=clampi(data[key],0,2)
	for key in ["pulse","slow"]:data[key]=clampi(data[key],0,1)
	if stage!=COATS:data.off=0
	if stage!=FLUES:data.plug=0

func title(t)->String:
	if stage==END:return "Скрежет под печью" if not t.choice(40) else "Вход закрыт"
	return ["","Горн дышит сам","Между вдохами","Шнуры на шее"][stage]

func hint()->String:return "В мастерской ждут отбоя. Тяга уже рвёт одежду на плечах."

func coda(t)->Array:
	if t.choice(40):return ["Два фартука остались на двери.","«Без них нас не пустят назад».","За стеной кто-то считает удары.","«А если он там совсем один?»"]
	return ["В тишине слышен скрежет.","«Мы сняли меха три дня назад.","Кто же крутит колесо?»","На каждом обороте снизу","доносится обрывок слова."]

func speak(t):
	if stage==END and not t.choice(40):t.g.sound.play("heavy")
	if stage==END:t.speech.say(t,"Без них нас не пустят назад." if t.choice(40) else "Мы сняли меха три дня назад. Кто же крутит колесо?","Подмастерье")
	elif stage==DOOR:t.speech.say(t,"Мою сестру уже два раза затянуло к горну. Она опять встала на место.","Подмастерье")

func quiet(i:int)->bool:
	if stage==FLUES and data.slow:return data.pulse==i
	return fposmod(beat+i*PERIOD*.5,PERIOD)>=2.15

func _sync(n):
	for i in 2:
		var shut:bool=bool(data.plug&(1<<i))
		var fire=n.get_node("Jet"+str(i))
		fire.visible=not shut
		fire.scale=Vector3(1.,1.,.142 if quiet(i) else .92+.079*sin(beat*13.2))
		n.get_node("Plug"+str(i)).visible=shut

func tick34(t,dt:float):
	if stage not in [DOOR,FLUES] or (stage==FLUES and data.slow):return
	var n=site(t)
	if n==null or not n.has_node("Jet0"):return
	beat=fposmod(beat+minf(dt,.08),PERIOD)
	_sync(n)
	t.g.hud.queue_redraw()

func press(t,key:String):
	if stage==DOOR:
		if key=="valves":t.mines.start(t,FLUES)
		if key=="undress":t.mines.start(t,COATS)
	elif key=="back":
		data.plug=0
		data.off=0
		t.mines.start(t,DOOR)
	elif stage==FLUES:
		if key=="pace":
			data.slow=1-data.slow
			note=""
		elif key=="step" and data.slow:data.pulse=1-data.pulse
		elif key in ["cap0","cap1"]:
			var i:=int(key.right(1))
			if data.plug&(1<<i):return
			if not quiet(i):
				note="Тяга выбила пробку. Жди тишины."
				t.g.sound.play("heavy")
				return
			data.plug|=1<<i
			t.g.sound.play("parry")
			note="Одно сопло закрыто."
			if data.plug==3:
				t.mines.resolve(t,0)
				return
		_sync(site(t))

func grab(t,p:Vector2)->bool:
	if stage!=COATS:return false
	for i in 2:
		if data.off&(1<<i) or p.distance_to(point(t,CLOTH[i]))>63.:continue
		picked=i
		origin=p
		drift=0.
		note=""
		return true
	return false

func drag(t,p:Vector2):
	if picked<0:return
	var v:=point(t,CLOTH[picked]+RISE)-point(t,CLOTH[picked])
	drift=clampf((p-origin).dot(v)/maxf(v.length_squared(),.001),0.,1.)
	site(t).get_node("Apron"+str(picked)).position=CLOTH[picked]+RISE*drift

func cancel(t):
	if picked>=0 and site(t)!=null:site(t).get_node("Apron"+str(picked)).position=CLOTH[picked]
	picked=-1
	drift=0.

func release(t):
	if picked<0:return
	var i:=picked
	var ok:=drift>.82
	cancel(t)
	if not ok:
		note="Подними петлю над головой."
		return
	data.off|=1<<i
	site(t).get_node("Apron"+str(i)).hide()
	site(t).get_node("Worker"+str(i)).hide()
	t.g.sound.play("reply")
	note="Один уже вышел. Теперь второй."
	if data.off==3:t.mines.resolve(t,1)

func _apron(n,tool,i:int,at:Vector3):
	var p:=Pieces.new()
	var leather:=p.WINE if i else p.OAK
	for j in 8:
		var x:=(j-4)*.054
		var z:=.023*cos(j*1.42)
		var next:=.023*cos((j+1)*1.42)
		p.face([Vector3(x*1.31,-.498,z),Vector3((x+.054)*1.31,-.498,next),Vector3(x+.054,.145,next-.024),Vector3(x,.145,z-.024)],leather,p.CLOTH)
	p._hoop(Vector3(0,.283,-.084),.192,.031,.034,p.BEAM,18)
	p.box(0,-.19,.029,.259,.164,.035,p.BEAM,p.CLOTH)
	for v in [-.154,.154]:p.jewel(v,.081,.021,.032,p.BRASS)
	return tool.part(n,p,"Apron"+str(i),at)

func _furnace(n,tool,shut:bool):
	var p:=Pieces.new()
	p.rng.seed=6441
	for k in 8:
		for j in 6:p.box((j-2.5)*.485,k*.264+.127,-.327,.476,.255,.615,p.vary(p.SLATE),p.STONE)
	for y in [.279,.59,1.927]:p.box(0,y,.015,3.018,.091,.09,p.BRONZE,p.METAL)
	for i in 2:
		var v:Vector3=PORTS[i]
		p.rod(v-Vector3.BACK*.365,v,.446,p.IRON,p.METAL,20,.346)
		p._hoop(v,.361,.061,.051,p.COPPER)
		p.rod(v,v+Vector3.BACK*.012,.302,p.EBONY,p.STONE,20,.0)
		var lid:=Pieces.new()
		lid.rod(Vector3.ZERO,Vector3.BACK*.13,.311,p.BRONZE,p.METAL,18,.343)
		lid.rod(Vector3.BACK*.13,Vector3.BACK*.139,.343,p.BRASS,p.METAL,18,.0)
		lid.box(0,0,.18,.372,.067,.086,p.IRON,p.METAL)
		tool.part(n,lid,"Plug"+str(i),v).visible=shut
		if not shut:
			var q:=Pieces.new()
			for j in 6:
				var a:=TAU*j/6.
				var foot:=Vector3(.151*cos(a),.151*sin(a),.024)
				q.rod(foot,foot+Vector3(.031,.104,.827+.24*cos(2.*a)),.119,q.FIRE,q.LIGHT,8,.002)
			q.rod(Vector3.ZERO,Vector3(.029,.064,.714),.136,q.CHALK,q.LIGHT,9,.0)
			tool.part(n,q,"Jet"+str(i),v)
	tool.part(n,p,"Kiln")
	if shut:
		var q:=Pieces.new()
		q._wheel(0,0,0,.39,true)
		var wheel=tool.part(n,q,"Grinding",Vector3(0,.539,.147))
		wheel.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops().tween_property(wheel,"rotation:z",TAU,7.84).as_relative()

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==COATS:
		for i in 2:
			var v:Vector3=CLOTH[i]
			var worker=speaker(n,"smith" if i else "mason","Worker"+str(i),Vector3(v.x,.0,.0),0.)
			worker.visible=not bool(data.off&(1<<i))
			_apron(n,tool,i,v).visible=worker.visible
	else:
		_furnace(n,tool,false)
		if stage==FLUES:_sync(n)
		else:speaker(n,"courier","Novice",Vector3(-1.39,0,.489),.531)

func outcome(t,n):
	var tool=t.weigh.scenery
	if not t.choice(40):
		_furnace(n,tool,true)
		return
	wall(n,tool)
	var p:=Pieces.new()
	p.box(0,1.642,.12,2.623,.122,.117,p.BEAM,p.WOOD)
	for i in 2:
		var x:float=CLOTH[i].x
		p.rod(Vector3(x,1.64,.12),Vector3(x,1.65,.487),.04,p.BRASS,p.METAL,9)
		_apron(n,tool,i,Vector3(x,1.211,.345))
	tool.part(n,p,"Closed")

func camera(_t)->Array:return [Vector3(0,1.058,.348),Vector3(0,.235,1.),7.09]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage==DOOR:
		j._lines(h,["«Мою сестру уже два раза тянуло","к горну. Она опять встала на место».","","На засове метки солеварни." if t.marsh32.pond else "Третью ночь не дают отбоя.","На кожаном переднике тлеет шов."],c+Vector2(0,-95),w,21)
		pair(h,c,w,223,["valves","undress"],["Сопла","К рабочим"])
	elif stage==FLUES:
		j._lines(h,["Перекрой оба сопла на выдохе.","Касайся короткой струи.","В ручном режиме меняй такт сам."],c+Vector2(0,-106),w,20)
		for i in 2:
			if data.plug&(1<<i):continue
			var p:=point(t,PORTS[i])
			interact(h,"cap"+str(i),p)
			h.words("Тихо" if quiet(i) else "Тяга",p-Vector2(0,68),21,h.IVORY)
		info(t,h,c,w,69)
		pair(h,c,w,161,["pace","step" if data.slow else "back"],["В ритме" if data.slow else "Без спешки","Такт" if data.slow else "Назад"])
		if data.slow:h.button("mines34_back","Назад",c+Vector2(0,236),w,false,59)
	else:
		j._lines(h,["Сними фартуки по очереди.","Веди от кармана выше плеча.","Теперь их выпустят за ворота."],c+Vector2(0,-94),w,20)
		for i in 2:
			if data.off&(1<<i):continue
			ring(h,point(t,CLOTH[i]+RISE*(drift if picked==i else .0)))
			ring(h,point(t,CLOTH[i]+RISE),19.)
		info(t,h,c,w,96)
		h.button("mines34_back","Назад",c+Vector2(0,222),w,false,60)
