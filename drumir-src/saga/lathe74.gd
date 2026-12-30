extends RefCounted

const Roll=preload("res://saga/roll73.gd")
const KEY:=296
const SCREW:=149
const TITLE:="Верстак Си Лина"
const AFTER:=["Машина на испытательном стенде","Запертый аварийный ход"]
const REPORT:=["Приблуда отрегулировал подъёмник. Рабочие оставили на верстаке схему тормоза.","Рычаг перехвачен упором. Приблуда оставил на стенде красную скобу, чтобы никто не запустил машину без проверки."]
const TALK:="Рукоять держит груз. Сначала подведи упор, затем проверь направление винта и поверни его. Груз поднимется только с совпавшей резьбой."

static func direction(s)->int:return s.traces.get(74,s.traces.get(73,0))
static func threading(s)->int:return int(s.witness.history.get(Roll.KEY,[14,"castle",0])[2])

static func main(w,s,cmd:String):
	var state:int=w.progress.get(KEY,0)&7
	w.notice=""
	match cmd:
		"brace":
			state|=1
		"left","right":
			if state&1 and int(cmd=="right")==direction(s):state=3|(direction(s)<<2)
			else:
				state&=1
				w.notice="Сначала поставь упор." if not state&1 else "Ход перекошен. Вернись к стрелке на бирке."
		"test":
			if state&2 and int(bool(state&4))==direction(s):
				w.Night.close(w,s,direction(s))
				return
			w.notice="Не отпускай груз, пока резьба не села."
		_:
			return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func under(board,s,a:Array,cmd:String):
	board.notice=""
	if cmd=="clean":
		a[1]=1
	elif cmd in ["left","right"]:
		if a[1]>0:
			a[1]=2 if int(cmd=="right")==threading(s) else 1
			if a[1]==1:board.notice="Винт заедает. Глянь на виток."
		else:board.notice="Волокна мешают разглядеть виток."
	elif cmd=="free":
		if a[1]==2:
			board.finish(s,s.g.locals,a)
			s.g.save_game()
			return
		board.notice="Выверни винт до последнего витка."
	else:return
	board.work[SCREW]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(KEY,0)
	s.reader._fit(h,TITLE,m.x,m.y+43,595,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,TALK,p+Vector2(43,76),568,104)
	var tag:="Бирка показывает влево" if direction(s)==0 else "Бирка показывает вправо"
	s.reader._fit(h,tag,m.x,m.y+211,596,h.IVORY,h.BODY,26)
	w.button(h,m,"left","Влево",-149,274,270)
	w.button(h,m,"right","Вправо",149,274,270)
	w.button(h,m,"brace","Подвести упор",-149,369,270,bool(state&1))
	w.button(h,m,"test","Испытать",149,369,270,bool(state&2))
	s.reader._fit(h,w.notice,m.x,m.y+431,590,h.GOLD,h.BODY,19)

static func draw_screw(board,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"Ученический винт",m.x,m.y+43,595,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,"Винт зажат в старом резьбовом калибре. Убери паклю и сверь виток с насечкой. Прежде чем вынимать винт, выверни его до последнего витка.",p+Vector2(42,77),569,105)
	var state:="Виток скрыт под паклей" if a[1]==0 else ("Насечка уходит влево" if threading(s)==0 else "Насечка уходит вправо")
	s.reader._fit(h,state,m.x,m.y+214,595,h.IVORY,h.BODY,24)
	board.btn(h,m,0,3,"clean","Убрать паклю")
	board.btn(h,m,1,3,"left","Влево")
	board.btn(h,m,2,3,"right","Вправо")
	board.btn(h,m,0,1,"free","Вынуть винт",357)
	s.reader._fit(h,board.notice,m.x,m.y+417,591,h.GOLD,h.BODY,19)

class Art extends "res://wild/places/atelier.gd":
	func build(result:int,bench:bool)->Mesh:
		rng.seed=741
		if bench:
			for x:float in [-.54,.54]:box(x,.405,0,.15,.81,.49,BEAM,WOOD)
			box(0,.84,0,1.54,.121,.96,OAK,WOOD)
		var y:=.965 if bench else .135
		box(0,y,.0,1.17,.114,.52,IRON,METAL)
		for x:float in [-.41,.41]:box(x,y+.25,0,.13,.48,.36,BRASS,METAL)
		rod(Vector3(-.54,y+.31,0),Vector3(.56,y+.31,0),.074,IRON,METAL,9)
		for i in 6:
			var x:=-.31+.115*i
			rod(Vector3(x,y+.238,-.058),Vector3(x+.052,y+.403,.074),.022,BRASS,METAL,6)
		if result==0:box(.1,y+.12,.2,.51,.06,.27,PINE,WOOD)
		if result==1:box(-.16,y+.27,.23,.11,.42,.097,ROSE,METAL)
		return finish()
