extends "res://chronicle/minepiece34.gd"

const ACTORS=preload("res://dub23/lines.gd")
const LINE=preload("res://voices23/testimony.gd").SCENES[8]
const OFFER="Найти сменщика"
const INTRO="Пост у ворот или старый проход"
enum {ROLL=1, WATCH, HELM, THREAD, END}
const RACK=Vector3(-.93,.29,.19)
const SEAT=Vector3(.45,.29,.19)
const CROWN=Vector3(.45,1.97,.19)
const REST=Vector3(.45,1.33,.19)
const PATH=[Vector3(.0,.33,1.13),Vector3(-1.25,.33,.07),Vector3(1.25,.33,-.09),Vector3(0,.33,-1.15)]
const WIRES=[[Vector3(-.73,.33,.54),Vector3(1.57,.33,.54)],[Vector3(-1.57,.33,-.57),Vector3(.73,.33,-.57)]]
var start_at:=Vector2.ZERO
var cursor:=Vector2.ZERO
var shift:=0.
var caught:=false

func reset():
	stage=0
	note=""
	shift=0.
	caught=false
	data={"turned":0,"rack":0,"safe":0}

func opening(_t)->int:return ROLL

func marker()->String:return "passage8"

func validate(t):
	data.turned=clampi(data.turned,0,1)
	data.rack=clampi(data.rack,0,1)
	data.safe=clampi(data.safe,0,2)
	if stage==END or t.evidence(8)==0:stage=ROLL

func title(t)->String:
	match stage:
		ROLL:return "Два имени на посту"
		WATCH:return "До первого луча"
		HELM:return "Пустые латы"
		THREAD:return "Нить тревоги"
	return "Три века" if t.choice(8)==0 else "Приказ у ворот"

func hint()->String:return "Сменщик у восточного прохода. В караульной книге две подписи одного человека."

func coda(t)->Array:
	if t.choice(8)==0:return ["Жрица   ·   "+ACTORS.ACTS[8][2][1],"Шлем ещё тёплый. На обруче три ряда","рисок. На каждую ушло десять лет.","«Скажи дочке, я успею до заката».","В подкладке шуршат две присяги."]
	return ["Жрица   ·   "+ACTORS.ACTS[8][2][1],"Барабанщик опускает палочку,","нить поднимает засов у ворот.","Под затвором зажаты две присяги.","Кто подаёт приказ с другого конца?"]

func _voice()->int:
	if stage==ROLL:return 0
	if stage==WATCH:return 1
	return 2

func speak(t):
	if stage in [ROLL,WATCH,END]:
		var b:Dictionary=t.speech.scene(t)[_voice()]
		t.speech.play(t,b.key,b.text,b.speaker)
	elif stage==HELM:t.speech.say(t,LINE.aside[1],LINE.speaker)
	else:t.speech.say(t,LINE.trick if t.evidence(8)==2 else LINE.yes,LINE.speaker)

func press(t,key:String):
	match stage:
		ROLL:
			if key=="look":
				data.turned=1
				site(t).get_node("Page").rotation.x=PI
				site(t).get_node("Helmet").rotation.y=-.67
				note="Шлем повернулся к скрипу пера."
				t.speech.say(t,LINE.tell,LINE.speaker)
			elif key=="shout":
				data.turned=0
				site(t).get_node("Page").rotation.x=0.
				site(t).get_node("Helmet").rotation.y=0.
				note="Шлем не шевельнулся."
				t.speech.say(t,LINE.no,LINE.speaker)
			elif key=="write" and data.turned:
				t.living.clues[8]=1
				t.mines.start(t,WATCH)
			elif key=="trick":
				t.living.clues[8]=2
				t.mines.start(t,WATCH)
		WATCH:
			if key in ["helm","thread"]:t.mines.start(t,HELM if key=="helm" else THREAD)
		HELM,THREAD:
			if key=="back":t.mines.start(t,WATCH)

func handle()->Vector3:return RACK if not data.rack else CROWN

func grab(t,p:Vector2)->bool:
	if stage not in [HELM,THREAD]:return false
	var hit:=point(t,handle() if stage==HELM else PATH[data.safe])
	if p.distance_to(hit)>66.:return false
	start_at=p
	cursor=hit
	shift=0.
	caught=false
	note=""
	return true

func _crossed(a:Vector2,b:Vector2,c:Vector2,d:Vector2)->bool:
	# Check the full sweep, including fast flicks between sampled touches.
	if Geometry2D.segment_intersects_segment(a,b,c,d)!=null:return true
	var pair:=Geometry2D.get_closest_points_between_segments(a,b,c,d)
	return pair[0].distance_to(pair[1])<15.

func drag(t,p:Vector2):
	if stage==HELM:
		var axis:=point(t,SEAT if not data.rack else REST)-point(t,handle())
		shift=clampf((p-start_at).dot(axis)/maxf(1.,axis.length_squared()),0.,1.)
		_pose(site(t))
	elif stage==THREAD and not caught:
		var dest:=p-start_at+point(t,PATH[data.safe])
		var beam:Vector3=t.g.camera.project_ray_normal(dest)
		var origin:Vector3=t.g.camera.project_ray_origin(dest)
		var n=site(t)
		var table:=Plane(Vector3.UP,n.to_global(PATH[0]).y)
		var hit=table.intersects_ray(origin,beam)
		if hit==null:return
		var local:Vector3=n.to_local(hit)
		caught=absf(local.x)>1.65 or absf(local.z)>1.41
		for wire in WIRES:
			if _crossed(cursor,dest,point(t,wire[0]),point(t,wire[1])):caught=true
		if caught:
			note="Дрогнула нить. Снова от последнего укрытия."
			n.get_node("Feet").position=PATH[data.safe]
			t.g.sound.play("reply")
			var drum=n.get_node("Drum")
			drum.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(drum,"rotation:z",.0,.41).from(.28)
		else:
			cursor=dest
			n.get_node("Feet").position=local

func cancel(t):
	shift=0.
	if site(t)==null:return
	if stage==HELM:_pose(site(t))
	elif stage==THREAD:site(t).get_node("Feet").position=PATH[data.safe]

func release(t):
	if stage==HELM:
		if shift>=.84:
			shift=0.
			if data.rack:
				t.mines.resolve(t,0)
				return
			data.rack=1
			note="Теперь шлем можно опустить."
		else:note="Доведи до гнезда."
	elif stage==THREAD and not caught:
		if cursor.distance_to(point(t,PATH[data.safe+1]))<=45.:
			if data.safe==2:
				t.mines.resolve(t,1)
				return
			data.safe+=1
			note="Тихо. Дальше к следующему кругу."
		else:note="Отпусти палец в отмеченном круге."
	cancel(t)

func _pose(n):
	n.get_node("Post").position=RACK.lerp(SEAT,1. if data.rack else shift)
	n.get_node("Helmet").position=CROWN.lerp(REST,shift if data.rack else 0.)

func _rack(n,tool):
	var post:=Pieces.new()
	post.band(0,0,0,.203,.111,post.BRONZE,post.METAL,12)
	post.band(0,0,.101,.083,.926,post.BEAM,post.WOOD,12)
	post.rod(Vector3(-.415,.776,0),Vector3(.415,.776,0),.082,post.OAK,post.WOOD,12)
	for i in 4:post.band(0,0,.204+.117*i,.094,.052,post.BRASS,post.METAL,12)
	tool.part(n,post,"Post")
	var bucket:=Pieces.new()
	bucket.make("bucket")
	for row in 3:
		for j in 10:
			var a:float=(j-4.5)*.217
			bucket.box(.232*sin(a),.037+row*.072,.234*cos(a),.009,.034,.014,bucket.FIRE,bucket.LIGHT)
	tool.part(n,bucket,"Helmet").scale=Vector3.ONE*1.56

func _wires(n,tool):
	var row:=Pieces.new()
	for z in 11:row.box(0,.179,(z-5)*.257,3.32,.14,.248,row.vary(row.BEAM),row.WOOD)
	for wire in WIRES:
		row.rod(wire[0],wire[1],.021,row.FIRE,row.LIGHT,8)
		for edge in wire:row.band(edge.x,edge.z,.238,.07,.221,row.BRASS,row.METAL,10)
	tool.part(n,row,"Alarm")
	var drum:=Pieces.new()
	drum.band(0,0,0,.231,.278,drum.ROSE,drum.WOOD,16)
	drum.band(0,0,.279,.245,.035,drum.IVORY,drum.CLOTH,16)
	for i in 8:
		var a:=TAU*i/8.
		drum.rod(drum.polar(0,0,0,.231,a),drum.polar(0,.28,0,.231,a+.36),.012,drum.BRASS,drum.METAL,6)
	tool.part(n,drum,"Drum",Vector3(1.47,.26,.63))

func _gate(n,tool):
	var gate:=Pieces.new()
	gate.build("set8")
	tool.part(n,gate,"Gate",Vector3(0,0,-.82))

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==THREAD:
		_wires(n,tool)
		var shoe:=Pieces.new()
		shoe.band(.0,.0,.0,.122,.072,shoe.TEAL,shoe.METAL,14)
		shoe.jewel(0,.082,0,.081,shoe.PALE,shoe.LIGHT)
		tool.part(n,shoe,"Feet",PATH[data.safe])
		return
	_gate(n,tool)
	_rack(n,tool)
	if stage==HELM:
		var rail:=Pieces.new()
		rail.box(0,.157,.19,2.87,.245,.541,rail.SLATE)
		rail.box(0,.28,.19,2.42,.022,.058,rail.BRASS,rail.METAL)
		rail.band(SEAT.x,SEAT.z,.269,.231,.031,rail.COPPER,rail.METAL,16)
		rail.rod(Vector3(.45,1.77,-.82),CROWN,.034,rail.IRON,rail.METAL,8)
		tool.part(n,rail,"Track")
		_pose(n)
		return
	n.get_node("Post").position=SEAT-Vector3.UP*.25
	n.get_node("Helmet").position=REST-Vector3.UP*.25
	n.get_node("Helmet").rotation.y=-.67 if data.turned else .0
	tool.actor(n,"guard","Relief",-.764,.256)
	var page:=Pieces.new()
	var width:=.697 if t.choice(7)==0 else .367
	page.box(.0,0,.0,width,.43,.034,page.IVORY,page.CLOTH)
	for j in 4:page.box(0,.14-j*.079,.024,width*.77,.016,.017,page.BEAM,page.CLOTH)
	page.rod(Vector3(-.11,.12,-.031),Vector3(.043,-.126,-.031),.02,page.WINE,page.CLOTH,6)
	page.rod(Vector3(.043,-.126,-.031),Vector3(.135,-.023,-.031),.02,page.WINE,page.CLOTH,6)
	tool.part(n,page,"Page",Vector3(-.37,1.09,.693)).rotation.x=PI if data.turned else 0.

func outcome(t,n):
	var tool=t.weigh.scenery
	_gate(n,tool)
	if t.choice(8)==0:
		_rack(n,tool)
		n.get_node("Post").position=SEAT-Vector3.UP*.23
		n.get_node("Helmet").position=REST-Vector3.UP*.23
		tool.actor(n,"guard","Relief",-.65,.368)
	else:
		_wires(n,tool)
		var line:=Pieces.new()
		line.rod(WIRES[1][1],Vector3(1.,1.3,-.83),.031,line.FIRE,line.LIGHT,7)
		line.rod(WIRES[1][0],WIRES[0][0],.019,line.BRONZE,line.METAL,8)
		line.box(.0,1.29,-.82,2.019,.143,.147,line.COPPER,line.METAL)
		tool.part(n,line,"Bolt")

func camera(_t)->Array:
	if stage==THREAD:return [Vector3(0,.31,.0),Vector3(.0,3.7,1.),7.6]
	return [Vector3(0,1.153,0),Vector3(.0,.42,1.),7.52]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage in [WATCH,ROLL]:
		var phrase:Array=ACTORS.ACTS[8][_voice()]
		j.fit(h,ACTORS.CAST[phrase[0]]+"   ·   "+phrase[1],c+Vector2(0,-114),21,w,h.GOLD,h.BODY)
	if stage==ROLL:
		t.g.wild.atlas._two_lines(h,(LINE.tell if data.turned else LINE.no) if note!="" else LINE.open,c+Vector2(0,-44),w,21,h.IVORY)
		j.fit(h,"Накладная грузчика. Две подписи." if t.choice(7)==0 else "Сеть поймала половину листа.",c+Vector2(0,19),21,w,h.IVORY,h.BODY)
		j.fit(h,note,c+Vector2(0,65),20,w,h.GOLD,h.BODY)
		pair(h,c,w,124,["look","shout"],["Перевернуть лист","Крикнуть имя"])
		if data.turned:h.button("mines34_write","Молча вписать имя",c+Vector2(0,195),w,true,60)
		h.button("mines34_trick",LINE.tricks[t.g.build.job],c+Vector2(0,264),w,false,56)
	elif stage==WATCH:
		t.g.wild.atlas._two_lines(h,LINE.yes if t.evidence(8)==1 else LINE.trick,c+Vector2(0,-43),w,21,h.IVORY)
		j._lines(h,["Подменишь меня? Я обещал дочке","показать, как солнце падает в море.","Обойти можно. Берегись жилы у щитов."],c+Vector2(0,42),w,21)
		pair(h,c,w,211,["helm","thread"],["Встать под шлем","Обойти пост"])
	else:
		t.g.wild.atlas._two_lines(h,LINE.aside[1] if stage==HELM else (LINE.trick if t.evidence(8)==2 else LINE.yes),c+Vector2(0,-84),w,20,h.IVORY)
		if stage==HELM:
			ring(h,point(t,handle()),37.)
			ring(h,point(t,REST if data.rack else SEAT),26.)
			j._lines(h,["Сдвинь опору в медное гнездо.","Теперь опусти шлем на опору."],c+Vector2(0,5),w,22)
		else:
			ring(h,point(t,PATH[data.safe+1]),34.)
			ring(h,point(t,PATH[data.safe]),27.)
			j._lines(h,["Веди фишку до пустого круга.","Обходи нити со стороны зазора.","Укрытие запоминается после отпускания."],c+Vector2(0,5),w,21)
		j.fit(h,note,c+Vector2(0,143),20,w,h.GOLD,h.BODY)
		h.button("mines34_back","Вернуться к сменщику",c+Vector2(0,239),w,false,62)
