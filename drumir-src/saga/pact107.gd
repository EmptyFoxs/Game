extends RefCounted

const ID:=107
const REGION:=30
const KEY:=429
const TITLE:="Договор «Кимхэ»"
const CLAUSE:=[
	"На полях осталось место для гарантий лекарям. Нужна печать, под которой можно отпустить носилки.",
	"На полях осталось место для общего сигнала. Нужна печать, которую видно обоим дозорам."
]
const AFTER:=[
	"Печать лекарей открыла безопасный вывоз раненых. Под ней осталась подпись Андрея.",
	"На договоре закреплён знак общего сбора. Дозоры знают, чей сигнал считать действительным."
]
const OPTIONS:=["Записать гарантию вывоза","Закрепить сигнал сбора"]

static func side(s)->int:return s.traces.get(106,0)

static func act(w,s,cmd:String):
	var state:int=w.progress.get(KEY,0)&3
	w.notice=""
	match cmd:
		"read":state|=1
		"seal":state|=2
		"rescue","rally":
			if state!=3:w.notice="Прочти поля и проверь оттиск обеих подписей."
			elif int(cmd=="rally")!=side(s):w.notice="Эта приписка расходится с донесением Лаита."
			else:
				w.Night.close(w,s,side(s))
				s.g.trail.speech.say(s.g.trail,"Занесу оговорку в караульную книгу.","Андрей")
				return
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(KEY,0)&3
	r._fit(h,TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"В замок дошло донесение с дороги. Сравни приписку на свободном поле с обеими печатями.",o+Vector2(43,73),572,92)
	r._paragraph(h,CLAUSE[side(s)] if state&1 else "Свободное поле ещё не прочитано.",o+Vector2(43,168),571,80)
	w.button(h,m,"read","Прочитать поля",-145,260,273,bool(state&1))
	w.button(h,m,"seal","Проверить оттиски",145,260,273,bool(state&2))
	w.button(h,m,"rescue",OPTIONS[0],-145,348,273)
	w.button(h,m,"rally",OPTIONS[1],145,348,273)
	r._fit(h,w.notice,m.x,m.y+430,575,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func pact(result:int)->Mesh:
		rng.seed=1073
		for x:float in [-.51,.51]:
			box(x,.40,.04,.135,.83,.65,BEAM,WOOD)
		ashlar(Vector3(0.,.86,0.),Vector3(1.22,.13,.68),.047,OAK,WOOD)
		box(0.,.943,.025,.79,.027,.498,Color("cdbd99"),CLOTH)
		for i in 4:box(-.055,.962,.161-i*.102,.484,.011,.026,SOOT,CLOTH)
		for i in 2:
			stone(Vector3(-.26+.46*i,.981,.257),Vector3(.113,.055,.11),Color("995441") if i==0 else Color("716858"),CLOTH,12,.01)
		if result>=0:
			box(.37,.984,-.08,.091,.021,.36,Color("7aa89a") if result==0 else Color("b58e5d"),CLOTH)
		return finish()
