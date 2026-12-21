extends RefCounted

const People=preload("res://residents/people.gd")
const LEVELS=["Незнакомец","Знакомый","Друг"]
const FORGE=["ingot","cloth","rune"]
var g
var street=preload("res://residents/street.gd").new()
var costume=preload("res://residents/costume.gd").new()
var ui=preload("res://residents/dialogue.gd").new()
var trust:=[]
var active:=-1
var progress:=0
var current:=-1
var previous:=""
var remote:=false
var subject:=0
var ask:=false
var message:=""

func setup(game):
	g=game
	fresh()

func fresh():
	unload()
	trust.resize(People.CREWS.size()*4)
	trust.fill(0)
	active=-1
	progress=0
	current=-1
	previous=""

func write(cfg):
	cfg.set_value("people","trust",trust.duplicate())
	cfg.set_value("people","active",active)
	cfg.set_value("people","progress",progress)

func read_save(cfg):
	fresh()
	if not cfg.has_section("people"):return
	var saved=cfg.get_value("people","trust",[])
	if saved is Array:
		for i in mini(trust.size(),saved.size()):
			if saved[i] is int and saved[i] in [0,1,2]:trust[i]=saved[i]
	var id=cfg.get_value("people","active",-1)
	if id is int and id>=0 and id<trust.size() and trust[id]<2:
		active=id
		var n=cfg.get_value("people","progress",0)
		if n is int:progress=clampi(n,0,goal(active))

func populate(l):
	if not l.active or l.kind!="city" or l.region<0 or l.region>=People.CREWS.size():return
	street.populate(l,costume)
	_labels()

func unload():
	street.clear()
	ui.close()

func tick(dt:float):
	if g.page=="" and g.locals.active and g.locals.kind=="city":
		var mood:int=g.repute17.mood(g.locals.region)
		for worker in street.walkers:worker.actor.standing=mood
		street.tick(g.locals,dt)

func _labels():
	for walker in street.walkers:
		var id:int=walker.uid
		var marker:="" if id!=active else ("✓ " if ready() else "• ")
		walker.site.title=marker+People.label(id)

func lines(id:int)->Array:return People.VOICES[People.job(id)]
func region(id:int)->int:return id/4
func location(id:int)->String:return g.wild.hub_name(region(id))
func goal(id:int)->int:return 1 if trust[id]==0 else lines(id)[10]
func task_name(id:int)->String:return lines(id)[1 if trust[id]==0 else 5]
func supply(id:int)->bool:
	return trust[id]==1 and g.gear.stock(lines(id)[7])>=lines(id)[8]
func ready()->bool:return active>=0 and (progress>=goal(active) or supply(active))
func objective(id:int)->String:
	var story:=lines(id)
	if trust[id]==0 and story[3]=="landmark":return "Осмотри   ·   "+preload("res://districts/chronicle.gd").PLACES[region(id)][0]
	if trust[id]==0:return People.STEPS[story[4] if story[4]!="" else story[3]]
	return "%s   %d/%d"%[People.STEPS[story[9]],progress if active==id else 0,goal(id)]
func brief()->String:
	if active<0:return ""
	if ready():return "К мастеру · "+People.who(active)
	return "Просьба · "+People.who(active)
func reward(id:int)->String:
	return "8 серебра   ·   +1 к репутации" if trust[id]==0 else "16 серебра   ·   +2 к репутации   ·   подарок на выбор"

func signal_event(kind:String,area:int,detail:String=""):
	if active<0 or not g.has_save or area!=region(active) or progress>=goal(active):return
	var row:=lines(active)
	if trust[active]==0:
		if kind!=row[3] or (row[4]!="" and detail!=row[4]):return
	else:
		var action:String=row[9]
		if action in FORGE:
			if kind!="craft" or detail!=action:return
		elif kind!=action:return
	progress+=1
	_labels()
	g.note(brief() if ready() else objective(active),2.1)

func _key(id:int)->String:return "neighbor_%d"%(id%4)
func _here(id:int)->bool:
	return g.locals.active and g.locals.kind=="city" and g.locals.region==region(id) and g.locals.sites.has(_key(id))
func _near(id:int)->bool:return _here(id) and g.locals.near(_key(id))

func open(key:String):
	if not g.has_save or g.page!="" or not g.locals.active or g.locals.kind!="city":return
	if not g.locals.sites.has(key) or not g.locals.near(key):return
	var id:int=g.locals.sites[key].get("uid",-1)
	if id<0 or id>=trust.size() or key!=_key(id) or not _near(id):return
	g.emit_event("talk",region(id),key)
	_show(id,false)

func journal():
	if active<0 or not g.has_save:return
	_show(active,true)

func _show(id:int,at_distance:bool):
	if g.page!="residents":previous=g.page if g.page=="district" else ""
	current=id
	remote=at_distance
	subject=3 if not at_distance and g.repute17.meeting==id and (g.repute17.pending(region(id)) or g.repute17.mood(region(id))<0) else 0
	g.repute17.meeting=-1
	message=""
	ask=false
	g.wild.stop_walk()
	g.panel("residents")
	ui.visit(self)

func back():
	if ask:
		ask=false
		message=""
		return
	ui.close()
	current=-1
	g.panel(previous)
	previous=""

func target()->String:
	if active<0 or ready():return _key(current)
	var row:=lines(active)
	if trust[active]==0:
		if row[3]=="talk":return "guard1"
		return row[3] if row[4]=="" else row[4]
	var action:String=row[9]
	if action in FORGE:return "forge"
	return "dungeon" if action=="secret" else "exit"

func can_walk()->bool:return _here(current) and g.locals.sites.has(target())

func choices()->Array:
	if current<0:return []
	if ask:return [["cancel","Отказаться"],["stay","Продолжить"]]
	if subject==1:return [["offer","О просьбе"]] if trust[current]<2 else []
	if subject==2:return [["offer","К разговору"]]
	if subject==3:return g.repute17.options(self)
	if trust[current]==2:return [["local","О городе"]]
	if active<0:return [["take","Взять поручение"]] if not remote else []
	if active!=current:return [["journal","Моё поручение"]]
	if ready() and not remote and _near(current):
		if trust[current]==0:return [["finish","Рассказать о деле"]]
		return [["gift","Подарок себе"],["help","Помочь городу"]]
	var actions:=[]
	if can_walk():
		actions.append(["walk","К мастеру" if ready() else "Показать путь"])
	else:actions.append(["pin","На карте мира"])
	actions.append(["refuse","Отказаться"])
	return actions

func command(cmd:String)->bool:
	if g.page!="residents" or current<0 or not cmd.begins_with("people_"):return false
	var action:=cmd.trim_prefix("people_")
	if action=="back":
		back()
		return true
	if action in ["task","chat","news","trust"]:
		subject=["task","chat","news","trust"].find(action)
		message=""
		ask=false
		return true
	for button in choices():
		if button[0]==action:
			_act(action)
			break
	return true

func _act(action:String):
	if subject==3 and action!="offer":
		g.repute17.claim(self,action)
		return
	match action:
		"offer":
			subject=0
			message=""
		"local":subject=2
		"journal":journal()
		"refuse":ask=true
		"stay":ask=false
		"cancel":
			ask=false
			active=-1
			progress=0
			_labels()
			g.save_game()
			if remote:back()
			else:message="Просьба отложена. Можно взять её снова."
		"walk":
			var key:=target()
			previous=""
			back()
			g.locals._approach(key)
		"pin":
			g.wild.waypoint=g.wild.center(region(current))
			message="На карте отмечен город · "+location(current)
			g.save_game()
		"take":
			if not _near(current):return
			active=current
			progress=0
			_labels()
			message="В путеводителе появилась личная просьба."
			g.save_game()
		"gift","help","finish":_settle(action)

func _settle(action:String):
	if active!=current or not ready() or remote or not _near(current):return
	var row:=lines(current)
	var area:=region(current)
	if progress<goal(current):
		if not supply(current):return
		g.gear.materials[row[7]]-=row[8]
	trust[current]+=1
	var level:int=trust[current]
	g.life.reputation[area]+=level
	var money:=level*8
	active=-1
	progress=0
	_labels()
	if action=="help":
		g.politics.change(area,true,task_name(current))
		message="Город получил помощь. Гарнизон укреплён."
	elif action=="gift":
		g.life.goods[row[11]]+=1
		message="Подарок · "+g.life.Lore.GOODS[row[11]]
	else:message="Теперь тебе доверяют и предлагают второе поручение."
	g.emit_event("friend",area,str(current))
	g.wild.gain(9*level,money,[])
	g.sound.play("loot")
	message+="   ·   +%d серебра   ·   +%d опыта"%[money,9*level]

func draw(h):
	if current>=0:ui.paint(h,self)
