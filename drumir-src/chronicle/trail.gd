extends RefCounted

const Story=preload("res://chronicle/story.gd")
const Mark=preload("res://signs/marker.gd")
const Ai=preload("res://hunt/foes.gd")
const Realm=preload("res://lands/realm.gd")
const Journal=preload("res://chronicle/journal.gd")
const Lock=preload("res://riddles/lock.gd")
const TOTAL=48
const STARTS=[0,36,40,44]
const ENDS=[36,40,44,48]
const ROLES=["marsh","ember","frost"]
var route:=0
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
	return "Восьмая строка" if i==0 else Story.REGIONS[i+8]

const PARTS=6
const LABEL={
	"hunt":"Верни сундук", "rescue":"Открой клетку", "relic":"Собери осколки",
	"lights":"Зажги огни", "seal":"Разбуди руны по порядку", "ambush":"Отбей засаду",
	"escort":"Выведи пленника", "ward":"Проведи святыню", "boss":"Забери ключ",
	"escape":"Пробейся к порталу"
}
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

func fresh():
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
	return {"agreed":road.agreed,"ingress":road.ingress if road.ingress.is_finite() else Vector2.ZERO,"quest":index,"part":step,"position":base,"gift":gift,"kills":kills,
		"solved":solved,"seconds":seconds,"continue":resume_trail,"reward":reward,"skip":skipped}

func restore(i:int):
	route=i
	var record:Dictionary=records.get(i,{})
	index=clampi(record.get("quest",first()),first(),limit())
	step=clampi(record.get("part",0),0,PARTS) if index<limit() else 0
	base=record.get("position",START).clamp(Vector2(-14,-18),Vector2(14,18))
	gift=clampi(record.get("gift",0),0,2)
	kills=maxi(0,record.get("kills",0))
	solved=clampi(record.get("solved",0),0,index-first())
	seconds=maxf(0.,record.get("seconds",0.))
	resume_trail=record.get("continue",false) and index<limit()
	reward=record.get("reward",false) and step==PARTS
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
	restore(clampi(cfg.get_value("chronicle","route",0),0,3))

func write(cfg:ConfigFile):
	records[route]=snapshot()
	cfg.set_value("chronicle","route",route)
	for i in records:
		var section:="path" if i==0 else "expedition_"+str(i)
		for key in records[i]:cfg.set_value(section,key,records[i][key])

func open_route(i:int):
	if not road.unlocked(i) or resume_trail or active:return
	if route!=i:
		records[route]=snapshot()
		restore(i)
		resume_trail=false
		if g.wild.active:g.wild.refresh()
		g.save_game()
	g.panel("trail_final" if index>=limit() else ("trail_reward" if reward else "trail_map"))

func set_area(enabled:bool):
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
		"trail_map","trail_final":g.panel("title" if parent_page=="title" else "")
		"trail_lock":lock.press("lock_cancel" if lock.confirm else "lock_skip")
		"trail_reward":
			if parent_page=="title":g.panel("title")
			else:command("trail_claim")

func command(cmd:String)->bool:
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
		"trail_gift":
			if g.page=="trail_map":
				gift=(gift+1)%3
				g.save_game()
		"trail_begin":
			if g.page=="trail_map" and index<limit():road.depart()
		"trail_back","trail_town":back()
		"trail_claim","trail_claim_home":
			if g.page=="trail_reward" and reward:
				g.town.earn(xp_reward())
				g.town.data.silver+=silver_reward()
				if not skipped:solved+=1
				if not road.ingress.is_finite():road.ingress=g.wild.center(index/4)+road.ENTRY[index%4]
				index+=1
				step=0
				base=START
				skipped=false
				reward=false
				road.agreed=false
				road.leave()
				if index>=limit():
					g.sound.play("win")
					g.panel("trail_final")
				elif route==0 and index in road.UNLOCK:
					g.note("Открыта новая история   ·   Кампания → Другая весть",4.)
				else:g.note("Следующая весть   ·   "+road.goal(),4.)
		"trail_go","trail_pin":
			if g.page=="" and active and cleared and not done:
				guided=not guided
				if guided:g.destination=next_goal()
				else:g.destination=null
	return true

func xp_reward()->int:
	return 47 if index%4==3 else 24

func silver_reward()->int:
	return (16 if index%4==3 else 7)+(0 if skipped else 8)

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
	if step==PARTS:
		seal()
		return
	g.gift=gift
	g.spawn_stage(0,false,true)
	g.panel("")
	g.update_camera(1.)
	prepare()
	g.note(Story.REGIONS[index/4]+"   ·   "+Story.JOURNEYS[index].name,2.4)

func seal():
	lock.start(index)
	g.panel("trail_lock")

func draw(h):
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

func prepare():
	# One continuous route through the area. A save restarts only the current encounter.
	kind=Story.JOURNEYS[index].steps[step]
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
	if kind in ["lights","relic","seal"]:
		var marks=[destination,Vector2(-x*11,z*(6+seed_value%9)),Vector2(x*(7+seed_value%6),-z*(5+seed_value%7))]
		if seed_value%2==1:marks.reverse()
		if kind=="seal":marks=[marks[1],marks[2],marks[0]]
		for q in marks:objective(kind,q)
	elif kind in ["escort","ward"]:
		var at:=base.move_toward(destination,1.8)
		convoy=marker(kind,at)
		convoy.rotation.y=atan2(destination.x-at.x,destination.y-at.y)
		objective("exit",destination)
	else:
		objective({"hunt":"chest","ambush":"chest","boss":"chest","escape":"escape","rescue":"rescue"}[kind],destination)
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
		if role=="warden":f.title=Story.JOURNEYS[index].boss
		var strength:=1.+.06*(index/4)+.04*mini(8,index)
		if index>=36:
			strength=1.+.08*(index%4)+.04*(index/4-9)+.048*g.town.combat_rank()
		f.maximum=roundi(HP[role]*strength)
		f.hp=f.maximum
		f.active=true
	if kind=="boss":g.sound.play("boss")

func next_goal()->Vector2:
	var here:Vector2=g.xz(g.hero.position)
	if convoy!=null:
		var where:Vector2=g.xz(convoy.position)
		return where.move_toward(destination,1.65)
	var target=destination
	var nearest:=INF
	for item in points:
		if item.used:continue
		if kind=="seal":return item.at
		var dist:float=item.at.distance_squared_to(here)
		if dist<nearest:
			target=item.at
			nearest=dist
	return target

func tick(dt:float):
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
			pos=pos.move_toward(destination,dt*(3.25 if kind=="escort" else 2.85))
			convoy.position=g.floor_pos(pos)
		if cleared and pos.distance_to(destination)<1.15 and here.distance_to(destination)<2.4:finish()
		return
	# Fires weaken the enemy and fragments restore mana even during battle.
	if not cleared and kind not in ["lights","relic","escape","rescue"]:return
	for i in points.size():
		var target=points[i]
		if target.used or (kind=="seal" and i!=completed):continue
		if here.distance_squared_to(target.at)<=2.4:
			target.used=true
			target.model.activate()
			completed+=1
			g.sound.play("loot")
			g.ring(target.at,1.7,Color("f9d479"),.63)
			if kind=="rescue":g.invulnerable=maxf(4.,g.invulnerable)
			if kind=="relic":
				g.powder_cd=0.
				g.mana=g.max_mana
				g.hp=minf(g.max_hp,g.hp+14)
			if kind=="lights":
				for f in g.foes:
					if not f.dead:f.stun=maxf(f.stun,1.55)
			if guided:g.destination=next_goal()
	if (cleared or kind=="escape") and completed==points.size():finish()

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
	g.sound.play("signal" if step==5 else "loot")
	g.ring(g.xz(g.hero.position),2.3,Color("8affd6"),.45)

func advance():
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
	if step==PARTS:
		seal()
		return
	prepare()
	var tips={"seal":"Руны отмечены камнями от одного до трёх", "ambush":"После первого отряда нападут со спины",
		"ward":"Не подпускай гнолов к святыне", "escort":"Зачисти путь и держись рядом со спутником",
		"boss":"Перекат поможет уйти из круга удара", "escape":"Прорвись к порталу сквозь ловушки",
		"relic":"Осколок сразу возвращает порох и ману", "rescue":"Открой клетку в бою для четырёх секунд защиты",
		"lights":"Огонь оглушит весь отряд", "hunt":"Сначала разбей охрану сундука"}
	g.note(tips[kind],2.2)

func draw_task(h,y:int):
	if step>=PARTS:return
	var w:float=h.size.x
	var title:String="Глава %02d   ·   "%(index-first()+1)+Story.REGIONS[index/4]
	h.grad(Rect2(81,y-14,308,28),Color("0a1119c0"),Color("0a111900"))
	h.words(title,Vector2(94,y),17,Color("f8dba4"),h.BODY,0.)
	var color:Color=Color("9ce5df") if cleared else Color("f5cd91")
	if g.tracker.collapsed():
		g.tracker.ui.short(h,Vector2(22,190))
	else:
		_task_card(h,color)
	if done or not cleared and kind not in ["escape","lights","relic","rescue"]:return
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
	if cleared and h.in_play_area(at):h.zones["trail_pin"]=Rect2(at-Vector2.ONE*34,Vector2.ONE*68)

func _task_card(h,color:Color):
	var center:=Vector2(156,231)
	var plate:=Rect2(22,190,270,82)
	h.draw_colored_polygon(h.bevel(plate,11),Color("0a1119dc"))
	h.rim(plate,11,color,h.BRASS)
	var tip:String=LABEL[kind]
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
	if cleared:
		h.zones["trail_go"]=plate
		hint="Коснись здесь, чтобы подойти" if not guided else "В пути   ·   Стик прервёт движение"
	if done:
		tip="Этап пройден"
		hint="Путь открыт"
	g.wild.atlas._fit(h,"%d/6   ·   "%(step+1)+tip,center+Vector2(0,-15),247.,21,h.IVORY)
	g.wild.atlas._fit(h,hint,center+Vector2(0,11),247.,17,color)
	var tab:=Rect2(296,190,60,82)
	g.tracker.ui.panel(h,tab)
	g.tracker.ui._chevron(h,tab.get_center(),false)
	h.zones["track16_fold"]=tab
