extends RefCounted

# Authoritative ground coordinates for routes, touch markers and local map.
const SPOTS = {"guard": Vector2(20,-2), "merchant": Vector2(8,8), "smith": Vector2(-10,7),
	"priest":Vector2(0,-12), "gravekeeper":Vector2(-13,-12), "herald": Vector2(3,-3), "gate":Vector2(23,0)}
const LABELS = {"guard":"Страж", "merchant":"Торговка", "smith":"Кузнец", "priest":"Жрица",
	"gravekeeper":"Смотритель", "herald":"Глашатай", "gate":"Восточные ворота"}
const PLACES = {"guard":"Дозор", "merchant":"Рынок", "smith":"Кузница", "priest":"Храм",
	"gravekeeper":"Кладбище", "herald":"Площадь", "gate":"Ворота"}
const START = Vector2(17,0)
const SCALE = 2.
const BASE = Vector2(-24,-21)
const DEFAULTS = {"silver":12,"weapon":0,"armor":0,"bag":0,"courier":0,"patrol":0,
	"prayer":0,"souls":0,"oath":0,"xp":0,"runs":0,"wins":0}
var g
var root
var grid := AStarGrid2D.new()
var npcs := {}
var walkers := []
var route := PackedVector2Array()
var target := ""
var speaker := ""
var reply := ""
var last_home := false
var last_position := START
var data := DEFAULTS.duplicate()
var autosave := 0.

func read_save(cfg:ConfigFile):
	last_home = cfg.get_value("city","home",false)
	last_position = cfg.get_value("city","position",START)
	for key in DEFAULTS:
		data[key] = maxi(0,int(cfg.get_value("city",key,DEFAULTS[key])))

func write(cfg:ConfigFile):
	cfg.set_value("city","home",last_home)
	cfg.set_value("city","position",last_position)
	for key in data:cfg.set_value("city",key,data[key])

func fresh():
	data=DEFAULTS.duplicate()
	last_position=START
	last_home=true

func level()->int:
	return mini(10,1+floori(data.xp/100.))

func apply_bonus():
	g.weapon_bonus=.12*data.weapon+.04*(level()-1)
	g.armor_bonus=.09*data.armor+.04*data.prayer

func award_wave():
	var bit:int=1<<g.stage
	if data.wins & bit:return
	var before:=level()
	data.wins|=bit
	data.silver+=[7,11,14,24][g.stage]
	data.xp+=[48,56,68,110][g.stage]
	if g.stage==1 or g.stage==2:data.souls+=1
	if g.stage==3:
		data.patrol=2
		data.runs+=1
		last_home=true
		last_position=START
	apply_bonus()
	var raised:=level()-before
	g.max_hp+=8*raised
	g.max_mana+=4*raised
	g.hp=minf(g.max_hp,g.hp+8*raised)
	g.mana=minf(g.max_mana,g.mana+4*raised)
	g.sound.play("loot")
	g.save_game()

func set_area(city:bool):
	route.clear()
	target=""
	speaker=""
	reply=""
	autosave=0.
	if city and not is_instance_valid(root):
		root=load("res://city/city.gd").new()
		g.add_child(root)
		setup_streets()
	if is_instance_valid(root):
		root.visible=city
		root.process_mode=Node.PROCESS_MODE_PAUSABLE if city else Node.PROCESS_MODE_DISABLED
	if city:
		if not can_stand(last_position,.36):last_position=START
		root.set_focus(last_position)

func can_stand(p:Vector2,r:float)->bool:
	if absf(p.x)>24.-r or absf(p.y)>21.-r:return false
	for rect in root.solids:
		if rect.grow(r).has_point(p):return false
	for key in npcs:
		if p.distance_squared_to(SPOTS[key])<pow(.26+r,2):return false
	return true

func slide(p:Vector2,delta:Vector2,r:float)->Vector2:
	for _i in ceili(delta.length()/.12):
		var by:=delta/maxi(1,ceili(delta.length()/.12))
		if can_stand(p+Vector2(by.x,0),r):p.x+=by.x
		if can_stand(p+Vector2(0,by.y),r):p.y+=by.y
	return p

func clear(a:Vector2,b:Vector2,r:float)->bool:
	var n:=maxi(1,ceili(a.distance_to(b)/.17))
	for i in range(1,n+1):
		if not can_stand(a.lerp(b,float(i)/n),r):return false
	return true

func spawn_npc(role:String,p:Vector2):
	var npc=load("res://folk/npc.gd").new()
	root.add_child(npc)
	npc.setup(role)
	npc.position=g.floor_pos(p)
	var contact:=MeshInstance3D.new()
	contact.mesh=g.shadow_mesh
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.position=Vector3.UP*.054
	npc.add_child(contact)
	npc.rotation.y=atan2(-p.x,-p.y)
	return npc

func setup_streets():
	for key in SPOTS:
		if key!="gate":npcs[key]=spawn_npc(key,SPOTS[key])
	grid.region=Rect2i(0,0,97,85)
	grid.cell_size=Vector2.ONE/SCALE
	grid.offset=BASE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in grid.region.size.y:
		for x in grid.region.size.x:
			var id:=Vector2i(x,y)
			grid.set_point_solid(id,not can_stand(grid.get_point_position(id),.42))
	for pair in [["guard","herald"],["merchant","smith"],["gravekeeper","priest"],["herald","merchant"]]:
		var path:=path_between(SPOTS[pair[0]],SPOTS[pair[1]])
		if path.size()<2:continue
		var walker=spawn_npc("citizen",path[0])
		walkers.append({"node":walker,"points":path,"i":1,"wait":walkers.size()*.8,"speed":1.02+.12*walkers.size()})

func tick_citizens(dt:float,p:Vector2):
	for key in npcs:
		var d:Vector2=p-SPOTS[key]
		if d.length()<3.2:npcs[key].rotation.y=lerp_angle(npcs[key].rotation.y,atan2(d.x,d.y),dt*6)
	for w in walkers:
		var unit=w.node
		var at:Vector2=g.xz(unit.position)
		w.wait-=dt
		if w.wait>0:continue
		var next:Vector2=w.points[w.i]
		var vec:=at.direction_to(next)
		var walk:=at.move_toward(next,dt*w.speed)
		if walk.distance_to(p)<.77 and at.distance_to(p)>walk.distance_to(p):
			unit.walking(false)
			continue
		unit.walking(true)
		unit.position=g.floor_pos(walk)
		unit.rotation.y=lerp_angle(unit.rotation.y,atan2(vec.x,vec.y),dt*9)
		if walk.distance_squared_to(next)<.0001:
			w.i+=1
			if w.i>=w.points.size():
				w.points.reverse()
				w.i=1
				w.wait=2.6
				unit.walking(false)

func node_at(p:Vector2,from_player:bool)->Vector2i:
	var cell:=Vector2i(((p-BASE)*SCALE).round())
	var found:=Vector2i(-1,-1)
	var best:=INF
	for r in range(0,7):
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				if maxi(absi(x),absi(y))!=r:continue
				var cand:=cell+Vector2i(x,y)
				if not grid.is_in_boundsv(cand) or grid.is_point_solid(cand):continue
				var at:=grid.get_point_position(cand)
				if at.distance_squared_to(p)<best and (not from_player or clear(p,at,.345)):
					found=cand
					best=at.distance_squared_to(p)
		if best<INF:return found
	return found

func path_between(a:Vector2,b:Vector2,player:=false)->PackedVector2Array:
	var start:=node_at(a,player)
	var end:=node_at(b,false)
	if start.x<0 or end.x<0:return PackedVector2Array()
	var raw:=grid.get_point_path(start,end)
	if raw.is_empty():return raw
	# String-pull only across collision-free pavement. No corner cutting.
	var out:=PackedVector2Array([raw[0]])
	var i:=0
	while i<raw.size()-1:
		var j:=raw.size()-1
		while j>i+1 and not clear(raw[i],raw[j],.39):j-=1
		out.append(raw[j])
		i=j
	return out

func nearest()->String:
	var at:Vector2=g.xz(g.hero.position)
	var best:=1.92
	var found:=""
	for key in SPOTS:
		var d:float=at.distance_to(SPOTS[key])
		if d<best:
			best=d
			found=key
	return found

func objective()->String:
	if data.patrol==0:return "guard"
	if data.patrol==2:return "herald"
	if data.courier==1:return "smith"
	if data.courier==2:return "priest"
	if data.courier==3:return "merchant"
	if data.souls>0 and data.oath==0:return "gravekeeper"
	if data.runs>0 and data.courier==0:return "merchant"
	return "gate"

func mission()->String:
	match objective():
		"guard":return "Расспросить стража"
		"herald":return "Получить награду"
		"smith":return "Отнести сломанную печать"
		"priest":return "Освятить печать в храме"
		"merchant":return "Вернуться на рынок" if data.courier else "Узнать о заказе"
		"gravekeeper":return "Показать Камень Душ"
	return "Выйти на охоту" if data.patrol==3 else "К старой ели"

func stop():
	route.clear()
	target=""

func visit(key:String,where:=Vector2.ZERO):
	if not g.in_city:return
	g.panel("")
	stop()
	if key!="" and not SPOTS.has(key):return
	var p:Vector2=g.xz(g.hero.position)
	var goal:Vector2=SPOTS[key] if key!="" else where
	if key!="" and p.distance_to(goal)<1.86:
		talk(key)
		return
	route=path_between(p,goal,true)
	if route.is_empty():
		g.note("Здесь нет прохода")
		return
	target=key
	if key!="" and route[-1].distance_to(goal)>1.85:
		stop()
		g.note("Подойди с другой стороны")

func tap(at:Vector2):
	for key in npcs:
		if g.camera.unproject_position(npcs[key].position+Vector3.UP).distance_to(at)<48:
			visit(key)
			return
	var f:Vector2=g.ground(at)
	if f.distance_to(SPOTS.gate)<2.2:visit("gate")
	else:visit("",f)

func tick(dt:float):
	var p:Vector2=g.xz(g.hero.position)
	var travel:Vector2=g.move_dir
	if travel.length_squared()>.00001:stop()
	if not route.is_empty():
		while not route.is_empty() and route[0].distance_to(p)<.06:route.remove_at(0)
		if target!="" and p.distance_to(SPOTS[target])<=1.46:
			talk(target)
			return
		if route.is_empty():
			if target!="" and p.distance_to(SPOTS[target])<1.86:talk(target)
			else:stop()
			return
		travel=p.direction_to(route[0])
	var speed:float=5.1*g.build.pace()
	var delta:=travel.limit_length(1.)*dt*speed
	if not route.is_empty():delta=delta.limit_length(p.distance_to(route[0]))
	var end:=slide(p,delta,.345)
	g.state="idle"
	if end.distance_squared_to(p)>.0000001:
		g.state="run"
		g.face=p.direction_to(end)
		g.hero.rotation.y=lerp_angle(g.hero.rotation.y,atan2(-g.face.x,-g.face.y),minf(1,dt*19))
		g.hero.position=g.floor_pos(end)
	elif not route.is_empty():
		stop()
		g.note("Путь перекрыт")
	g.hero.pose(dt,g.state,0)
	if g.hero.stepped and g.state=="run":g.sound.play("step")
	root.set_focus(end)
	tick_citizens(dt,end)
	autosave+=dt
	if autosave>4. and end.distance_squared_to(last_position)>.2:
		autosave=0.
		last_position=end
		g.save_game()

func talk(key:String):
	if not SPOTS.has(key) or g.xz(g.hero.position).distance_to(SPOTS[key])>1.92:return
	stop()
	speaker=key
	reply=""
	g.face=g.xz(g.hero.position).direction_to(SPOTS[key])
	g.aim(g.hero,g.face)
	g.hero.pose(.15,"idle",0)
	if npcs.has(key):npcs[key].rotation.y=atan2(-g.face.x,-g.face.y)
	g.sound.play("reply")
	g.panel("talk")

func weapon()->String:
	return ["Меч","Посох","Рапира"][g.build.job]

# Each dialogue defines only the transactions that are currently legal.
func choices()->Dictionary:
	var actions:=[]
	var text:=[]
	match speaker:
		"guard","gate":
			if data.patrol==2:
				text=["Город уже знает, кто вернул шахтёров.","Глашатай у фонтана вручит тебе награду."]
				actions.append(["herald","К глашатаю"])
			else:
				if data.patrol==3:
					text=["Путь открыт. У частокола снова видели гнолов.","За стенами начнётся новая вылазка."]
				elif g.checkpoint>0:
					text=["Наши разведчики удерживают рубеж.","Возвращайся к отряду, когда будешь готов."]
				else:
					text=["Шахтёры не вернулись со смены. Гнолы утащили их под холм.","За воротами отыщи старую ель. Там ждёт отшельник."]
				actions.append(["leave","За ворота"])
				if data.patrol==0:actions.append(["accept","Взять задание"])
				else:actions.append(["merchant","На рынок"])
		"merchant":
			text=["Под той елью, говорят, сам воздух лечит.","Мои заказы идут через кузницу и храм."]
			if data.courier==0:
				text=["Треснула печать на тюке с лечебными травами.","Снесёшь её кузнецу за фонтаном? Отдам 18 серебра."]
				actions.append(["seal","Взять печать"])
			elif data.courier==1:actions.append(["smith","В кузницу"])
			elif data.courier==2:actions.append(["priest","К жрице"])
			elif data.courier==3:actions.append(["deliver","Сдать печать"])
			if data.bag<2:actions.append(["bag","Пояс +1   ·   8 с."])
			else:text[1]="На поясе уже пять мест для зелий. Больше не унесёшь."
		"smith":
			text=["Каждая закалка оружия добавит 12% к урону.","Новый слой брони поглотит ещё 9% урона."]
			if data.courier==1:
				text=["Знакомое клеймо. В пазах ещё видна храмовая эмаль.","Я спаяю края, а жрица на севере вернёт печати силу."]
				actions.append(["mend","Починить"])
			else:
				if data.weapon<3:actions.append(["weapon",weapon()+" +1   ·   %d с."%price("weapon")])
				if data.armor<3:actions.append(["armor","Броня +1   ·   %d с."%price("armor")])
				if actions.is_empty():text=["Лучшей стали во всём городе не найти.","Береги оружие, "+g.build.hero_name+"."]
		"priest":
			text=["В храме зажигают свечи за тех, кто ушёл за стены.","Моё благословение снизит входящий урон на 4%."]
			if data.courier==2:actions.append(["bless","Освятить печать"])
			if not data.prayer:actions.append(["prayer","Помолиться"])
			else:text[1]="Благословение храма по-прежнему хранит тебя."
		"gravekeeper":
			if data.oath:text=["Твой камень лежит под корнями старого тиса.","Если ранят, каждое попадание вернёт часть жизни."]
			elif data.souls:
				text=["Я вижу, ты принёс Камень Душ. Не показывай его страже.","Оставь один здесь. Научу тебя Поглощению."]
				actions.append(["oath","Отдать камень"])
			else:text=["На карте не отмечают тех, кто служит Тьме.","Добудь Камень Душ на тропе к частоколу. Тогда поговорим."]
		"herald":
			if data.patrol==2:
				text=["Все семеро вернулись! В ратуше уже выбили их имена.","Это тебе от города. Сорок монет и признание гильдии."]
				actions.append(["reward","Забрать награду"])
			elif data.patrol==3:
				text=["Теперь твоё имя знают на площади и в порту.","На севере есть смотритель, которому нужны Камни Душ."]
				actions.append(["gravekeeper","К смотрителю"])
			else:
				text=["Ясный город стоит у самой границы с Тёмными Землями.","Восточный дозор ищет смельчаков, готовых выйти за стены."]
				actions.append(["guard","К стражу"])
	return {"text":text,"actions":actions}

func price(key:String)->int:
	return 8 if key=="bag" else 10+10*data[key]

func transact(cmd:String):
	if not g.in_city or g.page!="talk":return
	var valid:=false
	for a in choices().actions:
		if a[0]==cmd:valid=true
	if not valid:return
	if SPOTS.has(cmd):
		visit(cmd)
		return
	match cmd:
		"leave":
			if speaker!="gate":
				visit("gate")
				return
			if data.patrol==3:
				data.wins=0
				g.checkpoint=0
				g.saved_gift=-1
				g.quest_taken=false
			data.patrol=1
			last_home=false
			last_position=START
			g.gift=g.saved_gift
			g.spawn_stage(g.checkpoint)
			g.panel("")
			g.update_camera(1)
			g.grace=1.5
			g.note("Старая ель   ·   Лес у Ясного города" if g.checkpoint==0 else "Возвращение к отряду")
			g.save_game()
			return
		"accept":
			data.patrol=1
			reply="Задание принято. У ворот начинается лесная тропа."
		"seal":
			data.courier=1
			reply="Сломанная печать в сумке. Отнеси её в кузницу."
		"mend":
			data.courier=2
			reply="Печать цела. Теперь в храм на севере."
		"bless":
			data.courier=3
			reply="Печать освящена. Верни её торговке."
		"deliver":
			data.courier=4
			data.silver+=18
			data.xp+=50
			reply="Поставка спасена. Получено 18 серебра и 50 опыта."
		"prayer":
			data.prayer=1
			reply="Получено благословение храма."
		"oath":
			data.oath=1
			data.souls-=1
			data.xp+=35
			reply="Открыто Поглощение. Каждое попадание вернёт 3 здоровья."
		"reward":
			data.patrol=3
			data.silver+=40
			data.xp+=100
			reply="Получено 40 серебра и 100 опыта. У ворот новая вылазка."
		"weapon","armor","bag":
			if data.silver<price(cmd):
				reply="Не хватает серебра. Загляни после охоты."
				return
			data.silver-=price(cmd)
			data[cmd]+=1
			reply="Улучшение экипировано. Осталось %d серебра."%data.silver
			g.potions=3+data.bag
	g.sound.play("loot")
	apply_bonus()
	g.save_game()

func go_home():
	last_position=START
	last_home=true
	g.spawn_stage(g.checkpoint,true)
	g.panel("")
	g.update_camera(1.)
	g.save_game()
	g.note("Ясный город   ·   Восточные ворота")

func command(cmd:String)->bool:
	if cmd=="home" and g.page in ["victory","pause","dead"]:
		go_home()
	elif cmd=="journal" and g.in_city:
		g.panel("journal")
	elif cmd=="atlas":
		g.panel("atlas")
	elif cmd=="guide" and g.in_city:visit(objective())
	elif cmd.begins_with("approach_") and g.in_city:visit(cmd.substr(9))
	elif cmd.begins_with("go_") and g.in_city:visit(cmd.substr(3))
	elif cmd.begins_with("buy_"):transact(cmd.substr(4))
	else:return false
	return true
