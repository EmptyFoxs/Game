extends RefCounted

const ID:=101
const CORE:=202
const BELLS:=203
const HUSH:=["Решётка держится на распорке. Мышь вернулась с полосой мела на лапке.","Трос отвёл решётку от стены. Мышь вышла с обрывком караульного шнура."]

static func method(s)->int:
	return s.witness.history.get(s.witness.Arch100.KEY,[17,"dungeon",0])[2]

static func control(f,s,a:Array,cmd:String):
	var trail:bool=f.key(s)==BELLS
	f.notice=""
	match cmd:
		"inspect":
			a[1]=1
		"low","high":
			if a[1]>0:a[1]=2+int(cmd=="high")
			else:f.notice="Сначала проверь, что зажало проход."
		"free":
			if a[1]==2+method(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Мышь отступила от звука." if trail else "Нижняя планка всё ещё зажата."
		_:return
	f.work[f.key(s)]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var trail:bool=f.key(s)==BELLS
	r._fit(h,"Четыре пары глаз" if trail else "Лаз под решёткой",m.x,m.y+42,581,h.GOLD,h.TITLE,31)
	var purpose:="Колокольчики лежат на войлоке. По дрожанию ткани видно, какой из них услышали разведчики." if trail else "Мышь застряла между створкой и стеной. Осмотри угол наклона и воспользуйся креплением, которое Дурин оставил у моста."
	r._paragraph(h,purpose,p+Vector2(44,78),577,104)
	var trail_clue:String=["Дрожит широкий язычок.","Дрожит тонкий крючок."][method(s)]
	var gate_clue:String=["Паз держит поперечную распорку.","Шнур нужно вывести вдоль стены."][method(s)]
	r._fit(h,(trail_clue if trail else gate_clue) if a[1]>0 else "Ещё не осмотрено",m.x,m.y+208,578,h.IVORY,h.BODY,21)
	if trail and a[1]>0:
		var tone:=Color("88cbbc")
		var symbol:=m+Vector2(0,160)
		var broad:=method(s)==0
		var height:=18. if broad else 11.
		var width:=27. if broad else 18.
		h.draw_polyline(PackedVector2Array([
			symbol+Vector2(-width*2,0),symbol+Vector2(-width*.7,0),
			symbol+Vector2(-width*.3,-height),symbol+Vector2(width*.2,height*.54),
			symbol+Vector2(width*.8,-height*.16),symbol+Vector2(width*2,0)
		]),tone,3.,true)
	f.btn(h,m,0,3,"inspect","Проверить отклик" if trail else "Осмотреть паз")
	f.btn(h,m,1,3,"low","Широкий язычок" if trail else "Поставить упор")
	f.btn(h,m,2,3,"high","Тонкий крючок" if trail else "Отвести шнур")
	f.btn(h,m,0,1,"free","Подать сигнал" if trail else "Поднять решётку",362)
	r._fit(h,f.notice,m.x,m.y+426,585,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func stand(trail:bool,done:bool)->Mesh:
		rng.seed=1012+int(trail)
		ashlar(Vector3(0.,.172,.025),Vector3(1.08,.33,.64),.054,STONE_GREY,STONE)
		if trail:
			box(0.,.366,-.04,.89,.07,.48,Color("827e69"),CLOTH)
			for j in 4:
				var x:=-.31+j*.21
				band(x,.03,.42,.117,.127,BRASS,METAL,10)
				jewel(x,.583,.03,.043,IVORY,METAL)
			if done:rod(Vector3(-.31,.54,.09),Vector3(.32,.70,.12),.037,IVORY,CLOTH,8)
		else:
			for x:float in [-.44,.44]:rod(Vector3(x,.25,.03),Vector3(x,1.21,.03),.061,OAK,WOOD,10)
			for j in 4:
				var x:=-.30+.20*j
				rod(Vector3(x,.49 if done else .28,.03),Vector3(x,1.06,.03),.029,IRON,METAL,8)
			rod(Vector3(-.39,1.09,.03),Vector3(.4,1.09,.03),.047,BRASS,METAL,10)
			if done:rod(Vector3(-.49,.33,.30),Vector3(.31,.78,.14),.044,BEAM,WOOD,9)
		return finish()
