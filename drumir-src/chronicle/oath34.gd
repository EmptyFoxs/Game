extends "res://chronicle/front34.gd"
const OFFER="Вернуть клятве начало"
const INTRO="Прочесть стёртую строку"
enum {TOKEN=1,FIT,FLIP,WORDS,END}
const DEST=Vector3(.719,1.271,.241)
const DONOR=Vector3(-.789,1.271,.241)
const EDGE=Vector3(.867,1.164,.293)
const REVERSE=Vector3(-.835,1.164,.293)
var angle:=0.
var start:=Vector2.ZERO

func reset():
	stage=0
	note=""
	data={"line":0,"reverse":0,"turn":0}
	angle=0.

func marker()->String:return "passage29"
func opening(_t)->int:return TOKEN

func validate(_t):
	data.line=clampi(data.line,0,1)
	data.reverse=clampi(data.reverse,0,1)
	data.turn=posmod(data.turn,4)
	if stage==END:stage=TOKEN
	if stage==WORDS and not data.reverse and data.turn!=1:stage=FIT

func title(t)->String:
	match stage:
		TOKEN:return "Приказ без первой буквы"
		FIT:return "Из старого жетона"
		FLIP:return "С изнанки"
		WORDS:return "Кто должен стоять?"
	return "Вернувшаяся буква" if t.choice(29)==0 else "Клятва на обороте"

func hint()->String:return "К столу мастера. Проверь, что он спилил накануне смены."

func coda(t)->Array:
	return ["Буква из жетона вошла в прорезь." if not t.choice(29) else "Никто не тронул старый жетон.","«Я встану на стену, когда сам","отвечу на зов».","В книге появился второй почерк.","Мастер узнал руку своей дочери."]

func speak(t):
	match stage:
		TOKEN:say(t,data.line)
		FIT:t.name27.say(t,"Ножка буквы смотрит вправо. Поверни её к себе и вставь в прорезь.","Мастер")
		FLIP:t.name27.say(t,"Не отделяй букву. На обороте его рука. Я её помню.","Мастер")
		WORDS:t.name27.say(t,"Я встану на стену, когда сам отвечу на зов. С кем заключён договор?","Смотритель")
		END:t.name27.say(t,"Второй почерк я узнал. Моя девочка соглашалась сама. Она могла передумать.","Мастер")

func press(t,key:String):
	match stage:
		TOKEN:
			if key=="why":
				data.line=1
				say(t,1)
			if key in ["fit","flip"]:
				data.reverse=int(key=="flip")
				t.mines.start(t,FLIP if data.reverse else FIT)
		FIT,FLIP:
			if key=="back":t.mines.start(t,TOKEN)
			elif stage==FIT and key in ["left","right"]:
				data.turn=posmod(data.turn+(1 if key=="left" else -1),4)
				_pose(site(t))
				note=""
		WORDS:
			if key=="army":note="«Я» в единственном числе. Никто не мог ответить за всю смену."
			elif key=="own":decide(t,data.reverse)

func grab(t,p:Vector2)->bool:
	if stage not in [FIT,FLIP]:return false
	if point(t,EDGE if stage==FLIP else DONOR).distance_to(p)>77.:return false
	start=p
	angle=0.
	return true

func drag(t,p:Vector2):
	if stage==FLIP:
		angle=clampf((p.x-start.x)/(point(t,REVERSE).x-point(t,EDGE).x),0.,1.)
		site(t).get_node("Whole").rotation.y=PI*angle
	else:
		var delta:=p-start
		var dest:=point(t,DEST)-point(t,DONOR)
		var scale:=delta.dot(dest)/dest.length_squared()
		angle=scale if absf(dest.normalized().cross(delta))<61. else 0.
		site(t).get_node("Letter").position=DONOR.lerp(DEST,clampf(scale,0.,1.))

func cancel(t):
	angle=0.
	if site(t)==null:return
	if stage==FIT:_pose(site(t))
	elif stage==FLIP:site(t).get_node("Whole").rotation.y=0.

func release(t):
	var fits:bool=stage==FLIP or data.turn==1
	var done:bool=angle>.823 and fits
	cancel(t)
	if done:
		t.g.sound.play("chime")
		t.mines.start(t,WORDS)
	elif not fits:note="Не совпадает. Верхняя петля должна оказаться слева."
	else:note="Проведи до самого края."

func _glyph(p,at:Vector3,tint:Color):
	var strokes:=[[-.212,-.342,.132,.013],[.197,-.342,.197,.342],[.194,.334,-.113,.334],[-.113,.334,-.219,.223],[-.219,.223,-.219,.121],[-.219,.121,-.117,.013],[-.117,.013,.197,.013]]
	for v in strokes:p.rod(at+Vector3(v[0],v[1],0),at+Vector3(v[2],v[3],0),.039,tint,p.METAL,9)

func _pose(n):
	var letter=n.get_node("Letter")
	letter.position=DONOR
	letter.rotation.z=(data.turn-1)*PI*.5

func _pair(n,tool,done:bool):
	var p:=Pieces.new()
	for v in [DONOR,DEST]:
		p.box(v.x,v.y,v.z-.164,1.051,1.249,.126,p.BRONZE,p.METAL)
		p._hoop(v+Vector3(0,.498,-.073),.082,.029,.024,p.BRASS)
		p.rod(v+Vector3(0,.527,-.074),v+Vector3(.07,.914,-.074),.024,p.CHALK,p.CLOTH,7)
	_glyph(p,DEST-Vector3.BACK*.049,p.EBONY)
	tool.part(n,p,"Stamp")
	var q:=Pieces.new()
	_glyph(q,Vector3.ZERO,q.CHALK)
	tool.part(n,q,"Letter")
	if done:n.get_node("Letter").position=DEST
	else:_pose(n)

func _whole(n,tool,back:bool):
	var p:=Pieces.new()
	p.box(.0,.0,0,1.797,1.217,.104,p.COPPER,p.METAL)
	_glyph(p,Vector3(0,.0,.069),p.CHALK)
	for j in 5:p.box(.0,.34-.149*j,-.067,1.262+.137*cos(2.6*j),.033,.022,p.EBONY,p.WOOD)
	p.jewel(-.609,-.392,-.122,.103,p.WINE,p.CLOTH)
	tool.part(n,p,"Whole",Vector3(0,1.164,.264)).rotation.y=PI if back else 0.

func setup(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	if stage==TOKEN:
		speaker(n,"smith","Master",Vector3(-.919,.054,.136),.414)
		speaker(n,"gravekeeper","Custodian",Vector3(.961,.052,-.181),-.399)
	elif stage==FLIP or data.reverse:_whole(n,tool,stage==WORDS)
	else:_pair(n,tool,stage==WORDS)

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	if not t.choice(29):_pair(n,tool,true)
	else:_whole(n,tool,true)

func camera(_t)->Array:return [Vector3(0,1.192,.17),Vector3(0,.139,1.),6.926]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		TOKEN:
			caption(t,h,c,w,data.line)
			j._lines(h,["На старом языке видна буква «Я».","На копии её спилили.","На столе у мастера сохранился","именной жетон добровольца."],c+Vector2(0,4),w,20)
			h.button("mines34_why","Кого удерживала буква?",c+Vector2(0,166),w,false,55)
			pair(h,c,w,239,["fit","flip"],["Вставить букву","Сберечь жетон"])
		FIT:
			j._lines(h,["Поверни букву до совпадения","с выемкой на правой пластине.","Перетащи её к щели."],c+Vector2(0,-85),w,21)
			info(t,h,c,w,67)
			ring(h,point(t,site(t).get_node("Letter").position),56.)
			pair(h,c,w,149,["left","right"],["Влево","Вправо"])
			h.button("mines34_back","Другой способ",c+Vector2(0,224),w,false,62)
		FLIP:
			j._lines(h,["«На обороте его рука. Я её помню».","","Возьми правый край и переверни","пластину справа налево."],c+Vector2(0,-97),w,21)
			ring(h,point(t,EDGE),35.)
			info(t,h,c,w,91)
			h.button("mines34_back","Другой способ",c+Vector2(0,218),w,false,62)
		WORDS:
			j._lines(h,["«Я встану на стену, когда сам","отвечу на зов».","","Смотритель ждёт ответа.","Кто решал, вставать ли на стену?"],c+Vector2(0,-98),w,21)
			info(t,h,c,w,146)
			pair(h,c,w,236,["army","own"],["Вся смена","Каждый сам"])
