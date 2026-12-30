extends RefCounted

const ID:=102
const REGION:=30
const KEY:=408
const VALVE:=205
const SITES:=["gates102_ash","gates102_wall"]
const TITLES:=["Меловая пыль у чаши","Следы вдоль стены"]
const CLUES:=[
	"В круге нет отпечатков. Мел ложится на невидимые жилы: проход к чаше годится только для отвода ловушки.",
	"Свежие следы уходят вдоль стены. На выступах есть место для ног. Здесь можно провести людей по одному."
]
const MARKS:=["Меловой отвод у чаши","Шнур на тропе вдоль стены"]
const REPORT:=[
	"Асмодей оставил чашу как приманку. Отряд вывел выброс в пустой рукав и оставил мел для тех, кто пойдёт следом.",
	"Асмодей оставил чашу как приманку. Отряд провёл людей вдоль стены и натянул шнур над безопасной тропой."
]
const FOLLOW:=[
	"Андрей перенёс на карту меловой отвод. Разведчики смогут перехватить резерв у пустого рукава.",
	"Андрей перенёс на карту путь вдоль стены. Спасатели смогут выводить людей по одному."
]
const CHANNELS:=["Отвод к пустому рукаву","Обход вдоль стены"]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and not s.ready()

static func found(s)->int:return s.witness.progress.get(KEY,0)&3

static func choice(s)->int:
	return s.witness.history.get(KEY,[REGION,"city",scout(s)])[2]

static func scout(s)->int:
	var f=s.fittings
	return f.Scouts101.method(s) if f.archive.has(f.Scouts101.CORE) else 1

static func hint(s)->String:
	if found(s)==3:return "Вернись к источнику и выбери, где провести отряд."
	return "Проверь меловую пыль у чаши и отпечатки вдоль стены."

static func install(l):
	if l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var working:=live(s)
	var chosen:int=choice(s) if s.witness.history.has(KEY) else -1
	var used:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=int(bool(found(s)&(1<<i))) if working else (2 if i==chosen else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			at=l.sites[key].pos
			if l.sites[key].state==state:
				used.append(at)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():
			at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i+scout(s),used,SITES)
		used.append(at)
		var n:=MeshInstance3D.new()
		n.name=key
		n.position=Vector3(at.x,0.,at.y)
		n.mesh=Art.new().outside(i,state)
		n.material_override=l.streets._material._material
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(n)
		l.sites[key]={"key":key,"title":MARKS[i] if state==2 else TITLES[i],"node":n,"pos":at,"state":state}

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(REPORT[i],6.)
	elif live(s):
		s.witness.progress[KEY]=found(s)|(1<<i)
		l.g.note(CLUES[i],6.)
		l.g.save_game()
		install(l)
	return true

static func act(p,s,cmd:String):
	if cmd not in ["drain","footpath"]:return
	if found(s)!=3:
		p.problem="Осмотри оба места. По одной улике отряд не пойдёт."
	else:
		var side:=int(cmd=="footpath")
		p.problem=""
		s.witness.history[KEY]=[REGION,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,REPORT[side],"Лаит")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Хозяин открытых ворот",m.x,m.y+40,576,h.GOLD,h.TITLE,29)
	r._paragraph(h,hint(s),o+Vector2(43,66),571,76)
	for i in SITES.size():
		r._paragraph(h,CLUES[i] if found(s)&(1<<i) else TITLES[i]+" · ещё не осмотрено",o+Vector2(43,137+76*i),570,68)
	var echo:String=s.echo(ID)
	if not echo.is_empty():r._paragraph(h,echo,o+Vector2(43,291),570,61)
	p.button(h,m,"drain","Отвести ловушку", -145,387,270,found(s)==3 and scout(s)==0)
	p.button(h,m,"footpath","Пройти у стены",145,387,270,found(s)==3 and scout(s)==1)
	r._fit(h,p.problem,m.x,m.y+443,575,h.GOLD,h.BODY,18)

static func turn(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"inspect":a[1]=1
		"drain","wall":
			if a[1]>0:a[1]=2+int(cmd=="wall")
			else:f.notice="Проверь, куда уходят жилы."
		"open":
			if a[1]==2+choice(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Этот затвор подаст магию прямо в ловушку."
		_:return
	f.work[VALVE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_valve(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Сытый источник",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Две керамические жилы уходят под шпили. Сверь их с маршрутом отряда наверху, чтобы открыть затвор безопасно.",o+Vector2(43,80),575,101)
	var message:="Жилы ещё не осмотрены."
	if a[1]>0:message=REPORT[choice(s)]
	r._paragraph(h,message,o+Vector2(43,180),575,78)
	f.btn(h,m,0,3,"inspect","Осмотреть жилы")
	f.btn(h,m,1,3,"drain",CHANNELS[0])
	f.btn(h,m,2,3,"wall",CHANNELS[1])
	f.btn(h,m,0,1,"open","Повернуть затвор",363)
	r._fit(h,f.notice,m.x,m.y+428,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func outside(i:int,state:int)->Mesh:
		rng.seed=1027+i
		for j in 4:
			var x:=-.44+j*.29
			var z:=.16*float(j%2)-.12
			ashlar(Vector3(x,.031,z),Vector3(.247,.063,.36),.027,Color("5b463b"),STONE)
			if i==0:
				var dust:=Color("c2ae91") if state>0 else Color("8b7a66")
				for k in 3:
					var offset:=-.06+k*.053
					box(x+offset,.069,z+.092*float(k-1),.068,.012,.112,dust,STONE)
			else:
				for k in 2:
					ashlar(Vector3(x+.09*k,.068,z-.077+.12*k),Vector3(.083,.015,.16),.008,Color("74604a") if state>0 else BEAM,STONE)
		if state==2:
			for x:float in [-.58,.58]:
				rod(Vector3(x,.04,.11),Vector3(x,.71,.11),.037,OAK,WOOD,8)
			if i==0:box(0.,.56,.11,.62,.37,.08,IVORY,CLOTH)
			else:rod(Vector3(-.58,.64,.11),Vector3(.58,.64,.11),.027,Color("c07f43"),CLOTH,8)
		return finish()

	func valve(side:int,done:bool)->Mesh:
		rng.seed=1029
		ashlar(Vector3(0.,.25,0.),Vector3(1.33,.49,.60),.056,Color("59463a"),STONE)
		for j in 2:
			var x:=-.34+.68*j
			var tube:=Color("79b8a7") if j==side and done else Color("9f6343")
			rod(Vector3(x,.16,.19),Vector3(x,.97,.19),.103,tube,METAL,12)
			rod(Vector3(x,.97,.19),Vector3(x,.97,-.28),.103,tube,METAL,12)
			band(x,.19,.74,.131,.067,BRONZE,METAL,12)
			jewel(x,.98,.27,.052,IVORY if j==side and done else SOOT,METAL)
		return finish()
