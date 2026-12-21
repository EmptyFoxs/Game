extends RefCounted

# Retain the six original path IDs. New paths use IDs 6..11 so legacy saves and combat checks still match.
const MAP=preload("res://drumir.png")
enum { BASTION, BREAKER, STORM, SHADE, BLOOD, DEMOLITION, BANNER, HUNTER, FROST, SAGE, RIPOSTE, ALCHEMY }
const NAMES=["Бастион","Крушитель","Грозовед","Теневик","Алый клинок","Подрывник","Воевода","Охотник","Криомант","Чародей","Фехтовальщик","Алхимик"]
const ICON=[1,0,6,3,7,8,4,0,6,5,7,3]
const TINT=[Color("90dfec"),Color("ffb278"),Color("8ce3ff"),Color("8febdf"),Color("ff9787"),Color("ffbd69"),Color("94edb6"),Color("ff9177"),Color("8ed8ff"),Color("ffd67e"),Color("ffafd6"),Color("bddb70")]
const BONUS=[
	["Парирование оглушает на 0,7 с в радиусе","2,8 м. Главари невосприимчивы."],
	["Третий удар меча отбрасывает обычных","врагов и оглушает на 0,8 с."],
	["Заряд посоха наносит 30% урона","врагам в 1,85 м от цели."],
	["Снаряды Тени при попадании","возвращают тебе 5 маны."],
	["Удар клинком вернёт 4 ед. здоровья,","если у врага осталось меньше половины."],
	["Каждое попадание клинком","сокращает откат пороха на 0,4 с."],
	["Парирование ускоряет восстановление","обоих боевых умений на 1 с."],
	["Первый удар по невредимому врагу","сильнее на 20%."],
	["Полный заряд посоха замораживает","обычного противника на 0,4 с."],
	["Обычный заряд возвращает 2 маны","при попадании в цель."],
	["Парирование возвращает перекат","и усиливает контрудар на 50%."],
	["Каждое боевое умение сокращает","откат пороха на 1 с."]
]
# Labels name the effect of one rank. The rank gems show how many are active.
const SKILLS=[
	[["Латы","−4% входящего урона"],["Отпор","+12 к урону контрудара"],["Второе дыхание","+4 здоровья при парировании"]],
	[["Рассечение","+12% урона третьего удара"],["Гроза великанов","+4% урона мечом по главарям"],["Темп","+4% к скорости ударов"]],
	[["Раскат","+0,35 м к радиусу разряда"],["Гром","+10% урона соседним целям"],["Источник","+1 маны в секунду"]],
	[["Зеркало","+18% урона снарядов Тени"],["Призыв","−0,2 с к откату Тени за удар посохом"],["Полночь","+2 маны за попадание Тени"]],
	[["Добивание","+10% урона по целям ниже 50% сил"],["Жажда","+2 к лечению клинком"],["Натиск","+4% к скорости ударов"]],
	[["Фитиль","Ещё −0,1 с к откату за удар"],["Селитра","+10% урона порохом"],["Контузия","+0,2 с оглушения от взрыва"]],
	[["Построение","−3% входящего урона"],["Оклик","−0,3 с к откату умений при парировании"],["Знамя","+3 здоровья при парировании"]],
	[["Засада","+9% урона по невредимой цели"],["Доблесть","+5% урона по главарям"],["Преследование","+3% к скорости ударов"]],
	[["Иней","+0,12 с к заморозке"],["Осколки","+6% урона по оглушённым"],["Стужа","−0,1 с к откату умений за попадание"]],
	[["Колодец","+1 маны за попадание посохом"],["Полная чаша","+6% урона посохом при мане от 50%"],["Проводник","−0,2 с к откату Тени за попадание"]],
	[["Ответ","+5% урона в контратаке"],["Передышка","+3 здоровья при парировании"],["Лёгкая рука","+3% к скорости ударов"]],
	[["Настой","Ещё −0,3 с к откату пороха за умение"],["Реакция","+8% урона от боевых умений"],["Снадобье","+3 здоровья за применение умения"]]
]
const Arts=preload("res://talents/techniques.gd")
const Sheet=preload("res://talents/sheet.gd")
var g
var selected:=-1
var points:=[[0,0,0],[0,0,0],[0,0,0],[0,0,0]]
var loadout:=[[0,1],[0,1],[0,1],[0,1]]
var cd:=[0.,0.]
var clock:=0.
var ready_at:={}
var arts=Arts.new()
var sheet=Sheet.new()
var tab:=0
var socket:=0
const Instincts=preload("res://talents/instincts.gd")
const TRAITS=Instincts.DATA
var instinct=Instincts.new()
var traits:=[[-1,-1],[-1,-1],[-1,-1],[-1,-1]]
var spare_moves:=[[0,1],[0,1],[0,1],[0,1]]
var spare_traits:=[[-1,-1],[-1,-1],[-1,-1],[-1,-1]]
var kit:=[0,0,0,0]
var leaf:=0
# Recovery buffs advance the per-move clock, never this independent timer.
const QUIET_TIME:=4.
var swap_lock:=0.

func engage():
	swap_lock=QUIET_TIME

func editable(cmd:String)->bool:
	# The book can still be read and paged while the simulation is paused.
	return swap_lock<=0. or cmd in ["talent_back","talent_stats","talent_spells","talent_traits","talent_slot0","talent_slot1"] or cmd.begins_with("talent_leaf")

func fresh():
	selected=-1
	points=[[0,0,0],[0,0,0],[0,0,0],[0,0,0]]
	loadout=[[0,1],[0,1],[0,1],[0,1]]
	traits=[[-1,-1],[-1,-1],[-1,-1],[-1,-1]]
	spare_moves=[[0,1],[0,1],[0,1],[0,1]]
	spare_traits=[[-1,-1],[-1,-1],[-1,-1],[-1,-1]]
	kit=[0,0,0,0]
	tab=0
	leaf=0
	socket=0
	reset_combat()

func _value(cfg:ConfigFile,key:String,fallback:int)->int:
	var n=cfg.get_value("talents",key,fallback)
	return n if n is int else fallback

func read_save(cfg:ConfigFile):
	fresh()
	if not cfg.has_section("talents") or _value(cfg,"job",-1)!=g.build.job:return
	var choice:=_value(cfg,"branch",-1)
	if choice in range(4):selected=choice
	for branch in 4:
		var rest:=budget()
		for i in 3:
			var n:=clampi(_value(cfg,"p%d%d"%[branch,i],0),0,mini(cap(),rest))
			points[branch][i]=n
			rest-=n
		var a:=_value(cfg,"s%d0"%branch,0)
		var b:=_value(cfg,"s%d1"%branch,1)
		if unlocked(a) and unlocked(b) and a!=b:loadout[branch]=[a,b]

		var x:=_value(cfg,"r%d0"%branch,0)
		var y:=_value(cfg,"r%d1"%branch,1)
		if unlocked(x) and unlocked(y) and x!=y:spare_moves[branch]=[x,y]
		kit[branch]=1 if _value(cfg,"k%d"%branch,0)==1 else 0
		for pair in 2:
			var dest:Array=traits[branch] if pair==0 else spare_traits[branch]
			for j in 2:
				var value:=_value(cfg,"t%d%d%d"%[branch,pair,j],-1)
				if trait_slot(j) and trait_ready(value) and value not in dest:dest[j]=value

func write(cfg:ConfigFile):
	cfg.set_value("talents","branch",selected)
	cfg.set_value("talents","job",g.build.job)
	for branch in 4:
		for i in 3:cfg.set_value("talents","p%d%d"%[branch,i],points[branch][i])
		cfg.set_value("talents","k%d"%branch,kit[branch])
		for i in 2:
			cfg.set_value("talents","s%d%d"%[branch,i],loadout[branch][i])
			cfg.set_value("talents","r%d%d"%[branch,i],spare_moves[branch][i])
			cfg.set_value("talents","t%d0%d"%[branch,i],traits[branch][i])
			cfg.set_value("talents","t%d1%d"%[branch,i],spare_traits[branch][i])

func branch_id(branch:int)->int:
	return g.build.job*2+branch%2+(6 if branch>=2 else 0)

func active()->int:
	return -1 if selected<0 else branch_id(selected)

func title()->String:
	return NAMES[active()] if selected>=0 else "Без специализации"

func cap()->int:
	var level:int=g.town.level()
	return 5 if level>=14 else (4 if level>=11 else 3)

func budget()->int:
	return clampi(g.town.level()-1,0,15)

func available()->int:
	if selected==-1:return budget()
	var v:Array=points[selected]
	return maxi(0,budget()-v[0]-v[1]-v[2])

func rank(i:int)->int:
	return points[selected][i] if selected!=-1 else 0

func id_for(index:int)->int:
	if index>=7:return branch_id((selected+index-6)%4)
	if index>=4:return 21+g.build.job*3+index-4
	return active() if index==0 else 12+g.build.job*3+index-1

func need(index:int)->int:
	return 8 if index>=7 else Arts.NEED[index]

func unlocked(index:int)->bool:
	return index in range(10) and g.town.level()>=need(index)

func trait_id(i:int)->int:
	return i if i<3 else i+g.build.job*3

func trait_slot(slot:int)->bool:
	return slot in range(2) and g.town.level()>=Instincts.UNLOCK[slot]

func trait_ready(index:int)->bool:
	return index in range(6) and g.town.level()>=TRAITS[trait_id(index)][3]

func has_trait(id:int)->bool:
	if selected<0:return false
	for n in 2:
		var choice:int=traits[selected][n]
		if choice>=0 and trait_id(choice)==id and trait_ready(choice) and trait_slot(n):return true
	return false

func _kit(n:int):
	if n==kit[selected]:return
	kit[selected]=n
	var old:Array=loadout[selected]
	loadout[selected]=spare_moves[selected]
	spare_moves[selected]=old
	old=traits[selected]
	traits[selected]=spare_traits[selected]
	spare_traits[selected]=old
	instinct.clear_combo()
	_restore_delays()
	socket=0
	leaf=0

func equipped(slot:int)->bool:
	return selected>=0 and slot in range(2) and g.town.level()>=Arts.CHARGE[slot] and unlocked(loadout[selected][slot])

func skill_id(slot:int)->int:
	return id_for(loadout[selected][slot]) if selected>=0 and slot in range(2) else 0

func skill_name(slot:int)->String:
	return Arts.MOVES[skill_id(slot)][0] if equipped(slot) else ""

func skill_icon(slot:int)->int:
	return Arts.MOVES[skill_id(slot)][1]

func empowered_ray(id:=15)->bool:
	if arts.charge_time<=0. or selected<0 or g.build.job!=1 or id not in [15,26] or not can_fight():return false
	var slot:int=loadout[selected].find(1 if id==15 else 6)
	if not equipped(slot) or cd[slot]>0. or g.mana<cost(slot):return false
	var origin:Vector2=g.xz(g.hero.position)
	var radius:float=Arts.MOVES[id][4]
	for foe in g.foes:
		if not arts.charged(foe):continue
		var pos:Vector2=g.xz(foe.node.position)
		if origin.distance_squared_to(pos)<=radius*radius and g.clear_path(origin,pos):return true
	return false

func empowered_sentence()->bool:
	if selected<0 or g.build.job!=2 or arts.poison_steps<=0 or not can_fight():return false
	var slot:int=loadout[selected].find(6)
	if not equipped(slot) or cd[slot]>0. or g.mana<cost(slot):return false
	# The weakest visible target may differ from the one hit by the needle.
	var targets:Array=arts._targets(g,g.xz(g.hero.position),Arts.MOVES[29][4])
	return not targets.is_empty() and arts.poisoned(arts.sentence_target(targets))

func medallion(h,at:Vector2,radius:float,id:int,tint:Color):
	h.medallion(at,radius,Arts.MOVES[id][1],tint)
	if id>=21:sheet.emblem(h,at,radius,id-21,Arts.COLORS[id])
	elif id in [STORM,15]:sheet.sigil(h,at,radius,id==STORM)
	# Match the countdown next to the enemy's health. Keep the hint dark
	# when the charged foe has died or moved behind cover or out of range.
	if id in [15,26] and empowered_ray(id):
		var end:float=TAU*arts.charge_time/Arts.CHARGE_SECONDS-PI*.5
		h.draw_arc(at,radius+5.,-PI*.5,end,42,TINT[STORM],3.5,true)
		h.draw_circle(at+Vector2.from_angle(end)*(radius+5.),4.,h.IVORY,true,-1.,true)
	elif id==29 and empowered_sentence():
		var remaining:float=clampf((arts.poison_steps-1+arts.poison_wait)/Arts.POISON_SECONDS,0.,1.)
		var end:float=TAU*remaining-PI*.5
		h.draw_arc(at,radius+5.,-PI*.5,end,42,Color("b2ff71"),3.5,true)
		h.gem(at+Vector2.from_angle(end)*(radius+5.),6.,h.IVORY)

func skill_tint(slot:int)->Color:
	if selected<0:return Color("918578")
	var id:=skill_id(slot)
	if id<12:return TINT[id]
	return Arts.COLORS.get(id,Color("ffd692"))

func cost(slot:int)->int:
	return Arts.MOVES[skill_id(slot)][2]

func recovery()->float:
	return 1.-.05*floorf(g.town.level()/10.)

func delay(slot:int)->float:
	return Arts.MOVES[skill_id(slot)][3]*recovery()

func power()->float:
	return g.build.damage(g.build.job==1)*(1.+.01*(g.town.level()-1))*(1.+.08*rank(1) if active()==ALCHEMY else 1.)

func can_fight()->bool:
	return not g.hunts14.finished() and g.page=="" and g.hp>0 and not g.in_city and g.keeper==null and not g.wild.sail() and (g.siege.active or not g.locals.active or g.locals.hostile())

func cast(slot:int,axis:=Vector2.ZERO)->bool:
	if not equipped(slot) or not can_fight() or cd[slot]>0.:return false
	if g.mana<cost(slot):
		g.note("Не хватает маны  ·  нужно "+str(cost(slot)),1.3)
		return false
	if not arts.use(self,slot,axis):return false
	ready_at[skill_id(slot)]=clock+cd[slot]
	instinct.cast(self,slot)
	if active()==ALCHEMY:
		g.powder_cd=maxf(0.,g.powder_cd-1.-.3*rank(0))
		if g.hp>0:g.hp=minf(g.max_hp,g.hp+3.*rank(2))
	return true

func received(amount:float)->float:
	if active()==BANNER:amount*=1.-.03*rank(0)
	return instinct.protect(self,amount)*(.55 if arts.ward>0 else 1.)

func outgoing(f,amount:float)->float:
	match active():
		HUNTER:
			if f.hp>=f.maximum:amount*=1.2+.09*rank(0)
			if f.kind=="boss":amount*=1.+.05*rank(1)
		FROST:
			if f.stun>0.:amount*=1.+.06*rank(1)
		RIPOSTE:
			if g.counter_time>0.:amount*=1.+.05*rank(0)
	return arts.outgoing(f,amount)

func reset_combat():
	swap_lock=0.
	instinct.reset()
	arts.clear()
	cd=[0.,0.]
	clock=0.
	ready_at.clear()

func _recover(dt:float):
	clock+=dt
	for i in 2:cd[i]=maxf(0.,cd[i]-dt)

func _restore_delays():
	# Recovery belongs to a move. Unbinding it and filling the other slot
	# with the same move must not grant an extra cast mid-fight.
	for i in 2:
		cd[i]=maxf(0.,ready_at.get(skill_id(i),0.)-clock) if selected>=0 else 0.

func tick(dt:float):
	swap_lock=maxf(0.,swap_lock-dt)
	if swap_lock<.000001:swap_lock=0.
	_recover(dt)
	instinct.tick(dt)
	arts.tick(g,dt)

func _assign(index:int):
	var current:Array=loadout[selected]
	var other:=1-socket
	if current[socket]==index:return
	if current[other]==index:
		current[other]=current[socket]
	current[socket]=index
	_restore_delays()

func command(cmd:String,axis:=Vector2.ZERO)->bool:
	if cmd in ["mastery0","mastery1"]:
		cast(cmd.right(1).to_int(),axis)
		return true
	if not cmd.begins_with("talent_"):return false
	if cmd=="talent_back":
		tab=0
		return false
	if g.page!="talents" or not editable(cmd):return true
	var i:=cmd.right(1).to_int()
	if cmd in ["talent_path0","talent_path1","talent_path2","talent_path3"]:
		if selected!=i:
			arts.clear()
			instinct.clear_combo()
			socket=0
			leaf=0
		selected=i
		_restore_delays()
	elif cmd=="talent_stats":tab=0
	elif selected<0:return true
	elif cmd in ["talent_spells","talent_traits"]:
		tab=1 if cmd=="talent_spells" else 2
		leaf=0
		socket=0
	elif cmd in ["talent_kit0","talent_kit1"]:_kit(i)
	elif cmd in ["talent_leaf0","talent_leaf1","talent_leaf2"]:
		if tab==1 or (tab==2 and i<2):leaf=i
	elif cmd in ["talent_slot0","talent_slot1"]:
		if (tab==1 and equipped(i)) or (tab==2 and trait_slot(i)):socket=i
	elif cmd=="talent_remove":
		if tab!=2 or not trait_slot(socket):return true
		traits[selected][socket]=-1
		instinct.clear_combo()
	elif cmd=="talent_trait"+str(i):
		if tab!=2 or not trait_ready(i) or not trait_slot(socket):return true
		var arr:Array=traits[selected]
		if arr[1-socket]==i:arr[1-socket]=arr[socket]
		arr[socket]=i
		instinct.clear_combo()
	elif cmd=="talent_skill"+str(i):
		if tab!=1 or not unlocked(i) or not equipped(socket):return true
		_assign(i)
	elif cmd=="talent_none":
		selected=-1
		instinct.clear_combo()
		arts.clear()
		_restore_delays()
		tab=0
	elif cmd=="talent_reset":points[selected]=[0,0,0]
	elif cmd in ["talent_add0","talent_add1","talent_add2","talent_sub0","talent_sub1","talent_sub2"]:
		if cmd.begins_with("talent_add"):
			if available()==0 or rank(i)>=cap():return true
			points[selected][i]+=1
		else:
			if rank(i)==0:return true
			points[selected][i]-=1
	else:return false
	if not cmd in ["talent_stats","talent_spells","talent_traits","talent_slot0","talent_slot1"] and not cmd.begins_with("talent_leaf"):g.save_game()
	g.hud.queue_redraw()
	return true

func draw(h):
	sheet.draw(self,h)

func swing_speed()->float:
	var amount:float=1.3 if arts.haste>0. else 1.
	if active() in [BREAKER,BLOOD]:amount+=.04*rank(2)
	elif active() in [HUNTER,RIPOSTE]:amount+=.03*rank(2)
	return amount

func on_parry():
	instinct.parry(self)
	if active()==BANNER:
		_recover(1.+.3*rank(1))
		g.hp=minf(g.max_hp,g.hp+3.*rank(2))
	if active()==RIPOSTE:
		g.cooldown[2]=0.
		g.counter_time=2.2
		g.hp=minf(g.max_hp,g.hp+3.*rank(1))
	if active()!=BASTION:return
	g.hp=minf(g.max_hp,g.hp+4*rank(2))
	var origin:Vector2=g.xz(g.hero.position)
	g.ring(origin,2.8,TINT[BASTION],.36)
	for f in g.foes:
		if f.dead or f.get("veiled",false) or f.kind=="boss":continue
		var p:Vector2=g.xz(f.node.position)
		if origin.distance_to(p)<=2.8 and g.clear_path(origin,p):
			f.wind=0.
			f.stun=maxf(f.stun,.7)

func blade_damage(f,chain:int,echo:bool,damage:float)->float:
	if echo:return damage
	damage=instinct.blade(self,f,chain,damage)
	match active():
		BREAKER:
			if f.kind=="boss":damage*=1.+.04*rank(1)
			if chain==2:damage*=1.+.12*rank(0)
		BLOOD:
			if f.hp<f.maximum*.5:
				damage*=1.+.1*rank(0)
				if g.hp>0:g.hp=minf(g.max_hp,g.hp+4+rank(1)*2)
		DEMOLITION:
			g.powder_cd=maxf(0.,g.powder_cd-.4-.1*rank(0))
	return damage

func stagger(f,chain:int,echo:bool):
	if echo or f.dead or f.kind=="boss" or active()!=BREAKER or chain!=2:return
	f.wind=0.
	f.stun=maxf(f.stun,.8)
	f.shove*=1.65
	g.ring(g.xz(f.node.position),1.,TINT[BREAKER],.27)

func bolt_damage(damage:float,echo:bool)->float:
	if active()==SAGE and not echo and g.mana>=.5*g.max_mana:return damage*(1.+.06*rank(1))
	return damage*(1.+.18*rank(0)) if echo and active()==SHADE else damage

func on_bolt(f,amount:float,echo:bool,weak:bool):
	instinct.bolt(self,echo,weak)
	if not weak and not echo:
		if active()==FROST:
			_recover(.1*rank(2))
			g.elements.frost(g.xz(f.node.position),.45)
			if not f.dead and f.kind!="boss":
				f.stun=maxf(f.stun,.4+.12*rank(0))
				f.wind=0.
				g.ring(g.xz(f.node.position),1.,TINT[FROST],.27)
		elif active()==SAGE:
			g.mana=minf(g.max_mana,g.mana+2+rank(0))
			g.cooldown[3]=maxf(0.,g.cooldown[3]-.2*rank(2))
	if active()==SHADE:
		if echo:g.mana=minf(g.max_mana,g.mana+5+rank(2)*2)
		else:g.cooldown[3]=maxf(0.,g.cooldown[3]-.2*rank(1))
	if active()!=STORM or weak or echo:return
	var origin:Vector2=g.xz(f.node.position)
	var radius:=1.85+.35*rank(0)
	g.ring(origin,radius,TINT[STORM],.32)
	for other in g.foes:
		if other.dead or other.get("veiled",false) or other.node==f.node:continue
		var p:Vector2=g.xz(other.node.position)
		if origin.distance_to(p)<=radius and g.clear_path(origin,p):
			g.damage_foe(other,amount*(.3+.1*rank(1)),origin.direction_to(p))

func powder_damage(amount:float)->float:
	return amount*(1.+.1*rank(1)) if active()==DEMOLITION else amount

