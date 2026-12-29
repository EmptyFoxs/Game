extends RefCounted

# The First Temple. Book and journal belong to the ordinary saga.
# The spindle is guided by the hero's actual path, not the camera.
const Menu=preload("res://saga/watch16.gd")
const TITLES:=["Подпись Первожреца","Строка на ладони"]
const LORE:=["Лаит вписал себя первым просителем. Гончая ударила лапой изнутри Камня. Под именем легла вторая черта. «Вдвоём не так страшно».","Лаит оставил полосу мягкого воска. «А если проситель не умеет писать?» По воску прошли четыре коготка. Первожрец встал читать первую просьбу."]
const POST:="lun34_altar"
const DIAL:="lun34_dial"
const ACTOR:="Lait46"
const ALTAR:=Vector2(-1.94,2.34)
const WINGS:=[Vector2(-3.25,4.24),Vector2(3.25,4.24)]
const ROOT:=Vector2(0.,4.24)
const CREST:=Vector2(0.,6.37)
const STEPS:=["Левое крыло","Правое крыло","Сердце круга","Чаша у ступеней"]
var craft:=-1
var step:=0
var pressure:=0
var turned:=false
var asking:=false

func reset():
	craft=-1
	step=0
	pressure=0
	turned=false
	asking=false

func write(cfg):
	cfg.set_value("saga","lun46",[craft,step,pressure,turned,asking])

func read_save(s,cfg):
	reset()
	if s.current()!=46 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","lun46",[])
	if not a is Array or a.size()!=5 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is int or a[1] not in range(4) or not a[2] is int or a[2] not in range(4):return
	if not a[3] is bool or not a[4] is bool or (a[4] and a[1]!=3):return
	if a[0]==0 and (a[2]!=0 or a[3]):return
	if a[0]==1 and (a[1]>0)!=a[3]:return
	craft=a[0]
	step=a[1]
	pressure=a[2]
	turned=a[3]
	asking=a[4]

func active(s)->bool:return s.current()==46 and s.field.playing(s)
func split(s)->bool:return s.field.choice.get(45,-1)==1
func forgery(s)->bool:return s.traces.get(45,-1)==1
func side(s)->int:return int(split(s))^int(forgery(s))
func leg(s)->int:
	if step==3:return -1
	if step==0:return side(s)
	if step==1:return side(s)^1 if craft==0 else 3
	return 2 if craft==0 else side(s)^1

func at(s)->Vector2:
	var index:=leg(s)
	if index==-1:return ALTAR
	if index<2:return WINGS[index]
	return ROOT if index==2 else CREST

func level(s)->int:
	if step==0:return 3 if split(s) else 2
	if step==1:return 0 if forgery(s) else 1
	return 1 if split(s) else 3

func echo(s)->String:
	var answer:String="Лаит обвёл своё имя. «Первым попрошу за неё»." if s.field.choice[46]==0 else "Лаит подносит Камень к своему уху. «Она не просит свободы. Послушай, как она зовёт»."
	if s.traces.get(46)==1:return answer+" На оттиске остался знак бога."
	if s.traces.get(46)==0:return answer+" Пустая строка пригодилась."
	return answer

func hint(s)->String:
	if craft<0:return "Первохрам · Тёмный алтарь"
	if step==3:return "Лаит · третья строка"
	return STEPS[leg(s)]+(" · нить" if craft==0 else " · затвор")+"  %d/3"%(step+1)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.annex:return "backdoor"
	if l.kind=="siege":return "battle"
	if l.kind!="city" or l.region!=18:return "exit"
	if craft<0:return "landmark"
	return POST if step==3 else DIAL

func begin(s):
	install(s.g.locals)
	s.g.note(hint(s),3.)

func _drop(l,key:String):
	if l.target==key:l.stop()
	if l.sites.has(key):l.g.saga.field.cup._clear(l,key)

func install(l):
	if not l.active or l.kind!="city" or l.region!=18:return
	var s=l.g.saga
	var choice:int=s.field.choice.get(46,-1)
	var live:=active(s)
	var keep:=live or choice>=0
	var stamp:=[choice,craft,step,pressure,turned,asking,s.decision if live else s.traces.get(46,-1)]
	if keep and l.sites.get(POST,{}).get("stamp")==stamp:return
	_drop(l,DIAL)
	_drop(l,POST)
	if not keep:
		var old=l.root.get_node_or_null(ACTOR)
		if is_instance_valid(old):old.free()
		return
	var name:String=TITLES[choice] if choice>=0 else "Лаит у Тёмного алтаря"
	s.field.cup._prop(l,POST,name,ALTAR,Vector2.ZERO,Art.new().relic(choice,stamp[6],split(s),step))
	l.sites[POST].stamp=stamp
	if live and craft>=0 and step<3:
		s.field.cup._prop(l,DIAL,hint(s),at(s),Vector2.ZERO,Art.new().dial(craft,leg(s),pressure,level(s),step,side(s)))
	if not l.root.has_node(ACTOR):
		var lait=l.g.castbook.spawn(l.root,"Лаит",ALTAR+Vector2(-.33,-.98))
		lait.name=ACTOR

func voice(s)->String:
	if craft<0:
		var first:="Лун   ·   В оправе Трора есть синяя жила." if not split(s) else "Лун   ·   Кольцо Трора расходится в воде."
		if not s.field.choice.has(45):first="Лун   ·   Положи осколок в оправу Трора."
		return first+" Неназываемый и Макария. Два имени. Почему же под моим когтем три борозды?"
	if step<3:
		if craft==0:return "Лун   ·   Серебро запомнит твои шаги. Ступай в светлые скобы. Когда натянешь нить, вернись к середине."
		return "Лун   ·   Подними воду до золотого зубца. Я открою сток. Тебе придётся дойти до следующего затвора."
	if not asking:
		if s.decision==0:return "Лаит   ·   Ты оставил место для Первожреца. Знаешь, что я слышу, когда кладу туда ладонь? Она царапает камень изнутри."
		if s.decision==1:return "Лун   ·   Сверил со знаком бога. Третья строка внизу, к человеку, а не к небу. Лаит, это просьба. Я ошибся в расчёте."
		return "Лун   ·   Мне не хватало третьего имени. А это не имя. Слышишь? Будто царапают изнутри. Достань Камень Гончей."
	return "Лаит   ·   Лун дал мне перо. Думаешь, она ждёт, чтобы я попросил за неё? Смотри, вот воск. Может, впишем третье имя её лапой?"

func use(l,key:String)->bool:
	if l.kind!="city" or key not in [POST,DIAL,"landmark"]:return false
	var s=l.g.saga
	if key==POST and s.field.choice.has(46):
		l.g.note(LORE[s.field.choice[46]],6.)
		return true
	if not active(s):return false
	if key!=route(l) and not (key==POST and craft<0):
		l.g.note(hint(s),4.)
		return true
	if craft==0 and step<3:
		l.g.note("Встань на светлую скобу в центре круга",3.)
		return true
	s.field.note=""
	s.open()
	l.g.trail.speech.say(l.g.trail,voice(s).get_slice("   ·   ",1),"Лаит" if voice(s).begins_with("Лаит") else "Лун")
	return true

func advance(s):
	step+=1
	if craft==1:turned=true
	install(s.g.locals)
	s.g.save_game()
	s.g.note(hint(s) if step<3 else "Три следа. У алтаря ждёт Лаит.",4.)
	if not s.g.muted:s.g.sound.play("chime")

func tick(l,p:Vector2):
	var s=l.g.saga
	if not active(s) or craft!=0 or step>=3 or l.g.page!="" or not l.sites.has(DIAL):return
	if p.distance_squared_to(at(s))>.84*.84:return
	advance(s)

func near(s)->bool:
	var l=s.g.locals
	if not active(s) or not l.active or l.region!=18 or l.kind!="city":return false
	return l.near(route(l)) or (craft<0 and l.near(POST))

func act(s,k:String):
	var f=s.field
	if k=="map":
		if s.g.locals.active and s.g.locals.kind=="city":s.g.locals._menu("sites")
		else:f.briar.preview(s)
		return
	if k=="battle":
		f.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	f.note=""
	if craft<0:
		if k not in ["silver","water"]:return
		craft=int(k=="water")
		pressure=0 if craft==0 else int(forgery(s))
		s.g.panel("")
		install(s.g.locals)
		s.g.note(hint(s),4.)
	elif step<3:
		if craft==0:return
		if k=="raise":pressure=mini(3,pressure+1)
		elif k=="lower":pressure=maxi(0,pressure-1)
		elif k=="release":
			if pressure==level(s):
				s.g.panel("")
				advance(s)
				return
			f.note="Слишком высоко. Опусти воду." if pressure>level(s) else "Вода не достаёт до зубца."
		else:return
		install(s.g.locals)
	elif not asking:
		if k!="listen":return
		asking=true
		s.g.trail.speech.say(s.g.trail,voice(s).get_slice("   ·   ",1),"Лаит")
	elif k in ["write","paw"]:
		f.choice[46]=int(k=="paw")
		f.reset()
		s.plaza.stages.erase(46)
		s._resolve()
		install(s.g.locals)
		s.g.trail.speech.say(s.g.trail,"Вдвоём не так страшно." if f.choice[46]==0 else "А если проситель не умеет писать?","Лаит")
		return
	s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var text:=voice(s)
	var clue:=""
	if not near(s):
		if craft<0:text="Лун просит прийти во двор паломников. У Тёмного алтаря ждёт Лаит. В оправе Трора видны три царапины."
		elif step==3:text="На месте третьего имени проступил след. Вернись к Лаиту. Возле алтаря шевельнулся Камень Душ."
		else:clue="Смотри на светлый круг во дворе"
	elif craft<0:
		clue="Фальшивая печать · начинай с другого крыла" if forgery(s) else "Поверни кольцо к светлой скобе"
		Menu.button(h,m,"silver","Протянуть нить",-149,282)
		Menu.button(h,m,"water","Пустить воду",149,282)
	elif step<3 and craft==1:
		for n in 4:
			var c:=m+Vector2((n-1.5)*69,202)
			if n==level(s):h.draw_arc(c,24,0,TAU,30,h.GOLD,4.,true)
			h.draw_circle(c,14,h.HIGHLIGHT if n==pressure else Color("43516b"))
			if n==pressure:h.draw_circle(c,6,h.IVORY)
		Menu.button(h,m,"lower","Опустить",-192,184)
		Menu.button(h,m,"raise","Поднять",0,184)
		Menu.button(h,m,"release","Отворить",192,184)
	elif step==3:
		if not asking:Menu.button(h,m,"listen","Приложить камень",0,408)
		else:
			Menu.button(h,m,"write","Пусть Лаит просит",-148,285)
			Menu.button(h,m,"paw","Дать воск Гончей",148,285)
	s.reader._fit(h,hint(s),m.x,m.y+36,586,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,text,p+Vector2(40,62),578,116)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+208,570,s.reader.JADE,h.BODY,21)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+350,578,h.GOLD,h.BODY,19)
	Menu.button(h,m,"resume","К герою",-204,177,411,false)
	if s.g.locals.active and s.g.locals.kind=="city":Menu.button(h,m,"map","План",-19,165,411)
	elif s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-19,165,411)
	Menu.button(h,m,"battle","К рунам",187,213,411,false)

class Art extends "res://wild/places/atelier.gd":
	func arc46(c:Vector3,r:float,begin:float,span:float,tone:Color,m:int,vertical:=false,gauge:=.043):
		var a:=c+Vector3(r*cos(begin),r*sin(begin) if vertical else 0.,0. if vertical else r*sin(begin))
		for n in 24:
			var v:=begin+span*(n+1)/24.
			var b:=c+Vector3(r*cos(v),r*sin(v) if vertical else 0.,0. if vertical else r*sin(v))
			rod(a,b,gauge,tone,m,6)
			a=b

	func dial(craft:int,idx:int,n:int,level:int,step:int,side:int)->Mesh:
		rng.seed=146+idx
		band(0,0,.018,.84,.048,DARK,STONE,20)
		arc46(Vector3(0,.071,0),.74,.1,TAU-.2,IVORY,METAL)
		var glow:=FIRE if craft==0 else WATER_BLUE
		for j in 8:
			var a:=j*TAU/8.
			var c:=Vector3(.65*cos(a),.108,.65*sin(a))
			rod(c,c+Vector3(.27*cos(a),0,.27*sin(a)),.047,BRASS if j%2==1 else glow,METAL,6,.017)
		if craft==0:
			for d in S:
				var x:float=d*.53
				arc46(Vector3(x,.37,0),.29,-PI*.5,PI,BRASS,METAL,true,.053)
				jewel(x,.65,.03,.111,IVORY,LIGHT)
			for i in step+1:jewel((i-step*.5)*.26,.093,0,.094,FIRE,LIGHT)
			if step>0:
				var back:Vector2=Vector2((1-2*side)*3.25,0.) if step==2 else Vector2((2*side-1)*6.5,0.)
				var old:=Vector3.ZERO
				for i in 12:
					var t:float=(i+1)/12.
					var to:=Vector3(t*back.x,.086,.17*sin(t*PI*3.))
					if i:rod(old,to,.039,IVORY,METAL,6)
					old=to
		else:
			ring(0,0,.069,.31,.53,.59,BRONZE,METAL,14)
			band(0,0,.49,.585,.073,BRASS,METAL,14)
			ring(0,0,.55,.56,.37,.37,IRON,METAL,14)
			band(0,0,.43,.485,.018,WATER_BLUE,WATER,16)
			for i in 4:
				var x:float=(i-1.5)*.27
				var h:=.79+i*.19
				rod(Vector3(x,.38,-.25),Vector3(x,h,-.25),.058,BRONZE,METAL,8,.08)
				band(x,-.25,h-.078,.103,.056,BRASS,METAL,8)
				if i==level:arc46(Vector3(x,h+.09,-.24),.124,0.,TAU,FIRE,METAL,true,.035)
				if i==n:jewel(x,h+.086,-.22,.118,WATER_BLUE,LIGHT)
		return finish()

	func relic(choice:int,trace:int,split:bool,n:int)->Mesh:
		rng.seed=18046
		band(0,0,0,.63,.087,IRON,STONE,14)
		ring(0,0,.083,.59,.42,.33,SOOT,STONE,12)
		band(0,0,.39,.39,.09,BRONZE,METAL,14)
		ring(0,0,.48,.33,.71,.63,IRON,METAL,14)
		band(0,0,.68,.63,.079,BRASS,METAL,14)
		band(0,0,.76,.56,.041,SOOT,STONE,14)
		var color:=IVORY if split else WATER_BLUE
		for d in S:
			var x:float=.398*d
			arc46(Vector3(x,1.31,-.19),.45,-1.75,3.46,color,METAL,true,.045)
			for j in 5:
				var start_at:=Vector3(d*(.59+.05*j),.76+j*.14,-.25)
				rod(start_at,start_at+Vector3(.31*d,.19+.069*j,-.11),.074,BRASS if j==3 else IRON,METAL,7,.014)
		for j in 3:
			var a:=.61+TAU*j/3.
			var on:bool=j<n or choice>=0
			jewel(.41*cos(a),.844,.41*sin(a),.106,IVORY if on else BRONZE,LIGHT if on else METAL)
		if choice<0:
			arc46(Vector3(0,1.26,.07),.39,.21,TAU-(.51 if split else .22),BRASS,METAL,true)
			jewel(.04,1.26,.059,.151,ROSE,GLASS)
		elif choice==0:
			for d in S:
				var orig:=start(Vector3(d*.23,1.14,.05),d*.19)
				box(0,0,0,.45,.59,.051,IVORY,STONE)
				for k in 5:
					rod(Vector3(-.13,.18-.084*k,.04),Vector3(.15,.173-.084*k,.04),.011,BEAM,WOOD)
				frame=orig
			rod(Vector3(.064,.88,.17),Vector3(.37,1.64,.12),.017,BRASS,METAL,6)
			for i in 7:
				var a:=Vector3(.26+.021*i,1.36+.044*i,.125)
				rod(a,a+Vector3(-.14+.01*i,.12,0),.037,WATER_BLUE,GLASS,6,.002)
		else:
			rod(Vector3(0,1.28,-.12),Vector3(0,1.28,.05),.44,ROSE,STONE,20)
			arc46(Vector3(0,1.28,.05),.44,.0,TAU,BRASS,METAL,true,.047)
			rod(Vector3(0,1.18,.04),Vector3(0,1.18,.108),.191,DARK,STONE,10)
			for k in 4:
				var pt:=Vector3((k-1.5)*.16,1.52-.084*absf(k-1.5),.041)
				rod(pt,pt+Vector3(0,.024,.076),.074,IVORY,METAL,8)
		if trace in [0,1]:flag(-.59,1.29,-.31,.52,.57,WATER_BLUE if trace==0 else ROSE)
		return finish()
