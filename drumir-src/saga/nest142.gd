extends RefCounted

const ID:=142
const FIT:=284
const CORE:=568
const RIM:=569
const VOICE:="Не гаси сердцевину. Я там увижу только свет, а ты меня уже не услышишь."
const EXIT:=[
	"Приблуда вернулся с обрывком «Шуйфонг». Под дугой остались следы маленьких ладоней.",
	"Вместе со свитком «Шуйфонг» Приблуда вытащил старую детскую рукавицу."
]
const FORGE:=[
	"Серебро схватилось. Обод можно снять, пока внизу ещё есть люди.",
	"Лепестки пружинят. От прикосновения к ободу за стеной звенит чашка."
]
const JOURNAL:=["Ладони на дуге.","Рукавица из-под купола."]
const SEAM:=["Шов держит.","Чашка подаёт сигнал."]

static func echo(s)->String:
	var text:String="Шуйфонг. "+JOURNAL[s.witness.history[CORE][2]]
	if s.witness.history.has(RIM):text+=" "+SEAM[s.witness.history[RIM][2]]
	return text

static func hinge(s)->int:
	# A braced rim can be lifted from the other side. With no smith,
	# the sentry offers to stand on the leg he practised with.
	if s.witness.history.has(RIM):return s.witness.history[RIM][2]
	return s.witness.history.get(s.witness.Crutch.KEY,[18,"house",0])[2]

static func adjust(f,s,a:Array,cmd:String):
	var stage:int=a[1]
	var feed:int=a[2]
	f.notice=""
	match cmd:
		"west142","east142":
			if stage>0:f.notice="Под оболочкой Приблуда. Не трогай отвод."
			else:feed=1 if cmd=="west142" else 2
		"drain142":
			if stage>0:f.notice="Оболочка уже снята."
			elif feed!=hinge(s)+1:
				f.notice="Сердцевина погаснет. Клемма с двумя рисками цела."
			else:stage=1
		"hand142","line142":
			if stage==0:f.notice="Сначала сбрось внешнюю оболочку."
			elif stage==1:
				stage=2 if cmd=="hand142" else 3
				f.notice="Держу за руки. Верни оболочку за спиной." if stage==2 else "Он взялся за линь. Смотай слабину."
			elif stage==3 and cmd=="line142":stage=4
			else:f.notice="Пора закрывать купол."
		"seal142":
			if stage not in [2,4]:f.notice="Линь провис. Подтяни ещё раз." if stage==3 else "Он ещё внутри."
			else:
				var side:=int(stage==4)
				s.witness.history[CORE]=[18,"dungeon",side]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,EXIT[side],"Приблуда")
				return
		_:return
	a[1]=stage
	a[2]=feed
	f.work[FIT]=a
	s.g.locals.sites[f.PLACE].node.mesh=Art.new().dome(-1,stage,feed)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Приблуда под куполом",m.x,m.y+33,576,h.GOLD,h.TITLE,29)
	var words:String=["Подай ток на клемму с двумя рисками. Сбрось только наружный свод.","Дотянись до рук Приблуды или брось линь в глубину гнезда.","Не отпускай его ладони. Замкни свод.","Линь провисает. Потяни ещё раз.","Рукавица зацепилась за крючок. Замкни свод."][a[1]]
	r._paragraph(h,words,p+Vector2(42,59),572,79)
	var at:=m+Vector2(0,169)
	h.draw_arc(at+Vector2(0,16),61,PI,TAU,32,h.BRASS if not a[1] else Color("556563"),5.)
	h.draw_circle(at,13,r.JADE if a[2]==hinge(s)+1 else h.IVORY)
	for j in 2:
		var q:=at+Vector2(181*(2*j-1),0)
		var c:Color=h.GOLD if a[2]==j+1 else h.BRASS.darkened(.5)
		h.draw_line(q,at+Vector2((2*j-1)*20,0),c,5.)
		h.draw_circle(q,22,c)
		for i in (2 if j==hinge(s) else 1):
			var t:=q+Vector2(12*i-(6 if j==hinge(s) else 0),0)
			h.draw_line(t-Vector2(0,12),t+Vector2(0,12),h.IVORY,4.)
	f.btn(h,m,0,2,"west142","Левая клемма",243)
	f.btn(h,m,1,2,"east142","Правая клемма",243)
	f.btn(h,m,0,2,"drain142","Сбросить свод",317)
	f.btn(h,m,1,2,"seal142","Замкнуть",317)
	f.btn(h,m,0,2,"hand142","Дать руку",391)
	f.btn(h,m,1,2,"line142","Тянуть" if a[1]==3 else "Бросить линь",391)
	r._fit(h,f.notice,m.x,m.y+450,589,h.GOLD,h.BODY,19)

# Units of heat use the low two bits. The next bit means that
# the split has been aligned, and the final one is a second fold.
static func work(w,s,cmd:String):
	var n:int=w.progress.get(RIM,0)
	var heat:=n&3
	w.notice=""
	match cmd:
		"bellows142":
			if heat==3:w.notice="Металл уже белый. Остуди его."
			else:n+=1
		"water142":
			if heat>0:n-=1
		"tongs142":
			if heat!=2:w.notice="Гни только на красном жару."
			elif n<4:n=5
			elif n<8:n=9
			else:w.notice="Оба лепестка уже загнуты."
		"silver142","sound142":
			var side:=int(cmd=="sound142")
			if (not side and n==5) or (side and n==8):
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,FORGE[side],"Кузнец")
				return
			w.notice="Нужен один тёплый загиб." if not side else "Охлади два загиба до конца."
		_:return
	w.progress[RIM]=n
	s.g.locals.sites[w.SITE].node.mesh=Art.new().anvil(-1,n)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func smith(w,h,s,p:Vector2):
	var n:int=w.progress.get(RIM,0)
	var r=s.reader
	var m:=p+Vector2(329,0)
	r._fit(h,"Трещина на ободе",m.x,m.y+37,574,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Гни на красном жару. Запаяй один тёплый загиб или остуди два и подвесь чашку для сигнала.",p+Vector2(42,66),575,107)
	var shade:Color=[Color("8da5b3"),h.GOLD,Color("ff6845"),h.IVORY][n&3]
	r._fit(h,["Холодный","Тёплый","Красный","Белый"][n&3]+"   ·   Загибов "+str(n>>2),m.x,m.y+201,555,shade,h.TITLE,25)
	w.button(h,m,"bellows142","Раздуть мехи",-148,257)
	w.button(h,m,"water142","Остудить",148,257)
	w.button(h,m,"tongs142","Согнуть клещами",0,332,480)
	w.button(h,m,"silver142","Залить серебром",-148,407)
	w.button(h,m,"sound142","Подвесить чашку",148,407)
	r._fit(h,w.notice,m.x,m.y+459,572,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func dome(result:int,n:int,feed:int)->Mesh:
		rng.seed=1420
		band(0,0,.03,.484,.17,STONE_GREY,STONE,16)
		band(0,0,.202,.42,.054,BRASS,METAL,16)
		var high:=.76 if result>=0 or n==0 else .19
		for j in 8:
			var dir:=Vector3.RIGHT.rotated(U,j*TAU/8.)
			stem([U*.25+dir*.39,U*(.25+high*.62)+dir*.34,U*(.25+high)+dir*.066],[.035,.029,.022],BRONZE if j%2 else BRASS,METAL,5)
		stone(U*.51,Vector3(.171,.24,.171),Color("74dbca"),GLASS,10,.012)
		for j in 2:
			var x:=.48*(2*j-1)
			rod(Vector3(x*.6,.22,0),Vector3(x,.46,.04),.049,IRON,METAL,7)
			band(x,.04,.45,.086,.10,BRASS if feed==j+1 else IRON,METAL,9)
		if result==1 or n>=3:
			for k in 3:ring(0,0,.26+.042*k,.44,.302+.042*k,.44,IVORY,CLOTH,12)
		if result==0:box(0.,.24,.397,.24,.068,.123,IVORY,CLOTH)
		return finish()

	func anvil(result:int,n:int)->Mesh:
		rng.seed=1421
		band(0,0,.03,.38,.53,BEAM,WOOD,12)
		ring(0,0,.55,.31,.825,.44,IRON,METAL,12)
		band(0,0,.82,.46,.062,IRON,METAL,12)
		var metal:Color=[BRASS,FIRE,ROSE,IVORY][n&3] if result<0 else (IVORY if not result else BRONZE)
		var folds:float=(n>>2) if result<0 else 1+result
		for i in 12:
			var a:=.39+i*.46
			var b:=a+.46
			rod(Vector3(.34*sin(a),.956,.34*cos(a)),Vector3(.34*sin(b),.956,.34*cos(b)),.045,metal,METAL,6)
		for j in int(folds):
			var x:=.145*(1-2*j)
			rod(Vector3(x,.95,.295),Vector3(x*.45,1.15,.22),.05,metal,METAL,6)
		if result==1:
			rod(Vector3(0,1.12,.24),Vector3(0,1.06,.47),.02,BRASS,METAL,6)
			ring(0,.47,.925,.114,1.06,.037,BRASS,METAL,11)
		return finish()
