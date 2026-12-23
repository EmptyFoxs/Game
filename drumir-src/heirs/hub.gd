extends "res://domain/panel.gd"

# The order matches appended journal IDs. Saved numbers before this
# release still mean exactly the same quests.
const MODULES=["souls17","estate17","events17","repute17","guild17","trials17","evolve17"]
const NAMES=["Камни Душ","Владение","Гонцы дозора","Репутация","Редкие ремёсла","Испытания класса","Эволюция умений"]
const HUES=["8fdac7","e7be82","fa9973","95cbee","d5b6fe","ffca7f","b5db8e"]
var g
var previous:=""
var services:={}

func setup(world):
	g=world
	for k in MODULES:
		services[k]=g.get(k)
		services[k].setup(world)

func fresh():
	previous=""
	for s in services.values():s.fresh()

func read_save(cfg):
	for key in MODULES:
		if key!="guild17":services[key].read_save(cfg)

func write(cfg):
	for s in services.values():s.write(cfg)

func handles(page:String)->bool:return page=="heirs" or page in MODULES

func objective(id:int)->Dictionary:
	if id==g.tracker.Pin.FORGE17:return g.gear.temper.objective(g.gear)
	var key:String=MODULES[id-g.tracker.Pin.SOULS17]
	return services[key].objective()

func pin(key:String,show:=true):
	if key not in services:return
	var t=g.tracker
	t._select(t.Pin.SOULS17+MODULES.find(key))
	t._pin()
	if show:t.open()

func open_id(id:int):
	if id==g.tracker.Pin.FORGE17:
		g.gear.temper.from_log(g.gear)
		return
	previous="tracker"
	_show(MODULES[id-g.tracker.Pin.SOULS17])

func _show(key:String):
	if key in services and services[key].has_method("open"):services[key].open()
	g.panel(key)

func back():
	if g.page=="heirs":g.panel(previous)
	else:g.panel("heirs")

func command(cmd:String)->bool:
	if g.arena14.active:return false
	if cmd=="heirs_back" and g.page=="heirs":
		back()
		return true
	if cmd=="heirs_log" and g.page=="heirs":
		g.tracker.open()
		return true
	if cmd=="heirs" or cmd in MODULES:
		if not g.has_save or g.hp<=0:return true
		if not handles(g.page):previous=g.page
		_show(cmd)
		return true
	if g.page in services and cmd.begins_with(g.page+":"):
		if cmd.ends_with(":pin"):pin(g.page)
		else:services[g.page].act(cmd)
		g.hud.zones.clear()
		g.hud.queue_redraw()
		return true
	return false

func render(h):
	if g.page!="heirs":
		if g.page=="guild17":g.guild17.render(h)
		else:services[g.page].draw(h)
		return
	var o:Vector2=((h.size-Vector2(1176,662))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("162932"),Color("081015"),true)
	h.draw_texture_rect(h.leather,Rect2(Vector2.ZERO,h.size),true,Color(.58,.73,.74,.11))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Наследие Друмира",o+Vector2(6,36),48,h.IVORY,h.TITLE,0.)
	_fit(h,g.paths.title()+"    ·    "+g.town.progress_title(),o.x+1170,o.y+39,500,h.GOLD,h.BODY,23,1.)
	_bar(h,o+Vector2(10,78),1156)
	for i in 8:
		var row:=i>>1
		var p:Vector2=o+Vector2((i%2)*598,96+row*120)
		var b:=Rect2(p,Vector2(578,106))
		var tint:Color=Color(HUES[i]) if i<7 else h.IVORY
		var title:String=NAMES[i] if i<7 else "Журнал заданий"
		var key:String=MODULES[i] if i<7 else "heirs_log"
		var brief:String=services[key].summary() if i<7 else "Выбор цели и маршрут на карте"
		h.zones[key]=b
		_box(h,b,tint)
		var center:=p+Vector2(62,53)
		g.atlas15.seal(h,center,[2,3,4,0,5,4,1,0][i],tint)
		_fit(h,title,p.x+125,p.y+33,405,h.IVORY,h.TITLE,32,0.)
		_fit(h,brief,p.x+125,p.y+73,407,tint,h.BODY,20,0.)
		h.words("›",p+Vector2(549,51),37,tint)
	h.button("heirs_back","Назад",o+Vector2(125,622),250,false,65)
	h.button("legacy20","Наследие героя",o+Vector2(963,622),424,true,65)
	_fit(h,"Спутники, классы, Тень и оружие",o.x+505,o.y+622,442,PALE,h.BODY,20)
