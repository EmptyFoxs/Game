extends RefCounted

# The parade follows the hero through the existing district navigation mesh.
# No activity, including the moving patrol, can resolve chapter 028 by itself.
const FRAME="ribbon34_frame"
const SIGNAL="ribbon34_signal"
const REMAINS="ribbon34_remains"
const GUIDE="Ribbon34_usher"
const LADY="Ribbon34_Taali"
const TITLES=["Почётный обход","Чужой номер"]
const LORE=[
	"Таали отвернулась от своего портрета и поклонилась пустым трибунам. За ней повернули все головы. Синий плащ мелькнул у портала. Теперь за воротами ждут гонца.",
	"Стас вычеркнул подложный номер из сетки. На обороте пропуска остался адрес таверны в Ясном городе. Туда уже понесли список проигравших."
]
const SOUTH=Vector2(-4.65,4.48)
const HALL=Vector2(-2.31,1.37)
const PRESS="ribbon34_block"
enum {PORTRAIT, PARADE, STENCIL, INTERCEPT, REPORT}
var phase:=PORTRAIT
var rub:=0
var bearer:=Vector2.INF
var chain:=PackedVector2Array()
var cool:=0.

func reset():
	phase=PORTRAIT
	rub=0
	bearer=Vector2.INF
	chain.clear()
	cool=0.

func write(cfg):
	# Before the parade starts the position is deliberately unknown.
	# Do not put a non-finite vector in the portable JSON profile.
	var pos:Variant=bearer if phase==PARADE and bearer.is_finite() else null
	cfg.set_value("saga","ribbon34",[phase,rub,pos])

func read_save(s,cfg):
	reset()
	if s.current()!=28 or not s.field.step or s.ready() or s.receipt or s.tracing:return
	var a=cfg.get_value("saga","ribbon34",[])
	if not a is Array or a.size()!=3 or not a[0] is int or not a[1] is int or (a[2]!=null and not a[2] is Vector2):return
	if a[0] not in range(5) or a[1] not in range(8):return
	if a[0]<STENCIL and a[1]!=0:return
	if a[0]>=INTERCEPT and a[1]!=7:return
	phase=a[0]
	rub=a[1]
	if phase==PARADE and a[2] is Vector2 and a[2].is_finite():bearer=a[2]

func echo(s)->String:
	return "Лаит вернул пропуск с печатью. У портрета висит такая же алая лента." if s.field.choice.get(27)==0 else "Стас снял дубликат. Синий обрывок на нём совпадает с бахромой портрета."

func start(s):
	install(s.g.locals)
	s.g.note(hint(s),3.)

func live(s)->bool:return s.current()==28 and s.field.playing(s)

func hint(s)->String:
	match phase:
		PORTRAIT:return "Южный замок · портрет Таали"
		PARADE:return "Веди знаменосца к Таали" if s.g.locals.kind=="city" else "На улицу · к свите"
		STENCIL:return "Восковая доска у писаря"
		INTERCEPT:return "Найди дозорного на улице"
	return "Стас · передать номер"

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=31 or l.vault:return "exit"
	if phase in [PORTRAIT,STENCIL]:
		if l.kind=="city":return "castle"
		if l.kind!="castle":return "exit"
		return FRAME if phase==PORTRAIT else PRESS
	if l.kind!="city":return "exit"
	if phase==PARADE:return SIGNAL
	return "guard1" if phase==INTERCEPT else "companion"

func _site(l,key:String,title:String,at:Vector2,mesh:Mesh):
	l.g.saga.field.cup._prop(l,key,title,at,Vector2.ZERO,mesh)

func _remove(l,key:String):
	if l.target==key:l.stop()
	if l.sites.has(key) or l.root.has_node(key):l.g.saga.field.cup._clear(l,key)

func _street(l):
	if not l.root.has_node(SIGNAL):
		_site(l,SIGNAL,"Знак Таали",SOUTH,Art.new().staff(false))
		var taali=l.g.castbook.spawn(l.root,"Таали",SOUTH+Vector2(-.84,-.33))
		taali.name=LADY
	if not l.root.has_node(GUIDE):
		var start_at:Vector2=l.sites.castle.pos
		if not bearer.is_finite() or not l.valid(bearer,.35) or l.nav.plan(bearer,SOUTH,.35).is_empty():bearer=start_at
		var visitor=l.streets._actor("herald",bearer)
		visitor.name=GUIDE
		var standard:=MeshInstance3D.new()
		standard.mesh=Art.new().staff(true)
		standard.material_override=l.streets._material._material
		visitor.add_child(standard)
		standard.position=Vector3(.31,.46,.14)
		chain.clear()
		cool=0.

func install(l):
	if not l.active or l.region!=31 or l.kind not in ["castle","city"]:return
	var s=l.g.saga
	var keep:int=s.field.choice.get(28,-1)
	var active:=live(s)
	if l.kind=="castle":
		if active and phase==PORTRAIT:
			if not l.sites.has(FRAME):
				_site(l,FRAME,"Оборот портрета",HALL,Art.new().easel(s.field.choice.get(27,-1)))
				var lady=l.g.castbook.spawn(l.root,"Таали",HALL+Vector2(.93,-.26))
				lady.name=LADY
		else:
			_remove(l,LADY)
			_remove(l,FRAME)
		if active and phase==STENCIL:
			if not l.sites.has(PRESS):_site(l,PRESS,"Восковая доска",Vector2(3.24,1.91),Art.new().wax())
		else:_remove(l,PRESS)
		return
	if active and phase==PARADE:
		_street(l)
	else:
		for key in [SIGNAL,LADY,GUIDE]:_remove(l,key)
	if keep>=0 and not l.sites.has(REMAINS):
		_site(l,REMAINS,TITLES[keep],SOUTH,Art.new().staff(false,true) if keep==0 else Art.new().wax(true))
	elif keep<0:_remove(l,REMAINS)

# Only one short path is kept. Follow at walking speed through corners. A
# return trip to the hall or a reload leaves the standard where it stopped.
func tick(l,p:Vector2,dt:float):
	if phase!=PARADE or not live(l.g.saga) or not l.root.has_node(GUIDE):return
	var guest=l.root.get_node(GUIDE)
	cool-=dt
	if bearer.distance_to(SOUTH)<1.82 or bearer.distance_to(p)<.96:
		guest.walking(false)
		return
	if cool<=0. or chain.is_empty():
		cool=.28
		chain=l.nav.plan(bearer,p,.35)
	while not chain.is_empty() and bearer.distance_to(chain[0])<.04:chain.remove_at(0)
	if chain.is_empty():
		guest.walking(false)
		return
	var d:=bearer.direction_to(chain[0])
	guest.walking(true)
	guest.rotation.y=lerp_angle(guest.rotation.y,atan2(d.x,d.y),minf(1.,dt*9.))
	bearer=bearer.move_toward(chain[0],dt*3.35)
	guest.position=Vector3(bearer.x,0,bearer.y)

func ready_for_signal()->bool:return bearer.distance_to(SOUTH)<2.48

func use(l,key:String)->bool:
	var s=l.g.saga
	if key==REMAINS and s.field.choice.has(28):
		l.g.note(LORE[s.field.choice[28]],6.)
		return true
	if not live(s):return false
	if key not in [FRAME,PRESS,SIGNAL,"companion"] and not (key=="guard1" and phase==INTERCEPT):return false
	if key!=route(l):
		l.g.note(hint(s),3.5)
		return true
	if key==SIGNAL and not ready_for_signal():
		l.g.note("Подожди знаменосца у Таали",3.)
		return true
	s.field.note=""
	s.open()
	var line:String=voice(s)
	if line!="":
		var speaker:="Таали" if phase in [PORTRAIT,PARADE] else ("Дозорный" if phase==INTERCEPT else "Стас")
		l.g.trail.speech.say(l.g.trail,line,speaker)
	return true

func _near(s)->bool:
	var l=s.g.locals
	if not l.active or l.region!=31 or not live(s):return false
	var key:=route(l)
	if key not in [FRAME,PRESS,SIGNAL,"companion","guard1"] or not l.near(key):return false
	if phase==PARADE:return ready_for_signal()
	return phase!=REPORT or l.visitor=="Стас"

func _change(s,to:int):
	phase=to
	s.field.note=""
	install(s.g.locals)
	s.g.panel("")
	s.g.note(hint(s),3.5)
	s.g.save_game()

func _finish(s,side:int):
	s.field.choice[28]=side
	if side==1:s.accounts.told[28]=1
	s.field.reset()
	s._resolve(side)
	install(s.g.locals)

func seal(s)->int:
	return 1 if s.field.choice.get(27)==1 else 0

func strip(s)->int:
	return 1 if s.witness.history.get(104,[0,"",-1])[2]==1 else 0

func act(s,key:String):
	var l=s.g.locals
	if key=="battle" and phase==PORTRAIT:
		s.field.reset()
		install(l)
		s.g.save_game()
		return
	if key=="map":
		s.field.briar.preview(s)
		return
	if not _near(s):return
	s.field.note=""
	match phase:
		PORTRAIT:
			if key=="wave":_change(s,PARADE)
			elif key=="copy":_change(s,STENCIL)
		PARADE:
			if key not in ["red","blue"]:return
			if key==("red" if seal(s)==0 else "blue"):_finish(s,0)
			else:s.field.note="Таали качает головой. Покажи, что осталось у Стаса."
		STENCIL:
			if key in ["edge","centre","back"]:
				var n:int=["edge","centre","back"].find(key)
				if rub&(1<<n):s.field.note="Оттиск уже снят. Не разотри рисунок."
				elif n==1 and rub!=5:s.field.note="Средняя полоса съехала. Закрепи оба края."
				else:rub|=1<<n
				s.g.save_game()
			elif key=="peel" and rub==7:_change(s,INTERCEPT)
		INTERCEPT:
			if key not in ["one","two"]:return
			if key==("one" if strip(s)==0 else "two"):
				s.accounts.evidence[28]=1
				_change(s,REPORT)
			else:s.field.note="Дозорный отдёрнул плащ. Посмотри на шов у застёжки."
		REPORT:
			if key=="record":_finish(s,1)

func voice(s)->String:
	match phase:
		PORTRAIT:return "Стас просил меня не выходить к трибунам. Скажешь, что я сама решила? Я могу увести за собой весь двор."
		PARADE:return "Один взмах, и они пойдут за мной. Ты ведь помнишь, что осталось у Стаса после отбора?"
		INTERCEPT:return "Это шнур распорядителя. У гонца его отобрали вместе с именем. Посчитай, сколько раз проколот шов."
		REPORT:return "У меня две колонки. В одной имя, в другой долг. Мира числится в обеих. Что прикажешь делать с этой строкой?"
	return ""

func _button(h,m:Vector2,id:String,txt:String,x:int,w:int,y:=276):
	h.button("saga_field_"+id,txt,m+Vector2(x,y),w,true,66)

func _rubbing(h,m:Vector2,s):
	for i in 3:
		var x:=m.x+(i-1)*154.
		var c:=Vector2(x,m.y+166)
		var exposed:bool=(rub&(1<<i))!=0
		h.draw_rect(Rect2(c-Vector2(75,38),Vector2(150,76)),Color("cbb184") if exposed else Color("593b3a"))
		if not exposed:continue
		if i==1:
			h.draw_arc(c,28.,0.,TAU,32,Color("582612"),5.,true)
			h.words("VII",c,23,Color("582612"))
		else:
			var sign:=1 if i==0 else -1
			for j in 3:
				var p:=c+Vector2(-57*sign,11*j-11)
				h.draw_line(p,c+Vector2(62*sign,-21+9*j),Color("604333"),3.,true)
			if strip(s):h.gem(c+Vector2(0,19),6.,Color("633123"))

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var title:=hint(s)
	var text:=""
	var clue:=""
	if not _near(s):
		match phase:
			PORTRAIT:text="Таали ждёт у портрета в зале Славы. Войди в замок со двора. Выбор у портрета уведёт тебя с обычной встречи со Стасом."
			PARADE:text="Выйди во двор и доведи знаменосца от дверей замка до Таали у сигнального флага. Если ты ушёл вперёд, подожди его у флага."
			STENCIL:text="В зале Славы справа от входа писарь оставил дощечку и мягкий воск."
			INTERCEPT:text="Дозорный обходит замок, портал и ворота. Покажи ему оттиск на воске."
			REPORT:text="На площади Стас сверяет пропуска. Отдай ему копию и показания дозорного."
	else:
		text=voice(s)
		match phase:
			PORTRAIT:
				title="Таали · за рамой"
				clue="Первая леди турнира касается шнура на обороте."
				_button(h,m,"wave","Отвлечь трибуны",-146,278)
				_button(h,m,"copy","Снять оттиск",146,278)
			PARADE:
				title="Таали · сменить путь"
				clue="Алая лента победителя." if seal(s)==0 else "Оборванный шнур дублёра."
				_button(h,m,"red","Алая лента",-145,270)
				_button(h,m,"blue","Синий шнур",145,270)
			STENCIL:
				title="Слепок с изнанки"
				text="Прижми края, затем середину. Сними воск."
				_rubbing(h,m,s)
				if rub==7:_button(h,m,"peel","Снять слепок",0,336)
				else:
					for j in 3:_button(h,m,["edge","centre","back"][j],["Левый край","Середина","Правый край"][j],(j-1)*193,180)
			INTERCEPT:
				title="Дозорный · накидка"
				clue="Камень оставил один след." if strip(s)==0 else "Нить Клопа прошла сквозь два прокола."
				_button(h,m,"one","Один",-137,252)
				_button(h,m,"two","Два",137,252)
			REPORT:
				title="Стас · залог за гонца"
				_button(h,m,"record","Записать подложный номер",0,460)
	s.reader._fit(h,title,m.x,m.y+37,594,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(45,68),568,58 if phase==STENCIL and _near(s) else 134)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+208,590,Color("8aecde"),h.BODY,21)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+345,594,h.GOLD,h.BODY,20)
	h.button("saga_field_resume","К герою",m+Vector2(-191,414),177,false,65)
	if phase==PORTRAIT:_button(h,m,"battle","Прямой путь",191,205,414)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",-8,161,414)

class Art extends "res://wild/places/atelier.gd":
	const BLUE=Color("389aca")
	const HONEY=Color("ffce73")
	const VELVET=Color("8a1d39")
	func ribbon(a:Vector3,b:Vector3,colour:Color):
		var old:=a
		for j in range(1,13):
			var t:=j/12.
			var centre:=a.lerp(b,t)+Vector3(.09*sin(8.*t),-.18*sin(PI*t),.051*sin(PI*3*t))
			var width:=Vector3(.064,.0,.025)
			face([old-width,centre-width,centre+width,old+width],colour,CLOTH)
			face([old+width,centre+width,centre-width,old-width],colour,CLOTH)
			rod(old+width,centre+width,.008,HONEY,METAL)
			old=centre

	func easel(previous:int)->Mesh:
		rng.seed=3428
		for side in S:
			rod(Vector3(.50*side,0,.15),Vector3(.15*side,2.19,0),.052,OAK,WOOD,7)
		rod(Vector3(0,0,-.51),Vector3(0,2.14,.01),.079,BEAM)
		box(0,1.39,.04,1.38,1.61,.09,BRONZE,METAL)
		box(0,1.39,.10,1.24,1.47,.046,DARK,CLOTH)
		for side in S:
			box(.632*side,1.39,.136,.05,1.53,.044,BRASS,METAL)
			for sy in S:
				jewel(.63*side,1.39+.727*sy,.16,.069,BRASS)
				box(0,1.39+sy*.721,.139,1.26,.045,.031,BRASS,METAL)
		# Gilt profile in a laurel wreath, a slashed sash draped over the frame.
		var before:=Vector3(.46,1.41,.145)
		for j in range(1,23):
			var d:=j*TAU/22.
			var pt:=Vector3(.46*cos(d),1.41+.577*sin(d),.145)
			rod(before,pt,.018,HONEY,METAL)
			if j%2==0:jewel(pt.x,pt.y,.151,.037,BRASS)
			before=pt
		face([Vector3(-.34,1.12,.184),Vector3(.27,1.12,.184),Vector3(.014,1.44,.184),Vector3(-.16,1.44,.184)],BRASS,METAL)
		rod(Vector3(-.061,1.37,.19),Vector3(-.04,1.72,.19),.121,HONEY,METAL,10,.188)
		rod(Vector3(-.18,1.71,.172),Vector3(-.29,1.23,.177),.146,BRONZE,METAL,9,.031)
		jewel(-.04,1.78,.26,.08,HONEY)
		ribbon(Vector3(.43,2.19,.19),Vector3(.63,.49,.28),BLUE if previous==1 else VELVET)
		jewel(.411,2.18,.207,.088,BRASS)
		return finish()

	func staff(held:bool,complete:=false)->Mesh:
		rng.seed=2842
		if not held:
			ring(0,0,0,.36,.13,.28,IRON,METAL,10)
			band(0,0,.125,.285,.068,BRASS,METAL)
		var height:=1.86 if held else 2.21
		rod(Vector3.ZERO,Vector3.UP*height,.043,BEAM,WOOD,8,.031)
		for n in 3:band(0,0,height-.08-n*.12,.067,.051,HONEY,METAL,8)
		jewel(0,height+.08,0,.128,HONEY,LIGHT)
		if not held:flag(0,height-.124,0.,.94,1.23,BLUE if complete else VELVET)
		ribbon(Vector3(0,height-.07,.075),Vector3(.51,height-1.32,.19),VELVET if held else BLUE)
		if complete:ribbon(Vector3(0,height-.07,.075),Vector3(-.55,height-1.32,.19),HONEY)
		return finish()

	func wax(closed:=false)->Mesh:
		rng.seed=3429
		for side in S:
			for z in [-.24,.24]:
				rod(Vector3(side*.57,0,z),Vector3(side*.48,.91,z),.066,OAK,WOOD,8)
			box(side*.51,.44,0,.07,.11,.51,BEAM,WOOD)
		box(0,.88,0,1.3,.09,.77,BRONZE,METAL)
		box(0,.948,0,1.23,.07,.69,OAK,WOOD)
		box(0,.99,0,.76,.061,.59,IVORY,CLOTH)
		band(0,0,1.02,.213,.021,VELVET,CLOTH,15)
		if closed:
			for x in [-.42,.42]:
				rod(Vector3(x,.89,-.21),Vector3(x,1.96,-.21),.036,BEAM)
			box(0,1.55,-.161,.95,.72,.08,IVORY,CLOTH)
			for j in 6:box(-.026,1.76-j*.081,-.106,rng.randf_range(.41,.78),.023,.021,DARK,CLOTH)
			ribbon(Vector3(-.34,1.92,.01),Vector3(-.54,.57,.35),BLUE)
			jewel(.31,1.31,-.12,.11,VELVET)
		else:
			lantern(-.495,0,1.,.61)
			band(.466,0,1.,.078,.18,IRON,METAL,9)
			rod(Vector3(.46,1.06,0),Vector3(.66,1.52,.11),.031,BRASS,METAL,6,.011)
		return finish()
