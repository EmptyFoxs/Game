extends RefCounted

# The stone belongs to the hero. A companion remembers its own cut and
# affinity, even when dismissed. Never spend the old gravekeeper quest item.
const UI=preload("res://heirs/souls_panel.gd")
const RANGES=preload("res://wild/packs/ranges.gd")
const FACETS=["Клык","Панцирь","Искра"]
const TINT=[Color("ffac71"),Color("83dbfe"),Color("8fefc2")]
const NEED=[1,3,6]
const PRICE=[0,3,6]
const SAMPLES=["Лесной секач","Гнол-рудокоп","Садовый мотылёк"]
const ZONES=[0,1,0]
const QUARRY=["boar","worker","moth"]
# Indexed by Paths.active(), including the four paths of each class.
enum { VIGOR, SLASH, MANA, CHILL }
const ECHO=[VIGOR,SLASH,CHILL,MANA,VIGOR,SLASH,MANA,SLASH,CHILL,MANA,CHILL,VIGOR]
const EXPLAIN=["+1,5% здоровья","ещё +30% к удару","+4 маны","оглушение 0,6 с или +30% по главарю"]
const SECTION="souls17"
var g
var ui=UI.new()
var memory=preload("res://heirs/memory30.gd").new()
var dust:=0
var dry:=0
var levels:=[0,0,0]
var sources:=["","",""]
var cuts:=[0,0,0,0,0,0,0]
var links:=[-1,-1,-1,-1,-1,-1,-1]
var pulses:=[0,0,0,0,0,0,0]
var picked:=6
var view:=0
var note:=""
var sites:={}

func setup(world):g=world

func fresh():
	memory.fresh()
	sites.clear()
	dust=0
	dry=0
	levels.fill(0)
	sources.fill("")
	cuts.fill(0)
	links.fill(-1)
	pulses.fill(0)
	picked=6
	view=0
	note=""

func write(cfg):
	memory.write(cfg,SECTION)
	cfg.set_value(SECTION,"dust",dust)
	cfg.set_value(SECTION,"dry",dry)
	cfg.set_value(SECTION,"levels",levels.duplicate())
	cfg.set_value(SECTION,"sources",sources.duplicate())
	cfg.set_value(SECTION,"cuts",cuts.duplicate())
	cfg.set_value(SECTION,"links",links.duplicate())
	cfg.set_value(SECTION,"pulses",pulses.duplicate())
	cfg.set_value(SECTION,"picked",picked)
	cfg.set_value(SECTION,"view",view)

func _number(n,cap:int)->int:
	return clampi(n,0,cap) if n is int else 0

func read_save(cfg):
	fresh()
	if not cfg.has_section(SECTION):return
	dust=_number(cfg.get_value(SECTION,"dust",0),9999)
	dry=_number(cfg.get_value(SECTION,"dry",0),3)
	var lv=cfg.get_value(SECTION,"levels",[])
	var origin=cfg.get_value(SECTION,"sources",[])
	for k in 3:
		if lv is Array and lv.size()>k:levels[k]=_number(lv[k],100)
		if origin is Array and origin.size()>k and origin[k] is String and RANGES.SHORT.has(origin[k]):sources[k]=origin[k]
	var shape=cfg.get_value(SECTION,"cuts",[])
	var stone=cfg.get_value(SECTION,"links",[])
	var hit=cfg.get_value(SECTION,"pulses",[])
	for i in 7:
		if not g.retinue.owned(i):continue
		if not stone is Array or stone.size()<=i or not stone[i] is int or stone[i] not in range(3) or levels[stone[i]]==0:continue
		if not shape is Array or shape.size()<=i:continue
		cuts[i]=_number(shape[i],3)
		if cuts[i]>0:
			links[i]=stone[i]
			if hit is Array and hit.size()>i:pulses[i]=_number(hit[i],2)
	picked=_number(cfg.get_value(SECTION,"picked",6),6)
	view=_number(cfg.get_value(SECTION,"view",0),2)
	memory.read_save(cfg,self)

func family(role:String)->int:
	match role:
		"guard","ember","marsh","treant","drummer","bison","tortoise","worker","warden":return 1
		"shade","weaver","prism","moth","lantern","jelly","blossom","owl","ray","shaman":return 2
	return 0

func fallen(f:Dictionary):
	if not f.dead or f.get("stone_taken",false) or g.arena14.active or g.hunts14.active or g.expedition.active:return
	f.stone_taken=true
	var group:Dictionary=f.get("pack",{})
	var role:String=group.get("role",f.get("hunt",{}).get("role","archer" if f.kind=="archer" else "worker"))
	var boss:bool=f.kind=="boss"
	if boss:role="warden"
	var k:=family(role)
	# A first stone, stronger replacement, elite or boss is guaranteed.
	# Every fourth ordinary duplicate breaks down, without a random reroll.
	var n:=clampi(int(f.get("level",1)),1,100)
	var upgrade:bool=n>levels[k]
	if not upgrade and not boss and not group.get("elite",false):
		dry+=1
		if dry<4:return
	dry=0
	var amount:=0
	if levels[k]>0:amount=1+floori(mini(n,levels[k])/40.)+int(boss)
	if upgrade:
		if levels[k]==0:memory.capture(k,role)
		levels[k]=n
		sources[k]=role
		if levels.count(0)==2 and g.tracker.pin!=g.tracker.Pin.SOULS17:view=k
	dust=mini(9999,dust+amount)
	var msg:="" if not upgrade else "Камень Душ · %s %d"%[FACETS[k],n]
	if amount>0:msg+=("   " if upgrade else "")+"Пыль +%d"%amount
	var p:Vector2=g.xz(f.node.position)
	if upgrade:g.ring(p,1.42,TINT[k],.88)
	g.floating.append({"p":p+Vector2(0,-1.46),"text":msg,"life":1.9,"color":TINT[k]})

func _select(i:int):
	picked=i
	if cuts[i]>0:view=links[i]
	elif levels[view]==0:
		for k in 3:
			if levels[k]>0:
				view=k
				break

func open():
	memory.opened=false
	note=""
	if g.page=="tracker":return
	var m=g.retinue
	if m.active>=0:_select(m.active)
	elif m.roster!=0 and not m.owned(picked):
		for i in 7:
			if m.owned(i):
				_select(i)
				break
	else:_select(picked)

func summary()->String:
	return "Камни %d / 3   ·   Пыль %d"%[3-levels.count(0),dust]

# Trace a real pack of the requested species. The den itself contains a
# warden, so a route to the den alone cannot teach the first binding.
# The chart is seeded. Cache the sites, but always check live respawns.
func hunting_ground(area:int,role:String)->Vector2:
	var w=g.wild
	var key:=str(area)+"/"+role
	if not sites.has(key):
		var center:Vector2=w.center(area)
		var cell:=Vector2i((center/w.packs.GROUP_STEP).floor())
		var found:=[]
		for x in range(-3,3):
			for y in range(-3,3):
				var group:Dictionary=w.packs._field(cell+Vector2i(x,y))
				if group.is_empty() or group.area!=area:continue
				# Avoid sending a new character into a migrating world boss.
				var contested:=false
				for boss in 4:
					for epoch in 3:
						if g.dangers.spot(boss,epoch).distance_squared_to(group.pos)<400.:contested=true
				if contested:continue
				for j in group.roles.size():
					if role!="" and group.roles[j]!=role:continue
					found.append({"id":group.key+"/"+str(j),"point":group.pos,"d":center.distance_squared_to(group.pos)})
		found.sort_custom(func(a,b):return a.d<b.d)
		sites[key]=found
	for tile in sites[key]:
		if not w.packs._expiry.has(tile.id):return tile.point
	return w.packs.lair(area)

func objective()->Dictionary:
	var m=g.retinue
	var area:int=ZONES[view]
	var goal:String="Камень · "+FACETS[view]
	var tip:String="Отыщи цель в окрестностях. %s оставит первый камень. Остальные камни того же вида дают пыль."%SAMPLES[view]
	var done:bool=cuts.count(3)==7
	var point=null
	if done:
		goal="Семеро пробуждены"
		tip="Высшая огранка у всех семерых. В другой оправе существо сохранит свои грани."
		point=null
	elif not m.owned(picked):
		if picked==6:
			goal="Призови Гумунгуса"
			tip="Открой «Спутники» и купи оправу за 8 серебра. После торгов у Олдеров Эрик даст её в подарок."
			point=null
		elif m.essence(picked):
			goal="Подними слугу"
			tip="След уже у тебя. В «Спутниках» потрать 20 маны и призови слугу за городом."
			point=null
		else:
			var where:int=[1,2,2,1,5,3][picked]
			point=hunting_ground(where,m.ROLES[picked])
			goal="Найди след · "+m.TITLES[picked]
			tip="Следуй к отмеченному отряду и победи гнола нужной роли. За городом подними слугу за 20 маны."
	elif levels[view]>0:
		if available():
			goal="Ограни камень" if not swapping() else "Смени камень"
			tip="Открой Камни Душ вне боя. Огранка хранится у каждого спутника отдельно."
			point=null
		elif cuts[picked]==3 and not swapping():
			goal="Выбери спутника"
			tip="Высшая грань открыта. Выбери другого спутника и настрой его камень."
			point=null
		else:
			var region:int=g.wild.region(g.wild.pos()) if g.wild.active else 0
			point=hunting_ground(region,"") if g.wild.packs.boss_down(region) else g.wild.packs.lair(region)
			goal="Бой со спутником"
			tip="Прикажи охранять или атаковать. Для огранки нужны уровень спутника %d и пыль ×%d. Победи главаря или четырёх обычных врагов."%[required(),price()]
	else:point=hunting_ground(area,QUARRY[view])
	return {"title":"Камни Душ","goal":goal,"detail":tip,"point":point,"done":done}

func swapping()->bool:return cuts[picked]>0 and links[picked]!=view
func price()->int:return 1 if swapping() else PRICE[mini(2,cuts[picked])]
func required()->int:return 1 if swapping() else NEED[mini(2,cuts[picked])]
func available()->bool:
	return g.retinue.owned(picked) and levels[view]>0 and (swapping() or cuts[picked]<3) and g.retinue.rank(picked)>=required() and dust>=price()

# An input from a stale frame cannot spend the next tier's materials.
func apply_key()->String:return "souls17:cut:%d:%d:%d:%d"%[picked,view,links[picked],cuts[picked]]

func _cut():
	if not available():return
	if g.paths.swap_lock>0.:
		note="Смена оправы доступна через четыре секунды без попаданий."
		return
	var change:=swapping()
	dust-=price()
	links[picked]=view
	pulses[picked]=0
	if not change:cuts[picked]+=1
	note="%s   ·   %s   ·   Грань %d"%[g.retinue.label(picked),FACETS[view],cuts[picked]]
	# The tier increases monotonically. Recuts cannot repeat the gift.
	if not change and cuts[picked]==3:
		g.town.data.silver+=8
		note+="   ·   Эрик вручил 8 серебра за высшую огранку"
	g.sound.play("crystal")
	g.save_game()

func act(action:String):
	if g.page!="souls17" or not g.has_save or g.hp<=0.:return
	note=""
	if memory.opened or action=="souls17:memory":
		memory.act(self,action)
		g.hud.queue_redraw()
		return
	match action:
		"souls17:prev":_select(posmod(picked-1,7))
		"souls17:next":_select(posmod(picked+1,7))
		"souls17:0","souls17:1","souls17:2":view=action.right(1).to_int()
		"souls17:companions":
			g.retinue.command("ret15_open")
			if g.page=="ret15":g.retinue.picked=picked
		_:
			if action==apply_key():_cut()
	g.hud.queue_redraw()

func draw(h):ui.draw(self,h)

func bonus(k:int,tier:int)->int:
	return tier*4+floori(levels[k]/20.)

func guard(i:int)->float:
	return .04*cuts[i] if i>=0 and links[i]==1 else 0.

func delay(i:int)->float:
	return .20*cuts[i] if i>=0 and links[i]==1 else 0.

func resonate(i:int,f:Dictionary,n:float)->float:
	if cuts[i]<=0:return n
	var k:int=links[i]
	var tier:int=cuts[i]
	var value:=n*(1.+.01*bonus(k,tier))
	pulses[i]=(pulses[i]+1)%3
	if pulses[i]!=0:return value
	var q:Vector2=g.xz(f.node.position)
	g.ring(q,1.22,TINT[k],.54)
	value+=memory.pulse(g,k,tier,n,q,f)
	match k:
		0:value+=n*(.15+.2*tier)
		2:
			g.mana=minf(g.max_mana,g.mana+2.*tier)
			if g.hp>0.:g.hp=minf(g.max_hp,g.hp+g.max_hp*.005*tier)
	if tier==3 and g.paths.active()>=0:
		match ECHO[g.paths.active()]:
			VIGOR:
				if g.hp>0.:g.hp=minf(g.max_hp,g.hp+g.max_hp*.015)
			SLASH:value+=n*.30
			MANA:g.mana=minf(g.max_mana,g.mana+4.)
			CHILL:
				if f.kind=="boss":value+=n*.30
				else:
					f.wind=0.
					f.stun=maxf(f.stun,.6)
	return value
