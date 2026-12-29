extends RefCounted

# Two short routes on the original city map. No actor, pending path or floor
# coordinates are stored here. The ordinary guide owns movement and proximity.
const IDS=[1,2]
const SITES={
	"temple":["lait34_roll","Книга поминовения",Vector2(-3.58,-1.49),Vector3(-3.58,.98,-2.079)],
	"market":["lait34_bread","Лоток пекаря",Vector2(-3.31,1.31),Vector3(-4.69,1.27,1.34)],
	"inn":["lait34_soup","Котёл для смены",Vector2(3.21,2.47),Vector3(4.73,1.155,.645)],
	"cellar":["lait34_sacks","Мука для обоза",Vector2(-2.97,1.18),Vector3(-3.41,.065,.62)]
}
const TITLES={1:["Письмо живого","Чужой номер"],2:["Котёл у двери","Сухой обоз"]}
const WORDS={
	1:["Лаит сложил письмо вчетверо. «Мама узнает почерк. Только не говори ей, сколько раз я начинал заново».","Дежурная соскоблила номер. Лаит улыбнулся. «Пусть ищут меня по имени, которое я выбрал». На месте цифр осталась полоска светлой меди."],
	2:["Повар ставит у двери третий котёл. Сюда теперь приходят даже те, кто не получил жетон. На дне первой миски выцарапано имя Лаита.","Возчики свернули с сырой низины. В подвале отложили мешок с разбухшим швом. Под подкладкой нашли ещё одну пряжку Крила."]
}
var vow:=-1
var stamp:=false
var loaf:=false
var apples:=0
var packed:=false
var plates:=[0,0]
var route:=-1
var sacks:=0
var note:=""

func reset():
	vow=-1
	stamp=false
	loaf=false
	apples=0
	packed=false
	plates=[0,0]
	route=-1
	sacks=0
	note=""

func write(cfg):
	cfg.set_value("saga","lait34",[vow,stamp,loaf,apples,plates.duplicate(),route,sacks,packed])

func read_save(s,cfg):
	if not s.field.step or s.current() not in IDS or s.receipt:return
	var a=cfg.get_value("saga","lait34",[])
	if not a is Array or a.size()!=8:return
	if s.current()==1:
		if a[0] is int and a[0] in [0,1]:
			vow=a[0]
			stamp=is_same(a[1],true)
		return
	loaf=is_same(a[2],true)
	if a[3] is int:apples=clampi(a[3],0,3)
	if not loaf or apples!=3 or not is_same(a[7],true):return
	packed=true
	if a[5] is int and a[5] in [0,1] and s.decision in [-1,a[5]]:route=a[5]
	if route==0 and a[4] is Array and a[4].size()==2 and a[4].all(func(v):return v is int and v in [0,1,2,3]):plates=a[4].duplicate()
	if route==1 and a[6] is int:sacks=clampi(a[6],0,3)

func hint(i:int)->String:
	if i==1:return "Лаит у входа в квартал" if vow<0 else "Храм · книга поминовения"
	if not packed:return "Рынок · лоток пекаря"
	if route==1:return "Подвал · мука для обоза"
	return "Таверна · котёл для смены"

func site(i:int)->String:
	if i==1:return "city" if vow<0 else "temple"
	if not packed:return "market"
	return "cellar" if route==1 else "inn"

func key(i:int)->String:
	var room:=site(i)
	return "companion" if room=="city" else SITES[room][0]

func here(s)->bool:
	var l=s.g.locals
	if not l.active or l.region!=0 or not s.field.playing(s):return false
	var i:int=s.current()
	if i not in IDS or site(i)!=l.kind:return false
	if l.kind=="city" and l.visitor!="Лаит":return false
	return l.near(key(i))

func route_key(l)->String:
	var s=l.g.saga
	if l.region!=0:return "exit"
	var room:=site(s.current())
	if l.kind==room:return key(s.current())
	if l.kind=="city":return room
	return "exit"

func install(l):
	if not l.active or l.region!=0 or not SITES.has(l.kind):return
	var s=l.g.saga
	var i:=1 if l.kind=="temple" else 2
	var current:bool=s.field.playing(s) and s.current()==i
	var result:int=s.field.choice.get(i,-1)
	if result<0 and (not current or site(i)!=l.kind):
		var old:Node=l.root.get_node_or_null("Lait34")
		if old:
			old.free()
			l.sites.erase(SITES[l.kind][0])
		return
	var row:Array=SITES[l.kind]
	var title:String=row[1] if result<0 else TITLES[i][result]
	l.sites[row[0]]={"key":row[0],"title":title,"pos":row[2]}
	var prop:=l.root.get_node_or_null("Lait34") as MeshInstance3D
	if not prop:
		prop=MeshInstance3D.new()
		prop.name="Lait34"
		l.root.add_child(prop)
		prop.material_override=l.streets._material._material
		prop.position=row[3]
	var side:int=s.traces.get(1,-1) if i==1 else result
	prop.mesh=Table.new().model(self,l.kind,side)
	if result>=0 and l.kind=="inn" and result==0 and not l.root.has_node("SecondShift"):
		var guest=l.g.wild.Npc.new()
		guest.name="SecondShift"
		l.root.add_child(guest)
		guest.setup("smith")
		guest.position=Vector3(5.52,0,2.38)
		guest.rotation.y=PI

func meet(l,k:String)->bool:
	var s=l.g.saga
	if k=="companion":
		if s.current()!=1 or not here(s):return false
		l.g.emit_event("talk",0,"Лаит")
	elif k.begins_with("lait34_"):
		if not SITES.has(l.kind) or SITES[l.kind][0]!=k:return false
		var i:=1 if l.kind=="temple" else 2
		if s.field.choice.has(i):
			l.g.note(WORDS[i][s.field.choice[i]],5.)
			return true
		if not here(s):
			l.g.note(hint(s.current()) if s.current() in IDS else "Лаит уже ушёл.")
			return true
	else:return false
	note=""
	s.open()
	return true

func _proof(s)->String:
	if s.traces.get(0)==0:return "cord"
	if s.traces.get(0)==1:return "signal"
	return "register" if s.answers[0]==1 else "name"

func _finish(s,side:int):
	var i:int=s.current()
	if side not in [0,1] or s.decision not in [-1,side]:return
	if i==1 and (vow<0 or not stamp):return
	if i==2 and (not loaf or apples!=3 or route!=side):return
	var answer:=vow if i==1 else -1
	s.trace_count=s.trace_needed()
	s.decision=side
	s.field.choice[i]=answer if i==1 else side
	s.field.reset()
	s._resolve(answer)
	install(s.g.locals)

func act(s,cmd:String):
	var l=s.g.locals
	if cmd=="lead":
		if not l.active:return
		var k:=route_key(l)
		if l.sites.has(k):
			s.g.panel("")
			l._approach(k)
		return
	if not here(s):return
	note=""
	match l.kind:
		"city":
			if cmd not in ["family","shield"]:return
			vow=int(cmd=="shield")
			s.g.panel("")
			s.g.note("Храм · найди книгу поминовения",3.)
		"temple":
			if cmd in ["cord","signal","register","name"]:
				if cmd==_proof(s):stamp=true
				else:note="Жрец отложил перо. Вспомни, с чем ты вышел от гонцов."
			elif cmd in ["write","rift"] and stamp:
				_finish(s,int(cmd=="rift"))
				return
		"market":
			if cmd=="bread":loaf=not loaf
			elif cmd=="apple":apples=mini(3,apples+1)
			elif cmd=="return":apples=maxi(0,apples-1)
			elif cmd=="pack":
				if loaf and apples==3:
					packed=true
					s.g.panel("")
					s.g.note("Таверна · отнеси еду повару",3.)
				else:note="Лаит  ·  Не хватит на двоих. Хлеб делится на три."

		"inn":
			if route<0:
				if cmd not in ["cook","cart"]:return
				var desired:=int(cmd=="cart")
				if s.decision not in [-1,desired]:return
				route=desired
				if route==1:
					s.g.panel("")
					s.g.note("Проверь мешки с мукой в подвале",3.)
			elif route==0:
				if cmd=="empty":plates=[0,0]
				elif cmd in ["left","right"]:
					var n:=int(cmd=="right")
					if plates[n]<3:plates[n]+=1
					else:note="Другая миска пока пуста." if not plates[1-n] else "В эту миску больше не входит."
				elif cmd=="serve":
					if plates==[3,3]:
						_finish(s,0)
						return
					note="Сначала разлей шесть порций поровну."
		"cellar":
			if cmd in ["dry","wet"]:
				sacks|=1 if cmd=="dry" else 2
				note="Пыль легко стряхивается. Шпагат сухой." if cmd=="dry" else "Мука в комках. Под швом чёрный налёт."
			elif cmd in ["west","east"]:
				if sacks!=3:note="Проверь швы на обоих мешках."
				elif cmd=="east":note="Сырые мешки на востоке. Этот путь затоплен."
				else:
					_finish(s,1)
					return
	if l.kind!="city":install(l)
	s.g.save_game()

func _button(h,id:String,label:String,mid:Vector2,w:float,bright:=false):
	h.button("saga_field_"+id,label,mid,w,bright,60)

func draw(h,s,p:Vector2):
	var mid:=p+Vector2(329,0)
	var r=s.reader
	var l=s.g.locals
	var i:int=s.current()
	var current:=here(s)
	r._fit(h,hint(i),mid.x,p.y+38,607,h.HIGHLIGHT,h.TITLE,31)
	var text:=""
	if not current:
		text="Иди по кварталу пешком. Путеводитель приведёт к следующей двери. Внутри подойди к нужному месту."
		if i==1 and vow>=0:text="Лаит  ·  Пока я учился дышать в этом теле, жрец успел записать меня в мёртвые. Исправишь?"
		if i==2 and packed:text="У тебя шесть порций. Повар в таверне ждёт Лаита к началу смены." if route<0 else "В погреб принесли муку с двух дорог. Какой обоз придётся развернуть?"
		if l.active and l.sites.has(route_key(l)):
			_button(h,"lead","Идти · "+l.sites[route_key(l)].title,mid+Vector2(0,266),518,true)
	elif i==1:
		if l.kind=="city":
			text="Лаит  ·  Мама спросит, как я здесь подписываюсь. Если скажешь ей «Глеб», она решит, что ты знал меня до Срыва."
			_button(h,"family","Передам письмо семье",mid+Vector2(0,224),506,true)
			_button(h,"shield","Оставлю номер в тайне",mid+Vector2(0,302),506)
		elif not stamp:
			text="Жрец  ·  «Смерть засвидетельствована». А ты говоришь, что он жив. Что осталось от первого жетона?"
			var evidence:=["cord","signal","register","name"]
			for j in 4:
				_button(h,evidence[j],["Синий шнурок","Три удара и два","Копия журнала","Имена родных"][j],mid+Vector2(-145+290*(j%2),217+74*floori(j/2.)),272)
		else:
			text="Жрец  ·  У меня одна свободная строка. Запишу, что Глеб теперь Лаит. Или оставлю номер пустым и поставлю отметку о Срыве."
			if s.decision!=1:_button(h,"write","Вписать оба имени",mid+Vector2(0,219),490,true)
			if s.decision!=0:_button(h,"rift","Поставить отметку о Срыве",mid+Vector2(0,299),490)
	elif l.kind=="market":
		var welcome:="Пекарь  ·  Мать Глеба попросила оставить вам хлеб." if s.answers[1]==0 else "Пекарь  ·  На имя Лаита? Номер не спрашиваю."
		text=welcome+" На двоих шесть порций. Хлеб даёт три, яблоко одну."
		for k in 6:
			var pos:=mid+Vector2((k-2.5)*69,190)
			h.draw_circle(pos,27.,Color("3b281f"))
			h.draw_circle(pos,27.,h.GOLD,false,2.)
			if k<apples:h.draw_circle(pos,17.,Color("dd6546"))
			elif loaf and k<apples+3:h.draw_rect(Rect2(pos-Vector2(18,11),Vector2(36,22)),Color("efba65"))
		for k in 3:_button(h,["bread","apple","return"][k],["Убрать хлеб" if loaf else "Хлеб","+ Яблоко","− Яблоко"][k],mid+Vector2((k-1)*193,273),180)
		_button(h,"pack","Взять для смены",mid+Vector2(0,341),361,true)
	elif l.kind=="inn" and route<0:
		text="Повар  ·  Видел вашу приписку в храме. Эй, Лаит! Хочешь отработать обед? Я сам так первый котёл заработал." if s.traces.get(1)==0 else "Повар  ·  Деньги Лаита здесь не ходят. Пускай отдаст работой. Я сам так первый котёл заработал."
		if s.decision!=1:_button(h,"cook","Накормить следующую смену",mid+Vector2(0,219),502,true)
		if s.decision!=0:_button(h,"cart","Проверить дорогу обоза",mid+Vector2(0,299),502)
	elif l.kind=="inn":
		text="Лаит  ·  Пока моя мана возвращается, накормим двоих. Всем поровну. И до дна."
		for k in 2:
			var pos:=mid+Vector2(-146+k*292,190)
			h.draw_arc(pos,56,0.,PI,20,h.BRASS,5.,true)
			for j in plates[k]:h.draw_line(pos+Vector2(-28-9*j,39-15*j),pos+Vector2(28+9*j,39-15*j),Color("eda553"),10.)
			_button(h,["left","right"][k],["Каменщик","Ученица"][k],pos+Vector2(0,95),257)
		_button(h,"empty","В котёл",mid+Vector2(-133,356),194)
		_button(h,"serve","Подать",mid+Vector2(111,356),244,true)
	else:
		text="Возчик  ·  Восточный и западный обоз везут одинаковую муку. Проверь швы и скажи, по какой дороге вести следующую телегу."
		for k in 2:
			_button(h,["dry","wet"][k],["Западный мешок","Восточный мешок"][k]+("  ✓" if sacks&(1<<k) else ""),mid+Vector2(-142+k*284,219),273)
			_button(h,["west","east"][k],["На запад","На восток"][k],mid+Vector2(-142+k*284,292),273,true)
	r._paragraph(h,text,p+Vector2(36,71),586,91 if i==2 and current else 113)
	var line:=note
	if line=="" and i==1 and current and l.kind=="temple" and not stamp:
		line={"cord":"Мать держала его в руке.","signal":"Связист записал ритм.","register":"Дежурная сняла копию.","name":"Ты отправился к родным."}[_proof(s)]
	if line!="" and current:
		var y:=230 if i==2 and l.kind=="market" else 166 if i==2 and l.kind=="inn" and route==0 else 351
		r._fit(h,line,mid.x,p.y+y,576,h.GOLD,h.BODY,18)
	_button(h,"resume","К герою",mid+Vector2(-122,424),275)
	_button(h,"battle","Обычный путь",mid+Vector2(147,424),239)

class Table extends "res://wild/places/atelier.gd":
	func model(scene,kind:String,side:int)->Mesh:
		rng.seed=34002
		match kind:
			"temple":
				for k:float in S:
					box(k*.442,-.49,0,.109,.98,.173,OAK,WOOD)
					box(k*.442,-.888,0,.226,.144,.638,BEAM,WOOD)
				box(0,0,0,1.12,.082,.694,BEAM,WOOD)
				for k:float in S:
					box(k*.253,.066,0,.481,.061,.618,IVORY,WOOD)
					for j in 5:box(k*.26,.101,-.223+j*.109,.281+.049*cos(j),.012,.022,SOOT)
				if side==0:rod(Vector3(-.402,.118,-.167),Vector3(.317,.119,.263),.046,WATER_BLUE,CLOTH,6)
				elif side==1:band(.294,.144,.113,.112,.052,ROSE,WOOD,10)
				else:jewel(.36,.113,.162,.082,BRASS)
			"market":
				for k:float in S:rod(Vector3(-.254,-.584,.474*k),Vector3(.364,-.042,.474*k),.063,BEAM)
				box(0,0,0,.92,.072,1.39,BEAM,WOOD)
				if scene.loaf or side>=0:
					band(-.05,.305,.051,.294,.178,OAK,WOOD,13)
					for j in 3:box(-.05,.235,.171+j*.137,.377,.024,.032,IVORY,WOOD)
				for j in (scene.apples if side<0 else 3):
					band(-.289+j*.288,-.334,.054,.124,.168,ROSE,WOOD,9)
					rod(Vector3(-.289+j*.288,.213,-.334),Vector3(-.253+j*.288,.322,-.334),.019,BEAM,WOOD)
			"inn":
				box(0,-.035,0,1.755,.064,.621,BEAM,WOOD)
				for k:float in S:box(.813*k,-.179,0,.101,.277,.345,OAK,WOOD)
				for k in (3 if side==0 else 2):
					var x:=(k-1)*.552
					ring(x,0,.0,.138,.213,.242,IRON,METAL,11)
					ring(x,0,.213,.242,.213,.222,BRASS,METAL,11)
					if side==0 or (k<2 and scene.plates[k]):band(x,0,.086,.17,.052,FIRE,WOOD,10)
			"cellar":
				for k in 2:
					var x:=(k-.5)*.638
					var y:=.31 if k==1 and side==1 else .67
					ring(x,0,0,.212,y,.336,IVORY if not k else Color("9e805d"),WOOD,11)
					ring(x,0,y,.336,y+.12,.116,IVORY,WOOD,11)
					band(x,0,y+.12,.119,.079,ROSE if k else PINE,CLOTH,10)
		return finish()
