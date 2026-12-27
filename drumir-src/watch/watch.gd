extends RefCounted

# A local day is eight minutes of active play. Rest advances the civil clock,
# not combat timers, rewards, sieges, resource deposits or pack respawns.
const DAY=480.
const SHADE=Color("92e7d4")
const AMBER=Color("ffba78")
var g
var page=preload("res://watch/panel.gd").new()
var streets=preload("res://watch/streets.gd").new()
var sneaking:=false
var suspicion:=0.
var elapsed:=0.
var veil:=0.
var sale:=-1
var restored:=0
var feedback:=""
var pending:=false
var sight_delay:=0.
var lanterns:=0
var sun_state:=[]
func setup(game):
	g=game
	fresh()

func fresh():
	unload()
	elapsed=0.
	veil=0.
	sale=-1
	restored=0
	lanterns=0
	pending=false

func read_save(cfg):
	elapsed=clampf(float(cfg.get_value("game","civil",0.)),0.,1e10)
	veil=clampf(float(cfg.get_value("game","veil",0.)),0.,180.)
	sale=clampi(int(cfg.get_value("game","vigil",-1)),-1,1000000000)
	restored=clampi(int(cfg.get_value("game","rebuilt",0)),0,(1<<36)-1)
	lanterns=clampi(int(cfg.get_value("game","lit",0)),0,(1<<36)-1)
	pending=bool(cfg.get_value("game","silent",false))

func write(cfg):
	for pair in [["civil",elapsed],["veil",veil],["vigil",sale],["rebuilt",restored],["lit",lanterns],["silent",sneaking or pending]]:
		cfg.set_value("game",pair[0],pair[1])

func unload():
	streets.clear()
	if not sun_state.is_empty():
		g.sun.light_color=sun_state[0]
		g.sun.light_energy=sun_state[1]
		g.sun.basis=sun_state[2]
		g.sun.sky_mode=sun_state[3]
		sun_state=[]
	break_cover()

func time()->float:return g.wild.travel_time+elapsed
func day()->int:return 1+floori((time()+192.)/DAY)
func hour()->float:return fposmod(time()+192.,DAY)/20.
func night()->bool:return hour()<6. or hour()>=18.
func shift()->int:return floori((time()+72.)/DAY)
func clock()->String:
	var minutes:=floori(hour()*60.)
	return "%02d:%02d"%[minutes/60,minutes%60]

func area()->int:
	if g.in_city:return 0
	if g.locals.active:return g.locals.region
	if g.wild.active:return g.wild.region(g.wild.pos())
	return 0

func local()->bool:return g.in_city or (g.locals.active and g.locals.kind=="city" and not g.siege.active)
func wilds()->bool:return g.wild.active and not g.wild.sail()
func covert()->bool:
	return wilds() or (g.locals.active and g.locals.hostile() and not g.siege.active) or (g.trail.active and g.trail.kind=="infiltrate")

func alert()->bool:
	if g.wild.active:return g.wild.danger()
	if g.locals.active:return g.locals.danger()
	for f in g.foes:
		if f.get("road19",false) and f.active and not f.dead:return true
	return false

func set_sneak(value:bool):
	if not value:
		break_cover()
		return
	if not covert():return
	if g.stable.is_mounted() or alert():
		g.note("Спешись и выйди из боя, чтобы идти крадучись")
		return
	sneaking=true

func break_cover():
	sneaking=false
	suspicion=0.
	sight_delay=0.

func reach(f)->float:
	if f.get("road19",false):return 7.
	if not f.has("pack"):return 7.
	var a=f.pack
	var r:float=4.55 if a.role=="stag" else 6.7
	if a.has("habit"):r=preload("res://wild/packs/ranges.gd").ALERT[a.habit]
	if f.get("dusk19",false):r+=.8
	if not a.story and f.level>g.town.level()+12:r=minf(r,3.4)
	return r

func listen(f,p:Vector2,hero:Vector2):
	var heard:bool=g.state=="run" and not sneaking and p.distance_squared_to(hero)<=36.
	if not heard:return
	var turn:=p.direction_to(hero)
	g.aim(f.node,turn)

func sees(f,dt:float)->bool:
	var p:Vector2=g.xz(f.node.position)
	var q:Vector2=g.xz(g.hero.position)
	var d:=p.distance_to(q)
	if f.get("road19",false) and (d>7. or not g.clear_path(p,q,.1)):return false
	if not sneaking or f.kind=="boss":
		break_cover()
		f.active=true
		return true
	var facing:=Vector2.UP.rotated(-f.node.rotation.y)
	var close:bool=d<1.17
	if not close and g.elements.props.obstruction(p,q,.06)!=null:return false
	if not close and (d>reach(f) or facing.dot(p.direction_to(q))<.55):return false
	# All enemies see one common alarm. Several observers should not
	# collapse the player's reaction window into a single frame.
	if sight_delay<.24999:
		var rate:=1.52-clampf(d*.14,0.,.84)
		if g.state=="idle":rate*=.64
		if night() and not f.get("dusk19",false):rate*=.66
		if veil>0.:rate*=.58
		suspicion=minf(1.,suspicion+dt*rate)
	sight_delay=.25
	if not close and suspicion<.999:return false
	f.active=true
	break_cover()
	g.note("Тебя заметили! Уходи за укрытие",1.6)
	return true

func tick(dt:float):
	if not g.has_save or g.page!="" or dt<=0.:return
	if not g.wild.active:elapsed+=dt
	veil=maxf(0.,veil-dt)
	if pending:
		pending=false
		if covert():set_sneak(true)
	if sneaking and (not covert() or g.stable.is_mounted() or alert() or g.wild.harvest.active()):break_cover()
	sight_delay=maxf(0.,sight_delay-dt)
	if sight_delay==0.:suspicion=maxf(0.,suspicion-dt*.72)
	if local():
		if sun_state.is_empty():sun_state=[g.sun.light_color,g.sun.light_energy,g.sun.basis,g.sun.sky_mode]
		var angle:=hour()*TAU/24.
		var height:=-cos(angle)
		var dark:=1.-smoothstep(-.18,.25,height)
		var gold:=smoothstep(-.19,.06,height)*(1.-smoothstep(.06,.47,height))
		g.sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		g.sun.rotation_degrees=Vector3(-22.-21.*absf(height),-51.+66.*sin(angle-TAU*.4),0.)
		g.sun.light_color=sun_state[0].lerp(Color("7895e9"),dark).lerp(Color("ff9856"),gold*.81)
		g.sun.light_energy=sun_state[1]*(1.-.61*dark)
		if g.in_city and is_instance_valid(g.town.root):g.town.root.daylight(dark,gold,g.detail_quality(),dt)
	if local() or g.wild.active:streets.tick(self,dt)

func merchant()->Vector2:
	if g.in_city:return g.town.SPOTS.merchant
	if g.wild.active:return g.wild.center(area())+Vector2(4,-2)
	if local():
		for k in ["merchant","market","merchant0","merchant1","exit"]:
			if g.locals.sites.has(k):return g.locals.sites[k].pos
		return g.locals.data.start
	return Vector2.INF

func at_shop()->bool:
	if not local() and not wilds():return false
	var p:Vector2=g.xz(g.hero.position)
	return p.distance_to(merchant())<=3.2 and not alert()

func shelter()->bool:
	return local() or (wilds() and g.wild.pos().distance_to(g.wild.center(area()))<16. and not alert())

func answer(i:int)->int:return g.saga.answers[i] if i<g.saga.answers.size() else -1
func deed(i:int)->int:return g.saga.deeds.get(i,-1) if "deeds" in g.saga else -1
func defense(i:int)->int:
	var force:=10 if lanterns&(1<<i) else 0
	if i==0:
		if g.trail.ending()>=0:force+=g.trail.WALL_BONUS[g.trail.ending()]
		if g.trail.choice(30)==0:force+=8
	if answer(30)==1:force+=7
	if answer(140)==0:force+=5
	if g.trail.progress(2)==4:force+=9
	return force

func deploy(s):
	if not s.defending:return
	var bonus:=defense(s.region)
	s.gate_max+=bonus
	s.gate_hp=s.gate_max
	if s.region==0 and g.trail.ending()==2:s._ally(s.hero_pos()+Vector2(-1.85,-1.62))
	if g.trail.progress(1)==4 or answer(185)==1:s.barrage_wait+=3.

func loss(i:int):
	lanterns&=~(1<<i)
	g.politics.damage[i]=maxi(60,g.politics.damage[i])
	streets.refresh=true

func voice(speaker:String)->String:
	var t=g.trail
	if speaker in ["guard","gate"]:
		if g.politics.damage[0]>=40:return "Выбиты ставни. На рынке собирают лес и руду."
		if t.name27.charter>=0:return t.name27.city(t)[1]
		if t.ending()>=0:return ["Ива велела читать имена при всех. Слышишь очередь?","Устав принят. Ключи от ворот у капитана.","Сапожник принял смену. Под кирасой у него фартук.","Старый приказ ещё в силе. Смотри, кто расписался."][t.ending()]
		if t.choice(2)>=0:return "На дороге теперь дежурят сами путники." if t.choice(2)==0 else "На заставе ждут скупщика. Сделай вид, что мы чужие."
		if answer(29)>=0:return "Гонец снова на ногах. Просил передать поклон." if answer(29)==0 else "По донесению сменили караулы. Гонца всё ждут."
	if speaker=="smith" and t.choice(0)>=0:
		return "Горн остыл. Я всё ещё слышу, как ты позвал меня." if t.choice(0)==0 else "Гнол заходил. Принёс мне твои сломанные клещи."
	if speaker=="merchant" and g.town.data.courier!=0:
		if deed(155)>=0:return "После суда ловчие обходят рынок." if deed(155)==0 else "Ловчие ищут клеймо на другом берегу."
		if night():return "Ночные товары у фонаря. Открой «Дозор»."
	return ""

func report()->String:
	if not at_shop():return "Подойди к торговцу. В крепости можно дождаться смены."
	if not night():return "Ночная лавка работает с 18 до 6 часов."
	if sale==shift():return "Покупка уже сделана. Новая поставка вечером."
	return "Одна покупка за ночь во всём мире. Выбери товар."

func price()->int:return 10+(4 if g.politics.damage[area()]>=40 else 0)-(2 if answer(30)==0 or deed(155)==0 else 0)
func order(cmd:String)->String:
	var i:=area()
	if not at_shop():return "Нужен торговец рядом."
	if cmd=="repair":
		if g.politics.damage[i]<=0:return "Стены уже целы."
		if g.gear.stock(1)<3 or g.gear.stock(0)<2:return "Нужно 3 древесины и 2 руды в рюкзаке."
		g.gear.materials[1]-=3
		g.gear.materials[0]-=2
		g.politics.damage[i]=maxi(0,g.politics.damage[i]-35)
		var message:="Поставлены подпорки. Разрушения %d%%."%g.politics.damage[i]
		if g.politics.damage[i]==0:
			lanterns|=1<<i
			message="Стены целы. Сигнальные огни дают воротам +10."
			if not restored&(1<<i):
				restored|=1<<i
				g.life.reputation[i]+=2
				message+=" Слава +2."
		g.politics._mark(i)
		g.politics._news(g.wild.hub_name(i)+" · "+message)
		streets.refresh=true
		return message
	if not night() or sale==shift():return report()
	var fee:=price()+(5 if cmd=="goods" else 0)
	if g.town.data.silver<fee:return "Недостаточно серебра."
	if cmd=="veil":
		if veil>0.:return "Покров ещё действует."
		veil=180.
	elif cmd=="goods":
		if g.gear.stock(5)>99999998:return "Нет места для покупки."
		g.gear.materials[5]+=1
	else:return ""
	g.town.data.silver-=fee
	sale=shift()
	return "Покров замедляет обнаружение на 42% на 180 с." if cmd=="veil" else "В рюкзаке теперь на одну эссенцию больше."

func command(cmd:String)->bool:
	if not cmd.begins_with("watch_"):return false
	if g.page=="" and g.hp>0 and g.has_save:
		if cmd=="watch_sneak":set_sneak(not sneaking)
		elif cmd=="watch_open" and (local() or wilds()):
			feedback=""
			g.panel("watch19")
		return true
	if g.page!="watch19":return true
	match cmd:
		"watch_back":g.panel("")
		"watch_rest":
			if not shelter():return true
			elapsed+=(6.-hour() if hour()<6. else (30.-hour() if night() else 18.-hour()))*20.+.01
			feedback="Смена караула. "+("Зажглись фонари." if night() else "На улицах снова людно.")
			streets.refresh=true
			g.save_game()
		"watch_walk":
			var p:=merchant()
			g.panel("")
			if g.in_city:g.town.visit("",p.move_toward(Vector2.ZERO,1.25))
			elif g.locals.active:g.locals.walk(p)
			elif wilds():g.wild.navigate(p)
		"watch_repair","watch_veil","watch_goods":
			feedback=order(cmd.trim_prefix("watch_"))
			g.save_game()
	return true

func hud(h):page.hud(self,h)
func draw(h):page.draw(self,h)

func night_hunter(f,seed_value:int):
	var tracker:=seed_value%2==0
	f.dusk19=true
	f.title=("Сумрачный ловчий" if tracker else "Пожиратель огней")+" · "+str(f.level)
	if tracker:f.speed*=1.13
	else:
		f.maximum=roundi(f.maximum*1.14)
		f.hp=f.maximum
	var tint:=Color("8aefe4") if tracker else Color("b195ff")
	f.hunt.color=tint
	for side in [-1,1]:
		var shard=streets._piece(f.node,Vector3(.26*side,1.68,.06),Vector3(.09,.56,.11),tint,true)
		shard.rotation.z=-side*.43
