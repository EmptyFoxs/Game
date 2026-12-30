extends RefCounted

const KEY:=289
const TITLE:="Два оттиска присяги"
const AFTER:=["Список попутчиков Бьянки","Выписка для обмена"]
const REPORT:=["Бьянка вычеркнула свою присягу и подписала список попутчиков. Имена тех, кто ещё думает, она не отдала караулу.","Офицер лишился права подписывать за других. Бьянка оставила копию для Алексея и сама выбрала, с кем возвращаться."]
const TALK:="Присягу за меня уже приняли. Посмотри, чей оттиск внизу и кого вписали в верхнюю строку. Потом я решу, где жить."

static func matching(s)->int:
	return 2 if s.traces.get(71,0)==0 else 1

static func act(w,s,key:String):
	var n:int=w.progress.get(KEY,0)
	w.notice=""
	if key=="trace":n|=1
	elif key=="compare":n|=2
	elif key in ["0","1","2"]:
		if n==3 and int(key)==matching(s):
			w.Night.close(w,s,int(key=="1"))
			return
		w.notice="Видны имя и оттиск. Сравни оба знака." if n<3 else "У этой бумаги другая дата или другая печать."
	else:return
	w.progress[KEY]=n
	s.g.hud.queue_redraw()
	s.g.save_game()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var n:int=w.progress.get(KEY,0)
	s.reader._fit(h,TITLE,m.x,m.y+43,587,h.HIGHLIGHT,h.TITLE,31)
	var stamp:="Офицерский знак с двойной чертой" if matching(s)==2 else "Печать караула со сколом справа"
	s.reader._paragraph(h,"Три копии приказов поданы от имени Бьянки. Найди бумагу со вчерашней датой и оттиском, который оставил человек у ворот.",p+Vector2(42,78),574,97)
	s.reader._fit(h,("Дата: вчера" if n&1 else "Дата пока скрыта")+" · "+(stamp if n&2 else "Рельеф оттиска скрыт"),m.x,m.y+203,608,h.IVORY,h.BODY,20)
	w.button(h,m,"trace","Прочесть дату",-149,269,272)
	w.button(h,m,"compare","Проверить оттиск",149,269,272)
	for i in 3:
		w.button(h,m,str(i),["Сегодня / две","Вчера / скол","Вчера / две"][i],(i-1)*192,351,180)
	s.reader._fit(h,w.notice,m.x,m.y+430,590,h.GOLD,h.BODY,19)

class Art extends "res://wild/places/atelier.gd":
	func build(result:int)->Mesh:
		rng.seed=729
		for x:float in [-.57,.57]:
			box(x,.435,0,.141,.87,.42,BEAM,WOOD)
		box(0,.87,0,1.48,.167,.86,OAK,WOOD)
		for i in 3 if result<0 else 2:
			var x:=(i-1)*.39
			box(x,.973,0,.342,.036,.531,IVORY,CLOTH)
			for j in 3:box(x-.013,.998,-.18+.079*j,.205-.061*j,.012,.017,SOOT)
			jewel(x+.066,1.013,.181,.075,ROSE if i==0 or result==1 else PINE)
		if result>=0:
			rod(Vector3(.378,.973,-.32),Vector3(.51,1.07,.23),.038,BRASS,METAL,8)
			if result==0:jewel(.55,1.05,.178,.077,BRASS)
		return finish()
