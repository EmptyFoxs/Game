extends RefCounted

# The two conductors use different physical principles. The stone can
# be cooled and cut. A thread carries heat only while its ends are taut.
# Work stays on the altar while the player follows the optional trail.
const CASE=104
const NAME="Осколок Алтаря"
const NAME_END=["Каменная ладонь","Нить за стеклом"]
const RESULT=[
	"«А я думал, придётся отдать руку». Каменщик снимает с осколка слепок. На песке у башни теперь можно отличить настоящую печать от поддельной.",
	"Клоп натягивает между рогами Факела волосок. В пустом проходе задевают нить чужие пальцы. След уходит к судейскому столу."
]
const TALK="Мне нужен последний проводник. Камень помнит нажим. Нить выдаст того, кого мы не видим. Что оставим у южных ворот?"
const KNOBS=["Вода","Резец","Прижать"]
const TIES=["Левая скоба","Правая скоба","Натянуть"]

static func unfinished(s)->bool:
	return s.current()==26 and not s.tracing and not s.oath and s.scout==0

static func stage(w)->int:
	var value:int=w.progress.get(CASE,0)
	return value if value in range(1,7) or value in range(8,16) else 0

static func act(w,s,action:String):
	var n:=stage(w)
	w.notice=""
	if action=="stone":n=1
	elif action=="cord":n=8
	elif action=="undo":n=0
	elif n in range(1,7):
		if action=="cool":n=maxi(1,n-1)
		elif action=="cut":n=mini(6,n+2)
		elif action=="press":
			if n==4:
				close(w,s,0)
				return
			w.notice="Грань натёрла мел. Добавь насечку." if n<4 else "Край крошится. Охлади его."
	elif n in range(8,16):
		if action=="left":n^=1
		elif action=="right":n^=2
		elif action=="pull":
			if n&3==3:n|=4
			else:w.notice="Сначала зажми обе скобы."
		elif action=="tie":
			if n&7==6:
				close(w,s,1)
				return
			w.notice="Нужен узел с одного конца. Отпусти левую скобу после натяжения."
	else:return
	w.progress[CASE]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func close(w,s,way:int):
	w.progress.erase(CASE)
	w.history[CASE]=[0,"temple",way]
	s.signal_event("room",0,"temple")
	w.install(s.g.locals)
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var r=s.reader
	var m:=p+Vector2(329,0)
	var n:=stage(w)
	r._fit(h,NAME,m.x,m.y+43,580,h.GOLD,h.TITLE,35)
	if n==0:
		r._paragraph(h,"Акилум   ·   "+TALK,m+Vector2(-280,85),560,145)
		w.button(h,m,"stone","Снять слепок",-150,275)
		w.button(h,m,"cord","Протянуть нить",150,275)
		r._fit(h,"Можно вернуться за волокном или работать с тем, что есть.",m.x,m.y+383,590,r.JADE,h.BODY,19)
		return
	if n<8:
		r._paragraph(h,"Резец углубляет паз на два деления. Вода сужает его на одно. Прижми ладонь, когда кромка совпадёт с золотой меткой.",m+Vector2(-283,76),566,101)
		for i in 6:
			var at:=m+Vector2((i-2.5)*79.,209)
			h.draw_rect(Rect2(at-Vector2(35,15),Vector2(70,30)),Color("dc8256") if i<n else Color("25414a"))
			if i==3:h.draw_rect(Rect2(at-Vector2(37,19),Vector2(74,38)),h.GOLD,false,4.)
		for j in 3:w.button(h,m,["cool","cut","press"][j],KNOBS[j],(j-1)*194,283,187)
	else:
		r._paragraph(h,"Клоп   ·   Зажми нить с двух сторон и натяни. Левый конец выпусти из скобы и свяжи его с кольцом.",m+Vector2(-283,76),566,101)
		for j in 2:
			var at:=m+Vector2(-205+j*410,195)
			h.draw_circle(at,15.,h.GOLD if n&(1<<j) else r.DIM)
			h.draw_line(at,m+Vector2(0,195 if n&4 else 226),r.JADE if n&4 else h.IVORY,4.,true)
		for j in 3:w.button(h,m,["left","right","pull"][j],TIES[j],(j-1)*194,283,187,n&(1<<j)!=0)
		w.button(h,m,"tie","Завязать узел",145,362,265,true)
	w.button(h,m,"undo","Сменить способ",-145 if n>=8 else 0,362,265)
	r._fit(h,w.notice if w.notice!="" else "Можно отложить работу и вернуться.",m.x,m.y+432,595,h.GOLD,h.BODY,20)

class Altar extends "res://wild/places/atelier.gd":
	func build(side:int,wick:=-1)->Mesh:
		rng.seed=1826
		band(0,0,0,.59,.18,SOOT,STONE,16)
		ring(0,0,.18,.51,.77,.32,STONE_GREY,STONE,16)
		band(0,0,.77,.48,.08,BRASS,METAL,16)
		band(0,0,.85,.43,.07,IRON,METAL,16)
		if wick==0:
			# The flame stays with the injured mason by the lower stairs.
			rod(Vector3(-.49,.21,-.27),Vector3(-.49,.94,-.27),.055,BRASS,METAL,8)
			band(-.49,-.27,.88,.15,.12,IRON,METAL,12)
			jewel(-.49,1.072,-.27,.105,FIRE,GLASS)
		elif wick==1:
			# Fine powder reveals a forked track on the other side of the plinth.
			for j in 4:
				for sign in [-1.,1.]:
					var p:=Vector3(.49-.21*j,.199,.38+.058*sign-.048*(j%2))
					rod(p,p+Vector3(-.1,.014,-.032*sign),.032,WATER_BLUE,CLOTH,6)
		if side==0:
			rod(Vector3(0,.93,0),Vector3(0,1.22,0),.13,IVORY,STONE,10,.22)
			for i in 5:
				var p:=Vector3((i-2)*.07,1.23,0.)
				rod(p,p+Vector3(.04*(i-2),.31-.038*absf(i-2),.03),.04,IVORY,STONE,7,.026)
		else:
			for x in [-.33,.33]:
				rod(Vector3(x,.89,0),Vector3(x,1.52,0),.038,BRASS,METAL,8)
				jewel(x,1.53,0,.07,WATER_BLUE,GLASS)
			if side==1:
				for i in 4:rod(Vector3(-.33,1.16+i*.085,0),Vector3(.33,1.16+i*.085,0),.015,IVORY,CLOTH,5)
				jewel(0,1.28,0,.13,WATER_BLUE,LIGHT)
			else:jewel(0,1.1,0,.19,FIRE,GLASS)
		return finish()
