extends RefCounted

const ID:=105
const REGION:=30
const MAIN:=420
const TEMPLE:=421
const LABELS:=["Голоса в каменном стекле","Сосуд в храмовом притворе"]
const CLUES:=[
	"Короткий отклик обрывается на имени. Пленник ждёт, пока стихнет второй голос.",
	"Длинный отклик повторяет последнее слово. За ним слышен приказ караулу и координаты."
]
const AFTER:=[
	"Верен снял печать с имени. Караульный отвёл беглецов к дороге носильщиков.",
	"Верен оставил координаты на стекле. Стас теперь знает, как провести разведчиков вдоль башни."
]
const TRACE:=[
	"В храме записали имя второго пленника. Запись остаётся у пустого сосуда.",
	"В храме отделили приказ Верена от голосов пленных. На оправе сохранилась насечка."
]

static func trace_side(s)->int:return s.traces.get(104,0)

static func work(w,s,cmd:String):
	var slot:int=w.key(s)
	var state:int=w.progress.get(slot,0)&7
	w.notice=""
	match cmd:
		"left":state|=1
		"right":state|=2
		"short","long","compare":
			if (state&3)!=3:w.notice="Сначала проверь короткий и длинный отклики."
			elif slot==TEMPLE and int(cmd=="long")!=trace_side(s):w.notice="Слова по-прежнему наложены друг на друга."
			elif (slot==TEMPLE and cmd!="compare") or (slot==MAIN and cmd=="compare"):
				var kind:="room" if slot==TEMPLE else "city"
				w.history[slot]=[REGION,s.detail() if slot==TEMPLE else "city",trace_side(s)]
				w.progress.erase(slot)
				s.signal_event(kind,REGION,s.detail())
				w.install(s.g.locals)
				if slot==MAIN:s.g.trail.speech.say(s.g.trail,"Сосуд один. Реши, что вынесешь из камня.","Верен")
				s.g.hud.queue_redraw()
				return
		_:return
	w.progress[slot]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var slot:int=w.key(s)
	var state:int=w.progress.get(slot,0)&3
	var center:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,LABELS[int(slot==TEMPLE)],center.x,center.y+41,576,h.GOLD,h.TITLE,28)
	r._paragraph(h,"В стаканах дрожат нити. Короткий ответ оставляет один след, длинный — два. Осмотри оба края.",p+Vector2(44,72),571,89)
	for i in 2:
		r._paragraph(h,CLUES[i] if state&(1<<i) else ["Короткий отклик · не проверен","Длинный отклик · не проверен"][i],p+Vector2(43,153+67*i),570,65)
	w.button(h,center,"left","Нить слева",-146,317,273,bool(state&1))
	w.button(h,center,"right","Нить справа",146,317,273,bool(state&2))
	if slot==TEMPLE:
		w.button(h,center,"short","Отделить имя",-146,389,273)
		w.button(h,center,"long","Отделить приказ",146,389,273)
	else:w.button(h,center,"compare","Сверить два отклика",0,389,435,state==3)
	r._fit(h,w.notice,center.x,center.y+450,580,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func vessel(temple:bool,result:int)->Mesh:
		rng.seed=1051+int(temple)
		ashlar(Vector3(0.,.388,0.),Vector3(1.25,.75,.67),.051,Color("645a53"),STONE)
		for i in 2:
			var x:=-.32+i*.64
			var tint:=Color("80aba2") if i==result else Color("6c7375")
			rod(Vector3(x,.79,.11),Vector3(x,1.12+.19*i,.11),.11,tint,STONE,14)
			band(x,.11,1.10+.19*i,.148,.073,BRASS,METAL,12)
			if result==i:rod(Vector3(x-.11,1.29+i*.18,.23),Vector3(x+.11,1.08+i*.18,.18),.015,IVORY,CLOTH,6)
		return finish()
