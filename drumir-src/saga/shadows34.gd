extends RefCounted

# An aperture at the temple and a wax die in the bazaar. Each has an
# independent slot in the regular witness ledger. Neither requires an oath.
const TOOTH=177
const WAX=181
const Menu=preload("res://saga/night34.gd")
const TITLE={TOOTH:"Две тени",WAX:"Старая марка"}
const AFTER={TOOTH:["Люлька из травы","Две оправы"],WAX:["Квитанция Трора","Улика на прилавке"]}
const RETURN={
	TOOTH:["Из пустой люльки торчит жёлтое перо. Смотрительница клянётся, что клык вырос на ладонь.","В двух оправах лежат разные слепки. На маленьком виден скол. Птенец уже грызёт решётку."],
	WAX:["Счёт оплачен. На прилавок вернулась вывеска мастерской. Первое кольцо ученика уже продано.","За фальшивую печать больше не берут монет. Теперь меняла проверяет оттиски у всех ворот."]}

static func crest(s)->int:return 1 if s.field.choice.get(44)==1 else 2 if s.field.choice.get(44)==0 else 0
static func aperture(s)->int:return 3 if s.field.choice.get(43,s.traces.get(43,-1))==1 else 2

static func act(w,s,cmd:String):
	var k:int=w.key(s)
	var v:int=w.progress.get(k,0)
	w.notice=""
	if k==TOOTH:
		if cmd=="in":v=maxi(0,v-1)
		elif cmd=="out":v=mini(4,v+1)
		elif cmd=="draw":
			if v==aperture(s):
				Menu.close(w,s,0)
				return
			w.notice="Следы слились." if v<aperture(s) else "Лампа слишком далеко."
		else:return
	else:
		if cmd=="warm":v=0
		elif cmd=="sign":v|=1
		elif cmd in ["0","1","2"]:
			if not v&1:w.notice="Сначала прижми печать Трора."
			elif v&2:w.notice="Разогрей воск, чтобы снять второй слепок."
			elif int(cmd)==crest(s):
				Menu.close(w,s,1)
				return
			else:
				v=3
				w.notice="Половины не сходятся. Разогрей воск."
		else:return
	w.progress[k]=v
	s.g.save_game()

static func _seal(h,c:Vector2,k:int,flip:int):
	h.draw_arc(c,31,0,TAU,24,h.GOLD,3.5,true)
	for i in 3:
		var p:=c+Vector2((i-1)*15*flip,0)
		var r:=17. if k==i else 7.
		h.draw_line(p+Vector2(0,r),p-Vector2(0,r),h.IVORY,4.,true)

static func draw(w,h,s,p:Vector2):
	var k:int=w.key(s)
	var v:int=w.progress.get(k,0)
	var m:=p+Vector2(329,0)
	s.reader._fit(h,TITLE[k],m.x,m.y+40,586,h.GOLD,h.TITLE,33)
	if k==TOOTH:
		s.reader._paragraph(h,"Смотрительница  ·  Одна тень растёт, а вторая боится света. Передвинь лампу. Края теней должны коснуться.",p+Vector2(36,68),581,87)
		var step_n:=aperture(s)
		var a:=m+Vector2(-37+(step_n-v)*17,201)
		var b:=m+Vector2(36,201)
		h.draw_circle(a,45.,Color("498492"))
		h.draw_circle(b,28.,Color("c3955c"))
		h.draw_arc(a,45.,0,TAU,36,h.IVORY,2.,true)
		h.draw_arc(b,28.,0,TAU,30,h.IVORY,2.,true)
		w.button(h,m,"in","Ближе",-144,286,263)
		w.button(h,m,"out","Дальше",144,286,263)
		w.button(h,m,"draw","Обвести контуры",0,364,407,true)
	else:
		s.reader._paragraph(h,"Меняла  ·  Прижми печать Трора к воску. Найди знак, который совпадёт с оттиском в зеркале.",p+Vector2(36,62),581,64)
		if v&1:_seal(h,m+Vector2(0,157),crest(s),-1)
		for n in 3:
			var x:=(n-1)*174
			_seal(h,m+Vector2(x,224),n,1)
			w.button(h,m,str(n),"I".repeat(n+1),x,297,159)
		w.button(h,m,"warm","Разогреть",-144,375,268)
		w.button(h,m,"sign","Прижать",144,375,268,true)
	s.reader._fit(h,w.notice,m.x,m.y+435,585,h.GOLD,h.BODY,20)

class Art extends "res://wild/places/atelier.gd":
	func bench(id:int,result:int)->Mesh:
		rng.seed=152+id
		band(0,0,0,.47,.11,BRONZE,METAL,16)
		ring(0,0,.1,.36,.78,.17,IRON,METAL,12)
		band(0,0,.78,.59,.092,OAK,WOOD,16)
		if id==TOOTH:
			for s in S:
				rod(Vector3(s*.4,.86,0),Vector3(s*.31,1.19,0),.082,BRASS,METAL,8,.042)
				jewel(s*.31,1.19,0,.11,FIRE if s>0 else WATER_BLUE,LIGHT)
			for n in (2 if result==1 else 1):
				var x:float=.1*n
				rod(Vector3(x,.87,0),Vector3(x-.08,1.23,0),.071,IVORY,STONE,8,.019)
				if result==0:band(x,0,.9,.2,.11,PINE,CLOTH,14)
		else:
			for n in 3:
				var x:float=(n-1)*.29
				band(x,0,.87,.122,.09,(WATER_BLUE if result==0 else ROSE) if n==1 else IVORY,STONE,12)
			rod(Vector3(-.22,.93,-.36),Vector3(.24,1.29,-.36),.051,BEAM,WOOD,8)
			jewel(.24,1.28,-.36,.147,BRASS)
		return finish()
