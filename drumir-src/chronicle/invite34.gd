extends "res://chronicle/front34.gd"

const OFFER="Подойти к капитану"
const INTRO="Защитить список и вызвать доступных свидетелей"
enum {CAPTAIN=1,LEAF,PATROL,CALL,END}
const PASS=Vector3(-.941,1.214,.473)
const SLOT=Vector3(.823,1.214,.473)
var origin:=Vector2.ZERO
var held:=false
var progress:=0.
var allowed:=false

# The leaf can be passed while a runner holds the wicket clear. Grabbing
# the sheet pauses the movement until release, also on a slow phone.
class Hinge extends Node3D:
	var time:=0.
	var paused:=false
	var lock:=false
	var phase:=0.
	func _ready():process_mode=Node.PROCESS_MODE_ALWAYS
	func pose():
		position.y=1.214+.776*phase
	func _process(dt:float):
		if paused or lock or not is_visible_in_tree():return
		time+=dt
		phase=smoothstep(-.43,.48,-cos(time*2.027))
		pose()

func reset():
	stage=0
	note=""
	data={"mode":0,"manual":0,"open":0,"voice":0,"index":0,"escorted":0}
	held=false
	allowed=false
	progress=0.

func marker()->String:
	if stage==PATROL or (stage==CALL and data.mode==1):return "witness31"
	return "passage30"

func opening(_t)->int:return CAPTAIN

func validate(_t):
	for k in ["mode","manual","open","voice","escorted"]:data[k]=clampi(data[k],0,1)
	data.index=clampi(data.index,0,6)
	if stage in [LEAF,PATROL]:data.mode=int(stage==PATROL)
	if stage==CALL and not data.escorted:stage=CAPTAIN
	if stage==END:stage=CAPTAIN

func title(t)->String:
	match stage:
		CAPTAIN:return "Дочь в первой строке"
		LEAF:return "Пока идёт смена"
		PATROL:return "С кем пойдёт капитан?"
		CALL:return "Позвать живых"
	return "За створкой" if t.choice(30)==0 else "Смена у стены"

func hint()->String:
	if marker()=="witness31":return "Проводи смену до поста у восточной стены. За воротами ждут посыльные."
	return "Иди к капитану на Просеке. Предложи смене выбрать, как сохранить список."

func coda(t)->Array:
	var joined:int=t.name27.called_count(t)
	return ["Список спрятан за стеной." if t.choice(30)==0 else "Смена добралась до поста пешком.","Посыльные вышли к свидетелям." if joined else "Ни одного вызова. Места останутся","Приглашений отправлено   ·   "+str(joined) if joined else "пустыми. Ива сможет говорить сама.","Явку проверят на самом совете.","Глашатай видит у стены три огня.","Вместо четвёртого выросла труба."]

func speak(t):
	match stage:
		CAPTAIN:say(t,data.voice)
		LEAF:t.name27.say(t,"Створка ходит вверх и вниз. Когда пойдёт смена, протолкни лист под ней.","Посыльный")
		PATROL:t.name27.say(t,"Капитан, вас вписали первым. Но если вы стережёте список, кто выведет нас?","Дочь капитана")
		CALL:say(t,1)
		END:t.name27.say(t,"С этого дня я спрашиваю каждого, даже собственную дочь.","Капитан")

func door(t):return site(t).get_node("LeafDoor")
func permitted(t,i:int)->bool:return bool(t.name27.available(t)&(1<<i))
func invited(t,i:int)->bool:return bool(t.name27.called&(1<<i)) and permitted(t,i)

func _calls(t):
	data.escorted=1
	t.mines.start(t,CALL)

func press(t,key:String):
	match stage:
		CAPTAIN:
			if key=="why":
				data.voice=1
				say(t,1)
			if key in ["post","paper"]:
				data.mode=int(key=="post")
				t.mines.start(t,PATROL if data.mode else LEAF)
		LEAF:
			if key=="pause":
				var gate=door(t)
				data.manual=1-data.manual
				data.open=0
				gate.paused=bool(data.manual)
				gate.phase=0.
				gate.time=0.
				gate.pose()
			if key=="lift" and data.manual:
				data.open=1-data.open
				door(t).phase=float(data.open)
				door(t).pose()
			if key=="back":t.mines.start(t,CAPTAIN)
		PATROL:
			if key=="lead":note="Так дочь снова пойдёт по приказу. Спроси, чего хочет она."
			elif key=="ask":_calls(t)
		CALL:
			var k:int=data.index
			if key in ["next","prev"]:
				data.index=posmod(k+(1 if key=="next" else -1),7)
				note=""
			elif key=="send":
				if not permitted(t,k):
					note="Нельзя вызвать. На совете для этого человека оставят пустое место."
					return
				t.name27.called|=1<<k
				note=t.name27.testimony(t,k)
				t.name27.say(t,note,t.name27.PEOPLE[k])
				site(t).get_node("Seal"+str(k)).show()
			elif key=="finishcalls":decide(t,data.mode)

func grab(t,p:Vector2)->bool:
	if stage!=LEAF or p.distance_to(point(t,PASS))>65.:return false
	origin=p
	progress=0.
	held=true
	var gate=door(t)
	gate.lock=true
	allowed=gate.phase>.72
	return true

func drag(t,p:Vector2):
	var d:=point(t,SLOT)-point(t,PASS)
	progress=clampf((p-origin).dot(d)/d.length_squared(),0.,1.)
	site(t).get_node("Sheet").position=PASS.lerp(SLOT,progress if allowed else minf(.476,progress))

func cancel(t):
	if held and site(t)!=null and stage==LEAF:
		door(t).lock=false
		site(t).get_node("Sheet").position=PASS
	held=false
	progress=0.

func release(t):
	var success:=allowed and progress>.822
	cancel(t)
	if success:_calls(t)
	else:note="Рано. Дождись, когда поднимется решётка." if not allowed else "До правого края, под самую створку."

func _paper(n,tool,done:bool):
	var p:=Pieces.new()
	p.box(0,0,0,.537,.477,.033,p.CHALK,p.CLOTH)
	for i in 5:p.box(-.021,.173-.066*i,.026,.357+.058*cos(i*2.13),.018,.013,p.BEAM,p.WOOD)
	p.jewel(.145,-.138,.037,.057,p.WINE,p.CLOTH)
	tool.part(n,p,"Sheet",SLOT if done else PASS)
	var frame:=Pieces.new()
	for x in [.289,1.276]:
		frame.box(x,1.218,.576,.094,1.844,.114,frame.BEAM,frame.WOOD)
		for y in [1.596,.806]:frame.box(x,y,.597,.113,.078,.133,frame.BRONZE,frame.METAL)
	tool.part(n,frame,"Guides")
	var gate:=Hinge.new()
	gate.name="LeafDoor"
	n.add_child(gate)
	var q:=Pieces.new()
	for i in 5:q.box(.405+i*.182,0,.593,.054,.596,.061,q.IRON,q.METAL)
	for y in [-.264,.264]:q.box(.788,y,.593,.916,.057,.084,q.BRASS,q.METAL)
	tool.part(gate,q,"Grille")
	gate.paused=done or bool(data.manual)
	gate.phase=0. if done else float(data.open)
	gate.pose()

func _seats(t,n,tool):
	var p:=Pieces.new()
	for k in 7:
		var x:float=(k-3)*.359
		var v:=Vector3(x,.971,.541)
		p.box(x,.731,.493,.322,.082,.622,p.OAK,p.WOOD)
		p.band(x,.27,.0,.04,.737,p.BEAM,p.WOOD,8)
		p.box(x,.903,.472,.277,.271,.054,p.IVORY if permitted(t,k) else p.SLATE,p.CLOTH)
		var q:=Pieces.new()
		q.jewel(x,.88,.547,.079,q.WINE,q.CLOTH)
		q.rod(v,v+Vector3.UP*.256,.021,q.BRASS,q.METAL,6)
		tool.part(n,q,"Seal"+str(k)).visible=invited(t,k)
	tool.part(n,p,"Roster")

func setup(t,n):
	var tool=t.weigh.scenery
	wall(n,tool)
	if stage==LEAF:_paper(n,tool,false)
	elif stage==CALL:_seats(t,n,tool)
	else:
		speaker(n,"guard","Captain",Vector3(-.886,.051,.163),.496)
		speaker(n,"courier","Daughter",Vector3(.884,.052,.119),-.671)
		if stage==PATROL:speaker(n,"guard","Volunteer",Vector3(.016,.062,-.027),.227)

func outcome(t,n):
	var tool=t.weigh.scenery
	wall(n,tool)
	if t.choice(30)==0:_paper(n,tool,true)
	else:
		speaker(n,"guard","Shift",Vector3(-.877,.062,.169),.319)
		speaker(n,"courier","Daughter",Vector3(.784,.051,.048),-.638)

func camera(_t)->Array:return [Vector3(0,1.101,.141),Vector3(0,.283,1.),7.71]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		CAPTAIN:
			caption(t,h,c,w,data.voice)
			j._lines(h,["У ворот остались только те, кто","пришёл сам. У дочери капитана","в руках смятый лист. У неё первой","забыли спросить согласия."],c+Vector2(0,9),w,20)
			h.button("mines34_why","Кто будет говорить?",c+Vector2(0,171),w,false,56)
			pair(h,c,w,245,["paper","post"],["Передать лист","Быть со сменой"])
		LEAF:
			j._lines(h,["Когда решётка поднимется,","протолкни лист под ней вправо.","Лист можно удерживать пальцем.","В ручном режиме решётка ждёт."],c+Vector2(0,-105),w,20)
			ring(h,point(t,PASS.lerp(SLOT,progress if allowed else minf(.476,progress))),39.)
			info(t,h,c,w,82)
			pair(h,c,w,163,["back","pause"],["Назад","В движении" if data.manual else "Вручную"])
			if data.manual:h.button("mines34_lift","Опустить" if data.open else "Поднять",c+Vector2(0,236),w,true,57)
		PATROL:
			j._lines(h,["«Капитан, вас вписали первым.","Но если вы стережёте список,","кто выведет нас?»","","Она всё ещё обращается к нему","по званию, даже здесь."],c+Vector2(0,-117),w,21)
			info(t,h,c,w,151)
			pair(h,c,w,235,["lead","ask"],["За капитаном","Спросить дочь"])
		CALL:
			var i:int=data.index
			j.fit(h,t.name27.PEOPLE[i],c+Vector2(0,-117),24,w,h.GOLD,h.BODY)
			j.fit(h,"Вызов отправлен" if invited(t,i) else "Может прийти" if permitted(t,i) else "Место пустует",c+Vector2(0,-78),20,w,h.IVORY,h.BODY)
			t.g.wild.atlas._two_lines(h,note if not note.is_empty() else "Приглашений "+str(t.name27.called_count(t))+". Уйти можно и без вызовов.",c+Vector2(0,-19),w,19,h.IVORY)
			ring(h,point(t,Vector3((i-3)*.359,.88,.547)),21.)
			pair(h,c,w,74,["prev","next"],["Назад","Далее"])
			if permitted(t,i) and not invited(t,i):h.button("mines34_send","Отправить вызов",c+Vector2(0,151),w,false,61)
			h.button("mines34_finishcalls","К сигнальной стене",c+Vector2(0,233),w,true,62)
