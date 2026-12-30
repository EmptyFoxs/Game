extends RefCounted

const ID:=104
const CORE:=208
const FOLLOW:=[
	"Зена вывела людей по белой ленте. Через решётку больше не слышно голоса тех, кого увели.",
	"Зена передала координаты в штаб. В верхних трубах остался только голос часового Верена."
]
const CLUE:=[
	"Нижняя трубка повторяет голос один раз. Проложи вставку к нижнему стеклу: оно передаст зов носильщикам.",
	"Верхняя трубка повторяет координаты дважды. Проложи вставку к верхнему стеклу: оно выделит голос поста."
]

static func side(s)->int:return s.traces.get(103,0)

static func operate(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"listen":a[1]=1
		"lower","upper":
			if a[1]>0:a[1]=2+int(cmd=="upper")
			else:f.notice="Проверь отклик обеих трубок."
		"seal":
			if a[1]==2+side(s):
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,FOLLOW[side(s)],"Зена")
				return
			f.notice="В стекле всё ещё видны два смешанных отклика."
		_:return
	f.work[CORE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Голоса под шпилями",m.x,m.y+40,576,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Отогни войлок на медных трубках. Нить на каждом стекле дрожит вместе с голосом. Ход выбирается по карте Андрея.",o+Vector2(43,75),575,94)
	if a[1]>0:
		r._paragraph(h,CLUE[side(s)],o+Vector2(43,159),575,76)
		var tone:=Color("80b8ad")
		for n in 3:
			var x:=-76.+72.*n
			var pos:=m+Vector2(x,239)
			h.draw_line(pos-Vector2(6,0),pos-Vector2(3,14 if n==0 else 0),tone,2.,true)
			if n>0:h.draw_line(pos+Vector2(21,0),pos+Vector2(21,-14),Color("cea071"),2.,true)
	f.btn(h,m,0,3,"listen","Проверить отклик",290)
	f.btn(h,m,1,3,"lower","Нижнее стекло",290)
	f.btn(h,m,2,3,"upper","Верхнее стекло",290)
	f.btn(h,m,0,1,"seal","Закрепить вставку",369)
	r._fit(h,f.notice,m.x,m.y+432,581,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func tubes(pick:int,done:bool)->Mesh:
		rng.seed=1042
		ashlar(Vector3(0.,.322,-.02),Vector3(1.28,.59,.62),.049,Color("756659"),STONE)
		for i in 2:
			var x:=-.36+.72*i
			var h:=.98+i*.27
			var color:=Color("9e664d") if not done or i!=pick else Color("7bac9c")
			rod(Vector3(x,.39,-.19),Vector3(x,h,-.19),.076,color,METAL,12)
			rod(Vector3(x,h,-.19),Vector3(x,h,.29),.076,color,METAL,12)
			rod(Vector3(x,h,.29),Vector3(x,h+.09,.40),.047,BRASS,METAL,10)
			box(x,h+.06,.334,.28,.236,.033,Color("89a8a1") if i==pick else Color("867d6e"),STONE)
			rod(Vector3(x-.098,h+.08,.362),Vector3(x+.085,h+.04,.362),.011,IVORY,CLOTH,6)
		return finish()
