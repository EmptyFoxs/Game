extends RefCounted

const Story=preload("res://chronicle/story.gd")
const Mark=preload("res://signs/marker.gd")
const Ai=preload("res://hunt/foes.gd")
const Realm=preload("res://lands/realm.gd")
const Journal=preload("res://chronicle/journal.gd")
const Lock=preload("res://riddles/lock.gd")
const TOTAL=48
const WALL_BONUS=[12,27,9,18]
const STARTS=[0,36,40,44]
const ENDS=[36,40,44,48]
const ROLES=["marsh","ember","frost"]
var route:=0
var verdict:=-1
var decisions:={}
var memory_page:=0
var memory_return:="trail_map"
var council_return:="trail_reward"
func choice(i:int)->int:return decisions.get(i,-1)
func ending()->int:return verdict
var records:={}
func limit()->int:return ENDS[route]
func first()->int:return STARTS[route]
func progress(i:int)->int:
	return index-STARTS[i] if route==i else int(records.get(i,{}).get("quest",STARTS[i]))-STARTS[i]
func overall()->int:
	var count:=0
	for i in 4:count+=progress(i)
	return count
func route_name(i:int)->String:
	return "Цена имени" if i==0 else Story.REGIONS[i+8]

var mines=preload("res://chronicle/mines34.gd").new()
var court=preload("res://chronicle/court34.gd").new()
var copper=preload("res://chronicle/copper34.gd").new()
var weigh=preload("res://chronicle/weigh34.gd").new()
var rescue=preload("res://chronicle/rescue34.gd").new()
var voyage=preload("res://journeys23/voyage.gd").new()
var name27=preload("res://name27/story.gd").new()
var links27=preload("res://name27/atlas.gd").new()
var house=preload("res://house26/house.gd").new()
var ford=preload("res://ford25/ford.gd").new()
var imprint=preload("res://imprint24/story.gd").new()
var cinema=preload("res://cinema23/director.gd").new()
var speech=preload("res://dub23/reader.gd").new()
var living=preload("res://chronicle/living.gd").new()
var letters=preload("res://letters23/letters.gd").new()
var company=preload("res://company23/company.gd").new()
var voices=preload("res://voices23/voices.gd").new()
var theatre23=preload("res://stage23/stage.gd").new()
var marsh32=preload("res://chronicle/marsh32.gd").new()
var forge32=preload("res://chronicle/forge32.gd").new()
var frost32=preload("res://chronicle/frost32.gd").new()
var lead23:int:
	get:return living.lead
func evidence(i:int)->int:return living.clues.get(i,0)
func steps23()->Array:return living.steps(self)
func parts()->int:return steps23().size() if index<limit() else 0
func has_seal()->bool:
	if index>=12 and mines.active(self):return false
	return not living.new_path(index) or index in [0,7]
const LABEL={
	"weigh":"Взвесь подводу","knock":"Ответь Мелу","trial":"Предъяви улики",
	"sluice":"Отведи воду","oath":"Исправь присягу",
	"hunt":"Верни сундук", "rescue":"Открой клетку", "relic":"Собери осколки",
	"lights":"Зажги огни", "seal":"Разбуди руны по порядку", "ambush":"Отбей засаду",
	"escort":"Выведи пленника", "ward":"Проведи святыню", "boss":"Забери ключ",
	"escape":"Пробейся к порталу",
	"meet":"Встреть свидетеля", "infiltrate":"Пройди мимо дозора", "trace":"Читай следы",
	"listen":"Найди отклик", "beacon":"Зажги маяки", "walk":"Проведи спутника", "craft":"Сними засов"
}
const QUIET=["weigh","knock","trial","sluice","oath","meet","trace","listen","beacon","walk","craft"]
const CRAFT=["Удержи плиту","Свяжи печати","Срежь узлы"]
const AID=["","Спутники идут быстрее. При осаде ещё 3 с до обстрела.","На одного стража босса меньше. Всем воротам +9 прочности.","Тень помогает пройти классовые испытания быстрее."]
const HP={"marsh":135,"ember":205,"frost":145,"worker":117,"archer":104,"scout":136,"guard":180,"shaman":122,"stalker":156,"warden":920}
const PARTIES=[
	["worker","worker","archer"],["scout","archer","worker"],
	["guard","worker","scout"],["archer","guard","archer"],
	["stalker","scout","shaman"],["shaman","worker","guard"],
	["scout","stalker","archer","worker"],["guard","guard","shaman"],
	["stalker","archer","scout","shaman"],["guard","worker","stalker","archer"]]
const START=Vector2(0,14)
var g
var road=preload("res://chronicle/road.gd").new()
func _init():road.t=self
var ai=Ai.new()
var journal=Journal.new()
var lock=Lock.new()
var realm
var active:=false
var resume_trail:=false
var index:=0
var step:=0
var gift:=0
var kills:=0
var solved:=0
var seconds:=0.
var skipped:=false
var reward:=false
var base:=START
var parent_page:="title"
var kind:=""
var points:=[]
var completed:=0
var traps:=[]
var decorations:=[]
var seed_value:=0
var second_party:=false
var convoy
var destination:Vector2
var cleared:=false
var done:=false
var trail_time:=0.
var envoy_hit:=0.
var guided:=false

var held:=0.
var signal_id:=0
var nearby:=-1
var misses:=0
var light_clock:=0.
var protection:=false

func close_up34()->bool:
	return mines.close_up(self) or court.close_up(self) or copper.close_up(self) or weigh.close_up(self) or rescue.close_up(self)

func frame34(ratio:float):
	if mines.active(self):mines.frame34(self,ratio)
	elif court.active(self):court.art.frame34(self,ratio)
	elif copper.active(self):copper.art.frame34(self,ratio)
	elif weigh.active(self):weigh.frame34(self,ratio)
	else:rescue.frame34(self,ratio)

func fresh():
	mines.fresh()
	court.fresh()
	copper.fresh()
	weigh.fresh()
	rescue.fresh()
	living.fresh()
	imprint.fresh()
	ford.fresh()
	house.fresh()
	name27.fresh()
	voyage.fresh()
	cinema.fresh()
	speech.stop()
	company.fresh()
	letters.fresh()
	marsh32.fresh()
	forge32.fresh()
	frost32.fresh()
	decisions.clear()
	verdict=-1
	protection=false
	nearby=-1
	memory_page=0
	road.agreed=false
	road.ingress=Vector2.INF
	route=0
	records.clear()
	index=0
	step=0
	base=START
	kills=0
	solved=0
	seconds=0.
	gift=0
	resume_trail=false
	reward=false
	skipped=false

func snapshot()->Dictionary:
	return {"lit":protection,"agreed":road.agreed,"ingress":road.ingress if road.ingress.is_finite() else Vector2.ZERO,"quest":index,"part":step,"position":base,"gift":gift,"kills":kills,
		"solved":solved,"seconds":seconds,"continue":resume_trail,"reward":reward,"skip":skipped}

func restore(i:int):
	route=i
	var record:Dictionary=records.get(i,{})
	protection=record.get("lit",false)==true
	index=clampi(record.get("quest",first()),first(),limit())
	step=clampi(record.get("part",0),0,parts()) if index<limit() else 0
	base=record.get("position",START).clamp(Vector2(-14,-18),Vector2(14,18))
	gift=clampi(record.get("gift",0),0,2)
	kills=maxi(0,record.get("kills",0))
	solved=clampi(record.get("solved",0),0,index-first())
	seconds=maxf(0.,record.get("seconds",0.))
	resume_trail=record.get("continue",false) and index<limit()
	reward=record.get("reward",false) and step==parts()
	skipped=record.get("skip",false)
	road.agreed=index<limit() and (step>0 or resume_trail or record.get("agreed",false))
	var at=record.get("ingress")
	road.ingress=at if at is Vector2 and at!=Vector2.ZERO else Vector2.INF

func read_save(cfg:ConfigFile):
	fresh()
	# Keep the original /path fields for saves from 0.5.0, including quest 36 (completed).
	for i in 4:
		var section:="path" if i==0 else "expedition_"+str(i)
		if cfg.has_section(section):
			records[i]={}
			for key in cfg.get_section_keys(section):records[i][key]=cfg.get_value(section,key)
	# Unknown answers are neutral. A save from an earlier version does not
	# silently consent to an ending or replay previously collected rewards.
	for i in TOTAL:
		var v=cfg.get_value("chronicle","answer_"+str(i),-1)
		if v is int and (v in [0,1] or (i==forge32.LAST and v==2)):decisions[i]=v
	living.read_save(cfg)
	imprint.read_save(cfg)
	ford.read_save(cfg)
	house.read_save(cfg)
	name27.read_save(cfg)
	voyage.read_save(cfg)
	cinema.read_save(cfg)
	restore(clampi(cfg.get_value("chronicle","route",0),0,3))
	rescue.read_save(self,cfg)
	weigh.read_save(self,cfg)
	copper.read_save(self,cfg)
	court.read_save(self,cfg)
	company.read_save(cfg)
	letters.read_save(cfg)
	marsh32.read_save(cfg)
	forge32.read_save(cfg)
	frost32.read_save(cfg)
	mines.read_save(self,cfg)
	var result=cfg.get_value("chronicle","ending",-1)
	if result is int and result>=0 and result<Story.ENDINGS.size() and progress(0)==36:verdict=result

func write(cfg:ConfigFile):
	rescue.write(cfg)
	weigh.write(cfg)
	copper.write(cfg)
	court.write(cfg)
	mines.write(cfg)
	living.write(cfg)
	imprint.write(cfg)
	ford.write(cfg)
	house.write(cfg)
	name27.write(cfg)
	voyage.write(cfg)
	cinema.write(cfg)
	company.write(cfg)
	letters.write(cfg)
	marsh32.write(cfg)
	forge32.write(cfg)
	frost32.write(cfg)
	records[route]=snapshot()
	cfg.set_value("chronicle","route",route)
	cfg.set_value("chronicle","ending",verdict)
	for i in decisions:cfg.set_value("chronicle","answer_"+str(i),decisions[i])
	for i in records:
		var section:="path" if i==0 else "expedition_"+str(i)
		for key in records[i]:cfg.set_value(section,key,records[i][key])

func open_route(i:int):
	if not road.unlocked(i) or resume_trail or active:return
	if route!=i:
		mines.cancel(self)
		records[route]=snapshot()
		restore(i)
		mines.resume(self)
		if g.wild.active:g.wild.refresh()
		g.save_game()
	g.panel("trail_final" if index>=limit() else ("trail_reward" if reward and not mines.active(self) else "trail_map"))

func set_area(enabled:bool):
	cinema.clear(self)
	speech.stop()
	voyage.clear()
	theatre23.clear()
	company.clear()
	active=enabled
	if is_instance_valid(realm):
		realm.hide()
		realm.queue_free()
		realm=null
	points.clear()
	traps.clear()
	decorations.clear()
	convoy=null
	guided=false
	if enabled:
		realm=Realm.new()
		g.add_child(realm)
		realm.build(index/4,index)

func back():
	match g.page:
		"trail_film23":cinema.skip(self)
		"trail_imprint24","trail_archive24":imprint.back(self)
		"trail_ford25":g.panel("trail_notes23" if ford.archive else "")
		"trail_name27":g.panel("")
		"trail_links27":g.panel(links27.previous)
		"trail_house26":g.panel("trail_notes23" if house.archive else "")
		"trail_voyage":voyage.back(self)
		"trail_dub23":speech.back(self)
		"trail_company":company.back(self)
		"trail_letters23":letters.back(self)
		"trail_notes23":living.back(self)
		"trail_case","trail_device":g.panel("")
		"trail_epilogue":g.panel("trail_memories")
		"trail_memories":g.panel(memory_return)
		"trail_council":g.panel(council_return)
		"trail_map","trail_final":g.panel("title" if parent_page=="title" else "")
		"trail_lock":lock.press("lock_cancel" if lock.confirm else "lock_skip")
		"trail_reward":
			if parent_page=="title":g.panel("title")
			else:command("trail_claim")

func commit_answer(answer:int):
	if (answer not in [0,1] and (index!=forge32.LAST or answer!=2)) or not active or kind!="meet" or not can_touch() or choice(index)>=0:return
	if index in [12,13,14,15] and not imprint.solved(index):return
	if index in [16,17,18,19] and not ford.can_answer(index):return
	decisions[index]=answer
	if index==forge32.LAST:forge32.pending=true
	if index==frost32.LAST:frost32.pending=true
	if index<12:living.clues[index]=clampi(voices.clue,0,2)
	g.panel("")
	finish()
	advance()

func meeting():
	if index in [12,13,14,15]:
		imprint.enter(self,index)
	elif index in [16,17,18,19]:ford.enter(self)
	elif house.covers(index):house.enter(self)
	elif name27.covers(index):name27.enter(self)
	else:
		if index<12:voices.enter(self)
		g.panel("trail_case")

func command(cmd:String)->bool:
	if rescue.command(self,cmd) or weigh.command(self,cmd) or copper.command(self,cmd) or court.command(self,cmd) or mines.command(self,cmd):return true
	if name27.command(self,cmd) or links27.command(self,cmd):return true
	if house.command(self,cmd):return true
	if ford.command(self,cmd):return true
	if imprint.command(self,cmd):return true
	if speech.command(self,cmd) or cinema.command(self,cmd) or voyage.command(self,cmd):return true
	if g.page=="trail_film23" and cmd=="trail_back":
		cinema.skip(self)
		return true
	if g.page=="trail_case" and index<12 and voices.command(self,cmd):return true
	if company.command(self,cmd):return true
	if letters.command(self,cmd):return true
	if living.command(self,cmd):return true
	if cmd=="home" and active and g.page in ["pause","dead"]:
		road.leave()
		return true
	if (cmd=="retry" and active and g.page=="dead") or (cmd=="continue" and resume_trail and g.has_save and g.page=="title"):
		begin()
		return true
	if cmd.begins_with("lock_"):
		if g.page=="trail_lock" and lock.press(cmd):
			skipped=lock.skipped
			reward=true
			g.save_game()
			g.panel("trail_reward")
		return true
	if not cmd.begins_with("trail_"):return false
	if not g.has_save:return true
	match cmd:
		"trail_use":
			interact()
		"trail_decide0","trail_decide1","trail_decide2":
			if g.page=="trail_case":commit_answer(cmd.right(1).to_int())
		"trail_memories":
			if g.page in ["trail_map","trail_final"]:
				memory_return=g.page
				memory_page=maxi(0,decisions.size()-1)/4
				g.panel("trail_memories")
		"trail_older","trail_newer":
			if g.page=="trail_memories":
				memory_page=clampi(memory_page+(-1 if cmd=="trail_older" else 1),0,maxi(0,decisions.size()-1)/4)
		"trail_epilogue":
			if g.page=="trail_memories" and verdict>=0:g.panel("trail_epilogue")
		"trail_father33":
			if g.page=="trail_map" and can_visit_father():
				g.panel("")
				if g.in_city:g.town.visit("guard")
				elif g.wild.active:
					g.wild.navigate(g.wild.center(0),true)
					g.wild.auto_interact="v0_3"
					g.note("Идём в Ясный город. У ворот открой кампанию и выбери «К стражу».",4.)
		"trail_return27":
			if g.page=="trail_epilogue" and name27.charter>=0:
				if g.wild.active:
					g.panel("")
					g.wild.navigate(g.wild.center(0),true)
					g.wild.auto_interact="v0_3"
				elif g.locals.active:
					g.panel("")
					if g.locals.sites.has("exit"):g.locals.walk(g.locals.sites.exit.pos,"exit")
				elif g.in_city:
					g.panel("")
					g.town.visit("herald")
				else:g.note("Выйди к воротам после привала.")
		"trail_council":
			if g.page in ["trail_final","trail_memories"] and progress(0)==36 and verdict<0:
				council_return=g.page
				g.panel("trail_council")
		"trail_verdict0","trail_verdict1","trail_verdict2","trail_verdict3":
			if g.page=="trail_council" and verdict<0:
				if mines.active(self) and (not mines.ready(self) or not name27.signed_name):return true
				if not name27.confirm(self,cmd.right(1).to_int()):return true
				if council_return=="trail_reward" and index==35 and reward:
					verdict=cmd.right(1).to_int()
					g.panel("trail_reward")
					command("trail_claim")
				elif progress(0)==36:
					verdict=cmd.right(1).to_int()
					g.save_game()
					g.panel(council_return)
		"trail_routes":
			if g.page in ["trail_map","trail_final"]:open_route(road.next_route())
		"trail_route0","trail_route1","trail_route2","trail_route3":
			if g.page in ["trail_map","trail_final"]:open_route(cmd.right(1).to_int())
		"trail_map","trail_offer":
			if cmd=="trail_offer" and (g.page!="talk" or not road.guard() or not road.near()):return true
			if cmd=="trail_map" and g.page not in ["","title"]:return true
			if g.page!="title" and (active or not (g.in_city or g.wild.active or g.locals.active)):return true
			parent_page="title" if g.page=="title" else "field"
			if g.wild.active:g.wild.stop_walk()
			if g.in_city:g.town.stop()
			g.panel("trail_final" if index>=limit() else "trail_map")
			rescue.greet(self)
			weigh.greet(self)
			copper.greet(self)
			court.greet(self)
			mines.greet(self)
		"trail_gift":
			if g.page=="trail_map":
				gift=(gift+1)%3
				g.save_game()
		"trail_begin":
			if g.page=="trail_map" and index<limit():road.depart()
		"trail_back","trail_town":back()
		"trail_claim","trail_claim_home":
			if g.page=="trail_reward" and reward:
				var outdoor_weigh:bool=weigh.active(self)
				var outdoor_copper:bool=copper.active(self)
				var outdoor_court:bool=court.active(self)
				var outdoor_mines:bool=mines.active(self)
				var field:bool=rescue.active(self) or outdoor_weigh or outdoor_copper or outdoor_court or outdoor_mines
				if field:
					if not road.near():return true
					if outdoor_weigh:
						if weigh.stage!=weigh.REPORT or living.trail_id(self)<0:return true
					elif outdoor_copper:
						if copper.stage!=copper.END or choice(2)<0:return true
					elif outdoor_court:
						if court.stage!=court.END or choice(3)<0 or not court.on_site(self):return true
					elif outdoor_mines:
						if not mines.ready(self):return true
					elif rescue.stage!=5:return true
				if index==35 and verdict<0:
					council_return="trail_reward"
					g.panel("trail_council")
					return true
				marsh32.complete(self)
				forge32.complete(self)
				frost32.complete(self)
				g.town.earn(xp_reward())
				g.town.data.silver+=silver_reward()
				if has_seal() and not skipped:solved+=1
				if not road.ingress.is_finite():road.ingress=g.wild.center(index/4)+road.ENTRY[index%4]
				index+=1
				step=0
				base=START
				skipped=false
				reward=false
				road.agreed=false
				if field:
					if outdoor_weigh:
						weigh.fresh()
						weigh.trace=true
					elif outdoor_copper:
						copper.fresh()
						copper.after=true
					elif outdoor_court:
						court.fresh()
						court.after=true
					elif outdoor_mines:mines.claim()
					else:rescue.fresh()
					road.ingress=Vector2.INF
					g.panel("")
					g.wild.refresh()
					g.save_game()
				else:road.leave()
				if index>=limit():
					g.sound.play("win")
					g.panel("trail_final")
				elif index==1 and can_visit_father():
					g.note("Страж ждёт вестей о сыне. Журнал → Кампания → К воротам пешком.",5.)
				elif route==0 and index in road.UNLOCK:
					g.note("Открыта новая история   ·   Кампания → Другая весть",4.)
				else:g.note("Следующая весть   ·   "+road.goal(),4.)
		"trail_go","trail_pin":
			if g.page=="" and active and may_walk() and not done:
				if can_touch():
					interact()
					return true
				guided=not guided
				if guided:g.destination=next_goal()
				else:g.destination=null
	return true

func can_visit_father()->bool:
	return progress(0)>0 and choice(0)>=0 and name27.charter<0 and g.town.data.gate33&1 and not (g.town.data.gate33&4) and not active and not resume_trail and (g.in_city or g.wild.active) and parent_page!="title"

func xp_reward()->int:
	return 47 if index%4==3 else 24

func silver_reward()->int:
	var gross:=(16 if index%4==3 else 7)+(0 if skipped else 8)
	return gross-court.FEE if court.active(self) and choice(3)==0 else gross

func begin():
	if index>=limit():return
	road.agreed=true
	g.wild.saved=false
	g.locals.saved=false
	g.town.last_home=false
	resume_trail=true
	parent_page="next"
	g.save_game()
	if reward:
		g.panel("trail_reward")
		return
	if step==parts():
		seal()
		return
	g.gift=gift
	g.spawn_stage(0,false,true)
	g.panel("")
	g.update_camera(1.)
	prepare()
	g.note(stage_hint(Story.REGIONS[index/4]+"   ·   "+Story.JOURNEYS[index].name),3.)

func seal(play_final:=true):
	if play_final and voyage.enter(self):return
	if play_final and not voyage.classic and cinema.outro(self):return
	if not has_seal():
		reward=true
		skipped=false
		g.save_game()
		g.panel("trail_reward")
		return
	lock.start(index)
	g.panel("trail_lock")

func draw(h):
	if g.page=="trail_links27":
		links27.draw(self,h)
		return
	if g.page==name27.PAGE:
		name27.draw(self,h)
		return
	if g.page==house.PAGE:
		house.draw(self,h)
		return
	if g.page==ford.PAGE:
		ford.draw(self,h)
		return
	if g.page in [imprint.PAGE,imprint.FILE]:
		imprint.draw(self,h)
		return
	if g.page=="trail_film23":
		cinema.draw(self,h)
		return
	if g.page=="trail_voyage":
		voyage.draw(self,h)
		return
	if g.page=="trail_dub23":
		speech.draw(self,h)
		return
	if g.page=="trail_letters23":
		letters.draw(self,h)
		return
	if g.page=="trail_company":
		company.draw(self,h)
		return
	if g.page=="trail_case" and index<12:
		voices.draw(self,h)
		return
	if g.page in ["trail_device","trail_notes23"]:
		living.draw(self,h)
		return
	if g.page=="trail_lock":lock.draw(h)
	else:
		journal.g=g
		journal.t=self
		journal.draw(h)
		journal.t=null

func marker(key:String,p:Vector2,number:=0):
	var mesh=Mark.new()
	g.units.add_child(mesh)
	mesh.position=g.floor_pos(p)
	mesh.setup(key,number)
	decorations.append(mesh)
	return mesh

func objective(key:String,at:Vector2):
	points.append({"at":at,"model":marker(key,at,points.size()),"used":false})

func echo() -> Array:
	if index==30 and name27.signed_name==false and ford.bell==2 and step==0:
		return ["trace","Сверяй зарубки у сухой колеи. На настиле сняли колокол."]
	var row:Array=Story.ECHOES.get(index,[])
	if row.is_empty():return []
	var answer:=choice(row[0])
	return row[answer+1] if answer>=0 else [row[3],""]

func resolve_stage() -> String:
	var code:String=steps23()[step]
	if code=="fork":return living.answer(self,index,choice(index))[1] if choice(index)>=0 else "trace"
	if code=="echo":return echo()[0]
	return code

func stage_hint(fallback:String)->String:
	var code:String=steps23()[step]
	var cue:String=living.hint(self)
	if cue!="":return cue
	if index==marsh32.CHAPTER and step==1 and marsh32.clues&4:
		return marsh32.weight(g.locals.marks)
	if index==marsh32.WEIGHTS and step==5 and marsh32.pond:
		return "Спроси о выцарапанном имени. Приказчик помнит, как опускал гирю, и забыл, кто её принёс."
	if code=="echo" and index==3 and living.trail_id(self)>=0:
		return "По голосу в пломбе найди тайный знак." if choice(1)==0 else "Сторожевой ход ведёт под кассу. Прокрадись мимо дозора."
	if code=="echo" and not echo()[1].is_empty():return echo()[1]
	if code=="fork" and choice(index)>=0:return living.answer(self,index,choice(index))[2]
	if kind=="infiltrate":return "Обойди оба поля зрения или прими бой"
	if kind=="craft":return ["Стой у плиты до щелчка", "Свяжи две метки в одну цепь", "Перережь три узла у засова"][g.build.job]
	if kind=="beacon":return "Три огня за 15 секунд дадут щит в следующем бою"
	if kind=="trace":
		if index==marsh32.CHAPTER and step==0:return "Осмотри стропило, след ночной воды и гирю."
		return "Двигайся по следу от осколка к осколку"
	if kind=="walk":return "Держись рядом со спутником до арки"
	if kind=="listen":return "Ищи камень с нужным числом граней"
	if kind=="meet":
		return "Осмотри находку вблизи" if index>=12 and Story.EVIDENCE.has(index) else "Подойди и коснись кнопки разговора"
	return fallback

func may_walk()->bool:
	return cleared or (kind=="infiltrate" and not g.watch.alert())

# Never act on a stale action button. The distance is checked again on tap.
func can_touch()->bool:
	return active and not done and nearby>=0 and nearby<points.size() and not points[nearby].used and g.xz(g.hero.position).distance_squared_to(points[nearby].at)<=3.24

func interact():
	if g.page!="" or not can_touch():return
	guided=false
	g.destination=null
	if kind=="craft" and g.build.job==2:
		var knot:Dictionary=points[nearby]
		knot.used=true
		knot.model.activate()
		g.ring(knot.at,1.8,Color("a5e5e3"),.42)
		g.sparks(knot.at,Color("ffcc71"))
		g.sound.play("hit")
		completed+=1
		nearby=-1
		if completed==points.size():finish()
	elif kind in living.DEVICES:
		g.panel("trail_device")
	elif kind=="meet":
		if not cinema.seen(self) and cinema.start(self):return
		meeting()
	elif kind=="listen":
		var item:Dictionary=points[nearby]
		item.used=true
		if nearby==signal_id:
			item.model.activate()
			g.ring(item.at,2.,Color("8affd6"),.7)
			finish()
		else:
			misses+=1
			g.sound.play("hit")
			item.model.hide()
			g.ring(item.at,1.9,Color("ff9357"),.5)
			g.note("Пустой отклик. Нужен знак № %d."%(signal_id+1),2.)
			nearby=-1

func prepare():
	# One continuous route through the area. A save restarts only the current encounter.
	kind=resolve_stage()
	nearby=-1
	misses=0
	held=0.
	light_clock=0.
	seed_value=index*31+step*17+index/4
	done=false
	cleared=false
	second_party=false
	completed=0
	guided=false
	envoy_hit=0.
	trail_time=0.
	g.grace=.48
	g.boss_enraged=false
	var x:=1. if base.x<0 else -1.
	if absf(base.x)<3 and seed_value%2==0:x=-x
	var z:=-1. if base.y>=0 else 1.
	destination=Vector2(x*(9+seed_value%4),z*(13+(seed_value/3)%4))
	var axis:=base.direction_to(destination)
	living.reset_device()
	if index<16 and kind in ["weigh","knock","meet"]:
		objective("witness23",destination)
	elif kind in living.DEVICES:
		objective("seal",destination)
	elif kind=="meet":
		objective(Story.EVIDENCE.get(index,"escort"),destination)
		g.aim(points[0].model,-axis)
	elif kind=="trace":
		for j in 3:
			var at:=base.lerp(destination,.32+j*.34)
			if j<2:at+=axis.orthogonal()*(3. if j==0 else -3.)
			var proof:="marsh32" if index==marsh32.CHAPTER and step==0 else "relic"
			if index==marsh32.WEIGHTS and step==4:proof="pond32"
			objective(proof,at.clamp(Vector2(-14,-18),Vector2(14,18)))
	elif kind=="beacon":
		for j in 3:
			var at:=base.lerp(destination,.23+j*.385)
			if j<2:at+=axis.orthogonal()*(5. if j==0 else -5.)
			objective("lights",at.clamp(Vector2(-14,-18),Vector2(14,18)))
	elif kind=="craft":
		var count:int=1+g.build.job
		if progress(3)==4:count=maxi(1,count-1)
		for j in count:
			var at:=destination if j==count-1 else base.lerp(destination,.52+j*.22)+axis.orthogonal()*(5. if j==0 else -5.)
			objective(["ward","seal","relic"][g.build.job],at.clamp(Vector2(-14,-18),Vector2(14,18)))
	elif kind=="listen":
		signal_id=Story.RHYTHM[index][0]-1
		var stones:=[destination,Vector2(-x*10,z*9),Vector2(x*9,-z*9)]
		for j in 3:objective("seal",stones[(j+seed_value)%3])
	elif kind in ["lights","relic","seal"]:
		var marks=[destination,Vector2(-x*11,z*(6+seed_value%9)),Vector2(x*(7+seed_value%6),-z*(5+seed_value%7))]
		if seed_value%2==1:marks.reverse()
		if kind=="seal":marks=[marks[1],marks[2],marks[0]]
		for q in marks:objective(kind,q)
	elif kind in ["escort","ward","walk"]:
		var at:=base.move_toward(destination,1.8)
		convoy=marker("escort" if kind=="walk" else kind,at)
		convoy.rotation.y=atan2(destination.x-at.x,destination.y-at.y)
		objective("exit",destination)
	else:
		objective({"infiltrate":"chest","hunt":"chest","ambush":"chest","boss":"chest","escape":"escape","rescue":"rescue"}[kind],destination)
	if index<12 or (index<16 and kind=="meet"):theatre23.attach(g,self)
	if kind in QUIET:
		cleared=true
		return
	if kind=="infiltrate":
		for j in 2:
			var at:Vector2=base.lerp(destination,.35+.3*j)+axis.orthogonal()*3.8
			at=at.clamp(Vector2(-13,-17),Vector2(13,17))
			var sentinel=g.spawn_enemy("knight",at.x,at.y)
			ai.configure(sentinel,"scout",index/4)
			sentinel.road19=true
			sentinel.active=false
			sentinel.maximum=roundi(HP.scout*(1.+.065*(index/4)))
			sentinel.hp=sentinel.maximum
			g.aim(sentinel.node,-axis.orthogonal())
		g.watch.set_sneak(true)
		return
	if protection:
		g.invulnerable=maxf(g.invulnerable,4.)
		g.ring(g.xz(g.hero.position),2.,Color("a3e4ff"),.6)
		protection=false
	if kind in ["escape","ward","boss","seal"] or index>6:
		var route:Vector2=base.direction_to(destination)
		for j in (4 if kind=="escape" else 2):
			var at:=base.lerp(destination,.28+j*.15)+route.orthogonal()*float((seed_value+2*j)%5-2)*1.24
			if absf(at.x)>13. or absf(at.y)>17.:continue
			traps.append({"at":at,"model":marker("hazard",at)})
	spawn_party()

func spawn_party():
	var difficulty:=mini(10,3+index/2)
	var group:Array=PARTIES[(seed_value+step*2)%difficulty].duplicate()
	if kind=="boss":group=["warden","scout","archer" if index<15 else "shaman"]
	elif kind=="ambush" and not second_party:group=["worker","scout" if index<4 else "stalker"]
	elif kind=="ward":group=["guard","archer","scout" if index<12 else "shaman"]
	elif kind=="escape":group=["stalker","scout","archer"]
	elif kind=="rescue":group[0]="guard"
	elif kind=="lights" and index>=3:group[1]="shaman"
	if index>=36:
		var beast:String=ROLES[index/4-9]
		if kind=="boss":
			group=["warden","archer",beast]
		else:
			group[0]=beast
			if group.size()>2 and (seed_value%3==0 or second_party):group[1]=beast
	if kind=="boss" and progress(2)==4:group.remove_at(1)
	var p:Vector2=g.xz(g.hero.position)
	var axis:=p.direction_to(destination) if not second_party else p.direction_to(-destination)
	if axis.is_zero_approx():axis=p.direction_to(Vector2.ZERO)
	var distance:=minf(13.+seed_value%4,p.distance_to(destination)*.78)
	if second_party:distance=8.
	for n in group.size():
		var role:String=group[n]
		var formation:=axis.rotated((n-(group.size()-1)*.5)*(.36 if seed_value%2==0 else .60))
		var at:Vector2=(p+formation*(distance+(1.6 if role in ["archer","shaman"] else 0.))).clamp(Vector2(-14,-18),Vector2(14,18))
		var model:="boss" if role=="warden" else ("archer" if role in ["archer","shaman"] else "knight")
		var f=g.spawn_enemy(model,at.x,at.y)
		ai.configure(f,role,index/4)
		g.aim(f.node,at.direction_to(p))
		if role=="warden":
			f.title=Story.JOURNEYS[index].boss
			if index==frost32.LAST and frost32.pending:
				f.title="Отражённая тень"
				f.hunt.frost32=true
		var strength:=1.+.06*(index/4)+.04*mini(8,index)
		if index>=36:
			strength=1.+.08*(index%4)+.04*(index/4-9)+.048*g.town.combat_rank()
		f.maximum=roundi(HP[role]*strength)
		f.hp=f.maximum
		f.active=true
	if kind=="boss":g.sound.play("boss")

func next_goal()->Vector2:
	if kind=="listen" and company.has(1) and signal_id<points.size():return points[signal_id].at
	var here:Vector2=g.xz(g.hero.position)
	if convoy!=null:
		var where:Vector2=g.xz(convoy.position)
		return where.move_toward(destination,1.65)
	var target=destination
	var nearest:=INF
	for item in points:
		if item.used:continue
		if kind in ["seal","beacon","trace","craft"]:return item.at
		var dist:float=item.at.distance_squared_to(here)
		if dist<nearest:
			target=item.at
			nearest=dist
	return target

func tick(dt:float):
	company.tick(self,dt)
	if voyage.active:
		voyage.tick(self,dt)
		return
	if done:
		trail_time-=dt
		if trail_time<=0:advance()
		return
	var here:Vector2=g.xz(g.hero.position)
	if not cleared and g.alive_count()==0:
		g.arrows.clear()
		if kind=="ambush" and not second_party:
			second_party=true
			spawn_party()
			g.note("Засада   ·   Второй отряд",1.3)
			return
		cleared=true
		g.note("Путь свободен",1.05)
	for trap in traps:
		if trap.model.visible and here.distance_squared_to(trap.at)<1.65*1.65:
			trap.model.activate()
			g.ring(trap.at,1.65,Color("ff6437"),.47)
			if g.state!="dodge":g.take_hit(15,null,true)
			if g.hp<=0:return
	if kind=="infiltrate" and g.watch.alert():
		for f in g.foes:
			if not f.dead:f.active=true
		if guided:
			guided=false
			g.destination=null
	if guided:
		if g.move_dir.length_squared()>.001 or g.state in ["attack","dodge","block"]:
			guided=false
			g.destination=null
		else:g.destination=next_goal()
	if convoy!=null:
		var pos:Vector2=g.xz(convoy.position)
		var walk:=pos.distance_to(here)<=4.45 and pos.distance_to(destination)>.1
		if not cleared:
			envoy_hit-=dt
			for enemy in g.foes:
				if not enemy.dead and pos.distance_to(g.xz(enemy.node.position))<2.2:
					walk=false
					if kind=="ward" and envoy_hit<=0:
						envoy_hit=2.5
						g.ring(pos,1.8,Color("e28865"),.6)
						g.take_hit(7,null,true)
						if g.hp<=0:return
					break
		convoy.walking(walk)
		if walk:
			pos=pos.move_toward(destination,dt*(2.85 if kind=="ward" else 3.25)*(1.32 if progress(1)==4 else 1.))
			convoy.position=g.floor_pos(pos)
		if cleared and pos.distance_to(destination)<1.15 and here.distance_to(destination)<2.4:finish()
		return
	if kind in living.DEVICES or kind in ["meet","listen"] or (kind=="craft" and g.build.job==2):
		nearby=-1
		for i in points.size():
			if points[i].used or here.distance_squared_to(points[i].at)>3.24:continue
			if kind=="craft" and i!=completed:continue
			nearby=i
			if guided:
				guided=false
				g.destination=null
			if kind=="meet" and choice(index)>=0:finish()
			break
		return
	if kind=="beacon" and completed>0:light_clock+=dt
	if kind=="craft" and g.build.job==0:
		if here.distance_squared_to(destination)>2.4:
			held=0.
			return
		var duration:=.65 if progress(3)==4 else 2.
		held+=dt*(2. if g.state=="block" else 1.)/duration
		if held<1.:return
	# Fires weaken the enemy and fragments restore mana even during battle.
	if not may_walk() and kind not in ["lights","relic","escape","rescue"]:return
	for i in points.size():
		var target=points[i]
		if target.used or (kind in ["seal","trace","beacon","craft"] and i!=completed):continue
		if here.distance_squared_to(target.at)<=2.4:
			target.used=true
			target.model.activate()
			completed+=1
			g.sound.play("loot")
			g.ring(target.at,1.7,Color("f9d479"),.63)
			if kind=="trace":
				if index==marsh32.CHAPTER and step==0:
					g.note(marsh32.inspect(i,g.watch.night(),g.locals.marks),4.5)
				elif index==marsh32.WEIGHTS and step==4:
					g.note(marsh32.inspect_pond(i,g.watch.night()),4.5)
				elif i<2:g.note(Story.TRACES[index][i],2.7)
			if kind=="craft" and g.build.job==1 and i+1<points.size():
				var next:Vector2=points[i+1].at
				for pulse in range(1,6):g.ring(target.at.lerp(next,pulse/6.),.54,Color("ba9afa"),.7)
			if kind=="rescue":g.invulnerable=maxf(4.,g.invulnerable)
			if kind=="relic":
				g.powder_cd=0.
				g.mana=g.max_mana
				g.hp=minf(g.max_hp,g.hp+14)
			if kind=="lights":
				for f in g.foes:
					if not f.dead:f.stun=maxf(f.stun,1.55)
			if guided:g.destination=next_goal()
	if (may_walk() or kind=="escape") and completed==points.size():
		if kind=="beacon" and light_clock<=15.:protection=true
		finish()

func finish():
	done=true
	g.invulnerable=maxf(g.invulnerable,.85)
	trail_time=.58
	guided=false
	g.destination=null
	g.notice_time=0.
	if convoy!=null:
		convoy.walking(false)
		points[0].model.activate()
	g.sound.play("signal" if step==parts()-1 else "loot")
	g.ring(g.xz(g.hero.position),2.3,Color("8affd6"),.45)

func advance():
	theatre23.clear()
	if kind=="infiltrate":g.watch.set_sneak(false)
	g.hud.release_all()
	g.reset_combat()
	g.dismiss()
	g.history.clear()
	g.bolts.clear()
	g.arrows.clear()
	g.state="idle"
	g.phase=0.
	g.cast=false
	g.last_hit=-8.
	g.cooldown.fill(0.)
	g.hp=minf(g.max_hp,g.hp+42.)
	g.mana=minf(g.max_mana,g.mana+44.)
	g.potions=mini(3+g.town.data.bag,g.potions+1)
	kills+=g.foes.size()-g.alive_count()
	for f in g.foes:
		f.node.hide()
		f.node.queue_free()
	g.foes.clear()
	for node in decorations:
		node.hide()
		node.queue_free()
	decorations.clear()
	points.clear()
	traps.clear()
	convoy=null
	step+=1
	base=g.xz(g.hero.position).clamp(Vector2(-14,-18),Vector2(14,18))
	g.save_game()
	if step==parts():
		seal()
		return
	prepare()
	var tips={"seal":"Руны отмечены камнями от одного до трёх", "ambush":"После первого отряда нападут со спины",
		"ward":"Не подпускай гнолов к святыне", "escort":"Зачисти путь и держись рядом со спутником",
		"boss":"Перекат поможет уйти из круга удара", "escape":"Прорвись к порталу сквозь ловушки",
		"relic":"Осколок сразу возвращает порох и ману", "rescue":"Открой клетку в бою для четырёх секунд защиты",
		"lights":"Огонь оглушит весь отряд", "hunt":"Сначала разбей охрану сундука"}
	g.note(stage_hint(tips.get(kind,"")),3.6)

func draw_task(h,y:int):
	if voyage.active:
		voyage.draw_task(self,h,y)
		return
	if step>=parts():return
	var w:float=h.size.x
	var title:String="Глава %02d   ·   "%(index-first()+1)+Story.REGIONS[index/4]
	h.grad(Rect2(81,y-14,308,28),Color("0a1119c0"),Color("0a111900"))
	h.words(title,Vector2(94,y),17,Color("f8dba4"),h.BODY,0.)
	var color:Color=Color("9ce5df") if cleared else Color("f5cd91")
	if g.tracker.collapsed():
		g.tracker.ui.short(h,Vector2(22,190))
	else:
		_task_card(h,color)
	if can_touch():
		var action:="Поговорить" if kind=="meet" else "Проверить знак № %d"%(nearby+1)
		if kind=="meet" and index>=12 and Story.EVIDENCE.has(index):action="Осмотреть"
		if kind=="meet" and index in [12,13,14,15]:action=imprint.NAMES[index-12]
		if kind=="meet" and index in [16,17,18,19]:action=ford.NAMES[index-16]
		if kind=="meet" and house.covers(index):action=house.NAMES[index-house.FIRST]
		if kind=="meet" and name27.covers(index):action=name27.NAMES[index-name27.FIRST]
		if kind=="craft":action="Срезать узел"
		if kind in living.DEVICES:action=LABEL[kind]
		h.button("trail_use",action,h.size*.5+Vector2(0,93),304,true,60)
		return
	if done or not may_walk() and kind not in ["escape","lights","relic","rescue"]:return
	if not cleared and completed==points.size():return
	var p:Vector2=g.xz(g.hero.position)
	var target:Vector2=next_goal()
	var dist:=p.distance_to(target)
	if dist<1.6:return
	var c:Vector2=h.size*.5
	var at:Vector2=g.camera.unproject_position(g.floor_pos(target,2.1))
	var arrow:Vector2=g.camera.unproject_position(g.floor_pos(target))-g.camera.unproject_position(g.hero.position)
	if arrow.is_zero_approx():return
	var dir:=arrow.normalized()
	var across:=dir.orthogonal()
	var visible:bool=Rect2(100,185,w-200,h.size.y-358).has_point(at) and h.in_play_area(at)
	if not visible:
		at=c+dir*minf((c.x-277.)/maxf(.01,absf(dir.x)),(c.y-194.)/maxf(.01,absf(dir.y)))
		if at.y>h.size.y-398:at.x=clampf(at.x,288.,w-460.)
	h.draw_circle(at,25,Color("071319ed"),true,-1,true)
	h.draw_circle(at,24,color,false,1.8,true)
	h.words("%d м"%ceili(dist),at,15,h.IVORY)
	if visible:h.gem(at+Vector2(0,33),8,color)
	else:h.draw_colored_polygon(PackedVector2Array([at+dir*42,at+dir*27+across*9,at+dir*27-across*9]),color)
	if may_walk() and h.in_play_area(at):h.zones["trail_pin"]=Rect2(at-Vector2.ONE*34,Vector2.ONE*68)

func _task_card(h,color:Color):
	var center:=Vector2(156,231)
	var plate:=Rect2(22,190,270,82)
	h.draw_colored_polygon(h.bevel(plate,11),Color("0a1119dc"))
	h.rim(plate,11,color,h.BRASS)
	var tip:String=LABEL.get(kind,"Подойди к метке")
	var hint:="Одолей отряд"
	if kind=="boss":
		if not g.foes[0].dead:
			hint=g.foes[0].title
			h.bar(Vector2(34,262),246,g.foes[0].hp/g.foes[0].maximum)
	elif kind=="ambush":
		tip="Отрази нападение" if not second_party else "Забери сундук"
		hint="Засада   ·   %d / 2"%(2 if second_party else 1)
	elif kind in ["lights","relic","seal"]:
		tip+="   %d/3"%completed
		if kind=="lights":hint="Огонь оглушает врагов"
		if kind=="relic":hint="Осколок восполняет силы"
	elif kind=="ward":hint="Враги возле святыни ранят тебя"
	elif kind=="escort":hint="Держись возле фонаря"
	elif kind=="escape":hint="Можно бежать мимо стражи"
	elif kind=="rescue":hint="Спаси пленника и получи защиту"
	if completed==points.size() and not cleared:hint="Осталось победить врагов"
	if may_walk():
		h.zones["trail_go"]=plate
		hint="Коснись здесь, чтобы подойти" if not guided else "В пути   ·   Стик прервёт движение"
	if kind=="listen":
		tip=Story.RHYTHM[index][1] if misses==0 else "Нужен знак № %d"%(signal_id+1)
		hint="Сосчитай грани на камнях" if nearby<0 else "Проверь знак № %d"%(nearby+1)
	elif kind=="meet":
		if index>=12 and Story.EVIDENCE.has(index):tip="Изучи находку"
		if nearby>=0:
			tip="Осмотреть" if index>=12 and Story.EVIDENCE.has(index) else "Поговорить"
			hint="Решение останется в книге"
	elif kind=="infiltrate":
		hint="Обойди оба сектора обзора" if not g.watch.alert() else "Поднята тревога! Отбей дозор"
		if cleared:hint="Путь свободен. Забери улику"
	elif kind=="craft":
		tip=CRAFT[g.build.job]
		if g.build.job==0:
			hint="Блок ускорит   ·   %d%%"%mini(100,int(held*100))
			h.bar(Vector2(34,262),246,minf(1.,held))
		else:hint="Печать   %d/%d"%[completed,points.size()] if g.build.job==1 else "Узлы   %d/%d"%[completed,points.size()]
	elif kind=="trace":tip+="   %d/3"%completed
	elif kind=="walk":hint="Держись рядом с фонарём"
	elif kind=="beacon":
		tip+="   %d/3"%completed
		hint="Щит за скорость   ·   %d с"%maxi(0,ceili(15.-light_clock)) if light_clock<15. else "Заверши цепь без щита"
	if done:
		tip="Этап пройден"
		hint="Путь открыт"
	g.wild.atlas._fit(h,"%d/%d   ·   "%[step+1,parts()]+tip,center+Vector2(0,-15),247.,21,h.IVORY)
	g.wild.atlas._fit(h,hint,center+Vector2(0,11),247.,17,color)
	var tab:=Rect2(296,190,60,82)
	g.tracker.ui.panel(h,tab)
	g.tracker.ui._chevron(h,tab.get_center(),false)
	h.zones["track16_fold"]=tab
