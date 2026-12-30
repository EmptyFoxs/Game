extends RefCounted

const ID:=113
const ROOM:=453
const TITLE:="Семейное имя"
const CLUES:=[
	"На полях журнала Глеб оставлял вмятины ногтем возле незаконченных слов. Эти отметки остались и в книге Лаита.",
	"У чашки лежит семейная записка. Анастасия Павловна сама просит дать им время поговорить."
]
const AFTER:=[
	"У чашки лежит закрытый журнал. Анастасия Павловна впервые поговорила с Глебом наедине.",
	"Семейная записка сложена вдвое. Мать доверила тайное имя только тем, кто знает её почерк."
]

static func act(w,s,cmd:String):
	var state:int=w.progress.get(ROOM,0)&3
	w.notice=""
	match cmd:
		"book":state|=1
		"note":state|=2
		"alone","keep":
			if state!=3:w.notice="Прочитай запись в журнале и письмо у чашки."
			else:
				var mode:=int(cmd=="keep")
				w.Night.close(w,s,mode)
				s.g.trail.speech.say(s.g.trail,AFTER[mode],"Анастасия Павловна")
				return
		_:return
	w.progress[ROOM]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(ROOM,0)&3
	r._fit(h,TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Дверь во двор открыта. Она сама решает, кого позвать к столу. Посмотри, что осталось на полях журнала и под чашкой.",o+Vector2(43,75),572,94)
	for i in 2:
		r._paragraph(h,CLUES[i] if state&(1<<i) else ["Журнал ещё закрыт.","Записка ещё не прочитана."][i],o+Vector2(43,174+64*i),572,61)
	w.button(h,m,"book","Осмотреть журнал",-145,308,273,bool(state&1))
	w.button(h,m,"note","Прочитать записку",145,308,273,bool(state&2))
	w.button(h,m,"alone","Дать им поговорить",-145,382,273)
	w.button(h,m,"keep","Сберечь тайное имя",145,382,273)
	r._fit(h,w.notice,m.x,m.y+445,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func table(result:int)->Mesh:
		rng.seed=1131
		for x:float in [-.52,.52]:
			for z:float in [-.25,.25]:box(x,.43,z,.103,.86,.11,BEAM,WOOD)
		ashlar(Vector3(0.,.898,.0),Vector3(.65,.08,.38),.039,OAK,WOOD)
		band(-.37,.12,.99,.101,.118,Color("758d8b"),TILE,12)
		ring(-.37,.12,1.108,.101,1.105,.075,Color("96b2a4"),TILE,12)
		box(.22,.982,.07,.46,.047,.31,Color("634331"),CLOTH)
		box(.22,1.013,.074,.415,.022,.271,IVORY,CLOTH)
		if result!=1:
			for i in 3:box(.21,1.03,.132-i*.072,.281,.013,.019,SOOT,CLOTH)
		if result>=0:box(-.075,1.003,-.205,.25,.025,.15,Color("d2b78a"),CLOTH)
		return finish()
