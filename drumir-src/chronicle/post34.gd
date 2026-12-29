extends "res://chronicle/river34.gd"

const OFFER="У берега речной почты"
const INTRO="Перехватить письмо Ивы"
enum {CURRENT=1,NET,DARK,CHILDREN,LETTER,END}
const UPPER=Vector3(.546,.322,-.866)
const LOWER=Vector3(.546,.322,.866)
const PORT=Vector3(-1.306,.322,-.893)
const STARBOARD=Vector3(-1.306,.322,.893)
const CATCH=Vector3(.546,.322,.0)
const INK=Vector3(-.206,.284,-.531)
const PAPER=Vector3(-.366,.281,.573)
var arm:=-1
var cursor:=Vector2.ZERO

func reset():
	stage=0
	note=""
	arm=-1
	data={"tied":0,"letter":0,"flip":0}

func opening(_t)->int:return CURRENT
func marker()->String:
	if stage==CHILDREN or (stage==LETTER and data.letter==2):return "witness19"
	return "passage18"

func validate(_t):
	data.tied&=3
	data.flip=clampi(data.flip,0,1)
	data.letter=clampi(data.letter,0,2)
	if stage==END:stage=CURRENT
	if stage==DARK:data.letter=1
	if stage==CHILDREN:data.letter=2
	if stage==LETTER and data.letter==0:stage=NET
	if stage>NET and data.tied!=3:stage=NET

func title(t)->String:
	match stage:
		CURRENT:return "На излучине"
		NET:return "Ловушка для поплавка"
		DARK:return "Крупицы угля"
		CHILDREN:return "Кто умеет читать?"
		LETTER:return "Слова Ивы"
	return "На закопчённом стекле" if t.choice(18)==0 else "Урок у воды"

func hint()->String:
	if marker()=="witness19":return "Следуй за светлой бутылкой по берегу. Дети ждут у большого корня."
	return "У излучины поплавок идёт между бутылками. Подойди к лодочнику."

func coda(t)->Array:
	var a:=["Мел провёл пальцем по стеклу.","На ладони остался уголь."] if t.choice(18)==0 else ["Первое слово дети повторили хором.","«Не». У среднего дрогнул голос."]
	return a+["«Не разбивай колокол». Почерк Ивы.","Мел бережно скатывает бумагу.","Письмо на синем шнурке от Миры.","У него другая дорога."]

func speak(t):
	match stage:
		CURRENT:say(t,0)
		NET:t.speech.say(t,"Не хватай за стекло. Зацепи оба прута за среднюю развилку и дай воде сделать своё дело.","Лодочник")
		DARK:t.speech.say(t,"Чернила размыты. Стекло в копоти. Подложи под него светлый лист.","Мел")
		CHILDREN:t.speech.say(t,"Мы умеем читать. Только медленно. Можно с тобой?","Младший")
		LETTER:
			if data.flip:t.speech.say(t,_back(t),"Свидетель" if t.ford.witness==1 else "Перевозчик")
			else:say(t,1)
		END:say(t,2)

func _back(t)->String:
	if t.ford.witness==1:return "Я видел его у реки. Отбой дают белой кромкой. У поддельной на углу узел."
	if data.letter==2:return "Вот, на обороте. Белая кромка к воде. По ней мы выходили из окружения."
	return "Уголь размазался по краю. Но узел различаю. Остерегайся того, кто его завязал."

func _anchor(i:int)->Vector3:return UPPER if i==0 else LOWER
func tip(i:int)->Vector3:
	if data.tied&(1<<i):return CATCH
	return PORT if i==0 else STARBOARD

func grab(t,pos:Vector2)->bool:
	if stage!=NET or data.tied==3:return false
	for i in 2:
		if data.tied&(1<<i):continue
		if point(t,tip(i)).distance_to(pos)<67.:
			arm=i
			cursor=pos
			return true
	return false

func drag(t,pos:Vector2):
	cursor=pos
	var cam:Camera3D=t.g.camera
	var n=site(t)
	var surface:=Plane(Vector3.UP,n.to_global(CATCH).y)
	var hit=surface.intersects_ray(cam.project_ray_origin(pos),cam.project_ray_normal(pos))
	if hit==null:return
	var local:Vector3=n.to_local(hit)
	_bend(n,arm,Vector3(clampf(local.x,-1.369,.584),CATCH.y,clampf(local.z,-.892,.892)))

func cancel(t):
	if arm>=0 and stage==NET and site(t)!=null:_bend(site(t),arm,tip(arm))
	arm=-1

func release(t):
	if arm<0:return
	if cursor.distance_to(point(t,CATCH))<62.:
		data.tied|=1<<arm
		t.g.sound.play("chime")
		note="Ещё один прут. Сквозь щель поплавок ускользнёт."
	else:note="Дотяни прут до развилки в середине потока."
	cancel(t)
	if data.tied==3:
		note="Задержался! Сейчас натянется бечева."
		_drift(site(t),true)

func press(t,key:String):
	match stage:
		CURRENT:
			if key=="net":t.mines.start(t,NET)
		NET:
			if key not in ["ink","follow"] or data.tied!=3:return
			data.letter=2 if key=="follow" else 1
			data.flip=0
			t.mines.start(t,CHILDREN if data.letter==2 else DARK)
		DARK,CHILDREN:
			if key=="read":t.mines.start(t,LETTER)
		LETTER:
			if key=="back":
				data.flip=1-data.flip
				var leaf=site(t).get_node("Letter")
				leaf.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(leaf,"rotation:y",PI*data.flip,.37)
				speak(t)
			elif key=="carry":
				if not data.flip and t.ford.witness!=1:
					note="Свидетеля нет. Проверь оборот вместе с перевозчиком."
					return
				t.ford.letter=data.letter
				t.mines.resolve(t,data.letter-1)

func _bend(n,i:int,to:Vector3):
	var a:=_anchor(i)
	var d:=to-a
	var armature=n.get_node("Switch"+str(i))
	armature.position=a
	armature.scale=Vector3(1.,1.,maxf(.036,d.length()))
	armature.rotation.y=atan2(d.x,d.z)

func _drift(n,move:bool):
	for key in ["Float","Ink","Paper"]:
		var child=n.get_node(key)
		var pos:Vector3=Vector3(-.577,.231,0) if key=="Float" else (INK if key=="Ink" else PAPER)
		if data.tied==3:pos.x+=.824 if key=="Float" else .518
		if move:child.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(child,"position",pos,.86).set_trans(Tween.TRANS_SINE)
		else:child.position=pos

func _bottle(n,tool,dark:bool,at:Vector3):
	var p:=Pieces.new()
	var c:=p.EBONY if dark else p.PALE
	p.band(0,0,-.217,.141,.32,c,p.GLASS,14)
	p.ring(0,0,.103,.141,.194,.063,c,p.GLASS,14)
	p.band(0,0,.194,.063,.099,c,p.GLASS,14)
	p.band(0,0,.293,.056,.063,p.OAK,p.WOOD,11)
	p.band(0,0,.259,.081,.033,p.BRASS,p.METAL,14)
	p.band(0,0,-.161,.147,.152,p.CHALK if dark else p.IVORY,p.CLOTH,14)
	for i in 3:p.rod(Vector3((i-1)*.058,-.14,.148),Vector3((i-1)*.058+.019,-.042,.148),.012,p.EBONY,p.WOOD,6)
	return tool.part(n,p,"Ink" if dark else "Paper",at)

func _net(n,tool):
	var p:=Pieces.new()
	for v in [UPPER,LOWER,CATCH]:
		p.band(v.x,v.z,.043,.063,.403,p.BEAM,p.WOOD,9)
		p.band(v.x,v.z,.412,.077,.05,p.BRASS,p.METAL,10)
		for s in [-1.,1.]:p.rod(v,v+Vector3(.109*s,.151,0),.036,p.OAK,p.WOOD,7,.024)
	tool.part(n,p,"Posts")
	for i in 2:
		var q:=Pieces.new()
		q.rod(Vector3.ZERO,Vector3.BACK,.049,q.OAK,q.WOOD,8,.033)
		for k in 6:
			var f:=.145*k+.114
			q.rod(Vector3.BACK*f,Vector3(.11*cos(3.14159*k),.041,f+.134),.024,q.PINE,q.WOOD,6,.006)
		q.jewel(0,.017,.966,.071,q.FIRE,q.LIGHT)
		tool.part(n,q,"Switch"+str(i))
		_bend(n,i,tip(i))
	var b:=Pieces.new()
	b.band(0,0,-.073,.126,.17,b.IVORY,b.CLOTH,14)
	b.ring(0,0,.097,.126,.36,.038,b.ROSE,b.CLOTH,14)
	b.band(0,0,.16,.111,.048,b.BRASS,b.METAL,12)
	tool.part(n,b,"Float")
	_bottle(n,tool,false,PAPER).rotation.z=-1.132
	_bottle(n,tool,true,INK).rotation.z=-1.24
	_drift(n,false)

func _letter(n,tool,flip:bool):
	var p:=Pieces.new()
	p.box(0,0,0,1.112,.934,.019,p.IVORY,p.CLOTH)
	for i in 4:p.box(-.037,.321-.114*i,.017,.727+.103*cos(i*3.),.025,.019,p.BEAM,p.WOOD)
	for s in [-1.,1.]:p.rod(Vector3(.261,-.364,.02),Vector3(.261+s*.13,-.118,.02),.023,p.EBONY,p.WOOD,6)
	p.box(-.055,.089,-.027,.72,.35,.033,p.TEAL,p.CLOTH)
	p.box(-.055,-.114,-.027,.72,.109,.033,p.SNOW,p.CLOTH)
	p.rod(Vector3(.31,.32,-.046),Vector3(.31,-.348,-.046),.029,p.OAK,p.WOOD,9)
	var leaf=tool.part(n,p,"Letter",Vector3(0,1.317,.642))
	leaf.rotation.y=PI if flip else 0.

func _readers(n):
	for s in [-1.,1.]:
		var body=speaker(n,"citizen" if s>0 else "courier","Child"+str(int(s+1)),Vector3(s*.925,.231,.037),-.886*s)
		body.scale=Vector3.ONE*(.707 if s>0 else .664)

func setup(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	if stage==NET:
		_net(n,tool)
		return
	boards(n,tool)
	match stage:
		CURRENT:
			speaker(n,"mason","Boatman",Vector3(-.811,.229,.03),.65)
			mel(n,Vector3(.819,.228,-.05))
			_bottle(n,tool,false,Vector3(0,.449,.53))
		DARK:
			mel(n,Vector3(-.827,.227,-.149))
			_letter(n,tool,false)
			_bottle(n,tool,true,Vector3(.352,1.264,.852)).scale=Vector3.ONE*1.72
		CHILDREN:
			_readers(n)
			_bottle(n,tool,false,Vector3(0,.453,.477))
		LETTER:
			_letter(n,tool,bool(data.flip))
			speaker(n,"mason","Witness" if t.ford.witness==1 else "Boatman",Vector3(-1.024,.226,.127),.229)
			mel(n,Vector3(1.062,.223,-.117))

func outcome(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	boards(n,tool)
	if t.choice(18)==0:
		_bottle(n,tool,true,Vector3(.091,.473,.311)).scale=Vector3.ONE*1.127
		speaker(n,"mason","Boatman",Vector3(-.839,.225,-.15),.366)
	else:
		_readers(n)
		_letter(n,tool,false)

func camera(_t)->Array:
	if stage==NET:return [Vector3(0,.25,0),Vector3(0,3.64,1.),7.7]
	return [Vector3(0,1.108,0),Vector3(0,.278,1.),7.74]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		CURRENT:
			caption(t,h,c,w,0)
			j._lines(h,["Мел окликает сестру. По воде","расходятся круги. Две бутылки","плывут по обе стороны от поплавка.","Одна почти чёрная от копоти."],c+Vector2(0,17),w,21)
			h.button("mines34_net","Задержать почту",c+Vector2(0,209),w,true,64)
		NET:
			j._lines(h,["Течение несёт почту слева направо.","Протяни оба гибких прута от берега","до развилки в середине потока.","Поплавок упрётся в преграду."],c+Vector2(0,-95),w,21)
			for i in 2:
				if not data.tied&(1<<i):ring(h,point(t,tip(i)),33.)
			if data.tied!=3:ring(h,point(t,CATCH),39.)
			info(t,h,c,w,113)
			if data.tied==3:pair(h,c,w,221,["ink","follow"],["Взять тёмную","За светлой"])
		DARK:
			j._lines(h,["«Чернила размыты. Стекло в копоти.","Подложи под него светлый лист».","","Мел узнаёт руку сестры.","Он предлагает прочесть письмо","по отпечатку угля на стекле."],c+Vector2(0,-98),w,21)
			h.button("mines34_read","Подложить бумагу",c+Vector2(0,228),w,true,62)
		CHILDREN:
			j._lines(h,["«Мы умеем читать. Только медленно.","Можно с тобой?»","","Младший прячет руки за спину.","Потом решается и протягивает","тебе мокрый свёрток."],c+Vector2(0,-98),w,21)
			h.button("mines34_read","Прочесть вместе",c+Vector2(0,228),w,true,62)
		LETTER:
			if data.flip:
				j.fit(h,"Свидетель" if t.ford.witness==1 else "Перевозчик",c+Vector2(0,-118),22,w,h.GOLD,h.BODY)
				t.g.wild.atlas._two_lines(h,_back(t),c+Vector2(0,-64),w,20,h.IVORY)
			else:caption(t,h,c,w,1)
			j._lines(h,["«Караул держит стену». Ива.","У Миры был синий шнурок.","С этим письмом он не связан."],c+Vector2(0,7),w,20)
			info(t,h,c,w,144)
			pair(h,c,w,237,["back","carry"],["Лицевая сторона" if data.flip else "Оборот","К броду"])
