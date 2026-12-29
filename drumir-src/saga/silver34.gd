extends RefCounted

# The meeting remains an ordinary testimony, including the option to speak
# privately. Its seal opens a field job. Neither action chooses the final vow.
const Menu=preload("res://saga/watch16.gd")
const TABLE=[Vector2(10,9)]
const STOPS=[Vector2(10,8),Vector2(17,-4),Vector2(-9,12)]
const CAMP="star40_pack"
const TITLES={38:["Серебряная оправа","Разъёмная оправа"],39:["Расчёт носилок","Цепочка отхода"]}
const LORE={38:["Серебро удержало осколок на ткани.","Защёлку можно снять, не задев Алтарь."],39:["У носилок дежурят двое.","Пуха провела страховочную верёвку до тропы."]}
var plan:=-1
var pins:=0
var knots:=0
var packed:=false

func reset():
	plan=-1
	pins=0
	knots=0

func write(cfg):
	cfg.set_value("saga","silver34",[plan,pins,knots])
	cfg.set_value("saga","star40",packed)

func restore_camp(s,cfg):
	packed=s.answers.size()>39 and is_same(cfg.get_value("saga","star40",false),true)

func read_save(s,cfg):
	if s.current() not in [38,39] or not s.field.step or not s.field.bits&1 or not s.accounts.told.has(s.current()):return
	var a=cfg.get_value("saga","silver34",[])
	if not a is Array or a.size()!=3 or not a[0] is int or a[0] not in [0,1] or not a[1] is int or not a[2] is int:return
	plan=a[0]
	pins=clampi(a[1],0,63)
	knots=clampi(a[2],0,7)

func echo39(s)->String:
	var silver:bool=s.field.choice[38]==0
	return ("Трор зашил оправу в полотно. " if silver else "Трор научил Пуху отстёгивать скобы. ")+("Подмастерье принёс запасную рукоять." if s.traces.get(38,-1)==0 else "На металле проступил след Алтаря." if s.traces.has(38) else "Зена примеряет её к ремню.")

func echo40(s)->String:
	var escort:bool=s.field.choice[39]==0
	var line:="За воротами Мрачной долины ждёт расчёт носилок." if escort else "У ворот Мрачной долины Пуха вбила страховочный крюк."
	return line+(" Справа от дороги остался свёрток." if not packed and not s.rewarded(40) else " Отряд помнит этот путь.")

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	if s.g.locals.active:s.g.locals.refresh_speaker()
	s.g.note(hint(s),3.)

func _heard(s)->bool:return s.accounts.told.has(s.current())
func goal(s)->int:return 0 if s.current()==38 or plan<0 else plan+1

func route(l)->String:
	var s=l.g.saga
	if l.g.in_city:return "gate"
	if l.w.active:return "forest34" if _heard(s) else "door"
	if l.annex:return "backdoor"
	if l.kind=="city" and l.region==s.goal()[1] and not _heard(s):
		return s.accounts.route(l) if s.accounts.nearby(l) else "companion"
	return "exit"

func target(s)->Vector2:
	var w=s.g.wild
	var i:int=s.current()
	var c:Vector2=w.center(s.field.PLACES[i])
	if not _heard(s):return c+s.g.locals.DOOR
	var j:=goal(s)
	var id:String=s.field.id(i,j)
	return w.objs[id].pos if w.objs.has(id) else c+s.field.MARKS[i][j]

func hint(s)->String:
	if not _heard(s):
		if s.accounts.asked.has(s.current()) and not s.accounts.evidence.has(s.current()):return "Спроси "+("торговца" if s.current()==38 else "караульного")+" на площади"
		return s.speaker()+"  ·  встреча в квартале"
	if s.current()==38:return "Станок ювелира  ·  юго-восток от стен"
	return ["Укладка Строптивых за воротами","Перевязочный пункт  ·  северо-восток","Страховочный крюк  ·  юго-запад"][goal(s)]

func _at(s)->bool:
	var j:=goal(s)
	return _heard(s) and s.field.nearby(s)==j and s.field.bits&(1<<j)

# Dust on the altar gives three support points. The split frame uses the
# complementary points. Scratch marks originate in the rescued aura or chain.
func clamps(s,mode:=-1)->int:
	var edge:int=s.field.choice.get(37,-1)
	var a:=21 if edge==0 else 38 if edge==1 else 13
	if s.traces.get(37,-1)==1:a=((a<<1)&63)|(a>>5)
	return a if (plan if mode<0 else mode)==0 else 63^a

func slack(s)->int:
	return 4+int(s.field.choice.get(38,-1)==1)-int(s.traces.get(38,-1)==0)

func strands(s)->int:
	return 3 if s.field.choice.get(38,-1)==0 else 6 if s.traces.get(38,-1)==1 else 5

func _finish(s):
	var i:int=s.current()
	s.field.choice[i]=plan
	s.field.reset()
	s.signal_event("meet",s.goal()[1],s.speaker())
	s.g.wild.refresh()
	s.g.sound.play("rune")

func act(s,key:String):
	var f=s.field
	var g=s.g
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle":
		f.reset()
		if g.wild.active:g.wild.refresh()
		s._locate()
		g.save_game()
		return
	if key=="change" and plan>=0:
		reset()
		f.note=""
		f.bits=0
		if g.wild.active:g.wild.refresh()
		g.save_game()
		g.panel("")
		return
	if not _at(s):return
	f.note=""
	if plan<0:
		var options:=["silver","joint"] if s.current()==38 else ["carrier","line"]
		if key not in options:return
		plan=options.find(key)
		if s.current()==39:
			g.panel("")
			g.note(hint(s),4.)
	elif s.current()==38:
		if key in ["0","1","2","3","4","5"]:pins^=1<<int(key)
		elif key=="seal":
			if pins==clamps(s):
				_finish(s)
				return
			f.note="Осколок качается. Переставь скобы."
	elif plan==0:
		match key:
			"left":pins=(pins+1)%5
			"right":knots=(knots+1)%5
			"lift":
				if pins+knots==slack(s) and knots==pins+(slack(s)%2):
					_finish(s)
					return
				f.note="Нужна вся стропа." if pins+knots!=slack(s) else "Носилки кренятся к длинной петле."
	else:
		match key:
			"up":knots^=3
			"down":knots^=6
			"hold":
				if knots==strands(s):
					_finish(s)
					return
				f.note="Скоба на красной петле сорвётся."
	g.wild.refresh()
	g.save_game()

func camp(w,k:Vector2i):
	var p:Vector2=w.center(6)+Vector2(11,9)
	for n in 104:
		var pt:=p+Vector2.from_angle(2.39996*n)*sqrt(float(n))*.375
		if not w.data.land(pt) or not w.valid(pt,.81):continue
		var clear:=true
		for item in w.objs.values():
			if item.pos.distance_squared_to(pt)<10.24:
				clear=false
				break
		if clear:
			w.spawn_site(k,{"key":CAMP,"kind":"kirill34","pos":pt,"title":"Стоянка Строптивых","chapter":39,"mark":3})
			return

func collect(s,item:Dictionary):
	var w=s.g.wild
	if s.answers.size()<=39 or not s.field.choice.has(39) or not w.active or w.sail() or item.pos.distance_to(w.pos())>w.DIST:return
	var side:int=s.field.choice[39]
	if not s.active or s.current()!=40 or packed or s.rewarded(40):
		s.g.note(LORE[39][side],4.)
		return
	packed=true
	s.g.gear.materials[3 if side==0 else 4]+=2 if side==0 else 1
	s.g.note("Из запасных перевязей  ·  лён ×2" if side==0 else "Из зажима Пухи  ·  кристалл",4.)
	w.refresh()
	s.g.save_game()

func visible(s,item:Dictionary,done:int)->bool:
	var i:int=item.chapter
	var j:int=item.mark
	var depot:bool=item.key==CAMP
	if depot:
		if s.answers.size()<=39 or not s.field.choice.has(39):return false
		done=s.field.choice[39]
	elif done<0 and (not _heard(s) or (j!=0 and j!=goal(s))):return false
	elif done>=0 and j!=0 and j!=done+1:return false
	var side:int=done if done>=0 else plan
	var issued:bool=depot and (packed or s.rewarded(40))
	var rev:=hash([side,issued,done,pins,knots,s.traces.get(39,-1)])
	if item.get("revision")==rev:return true
	item.revision=rev
	var root:Node3D=item.node
	var rack=root.get_node_or_null("FieldCase")
	if not rack:
		rack=MeshInstance3D.new()
		rack.name="FieldCase"
		root.add_child(rack)
		rack.material_override=s.g.wild.places._material
	if i==38:rack.mesh=Art.new().jig(side,clamps(s,side) if done>=0 else pins,done>=0)
	elif j==0:rack.mesh=Art.new().packs(side,s.traces.get(38,-1))
	else:rack.mesh=Art.new().rest(side,issued,s.traces.get(39,-1),knots if done<0 else 0)
	if depot:item.title=("Расчёт носилок" if side==0 else "Пост Пухи")+("" if issued else "  ·  запас")
	elif done>=0:item.title=TITLES[i][done]
	if depot and not root.has_node("Scout"):
		var man=s.g.wild.Npc.new()
		man.name="Scout"
		root.add_child(man)
		man.setup("guard" if side==0 else "herald")
		man.position=Vector3(1.1,0,.34)
		man.rotation.y=-1.1
		man.walking(false)
	return true

func draw(h,s,p:Vector2):
	var i:int=s.current()
	var m:=p+Vector2(329,0)
	var line:=""
	var limit:=157
	if not _heard(s):
		line=s.accounts.hint(s)+" "+("Трор боится, что тепло рук расколет осколок. Возьми у него ткань." if i==38 else "Зена ждёт на площади. Узнай, почему наёмники боятся вывешивать знамя.")
	elif not _at(s):
		if i==38:
			line=("Купец проговорился о задатке. " if s.accounts.told[38]==1 else "Трор завернул осколок в ткань. ")+"Подойди к столу за городскими воротами. Там можно примерить оправу без жара кузницы."
		elif plan<0:
			line=("Караульный видел пустые носилки. " if s.accounts.told[39]==1 else "Зена скрутила знамя. ")+"Под Фритауном лежит походная укладка. Выбери, кто первым пойдёт в долину."
		else:line="Проверь ремни у перевязочного пункта севернее укладки." if plan==0 else "Крюк за южной стеной. Перенеси страховку туда и испытай под нагрузкой."
	elif i==38 and plan<0:
		line=("Мать дала отпечаток ауры." if s.field.choice.get(37,-1)==0 else "На обломке осталось клеймо перевозчиков." if s.field.choice.has(37) else "Трор видит старую трещину.")+(" Обоз шёл боком. Поверни шаблон на зубец." if s.traces.get(37,-1)==1 else " Шаблон уцелел.")+" Серебро удержит край, разъёмные скобы дадут снять оправу."
		Menu.button(h,m,"silver","Серебро",-148,276)
		Menu.button(h,m,"joint","Скобы",148,276)
	elif i==38:
		limit=78
		line="Опора на золотых метках." if plan==0 else "Скобы только на тёмных метках."
		line+=" Выбери три. Нажми ещё раз, чтобы убрать."
		var c:=m+Vector2(-138,250)
		h.draw_circle(c,101.,Color("285263"))
		h.draw_arc(c,81.,0.,TAU,36,h.BRASS,3.,true)
		for n in 6:
			var a:=Vector2.UP.rotated(TAU*n/6.)
			h.draw_circle(c+a*81.,18.,h.GOLD if clamps(s,0)&(1<<n) else Color("182025"))
			h.words(str(n+1),c+a*81.,19,Color("0e151a") if clamps(s,0)&(1<<n) else h.IVORY)
			if pins&(1<<n):h.draw_circle(c+a*81.,23.,h.HIGHLIGHT,false,3.)
			Menu.button(h,m,str(n),str(n+1),67+91*(n%3),81,180+77*(n/3),bool(pins&(1<<n)))
		s.reader._fit(h,"%d / 3"%_count(pins),c.x,c.y,115,h.GOLD,h.BODY,24)
		Menu.button(h,m,"seal","Закрепить",155,270,332)
	elif plan<0:
		line=echo39(s)+"\nЗена  ·  Вжик нужны свободные руки. Дашь ей пару носильщиков или пустишь Пуху со страховкой?"
		Menu.button(h,m,"carrier","Носилки",-148,276)
		Menu.button(h,m,"line","Верёвка",148,276)
	elif plan==0:
		limit=117
		line="Раздели все петли между рукоятями. Поровну, а нечётную — вправо, под наплечник Бомбы."
		s.reader._fit(h,"Петли  ·  %d из %d"%[pins+knots,slack(s)],m.x,m.y+178,561,h.GOLD,h.BODY,24)
		h.draw_line(m+Vector2(-163,192+pins*8),m+Vector2(163,192+knots*8),h.HIGHLIGHT,6.,true)
		Menu.button(h,m,"left","Левая · "+str(pins),-184,174)
		Menu.button(h,m,"right","Правая · "+str(knots),0,174)
		Menu.button(h,m,"lift","Поднять",184,174)
	else:
		limit=102
		line="Трос через два блока. Каждый меняет пару соседних петель. Оставь узлы только на светлых кольцах."
		for n in 3:
			var at:=m+Vector2((n-1)*131,190)
			h.draw_circle(at,28.,h.GOLD if strands(s)&(1<<n) else Color("984946"),false,6.,true)
			if knots&(1<<n):h.draw_circle(at,16.,h.IVORY)
		Menu.button(h,m,"up","Левый",-185,173)
		Menu.button(h,m,"down","Правый",0,173)
		Menu.button(h,m,"hold","Натянуть",185,173)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,limit)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+364,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,420,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,420)
	if plan>=0:Menu.button(h,m,"change","Начать заново",186,218,420,false)
	else:Menu.button(h,m,"battle","Обычный путь",186,218,420,false)

func _count(v:int)->int:
	var n:=0
	for j in 6:n+=(v>>j)&1
	return n

class Art extends "res://wild/places/atelier.gd":
	func jig(side:int,mask:int,closed:bool)->Mesh:
		rng.seed=34038
		for x in S:
			for z in S:box(x*.48,.436,z*.34,.11,.89,.11,BEAM,WOOD)
		box(0,.898,0,1.35,.135,.98,OAK,WOOD)
		box(0,.97,0,1.09,.051,.79,ROSE,CLOTH)
		for j in 6:
			var a:=TAU*j/6.
			var at:=Vector3(sin(a)*.409,1.,-cos(a)*.409)
			if mask&(1<<j):
				rod(at,at*.43+Vector3.UP*.846,.051,IVORY if side==0 else BRASS,METAL,6)
				band(at.x,at.z,1.,.082,.134,BRONZE,METAL,6)
			else:band(at.x,at.z,1.,.065,.049,IRON,METAL,8)
		jewel(0,1.17,0,.251,WATER_BLUE,GLASS)
		if closed:flag(.51,1.67,-.356,.374,.51,IVORY if side==0 else PINE)
		return finish()

	func packs(side:int,trace:int)->Mesh:
		rng.seed=34039
		for n in 3:
			var x:=(n-1)*.49
			for j in 7:
				var a:=TAU*j/7.
				rod(Vector3(x-.15,.241+sin(a)*.145,-.214+cos(a)*.145),Vector3(x+.15,.241+sin(a)*.145,-.214+cos(a)*.145),.093,PINE if n==0 else ROSE,CLOTH,6)
			box(x,.194,.168,.425,.368,.342,BEAM,WOOD)
			box(x,.21,.168,.06,.423,.38,IVORY,CLOTH)
		if trace>=0:band(-.51,.134,.437,.119,.168,BRASS if trace==0 else IRON,METAL,7)
		rod(Vector3(.43,0,-.47),Vector3(.43,1.94,-.47),.051,OAK,WOOD,8)
		flag(.41,1.911,-.454,.684,.88,IVORY if side==0 else WATER_BLUE if side==1 else ROSE)
		return finish()

	func rest(side:int,issued:bool,trace:int,pull:int)->Mesh:
		rng.seed=34040
		if side==0:
			for sign:float in S:
				box(0,.568,sign*.366,2.12,.114,.102,OAK,WOOD)
				for q:float in S:box(q*.618,.276,sign*.37,.117,.562,.099,BEAM,WOOD)
			box(0,.591,0,1.56,.078,.697,IVORY,CLOTH)
			if not issued:
				box(.425,.723,0,.505,.194,.524,ROSE,CLOTH)
				box(.425,.733,0,.082,.236,.563,IVORY,CLOTH)
		else:
			for sign:float in S:
				rod(Vector3(sign*.69,.025,.05),Vector3(sign*.811,1.256,.05),.116,OAK,WOOD,7)
				band(sign*.811,.05,1.096,.143,.193,BRASS,METAL,8)
			for j in 12:
				var a:=PI*j/12.
				var b:=a+PI/12.
				rod(Vector3(.793*cos(a),1.179-(.42-.035*pull)*sin(a),.05),Vector3(.793*cos(b),1.179-(.42-.035*pull)*sin(b),.05),.044,IVORY,CLOTH,7)
			if not issued:jewel(0,.638,.05,.174,WATER_BLUE,GLASS)
		if trace>=0:
			rod(Vector3(.64,0,-.53),Vector3(.64,1.91,-.53),.044,BEAM,WOOD,7)
			flag(.64,1.85,-.52,.463,.83,PINE if trace==0 else ROSE)
		return finish()
