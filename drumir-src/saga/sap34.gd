extends RefCounted

# 065. Never spend resources on the book. The peel is a by-product of a
# successful harvest. The promise can instead supply both pieces in town.
# Kirill.step 1 = source, 2 = discuss the cut, 3 = prepare the sap or logs.
const Menu=preload("res://saga/watch16.gd")
const Ledger=preload("res://saga/night34.gd")
const BENCH="sap65_cradle"
const WELL="sap65_trough"
const SOURCE="sap65_source"
const PORTER="Sap65_water"
const MAKER="Sap65_Oksana"
const SPOT=Vector2(-4.,-4.4)
const WATER=Vector2(-10.,3.)
const TITLES=["Корешок под обручем","Первая связка древков"]
const LORE=[
	"Каменная скорлупа разошлась. Оксана отложила часть живой древесины на древки, а в обруче посадила корешок. На нём уже два листка.",
	"Внутри звонких поленьев нашлась живая древесина. Передовой отряд получил древки сразу. Высохшие ростки Оксана оставила на верстаке."]
const SPEECH="Норму нам дали на неделю. Зубья слетели в первый же час. Слышишь, как внутри у них бьётся сердце?"
const CASE=261
const TOOLS=["Скобы для носилок","Зубчатые наконечники"]
const RETOLD=["Наёмники стянули скобами жерди. Теперь раненых можно вынести вдвоём.","Разведчики забрали наконечники. В телеге так и лежат две жерди без скоб."]
const NOTES=["Низкий","Средний","Высокий"]
const TONES=["Тук","Тик"]
var deposit:=""

func live(s)->bool:return s.current()==65 and s.field.playing(s)

func echo(s)->String:
	var line:="Зена трогает листья у обруча." if s.field.choice[65]==0 else "Зена узнаёт стук сухих древков."
	match s.traces.get(65):
		0:return line+" Куда унесли пустые носилки?"
		1:return line+" На полу один лишний наконечник."
	return line+" Кто не пришёл за платой?"

func belt(s)->bool:return s.field.choice.get(64)==1
func salve(s)->bool:return s.traces.get(64)==0
func amount(s)->int:return 2 if belt(s) else 4
func cup(s)->int:return s.field.bits%6
func bowl(s)->int:return floori(s.field.bits/6.)
func equipped(s)->bool:return s.field.step==3 and s.field.order==0 and cup(s)==amount(s)
func gathering(s)->bool:return not s.oath and s.field.step==1
func root_index(s)->int:return int(salve(s))
func beat(s,j:int)->int:return [1,0,1,1][(j+int(belt(s)))%4]
func tuning(s,j:int)->int:return posmod((2-j if belt(s) else j)+int(salve(s)),3)

func restore(s):
	if s.current()!=65 or s.receipt or not s.field.step:return
	var f=s.field
	if f.step==3 and f.order==0 and f.bits<24:return
	if f.order not in [0,1]:f.order=0
	if f.step==1:
		if s.oath:
			if f.bits>1+2*int(s.promise(65)==1):f.bits=0
		elif f.bits>=quota(s):f.bits=0
	elif f.step==2 or f.bits>3:f.bits=0

func begin(s):
	deposit=""
	s.field.bits=0
	s.field.order=0
	s._locate()
	s.g.note(hint(s),4.)

# Preserve previous ordinary harvests. A player helped by Mira, witnesses
# or villagers only needs one new piece, never a second private quota.
func quota(s)->int:return maxi(0,s.needed()-s.main_count)
func usable(w,x)->bool:
	return x.get("slot",-1) in [0,1] and w.region(x.pos)==29 and w.available(x)

func sample(s)->Dictionary:
	var w=s.g.wild
	if not w.active or w.region(w.pos())!=29 or w.pos().distance_to(w.center(29))>52.:return {}
	if w.objs.has(deposit) and usable(w,w.objs[deposit]):return w.objs[deposit]
	var d:=INF
	var best:={}
	for x in w.objs.values():
		if not usable(w,x):continue
		var distance:float=x.pos.distance_squared_to(w.pos())
		if distance<d and w.valid(x.pos,.4):
			best=x
			d=distance
	deposit=best.get("key","")
	return best

func harvest(s,extra:String):
	if not live(s) or not gathering(s):return
	var w=s.g.wild
	var a=w.harvest
	if not w.active or not a.active() or not a.final or a.stage!=a.rounds or extra!=str(a.item):return
	if not w.objs.has(a.key) or not w.depleted.has(a.key):return
	var x:Dictionary=w.objs[a.key]
	if w.region(x.pos)!=29 or x.slot!=a.item or x.pos.distance_squared_to(w.pos())>=3.61:return
	if x.slot not in [0,1]:
		s.g.note("Поищи древесину или руду. Каменные корни врастают в жилы.",4.)
		return
	deposit=""
	s.field.bits+=1
	if s.field.bits>=quota(s):
		s.field.step=2
		s.field.bits=0
	s.g.save_game()
	s.g.note(hint(s),4.)

func target(s)->Vector2:
	var w=s.g.wild
	if gathering(s):
		return sample(s).get("pos",w.center(29)+Vector2(16,11))
	return w.center(29)+s.g.locals.DOOR

func route(l)->String:
	var s=l.g.saga
	if l.g.in_city:return "gate"
	if l.w.active:return "forest34" if gathering(s) else "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=29 or gathering(s):return "exit"
	if s.field.step==1:
		if l.kind=="city":return s.detail()
		return SOURCE if l.kind==s.detail() else "exit"
	if l.kind!="city":return "exit"
	if s.field.step==3 and s.field.order==0 and not equipped(s):return WELL
	return BENCH

func hint(s)->String:
	if gathering(s):return "Руда или древесина  ·  Каменный лес  %d / %d"%[s.field.bits,quota(s)]
	if s.field.step==1:return "Дом смотрителей  ·  кадка с корешками" if s.promise(65)==0 else "Рынок  ·  простучи условный сигнал"
	if s.field.step==2:return "Верстак Оксаны у дома"
	if s.field.order==1:return "Простучать торцы у Оксаны"
	if equipped(s):return "Отнести воду к верстаку Оксаны"
	return "Поилка у рынка  ·  отмерить %d л"%amount(s)

func near(s)->String:
	if not live(s) or s.g.hp<=0.:return ""
	var l=s.g.locals
	if not l.active or l.region!=29:return ""
	var key:=route(l)
	if key in [SOURCE,BENCH,WELL] and l.near(key):return key
	return ""

func install(l):
	if not l.active or l.region!=29 or l.kind not in ["city","house","market"]:return
	var s=l.g.saga
	var f=s.field
	var done:int=f.choice.get(65,-1)
	var in_city:bool=l.kind=="city"
	var working:bool=live(s)
	for key in [SOURCE,BENCH,WELL]:
		var show:bool=in_city and (working and f.step>=2 or done>=0)
		if key==SOURCE:show=working and s.oath and f.step==1 and l.kind==s.detail()
		if key==WELL:show=working and in_city and f.step==3 and f.order==0
		if not show:
			if l.sites.has(key):
				if l.target==key:l.stop()
				f.cup._clear(l,key)
			continue
		var signature:=hash([done,f.step,f.order,f.bits]) if working else hash(done)
		if l.sites.has(key) and l.sites[key].rev==signature:continue
		var at:Vector2=SPOT
		var title:String
		var shape:Mesh
		if key==SOURCE:
			at=l.sites[key].pos if l.sites.has(key) else s.witness.spot(l)
			title="Кадка смотрителей" if l.kind=="house" else "Потайной прилавок"
			shape=Art.new().source(l.kind=="house",f.bits,root_index(s))
		elif key==WELL:
			at=WATER
			title="Мерная поилка"
			shape=Art.new().water(cup(s),bowl(s))
		else:
			title=TITLES[done] if done>=0 else "Оксана у верстака"
			shape=Art.new().bench(done,working and f.step==3 and f.order==1,f.bits if working else 0)
		f.cup._prop(l,key,title,at,Vector2.ZERO,shape)
		l.sites[key].rev=signature
	var actor=l.root.get_node_or_null(MAKER)
	if working and in_city and f.step>=2:
		if not actor:
			actor=l.g.castbook.spawn(l.root,"Оксана",SPOT+Vector2(-.88,-.86))
			actor.name=MAKER
	elif actor:actor.free()
	var jar=l.root.get_node_or_null(PORTER)
	if working and in_city and equipped(s):
		if not jar:
			jar=MeshInstance3D.new()
			jar.name=PORTER
			jar.mesh=Art.new().flask()
			jar.material_override=l.streets._material._material
			jar.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(jar)
		carry(l,l._pos())
	elif jar:jar.free()

func carry(l,p:Vector2):
	var d:Vector2=l.g.face.orthogonal()*.46+l.g.face*.17
	l.root.get_node(PORTER).position=Vector3(p.x+d.x,.79+.027*sin(l.g.elapsed*7.),p.y+d.y)

func use(l,key:String)->bool:
	if key not in [BENCH,WELL,SOURCE] or not l.near(key):return false
	var s=l.g.saga
	if key==BENCH and s.field.choice.has(65):
		l.g.note(LORE[s.field.choice[65]],6.)
	elif near(s)==key:
		s.field.note=""
		s.open()
		if key==BENCH and s.field.step==2:s.g.trail.speech.say(s.g.trail,SPEECH,"Оксана")
	else:l.g.note(hint(s),3.)
	return true

func leave(s):
	s._locate()
	s.g.panel("")
	s.g.save_game()
	s.g.note(hint(s),4.)

func act(s,k:String):
	var f=s.field
	if k=="map":
		if s.g.locals.active:s.g.locals._menu("sites")
		else:f.briar.preview(s)
		return
	if k=="old" and f.step==1:
		# Keep pieces collected before changing back to the ordinary route.
		if not s.oath:s.main_count+=f.bits
		f.reset()
		s._locate()
		s.g.save_game()
		return
	var key:=near(s)
	if key=="":return
	f.note=""
	if key==SOURCE:
		if s.promise(65)==0:
			if k=="wet":
				f.bits=1
			elif k in ["a","b"]:
				if not f.bits:f.note="Сухую корку не отогнуть. Сначала намочи мох."
				elif int(k=="b")!=root_index(s):f.note="Пустая скорлупа. Возьми черенок с почками."
				else:f.step=2
			else:return
		elif k in ["tap0","tap1"]:
			if int(k.right(1))!=beat(s,f.bits):
				f.bits=0
				f.note="Купец убрал руку. Повтори ритм сначала."
			else:
				f.bits+=1
				s.g.sound.play("chime" if k=="tap1" else "step")
				if f.bits==4:f.step=2
		else:return
		if f.step==2:
			f.bits=0
			leave(s)
			return
	elif key==WELL and k=="again":
		f.step=2
		f.bits=0
		leave(s)
		return
	elif key==WELL:
		var a:=cup(s)
		var b:=bowl(s)
		match k:
			"fill":a=5
			"drain":b=0
			"pour":
				var x:=mini(3-b,a)
				a-=x
				b+=x
			_:return
		f.bits=a+b*6
		if equipped(s):
			leave(s)
			return
	elif f.step==2:
		if k not in ["plant","cut"]:return
		f.order=int(k=="cut")
		f.step=3
		f.bits=0
		if f.order==0:
			leave(s)
			return
	elif k=="again":
		f.step=2
		f.order=0
		f.bits=0
	elif f.order==1 and k in ["sound0","sound1","sound2"] and f.bits<3:
		if int(k.right(1))!=tuning(s,f.bits):
			f.note="В трещине гул стих. Начни заново по меткам Грыма."
			f.bits=0
		else:
			f.bits+=1
			s.g.sound.play(["step","reply","chime"][int(k.right(1))])
	elif k=="pack":
		if not equipped(s) and f.bits!=3:
			f.note="Ещё не выбрали все три древка."
		else:
			f.choice[65]=f.order
			f.reset()
			s.count=s.needed()
			s._complete()
			s.g.hud.queue_redraw()
			return
	else:return
	install(s.g.locals)
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(h,s,p:Vector2):
	var f=s.field
	var m:=p+Vector2(329,0)
	var r=s.reader
	var key:=near(s)
	var text:=""
	var height:=147
	r._fit(h,hint(s),m.x,p.y+39,596,h.HIGHLIGHT,h.TITLE,27)
	if key=="":
		if gathering(s):
			text="Собирай руду или древесину в Каменном лесу. Берём щепки с корней, вросших в камень. Добыча останется в сумке."
			if s.assisted():text+=" "+s.assistance()
		elif f.step==1:text="Достань два образца без сбора. "+s.path(65)[2]
		elif f.step==2:text="Отнеси оба образца Оксане. Она ждёт между домом смотрителей и площадью."
		elif f.order==0 and not equipped(s):text="Поилка на западной улице. Найди два кувшина и отмерь воду, чтобы каменная оболочка треснула."
		else:text="Вернись к Оксане на площадь Каменного леса."
	elif key==SOURCE and s.promise(65)==0:
		text="Смотритель  ·  Один срез наш, второй ты вытащишь сам. Полей мох. Там, где две почки набухнут рядом, корешок жив."
		Menu.button(h,m,"wet","Смочить мох",0,431,212,not f.bits)
		for j in 2:
			var sign:="  ·  две почки" if j==root_index(s) else "  ·  серая кора"
			Menu.button(h,m,"a" if j==0 else "b",("Левый" if j==0 else "Правый")+(sign if f.bits else ""),(j*2-1)*147,285,298)
	elif key==SOURCE:
		text="Купец  ·  Пароль меняется на рассвете. Стучи по доске и монете, как бьётся живое сердце. У доски звук глухой. У монеты звонкий."
		height=113
		for j in 4:h.words(TONES[beat(s,j)],m+Vector2((j-1.5)*122,209),25,r.JADE if j<f.bits else h.GOLD)
		Menu.button(h,m,"tap0","Доска  ·  тук",-148,282,287)
		Menu.button(h,m,"tap1","Монета  ·  тик",148,282,287)
	elif key==WELL:
		height=88
		text=("Пряжка Грыма держит надрез. Хватит 2 л." if belt(s) else "У надреза нет пряжки. Нужно 4 л.")+" Наполняй большой. Лей в малый до упора, потом слей."
		for j in 2:
			var x:=(j*2-1)*126
			var t:=3 if j else 5
			var b:=bowl(s) if j else cup(s)
			for y in t:
				h.draw_rect(Rect2(m+Vector2(x-36,216-13*y),Vector2(72,10)),r.JADE if y<b else Color("365056"))
			h.words("%d / %d л"%[b,t],m+Vector2(x+82,204),20,h.IVORY)
		Menu.button(h,m,"fill","Наполнить",-190,181,283)
		Menu.button(h,m,"pour","Перелить",0,183,283)
		Menu.button(h,m,"drain","Слить малый",190,185,283)
	elif f.step==2:
		text="Оксана  ·  Парень с пилой не вернулся. Просил сберечь для него корешок. В посёлке вырастет живое дерево. Посадим его или отдадим отряду все древки?"
		Menu.button(h,m,"plant","Спасти корешок",-147,282,275)
		Menu.button(h,m,"cut","Взять древки",147,282,275)
	elif f.order==1 and f.bits<3:
		text="Простучи поленья по высоте зарубок в книге Грыма. Бей от левой зарубки к правой. Живое дерево отзовётся."
		height=99
		for j in 3:
			var at:=m+Vector2((j-1)*171,225)
			h.draw_line(at,at-Vector2(0,59),Color("674231"),16.)
			h.draw_circle(at-Vector2(0,6+24*tuning(s,j)),9.,r.JADE if j<f.bits else h.GOLD)
			Menu.button(h,m,"sound"+str(j),NOTES[j],(j-1)*190,181,283)
	else:
		text="Капли собрались в трещине. Оксана подставила обруч. Из середины среза торчит зелёный крючок." if f.order==0 else "Из последнего полена выпала медная монета. Ею платили наёмникам. Кому он её оставил?"
		Menu.button(h,m,"pack","Посадить и упаковать" if f.order==0 else "Связать древки",0,433,284)
	r._paragraph(h,text,p+Vector2(37,69),581,height)
	if f.note!="":r._fit(h,f.note,m.x,m.y+348,603,h.GOLD,h.BODY,19)
	Menu.button(h,m,"resume","К герою",-199,182,415,false)
	if s.g.locals.active or s.g.wild.active:Menu.button(h,m,"map","План",-9,168,415)
	if f.step==1:Menu.button(h,m,"old","Обычный путь",188,210,415,false)
	elif f.step==3 and key in [BENCH,WELL]:Menu.button(h,m,"again","Сменить план",188,210,415,false)

# Side lead. Each pair of neighbours pivots together. A different page
# from 064 changes the pattern and the buckle changes the starting teeth.
func wanted(s)->int:return 21 if s.traces.get(64)==1 else 10
func mask(w,s)->int:
	var n:int=w.progress.get(CASE,wanted(s)^3^(12 if belt(s) else 24))
	return n if n in range(32) else wanted(s)^3^(12 if belt(s) else 24)

func saw(w,s,k:String):
	var n:=mask(w,s)
	w.notice=""
	if k in ["a","b","c","d"]:n^=3<<"abcd".find(k)
	elif k=="file":
		if n==wanted(s):
			Ledger.close(w,s,0)
			return
		w.notice="Край цепляется за мерку. Сверь зубья с рисками."
	elif k=="reset":n=wanted(s)^3^(12 if belt(s) else 24)
	else:return
	w.progress[CASE]=n
	s.g.locals.sites[w.SITE].node.mesh=Art.new().saw(n,-1)
	s.g.save_game()
	s.g.hud.queue_redraw()

func forge(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var n:=mask(w,s)
	var r=s.reader
	r._fit(h,"Каменные щепки",m.x,p.y+38,589,h.HIGHLIGHT,h.TITLE,31)
	r._paragraph(h,"Разведи зубцы по меткам. Щипцы меняют наклон двух соседних зубьев. Золотой срез должен совпасть с белой риской.",p+Vector2(37,67),585,105)
	for j in 5:
		var at:=m+Vector2((j-2)*112,211)
		h.draw_line(at+Vector2(-39,6),at+Vector2(38,6),Color("677b7f"),6.)
		h.draw_line(at+Vector2(0,-28),at+Vector2(28 if wanted(s)&(1<<j) else -28,-53),h.IVORY,5.)
		h.draw_line(at,at+Vector2(28 if n&(1<<j) else -28,-25),h.GOLD,8.)
		if j<4:w.button(h,m,"abcd"[j],"%d–%d"%[j+1,j+2],int((j-1.5)*112),270,103)
	w.button(h,m,"reset","Сначала",-146,357,187)
	w.button(h,m,"file","Снять сломанные",101,357,285,true)
	r._fit(h,w.notice,m.x,m.y+429,584,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func table():
		rng.seed=6529
		for i in S:
			for j in S:
				var p:Vector3=X*.67*i+Z*.31*j
				rod(p,U*.774+p,.069,BEAM,WOOD,8,.083)
				rod(p+U*.129,p+U*.19,.085,BRONZE,METAL,8)
			box(.0,.31,.31*i,1.426,.112,.055,BEAM,WOOD)
		for i in 4:
			ashlar(U*.781+Z*(i-1.5)*.239,Vector3(.909,.058,.116),.031,OAK,WOOD)

	func sprout(p:Vector3,full:bool):
		var tip:=p+U*(.82 if full else .364)+X*.079
		rod(p,tip,.047,PINE,WOOD,7,.019)
		for j in (5 if full else 2):
			var leaf:=tip-U*.12*j
			var elbow:=leaf+X*.197*(-1. if j%2 else 1.)+U*.114
			rod(leaf,elbow,.015,PINE,WOOD,6)
			stone(elbow,Vector3(.175,.069,.111) if full else Vector3(.058,.078,.065),Color("87c064") if j%2 else Color("b8d065"),CLOTH,8)

	func bench(end:int,chop:bool,hits:int)->Mesh:
		table()
		if end==0:
			ring(.0,.0,.83,.253,1.237,.385,BEAM,WOOD,14)
			band(.0,.0,1.17,.388,.063,BRASS,METAL,14)
			stone(U*1.223,Vector3(.356,.072,.335),SOOT,STONE,11)
			sprout(U*1.248,true)
		else:
			for j in 3:
				var stem0:=Z*(j-1)*.271+U*(.96+.038*(j%2))
				rod(stem0-X*.85,stem0+X*.867,.127,STONE_GREY if not chop or j>=hits else IVORY,WOOD,11,.102)
				rod(stem0+X*.867,stem0+X*.882,.084,OAK,WOOD,9)
				for k in 3:rod(stem0+X*(.29*k-.644)+U*.117,stem0+X*(.29*k-.58)+U*.116,.022,BRASS,METAL,6)
			if end==1:
				for j in S:
					for y in 2:
						var q:Vector3=X*.415*j+U*(1.12+.042*y)
						rod(q-Z*.393,q+Z*.393,.034,ROSE,CLOTH,7)
					var p:Vector3=X*.415*j+U*1.12
					rod(p+Z*.393,p+Z*.393-U*.278,.034,ROSE,CLOTH,7)
				for j in 5:
					var base:=X*(j-2)*.144+U*.207-Z*.443
					rod(base,base+U*1.366,.052,IVORY,WOOD,9,.034)
		return finish()

	func pot(x:float,y:float,z:float,size:float,n:int,cap:int):
		ring(x,z,y,.128*size,y+.284*size,.234*size,OAK,WOOD,12)
		ring(x,z,y+.255*size,.239*size,y+.3*size,.247*size,BRONZE,METAL,12)
		ring(x,z,y+.3*size,.247*size,y+.3*size,.219*size,BRASS,METAL,12)
		if n>0:
			var f:=float(n)/cap
			var ry:=y+.273*f*size
			ring(x,z,ry,(.121+.099*f)*size,ry+.007,.001,WATER_BLUE,WATER,12)
		for j in cap:box(x,y+.057*(j+1)*size,z+.224*size,.058,.019,.019,IVORY,METAL)

	func water(a:int,b:int)->Mesh:
		rng.seed=65297
		ashlar(U*.288,Vector3(.911,.288,.537),.049,STONE_GREY,STONE)
		ashlar(U*.592,Vector3(.942,.045,.562),.035,BRONZE,METAL)
		box(.0,.648,.0,1.588,.02,.854,WATER_BLUE,WATER)
		var hood:=U*.43-Z*.352
		rod(hood,hood+U*1.078,.107,IRON,METAL,11)
		rod(hood+U*1.058,hood+U*.974+Z*.496,.069,BRASS,METAL,8)
		rod(hood+U*.974+Z*.496,U*.66+Z*.143,.027,WATER_BLUE,WATER,6)
		pot(-.467,.66,.0,1.33,a,5)
		pot(.514,.66,.0,1.,b,3)
		return finish()

	func flask()->Mesh:
		rng.seed=6501
		pot(0,-.127,.0,.83,5,5)
		return finish()

	func source(home:bool,step:int,seedling:int)->Mesh:
		table()
		if home:
			for i in S:pot(.461*i,.839,0,1.23,step*3,3)
			if step:sprout(U*1.174+X*(seedling*2-1)*.461,false)
		else:
			for j in 4:
				var at:=X*(j-1.5)*.364+U*.873
				rod(at-Z*.318,at+Z*.318,.081,IVORY if j<step else BEAM,WOOD,8)
				rod(at+U*.079,at+U*.141,.082,BRASS,METAL,11)
		return finish()

	func saw(mask:int,end:int)->Mesh:
		table()
		if end==0:
			for j in 2:
				var a:=X*(j-.5)*.816+U*.851
				for i in S:rod(a+X*.236*i,a+X*.236*i+U*.374,.041,IRON,METAL,6)
				rod(a-X*.236+U*.374,a+X*.236+U*.374,.044,BRASS,METAL,7)
		elif end==1:
			for j in 5:
				var a:=X*(j-2)*.262+U*.848
				rod(a,a+U*.218,.069,BRONZE,METAL,8)
				rod(a+U*.185,a+U*.647,.127,IRON,METAL,5,.007)
		else:
			box(.0,.998,.0,1.653,.233,.101,IRON,METAL)
			for j in 5:
				var a:=X*(j-2)*.31+U*1.098
				rod(a,a+U*.244+X*(.097 if mask&(1<<j) else -.097),.099,BRASS,METAL,5,.011)
		return finish()
