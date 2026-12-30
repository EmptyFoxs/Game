extends RefCounted

const CASTLE:=448
const TEMPLE:=449
const ID:=112
const REGION:=18
const NAMES:=["Штаб на ступенях","Дверь в штаб"]
const HALL:=[
	"На верхней ступени лежит план путей для учеников. Низкий проход свободен даже при тревоге.",
	"Часовые пометили на карте два разорванных маршрута связи. Для них нужны портальные маги."
]
const HALL_AFTER:=[
	"В штабе отмечён путь учеников. На нижней ступени осталась глиняная фигурка Димки.",
	"На ступенях проложена связь с заставами. На карте закреплена нить к Ясному городу."
]
const PORCH:=[
	"Лекарь говорит, что раненых ещё можно вывести до смены караула.",
	"Связной говорит, что младшие не доверяют новому паролю без подписи Оркуса."
]
const PORCH_AFTER:=[
	"Подпись взяла старшая лекарей. Она поставила у притвора сумку для носилок.",
	"Пропуск получил начальник портальщиков. На стене осталась метка поста связи."
]

static func outcome(s)->int:
	return s.answers[ID] if s.answers.size()>ID and s.answers[ID] in [0,1] else -1

static func memory(s)->String:
	var heard:=outcome(s)
	var picked:int=s.witness.history.get(TEMPLE,[REGION,"temple",-1])[2]
	var result:String=HALL_AFTER[heard] if heard>=0 else ""
	if picked>=0:
		if not result.is_empty():result+=" "
		result+=PORCH_AFTER[picked]
	return result

static func use(w,s,cmd:String):
	var id:int=w.key(s)
	var state:int=w.progress.get(id,0)&3
	w.notice=""
	match cmd:
		"cross":state|=1
		"list":state|=2
		"place","healer","signal":
			if state!=3:w.notice="Сверь оба сообщения перед решением."
			elif id==CASTLE and cmd=="place":
				s.signal_event("room",REGION,"castle")
				w.install(s.g.locals)
			elif id==TEMPLE and cmd in ["healer","signal"]:
				var picked:=int(cmd=="signal")
				w.Night.close(w,s,picked)
				s.g.trail.speech.say(s.g.trail,PORCH_AFTER[picked],"Череп")
				return
			else:return
		_:return
	if not s.ready():w.progress[id]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var id:int=w.key(s)
	var temple:=id==TEMPLE
	var state:int=w.progress.get(id,0)&3
	var options:Array=PORCH if temple else HALL
	r._fit(h,NAMES[int(temple)],m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var last:String=s.echo(ID)
	r._paragraph(h,last if not last.is_empty() else "Оркус ждёт у карты Первохрама. Через час отправятся последние маги.",o+Vector2(43,74),572,91)
	for i in 2:
		r._paragraph(h,options[i] if state&(1<<i) else ["Путь ещё не осмотрен.","Сообщение ещё не прочитано."][i],o+Vector2(43,168+64*i),571,59)
	w.button(h,m,"cross","Расспросить лекаря" if temple else "Проверить нижний ход",-145,300,268,bool(state&1))
	w.button(h,m,"list","Выслушать связного" if temple else "Сверить заставы",145,300,268,bool(state&2))
	if temple:
		w.button(h,m,"healer","Выдать пропуск лекарям",-145,378,273)
		w.button(h,m,"signal","Пропустить портальщика",145,378,273)
	else:w.button(h,m,"place","Обсудить карту с Черепом",0,378,420,state==3)
	r._fit(h,w.notice,m.x,m.y+434,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func stand(temple:bool,result:int)->Mesh:
		rng.seed=1121+int(temple)
		for i in 3:
			box(0.,.13+i*.21,-i*.23,1.48-i*.19,.24,.54,STONE_GREY,STONE)
		box(0.,.658,-.43,1.02,.037,.48,IVORY,CLOTH)
		for i in 4:
			var x:=-.39+i*.23
			rod(Vector3(x,.685,-.60),Vector3(x+.13,.685,-.28),.022,IRON,CLOTH,8)
		if result==0:
			stone(Vector3(.53,.46,.07),Vector3(.102,.17,.098),Color("b07355"),CLOTH,11,.03)
			box(.56,.272,.12,.31,.077,.37,OAK,WOOD)
		elif result==1:
			rod(Vector3(-.34,.724,-.32),Vector3(.38,.728,-.58),.019,Color("9b5f32"),CLOTH,9)
			box(.41,.713,-.56,.125,.055,.122,BRASS,METAL)
		return finish()
