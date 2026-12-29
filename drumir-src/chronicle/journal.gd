extends RefCounted

const Story = preload("res://chronicle/story.gd")
const MAP = preload("res://drumir.png")
const TEAL = Color("99dfd7")
const SILVER = Color("c2d6e0")
const DIM = Color("cec3ad")
const NPC = {"guard":"Страж", "smith":"Кузнец", "herald":"Глашатай",
	"merchant":"Торговка", "gravekeeper":"Смотритель", "priest":"Жрица"}
const GIFTS = ["Солнце", "Луна", "Гроза"]
const EFFECTS = ["Урон выше на 24%", "Тень сильнее и откликается чаще", "Удары восстанавливают здоровье"]
const TINTS = [Color("ffcc78"), Color("a6cfff"), Color("95ead2")]

var g
var t

func _clock() -> String:
	var s := maxi(0, int(t.seconds))
	if s < 3600:
		return "%02d:%02d" % [s / 60, s % 60]
	return "%d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60]

func draw(h):
	if t.mines.close_up(t):
		t.mines.side34(t,h)
		return
	if t.court.close_up(t):
		t.court.side34(t,h)
		return
	if t.copper.close_up(t):
		t.copper.side34(t,h)
		return
	if t.weigh.close_up(t):
		t.weigh.side34(t,h)
		return
	if t.rescue.close_up(t):
		t.rescue.side34(t,h)
		return
	var size: Vector2 = h.size
	var c := (size * .5).round()
	var tex := MAP.get_size()
	var crop := size / maxf(size.x / tex.x, size.y / tex.y) * .92
	var screen := Rect2(Vector2.ZERO, size)
	h.draw_texture_rect_region(MAP, screen, Rect2((tex - crop) * .5, crop))
	h.grad(screen, Color("10192185"), Color("040a12c8"), true)
	h.draw_texture_rect(h.vignette, screen, false)
	if g.page=="trail_epilogue":
		var epilogue:Array=Story.ENDINGS[t.ending()]
		_frame(h,Rect2(c-Vector2(482,245),Vector2(964,490)))
		h.words("Судьба Ясного города",c+Vector2(0,-195),22,h.GOLD)
		h.words(epilogue[0],c+Vector2(0,-123),46,h.IVORY,h.TITLE)
		_lines(h,epilogue.slice(2),c+Vector2(0,-45),882,24)
		fit(h,epilogue[1],c+Vector2(0,75),22,882,TEAL,h.BODY)
		if t.imprint.lamp.custody:fit(h,t.imprint.widow(),c+Vector2(0,114),21,882,h.IVORY,h.BODY)
		if t.name27.signed_name:fit(h,t.name27.agreement(t),c+Vector2(0,151),19,884,TEAL,h.BODY)
		h.button("trail_back","К решениям",c+Vector2(-175,203),265,false,59)
		if t.name27.charter>=0:h.button("trail_return27","В город пешком",c+Vector2(175,203),286,true,59)
	elif g.page=="trail_case":
		_encounter(h,c)
	elif g.page=="trail_memories":
		_memories(h,c)
	elif g.page=="trail_council":
		_council(h,c)
	elif g.page == "trail_final" or t.index >= t.limit():
		_conclusion(h, c, true)
	elif g.page == "trail_reward":
		_conclusion(h, c, false)
	else:
		_journal(h, c, minf(size.x - 84., 1340.))

func _frame(h, box: Rect2):
	h.draw_colored_polygon(h.bevel(box.grow(6), 19), Color("04080db0"))
	h.draw_colored_polygon(h.bevel(box, 16), Color("08131de9"))
	h.draw_texture_rect(h.leather, box.grow(-8), true, Color(.72, .66, .53, .048))
	h.rim(box, 16, h.GOLD, h.BRASS)
	h.rim(box.grow(-7), 12, Color("68553c"), Color("463e32"))
	for corner in [box.position, box.end, Vector2(box.position.x, box.end.y), Vector2(box.end.x, box.position.y)]:
		h.gem(corner.move_toward(box.get_center(), 15), 3.5, h.GOLD)

func _lines(h, lines: Array, start: Vector2, width: float, px: int):
	# A shared size prevents the baseline jumping between consecutive lines.
	for line in lines:
		while px > 16 and h.BODY.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
			px -= 1
	for i in lines.size():
		h.words(lines[i], start + Vector2(0, i * 36), px, h.IVORY)

func fit(h,txt:String,at:Vector2,px:int,width:float,color:Color,font):
	while px>14 and font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
	h.words(txt,at,px,color,font)

func _route(h, rect: Rect2):
	_frame(h,rect)
	var c:=rect.get_center()
	var width:=rect.size.x-48.
	fit(h,t.route_name(t.route),c+Vector2(0,-270),37,width,h.HIGHLIGHT,h.TITLE)
	h.words("Кампания   ·   %d / 48"%t.overall(),c+Vector2(0,-222),19,TEAL)
	var active:=0
	if t.road.agreed:active=1
	if t.step>0 or t.resume_trail:active=2 if t.step<t.parts() else 3
	var x:=rect.position.x+48.
	var labels:=["Встреча","Дорога","Испытание","Печать" if t.has_seal() else "Развязка"]
	var details=[NPC[Story.JOURNEYS[t.index].npc],g.wild.hub_name(t.index/4),t.road.views.LANDMARKS[t.index] if t.step==0 else "Этапы   %d / %d"%[t.step,t.parts()],"Награда за разгадку" if t.has_seal() else "Итог главы"]
	if t.rescue.active(t):
		active=3 if t.rescue.stage==5 else 2
		details[2]="По следам   %d / 5"%t.rescue.stage
	if t.weigh.active(t):
		active=3 if t.weigh.stage==t.weigh.REPORT else 2
		details[2]=t.weigh.title(t)
	if t.copper.active(t):
		active=3 if t.copper.stage==t.copper.END else 2
		details[2]=t.copper.title(t)
	if t.court.active(t):
		active=3 if t.court.stage==t.court.END else 2
		details[2]=t.court.title(t)
	if t.mines.active(t):
		active=3 if t.mines.room.stage==t.mines.room.END else 2
		details[2]=t.mines.room.title(t)
	for i in 4:
		var dot:=Vector2(x,c.y-155+i*76)
		var color:Color=h.HIGHLIGHT if active==i else TEAL if i<active else DIM
		if i<3:h.draw_line(dot,dot+Vector2(0,76),TEAL if i<active else h.BRASS,2.,true)
		if i==active:h.draw_circle(dot,15.,Color(color,.17))
		h.gem(dot,10,color)
		if i>=active:h.gem(dot,5,h.INK)
		h.words(labels[i],dot+Vector2(29,-11),25,color,h.TITLE,0.)
		fit(h,details[i],dot+Vector2(width*.5+3,16),16,width-52.,color,h.BODY)
	if t.index==1 and t.can_visit_father() and t.road.next_route()==t.route:
		h.button("trail_father33","К стражу" if g.in_city else "К воротам пешком",c+Vector2(0,152),width,false,53)
	elif t.road.next_route()!=t.route and not t.resume_trail:
		h.button("trail_routes","Другая весть",c+Vector2(0,152),width,false,53)
	else:h.words("В пути   ·   "+_clock(),c+Vector2(0,151),18,DIM)
	h.button("talents","Умения",c+Vector2(-width*.25-3,213),width*.5-6,false,53)
	h.button("trail_memories","Решения",c+Vector2(width*.25+3,213),width*.5-6,false,53)
	if t.progress(0)>0 and not t.resume_trail and not t.active:
		h.button("trail_back","Назад",c+Vector2(-width*.25-3,274),width*.5-6,false,53)
		h.button("voy_routes","Вылазки",c+Vector2(width*.25+3,274),width*.5-6,false,53)
	else:h.button("trail_back","Назад",c+Vector2(0,274),width,false,53)

func introduction(path)->Array:
	if path.index==2 and path.living.trail_id(path)>=0:
		var route:Array=path.living.TRAILS[path.living.trail_id(path)]
		return [route[2],route[4],"Всё, что случилось на весовой, ведёт к мастеру клейм."]
	if path.index==3 and path.copper.after:
		return [Story.JOURNEYS[2].answers[path.choice(2)][2],"Родные караулят ворота. Страж ждёт за углом." if path.choice(2)==0 else "Ключ открывает проход. У спуска ждёт страж.", "Для открытого суда понадобятся два показания."]
	if path.index==4 and path.court.after:return path.court.next_story(path)
	if path.index>=5 and path.index>path.first() and path.index<Story.JOURNEYS.size() and path.mines.remember(path,path.index-1):
		if path.index>=29 and path.index<=35:return [path.name27.answer(path,path.index-1,path.choice(path.index-1))[2]]+Story.JOURNEYS[path.index].intro.slice(1)
		return [Story.JOURNEYS[path.index-1].answers[path.choice(path.index-1)][2]]+Story.JOURNEYS[path.index].intro.slice(1)
	if path.index==13 and path.imprint.lamp.custody!=0:
		return [path.imprint.result(path,12),path.imprint.post(path),"За серебряной дверью ждёт свидетель сделки."]
	if path.index==16 and path.imprint.entry>0:
		return [path.imprint.result(path,15),"За воротами двое ребят нашли на бересте брод.","Карта на коре перевёрнута. Найди её отражение."]
	return Story.JOURNEYS[path.index].intro

func _journal(h, c: Vector2, width: float):
	var left := roundf(width * .32)
	var body := Rect2(c+Vector2(-width*.5+left+22, -324), Vector2(width-left-22, 648))
	_route(h, Rect2(c-Vector2(width*.5, 324), Vector2(left, 648)))
	_frame(h, body)
	var q: Dictionary = Story.JOURNEYS[t.index]
	var at := body.get_center()
	var x := at.x
	var y := at.y
	var w := body.size.x - 75
	h.words("%s    ·    %02d    ·    %s" % [Story.REGIONS[t.index/4].to_upper(),t.index-t.first()+1,NPC[q.npc].to_upper()], at+Vector2(0,-275), 17, h.GOLD)
	fit(h,q.name,at+Vector2(0,-220),48,w,h.IVORY,h.TITLE)
	h.linework(at+Vector2(0,-172), 173)
	if t.mines.active(t):
		t.mines.draw(t,h,at,w)
		return
	if t.court.active(t):
		t.court.draw(t,h,at,w)
		return
	if t.copper.active(t):
		t.copper.draw(t,h,at,w)
		return
	if t.weigh.active(t):
		t.weigh.draw(t,h,at,w)
		return
	if t.rescue.active(t):
		t.rescue.draw(t,h,at,w)
		return
	var field:bool=t.index!=t.living.legacy and t.step==0 and not t.resume_trail
	if t.road.agreed or t.road.near():
		_lines(h,introduction(t),at+Vector2(0,-124),w,23)
		fit(h,t.road.views.LANDMARKS[t.index] if field else q.goal,at+Vector2(0,9),29,w,TEAL,h.TITLE)
	else:
		var who:String=NPC[q.npc]
		var where:String=g.wild.hub_name(t.index/4)
		var lead:String=q.intro[0]
		if t.road.guard():lead="Из-под завала доносится стук. Дозор сбился со счёта."
		var place:String="У восточных ворот Ясного города" if t.road.guard() else "За стенами   ·   "+where
		_lines(h,[lead,place,who+" расскажет, куда ведёт след."],at+Vector2(0,-124),w,23)
		fit(h,"Поручение ещё не принято",at+Vector2(0,9),28,w,DIM,h.TITLE)
	var approach:String=t.road.goal()
	if t.rescue.offered(t):approach="Пройди по следам вдоль рельса"
	if t.weigh.offered(t):approach="Чем нагружена подвода?"
	if t.mines.offered(t):approach=t.mines.rooms[t.index].INTRO.split(" или старый проход")[0].split(" или через старый проход")[0]
	if t.court.offered(t):approach="Реши, кому дать слово на суде"
	if t.copper.offered(t):approach="Кто ходил с чужим клеймом?"
	fit(h,approach,at+Vector2(0,54),22,w,h.HIGHLIGHT,h.BODY)
	var label:String=("Печать памяти" if t.has_seal() else "Развязка") if t.step>=t.parts() else "Этап %d из %d" % [t.step+1,t.parts()]
	if field:
		fit(h,"Выбери действие на месте" if t.road.agreed and t.road.near() else "Сначала доберись до места",at+Vector2(0,102),20,w,DIM,h.BODY)
	else:
		h.words(label, Vector2(x-99, y+104), 18, DIM)
		for i in t.parts()+1:
			var dot := Vector2(x+19+i*26, y+104)
			if i < t.parts():
				h.gem(dot, 7, h.GOLD if i == t.step else TEAL if i < t.step else h.BRASS)
				if i > t.step:
					h.gem(dot, 5, h.INK)
			else:
				h.draw_circle(dot, 9, h.GOLD if t.step == t.parts() else h.BRASS, false, 1.3, true)
				h.gem(dot, 5, h.HIGHLIGHT if t.step == t.parts() else h.BRASS)
	if t.rescue.offered(t):
		h.button("trail_rescue34","Осмотреть следы снаружи",Vector2(x,y+181),w,true,67)
	elif t.weigh.offered(t):
		h.button("trail_weigh34","Осмотреть подводу снаружи",Vector2(x,y+181),w,true,67)
	elif t.copper.offered(t):
		h.button("trail_copper34","Найти мастера в городе",Vector2(x,y+181),w,true,67)
	elif t.court.offered(t):
		h.button("trail_court34","Открыть суд у кассы",Vector2(x,y+181),w,true,67)
	elif t.mines.offered(t):
		h.button("trail_mines34",t.mines.rooms[t.index].OFFER,Vector2(x,y+181),w,true,67)
	else:_gift(h, Rect2(x-w*.5, y+142, w, 78))
	h.button("company23","Спутники",Vector2(x-w*.5+68,y+267),136,false,60)
	var archive:bool=t.rescue.offered(t) or t.weigh.offered(t) or t.copper.offered(t) or t.court.offered(t) or t.mines.offered(t)
	h.button("trail_begin","Старая сцена" if archive else t.road.label(),Vector2(x,y+267),minf(357,w-290),not archive,66)
	h.button("notes23","Улики",Vector2(x+w*.5-68,y+267),136,false,60)

func _gift(h, r: Rect2):
	var k: int = t.gift
	var tint: Color = TINTS[k]
	var pos := Vector2(r.position.x+43, r.get_center().y)
	var hot: bool = r.has_point(h.hover) and not h.touch
	h.zones["trail_gift"] = r
	h.draw_colored_polygon(h.bevel(r, 10), Color(tint, .15 if hot else .065))
	h.rim(r, 10, tint if hot else h.BRASS, Color(h.BRASS, .65))
	h.draw_circle(pos, 27, h.INK)
	h.draw_circle(pos, 27, Color(tint, .5), false, 1., true)
	match k:
		0:
			h.draw_circle(pos, 9, tint, true, -1., true)
			for i in 12:
				var v := Vector2.from_angle(i * TAU / 12.)
				h.draw_line(pos+v*12, pos+v*(21 if i%2 == 0 else 17), tint, 2., true)
		1:
			h.draw_circle(pos, 17, tint, true, -1., true)
			h.draw_circle(pos+Vector2(7,-5), 14, h.INK, true, -1., true)
			h.gem(pos+Vector2(8,-5), 4, tint)
		2:
			h.draw_colored_polygon(PackedVector2Array([pos+Vector2(5,-21),pos+Vector2(-11,3),pos+Vector2(-2,3),pos+Vector2(-6,21),pos+Vector2(12,-5),pos+Vector2(2,-5)]), tint)
	h.words(GIFTS[k], pos+Vector2(44,-15), 26, tint, h.TITLE, 0)
	h.words(EFFECTS[k], pos+Vector2(44,14), 19, h.IVORY, h.BODY, 0)
	h.words("Сменить дар", Vector2(r.end.x-51, pos.y), 19, h.HIGHLIGHT, h.BODY, 1)
	var end := Vector2(r.end.x-29, pos.y)
	h.draw_polyline(PackedVector2Array([end-Vector2(5,9), end+Vector2(4,0), end-Vector2(5,-9)]), h.GOLD, 2, true)

func _conclusion(h, c: Vector2, complete: bool):
	var q: Dictionary = Story.JOURNEYS[t.limit()-1 if complete else t.index]
	var box := Rect2(c-Vector2(470,282), Vector2(940,564))
	_frame(h, box)
	var seal := c + Vector2.UP * 246
	var color: Color = h.HIGHLIGHT if complete or not t.skipped else DIM
	h.draw_circle(seal, 61, h.INK)
	h.draw_circle(seal, 60, h.GOLD, false, 1.6, true)
	h.draw_circle(seal, 52, h.BRASS, false, 1., true)
	for i in 8:
		var dir := Vector2.from_angle(i * TAU / 8.)
		h.draw_line(seal+dir*27, seal+dir*45, color, 1.7, true)
		h.gem(seal + dir*39, 5, color)
	h.gem(seal, 31, color)
	h.gem(seal, 26, h.INK)
	h.gem(seal, 15, TEAL if complete else color)
	var head := "ПУТЬ ЗАВЕРШЁН" if complete else "ГЛАВА  %02d   ·   ПРОЙДЕНА" % (t.index-t.first()+1)
	h.words(head, c+Vector2(0,-153), 17, h.GOLD)
	var title:String=t.route_name(t.route) if complete else q.name
	if complete and t.route==0 and t.ending()>=0:title=Story.ENDINGS[t.ending()][0]
	fit(h,title,c+Vector2(0,-101),50,855,h.IVORY,h.TITLE)
	var lines: Array = ["На рассвете Ива сама выводит своё имя в книге дозора.", "Твоя тень отпускает камень. Теперь за стеной тихо."] if complete and t.route==0 else q.end
	if (not complete and t.index==t.forge32.LAST and t.forge32.pending) or (complete and t.route==2 and t.forge32.outcome>=0):
		var result:int=t.forge32.outcome if complete else t.choice(t.index)
		lines=[t.forge32.ANSWERS[result][2],"В окне цеха кончился обещанный закат."]
	if (not complete and t.index==t.frost32.LAST and t.frost32.pending) or (complete and t.route==3 and t.frost32.outcome>=0):
		var result:int=t.frost32.outcome if complete else t.choice(t.index)
		lines=[t.frost32.ANSWERS[result][2],"На дороге к крепости теперь слышны шаги дозора."]
	if not complete and t.living.new_path(t.index):
		lines=t.living.wrap_up(t,lines)
	if not complete and not t.house.result(t.index).is_empty():lines=t.house.result(t.index)
	if not complete and t.index==19 and t.ford.bell>0:lines=t.ford.outcome()
	if not complete and t.index==35 and t.name27.signed_name:
		lines=["«Меня зовут Ива». Она закончила рисунок сама.","На воротах ждут вести о том, кто теперь отвечает за стену."]
	if not complete and t.index==15 and t.imprint.entry:
		lines=["Из лат Эрда выпала береста. На ней дорога в Зелёный лес.",t.imprint.result(t,15)]
	if complete and t.route==0 and t.ending()>=0:
		lines=Story.ENDINGS[t.ending()].slice(2)
	_lines(h, lines, c+Vector2(0,-48), 863, 24)
	var effect:=""
	if complete and t.route>0:effect=t.AID[t.route]
	if not complete and t.choice(t.index)>=0:effect=t.living.answer(t,t.index,t.choice(t.index))[2]
	if not effect.is_empty():fit(h,effect,c+Vector2(0,32),21,860,TEAL,h.BODY)
	else:h.linework(c+Vector2(0,39), 218)
	var values: Array
	var captions: Array
	if complete:
		values = [_clock(), str(t.kills), str(t.solved)]
		captions = ["Время в пути", "Врагов побеждено", "Печатей разгадано"]
	else:
		values = ["+%d" % t.xp_reward(), "+%d" % t.silver_reward(), "—" if t.skipped else "+8"]
		captions = ["Опыт", "Всего серебра", "Печать пропущена" if t.skipped else "Из них за печать"]
		if not t.has_seal():
			values[2]=str(t.living.count_clues(12))
			captions[2]="Улик собрано"
	for i in 3:
		var p := c + Vector2((i-1)*252, 95)
		h.words(values[i], p, 35, [TEAL, h.HIGHLIGHT, SILVER][i])
		h.words(captions[i], p+Vector2(0,42), 18, DIM)
	if complete:
		h.button("notes23","Улики",c+Vector2(-343,-211),164,false,57)
		if t.progress(0)>0 and not t.resume_trail and not t.active:h.button("voy_routes","Вылазки",c+Vector2(343,-211),164,false,57)
		if t.road.next_route()!=t.route:h.button("trail_routes","Другие вести",c+Vector2(-326,213),211,false,68)
		h.button("company23","Спутники",c+Vector2(-107,213),199,false,68)
		h.button("trail_memories","Решения",c+Vector2(103,213),199,false,68)
		h.button("trail_back","Назад",c+Vector2(321,213),211,true,68)
	else:
		if t.index==0 and g.town.data.gate33&1:
			fit(h,"Отец у Восточных ворот ждёт вестей о сыне.",c+Vector2(0,159),19,820.,TEAL,h.BODY)
		h.button("trail_claim","Совет города" if t.index==35 else "Забрать и выйти",c+Vector2(0,213),384,true,68)

# Reserve full-width lines for the scene. The two routes have equal visual
# weight and their different actions are visible before making a decision.
func _encounter(h,c:Vector2):
	var q:Dictionary=Story.JOURNEYS[t.index]
	var width:=minf(h.size.x-90.,1090.)
	_frame(h,Rect2(c-Vector2(width*.5,288),Vector2(width,576)))
	h.words("ЦЕНА ИМЕНИ   ·   "+Story.REGIONS[t.index/4].to_upper(),c+Vector2(0,-241),17,h.GOLD)
	fit(h,q.name,c+Vector2(0,-189),47,width-80,h.IVORY,h.TITLE)
	h.linework(c+Vector2(0,-147),192)
	var carried:Array=t.echo()
	var proof:String=t.marsh32.testimony(t,g.locals.marks)
	if proof.is_empty():proof=t.forge32.testimony(t)
	if proof.is_empty():proof=t.frost32.testimony(t)
	if not proof.is_empty():
		fit(h,proof,c+Vector2(0,-105),21,width-84.,TEAL,h.BODY)
	elif not carried.is_empty() and not carried[1].is_empty():
		fit(h,carried[1],c+Vector2(0,-105),21,width-84.,TEAL,h.BODY)
	else:
		fit(h,q.goal,c+Vector2(0,-105),21,width-84.,TEAL,h.BODY)
	fit(h,q.scene,c+Vector2(0,-50),27,width-74.,h.IVORY,h.BODY)
	var slots:=3 if t.index==t.forge32.LAST else 2
	var card_width:=width/slots
	for i in slots:
		var answer:Array=t.living.answer(t,t.index,i) if t.index in [t.forge32.LAST,t.frost32.LAST] else q.answers[i]
		var at:=c+Vector2((i-(slots-1)*.5)*(card_width-14),50)
		var stage:String=answer[1]
		var action:String=t.CRAFT[g.build.job] if stage=="craft" else t.LABEL[stage]
		if t.index==30 and i==0:action+="   ·   +8 к воротам"
		h.button("trail_decide"+str(i),answer[0],at,card_width-42,false,78)
		fit(h,action,at+Vector2(0,72),22,card_width-58.,TEAL,h.BODY)
	h.words("Выбор сохранится сразу",c+Vector2(0,178),18,DIM)
	h.button("trail_back","Осмотреться",c+Vector2(0,233),284,false,58)

func _memories(h,c:Vector2):
	var width:=minf(h.size.x-90.,1090.)
	_frame(h,Rect2(c-Vector2(width*.5,317),Vector2(width,634)))
	var ids:Array=t.decisions.keys()
	ids.sort()
	var pages:=maxi(1,(ids.size()+3)/4)
	var page:int=t.memory_page
	h.words("Книга решений",c+Vector2(0,-269),43,h.IVORY,h.TITLE)
	var status:="Страница %d из %d    ·    Решения %d / 48"%[page+1,pages,ids.size()]
	if t.ending()>=0:status+="    ·    "+Story.ENDINGS[t.ending()][0]
	fit(h,status,c+Vector2(0,-217),20,width-62.,h.GOLD,h.BODY)
	for row in 4:
		if page*4+row>=ids.size():break
		var i:int=ids[page*4+row]
		var chapter:Dictionary=Story.JOURNEYS[i]
		var selection:Array=t.living.answer(t,i,t.choice(i))
		var at:=c+Vector2(0,-161+row*93)
		var arc:String=Story.REGIONS[i/4] if i>=36 else "Глава %02d"%(i+1)
		fit(h,arc+"    ·    "+chapter.name+"    /    "+selection[0],at,25,width-80.,TEAL,h.BODY)
		fit(h,selection[2],at+Vector2(0,33),22,width-80.,h.IVORY,h.BODY)
	if ids.is_empty():
		_lines(h,["Здесь останутся твои решения и их последствия.","У свидетеля остановись и выбери «Поговорить».","Прежние главы без ответов останутся в пройденных."],c+Vector2(0,-65),width-88.,23)
	var helpers:=[]
	for i in range(1,4):
		if t.progress(i)==4:helpers.append(["","Лодочник ускоряет спутников","Кузнец сокращает охрану","Тень помогает у засова"][i])
	if not helpers.is_empty():fit(h,"    ·    ".join(helpers),c+Vector2(0,203),20,width-75.,h.GOLD,h.BODY)
	h.button("links27_open","Карта саги",c+Vector2(0,315),232,false,52)
	if page>0:h.button("trail_older","Раньше",c+Vector2(-348,261),183,false,60)
	if page+1<pages:h.button("trail_newer","Дальше",c+Vector2(348,261),183,false,60)
	if t.progress(0)==36:
		h.button("trail_back","Назад",c+Vector2(-120,261),186,false,60)
		if t.ending()<0:h.button("trail_council","Совет города",c+Vector2(105,261),237,true,60)
		else:h.button("trail_epilogue","Эпилог",c+Vector2(105,261),237,true,60)
	else:h.button("trail_back","Назад",c+Vector2(0,261),256,true,60)

func _council(h,c:Vector2):
	var width:=minf(h.size.x-90.,1120.)
	_frame(h,Rect2(c-Vector2(width*.5,318),Vector2(width,636)))
	h.words("Совет Ясного города",c+Vector2(0,-267),44,h.IVORY,h.TITLE)
	h.words("Ива вернула себе имя. Кто будет держать стену?",c+Vector2(0,-212),23,h.GOLD)
	var choices:Array=t.name27.council_modes(t)
	for i in 4:
		var line:Array=Story.ENDINGS[i]
		var at:=c+Vector2(0,-136+i*99)
		if i in choices:h.button("trail_verdict"+str(i),line[0],at+Vector2(-width*.5+183,0),284,false,76)
		else:h.words(line[0]+" · нет свидетеля",at+Vector2(-width*.5+183,0),19,DIM)
		var center:=at+Vector2(157,-15)
		fit(h,line[1],center,21,width-388.,h.IVORY,h.BODY)
		fit(h,"Ворота   +%d прочности"%t.WALL_BONUS[i]+("    ·    Ещё один союзник" if i==2 else ""),center+Vector2(0,34),18,width-388.,TEAL,h.BODY)
	h.words("В зале ждут %d"%t.name27.called_count(t) if t.name27.signed_name else "Решение окончательное",c+Vector2(-160,261),19,DIM)
	h.button("trail_back","Обдумать",c+Vector2(134,261),246,false,59)
