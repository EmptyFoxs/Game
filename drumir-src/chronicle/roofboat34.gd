extends "res://chronicle/forest34.gd"

const OFFER="Взобраться к лодке"
const INTRO="Пройти по соляной полосе от киля"
enum {SALT=1, WORD, LIFT, CLIMB, END}
const SEAM=[Vector3(-1.08,.923,-.184),Vector3(-.174,.773,.237),Vector3(.264,.626,.684),Vector3(1.061,.623,.685)]
const EYE=Vector3(.366,.836,.056)
const HAUL=Vector3(-.664,1.753,-.094)
const TILE=Vector3(-.706,.442,.91)
var traced:=0

func reset():
	stage=0
	note=""
	data={"line":0}
	held=false
	drift=0.
	traced=0

func marker()->String:return "passage36"
func opening(_t)->int:return SALT
func title(t)->String:
	if stage==END and t.choice(36)==1:return "Черта на черепице"
	return ["","Вода пришла снизу","Лодочник","За уключину","На скользкой кровле","Рассол в сапогах"][stage]
func hint()->String:return "Проведи по белому следу от киля лодки до гири."
func validate(t):
	data.line=clampi(data.line,0,3)
	if stage==END or t.marsh32.clues!=7 or data.line<3:
		stage=SALT
		data.line=mini(data.line,2)
	traced=data.line

func witness_line(t)->String:return t.marsh32.beats(t)[0].text
func coda(t)->Array:
	return ["Сапоги полны горячего рассола." if t.choice(36)==0 else "На черепице две полосы прилива.",
		"«Я оставил в лодке один сапог.","Другой жена сушила у печи.",
		"Утром соль выступила на обоих».","Лодочник отдаёт гирю. Отнеси её","к весам на солеварне."]

func speak(t):
	if stage==SALT:t.speech.say(t,"Под килем белая полоса. Вон там, где черепица съехала.","Мирра")
	elif stage==WORD:t.speech.say(t,witness_line(t),"Лодочник")
	elif stage==END:t.speech.say(t,"Я оставил в лодке один сапог. Другой жена сушила у печи. Утром соль выступила на обоих.","Лодочник")

func press(t,key:String):
	if stage==WORD:
		if key=="lift":t.mines.start(t,LIFT)
		elif key=="climb":t.mines.start(t,CLIMB)
	elif stage in [LIFT,CLIMB] and key=="back":t.mines.start(t,WORD)

func can_drag()->bool:return stage in [SALT,LIFT,CLIMB]
func handle()->Vector3:return SEAM[data.line] if stage==SALT else EYE
func goal()->Vector3:return SEAM[3] if stage==SALT else (HAUL if stage==LIFT else TILE)

func grab(t,p:Vector2)->bool:
	traced=data.line
	return super.grab(t,p)

func drag(t,p:Vector2):
	if stage!=SALT:
		super.drag(t,p)
		var man=site(t).get_node("Boatman")
		if stage==LIFT:man.position.y=.649+drift*.61
		else:man.rotation.y=-.339-drift*.697
		return
	if traced==3:return
	var a:=point(t,SEAM[traced])
	var d:=point(t,SEAM[traced+1])-a
	drift=clampf((p-a).dot(d)/maxf(.01,d.length_squared()),0.,1.)
	if p.distance_to(a+d*drift)>53.:return
	var start:Vector3=SEAM[traced]
	site(t).get_node("Gift").position=start.lerp(SEAM[traced+1],drift)
	if drift>.89:
		traced+=1
		site(t).get_node("Gift").position=SEAM[traced]

func cancel(t):
	if held and stage in [LIFT,CLIMB] and site(t)!=null:
		var man=site(t).get_node("Boatman")
		man.position.y=.649
		man.rotation.y=-.339
	super.cancel(t)
	traced=data.line

func release(t):
	if stage!=SALT:
		super.release(t)
		return
	var reached:=traced
	cancel(t)
	if reached==data.line:
		note="Веди вдоль соли, от кольца к кольцу."
		return
	for i in range(data.line,reached):note=t.marsh32.inspect(i,t.g.watch.night(),t.g.locals.marks)
	data.line=reached
	traced=reached
	site(t).get_node("Gift").position=SEAM[reached]
	if reached==3:t.mines.start(t,WORD)

func complete_drag(t):
	if stage in [LIFT,CLIMB]:t.mines.resolve(t,int(stage==CLIMB))

func roof(n,tool,mark:bool,departed:=false):
	var p:=Pieces.new()
	p.rng.seed=34037
	for s in [-1.,1.]:
		p.box(1.236*s,.338,-.445,.144,.742,.186,p.BEAM,p.WOOD)
		p.rod(Vector3(1.241*s,.769,-.876),Vector3(1.241*s,.192,1.23),.081,p.BEAM,p.WOOD,9)
	for j in 7:
		for i in 10:
			var x:float=(i-4.5)*.312+.044*(j%2)
			var z:float=-.835+j*.31
			var y:float=.73-z*.287
			p.box(x,y,z,.304,.103,.344,p.vary(p.WINE,.76,1.46),p.TILE)
			p.rod(Vector3(x-.138,y+.051,z-.181),Vector3(x-.138,y+.042,z+.17),.026,p.COPPER,p.TILE,8)
	if mark:
		for i in 3:
			var a:Vector3=SEAM[i]
			p.rod(a,SEAM[i+1],.034,p.IVORY,p.STONE,10)
			for j in 12:
				var v:=a.lerp(SEAM[i+1],j/12.)
				p.jewel(v.x,.029+v.y,v.z+.055*sin(j),.025,p.CHALK,p.GLASS)
	tool.part(n,p,"SaltTiles" if mark else "Tiles")
	if departed:return
	var q:=Pieces.new()
	for j in 7:
		var x:float=(j-3)*.315
		q.box(x,.927,-.576,.306,.12,.687-.272*x*x,q.vary(q.OAK),q.WOOD)
		for s in [-1,1]:
			var z:float=-.576+s*(.324-.164*x*x)
			q.box(x,1.018,z,.315,.256,.079,q.vary(q.BEAM),q.WOOD)
			q.box(x,1.145,z,.315,.037,.082,q.BRASS,q.METAL)
	for x in [-1.11,1.11]:
		q.box(x,1.013,-.576,.087,.253,.359,q.BEAM,q.WOOD)
	q.band(-.664,-.482,.935,.054,.855,q.BEAM,q.WOOD,10)
	q._hoop(Vector3(-.664,1.753,-.385),.124,.038,.029,q.BRASS)
	q.band(1.061,.685,.56,.176,.184,q.IRON,q.METAL,15)
	q._hoop(Vector3(1.061,.816,.685),.121,.038,.032,q.BRASS,15)
	tool.part(n,q,"RoofBoat")

func setup(t,n):
	var tool=t.weigh.scenery
	roof(n,tool,true)
	if stage!=SALT:speaker(n,"courier","Boatman",Vector3(.67,.649,.056),-.339)
	if not can_drag():return
	var p:=Pieces.new()
	if stage==SALT:p.jewel(0,.078,0,.087,p.PALE,p.LIGHT)
	else:
		p._hoop(Vector3.ZERO,.122,.041,.039,p.BRASS)
		p.rod(Vector3(.0,-.093,0),Vector3(0,-.249,0),.036,p.BRONZE,p.METAL,9)
	tool.part(n,p,"Gift",handle())

func outcome(t,n):
	var down:bool=t.choice(36)==1
	var tool=t.weigh.scenery
	roof(n,tool,down,t.choice(39)>=0)
	var p:=Pieces.new()
	if down:
		for s in [-1.,1.]:p.rod(Vector3(-.757+s*.278,.093,1.385),Vector3(-.757+s*.278,1.121,-.171),.048,p.OAK,p.WOOD,8)
		for i in 6:p.box(-.757,.16+.181*i,1.272-.273*i,.576,.072,.077,p.BEAM,p.WOOD)
	else:
		p.box(.424,.972,.128,.107,1.432,.117,p.BEAM,p.WOOD)
		p.box(-.033,1.639,.128,1.093,.086,.103,p.OAK,p.WOOD)
		for x in [-.409,-.082]:
			p.box(x,1.464,.242,.195,.218,.351,p.EBONY,p.WOOD)
			p.rod(Vector3(x,1.513,.183),Vector3(.424,1.612,.128),.017,p.OAK,p.WOOD,7)
			p.band(x,.337,1.224,.106,.225,p.BEAM,p.WOOD,12)
			p.band(x,.337,1.212,.117,.052,p.BRASS,p.METAL,12)
			for i in 8:
				p.jewel(x+.022*sin(i),1.165-.072*i,.348+.036*i,.027+.013*cos(i),p.PALE,p.GLASS)
			p.rod(Vector3(x,.586,.632),Vector3(x,.452,1.109),.029,p.PALE,p.WATER,8)
	tool.part(n,p,"Ladder" if down else "Brine")
	if t.choice(39)<0:speaker(n,"courier","Boatman",Vector3(.642,.623,.193),-.482)

func camera(_t)->Array:
	if stage==SALT:return [Vector3(.0,.686,.115),Vector3(0,2.64,1),7.33]
	return [Vector3(0,1.19,.044),Vector3(.0,.767,1.),7.76]

func controls(t,h,c:Vector2,w:float):
	if stage==SALT:
		t.journal._lines(h,["Мирра","«Под килем белая полоса. Вон там,","где черепица съехала».","","Веди по соли, от лодки до гири.","Можно отпустить на каждом изгибе."],c+Vector2(0,-115),w,20)
		for i in range(traced,4):ring(h,point(t,SEAM[i]),36. if i==traced else 19.)
		info(t,h,c,w,156)
	elif stage==WORD:
		t.journal.fit(h,"Лодочник",c+Vector2(0,-115),22,w,h.GOLD,h.BODY)
		t.g.wild.atlas._two_lines(h,witness_line(t),c+Vector2(0,-52),w,20,h.IVORY)
		t.journal._lines(h,["Черепица ползёт под его ногами.","Вытянем за пояс? Или спустимся","и посмотрим, где была вода?"],c+Vector2(0,38),w,20)
		pair(h,c,w,220,["lift","climb"],["Вытянуть","Спуститься"])
	else:
		var lines:=["Подтяни петлю на поясе","к кольцу над кормой."] if stage==LIFT else ["Спускайся по верёвке.","Веди петлю к нижней черепице."]
		t.journal._lines(h,lines,c+Vector2(0,-57),w,21)
		guides(t,h,c,w)
