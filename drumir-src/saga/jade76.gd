extends RefCounted

const KEY:=305
const TITLE:="Яшмовая печать посла"
const AFTER:=["Сверенный оттиск","Печать на хранении"]
const REPORT:=["Змей оставил сверенный оттиск рядом с пропуском. Подпись Багиры удостоверяет путь по правой стороне пещер.","Змей убрал печать в ларец и оставил слепок для независимой проверки. На пропуске отмечен левый проход."]
const TALK:="Проход на донесении должен совпасть с отметкой Багиры. Переверни печать и сравни прорезь. Только после этого нажми на воск."
const RIM:=["Прорезь справа","Прорезь слева"]

static func mark(s)->int:
	return s.witness.history.get(s.witness.Mirror75.KEY,[13,"dungeon",0])[2]

static func act(w,s,cmd:String):
	var state:int=w.progress.get(KEY,0)&7
	w.notice=""
	match cmd:
		"flip":
			state^=1
		"0","1":
			state=(state&1)|2|(int(cmd)<<2)
		"wax":
			if (state&3)==3 and (state>>2)==mark(s):
				w.Night.close(w,s,mark(s))
				return
			w.notice="Подними печать и переверни её." if not state&1 else "Эта прорезь не совпадает со схемой Багиры."
		_:
			return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(KEY,0)&7
	var shown:=mark(s)
	s.reader._fit(h,TITLE,m.x,m.y+40,591,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,TALK,p+Vector2(43,69),574,93)
	h.draw_circle(m+Vector2(0,213),36.,Color("375c50"))
	h.draw_arc(m+Vector2(0,213),27.,0.,TAU,24,Color("bdcc9e"),3.,true)
	var root:=m+Vector2(0,213)
	if state&1:
		var side:=-1. if shown else 1.
		h.draw_line(root+Vector2(16*side,-16),root+Vector2(34*side,1),Color("e7db9c"),6.,true)
	else:
		h.draw_circle(root,9.,Color("81966c"))
	s.reader._fit(h,RIM[shown] if state&1 else "Видна лицевая сторона",m.x,m.y+271,585,h.IVORY,h.BODY,22)
	for i in 2:
		w.button(h,m,str(i),RIM[i],(2*i-1)*149,324,268,(state&2)!=0 and (state>>2)==i)
	w.button(h,m,"flip","Перевернуть печать",-149,392,268)
	w.button(h,m,"wax","Снять оттиск",149,392,268)
	s.reader._fit(h,w.notice,m.x,m.y+454,588,h.GOLD,h.BODY,19)

class Art extends "res://wild/places/atelier.gd":
	func build(result:int)->Mesh:
		rng.seed=766
		for x:float in [-.56,.56]:
			box(x,.42,0,.13,.84,.66,BEAM,WOOD)
		box(0,.865,0,1.43,.13,.93,OAK,WOOD)
		box(-.31,.947,.08,.58,.033,.57,IVORY,CLOTH)
		for i in 4:box(-.32,.969,-.1+.10*i,.39-.044*i,.013,.018,SOOT)
		var wax:=ROSE if result<1 else BRASS
		rod(Vector3(.19,.936,.16),Vector3(.19,.979,.16),.105,wax,METAL,10)
		jewel(.41,1.01,-.24,.15,PINE)
		if result==1:
			box(.41,1.12,-.24,.37,.28,.41,BEAM,WOOD)
			box(.41,1.14,-.02,.08,.08,.03,BRASS,METAL)
		return finish()
