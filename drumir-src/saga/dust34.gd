extends RefCounted

# Two independent secondary leads. Reuse the witness ledger, so their
# decisions and the ordinary testimony can be taken in either order.
const ASH=153
const SHARE=157
const TITLE={ASH:"Сито под горном",SHARE:"Семь мест за столом"}
const AFTER={ASH:["Молоток ученика","Склянка для пробы"],SHARE:["Именная доля","Общий выкуп"]}
const RETURN={
	ASH:["Подмастерье обмотал рукоять светлым металлом. Трор впервые позволил ему работать без присмотра.","Зола в склянке потемнела возле Алтаря. Трор велел впредь остужать камень на сукне."],
	SHARE:["На пустом стуле больше нет кошеля. Семья забрала долю под расписку.","Три пленника вернулись с перевала. Один из них теперь разливает здесь вино."]}
const Menu=preload("res://saga/night34.gd")

static func applies(s)->bool:return s.tracing and s.current() in [38,39]

static func flecks(s)->int:
	var k:int=s.field.choice.get(37,-1)
	return 9 if k==0 else 6 if k==1 else 5

static func seats(s)->int:return 1 if s.field.choice.get(38,-1)==0 else 5 if s.field.choice.get(38,-1)==1 else 3

static func act(w,s,cmd:String):
	var k:int=w.key(s)
	var v:int=w.progress.get(k,0)
	w.notice=""
	if k==ASH:
		if cmd=="sift":v|=16
		elif cmd in ["0","1","2","3"]:
			if v&16:v^=1<<int(cmd)
			else:w.notice="Сначала просей золу."
		elif cmd=="pour":
			if v==16+flecks(s):
				Menu.close(w,s,0)
				return
			w.notice="Выбери оба зерна с голубой сердцевиной."
		else:return
	elif k==SHARE:
		if cmd=="name":v|=8
		elif cmd=="fwd":v=(v&8)|((v%8+2)%7)
		elif cmd=="rev":v=(v&8)|((v%8+4)%7)
		elif cmd=="lay":
			if v==8+seats(s):
				Menu.close(w,s,1)
				return
			w.notice="Проверь подпись под перевёрнутой кружкой." if v<8 else "Нужен стул с её зарубкой."
		else:return
	w.progress[k]=v
	s.g.save_game()

static func draw(w,h,s,p:Vector2):
	var k:int=w.key(s)
	var v:int=w.progress.get(k,0)
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,TITLE[k],m.x,m.y+36,590,h.GOLD,h.TITLE,32)
	if k==ASH:
		r._paragraph(h,"Ученик  ·  Жар съел два зуба у моего молотка. Просей золу и найди зёрна с голубой сердцевиной. Всё остальное — окалина.",p+Vector2(32,69),594,102)
		for j in 4:
			var x:=(2*j-3)*69
			var at:=m+Vector2(x,207)
			h.draw_circle(at,26.,Color("734634"))
			if v&16:h.draw_circle(at,14.,Color("55d7ff") if flecks(s)&(1<<j) else Color("ab614a"))
			if v&(1<<j):h.draw_circle(at,31.,h.GOLD,false,4.)
			w.button(h,m,str(j),"I".repeat(j+1),x,282,119,bool(v&(1<<j)))
		w.button(h,m,"sift","Просеять",-143,368,263)
		w.button(h,m,"pour","Собрать",143,368,263,true)
	else:
		r._paragraph(h,"Зена  ·  В седьмой кружке осталась вмятина от зуба. Чья? Прочти имя на донышке, потом передай кошель к нужной зарубке.",p+Vector2(32,68),594,100)
		for i in 7:
			var at:=m+Vector2((i-3)*79,202)
			h.draw_circle(at,24.,h.GOLD if i==v%8 else h.BRASS,false,4.)
			if v>=8 and i==seats(s):h.draw_line(at+Vector2(-11,11),at+Vector2(11,-11),h.HIGHLIGHT,6.)
		w.button(h,m,"name","Имя",-188,282,170)
		w.button(h,m,"fwd","Вперёд 2",0,282,170)
		w.button(h,m,"rev","Назад 3",188,282,170)
		w.button(h,m,"lay","Оставить долю",0,368,369,true)
	var hint:="На дне нацарапано «Крапива»." if k==SHARE and v&8 else ""
	r._fit(h,w.notice if w.notice!="" else hint,m.x,m.y+431,593,h.GOLD,h.BODY,19)

class Exhibit extends "res://wild/places/atelier.gd":
	func build(k:int,side:int)->Mesh:
		rng.seed=k
		for x:float in S:
			for z:float in S:box(x*.533,.416,z*.274,.123,.832,.103,BEAM,WOOD)
		box(0,.859,0,1.381,.126,.81,OAK,WOOD)
		if k==ASH:
			ring(-.14,0,.94,.33,1.111,.42,BRONZE,METAL,12)
			for i in 6:
				var x:=.09*(i-2.5)-.14
				box(x,.974,0,.034,.028,.461,IRON,METAL)
				box(-.14,.977,x+.14,.456,.03,.032,IRON,METAL)
			if side==0:
				rod(Vector3(.243,1.,-.407),Vector3(.566,1.,.413),.057,BRASS,METAL,7)
				box(.316,1.048,-.198,.446,.168,.159,IRON,METAL)
			else:
				band(.473,0,1.,.127,.236,WATER_BLUE if side==1 else SOOT,GLASS,9)
				band(.473,0,1.24,.083,.115,BRASS,METAL,8)
		else:
			box(0,.932,0,1.113,.04,.46,ROSE,CLOTH)
			for i in 7:
				var a:=TAU*i/7.
				var x:=.502*cos(a)
				var z:=.259*sin(a)
				ring(x,z,.955,.084,1.144,.097,BRASS if i==6 else BRONZE,METAL,8)
			if side!=0:
				ring(0,0,.974,.127,1.232,.093,PINE if side==1 else BEAM,CLOTH,8)
				band(0,.0,1.19,.12,.054,BRASS,METAL,6)
		return finish()
