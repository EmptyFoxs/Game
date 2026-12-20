extends RefCounted

const STEPS = ["Раса и класс", "Характеристики", "Имя и облик"]
const RACE_BONUS = ["+5% ко всему урону", "+25 маны", "+25 здоровья"]
const JOB_BONUS = ["Меч  ·  +30 здоровья", "Посох  ·  чары за 8 маны", "Рапира и кинжал  ·  +20% к темпу"]
const DETAILS = [
	"+4% к урону клинками",
	"+4 маны и +4% к урону магией",
	"+1% к скорости движения и атак",
	"+1 маны и +0,1 здоровья в секунду",
	"+10 здоровья"
]
const CLOTH = [Color("b02437"), Color("2879ac"), Color("158067")]
const DIM = Color("b5a58e")
const TEAL = Color("9cccca")

var h
var step := 0
var name_field := LineEdit.new()
var center := Vector2.ZERO
var width := 0.0

func setup(hud):
	h = hud
	name_field.name = "HeroName"
	name_field.placeholder_text = "Введи имя"
	name_field.max_length = 14
	name_field.virtual_keyboard_enabled = true
	name_field.virtual_keyboard_show_on_focus = true
	name_field.select_all_on_focus = true
	name_field.keep_editing_on_text_submit = false
	name_field.add_theme_font_override("font", h.BODY)
	name_field.add_theme_font_size_override("font_size", 26)
	name_field.add_theme_color_override("font_color", h.IVORY)
	name_field.add_theme_color_override("caret_color", h.GOLD)
	name_field.add_theme_color_override("selection_color", Color("715330"))
	for state in ["normal", "focus"]:
		name_field.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	name_field.text_changed.connect(_name_changed)
	name_field.text_submitted.connect(_name_submitted)
	name_field.hide()
	h.add_child(name_field)

func _name_changed(value:String):
	h.game.draft.hero_name = h.game.draft.clean_name(value)

func _name_submitted(value:String):
	_name_changed(value)
	_finish_name()

func _finish_name():
	if name_field.has_focus():
		name_field.unedit()
		name_field.release_focus()
	name_field.text = h.game.draft.hero_name

func open():
	step = 0
	name_field.hide()
	name_field.text = h.game.draft.hero_name

func close():
	if name_field.has_focus():
		name_field.unedit()
		name_field.release_focus()
	name_field.hide()

func back():
	if name_field.has_focus():
		_finish_name()
	elif step > 0:
		step -= 1
		name_field.hide()
		h.zones.clear()
	else:
		h.game.command("title")

func press(cmd:String):
	var profile = h.game.draft
	if cmd == "name_input":
		# Android touch events do not emulate left clicks in this project.
		if not name_field.has_focus():
			name_field.grab_focus()
			name_field.edit()
			name_field.select_all()
		return
	if cmd == "prev":
		back()
		return
	if name_field.has_focus():
		_finish_name()
	var i := cmd.right(1).to_int()
	if cmd.begins_with("origin"):
		profile.race = i
		h.game.preview_build()
	elif cmd.begins_with("class"):
		profile.job = i
		if profile.left() == 0: profile.preset()
		h.game.preview_build()
	elif cmd.begins_with("dye"):
		profile.dye = i
		h.game.preview_build()
	elif cmd.begins_with("plus"):
		profile.adjust(i, 1)
	elif cmd.begins_with("minus"):
		profile.adjust(i, -1)
	else:
		match cmd:
			"preset": profile.preset()
			"reset": profile.reset()
			"spin_left": h.game.turn_preview(-PI / 4)
			"spin_right": h.game.turn_preview(PI / 4)
			"rollname":
				profile.roll_name()
				name_field.text = profile.hero_name
			"next":
				if step == 0 or (step == 1 and profile.left() == 0):
					step += 1
					h.zones.clear()
					if step == 2:
						name_field.text = profile.hero_name
						name_field.show()
			"enter":
				if step == 2 and profile.valid():
					h.game.command("enter")

func _label(text:String, at:Vector2, px:int, max_w:float, tint:Color, align:=0.5, title:=false):
	var face:Font = h.TITLE if title else h.BODY
	var span := face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if span > max_w:
		px = maxi(14, floori(px * max_w / span))
	h.words(text, at, px, tint, face, align)

func _card(rect:Rect2, selected:bool):
	var top := Color("564129") if selected else Color("272521")
	var bottom := Color("2e2119") if selected else Color("141416")
	h.grad(rect, top, bottom, true)
	h.draw_texture_rect(h.leather, rect, true, Color(1, .85, .68, .073))
	h.rim(rect, 7, h.HIGHLIGHT if selected else h.BRASS, h.GOLD if selected else Color("594532"))
	if selected:
		h.rim(rect.grow(-4), 4, h.BRASS, h.BRASS)
		h.gem(rect.position + Vector2(rect.size.x * .5, 0), 7, h.GOLD)
		h.gem(rect.position + Vector2(rect.size.x * .5, 0), 4, h.HIGHLIGHT)

func panel_width(view_width:float) -> float:
	return clampf(view_width*.5-62,578,710)

func panel_center(view_width:float) -> float:
	return roundf(minf(view_width*.741,view_width-panel_width(view_width)*.5-82))

func portrait_axis(view_width:float) -> float:
	# Centre the 3D actor and controls in the space left of the card frame.
	var right_limit:=panel_center(view_width)-panel_width(view_width)*.5-38
	return roundf(minf(view_width*.27,right_limit*.5))

func _preview():
	var profile = h.game.draft
	var x:=portrait_axis(h.size.x)
	var y:float = h.size.y
	h.grad(Rect2(0, 0, h.size.x, 132), Color("080808dd"), Color("08080800"), true)
	h.grad(Rect2(0, y - 195, h.size.x, 195), Color("08080800"), Color("050506fa"), true)
	h.words("Создание героя", Vector2(x, 43), 42, h.IVORY, h.TITLE)
	h.linework(Vector2(x, 78), 140)
	var margin := minf(x * .72, 260)
	var pivot := Vector2(x, y - 94)
	for s in [-1, 1]:
		var p := pivot + Vector2(margin * s, 0)
		h.zones["spin_left" if s < 0 else "spin_right"] = Rect2(p - Vector2(40, 40), Vector2(80, 80))
		h.draw_circle(p, 28, Color("100e0ccf"), true, -1, true)
		h.draw_circle(p, 28, h.GOLD, false, 1.5, true)
		for v in [-1, 1]:
			h.draw_line(p + Vector2(-5*s, 11*v), p + Vector2(7*s, 0), h.IVORY, 2.4, true)
	_label(profile.JOBS[profile.job], pivot, 44, margin * 2 - 80, h.IVORY, .5, true)
	var caption := "%s   ·   %d здоровья   ·   %d маны" % [
		profile.RACES[profile.race], int(profile.health()), int(profile.mana())]
	_label(caption, Vector2(x, y - 43), 21, x * 1.56, h.HIGHLIGHT)

func _frame():
	var panel := Rect2(center - Vector2(width / 2 + 31, 334), Vector2(width + 62, 668))
	h.draw_colored_polygon(h.bevel(panel.grow(7), 18), Color("070605db"))
	h.draw_leather(panel, .067)
	h.rim(panel, 15, h.GOLD, h.BRASS)
	h.rim(panel.grow(-6), 11, Color("705233"), Color("483626"))
	for side in [-1, 1]:
		for edge in [-1, 1]:
			var p := center + Vector2((panel.size.x / 2 - 17)*side, 317*edge)
			h.gem(p, 6, h.BRASS)
			h.gem(p, 3, h.HIGHLIGHT)
	h.words(STEPS[step], center + Vector2(0, -284), 48, h.IVORY, h.TITLE)
	var mid := center + Vector2(0, -241)
	h.draw_line(mid - Vector2(width * .47, 0), mid + Vector2(width * .47, 0), h.BRASS, 1, true)
	for i in 3:
		var mark := mid + Vector2((i - 1)*56, 0)
		h.gem(mark, 14 if i == step else 9, h.HIGHLIGHT if i == step else h.BRASS)
		h.gem(mark, 11 if i == step else 6, h.INK)
		h.gem(mark, 7 if i == step else 4, TEAL if i <= step else h.BRASS)

func _footer():
	var profile = h.game.draft
	var y := center.y + 268
	var left := center.x - width / 2
	var right := center.x + width / 2
	h.draw_line(Vector2(left, y - 56), Vector2(right, y - 56), h.BRASS, 1, true)
	var back_w := floorf(width * .35)
	var advance_w := width - back_w - 18
	h.button("prev", "Назад" if step > 0 else "В меню", Vector2(left + back_w * .5, y), back_w, false, 66)
	var blocked:bool = (step == 1 and profile.left() > 0) or (step == 2 and not profile.valid())
	var next := Vector2(right - advance_w / 2, y)
	if blocked:
		var rect := Rect2(next - Vector2(advance_w / 2, 33), Vector2(advance_w, 66))
		h.draw_rect(rect, Color("1d1916"))
		h.rim(rect, 8, Color("5f4e38"), Color("41382c"))
		h.words("Распредели все очки" if step == 1 else "Проверь имя", next, 21, DIM)
	else:
		h.button("enter" if step == 2 else "next", "Войти в мир" if step == 2 else "Далее", next, advance_w, true, 66)

# Small heraldic marks, sized for the choice cards.
func _crest(p:Vector2, race:int, col:Color):
	var shapes := [
		[Vector2(-24,-12), Vector2(-10,0), Vector2(0,-18), Vector2(10,0), Vector2(24,-12), Vector2(17,12), Vector2(-17,12), Vector2(-24,-12)],
		[Vector2(0,21), Vector2(-14,5), Vector2(-11,-6), Vector2(0,-22), Vector2(11,-6), Vector2(14,5), Vector2(0,21), Vector2(0,-13)],
		[Vector2(-27,13), Vector2(-14,-6), Vector2(-8,0), Vector2(0,-19), Vector2(8,0), Vector2(14,-6), Vector2(27,13), Vector2(-27,13)]
	]
	var points := PackedVector2Array()
	for point in shapes[race]:
		points.append(p + point)
	h.draw_polyline(points, col, 2.4, true)
	h.gem(p + Vector2(0, 4), 4.5, col)
	if race == 0:
		h.draw_line(p + Vector2(-16, 18), p + Vector2(16, 18), col, 2, true)
	elif race == 1:
		for s in [-1, 1]:
			h.draw_line(p + Vector2(6*s, 22), p + Vector2(27*s, -7), col, 2, true)

func _origins():
	var profile = h.game.draft
	var x := center.x - width / 2
	var card_w := (width - 24) / 3
	for row in 2:
		var y := center.y - 197 + 207 * row
		var chosen:int = profile.race if row == 0 else profile.job
		var desc:String = RACE_BONUS[chosen] if row == 0 else JOB_BONUS[chosen]
		h.words("Раса" if row == 0 else "Класс", Vector2(x, y), 32, h.GOLD, h.TITLE, 0.0)
		_label(desc, Vector2(x + width, y), 21, width - 110, TEAL, 1.0)
		for i in 3:
			var p := Vector2(x + card_w / 2 + (card_w + 12) * i, y + 98)
			var rect := Rect2(p - Vector2(card_w / 2, 63), Vector2(card_w, 126))
			h.zones[("origin" if row == 0 else "class") + str(i)] = rect
			_card(rect, chosen == i)
			var tint:Color = h.HIGHLIGHT if chosen == i else h.IVORY
			if row == 0:
				_crest(p - Vector2(0, 17), i, h.GOLD if chosen == i else DIM)
			else:
				h.medallion(p - Vector2(0, 17), 29, [1, 6, 7][i], tint)
			_label(profile.RACES[i] if row == 0 else profile.JOBS[i], p + Vector2(0, 32), 23, card_w - 14, tint)

func _adjuster(cmd:String, p:Vector2, enabled:bool, plus:bool):
	var rect := Rect2(p - Vector2(34, 29), Vector2(68, 58))
	h.zones[cmd] = rect
	var tint:Color = h.HIGHLIGHT if enabled else Color("776951")
	h.grad(rect, Color("393124") if enabled else Color("241f19"), Color("171415"), true)
	h.rim(rect, 6, h.BRASS if enabled else Color("554a3c"), Color("493726"))
	h.draw_line(p - Vector2(10,0), p + Vector2(10,0), tint, 2.8, true)
	if plus:
		h.draw_line(p - Vector2(0,10), p + Vector2(0,10), tint, 2.8, true)

func _attributes():
	var profile = h.game.draft
	var left := center.x - width / 2
	var right := center.x + width / 2
	var row := center.y - 188
	var remaining:int = profile.left()
	_label("Очки   %d / 25" % remaining, Vector2(left, row), 25, width - 335, h.HIGHLIGHT if remaining else TEAL, 0.0)
	h.button("preset", "Под класс", Vector2(right - 226, row), 174, false, 57)
	h.button("reset", "Сброс", Vector2(right - 65, row), 130, false, 57)
	for i in 5:
		var y := center.y - 112 + i * 69
		var value:int = profile.stats[i]
		h.draw_line(Vector2(left, y - 35), Vector2(right, y - 35), Color("4f3c29"), 1)
		h.words(profile.LABELS[i], Vector2(left, y - 12), 23, h.IVORY, h.BODY, 0.0)
		_label(DETAILS[i], Vector2(left, y + 14), 18, width - 232, DIM, 0.0)
		_adjuster("minus" + str(i), Vector2(right - 185, y), value > 0, false)
		_adjuster("plus" + str(i), Vector2(right - 34, y), remaining > 0, true)
		h.words(str(value), Vector2(right - 110, y), 29, h.HIGHLIGHT if value else DIM)

func _identity():
	var profile = h.game.draft
	var left := center.x - width / 2
	var right := center.x + width / 2
	var y := center.y - 199
	h.words("Имя", Vector2(left, y), 31, h.GOLD, h.TITLE, 0.0)
	h.words("До %d знаков" % name_field.max_length, Vector2(right, y), 18, DIM, h.BODY, 1.0)
	var field := Rect2(left, y + 28, width - 209, 64)
	h.zones["name_input"] = field
	h.draw_rect(field, Color("0c0c0f"))
	h.rim(field, 7, h.HIGHLIGHT if name_field.has_focus() else h.BRASS, h.BRASS)
	name_field.position = field.position + Vector2(14, 1)
	name_field.size = field.size - Vector2(28, 2)
	h.button("rollname", "Другое имя", Vector2(right - 96, y + 60), 192, false, 64)
	h.words("Цвет плаща", Vector2(left, y + 133), 31, h.GOLD, h.TITLE, 0.0)
	var block := (width - 24) / 3
	for i in 3:
		var p := Vector2(left + block / 2 + (block + 12) * i, y + 198)
		var rect := Rect2(p - Vector2(block / 2, 34), Vector2(block, 68))
		h.zones["dye" + str(i)] = rect
		_card(rect, profile.dye == i)
		var mark := rect.position + Vector2(26, 34)
		h.gem(mark, 15, h.GOLD)
		h.gem(mark, 13, CLOTH[i])
		h.gem(mark - Vector2(0, 3), 6, CLOTH[i].lightened(.26))
		_label(profile.DYES[i], p + Vector2(15, 0), 21, block - 60, h.HIGHLIGHT if profile.dye == i else h.IVORY)
	h.linework(center + Vector2(0, 67), width / 2 - 13)
	for i in 5:
		var p := center + Vector2((i % 2)*width / 2 - width / 2, 98 + floori(i / 2.0)*37)
		h.words(profile.LABELS[i], p, 20, DIM, h.BODY, 0.0)
		h.words(str(profile.stats[i]), p + Vector2(width / 2 - 36, 0), 22, h.IVORY, h.BODY, 1.0)
	h.words("Уровень 1", center + Vector2(0, 172), 20, TEAL, h.BODY, 0.0)

func paint():
	width = panel_width(h.size.x)
	center = Vector2(panel_center(h.size.x), h.size.y * .5).round()
	_preview()
	_frame()
	match step:
		0: _origins()
		1: _attributes()
		2: _identity()
	_footer()
