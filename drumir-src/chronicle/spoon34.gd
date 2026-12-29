extends "res://chronicle/forest34.gd"
const OFFER="На последнюю стоянку"
const INTRO="Найти ложку и место смены лодок"
enum {LEAVES=1,ASK,BOARD,PINES,END}
func reset():
	data={"spoon":0,"line":0}
	stage=0
	note=""
	drift=0.
	held=false
func marker()->String:return "witness33" if stage==PINES else "passage32"
func opening(_t)->int:return LEAVES
func validate(_t):
	for k in data:data[k]=clampi(data[k],0,1)
	if stage==END or not data.spoon:stage=LEAVES
func title(_t)->String:return ["","Что блестит в листве?","Две точки на ложке","Под смолой","Дорога от сосен","Последний пассажир"][stage]
func hint()->String:return "У двух сосен ищи дорожку от воды." if stage==PINES else "Ищи белые точки у борта лодки."
func coda(t)->Array:
	return ["Под смолой проступил кораблик." if not t.choice(32) else "От сосен по глине тянутся следы.","«Я отвёз их к алтарю. На обратном","пути ложка в лодке всё стучала.","Мне казалось, один остался».","Ива просит показать дорогу."]
func speak(t):
	if stage==LEAVES:t.name27.say(t,"Кто-то спрятал ложку в листве.","Мел")
	elif stage==ASK:say(t,data.line)
	elif stage==PINES:say(t,1)
	elif stage==END:t.name27.say(t,"На обратном пути ложка в лодке всё стучала. Мне казалось, один остался.","Лодочник")
func press(t,key:String):
	if stage==ASK:
		if key=="what":
			data.line=1
			say(t,1)
		if key=="tar":t.mines.start(t,BOARD)
		if key=="pine":t.mines.start(t,PINES)
	elif stage in [BOARD,PINES]:
		if key=="back":t.mines.start(t,ASK)
		elif stage==PINES:
			if key=="path2":decide(t,1)
			else:note="След сапога стража." if key=="path0" else "Две борозды оставил нос лодки."
func can_drag()->bool:return stage in [LEAVES,BOARD]
func handle()->Vector3:return Vector3(.472,.558,0) if stage==LEAVES else Vector3(-.642,.534,0)
func goal()->Vector3:return Vector3(-.956,.558,0) if stage==LEAVES else Vector3(1.24,.534,0)
func complete_drag(t):
	if stage==LEAVES:
		data.spoon=1
		t.mines.start(t,ASK)
	else:decide(t,0)
func shore(n,tool):
	var p:=Pieces.new()
	p.box(0,.0,0,3.048,.129,1.835,p.SLATE,p.STONE)
	for s in [-1.,1.]:
		p.band(s*.898,-.677,.0,.128,1.621,p.BEAM,p.WOOD,12)
		for j in 4:
			var y:=.761+j*.329
			p.ring(s*.898,-.677,y,.607-.072*j,y+.772,.003,p.vary(p.PINE),p.CLOTH,15)
	for i in 4:
		p.box(-.936+.095*(i%2),.077,.54-.237*i,.151,.021,.214,p.BEAM,p.WOOD)
		p.band(.903+.104*(i%2),.54-.237*i,.066,.067,.015,p.EBONY,p.WOOD,12)
		for j in 4:p.band(.903+.104*(i%2)+(j-1.5)*.031,.445-.237*i,.067,.014,.018,p.EBONY,p.WOOD,6)
	for x in [-.106,.106]:p.box(x,.071,.177,.063,.03,1.046,p.BEAM,p.WOOD)
	tool.part(n,p,"Tracks")
	speaker(n,"merchant","Boatman",Vector3(-1.395,.057,-.171),.58)
func setup(t,n):
	var tool=t.weigh.scenery
	if stage==PINES:
		shore(n,tool)
		return
	stern(n,tool,stage==BOARD)
	var p:=Pieces.new()
	if stage==BOARD:p.box(.641,0,0,2.386,.04,1.399,p.EBONY,p.WOOD)
	else:
		var q:=Pieces.new()
		q.rod(Vector3(-.24,.02,0),Vector3(.309,.02,0),.049,q.OAK,q.WOOD,10)
		q.band(.447,0,.0,.165,.04,q.OAK,q.WOOD,19)
		q.ring(.447,0,.039,.159,.091,.182,q.OAK,q.WOOD,19)
		tool.part(n,q,"Spoon",Vector3(0,.437,.46 if stage==ASK else .0))
		if stage==ASK:
			iva(n,Vector3(.884,.419,-.267))
			mel(n,Vector3(-.914,.419,-.267),3.612)
			return
		for i in 36:
			var v:=Vector3(.43*sin(i*1.343)-.18,.014*cos(i),.211*sin(i))
			var d:=Vector3(cos(i),0,sin(i))*.15
			var b:=Vector3(-d.z,.0,d.x)*.51
			p.face([v-d,v+b,v+d,v-b],p.vary([p.OAK,p.PINE,p.BRONZE][i%3]),p.CLOTH)
			p.rod(v-d,v+d,.008,p.BEAM,p.WOOD,5)
		for x in [-.056,.056]:p.jewel(x,.063,0,.03,p.CHALK,p.LIGHT)
	tool.part(n,p,"Gift",handle())
func outcome(t,n):
	if t.choice(32):shore(n,t.weigh.scenery)
	else:stern(n,t.weigh.scenery,true)
	iva(n,Vector3(1.191,.086 if t.choice(32) else .421,-.09))
func camera(_t)->Array:
	if stage in [ASK,END]:return [Vector3(.0,1.017,.0),Vector3(.0,.539,1.),7.452]
	return [Vector3(0,.412,.062),Vector3(.0,2.43,1.),7.18]
func controls(t,h,c:Vector2,w:float):
	if can_drag():
		var lines:=["Мел узнаёт белые точки.","Смахни листья за левый борт."] if stage==LEAVES else ["Ива замазала рисунок смолой.","Веди скребок к правому краю."]
		t.journal._lines(h,lines,c+Vector2(0,-73),w,20)
		guides(t,h,c,w)
	elif stage==ASK:
		caption(t,h,c,w,data.line)
		t.journal._lines(h,["Мел узнаёт белую прядь сестры.","Она узнаёт его. На вопрос об имени","Ива молча протягивает ложку."],c+Vector2(0,11),w,20)
		h.button("mines34_what","Что за две точки?",c+Vector2(0,158),w,false,61)
		pair(h,c,w,237,["tar","pine"],["Снять смолу","К соснам"])
	else:
		caption(t,h,c,w,1)
		t.journal._lines(h,["У кого были босые ноги?","Коснись следов на глине."],c+Vector2(0,1),w,20)
		for i in 3:interact(h,"path"+str(i),point(t,Vector3((i-1)*.944,.093,.542)),32.)
		info(t,h,c,w,147)
		h.button("mines34_back","К лодке",c+Vector2(0,233),w,false,59)
