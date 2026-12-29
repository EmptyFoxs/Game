extends "res://chronicle/front34.gd"

const OFFER="Заглянуть на стену"
const INTRO="Прикрыть от ветра жаровню или обойти дозор"
enum {HORN=1,SHIELD,GROUND,ANSWER,END}
const BASE=Vector3(0,.591,.742)
const ANCHOR=Vector3(-1.202,.187,-.134)
const PEG=Vector3(.0,.187,.931)
const ENDPEG=Vector3(1.202,.187,-.134)
const WATCH=Vector3(.0,.187,-.128)
var held:=false
var cursor:=Vector3.ZERO
var origin:=Vector2.ZERO
var around:=false
var spotted:=false

func reset():
	stage=0
	note=""
	data={"wind":1,"mode":0,"line":0,"sent":0}
	held=false
	around=false
	spotted=false

func draft(t)->int:
	# With the shift at the post the east gate stands open. A closed
	# wicket draws through the west side. The trace uses the same clue.
	return -1 if t.choice(30)==1 else 1

func opening(t)->int:
	data.wind=draft(t)
	return HORN

func marker()->String:
	if stage==GROUND or (stage==ANSWER and data.mode):return "witness28"
	return "passage31"

func validate(t):
	for k in ["mode","line","sent"]:data[k]=clampi(data[k],0,1)
	data.wind=draft(t)
	if stage in [SHIELD,GROUND]:data.mode=int(stage==GROUND)
	if stage==END or (stage==ANSWER and not data.sent):stage=HORN

func title(t)->String:
	match stage:
		HORN:return "Трубач без лица"
		SHIELD:return "С какой стороны ветер?"
		GROUND:return "Под ногами у дозора"
		ANSWER:return "Два приказа"
	return "Отбой вдоль земли" if t.choice(31) else "Четвёртый огонь"

func hint()->String:
	if marker()=="witness28":return "Спустись к нижней тропе у литейной. Меж двух колышков ходит дозор."
	return "Поднимись к стене Просеки. Факельщик показывает на трубу без трубача."

func coda(t)->Array:
	return ["Меж травинок вспыхивают огни." if t.choice(31) else "Четыре огня горят на стене.","Дочь капитана первой убирает","руку с перевязи. За ней вся смена.","Ива говорит «Впервые слышу, как","ей не отвечают». И первой уходит","с дороги в сторону Дикого леса."]

func speak(t):
	match stage:
		HORN:say(t,data.line)
		SHIELD:t.name27.say(t,"Щит ставь с той стороны, откуда дует. Ветер выдувает угольки.","Факельщик")
		GROUND:t.name27.say(t,"Оплети медным шнуром ближний колышек. За дозорной чертой потеряем всю цепь.","Капитан")
		ANSWER:t.name27.say(t,"В строй! В строй! В строй!","Медная труба")
		END:t.name27.say(t,"Впервые слышу, как ей не отвечают.","Ива")

func press(t,key:String):
	match stage:
		HORN:
			if key=="ask":
				data.line=1
				say(t,1)
			if key in ["high","low"]:
				data.mode=int(key=="low")
				t.mines.start(t,GROUND if data.mode else SHIELD)
		SHIELD,GROUND:
			if key=="back":t.mines.start(t,HORN)
		ANSWER:
			if key=="horn":note="У трубы нет трубача. Если строй не ответит, она повторит всё сначала."
			if key=="wait":decide(t,data.mode)

func socket(side:int)->Vector3:return Vector3(.721*side,1.264,.484)
func source()->Vector3:return ANCHOR if stage==GROUND else BASE

func grab(t,p:Vector2)->bool:
	if stage not in [SHIELD,GROUND] or p.distance_to(point(t,source()))>65.:return false
	origin=p
	held=true
	around=false
	spotted=false
	cursor=source()
	note=""
	return true

func _tie(t):
	var prop=site(t)
	for k in 4:
		var peg=prop.get_node("Mirror"+str(k))
		var part:float=(k+1)*.25
		peg.position=ANCHOR.lerp(cursor,part) if not around else ANCHOR.lerp(PEG,part*2.) if k<2 else PEG.lerp(cursor,(part-.5)*2.)
		var from:Vector3=ANCHOR if k==0 else prop.get_node("Mirror"+str(k-1)).position
		var link=prop.get_node("Line"+str(k))
		var d:Vector3=peg.position-from
		link.position=(from+peg.position)*.5
		link.rotation.y=-atan2(d.z,d.x)
		link.scale.x=maxf(.002,d.length())

func drag(t,p:Vector2):
	var delta:=p-origin
	if stage==SHIELD:
		var a:=point(t,socket(1))-point(t,socket(-1))
		var b:=(point(t,socket(1))+point(t,socket(-1)))*.5-point(t,BASE)
		var height:=clampf(delta.dot(b)/b.length_squared(),0.,1.)
		cursor=BASE.lerp(socket(0),height)+Vector3.RIGHT*clampf(delta.dot(a)/a.length_squared()*1.442,-.801,.801)
		site(t).get_node("Baffle").position=cursor
	else:
		var a:=point(t,ENDPEG)-point(t,ANCHOR)
		var b:=point(t,PEG)-(point(t,ENDPEG)+point(t,ANCHOR))*.5
		cursor=ANCHOR+Vector3.RIGHT*clampf(delta.dot(a)/a.length_squared()*2.404,0.,2.404)+Vector3.BACK*clampf(delta.dot(b)/b.length_squared()*1.065,-.323,1.334)
		if cursor.distance_to(WATCH)<.584:spotted=true
		if cursor.distance_to(PEG)<.287:around=true
		_tie(t)

func cancel(t):
	if not held:return
	held=false
	cursor=source()
	around=false
	if site(t)!=null:
		if stage==SHIELD:site(t).get_node("Baffle").position=BASE
		elif stage==GROUND:_tie(t)

func release(t):
	var ok:=false
	if stage==SHIELD:
		ok=cursor.distance_to(socket(-data.wind))<.294
		if not ok:note="Ветер обходит щит. Выставь его против ленты, у края чаши."
	else:
		ok=around and not spotted and cursor.distance_to(ENDPEG)<.313
		if not ok:note="Шнур попал дозорному под ноги." if spotted else "Обогни ближний колышек и веди шнур к правому краю."
	cancel(t)
	if ok:
		data.sent=1
		t.mines.start(t,ANSWER)

func _horn(n,tool):
	var p:=Pieces.new()
	p.rod(Vector3(1.121,1.639,-.411),Vector3(1.122,1.65,.218),.079,p.BRONZE,p.METAL,18,.143)
	p.rod(Vector3(1.122,1.65,.208),Vector3(1.126,1.604,.419),.141,p.BRASS,p.METAL,18,.296)
	p.rod(Vector3(1.126,1.604,.419),Vector3(1.127,1.604,.432),.26,p.EBONY,p.WOOD,18)
	tool.part(n,p,"Horn")

func _shield(n,tool,done:bool,wind:int):
	var p:=Pieces.new()
	p.band(0,.391,.019,.19,1.016,p.IRON,p.METAL,12)
	p.ring(.0,.391,1.021,.195,1.229,.488,p.BRONZE,p.METAL,18)
	p.band(.0,.391,1.187,.456,.035,p.WINE,p.CLOTH,18)
	for s in [-1,1]:
		p.box(s*.711,1.04,.47,.154,.094,.139,p.BRASS,p.METAL)
		p.rod(Vector3(s*.444,1.183,.45),Vector3(s*.711,1.04,.47),.049,p.IRON,p.METAL)
	for i in 3:
		var x:float=(i-1)*.553
		p.band(x,-.172,1.872,.135,.106,p.BRASS,p.METAL,10)
		_glow(n,tool,Vector3(x,1.98,-.172),"Wall"+str(i))
	tool.part(n,p,"Brazier")
	var q:=Pieces.new()
	for i in 5:q.box(0,.112*(i-2),0,.432-.033*i,.104,.064,q.BLUE,q.METAL)
	for s in [-1,1]:q.box(.124*s,.0,.042,.043,.592,.024,q.BRASS,q.METAL)
	q.jewel(.0,.0,.068,.073,q.PALE,q.GLASS)
	tool.part(n,q,"Baffle",socket(-wind) if done else BASE).rotation.y=.52*wind
	if done:
		_glow(n,tool,Vector3(0,1.217,.391),"Fourth").scale=Vector3(2.,1.,2.)
		return
	var v:=Pieces.new()
	v.band(0,.612,1.589,.02,.393,v.IRON,v.METAL,8)
	tool.part(n,v,"Pole")
	var r:=Pieces.new()
	for j in 6:
		r.box((j+.5)*.129*wind,.033*sin(j),.0,.135,.161-.016*j,.033,r.WINE if j<4 else r.IVORY,r.CLOTH)
	var flag=tool.part(n,r,"Gust",Vector3(0,1.817,.612))
	var tween=flag.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
	tween.tween_property(flag,"rotation:z",.124,.617)
	tween.tween_property(flag,"rotation:z",-.089,.372)

func _ground(n,tool,done:bool):
	var p:=Pieces.new()
	for v in [ANCHOR,PEG,ENDPEG]:
		p.band(v.x,v.z,.0,.053,.274,p.BEAM,p.WOOD,8)
		p.band(v.x,v.z,.227,.077,.062,p.BRASS,p.METAL,9)
	if not done:
		p.band(WATCH.x,WATCH.z,.062,.58,.038,p.WINE,p.CLOTH,24)
		speaker(n,"guard","Watch",WATCH+Vector3.DOWN*.067,.065)
	tool.part(n,p,"Stakes")
	var from:=ANCHOR
	for k in 4:
		var pos:=ANCHOR.lerp(PEG,(k+1)*.5) if k<2 else PEG.lerp(ENDPEG,(k-1)*.5)
		var q:=Pieces.new()
		q.band(.0,.0,-.048,.117,.067,q.BRONZE,q.METAL,11)
		q.band(.0,.0,.019,.102,.028,q.PALE,q.GLASS,11)
		tool.part(n,q,"Mirror"+str(k),pos if done else ANCHOR)
		var s:=Pieces.new()
		s.box(0,0,0,1.,.031,.036,s.COPPER,s.METAL)
		var link=tool.part(n,s,"Line"+str(k),(from+pos)*.5 if done else ANCHOR)
		link.scale.x=from.distance_to(pos) if done else .002
		link.rotation.y=-atan2(pos.z-from.z,pos.x-from.x)
		if done:_glow(n,tool,pos+Vector3.UP*.075,"Signal"+str(k))
		from=pos

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==GROUND:
		_ground(n,tool,false)
		return
	if stage==ANSWER:
		outcome(t,n)
		return
	wall(n,tool)
	_horn(n,tool)
	if stage==SHIELD:_shield(n,tool,false,data.wind)
	else:
		speaker(n,"guard","Captain",Vector3(-.941,.06,.248),.49)
		speaker(n,"courier","Runner",Vector3(.156,.059,.273),-.46)

func outcome(t,n):
	var tool=t.weigh.scenery
	wall(n,tool)
	_horn(n,tool)
	var low:int=data.mode if stage==ANSWER else t.choice(31)
	if low:_ground(n,tool,true)
	else:_shield(n,tool,true,draft(t))

func camera(_t)->Array:
	if stage==GROUND:return [Vector3(0,.237,.04),Vector3(.0,3.29,1.),7.218]
	return [Vector3(0,1.148,.17),Vector3(.0,.284,1.),7.65]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		HORN:
			caption(t,h,c,w,data.line)
			j._lines(h,["За трубой никого. В ней крутится","медный вал с одним приказом.","Три огня велят идти в строй.","Четыре дают право уйти."],c+Vector2(0,6),w,20)
			h.button("mines34_ask","О чём молчит капитан?",c+Vector2(0,166),w,false,56)
			pair(h,c,w,241,["high","low"],["Поставить щит","Обойти дозор"])
		SHIELD,GROUND:
			if stage==SHIELD:
				j._lines(h,["За листом закрылась решётка." if data.wind>0 else "Смена открыла восточный проход.","Лента тянется "+("вправо." if data.wind>0 else "влево."),"Перетащи щит от подножия чаши","в одно из двух гнёзд, навстречу","ветру. Угли ещё живы."],c+Vector2(0,-83),w,20)
				for s in [-1,1]:ring(h,point(t,socket(s)),26.)
			else:
				j._lines(h,["Протяни цепь зеркал слева","направо через ближний колышек.","Обогни красный круг дозорного.","Свет подхватят у стены."],c+Vector2(0,-83),w,20)
				ring(h,point(t,PEG),24.)
				ring(h,point(t,ENDPEG),24.)
			ring(h,point(t,cursor if held else source()),36.)
			info(t,h,c,w,105)
			h.button("mines34_back","Другой способ",c+Vector2(0,224),w,false,61)
		ANSWER:
			j._lines(h,["Труба скрипит.","«В строй! В строй! В строй!»","","Внизу люди медлят. Они видят","четыре огня, но ищут глазами","капитана. Тот смотрит на дочь."],c+Vector2(0,-103),w,21)
			info(t,h,c,w,144)
			pair(h,c,w,237,["horn","wait"],["Встать в строй","Ждать ответа"])
