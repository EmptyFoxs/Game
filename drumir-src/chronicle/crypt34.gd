extends "res://chronicle/families34.gd"

const OFFER="Книга живых"
const INTRO="Внести адрес и вынести медь"
enum {REGISTER=1,TRACK,VAULT,RITE,BRONZE,END}
const STUD=Vector3(.774,1.11,.617)
const RELEASE=Vector3(-.096,1.11,.617)
const HANDLE=Vector3(.558,.609,.574)
const STONES=[Vector3(-.937,.717,-.516),Vector3(-.301,.717,.216),Vector3(.338,.717,-.494),Vector3(.948,.717,.226)]
var grip:=-1
var force:=0.
var origin:=Vector2.ZERO

func reset():
	stage=0
	note=""
	grip=-1
	force=0.
	data={"bound":0,"latch":0,"rite":0,"line":0,"answer":0}

func opening(t)->int:
	data.bound=t.house.copy
	return TRACK if data.bound else REGISTER

func marker()->String:
	if stage in [VAULT,RITE,BRONZE]:return "witness24" if data.answer==0 else "witness25"
	return "passage27"

func validate(t):
	data.bound=t.house.copy
	data.latch=clampi(data.latch,0,1)
	data.line=clampi(data.line,0,1)
	data.answer=clampi(data.answer,0,1)
	data.rite=clampi(data.rite,0,15)
	if stage in [VAULT,RITE]:data.answer=int(stage==RITE)
	if stage==BRONZE:
		if data.answer and data.rite!=15:stage=RITE
		if not data.answer and not data.latch:stage=VAULT
	if stage==END:stage=TRACK
	if not data.bound:stage=REGISTER

func title(t)->String:
	match stage:
		REGISTER:return "Кому прочтут имена?"
		TRACK:return "Свежая краска на могиле"
		VAULT:return "Два засова"
		RITE:return "Четыре поколения"
		BRONZE:return "Кто отлил второй язык?"
	return "Книга под стеклом" if t.house.copy==1 else "Под кожаным клапаном"

func hint()->String:
	if stage==VAULT:return "Проводи смотрителя в семейный склеп за древним поворотом."
	if stage==RITE:return "Дойди до плиты за дальней тропой. Вспомни порядок имён на камне."
	if stage==BRONZE:return "Вернись к смотрителю за старой медью."
	return "У писца на столе книга жильцов. Реши, кто увидит новый адрес."

func coda(t)->Array:
	var first:="Смотритель отодвинул второй засов." if t.choice(27)==0 else "Внизу со скрипом повернулся ключ."
	return [first,"Он прижал старую медь к уху.","«В ту ночь в городе кто-то отлил","новый язык».","Адрес оставлен в открытой книге." if t.house.copy==1 else "Обе копии у семей, адрес закрыт.", "Ночлег у семей всё ещё свободен." if t.house.lodging==1 else "Одеяло по-прежнему в трактире." if t.house.lodging==2 else "В трактире можно переночевать."]

func speak(t):
	match stage:
		REGISTER:say(t,data.line)
		TRACK:t.house.say(t,"Это я его закопал. Видишь на плите моё имя? Я обновляю краску сам. Каждый год.","Смотритель")
		VAULT:t.house.say(t,"Сначала подними ручку. Я удержу дверь с той стороны. Только потом тяни засов.","Смотритель")
		RITE:t.house.say(t,"Сначала старшие, потом младшие. Больше всех рубцов у того, кто ждал дольше.","Хранитель плиты")
		BRONZE:t.house.say(t,"Край гладкий. Старый язык никогда не бил по треснувшему колоколу.","Смотритель")
		END:t.house.say(t,"В ту ночь в городе кто-то отлил новый язык.","Смотритель")

func press(t,key:String):
	match stage:
		REGISTER:
			if key=="read":
				data.line=1
				say(t,1)
			elif key in ["public","private"]:
				if not t.house.copy:t.house.copy=1 if key=="public" else 2
				data.bound=t.house.copy
				t.mines.start(t,TRACK)
		TRACK:
			if key in ["elder","stones"]:
				data.answer=int(key=="stones")
				t.mines.start(t,RITE if data.answer else VAULT)
		VAULT,RITE:
			if key=="change":
				data.latch=0
				data.rite=0
				t.mines.start(t,TRACK)
			if stage==RITE and key.begins_with("rune") and key.right(1).is_valid_int():
				var i:=int(key.right(1))
				if i>=4 or data.rite&(1<<i):return
				var wanted:=4
				for k in 4:
					if data.rite&(1<<k):wanted-=1
				if count(t,i)!=wanted:
					note="Сначала имя с большим числом рубцов."
					return
				data.rite|=1<<i
				site(t).get_node("Petal"+str(i)).show()
				t.g.sound.play("reply")
				note="На камне распустился вереск."
				if data.rite==15:t.mines.start(t,BRONZE)
		BRONZE:
			if key=="take":decide(t,data.answer)

func count(t,i:int)->int:
	# The doorway record changes which edge one approaches from.
	return [2,4,1,3][3-i if t.house.copy==2 else i]

func grab(t,p:Vector2)->bool:
	if stage!=VAULT:return false
	if point(t,STUD).distance_to(p)<62.:grip=1
	elif not data.latch and point(t,HANDLE).distance_to(p)<57.:grip=0
	else:return false
	origin=p
	force=0.
	return true

func drag(t,p:Vector2):
	var d:Vector2=point(t,RELEASE)-point(t,STUD) if grip else point(t,HANDLE+Vector3.UP*.293)-point(t,HANDLE)
	force=clampf((p-origin).dot(d)/d.length_squared(),0.,1.)
	if grip:
		site(t).get_node("Bolt").position.x=-.87*force*(1. if data.latch else .116)
	else:site(t).get_node("Grip").position.y=.293*force

func cancel(t):
	if stage==VAULT and site(t)!=null:
		site(t).get_node("Bolt").position.x=0.
		site(t).get_node("Grip").position.y=.293 if data.latch else 0.
	force=0.
	grip=-1

func release(t):
	var slot:=grip
	var done:=force>=.74
	cancel(t)
	if not done:
		note="Доведи до упора."
	elif slot==0:
		data.latch=1
		site(t).get_node("Grip").position.y=.293
		site(t).get_node("Other").position.x=-.369
		t.g.sound.play("heavy")
		note="Смотритель отодвинул нижнюю планку."
	elif not data.latch:note="Прижато снизу. Подними ручку."
	else:t.mines.start(t,BRONZE)

func _book(n,tool,copy:int):
	var p:=Pieces.new()
	p.box(0,.511,.338,1.498,.074,.797,p.OAK,p.WOOD)
	for s in [-1.,1.]:
		p.band(.516*s,.224,.045,.076,.469,p.BEAM,p.WOOD,9)
		p.box(.313*s,.571,.359,.581,.061,.726,p.BRONZE,p.METAL)
		p.box(.313*s,.614,.359,.523,.04,.661,p.IVORY,p.CLOTH)
		for k in 6:p.box(.307*s,.641,.134+.079*k,.333+.067*cos(7.9*k),.012,.018,p.BEAM,p.WOOD)
	p._light(.739,.543,.026)
	tool.part(n,p,"Book")
	if copy:
		var q:=Pieces.new()
		if copy==2:
			q.box(.0,.676,.362,1.211,.042,.746,q.WINE,q.CLOTH)
			q.box(.0,.708,.362,.132,.043,.794,q.BEAM,q.WOOD)
			q.band(0,.49,.738,.087,.054,q.BRASS,q.METAL,12)
		else:
			for x in [-.29,.29]:q.band(x,.598,.663,.074,.066,q.ROSE,q.CLOTH,13)
		tool.part(n,q,"Closed" if copy==2 else "Open")

func _gate(n,tool):
	var p:=Pieces.new()
	for k in 9:p.box((k-4)*.256,1.104,.172,.248,2.107,.172,p.vary(p.BEAM),p.WOOD)
	for x in [-1.288,1.288]:
		for k in 7:p.box(x,.187+k*.342,.121,.328,.316,.515,p.vary(p.SLATE),p.STONE)
	p.box(0,2.343,.179,2.934,.258,.533,p.SLATE,p.STONE)
	for k in [-.813,.307,.943]:p.box(k,1.101,.367,.162,.298,.162,p.IRON,p.METAL)
	tool.part(n,p,"Gate")
	var upper:=Pieces.new()
	upper.box(.349,1.117,.479,1.33,.142,.111,upper.IRON,upper.METAL)
	upper.jewel(STUD.x,STUD.y,STUD.z,.112,upper.BRASS,upper.METAL)
	tool.part(n,upper,"Bolt")
	var lower:=Pieces.new()
	lower.box(-.216,.698,.434,1.436,.146,.09,lower.IRON,lower.METAL)
	lower.jewel(-.742,.696,.547,.079,lower.BRASS,lower.METAL)
	tool.part(n,lower,"Other").position.x=-.369 if data.latch else 0.
	var handle:=Pieces.new()
	handle._hoop(HANDLE,.144,.049,.042,handle.COPPER)
	tool.part(n,handle,"Grip").position.y=.293 if data.latch else 0.

func _rite(t,n,tool):
	var p:=Pieces.new()
	p.box(0,.142,0,2.964,.251,1.87,p.SLATE,p.STONE)
	for i in 4:
		var a:Vector3=STONES[i]
		p.box(a.x,.442,a.z,.558,.352,.718,p.CHALK,p.STONE)
		var strokes:=count(t,i)
		for j in strokes:
			var z:=a.z+.131*(j-.5*(strokes-1))
			p.rod(Vector3(a.x-.137,.635,z),Vector3(a.x+.137,.639,z),.023,p.EBONY,p.STONE,7)
		var q:=Pieces.new()
		for j in 6:
			var c:=a+Vector3(.076,-.026,.0).rotated(Vector3.UP,j*PI/3.)
			q.jewel(c.x,c.y,c.z,.071,q.WINE,q.CLOTH)
		q.jewel(a.x,a.y+.014,a.z,.052,q.BRASS,q.METAL)
		tool.part(n,q,"Petal"+str(i)).visible=bool(data.rite&(1<<i))
	tool.part(n,p,"Stones")

func _copper(n,tool):
	var p:=Pieces.new()
	for k in 3:p.box(0,.088+.148*k,.159,1.431-.19*k,.149,.951-.147*k,p.SLATE,p.STONE)
	p._hoop(Vector3(.0,1.534,.32),.133,.049,.047,p.BRASS)
	p.rod(Vector3(.0,.723,.318),Vector3(.0,1.443,.318),.084,p.BRONZE,p.METAL,13,.057)
	p.jewel(.0,.694,.318,.244,p.COPPER,p.METAL)
	for y in [1.112,1.228]:p.band(0,.318,y,.086,.045,p.BRASS,p.METAL,13)
	tool.part(n,p,"OldBronze")

func setup(t,n):
	var tool=t.weigh.scenery
	match stage:
		REGISTER,TRACK:
			porch(n,tool)
			_book(n,tool,data.bound)
			speaker(n,"herald" if stage==REGISTER else "gravekeeper","Clerk" if stage==REGISTER else "Keeper",Vector3(-.851,.041,-.113),.516)
		VAULT:_gate(n,tool)
		RITE:_rite(t,n,tool)
		BRONZE:
			_copper(n,tool)
			speaker(n,"gravekeeper","Keeper",Vector3(-.905,.0,.077),.641)
			speaker(n,"guard","Guardian",Vector3(.992,.0,-.351),-.417)

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	_book(n,tool,t.house.copy)
	speaker(n,"herald","Clerk",Vector3(-1.146,.052,.063),.612)
	speaker(n,"gravekeeper","Keeper",Vector3(1.066,.053,.084),-.459)

func camera(_t)->Array:
	if stage==RITE:return [Vector3(.0,.561,.0),Vector3(.0,3.171,1.),7.756]
	if stage in [REGISTER,END]:return [Vector3(.0,.951,.063),Vector3(0,.819,1.),7.431]
	return [Vector3(0,1.193,.249),Vector3(0,.249,1.),7.569]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		REGISTER:
			caption(t,h,c,w,data.line)
			j._lines(h,["Открытая строка позволит соседям","найти обе семьи. Под клапаном","адрес увидят только сами жильцы."],c+Vector2(0,6),w,20)
			h.button("mines34_read","Спросить фонарщицу",c+Vector2(0,157),w,false,56)
			pair(h,c,w,235,["public","private"],["Открытая запись","Копии семьям"])
		TRACK:
			t.g.wild.atlas._two_lines(h,t.house.registry(),c+Vector2(0,-91),w,20,h.IVORY)
			j._lines(h,["«Это я его закопал. Видишь на плите","моё имя? Я обновляю краску сам.»","","Смотритель готов пойти к склепу.","Можно оставить его здесь и по","обычаю назвать предков у плиты."],c+Vector2(0,-15),w,20)
			pair(h,c,w,235,["elder","stones"],["Взять с собой","У плиты"])
		VAULT:
			j._lines(h,["«Сначала подними ручку. Я удержу","дверь с той стороны. Только потом","тяни засов».","","Кольцо внизу идёт вверх.","Медный набалдашник уходит влево."],c+Vector2(0,-113),w,21)
			ring(h,point(t,STUD),37.)
			if not data.latch:ring(h,point(t,HANDLE),35.)
			info(t,h,c,w,131)
			h.button("mines34_change","Другой путь",c+Vector2(0,229),w,false,62)
		RITE:
			j._lines(h,["«Сначала старшие, потом младшие.","Больше всех рубцов у того, кто","ждал дольше».","","Коснись именных плит по порядку."],c+Vector2(0,-105),w,21)
			for i in 4:interact(h,"rune"+str(i),point(t,STONES[i]),40.)
			info(t,h,c,w,123)
			h.button("mines34_change","Другой путь",c+Vector2(0,229),w,false,62)
		BRONZE:
			j._lines(h,["Смотритель приставляет к уху","медь и бледнеет.","","«Край гладкий. Старый язык никогда","не бил по треснувшему колоколу».","","Значит, звонил другой."],c+Vector2(0,-106),w,20)
			h.button("mines34_take","Вынести старую медь",c+Vector2(0,226),w,true,62)
