extends "res://chronicle/floe34.gd"
const OFFER="Поймать восьмую звезду"
const INTRO="Найти ошибку на карте неба"
enum {ASK=1,GLASS,SNOWDRIFT,END}
const RADIUS:=1.11
var pointer_start:=0.
var offset:=0.
var sparkle:=0.
func reset():
	data={"notch":0,"tracks":0}
	stage=0
	held=false
	offset=0.
	note=""
func marker()->String:return "witness46" if stage==SNOWDRIFT else "passage45"
func opening(_t)->int:return ASK
func validate(_t):
	data.notch=posmod(data.notch,8)
	data.tracks=clampi(data.tracks,0,3)
	if stage==END:stage=ASK
func title(_t)->String:return ["","Восьмая звезда","Карта неба","Кто идёт по насту?","Созвездие волка"][stage]
func hint()->String:return "У патруля проверь отпечатки лап." if stage==SNOWDRIFT else "Линза осталась у перевала."
func words()->Array:return ["Звездочёт","Ветер сдвигает свет, а не звёзды. На стекле три прорези. Найди три неподвижных луча."]
func coda(t)->Array:
	if not t.choice(45):return ["Горизонт встал на место.","За стеклом белая шерсть","и два клыка. Мы смотрели","прямо в глаз Вожака."]
	return ["У огонька четыре лапы.","Последняя метка без когтей.","«Он хромает. Он нас куда-то","ведёт, а не гонит прочь»."]
func star(i:int,r:=RADIUS)->Vector3:
	return Vector3(cos(i*PI/4.)*r,.61,sin(i*PI/4.)*r)
func footprint(i:int)->Vector3:
	return Vector3(-1.125+.75*i,.083,-.516 if i%2 else .503)
func aligned()->bool:return data.notch==3
func grab(t,p:Vector2)->bool:
	if stage!=GLASS:return false
	var center:=point(t,Vector3(0,.61,0))
	var r:=center.distance_to(point(t,star(0)))
	if absf(p.distance_to(center)-r)>57.:return false
	pointer_start=(p-center).angle()
	held=true
	note=""
	return true
func spin(t):
	site(t).get_node("Lens").rotation.y=-data.notch*PI/4.-offset
func drag(t,p:Vector2):
	var center:=point(t,Vector3(0,.61,0))
	offset=wrapf((p-center).angle()-pointer_start,-PI,PI)
	spin(t)
func cancel(t):
	held=false
	offset=0.
	if site(t) and site(t).has_node("Lens"):spin(t)
func release(t):
	data.notch=posmod(data.notch+roundi(offset*4./PI),8)
	cancel(t)
	note="Три луча в прорезях. Проверь стекло." if aligned() else "Остался сдвоенный луч."
func press(t,key:String):
	if key=="back":t.mines.start(t,ASK)
	elif stage==ASK:
		if key=="glass":t.mines.start(t,GLASS)
		if key=="follow":t.mines.start(t,SNOWDRIFT)
	elif stage==GLASS and key=="check":
		if aligned():t.mines.resolve(t,0)
		else:note="Ложный свет. Сведи три медных ободка с белыми звёздами."
	elif stage==SNOWDRIFT and key.begins_with("paw"):
		var i:=int(key.right(1))
		if i!=data.tracks:note="Начни слева. Огонёк оставляет зигзаг."
		elif i==3:t.mines.resolve(t,1)
		else:
			data.tracks+=1
			site(t).get_node("Wisp").position=footprint(data.tracks)
			note="След %d из четырёх. Огонёк сдвинулся."%data.tracks
func tick34(t,dt:float):
	if stage!=SNOWDRIFT or not site(t):return
	sparkle+=dt
	site(t).get_node("Wisp").position.y=.27+.117*sin(sparkle*4.)
func printset(n,tool,show:bool):
	ice(n,tool)
	var p:=Pieces.new()
	for i in 4:
		var v:=footprint(i)
		p.band(v.x,v.z,.015,.122,.052,SHELF,p.STONE,12)
		for j in 4:
			var pos:=v+Vector3(.151+.064*sin(j),0,(j-1.5)*.093)
			p.band(pos.x,pos.z,.019,.056,.043,SHELF,p.STONE,9)
			if i<3:p.box(pos.x+.074,.066,pos.z,.078,.02,.024,p.EBONY,p.STONE)
	tool.part(n,p,"Spoor")
	if show:
		var q:=Pieces.new()
		q.jewel(0,0,0,.086,q.PALE,q.LIGHT)
		q.jewel(0,.152,0,.043,q.CHALK,q.LIGHT)
		tool.part(n,q,"Wisp",footprint(data.tracks))
func disk(n,tool,pos:int,found:bool):
	ice(n,tool)
	var p:=Pieces.new()
	p.band(0,0,.02,.47,.461,p.SLATE,p.STONE,16)
	p.band(0,0,.48,1.368,.073,p.BRONZE,p.METAL,44)
	p.band(0,0,.551,1.309,.018,SHELF,p.METAL,44)
	var q:=Pieces.new()
	for j in 8:
		var pt:=star(j)
		var fixed:=j in [3,4,6]
		p.jewel(pt.x,.574,pt.z,.09 if fixed else .037,p.CHALK if fixed else FROST,p.LIGHT)
		if fixed:
			p.rod(pt+Vector3(0,-.031,-.158),pt+Vector3(0,-.031,.158),.014,p.CHALK,p.LIGHT,6)
		if j not in [0,1,3]:continue
		var a:=pt-Vector3.UP*.61
		q.rod(Vector3.ZERO,a*.8,.033,q.COPPER,q.METAL,8)
		for k in 16:q.rod(a+Vector3(.178,0,0).rotated(Vector3.UP,TAU*k/16.),a+Vector3(.178,0,0).rotated(Vector3.UP,TAU*(k+1)/16.),.022,q.BRONZE,q.METAL,7)
	q.band(0,0,-.028,.529,.07,q.BLUE,q.METAL,31)
	if found:
		for d in [-1.,1.]:
			for i in 7:q.rod(Vector3(.19*d,.066,.112),Vector3((.19+i*.041)*d,.067,-.21+.033*i),.033,q.CHALK,q.CLOTH,6)
			q.ring(d*.164,.16,.038,.095,.382,.006,SNOW,q.STONE,8)
	tool.part(n,p,"Firmament")
	tool.part(n,q,"Lens",Vector3(0,.639,0)).rotation.y=-pos*PI/4.
func setup(t,n):
	if stage==END:outcome(t,n)
	elif stage==SNOWDRIFT:printset(n,t.weigh.scenery,true)
	else:disk(n,t.weigh.scenery,data.notch,false)
func outcome(t,n):
	if t.choice(45):printset(n,t.weigh.scenery,false)
	else:disk(n,t.weigh.scenery,3,true)
func camera(_t)->Array:return [Vector3(0,.4,0),Vector3(0,9.,1.),7.368]
func controls(t,h,c:Vector2,w:float):
	if stage==ASK:
		frost_prompt(t,h,c,w,["Одна звезда пошла против","ветра и встала у часового.","Карта или следы на снегу?"])
		pair(h,c,w,204,["glass","follow"],["Линза","За светом"])
		return
	if stage==GLASS:
		caption(t,h,c,w,1)
		t.journal._lines(h,["Вращай обод пальцем.","Совмести три белых луча","с медными кольцами."],c+Vector2(0,0),w,20)
		h.button("mines34_check","Заглянуть в линзу",c+Vector2(0,93),w,true,59)
	else:
		t.journal._lines(h,["Коснись следов по порядку.","Ищи мерцание у лапы.","У какой нет когтей?"],c+Vector2(0,-82),w,20)
		for i in 4:interact(h,"paw"+str(i),point(t,footprint(i)),30. if i!=data.tracks else 39.)
	info(t,h,c,w,164)
	return_button(h,c,w)
