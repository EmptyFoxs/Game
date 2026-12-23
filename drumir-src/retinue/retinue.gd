extends RefCounted

const Bear=preload("res://retinue/bear.gd")
const UI=preload("res://retinue/panel.gd")
const Tracking=preload("res://retinue/tracking.gd")
const ROLES=["worker","archer","guard","scout","stalker","shaman"]
const TITLES=["Работник","Лучник","Щитоносец","Разведчик","Ловчий","Шаман"]
const ORDERS=["Охраняй","Фас","Отбой"]
const RANK=[0,4,11,21,36,56,80,108]
const BEAR=6
const GUARD=2
const ARCHER=1
const SHAMAN=5
const COLOR=Color("7ef9c4")
const AMBER=Color("ffbf67")
var g
var ui=UI.new()
var trail=Tracking.new()
var active:=-1
var picked:=0
var order:=0
var traces:=0
var roster:=0
var names:=["Тузик","Стрела","Заслон","Шорох","Клык","Бубен"]
var xp:=[0,0,0,0,0,0,0]
var trust:=0
var armor:=0
var note:=""
var parent:=""
var actor
var ward:=0.
var ready:=0.
var beat:=0.
var victim:={}
var shots:=0
var missiles:=[]
var blocking:=0.
var alarm:=-1.
var route_cd:=0.
var seek:=Vector2.ZERO
var scent_cd:=0.
var prop=null
var glow:=0.
var sniffing:=false
var stuck:=0.
var velocity:=Vector2.ZERO

func setup(game):
	g=game
	g.bonds20.setup(game)

func _release():
	velocity=Vector2.ZERO
	g.bonds20.arc=preload("res://frontier/aid.gd").new()
	if is_instance_valid(actor):
		actor.hide()
		if not actor.is_queued_for_deletion():actor.queue_free()
	actor=null
	beat=0.
	victim={}
	missiles.clear()
	blocking=0.
	route_cd=0.
	scent_cd=0.
	stuck=0.
	prop=null
	sniffing=false
	trail.clear()

func enter():
	_release()
	alarm=-1.
	if order==3:order=0

func fresh():
	enter()
	g.bonds20.fresh()
	active=-1
	picked=0
	order=0
	traces=0
	roster=0
	names=["Тузик","Стрела","Заслон","Шорох","Клык","Бубен"]
	xp=[0,0,0,0,0,0,0]
	trust=0
	armor=0
	ward=0.
	ready=0.
	shots=0
	trail.dens.clear()
	note=""
	parent=""

func _num(c,k:String,lo:int,hi:int)->int:
	var n=c.get_value("retinue",k,lo)
	return clampi(n,lo,hi) if n is int else lo

func read_save(cfg):
	fresh()
	if not cfg.has_section("retinue"):return
	traces=_num(cfg,"traces",0,63)
	roster=_num(cfg,"roster",0,127)
	traces|=roster&63
	active=_num(cfg,"active",-1,BEAR)
	if not owned(active):active=-1
	picked=_num(cfg,"picked",0,BEAR)
	order=_num(cfg,"order",0,2)
	if owned(BEAR):
		trust=_num(cfg,"trust",1,6)
		armor=_num(cfg,"armor",0,3)
		trail.read_save(g.wild,cfg.get_value("retinue","dens",{}))
	var saved=cfg.get_value("retinue","xp",[])
	if saved is Array:
		for i in mini(saved.size(),xp.size()):
			if saved[i] is int and owned(i):xp[i]=clampi(saved[i],0,RANK[-1])
	var tags=cfg.get_value("retinue","names",[])
	if tags is Array:
		for i in mini(tags.size(),names.size()):
			if tags[i] is String:
				var clean:String=g.build.clean_name(tags[i])
				if clean!="":names[i]=clean
	ward=_num(cfg,"ward",0,60)*.1
	ready=_num(cfg,"ready",0,60)*.1
	shots=_num(cfg,"shots",0,2)
	g.bonds20.read_save(cfg)

func write(cfg):
	var data:={"traces":traces,"roster":roster,"active":active,"picked":picked,"order":order if order!=3 else 0,
		"trust":trust,"armor":armor,"xp":xp.duplicate(),"names":names.duplicate(),"dens":trail.dens.duplicate(),
		"ward":ceili(ward*10.),"ready":ceili(ready*10.),"shots":shots}
	for k in data:cfg.set_value("retinue",k,data[k])
	g.bonds20.write(cfg)

func owned(i:int)->bool:return i>=0 and i<=BEAR and (roster&(1<<i))!=0
func essence(i:int)->bool:return i>=0 and i<BEAR and (traces&(1<<i))!=0
func count()->int:
	var n:=0
	for i in BEAR:n+=int(essence(i))
	return n
func label(i:int)->String:return "Гумунгус" if i==BEAR else names[i]
func price()->int:return 9*(armor+1)
func gift()->bool:return g.saga.rewarded(22)
func rank(i:int)->int:
	var n:=1
	while n<RANK.size() and xp[i]>=RANK[n]:n+=1
	return n
func order_help()->String:
	if order==0:return "Раз в %s с принимает на себя до %d%% урона рядом с тобой."%[("%.2f"%_delay()).trim_suffix("0").trim_suffix(".").replace(".",","),roundi(_share()*100.)]
	if order==1:return "Атакует в бою на упреждение. Не прикрывает тебя."
	if order==2:return "Идёт следом и не вступает в бой. Стража всё ещё видит нежить."
	return "Идёт по следу. В бою возвращается к защите."
func sniff_label()->String:
	if _prop_near()!=null:return "Разбить"
	return trail.label(self)

func event(kind:String,_region:int,_detail:String):
	g.bonds20.event(kind,_detail)
	if active>=0 and kind in ["siege","boss"]:earn(3)

func earn(n:int):
	if active<0:return
	var old:=rank(active)
	xp[active]=mini(RANK[-1],xp[active]+n)
	if old!=rank(active) and is_instance_valid(actor):
		g.ring(g.xz(actor.position),1.2,AMBER,.82)
		g.floating.append({"p":g.xz(actor.position),"text":label(active)+"  ·  Ур. %d"%rank(active),"life":1.5,"color":AMBER})
	if active==BEAR and old!=rank(active):trust=mini(6,trust+1)
	if old<2 and rank(active)>=2 and g.bonds20.done(active):g.bonds20.awaken(active)

func fallen(f):
	if not g.has_save or g.arena14.active or g.hunts14.active:return
	g.souls17.fallen(f)
	if active>=0 and order!=2 and is_instance_valid(actor) and actor.visible and not _hidden():
		earn(3 if f.kind=="boss" else 1)
		if order==1:g.bonds20.progress("assault")
		if g.watch.night():g.bonds20.progress("night")
	if f.kind=="boss" or f.node.creature!=null:return
	var role:String=f.get("hunt",{}).get("role","archer" if f.kind=="archer" else "worker")
	var i:=ROLES.find(role)
	if i<0 or essence(i):return
	traces|=1<<i
	if active<0 and g.page!="ret15":picked=i
	var p:Vector2=g.xz(f.node.position)
	g.ring(p,.68,COLOR,.89)
	g.floating.append({"p":p+Vector2(.1,-.65),"text":"След  ·  "+TITLES[i],"life":1.56,"color":COLOR})

func _commit(s:String):
	note=s
	g.save_game()
	g.hud.queue_redraw()

func _change(i:int):
	if active==i or (i>=0 and not g.bonds20.can_join(i)):return
	_release()
	active=i
	order=0
	alarm=-1.
	ready=maxf(ready,1.)
	shots=0

func _absent(i:int)->bool:
	if g.bonds20.can_join(i):return false
	note=label(i)+" ждёт примирения. Выбери «Узы»."
	return true

func _call():
	if _absent(picked):return
	if active==picked:
		_change(-1)
		_commit("Спутник ждёт в лагере. Призови его снова в любое время.")
		return
	if not owned(picked):
		if picked==BEAR:
			var cost:=0 if gift() else 8
			if g.town.data.silver<cost:
				note="Для оправы нужно 8 серебра. После торгов у Олдеров Эрик сделает её в подарок."
				return
			g.town.data.silver-=cost
			trust=1
		else:
			if not essence(picked):
				note="Сначала найди и победи гнола. Его след останется в камне души."
				return
			if g.mana<20.:
				note="Не хватает маны. Нужно 20."
				return
			g.mana-=20.
		roster|=1<<picked
	_change(picked)
	_commit(label(active)+" рядом. Охраняет тебя." if active==BEAR or not _street() else "Стража заметит нежить. Покинь город или оставь спутника в лагере.")

func _feed():
	if not owned(BEAR) or _absent(BEAR):return
	if trust>=6:
		note="Гумунгус тебе безоговорочно доверяет. Сохрани угощение."
		return
	if g.frontier.food>0:g.frontier.food-=1
	elif g.town.data.silver>=4:g.town.data.silver-=4
	else:
		note="Нужна рыба или 4 серебра на мёд."
		return
	trust+=1
	_commit("Гумунгус ткнулся носом в ладонь. Доверие %d из 6. Попроси взять след в открытом мире."%trust)

func _forge():
	if not owned(BEAR) or _absent(BEAR):return
	if armor>=3:
		note="Комплект Винипура собран. Шлем, наплечники и клинки на лапах."
		return
	if g.town.data.silver<price() or g.gear.stock(0)<armor+1:
		note="Нужно %d серебра и %d руды. Запасы показаны рядом с кнопкой призыва."%[price(),armor+1]
		return
	g.town.data.silver-=price()
	g.gear.materials[0]-=armor+1
	armor+=1
	if active==BEAR:
		_release()
		order=0
	_commit(["","Шлем Винипура","Наплечники Винипура","Клинки Винипура"][armor]+"   ·   +4% защиты спутника, +2 к урону")

func _rename(value:String):
	names[picked]=value
	_commit("Теперь слугу зовут "+value+".")

func _prop_near():
	if not owned(BEAR) or not g.get("elements") or g.in_city:return null
	return g.elements.nearest_prop(g.xz(g.hero.position),4.5)

func _sniff():
	if not owned(BEAR) or _absent(BEAR):return
	_change(BEAR)
	var p=_prop_near()
	if p!=null:
		trail.clear()
		beat=0.
		victim={}
		prop=p
		order=3
		scent_cd=2.2
		g.panel("")
		g.note("Гумунгус берёт разбег!")
	elif trust<2:note="Угости медведя один раз, чтобы он повёл тебя за собой."
	else:trail.begin(self)
	g.save_game()

func back():
	if g.hud.creator.keyboard.active:
		g.hud.creator.keyboard.cancel()
		return
	if parent=="bonds20":g.bonds20._select(picked)
	g.panel(parent)

func issue(i:int,stance:int):
	if not owned(i) or _absent(i) or stance not in [0,1,2]:return
	_change(i)
	order=stance
	trail.clear()
	prop=null
	victim={}
	beat=0.
	if stance==2:missiles.clear()
	_commit(label(active)+"   ·   "+ORDERS[order])

func command(cmd:String)->bool:
	if g.page=="ret15" and g.hud.creator.keyboard.active and cmd.begins_with("nk:"):
		g.hud.creator.keyboard.press(cmd)
		return true
	if not cmd.begins_with("ret15_"):return false
	if cmd=="ret15_recall" and g.page=="" and alarm>=0.:
		_change(-1)
		g.save_game()
		g.note("Приказ выполнен. Стража опустила оружие.")
		return true
	if cmd=="ret15_open":
		if not g.has_save or g.hp<=0 or g.arena14.active or g.hunts14.active or g.page=="ret15":return true
		parent=g.page
		if active>=0:picked=active
		note=""
		g.panel("ret15")
		return true
	if g.page!="ret15":return true
	note=""
	match cmd:
		"ret15_back":back()
		"ret15_bear":picked=BEAR
		"ret15_dead":
			picked=active if active>=0 and active!=BEAR else 0
			if not essence(picked):
				for j in BEAR:
					if essence(j):
						picked=j
						break
		"ret15_prev","ret15_next":picked=posmod(picked+(-1 if cmd=="ret15_prev" else 1),BEAR)
		"ret15_rename":
			if picked!=BEAR:g.hud.creator.keyboard.open(names[picked],_rename)
		"ret15_call":_call()
		"ret15_food":_feed()
		"ret15_gear":_forge()
		"ret15_sniff":_sniff()
		"ret15_bond":
			if parent!="bonds20":g.legacy20.previous=parent
			g.bonds20.open()
		"ret15_order0","ret15_order1","ret15_order2":issue(picked,cmd.right(1).to_int())
	g.hud.queue_redraw()
	return true

func draw(h):ui.draw(self,h)

func _street()->bool:return g.in_city or (g.locals.active and g.locals.kind=="city")
func _hidden()->bool:
	return g.arena14.active or g.hunts14.active or g.expedition.active or g.wild.sail() or (g.locals.active and not g.locals.hostile() and g.locals.kind!="city")

func _guards(dt:float)->bool:
	if not _street() or active==BEAR:
		alarm=-1.
		return false
	if alarm<0.:
		alarm=6.
		g.note("Стража! Отзови нежить, пока не поздно.",3.)
		g.sound.play("chime")
	alarm-=dt
	if alarm>0.:return false
	var i:int=g.locals.area()
	g.domain.heat[i]=minf(g.domain.LIMIT,g.domain.heat[i]+90.)
	g.domain.last_warned=-1
	g.sparks(g.xz(actor.position),Color("ff9068"))
	g.ring(g.xz(actor.position),1.6,AMBER,.68)
	g.sound.play("hit")
	_change(-1)
	g.note("Стража изгнала нежить. Розыск  ·  Наценка %d%%"%g.domain.surcharge(i),4.)
	g.save_game()
	return true

func _spawn(p:Vector2):
	if active==BEAR:
		actor=Bear.new()
		g.units.add_child(actor)
		actor.position=g.floor_pos(p)
		actor.outfit(armor,g.shadow_mesh)
	else:
		actor=g.make_actor("archer" if active in [ARCHER,SHAMAN] else "knight",p)
		actor.name="BoundGnoll"
		actor.ground_height=g.hero.ground_height
		g.trail.ai.crests.dress(actor,ROLES[active],0,COLOR)
		# A unique spectral finish, without mutating the enemies' shared skins.
		var tint:=StandardMaterial3D.new()
		tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		tint.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		tint.albedo_color=Color("40eab13f")
		if DisplayServer.get_name()!="headless":
			for mesh in actor._parts:mesh.material_overlay=tint
		actor.scale=Vector3.ONE*.89
	g.bonds20.dress(actor,active)
	glow=.52
	g.ring(p,1.03,AMBER if active==BEAR else COLOR,.65)
	g.aim(actor,g.face)

func _delay()->float:
	var base:=2.65 if active==GUARD else (3.2 if active==BEAR else 4.4)
	return base-g.souls17.delay(active)
func _share()->float:
	var gain:float=g.souls17.guard(active)
	if active==BEAR:return .24+trust*.033+armor*.04+gain
	return (.45 if active==GUARD else .16)+.012*rank(active)+gain

func absorb(amount:float,source)->float:
	if active<0 or order not in [0,3] or ward>0. or amount<=1. or not is_instance_valid(actor) or not actor.visible or _hidden() or _street():return amount
	var p:Vector2=g.xz(actor.position)
	var hero:Vector2=g.xz(g.hero.position)
	if p.distance_to(hero)>3.35 or not line(p,hero,.03):return amount
	var taken:=mini(floori(amount-1.),roundi(amount*_share()))
	if taken<1:return amount
	ward=_delay()
	taken=mini(floori(amount-1.),taken+g.bonds20.shield(amount))
	g.bonds20.progress("ward")
	blocking=.46
	if source is Dictionary and is_instance_valid(source.get("node")):
		g.aim(actor,p.direction_to(g.xz(source.node.position)))
	g.ring(hero,1.17,COLOR,.46)
	g.sparks(p,COLOR)
	g.floating.append({"p":p,"text":label(active)+"  ·  Щит "+str(taken),"life":1.05,"color":COLOR})
	g.sound.play("parry")
	return amount-taken

func _viable(f)->bool:
	return not f.is_empty() and not f.dead and f.active and is_instance_valid(f.node) and not f.node.is_queued_for_deletion() and f.node.visible and not f.get("veiled",false) and not f.get("pack",{}).get("returning",false)

func line(a:Vector2,b:Vector2,r:float)->bool:
	return g.clear_path(a,b,r) and g.elements.props.obstruction(a,b,r)==null

func _target(hero:Vector2,here:Vector2)->Dictionary:
	if _street() or g.watch.sneaking or g.keeper!=null or order==2 or g.grace>0. or g.wild.harvest.active():return {}
	if g.wild.active and hero.distance_to(g.wild.center(g.wild.region(hero)))<g.wild.packs.SAFE:return {}
	var reach:=8.8 if order==1 else 6.5
	var best:={}
	var dist:=INF
	for f in g.foes:
		if not _viable(f):continue
		var q:Vector2=g.xz(f.node.position)
		var d:=hero.distance_to(q)
		if d>reach or not line(here,q,.06):continue
		var score:float=d-10.*g.bonds20.priority(f)
		if score<dist:
			best=f
			dist=score
	return best

func _hit(f,p:Vector2,n:float,distance:=0.)->bool:
	if not _viable(f) or g.watch.sneaking:return false
	# Leave perfect-dodge and stagger finishers for the player's weapon.
	if g.counter_time>0. or f.get("breach",0.)>0.:return false
	var q:Vector2=g.xz(f.node.position)
	var wounded:bool=f.hp<f.maximum*.5
	if active==4 and f.wind>0.:n*=2.
	n=g.souls17.resonate(active,f,n)
	n=g.bonds20.power(f,n,distance)
	g.damage_foe(f,n,p.direction_to(q))
	if not f.dead:
		if active==0:g.motion.load_guard(f,.16)
		if active==BEAR and armor>=3:g.motion.load_guard(f,.19)
	g.bonds20.landed(f,distance,wounded)
	g.sparks(q,AMBER if active==BEAR else COLOR)
	return true

func _swing(f,p:Vector2):
	if not _viable(f):return
	var q:Vector2=g.xz(f.node.position)
	if not line(p,q,.04):return
	var power:float=[8.,8.,7.,7.,8.,7.,9.][active]+(rank(active)-1)*1.12
	if active==BEAR:power+=armor*2.+trust*.42
	if order==1:power*=1.22
	if active in [ARCHER,SHAMAN]:
		if p.distance_to(q)>7.6:return
		shots=(shots+1)%3
		var volley:=shots==0 and active==ARCHER
		for a:float in ([-.27,0.,.27] if volley else [0.]):
			missiles.append({"p":p,"origin":p,"d":p.direction_to(q).rotated(a),"life":.58,"power":power if a==0. else power*.7,
				"heal":active==SHAMAN and shots==0})
		g.sound.play("arrow" if active==ARCHER else "crystal")
	elif p.distance_to(q)<(2.17 if active==BEAR else 1.83):
		_hit(f,p,power)
		if active==BEAR:g.ring(q,.74,AMBER,.32)

func _flight(dt:float):
	for i in range(missiles.size()-1,-1,-1):
		var a:Dictionary=missiles[i]
		a.life-=dt
		var next:Vector2=a.p+a.d*dt*14.
		if a.life<=0. or g.watch.sneaking or not g.clear_path(a.p,next,.03):
			missiles.remove_at(i)
			continue
		var hit:={}
		var first:=INF
		for f in g.foes:
			if not _viable(f) or not f.active:continue
			var t:float=g.contact(a.p,next,g.xz(f.node.position),g.body_radius(f.node)+.18)
			if t<first:
				first=t
				hit=f
		var barrier=g.elements.props.obstruction(a.p,next,.04)
		if barrier!=null and barrier.t<=first:
			missiles.remove_at(i)
		elif not hit.is_empty():
			var landed:=_hit(hit,a.p,a.power,a.origin.distance_to(g.xz(hit.node.position)))
			if landed and a.heal and g.hp>0.:
				g.hp=minf(g.max_hp,g.hp+ceilf(g.max_hp*.05))
				g.ring(g.xz(g.hero.position),1.14,COLOR,.55)
				g.bonds20.progress("heal")
			missiles.remove_at(i)
		else:a.p=next

func _move(p:Vector2,goal:Vector2,dt:float,hero:Vector2)->Vector2:
	var distance:=p.distance_to(goal)
	if distance<.095:
		velocity=Vector2.ZERO
		return p
	var speed:=6.1 if active==3 else (4.66 if active==BEAR else 5.16)
	if p.distance_to(hero)>3.6:speed=8.5
	if order==3 and prop==null:speed=3.15
	var dir:=p.direction_to(goal)
	var clear:bool=g.town.clear(p,goal,.31) if g.in_city else g.clear_path(p,goal,.31)
	if not clear:
		if route_cd<=0.:
			route_cd=.16
			if g.in_city:
				var path:PackedVector2Array=g.town.path_between(p,hero)
				seek=dir
				for q in path:
					if q.distance_to(p)>.48:
						seek=p.direction_to(q)
						break
			else:seek=g.direction_to(p,goal,.31)
		dir=seek
	else:route_cd=0.
	# Limit acceleration and brake before a stop. A blocked normal cannot
	# build up speed that bursts out when the companion turns a corner.
	var accel:=24. if active==BEAR else (45. if active==3 else 32.)
	var target:=dir*minf(speed,sqrt(2.*accel*distance))
	var previous:=velocity
	velocity=previous.move_toward(target,accel*dt)
	var ramp:=minf(dt,previous.distance_to(target)/accel)
	var by:=(velocity*dt+(previous-velocity)*(.5*ramp)).limit_length(distance)
	var q:Vector2=g.town.slide(p,by,.31) if g.in_city else g.slide(p,by,.31)
	if not g.in_city:q=g.elements.block(actor,q)
	if g.wild.active and not g.wild.data.land(q):
		velocity=Vector2.ZERO
		return p
	var lost:=by-(q-p)
	if lost.length_squared()>.0000001 and velocity.dot(lost)>0.:velocity=velocity.slide(lost.normalized())
	return q

func _follow(hero:Vector2,here:Vector2,dt:float):
	var foe:=_target(hero,here)
	var gap:=2.45 if g.stable.is_mounted() else 1.66
	var goal:Vector2=hero-g.face*gap
	var heading:Vector2=g.face
	var approach:=.0
	var attack:=false
	sniffing=false
	if prop!=null and active==BEAR:
		scent_cd-=dt
		goal=prop
		approach=1.35
		if here.distance_to(goal)<=approach and g.clear_path(here,goal,.02):
			if beat<=0.:
				beat=.001
				victim={}
			heading=here.direction_to(goal)
		elif scent_cd<=0.:
			prop=null
			order=0
			g.note("Нет подхода. Подведи медведя ближе к преграде.")
	elif not foe.is_empty():
		var q:Vector2=g.xz(foe.node.position)
		heading=here.direction_to(q)
		var range_m:=7. if active in [ARCHER,SHAMAN] else (1.62 if active==BEAR else 1.32)
		attack=here.distance_to(q)<=range_m
		if order==1:
			goal=q
			approach=range_m-.09
			# Scouts and stalkers take an open flank. A wall or prop
			# forces a direct approach rather than a turn through cover.
			if active in [3,4] and hero.distance_to(q)>1.3:
				var side:=hero.direction_to(q).orthogonal()*(1. if active==3 else -1.)
				var flank:=q+side*.97
				if line(here,flank,.31) and line(flank,q,.05):
					goal=flank
					approach=.12
		else:
			var toward:=hero.direction_to(q)
			goal=hero+toward*minf(1.64,hero.distance_to(q)*.54)
			if active in [ARCHER,SHAMAN]:
				var side:=hero+toward.orthogonal()*1.34
				if line(here,side,.31) and line(side,q,.07):goal=side
		if attack and ready<=0. and beat<=0.:
			victim=foe
			beat=.001
			ready=([2.27,2.38,2.49,1.72,2.17,2.67,2.41][active] as float)-(rank(active)-1)*.043
	elif trail.target!=null and order==3:
		goal=hero.move_toward(trail.target,4.25)
		sniffing=true
		heading=here.direction_to(trail.target)
		approach=.3
	if beat>0.:
		velocity=Vector2.ZERO
		var before:=beat
		beat+=dt/(.67 if active==BEAR else .55)
		if _viable(victim):heading=here.direction_to(g.xz(victim.node.position))
		g.aim(actor,heading)
		actor.pose(dt,"attack",minf(1.,beat))
		if before<.66 and beat>=.66:
			if prop!=null:
				if g.elements.bear_smash(here,1.8):
					g.bonds20.progress("smash")
					g.note("Гумунгус расчистил проход")
				prop=null
				order=0
			elif _viable(victim):_swing(victim,here)
		if beat>=1.:
			beat=0.
			victim={}
		return
	var q:=here
	if here.distance_to(goal)>approach:q=_move(here,goal,dt,hero)
	else:velocity=Vector2.ZERO
	var moving:=q.distance_to(here)>.001
	if not moving and q.distance_to(hero)>3.55 and not attack:stuck+=dt
	else:stuck=0.
	if moving and not attack:heading=here.direction_to(q)
	actor.position=g.floor_pos(q)
	if not heading.is_zero_approx():actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-heading.x,-heading.y),1.-exp(-13.*dt))
	var pose:="run" if moving else "idle"
	if active==BEAR and sniffing:pose="sniff"
	if blocking>0. and active in [BEAR,GUARD]:pose="block"
	actor.pose(dt,pose,1.-blocking/.46 if pose=="block" else 0.)

func step(dt:float):
	g.bonds20.arc.update(dt)
	ward=maxf(.0,ward-dt)
	ready=maxf(.0,ready-dt)
	if active<0 or g.hp<=0. or not g.has_save:return
	if _hidden():
		if is_instance_valid(actor):_release()
		if order==3:order=0
		return
	var hero:Vector2=g.xz(g.hero.position)
	if not is_instance_valid(actor) or actor.is_queued_for_deletion():_spawn(hero)
	if _guards(dt):return
	var here:Vector2=g.xz(actor.position)
	if here.distance_to(hero)>11. or stuck>2.2:
		actor.position=g.hero.position
		velocity=Vector2.ZERO
		here=hero
		stuck=0.
		route_cd=0.
		g.ring(here,.91,COLOR,.38)
	blocking=maxf(.0,blocking-dt)
	route_cd=maxf(.0,route_cd-dt)
	glow=maxf(.0,glow-dt)
	_flight(dt)
	_follow(hero,here,dt)
	if active==BEAR:trail.tick(self,dt)

func hud(h):
	if active<0 or not is_instance_valid(actor) or not actor.visible or _hidden():return
	for a in missiles:
		var start:Vector2=g.camera.unproject_position(g.floor_pos(a.p-a.d*.87,1.18))
		var end:Vector2=g.camera.unproject_position(g.floor_pos(a.p,1.18))
		h.draw_line(start,end,Color(COLOR,.45),6.,true)
		h.draw_line(start,end,Color("e8fff9"),2.,true)
		h.gem(end,4.6,COLOR)
	if active==BEAR:trail.hud(self,h)
	var p:Vector2=g.camera.unproject_position(actor.position+Vector3.UP*(1.96 if active==BEAR else 2.39))
	var c:=AMBER if active==BEAR else COLOR
	if alarm>=0.:
		c=Color("ffac85")
		p=Vector2(h.size.x*.5,191)
	if not Rect2(Vector2(110,89),h.size-Vector2(220,191)).has_point(p):return
	var caption:String=label(active) if alarm<0. else "Отозвать   %d с"%ceili(alarm)
	var area:=Rect2(p-Vector2(86,17),Vector2(172,34))
	var touch:=area.grow(8.)
	for zone in h.zones.values():
		if zone is Rect2 and zone.intersects(touch):return
	if blocking>0. or glow>0.:
		var at:Vector2=g.camera.unproject_position(actor.position+Vector3.UP*.86)
		h.draw_arc(at,46.,PI*1.08,PI*1.92,28,Color(c,.7),3.,true)
	h.draw_colored_polygon(h.bevel(area,7),Color("10171ee0"))
	var k:int=g.souls17.links[active]
	var hue:Color=c if k<0 else g.souls17.TINT[k]
	h.gem(p-Vector2(73,0),6.,hue if ward<=0. else hue.darkened(.61))
	if k>=0 and alarm<0.:
		for j in 3:h.gem(p+Vector2(-11+j*11,-16),3.9,hue if j<g.souls17.pulses[active] else hue.darkened(.63))
	ui.fit(h,caption,p+Vector2(6,0),135,17,c,false,.5)
	if alarm<0. and g.bonds20.evolved(active):
		var b=g.bonds20
		for j in b.interval(active):
			var at:=p+Vector2(41+j*12,-17)
			var hue20:Color=b.Mantle.TINT[b.route[active]]
			h.gem(at,5.5,Color("07131b"))
			h.gem(at,4.,hue20 if j<b.charge[active] else hue20.darkened(.62))
	if order==0:h.draw_line(p+Vector2(-72,15),p+Vector2(-72+144.*clampf(1.-ward/_delay(),0.,1.),15),c,1.7,true)
	h.zones["ret15_open" if alarm<0. else "ret15_recall"]=touch
