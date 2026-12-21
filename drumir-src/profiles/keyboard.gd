extends RefCounted

# A physical keyboard and the built-in keys edit a single LineEdit. The OSK is
# deliberately not opened on touch: it can cover a landscape WebGL canvas.
const LETTERS = [
	["ЙЦУКЕНГШЩЗХЪ", "ФЫВАПРОЛДЖЭ", "ЯЧСМИТЬБЮЁ"],
	["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
]
const NUMBERS = "1234567890-"
var field := LineEdit.new()
var language := 0
var upper := true
var active := false
var original := ""
var heading := "Имя героя"
var empty_note := "Напиши имя или нажми «Отмена»"
var h
var destination := Callable()
var cleaner = preload("res://character.gd").new()

func setup(hud):
	h=hud
	field.name="HeroName"
	field.placeholder_text="Введи имя"
	field.max_length=cleaner.MAX_NAME
	field.virtual_keyboard_enabled=false
	field.virtual_keyboard_show_on_focus=false
	field.select_all_on_focus=false
	field.keep_editing_on_text_submit=false
	field.add_theme_font_override("font",h.BODY)
	field.add_theme_font_size_override("font_size",32)
	field.add_theme_color_override("font_color",h.IVORY)
	field.add_theme_color_override("caret_color",h.GOLD)
	field.add_theme_color_override("selection_color",Color("715330"))
	for state in ["normal","focus","read_only"]:
		field.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	field.text_submitted.connect(func(_value):confirm())
	field.hide()
	h.add_child(field)

func open(value:String,on_submit:Callable):
	original=value
	destination=on_submit
	active=true
	field.text=value
	upper=true
	h.release_all()
	arrange()
	field.show()
	select_field()

func arrange():
	var c:Vector2=(h.size*.5).round()
	field.position=c+Vector2(-518,-230)
	field.size=Vector2(807,70)

func select_field():
	field.grab_focus()
	field.edit()
	field.caret_column=field.text.length()
	field.select_all()

func sync():
	if active and (h.game.page!="create" and h.game.page!="profiles"):
		cancel()
		return
	field.visible=active and h.size.x>=h.size.y
	if field.visible:arrange()

func close():
	destination=Callable()
	active=false
	field.unedit()
	field.release_focus()
	field.hide()
	h.zones.clear()
	h.queue_redraw()

func cancel():
	field.text=original
	close()

func confirm():
	if not active:return
	var value:String=cleaner.clean_name(field.text)
	if value.is_empty():return
	var cb:=destination
	close()
	field.text=value
	if cb.is_valid():cb.call(value)

func insert(text:String):
	var selected:=field.has_selection()
	var start:=field.get_selection_from_column() if selected else field.caret_column
	var stop:=field.get_selection_to_column() if selected else start
	# Mouse clicks on drawn keys can give focus back to the viewport.
	field.grab_focus()
	field.edit()
	if selected:field.select(start,stop)
	if text.is_empty():
		if selected:field.delete_text(start,stop)
		elif start>0:
			start-=1
			field.delete_text(start,stop)
		field.caret_column=start
		field.deselect()
		upper=field.text.is_empty()
		return
	if field.text.length()-(stop-start)>=field.max_length:return
	if selected:field.delete_text(start,stop)
	field.deselect()
	field.caret_column=start
	field.insert_text_at_caret(text)
	if text.to_upper()!=text.to_lower():
		upper=false
	elif text==" " or text=="-":
		upper=true

func press(cmd:String):
	match cmd:
		"nk:ok":confirm()
		"nk:cancel":cancel()
		"nk:language":language=1-language
		"nk:upper":upper=not upper
		"nk:clear":
			field.clear()
			upper=true
		"nk:back":insert("")
		"nk:space":insert(" ")
		"nk:select":select_field()
		_:
			if cmd.begins_with("nk:letter:"):
				var letter:String=cmd.trim_prefix("nk:letter:")
				insert(letter if upper else letter.to_lower())

func key(cmd:String,label:String,at:Vector2,width:float,emphasis:=false):
	var r:=Rect2(at-Vector2(width*.5,37),Vector2(width,74))
	h.zones[cmd]=r
	var inset:=r.grow(-4)
	var bg:=Color("59412c") if emphasis else Color("262628")
	if not h.touch and r.has_point(h.hover):bg=bg.lightened(.13)
	h.draw_colored_polygon(h.bevel(inset,7),bg)
	h.rim(inset,7,h.HIGHLIGHT if emphasis else Color("887052"),Color("56402b"))
	h.words(label,at,30 if label.length()==1 else 23,h.HIGHLIGHT if emphasis else h.IVORY)

func draw():
	var c:Vector2=(h.size*.5).round()
	var panel:=Rect2(c-Vector2(576,331),Vector2(1152,662))
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050608cd"))
	h.draw_leather(panel,.05)
	h.rim(panel,16,h.GOLD,h.BRASS)
	h.rim(panel.grow(-6),12,Color("705233"),Color("483626"))
	h.words(heading,c+Vector2(-533,-280),42,h.IVORY,h.TITLE,0)
	var empty:bool=cleaner.clean_name(field.text).is_empty()
	var note:=empty_note if empty else "%d / %d знаков"%[field.text.length(),field.max_length]
	h.words(note,c+Vector2(532,-280),22,h.GOLD if empty else h.BLUE,h.BODY,1)
	var box:=Rect2(c+Vector2(-540,-234),Vector2(842,78))
	h.draw_rect(box,Color("0c0c0f"))
	h.rim(box,8,h.GOLD,h.BRASS)
	# System mouse and keyboard events are handled by the LineEdit itself.
	# Touch devices use the following tap target to select the entire entry.
	if h.touch:h.zones["nk:select"]=box
	key("nk:clear","Очистить",c+Vector2(425,-195),234)
	var rows:Array=LETTERS[language]
	for row in 4:
		var letters:String=NUMBERS if row==0 else rows[row-1]
		var count:=letters.length()+(1 if row==0 or row==3 else 0)
		var pitch:=1088./count
		var point:=c+Vector2(-544+pitch*.5,-98+row*78)
		if row==3:
			key("nk:upper","Аа" if language==0 else "Aa",point,pitch,upper)
			point.x+=pitch
		for ch in letters:
			key("nk:letter:"+ch,ch if upper else ch.to_lower(),point,pitch)
			point.x+=pitch
		if row==0:key("nk:back","←",point,pitch,true)
	h.button("nk:cancel","Отмена",c+Vector2(-427,243),225,false,76)
	h.button("nk:language","ABC" if language==0 else "АБВ",c+Vector2(-213,243),165,false,76)
	h.button("nk:space","Пробел",c+Vector2(59,243),345,false,76)
	if empty:
		var rect:=Rect2(c+Vector2(248,205),Vector2(291,76))
		h.draw_rect(rect,Color("19191b"))
		h.rim(rect,8,Color("645038"),Color("453835"))
		h.words("Готово",rect.get_center(),26,Color("887c69"))
	else:h.button("nk:ok","Готово",c+Vector2(394,243),292,true,76)
