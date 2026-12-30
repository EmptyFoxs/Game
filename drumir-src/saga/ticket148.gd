extends RefCounted

const KEY:=593
const REGION:=18
const TITLE:="Номерок без имени"
const AFTER:=["Изгнанник прошёл к жрецу. На стойке оставили ключ от его комнаты.","Писарь вписал чужое имя на копии. Оба листка закрепили в рамке."]
const NAMES:=["Ключ от комнаты слуги","Улика с двойной печатью"]
const GUESTS:=["Бэрримор","Гонец","Писарь","Слуга","Повар"]
const TABLE:=[3,4,0,1,2]
const COPY:=25

# Low digit in base five is the seat, second the last inspected seat,
# high digit the document. At the beginning both start at the host.
# Both papers fit in the work34 byte.
static func valid(n:int)->bool:
	return n==0 or (n>0 and n<2*COPY and n%5!=(n%COPY)/5)

static func watched(n:int)->int:
	return ((n%COPY)/5+1)%5

static func side(n:int)->int:
	if n%5==3 and n<COPY:return 0
	if n%5==2 and n>=COPY:return 1
	return -1

static func work(w,s,cmd:String):
	var n:int=w.progress.get(KEY,0)
	var seat:=n%5
	var copy:=n>=COPY
	w.notice=""
	match cmd:
		"give148":
			var result:=side(n)
			if result<0:
				w.notice="Слуге нужен подлинник. Писаря выдаст копия."
			else:
				w.Night.close(w,s,result)
				s.g.trail.speech.say(s.g.trail,AFTER[result],"Бэрримор")
				return
		"reset148":n=0
		"next148","prev148","stall148","copy148":
			var dest:=seat
			if cmd=="copy148":
				if seat!=0:w.notice="Только Бэрримор может снять оттиск."
				else:copy=not copy
			elif cmd=="next148" or cmd=="prev148":
				var i:=TABLE.find(seat)+(1 if cmd=="next148" else -1)
				if i<0 or i>=TABLE.size():w.notice="Дальше стена. Верни листок соседу."
				else:dest=TABLE[i]
			if w.notice.is_empty():
				var guard:=watched(n)
				if guard==dest:
					n=0
					w.notice="Дозорный заметил листок. Начни у Бэрримора."
				else:n=dest+5*guard+int(copy)*COPY
		_:return
	w.progress[KEY]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var r=s.reader
	var m:=o+Vector2(329,0)
	var n:int=w.progress.get(KEY,0)
	var result:=side(n)
	r._fit(h,TITLE,m.x,m.y+30,568,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Передай слуге подлинник или писарю копию. После хода дозорный проверит место с рамкой.",o+Vector2(42,53),574,72)
	for i in TABLE.size():
		var seat:int=TABLE[i]
		var p:=m+Vector2((i-2)*116,162)
		var card:=Rect2(p-Vector2(54,35),Vector2(108,70))
		h.draw_rect(card,Color("173832") if seat==n%5 else Color("0d1921"))
		if seat==watched(n):h.draw_rect(card,h.GOLD,false,3.)
		r._fit(h,GUESTS[seat],p.x,p.y-14,99,h.IVORY,h.BODY,20)
		if seat==n%5:
			r._fit(h,"Копия" if n>=COPY else "Номерок",p.x,p.y+13,102,r.JADE,h.TITLE,20)
		elif seat==watched(n):r._fit(h,"Дозор",p.x,p.y+13,99,h.GOLD,h.BODY,18)
	w.button(h,m,"prev148","Влево",-193,244,180)
	w.button(h,m,"stall148","Выждать",0,244,180)
	w.button(h,m,"next148","Вправо",193,244,180)
	w.button(h,m,"copy148","Подлинник" if n>=COPY else "Снять копию",-145,320,270,n%5==0)
	w.button(h,m,"reset148","Сначала",145,320,270)
	w.button(h,m,"give148",["Впустить слугу","Поймать писаря"][result] if result>=0 else "Отдать листок",0,396,362,result>=0)
	r._fit(h,w.notice if w.notice!="" else "Менять листки можно только у Бэрримора.",m.x,m.y+451,574,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func token(side_id:int)->Mesh:
		for x in S:
			for z in S:
				var foot:Vector3=X*x*.33+Z*z*.22
				rod(foot,foot+U*.73,.052,BEAM,WOOD,7)
				rod(foot+U*.48,foot+U*.56,.063,BRONZE,METAL,7)
		ashlar(U*.73,Vector3(.48,.07,.36),.025,OAK,WOOD)
		if side_id==0:
			for i in 12:
				var a:=TAU*i/12.
				var b:=a+TAU/12.
				var hub:=U*.86-X*.19
				rod(hub+(X*cos(a)+Z*sin(a))*.13,hub+(X*cos(b)+Z*sin(b))*.13,.034,BRASS,METAL,6)
			rod(U*.86-X*.08,U*.86+X*.32,.044,BRASS,METAL,7)
			for x in [.18,.29]:rod(U*.86+X*x,U*.86+X*x+Z*.14,.036,BRASS,METAL,5)
		else:
			for i in (2 if side_id==1 else 1):
				var center:=U*.826+X*((i-.5)*.41 if side_id==1 else 0.)
				ashlar(center,Vector3(.18,.021,.23),.012,IVORY,CLOTH)
				for j in 3:
					var a:=center+U*.026+Z*(j*.061-.15)
					rod(a-X*.12,a+X*(.12-.033*j),.009,SOOT,CLOTH,4)
				rod(center+U*.024+Z*.105,center+U*.053+Z*.105,.064,ROSE,CLOTH,10)
			if side_id==1:
				for z in S:rod(-X*.45+U*.87+Z*z*.25,X*.45+U*.87+Z*z*.25,.026,BRASS,METAL,6)
				for x in S:rod(X*x*.45+U*.87-Z*.29,X*x*.45+U*.87+Z*.29,.025,BRASS,METAL,6)
		return finish()
