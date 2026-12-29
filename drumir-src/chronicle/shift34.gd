extends "res://chronicle/forest34.gd"

const OFFER="К последнему замку"
const INTRO="Поднять ключ, выбрать замок и повернуть его"
enum {KEYS=1,TURN,LAMPS,END}
const KEY=Vector3(0,1.06,.41)
const START=Vector3(.689,1.06,.41)
const STEPS=[Vector3(.487,1.547,.41),Vector3(0,1.749,.41),Vector3(-.487,1.547,.41),Vector3(-.689,1.06,.41)]
const TORCH=[Vector3(-1.136,1.072,.188),Vector3(0,1.513,.188),Vector3(1.136,1.072,.188)]
var turn:=0
var caught:=false
var slip:=false

func marker()->String:return "passage43"
func opening(_t)->int:return KEYS
func reset():
	data={"lock":-1,"fires":0}
	stage=0
	note=""
	turn=0
	caught=false
	slip=false

func validate(_t):
	if stage==END or data.lock not in [0,1,2]:stage=KEYS
	if stage==LAMPS and data.lock!=2:stage=KEYS
	if stage==KEYS:data.lock=-1
	data.fires=clampi(data.fires,0,6) if stage==LAMPS else 0

func title(t)->String:
	if stage==KEYS:return "Один ключ"
	if stage==LAMPS:return "Смена отвечает"
	if stage==END:return t.forge32.ANSWERS[t.choice(43)][0]
	return ["Сердечник","У ворот","Сигнальный щит"][data.lock]
func hint()->String:return "За створками спорят трое. У кого останется заводной ключ?"
func coda(t)->Array:
	match t.choice(43):
		0:return ["«Вытащи его щипцами».","Сердечник темнеет на камне.","Наутро заготовки не подвезут.","Воротам придётся подождать."]
		1:return ["Ворота открылись до рассвета.","На горне печать смены.","«Если вернёмся, то все.","Даже тот, что ковал нас взамен»."]
	return ["Три огня ответили друг другу.","Рабочие сами заводят часы.","На первой доске заказов","написано «ворота».","Под ним — время отбоя."]

func speak(t):
	if stage==KEYS:t.speech.say(t,"Я ждал приказа об отбое. Уже не помню, чей был голос.","Горновой")
	if stage==END:t.speech.say(t,t.forge32.ANSWERS[t.choice(43)][2],"Горновой")

func press(t,key:String):
	if key=="back":
		data.lock=-1
		data.fires=0
		t.mines.start(t,KEYS)
	elif stage==KEYS and key in ["core","gate","signal"]:
		data.lock=["core","gate","signal"].find(key)
		t.mines.start(t,TURN)
	elif stage==LAMPS and key in ["fire0","fire1","fire2"]:
		var i:=key.right(1).to_int()
		if data.fires&(1<<i):return
		data.fires|=1<<i
		site(t).get_node("Flame"+str(i)).show()
		note=["Подмастерья приняли ключи.","Горновой отдаёт печать.","Ночная смена даёт отбой."][i]
		t.g.sound.play("signal")
		if data.fires==7:t.mines.resolve(t,2)

func grab(t,p:Vector2)->bool:
	if stage!=TURN or p.distance_to(point(t,START))>59.:return false
	caught=true
	slip=false
	turn=0
	note=""
	return true

func drag(t,p:Vector2):
	if not caught or turn>=4:return
	var a:=point(t,START if turn==0 else STEPS[turn-1])
	var b:=point(t,STEPS[turn])
	var loc:=Geometry2D.get_closest_point_to_segment(p,a,b)
	if p.distance_to(loc)>48.:slip=true
	var fraction:=a.distance_to(loc)/maxf(.001,a.distance_to(b))
	site(t).get_node("ClockKey").rotation.z=(turn+fraction)*PI*.25
	# A finger need not hit the centre of each tiny rivet. Even on
	# wide phones the radius stays below half a step.
	if p.distance_to(b)<minf(38.,a.distance_to(b)*.48):turn+=1

func cancel(t):
	if caught and site(t)!=null:site(t).get_node("ClockKey").rotation.z=0.
	caught=false
	slip=false
	turn=0

func release(t):
	var done:=caught and turn==4 and not slip
	cancel(t)
	if not done:
		note="Проведи кольцо по верхней дуге."
		return
	if data.lock==2:t.mines.start(t,LAMPS)
	else:t.mines.resolve(t,data.lock)

func _key(n,tool,at:Vector3,tag:String):
	var p:=Pieces.new()
	p._hoop(Vector3(.689,.0,.0),.151,.048,.044,p.BRASS,19)
	p.rod(Vector3.ZERO,Vector3.RIGHT*.561,.046,p.COPPER,p.METAL,12)
	p.rod(Vector3.ZERO,Vector3.FORWARD*.117,.096,p.IRON,p.METAL,11)
	for x in [.144,.278]:p.box(x,-.083,0,.062,.169,.084,p.BRASS,p.METAL)
	p.jewel(.0,.0,.043,.081,p.PALE,p.GLASS)
	return tool.part(n,p,tag,at)

func _sign(n,tool,bits:int):
	var p:=Pieces.new()
	for i in 3:
		var v:Vector3=TORCH[i]
		p.band(v.x,v.z,.023,.111,v.y-.11,p.IRON,p.METAL,10)
		p.ring(v.x,v.z,v.y-.118,.101,v.y,.249,p.BRONZE,p.METAL,12)
		p.band(v.x,v.z,v.y-.02,.253,.055,p.BRASS,p.METAL,12)
		var q:=Pieces.new()
		for j in 5:
			var a:=j*TAU/5.
			var root:=Vector3(.089*sin(a),.048,.086*cos(a))
			q.rod(root,root+Vector3(.08*sin(a),.463+.052*cos(a),.04),.114,q.FIRE,q.LIGHT,8,.002)
		q.rod(Vector3.ZERO,Vector3(.04,.496,.073),.117,q.CHALK,q.LIGHT,9,.0)
		var flame=tool.part(n,q,"Flame"+str(i),v)
		flame.visible=bool(bits&(1<<i))
		var tween=flame.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
		tween.tween_property(flame,"scale:y",.638,.221+.026*i)
		tween.tween_property(flame,"scale:y",1.,.309)
	p.box(0,.43,.127,2.652,.164,.179,p.OAK,p.WOOD)
	tool.part(n,p,"Signal")

func _door(n,tool,lock_id:int):
	var p:=Pieces.new()
	for j in 9:
		var x:float=(j-4)*.302
		p.box(x,1.077,-.064,.294,2.155,.179,p.vary(p.BEAM),p.WOOD)
		for y in [.204,1.944]:p.jewel(x,y,.049,.036,p.COPPER)
	p._hoop(Vector3(.0,1.06,.119),.897,.131,.051,p.BRONZE,36)
	p._hoop(Vector3(.0,1.06,.125),.776,.051,.071,p.BRASS,36)
	p.rod(Vector3(.0,1.06,.032),Vector3(.0,1.06,.159),.729,p.EBONY,p.METAL,26,.0)
	for i in 5:
		var a:=i*PI*.25
		var v:=Vector3(.689*cos(a),.689*sin(a),0)
		p.jewel(v.x,1.06+v.y,.167,.054,p.CHALK,p.GLASS)
	var tint:Color=[p.ROSE,p.PALE,p.FIRE][lock_id]
	for i in lock_id+1:p._hoop(Vector3((i-lock_id*.5)*.215,.692,.207),.084,.033,.021,tint,15)
	tool.part(n,p,"Lock")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==LAMPS:
		_sign(n,tool,data.fires)
		return
	_door(n,tool,maxi(data.lock,0))
	_key(n,tool,KEY,"ClockKey")
	if stage==KEYS:speaker(n,"smith","Keeper",Vector3(-1.172,0,.463),.53)

func outcome(t,n):
	var tool=t.weigh.scenery
	match t.choice(43):
		0:
			press_plate(n,tool)
			var p:=Pieces.new()
			p.rod(Vector3(-.57,.991,0),Vector3(.57,.991,0),.157,p.IRON,p.METAL,14)
			for i in 7:
				var x:=(i-3)*.131
				p.rod(Vector3(x,.991,0),Vector3(x+.051,.991,0),.189,p.COPPER,p.METAL,14)
			p.box(.0,.893,.531,1.53,.052,.059,p.IRON,p.METAL)
			tool.part(n,p,"ColdCore")
		1:
			wall(n,tool)
			var p:=Pieces.new()
			p.rod(Vector3(-.531,1.5,.139),Vector3(.525,.567,.139),.044,p.CHALK,p.CLOTH)
			p.rod(Vector3(.531,1.5,.139),Vector3(-.525,.567,.139),.044,p.CHALK,p.CLOTH)
			p.jewel(0,1.036,.174,.192,p.WINE,p.CLOTH)
			p._hoop(Vector3(0,1.036,.329),.083,.026,.023,p.BRASS,12)
			tool.part(n,p,"Seal")
		2:
			_sign(n,tool,7)
			speaker(n,"mason","Owner",Vector3(-.548,.0,.037),.317)
			speaker(n,"merchant","Keeper",Vector3(.555,.0,.034),-.31)
			_key(n,tool,Vector3(-.29,.955,.436),"Keys")

func camera(_t)->Array:return [Vector3(.0,1.111,.178),Vector3(.0,.188,1.),7.182]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage==KEYS:
		j._lines(h,["«Я ждал приказа об отбое.","Уже не помню, чей был голос».","Ключ подошёл ко всем замкам.","Кому достанется следующая смена?"],c+Vector2(0,-109),w,21)
		for i in 3:h.button("mines34_"+["core","gate","signal"][i],["Погасить горн","Вывести смену","Отдать цех рабочим"][i],c+Vector2(0,78+77*i),w,false,61)
	elif stage==TURN:
		j._lines(h,[["Остывший сердечник снимут.","Ворота останутся без ремонта."],["Рабочие выйдут. Горн опечатают.","Решение будет за ними."],["Открой сигнальный щит.","Дай рабочим зажечь три огня."]][data.lock]+["","Поверни ключ верхней дугой","справа налево до упора."],c+Vector2(0,-114),w,20)
		ring(h,point(t,START),32.)
		for v in STEPS:ring(h,point(t,v),13.)
		info(t,h,c,w,102)
		h.button("mines34_back","К замкам",c+Vector2(0,230),w,false,59)
	else:
		j._lines(h,["Подмастерья, горновой и смена.","Коснись каждой чаши.","Когда загорится последняя,","ключи останутся у рабочих."],c+Vector2(0,-103),w,21)
		for i in 3:
			if not data.fires&(1<<i):interact(h,"fire"+str(i),point(t,TORCH[i]))
		info(t,h,c,w,109)
		h.button("mines34_back","К замкам",c+Vector2(0,230),w,false,59)
