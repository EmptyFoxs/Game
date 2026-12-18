extends Control

const BODY = preload("res://inter.ttf")
const TITLE = preload("res://cormorant-garamond.ttf")
const ART = [preload("res://icon0.webp"),preload("res://icon1.webp"),
	preload("res://icon2.webp"),preload("res://icon3.webp"),
	preload("res://icon4.webp"),preload("res://icon5.webp")]
const KEYMAP = [KEY_F,KEY_E,KEY_SPACE,KEY_Q,KEY_R]
const SHORTCUTS = ["F","E","Пробел","Q","R"]
const GOLD = Color("dfb878")
const IVORY = Color("fff0ce")
const INK = Color("08121a")
const BLUE = Color("94eeee")
const RADII = [66,47,48,47,39]
const OFFSETS = [Vector2(130,125),Vector2(102,266),Vector2(272,97),Vector2(232,218),Vector2(366,165)]

var game
var zones := {}
var zone_page := ""
var stick_id := -20
var stick := Vector2.ZERO
var stick_base := Vector2.ZERO
var held := {}
var touch := false
var hover := Vector2(-999,-999)
var clock := 0.0
var vignette:=GradientTexture2D.new()

func _ready():
	vignette.fill=GradientTexture2D.FILL_RADIAL
	vignette.fill_from=Vector2(.5,.48)
	vignette.fill_to=Vector2(1,.98)
	vignette.width=256
	vignette.height=144
	vignette.gradient=Gradient.new()
	vignette.gradient.offsets=PackedFloat32Array([0,.46,.73,1])
	vignette.gradient.colors=PackedColorArray([Color("08102000"),Color("08102000"),Color("07112432"),Color("050919a5")])
	touch=DisplayServer.is_touchscreen_available()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	process_mode=PROCESS_MODE_ALWAYS

func release_all():
	stick_id=-20
	held.clear()
	stick=Vector2.ZERO
	zones.clear()
	game.move_dir=Vector2.ZERO
	game.attack_held=false
	game.buffer=0.0
	game.target=null
	game.destination=null

func _process(delta):
	clock+=delta
	if game.page=="" and game.hp>0:
		if size.x<size.y:
			game.command("pause")
		else:
			var dx=int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
			var dy=int(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
			var motion:=Vector2(dx,dy) if stick_id==-20 else stick
			game.move_dir=motion.limit_length(1.0).rotated(-game.YAW)
	queue_redraw()

func _input(event):
	if size.x<size.y:return
	if event is InputEventKey:
		if event.echo:return
		var key=event.physical_keycode if event.physical_keycode else event.keycode
		if event.pressed and key==KEY_ESCAPE:
			if game.page=="" and game.hp>0:game.command("pause")
			elif game.page=="pause":game.command("resume")
			elif game.page=="help":game.command("pause")
			elif game.page=="confirm":game.command("title")
		elif event.pressed and key==KEY_ENTER:
			match game.page:
				"title":game.command("continue" if game.checkpoint else "new")
				"pause":game.command("resume")
				"dead":game.command("retry")
		elif game.page=="" and KEYMAP.has(key):
			if event.pressed:trigger(-2,KEYMAP.find(key))
			else:lift(-2-KEYMAP.find(key))
		return
	if event is InputEventScreenTouch:
		touch=true
		if event.pressed:press(event.index,event.position)
		else:lift(event.index)
	elif event is InputEventScreenDrag:
		drag(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:press(-1,event.position)
		else:lift(-1)
	elif event is InputEventMouseMotion:
		hover=event.position
		drag(-1,event.position)

func trigger(id:int,i:int):
	held[id-i if id==-2 else id]=i
	game.action(i)

func press(id:int,pos:Vector2):
	if game.page!=zone_page:return
	for cmd in zones:
		if zones[cmd].has_point(pos):
			game.command(cmd)
			return
	if game.page!="" or game.hp<=0:return
	for i in range(5):
		if pos.distance_to(size-OFFSETS[i])<RADII[i]+10:
			trigger(id,i)
			return
	if stick_id==-20 and pos.x<320 and pos.y>size.y-315:
		stick_id=id
		stick_base=Vector2(159,size.y-157)
		if pos.distance_to(stick_base)>112:stick_base=pos
		drag(id,pos)
		return
	game.tap(pos)

func drag(id:int,pos:Vector2):
	if stick_id==id:
		stick=((pos-stick_base)/75.0).limit_length(1.0)
		game.move_dir=stick.rotated(-game.YAW)

func lift(id:int):
	if id==stick_id:
		stick_id=-20
		stick=Vector2.ZERO
		game.move_dir=Vector2.ZERO
	if held.has(id):
		held.erase(id)
		game.attack_held=held.values().has(0)

func words(s:String,at:Vector2,px:int,col:=IVORY,font:Font=BODY,align:=0.5):
	var w:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var pos:=(at+Vector2(-w*align,(font.get_ascent(px)-font.get_descent(px))*.5)).round()
	draw_string_outline(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,Color(0,.015,.04,col.a*.58))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func grad(box:Rect2,a:Color,b:Color,vertical:=false):
	var p:=box.position
	var q:=box.end
	var corners:=PackedVector2Array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)])
	var colors:=PackedColorArray([a,a,b,b] if vertical else [a,b,b,a])
	draw_polygon(corners,colors)

func gem(p:Vector2,r:float,col:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),col)

func linework(p:Vector2,length:float):
	for side in [-1,1]:
		var end:=p+Vector2(side*length,0)
		draw_line(p+Vector2(side*12,0),end,Color(GOLD,.65),1.3,true)
		gem(end,2.8,GOLD)
	gem(p,8,GOLD)
	gem(p,5,INK)
	gem(p,2,IVORY)

func button(cmd:String,s:String,center:Vector2,w:=354.0,primary:=false,h:=61.0):
	var b:=Rect2(center-Vector2(w,h)*.5,Vector2(w,h))
	zones[cmd]=b
	var hot:=b.has_point(hover) and not touch
	var fill:=Color("14616b") if primary else Color("172332")
	if hot:fill=fill.lightened(.13)
	draw_rect(b.grow(3),Color(INK,.66))
	grad(b,fill,fill.darkened(.57),true)
	draw_rect(b,IVORY if hot or primary else Color(GOLD,.61),false,1.5)
	if primary:
		draw_rect(b.grow(-4),Color(GOLD,.38),false,1)
		for side in [-1,1]:
			gem(center+Vector2(side*w*.5,0),8,GOLD)
			gem(center+Vector2(side*w*.5,0),4,INK)
	words(s,center,25 if primary else 22,IVORY if hot or primary else Color("e7d7bb"))

func medallion(p:Vector2,r:float,icon:int,border:=GOLD):
	draw_circle(p+Vector2(0,3),r+6,Color(INK,.57),true,-1,true)
	draw_circle(p,r+3,INK,true,-1,true)
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for n in range(48):
		var v:=Vector2.from_angle(TAU*n/48.0)
		points.append(p+v*r)
		uv.append(v*.51+Vector2(.5,.5))
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,ART[icon])
	draw_circle(p,r+1,border,false,2.5,true)
	draw_arc(p,r+5,-2.7,-.46,28,Color(IVORY,.7),1.4,true)

func menu_icon(cmd:String,p:Vector2):
	zones[cmd]=Rect2(p-Vector2(35,35),Vector2(70,70))
	draw_circle(p,28,Color(INK,.88),true,-1,true)
	draw_circle(p,28,Color(GOLD,.85),false,1.5,true)
	if cmd=="pause":
		for x in [-8,3]:draw_rect(Rect2(p+Vector2(x,-10),Vector2(5,20)),IVORY)
	else:
		draw_rect(Rect2(p+Vector2(-13,-5),Vector2(8,10)),IVORY)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-4),p+Vector2(0,-11),p+Vector2(0,11),p+Vector2(-9,4)]),IVORY)
		if game.muted:
			for y in [-5,5]:draw_line(p+Vector2(5,y),p+Vector2(15,-y),IVORY,2.3,true)
		else:
			for r in [7,13]:draw_arc(p,r,-.81,.81,12,IVORY,2.3,true)

func title_screen():
	var x:=minf(size.x*.27,470.0)
	var y:=size.y*.5
	grad(Rect2(0,0,x*2.42,size.y),Color(INK,.98),Color(INK,0))
	grad(Rect2(0,0,x*1.95,size.y),Color(INK,.88),Color(INK,0))
	grad(Rect2(0,size.y-180,size.x,180),Color(INK,0),Color(INK,.72),true)
	words("E M P T Y F O X S",Vector2(x,y-248),18,GOLD)
	linework(Vector2(x,y-208),135)
	words("ЭХО",Vector2(x,y-126),124,IVORY,TITLE)
	words("ПАВШЕГО МИРА",Vector2(x,y-34),57,GOLD,TITLE)
	linework(Vector2(x,y+26),212)
	words("Глава I   /   Мост забвения",Vector2(x,y+71),23,IVORY)
	if game.checkpoint:
		button("continue","Продолжить",Vector2(x,y+155),352,true)
		button("confirm","Новая игра",Vector2(x,y+234))
	else:button("new","Начать игру",Vector2(x,y+166),352,true,70)
	menu_icon("sound",Vector2(size.x-65,58))
	words("EmptyFoxs    /    0.1",Vector2(42,size.y-32),16,Color(IVORY,.77),BODY,0.0)

func modal(page:String):
	var c:=size*.5
	var wide:=page in ["perks","help"]
	var w:=1048 if wide else 555
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,.65))
	var bg:=Rect2(c-Vector2(w*.5,290),Vector2(w,580))
	draw_rect(bg,Color(INK,.96))
	draw_rect(bg,Color(GOLD,.87),false,1.6)
	draw_rect(bg.grow(-7),Color(GOLD,.31),false)
	var titles={"pause":"Пауза","help":"Управление","confirm":"Новая игра","dead":"Героиня пала","victory":"Мост освобождён","perks":"Выбери дар"}
	words(titles.get(page,"Пауза"),c+Vector2(0,-210),54,IVORY,TITLE)
	linework(c+Vector2(0,-157),199)
	match page:
		"pause":
			button("resume","Продолжить",c+Vector2(0,-94),358,true)
			button("sound","Звук   /   "+("выкл." if game.muted else "вкл."),c+Vector2(0,-18))
			button("shadows","Тени   /   "+("вкл." if game.shadows else "выкл."),c+Vector2(0,58))
			button("help","Управление",c+Vector2(0,134))
			button("title","В главное меню",c+Vector2(0,210))
		"help":
			var rows=[
				"Стик слева или WASD    /    Движение. Коснись земли, чтобы идти.",
				"Меч (F)    /    Удерживай для серии ударов или коснись врага.",
				"Щит (E)    /    Парируй в момент удара. Стрела полетит обратно.",
				"Рывок (Пробел)    /    Укажи направление или отскочи назад.",
				"Эхо (Q)    /    Твой двойник повторит последние три секунды.",
				"Зелье (R)    /    Восстанови до 74 единиц здоровья."]
			for i in range(rows.size()):
				var p:=c+Vector2(-440,-107+54*i)
				if i>0:medallion(p,20,i-1)
				words(rows[i],p+Vector2(42,0),22,IVORY,BODY,0.0)
			button("pause","Назад",c+Vector2(0,209))
		"perks":
			var descriptions=[["Урон меча","+24%"],["Полный урон эха","Раз в 8 секунд"],["Каждое попадание","+4,5 здоровья"]]
			for i in range(3):
				var p:=c+Vector2((i-1)*320,0)
				medallion(p+Vector2(0,-47),66,[0,3,4][i])
				words(descriptions[i][0],p+Vector2(0,73),23)
				words(descriptions[i][1],p+Vector2(0,108),23,BLUE)
				var cmd:="gift"+str(i)
				button(cmd,game.OPTIONS[i],p+Vector2(0,199),271,true)
				zones[cmd]=Rect2(p-Vector2(145,131),Vector2(290,365))
		"confirm","dead","victory":
			var msg:="Прогресс главы будет сброшен."
			var btn:="Начать заново"
			if page=="dead":
				msg="Возвращение в бой с полным здоровьем"
				btn="Повторить бой"
			elif page=="victory":
				msg="Глава I завершена"
				btn="Пройти ещё раз"
			medallion(c+Vector2(0,-67),53,5 if page=="dead" else 3)
			words(msg,c+Vector2(0,32),22,GOLD)
			button("retry" if page=="dead" else "new",btn,c+Vector2(0,120),360,true)
			button("title","Отмена" if page=="confirm" else "В главное меню",c+Vector2(0,200))

func bar(p:Vector2,w:float,ratio:float):
	draw_rect(Rect2(p-Vector2(2,2),Vector2(w+4,20)),GOLD)
	draw_rect(Rect2(p,Vector2(w,16)),Color("24101b"))
	if ratio>0:
		grad(Rect2(p,Vector2(w*ratio,16)),Color("f94b3a"),Color("921330"),true)
		draw_line(p+Vector2(0,1),p+Vector2(w*ratio,1),Color("ffb088"),1.4)

func controls():
	var p:=Vector2(159,size.y-157) if stick_id==-20 else stick_base
	draw_circle(p,99,Color(INK,.29),true,-1,true)
	draw_circle(p,94,Color(IVORY,.46),false,2,true)
	for n in range(4):gem(p+Vector2.from_angle(n*PI*.5)*94,5,Color(IVORY,.76))
	var knob:=p+stick*69
	draw_circle(knob,39,Color(INK,.58),true,-1,true)
	draw_circle(knob,38,Color(GOLD,.9),false,2,true)
	gem(knob,10,Color(IVORY,.78))
	gem(knob,6,INK)
	for i in range(5):
		p=size-OFFSETS[i]
		var r:float=RADII[i]
		if held.values().has(i):r-=3
		var t:float=game.cooldown[i]
		var ready:bool=t<=0 and not (i==4 and game.potions==0)
		medallion(p,r,i,(BLUE if i==3 else GOLD) if ready else Color("576272"))
		if not ready:
			draw_circle(p,r,Color(INK,.75),true,-1,true)
			if t>0:
				var duration:float=[1,.97,1.38,8 if game.gift==1 else 12,1.6][i]
				draw_arc(p,r,-PI*.5,-PI*.5+TAU*(1-t/duration),42,BLUE,3.6,true)
				words("%.1f"%t if t<2 else str(ceili(t)),p,25)
		if i==4:
			var tag:=p+Vector2(-30,-26)
			draw_circle(tag,16,INK)
			words(str(game.potions),tag,20)
		if not touch:
			var q:=p+Vector2(0,r)
			var w:=77 if i==2 else 34
			draw_rect(Rect2(q-Vector2(w*.5,14),Vector2(w,28)),Color(INK,.95))
			words(SHORTCUTS[i],q,17,IVORY)

func battle():
	if game.red>0:draw_rect(Rect2(Vector2.ZERO,size),Color(.8,0,0,minf(game.red,.23)))
	grad(Rect2(0,0,512,132),Color(INK,.9),Color(INK,0))
	bar(Vector2(114,62),244,clampf(game.hp/game.MAX_HP,0,1))
	medallion(Vector2(75,69),44,5)
	words("Стражница",Vector2(134,36),22,IVORY,BODY,0.0)
	words(str(ceili(maxf(game.hp,0)))+" / 150",Vector2(361,37),18,IVORY,BODY,1.0)
	words(str(game.stage+1)+" / 4    "+game.NAMES[game.stage],Vector2(132,103),20,GOLD,BODY,0.0)
	if game.stage==3 and game.foes.size()>0:
		var boss=game.foes[0]
		grad(Rect2(size.x*.5-220,0,440,96),Color(INK,.71),Color(INK,0),true)
		words("Хранитель",Vector2(size.x*.5,35),31,IVORY,TITLE)
		bar(Vector2(size.x*.5-202,62),404,clampf(float(boss.hp)/boss.maximum,0,1))
		gem(Vector2(size.x*.5,71),6,GOLD)
	menu_icon("pause",Vector2(size.x-64,58))
	menu_icon("sound",Vector2(size.x-143,58))
	if game.notice_time>0:
		var p:=Vector2(size.x*.5,138 if game.stage==3 else 59)
		var w:=BODY.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
		draw_rect(Rect2(p-Vector2(w*.5+24,23),Vector2(w+48,46)),Color(INK,.83))
		words(game.notice,p,22,IVORY)
	controls()

func _draw():
	draw_texture_rect(vignette,Rect2(Vector2.ZERO,size),false)
	zones.clear()
	zone_page=game.page
	if size.x<size.y:
		draw_rect(Rect2(Vector2.ZERO,size),Color(INK,.79))
		medallion(size*.5-Vector2(0,163),93,5)
		words("Поверни экран",size*.5+Vector2(0,49),90,IVORY,TITLE)
		words("Для игры нужен горизонтальный режим",size*.5+Vector2(0,155),41,GOLD)
	elif game.page=="title":title_screen()
	elif game.page=="":battle()
	else:modal(game.page)
