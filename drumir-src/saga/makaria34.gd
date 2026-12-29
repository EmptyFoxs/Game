extends RefCounted

# Two independent vows. A listener can leave halfway through a watch,
# gather a shed scale outside, or read a different chapter and return.
const Menu=preload("res://saga/watch16.gd")
const IDS:=[49,50]
const TITLES:={49:["Семь колец","Смена до рассвета"],50:["Первая царапина","Пропущенный удар"]}
const LORE:={49:[
	"Череп снял перчатку. «А мне можно без звания?» В медный круг поставили пустую чашку. К утру в ней оказалось семь колец добровольцев.",
	"Часовой вычеркнул из списка сына и вписал себя. Сын вернул своё имя во вторую смену. Впервые они встретились на посту."],
	50:["Из щели показался прозрачный коготь. Макария спрятала дрожащую руку в твою ладонь. «Ему уже тепло. Можно я тоже?»",
	"На каждом пропущенном ударе крошечное сердце ждало ответа из соседней колыбели. По храмам разослали пары счётных нитей."]}
const STAND:="mak34_watch"
const BOOTH:="mak34_porch"
const COT:=["mak34_west","mak34_east"]
const POST:=Vector2(2.14,10.3)
const PORCH:=[Vector2(-3.19,4.46),Vector2(-9.2,10.55)]
const CRADLES:=[Vector2(-3.2,3.62),Vector2(3.2,3.62)]
const NAMES:=["Западная колыбель","Восточная колыбель"]
const WIND:=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]
const BEATS:=["I","II","III","IV"]
var chosen:=-1
var stage:=0
var pad:=Rect2()
var carrier:MeshInstance3D

func reset():
	if is_instance_valid(carrier):carrier.free()
	carrier=null
	chosen=-1
	stage=0
	pad=Rect2()

func write(cfg):
	cfg.set_value("saga","makaria34",[chosen,stage])

func read_save(s,cfg):
	reset()
	if s.current() not in IDS or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","makaria34",[])
	if not a is Array or a.size()!=2 or not a[0] is int or not a[1] is int:return
	if a[0] not in [-1,0,1]:return
	if a[0]<0:
		if s.current()==49 and s.accounts.told.has(49):stage=1
		return
	if s.current()==49:
		if not s.accounts.told.has(49) or a[1] not in [2,3]:return
	elif a[1] not in range(4):return
	chosen=a[0]
	stage=a[1]

func active(s,i:int)->bool:return s.current()==i and s.field.playing(s)
func upper(s)->bool:return s.field.choice.get(48,0)==1
func night(s)->bool:return s.answers.size()>49 and s.answers[49]==1
func weak(s)->int:return int(upper(s))
func first(s)->int:return int(upper(s))^int(night(s))
func pulse(s)->int:return (first(s)+2*int(s.traces.get(49)==1))%4
func edge(s)->int:return (stage+2*weak(s)+int(s.decision==0))%4
func late(s)->bool:return upper(s)!=(s.decision==1)
func side_for(s)->int:return weak(s) if chosen!=1 or stage>0 else 1-weak(s)

func echo(s,i:int)->String:
	if i==50:
		var row:="На пороге семь колец. Из кладки доносится восьмой стук." if not night(s) else "Часовой зовёт сына. В люльке сбился такт."
		if s.traces.get(49)==0:return row+" Жрица накрыла колыбель."
		if s.traces.get(49)==1:return row+" Дозор поднял чёрный флаг."
		return row
	var text:="Эрик находит царапину на мифриле. Такой же след оставил маленький коготь." if s.answers[50]==0 else "Эрик приложил к руде счётную нить. Один из слитков гудит в такт кладке."
	if s.traces.get(50)==0:return text+" На шерсти блестит чешуя."
	if s.traces.get(50)==1:return text+" Вторая проба теплее."
	return text

func begin(s):
	if s.current()==49 and s.accounts.told.has(49):stage=1
	s._locate()
	s.g.note(hint(s),3.)

func heard(s):
	if stage!=0 or not s.accounts.told.has(49):return
	stage=1
	s.g.save_game()

func hint(s)->String:
	if s.current()==49:
		if stage==0:return "Макария · площадь Первохрама"
		if stage==1:return "Присяга · выбери смену"
		if stage==2:return "Отобрать кольца у крыльца" if chosen==0 else "Сменить караул у рынка"
		return "Вступить в круг без звания" if chosen==0 else "Повесить табель на посту"
	if chosen<0:return "Храм · Макария у кладки"
	if stage==3:return "Макария · передать смену"
	return NAMES[side_for(s)]+(" · тепло" if chosen==0 else " · пульс")

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=18:return "exit"
	var s=l.g.saga
	if s.current()==49:
		if l.kind!="city":return "exit"
		if stage==0:return s.accounts.route(l) if s.accounts.route(l)!="" else "companion"
		return "companion" if stage==1 else BOOTH if stage==2 else STAND
	if l.kind=="city":return "temple"
	if l.kind!="temple":return "exit"
	return "temple" if stage==3 or chosen<0 else COT[side_for(s)]

func _clear(l,key:String):
	if not l.sites.has(key):return
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func _make(l,key:String,label:String,at:Vector2,stamp:Array,mesh:Mesh):
	l.g.saga.field.cup._prop(l,key,label,at,Vector2.ZERO,mesh)
	l.sites[key].stamp=stamp

func carry(l,p:Vector2):
	if not is_instance_valid(carrier):return
	var orbit:Vector2=l.g.face.orthogonal()*.68+l.g.face*.3
	carrier.position=Vector3(p.x+orbit.x,.43+.033*sin(l.g.elapsed*5.),p.y+orbit.y)

func install(l):
	if not l.active or l.region!=18 or l.kind not in ["city","temple"]:return
	var s=l.g.saga
	var c=s.field.choice
	if l.kind=="city":
		var showing:=active(s,49) and chosen>=0
		var watch:int=c.get(49,-1)
		if showing:watch=chosen
		var trace:int=s.decision if showing else s.traces.get(49,-1)
		if watch<0:_clear(l,STAND)
		else:
			var state:=[watch,trace,stage if showing else 4,c.get(50,-1)]
			if l.sites.get(STAND,{}).get("stamp")!=state:
				var label:String=TITLES[49][watch] if not showing else "Круг у храма" if watch==0 else "Пост у храма"
				_make(l,STAND,label,POST,state,Art.new().post(watch,trace,not showing,c.get(50,-1)))
		if showing and stage==3 and chosen==0:
			if not is_instance_valid(carrier) or carrier.get_parent()!=l.root:
				if is_instance_valid(carrier):carrier.free()
				carrier=MeshInstance3D.new()
				carrier.mesh=Art.new().bowl()
				carrier.material_override=l.streets._material._material
				carrier.name="Heirloom49"
				carrier.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.root.add_child(carrier)
			carry(l,l._pos())
		elif is_instance_valid(carrier):
			carrier.free()
			carrier=null
		if not showing or stage!=2:_clear(l,BOOTH)
		elif l.sites.get(BOOTH,{}).get("stamp")!=[chosen]:
			_make(l,BOOTH,"Чаша новобранцев" if chosen==0 else "Скамья Ветеранов",PORCH[chosen],[chosen],Art.new().porch(chosen))
		return
	var working:=active(s,50)
	var result:int=c.get(50,-1)
	var show:=working or result>=0
	var old=l.root.get_node_or_null("Makaria50")
	if show and not old:
		old=l.g.castbook.spawn(l.root,"Макария",Vector2(-1.06,-1.34))
		old.name="Makaria50"
	if not show and old:old.free()
	for i in 2:
		var key:String=COT[i]
		if not show:
			_clear(l,key)
			continue
		var trace:int=s.decision if working else s.traces.get(50,-1)
		var state:=[result,stage,chosen,trace,night(s),weak(s)]
		if l.sites.get(key,{}).get("stamp")==state:continue
		var marked:=i==weak(s)
		var label:String=TITLES[50][result] if marked and result>=0 else NAMES[i]
		_make(l,key,label,CRADLES[i],state,Art.new().shell(marked,stage if working else 3,result if result>=0 else chosen,trace,night(s)))

func near(s)->bool:
	var l=s.g.locals
	if not l.active or l.region!=18 or not s.field.playing(s):return false
	if s.current()==49 and (l.kind!="city" or stage==0):return false
	if s.current()==50 and l.kind!="temple":return false
	return l.near(route(l))

func use(l,key:String)->bool:
	var s=l.g.saga
	if l.kind=="city" and key==STAND and s.field.choice.has(49):
		var read:String=LORE[49][s.field.choice[49]]
		if s.field.choice.has(50):read="У поста лежит сброшенная скорлупа." if s.answers[50]==0 else "Смена сдана. У двоих на запястьях одинаковые счётные нити."
		l.g.note(read,5.)
		return true
	if l.kind=="temple" and key in COT and s.field.choice.has(50):
		l.g.note(LORE[50][s.field.choice[50]] if key==COT[weak(s)] else "Тише. В соседнем гнезде кто-то отвечает.",5.)
		l.g.ring(l.sites[key].pos,.67,Color("ffd571"),.57)
		return true
	if not (active(s,49) and l.kind=="city" and stage>0 and key in ["companion",BOOTH,STAND]) and not (active(s,50) and l.kind=="temple" and key in ["temple",COT[0],COT[1]]):return false
	if key!=route(l):
		l.g.note(hint(s),4.)
		return true
	if s.current()==49 and stage==3 and chosen==0 and l._pos().distance_to(POST)>.83:
		l.g.note("Встань в медный круг с чашей",4.)
		return true
	s.field.note=""
	s.open()
	var line:=talk(s)
	var who:="Макария"
	if "  ·  " in line:
		who=line.get_slice("  ·  ",0)
		line=line.get_slice("  ·  ",1)
	s.g.trail.speech.say(s.g.trail,line,who)
	return true

func tick(l,p:Vector2):
	var s=l.g.saga
	if not active(s,49) or stage!=3 or chosen!=0:return
	carry(l,p)
	if p.distance_squared_to(POST)<.83*.83:
		l.stop()
		finish(s)

func finish(s):
	var i:int=s.current()
	var pick:=chosen
	if pick<0 or stage!=3 or not near(s):return
	s.field.choice[i]=pick
	s.field.reset()
	s._resolve(pick)
	install(s.g.locals)
	if s.g.page!="saga":s.open()

func talk(s)->String:
	if s.current()==49:
		if stage==0:return "Макария ждёт на площади. У кого Череп спросил разрешения присягнуть от имени всего клана?"
		if stage==1:
			var line:="Значит, их даже не спросили." if s.accounts.told.get(49)==1 else "Ты тоже говоришь за тех, кого сюда не позвали."
			return "Макария  ·  "+line+" До рассвета нужны двое. Кто пойдёт будить вторую смену?"
		if stage==2:
			if chosen==0:
				var mark:="две зарубки" if s.accounts.told.get(49)==1 else "одну зарубку"
				return "Новобранец  ·  Капитан сдал кольца за весь отряд. Кто пришёл сам, оставил "+mark+" внутри ободка. Остальные верни."
			var helper:="Жрица" if s.decision==0 else "Ветеран"
			return "Новобранец  ·  "+helper+(" дежурит с вечера. К утру заступит отец. Когда ставишь меня?" if late(s) else " дежурит с полуночи. Утром встанет отец. Когда ставишь меня?")
		if chosen==0:return "Череп  ·  Места семь. Колец шесть. Встанешь с нами в круг без звания?"
		return "Череп  ·  Да я сам записал сына в строй. А он взял карандаш и подписался ещё раз. Теперь своей рукой."
	if chosen<0:
		var cause:="С башни ударил ток. На восточной скорлупе остался ожог." if upper(s) else "Жар снизу обжёг западную скорлупу."
		return "Макария  ·  "+cause+" Чувствуешь? Когда он замирает, я тоже забываю дышать."
	if stage==3:return "Макария  ·  Я богиня лёгкой смерти. И вот сижу, считаю каждое его дыхание. Побудь ещё. Мне страшно ошибиться."
	if chosen==0:return "Макария  ·  Проведи от золотого края к сердцу. Если пальцы дрожат, коснись знака ладони. Я подержу твою руку."
	if stage==0:return "Караульный  ·  Тут скорлупа цела. Запомни рисунок дыхания. На соседней нити одного удара не хватает."
	return "Макария  ·  Укажи место, где нить замолкает. Верхний ряд взят со здоровой скорлупы."

func leave(s):
	s.field.note=""
	s.g.panel("")
	install(s.g.locals)
	s.g.save_game()
	s.g.note(hint(s),3.)

func stroke(s,where:Vector2,delta:Vector2):
	if not active(s,50) or chosen!=0 or stage>=3 or not near(s) or s.view!="chapter":return
	var start:=where-pad.get_center()
	var goal:Vector2=WIND[edge(s)]
	if start.dot(goal)<58. or (start+delta).length()>54.:
		s.field.note="Начни с золотого края. Закончи в центре."
		return
	warm(s)

func warm(s):
	stage+=1
	s.field.note=""
	install(s.g.locals)
	s.g.save_game()
	if stage==3:leave(s)

func act(s,k:String):
	if k=="map":
		if s.g.locals.active:s.g.locals._menu("sites")
		else:s.field.briar.preview(s)
		return
	if k=="old" and chosen<0:
		s.field.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	s.field.note=""
	if s.current()==49:
		if stage==1 and k in ["voters","list"]:
			chosen=int(k=="list")
			stage=2
			leave(s)
		elif stage==2:
			if chosen==0:
				if k not in ["one","two","all"]:return
				if k=="all" or (k=="two")!=(s.accounts.told.get(49)==1):
					s.field.note="Эти сдал капитан. Проверь внутренний край."
					return
			if chosen==1:
				if k not in ["dusk","midnight"]:return
				if (k=="midnight")!=late(s):
					s.field.note="Двое на одной смене. Кто останется во второй?"
					return
			stage=3
			leave(s)
		elif stage==3 and chosen==1 and k=="post":finish(s)
		return
	if chosen<0:
		if k not in ["palm","count"]:return
		chosen=int(k=="count")
		leave(s)
	elif stage==3:
		if k=="stay":finish(s)
	elif chosen==0:
		if k=="hand":warm(s)
	elif stage==0:
		if k=="listen":
			stage=1
			leave(s)
	elif k in ["0","1","2","3"]:
		var match_id:=(pulse(s)+stage-1)%4
		if int(k)!=match_id:
			s.field.note="Здесь удар слышен. Ищи разрыв в нижнем ряду."
			return
		stage+=1
		install(s.g.locals)
		if stage==3:leave(s)
		else:s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var line:=talk(s)
	var here:=near(s)
	pad=Rect2()
	if not here:
		if s.current()==49 and stage==0:pass
		elif s.current()==49 and chosen==0 and stage==3:pass
		else:line="Следующий шаг  ·  "+hint(s)+". Подойди к месту в Первохраме."
	elif s.current()==49:
		if stage==1:
			Menu.button(h,m,"voters","Добровольцы",-145,278)
			Menu.button(h,m,"list","Караул",145,278)
		elif stage==2:
			if chosen==0:
				for i in 3:
					var x:=(i-1)*187
					var c:=m+Vector2(x,218)
					if i<2:
						h.draw_arc(c,31.,0,TAU,32,h.GOLD,8.,true)
						for j in i+1:
							var off:=Vector2(11*j-5.5*i,0)
							h.draw_line(c+off+Vector2.UP*24,c+off+Vector2.UP*35,Color("282124"),4.,true)
					else:
						for j in 3:h.draw_arc(c+Vector2((j-1)*23,0),19.,0,TAU,24,h.BRASS,4.,true)
					Menu.button(h,m,["one","two","all"][i],["Первая","Вторая","Весь отряд"][i],x,172,301)
			else:
				Menu.button(h,m,"dusk","До полуночи",-145,278)
				Menu.button(h,m,"midnight","После полуночи",145,278)
		elif chosen==1:Menu.button(h,m,"post","Повесить список",0,392)
	elif chosen<0:
		Menu.button(h,m,"palm","Согреть руками",-145,278)
		Menu.button(h,m,"count","Считать пульс",145,278)
	elif stage==3:Menu.button(h,m,"stay","Остаться рядом",0,389)
	elif chosen==0:
		var c:=m+Vector2(-80,247)
		pad=Rect2(c-Vector2(118,104),Vector2(236,208))
		h.draw_circle(c,92,Color("215059"))
		for i in 4:
			var v:Vector2=WIND[i]
			h.draw_line(c+v*74,c+v*26,h.GOLD if i==edge(s) else h.BRASS,5.,true)
			h.gem(c+v*83,15,h.GOLD if i==edge(s) else Color("407481"))
		h.gem(c,21,h.IVORY)
		if s.plaza.working==50 and s.plaza.pointer!=-20:h.draw_line(s.plaza.start,s.plaza.start+s.plaza.arrow.limit_length(194),h.GOLD,6.,true)
		Menu.button(h,m,"hand","Ладонь",165,182,250)
		s.reader._fit(h,"Тепло  %d / 3"%stage,m.x+165,m.y+182,165,h.GOLD,h.BODY,22)
	else:
		for j in 4:
			var x:float=(j-1.5)*135.
			for r in (1 if stage==0 else 2):
				var v:=m+Vector2(x,166+r*49)
				var gap:bool=r==1 and j==(pulse(s)+stage-1)%4
				h.draw_line(v+Vector2(-54,0),v+Vector2(54,0),h.BRASS,2.)
				if not gap:
					h.draw_polyline(PackedVector2Array([v+Vector2(-34,0),v+Vector2(-10,0),v+Vector2(0,-22),v+Vector2(11,12),v+Vector2(21,0),v+Vector2(32,0)]),h.HIGHLIGHT,4.,true)
			if stage>0:Menu.button(h,m,str(j),BEATS[j],int(x),119,290)
		if stage==0:Menu.button(h,m,"listen","Запомнить дыхание",0,380)
	s.reader._fit(h,hint(s),m.x,m.y+34,583,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,line,p+Vector2(42,61),575,82 if here and s.current()==50 and chosen>=0 and stage<3 else 153)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+362,575,h.GOLD,h.BODY,19)
	Menu.button(h,m,"resume","К герою",-205,171,418,false)
	if s.g.locals.active:Menu.button(h,m,"map","План",0,179,418)
	elif s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,179,418)
	if chosen<0:Menu.button(h,m,"old","Обычный путь",205,196,418,false)

class Art extends "res://wild/places/atelier.gd":
	func cup(y:float,number:int):
		band(0,0,y,.21,.075,BRONZE,METAL,14)
		ring(0,0,y+.07,.16,y+.32,.376,BRASS,METAL,16)
		ring(0,0,y+.32,.376,y+.32,.33,IVORY,METAL,16)
		ring(0,0,y+.32,.33,y+.14,.13,BRONZE,METAL,16)
		for j in number:
			var p:=polar(0,y+.28,0,.186,j*TAU/number)
			ring(p.x,p.z,p.y,.103,p.y+.076,.097,BRASS,METAL,10)
			ring(p.x,p.z,p.y+.076,.097,p.y+.076,.06,IVORY,METAL,10)

	func bowl()->Mesh:
		cup(.31,6)
		return finish()

	func porch(side:int)->Mesh:
		rng.seed=449
		if side==0:
			barrel(0,0)
			box(0,.91,0,.96,.056,.8,OAK,WOOD)
			cup(.94,6)
		else:
			barrel(0,0)
			for d in S:
				rod(Vector3(.36*d,0,0),Vector3(.68*d,1.9,0),.045,BEAM,WOOD,6)
				rod(Vector3(.68*d,1.9,0),Vector3(.74*d,2.23,0),.098,IVORY,METAL,6,.001)
			box(0,.91,0,.76,.05,.53,IVORY)
			flag(0,1.71,-.13,.85,.64,ROSE)
		return finish()

	func post(watch:int,trace:int,done:bool,result:int)->Mesh:
		rng.seed=49049
		ring(0,0,.01,.94,.062,.83,BRONZE,METAL,20)
		ring(0,0,.062,.83,.068,.71,FIRE if watch==0 else WATER_BLUE,LIGHT,20)
		if watch==0:
			if done:cup(.075,7)
			for j in 7:
				var p:=polar(0,.086,0,.79,j*TAU/7.)
				if done:
					ring(p.x,p.z,p.y,.128,p.y+.055,.074,BRASS,METAL,10)
					continue
				jewel(p.x,p.y,p.z,.076,FIRE,LIGHT)
		else:
			for d in S:
				rod(Vector3(.51*d,0,-.16),Vector3(.51*d,1.62,-.16),.054,IRON,METAL,8)
				jewel(.51*d,1.64,-.16,.1,BRASS)
			box(0,1,-.16,1.,.87,.13,OAK,WOOD)
			if done:
				box(0,1,-.08,.74,.74,.047,IVORY)
				for i in 6:box(0,1.27-.105*i,-.043,.53-.05*(i%3),.029,.036,BEAM,WOOD)
		if trace>=0:
			rod(Vector3(-.88,.03,-.33),Vector3(-.88,1.91,-.33),.04,BRASS,METAL,7)
			flag(-.88,1.87,-.33,.67,.81,IVORY if trace==0 else IRON)
		if result==0:
			for i in 5:
				var pt:=polar(0,.06,0,.18,i*TAU/5.)
				rod(pt,pt+Vector3(pt.x,.3+.12*sin(i),pt.z),.164,SNOW,STONE,6,.012)
		elif result==1:
			for r in 2:
				rod(Vector3(-.43,1.42+r*.11,.03),Vector3(.43,1.42+r*.11,.03),.016,FIRE,METAL,6)
				for k in 4:jewel(-.35+.22*k,1.42+r*.11,.03,.049,WATER_BLUE,GLASS)
		return finish()

	func shell(marked:bool,level:int,method:int,help:int,watch:bool)->Mesh:
		rng.seed=50050
		band(0,0,.02,.65,.17,IRON,METAL,16)
		for j in 15:
			var a:=TAU*j/15.
			var p:=polar(0,.21,0,.52,a)
			rod(p,polar(0,.56+.12*cos(a*4),0,.81,a+.4),.099,BRONZE,WOOD,7,.036)
			jewel(p.x,p.y,p.z,.08,BRASS)
		ring(0,0,.21,.42,.56,.68,ROSE if watch else PINE,CLOTH,20)
		var light:=FIRE if method==0 else WATER_BLUE
		# Egg silhouette, bulging towards the lower third.
		var last:=0.
		var y:=.44
		for j in range(1,13):
			var a:=j*PI/12.
			var r:=.52*sin(a)*(1+.19*cos(a))
			var high:=.44+.74*(1.-cos(a))
			ring(0,0,y,last,high,r,IVORY if not marked else Color("a0b9be"),STONE,22)
			last=r
			y=high
		for k in 5:
			var p:=polar(0,.49,0,.649,.64*k+.25)
			jewel(p.x,p.y,p.z,.081,light if k<level else BRASS,LIGHT if k<level else METAL)
		if marked:
			var a:=Vector3(0,1.97,0)
			for k in range(1,7):
				var p:=Vector3(.10*(-1 if k%2 else 1),1.95-k*.127,.02+.48*sin(k*.29))
				rod(a,p,.043,light if level>0 else DARK,LIGHT if level>0 else STONE,6)
				a=p
			if method==0 and level==3:
				for i in 3:
					var p:=Vector3(.167*i-.167,1.83,.2)
					var q:=p+Vector3(.036,.24,.16)
					rod(p,q,.086,WATER_BLUE,GLASS,7,.056)
					rod(q,q+Vector3(0,-.113,.13),.062,SNOW,METAL,7,.003)
			if help==0:flag(.617,.76,.37,.58,.62,ROSE)
		if help==1:jewel(.43,.93,.37,.119,Color("80dbec"),LIGHT)
		if method==1:
			for d in S:
				rod(Vector3(d*.72,.04,-.37),Vector3(d*.72,1.65,-.37),.037,IRON,METAL,6)
				for j in 5:jewel(d*.72,1.64-.18*j,-.37,.084,BRASS if j%2==0 else WATER_BLUE,GLASS)
		return finish()
