extends RefCounted

# A stroke is saved separately from a finished strip, so leaving the
# forge cannot turn one billet into two. The sixth is never consumed.
const ID:=208
const NAME:="Горн Светлой Головы"
const AFTER:=["Пять клейм мастера","Шестерни Дурина"]
const STORY:=[
	"Ученик нащупал под окалиной пять парных рисок. «Он так же клеймил мне первые щипцы. Смотрел прямо на меня и ни разу не промахнулся».",
	"У вальцов караульный мнёт свою расписку. «Покойник бы сунул руку между валками. А этот оттолкнул меня плечом, лишь бы пальцы остались целы»."]
const TEMP:=[2,0,4,1,3]

static func echo(s)->String:
	var proof:int=s.witness.history[ID][2]
	var item:="В ящике лежит ручная полоса." if proof==0 else "Вместо петель на ящике два ролика."
	if s.traces.get(52)==1:return item+" На крышке личное клеймо."
	if s.traces.get(52)==0:return item+" Ученики знают, кто его вёз."
	return item

static func stage(w)->int:
	var n:int=w.progress.get(ID,0)
	if n in range(32,64) or n in range(96,128):return n
	return 0

static func press_right(s,step:int)->bool:
	return ((step+int(s.traces.get(51)==1))%2)==0

static func act(w,s,k:String):
	var n:=stage(w)
	w.notice=""
	if k=="again":n=0
	elif n==0:
		if k=="hammer":n=32
		elif k=="press":n=96
		else:return
	else:
		var mask:=n&31
		var rolled:=n>=96
		var count:=0
		for i in 5:
			if mask&(1<<i):count+=1
		if k=="stamp":
			if mask==31:
				w.history[ID]=[17,"forge",int(rolled)]
				w.progress.erase(ID)
				s.signal_event("room",17,"forge")
				w.install(s.g.locals)
				s.g.hud.queue_redraw()
				return
			w.notice="Пластин пока меньше десяти."
		elif k=="seal":w.notice="Запас опечатан. За сорванную пломбу Дурина уведут."
		elif rolled and k in ["cw","ccw"]:
			if count<5:
				if (k=="cw")==press_right(s,count):n|=1<<TEMP[count]
				else:w.notice="Лист гнётся. Веди от зубцов к выходу."
		elif not rolled and k in ["0","1","2","3","4"]:
			var bit:=1<<int(k)
			if n&bit:w.notice="Этот слиток уже поделен пополам."
			else:n|=bit
	w.progress[ID]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var n:=stage(w)
	s.reader._fit(h,NAME,m.x,p.y+39,609,h.HIGHLIGHT,h.TITLE,28)
	if n==0:
		var line:="«Мертвец, говорят. Покажи им мои руки в деле». Из шести слитков сделай десять пластин. Один слиток даёт две. Последний под печатью, его ждут в подвале."
		line+=" На пробе Эрика борозды." if s.field.choice.get(51)==0 else " Светлая полоса ведёт вдоль волокна."
		s.reader._paragraph(h,line,p+Vector2(34,74),590,176)
		w.button(h,m,"hammer","Ковать вручную",-149,303,280)
		w.button(h,m,"press","Через вальцы",149,303,280)
		return
	var mask:=n&31
	var steps:=0
	for i in 5:
		if mask&(1<<i):steps+=1
	var words:="Разбей заготовки в любом порядке. Знак на шестой оставь целым."
	if n>=96:words="Первая риска на светлом зубце. Валки обжимают лист навстречу стрелке на другом валу. После каждой полосы меняй ход."
	s.reader._paragraph(h,words,p+Vector2(34,68),590,107)
	for i in 5:
		var at:=m+Vector2(91*(i-2),188)
		var tint:=Color("84b7bb") if mask&(1<<i) else Color("eca458")
		var pieces:=2 if mask&(1<<i) else 1
		for j in pieces:
			h.draw_rect(Rect2(at+Vector2(-32,-17+j*19),Vector2(64,15 if pieces==2 else 34)),tint)
	if n>=96:
		if steps<5:h.words("←" if press_right(s,steps) else "→",m+Vector2(0,197),31,Color("31261f"))
		w.button(h,m,"ccw","Влево",-149,260,276)
		w.button(h,m,"cw","Вправо",149,260,276)
	else:
		for i in 6:w.button(h,m,str(i) if i<5 else "seal",str(i+1) if i<5 else "Запас",(i*2-5)*51,260,97)
	s.reader._fit(h,w.notice if w.notice!="" else "Готово %d из 10 пластин"%(steps*2),m.x,p.y+334,590,h.GOLD,h.BODY,19)
	w.button(h,m,"again","Сменить способ",-149,411,278)
	w.button(h,m,"stamp","Заклеймить",149,411,278,mask==31)

class Stand extends "res://craft24/geometry.gd":
	func build(side:int)->Mesh:
		rng.seed=52208
		for i in [-1,1]:
			for j in [-1,1]:box(i*.631,.305,j*.325,.13,.61,.13,BEAM,WOOD)
		box(0,.633,0,1.62,.13,.91,OAK,WOOD)
		for j in (5 if side==0 else 6):
			var base:=Vector3(.197*j-.68,.753,.05)
			if side==0:
				for k in 2:ashlar(base+U*(.059*k),Vector3(.077,.026,.28),.012,IVORY,METAL)
			else:ashlar(base,Vector3(.079,.056,.275),.021,IRON,METAL)
		if side==1:
			for k in 2:
				var ax:=Vector3(.418,.916+k*.192,.0)
				rod(ax-Z*.428,ax+Z*.428,.091,BRONZE,METAL,12)
				for j in 10:
					var arm:=Vector3(cos(j*TAU/10.),sin(j*TAU/10.),0.)
					rod(ax+Z*.43,ax+Z*.43+arm*.116,.026,BRASS,METAL,5)
		else:
			rod(Vector3(.476,.708,-.224),Vector3(.58,1.262,.232),.04,BEAM,WOOD,8)
			ashlar(Vector3(.56,1.213,.202),Vector3(.184,.082,.098),.039,BRONZE,METAL)
		return finish()
