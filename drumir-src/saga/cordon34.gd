extends RefCounted

# Only the direct route. Clue and oath retain their own keys (117/118).
# Work is a little ledger, not a sequence. The inn and the two destinations
# may be visited in either order. No phase grants credit for entering a room.
const CASE:=116
const PASS:=1
const COPY:=2
const VISIT:=4
const LINEN:=8
const CARGO:=16
const TOP:=32
const BOTTOM:=64
const NAMES=["Окно гонца","Стол суда"]
const LINE=["Ворота открыты для одного. Мира спрятала шнурок под рукав и повела гонца к Котам. В Бастионе успеют переписать книгу.","Пакет принят под расписку. На двери Бастиона вывесили имена заключённых. Гонцу пришлось уйти в подполье."]
const TAALI="Он хотел, чтобы мать увидела его за воротами. Она сама вписана в эту книгу. Проход один. Решай."
const PLACES={"inn":"Синяя перевязь","market":"Воз за кордон","castle":"Реестр Бастиона","city":"Кордон Ветеранов"}

static func direct(s)->bool:
	return s.current()==29 and not s.tracing and not s.oath and s.scout==0 and not s.receipt and not s.ready()

static func live(s)->bool:
	return s.active and direct(s)

static func work(w)->int:
	return int(w.progress.get(CASE,0))&127

static func route(w)->String:
	var a:=work(w)
	if not a&VISIT:return "inn"
	if a&(PASS|COPY):return "city"
	return "castle" if a&(TOP|BOTTOM) else "market"

static func title(w,s)->String:
	if not s.g.locals.active or s.g.locals.region!=0:return "В Ясный город"
	var dest:=route(w)
	return "К кордону" if dest=="city" else "К возу или к писцу" if dest!="inn" else "К Таали в таверну"

static func instructions(w)->String:
	var a:=work(w)
	if not a&VISIT:return "Таали ждёт в таверне. До разговора можно приготовить тайник на рынке или собрать выписку в замке."
	if a&(PASS|COPY):return "В квартале подойди к кордону. Можно подготовить и другой путь, но ворота откроют лишь раз."
	return "На рынке спрячь гонца среди белья. Или в замке подбери две половины описи. Потом иди к кордону."

static func story(s)->String:
	match s.field.choice.get(28,-1):
		0:return "Сигнал Таали отвёл дозор. Гонец успел уйти от арены, но впереди городские ворота."
		1:return "Стас нашёл на плаще поддельный номер. Его можно вычеркнуть из описи."
	return "На первом листе фамилии стёрты. У писца хранится второй экземпляр."

static func available(l)->bool:
	return l.active and l.region==0 and PLACES.has(l.kind) and not l.annex and not l.vault

static func can_cross(a:int,side:int)->bool:
	return a&VISIT!=0 and a&(PASS if side==0 else COPY)!=0

static func act(w,s,key:String):
	var l=s.g.locals
	var a:=work(w)
	w.notice=""
	match l.kind:
		"inn":
			if key!="ask":return
			w.notice="Таали отдала тебе знак на выход."
			if not a&VISIT:
				match s.field.choice.get(28,-1):
					0:
						a|=LINEN
						w.notice="Таали спрятала ткань с трибун на возу."
					1:
						a|=TOP
						w.notice="Стас уже нашёл лист с номером дела."
			a|=VISIT
		"market":
			if a&PASS:return
			match key:
				"sheets":a^=LINEN
				"chest":a^=CARGO
				"hide":
					if a&LINEN and not a&CARGO:a|=PASS
					else:w.notice="Сундук выдаст перегруз." if a&CARGO else "Сверху всё видно. Верни бельё."
				_:return
		"castle":
			if a&COPY:return
			match key:
				"upper":a^=TOP
				"lower":a^=BOTTOM
				"stitch":
					if a&TOP and not a&BOTTOM:a|=COPY
					else:w.notice="Даты не совпали. Убери чистовик." if a&BOTTOM else "У выписки нет номера дела."
				_:return
		"city":
			if key not in ["runner","roll"]:return
			var side:=int(key=="roll")
			if not can_cross(a,side):
				w.notice="Сначала нужен знак Таали." if not a&VISIT else ("На рынке ещё нет тайника." if side==0 else "В замке осталась выписка.")
			else:
				w.progress.erase(CASE)
				w.history[CASE]=[0,"city",side]
				s._resolve(side)
				return
		_:return
	w.progress[CASE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var a:=work(w)
	var k:String=s.g.locals.kind
	r._fit(h,PLACES[k],m.x,m.y+44,580,h.GOLD,h.TITLE,34)
	match k:
		"inn":
			r._paragraph(h,"Таали   ·   "+TAALI,m+Vector2(-277,85),554,132)
			r._paragraph(h,story(s),m+Vector2(-277,223),554,93)
			w.button(h,m,"ask","Знак получен" if a&VISIT else "Взять знак",0,353,368,a&VISIT!=0)
		"market":
			r._paragraph(h,"Воз выдержит восемь пудов. Гонец весит пять. Ему нужно укрытие под тюками.",m+Vector2(-276,80),552,107)
			var mass:=5+int(a&LINEN!=0)*3+int(a&CARGO!=0)*5
			for j in 13:
				h.draw_rect(Rect2(m+Vector2(-252+j*39.,187),Vector2(33,23)),(h.GOLD if j<8 else Color("d45a4e")) if j<mass else Color("274048"))
			r._fit(h,"С гонцом   %d / 8"%mass,m.x,m.y+238,540,h.IVORY,h.BODY,21)
			if not a&PASS:
				w.button(h,m,"sheets","Бельё  +3",-148,285,270,a&LINEN!=0)
				w.button(h,m,"chest","Сундук  +5",148,285,270,a&CARGO!=0)
				w.button(h,m,"hide","Проверить укрытие",0,361,404)
			else:r._fit(h,"Тюки уложены. Воз ждёт у заставы.",m.x,m.y+324,570,r.JADE,h.BODY,22)
		"castle":
			r._paragraph(h,"Писец   ·   В черновике за седьмое число есть пропавшие имена. Найди к ним лист с номером дела за тот же день.",m+Vector2(-275,79),550,116)
			var clue:="Стас вычеркнул чужой номер." if s.field.choice.get(28,-1)==1 else "Края двух листов должны совпасть."
			r._fit(h,clue,m.x,m.y+221,562,r.JADE,h.BODY,20)
			if not a&COPY:
				w.button(h,m,"upper","Дело 8 · 7 мая" if a&TOP else "Без номера · 7 мая",-147,277,282,a&TOP!=0)
				w.button(h,m,"lower","Чистовик · 8 мая" if a&BOTTOM else "Имена · 7 мая",147,277,282,a&BOTTOM==0)
				w.button(h,m,"stitch","Сшить выписку",0,361,373)
			else:r._fit(h,"Печать цела. Пакет можно предъявить.",m.x,m.y+321,562,h.GOLD,h.BODY,22)
		"city":
			r._paragraph(h,"Стас   ·   Если вывезешь гонца, суд останется без списка. Отдашь книгу — парень не сможет выйти под своим именем.",m+Vector2(-280,80),560,147)
			r._fit(h,"Знак Таали" if a&VISIT else "Нужен знак Таали из таверны",m.x,m.y+243,567,h.GOLD,h.BODY,22)
			for j in 2:
				w.button(h,m,["runner","roll"][j],["Вывезти гонца","Отдать реестр"][j],-148 if j==0 else 148,316,272,can_cross(a,j))
	var help:String=w.notice if w.notice!="" else "Закрой книгу, чтобы пойти к следующему месту."
	r._fit(h,help,m.x,m.y+431,595,h.GOLD,h.BODY,20)

class Post extends "res://wild/places/atelier.gd":
	func build(kind:String,result:int)->Mesh:
		rng.seed=1929
		for x in [-.39,.39]:
			box(x,.53,0,.094,1.06,.12,BEAM,WOOD)
			box(x,.13,0,.17,.23,.66,IRON,METAL)
		box(0,.96,0,.96,.11,.21,OAK,WOOD)
		if result==0 or (result<0 and kind=="market"):
			for i in 4:
				var at:=Vector3(-.5+i*.22,.99,-.1)
				rod(at,at+Vector3(.22,.08,.5),.122,WATER_BLUE if i%2 else IVORY,CLOTH,8)
			for x in [-.42,.42]:rod(Vector3(x,.35,0),Vector3(x,1.7,0),.025,BRASS,METAL,6)
			box(0,1.62,0,.88,.19,.05,WATER_BLUE,CLOTH)
		elif result==1 or (result<0 and kind=="castle"):
			box(0,1.31,0,1.03,.89,.08,BEAM,WOOD)
			for i in 3:
				box(-.32+.32*i,1.33,.064,.28,.62,.04,IVORY,CLOTH)
				for j in 4:box(-.32+.32*i,1.51-.095*j,.09,.19,.024,.012,SOOT,STONE)
				jewel(-.32+.32*i,1.13,.10,.047,ROSE,GLASS)
		else:
			for i in 3:
				rod(Vector3(-.38+i*.34,.94,0),Vector3(-.5+i*.34,1.63,.01),.038,BRASS,METAL,7)
				box(-.38+i*.34,1.4,0,.19,.25,.08,WATER_BLUE if i==1 else ROSE,CLOTH)
		return finish()
