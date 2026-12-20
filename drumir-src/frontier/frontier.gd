extends RefCounted

const Friend=preload("res://frontier/companions.gd")
const Party=preload("res://frontier/party.gd")
const PETS:=[0,3,1,5,2,2,5,3,1,4,3,1,0,5,4,0,2,1,2,5,4,4,0,5,2,1,3,1,3,4,0,3,2,4,5,0]
const PREY:=["boar","sting","frost","shade","weaver","treant","drake","boar","mantis","marsh","ember","frost"]
const QUARRY:=["Секач","Скорпион","Волк","Сборщик душ","Ткач","Древень","Виверна","Секач","Богомол","Краб","Голем","Волк"]
const FISH:=["Морской ёрш","Рифовый окунь","Ночная камбала","Крылатка","Полосатый тунец","Пятнистый бычок","Голубая форель","Лунная игла","Жемчужный карп","Солнечный скат","Коралловый угорь","Золотая кефаль"]
const CALLS:=["Замереть","Подманить","Угостить"]
const SIGNS:=["Прижался к земле. Сохраняй тишину.","Ищет тебя взглядом. Позови тихо.","Принюхивается. Нужна еда."]
var g
var w
var panel=preload("res://frontier/panel.gd").new()
var party=Party.new()
var camp:=-1
var spot:=Vector2.ZERO
var rescued:=false
var watch:=[]
var warm:=false
var animal
var trail=preload("res://frontier/traces.gd").new()
var schools:={}
var food:=0
var wins:=0
var catch_count:=[]
var tab:=0
var chosen:=0
var note:=""
var trust:=0
var waiting:=false
var cast_time:=0.
var cast_step:=0
var center:=.5
var precision:=true
var hook:=0.
var fish_id:=0
var home:="adventure"
var close_delay:=0.
var scan:=0.
var pulse:=0.

func setup(game):
	g=game
	w=g.wild
	party.g=g

func _release():
	trail.clear()
	if animal and is_instance_valid(animal.actor):
		animal.actor.hide()
		animal.actor.queue_free()
	animal=null

func fresh():
	party.reset()
	panel.close()
	_release()
	schools.clear()
	watch.resize(w.count())
	watch.fill(0.)
	catch_count.resize(FISH.size())
	catch_count.fill(0)
	camp=-1
	spot=Vector2.ZERO
	rescued=false
	food=0
	wins=0
	_reset()

func _reset():
	warm=false
	trust=0
	waiting=false
	cast_step=0
	cast_time=0.
	tab=0
	chosen=0
	scan=0.
	note=""
	pulse=0.
	close_delay=0.
	home="adventure"

func _num(cfg,key:String,initial:int,limit:int)->int:
	var n=cfg.get_value("frontier",key,initial)
	return clampi(n,initial,limit) if n is int else initial

func _read_list(cfg,key:String,out:Array,initial:int,limit:int):
	var values=cfg.get_value("frontier",key,[])
	if not values is Array:return
	for i in mini(out.size(),values.size()):
		if values[i] is int:out[i]=clampi(values[i],initial,limit)

func read_save(cfg):
	fresh()
	if not cfg.has_section("frontier"):return
	food=_num(cfg,"food",0,99999)
	wins=_num(cfg,"wins",0,999999)
	_read_list(cfg,"xp",party.xp,-1,Party.RANK[-1])
	_read_list(cfg,"fish",catch_count,0,99999)
	_read_list(cfg,"until",watch,0,ceili(w.travel_time)+180)
	for i in 2:
		var id:=_num(cfg,"slot%d"%i,-1,8)
		if id>=0 and int(id>=6)==i and party.xp[id]>=0:party.slots[i]=id
		party.locks[i]=_num(cfg,"cooldown%d"%i,0,100)*.1
	var saved=cfg.get_value("frontier","schools",{})
	if saved is Dictionary:
		for key in saved:
			var info=saved[key]
			if key is Vector2i and info is Array and info.size()==2 and info[0] is int and info[1] is int and info[0]>w.travel_time and info[0]<=ceili(w.travel_time)+90 and info[1] in [1,2,3]:
				schools[key]=info.duplicate()
	var place=cfg.get_value("frontier","spot",Vector2.INF)
	var area:=_num(cfg,"camp",-1,w.count()-1)
	if area>=0 and place is Vector2 and place.is_finite() and w.inside(place) and w.data.land(place) and w.region(place)==area and place.distance_to(w.center(area))>=23.:
		camp=area
		spot=place
		rescued=cfg.get_value("frontier","rescued",false)==true

func write(cfg):
	for k in schools.keys():
		if schools[k][0]<=w.travel_time:schools.erase(k)
	var ends:=[]
	for x in watch:ends.append(ceili(x) if x>w.travel_time else 0)
	var data:={"schools":schools.duplicate(true),"food":food,"wins":wins,"xp":party.xp.duplicate(),"fish":catch_count.duplicate(),"until":ends,
		"camp":camp,"spot":spot,"rescued":rescued}
	for i in 2:
		data["slot%d"%i]=party.slots[i]
		data["cooldown%d"%i]=ceili(party.locks[i]*10.)
	for key in data:cfg.set_value("frontier",key,data[key])

func region()->int:
	if w.active:return w.region(w.pos())
	return g.locals.region if g.locals.active else 0

func ground()->int:return camp if camp>=0 else region()

func safe()->bool:
	return g.hp>0. and not g.siege.active and (g.in_city or (w.active and not w.danger()) or (g.locals.active and not g.locals.hostile()))

func open():
	if not g.has_save or g.hp<=0:return
	home=g.page
	if w.active:w.stop_walk()
	if g.locals.active:g.locals.stop()
	chosen=PETS[ground()]
	if w.sail():tab=1
	elif camp!=-1 or not w.active:tab=0
	elif tab==1:tab=0
	if tab==2 and party.slots[0]!=-1:chosen=party.slots[0]
	_show(tab)

func _show(i:int):
	tab=i
	waiting=false
	note=""
	g.panel("frontier")
	panel.preview(self)

func back():
	panel.close()
	waiting=false
	warm=false
	g.panel(home)

func _travel(p:Vector2,text:String):
	panel.close()
	g.panel("")
	w.waypoint=p
	w.navigate(p)
	g.note(text,3.8)
	g.save_game()

func _outdoors()->bool:
	if not safe():
		note="Выйди из боя и вернись в город или в открытый мир."
		return false
	if not w.active:w.enter(w.center(region())+w.START)
	return true

# The city wall has a 22 m protection radius. The hunting site needs land
# outside it, away from a den and any scripted combat. Try several bearings.
func _find(i:int)->Vector2:
	for radius in [29.,26.,32.,24.]:
		for n in 32:
			var angle:float=i*1.939+wins*.775+n*2.4+2.74
			var p:Vector2=w.center(i)+Vector2.from_angle(angle)*radius
			if not w.inside(p) or w.region(p)!=i or not w.data.land(p) or p.distance_to(w.packs.lair(i))<17. or not w.valid(p,.7):continue
			var good:=true
			for s in w.tales.sites():
				if s.pos.distance_to(p)<9.:good=false
			if good:return p
	return Vector2.INF

func _start_hunt():
	if camp<0:
		if watch[region()]>w.travel_time:
			note="Здесь тихо. Ищи следы в другом регионе."
			return
		if not _outdoors():return
		var p:=_find(region())
		if p==Vector2.INF:
			note="След затерялся. Поищи у соседнего города."
			if g.page!="frontier":g.note(note)
			return
		spot=p
		camp=region()
		rescued=false
		trust=0
	elif not _outdoors():return
	warm=rescued
	scan=0.
	pulse=0.
	_travel(spot,"Подойди к зверю" if rescued else "По следу   ·   "+QUARRY[w.biome(camp)]+" у логова")

func _group()->String:return "trail%d_%d"%[camp,wins]

func _quarry()->Dictionary:
	for f in g.foes:
		if not f.dead and f.get("pack",{}).get("group","")==_group():return f
	return {}

func _cancel():
	if camp==-1:return
	var prey:=_quarry()
	if not prey.is_empty():
		if prey.active:
			note="Сначала уйди от преследования."
			return
		prey.node.hide()
		prey.node.queue_free()
		g.foes.erase(prey)
	if w.waypoint==spot:w.waypoint=null
	_release()
	camp=-1
	rescued=false
	warm=false
	trust=0
	chosen=PETS[ground()]
	g.save_game()
	panel.preview(self)

func _track(dt:float):
	if not w.active or camp==-1:return
	var range_m:float=w.pos().distance_to(spot)
	close_delay=maxf(0.,close_delay-dt)
	if range_m>21.:
		_release()
		return
	if not rescued:trail.show(w,camp,spot,w.travel_time)
	if animal and is_instance_valid(animal.actor) and not animal.actor.is_queued_for_deletion():
		animal.update(dt,0.)
		g.aim(animal.actor,spot.direction_to(w.pos()))
	pulse-=dt
	if pulse<=0.:
		g.ring(spot,.96,Friend.TINT[PETS[camp]],1.1)
		pulse=1.26
	scan-=dt
	if scan>0.:return
	scan=.24
	if rescued:
		if not animal or not is_instance_valid(animal.actor) or animal.actor.is_queued_for_deletion():
			animal=Friend.new()
			animal.make(g.units,PETS[camp],g.shadow_mesh)
			animal.actor.position=g.floor_pos(spot)
		if warm and close_delay<=0. and range_m<4.3 and not w.sail() and not w.danger() and g.page=="" and g.state in ["idle","run"]:
			warm=false
			chosen=PETS[camp]
			w.stop_walk()
			home=""
			_show(0)
		return
	if w.sail():return
	var prey:=_quarry()
	if not prey.is_empty():
		if range_m<5. and prey.node.position.distance_to(g.hero.position)<7. and w.pos().distance_to(w.center(camp))>22.:
			prey.active=true
			w.stop_walk()
		return
	var n:=0
	for f in g.foes:
		if not f.dead:n+=1
	if n>=w.packs.MAX_LIVE:return
	# Non-story group. Killing a tracked animal cannot advance scripted ambushes.
	var a:={"pos":spot,"area":camp,"roles":[PREY[w.biome(camp)]],"key":_group()}
	if w.packs._spawn(a,0,_group()+"/0"):
		prey=g.foes.back()
		prey.title="След  ·  "+prey.title
		prey.pack.wait=999.
		prey.pack.goal=prey.pack.home

func kill(f:Dictionary):
	for id in party.slots:
		if id>=0:party.earn(id,3 if f.kind=="boss" else 1)
	if camp<0 or rescued or not w.active or f.get("pack",{}).get("group","")!=_group():return
	rescued=true
	trail.clear()
	close_delay=1.25
	warm=true
	scan=0.
	wins+=1
	watch[camp]=w.travel_time+145.
	food=mini(99999,food+1)
	g.gear.materials[2]+=1
	g.note("Зверь спасён   ·   Подойди к нему у метки",4.)
	# An imported pin can point at a newly added obstacle.
	if not w.valid(spot,.48):spot=f.pack.home
	# Keep the animal clear of the collapsing enemy model and the hero.
	var prev:=spot
	for j in 10:
		var q:=prev+Vector2.from_angle(-g.YAW+j*2.4)*1.93
		if not w.valid(q,.50) or not w.data.land(q) or w.region(q)!=camp:continue
		if q.distance_to(w.center(camp))<23. or q.distance_to(g.xz(f.node.position))<1.75:continue
		if q.distance_to(w.pos())<1.36 or not w.clear(prev,q,.23):continue
		spot=q
		if w.waypoint==prev:w.waypoint=spot
		break

func ready_to_tame()->bool:
	return rescued and w.active and not w.sail() and w.pos().distance_to(spot)<4.3 and safe()

func signal_id()->int:
	return 2 if trust==2 else (trust+camp+wins)%2

func _tame(i:int):
	if not ready_to_tame() or tab!=0:return
	if signal_id()!=i:
		trust=0
		note="Зверь отшатнулся. Попробуй снова."
		return
	if i!=2:
		trust+=1
		note="Он начинает тебе доверять."
		return
	if food<1:
		note="Нужна порция корма. Поймай рыбу в море."
		return
	food-=1
	var id:int=PETS[camp]
	var first:bool=party.xp[id]<0
	if first:party.xp[id]=0
	else:party.earn(id,5)
	if party.slots[0]!=id:party.choose(id)
	_cancel()
	chosen=id
	_show(2)
	note=Party.NAMES[id]+(" теперь в твоём отряде." if first else "   ·   Опыт +5")
	g.save_game()

func stock_at(tile:Vector2i)->int:
	if not schools.has(tile) or schools[tile][0]<=w.travel_time:return 3
	return 3-schools[tile][1]

func left()->int:
	return stock_at(w.cell(w.pos())) if w.sail() else 0

func _to_water():
	if not _outdoors():return
	var here:Vector2=w.pos()
	for radius in range(9,1260,12):
		for j in 48:
			var p:=here+Vector2.from_angle(TAU*j/48.)*radius
			if w.inside(p) and not w.data.land(p) and not w.data.land(p.move_toward(here,4.)) and stock_at(w.cell(p))>0 and w.cell(p)==w.cell(p.move_toward(here,1.)):
				_travel(p,"К воде   ·   Открой рыбалку, когда появится лодка")
				return
	note="Отметь место в море на карте."

func fish_total()->int:
	return catch_count.reduce(func(a,b):return a+b,0)

func local_fish()->int:
	var tile:Vector2i=w.cell(w.pos()) if w.active else Vector2i.ZERO
	return posmod(tile.x+2*tile.y+floori(w.travel_time/120.),6)

func spread()->float:return .16-cast_step*.021

func _cast():
	if not w.sail() or not safe() or waiting or left()<1:return
	cast_step=0
	cast_time=0.
	hook=0.
	fish_id=local_fish()
	precision=true
	waiting=true
	center=.37+.061*fish_id
	note="Нажми «Подсечь», когда поплавок над бирюзовой полосой."

func _pull():
	if not waiting or not w.sail() or tab!=1:return
	var miss:=absf(hook-center)
	if miss>spread():
		waiting=false
		note="Рыба сорвалась. Забрось ещё раз."
		return
	precision=precision and miss<=.075
	cast_step+=1
	if cast_step<3:
		center=.77 if center<=.5 else .23
		note="Удерживай леску. Следи за новой полосой."
		return
	waiting=false
	if precision:fish_id+=6
	catch_count[fish_id]=mini(99999,catch_count[fish_id]+1)
	var tile:Vector2i=w.cell(w.pos())
	if left()==3:schools[tile]=[ceili(w.travel_time)+90,0]
	schools[tile][1]+=1
	var reward:=3 if precision else 1
	food=mini(99999,food+reward)
	g.town.data.silver+=2*reward
	note="%s   ·   Корм +%d   ·   Серебро +%d"%[FISH[fish_id],reward,2*reward]
	g.save_game()

func _select():
	var id:=chosen
	if not safe():
		note="Менять отряд можно в безопасном месте."
		return
	if party.xp[id]<0:
		if id<6:
			note="Ищи следы в регионе «%s»."%w.hub_name(PETS.find(id))
			return
		if g.town.data.silver<Party.COST[id]:
			note="Нужно ещё %d серебра."%(Party.COST[id]-g.town.data.silver)
			return
		g.town.data.silver-=Party.COST[id]
		party.xp[id]=0
	party.choose(id)
	note=Party.NAMES[id]+(" идёт с тобой." if id in party.slots else " ждёт в лагере.")
	g.save_game()

func _feed():
	if chosen>=6 or party.xp[chosen]<0 or party.rank(chosen)>=5:return
	if food<=int(rescued):
		note="Последняя порция нужна спасённому зверю." if rescued else "Нужна рыба. Забрось удочку с лодки."
		return
	food-=1
	party.earn(chosen,2)
	note="Опыт +2   ·   Осталось корма %d"%food
	g.save_game()

func command(cmd:String)->bool:
	if not cmd.begins_with("fr_") or g.page!="frontier":return false
	if cmd=="fr_back":
		back()
		return true
	if cmd.begins_with("fr_tab"):
		var i:=int(cmd.right(1))
		if i in [0,1,2]:
			if i==0:chosen=PETS[ground()]
			_show(i)
	elif tab==0:
		match cmd:
			"fr_hunt":_start_hunt()
			"fr_cancel":_cancel()
			"fr_call0","fr_call1","fr_call2":_tame(int(cmd.right(1)))
	elif tab==1:
		match cmd:
			"fr_sea":_to_water()
			"fr_cast":_cast()
			"fr_pull":_pull()
	elif tab==2:
		if cmd.begins_with("fr_friend"):
			chosen=clampi(int(cmd.right(1)),0,8)
			panel.preview(self)
			note=""
		elif cmd=="fr_select":_select()
		elif cmd=="fr_feed":_feed()
	g.hud.queue_redraw()
	return true

func tick(dt:float):
	if g.page!="" or not g.has_save:return
	party.tick(dt)
	_track(dt)

func menu_tick(dt:float):
	if not waiting:return
	cast_time+=dt
	hook=1.-absf(fposmod(cast_time*(.56+fish_id*.027),2.)-1.)
	if cast_time>13.:
		waiting=false
		note="Косяк ушёл. Попробуй снова."
	g.hud.queue_redraw()

func draw(h):panel.draw(h,self)
