extends "res://chronicle/minepiece34.gd"

const OFFER="Поднять знамя"
const INTRO="Во дворе сотника или через старый проход"
const LINE=preload("res://voices23/testimony.gd").SCENES[11]
const FILM=preload("res://dub23/lines.gd")
const FIELD=[Vector3(.0,.391,.93),Vector3(1.27,.391,.06),Vector3(.0,.391,-.944),Vector3(-1.271,.391,.06)]
const SIGN=Vector3(.0,1.342,.233)
const HAND=Vector3(-1.12,1.102,.546)
const LEFT=Vector3(-1.03,.613,.012)
const RIGHT=Vector3(1.03,.613,.012)
const TAKES=["Helmet","Stretcher","Lights"]
enum {MARK=1,CHOOSE,BANNER,RELEASE,WOUNDED,FILM_END,END}
var finger:=-1
var travel:=0.
var start_at:=Vector2.ZERO

func reset():
	stage=0
	note=""
	data={"garrison":0,"post":0,"steps":0,"left":0,"right":0,"aim":0,"verdict":-1,"cue":0}
	finger=-1
	travel=0.

func opening(t)->int:
	# A held defence replenishes the local garrison. A breach leaves a
	# broken shaft under the stretcher and no one at the first shield.
	var town=t.g.politics
	if town.guard.size()>2:
		data.garrison=2 if town.guard[2]>=3 else (0 if town.danger[2]>0 or town.damage[2]>=40 else 1)
	return MARK

func marker()->String:return "passage11"
func can_signal(t)->bool:return t.living.oath==1 and t.choice(10)==1

func validate(t):
	data.garrison=clampi(data.garrison,0,2)
	data.steps=clampi(data.steps,0,2)
	data.post=data.steps
	data.left=clampi(data.left,0,2)
	data.right=clampi(data.right,0,2)
	data.cue=clampi(data.cue,0,2)
	data.aim=clampi(data.aim,0,2)
	if stage==END or (stage>MARK and not t.evidence(11)):stage=MARK
	if stage==RELEASE and not can_signal(t):stage=CHOOSE
	if stage==WOUNDED and can_signal(t):stage=CHOOSE
	if stage==FILM_END and data.verdict not in [0,2 if can_signal(t) else 1]:stage=CHOOSE

func title(t)->String:
	match stage:
		MARK:return "Кому салютует полк?"
		CHOOSE:return "Тысяча шагов"
		BANNER:return "Колонна у рва"
		RELEASE:return "Право на отбой"
		WOUNDED:return "Вынести раненых"
		FILM_END:return t.living.RESULTS[data.verdict]
	return t.living.RESULTS[t.living.ending(t)]

func hint()->String:return "Знамя у западного рва. Вернись к полку, пока латы не прошли лазарет."

func coda(t)->Array:
	match t.living.ending(t):
		0:return ["Тысяча шагов стихла. Шлем на дне","повёрнут к дворцу, будто ждёт смены.","У ворот не осталось ни души.","Кто теперь подставит щит под луч?"]
		1:return ["Выносят сотника, за ним остальных.","«Вторую створку! Нам не пройти».","За воротами ждёт служитель.","Он знает, как подхватить носилки."]
	return ["До ворот горят сотни огоньков.","Часовой отдаёт ключ и уходит домой.","От стены ему отвечают два коротких","удара, затем один долгий. Запомни их."]

func _take()->int:return 12+data.verdict if stage==FILM_END else 11
func _cue()->int:
	if stage==FILM_END:return data.cue
	if stage==MARK:return 0
	if stage==CHOOSE:return 1
	return 2

func speak(t):
	if stage==END:return
	var row:Array=FILM.ACTS[_take()][_cue()]
	t.speech.play(t,"v%02d_%d"%[_take(),_cue()],row[1],FILM.CAST[row[0]])

func _end(t,result:int):
	data.verdict=result
	data.cue=0
	t.mines.start(t,FILM_END)

func press(t,key:String):
	match stage:
		MARK:
			if key=="hand":
				note=LINE.no
				t.speech.say(t,note,LINE.speaker)
			elif key in ["cord","trick"]:
				t.living.clues[11]=1 if key=="cord" else 2
				t.mines.start(t,CHOOSE)
		CHOOSE:
			if key=="ditch":
				data.steps=0
				data.post=0
				t.mines.start(t,BANNER)
			elif key=="call":
				if can_signal(t):t.mines.start(t,RELEASE)
				else:
					data.left=1 if data.garrison==2 else 0
					data.right=0
					t.mines.start(t,WOUNDED)
		BANNER,RELEASE,WOUNDED:
			if key=="back":t.mines.start(t,CHOOSE)
			elif stage==WOUNDED and key=="lift" and data.left==2 and data.right==2:_end(t,1)
			elif stage==RELEASE and key=="out" and data.aim==2:_end(t,2)
		FILM_END:
			if key!="next":return
			if data.cue==2:
				t.mines.resolve(t,0 if data.verdict==0 else 1)
				return
			data.cue+=1
			speak(t)
			_after(site(t))

func _end_at()->Vector3:
	if stage==RELEASE:return HAND
	return LEFT if finger==0 else RIGHT

func handle(side:int)->Vector3:
	if stage==BANNER:return FIELD[data.post]
	if stage==RELEASE:return SIGN if data.aim==0 else HAND
	return (LEFT if side==0 else RIGHT)+Vector3.UP*.216*(data.left if side==0 else data.right)

func grab(t,p:Vector2)->bool:
	if stage not in [BANNER,RELEASE,WOUNDED] or (stage==RELEASE and data.aim==2):return false
	finger=-1
	for i in (2 if stage==WOUNDED else 1):
		if p.distance_to(point(t,handle(i)))<67.:finger=i
	if finger<0:return false
	note=""
	travel=0.
	start_at=p
	return true

func _goal()->Vector3:
	if stage==RELEASE:return HAND if data.aim==0 else HAND+Vector3.UP*.687
	return _end_at()+Vector3.UP*.432

func drag(t,p:Vector2):
	var n=site(t)
	if stage==BANNER:
		var at:=p-start_at+point(t,handle(0))
		travel=-1.
		for i in 4:
			if at.distance_to(point(t,FIELD[i]))<64.:
				travel=float(i)
				n.get_node("Pennant").position=FIELD[i]
				break
		return
	var start:=handle(finger)
	var axis:=point(t,_goal())-point(t,start)
	travel=clampf((p-start_at).dot(axis)/maxf(1.,axis.length_squared()),0.,1.)
	if stage==RELEASE:n.get_node("Cord").position=start.lerp(_goal(),travel)
	else:_carry(n)

func cancel(t):
	finger=-1
	if site(t)==null:return
	match stage:
		BANNER:_orient(site(t))
		RELEASE:site(t).get_node("Cord").position=handle(0)
		WOUNDED:_carry(site(t))

func release(t):
	if stage==BANNER:
		var next:=int(travel)
		if next!=data.steps+1:
			note="Прикрой тыл. Иди по медной дуге."
		elif next==3:
			finger=-1
			_end(t,0)
			return
		else:
			data.steps+=1
			data.post=next
			note="Поворот принят. Смотри на щиты."
			t.g.sound.play("heavy")
	elif stage==RELEASE and travel>.8:
		data.aim+=1
		if data.aim==2:
			finger=-1
			site(t).get_node("Cord").position=HAND+Vector3.UP*.687
			note="Узнал дробь. Подай отбой."
			return
		note="Он принял жетон. Подними его руку."
	elif stage==WOUNDED and travel>.38:
		var key:="left" if finger==0 else "right"
		var other:="right" if finger==0 else "left"
		if data[key]>data[other]:note="Сотник соскользнёт. Подними другой край."
		elif data[key]<2:
			data[key]+=1
			t.g.sound.play("reply")
	cancel(t)

func _orient(n):
	var at:Vector3=FIELD[data.post]
	n.get_node("Pennant").position=at
	for i in 3:
		var shield=n.get_node("Shield"+str(i))
		shield.rotation.y=atan2(at.x-shield.position.x,at.z-shield.position.z)
		shield.position.z=.11 if i%2 else -.086

func _board(n,tool):
	var table:=Pieces.new()
	table.box(0,.15,.0,3.34,.281,2.61,table.SLATE)
	table.box(-1.412,.298,.0,.481,.024,2.389,table.EBONY)
	for i in 4:
		var p:Vector3=FIELD[i]
		table.band(p.x,p.z,.292,.165,.075,table.BRASS,table.METAL,16)
		if i>0:table.rod(FIELD[i-1],p,.024,table.COPPER,table.METAL,8)
	tool.part(n,table,"Ditch")
	var flag:=Pieces.new()
	flag.rod(Vector3.ZERO,Vector3(0,.819,0),.042,flag.OAK,flag.WOOD,8)
	flag.flag(.14,.782,.024,.445,.496,flag.WINE)
	tool.part(n,flag,"Pennant")
	for i in 3:
		var p:=Pieces.new()
		p._shield(0,.446,.0)
		var shield=tool.part(n,p,"Shield"+str(i),Vector3((i-1)*.48,.336,.0))
		shield.scale=Vector3.ONE*.513
	_orient(n)

func _carry(n):
	var left:float=data.left
	var right:float=data.right
	if finger==0:left=lerpf(left,left+1.,travel)
	elif finger==1:right=lerpf(right,right+1.,travel)
	var frame=n.get_node("Frame")
	frame.position.y=LEFT.y+.108*(left+right)
	frame.rotation.z=atan2(.216*(right-left),2.06)

func _litter(n,tool,key:String):
	var p:=Pieces.new()
	for side in [-1.,1.]:
		p.rod(Vector3(-1.23,0,.194*side),Vector3(1.23,0,.194*side),.055,p.BEAM,p.WOOD,11)
		for s in [-1.,1.]:p.rod(Vector3(1.163*s,0,.194*side),Vector3(.87*s,0,.194*side),.059,p.BRASS,p.METAL,11)
	p.box(0,-.031,.0,1.514,.058,.495,p.IVORY,p.CLOTH)
	p._helmet(-.541,.0,.0)
	p.rod(Vector3(-.297,.135,0),Vector3(.613,.124,0),.197,p.WINE,p.CLOTH,12,.133)
	for x in [-.196,.35]:p.rod(Vector3(x,.008,-.18),Vector3(x,.016,.18),.068,p.BRONZE,p.METAL,9)
	tool.part(n,p,key)

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==FILM_END:
		_final(n,tool,data.verdict)
		_after(n)
		return
	if stage==BANNER:
		_board(n,tool)
		return
	if stage==WOUNDED:
		_litter(n,tool,"Frame")
		_carry(n)
		tool.actor(n,"smith","Smith",.0,-.663)
		if data.garrison==2:tool.actor(n,"guard","Reserve",-1.321,-.604)
		return
	var p:=Pieces.new()
	p.build("set11")
	tool.part(n,p,"Squad",Vector3(.15,.0,-.591))
	var cord:=Pieces.new()
	cord.make("thread")
	tool.part(n,cord,"Cord",SIGN if stage!=RELEASE else (HAND+Vector3.UP*.687 if data.aim==2 else handle(0)))
	if stage==RELEASE:tool.actor(n,"herald","Free",-1.22,.15)
	else:tool.actor(n,"guard","Bearer",-1.084,.162)

func _final(n,tool,result:int):
	if result==1:
		_litter(n,tool,"Stretcher")
		n.get_node("Stretcher").position.y=.72
		tool.actor(n,"smith","Smith",.11,-.614)
		return
	var p:=Pieces.new()
	if result==0:
		for side in [-1.,1.]:
			for k in 7:p.box((k-3)*.465,.295,side*.565,.461,.561,.451,p.vary(p.SLATE))
		p.box(0,.045,.0,3.342,.041,.711,p.EBONY)
		p._helmet(.0,.102,.0)
	else:
		for i in 2:
			for k in 6:p._light((i*2-1)*.88,.0,(k-2.5)*.427)
		tool.actor(n,"herald","Watcher",0,-.257)
	tool.part(n,p,TAKES[result])

func _after(n):
	var sign=n.get_node(TAKES[data.verdict])
	sign.rotation.y=[-.131,.137,.0][data.cue]
	if data.verdict==1:sign.position.z=.041+data.cue*.329
	if data.verdict==2:n.get_node("Watcher").position.z=.571*data.cue-.571

func outcome(t,n):
	_final(n,t.weigh.scenery,t.living.ending(t))

func camera(_t)->Array:
	if stage==BANNER:return [Vector3(0,.443,.0),Vector3(0,3.1,1.),7.431]
	if stage==FILM_END and data.verdict==0:return [Vector3(.0,.274,.0),Vector3(.0,2.,1.),6.14]
	return [Vector3(.0,1.062,.0),Vector3(.0,.473,1.),7.827]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	var cue:Array=FILM.ACTS[_take()][_cue()]
	t.g.wild.atlas._two_lines(h,FILM.CAST[cue[0]]+"   ·   "+cue[1],c+Vector2(0,-106),w,21,h.GOLD)
	match stage:
		MARK:
			t.g.wild.atlas._two_lines(h,LINE.tell if note=="" else note,c+Vector2(0,-19),w,21,h.IVORY)
			for i in 3:h.button("mines34_"+["hand","cord","trick"][i],[LINE.guess[0],LINE.guess[1],LINE.tricks[t.g.build.job]][i],c+Vector2(0,84+73*i),w,false,62)
		CHOOSE:
			t.g.wild.atlas._two_lines(h,LINE.trick if t.evidence(11)==2 else LINE.yes,c+Vector2(0,-26),w,21,h.IVORY)
			j._lines(h,["Знамя уведёт полк в ров. Погибнут все.","Часовой свободен, барабанщик на месте." if can_signal(t) else "Отбой не услышат. Защити лазарет.","Передай жетон часовому." if can_signal(t) else "Сотника придётся вынести."],c+Vector2(0,46),w,21)
			pair(h,c,w,237,["ditch","call"],["Ко рву","Передать отбой" if can_signal(t) else "Спасти раненых"])
		BANNER:
			var a:=point(t,FIELD[data.post])
			var b:=point(t,FIELD[data.post+1])
			ring(h,a,37.)
			ring(h,b,28.)
			j._lines(h,["Двигай знамя от кольца к кольцу.","Разворачивай строй вдоль медной дуги.","На западном краю знамя уйдёт в ров."],c+Vector2(0,-34),w,21)
		RELEASE:
			ring(h,point(t,handle(0) if data.aim<2 else HAND+Vector3.UP*.687))
			if data.aim<2:ring(h,point(t,_goal()),25.)
			j._lines(h,["Передай синий шнурок часовому.","Подними руку с жетоном.","Два коротких удара и один долгий."],c+Vector2(0,-33),w,21)
			if data.aim==2:h.button("mines34_out","Дать отбой",c+Vector2(0,170),w,true,60)
		WOUNDED:
			for i in 2:
				if data["right" if i else "left"]<2:ring(h,point(t,handle(i)),36.)
			j._lines(h,[["После прорыва некому держать носилки.","Сотник сжимает меч. Кузнец рядом.","Гарнизон держит левую ручку."][data.garrison],"Поднимай ручки носилок по очереди.","Держи обе стороны на одном уровне."],c+Vector2(0,-34),w,21)
			if data.left==2 and data.right==2:h.button("mines34_lift","Нести к воротам",c+Vector2(0,170),w,true,60)
		FILM_END:
			j._lines(h,t.living.ENDINGS[data.verdict],c+Vector2(0,-5),w,20)
			h.button("mines34_next","Продолжить" if data.cue<2 else "Вернуться к воротам",c+Vector2(0,189),w,true,63)
			return
	if stage in [BANNER,RELEASE,WOUNDED]:j.fit(h,note,c+Vector2(0,94),20,w,h.GOLD,h.BODY)
	if stage in [BANNER,RELEASE,WOUNDED]:h.button("mines34_back","Пересмотреть приказ",c+Vector2(0,248),w,false,59)
