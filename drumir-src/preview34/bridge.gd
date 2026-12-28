extends "res://world.gd"

# A self-contained encounter. The full campaign keeps its own main scene.
var light34:=0
var result34:=""
var tries34:=0
var elapsed34:=0.
var marker34:=false
const LIGHTS34:=["Полдень","Дождь","Сумерки"]
const DETAIL34:=["Ретро","Средняя","Высокая","Ультра"]

func save_game():
	pass

func _ready():
	seed(117)
	save_path="user://bridge34.cfg"
	super()
	draft.job=0
	draft.preset()
	draft.race=0
	draft.dye=0
	build=draft
	town.fresh()
	trail.fresh()
	paths.fresh()
	gear.fresh()
	wild.fresh()
	for service in [life,lands21,politics,saga,stable,locals,residents,crafting,bag,domain,frontier,hunts14,expedition,elements,retinue,realm,relics,tracker,heirs,watch,legacy20,world26]:service.fresh()
	display16.adaptive=false
	display16.shadow_mode=2
	quality=3
	display16.reset()
	hud.touch=true
	reset34()
	print("DEV34_READY ",renderer," ",get_viewport().size)

func reset34():
	seed(117)
	quest_taken=true
	gift=-1
	checkpoint=1
	spawn_stage(1)
	for i in range(foes.size()-1,0,-1):
		foes[i].node.hide()
		foes[i].node.queue_free()
		foes.remove_at(i)
	var f=foes[0]
	f.hp=320
	f.maximum=320
	hero.position=Vector3(0,0,1.25)
	f.node.position=Vector3(0,0,-1.25)
	face=Vector2.UP
	aim(hero,face)
	aim(f.node,Vector2.DOWN)
	camera_target=hero.position
	grace=.4
	panel("bridge34")
	illuminate34()

func illuminate34():
	watch.elapsed=[528.,1008.,248.][light34]-wild.travel_time
	watch.tick(.001)
	bridge28._forecast(0.,true)
	bridge28._follow()
	tune_rendering()
	update_camera(1.)
	hud.queue_redraw()

func step(dt:float):
	super(dt)
	elapsed34+=dt
	if not marker34 and elapsed34>=20.:
		marker34=true
		print("DEV34_20S ",hp," ",alive_count()," ",Performance.get_monitor(Performance.MEMORY_STATIC))
	if page=="dead":
		result34="Страж пал"
		reset34()

func next_stage():
	result34="Мост удержан"
	reset34()

func _process(dt:float):
	super(dt)
	if page=="bridge34":
		hero.pose(dt,"idle",0.)
		foes[0].node.pose(dt,"idle",0.)
		bridge28.update(minf(dt,.05))

func command(cmd:String,skill_axis:=Vector2.ZERO):
	match cmd:
		"fight34":
			if page!="bridge34":return
			tries34+=1
			elapsed34=0.
			marker34=false
			panel("")
			sound.play("signal")
			print("DEV34_FIGHT ",tries34," ",light34," ",detail_quality())
		"sky34":
			light34=(light34+1)%3
			illuminate34()
		"grade34":
			quality=(quality+3)%4
			display16.reset()
			illuminate34()
		"title","quit","restart","retry","new","profiles","home","pause":
			result34=""
			reset34()
		_:
			if page!="bridge34":super(cmd,skill_axis)

func draw_bridge34(h):
	var w:float=h.size.x
	var y:float=h.size.y
	h.grad(Rect2(0,0,w,168),Color("041117ed"),Color("04111700"),true)
	h.words("Д Р У М И Р    /    0.34   DEV1",Vector2(44,43),18,h.GOLD,h.BODY,0.)
	h.words("Переправа" if result34=="" else result34,Vector2(42,103),48,h.IVORY,h.TITLE,0.)
	h.button("sky34",LIGHTS34[light34],Vector2(w-330,61),198.,false,62.)
	h.button("grade34",DETAIL34[quality],Vector2(w-126,61),182.,false,62.)
	h.grad(Rect2(0,y-185,w,185),Color("04111700"),Color("041117f6"),true)
	h.words("Подними щит перед ударом. Ответь мечом.",Vector2(44,y-72),25,h.IVORY,h.BODY,0.)
	h.words("Пауза вернёт к выбору условий боя",Vector2(44,y-34),20,h.GOLD,h.BODY,0.)
	h.button("fight34","Вступить в бой" if tries34==0 else "Ещё один бой",Vector2(w-205,y-71),328.,true,79.)
