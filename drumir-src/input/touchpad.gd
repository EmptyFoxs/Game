extends RefCounted

# Geometry lives in logical canvas units. Keep all anchors relative to the
# lower-right edge so the phone's aspect ratio never moves them into the map.
const SCALES=[.86,1.,1.1]
const DARK=Color("0a171ff5")
const TEAL=Color("91e4d7")
const MUTED=Color("b4c8cc")
const HOLD=.48
var button_size:=1
var reach:=1
var rise:=1
var minimal:=false
var return_page:="pause"
var pointer:=-20
var elapsed:=0.
var scale:float:
	get:return SCALES[button_size]

func _value(cfg:ConfigFile,key:String)->int:
	var v=cfg.get_value("touch16",key,1)
	return v if v is int and v in range(3) else 1

func read_save(cfg:ConfigFile):
	button_size=_value(cfg,"button_size")
	reach=_value(cfg,"reach")
	rise=_value(cfg,"rise")
	minimal=is_same(cfg.get_value("touch16","minimal",false),true)

func write(cfg:ConfigFile):
	cfg.set_value("touch16","button_size",button_size)
	cfg.set_value("touch16","reach",reach)
	cfg.set_value("touch16","rise",rise)
	cfg.set_value("touch16","minimal",minimal)

func offset()->Vector2:
	return Vector2((1-reach)*16.,(1-rise)*12.)

func skill(h,i:int)->Vector2:
	if not h.touch:return h.size-Vector2(368.-96.*i,77.)
	return h.size-Vector2(62.+99.*i,365.)-offset()

func belt(h)->Vector2:
	return h.size-(Vector2(375.,54.)+offset() if h.touch else Vector2(57.,187.))

func tab(h)->Rect2:
	var g=h.game
	var inset:=345. if g.locals.active else 282.
	var p:Vector2=h.size-(Vector2(inset,464.) if h.touch else Vector2(226.,185.))
	return Rect2(p-Vector2(100.,31.),Vector2(200.,62.))

func cancel():
	pointer=-20
	elapsed=0.

func begin(id:int):
	if pointer==-20:
		pointer=id
		elapsed=0.

func drag(h,id:int,p:Vector2):
	if pointer==id and not h.zones.get("kit_toggle",Rect2()).grow(9.).has_point(p):cancel()

func tick(h,dt:float):
	if pointer==-20:return
	if not h.zones.has("kit_toggle") or h.game.page!="":
		cancel()
		return
	elapsed+=dt
	if elapsed>=HOLD:
		cancel()
		h.game.command("kit_edit")

func finish(h,id:int,canceled:bool):
	if id!=pointer:return
	cancel()
	if canceled or h.game.page!="" or not h.zones.has("kit_toggle"):return
	if h.sight.pointer!=h.sight.NONE:
		h.game.note("Сначала закончи прицеливание")
		return
	h.game.command("kit_toggle" if h.game.paths.selected>=0 else "kit_edit")

func command(g,cmd:String)->bool:
	if cmd=="touch16_open" and g.page in ["settings16","pause","help"]:
		return_page=g.page
		g.panel("touch16")
		return true
	if g.page!="touch16":return false
	if cmd=="touch16_back":back(g)
	elif cmd=="touch16_reset":
		button_size=1
		reach=1
		rise=1
		minimal=false
	elif cmd.begins_with("touch16_"):
		var i:=cmd.right(1).to_int()
		if i not in range(3):return true
		match cmd.trim_suffix(str(i)):
			"touch16_size":button_size=i
			"touch16_reach":reach=i
			"touch16_rise":rise=i
			"touch16_labels":minimal=i==1
	g.hud.queue_redraw()
	return true

func back(g):
	g.save_game()
	g.panel(return_page)

func _segment(h,p:Vector2,key:String,title:String,choices:Array,selected:int):
	h.words(title,p,21,h.IVORY,h.BODY,0.)
	var width:=562./choices.size()
	for i in choices.size():
		var pt:=p+Vector2((i+.5)*width,52.)
		var rect:=Rect2(pt-Vector2(width*.5-4.,30.),Vector2(width-8.,60.))
		var on:=i==selected
		var edge:Color=TEAL if on else h.BRASS
		h.draw_colored_polygon(h.bevel(rect,8),Color("1d4347") if on else DARK)
		h.rim(rect,8,edge,edge.darkened(.4))
		if on:h.gem(pt+Vector2(19.-width*.5,0),5.,edge)
		h.words(choices[i],pt,19,TEAL if on else MUTED)
		h.zones["touch16_"+key+str(i)]=rect

func _preview(h,corner:Vector2):
	var p=h.game.paths
	var pad:=corner-offset()
	for i in h.OFFSETS.size():
		var point:Vector2=pad-h.OFFSETS[i]
		h.medallion(point,h.RADII[i]*scale,h.attack_icon() if i==0 else (8 if i==5 else i),h.BLUE if i==3 else h.GOLD)
		if not minimal and i==5:h.words("Порох",point+Vector2(0,h.RADII[i]*scale+2.),15,h.IVORY)
	for i in 4:
		var point:Vector2=pad-Vector2(62.+99.*i,365.)
		var equipped:bool=p.equipped(i)
		var tint:Color=p.skill_tint(i) if equipped else TEAL
		if equipped:p.medallion(h,point,35.*scale,p.skill_id(i),tint)
		else:h.medallion(point,35.*scale,[6,1,4,8][i],tint)
		if not minimal:h.words("Ячейка %d"%(i+1),point+Vector2(0,52),16,h.IVORY)

func draw(h):
	var c:Vector2=h.size*.5
	var at:=c-Vector2(587,329)
	h.grad(Rect2(Vector2.ZERO,h.size),Color("192f38"),Color("07121b"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Сенсорное управление",at+Vector2(0,29),45,h.IVORY,h.TITLE,0.)
	h.words("Положение и размер боевых кнопок",at+Vector2(0,76),19,MUTED,h.BODY,0.)
	_segment(h,at+Vector2(0,135),"size","Размер",["86 %","100 %","110 %"],button_size)
	_segment(h,at+Vector2(0,253),"reach","По горизонтали",["Левее","По центру","Правее"],reach)
	_segment(h,at+Vector2(0,371),"rise","По вертикали",["Выше","По центру","Ниже"],rise)
	_segment(h,at+Vector2(0,489),"labels","Интерфейс",["С подсказками","Компактный"],int(minimal))
	var box:=Rect2(at+Vector2(614,15),Vector2(554,558))
	h.draw_colored_polygon(h.bevel(box,16),Color("091722da"))
	h.rim(box,16,h.BRASS,Color("3e4348"))
	h.words("Правая часть экрана",box.get_center()+Vector2(0,-239),28,h.IVORY,h.TITLE)
	h.words("Отступы от краёв ограничены, чтобы кнопки",box.get_center()+Vector2(0,-199),18,MUTED)
	h.words("не перекрыли карту и задания.",box.get_center()+Vector2(0,-175),18,MUTED)
	_preview(h,box.end-Vector2(58,7))
	h.button("touch16_reset","По умолчанию",at+Vector2(143,630),278,false,60)
	h.button("touch16_back","Готово",at+Vector2(427,630),264,true,60)
	h.words("Для настройки комплекта удерживай его название в бою.",at+Vector2(892,629),17,h.GOLD)
