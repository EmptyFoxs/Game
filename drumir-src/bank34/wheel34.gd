extends RefCounted

# Optional incident on the actual miners' road. Only whole actions belong
# to the save. All cutscene and walking coordinates belong to this scene.
const Art=preload("res://bank34/winch34.gd")
const START=Vector2(2.15,5.72)
const WINCH=Vector2(2.22,-.66)
const FUSE=Vector2(-1.43,1.51)
const KEG=Vector2(1.87,3.63)
const EVENT="wheel34_"
const BARREL="MillCask34"
const LIMIT=36.
const TITLE="Пока крутится колесо"
const HEAD=["На переправе","Хлебный обоз","Живой причал","Два берега","Порванный трос"]
const RESULT=["","Мост цел. У заставы нашли лоскут с лодки.","Беглецы на берегу. Артель открыла перевоз.","Люди и мост спасены. Лодочники открыли мастерскую.","Мост разбит. Писец записал приметы лодки."]
const JOB=["Упереть щит","Сковать водой","Затянуть петлю"]
enum {WAIT,INTRO,PLAN,RESCUE,DONE}
enum {NONE,BREAD,PEOPLE,BOTH,LOST}
var order=preload("res://bank34/millorder34.gd").new()
var stage:=WAIT
var outcome:=NONE
var paid:=false
var prep:=0
var helper:=-1
var water:=false
var timed:=false
var left:=LIMIT
var fire:=false
var boat:=false
var nicked:=false
var turns:=0
var holes:=0
var beat:=0.
var clock:=0.
var art
var clock_save:=0.
var station:=START
var leaving:=false
const LIMITS:=Rect2(-2.655,-2.42,5.31,10.58)

func checkpoint(g):
	if not active(g):return
	var pos:Vector2=g.xz(g.hero.position)
	if pos.is_finite() and LIMITS.grow(.001).has_point(pos):station=pos

func fresh():
	order.decision=order.OPEN
	unload()
	station=START
	stage=WAIT
	outcome=NONE
	paid=false
	prep=0
	helper=-1
	water=false
	timed=false
	left=LIMIT
	fire=false
	boat=false
	nicked=false
	turns=0
	holes=0

func read_save(cfg:ConfigFile):
	fresh()
	for key in ["stage","outcome","paid","prep","helper","water","timed","left","fire","boat","turns","holes","nicked"]:
		var value=cfg.get_value("story",EVENT+key,get(key))
		if typeof(value)==typeof(get(key)):set(key,value)
	if cfg.has_section_key("story",EVENT+"x") and cfg.has_section_key("story",EVENT+"z"):
		var x=cfg.get_value("story",EVENT+"x")
		var z=cfg.get_value("story",EVENT+"z")
		if x is int and z is int:
			var at:=Vector2(x,z)*.001
			if LIMITS.grow(.0001).has_point(at):station=at
	if stage not in [INTRO,PLAN,RESCUE,DONE] or outcome<0 or outcome>LOST or (stage==DONE)!=(outcome!=NONE):
		fresh()
		return
	paid=stage==DONE
	order.read_save(cfg,self)
	if prep<0 or prep>2:prep=0
	if helper<0 or helper>4:helper=-1
	if prep==2 and helper==-1:prep=0
	if not is_finite(left):left=LIMIT
	left=clampf(left,0.,LIMIT)
	turns=clampi(turns,0,3)
	holes=clampi(holes,0,3)

func write(cfg:ConfigFile):
	if stage==WAIT:return
	order.write(cfg)
	if underway():
		# Millimetres keep this section numeric for older DR34 readers.
		cfg.set_value("story",EVENT+"x",roundi(station.x*1000.))
		cfg.set_value("story",EVENT+"z",roundi(station.y*1000.))
	for key in ["stage","outcome","paid","prep","helper","water","timed","left","fire","boat","turns","holes","nicked"]:
		cfg.set_value("story",EVENT+key,get(key))

func unload():
	leaving=false
	if art:art.clear()
	art=null
	clock=0.
	beat=0.
	clock_save=0.

func enter(g):
	if g.has_method("draw_bridge34") or not g.has_save:return
	unload()
	art=Art.new()
	art.install(g,self)
	if stage==DONE:art.aftermath(g,self)

func underway()->bool:return stage in [INTRO,PLAN,RESCUE]
func present(g)->bool:return art!=null and g.abbey.visible and g.stage==1 and g.hp>0 and not g.in_city
func active(g)->bool:return present(g) and underway()
func held()->bool:return stage==DONE and outcome in [PEOPLE,BOTH] or stage in [PLAN,RESCUE] or (stage==INTRO and beat>=.44)

func quality(g,tier:int):
	if art:art.quality(g,self,tier)

func _close(g,p:Vector2,r:=1.53)->bool:
	return g.xz(g.hero.position).distance_to(p)<=r

func guard(g)->bool:
	return g.trail.ford.guard in [1,2] or g.trail.living.ending(g.trail)==2

func price(g,id:int,item:int)->int:
	if id!=0:return 0
	var extra:int=order.premium(outcome,item)
	if outcome==BOTH and item==1:return extra+(6 if guard(g) else 4)
	if outcome==PEOPLE and item==0:return extra+3
	return extra

func lodging(id:int)->int:
	if id!=0:return 0
	return [0,-1,1,-1,2][outcome]-int(order.decision==order.SHELTER)

func testimony(g)->String:
	if order.decision!=order.OPEN:return order.memory(outcome)
	match outcome:
		BREAD:return "Возчики отдали хлеб заставе. Дозор укрыл семью до темноты." if guard(g) else "У заставы нашли детский шарф. Пахнет мукой. За платой явились все возчики, а за шарфом никто."
		PEOPLE:return "Лодочник берёт за переправу доску. Артель платит на три серебра больше за слиток. К ночи положат ещё одну балку."
		BOTH:return "Караул скинулся на канаты. В мастерской доплачивают шесть серебра за парусину." if guard(g) else "Лодочники плетут канаты прямо у купца. За парусину дают на четыре серебра больше."
		LOST:return "Записал со слов мельника. Лодка с заплатой на корме, трое на борту. С обрыва виден след. Обходи по левым сходням."
	return ""

func city(g,streets):
	if outcome==NONE:return
	# A visitor has their own rounds. Never replace the dyer's original clue.
	var stops:Array=[[],["market","exit","inn"],["forge","market","stable"],["market","forge","inn"],["saga","exit","board"]][outcome]
	streets._walker("citizen34",["","Возчик","Перевозчик","Канатчик","Писец"][outcome],
		["","merchant","herald","smith","herald"][outcome],testimony(g),stops,.91)
	streets._routes.grids.clear()

func _ally(g)->int:
	var team=g.trail.company
	for id in team.party:
		if not team.absent(id):return id
	return -1

func _settle(g):
	_end(g,BREAD if fire else (PEOPLE if boat else LOST))

func _end(g,id:int):
	if outcome!=NONE or paid:return
	stage=DONE
	leaving=false
	g.hud.release_all()
	g.motion.stop()
	outcome=id
	paid=true
	var coins:int=[0,13,16,29,0][id]
	g.town.data.silver+=coins
	g.grace=maxf(g.grace,2.1)
	art.aftermath(g,self)
	g.save_game()
	g.note(HEAD[id]+("   ·   +%d серебра"%coins if coins else "   ·   Обход открыт"),3.1)

func _quench(g):
	fire=true
	water=false
	g.elements.spill("water",FUSE,1.157)
	art.flame.hide()
	if prep==0:_end(g,BREAD)
	elif boat or prep==2:
		boat=true
		_end(g,BOTH)
	else:g.note("Стопор держит. Доверни ворот справа.")

func _turn(g):
	# A guard can brace the first pawl. A mage can freeze a wet axle.
	var steps:=2 if turns==0 and (g.build.job==0 or (water and g.build.job==1)) else 1
	if steps==2 and g.build.job==1:
		g.elements.spill("water",WINCH,.731)
		g.elements.frost(WINCH,.843)
		water=false
	turns+=steps
	art.crank.rotation.z-=steps*PI*.5
	if turns==3:
		boat=true
		if prep==0:_end(g,PEOPLE)
		elif fire or prep==2:
			fire=true
			_end(g,BOTH)
		else:g.note("Лодка у причала. Остался фитиль.")

func _can_fill(g)->bool:
	return not water and (not fire or (g.build.job==1 and turns==0 and not boat))

func _pick(g)->Array:
	if stage==WAIT:
		return [["begin","К мельнику"]] if _close(g,START,2.3) else []
	if stage==INTRO:return [["next","Что случилось?"]] if beat>=1.17 else []
	if stage==PLAN:
		if holes in [1,2]:return [["notch","Синяя выемка"],["stud","Медный зубец"],["reset","Отпустить"]]
		var actions:=[["free","Без отсчёта"],["race","За 36 секунд"]]
		if prep==0:
			actions.append(["wedge","Взять стопор"])
			var id:=_ally(g)
			if id>=0:actions.append(["ask","Позвать · "+g.trail.company.name_of(id)])
		return actions
	if stage!=RESCUE:return []
	if leaving:return [["stay","Помочь дальше"],["leave","Уйти с моста"]]
	var actions:=[]
	if not fire and _close(g,FUSE):actions.append(["wet","Залить фитиль"] if water else ["cut","Срезать фитиль"])
	elif _can_fill(g) and _close(g,KEG,1.391):actions.append(["water","Набрать воду"])
	elif not boat and _close(g,WINCH):
		var label:String=JOB[g.build.job] if turns==0 else "Довернуть"
		if turns==0 and g.build.job==1 and not water:label="Крутить вручную"
		actions.append(["crank",label+"  %d/3"%turns])
	if _close(g,START,2.31):actions.append(["quit","Отойти"])
	for node in [["fire","К огню",FUSE],["winch","К вороту",WINCH],["bucket","К бочке",KEG]]:
		if node[0]=="bucket" and not _can_fill(g):continue
		if (node[0]=="fire" and fire) or (node[0]=="winch" and boat):continue
		if not _close(g,node[2],1.39):actions.append([node[0],node[1]])
	return actions

func command(g,cmd:String):
	if not present(g) or g.page!="" or g.resolving:return
	var key:=cmd.trim_prefix(EVENT)
	if not _pick(g).any(func(v):return v[0]==key):return
	match key:
		"begin":
			g.hud.release_all()
			g.motion.stop()
			g.hero_hit.clear()
			g.attack_held=false
			g.buffer=0.
			g.cast=false
			g.destination=null
			g.state="idle"
			stage=INTRO
			beat=0.
			g.notice_time=0.
			art.begin()
		"next":stage=PLAN
		"wedge":holes=1
		"reset":holes=0
		"notch","stud":
			if (holes==1 and key=="notch") or (holes==2 and key=="stud"):holes+=1
			else:holes=1
			if holes==3:prep=1
		"ask":
			helper=_ally(g)
			if helper>=0:prep=2
		"free","race":
			timed=key=="race"
			stage=RESCUE
			g.hud.release_all()
		"quit":
			g.hud.release_all()
			g.motion.stop()
			leaving=true
		"stay":leaving=false
		"leave":_settle(g)
		"water":
			water=true
			art.carried.show()
			g.elements.spill("water",KEG,.79)
		"wet":_quench(g)
		"cut":
			# Two separate cuts break the glowing cord. Water needs just one pour.
			if not nicked and g.build.job!=2:
				nicked=true
				g.sparks(FUSE,Color("ffb051"))
			else:
				fire=true
				art.flame.hide()
				if prep==0:_end(g,BREAD)
				elif boat or prep==2:
					boat=true
					_end(g,BOTH)
		"crank":_turn(g)
		"fire","winch","bucket":
			g.destination={"fire":FUSE,"winch":WINCH,"bucket":KEG}[key]
			return
	g.save_game()

func update(g,dt:float)->bool:
	if not present(g):return false
	clock+=dt
	if stage==INTRO:beat+=dt
	art.animate(g,self,dt)
	if not underway():return false
	if stage!=RESCUE:
		g.hero.pose(dt,"idle",0.)
		return true
	if leaving:
		g.hero.pose(dt,"idle",0.)
		return true
	g.update_hero(dt)
	# Keep the free stick inside the section visible behind the HUD.
	var p:Vector2=g.xz(g.hero.position)
	if not LIMITS.has_point(p):
		g.hero.position=g.floor_pos(p.clamp(LIMITS.position,LIMITS.end))
	clock_save+=dt
	if timed:
		left=maxf(0.,left-dt)
		if left<=0.:
			_settle(g)
			return true
	if clock_save>1. and (timed or station.distance_squared_to(g.xz(g.hero.position))>.64):
		clock_save=0.
		g.save_game()
	if not fire and _close(g,FUSE,2.):
		for pool in g.elements.pools:
			if pool.kind in ["ice","water"] and pool.p.distance_to(FUSE)<pool.r and pool.age<2.:
				_quench(g)
				g.save_game()
				break
	return true

func camera(g)->bool:
	if not active(g):return false
	# Frame the skiff and south landing above the subtitle band. Retain
	# the direction of screen-space steering as the hero moves.
	var target:=Vector3(1.85,.39,2.71)
	g.camera_target=target
	g.camera.position=target+Vector3(5.5,11.7,13.65)
	g.camera.look_at(target)
	return true

func draw(g,h):
	if not present(g):return
	var actions:=_pick(g)
	var cx:float=h.size.x*.5
	var y:float=h.size.y
	if stage==DONE:return
	if stage==WAIT:
		if actions.is_empty():return
		h.button(EVENT+"begin",TITLE,Vector2(cx,y-189),337,true,57)
		return
	var line:=""
	if stage==INTRO:
		line="Мельник  ·  Трос на оси! Помоги мне у ворота."
		if beat>=1.17:line="Мельник  ·  Трос на оси!      Пассажир  ·  На настиле горит фитиль!"
	elif stage==PLAN:
		if holes in [1,2]:line="Поверни стопор  ·  сначала синяя выемка, затем медный зубец.   %d/2"%(holes-1)
		elif prep==1:line="Стопор держит трос. Теперь успеешь и к фитилю, и к вороту."
		elif prep==2:
			if helper==1 and g.trail.choice(5)<0:
				line="Мел указывает на фитиль и берётся за ворот. Покажи, с чего начнёшь."
			else:line=g.trail.company.name_of(helper)+"  ·  Возьму вторую задачу. Выбирай, куда пойдёшь."
		else:line="Без помощи успеешь спасти только мост или лодку. Можно приготовить стопор."
	elif stage==RESCUE:
		line="Фитиль слева   ·   ворот справа   ·   бочка у южного входа"
		if boat:line="Лодка спасена. Погаси фитиль слева."
		elif fire:line="Осталось удержать лодку у ворота."
		elif nicked:line="Второй надрез освободит фитиль."
		elif water:line="Вода в ведре. Залей огонь на настиле."
		if g.build.job==1 and not boat and turns==0 and (water or fire):
			line="Вода в ведре. У ворота можно заморозить ось." if water else "У бочки можно взять воду для оси."
		if not boat and not fire and not nicked and not water:
			line=["Щит даёт два зубца за раз.","Вода у ворота схватится льдом.","Парой клинков срежешь фитиль сразу."][g.build.job]+"   ·   Огонь слева, ворот справа."
		if leaving:
			line="Останется только мост. Лодку унесёт к заставе." if fire else ("Лодка спасена. Пролёт рухнет." if boat else "Трос лопнет. Мост и лодку уже не спасти.")
		elif timed:line+="    ·    %d с"%ceili(left)
	h.draw_rect(Rect2(0,y-156,h.size.x,156),Color("071320ec"))
	var steering:bool=stage==RESCUE and not leaving and h.touch
	if steering:
		cx+=120.
		h.controls(true)
	var span:float=h.size.x-(347. if steering else 96.)
	var px:=24
	while px>17 and h.BODY.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>span:px-=1
	h.words(line,Vector2(cx,y-126),px,h.IVORY)
	var width:=minf(296.,span/maxi(1,actions.size()))
	for i in actions.size():
		h.button(EVENT+actions[i][0],actions[i][1],Vector2(cx+(i-(actions.size()-1)*.5)*width,y-62),width-10,not actions[i][0] in ["quit","reset","leave"],80)
