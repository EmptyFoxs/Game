extends RefCounted

# 044 and 045. Use the world controller for the two gates. A dodge has
# to cross the opening, a guard has to face the reflector on each cheek.
# No short input window. The charge can also be changed or abandoned.
const Menu=preload("res://saga/watch16.gd")
const TEETH=[Vector2(-15,10),Vector2(-12,-14),Vector2(15,-9)]
const LODE=[Vector2(14,10),Vector2(13,-12),Vector2(-14,12)]
const PASS=["След птенца","Узкая челюсть","Глаза матери"]
const MILL=["Мехи Трора","Метеоритный тигель","Серебряный ручей"]
const TITLES={44:["Ход для маленьких","Зеркальная арка"],45:["Оправа с синей жилкой","Кольцо без шва"]}
const LORE={
	44:["Зена опустилась на колени. Внизу, где уместится только птенец, чешуя оказалась тёплой. Мы оставили лаз открытым.","Два блика сошлись на камне. Врата узнали взгляд матери. Уходя, Зена закрепила зеркало на рост птенца."],
	45:["Трор оставил в серебре синюю жилку звёздного железа. Теперь Лун увидит, где заканчивается первое имя.","Мелкое зерно сомкнулось вокруг воска. С виду шва нет, но капля воды разделит оправу на две части. Лун поймёт."]}
var mode:=-1
var armed:=false
var amount:=0
var pool:=0
var finished:=false
var crossed:=false

func reset():
	mode=-1
	armed=false
	amount=0
	pool=0
	finished=false
	crossed=false

func write(cfg):
	cfg.set_value("saga","fang34",[mode,armed,amount,pool,finished])

func read_save(s,cfg):
	reset()
	if s.current() not in [44,45] or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","fang34",[])
	if not a is Array or a.size()!=5 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is bool or not a[2] is int or not a[3] is int or not a[4] is bool:return
	mode=a[0]
	if s.current()==44:
		if not s.field.bits&(2<<mode):return
		armed=a[1]
		if armed and mode==1 and a[2] in [0,1,2]:amount=a[2]
		finished=a[4] and armed and (mode==0 or amount==2)
	else:
		if a[2] not in range(6) or a[3] not in range(4):return
		amount=a[2]
		pool=a[3]
		finished=bool(s.field.bits&(2<<mode)) and a[4] and solved(s)

func echo(s,i:int)->String:
	if i==44:
		var text:="В холсте целый коготь. Зена нашла лаз слева." if s.field.choice[43]==0 else "Коготь в запечатанной колбе. Справа нет следов яда."
		return text+(" Сплав выдержал." if s.traces.get(43)==1 else "")
	if i==45:
		var word:="Трор принёс песок из лаза." if s.field.choice[44]==0 else "Трор снял с зеркала стружку."
		return word+(" На манжете нитка." if s.deeds.get(44)==0 else " На ладони блик.")
	return ("Лун подносит к свету синюю жилку." if s.field.choice[45]==0 else "Лун смачивает кольцо водой.")+(" Воск краденый." if s.traces.get(45)==1 else "")

func install(f,w,k:Vector2i,i:int):
	var c:Vector2=w.center(f.PLACES[i])
	for j in 3:
		for n in 227:
			var p:Vector2=c+f.MARKS[i][j]+Vector2.from_angle(2.39996*n)*sqrt(float(n))*.47
			if w.cell(p)!=k or not w.valid(p,.72) or not w.data.land(p):continue
			var clear:=true
			if i==44 and j==1:
				for signum in [-1.,1.]:
					for m in range(1,6):
						var pt:=p+Vector2(signum*.72*m,.0)
						if not w.data.land(pt) or not w.valid(pt,.63) or w.cell(pt)!=k:
							clear=false
							break
			if not clear:continue
			for item in w.objs.values():
				if item.pos.distance_squared_to(p)<10.24:
					clear=false
					break
			if not clear:continue
			w.spawn_site(k,{"key":f.id(i,j),"chapter":i,"mark":j,"kind":"kirill34","title":f.WORDS[i][j],"pos":p})
			break

func begin(s):
	if s.g.locals.active:s._locate()
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),4.)

func goal(s)->int:return 0 if mode<0 or (s.current()==44 and finished) else mode+1

func route(l)->String:
	if l.g.in_city:return "gate"
	var forge:bool=l.g.saga.current()==45 and finished
	if l.w.active:return "door" if forge else "forest34"
	if l.annex:return "backdoor"
	if forge and l.region==11:
		if l.kind=="city":return "forge"
		if l.kind=="forge":return "witness34"
	return "exit"

func sign44(s)->int:return 1 if s.field.choice.get(43,s.traces.get(43,-1))==1 else -1
func direction(s)->int:return sign44(s)*(-1 if amount==1 else 1)
func edge(s)->String:return "левый" if direction(s)<0 else "правый"

func hint(s)->String:
	if s.current()==44:
		if mode<0:return "Зена  ·  след птенца у ворот"
		if finished:return "Зена  ·  вернись к следу"
		if not armed:return PASS[1+mode]
		if s.g.stable.is_mounted():return "Спешься у круга"
		if mode==0:return "Перекат в "+edge(s)+" проход"
		return "Щит на "+edge(s)+" глаз  ·  %d/2"%amount
	if finished:return "Серебро  ·  отнеси металл к горну"
	return MILL[mode+1]

func say(s)->String:
	if s.current()==44:
		if finished:return "Зена  ·  Я искала следы когтей, а нашла царапины с изнанки. Он сам пытался открыть дверь. Отпусти засов."
		if mode<0:return "Зена  ·  На камне две тени. Откроем лаз, чтобы он выбрался сам? Или покажем ему глаза матери в щите?"
		if mode==0:return "Зена  ·  Встань в круг. Держи стик и сделай перекат в "+edge(s)+" проход у золотых клыков. Рывок приподнимет защёлку."
		return "Зена  ·  Из круга направь стик на "+edge(s)+" глаз. Подними щит. После первого глаза прикрой второй."
	if finished:return "Трор  ·  В кузнице найди закалочный горн. Металл не остынет в моём горшке. По дороге проверь воск на рынке."
	if mode<0:return "Трор  ·  В железе Бомбы есть синяя жила. Вплавим в оправу, чтобы имена не слились? Или отмоем чистое зерно в ручье?"
	if mode==0:return "Трор  ·  Железо треснет от жара. Выведи каплю к золотому зубцу. Каждый уголь вытесняет одну часть серебра."
	return "Трор  ·  Нужны четыре меры в большом ковше. Малый вмещает три. Переливай до края, чтобы смыть песок."

func _leave(s):
	s.field.note=""
	s.g.panel("")
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),4.)
	s.g.save_game()

func tick(s):
	if not armed or finished or mode<0:return
	var g=s.g
	var w=g.wild
	var key:String=s.field.id(44,mode+1)
	if not w.objs.has(key) or g.hp<=0 or w.sail() or w.danger() or g.stable.is_mounted():
		crossed=false
		return
	var anchor:Vector2=w.objs[key].pos
	var d:Vector2=w.pos()-anchor
	if mode==0:
		if g.state!="dodge":
			crossed=false
			return
		if d.length_squared()<=1.3 and g.face.x*sign44(s)>.72:crossed=true
		if not crossed or absf(d.y)>1.32 or d.x*sign44(s)<1.86:return
		finished=true
	else:
		if g.state!="block" or d.length_squared()>1.69 or g.face.x*direction(s)<.65:return
		if g.phase<.1:return
		amount+=1
		finished=amount==2
	g.ring(anchor,1.55,Color("ffce71"),.63)
	g.sound.play("rune")
	w.refresh()
	g.note(hint(s),4.)
	g.save_game()

func temp(s)->int:return 3 if s.field.choice.get(44)==1 else 2
func solved(s)->bool:return amount==(temp(s) if mode==0 else 4)

func act(s,key:String):
	var f=s.field
	var g=s.g
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle":
		f.reset()
		s._locate()
		if g.wild.active:g.wild.refresh()
		g.save_game()
		return
	if not g.wild.active or g.wild.danger() or g.hp<=0:return
	var j:int=f.nearby(s)
	if j<0 or not f.bits&(1<<j):return
	f.note=""
	if j==0:
		if s.current()==44 and finished and key=="open":
			f.choice[44]=mode
			f.reset()
			s.plaza.stages.erase(44)
			s.signal_event("landmark",2,"")
			s._complete()
			g.wild.refresh()
			return
		if not finished and key in ["left","right"]:
			mode=int(key=="right")
			armed=false
			crossed=false
			amount=0
			pool=0
			if s.current()==45:
				if mode==1 and s.traces.get(44)==0:amount=5
				if mode==0 and s.traces.get(43)==1:amount=1
			_leave(s)
		return
	if j!=goal(s) or finished:return
	if s.current()==44 and key=="arm":
		armed=true
		_leave(s)
		return
	if s.current()!=45:return
	if key=="melt":
		if solved(s):
			finished=true
			_leave(s)
			return
		f.note="Не та доля металла. Проверь отметку."
	elif mode==0:
		if key=="ore":amount=mini(5,amount+2)
		elif key=="coal":amount=maxi(0,amount-1)
	elif key=="fill":amount=5
	elif key=="empty":pool=0
	elif key=="pour":
		var volume:=mini(amount,3-pool)
		amount-=volume
		pool+=volume
	g.wild.refresh()
	g.save_game()

func visible(s,item:Dictionary,done:int)->bool:
	var i:int=item.chapter
	var j:int=item.mark
	var picked:=done if done>=0 else mode
	if j!=0 and j!=picked+1:return false
	var end:bool=done>=0 or finished
	var v:=0 if done>=0 else amount
	var stamp:=hash([picked,v,pool if done<0 else 0,end,armed and done<0])
	if item.get("revision",-1)==stamp:return true
	item.revision=stamp
	item.title=TITLES[i][done] if done>=0 else s.field.WORDS[i][j]
	var root:Node3D=item.node
	var node=root.get_node_or_null("Gates")
	if not node:
		node=MeshInstance3D.new()
		node.name="Gates"
		root.add_child(node)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=s.g.wild.places._material
	node.mesh=Art.new().build(i,j,picked,v,pool if done<0 else 0,end,sign44(s))
	if j==0 and not root.has_node("Lookout"):
		var npc=s.g.wild.Npc.new()
		npc.name="Lookout"
		root.add_child(npc)
		npc.setup("guard" if i==44 else "smith")
		npc.position=Vector3(1.2,0,.42)
		npc.rotation.y=-1.26
		npc.walking(false)
	return true

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var i:int=s.current()
	if i==45 and finished and s.witness.here(s):
		s.witness.draw(h,s,p)
		return
	var f=s.field
	var j:int=f.nearby(s)
	var text:=say(s)
	var clue:=""
	if i==45 and finished:
		clue="Крепость Серебро · кузница · закалочный горн"
	elif j<0 or not f.bits&(1<<j):
		text="Найди след птенца за стенами Костяной крепости. Зена стоит у двух изогнутых бивней. У храма можно исследовать маленький клык." if i==44 and mode<0 else "Трор развёл походный горн перед входом в Серебро. Осмотри его мехи, потом проверь обломок воска на рынке." if i==45 and mode<0 else text
		clue=s.g.locals.saga_hint()
	elif s.g.wild.danger():text="Сначала оторвись от врагов."
	elif j==0:
		if finished:Menu.button(h,m,"open","Поднять засов",0,425)
		else:
			if mode>=0:text="Можно поменять способ. Прежняя работа начнётся сначала."
			Menu.button(h,m,"left","Открыть лаз" if i==44 else "Синяя жила",-149,282)
			Menu.button(h,m,"right","Показать глаза" if i==44 else "Чистое зерно",149,282)
	elif i==44:
		if finished:text="Проход свободен. Возвращайся к Зене."
		else:
			clue=("Перекат" if mode==0 else "Щит")+"  ·  "+("←  влево" if direction(s)<0 else "вправо  →")
			Menu.button(h,m,"arm","Встать у защёлки" if mode==0 else "Поднять зеркало",0,394)
	elif mode==1:
		for bowl in 2:
			var n:int=[amount,pool][bowl]
			var size:int=[5,3][bowl]
			var c:=m+Vector2(-145 if bowl==0 else 145,184)
			for t in size:
				h.draw_circle(c+Vector2((t-.5*(size-1))*32,0),13,h.GOLD if t<n else Color("455964"))
			h.words("%d / %d"%[n,size],c+Vector2(0,32),22,h.IVORY)
		Menu.button(h,m,"fill","Полный 5",-199,187,269)
		Menu.button(h,m,"pour","В малый",0,187,269)
		Menu.button(h,m,"empty","Вылить 3",199,187,269)
		Menu.button(h,m,"melt","Собрать",187,211,411)
	elif mode==0:
		for t in 6:
			var c:=m+Vector2((2*t-5)*39,194)
			h.draw_circle(c,24,h.GOLD if t==temp(s) else Color("455964"))
			if amount==t:h.draw_circle(c,16,Color("41cfe8"))
			h.words(str(t),c,19,Color("121216") if t==temp(s) or t==amount else h.IVORY)
		Menu.button(h,m,"ore","Серебро +2",-149,280,270)
		Menu.button(h,m,"coal","Уголь −1",149,280,270)
		Menu.button(h,m,"melt","Вплавить",187,211,411)
	s.reader._fit(h,hint(s),m.x,m.y+37,584,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(36,64),586,108)
	if f.note!="":s.reader._fit(h,f.note,m.x,m.y+343,575,h.GOLD,h.BODY,20)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+207,585,s.reader.JADE,h.BODY,22)
	Menu.button(h,m,"resume","К герою",-204,177,411,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-19,165,411)
	if not (i==45 and j>0 and not finished and mode>=0 and f.bits&(1<<j)):
		Menu.button(h,m,"battle","Обычный путь",187,213,411,false)

class Art extends "res://wild/places/atelier.gd":
	func curve(a:Vector3,b:Vector3,c:Vector3,r:float):
		var p:=a
		for n in 10:
			var t:float=(n+1)*.1
			var next:=a.lerp(b,t).lerp(b.lerp(c,t),t)
			rod(p,next,r*(1.-t+.1),BRASS if n in [1,3] else IVORY,STONE,9,r*(1.-t))
			p=next

	func eye(d:float,on:bool):
		var x:=d*1.52
		rod(Vector3(x,.05,0),Vector3(x,1.19,0),.22,IRON,METAL,10,.12)
		band(x,0.,.87,.21,.12,BRASS,METAL)
		var prev:=Vector3(x+.4,1.38,0)
		for n in range(1,19):
			var v:=n*TAU/18.
			var next:=Vector3(x+.4*cos(v),1.38+.32*sin(v),0)
			rod(prev,next,.048,BRASS,METAL,6)
			prev=next
		jewel(x,1.38,0,.28,WATER_BLUE if on else STONE_GREY,GLASS)
		jewel(x,1.38,.2,.136,FIRE if on else DARK,LIGHT if on else STONE)
		curve(Vector3(x,1.16,-.19),Vector3(x+d*.63,1.89,-.31),Vector3(x+d*.24,2.24,.03),.137)

	func build(i:int,j:int,route:int,value:int,small:int,done:bool,side:int)->Mesh:
		rng.seed=137+i*3+j
		var shade:=WATER_BLUE if route==0 else ROSE
		if i==44:
			band(0,0,.035,1.07,.036,BRONZE,METAL,24)
			band(0,0,.072,.99,.021,STONE_GREY,STONE,24)
			if j==0:
				for d in S:
					curve(Vector3(.85*d,.05,-.5),Vector3(.99*d,1.65,-.33),Vector3(.22*d,2.07,-.11),.239)
					for n in 3:
						var p:=Vector3(d*(.37-.1*n),.11,.54-.27*n)
						rod(p,p+Vector3(-.06*d,.012,-.13),.063,DARK,STONE,7,.021)
				if done:
					flag(0,1.56,-.4,.96,.81,shade)
					if route==0:
						# A low passage stays open at chick height.
						for d in S:
							curve(Vector3(.42*d,.07,.38),Vector3(.39*d,.86,.3),Vector3(0,.72,.27),.125)
							jewel(.39*d,.26,.39,.079,WATER_BLUE,GLASS)
					else:
						# Zena's eye reflector is low enough to face the chick.
						rod(Vector3(.0,.04,.21),Vector3(.0,1.08,.21),.069,BRASS,METAL,9)
						rod(Vector3(0,.89,.19),Vector3(0,.89,.29),.38,BRASS,METAL,20)
						rod(Vector3(0,.89,.29),Vector3(0,.89,.34),.32,WATER_BLUE,GLASS,20)
						jewel(0,.89,.37,.114,IVORY,LIGHT)
			elif j==1:
				for d in S:
					var x:float=d*1.34
					var raised:bool=d==side and done
					for signum in S:
						curve(Vector3(x,0,.8*signum),Vector3(x,1.84,.8*signum),Vector3(x,2.27,.02*signum),.197)
					var y:=1.85 if raised else .76
					rod(Vector3(x,y,-.68),Vector3(x,y,.68),.074,BRASS if d==side else IRON,METAL,9)
					if d==side:jewel(x,y+.13,0,.13,FIRE,LIGHT)
			else:
				for d in S:eye(d,done or (value==1 and d==side))
		elif j==0:
			for d in S:
				rod(Vector3(d*.69,0,-.42),Vector3(d*.69,1.72,-.42),.076,BEAM,WOOD,7)
				band(d*.69,-.42,1.43,.109,.11,BRASS,METAL)
			flag(0,1.63,-.42,1.03,.75,shade if done else BEAM)
			band(0,.01,.03,.59,.61,IRON,METAL,14)
			band(0,.01,.61,.64,.08,BRASS,METAL,14)
			if done:
				for k in 18:
					var p:=Vector2.from_angle(k*TAU/18.)*.37
					var q2:=Vector2.from_angle((k+1)*TAU/18.)*.37
					rod(Vector3(p.x,1.25+p.y,.01),Vector3(q2.x,1.25+q2.y,.01),.065,IVORY,METAL,7)
				if route==0:
					rod(Vector3(-.37,1.14,.06),Vector3(.0,1.32,.06),.037,WATER_BLUE,GLASS)
					rod(Vector3(.0,1.32,.06),Vector3(.37,1.23,.06),.037,WATER_BLUE,GLASS)
				else:jewel(0,1.62,.06,.141,ROSE,GLASS)
			for n in 7:
				var q:=Vector2.from_angle(n*TAU/7.)*.27
				jewel(q.x,.75,q.y,.16,FIRE if not done else shade,LIGHT)
		elif j==1:
			band(0,0,.0,.66,.82,SOOT,STONE,14)
			for n in 9:
				var q:=Vector2.from_angle(n*TAU/9.)*.6
				rod(Vector3(q.x*.88,.82,q.y*.88),Vector3(q.x,1.19,q.y),.14,BRONZE,METAL,7)
			band(0,0,.86,.48,.024+value*.05,FIRE,LIGHT,16)
			if done:jewel(0,1.27,0,.28,WATER_BLUE,GLASS)
		else:
			for d in S:
				var r:float=.48 if d<0 else .31
				var n:=value if d<0 else small
				var x:float=.56*d
				ring(x,0,.035,r*.66,.79,r,OAK,WOOD,14)
				band(x,0,.06,r*.72,.06,IRON,METAL)
				band(x,0,.67,r,.07,BRASS,METAL)
				band(x,0,.74,r*.91,.011,WATER_BLUE if n>0 else BEAM,GLASS)
				for k in n:jewel(x+.226*cos(k*TAU/5.),.84,.226*sin(k*TAU/5.),.083,IVORY,METAL)
			rod(Vector3(-1.,1.27,-.34),Vector3(.99,.84,.21),.071,BRONZE,METAL,8)
		return finish()
