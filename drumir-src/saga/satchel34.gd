extends RefCounted

# Beneath Bright City, a teacher refuses to leave his pupils' books behind.
# Only the old first-floor map and its replay variations are valid. The
# chosen route is independent of both the inn notice and the final clue.
const Menu=preload("res://saga/watch16.gd")
const BUNDLE:="satchel63_bag"
const TORCH:="satchel63_ash"
const PRESS:="satchel63_silt"
const DOOR:="satchel63_shelf"
const WEIGHT:="Satchel63_load"
const OLD:="Satchel63_scroll"
const MASTER:="Satchel63_cast"
const TITLES:=["Скобы башмачника","Вьюк в старом плаще"]
const LORE:=[
	"Грым оставляет латаные башмаки в пещере. Скобами он стянул корешки. На первом Лаит находит свою кляксу. «А я думал, ты их выкинул».",
	"Лаит укутал тетради старым плащом. «Тяжёлые». Грым мнётся у выхода. «Я обещал, что верну каждому его тетрадь. У кого-то больше нет дома»."]
const TRACE:=["Первый учитель","Карта для охотников"]
const LATER:=[
	"Вместо награды за голову на доске висит объявление об уроках. Кто-то приписал углём своё имя. За ним уже выстроилась очередь из девяти.",
	"Красная дорожка на карте обрывается у заброшенной шахты. В таверне за старика отдувается чучело в плаще."]
var way:=-1
var collected:=0
var cargo:=0
var rub:=0
var sole:=Vector2.ZERO

func reset():
	sole=Vector2.ZERO
	way=-1
	collected=0
	cargo=0
	rub=0

func write(cfg):
	cfg.set_value("saga","satchel63",[way,collected,cargo,rub])

func read_save(s,cfg):
	reset()
	if s.current()!=63 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","satchel63",[])
	if not a is Array or a.size()!=4:return
	for n in a:
		if not n is int:return
	if a[0] not in [0,1] or a[1] not in range(4) or a[2] not in [0,1,2] or a[3] not in [0,1]:return
	if a[0]==0:
		if a[2]!=0 or (a[1]==3 and a[3]!=0):return
		if a[1]!=0 and a[1]!=3 and a[1]!=first(s):return
	elif a[3]!=0 or (a[1]&a[2])!=0:return
	way=a[0]
	collected=a[1]
	cargo=a[2]
	rub=a[3]

func first(s)->int:return 2 if s.answers[62]==1 else 1
func folded(s)->bool:return s.field.choice.get(6,s.answers[6])==1
func mark(s)->int:return int(s.field.choice.get(5,-1)==1)
func heel(s)->bool:return (collected!=0)!=bool(mark(s))
func echo(s)->String:
	var line:="У вьюка скобы. Гончая чует кожу башмака." if s.field.choice[63]==0 else "На вьюке шерсть. Багира узнала плащ Лаита."
	match s.traces.get(63,-1):
		0:return line+" За ними бегут ученики."
		1:return line+" Охотники ушли к шахте."
	return line

func active(s)->bool:return s.current()==63 and s.field.playing(s)
func here(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==0 and not l.annex and not l.vault and l.level==0

func begin(s):
	s._locate()
	s.g.note(hint(s),4.)

func route(l)->String:
	if l.g.in_city:return "quarter"
	if l.w.active:return "depth"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.kind=="city" and l.region==0:return "dungeon"
	if not here(l):return "exit"
	if way<0 or cargo!=0:return BUNDLE
	if collected==3:return DOOR
	var next:=first(l.g.saga) if collected==0 else 3-collected
	if way==1 and collected==0:next=1 if folded(l.g.saga) else 2
	return TORCH if next==1 else PRESS

func hint(s)->String:
	match route(s.g.locals):
		BUNDLE:return "У входа  ·  сумка Лаита" if cargo==0 else "Отнести тетрадь к сумке"
		DOOR:return "За полкой  ·  голос Грыма"
		TORCH:return "След в золе  ·  у сундука" if way==0 else "Первая тетрадь  ·  у сундука"
		PRESS:return "След в глине  ·  у рычага" if way==0 else "Вторая тетрадь  ·  у рычага"
	return "Ясный город  ·  первый ярус"

func carry(l,p:Vector2):
	var pack=l.root.get_node_or_null(WEIGHT)
	if not pack:return
	var dx:Vector2=l.g.face.orthogonal()*.51+l.g.face*.14
	pack.position=Vector3(p.x+dx.x,.89+.034*sin(l.g.elapsed*6.),p.y+dx.y)
	pack.rotation.y=atan2(l.g.face.x,l.g.face.y)

func _hide(l,key:String):
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func install(l):
	if not here(l):return
	var s=l.g.saga
	var f=s.field
	var done:int=f.choice.get(63,-1)
	var working:=active(s)
	var tracing:bool=s.current()==63 and f.step>0 and s.tracing
	var trail:int=s.traces.get(63,s.decision)
	# Keep the earlier oath accessible without showing two Gryms. Replace
	# his old figure at the landing with the signed document, not its reward.
	var old=l.root.get_node_or_null(f.Grym.MASTER)
	if old and f.choice.has(5):
		old.visible=not (working or tracing or done>=0)
		if old.visible:
			if l.root.has_node(OLD):l.root.get_node(OLD).free()
		elif not l.root.has_node(OLD):
			var item:=MeshInstance3D.new()
			item.name=OLD
			item.mesh=Art.new().old_script(mark(s))
			item.material_override=l.hollows._material
			item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			item.position=old.position
			l.root.add_child(item)
	for key in [BUNDLE,TORCH,PRESS,DOOR]:
		var keep:bool=done>=0 and key==BUNDLE
		var show:bool=working and (key==BUNDLE or (key==DOOR and collected==3))
		if working and key in [TORCH,PRESS] and way>=0 and collected!=3:
			var bit:=1 if key==TORCH else 2
			show=(route(l)==key) if way==0 else ((collected|cargo)&bit)==0
		if not keep and not show:
			if l.sites.has(key):_hide(l,key)
			continue
		var shape:Mesh
		var title:String
		var sig:=hash([way,collected,cargo,done,trail,rub])
		if l.sites.has(key) and l.sites[key].get("rev")==sig:continue
		var anchor:Vector2=l.data.start
		match key:
			BUNDLE:
				title=TITLES[done] if done>=0 else "Сумка Лаита"
				shape=Art.new().satchel(done,collected,trail)
			TORCH,PRESS:
				anchor=l.sites.chest.pos if key==TORCH else l.sites.secret.pos
				if way==0:
					title="Зола костра" if key==TORCH else "Мокрая глина"
					shape=Art.new().print_at(key==TORCH,heel(s),rub)
				else:
					title="Прописи Лаита" if key==TORCH else "Записи Грыма"
					shape=Art.new().papers(key==TORCH,false)
			DOOR:
				title="Потайная полка"
				anchor=l.sites.chest2.pos
				shape=Art.new().shelf(way)
		var pos:Vector2=l.sites[key].pos if l.sites.has(key) else s.fittings.position_at(l,anchor)
		f.cup._prop(l,key,title,pos,Vector2.ZERO,shape)
		l.sites[key].rev=sig
	var porter=l.root.get_node_or_null(WEIGHT)
	if working and cargo!=0:
		if not porter:
			porter=MeshInstance3D.new()
			porter.name=WEIGHT
			porter.mesh=Art.new().papers(cargo==1,true)
			porter.material_override=l.hollows._material
			porter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(porter)
		carry(l,l._pos())
	elif porter:porter.free()
	var actor=l.root.get_node_or_null(MASTER)
	if working and collected==3:
		if not actor:
			var spot:Vector2=s.fittings.position_at(l,l.sites[DOOR].pos)
			actor=l.g.castbook.spawn(l.root,"Грым",spot)
			actor.name=MASTER
	elif actor:actor.free()

func panel(s)->String:
	var l=s.g.locals
	if not active(s) or not here(l) or l.danger() or s.g.hp<=0.:return ""
	var key:=route(l)
	if l.near(key):return key
	if way==1 and cargo==0 and collected==0:
		for book in [TORCH,PRESS]:
			if l.near(book):return book
	return ""

func use(l,key:String)->bool:
	if key not in [BUNDLE,TORCH,PRESS,DOOR] or not here(l) or not l.near(key):return false
	var s=l.g.saga
	if s.field.choice.has(63):
		l.g.note(LORE[s.field.choice[63]],5.)
	elif key==panel(s):
		s.field.note=""
		s.open()
		if key==DOOR:s.g.trail.speech.say(s.g.trail,"Я обещал их вернуть. А если придут за ними, а меня нет?","Грым")
		if key==BUNDLE and way<0:s.g.trail.speech.say(s.g.trail,"Здесь всегда лежал мой букварь. Даже после того, как я сбежал.","Лаит")
	else:s.g.note(hint(s),3.)
	return true

func leave(s):
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,k:String):
	var l=s.g.locals
	var f=s.field
	f.note=""
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle" and way<0:
		f.reset()
		s._locate()
		s.g.save_game()
		s.g.panel("")
		return
	if k=="return" and way>=0 and collected==0 and cargo==0 and here(l):
		reset()
		leave(s)
		return
	var key:=panel(s)
	if key=="":return
	match key:
		BUNDLE:
			if way<0 and k in ["trail","rescue"]:
				way=int(k=="rescue")
				leave(s)
				return
			if way!=1 or cargo==0 or k not in ["hood","lining"]:return
			if (k=="lining")==folded(s):
				collected|=cargo
				cargo=0
				leave(s)
				return
			f.note="Из этого шва высыплются страницы. Вспомни плащ."
		TORCH,PRESS:
			var bit:=1 if key==TORCH else 2
			if way==1:
				if k=="book" and cargo==0 and (collected&bit)==0:
					cargo=bit
					leave(s)
				return
			if k in ["toe","heel"]:
				var right:=(k=="heel")==heel(s)
				if right:rub|=1
				else:
					rub=0
					f.note="На этом краю скобы. Они рвут бумагу."
			elif k=="dust":
				if rub==1:
					collected|=bit
					rub=0
					leave(s)
					return
				f.note="Сначала прижми лист у гладкого края."
			else:return
		DOOR:
			if k!="call":return
			f.choice[63]=way
			f.reset()
			s.count=s.needed()
			install(l)
			s.g.save_game()
			s.g.hud.queue_redraw()
			return
	install(l)
	s.g.save_game()
	s.g.hud.queue_redraw()

# A swipe runs from the plain edge of the sole over its three nails.
# Cancelled touches, old pages and vertical scrolling cannot take a print.
func grab(s,pos:Vector2)->bool:
	return way==0 and panel(s) in [TORCH,PRESS] and Rect2(sole-Vector2(108,47),Vector2(216,94)).has_point(pos)

func release(s,start:Vector2,delta:Vector2):
	if s.g.page!="saga" or not grab(s,start):return
	var first_x:=start.x-sole.x
	var across:=(first_x+delta.x)*signf(first_x)
	if absf(first_x)<29. or across> -24. or absf(delta.y)>.64*absf(delta.x):
		s.field.note="Проведи пальцем поперёк рисунка от края до края."
		s.g.hud.queue_redraw()
		return
	act(s,"heel" if first_x<0. else "toe")
	if rub==1:act(s,"dust")

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var words:="Под Ясным городом, подземелье на первом ярусе. Лаит оставил сумку у лестницы. Рядом с ней пустое место на полке."
	var height:=176
	var key:=panel(s)
	if key==BUNDLE:
		if way<0:
			words="Лаит  ·  «Здесь всегда лежал мой букварь. Даже после того, как я сбежал». На полу сажа и листки. «Пойдём по следу или соберём его книги?»"
			if s.decision==0:words+=" У входа ждут ученики."
			if s.decision==1:words+=" Охотники ушли по карте."
			Menu.button(h,m,"trail","Снять след",-150,272)
			Menu.button(h,m,"rescue","Спасти книги",150,272)
		elif cargo!=0:
			words="Плащ, который Грым шил для ученика. "
			words+=("Под воротом двойной шов. В нём уже прятали письмо Миры." if folded(s) else "Крошечный капюшон когда-то укрыл замерзавшего новичка.")
			words+=" Листки ещё сырые, в какую складку их уложить?"
			Menu.button(h,m,"hood","В капюшон",-151,278)
			Menu.button(h,m,"lining","В подкладку",151,278)
	elif key in [TORCH,PRESS]:
		if way==0:
			height=89
			words="Проведи от гладкого края к трём скобам. Или прижми лист у гладкого края и присыпь золой."
			var point:=m+Vector2(0,188)
			sole=point
			h.draw_circle(point+Vector2(-61,0),31.,h.BRASS)
			h.draw_rect(Rect2(point-Vector2(60,22),Vector2(111,44)),h.BRASS)
			h.draw_circle(point+Vector2(56,0),41.,h.BRASS)
			for i in 3:
				var x:=(-55. if not heel(s) else 58.)+(i-1)*15.
				h.draw_line(point+Vector2(x,-17),point+Vector2(x,17),Color("224268"),6.)
			s.reader._fit(h,"Пятка",m.x-166,m.y+191,110,h.IVORY,h.BODY,21)
			s.reader._fit(h,"Носок",m.x+166,m.y+191,110,h.IVORY,h.BODY,21)
			if rub!=0:h.gem(point+Vector2(-53 if heel(s) else 56,0),10,h.HIGHLIGHT)
			Menu.button(h,m,"heel","Пятка",-180,154)
			Menu.button(h,m,"toe","Носок",0,154)
			Menu.button(h,m,"dust","Зола",180,154)
		else:
			words="В прописях один и тот же кривой завиток. «Мне всё время хотелось дописать к нему хвост»." if key==TORCH else "На последней странице Грым считает дни, которые Лаит провёл в плену. Вчерашняя чёрточка ещё не высохла."
			words+=" Неси одну тетрадь за раз."
			Menu.button(h,m,"book","Поднять тетрадь",0,308)
	elif key==DOOR:
		words="Грым  ·  «Я обещал их вернуть. А если придут за ними, а меня нет?» Лаит подвигает старый вьюк. «Я пришёл. Теперь поведу тебя сам»."
		words+=" Вместо печати они скрепляют книги железными скобами." if way==0 else " Плащ ляжет вокруг книг."
		Menu.button(h,m,"call","Выслушать Лаита",0,326)
	elif here(l):
		words="На плане выбери «"+l.sites[route(l)].title+"». "
		if cargo:words+="Пакет в руке. Вернись тем же путём к сумке."
		elif way==0:words+="Сравни обе половины следа."
		else:words+="Унеси обе тетради. Каждая должна вернуться к лестнице."
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+352,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if way<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif collected==0 and cargo==0 and here(l):Menu.button(h,m,"return","Сменить способ",190,235,416,false)

# In the tavern the hunter's poster and the receipt are joined through a
# common wax seal. Undo the clasp and cross out the bounty, not the son's
# invitation. The poster is physically replaced after the chapter is signed.
func slit(s)->int:return int(s.field.choice.get(62,s.answers[62])==1)
func lines(s)->Array:
	var list:=[["За голову","7 серебра"],["Учитель","7 уроков"],["За ночлег","7 медяков"]]
	if s.traces.get(62)==0:list.reverse()
	elif s.traces.get(62)==1:list.push_front(list.pop_back())
	return list

func inspect_act(w,s,k:String):
	var state:int=w.progress.get(253,0)
	if state not in [0,1,2]:state=0
	w.notice=""
	if k=="left" or k=="right":
		if state!=0:return
		if int(k=="right")==slit(s):state=1
		else:w.notice="Здесь потянешь за письмо сына. Отпусти."
	elif k in ["0","1","2"]:
		if state!=1:return
		if lines(s)[int(k)][0]=="За голову":state=2
		else:w.notice="Число то же. Но платят за другое."
	elif k in ["hide","keep"] and state==2:
		if int(k=="keep")==s.answers[62]:
			w.Night.close(w,s,0)
			return
		w.notice="Ты обещал, что имя разделит судьбу надписи на клинке."
	else:return
	w.progress[253]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

func inspect_draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(253,0)
	if state not in [0,1,2]:state=0
	s.reader._fit(h,"Таверна  ·  семь серебряных",m.x,m.y+38,592,h.HIGHLIGHT,h.TITLE,31)
	var words:="«Мой сын учился у Грыма. Теперь платит за его голову». Два листа склеены. Отдели красную печать, не порвав письмо сына."
	if state==0:
		for j in 2:
			var x:=m.x-141+j*282
			h.draw_rect(Rect2(x-80,m.y+195,160,64),h.IVORY)
			for line in 3:h.draw_line(Vector2(x-62,m.y+206+line*12),Vector2(x+12,m.y+206+line*12),h.BRASS,3.)
			if j==slit(s):h.draw_circle(Vector2(x+46,m.y+238),21.,Color("94262f"))
			else:h.draw_rect(Rect2(x+27,m.y+212,28,33),Color("455081"))
			w.button(h,m,"left" if j==0 else "right","Снять печать" if j==slit(s) else "Снять ленту",-141+j*282,316,254)
	elif state==1:
		words="Семь медяков за постель. Семь уроков в долг. Зачеркни строку, в которой платят серебром за голову Грыма."
		var list:=lines(s)
		for j in 3:
			var x:=(j-1)*193
			s.reader._fit(h,list[j][0],m.x+x,m.y+211,179,h.GOLD,h.BODY,22)
			w.button(h,m,str(j),list[j][1],x,291,183)
	else:
		words="Сын оставил имя на обороте заказа. Поступить с ним, как с именем на рукояти? "
		words+="Ты сохранил клеймо, чтобы предъявить его свидетелям." if s.answers[62] else "Ты стёр имя, чтобы никто не смог его прочесть."
		w.button(h,m,"hide","Стереть",-145,302,269)
		w.button(h,m,"keep","Оставить",145,302,269)
	s.reader._paragraph(h,words,p+Vector2(42,69),574,110)
	s.reader._fit(h,w.notice,m.x,m.y+409,610,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	const BLUE:=Color("385575")
	const RED:=Color("9b343c")
	const TEAL:=Color("458679")
	const STEEL:=Color("acb8c5")

	func book(o:Vector3,shade:Color):
		ashlar(o,Vector3(.354,.057,.225),.024,IVORY,CLOTH)
		for d:float in S:
			ashlar(o+U*.073*d,Vector3(.372,.021,.245),.01,shade,CLOTH)
		rod(o-X*.37-Z*.23,o-X*.37+Z*.23,.093,shade,CLOTH,9)
		for j in 3:
			var q:=o+Z*(j-1)*.081+U*.101
			rod(q-X*.187,q+X*.105,.009,BRASS,METAL,5)

	func papers(first:bool,lifted:bool)->Mesh:
		rng.seed=6311
		var at:=U*.149 if not lifted else Vector3.ZERO
		book(at,BLUE if first else RED)
		if not lifted:
			for i in 3:
				var corner:=at+X*.185*i+Z*.208*i-U*.113
				ashlar(corner,Vector3(.258,.009,.19),.004,IVORY,CLOTH)
				for j in 4:
					var row:=corner+Z*(j-1)*.053+U*.016
					rod(row-X*.153,row+X*.139,.008,IRON,METAL,4)
		return finish()

	func satchel(done:int,packed:int,trail:int)->Mesh:
		rng.seed=6312
		var stain:=BLUE if done==1 else BEAM
		stone(U*.26,Vector3(.548,.3,.416),stain,CLOTH,11,.043)
		if packed&1:book(U*.45,BLUE)
		if packed&2:book(U*.652,RED)
		if done==1:
			stone(U*.658,Vector3(.536,.21,.423),BLUE,CLOTH,10,.05)
			stem([Vector3(-.22,.57,-.19),U*.897,Vector3(.431,.781,.123),Vector3(.56,.158,.154)],[.281,.165,.134,.046],TEAL,CLOTH,7,.045)
		for d:float in S:
			var offset:=X*d*.243
			stem([offset+Z*.37,offset+Z*.431+U*.369,offset+Z*.26+U*.844,offset-Z*.304+U*.835,offset-Z*.401+U*.37,offset-Z*.312],[.046,.042,.042,.045,.042,.03],OAK,CLOTH,7)
		if done==0:
			for j in 3:
				var edge:=X*(j-1)*.182+U*.849
				stem([edge-Z*.245-U*.141,edge-Z*.245,edge+Z*.245,edge+Z*.245-U*.141],[.024,.025,.024,.023],STEEL,METAL,7)
		if trail>=0:
			rod(Vector3(-.24,.45,.28),Vector3(.28,.78,.41),.054,IVORY,CLOTH,8)
			jewel(.071,.648,.42,.073,RED if trail else BRASS,METAL)
		return finish()

	func print_at(ash:bool,heel:bool,dusted:int)->Mesh:
		rng.seed=6313
		stone(Vector3.ZERO,Vector3(.819,.085,.547),SOOT if ash else BEAM,STONE,12,.04)
		stone(Vector3(-.254,.084,.0),Vector3(.175,.037,.164),BRONZE,CLOTH,9,.012)
		stone(Vector3(.234,.084,.0),Vector3(.302,.039,.21),BRONZE,CLOTH,11,.009)
		ashlar(U*.094,Vector3(.31,.015,.132),.009,BRONZE,CLOTH)
		for i in 3:
			var pos:=X*((.246 if heel else -.249)+(i-1)*.081)+U*.132
			rod(pos-Z*.116,pos+Z*.116,.018,STEEL,METAL,6)
		if dusted:ashlar(X*(.236 if not heel else -.237)+U*.138,Vector3(.178,.007,.212),.006,IVORY,CLOTH)
		return finish()

	func old_script(guild:int)->Mesh:
		rng.seed=6314
		stone(U*.192,Vector3(.453,.239,.369),IRON,STONE,10,.07)
		book(U*.437,BLUE if guild else RED)
		jewel(.213,.563,.141,.048,BRASS,METAL)
		return finish()

	func shelf(kind:int)->Mesh:
		rng.seed=6315
		for v:float in S:ashlar(X*v*.66+U*.728,Vector3(.053,.724,.245),.027,BEAM,WOOD)
		for i in 3:
			var base:=U*(.14+.57*i)
			ashlar(base,Vector3(.67,.058,.283),.015,OAK,WOOD)
			if i<2:
				book(base+U*.17-X*.162,BLUE if i==0 else RED)
				if i==0 or kind:book(base+U*.368-X*.125,TEAL)
			for j in 3:jewel(.36+j*.087,base.y,.306,.028,BRASS,METAL)
		return finish()

	func writ(result:int)->Mesh:
		rng.seed=6316
		for v:float in S:
			rod(Vector3(v*.458,0.,.06),Vector3(v*.458,1.61,0.),.066,BEAM,WOOD,8)
			for d:float in S:rod(Vector3(v*.458,.483,.058),Vector3(v*.458,0.,d*.259),.027,BRONZE,METAL,5)
		for i in 4:ashlar(Vector3(0.,.611+.25*i,0.),Vector3(.553,.116,.058),.015,OAK,WOOD)
		ashlar(Vector3(.013,1.,.078),Vector3(.375,.406,.015),.012,IVORY,CLOTH)
		if result==1:
			for i in 4:
				var a:=Vector3(-.24+.12*i,.797+.087*(i%2),.108)
				rod(a,a+Vector3(.12,.087 if i%2==0 else -.087,0),.021,RED,CLOTH,5)
		else:
			for i in (7 if result==0 else 3):
				var a:=Vector3(-.258,1.286-.082*i,.11)
				rod(a,a+X*(.36+.1*cos(i)),.012,IRON,CLOTH,5)
		jewel(.162,.729,.126,.073,RED if result<0 else BRASS,METAL)
		return finish()
