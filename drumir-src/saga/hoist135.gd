extends RefCounted

const ID:=135
const DRIVE:=540
const OIL:=541
const PLEDGE:=542
const KEYS:=[DRIVE,OIL,PLEDGE]
const TITLES:=["Тяга заслонки","Масло из породы","Малыш у мехов","Подпольный привод"]
const AFTER:=[
	"Заслонка встала на ближний палец. Выбило сажу из трубы, и на скобе проступило клеймо Мастера.",
	"На дальнем пальце тяга пошла плавно. За решёткой Дроид нашёл звено с клеймом Мастера."
]
const HELP:=[
	"Малыш дунул в горн. Из шахты ответили кашлем. Приблуда бросился к трубе.",
	"Привод сдвинул плиту. Подвал наполнился сквозняком, за стеной застучали кулаками."
]
const SUPPLY:=[
	"Клеть снова на ходу. Шахтёры принесли к Святому Кругу пустые носилки.",
	"Дроид-Мастер согнул локоть и положил перед Кругом меч вместо хозяина."
]

static func pin(s)->int:
	return s.witness.history.get(s.witness.Captive.SHADOW,[30,"castle",0])[2]

static func title(s,k:int)->String:
	return TITLES[2+s.promise(ID)] if k==PLEDGE else TITLES[k-DRIVE]

static func result(k:int,n:int)->String:
	return (AFTER if k==DRIVE else (HELP if k==PLEDGE else SUPPLY))[n]

static func work(w,s,cmd:String):
	var k:int=w.key(s)
	var n:int=w.progress.get(k,0)
	w.notice=""
	if k==OIL:
		# Two measures of oil over one measure of water and sediment.
		# Drain from below, collect from above. A new sample is always available.
		match cmd:
			"stand135":n=1
			"drain135":
				if n==1:n=2
				elif n>=2:
					n=0
					w.notice="Масло ушло в сток. Набери новую пробу."
				else:w.notice="Дай воде и маслу разделиться."
			"fill135":
				if n==2:
					w.Night.close(w,s,0)
					return
				w.notice="В масле вода. Она замёрзнет на оси."
			_:return
	elif k==DRIVE:
		# Both pin holes fit. The wrong throw jams at the end of travel.
		match cmd:
			"jack135":n=1
			"short135","long135":
				if n==0:w.notice="Сперва прими вес заслонки на домкрат."
				else:n=2+int(cmd=="long135")
			"lower135":
				if n<2:w.notice="Вставь палец, иначе заслонка упадёт."
				elif n-2!=pin(s):
					n=1
					w.notice="Тягу закусило. Переставь палец под нагрузкой домкрата."
				else:
					w.Night.close(w,s,n-2)
					return
			_:return
	else:
		var side:int=s.promise(ID)
		# The small droid needs two short strokes. The old flywheel has
		# to be turned against the ratchet before engaging the clutch.
		if cmd=="engage135":
			if n==2:
				w.Night.close(w,s,side)
				return
			w.notice="Не хватает хода."
		elif cmd in ["push135","pull135"]:
			if cmd=="pull135" and side==1:n=1
			elif cmd=="push135" and (side==0 or n==1):n=mini(2,n+1)
			else:
				n=0
				w.notice="Механизм вернулся в исходное положение."
		else:return
	w.progress[k]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var k:int=w.key(s)
	var n:int=clampi(w.progress.get(k,0),0,3 if k==DRIVE else 2)
	var r=s.reader
	var note:String
	var state:String
	r._fit(h,title(s,k),m.x,m.y+42,570,h.GOLD,h.TITLE,30)
	if k==DRIVE:
		note="Приблуда подносит к тяге "+("слепок клейма. Царапина у дальнего отверстия." if pin(s) else "обломок звена. На ближнем отверстии свежая потёртость.")
		if not w.history.has(w.Captive.SHADOW):note="Приблуда счищает сажу. Только ближнее отверстие блестит от трения. Подними заслонку и подбери ход тяги."
		state=["Заслонка давит на ось","Вес держит домкрат","Палец в ближнем гнезде","Палец в дальнем гнезде"][n]
		w.button(h,m,"jack135","Поднять",-145,267,274,n>0)
		w.button(h,m,"lower135","Опустить",145,267,274)
		w.button(h,m,"short135","Ближнее",-145,352,274,n==2)
		w.button(h,m,"long135","Дальнее",145,352,274,n==3)
	elif k==OIL:
		note="У торговца есть мутная проба из шахты и отстойник. Нижний кран выпускает за раз одну меру. Забери чистое масло."
		state=["Три меры мути","Снизу вода · сверху две меры масла","Две меры чистого масла"][n]
		w.button(h,m,"stand135","Отстоять пробу",-145,267,274,n==1)
		w.button(h,m,"drain135","Слить меру",145,267,274,n==2)
		w.button(h,m,"fill135","Наполнить маслёнку",0,352,480)
	else:
		var house:bool=s.promise(ID)==0
		note="Малыш не достаёт до рукояти. Два коротких нажатия на мехи поднимут его до рычага." if house else "Храповик держит маховик. Потяни его к себе, затем толкни от себя, чтобы ввести зуб в паз."
		state=(["Мехи пусты","Мехи наполовину полны","Малыш у рычага"] if house else ["Вал заперт","Стопор отошёл","Зуб в пазу"])[n]
		w.button(h,m,"push135","Нажать" if house else "Толкнуть",-145,267,274)
		w.button(h,m,"pull135","Стравить" if house else "Потянуть",145,267,274)
		w.button(h,m,"engage135","Подать знак" if house else "Включить муфту",0,352,480)
	r._paragraph(h,note,p+Vector2(46,77),566,102)
	r._fit(h,state,m.x,m.y+207,566,h.IVORY,h.TITLE,24)
	r._fit(h,w.notice,m.x,m.y+432,585,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func build(k:int,n:int,house:bool)->Mesh:
		rng.seed=k
		box(0,.19,0,1.08,.38,.62,BEAM,WOOD)
		if k==OIL:
			for j in 2:
				var x:float=-.25+.5*j
				var tall:float=.55 if n<0 or j==n else .21
				band(x,0,.38+tall*.5,.18,tall,BRONZE if j else WATER_BLUE,METAL,16)
				band(x,0,.38+tall,.2,.05,BRASS,METAL,16)
				rod(Vector3(x,.5,.15),Vector3(x,.5,.38),.04,IRON,METAL,8)
		elif k==PLEDGE and house:
			for j in 4:band(0,0,.45+j*(.075 if n<0 else .15),.34,.084,ROSE if j%2 else OAK,WOOD,12)
			jewel(0,.85 if n<0 else 1.16,0,.165,BRASS)
		else:
			for x in [-.4,.4]:box(x,.92,0,.1,1.1,.14,IRON,METAL)
			var y:=.64 if n<0 else 1.16
			for j in 3:box(0,y-.11*j,.05,.74,.1,.13,OAK,WOOD)
			rod(Vector3(-.46,1.38,0),Vector3(.46,1.38,0),.08,BRASS,METAL,12)
			rod(Vector3(-.28,1.38,.14),Vector3(.22,y,.14),.055,IRON,METAL,8)
			jewel(.22,y,.17,.092,BRASS)
			if n>=0:box(.4 if n else -.4,1.23,0,.23,.32,.17,ROSE if n else PINE,CLOTH)
		return finish()
