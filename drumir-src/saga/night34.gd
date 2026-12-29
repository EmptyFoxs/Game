extends RefCounted

# The temple rubbing, the military accounts and the market coin never share
# progress. Only the signed entries stay after the party leaves the district.
const PLATE=129
const PURSES=140
const COIN=141
const TITLE={PLATE:"Пластина Дома Ночи",PURSES:"Доли разведчиков",COIN:"Резец менялы"}
const AFTER={PLATE:["Свободная строка","Проводник без имени"],PURSES:["Касса лазарета","Пайки разведчиков"],COIN:["Лавка размена","Ловушка для скупщика"]}
const RETURN={
	PLATE:["Младшая сама принесла хлеб. На этот раз она оставила его у живой сестры.","Ключница отдала грифель мальчику. Имени проводника больше нет даже на обороте."],
	PURSES:["У весов лежит чистый холст. Жалованье раненым выдают прямо на койках.","На крышке три зарубки. Разведчики получили свою долю до того, как обоз ушёл."],
	COIN:["У прилавка опять звенит мелочь. Разведчики покупают хлеб по одной буханке.","Ученик молча указал на телегу. В тюке покупателя нашли мешок серебряной стружки."]
}
const TEETH=[0,2,5,7]
const LETTERS=["Дверь","Оковы","Свеча","Оковы","Свеча","Дверь"]

static func applies(s)->bool:
	return (s.tracing and s.current() in [32,35]) or (s.current()==35 and not s.oath and s.scout==0)

static func first(s)->int:
	# A witness or the way the cells were opened exposes one half of the pair.
	return 0 if s.field.choice.get(18,-1)==0 else 2

static func stencil(s)->int:
	var f:=first(s)
	return (1<<f)|(1<<(5 if f==0 else 4))

static func offset(s)->int:
	return 3 if s.field.choice.get(34,-1)==0 else 5

static func initial(s,k:int)->int:
	if k==PLATE and (s.accounts.evidence.has(32) or s.accounts.told.get(32)==1):return 1<<first(s)
	if k==PURSES:
		# Two nibbles hold bags I and II. III is always the remainder.
		if s.decision==0:return 6+16*4
		if s.decision==1:return 5+16*3
		return 4+16*5 if s.field.choice.get(34,-1)==0 else 7+16*4
	return 0

static func read(w,s,k:int)->int:
	var n:int=w.progress.get(k,initial(s,k))
	if k==PLATE:return n&63
	if k==COIN:return n&15
	if (n&15)+(n>>4)>14:return initial(s,k)
	return n

static func amounts(n:int)->Array:
	return [n&15,n>>4,14-(n&15)-(n>>4)]

static func close(w,s,v:int):
	var k:int=w.key(s)
	w.history[k]=[s.goal()[1],s.detail(),v]
	w.progress.erase(k)
	s.signal_event("room",s.goal()[1],s.detail())
	w.install(s.g.locals)
	s.g.hud.queue_redraw()

static func act(w,s,cmd:String):
	var k:int=w.key(s)
	var n:=read(w,s,k)
	w.notice=""
	match k:
		PLATE:
			if cmd in ["0","1","2","3","4","5"]:n^=1<<int(cmd)
			elif cmd=="lift":
				if n==stencil(s):
					close(w,s,0)
					return
				w.notice="Два одинаковых клейма, по одному с каждой стороны."
			else:return
		COIN:
			if cmd=="turn":n=(n&8)|((n+1)%8)
			elif cmd=="flip":n^=8
			elif cmd=="match":
				if n==8+offset(s):
					close(w,s,1)
					return
				w.notice="Переверни монету. Кромка блестит с изнанки." if n<8 else "Ещё видны двойные зарубки. Поверни монету."
			else:return
		PURSES:
			var a:=amounts(n)
			if cmd in ["01","02","10","12","20","21"]:
				var src:=int(cmd.left(1))
				var dst:=int(cmd.right(1))
				if a[src]>0:
					a[src]-=1
					a[dst]+=1
					n=a[0]+16*a[1]
				else:w.notice="Кошель пуст."
			elif cmd=="pay":
				if a==[6,3,5]:
					close(w,s,0 if s.field.choice.get(34,-1)==0 else 1)
					return
				w.notice="Первый должен весить как два вторых." if a[0]!=2*a[1] else "Третьему положены две лишние монеты."
			else:return
		_:return
	w.progress[k]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var k:int=w.key(s)
	var n:=read(w,s,k)
	var r=s.reader
	var m:=p+Vector2(329,0)
	r._fit(h,TITLE[k],m.x,m.y+39,590,h.GOLD,h.TITLE,33)
	var cue:=""
	match k:
		PLATE:
			var order:="Тогда открыли обе двери. Ищи знак двери." if first(s)==0 else "Дорогу из темницы освещала свеча. Найди её знак."
			r._paragraph(h,"Ключница   ·   "+order+" Приложи уголь к паре клейм и сними оттиск.",m+Vector2(-280,73),560,104)
			for j in 2:
				for i in 3:
					var bit:=i+3*j
					w.button(h,m,str(bit),("◆ " if n&(1<<bit) else "")+LETTERS[bit],(i-1)*191,215+80*j,180,n&(1<<bit)!=0)
			w.button(h,m,"lift","Снять оттиск",0,374,340,true)
			cue="Лицо пластины сверху, оборот снизу."
		COIN:
			r._paragraph(h,"Меняла   ·   Я резал изнутри. Наложи четыре светлых следа резца на медные риски оправы.",m+Vector2(-280,74),560,102)
			var c:=m+Vector2(-143,287)
			h.draw_circle(c,90.,Color("523925") if n<8 else Color("3c535c"))
			h.draw_arc(c,98.,0.,TAU,48,h.BRASS,4.,true)
			for j in TEETH:
				var t:=Vector2.UP.rotated((offset(s)+j)*TAU/8.)
				var u:=Vector2.UP.rotated(((n&7)+(j if n>=8 else -j))*TAU/8.)
				h.draw_line(c+t*94.,c+t*115.,h.GOLD,8.,true)
				h.draw_line(c+u*58.,c+u*87.,h.IVORY,7.,true)
			r._fit(h,"Герб" if n<8 else "Изнанка",c.x,c.y,106,h.IVORY,h.TITLE,24)
			for j in 3:w.button(h,m,["flip","turn","match"][j],["Перевернуть","Повернуть","Сличить"][j],136,208+j*81,268,j==2)
			cue="Совмести все четыре риски на изнанке."
		PURSES:
			var a:=amounts(n)
			r._paragraph(h,"Череп   ·   В первом вдвое больше, чем во втором. В третьем на две монеты больше, чем во втором. Раздели все четырнадцать.",m+Vector2(-283,68),566,98)
			for j in 3:
				var x:=(j-1)*193
				r._fit(h,["I","II","III"][j]+"   ·   "+str(a[j]),m.x+x,m.y+176,178,h.GOLD,h.TITLE,30)
				for row in 2:
					var dst:=(j+1+row)%3
					w.button(h,m,str(j)+str(dst),"В "+["I","II","III"][dst],x,232+row*74,178)
			w.button(h,m,"pay","Выдать доли",0,382,314,true)
			cue="Кнопкой под кошелём отдай одну монету в другой."
	r._fit(h,cue if w.notice=="" else w.notice,m.x,m.y+438,606,r.JADE if w.notice=="" else h.GOLD,h.BODY,20)

class Exhibit extends "res://wild/places/atelier.gd":
	func build(k:int,way:int)->Mesh:
		rng.seed=907+k
		if k==PLATE:
			band(0,0,0,.52,.18,STONE_GREY,STONE,16)
			ring(0,0,.18,.42,.84,.29,SOOT,STONE,12)
			box(0,1.25,0,1.02,.84,.14,BRONZE,METAL)
			for i in 6:
				if way>=0 and i==way+2:continue
				box(0,1.+i*.105,.088,.75,.03,.041,BRASS,METAL)
			for x in S:
				rod(Vector3(x*.49,.8,0),Vector3(x*.49,1.77,0),.045,IVORY,STONE,7)
				jewel(x*.49,1.78,0,.095,WATER_BLUE if way<0 else ROSE,GLASS)
		else:
			for x in S:
				for z in S:box(x*.52,.44,z*.26,.09,.88,.09,BEAM,WOOD)
			box(0,.89,0,1.36,.1,.8,OAK,WOOD)
			if k==COIN:
				rod(Vector3(0,.93,0),Vector3(0,1.81,0),.044,BRASS,METAL,10)
				rod(Vector3(-.5,1.66,0),Vector3(.5,1.66,0),.035,IRON,METAL,8)
				for x in S:
					for y in S:rod(Vector3(x*.49,1.66,0),Vector3(x*.49,1.22,y*.17),.012,IVORY,CLOTH)
					band(x*.49,0,1.19,.2,.05,BRASS,METAL,12)
			else:
				for i in 3:
					var x:=(i-1)*.42
					ring(x,0,.95,.16,1.18,.1,ROSE if i==0 else BEAM,CLOTH,9)
					band(x,0,1.17,.103,.045,BRASS,METAL,10)
					for j in [6,3,5][i] if way>=0 else 1:band(x,.23,.94+j*.026,.069,.022,BRASS,METAL,9)
			if way>=0:flag(-.51,1.32,-.28,.43,.56,PINE if way==0 else ROSE)
		return finish()
