extends RefCounted

# Supply is an offset from a town's normal stores. It is consumed over
# council turns, not wall time. Combat, estates and cargo share this ledger.
const SECTION:="realm15"
const ROAD:="r15_convoy"
const RELIEF:=1
const RAID:=2
const CYCLE:=300.
const Ranges=preload("res://wild/packs/ranges.gd")
const FORMS:=[[Ranges.FLANK,Ranges.PROWL],[Ranges.WEDGE,Ranges.BOUND],[Ranges.RANK,Ranges.RELAY],[Ranges.ORBIT,Ranges.CIRCLE]]
const COUNTERS:=[
	"Рыси заходят с флангов. Ударь одну, пока не сомкнулись клещи.",
	"Волки идут клином. Подставь под рывок скалу и ударь сбоку.",
	"Скорпионы чередуют залпы. Выходи из линии огня боковым шагом.",
	"Виверны кружат. Держись с краю и не дай им взять тебя в кольцо."
]
const HERDS:=[
	["Рыси Серого лога","lynx",[[4,41,-18],[0,-9,42],[1,-38,-28]]],
	["Волчий дозор","frost",[[27,35,19],[6,-38,10],[11,42,-7]]],
	["Янтарная стая","sting",[[7,42,-14],[10,-35,22],[13,-27,37]]],
	["Выводок пепла","drake",[[15,34,37],[30,36,-23],[34,-40,5]]]]
const SCENTS:=["Следы когтей на коре","Ледяная шерсть у брода","Следы хвостов в пыли","Пепел на склоне"]
var g
var w
var c
var area:=0
var stores:=[]
var jobs:=[]
var marks:=[]
var convoy:={}
var cart:=preload("res://life/convoy.gd").new()
var patrol:=-1
var risk:=0.
var epoch:=-1
var msg:=""
var confirm:=""
var warning:=false

func _notice(text:String,bad:=false):
	msg=text
	warning=bad
	confirm=""

func _save(text:String):
	_notice(text)
	g.sound.play("loot")
	g.save_game()

func _ints(cfg,key:String,n:int,start:int,lo:int,hi:int)->Array:
	var result:=[]
	result.resize(n)
	result.fill(start)
	var arr=cfg.get_value(SECTION,key,[])
	if arr is Array:
		for j in mini(n,arr.size()):
			if arr[j] is int and arr[j]>=lo and arr[j]<=hi:result[j]=arr[j]
	return result

func _area(i:int)->bool:return i>=0 and i<stores.size()
func _valid_site(i:int,p:Vector2)->bool:
	if not _area(i) or not p.is_finite() or not w.inside(p) or w.region(p)!=i or not w.data.land(p):return false
	var radius:float=p.distance_to(w.center(i))
	return radius>=27. and radius<=42.

func _routes_read(cfg):
	stores=_ints(cfg,"stores",w.count(),0,-3,3)
	jobs=_ints(cfg,"jobs",w.count(),-1,-1,c.turn)
	marks=_ints(cfg,"marks",HERDS.size(),-1,-1,cycle())
	var tracking=cfg.get_value(SECTION,"tracking",[])
	if tracking is Array and tracking.size()==2 and tracking[0] is int and tracking[1] is int:
		if tracking[0]>=0 and tracking[0]<HERDS.size() and tracking[1]>=0 and tracking[1]<=cycle():
			patrol=tracking[0]
			epoch=tracking[1]
	var t=cfg.get_value(SECTION,"risk",0.)
	if (t is float or t is int) and is_finite(float(t)):risk=clampf(float(t),0.,20.)
	var job=cfg.get_value(SECTION,"convoy",[])
	if job is Array and job.size()==4 and job[0] is int and job[1] is int and job[2] is Vector2 and job[3] is int:
		if job[0] in [RELIEF,RAID] and _valid_site(job[1],job[2]) and job[3] in [0,1,2]:
			convoy={"task":job[0],"region":job[1],"site":job[2],"stage":job[3]}
	if not convoy.is_empty() and convoy.stage==1:
		var camp=w.packs._ambushes.get(ROAD)
		if camp==null or camp.pos!=convoy.site:convoy.stage=0
	if convoy.is_empty() or convoy.stage!=1:w.packs._ambushes.erase(ROAD)

func _routes_write(cfg):
	for k in ["stores","jobs","marks"]:cfg.set_value(SECTION,k,get(k).duplicate())
	if patrol>=0:cfg.set_value(SECTION,"tracking",[patrol,epoch])
	if risk>0. and not convoy.is_empty():cfg.set_value(SECTION,"risk",risk)
	if not convoy.is_empty():cfg.set_value(SECTION,"convoy",[convoy.task,convoy.region,convoy.site,convoy.stage])

func supply(i:int)->int:return stores[i] if _area(i) else 0
func fee(i:int)->int:return -supply(i)*(8 if supply(i)<0 else 3)
func _shift(i:int,amount:int):
	if _area(i):stores[i]=clampi(stores[i]+amount,-3,3)

func deliver(i:int,load_size:=1):
	if not _area(i):return
	_shift(i,load_size)
	if c.damage[i]>0:
		c.damage[i]=maxi(0,c.damage[i]-5*load_size)
		c._mark(i)

func blockade(i:int,fell:bool):
	_shift(i,-2 if fell else -1)
	# Other towns on the same trade route receive fewer wagons, too.
	_shift(g.life.shop.destination(i),-1)

func turn_tick(focus:int,fallen_city:bool):
	for i in stores.size():
		if c.danger[i]>=2:
			_shift(i,-1)
		elif stores[i]>0:
			if c.damage[i]>0:
				c.damage[i]=maxi(0,c.damage[i]-10)
				c._mark(i)
			_shift(i,-1)
		elif stores[i]<0 and c.turn%2==0 and c.damage[i]<60:_shift(i,1)
	if c.danger[focus]==0:blockade(focus,fallen_city)
	g.events17.advance()

func event(kind:String,region:int,detail:String):
	if not _area(region) or not g.has_save:return
	if kind=="contract":
		if detail in ["escort","supply"]:deliver(region,2)
		elif detail=="hunt":_shift(region,1)

func cycle()->int:
	var season:=maxi(0,g.watch.day()-1)/6 if g.trail.progress(0)>=20 else 0
	return maxi(0,floori(w.travel_time/CYCLE)+season)
func herd_region(i:int,k:int)->int:return HERDS[i][2][k%3][0]
func herd_point(i:int,k:int)->Vector2:
	var a:Array=HERDS[i][2][k%3]
	return w.center(a[0])+Vector2(a[1],a[2])

# Migrants are outdoor packs (f prefix) and must leave an arena slot free.
# Unique IDs let a previously engaged group finish its fight when the rest
# migrate. The new leader cannot pay the previous cycle's bounty twice.
func migrant(p:Vector2)->Dictionary:
	var k:=cycle()
	for i in HERDS.size():
		if marks[i]>=k:continue
		var pos:=herd_point(i,k)
		if p.distance_squared_to(pos)>w.packs.LOAD_DISTANCE**2:continue
		var role:String=HERDS[i][1]
		var roles:=[role,role]
		if i>=2:roles.append(role)
		return {"key":"fm15_%d_%d"%[i,k],"pos":pos,"roles":roles,"area":herd_region(i,k),"elite":true,
			"herd":i,"period":k,"line":FORMS[i][0],"habit":FORMS[i][1],"guest":false,
			"dir":pos.direction_to(herd_point(i,k+1)),"seed":float((i+k)%7)*.89}
	return {}

func outfit(f:Dictionary,job:Dictionary):
	if job.key==ROAD:
		f.title=("Наёмник обоза" if convoy.get("task",0)==RAID else "Налётчик")+" · "+str(f.level)
	if job.has("herd"):
		f.pack.herd=job.herd
		f.pack.period=job.period
		if f.pack.member==0:f.title=HERDS[job.herd][0]+" · "+str(f.level)

func fallen(f):
	if not w.active or not f.has("pack"):return
	var pack:Dictionary=f.pack
	if f.has("eclipse") and g.dangers.last[f.eclipse.id]<f.eclipse.epoch:
		deliver(pack.region,2)
		c.danger[pack.region]=maxi(0,c.danger[pack.region]-1)
		c._mark(pack.region)
		c._news(w.hub_name(pack.region)+" · Босс пал. Доставлены два обоза с припасами.")
	if not pack.has("herd") or pack.member!=0 or marks[pack.herd]>=pack.period:return
	marks[pack.herd]=pack.period
	deliver(pack.region)
	g.life.reputation[pack.region]+=1
	g.town.data.silver+=9
	if patrol==pack.herd and epoch==pack.period:_unpin()
	g.note("Вожак повержен · +9 серебра, +1 к славе и запасам",3.)

func _unpin():
	if patrol>=0:
		var p:=herd_point(patrol,epoch)
		if w.waypoint==p:w.waypoint=null
		if w.travel_target==p:w.stop_walk()
	patrol=-1
	epoch=-1

func _peace()->bool:
	return not (g.siege.active or g.locals.hostile() or g.trail.active or (w.active and w.danger()) or g.life.is_escort())

func _walk(point:Vector2,tip:String):
	if not w.active:
		var here:int=g.locals.area()
		w.last_hp=g.hp/g.max_hp
		w.last_mp=g.mana/g.max_mana
		w.remaining=g.potions
		w.enter(w.center(here)+w.START,true)
	w.waypoint=point
	w.navigate(point)
	g.panel("")
	g.note(tip+"  ·  %d м"%ceili(w.pos().distance_to(point)),3.4)
	g.save_game()

func track(i:int):
	if marks[i]>=cycle():return _notice("Вожак уже побеждён. Дождись следующего перехода.")
	if not _peace() or not convoy.is_empty():return _notice("Сначала выйди на поверхность и закончи бой или дело обоза.",true)
	patrol=i
	epoch=cycle()
	_walk(herd_point(i,epoch),SCENTS[i])

func _point(i:int)->Vector2:
	var center:Vector2=w.center(i)
	var to:Vector2=center.direction_to(w.center(g.life.destination(i)))
	if g.world26.profile(i).get("route",false):to=to.rotated(PI*.59)
	var best:=Vector2.INF
	var highest:=-INF
	for n in 36:
		var v:=to.rotated(((n+1)/2)*PI/18.*(-1 if n%2 else 1))
		for radius in [31.,36.,29.]:
			var p:Vector2=center+v*radius
			if not _valid_site(i,p) or not w.chunks.has(w.cell(p)) or not w.valid(p,1.15):continue
			if not w.data.land(p-v*3.) or not w.data.land(p+v*3.):continue
			var safe:float=minf(18.,p.distance_to(w.packs.lair(i)))
			for s in w.tales.sites():safe=minf(safe,p.distance_to(s.pos))
			for group in w.packs._ambushes.values():safe=minf(safe,p.distance_to(group.pos)*.65)
			for f in g.foes:
				if not f.dead:safe=minf(safe,p.distance_to(g.xz(f.node.position)))
			if safe<8.:continue
			var score:=safe+to.dot(v)*3.
			if score>highest:
				highest=score
				best=p
				if score>20.:return best
	return best

func _collected()->bool:return not convoy.is_empty() and convoy.stage==2
func _near_wagon()->bool:return w.active and not convoy.is_empty() and not w.sail() and w.pos().distance_to(convoy.site)<3.6

func route(task:int):
	if not _peace() or not convoy.is_empty() or not g.domain.near_city() or area!=g.locals.area():
		return _notice("Договоры заключают в своём городе вне боя. Сначала заверши прежний рейс.",true)
	if g.domain.surcharge(area)>=20:return _notice("Дозор перекрыл тракт. Снизь розыск до первой ступени.",true)
	if task==0:
		if not g.life.order.is_empty() or g.life.cooldown[area]>0.:return _notice("Доска занята другим поручением или ждёт новых заказов.",true)
		g.life.order=g.life.offer(area,2)
		g.life.order.event=(area+c.turn)%g.life.Lore.EXPEDITION.size()
		_unpin()
		_walk(w.center(g.life.order.to),"Веди повозку · выбери действие при встрече в пути")
		return
	if jobs[area]==c.turn:return _notice("Следующий обоз отправится после хода Совета.",true)
	if task==RAID and confirm!="raid":
		confirm="raid"
		warning=true
		msg="Напасть на купцов? Потеряешь доверие двух городов и получишь розыск. Нажми ещё раз."
		return
	_unpin()
	if not w.active:
		w.last_hp=g.hp/g.max_hp
		w.last_mp=g.mana/g.max_mana
		w.remaining=g.potions
		w.enter(w.center(area)+w.START,true)
	var p:=_point(area)
	if not p.is_finite():
		g.panel("realm15")
		return _notice("Дорога занята. Подойди ближе к городским воротам.",true)
	risk=0.
	convoy={"task":task,"region":area,"site":p,"stage":0}
	jobs[area]=c.turn
	g.events17.bind()
	if task==RAID:
		var target:int=g.life.destination(area)
		for i in [area,target]:
			g.domain._offend(i,g.domain.TURN*(2 if i==area else 1),32.)
			g.life.reputation[i]=maxi(0,g.life.reputation[i]-2)
		c._relation(c.owner(area),-2)
		c._news(w.hub_name(area)+" · Купцы опознали налётчика. Стража объявила розыск.")
	_walk(p,("Одолей охрану и забери груз" if task==RAID else "Отбей налёт и подойди к повозке"))

func _fight():
	var roles:=["guard","archer"] if convoy.task==RAID else ["scout","worker"]
	if w.level(convoy.region)>=12:roles.append("stalker" if convoy.task==RAID else "shaman")
	convoy.stage=1
	roles=g.events17.raiders(roles)
	w.packs._ambushes[ROAD]={"pos":convoy.site,"roles":roles}
	w.packs._next_scan=0.
	if w.travel_target==convoy.site:w.stop_walk()
	g.ring(convoy.site,2.,Color("ffad60"),1.)
	g.note("Через 20 с купцы позовут подмогу!" if convoy.task==RAID else "Охраняй телегу. Вдали от тебя налётчики портят товар.",3.6)
	g.save_game()

func _release():
	risk=0.
	var p:Vector2=convoy.site
	if w.waypoint==p:w.waypoint=null
	if w.travel_target==p:w.stop_walk()
	cart.clear()
	convoy={}

func abandon():
	if convoy.is_empty():return
	if not _peace():return _notice("Сначала отступи из боя.",true)
	if confirm!="leave":
		confirm="leave"
		warning=true
		msg="Бросить обоз? Город потеряет припасы. Розыск сохранится. Нажми ещё раз."
		return
	for f in g.foes:
		if not f.dead and f.has("pack") and f.pack.group==ROAD and f.active:
			return _notice("Сначала отступи от обоза.",true)
	# Clean only this party. Quest encounters share the ambush registry.
	w.packs._ambushes.erase(ROAD)
	for i in range(g.arrows.size()-1,-1,-1):
		var actor=g.arrows[i].source
		if actor!=null and actor.has("pack") and actor.pack.group==ROAD:g.arrows.remove_at(i)
	for i in range(g.foes.size()-1,-1,-1):
		var f=g.foes[i]
		if f.has("pack") and f.pack.group==ROAD:
			f.node.hide()
			f.node.queue_free()
			g.foes.remove_at(i)
	_shift(convoy.region,-1)
	g.events17.picked_up(true)
	_release()
	_save("Обоз пропал в пути. Запасы уменьшились.")

func collect():
	if not _collected() or not _near_wagon():return
	if w.danger():return _notice("Сначала отбей оставшихся врагов.",true)
	var i:int=convoy.region
	var raid:bool=convoy.task==RAID
	var next:int=g.life.destination(i)
	var spoiled:=risk>=20.
	var homeward:bool=g.events17.picked_up(false)
	_release()
	var coin:int=17+w.tier(i)
	var mat:int=w.resources(i)[0]
	var cargo:=[]
	var text:=""
	if raid:
		coin+=12
		cargo=[0,0,0,0,0,0]
		cargo[mat]=3
		_shift(i,-2)
		_shift(next,-1)
		c.danger[i]=mini(3,c.danger[i]+1)
		text="Добыча · %d серебра и %s ×3 · торговля нарушена"%[coin,g.gear.label(mat).to_lower()]
	else:
		deliver(i,1 if spoiled else 2)
		if not spoiled:deliver(next)
		c._earn(1)
		g.domain.heat[i]=maxf(0.,g.domain.heat[i]-g.domain.TURN)
		g.life.reputation[i]+=2
		g.life.reputation[next]+=1
		c._relation(c.owner(i),1)
		if spoiled:
			coin=maxi(1,coin/2)
			text="Купцы целы. Часть груза пропала · +%d серебра и +1 к запасам"%coin
		else:text="Дорога свободна · %d серебра и +2 к славе · запасы пополнены"%coin
	c._news(w.hub_name(i)+" · "+text)
	c._mark(i)
	g.emit_event("caravan",i,"raid" if raid else "rescue")
	g.panel("")
	g.sound.play("loot")
	w.gain(28+w.tier(i),coin,cargo)
	g.note("Купцы спасены · проведи обоз к воротам пешком" if homeward else text,4.)

# Commit the stage before the final guard drops loot. A save taken on
# the killing blow must never resurrect the ambush on the next launch.
func road_cleared():
	if convoy.is_empty() or convoy.stage!=1:return
	convoy.stage=2
	g.note("Путь свободен. Подойди к повозке и коснись её названия.",3.)

func follow_road():
	if not _peace() or convoy.is_empty():return _notice("Выйди на поверхность и заверши бой.",true)
	if _collected() and _near_wagon():return collect()
	_walk(convoy.site,"Вернись к повозке")

func enter():
	cart.clear()

# Pressure builds only when an ambusher is actually present. Pausing,
# changing areas and streaming a distant party never advance the clock.
func _risk_tick(dt:float,distance:float):
	if convoy.stage!=1 or risk>=20. or not w.packs._ambushes.has(ROAD):return
	var raid:bool=convoy.task==RAID
	if not raid and distance<4.5:return
	for f in g.foes:
		if f.dead or not f.has("pack") or f.pack.group!=ROAD:continue
		if not raid and g.xz(f.node.position).distance_squared_to(convoy.site)>36.:continue
		risk=minf(20.,risk+dt)
		if risk<20.:return
		if raid:
			w.packs._ambushes[ROAD].roles.append("scout")
			w.packs._next_scan=0.
			g.note("На звук рога прибежал дозорный!",3.)
		else:g.note("Налётчики испортили часть груза. Спаси купцов!",3.)
		g.ring(convoy.site,2.4,Color("ff9461"),.81)
		g.save_game()
		return

func step(dt:float):
	if not w.active or not g.has_save or g.page!="" or g.hp<=0. or dt<=0.:return
	if patrol>=0 and epoch!=cycle():
		var relevant:bool=w.waypoint==herd_point(patrol,epoch)
		_unpin()
		if relevant:g.note("Стая ушла. Разведчики отметили новый след в книге земель.",3.)
	if convoy.is_empty():return
	var distance:float=w.pos().distance_to(convoy.site)
	if distance>26.:
		if is_instance_valid(cart.wagon):cart.wagon.hide()
		return
	if not is_instance_valid(cart.wagon) or cart.wagon.get_parent()!=w.root:
		cart.clear()
		cart._build(w.root)
		cart.wagon.position=g.floor_pos(convoy.site)
		g.aim(cart.wagon,convoy.site.direction_to(w.center(convoy.region)))
		cart.porter.walking(false)
	cart.wagon.show()
	if convoy.stage==0 and distance<8.5 and not w.sail():_fight()
	elif convoy.stage==1:_risk_tick(dt,distance)

func hud(h):
	if not w.active or convoy.is_empty() or not is_instance_valid(cart.wagon) or not cart.wagon.visible:return
	var pos:Vector3=cart.wagon.position+Vector3.UP*2.25
	if not g.camera.is_position_in_frustum(pos):return
	var p:Vector2=g.camera.unproject_position(pos)
	if p.x<225 or p.x>h.size.x-280 or p.y<144 or p.y>h.size.y-160:return
	var active:bool=_collected() and _near_wagon() and not w.danger()
	if active:
		var rect:=Rect2(p-Vector2(122,28),Vector2(244,56))
		for zone in h.zones.values():
			if zone.intersects(rect):
				p.y-=62.
				break
		h.button("realm15_collect","Забрать добычу" if convoy.task==RAID else "Спасти обоз",p,244,true,56)
	else:
		h.draw_rect(Rect2(p-Vector2(68,15),Vector2(136,30)),Color("101c23dd"))
		var text:="Обоз"
		if convoy.stage==1:
			var left:=ceili(20.-risk)
			text="Засада" if left==0 else ("Дозор · %d с"%left if convoy.task==RAID else "Груз · %d%%"%(100-ceili(5.*risk)))
			var safe:bool=convoy.task==RELIEF and w.pos().distance_to(convoy.site)<4.5
			h.draw_rect(Rect2(p+Vector2(-68,15),Vector2(136*(1.-risk/20.),4)),Color("77e9cb") if safe else Color("ff916a"))
		h.words(text,p,18,h.GOLD)
