extends RefCounted

const ID:=132
const REGION:=13
const RECORD:=528
const TITLE:="Поклон Очагу"
const CLUES:=[
	"Рамка просела к старой трещине. По ней можно провести людей по одному, если голем держит опору.",
	"Орк отступает от углей. Если пройти мимо Очага, голем услышит шаги и опустит платформу."
]
const AFTER:=[
	"Голем держал опору. Отряд вышел по узкой трещине и услышал голос Василька.",
	"Уголь закрыли жаростойкой плитой. Голем опустил платформу, и Василька увели вместе со всеми."
]

static func work(w,s,cmd:String):
	var state:int=w.progress.get(RECORD,0)&3
	w.notice=""
	match cmd:
		"crack132":state|=1
		"coals132":state|=2
		"file132","cover132":
			if state!=3:w.notice="Проверь трещину и место у платформы."
			else:
				var side:=int(cmd=="cover132")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,AFTER[side],"Лаит")
				return
		_:return
	w.progress[RECORD]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var bits:int=w.progress.get(RECORD,0)&3
	r._fit(h,TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var lead:String=s.echo(ID)
	if lead.is_empty():lead="Лаит слушает Очаг. Пока он говорит, отряд нужно провести к Васильку."
	r._paragraph(h,lead,o+Vector2(43,74),573,90)
	for j in 2:
		r._paragraph(h,CLUES[j] if bits&(1<<j) else ["Трещина ещё не осмотрена.","Платформа ещё не осмотрена."][j],o+Vector2(43,172+64*j),573,59)
	w.button(h,m,"crack132","Проверить трещину",-145,304,273,bool(bits&1))
	w.button(h,m,"coals132","Осмотреть платформу",145,304,273,bool(bits&2))
	w.button(h,m,"file132","Вывести по одному",-145,383,273)
	w.button(h,m,"cover132","Укрыть угли",145,383,273)
	r._fit(h,w.notice,m.x,m.y+444,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func firepit(answer:int)->Mesh:
		rng.seed=1320
		for i in 11:
			var angle:=i*TAU/11
			stone(Vector3(.55*cos(angle),.24,.41*sin(angle)),Vector3(.15,.22,.14),STONE_GREY,STONE,10)
		for i in 7:
			var x:=-.36+i*.12
			rod(Vector3(x,.12,-.24),Vector3(x+.09,.20,.28),.056,SOOT,WOOD,9)
			stone(Vector3(x,.257,.053*cos(i)),Vector3(.061,.044,.048),Color("bd704b"),STONE,8)
		if answer==0:rod(Vector3(.18,.12,.39),Vector3(.29,.79,.42),.071,BEAM,WOOD,9)
		if answer==1:ashlar(Vector3(0.,.41,0.),Vector3(.46,.06,.31),.041,STONE_GREY,STONE)
		return finish()
