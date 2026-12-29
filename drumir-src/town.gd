extends RefCounted

# Authoritative ground coordinates for routes, touch markers and local map.
const SPOTS = {"guard": Vector2(20,-2), "merchant": Vector2(8,8), "smith": Vector2(-10,7),
	"priest":Vector2(0,-12), "gravekeeper":Vector2(-13,-12), "herald": Vector2(3,-3), "gate":Vector2(23,0)}
const LABELS = {"guard":"Страж", "merchant":"Мирра · торговка", "smith":"Кузнец", "priest":"Жрица",
	"gravekeeper":"Смотритель", "herald":"Глашатай", "gate":"Восточные ворота"}
const PLACES = {"guard":"Дозор", "merchant":"Рынок", "smith":"Кузница", "priest":"Храм",
	"gravekeeper":"Кладбище", "herald":"Площадь", "gate":"Ворота"}
const CityReturns=preload("res://city/returns23.gd")
const Growth=preload("res://progression/growth.gd")
const GrowthPage=preload("res://progression/panel.gd")
const START = Vector2(17,0)
const SCALE = 2.
const BASE = Vector2(-24,-21)
const Herbs=preload("res://city/herbs34.gd")
var charter=preload("res://name27/charter34.gd").new()
var hand34:=""
const DEFAULTS = {"die34":1,"braid34":0,"witness34":0,"silver":12,"weapon":0,"armor":0,"bag":0,"courier":0,"patrol":0,
	"gate33":0,"prayer":0,"souls":0,"oath":0,"xp":0,"legacy_xp":0,"legacy_part":0,"runs":0,"wins":0}
var g
var root
var grid := AStarGrid2D.new()
var npcs := {}
var walkers := []
var route := PackedVector2Array()
var target := ""
var speaker := ""
var reply := ""
var hearing=preload("res://listen33/gate.gd").new()
var smith_order:=""
var last_home := false
var last_position := START
var data := DEFAULTS.duplicate()
var autosave := 0.

func read_save(cfg:ConfigFile):
	last_home = cfg.get_value("city","home",false)
	last_position = cfg.get_value("city","position",START)
	for key in DEFAULTS:
		data[key] = maxi(0,int(cfg.get_value("city",key,DEFAULTS[key])))

	data.die34=clampi(data.die34,1,3)
	data.witness34=mini(data.witness34,1)
	data.braid34=mini(data.braid34,2)
	data.gate33=clampi(data.gate33,0,7)
	if int(cfg.get_value("city","growth",0))<Growth.EDITION:
		data.legacy_xp=maxi(0,data.xp-Growth.PREVIOUS_TOP)
		data.legacy_part=0
		data.xp=Growth.migrate(data.xp)
	else:data.legacy_part=clampi(data.legacy_part,0,3)

func write(cfg:ConfigFile):
	cfg.set_value("city","growth",Growth.EDITION)
	cfg.set_value("city","home",last_home)
	cfg.set_value("city","position",last_position)
	for key in data:cfg.set_value("city",key,data[key])

func fresh():
	data=DEFAULTS.duplicate()
	last_position=START
	last_home=true

var _xp_cache:=-1
var _lv_cache:=1
func level()->int:
	if data.xp!=_xp_cache:
		_xp_cache=data.xp
		_lv_cache=Growth.level(data.xp)
	return _lv_cache

func mastery()->int:return Growth.mastery(data.xp)
func combat_rank()->float:return Growth.rank(level())
func progress_title()->String:return "Мастер %d"%mastery() if mastery()>0 else "Ур. %d"%level()
func progress()->int:
	return data.xp-Growth.threshold(level())-mastery()*Growth.MASTER_COST
func span()->int:
	if level()==Growth.LIMIT:return Growth.MASTER_COST
	return Growth.threshold(level()+1)-Growth.threshold(level())
func xp_ratio()->float:return 1. if mastery()==Growth.MASTERY else clampf(progress()/float(span()),0.,1.)
func xp_label()->String:
	return "%d / %d"%[span() if mastery()==Growth.MASTERY else progress(),span()]
func draw_growth(h):GrowthPage.draw(self,h)

func earn(amount:int):
	if amount<=0:return
	if data.legacy_xp>0:
		var combined:int=amount+data.legacy_part
		var bonus:=mini(data.legacy_xp,combined>>2)
		data.legacy_part=combined%4
		data.legacy_xp-=bonus
		amount+=bonus
	data.xp+=amount

func bonus_health()->int:
	return roundi(8.*combat_rank())+12*int(level()>=10)+24*int(level()>=50)+36*int(level()>=90)+5*mastery()
func bonus_mana()->int:
	return roundi(4.*combat_rank())+8*int(level()>=20)+16*int(level()>=60)+2*mastery()
func bonus_power()->float:
	return .062*combat_rank()+.04*int(level()>=30)+.06*int(level()>=70)+.10*int(level()>=100)
func bonus_armor()->float:
	return .02*int(level()>=40)+.03*int(level()>=80)+.02*int(level()>=100)

func apply_bonus():
	g.weapon_bonus=g.life.power()+.12*data.weapon+bonus_power()+g.gear.power()+g.wild.trade.power()
	g.armor_bonus=g.life.armor()+.09*data.armor+.04*data.prayer+bonus_armor()+g.gear.armor()

func award_wave():
	var bit:int=1<<g.stage
	if data.wins & bit:return
	var life_before:=bonus_health()
	var mana_before:=bonus_mana()
	data.wins|=bit
	data.silver+=[7,11,14,24][g.stage]
	earn([48,56,68,110][g.stage])
	if g.stage==1 or g.stage==2:data.souls+=1
	if g.stage==3:
		data.patrol=2
		data.runs+=1
		last_home=true
		last_position=START
	apply_bonus()
	var hp_delta:=bonus_health()-life_before
	var mana_delta:=bonus_mana()-mana_before
	g.max_hp+=hp_delta
	g.max_mana+=mana_delta
	g.hp=minf(g.max_hp,g.hp+hp_delta)
	g.mana=minf(g.max_mana,g.mana+mana_delta)
	g.sound.play("loot")
	g.save_game()

func set_area(city:bool):
	hearing.close(g)
	route.clear()
	target=""
	speaker=""
	reply=""
	autosave=0.
	var changes:=CityReturns.state(g.trail) if city else []
	if is_instance_valid(root) and (not city or root.get_meta("returns23")!=changes):
		root.hide()
		root.queue_free()
		root=null
		npcs.clear()
		walkers.clear()
	if city and not is_instance_valid(root):
		root=load("res://city/city.gd").new()
		g.add_child(root)
		CityReturns.new().install(root,changes)
		setup_streets()
	if is_instance_valid(root):
		root.visible=city
		root.process_mode=Node.PROCESS_MODE_PAUSABLE if city else Node.PROCESS_MODE_DISABLED
	if city:
		if not can_stand(last_position,.36):last_position=START
		root.set_focus(last_position)
		Herbs.refresh(self)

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
	if role=="merchant":preload("res://market/shops.gd").dress(npc,0)
	else:npc.setup(role)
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
	preload("res://residents/square.gd").populate(self)

func tick_citizens(dt:float,p:Vector2):
	preload("res://residents/square.gd").tick(self,p,dt)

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
		"priest":return "Проверить трещину в храме"
		"merchant":return "Вернуться на рынок" if data.courier else "Узнать о заказе"
		"gravekeeper":return "Показать Камень Душ"
	return "Выйти на охоту" if data.patrol==3 else "К старой ели"

func stop():
	charter.coming=false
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
	var speed:float=g.stable.ground_speed(4.7)
	var delta:Vector2
	if route.is_empty():delta=g.motion.walk(travel,speed,dt,true)
	else:
		var after:=route[0].direction_to(route[1]) if route.size()>1 else Vector2.ZERO
		delta=g.motion.route_step(travel,speed,dt,p.distance_to(route[0]),after)
	var end:=slide(p,delta,.345)
	g.motion.steer(delta,end-p)
	g.state="idle"
	if end.distance_squared_to(p)>.0000001:
		g.state="run"
		g.face=p.direction_to(end)
		g.motion.turn_body(g.hero,g.face,dt,p.distance_to(end)/maxf(.00001,dt))
		g.hero.position=g.floor_pos(end)
	elif not route.is_empty():
		stop()
		g.note("Путь перекрыт")
	g.hero.pose(dt,g.state,0)
	if g.hero.stepped and g.state=="run":g.sound.play("step")
	charter.update(g)
	root.set_focus(end)
	CityReturns.observe(root,g,end)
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
	hand34=""
	smith_order=""
	reply=""
	g.face=g.xz(g.hero.position).direction_to(SPOTS[key])
	g.aim(g.hero,g.face)
	g.hero.pose(.15,"idle",0)
	if npcs.has(key):npcs[key].rotation.y=atan2(-g.face.x,-g.face.y)
	g.sound.play("reply")
	g.panel("talk")
	if hearing.open(g,key):return
	# Street news is printed below the conversation and may change mid-line.
	var dialogue:Array=choices().text
	g.trail.speech.say(g.trail," ".join(dialogue.slice(0,2)),speaker)

func weapon()->String:
	return ["Меч","Посох","Рапира"][g.build.job]

# Each dialogue defines only the transactions that are currently legal.
func choices()->Dictionary:
	var actions:=[]
	var text:=[]
	match speaker:
		"guard","gate":
			text=["На площади за воротами тебя ждёт летописец Рада.","К западу от города лежит Зелёный лес. На востоке охотятся гнолы."]
			actions.append(["leave","Открытый мир"])
			if data.patrol==2:actions.append(["herald","К глашатаю"])
			elif data.patrol==0:
				text[1]="За площадью есть Старая тропа. Там пропали наши шахтёры."
				actions.append(["accept","Искать шахтёров"])
			else:actions.append(["merchant","На рынок"])
		"merchant":
			text=["Под той елью, говорят, сам воздух лечит.","Мои заказы идут через кузницу и храм."]
			if data.courier==0:
				text=["Треснула печать на тюке с лечебными травами.","Снесёшь её кузнецу за фонтаном? Отдам 18 серебра."]
				actions.append(["seal","Взять печать"])
			elif data.courier==1:actions.append(["smith","В кузницу"])
			elif data.courier==2:actions.append(["priest","К жрице"])
			elif data.courier==3:actions.append(["deliver","Сверить тюки"])
			if data.bag<2:actions.append(["bag","Пояс +1   ·   8 с."])
			else:text[1]="На поясе уже пять мест для зелий. Больше не унесёшь."
			actions.append(["special","Лавка Мирры"])
		"smith":
			text=["Закалка действует при смене снаряжения.","Комплект оружия и брони собирается в разделе «Снаряжение»."]
			if data.courier==1:
				text=["Знакомое клеймо. В пазах ещё видна храмовая эмаль.","Я спаяю края, а жрица на севере вернёт печати силу."]
				actions.append(["mend","Примерить матрицу"])
			else:
				if data.weapon<3:actions.append(["weapon",weapon()])
				if data.armor<3:actions.append(["armor","Броня"])
				if actions.is_empty():text=["Лучшей стали во всём городе не найти.","Береги оружие, "+g.build.hero_name+"."]
		"priest":
			text=["В храме зажигают свечи за тех, кто ушёл за стены.","Моё благословение снизит входящий урон на 4%."]
			if data.courier==2:actions.append(["bless","Проверить трещину"])
			if not data.prayer:actions.append(["prayer","Помолиться"])
			else:text[1]="Благословение храма по-прежнему хранит тебя."
		"gravekeeper":
			if data.oath:text=["Твой камень лежит под корнями старого тиса.","Если ранят, каждое попадание вернёт часть жизни."]
			elif data.souls:
				text=["Я вижу, ты принёс Камень Душ. Не показывай его страже.","Оставь один здесь. Научу тебя Поглощению."]
				actions.append(["oath","К корням тиса"])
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
	if speaker=="herald" and g.trail.name27.charter>=0:
		text=[g.trail.name27.city(g.trail)[1],g.trail.name27.agreement(g.trail)]
	var voice:String=g.watch.voice(speaker)
	if not voice.is_empty() and not text.is_empty():text[0]=voice
	elif speaker=="guard" and g.trail.road.guard() and g.tracker.pin==g.tracker.Pin.TRAIL:
		text=["Семеро остались под завалом. Я пересчитал их фонари.","Ты мне скажи, кто тогда стучит восьмым?"]
	var hint:String=Herbs.inspect(self,actions)
	var rumor:String=g.world26.compact_news(0)
	if not rumor.is_empty() and speaker in ["merchant","guard","inn"]:text.append(rumor)
	return {"text":text,"actions":actions,"hint":hint}

# One introductory job per hero. The first edge or lining is an
# affordable choice before leaving town, even for a brand-new hero.
func smith_step(key:String)->int:
	return 0 if data.weapon==0 and data.armor==0 else mini(3,data[key]+1)

func price(key:String)->int:
	return 8 if key=="bag" else [10,18,48,96][smith_step(key)]

func smith_level(key:String)->int:return [1,4,16,36][smith_step(key)]

# Ranks II and III consume the goods made at a district's forge.
func smith_parts(key:String)->Dictionary:
	match smith_step(key):
		0:return {}
		1:
			if key=="armor":return {2:3,3:3}
			return [{0:4,1:2},{1:4,0:2},{0:3,2:3}][g.build.job]
		2:return {0:2,1:1} if key=="weapon" else {1:2,0:1}
		_:return {0:4,1:2,2:2} if key=="weapon" else {1:4,0:2,2:2}

func smith_stock(key:String)->Array:
	return g.life.goods if smith_step(key)>=2 else g.gear.materials

func smith_missing(key:String)->String:
	if level()<smith_level(key):return "Достигни уровня %d."%smith_level(key)
	if data.silver<price(key):return "Не хватает серебра. Нужно ещё %d."%(price(key)-data.silver)
	var parts:=smith_parts(key)
	var stock:=smith_stock(key)
	for id in parts:
		if stock[id]<parts[id]:
			var item:String=g.life.Lore.GOODS[id] if smith_step(key)>=2 else g.gear.label(id)
			return "%s   ·   не хватает %d шт."%[item,parts[id]-stock[id]]
	return ""

func _temper(key:String)->bool:
	var missing:=smith_missing(key)
	if missing!="":
		smith_order=""
		reply=missing
		return false
	var step:=smith_step(key)
	if step>0 and smith_order!=key:
		smith_order=key
		reply="Будут потрачены указанные материалы и серебро. Подтверди закалку."
		return false
	# Always recheck materials and level at purchase. Incrementing rank
	# before the debit would inadvertently charge for the following step.
	var parts:=smith_parts(key)
	var stock:=smith_stock(key)
	for id in parts:stock[id]-=parts[id]
	data.silver-=price(key)
	data[key]+=1
	smith_order=""
	reply="%s   ·   закалка %s. Бонус действует с любым комплектом."%[weapon() if key=="weapon" else "Броня",g.gear.RANKS[data[key]]]
	return true

func transact(cmd:String):
	if not g.in_city or g.page!="talk" or not SPOTS.has(speaker) or g.xz(g.hero.position).distance_to(SPOTS[speaker])>1.92:return
	if not hand34.is_empty():
		if cmd not in Herbs.available(self):return
		Herbs.apply(self,cmd)
		g.hud.zones.clear()
		g.sound.play("loot" if hand34.is_empty() else "reply")
		g.save_game()
		return
	var valid:=false
	for a in choices().actions:
		if a[0]==cmd:valid=true
	if not valid:return
	if SPOTS.has(cmd):
		visit(cmd)
		return
	match cmd:
		"special":
			g.life.open_shop()
			return
		"leave":
			if hearing.active:hearing.close(g)
			last_position=START
			g.wild.enter(g.wild.START)
			return
		"accept":
			data.patrol=1
			reply="Выйди за ворота и найди Старую тропу за площадью."
		"seal":
			Herbs.reset(self)
			data.courier=1
			reply="Сломанная печать в сумке. Отнеси её в кузницу."
		"trace":
			data.witness34=1
			reply="Под воском проступил знак «%s». Покажи кузнецу."%Herbs.SIGNS[data.die34-1]
		"mend","bless","deliver","oath":
			hand34=cmd
			reply=""
			g.hud.zones.clear()
			return
		"prayer":
			data.prayer=1
			reply="Получено благословение храма."
		"reward":
			data.patrol=3
			data.silver+=40
			earn(100)
			reply="Получено 40 серебра и 100 опыта. У ворот новая вылазка."
		"weapon","armor":
			if not _temper(cmd):return
		"bag":
			if data.silver<price(cmd):
				reply="Не хватает серебра. Загляни после охоты."
				return
			data.silver-=price(cmd)
			data[cmd]+=1
			reply="Улучшение экипировано. Осталось %d серебра."%data.silver
			g.potions=3+data.bag
	g.sound.play("loot")
	if hearing.active:hearing.close(g)
	g.refresh_gear()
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
	if cmd=="charter34_read":
		charter.request(g)
		return true
	if cmd in ["charter34_0","charter34_1","charter34_2"]:
		charter.read(g,int(cmd.right(1)))
		return true
	if cmd.begins_with("hear33_"):
		hearing.ask(g,cmd)
		return true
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
