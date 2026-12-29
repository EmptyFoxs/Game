extends "res://chronicle/front34.gd"

const OFFER="К походной литейной"
const INTRO="Остудить форму и узнать, кому принадлежало клеймо"
enum {FOUNDRY=1,COOL,LEAD,BACK,END}
const HANDLE=Vector3(-1.113,1.457,.393)
const STEAM=Vector3(.0,1.671,.393)
const WAX=Vector3(.512,1.017,.441)
const CUTS=[Vector3(-.873,1.184,.327),Vector3(-.289,.871,.327),Vector3(.279,1.321,.327),Vector3(.891,1.068,.327)]
var first:=Vector2.ZERO
var reach:=0.
var route:=0
var miss:=false

func reset():
	stage=0
	note=""
	data={"side":0,"line":0,"shut":0}
	reach=0.
	route=0
	miss=false

func opening(t)->int:
	data.side=int(t.ford.bell==2 or t.house.owner==3)
	return FOUNDRY

func marker()->String:
	if stage==BACK:return "witness30" if data.side else "witness29"
	return "passage28"

func validate(t):
	data.side=int(t.ford.bell==2 or t.house.owner==3)
	data.line=clampi(data.line,0,1)
	data.shut=clampi(data.shut,0,1)
	if stage==END:stage=FOUNDRY
	if stage in [LEAD,BACK] and data.shut==0:stage=COOL

func title(t)->String:
	match stage:
		FOUNDRY:return "Под медной формой"
		COOL:return "Вывести пар"
		LEAD:return "Стук с другой стороны"
		BACK:return "Зубцы клейма"
	return "Дверца литейщика" if t.choice(28)==0 else "Номер приюта"

func hint()->String:
	if stage==BACK:return "По запасной дороге к мельнице. На обломке формы те же знаки." if data.side else "Лодочник у старой стоянки сохранил вторую створку."
	return "У походной литейной слышен стук. Сначала отведи горячий пар от дверцы."

func coda(t)->Array:
	var a:=["Ты сорвал пломбу. Подмастерье","одним прыжком миновал щель."] if t.choice(28)==0 else ["На обороте клеймо приюта.","Литейщик узнал оттиск и помог","подмастерью выйти из-под формы."]
	return a+["«Мы лили копию. Кто же знал, что","она станет звать живых?»","Заказчик велел спилить одну букву."]

func speak(t):
	match stage:
		FOUNDRY:say(t,data.line)
		COOL:t.name27.say(t,"Отодвинь заслонку к середине. Если открыть дверцу сейчас, пар ударит ему в лицо.","Литейщик")
		LEAD:t.name27.say(t,"Кто там? У меня за спиной буквы, но я вижу их наоборот.","Подмастерье")
		BACK:t.name27.say(t,"Проведи от первой зарубки до четвёртой. Так я проверял каждый оттиск.","Лодочник")
		END:t.name27.say(t,"Мы лили копию. Кто же знал, что она станет звать живых?","Подмастерье")

func press(t,key:String):
	if stage==FOUNDRY:
		if key=="river":
			data.line=1
			say(t,1)
		if key=="vent":t.mines.start(t,COOL)
	elif stage==LEAD and key=="rear":t.mines.start(t,BACK)
	elif stage==BACK and key=="back":t.mines.start(t,LEAD)

func grab(t,p:Vector2)->bool:
	var target:=HANDLE if stage==COOL else WAX if stage==LEAD else CUTS[0]
	if stage not in [COOL,LEAD,BACK] or p.distance_to(point(t,target))>58.:return false
	first=p
	reach=0.
	route=0
	miss=false
	return true

func drag(t,p:Vector2):
	var n=site(t)
	if stage==BACK:
		if route>=3:return
		var cur:=point(t,CUTS[route])
		var next:=point(t,CUTS[route+1])
		if Geometry2D.get_closest_point_to_segment(p,cur,next).distance_to(p)>55.:miss=true
		if next.distance_to(p)<33.:
			route+=1
			n.get_node("Line"+str(route)).show()
		return
	var path:=point(t,STEAM)-point(t,HANDLE) if stage==COOL else point(t,WAX+Vector3.DOWN*.527)-point(t,WAX)
	reach=clampf((p-first).dot(path)/path.length_squared(),-.13,1.294)
	if stage==COOL:
		n.get_node("Valve").position.x=1.113*reach
		n.get_node("Jet").rotation.z=-1.193*reach
	else:n.get_node("Wax").position.y=-.527*reach

func cancel(t):
	var n=site(t)
	if n!=null:
		if stage==COOL:
			n.get_node("Valve").position.x=0.
			n.get_node("Jet").rotation.z=0.
		elif stage==LEAD:n.get_node("Wax").position.y=0.
		elif stage==BACK:
			for j in range(1,4):n.get_node("Line"+str(j)).hide()
	reach=0.
	route=0
	miss=false

func release(t):
	var ok:=absf(reach-1.)<.207 if stage==COOL else reach>.761 if stage==LEAD else route==3 and not miss
	cancel(t)
	if not ok:
		note="Середина золотой риски. Чуть точнее." if stage==COOL else "Потяни за печать вниз." if stage==LEAD else "Веди по излому от одного зубца к четырём."
		return
	if stage==COOL:
		data.shut=1
		t.g.sound.play("heavy")
		t.mines.start(t,LEAD)
	else:decide(t,int(stage==BACK))

func _mold(n,tool,hot:bool,open:bool):
	var p:=Pieces.new()
	for s in [-1.,1.]:
		for k in 5:p.box(s*.854,.164+k*.262,-.081,.418,.248,.784,p.SLATE,p.STONE)
	p.box(0,1.212,0,1.557,.207,.612,p.BRONZE,p.METAL)
	p.box(.0,.146,.0,1.682,.123,.863,p.BEAM,p.WOOD)
	for k in 8:p.box((k-3.5)*.146,.277,.011,.094,.192,.522,p.FIRE if hot else p.EBONY,p.LIGHT if hot else p.STONE)
	p.box(0,1.392,.046,2.682,.135,.327,p.IRON,p.METAL)
	tool.part(n,p,"Kiln")
	var door:=Pieces.new()
	door.box(.605,.0,.0,1.201,.964,.107,door.COPPER,door.METAL)
	for y in [-.377,.377]:door.box(.611,y,.046,1.24,.097,.079,door.IRON,door.METAL)
	tool.part(n,door,"Door",Vector3(-.612,.729,.283)).rotation.y=-1.382 if open else 0.
	if hot:
		var valve:=Pieces.new()
		valve._hoop(HANDLE,.132,.037,.051,valve.BRASS)
		tool.part(n,valve,"Valve")
		var q:=Pieces.new()
		for k in 5:q.rod(Vector3(0,.123*k,.0),Vector3(.094,.156+k*.119,.04),.072,q.PALE,q.GLASS,8,.147)
		tool.part(n,q,"Jet",Vector3(0,1.489,.052))
	else:
		var wax:=Pieces.new()
		if open:wax.jewel(.373,.135,.647,.108,wax.WINE,wax.CLOTH)
		else:wax.jewel(WAX.x,WAX.y,WAX.z,.146,wax.WINE,wax.CLOTH)
		tool.part(n,wax,"Wax")

func _relief(n,tool,done:bool):
	var p:=Pieces.new()
	p.box(.0,1.079,.216,2.631,.978,.131,p.BRONZE,p.METAL)
	for x in [-1.,1.]:p.band(x,0,0,.057,1.096,p.IRON,p.METAL,9)
	for i in 4:
		var v:Vector3=CUTS[i]
		for k in i+1:
			var a:=v+Vector3(.084*(k-.5*i),-.089,0)
			p.rod(a,a+Vector3(.04,.181,.0),.018,p.EBONY,p.WOOD,6)
		if i:
			var line:=Pieces.new()
			line.rod(CUTS[i-1]+Vector3.BACK*.017,v+Vector3.BACK*.018,.017,line.PALE,line.LIGHT,7)
			tool.part(n,line,"Line"+str(i)).visible=done
	tool.part(n,p,"Number")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==BACK:_relief(n,tool,false)
	else:
		_mold(n,tool,stage!=LEAD,false)
		if stage==FOUNDRY:speaker(n,"smith","Founder",Vector3(-1.292,0,.182),.591)

func outcome(t,n):
	var tool=t.weigh.scenery
	if t.choice(28)==0:_mold(n,tool,false,true)
	else:_relief(n,tool,true)
	speaker(n,"courier","Apprentice",Vector3(-1.146,.0,.832),.622)

func camera(_t)->Array:return [Vector3(0,1.081,.211),Vector3(.0,.218,1.),7.416]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		FOUNDRY:
			caption(t,h,c,w,data.line)
			j._lines(h,["Подмастерье стучит изнутри.","В ногах у него вторая отливка.","Медь ещё горячая, а голос из неё","уже зовёт смену по именам."],c+Vector2(0,5),w,21)
			pair(h,c,w,231,["river","vent"],["Где везли?","К заслонке"])
		COOL:
			j._lines(h,["Пар уходит к дверце. Отведи его","в сторону от подмастерья.","Передвинь кольцо вдоль трубы","точно под золотой знак."],c+Vector2(0,-93),w,21)
			ring(h,point(t,HANDLE+Vector3.RIGHT*1.113*reach),37.)
			var cent:=point(t,STEAM)
			h.draw_colored_polygon(PackedVector2Array([cent+Vector2(-12,-8),cent+Vector2(12,-8),cent+Vector2(0,12)]),h.GOLD)
			info(t,h,c,w,137)
		LEAD:
			j._lines(h,["«У меня за спиной буквы, но я вижу","их наоборот».","","Сорви красную пломбу движением","вниз или проверь клеймо с оборота.","Отпечаток у мельницы." if data.side else "Вторую створку увёз лодочник."],c+Vector2(0,-103),w,20)
			ring(h,point(t,WAX+Vector3.DOWN*.527*reach),39.)
			info(t,h,c,w,161)
			h.button("mines34_rear","Проверить оборот",c+Vector2(0,237),w,false,61)
		BACK:
			j._lines(h,["Подмастерья отпустят, если сверить","номер заказа с зарубками на меди.","Веди пальцем от одной насечки","к двум и дальше до четырёх."],c+Vector2(0,-101),w,20)
			for p in CUTS:ring(h,point(t,p),31.)
			info(t,h,c,w,126)
			h.button("mines34_back","К самой форме",c+Vector2(0,231),w,false,63)
