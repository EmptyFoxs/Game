extends "res://chronicle/families34.gd"

const OFFER="Дождаться ночной смены"
const INTRO="Проследить за писцом и сверить описи"
enum {DESK=1,WINDOW,DOOR,TREASURY,PAGES,END}
const PANE=[Vector3(-.884,1.31,-.613),Vector3(.0,1.31,-.613),Vector3(.884,1.31,-.613)]
const MARKS=[Vector3(-.651,.916,-.451),Vector3(-.651,.916,.442),Vector3(.651,.916,-.451),Vector3(.651,.916,.442)]
var held:=-1
var cursor:=Vector2.ZERO

func reset():
	stage=0
	note=""
	held=-1
	data={"detour":0,"paid":0,"proof":0}

func opening(t)->int:
	data.detour=int(t.ford.bell==2)
	return DESK

func marker()->String:
	if stage==DOOR:return "witness22" if data.detour else "witness23"
	return "passage21"

func validate(t):
	data.detour=int(t.ford.bell==2)
	data.paid=clampi(data.paid,0,1)
	data.proof&=3
	if stage==END:stage=DESK
	if stage==PAGES:t.house.ledger|=data.proof

func title(t)->String:
	match stage:
		DESK:return "Одна книга на двоих"
		WINDOW:return "Поймать отражение"
		DOOR:return "На заставе" if data.detour else "У нижнего настила"
		TREASURY:return "Милостыня с именем"
		PAGES:return "Дневная и ночная"
	return "Те, кому должны" if t.choice(21)==0 else "Кошель старого дозора"

func hint()->String:
	if stage==DOOR:return "Следуй за огоньком писца к объездной будке." if data.detour else "За огоньком писца к нижнему настилу. Ищи его в окнах."
	return "Возле лавки дождись смены. У писца осталось второе перо."

func coda(t)->Array:
	var kept:=["У казначея список неполученных","денег. В самом низу имя стража."] if t.choice(21)==0 else ["В кошеле именные медяки. Старый","страж прижимает свой к груди."]
	return kept+["В дневной описи мать Риты хозяйка.","В ночной семья Тима внесла плату","за крышу с правом остаться.","Обе печати подлинные."]

func speak(t):
	match stage:
		DESK:say(t,0)
		WINDOW:say(t,1)
		DOOR:say(t,2)
		TREASURY:t.house.say(t,"Монеты без имени не беру. За чужую службу мне уже отдавали деньги.","Нищий")
		PAGES:t.house.say(t,"Я казначей. Жду тех, кто не получил жалованья.","Казначей")
		END:t.house.say(t,"Завтра покажу тебе ключ. Поверишь замку, если мне не веришь?","Тим")

func _wait(t):
	var g=t.g
	if g.watch.hour()>=18. or g.watch.hour()<4.5:return
	g.watch.elapsed+=(19.-g.watch.hour())*20.
	g.watch.streets.refresh=true
	g.wild.climate._forecast(0.,true)

func window()->int:
	if stage==WINDOW:return 2 if data.detour else 0
	return 0 if data.detour else 1

func _watch(t):
	if t.g.watch.night():return true
	note="Рассвело. Дождись следующей смены."
	return false

func press(t,key:String):
	match stage:
		DESK:
			if key=="wait":
				_wait(t)
				t.mines.start(t,WINDOW)
		WINDOW,DOOR:
			if key=="wait":
				_wait(t)
				t.mines.start(t,stage)
			elif key in ["pane0","pane1","pane2"] and _watch(t):
				if int(key.right(1))!=window():
					note="Этот свет не дрожит. Смотри на блики в воде."
				else:
					t.g.sound.play("echo")
					t.mines.start(t,DOOR if stage==WINDOW else TREASURY)
		TREASURY:
			if key in ["ask","pay"]:
				data.paid=int(key=="pay")
				t.mines.start(t,PAGES)
		PAGES:
			if key=="read":
				if data.proof==3:decide(t,data.paid)
				else:note="Обе записи важны. Кто владел домом? Кто чинил крышу?"

func grab(t,pos:Vector2)->bool:
	if stage!=PAGES:return false
	for i in 4:
		if pos.distance_to(point(t,MARKS[i]))<59.:
			held=i
			cursor=pos
			return true
	return false

func drag(_t,pos:Vector2):cursor=pos
func cancel(_t):held=-1

func release(t):
	var i:=held
	cancel(t)
	if i<0 or cursor.distance_to(point(t,MARKS[i]))>58.:return
	if i not in [0,3]:
		note="Здесь плата за постой. Ищи печь и кровельный молоток."
		return
	data.proof|=1 if i==0 else 2
	t.house.ledger|=data.proof
	site(t).get_node("Seal"+str(i)).show()
	note="Печь. Подпись матери Риты." if i==0 else "Молоток. Взнос за крышу внесён семьёй Тима."
	t.g.sound.play("chime")

func _panes(n,tool):
	porch(n,tool,true)
	var p:=Pieces.new()
	p.box(0,.058,.379,2.928,.033,1.247,p.TEAL,p.WATER)
	for i in 3:
		var pt:Vector3=PANE[i]
		var x:=pt.x
		p.box(x,pt.y,-.834,.88,1.09,.079,p.SLATE,p.GLASS)
		for s in [-1.,1.]:p.box(x+.408*s,pt.y,-.738,.074,1.11,.14,p.BEAM,p.WOOD)
		p.box(x,1.809,-.731,.873,.073,.1,p.BEAM,p.WOOD)
		p.box(x,.787,-.701,.898,.102,.295,p.OAK,p.WOOD)
		p.box(x,1.569,-.734,.81,.049,.083,p.OAK,p.WOOD)
		p._light(x,.872,-.612)
		var glow:=Pieces.new()
		for j in 7:
			var half:float=.21-.017*j
			glow.box(.034*sin(2.3*j),0,-.268+.098*j,half,.014,.028,glow.FIRE,glow.LIGHT)
		var reflection=tool.part(n,glow,"Beam"+str(i),Vector3(x,.083,.331))
		if i==window():
			_glow(n,tool,Vector3(x,1.185,-.605),"Candle")
			reflection.scale.y=1.46
			var anim=reflection.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
			anim.tween_property(reflection,"scale:x",.87,.334).from(1.72)
			anim.tween_property(reflection,"scale:x",1.72,.383)
			p.box(x,.084,.827,.311,.021,.061,p.CHALK,p.LIGHT)
			p.box(x,.084,.937,.271,.021,.061,p.CHALK,p.LIGHT)
		else:
			reflection.scale.x=.729
			reflection.scale.z=.505
	tool.part(n,p,"Crossing" if not data.detour else "Detour")

func _ledgers(n,tool):
	bench(n,tool)
	var p:=Pieces.new()
	for s in [-1.,1.]:
		var x:float=s*.65
		p.box(x,.848,0,1.139,.051,1.884,p.WINE if s<0 else p.TEAL,p.CLOTH)
		p.box(x,.88,0,1.039,.022,1.756,p.IVORY,p.CLOTH)
		for j in 3:p.box(x,.894,(j-1)*.054,.804,.01,.014,p.BEAM,p.WOOD)
	for i in 4:
		var v:Vector3=MARKS[i]
		match i:
			0:
				p.box(v.x,.912,v.z,.462,.03,.381,p.COPPER,p.STONE)
				p.box(v.x,.93,v.z+.078,.224,.033,.211,p.EBONY,p.STONE)
				p.box(v.x+.112,.923,v.z-.243,.121,.035,.153,p.BEAM,p.WOOD)
			3:
				p.rod(v+Vector3(-.039,0,.244),v+Vector3(.038,.0,-.157),.039,p.BEAM,p.WOOD,7)
				p.box(v.x+.034,.932,v.z-.161,.406,.071,.126,p.IRON,p.METAL)
			_:
				for j in 2:
					var x:=v.x+(j-.5)*.186
					p.band(x,v.z,.901,.126,.035,p.BRONZE,p.METAL,14)
					p.band(x,v.z,.938,.081,.019,p.BRASS,p.METAL,14)
		var q:=Pieces.new()
		q.band(v.x+.327,v.z+.02,.931,.123,.072,q.WINE,q.CLOTH,12)
		q.jewel(v.x+.327,.994,v.z+.02,.038,q.BRASS,q.METAL)
		tool.part(n,q,"Seal"+str(i)).visible=(i==0 and bool(data.proof&1)) or (i==3 and bool(data.proof&2))
	tool.part(n,p,"Books")

func _purse(n,tool,pay:bool):
	var p:=Pieces.new()
	if pay:
		p.ring(0,.612,.051,.224,.292,.289,p.WINE,p.CLOTH,16)
		p.ring(0,.612,.292,.289,.534,.122,p.WINE,p.CLOTH,16)
		p.band(0,.612,.446,.207,.045,p.BRASS,p.METAL,18)
		p.rod(Vector3(-.093,.193,.904),Vector3(-.093,.361,.904),.017,p.BRASS,p.METAL)
		p.rod(Vector3(-.093,.361,.904),Vector3(.072,.361,.904),.017,p.BRASS,p.METAL)
		p.rod(Vector3(-.093,.275,.904),Vector3(.072,.275,.904),.017,p.BRASS,p.METAL)
	else:
		p.box(0,.697,.318,.79,1.244,.052,p.BEAM,p.WOOD)
		p.box(0,.801,.365,.71,.94,.036,p.IVORY,p.CLOTH)
		for k in 8:p.box(-.023,.482+k*.093,.389,.421+.106*cos(k*2.82),.018,.017,p.BEAM,p.WOOD)
	for i in 4:p.band(.188+i*.094,.887,.064+i*.013,.083,.043,p.BRASS,p.METAL,13)
	tool.part(n,p,"Purse" if pay else "Unpaid")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage in [WINDOW,DOOR]:_panes(n,tool)
	elif stage==PAGES:_ledgers(n,tool)
	else:
		porch(n,tool)
		speaker(n,"merchant" if stage==DESK else "gravekeeper","Clerk" if stage==DESK else "Treasurer",Vector3(-.737,.052,-.186),.327)
		_purse(n,tool,stage==TREASURY)

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	_purse(n,tool,t.choice(21)==1)
	speaker(n,"gravekeeper","Treasurer",Vector3(-.857,.052,-.089),.511)
	speaker(n,"guard","Elder",Vector3(1.112,.051,.077),-.541)

func camera(_t)->Array:
	if stage==PAGES:return [Vector3(0,.892,0),Vector3(0,4.221,1.),7.51]
	if stage in [WINDOW,DOOR]:return [Vector3(0,1.002,0),Vector3(0,.574,1.),7.8]
	return [Vector3(0,1.156,.011),Vector3(.0,.313,1.),7.6]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		DESK:
			caption(t,h,c,w,0)
			j._lines(h,["За лавкой три окна. В лужах горят","три отражения. У окна со свечой","огонёк двоится.","","Сейчас   ·   "+t.g.watch.clock()],c+Vector2(0,1),w,21)
			h.button("mines34_wait","Следом за писцом" if t.g.watch.night() else "Дождаться вечера",c+Vector2(0,217),w,true,62)
		WINDOW,DOOR:
			caption(t,h,c,w,1 if stage==WINDOW else 2)
			j._lines(h,["Вглядись в отражение у ног.","Две светлые полоски у самого края","лужи укажут окно со свечой.","Коснись его, пока там писец."],c+Vector2(0,11),w,21)
			info(t,h,c,w,186)
			if t.g.watch.night():
				for i in 3:interact(h,"pane"+str(i),point(t,PANE[i]))
			else:h.button("mines34_wait","Дождаться вечера",c+Vector2(0,225),w,true,61)
		TREASURY:
			j._lines(h,["«Монеты без имени не беру.","За чужую службу мне уже отдавали","деньги».","","Нищий на паперти не смотрит","на серебро. В ночной книге лежит","медяк с именем старого стража."],c+Vector2(0,-97),w,21)
			pair(h,c,w,224,["ask","pay"],["Расспросить","Вернуть медяк"])
		PAGES:
			caption(t,h,c,w,2)
			j._lines(h,["«Я казначей. Жду тех, кто не получил","жалованья». Найди печь слева","и кровельный молоток справа."],c+Vector2(0,9),w,20)
			for i in 4:ring(h,point(t,MARKS[i]),33.)
			info(t,h,c,w,144)
			h.button("mines34_read","Сверить описи",c+Vector2(0,232),w,true,62)
