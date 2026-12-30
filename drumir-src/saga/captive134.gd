extends RefCounted

const DRIVE:=533
const SHADOW:=537
const TITLES:=["Тиски последнего голема","Окно бордового солнца"]
const DRIVE_END:=[
	"Молот лежит в тисках. Работник поднял пустые ладони, и Василёк наконец перестал пятиться.",
	"Голем повернулся к порталу. На его щите остались три свежие вмятины."
]
const SHADOW_END:=[
	"Василёк поднял руку. Вторая тень осталась на полу вместе с разомкнутым ошейником.",
	"На сургуче проступило клеймо Мастера. Оттиск передали Приблуде у подъёмника."
]
const SIDES:=["слева","справа"]

static func drive_side(s)->int:
	return s.witness.Order133.direction(s)

static func work(w,s,cmd:String):
	var key:int=w.key(s)
	var state:int=w.progress.get(key,0)
	w.notice=""
	if key==DRIVE:
		# The spring catches only while the other jaw holds the load.
		var loaded:=drive_side(s)
		match cmd:
			"left133","right133":
				var jaw:=int(cmd=="right133")
				if jaw==loaded:
					state=0
					w.notice="Пружина сорвалась. Подопри свободную щёку."
				else:state=1
			"release133":
				if state!=1:w.notice="Сначала подопри свободную щёку."
				else:state=2
			"test133":
				if state!=2:w.notice="Ключ зажат. Отведи пружину."
				else:
					w.Night.close(w,s,loaded)
					return
			_:return
	else:
		# The close shutter moves both shadows. The far shutter moves just the copy.
		var near_slot:=state%3
		var far_slot:=int(state/3.)%3
		match cmd:
			"near134":near_slot=(near_slot+1)%3
			"far134":far_slot=(far_slot+1)%3
			"lift134":
				if near_slot!=1:w.notice="Настоящая ладонь должна лечь на среднюю плиту."
				elif (near_slot+far_slot)%3==1:w.notice="Тени совпали. Сдвинь дальнюю створку."
				else:
					w.Night.close(w,s,int((near_slot+far_slot)%3==2))
					return
			_:return
		state=near_slot+3*far_slot
	w.progress[key]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var middle:=p+Vector2(329,0)
	var r=s.reader
	var key:int=w.key(s)
	var state:int=w.progress.get(key,0)
	r._fit(h,TITLES[int(key==SHADOW)],middle.x,middle.y+41,580,h.GOLD,h.TITLE,31)
	if key==DRIVE:
		var side:=drive_side(s)
		var line:String="Череп прижал ключ. Пружина давит "+SIDES[side]+". Подопри свободную щёку, затем отведи пружину."
		r._paragraph(h,line,p+Vector2(44,78),570,98)
		var status:String=["Тиски дрожат","Клин держит","Пружина отведена"][clampi(state,0,2)]
		r._fit(h,status,middle.x,middle.y+197,550,h.IVORY,h.TITLE,28)
		w.button(h,middle,"left133","Клин слева",-145,260,274,state>0 and side==1)
		w.button(h,middle,"right133","Клин справа",145,260,274,state>0 and side==0)
		w.button(h,middle,"release133","Отвести пружину",-145,355,274,state==2)
		w.button(h,middle,"test133","Проверить ключ",145,355,274)
	else:
		var hand:=state%3
		var copy:=(hand+int(state/3.))%3
		var line:="Поставь ладонь на среднюю плиту. Ближняя створка сдвигает обе тени, дальняя — только копию. Отдели её от руки."
		r._paragraph(h,line,p+Vector2(44,72),570,97)
		for i in 3:
			var x:float=middle.x+184*(i-1)
			r._fit(h,["Цепь","Плита","Клеймо"][i],x,middle.y+191,175,h.GOLD,h.BODY,22)
			var label:="Обе тени" if hand==i and copy==i else ("Ладонь" if hand==i else ("Копия" if copy==i else "·"))
			r._fit(h,label,x,middle.y+224,174,h.IVORY,h.TITLE,24)
		w.button(h,middle,"near134","Ближняя",-145,286,274)
		w.button(h,middle,"far134","Дальняя",145,286,274)
		w.button(h,middle,"lift134","Проявить след",0,370,470)
	r._fit(h,w.notice,middle.x,middle.y+437,582,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func exhibit(key:int,outcome:int)->Mesh:
		rng.seed=key
		ashlar(Vector3(0,.17,0),Vector3(.53,.16,.35),.04,STONE_GREY,STONE)
		if key==DRIVE:
			for side in [-1.,1.]:
				box(side*.34,.58,0,.15,.49,.38,IRON,METAL)
				rod(Vector3(0,.54,0),Vector3(side*.58,.54,0),.065,BRASS,METAL,10)
			var tip:=Vector3(.21,.79,.17) if outcome==0 else Vector3(.21,1.38,.17)
			rod(Vector3(-.24,.79,.17),tip,.055,OAK,WOOD,9)
			stone(tip,Vector3(.21,.11,.14),IRON,METAL,10,.02)
			if outcome==1:flag(-.38,1.26,0,.39,.36,ROSE)
		else:
			for x in [-.39,.39]:rod(Vector3(x,.31,0),Vector3(x,1.4,0),.052,BRONZE,METAL,9)
			box(0,1.4,0,.92,.09,.14,BRASS,METAL)
			if outcome!=0:box(-.18,.87,0,.32,1.,.05,ROSE,GLASS)
			if outcome!=1:box(.18,.87,0,.32,1.,.05,Color("685076"),GLASS)
			if outcome==1:jewel(.23,.42,.12,.139,ROSE,METAL)
			else:band(0,.1,.35,.21,.052,BRASS,METAL,16)
		return finish()
