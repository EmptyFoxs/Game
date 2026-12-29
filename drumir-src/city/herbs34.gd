extends "res://city/returns23.gd"

# A split impression. During handling a witness may be visited before
# the smith. The outside cord and the inside proof are independent.
const HONEY:=Color("ecbd6b")
const POOL:=Color("70d6c1")
const SIGNS:=["Ключ","Перо","Крыло"]
const BUNDLES:=["Лён","Соль","Иссоп"]
const STAMPS:=["press0","press1","press2"]
const LOADS:=["linen","salt","hyssop"]

static func reset(t):
	t.data.die34=1+(t.g.build.job+int(t.g.build.race))%3
	t.data.witness34=0
	t.data.braid34=0

static func inspect(t,actions:Array):
	var d=t.data
	var hint:=""
	match t.speaker:
		"merchant":
			if d.courier==1:
				if d.witness34==0:actions.append(["priest","Спросить в храме"])
				hint="На оттиске уцелел край. Можешь сперва расспросить жрицу."
			if d.courier==2:hint="Три тюка на складе. Какой из них забрать, знает жрица."
			if d.courier==3:hint="Трава нужна больным до темноты. Примерь пломбу к узлу."
			if d.courier==4 and d.braid34>0:
				hint="У прилавка уже стоит твоя корзина для лекаря." if d.braid34==1 else "Из остатка иссопа я связала венки. Узнаёшь свою тесьму?"
		"smith":
			if d.courier==1:hint="Совмести выемки с тремя зубцами. Первой примеркой печать не испортить."
		"priest":
			if d.courier==1 and d.witness34==0:
				actions.push_front(["trace","Снять оттиск"])
				hint="У печати две половины. Сохраним трещину, пока металл ещё холодный."
			if d.courier==1 and d.witness34==1:
				hint="Рисунок снят на воск. В кузнице ищи знак «%s»."%SIGNS[d.die34-1]
				actions.push_front(["smith","В кузницу"])
			if d.courier==2:
				hint="В трещине волокна стебля. Завяжем их узлом лекаря или заплетём под шов?"
		"gravekeeper":
			if not d.oath and d.souls>0:
				hint="Решать тебе. К корням нельзя привязать чужую душу без согласия."
	return hint

static func available(t)->Array:
	var d=t.data
	match t.hand34:
		"mend":
			if t.speaker=="smith" and d.courier==1:return STAMPS
		"bless":
			if t.speaker=="priest" and d.courier==2:return ["knot","seam"]
		"deliver":
			if t.speaker=="merchant" and d.courier==3:return LOADS
		"oath":
			if t.speaker=="gravekeeper" and not d.oath and d.souls>0:return ["plant","keep"]
	return []

static func apply(t,cmd:String):
	var d=t.data
	match t.hand34:
		"mend":
			if STAMPS.find(cmd)!=d.die34-1:
				t.reply="Не входит. Совмести все три зубца с выемками."
				return
			d.courier=2
			t.reply="Воск сохранил след. Покажи его жрице." if d.witness34 else "Сталь сомкнулась. Что за нить зажало внутри? Спроси в храме."
		"bless":
			d.braid34=1 if cmd=="knot" else 2
			d.courier=3
			t.reply="Найди синий узел с травой на рынке." if d.braid34==1 else "Ищи шов с парой красных стежков и травой."
		"deliver":
			if cmd!="hyssop":
				t.reply="Под бечевой белеет соль. Этот тюк уйдёт в коптильню." if cmd=="salt" else "Узел похож, но нить сухая. Лён нужен паруснику."
				return
			d.courier=4
			d.silver+=18
			t.earn(50)
			t.reply="Иссоп уже у лекаря. Получено 18 серебра и 50 опыта."
		"oath":
			if cmd=="keep":
				t.reply="Камень остаётся у тебя. Тис подождёт."
			else:
				d.oath=1
				d.souls-=1
				t.earn(35)
				t.reply="Под тисом загорелся знак. Попадание вернёт до 3 здоровья."
	t.hand34=""
	refresh(t)

static func refresh(t):
	if not is_instance_valid(t.root):return
	var mood:=Vector2i(t.data.braid34 if t.data.courier==4 else 0,int(bool(t.data.oath)))
	if t.root.get_meta("marks34",Vector2i.ZERO)==mood:return
	t.root.set_meta("marks34",mood)
	for label in ["Gathered34","Yew34"]:
		var n=t.root.get_node_or_null(label)
		if n:
			t.root.remove_child(n)
			n.queue_free()
	if mood.x:
		var goods=load("res://city/herbs34.gd").new()
		goods.goods34(mood.x)
		goods._place(t.root,"Gathered34",Vector2(8.97,6.04))
	if mood.y:
		var yew=load("res://city/herbs34.gd").new()
		yew.root34()
		yew._place(t.root,"Yew34",Vector2(-13.12,-11.97))

func goods34(mode:int):
	var color:=POOL if mode==1 else ROSE
	for i in 3:
		var x:=(i-1)*.52
		var y:=.45+.09*(i%2)
		if mode==1:
			band(x,0,.03,.235,y,OAK,WOOD)
			for j in 3:band(x,0,y*(.22+j*.35),.242,.029,BEAM,WOOD)
		else:rod(Vector3(x,0.,0.),Vector3(x,y,0.),.023,BRONZE)
		for j in 12:
			var theta:=j*TAU/12.
			var top:=Vector3(x+cos(theta)*.21,y+.18+sin(4.*theta)*.09,sin(theta)*.21)
			rod(Vector3(x,y-.13,0.),top,.038,PINE,CLOTH,4,.01)
			jewel(top.x,top.y,top.z,.062,Color("ac8bce") if j%2 else SNOW,CLOTH)
		band(x,0.,y,.13,.07,color,CLOTH)

func root34():
	for i in 6:
		var arm:=Vector3(cos(i*PI/3.),0.,sin(i*PI/3.))
		var elbow:=arm*.49+Vector3.UP*.081
		rod(Vector3(0,.067,0),elbow,.073,BEAM,WOOD,6,.04)
		rod(elbow,arm*.84+arm.cross(Vector3.UP)*.16,.051,BRONZE,WOOD,5,.016)
		jewel(elbow.x,.14,elbow.z,.072,POOL,GLASS)

static func pins(h,pos:Vector2,shape:int,raised:bool):
	var pattern:int=[11,21,26][shape]
	for i in 5:
		var x:=pos.x+(i-2)*21.
		var tooth:bool=(pattern&(1<<i))!=0
		h.draw_rect(Rect2(x-8,pos.y,16,11),HONEY if raised else Color("5b453b"))
		if tooth:h.draw_rect(Rect2(x-8,pos.y+(-14 if raised else 10),16,15),HONEY if raised else POOL)

static func draw(t,h):
	var d=t.data
	var keys:=available(t)
	var c:Vector2=h.size*.5
	var panel:=Rect2(c-Vector2(523,286),Vector2(1046,572))
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("06070996"))
	h.draw_colored_polygon(h.bevel(panel,14),Color("101c25fc"))
	h.rim(panel,14,h.GOLD,Color("785a3d"))
	var title:=""
	var line:=""
	var labels:=[]
	match t.hand34:
		"mend":
			title="Кузница   ·   сломанный край"
			line="Воск жрицы сохранил знак «%s»."%SIGNS[d.die34-1] if d.witness34 else "Выбери матрицу, чьи зубцы совпадают с выемками."
			labels=SIGNS
			pins(h,c-Vector2(0,111),d.die34-1,false)
		"bless":
			title="Храм   ·   нить в трещине"
			line="Выбери, чем пометить партию иссопа. Остаток пойдёт в корзины или на венки."
			labels=["Синий узел","Алый шов"]
		"deliver":
			title="Рынок   ·   три тюка"
			line="Иссоп пахнет мятой. Под швом застряли стебли." if d.braid34==2 else "Узел лекаря синий. Внутри должны быть стебли."
			labels=["Сухая нить","Белая крупка","Запах мяты"]
		"oath":
			title="У корней старого тиса"
			line="Отдай один Камень Душ за Поглощение или оставь его. Вернуться можно позже."
			labels=["Положить под корни","Сохранить камень"]
	h.words(title,c-Vector2(0,222),38,h.HIGHLIGHT,h.TITLE)
	t.g.trail.journal.fit(h,line,c-Vector2(0,158),23,948.,h.IVORY,h.BODY)
	for i in keys.size():
		var p:=c+Vector2((i-(keys.size()-1)*.5)*303,13)
		h.draw_circle(p,68,Color("21323b"))
		h.draw_circle(p,68,Color("87714b"),false,2.,true)
		match t.hand34:
			"mend":pins(h,p, i,true)
			"oath":
				if i==0:
					for side:int in [-1,1]:
						for j in 3:h.draw_line(p,p+Vector2(side*(22+j*13),10+j*10),HONEY,4.,true)
				h.gem(p-Vector2(0,9),26,POOL)
			_:
				var blue:bool=i==0 if t.hand34=="bless" else i==0 or (i==2 and d.braid34!=2)
				for side:int in [-1,1]:
					h.draw_arc(p+Vector2(side*18,0),20,0.,TAU,24,POOL if blue else Color("ed805e"),7.,true)
				if blue:h.gem(p,11,POOL)
				else:
					for n in [-1,1]:h.draw_line(p+Vector2(n*22,-15),p+Vector2(n*12,15),Color("f9dbc1"),4.,true)
		h.button("buy_"+keys[i],labels[i],p+Vector2(0,126),280,false,72)
		h.zones["buy_"+keys[i]]=Rect2(p-Vector2(141,73),Vector2(282,241))
	t.g.trail.journal.fit(h,t.reply,c+Vector2(0,194),21,962.,POOL,h.BODY)
	h.button("resume","Отойти",c+Vector2(0,242),244,false,57)
