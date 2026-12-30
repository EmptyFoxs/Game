extends RefCounted

# The two returns from the Frontier provide different ways to distinguish
# a duplicated entry from two people who only share a surname.
const KEY:=292
const TITLE:="Четыре списка пленных"
const ORDERS:=[["Андрей Веткин", "Илья Рябов", "Павел Веткин", "Илья Рябов"],["Мартын Лисов", "Савва Нечай", "Мартын Лисов", "Тимофей Нечай"]]
const POSTS:=[["Холм · билет 12","Южная башня · билет 8","Холм · билет 17","Западные ворота · билет 8"],["Порт · печать III","Казармы · печать V","Переправа · печать III","Казармы · печать II"]]
const PAIRS:=[10,5]
const AFTER:=["Перекличка у писца","Сверенные печати"]
const REPORT:=["Писарь сохранил обоих Веткиных. С места зачитали два имени, а повтор Рябова скрепили одной скобой.","Копию приказа пометили как подложную. Обоих Нечаев оставили в списке и позвали на перекличку."]
const SPEECH:="Одинаковая фамилия ещё ничего не значит. Читай имена и отметки. Выбери две записи об одном человеке."

static func variant(s)->int:return int(s.traces.get(72,0)==1)

static func act(w,s,cmd:String):
	var mask:int=w.progress.get(KEY,0)&15
	w.notice=""
	if cmd in ["0","1","2","3"]:
		mask^=1<<int(cmd)
	elif cmd=="bind":
		if mask==PAIRS[variant(s)]:
			w.Night.close(w,s,variant(s))
			return
		w.notice="Нужны ровно две строки об одном человеке."
	elif cmd=="clear":mask=0
	else:return
	w.progress[KEY]=mask
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var v:=variant(s)
	var mask:int=w.progress.get(KEY,0)&15
	s.reader._fit(h,TITLE,m.x,m.y+40,585,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,"Один человек записан дважды. Сохрани однофамильцев и свяжи повтор по имени и номеру билета или печати.",p+Vector2(43,67),572,86)
	for i in 4:
		var x:int=-146 if i%2==0 else 146
		var y:int=195+(i/2)*112
		w.button(h,m,str(i),ORDERS[v][i],x,y,270,bool(mask&(1<<i)))
		h.words(POSTS[v][i],m+Vector2(x,y+44),19,h.IVORY)
	w.button(h,m,"clear","Снять отметки",-146,399,270)
	w.button(h,m,"bind","Связать две строки",146,399,270,mask==PAIRS[v])
	s.reader._fit(h,w.notice,m.x,m.y+455,588,h.GOLD,h.BODY,19)

class Art extends "res://wild/places/atelier.gd":
	func build(result:int)->Mesh:
		rng.seed=737
		for x:float in [-.62,.62]:
			box(x,.45,0,.154,.90,.56,BEAM,WOOD)
		box(0,.91,0,1.62,.12,.94,OAK,WOOD)
		for i in 4:
			var x:=(i-1.5)*.35
			box(x,.977,.03,.30,.031,.57,IVORY,CLOTH)
			for j in 4:box(x-.015,1.002,-.19+.085*j,.196-.022*j,.01,.013,SOOT)
			jewel(x+.064,1.014,.235,.064,PINE if (i==1 or i==3) else ROSE)
		if result>=0:
			var z:=.28 if result==0 else -.23
			rod(Vector3(-.65,1.033,z),Vector3(.65,1.033,z),.033,BRASS,METAL,8)
		return finish()
