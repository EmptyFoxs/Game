extends RefCounted
# Render the actual hero and vehicle once per change. No second camera
# or viewport survives when the player returns to the world.
const Actor=preload("res://actors/actor.gd")
const PALE:=Color("d4c7b5")
const AQUA:=Color("8eeadf")
const RED:=Color("ffb096")
var view:SubViewport
var camera:Camera3D
var pivot:=Vector3.ZERO
var angle:=0.

func close():
	if is_instance_valid(view):view.queue_free()
	view=null
	camera=null

func _light(rot:Vector3,energy:float,color:Color):
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.rotation=rot
	sun.light_energy=energy
	sun.light_color=color

func show_item(s):
	close()
	if DisplayServer.get_name()=="headless":return
	var id:int=s.selected
	var rank:=maxi(0,s.levels[id])
	view=SubViewport.new()
	view.size=Vector2i(774,543)
	view.msaa_3d=Viewport.MSAA_2X
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	s.g.add_child(view)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f7f4ff")
	env.ambient_light_energy=.75
	view.world_3d.environment=env
	_light(Vector3(-.72,2.4,0),1.6,Color("ffeac0"))
	_light(Vector3(-.43,-1.,0),1.65,Color("89c6ff"))
	_light(Vector3(-.42,-2.,0),.7,Color("eaf7ff"))
	camera=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var stand:=Node3D.new()
	view.add_child(stand)
	var actor=Actor.new()
	view.add_child(actor)
	actor.setup(Actor.PROFESSIONS[s.g.build.job])
	actor.outfit(s.g.build.race,s.g.build.job,s.g.build.dye)
	s.g.gear._models.dress(actor,s.g.gear.worn)
	actor.pose(.016,"idle",0)
	if id>=3:
		var ship=s.Ship.new()
		ship.build(stand,id-3,rank)
		actor.sit(0.,Transform3D(Basis.IDENTITY,ship.SEAT),false)
	elif id>0:
		var beast=s.Beast.new()
		beast.build(stand,id,rank)
		actor.sit(0.,beast.motion(0.,0.),true)
	angle=.56 if id==0 else (1.14 if id<3 else (1.96 if id==3 else 2.18))
	pivot=Vector3(0,[1.15,1.37,1.45,.76,1.1,1.16][id],-.12)
	camera.size=[2.92,3.38,3.48,3.49,4.43,5.35][id]
	_look()

func rotate():
	if is_instance_valid(camera):
		angle+=PI*.25
		_look()

func _look():
	camera.position=pivot+Vector3(sin(angle)*6.,2.52 if pivot.y<1.3 else 1.18,-cos(angle)*6.)
	camera.look_at(pivot)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func _box(h,b:Rect2):
	h.grad(b,Color("1c2127"),Color("191518"),true)
	h.draw_leather(b)
	h.rim(b,8,h.BRASS,Color("57432f"))

func draw(h,s):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("070811ed"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	var id:int=s.selected
	var water:=id>=3
	h.words("Транспорт",o+Vector2(8,38),48,h.IVORY,h.TITLE,0)
	h.button("stable_land","Конюшня",o+Vector2(475,38),246,not water,58)
	h.button("stable_water","Верфь",o+Vector2(740,38),246,water,58)
	h.words("Серебро   %d"%s.g.town.data.silver,o+Vector2(1206,38),24,h.GOLD,h.BODY,1.)
	var items:=[3,4,5] if water else [1,2,0]
	for k in 3:
		var i:int=items[k]
		var b:=Rect2(o+Vector2(0,93+k*171),Vector2(292,157))
		h.zones["stable_%d"%i]=b
		_box(h,b)
		if i==id:
			h.grad(b.grow(-4),Color("4a3724"),Color("2a201c"),true)
			h.rim(b,8,h.HIGHLIGHT,h.BRASS)
		h.words(s.NAMES[i],b.position+Vector2(22,41),31,h.IVORY,h.TITLE,0)
		var status:="Выбрано" if s.equipped(i) else "В наличии"
		if s.levels[i]<0:status="%d серебра"%s.COST[i]
		elif i==0 and not s.equipped(i):status="Спешиться"
		var tint:Color=AQUA if s.equipped(i) else h.GOLD
		h.words(status,b.position+Vector2(24,87),20,tint,h.BODY,0)
		if s.equipped(i):h.gem(b.position+Vector2(253,87),7,tint)
		var pace:="Обычный шаг" if i==0 else "Скорость +%d%%"%s.bonus(i)
		h.words(pace,b.position+Vector2(24,120),19,PALE,h.BODY,0)
	var pic:=Rect2(o+Vector2(308,93),Vector2(516,499))
	_box(h,pic)
	var center:=pic.get_center()
	h.words(s.NAMES[id],center+Vector2(0,-201),36,h.HIGHLIGHT,h.TITLE)
	for n in range(10,0,-1):
		h.draw_circle(center,n*19.,Color(.28,.65,.82,.022))
	if is_instance_valid(view):h.draw_texture_rect(view.get_texture(),Rect2(center-Vector2(258,175),Vector2(516,362)),false)
	h.button("stable_rotate","Повернуть",center+Vector2(-133,209),194,false,54)
	h.button("stable_pace","Темп · "+s.MODES[s.pace_mode],center+Vector2(107,209),256,false,54)
	var b:=Rect2(o+Vector2(840,93),Vector2(376,499))
	_box(h,b)
	var x:=b.position+Vector2(188,0)
	var rank:int=s.levels[id]
	var pace:int=s.bonus(id)
	h.words("По воде" if water else "По суше",x+Vector2(0,42),33,h.IVORY,h.TITLE)
	h.words("Скорость   +%d%%"%pace,x+Vector2(0,91),22,AQUA)
	if s.BURST[id]>0:
		h.words("Разгон за %d м   +%d%%"%[22 if water else 14,pace+s.BURST[id]],x+Vector2(0,125),18,PALE)
	h.draw_line(x+Vector2(-158,158),x+Vector2(158,158),h.BRASS)
	if id==0:
		h.words("Спешиться",x+Vector2(0,218),30,h.GOLD,h.TITLE)
		h.words("Скакун вернётся в конюшню.",x+Vector2(0,272),19,PALE)
	elif rank<0:
		h.words("Покупка",x+Vector2(0,209),30,h.GOLD,h.TITLE)
		h.words("Цена   %d серебра"%s.COST[id],x+Vector2(0,264),22,h.IVORY)
		h.words("Базовая оснастка в комплекте",x+Vector2(0,307),18,PALE)
	else:
		h.words("Оснастка   %d / 2"%rank,x+Vector2(0,194),28,h.GOLD,h.TITLE)
		if rank<2:
			var material:int=s.PARTS[id][rank]
			var stock:int=s.g.gear.materials[material]
			var cost:=3+rank*2
			h.words(s.GEAR[int(water)][rank]+"   +7%",x+Vector2(0,246),21,h.IVORY)
			h.words("%s   %d / %d"%[s.g.gear.MATERIALS[material],stock,cost],x+Vector2(0,286),20,AQUA if stock>=cost else RED)
			h.button("stable_upgrade","Улучшить",x+Vector2(0,351),308,false,60)
		else:
			h.words("Все улучшения установлены",x+Vector2(0,265),20,AQUA)
	if s.equipped(id):
		h.words("Выбрано",x+Vector2(0,437),31,AQUA,h.TITLE)
	else:
		var action:="Купить" if rank<0 else ("Спешиться" if id==0 else "Выбрать")
		h.button("stable_use",action,x+Vector2(0,436),308,true,66)
	var tip:="Выйди в море с любого берега. Судно появится само." if water else "В открытом мире скакун ждёт тебя вне боя. В городе ты идёшь пешком."
	var col:=PALE
	if s.notice!="":
		tip=s.notice
		col=RED if s.error else AQUA
	h.words(tip,o+Vector2(7,637),21,col,h.BODY,0.)
	h.button("stable_back","Назад",o+Vector2(1106,637),216,false,62)
