extends "res://chronicle/floe34.gd"
const OFFER="К ледяному козырьку"
const INTRO="Понять, как дозор исчез подо льдом"
enum {ASK=1,RESIN,BEND,HOOK,HAUL,END}
var wind:=0.
func reset():
	data={}
	stage=0
	note=""
	drift=0.
	held=false
	wind=0.
func marker()->String:return "passage44"
func opening(_t)->int:return ASK
func validate(_t):
	if stage==END:stage=ASK
func title(_t)->String:return ["","Сапоги над головой","Щепка с живицей","Куда тянет дым?","За край льда","Возвращённый конец","Оборот перевала"][stage]
func hint()->String:return "Осмотри следы под ледяным козырьком."
func words()->Array:return ["Дозорный","Я шёл за сестрой. Шаги слышал прямо над собой. Как мне к ней подняться?"]
func coda(t)->Array:
	if t.choice(44):return ["Ты вытянул верёвку. На конце","два узла, один в другом.","«Так сестра вязала, пока пальцы","слушались. Она там живая!»"]
	return ["Дым огибает следы и уходит","вниз, под перевал.","«Сестра снизу. Лёд перевернул","след, как зеркало»."]

func press(t,key:String):
	if key=="back":t.mines.start(t,ASK)
	elif stage==ASK:
		if key=="smoke":t.mines.start(t,RESIN)
		if key=="hook":t.mines.start(t,HOOK)
	elif stage==BEND:
		if key=="under":t.mines.resolve(t,0)
		if key=="above":note="Выше следов дым не поднимается. Проследи за концом струи."
func can_drag()->bool:return stage in [RESIN,HOOK,HAUL]
func handle()->Vector3:
	if stage==RESIN:return Vector3(-1.19,.34,.54)
	if stage==HOOK:return Vector3(-.96,.3,.5)
	return Vector3(1.19,1.91,.36)
func goal()->Vector3:
	if stage==RESIN:return Vector3(.12,.34,.54)
	if stage==HOOK:return Vector3(1.19,1.91,.36)
	return Vector3(-.96,.3,.5)
func complete_drag(t):
	if stage==HAUL:t.mines.resolve(t,1)
	else:t.mines.start(t,BEND if stage==RESIN else HAUL)

func canopy(n,tool):
	ice(n,tool)
	var p:=Pieces.new()
	p.rng.seed=831
	for i in 11:
		var x:=(i-5)*.306
		p.box(x,2.105,-.21,.31,.216+.04*cos(i),1.17+.18*cos(i),p.vary(FROST),p.STONE)
		if absf(x)>1.2:p.ring(x,-.258,1.21+.43*sin(i),.015,2.11,.142,FROST,p.STONE,6)
	for i in 5:
		var x:=(i-2)*.404
		var z:=.25-.19*(i%2)
		p.band(x,z,1.935,.136,.081,SHELF,p.STONE,12)
		p.box(x,1.978,z-.142,.18,.092,.122,p.EBONY,p.WOOD)
		for j in 3:p.box(x,1.927,z+.076*j-.07,.172,.024,.022,p.SLATE,p.STONE)
	for x in [-1.491,1.491]:p.rod(Vector3(x,0,-.73),Vector3(x,2,-.63),.144,p.SLATE,p.STONE,8)
	p.rod(Vector3(1.07,1.916,.23),Vector3(1.28,1.916,.53),.04,p.BRONZE,p.METAL,10)
	tool.part(n,p,"TracksAbove")

func trace(n,tool,knot:bool):
	var p:=Pieces.new()
	if knot:
		p.rod(Vector3(1.19,1.91,.36),Vector3(.91,.489,.504),.033,p.OAK,p.WOOD,9)
		for j in 2:
			var last:=Vector3(.91,.489,.504)
			for i in 19:
				var a:=i*TAU/18.
				var v:=Vector3(.91+.167*sin(a),.489+.138*(cos(a)-1.)+.113*j,.504+.071*cos(2*a))
				p.rod(last,v,.032,p.CHALK if j else p.BRONZE,p.CLOTH,7)
				last=v
		tool.part(n,p,"WatchKnot")
	else:
		p.band(.12,.54,.28,.145,.096,p.WINE,p.WOOD,11)
		p.jewel(.12,.415,.54,.063,p.BRONZE,p.LIGHT)
		tool.part(n,p,"Bark")
		var q:=Pieces.new()
		for i in 19:
			var k:=i/18.
			q.band(.12+1.11*k*k,.55+.076*sin(i),.412+1.224*sin(PI*k)-.273*k,.038+k*.046,.106,q.CHALK if i<10 else q.PALE,q.CLOTH,8)
		tool.part(n,q,"Plume")
func tick34(t,dt:float):
	var n=site(t)
	if not n or not n.has_node("Plume"):return
	wind+=dt
	n.get_node("Plume").scale.x=.997+.072*sin(wind*3.)
func setup(t,n):
	if stage==END:
		outcome(t,n)
		return
	var tool=t.weigh.scenery
	canopy(n,tool)
	if stage==ASK:speaker(n,"guard","Brother",Vector3(-.81,.012,.21),.73)
	if stage==BEND:trace(n,tool,false)
	if can_drag():
		var p:=Pieces.new()
		if stage==RESIN:
			p.band(0,0,-.06,.16,.143,p.WINE,p.WOOD,13)
			p.jewel(0,.082,0,.086,p.BRONZE,p.LIGHT)
		else:
			for i in 4:p.rod(Vector3(-.163+i*.073,-.173,.0),Vector3(-.089+i*.073,.122,.032),.041,p.OAK,p.WOOD,8)
			p.rod(Vector3(.07,.0,.02),Vector3(.191,.241,.08),.036,p.CHALK,p.METAL,8)
		tool.part(n,p,"Gift",handle())
func outcome(t,n):
	canopy(n,t.weigh.scenery)
	trace(n,t.weigh.scenery,bool(t.choice(44)))
	speaker(n,"guard","Brother",Vector3(-.86,.02,.37),.83)
func camera(_t)->Array:return [Vector3(.0,1.115,.02),Vector3(.0,.056,1.),7.44]
func controls(t,h,c:Vector2,w:float):
	if stage==ASK:
		frost_prompt(t,h,c,w,["Дозорный ищет сестру.","Пять шагов на потолке.","Шестого нет."])
		pair(h,c,w,206,["smoke","hook"],["Дым смолы","Дать конец"])
	elif stage==BEND:
		caption(t,h,c,w,1)
		pair(h,c,w,67,["above","under"],["Наверх","Под лёд"])
		info(t,h,c,w,155)
		return_button(h,c,w)
	else:
		caption(t,h,c,w,1)
		var hints={RESIN:["Подвинь чашу под след.","Куда потянется дым?"],HOOK:["Забрось крюк на скобу","у правого края льда."],HAUL:["Линь натянулся!","Потяни обратно вниз."]}
		t.journal._lines(h,hints[stage],c+Vector2(0,19),w,20)
		guides(t,h,c,w)
