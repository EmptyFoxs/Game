extends RefCounted
const SEA=Color("9de9d8")
const INK=Color("07121be6")
const FOG=Color("8397a3")
const WHITE=Color("dae2e6")
const HELP=["Первый ход показан. Тайники отмечены.","После каждого дела лечишь 24% здоровья.","У врагов в районе на 24% меньше сил."]
var puzzle=preload("res://journeys23/trial_ui.gd").new()

func draw_task(v,t,h,y:int):
	var g=t.g
	var tint:Color=SEA if g.alive_count()==0 or v.kind=="stealth" and not g.watch.alert() else h.HIGHLIGHT
	var label:String="Развилка   ·   Свидетель" if v.crossing else "Район %d/7   ·   "%(v.row+1)+("Встреча" if v.kind=="brief" else "Дело %d/6"%(v.col+1))
	h.draw_colored_polygon(h.bevel(Rect2(87,y-13,226,26),6),INK)
	g.wild.atlas._fit(h,label,Vector2(94,y),213.,17,h.HIGHLIGHT,false,0.)
	var left:=Rect2(22,188,256,94)
	var right:=Rect2(283,188,80,94)
	for box in [left,right]:
		h.draw_colored_polygon(h.bevel(box,10),INK)
		h.rim(box,10,tint,h.BRASS)
	h.zones["voy_go"]=left
	h.zones["voy_map"]=right
	var state:bool=v.can_use(g)
	var title:String=v.title()
	var d:float=v.here.distance_to(v.target)
	var nav:="Подойти  ·  %d м"%ceili(d)
	if state:nav=v.LABEL[v.kind]
	elif g.destination!=null:nav="Остановиться  ·  %d м"%ceili(d)
	g.wild.atlas._fit(h,title,left.get_center()+Vector2(0,-27),238.,19,h.IVORY,true)
	g.wild.atlas._fit(h,v.hint(g),left.get_center(),235.,16,tint)
	h.words(nav,left.get_center()+Vector2(0,27),16,h.GOLD)
	h.words("Карта",right.get_center()+Vector2(0,23),17,h.IVORY)
	var north:=right.get_center()-Vector2(0,12)
	h.draw_circle(north,21,Color(h.GOLD,.8),false,1.6,true)
	g.wild.atlas._arrow(h,north,Vector2(.42,-1),16,tint)
	var c:Vector2=h.size*.5
	if state:
		h.button("voy_use",v.LABEL[v.kind],c+Vector2(0,93),302,true,62)
		return
	if d<1.8 or not t.cleared and v.kind not in ["ward","rescue"]:return
	var at:Vector2=g.camera.unproject_position(g.floor_pos(v.target,2.1))
	var projected:Vector2=g.camera.unproject_position(g.floor_pos(v.here.move_toward(v.target,1.)))
	var origin:Vector2=g.camera.unproject_position(g.hero.position)
	var dir:Vector2=origin.direction_to(projected)
	var kit:Rect2=g.touchpad.tab(h).grow(40.)
	var visible:bool=not kit.has_point(at) and Rect2(80,188,h.size.x-160,h.size.y-369).has_point(at) and h.in_play_area(at) and not g.camera.is_position_behind(g.floor_pos(v.target))
	if not visible:
		at=c+dir*minf((c.x-274.)/maxf(.01,absf(dir.x)),(c.y-206.)/maxf(.01,absf(dir.y)))
		if at.y>h.size.y-398:at.x=clampf(at.x,302.,h.size.x-458.)
		if at.y<311.:at.x=maxf(409.,at.x)
		if kit.has_point(at):at.x=kit.position.x-8.
	h.draw_circle(at,25,INK,true,-1,true)
	h.draw_circle(at,24,tint,false,2.,true)
	if visible:h.gem(at+Vector2(0,33),7,tint)
	else:g.wild.atlas._arrow(h,at+dir*34.,dir,10,tint)
	h.words("%d м"%ceili(d),at,15,h.IVORY)
	if h.in_play_area(at):h.zones["voy_pin"]=Rect2(at-Vector2.ONE*33,Vector2.ONE*66)

func draw(v,t,h):
	var c:Vector2=(h.size*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("02081285"))
	t.journal._frame(h,Rect2(c-Vector2(516,310),Vector2(1032,620)))
	if v.screen==v.doors.PAGE:
		v.doors.draw(t,h,c)
		return
	match v.screen:
		"archives","districts":_archives(v,t,h,c)
		"brief","report":_brief(v,t,h,c)
		"crossing","letter":_witness(v,t,h,c)
		"puzzle":
			t.g.wild.atlas._fit(h,v.title(),c+Vector2(0,-246),912.,39,h.IVORY,true)
			puzzle.draw(t,h,v.board,c,v.highlight)
		"map":_map(v,t,h,c)

func _archives(v,t,h,c:Vector2):
	var chapters:bool=v.screen=="archives"
	var title:String="Вылазки" if chapters else t.Story.JOURNEYS[v.chapter].name
	h.words(title,c-Vector2(0,253),40,h.IVORY,h.TITLE)
	var tip:="Завершай главы, чтобы открыть районы. Выйти в город можно через паузу." if chapters else "Выбери район для повтора. Серебро выдаётся один раз."
	h.words(tip,c-Vector2(0,195),20,SEA)
	var total:int=v.SIZE if chapters else v.ROWS
	for i in total:
		var pos:=c+Vector2(-233+466*(i%2),-128+64*(i/2))
		var box:=Rect2(pos-Vector2(225,28),Vector2(450,56))
		var free:bool=not chapters or i<t.progress(0)
		var key:=("voy_trip_" if chapters else "voy_district_")+str(i)
		if free:h.zones[key]=box
		h.draw_colored_polygon(h.bevel(box,7),Color("1b2d31") if free else INK)
		h.rim(box,7,h.BRASS if free else FOG,h.BRASS if free else FOG)
		var label:String=t.Story.JOURNEYS[i].name if chapters else v.plan[i].title
		if not free:label="Глава %d"%(i+1)
		var flag:String="Закрыто" if not free else "Повтор" if not chapters or v.complete(i) else "%d / 42"%v.cursor[i]
		t.g.wild.atlas._fit(h,"%02d    %s"%[i+1,label],pos-Vector2(206,0),302.,22,h.IVORY if free else FOG,false,0.)
		h.words(flag,pos+Vector2(167,0),17,SEA if free else FOG)
	h.button("voy_back","Назад",c+Vector2(0,258),270,false,60)

func _brief(v,t,h,c:Vector2):
	var g=t.g
	var data:Dictionary=v.plan[v.row]
	var start:bool=v.screen=="brief"
	var who:String=t.journal.NPC.get(data.speaker,"Житель")
	h.words("ГЛАВА %02d     /     РАЙОН %d ИЗ 7"%[v.chapter+1,v.row+1],c-Vector2(0,264),19,SEA)
	g.wild.atlas._fit(h,data.title,c-Vector2(0,207),925.,41,h.IVORY,true)
	g.wild.atlas._divider(h,c-Vector2(0,158),278.)
	h.words(who,c-Vector2(0,117),25,h.GOLD,h.TITLE)
	g.wild.atlas._two_lines(h,data.line if start else data.answer,c-Vector2(0,50),904.,25,h.IVORY)
	if start:
		g.wild.atlas._fit(h,"Первая цель   ·   "+data.names[0],c+Vector2(0,42),880.,22,SEA)
		h.words("Чья помощь пригодится в этом районе?",c+Vector2(0,100),22,h.IVORY)
		for i in 3:
			var center:=c+Vector2((i-1)*305,165)
			h.button("voy_boon_"+str(i+1),v.BOONS[i+1],center,284,false,69)
			g.wild.atlas._two_lines(h,HELP[i],center+Vector2(0,81),271.,18,WHITE)
	else:
		g.wild.atlas._divider(h,c+Vector2(0,34),280.)
		var reward:="Район пройден" if v._repeat else "Район пройден   ·   +2 серебра"
		if v.doors.available(v,t):reward="За дверью кто-то зовёт"
		h.words(reward,c+Vector2(0,91),26,SEA)
		var last:bool=v._repeat or v.row==6
		if not last:g.wild.atlas._fit(h,"Дальше   ·   "+v.plan[v.row+1].title,c+Vector2(0,145),886.,21,WHITE)
		var label:="Ответ свидетеля" if v.conclusion()!="" else "Дальше" if not last else "Вернуться в город" if v.replay else "Завершить вылазку"
		if v.doors.available(v,t):label="Стук за дверью"
		h.button("voy_next",label,c+Vector2(0,228),420,true,69)

func _map(v,t,h,c:Vector2):
	var g=t.g
	g.wild.atlas._fit(h,t.Story.JOURNEYS[v.chapter].name,c-Vector2(0,257),889.,38,h.IVORY,true)
	var mid:=c+Vector2(-244,-4)
	var scale:=1.85
	var box:=Rect2(mid-Vector2.ONE*204,Vector2.ONE*408)
	h.draw_rect(box,Color("101d26"))
	for block:Rect2 in v.blocks:
		h.draw_rect(box.intersection(Rect2(mid+block.position*scale,block.size*scale)),Color("283844"))
	h.draw_rect(box,h.BRASS,false,2.)
	var previous:Vector2=mid+v.point(0,0)*scale
	for r in v.ROWS:
		var tone:Color=h.HIGHLIGHT if r==v.row else SEA if r<v.row else FOG
		for k in 7:
			var current:Vector2=mid+v.point(r,k)*scale
			var done:bool=r<v.row or r==v.row and k<=v.col and v.method!=0
			h.draw_line(previous,current,SEA if done else Color("887f68"),3.2,true)
			previous=current
			var spot:Vector2=mid+v.location(r,k)*scale
			if current!=spot:
				h.draw_line(current,spot,SEA if done else Color("887f68"),2.5,true)
				current=spot
			if k==0:h.gem(current,10,tone)
			else:h.draw_circle(current,5.,SEA if done else FOG,true,-1,true)
		var rowp:=c+Vector2(18,-167+r*32)
		h.gem(rowp,6,tone)
		g.wild.atlas._fit(h,"%d    %s"%[r+1,v.plan[r].title],rowp+Vector2(17,0),419.,20,tone,false,0.)
	var at:Vector2=mid+v.target*scale
	h.draw_circle(at,16.,h.GOLD,false,3.,true)
	h.gem(at,8.,h.HIGHLIGHT)
	if v.kind=="search":
		for pos in v.nodes:h.draw_circle(mid+pos*scale,6.,h.GOLD,false,2.,true)
	g.wild.atlas._arrow(h,mid+v.here*scale,g.face,12.,SEA)
	h.words("Север",mid-Vector2(0,221),16,h.GOLD)
	var text_at:=c+Vector2(231,91)
	g.wild.atlas._fit(h,v.title(),text_at,435.,27,h.IVORY,true)
	g.wild.atlas._fit(h,v.hint(g),text_at+Vector2(0,42),435.,20,SEA)
	var who:String=v.BOONS[v.method] if v.method else "Встреча"
	h.words("%s    ·    %d м"%[who,ceili(v.here.distance_to(v.target))],text_at+Vector2(0,84),19,h.GOLD)
	h.button("voy_back","Закрыть",c+Vector2(-245,252),333,false,64)
	h.button("voy_walk","К цели",c+Vector2(230,252),333,true,64)

func _witness(v,t,h,c:Vector2):
	var g=t.g
	var data:Array=v.witness()
	var offer:bool=v.screen=="crossing"
	var who:String=t.journal.NPC.get(data[0],"Житель")
	h.words("ПРОСЬБА НА РАСПУТЬЕ" if offer else "СЛОВО СВИДЕТЕЛЯ",c-Vector2(0,250),19,SEA)
	h.words(who,c-Vector2(0,183),44,h.IVORY,h.TITLE)
	g.wild.atlas._divider(h,c-Vector2(0,127),284.)
	g.wild.atlas._two_lines(h,data[1] if offer else v.conclusion(),c-Vector2(0,39),903.,25,h.IVORY)
	if offer:
		h.words("Что будем делать?",c+Vector2(0,52),22,SEA)
		for i in 2:h.button("voy_path_"+str(i+1),data[2+i][1],c+Vector2(0,129+83*i),718,false,68)
	else:
		g.wild.atlas._fit(h,"Твой выбор   ·   "+data[v.promises[v.chapter]-1][1],c+Vector2(0,80),865.,22,SEA)
		h.button("voy_next","Вернуться в город" if v.replay else "Завершить вылазку",c+Vector2(0,202),427,true,69)
