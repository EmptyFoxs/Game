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
	var size: Vector2 = h.size
	var c := (size * .5).round()
	var tex := MAP.get_size()
	var crop := size / maxf(size.x / tex.x, size.y / tex.y) * .92
	var screen := Rect2(Vector2.ZERO, size)
	h.draw_texture_rect_region(MAP, screen, Rect2((tex - crop) * .5, crop))
	h.grad(screen, Color("10192185"), Color("040a12c8"), true)
	h.draw_texture_rect(h.vignette, screen, false)
	if g.page=="trail_routes":
		_route(h,Rect2(c-Vector2(222,324),Vector2(444,648)))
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

func _route(h, rect: Rect2):
	var x := rect.position.x
	var y := rect.get_center().y
	var right := rect.end.x
	var mid:=rect.get_center().x
	_frame(h,rect)
	h.words("Земли Друмира",Vector2(mid,y-275),39,h.HIGHLIGHT,h.TITLE)
	h.words("Глав  %d / 48"%t.overall(),Vector2(x+27,y-226),18,h.IVORY,h.BODY,0)
	h.words("В пути  "+_clock(),Vector2(right-25,y-226),18,TEAL,h.BODY,1)
	var colors=[Color("f0c98a"),Color("94ddc4"),Color("ffaa78"),Color("91dfff")]
	for i in 4:
		var col:Color=colors[i]
		var count:int=t.progress(i)
		var total:=36 if i==0 else 4
		var active:bool=t.route==i
		var line:=Rect2(x+17,y-198+i*85,rect.size.x-34,76)
		var py:=line.get_center().y
		var region:=mini(8,count/4)
		var label:String=Story.REGIONS[region] if i==0 else ["","Соляной краб","Шлаковый голем","Инеевый волк"][i]
		if count==total:label="Завершено"
		h.zones["trail_route"+str(i)]=line
		h.grad(line,Color(col,.24 if active else .08),Color(col,.073 if active else .015))
		h.rim(line,7,col if active else Color(col,.34),Color(col,.4 if active else .14))
		var dot:=Vector2(x+41,py)
		h.gem(dot,11,col)
		h.gem(dot,7,h.INK)
		if active:h.gem(dot,4,col)
		h.words(t.route_name(i),Vector2(x+62,py-13),25,h.IVORY,h.TITLE,0)
		h.words(label,Vector2(x+62,py+15),16,col,h.BODY,0)
		h.words("%d/%d"%[count,total],Vector2(right-33,py-6),18,col,h.BODY,1)
		var progress:=Rect2(right-92,py+12,59,4)
		h.draw_rect(progress,Color(col,.22))
		progress.size.x*=float(count)/total
		h.draw_rect(progress,col)
	h.words("У каждого пути своё сохранение",Vector2(mid,y+162),16,DIM)
	if g.page=="trail_map":
		var extra:String="  +%d"%g.paths.available() if g.paths.available()>0 else ""
		h.button("talents","Ветки класса"+extra,Vector2(mid,y+211),rect.size.x-48,false,55)
	h.button("trail_back","Назад",Vector2(mid,y+276),rect.size.x-48,false,55)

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
	h.words(q.name, at+Vector2(0,-220), 48, h.IVORY, h.TITLE)
	h.linework(at+Vector2(0,-172), 173)
	_lines(h, q.intro, at+Vector2(0,-122), w, 23)
	h.words(q.goal, at+Vector2(0,11), 30, TEAL, h.TITLE)
	if q.boss:
		h.words("Противник   ·   "+q.boss, at+Vector2(0,54), 20, Color("f6ae86"))
	elif t.step < 6:
		h.words(t.LABEL[q.steps[t.step]], at+Vector2(0,54), 20, DIM)
	var label := "Печать памяти" if t.step >= 6 else "Схватка %d из 6" % (t.step + 1)
	h.words(label, Vector2(x-99, y+104), 18, DIM)
	for i in 7:
		var dot := Vector2(x+19+i*26, y+104)
		if i < 6:
			h.gem(dot, 7, h.GOLD if i == t.step else TEAL if i < t.step else h.BRASS)
			if i > t.step:
				h.gem(dot, 5, h.INK)
		else:
			h.draw_circle(dot, 9, h.GOLD if t.step == 6 else h.BRASS, false, 1.3, true)
			h.gem(dot, 5, h.HIGHLIGHT if t.step == 6 else h.BRASS)
	_gift(h, Rect2(x-w*.5, y+142, w, 78))
	h.button("trail_begin", "Продолжить" if t.step > 0 else "В путь", Vector2(x, y+267), 357, true, 66)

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
	h.words(t.route_name(t.route) if complete else q.name, c+Vector2(0,-101), 50, h.IVORY, h.TITLE)
	var lines: Array = ["На рассвете Ива сама выводит своё имя в книге дозора.", "Твоя тень отпускает камень. Теперь за стеной тихо."] if complete and t.route==0 else q.end
	_lines(h, lines, c+Vector2(0,-43), 863, 24)
	h.linework(c+Vector2(0,39), 218)
	var values: Array
	var captions: Array
	if complete:
		values = [_clock(), str(t.kills), "%d / %d" % [t.solved,t.limit()-t.first()]]
		captions = ["Время в пути", "Врагов побеждено", "Печатей разгадано"]
	else:
		values = ["+%d" % t.xp_reward(), "+%d" % t.silver_reward(), "—" if t.skipped else "+8"]
		captions = ["Опыт", "Всего серебра", "Печать пропущена" if t.skipped else "Из них за печать"]
	for i in 3:
		var p := c + Vector2((i-1)*252, 95)
		h.words(values[i], p, 35, [TEAL, h.HIGHLIGHT, SILVER][i])
		h.words(captions[i], p+Vector2(0,42), 18, DIM)
	h.button("trail_routes" if complete else "trail_claim_home", "Другие земли" if complete else "В город", c+Vector2(-164,213), 264, false, 68)
	h.button("trail_town" if complete else "trail_claim", "В город" if complete else "Дальше", c+Vector2(148,213), 300, true, 68)
