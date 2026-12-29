extends "res://chronicle/river34.gd"

const OFFER="Прочитать старую кору"
const INTRO="Найти имена лесных пленников"
enum {GROVE=1,MARKS,DEBT,WIFE,PIN,END}
const SIGNS=[Vector3(-.385,1.774,.528),Vector3(.385,1.774,.528),Vector3(-.385,.914,.528),Vector3(.385,.914,.528)]
const SLIP=Vector3(-.94,1.147,.888)
const NAIL=Vector3(.015,1.327,.537)
var hold:=-1
var cursor:=Vector2.ZERO

func reset():
	stage=0
	note=""
	hold=-1
	data={"mask":0}

func opening(_t)->int:return GROVE
func marker()->String:return "witness18" if stage==WIFE else "passage17"

func validate(_t):
	data.mask&=6
	if stage==END:stage=GROVE
	elif stage>MARKS and data.mask!=6:stage=MARKS

func title(t)->String:
	match stage:
		GROVE:return "Срежешь имя, уйдёт долг"
		MARKS:return "Чья рука резала?"
		DEBT:return "Сколько стоит имя"
		WIFE:return "Двадцать вёсен"
		PIN:return "При всех"
	return "Молодая кора" if t.choice(17)==0 else "Расписка на виду"

func hint()->String:
	if stage==WIFE:return "Веди поручителя к настилу у реки. Жена должника встретит вас с распиской."
	if stage==PIN:return "Приколи расписку на ствол в роще. Пусть про неё узнают и другие."
	return "Разыщи белое дерево за камышами. Смотритель покажет зарубки."

func coda(t)->Array:
	var result:=["Здесь снова можно прочесть имена.","За них больше не растут проценты."] if t.choice(17)==0 else ["Расписку теперь видит вся роща.","«Это ведь моя подпись, — признаёт","поручитель. — Мы уплатили тогда же»."]
	return result+["Свидетель помнит флаг у брода." if t.ford.witness==1 else "За него говорит знак на доске.","У самой воды караульный шепчет,","что в копии вместо кромки узел."]

func speak(t):
	match stage:
		GROVE:say(t,0)
		MARKS:t.speech.say(t,"Срежешь имя, уйдёт долг. А узнает ли меня дома жена?","Должник")
		DEBT:say(t,1)
		WIFE:t.speech.say(t,"Вот его имя, вот моё. Двадцать вёсен я храню эту бумагу. Зачем вы прислали за ним снова?","Жена")
		PIN:t.speech.say(t,"Приколи её поверх зарубок. При всех.","Поручитель")
		END:say(t,2)

func grab(t,p:Vector2)->bool:
	if stage==PIN and p.distance_to(point(t,SLIP))<74.:hold=4
	elif stage==MARKS:
		for i in 4:
			if p.distance_to(point(t,SIGNS[i]))<55.:hold=i
	if hold<0:return false
	cursor=p
	return true

func drag(t,p:Vector2):
	cursor=p
	if hold==4:
		var dx:=point(t,SLIP+Vector3.RIGHT)-point(t,SLIP)
		var dy:=point(t,SLIP+Vector3.UP)-point(t,SLIP)
		var d:=Transform2D(dx,dy,point(t,SLIP)).affine_inverse()*p
		site(t).get_node("Receipt").position=SLIP+Vector3(clampf(d.x,-.26,2.),clampf(d.y,-.84,1.),0)

func cancel(t):
	if hold==4 and site(t)!=null and site(t).has_node("Receipt"):site(t).get_node("Receipt").position=SLIP
	hold=-1

func release(t):
	var i:=hold
	cancel(t)
	if i==4:
		if cursor.distance_to(point(t,NAIL))<68.:_close(t,1)
		else:note="Подведи середину бумаги к гвоздю."
	elif i>=0 and cursor.distance_to(point(t,SIGNS[i]))<68.:
		if i in [0,3]:
			note="Здесь две ветви сходятся. Буква! Я оставлю её в покое."
			return
		data.mask|=1<<i
		site(t).get_node("Wax"+str(i)).show()
		note="Ровные насечки. Вот где проценты."
		t.g.sound.play("chime")

func _close(t,answer:int):
	t.ford.witness=1 if t.ford.living_witness(t) else 2
	t.mines.resolve(t,answer)

func press(t,key:String):
	match stage:
		GROVE:
			if key=="bark":t.mines.start(t,MARKS)
		MARKS:
			if key=="read":
				if data.mask==6:t.mines.start(t,DEBT)
				else:note="Найди обе группы параллельных насечек."
		DEBT:
			if key=="wife":t.mines.start(t,WIFE)
			elif key=="erase":_close(t,0)
		WIFE:
			if key=="home":t.mines.start(t,PIN)

func _trunk(n,tool,healed:=false):
	var p:=Pieces.new()
	p.rng.seed=381
	p.band(0,-.22,-.078,.793,2.78,p.IVORY,p.WOOD,29)
	p.band(0,-.22,2.7,.722,.016,p.OAK,p.WOOD,29)
	for side in [1.,-1.]:
		p.rod(Vector3(side*.409,1.788,-.28),Vector3(side*1.226,2.606,-.523),.288,p.CHALK,p.WOOD,12,.093)
		for k in 9:
			var x:float=side*p.rng.randf_range(.153,.756)
			var y:=p.rng.randf_range(.124,2.617)
			if absf(x)<.65 and absf(y-1.321)<.796:continue
			var z:=sqrt(.797*.797-x*x)-.22
			p.rod(Vector3(x*.786,y,z+.005),Vector3(x*1.11,y+.024,z),.035,p.BEAM,p.WOOD,8,.005)
		p.rod(Vector3(0,.62,0),Vector3(side*1.213,.041,.656),.23,p.CHALK,p.WOOD,9,.073)
	p.box(0,1.349,.438,1.234,1.667,.17,p.OAK,p.WOOD)
	for i in 4:
		var v:Vector3=SIGNS[i]
		if i in [0,3]:
			for s in [-1.,1.]:p.rod(v,v+Vector3(.191*s,.239,0),.039,p.EBONY,p.WOOD,8)
			p.rod(v,v+Vector3.DOWN*.223,.041,p.EBONY,p.WOOD,8)
		elif healed:
			p.box(v.x,v.y,v.z,.475,.483,.046,p.CHALK,p.WOOD)
			for s in [-1.,1.]:p.rod(v+Vector3(-.183,.085*s,.02),v+Vector3(.147,.104*s,.02),.022,p.BEAM,p.WOOD,8,.003)
		else:
			var q:=Pieces.new()
			for k in range(-1,2):
				var a:=v+Vector3(-.099+.131*k,-.206,0)
				p.rod(a,a+Vector3(.189,.412,0),.032,p.EBONY,p.WOOD,8)
				q.rod(a+Vector3.BACK*.021,a+Vector3(.189,.412,.021),.033,p.PALE,p.LIGHT,8)
			tool.part(n,q,"Wax"+str(i)).visible=bool(data.mask&(1<<i))
	p.jewel(.015,1.327,.562,.063,p.BRASS,p.METAL)
	tool.part(n,p,"NewBark" if healed else "Tree")

func _receipt(n,tool,at:Vector3):
	var p:=Pieces.new()
	p.box(0,0,0,.72,.834,.034,p.IVORY,p.CLOTH)
	for k in 7:p.box(-.025,.274-k*.063,.019,.49+.075*cos(k*21.),.019,.015,p.BEAM,p.WOOD)
	p.jewel(.134,-.246,.037,.096,p.WINE,p.CLOTH)
	tool.part(n,p,"Receipt",at)

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==WIFE:
		stream(n,tool)
		boards(n,tool)
		speaker(n,"merchant","Wife",Vector3(-.731,.226,.034),.62)
		speaker(n,"mason","Surety",Vector3(.717,.226,.028),-.73)
		_receipt(n,tool,Vector3(0,1.269,.393))
		return
	_trunk(n,tool)
	if stage==PIN:_receipt(n,tool,SLIP)
	elif stage!=MARKS:
		speaker(n,"gravekeeper","Keeper",Vector3(-1.166,0,.309),.384)
		if stage==DEBT and t.ford.living_witness(t):speaker(n,"merchant","Witness",Vector3(1.186,0,.256),-.417)
		else:speaker(n,"mason","Surety",Vector3(1.186,0,.256),-.417)

func outcome(t,n):
	var tool=t.weigh.scenery
	_trunk(n,tool,t.choice(17)==0)
	if t.choice(17)==1:
		_receipt(n,tool,NAIL+Vector3.BACK*.029)
		speaker(n,"merchant","Wife",Vector3(-1.181,0,.288),.567)
	speaker(n,"guard","Watch",Vector3(1.201,0,.211),-.53)

func camera(_t)->Array:
	if stage in [MARKS,PIN]:return [Vector3(0,1.354,.55),Vector3(.0,.031,1.),5.74]
	return [Vector3(0,1.239,0),Vector3(.0,.28,1.),7.81]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		GROVE:
			caption(t,h,c,w,0)
			j._lines(h,["Сначала здесь вырезали имена.","Позднее за каждую весну добавляли","по зарубке. Умерших тоже считали.","Кто-то пытался срезать всё разом."],c+Vector2(0,16),w,21)
			h.button("mines34_bark","Вглядеться в ствол",c+Vector2(0,212),w,true,65)
		MARKS:
			j._lines(h,["«А узнает ли меня дома жена?»","Нанеси воск только на проценты.","Коснись двух групп насечек.","У букв штрихи сходятся, как ветки."],c+Vector2(0,-95),w,21)
			for i in 4:ring(h,point(t,SIGNS[i]),39.)
			info(t,h,c,w,107)
			h.button("mines34_read","Прочесть имя",c+Vector2(0,218),w,true,62)
		DEBT:
			caption(t,h,c,w,1)
			j._lines(h,["Буквы уцелели. Видно имя Ивы.","Под ним долг соседа. Его поручитель","боится подписи больше, чем топора.","Списать прирост всем или свести","поручителя с женой должника?"],c+Vector2(0,11),w,20)
			pair(h,c,w,229,["erase","wife"],["Снять проценты","К жене"])
		WIFE:
			j._lines(h,["«Вот его имя, вот моё. Двадцать","вёсен я храню эту бумагу. Зачем","вы прислали за ним снова?»","","Поручитель узнаёт свою подпись.","Он хочет вернуться к дереву."],c+Vector2(0,-86),w,21)
			h.button("mines34_home","В роще увидят все",c+Vector2(0,216),w,true,62)
		PIN:
			j._lines(h,["«Приколи её поверх зарубок.","При всех».","","Перетащи расписку на медный","гвоздь посередине ствола."],c+Vector2(0,-89),w,21)
			ring(h,point(t,NAIL),39.)
			ring(h,point(t,site(t).get_node("Receipt").position),45.)
			info(t,h,c,w,184)
