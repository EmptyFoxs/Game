extends RefCounted

# 023. A seat, an unfinished invitation and two independent promises.
# There is no transfer between rooms. The house/inn are ordinary map sites.
const Watch=preload("res://saga/watch16.gd")
const TABLE="chair34_seat"
const NOTE="chair34_letter"
const TITLES=["Ещё одна порция","Белая салфетка"]
const LORE=[
	"Таали впервые за вечер ест сама. Под крышкой осталась порция для Кирилла. «Если опоздает, скажи ему, что это я опять перепутала час».",
	"Клоп унёс вторую салфетку. Первую Таали привязала к спинке. «Если увидит белое на ветке и здесь, поймёт, что дорога в обе стороны свободна»."
]
const TILES=[0,1,3,2,0]
const LAYERS=["Полотенце","Крынка","Крышка"]
const PATHS=["За оврагом","У корней","На гребне"]
var asked:=false
var slip:=0
var turned:=false
var matched:=false
var room:=-1
var plan:=-1
var progress:=0

func reset():
	asked=false
	slip=0
	turned=false
	matched=false
	room=-1
	plan=-1
	progress=0

func write(cfg):
	cfg.set_value("saga","chair34",[asked,slip,turned,matched,room,plan,progress])

func read_save(s,cfg):
	if s.current()!=23 or not s.field.step or s.receipt:return
	var raw=cfg.get_value("saga","chair34",[])
	if not raw is Array or raw.size()!=7 or not is_same(raw[0],true):return
	asked=true
	if not raw[1] is int or raw[1] not in range(5):return
	slip=raw[1]
	turned=is_same(raw[2],true)
	matched=is_same(raw[3],true) and fits(s)
	if not matched or not raw[4] is int or raw[4] not in [0,1] or s.decision not in [-1,raw[4]]:return
	room=raw[4]
	if not raw[5] is int or raw[5] not in [0,1]:return
	plan=raw[5]
	if raw[6] is int and raw[6] in range(3):progress=raw[6]

func begin(s):
	install(s.g.locals)
	s.g.note(hint(s),3.)

func task()->String:
	return NOTE if asked and room<0 else TABLE

func hint(_s)->String:
	if not asked:return "«Поросёнок» · к Таали"
	if room<0:return "Дом · письмо у кровати"
	if plan<0:return "«Поросёнок» · третье кресло"
	return "Ужин в дорогу" if plan==0 else "Сигналы для Кирилла"

func echo(s)->String:
	var food:bool=s.field.choice[23]==0
	if s.traces.get(23)==1:
		return "На узле у костра росчерк Кирилла. Крынку вернули пустой." if food else "Под белой тканью Клоп нашёл ответ. Почерк тот же."
	return "Хозяин получил назад ключ и пустую крынку." if food else "Утром в комнате на гвозде висел второй белый лоскут."

func target(s)->Vector2:
	return s.g.wild.center(0)+s.g.locals.DOOR

func route(l)->String:
	if l.g.in_city:return "quarter"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=0:return "exit"
	var place:="house" if task()==NOTE else "inn"
	if l.kind=="city":return place
	return task() if l.kind==place else "exit"

func here(l)->bool:
	return l.active and l.region==0 and l.kind in ["inn","house"] and route(l)==task() and l.near(task())

func _actor(l,who:String,at:Vector2,yaw:float,show:bool):
	var old=l.root.get_node_or_null("Cast_"+who)
	if old:
		if not show:old.free()
	elif show:
		var actor=l.g.castbook.spawn(l.root,who,at)
		actor.rotation.y=yaw

func install(l):
	if not l.active or l.region!=0 or l.kind not in ["house","inn"]:return
	var s=l.g.saga
	var done:int=s.field.choice.get(23,-1)
	var inn:bool=l.kind=="inn"
	var key:=TABLE if inn else NOTE
	var live:bool=s.current()==23 and s.field.step>0 and not s.receipt
	var prop:MeshInstance3D=l.root.get_node_or_null(key)
	if done<0 and (not live or (not inn and not asked)):
		if prop:
			prop.free()
			l.sites.erase(key)
			if inn:
				_actor(l,"Таали",Vector2.ZERO,0.,false)
				_actor(l,"Клоп",Vector2.ZERO,0.,false)
		return
	var paper:int=room if done<0 else s.traces.get(23,-1)
	var mark:=hash([done,paper,asked,matched,plan,progress])
	if prop and prop.get_meta("chair34_mark",-1)==mark:return
	if not prop:
		prop=MeshInstance3D.new()
		prop.name=key
		l.root.add_child(prop)
		prop.material_override=l.streets._material._material
		prop.position=Vector3(-2.517,.006,4.27) if inn else Vector3(-4.123,.006,.745)
	prop.set_meta("chair34_mark",mark)
	var pos:=Vector2(-1.755,4.778) if inn else Vector2(-3.052,.793)
	var title:="Таали · третье кресло" if inn else "Письмо Кирилла"
	if inn:
		_actor(l,"Таали",Vector2(-3.36,2.399),.48,done<0)
		_actor(l,"Клоп",Vector2(-5.31,2.34),.97,done<0)
		prop.mesh=Seat.new().chair(done,asked,plan,progress)
		if done>=0:title=TITLES[done]
	else:
		prop.mesh=Seat.new().desk(paper,matched)
		if paper>=0:title="Ключ до утра" if paper==0 else "Образец подписи"
	l.sites[key]={"key":key,"title":title,"pos":pos}

func use(l,key:String):
	if key not in [TABLE,NOTE] or l.region!=0 or not l.near(key):return
	var s=l.g.saga
	if s.field.choice.has(23):
		var line:String=LORE[s.field.choice[23]] if key==TABLE else ("Хозяин оставил ключ в замке до рассвета." if s.traces.get(23)==0 else "На полях осталась копия росчерка.")
		l.g.note(line,5.)
		return
	if not s.field.playing(s) or s.current()!=23:return
	if key!=task() or not here(l):
		l.g.note(hint(s),4.)
		return
	s.field.note=""
	s.open()

# Vertical strokes must line up all the way across the torn fold. The wax
# print at Klop's gate reverses the strip. The second whistle offsets it.
func stroke(s,i:int,loose:bool)->int:
	var j:=i
	if loose:j=posmod(slip+(-i if turned else i),5)
	else:
		var reverse:bool=s.field.choice.get(17,s.traces.get(17,0))==1
		j=posmod(2+int(s.traces.get(22)==1)+(-i if reverse else i),5)
	return TILES[j]

func fits(s)->bool:
	for j in 5:
		if stroke(s,j,false)!=stroke(s,j,true):return false
	return true

func safe(s,i:int)->int:
	return (room+i*(2 if s.field.choice.get(17,s.traces.get(17,0))==1 else 1))%3

func _next(s):
	install(s.g.locals)
	s.g.panel("")
	s.g.note(hint(s),4.)

func _finish(s):
	var answer:=plan
	s.trace_count=s.trace_needed()
	s.decision=room
	s.field.choice[23]=answer
	s.field.reset()
	s._resolve(answer)
	install(s.g.locals)

func act(s,a:String):
	var l=s.g.locals
	if a=="battle" and not asked:
		s.field.reset()
		install(l)
		s.g.save_game()
		return
	if a=="map":
		s.field.briar.preview(s)
		return
	if a=="lead":
		var key:=route(l)
		if not l.active or not l.sites.has(key) or l.hostile():return
		s.g.panel("")
		l._approach(key)
		return
	if not here(l):return
	s.field.note=""
	if not asked:
		if a!="key":return
		asked=true
		s.g.emit_event("meet",0,"Таали")
		s.g.emit_event("talk",0,"Таали")
		_next(s)
	elif not matched:
		match a:
			"slide":slip=(slip+1)%5
			"turn":turned=not turned
			"read":
				matched=fits(s)
				if not matched:s.field.note="Линии рвутся на сгибе. Совмести все пять."
				else:install(l)
			_:return
	elif room<0:
		if a not in ["hold","copy"]:return
		var choice:=int(a=="copy")
		if s.decision not in [-1,choice]:return
		room=choice
		_next(s)
	elif plan<0:
		if a not in ["wait","send"]:return
		plan=int(a=="send")
		progress=0
		install(l)
	elif a=="change":
		plan=-1
		progress=0
		install(l)
	else:
		if a not in ["pick0","pick1","pick2"]:return
		var correct:=progress if plan==0 else safe(s,progress)
		if int(a.right(1))!=correct:
			progress=0
			s.field.note="Крынка остывает. Начни с полотенца." if plan==0 else "С дороги видно белое. Сними метки и начни снова."
		else:
			progress+=1
			if progress==3:
				_finish(s)
				return
		install(l)
	s.g.save_game()

func _paper(h,s,m:Vector2):
	var base:=m+Vector2(-186,185)
	h.draw_rect(Rect2(base-Vector2(44,43),Vector2(460,87)),Color("dfc490"))
	for i in 5:
		for loose in [false,true]:
			var off:=stroke(s,i,loose)*13-19
			var k:=base+Vector2(i*93+off,0)
			h.draw_line(k,k+Vector2(0,35 if loose else -35),Color("8a361f") if loose else Color("283750"),6.)
	h.draw_dashed_line(base+Vector2(-42,0),base+Vector2(412,0),Color("91633c"),2.,10.)
	for i in 3:Watch.button(h,m,["slide","turn","read"][i],["Сдвинуть","Отразить","Прочесть"][i],(i-1)*195,184,284,i==2)

func _wrap(h,m:Vector2):
	for i in 3:
		var c:Color=Color("72d6bd") if progress>i else h.GOLD
		var at:=m+Vector2(0,216-i*21)
		if i==0:h.draw_rect(Rect2(at-Vector2(88,6),Vector2(176,12)),c)
		elif i==1:h.draw_rect(Rect2(at-Vector2(54,12),Vector2(108,24)),c)
		else:h.draw_line(at-Vector2(63,0),at+Vector2(63,0),c,9.)
		var which:=(i+1)%3
		Watch.button(h,m,"pick"+str(which),LAYERS[which],(i-1)*195,184,284,false)

func _signals(h,s,m:Vector2):
	for j in 3:
		var at:=m+Vector2((j-1)*195,189)
		var cover:=j==safe(s,progress)
		var wood:=Color("42816d") if cover else Color("a26145")
		h.draw_rect(Rect2(at-Vector2(73,29),Vector2(146,60)),wood)
		if not cover:
			h.draw_colored_polygon(PackedVector2Array([at+Vector2(-58,25),at+Vector2(58,25),at+Vector2(0,-25)]),Color("ffd38d"))
		else:
			for i in 4:h.draw_line(at+Vector2(-55+i*33,-24),at+Vector2(-40+i*33,24),Color("113e42"),12.)
		Watch.button(h,m,"pick"+str(j),PATHS[j],(j-1)*195,184,284,false)

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var name:=hint(s)
	var height:=156
	var words:=""
	if not here(l):
		if not asked:words="В таверне «Поросёнок» ищи стол слева от двери. На третьем кресле белая салфетка. Таали не даёт убрать её до закрытия."
		elif room<0:words="У двери в Дом на ключе осталась серая нитка. Войди и проверь письмо у кровати. На обрывке из таверны есть половина подписи."
		else:words="Вернись в таверну к Таали и Клопу. Скажи им, что удалось прочесть."
		var key:=route(l)
		if l.active and l.sites.has(key) and not l.hostile():Watch.button(h,m,"lead","Идти · "+l.sites[key].title,0,536,274)
		elif l.w.active and not l.w.danger():Watch.button(h,m,"map","На карте",0,292,274)
	elif not asked:
		words="Таали  ·  Я думала, он обиделся. А утром хозяин нашёл обрывок в щели под дверью. На нём моя строчка. Возьми ключ. Если Кирилл там, скажи, что суп ещё горячий."
		Watch.button(h,m,"key","Взять ключ и обрывок",0,472,278)
	elif not matched:
		words="На обороте осталась подпись. Сдвигай нижнюю полоску и отражай её, пока все пять штрихов не совпадут."
		height=78
		_paper(h,s,m)
	elif room<0:
		words="«Таали, оставь мне место. Я обещал вернуться с ним. Без него как я…» Дальше бумага промокла. Запереть комнату до утра или взять образец почерка?"
		for i in 2:
			if s.decision in [-1,i]:Watch.button(h,m,"copy" if i else "hold","Сличить подпись" if i else "Сберечь номер",i*294-147,282,278)
	elif plan<0:
		words="Хозяин оставил ключ под половицей." if room==0 else "Хозяин сверил росчерк с книгой. Писал Кирилл."
		words+=" Таали  ·  Я всё звала его одного. Вот почему он молчал. Завернём им ужин? Или Клоп пойдёт к оврагу с белой салфеткой?"
		Watch.button(h,m,"wait","Ждать Кирилла",-146,279,278)
		Watch.button(h,m,"send","Послать Клопа",146,279,278)
	else:
		name+="  ·  %d/3"%progress
		height=78
		if plan==0:
			words="Расстели полотенце, поставь на него горячую крынку и прижми крышку. Клоп принёс две ложки."
			_wrap(h,m)
		else:
			words="Клоп  ·  Спрячь белые метки в полосатой тени. В треугольниках света их увидят с дороги."
			_signals(h,s,m)
		Watch.button(h,m,"change","Другой план",141,234,416,false)
	s.reader._fit(h,name,m.x,p.y+37,606,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,words,p+Vector2(34,59),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+352,608,h.GOLD,h.BODY,18)
	Watch.button(h,m,"resume","К герою",-146,231,416,false)
	if not asked:Watch.button(h,m,"battle","Обычный путь",142,252,416,false)

class Seat extends "res://wild/places/atelier.gd":
	func chair(done:int,taken:bool,plan:int,progress:int)->Mesh:
		# Empty place at the east end of the southwest dining table.
		for side:float in S:
			for end:float in S:
				var high:=1.349 if end>0. else .706
				rod(Vector3(end*.306,.01,side*.372),Vector3(end*.29,high,side*.345),.051,BEAM,WOOD,8)
				band(end*.304,side*.369,.048,.062,.071,BRONZE,METAL,8)
			box(.037,.729,side*.343,.714,.071,.099,OAK,WOOD)
			jewel(.29,1.389,side*.345,.089,BRASS)
			rod(Vector3(.28,1.262,side*.356),Vector3(.28,1.467,0),.061,BRASS,METAL,8)
		for n in 5:
			var z:=(n-2)*.137
			box(.288,.908,z,.074,.892,.135,BEAM if n%2 else OAK,WOOD)
		box(0,.478,0,.697,.109,.81,OAK,WOOD)
		box(-.019,.573,0,.608,.102,.637,ROSE,CLOTH)
		for j in 6:
			var z:=(j-2.5)*.061
			box(.35,1.105,z,.048,.51+(j%2)*.063,.062,SNOW if j%2 else IVORY,CLOTH)
		if not taken and done<0:
			box(0,.635,0,.292,.016,.433,IVORY,CLOTH)
			key(.657)
		elif done==0 or plan==0:
			if progress>=1 or done==0:box(-.02,.647,0,.474,.05,.478,SNOW,CLOTH)
			if progress>=2 or done==0:
				ring(0,0,.677,.113,.861,.191,BRONZE,METAL,15)
				ring(0,0,.861,.191,.954,.151,OAK,WOOD,15)
				band(0,0,.944,.164,.032,BRASS,METAL,15)
			if done==0:
				band(0,0,.982,.169,.059,BEAM,WOOD,14)
				jewel(0,1.068,0,.055,BRASS)
				for side:float in S:rod(Vector3(-.194,.681,side*.143),Vector3(-.2,.927,side*.233),.019,OAK,WOOD,5)
		elif done==1 or plan==1:
			for i in (3 if done==1 else progress):
				box(.392,1.247-.124*i,0,.067,.041,.411,WATER_BLUE,CLOTH)
				jewel(.428,1.253-.124*i,.114,.034,BRASS)
		return finish()

	func key(y:float):
		band(.097,.105,y,.066,.018,BRASS,METAL,9)
		band(.097,.105,y+.018,.035,.004,BEAM,WOOD,9)
		box(-.019,y+.012,.105,.204,.024,.031,BRASS,METAL)
		for i in 2:box(-.12+i*.056,y+.011,.13,.026,.024,.067,BRASS,METAL)

	func desk(side:int,joined:bool)->Mesh:
		for x:float in S:
			for z:float in S:box(x*.526,.413,z*.302,.095,.826,.095,BEAM,WOOD)
		box(0,.783,0,1.211,.128,.763,OAK,WOOD)
		box(.02,.866,.016,.483,.021,.575,IVORY,CLOTH)
		box(-.316,.86,.023,.199,.019,.554,SNOW,CLOTH)
		for i in 5:box(.036,.884,-.16+.063*i,.253+sin(i*2.)*.077,.013,.015,SOOT,WOOD)
		jewel(.133,.913,.206,.061,ROSE)
		if side==0 or (side<0 and not joined):key(.904)
		elif side==1:
			band(-.274,.061,.887,.06,.086,DARK,GLASS)
			rod(Vector3(-.274,.925,.061),Vector3(-.396,1.26,.021),.025,BRASS,METAL,6)
			rod(Vector3(-.396,1.26,.021),Vector3(-.499,1.491,-.023),.058,SNOW,CLOTH,7,.008)
		lantern(.435,-.158,.848,.52)
		return finish()
