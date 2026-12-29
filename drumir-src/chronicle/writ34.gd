extends "res://chronicle/forest34.gd"
const OFFER="К смотрителю"
const INTRO="Найти копию договора и выслушать добровольца"
enum {SEARCH=1,SEAL,ROLL,READ,END}
const PATHS=["У смотрителя","По Камню Душ","Знак Ветеранов","","Свой приём"]
func reset():
	data={"aid":0,"found":0,"row":0}
	stage=0
	note=""
	drift=0.
	held=false
func marker()->String:
	if stage==SEAL and data.aid in [1,2]:return "witness32" if data.aid==1 else "witness35"
	return "passage34"
func opening(_t)->int:return SEARCH
func eligible(t,k:int)->bool:
	match k:
		0:return true
		1:return t.g.retinue.active>=0 and t.g.souls17.levels.max()>0
		2:return t.g.saga.bond()==1
		4:return t.g.paths.active()>=0
	return false
func validate(t):
	data.found=clampi(data.found,0,1)
	data.row=clampi(data.row,0,6)
	if data.aid not in [0,1,2,4] or (not data.found and not eligible(t,data.aid)):
		data.aid=0
		stage=SEARCH
	if stage==END or (stage>=ROLL and not data.found):stage=SEARCH
func title(_t)->String:return ["","Кто хранит копию?",PATHS[data.aid],"Кто в силах прийти?","Первое слово","Договор на виду"][stage]
func hint()->String:return "След ведёт к заставе." if marker()!="passage34" else "Смотритель ждёт у монет. Ищи копию и с пустыми скамьями."
func coda(t)->Array:return ["Смотритель разворачивает копию." if not t.choice(34) else "Доброволец сам читает договор.","«Если скамьи пусты, я расскажу,","на что согласилась сама. Чужого","имени прошу не писать»."]
func speak(t):say(t,int(stage==END))
func _open(t):
	if not eligible(t,data.aid):
		t.mines.start(t,SEARCH)
		return
	data.found=1
	t.name27.assistance=data.aid
	t.mines.start(t,ROLL)
func press(t,key:String):
	match stage:
		SEARCH:
			if key in ["way0","way1","way2","way4"] and eligible(t,key.right(1).to_int()):
				data.aid=key.right(1).to_int()
				t.mines.start(t,SEAL)
		SEAL:
			if key=="back":t.mines.start(t,SEARCH)
			elif data.aid!=4 and key in ["pick0","pick1","pick2"]:
				if key.right(1).to_int()==[2,0,1][data.aid]:_open(t)
				else:note="Подменённый лист. Проверь знак."
		ROLL:
			var k:int=data.row
			if key in ["prev","next"]:
				data.row=posmod(k+(1 if key=="next" else -1),7)
				note=""
			elif key=="invite" and t.name27.available(t)&(1<<k):
				t.name27.called|=1<<k
				note=t.name27.testimony(t,k)
				t.name27.say(t,note,t.name27.PEOPLE[k])
				site(t).get_node("Badge"+str(k)).show()
			elif key=="assemble":t.mines.start(t,READ)
		READ:
			if key=="return":t.mines.start(t,ROLL)
			if key in ["copy","speak"]:decide(t,int(key=="speak"))
func can_drag()->bool:return stage==SEAL and data.aid==4
func handle()->Vector3:return Vector3(-.698,1.075,.384)
func goal()->Vector3:return Vector3(.73,1.075,.384)
func complete_drag(t):_open(t)
func pick(k:int)->Vector3:return Vector3((k-1)*.924,1.068,.271)
func _chairs(t,n):
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	for k in 7:
		var x:float=(k-3)*.441
		p.box(x,.53,.533,.413,.071,.568,p.BEAM,p.WOOD)
		p.box(x,.78,.287,.383,.557,.071,p.OAK,p.WOOD)
		for v in [-1,1]:p.band(x+v*.147,.493,.015,.048,.52,p.BEAM,p.WOOD,8)
		var q:=Pieces.new()
		q._hoop(Vector3(x,.866,.346),.106,.025,.035,q.BRASS)
		q.jewel(x,.871,.351,.073,q.PALE,q.GLASS)
		tool.part(n,q,"Badge"+str(k)).visible=bool(t.name27.called&t.name27.available(t)&(1<<k))
	p.box(0,1.507,-.218,1.453,.712,.052,p.CHALK,p.CLOTH)
	for i in 7:p.box(-.108,1.758-i*.083,-.18,.983+.083*cos(i),.021,.012,p.BEAM,p.WOOD)
	for x in [-.765,.765]:p.band(x,-.227,.02,.039,1.938,p.BRONZE,p.METAL,9)
	tool.part(n,p,"Writ")
func setup(t,n):
	if stage in [ROLL,READ]:_chairs(t,n)
	elif stage==SEARCH:
		speaker(n,"gravekeeper","Keeper",Vector3(-.872,.04,.118),.522)
		iva(n,Vector3(.854,.0,.098))
	else:
		var p:=Pieces.new()
		p.box(0,1.127,0,2.762,1.563,.284,p.OAK,p.WOOD)
		if can_drag():
			p.rod(Vector3(-1.13,1.075,.294),Vector3(1.13,1.075,.294),.067,p.IRON,p.METAL)
			var q:=Pieces.new()
			q._hoop(Vector3.ZERO,.174,.051,.029,q.BRASS,22)
			t.weigh.scenery.part(n,q,"Gift",handle())
		else:
			for k in 3:
				var at:=pick(k)
				p._hoop(at,.352,.042,.032,p.BRASS,16)
				for j in [2,3,1][k]:p.jewel(at.x+.149*(j-.5*([2,3,1][k]-1)),1.068,.292,.065,p.PALE,p.LIGHT)
		t.weigh.scenery.part(n,p,"Safe")
func outcome(t,n):
	_chairs(t,n)
	speaker(n,"courier" if t.choice(34) else "gravekeeper","Reader",Vector3(1.184,.043,-.172),-.383)
func camera(_t)->Array:return [Vector3(.0,1.026,.083),Vector3(.0,.398,1.),7.879]
func controls(t,h,c:Vector2,w:float):
	match stage:
		SEARCH:
			caption(t,h,c,w,0)
			for k in [0,1,2,4]:
				var pos:=c+Vector2((1 if k in [1,4] else -1)*w*.25,137 if k<2 else 221)
				if eligible(t,k):h.button("mines34_way"+str(k),PATHS[k],pos,w*.5-8,false,62)
				else:t.journal.fit(h,PATHS[k]+" · закрыто",pos,18,w*.5-9,h.BLUE,h.BODY)
		SEAL:
			t.journal.fit(h,["У подлинника одна печать.","Спутник слышит два отклика.","У Ветеранов три знака.","","Вытяни засов вправо."][data.aid],c,21,w,h.IVORY,h.BODY)
			if can_drag():guides(t,h,c,w)
			else:
				for i in 3:interact(h,"pick"+str(i),point(t,pick(i)),46.)
				info(t,h,c,w,94)
				h.button("mines34_back","Другой путь",c+Vector2(0,224),w,false,59)
		ROLL:
			var k:int=data.row
			t.journal.fit(h,t.name27.PEOPLE[k],c+Vector2(0,-113),23,w,h.GOLD,h.BODY)
			info(t,h,c,w,-31)
			pair(h,c,w,58,["prev","next"],["Назад","Далее"])
			if t.name27.available(t)&(1<<k):h.button("mines34_invite","Повторить вызов" if t.name27.called&(1<<k) else "Вызвать",c+Vector2(0,143),w,false,58)
			else:t.journal.fit(h,"Не сможет прийти",c+Vector2(0,143),20,w,h.BLUE,h.BODY)
			h.button("mines34_assemble","Развернуть договор",c+Vector2(0,227),w,true,63)
		READ:
			t.journal._lines(h,["«Тогда я не умел читать. Теперь","я сам хочу прочесть, что там","написано». Кто начнёт?"],c+Vector2(0,-111),w,20)
			h.button("mines34_return","Проверить скамьи",c+Vector2(0,163),w,false,54)
			pair(h,c,w,239,["copy","speak"],["Смотрителю","Добровольцу"])
