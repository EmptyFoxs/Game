extends "res://chronicle/forest34.gd"

const OFFER="Проверить водосброс"
const INTRO="Высвободить язык колокола и повернуть затвор"
enum {CLAW=1, PLAN, ASK, CHAINS, CANAL, END}
const AXIS=Vector3(0,1.121,.503)
const BOLT=[Vector3(-1.046,.655,.039),Vector3(.0,.894,.082),Vector3(1.046,.655,.039)]
const POST=[Vector3(-1.089,.928,.017),Vector3(1.089,.928,.017)]
var angle:=-PI*.5

func reset():
	stage=0
	note=""
	data={"chain":0}
	angle=-PI*.5
	drift=0.
	held=false
func marker()->String:return "passage39"
func opening(_t)->int:return CLAW
func title(_t)->String:return ["","Соляной Колокол","Схема шлюзов","Две цепи","Под крышей","Запасной канал","Домой"][stage]
func hint()->String:return "Найди язык колокола на панцире и сверь схему с водой."
func validate(_t):
	data.chain=clampi(data.chain,0,2)
	if stage!=CHAINS:data.chain=0
	if stage==END:stage=CLAW
func coda(t)->Array:
	return ["Цепи лопнули. Причал раскололся." if t.choice(39)==0 else "Канал принял воду. Причал уцелел.",
		"Рынок завтра недополучит товар." if t.choice(39)==0 else "С утра лодочник повезёт припасы.",
		"С крыши соскользнула лодка.","«Садись, звонарь. Это по пути».",
		"Лодочник гребёт мимо своего дома.","За поворотом ждёт мать звонаря."]
func speak(t):
	if stage==CLAW:t.speech.say(t,"Слышишь? Звенит, только когда он пятится.","Смотритель")
	elif stage==ASK:t.speech.say(t,"Обе цепи держат крышу. Сорвёшь их и вода уйдёт вместе с причалом.","Смотритель")
	elif stage==END:t.speech.say(t,"Садись, звонарь. Это по пути.","Лодочник")

func press(t,key:String):
	if stage==CLAW:
		if key=="hit1":t.mines.start(t,PLAN)
		else:note="Клешня отскакивает. Язык застрял выше."
	elif stage==ASK:
		if key=="chains":t.mines.start(t,CHAINS)
		elif key=="canal":t.mines.start(t,CANAL)
	elif stage==CHAINS:
		if key=="back" and not data.chain:t.mines.start(t,ASK)
		elif key in ["chain0","chain1"]:
			var j:=int(key.right(1))
			data.chain|=1<<j
			site(t).get_node("Link"+str(j)).hide()
			if data.chain==3:t.mines.resolve(t,0)
	elif stage==CANAL and key=="back":t.mines.start(t,ASK)

func target(t)->float:return PI*.249 if t.choice(37)==0 else PI*.751
func pivot(a:float)->Vector3:return AXIS+Vector3(cos(a),sin(a),0)*.774
func can_drag()->bool:return stage==PLAN or stage==CANAL
func handle()->Vector3:return pivot(-PI*.5) if stage==PLAN else Vector3(.0,.477,.219)
func goal()->Vector3:return Vector3(.0,1.443,.219)
func grab(t,p:Vector2)->bool:
	if not super.grab(t,p):return false
	angle=-PI*.5
	return true

func drag(t,p:Vector2):
	if stage!=PLAN:
		super.drag(t,p)
		return
	var base:=point(t,AXIS)
	var d:=p-base
	var x:=(point(t,pivot(0.))-base).length()
	var y:=(point(t,pivot(PI*.5))-base).length()
	var norm:=Vector2(d.x/maxf(x,1.),-d.y/maxf(y,1.))
	if norm.length()<.35:return
	var next:=norm.angle()
	var delta:=angle_difference(angle,next)
	if absf(delta)>1.09:return
	angle+=delta
	site(t).get_node("Dial").rotation.z=angle

func cancel(t):
	if stage!=PLAN:
		super.cancel(t)
		return
	if held and site(t)!=null:site(t).get_node("Dial").rotation.z=-PI*.5
	angle=-PI*.5
	held=false

func release(t):
	if stage!=PLAN:
		super.release(t)
		return
	var aligned:=absf(angle_difference(target(t),angle))<.23
	cancel(t)
	if aligned:t.mines.start(t,ASK)
	else:note="Поверни стрелку по кругу до синей метки."
func complete_drag(t):
	if stage==CANAL:t.mines.resolve(t,1)

func crab(n,tool):
	var p:=Pieces.new()
	p.rng.seed=34040
	p.ring(0,0,.244,.347,.468,.703,p.WINE,p.METAL,26)
	p.ring(0,0,.468,.703,.678,.608,p.COPPER,p.METAL,26)
	p.ring(0,0,.678,.608,.822,.314,p.BRONZE,p.METAL,26)
	p.band(0,0,.815,.315,.008,p.WINE,p.METAL,24)
	for s in [-1.,1.]:
		for k in 4:
			var foot:=Vector3(s*(1.205-.027*k),.168,-.821+.313*k)
			var knee:=Vector3(s*(.964-.04*k),.452,-.558+.265*k)
			p.rod(Vector3(.423*s,.398,-.233+.151*k),knee,.103,p.WINE,p.METAL,9,.059)
			p.rod(knee,foot,.072,p.COPPER,p.METAL,8,.016)
		p.rod(Vector3(.435*s,.326,.336),Vector3(.984*s,.494,.559),.131,p.BRONZE,p.METAL,11)
		p.rod(Vector3(.984*s,.494,.559),Vector3(1.116*s,.762,.411),.149,p.WINE,p.METAL,12,.247)
		for v in [-1.,1.]:
			p.rod(Vector3((1.123+.143*v)*s,.768,.427),Vector3((1.119+.065*v)*s,1.028,.294),.114,p.COPPER,p.METAL,9,.012)
		p.rod(Vector3(.236*s,.648,.407),Vector3(.28*s,.777,.621),.061,p.WINE,p.METAL,9)
		p.jewel(.28*s,.784,.621,.063,p.PALE,p.GLASS)
	p.rod(Vector3(-.241,.751,-.325),Vector3(.187,.868,.229),.068,p.BRASS,p.METAL,10)
	p.jewel(.166,.889,.221,.141,p.BRASS)
	tool.part(n,p,"SaltBell")

func chart(t,n,tool):
	var p:=Pieces.new()
	p._hoop(AXIS,.976,.124,.056,p.BRASS,36)
	for i in 24:
		var at:=pivot(TAU*i/24.)
		p.rod(at.lerp(AXIS,.095),at,.014,p.IVORY,p.METAL,7)
	for x in [-1.012,1.012]:
		p.box(x,1.038,-.063,.122,1.793,.263,p.BEAM,p.WOOD)
	for j in 10:p.box((j-4.5)*.213,1.141,.243,.204,2.036,.187,p.vary(p.BEAM),p.WOOD)
	var v:=pivot(target(t))
	p._hoop(v,.147,.052,.033,p.BLUE)
	p.jewel(v.x,v.y,v.z,.055,p.PALE,p.LIGHT)
	tool.part(n,p,"MarshPlan")
	var q:=Pieces.new()
	q.rod(Vector3(.0,.0,.064),Vector3(.786,.0,.064),.075,q.BRASS,q.METAL,9,.026)
	q._hoop(Vector3(.776,.0,.119),.099,.026,.031,q.CHALK,15)
	q.jewel(.0,.0,.103,.118,q.TEAL,q.GLASS)
	tool.part(n,q,"Dial",AXIS).rotation.z=angle

func lock(n,tool,bits:int):
	var p:=Pieces.new()
	for j in 8:p.box((j-3.5)*.222,.775,-.406,.213,1.201,.166,p.vary(p.OAK),p.WOOD)
	for i in 2:
		var x:float=POST[i].x
		p.box(x,1.012,-.255,.224,1.932,.309,p.SLATE,p.STONE)
		p._hoop(Vector3(x,1.752,-.063),.108,.041,.039,p.BRASS)
		p._hoop(Vector3(x,.293,-.063),.108,.041,.039,p.BRASS)
		var q:=Pieces.new()
		q._chain(Vector3(x,.343,.014),Vector3(x,1.697,.016),.037)
		q.box(x,.913,.034,.205,.133,.136,q.COPPER,q.METAL)
		tool.part(n,q,"Link"+str(i)).visible=not bool(bits&(1<<i))
	p.box(.0,1.904,-.235,2.678,.214,.421,p.BEAM,p.WOOD)
	tool.part(n,p,"Spillway")

func setup(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	match stage:
		CLAW:crab(n,tool)
		PLAN:chart(t,n,tool)
		ASK:
			lock(n,tool,0)
			speaker(n,"guard","Keeper",Vector3(-.598,.172,.442),.229)
		CHAINS:lock(n,tool,data.chain)
		CANAL:
			lock(n,tool,0)
			var p:=Pieces.new()
			for j in 6:p.box((j-2.5)*.26,-.253,.0,.251,.766,.107,p.vary(p.TEAL),p.WOOD)
			p.box(0,.0,.04,1.621,.147,.128,p.BRONZE,p.METAL)
			p._hoop(Vector3(.0,.0,.173),.12,.04,.036,p.BRASS)
			tool.part(n,p,"Gift",handle())

func cast_off(t,prior:int,parts:Array):
	# Earlier sites can already be streamed in when the final sluice opens.
	var item=t.g.wild.objs.get("passage"+str(prior))
	if item==null or not item.has("mine_trace34"):return
	var trace=item.mine_trace34
	if not is_instance_valid(trace):return
	for key in parts:
		var old=trace.get_node_or_null(key)
		if old==null:continue
		trace.remove_child(old)
		old.queue_free()

func outcome(t,n):
	cast_off(t,36,["RoofBoat","Boatman"])
	cast_off(t,38,["Ringer"])
	var tool=t.weigh.scenery
	stream(n,tool)
	var cracked:bool=t.choice(39)==0
	var q:=Pieces.new()
	q.rng.seed=39032
	for j in 10:
		var x:float=(j-4.5)*.329
		if cracked and j in [4,5]:continue
		q.box(x,.218,-.837,.317,.124,.657,q.vary(q.OAK),q.WOOD)
	if cracked:
		for s in [-1.,1.]:
			q.rod(Vector3(.557*s,.269,-.73),Vector3(.145*s,.156,-.517),.079,q.OAK,q.WOOD,9,.011)
			q._chain(Vector3(1.226*s,.584,-.943),Vector3(.953*s,.284,-.621),.032)
	else:
		for i in 3:q.barrel(-1.34+.413*i,-.844,.283,.45)
	for s in [-1.,1.]:q.band(1.22*s,-.956,.137,.085,.657,q.BEAM,q.WOOD,11)
	tool.part(n,q,"Gap" if cracked else "Supplies")
	var p:=Pieces.new()
	for j in 9:
		var x:float=(j-4)*.248
		var width:=.937-.507*x*x
		p.box(x,.242,.361,.242,.093,width,p.vary(p.OAK),p.WOOD)
		for s in [-1.,1.]:p.box(x,.349,.361+s*width*.483,.244,.246,.085,p.BEAM,p.WOOD)
	p.rod(Vector3(-.997,.337,.454),Vector3(-1.43,.237,1.061),.029,p.OAK,p.WOOD,10,.062)
	tool.part(n,p,"Homebound")
	speaker(n,"courier","Boatman",Vector3(-.567,.288,.381),.994)
	speaker(n,"priest","Ringer",Vector3(.547,.288,.361),-.953)

func camera(_t)->Array:
	if stage==CLAW:return [Vector3(0,.52,.034),Vector3(0,1.416,1),7.06]
	return [Vector3(0,1.05,.051),Vector3(0,.47,1),7.57]
func controls(t,h,c:Vector2,w:float):
	if stage==CLAW:
		t.journal._lines(h,["Смотритель","«Слышишь? Звенит, только когда","он пятится».","","Коснись панциря там, где","застрял язык колокола."],c+Vector2(0,-118),w,20)
		for i in 3:interact(h,"hit"+str(i),point(t,BOLT[i]),31.)
		info(t,h,c,w,144)
	elif stage==PLAN:
		var side:="справа" if t.choice(37)==0 else "слева"
		t.journal._lines(h,["Язык встал на место стрелки.","Фонтан поднял воду у весов." if t.choice(37)==0 else "Вода всё ещё заперта в гирях.","Смотри, синяя метка "+side+".","","Веди стрелку по окружности.","Отпусти на уровне воды."],c+Vector2(.0,-116),w,20)
		ring(h,point(t,pivot(angle)),36.)
		ring(h,point(t,pivot(target(t))),24.)
		info(t,h,c,w,154)
	elif stage==ASK:
		t.journal._lines(h,["Смотритель","«Обе цепи держат крышу.","Сорвёшь их и вода уйдёт","вместе с причалом».","", "Канал спасёт рынок."],c+Vector2(.0,-118),w,20)
		t.g.wild.atlas._two_lines(h,t.marsh32.testimony(t,t.g.locals.marks),c+Vector2(0,133),w,20,h.GOLD)
		pair(h,c,w,226,["chains","canal"],["Оборвать цепи","Открыть канал"])
	elif stage==CHAINS:
		for i in 2:
			if not (data.chain&(1<<i)):interact(h,"chain"+str(i),point(t,POST[i]))
		t.journal._lines(h,["Осталась одна скоба." if data.chain else "Коснись обеих медных скоб.","Причал треснет."],c+Vector2(0,-71),w,21)
		if not data.chain:h.button("mines34_back","Назад",c+Vector2(0,226),w,false,59)
	else:
		t.journal._lines(h,["Подними за кольцо зелёный затвор.","Обе цепи удержат крышу."],c+Vector2(0,-61),w,21)
		guides(t,h,c,w)
