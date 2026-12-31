extends RefCounted

# Adapt the render workload only. Movement, cooldowns and physics keep their clock.
const VIEWS=["Обычный","Ближе","Дальше","Крупный","Обзор"]
const PRESETS=["Ретро","Средняя","Высокая","Ультра"]
const SHADOWS=["Выкл.","Умеренно","Полные"]
var shadow_mode:=1
var lighting=preload("res://light22/lighting.gd").new()
const DETAIL=["Лёгкая","Средняя","Высокая","Полная"]
const GOLD=Color("d2b37d")
const TEAL=Color("8fdbcb")
const MUTED=Color("c7c7be")
var rate:=60
var battery:=false
var adaptive:=true
var tier:=0
var max_tier:=2
var samples:=0
var duration:=0.
var good:=0
var poor:=0
var settle:=2.

func read_save(cfg:ConfigFile,quality:int):
	shadow_mode=clampi(int(cfg.get_value("game","shadow_mode22",2 if cfg.get_value("game","shadow",true) else 0)),0,2)
	rate=30 if cfg.get_value("game","frame_cap",30 if quality==0 else 60)==30 else 60
	battery=is_same(cfg.get_value("game","battery",false),true)
	adaptive=is_same(cfg.get_value("game","adaptive",true),true)
	reset()

func write(cfg:ConfigFile):
	cfg.set_value("game","frame_cap",rate)
	cfg.set_value("game","shadow_mode22",shadow_mode)
	cfg.set_value("game","adaptive",adaptive)
	cfg.set_value("game","battery",battery)

func reset():
	tier=0
	restart()

func restart():
	settle=2.
	samples=0
	duration=0.
	poor=0
	good=0

func target()->int:
	return 30 if battery else rate

func detail(base:int)->int:
	if battery:return 0
	return clampi(base-tier,0,PRESETS.size()-1)

func effective_shadows()->int:
	if battery or tier>=2:return 0
	return mini(shadow_mode,1) if tier==1 else shadow_mode

func configure(g):
	# Preserve a sharp HUD even when dropping the scale of the 3D pass.
	var view:Viewport=g.get_viewport()
	var height:=maxi(1,DisplayServer.window_get_size().y)
	max_tier=maxi(2,g.quality)
	var q:int=detail(g.quality)
	var budget:float=[720.,1080.,1260.,1440.][q]
	var scale:=minf(1.,budget/height) if OS.has_feature("android") or OS.has_feature("web") else 1.
	if battery or tier>=2:scale=minf(scale,.72)
	elif tier==1:scale=minf(scale,.87)
	view.scaling_3d_scale=scale
	view.msaa_3d=Viewport.MSAA_DISABLED if q==0 or tier>0 or (OS.has_feature("web") and q==1) else Viewport.MSAA_2X
	Engine.max_fps=target()
	g.shadows=shadow_mode>0
	lighting.apply(g,q,effective_shadows())
	if g.wild.active and g.wild.sea.style:g.wild.sea.style.set_shader_parameter("surface_detail",q)
	# Lower profiles stop tracking footsteps. Resume at the hero, not
	# the last patch of grass visited before turning the effect off.
	if q>=2 and g.wild.active and g.wild.scenery.quality<2:g.wild.scenery.passage28(g.wild.pos(),0.)
	g.wild.scenery.quality=q
	g.wild.scenery.update_detail(g.wild.chunks)

func sample(dt:float)->bool:
	if not adaptive or battery or dt<=0. or dt>1.:return false
	# A prolonged GPU stall counts towards overload. Ignore long resumes.
	dt=minf(dt,.25)
	if settle>0.:
		settle-=dt
		return false
	duration+=dt
	samples+=1
	if duration<2.:return false
	var fps:=samples/duration
	duration=0.
	samples=0
	poor=poor+1 if fps<target()*.81 else 0
	good=good+1 if fps>=target()*.964 else 0
	# Hysteresis avoids thrashing on a map transition or a one-off spell.
	if poor>=2 and tier<max_tier:
		tier+=1
	elif good>=6 and tier>0:
		tier-=1
	else:return false
	restart()
	return true

func command(g,cmd:String)->bool:
	if cmd=="settings16" and g.page=="pause":
		g.panel("settings16")
		return true
	if g.page!="settings16":return false
	match cmd:
		"settings16_back":
			g.panel("pause")
			return true
		"settings16_fps":rate=60 if rate==30 else 30
		"settings16_auto":adaptive=not adaptive
		"settings16_battery":battery=not battery
		"settings16_reset":
			g.quality=1
			g.shadows=true
			shadow_mode=1
			g.zoom_mode=0
			g.zoom_to=g.ZOOM[0]
			rate=60
			adaptive=true
			battery=false
		_:return false
	reset()
	configure(g)
	g.save_game()
	return true

func _row(h,p:Vector2,cmd:String,title:String,subtitle:String,value:String,on:bool):
	var box:=Rect2(p,Vector2(547,103))
	h.draw_colored_polygon(h.bevel(box,9.),Color("13252be8") if on else Color("181c22ef"))
	h.rim(box,9.,Color("76684c"),Color("373a38"))
	h.words(title,p+Vector2(21,32),23,h.IVORY,h.BODY,0.)
	h.words(subtitle,p+Vector2(21,68),16,MUTED,h.BODY,0.)
	h.button(cmd,value,p+Vector2(439,51),182,on,62)
	h.zones[cmd]=box

func draw(g,h):
	var c:Vector2=h.size*.5
	h.grad(Rect2(Vector2.ZERO,h.size),Color("142431"),Color("090e15"),true)
	var left:=c-Vector2(559,221)
	var right:=left+Vector2(571,0)
	h.words("Экран и управление",left-Vector2(0,67),49,h.IVORY,h.TITLE,0.)
	h.words("Режим игры   ·   %d кадр/с"%target(),c+Vector2(553,-304),21,TEAL,h.BODY,1.)
	h.words("Детализация   ·   "+DETAIL[detail(g.quality)],c+Vector2(553,-272),17,MUTED,h.BODY,1.)
	var step:=Vector2(0,113)
	_row(h,left,"quality","Графика","Фигуры, материалы и окружение",PRESETS[g.quality],false)
	_row(h,right,"settings16_fps","Частота кадров","Лимит без экономии заряда","%d кадр/с"%rate,false)
	_row(h,left+step,"settings16_auto","Автонастройка","Снижает нагрузку при падении FPS","Вкл." if adaptive else "Выкл.",adaptive)
	_row(h,right+step,"settings16_battery","Экономия заряда","30 кадров в секунду и меньше деталей","Вкл." if battery else "Выкл.",battery)
	_row(h,left+step*2,"shadows","Динамические тени","Сейчас — "+SHADOWS[effective_shadows()],SHADOWS[shadow_mode],shadow_mode>0)
	_row(h,right+step*2,"zoom","Камера","Расстояние до героя",VIEWS[g.zoom_mode],false)
	_row(h,left+step*3,"sound","Звук","Музыка и звуки мира","Выкл." if g.muted else "Вкл.",not g.muted)
	_row(h,right+step*3,"touch16_open","Кнопки боя","Размер, положение и видимость","Настроить",true)
	h.button("settings16_reset","Сбросить графику",c+Vector2(-407,292),301,false,64)
	h.button("settings16_back","Назад",c+Vector2(440,292),230,true,64)
	var hint:="Сохранено для этого героя"
	if battery:hint="Экономия ограничивает графику и частоту"
	elif tier>0:hint="Автонастройка снизила нагрузку"
	h.words(hint,c+Vector2(34,292),18,GOLD)
