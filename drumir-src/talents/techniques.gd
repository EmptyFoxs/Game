extends RefCounted

# Title, medallion, mana, recovery, range (zero means self), effect.
# IDs 0..11 belong to a path. Keep the two sets of class moves append-only.
const MOVES=[
	["Отражение",1,9,13.,0.,"Невредимость на 1,4 с. Блок снова готов."],
	["Разлом",0,16,11.,3.8,"55 урона вокруг. Оглушение на 1,4 с."],
	["Цепь молний",6,22,10.,7.,"До 3 целей по 52 урона. Даёт заряд на 3 с."],
	["Печать Тени",3,16,12.,7.,"+40% урона по цели на 6 с. Сброс отката Тени."],
	["Укус",7,11,11.,3.6,"48 урона. Верни 15% от запаса здоровья."],
	["Картечь",8,15,12.,4.,"37 урона по кругу. Сброс отката пороха."],
	["Клятва",4,12,16.,0.,"Восстанови 24% здоровья за 6 с."],
	["Казнь",0,14,9.,4.,"60 урона. Вдвое больше ниже 40% здоровья цели."],
	["Ледостав",6,19,12.,4.7,"28 урона по кругу. Заморозка на 2,4 с."],
	["Перелив",5,0,15.,0.,"Верни 40% маны. +30% урона на 5 с."],
	["Финт",7,10,9.,0.,"Перекат готов. Следующий удар за 2,2 с сильнее на 50%."],
	["Ядовитая игла",3,13,9.,6.,"Пять порций яда по 18 урона за 4,25 с."],
	["Живая броня",2,10,13.,0.,"Получай на 45% меньше урона в течение 5 с."],
	["Стяжка",8,12,8.,5.,"Притяни обычных врагов. Всем по 30 урона."],
	["Боевой клич",5,18,16.,0.,"Удары быстрее на 30% и сильнее на 20% на 6 с."],
	["Звёздный луч",0,14,6.,8.,"64 урона по одной цели. По цели с зарядом — 80."],
	["Пепел",8,24,13.,5.,"Огненный круг наносит 72 урона всем рядом."],
	["Двойник",2,18,18.,0.,"Сброс отката Тени. Невредимость на 2 с."],
	["Выпад",5,8,6.,4.2,"52 урона. По оглушённой цели на 50% больше."],
	["Дымовая завеса",2,13,14.,0.,"Невредимость на 1,8 с. Откат пороха −4 с."],
	["Веер клинков",0,16,12.,5.3,"По 47 урона всем рядом. Лечение по 4 за цель."],
	["Таран",1,10,8.,4.4,"40 урона. Отбрасывает и оглушает на 1,1 с. Блок готов."],
	["Серп стали",0,14,10.,5.7,"До 3 целей в ряд по 45 урона. Оглушённым — по 68."],
	["Последний рубеж",2,17,20.,0.,"−45% урона на 4 с. Если здоровья меньше 50%, верни 20%."],
	["Ледяное копьё",6,13,8.,7.5,"45 урона. Заморозка на 1,4 с, по оглушённым — на 2,4 с."],
	["Орбита",5,18,12.,0.,"Три сферы по 26 урона. Ищут цель в 6 м в течение 6 с."],
	["Сверхновая",8,24,14.,7.,"Взрыв в радиусе 2,6 м. 58 урона, с зарядом молнии — 82."],
	["Крюк",7,11,10.,5.6,"32 урона и притяжение. Следующий удар за 2,4 с сильнее на 50%."],
	["Пороховая мина",8,14,12.,0.,"Мина на 5 с. Взрыв при сближении, 58 урона и оглушение на 1,2 с."],
	["Приговор",3,16,11.,5.8,"Цель с наименьшей долей здоровья. 72 урона, с ядом — 105."]
]
const NEED=[1,1,5,9,3,7,12]
const COLORS={
	21:Color("ffaf58"),22:Color("76e5ff"),23:Color("ff6967"),
	24:Color("82eaff"),25:Color("ac95ff"),26:Color("ff7153"),
	27:Color("f0ce7d"),28:Color("ff955e"),29:Color("dc82f4")
}
const CHARGE=[1,3,5,8]
const Arcana=preload("res://talents/arcana.gd")
const SOUNDS=["heavy","swing","parry","crystal","rune","heavy","arrow","signal","thrust"]
var orbit:={}
var mine:={}
var redoubt:={}
var ward:=0.
var fury:=0.
var haste:=0.
var regen:=0.
var mark={}
var exposed:=0.
var poison={}
const POISON_SECONDS:=4.25
var poison_steps:=0
var poison_wait:=0.
var poison_damage:=0.
var pulse:=0.
const CHARGE_SECONDS:=3.
var charge_time:=0.
var conductors:={}

func charged(f)->bool:
	return charge_time>0. and _live(f) and conductors.has(f.node.get_instance_id())

func clear():
	_end_field(redoubt)
	redoubt={}
	_end_field(orbit)
	_end_field(mine)
	orbit={}
	mine={}
	charge_time=0.
	conductors.clear()
	ward=0.
	fury=0.
	haste=0.
	regen=0.
	mark={}
	exposed=0.
	poison={}
	poison_steps=0
	poison_wait=0.
	pulse=0.

func _live(f)->bool:
	return not f.is_empty() and not f.dead and not f.get("veiled",false) and is_instance_valid(f.node) and not f.node.is_queued_for_deletion()

func tick(g,dt:float):
	if charge_time>0.:
		charge_time=maxf(0.,charge_time-dt)
		if charge_time==0.:conductors.clear()
	ward=maxf(0.,ward-dt)
	fury=maxf(0.,fury-dt)
	haste=maxf(0.,haste-dt)
	exposed=maxf(0.,exposed-dt)
	if exposed==0. and not mark.is_empty():mark={}
	if regen>0.:
		if g.hp>0:g.hp=minf(g.max_hp,g.hp+minf(regen,dt)*g.max_hp*.04)
		regen=maxf(0.,regen-dt)
	# Pulse only while the corresponding effect is alive. Reuse the combat
	# renderer's floor rings and ribbons without allocating per-frame nodes.
	pulse-=dt
	if pulse<=0.:
		pulse=.82
		if regen>0. or ward>0. or haste>0. or fury>0.:
			var color:=Color("8cfcc6") if regen>0. else (Color("a6dbff") if ward>0. else Color("ffc679"))
			g.ring(g.xz(g.hero.position),1.22,color,.64)
		if exposed>0. and _live(mark):g.ring(g.xz(mark.node.position),1.,Color("b189f7"),.55)
	_tick_fields(g,dt)
	if poison_steps<=0:return
	poison_wait-=dt
	while poison_wait<=.000001 and poison_steps>0:
		if not _live(poison) or g.hp<=0:
			poison_steps=0
			break
		poison_wait+=1.
		poison_steps-=1
		g.damage_foe(poison,poison_damage,Vector2.ZERO)
	if poison_steps<=0:poison={}

func outgoing(f,amount:float)->float:
	if exposed>0. and _live(mark) and mark.node==f.node:amount*=1.4
	if fury>0.:amount*=1.3
	if haste>0.:amount*=1.2
	return amount

func _targets(g,origin:Vector2,radius:float)->Array:
	var valid:=[]
	for f in g.foes:
		if not _live(f):continue
		var point:Vector2=g.xz(f.node.position)
		if origin.distance_squared_to(point)>radius*radius or not g.clear_path(origin,point):continue
		valid.append(f)
	valid.sort_custom(func(a,b):
		return origin.distance_squared_to(g.xz(a.node.position))<origin.distance_squared_to(g.xz(b.node.position)))
	return valid

func _hit(g,f,amount:float,tint:Color,stun:=0.,circle:=true,epicenter=null):
	var origin:Vector2=g.xz(g.hero.position) if epicenter==null else epicenter
	var at:Vector2=g.xz(f.node.position)
	# Keep consecutive impacts legible when both skills fire together.
	for info in g.floating:
		if info.life>.43 and info.p.distance_squared_to(at)<.16 and info.text.is_valid_int():
			info.life=.4
	g.damage_foe(f,amount,origin.direction_to(at),stun>0.)
	if not f.dead and stun>0. and f.kind!="boss":
		f.stun=maxf(f.stun,stun)
		f.wind=0.
	if circle:g.ring(at,.86,tint,.28)

func _focus(f)->Vector3:
	return f.node.position+Vector3.UP*(1.42 if f.kind=="boss" else 1.04)

func _chain(g,targets:Array,power:float,tint:Color,aimed:=false):
	# Only candidates inside the original seven-metre cast and visible from
	# the caster are eligible. Each hop must also see the next target.
	var from:Vector3=g.hero.cast_origin()
	var prev:Vector2=g.xz(g.hero.position)
	var source=g.hero
	var linked:=[]
	conductors.clear()
	charge_time=CHARGE_SECONDS
	for hop in mini(3,targets.size()):
		var index:=-1
		var best:=INF
		for j in (1 if aimed and hop==0 else targets.size()):
			var foe=targets[j]
			if not _live(foe):continue
			var pos:Vector2=g.xz(foe.node.position)
			var d:=prev.distance_squared_to(pos)
			if d<best and g.clear_path(prev,pos):
				index=j
				best=d
		if index<0:break
		var f=targets.pop_at(index)
		var at:=_focus(f)
		var life:=.43+hop*.075
		g.effects.append({"type":"lightning","source":source,"target":f.node,"offset":at-f.node.position,
			"start_offset":from-source.position,"from":from,"to":at,"hop":hop,"life":life,"max":life})
		linked.append(f)
		_hit(g,f,52.*power,tint,0.,false)
		if _live(f):conductors[f.node.get_instance_id()]=true
		from=at
		source=f.node
		prev=g.xz(at)
	g.elements.conduct(linked,power)
	if conductors.is_empty():charge_time=0.

func _charged_target(targets:Array):
	for candidate in targets:
		if charged(candidate):return candidate
	return targets[0]

func _discharge(g,f)->bool:
	if not charged(f):return false
	conductors.erase(f.node.get_instance_id())
	if conductors.is_empty():charge_time=0.
	g.sound.play("crystal")
	return true

func _star(g,targets:Array,power:float,tint:Color)->bool:
	var f=_charged_target(targets)
	var surge:=_discharge(g,f)
	g.effects.append({"type":"starlight","foot":f.node.position,"to":_focus(f),"charged":surge,
		"target":f.node,"offset":_focus(f)-f.node.position,
		"life":.84,"max":.84})
	_hit(g,f,(80. if surge else 64.)*power,tint,0.,false)
	return surge

# Every new move submits one world effect. Chase effects retain both the
# endpoint and the target so the last frame is safe after scene streaming.
func _cue(g,id:int,life:float,f:Dictionary={})->Dictionary:
	var effect:={"type":"technique","id":id,"max":life,"life":life,
		"color":COLORS[id],"from":g.hero.position+Vector3.UP*1.14,
		"to":g.hero.position+Vector3.UP,"foot":g.hero.position}
	if not f.is_empty():
		effect.target=f.node
		effect.to=_focus(f)
		effect.foot=f.node.position
		effect.offset=effect.to-effect.foot
	g.effects.append(effect)
	return effect

func _ram(g,f,power:float):
	var point:Vector2=g.xz(f.node.position)
	var axis:Vector2=g.xz(g.hero.position).direction_to(point)
	_cue(g,21,.62,f)
	_hit(g,f,40.*power,COLORS[21],1.1,false)
	g.elements.smash(point,1.3)
	if _live(f) and f.kind!="boss":f.shove=axis*8.6
	g.cooldown[1]=0.

func _cleave(g,targets:Array,power:float):
	var origin:Vector2=g.xz(g.hero.position)
	var dir:=origin.direction_to(g.xz(targets[0].node.position))
	if dir.is_zero_approx():dir=Vector2.UP
	var slash:=_cue(g,22,.61,targets[0])
	var count:=0
	for f in targets:
		if not _live(f):continue
		var delta:Vector2=g.xz(f.node.position)-origin
		if delta.dot(dir)<0. or absf(delta.cross(dir))>1.03:continue
		slash.to=_focus(f)
		_hit(g,f,(68. if f.stun>0. else 45.)*power,COLORS[22],0.,false)
		count+=1
		if count==3:break

func _redoubt(g):
	ward=maxf(ward,4.)
	_end_field(redoubt)
	var shield:=_cue(g,23,4.)
	redoubt=shield
	shield.source=g.hero
	shield.heal=g.hp>0. and g.hp<g.max_hp*.5
	if shield.heal:
		g.hp=minf(g.max_hp,g.hp+g.max_hp*.2)
		g.sound.play("heal")

func _lance(g,f,power:float):
	var shard:=_cue(g,24,.64,f)
	shard["from"]=g.hero.cast_origin()
	var span:=1.4
	if f.kind!="boss" and f.stun>0.:span=2.4
	_hit(g,f,45.*power,COLORS[24],span,false)
	g.elements.freeze(f,span)
	g.elements.frost(g.xz(shard.foot),1.12)

func _nova(g,targets:Array,power:float):
	# Spend the one charge at the epicentre. Other conductors remain
	# available to a later Star Ray until the original three seconds expire.
	var center=_charged_target(targets)
	var surge:=_discharge(g,center)
	var burst:=_cue(g,26,.89,center)
	burst.boost=surge
	burst.radius=2.6
	var point:Vector2=g.xz(burst.foot)
	for f in _targets(g,point,burst.radius):
		if _live(f):_hit(g,f,(82. if surge else 58.)*power,COLORS[26],0.,false,point)
	g.elements.ignite(point,burst.radius)

func _hook(g,f,power:float):
	var anchor:Vector2=g.xz(g.hero.position)
	var point:Vector2=g.xz(f.node.position)
	var cable:=_cue(g,27,.67,f)
	cable.source=g.hero
	_hit(g,f,32.*power,COLORS[27],.52,false)
	if _live(f) and f.kind!="boss":
		# The movement integrator uses constant drag. Aim to stop at blade
		# distance, and let the usual walls and body collisions limit travel.
		var pull:=maxf(0.,point.distance_to(anchor)-1.16)
		f.shove=point.direction_to(anchor)*sqrt(pull*(40. if f.kind=="knight" else 36.))
	g.counter_time=maxf(g.counter_time,2.4)

func poisoned(f)->bool:
	return poison_steps>0 and _live(poison) and poison.node==f.node

func sentence_target(targets:Array):
	var prey=targets[0]
	for f in targets:
		if f.hp*prey.maximum<prey.hp*f.maximum:prey=f
	return prey

func _sentence(g,targets:Array,power:float):
	var prey=sentence_target(targets)
	var empowered:=poisoned(prey)
	var cut:=_cue(g,29,.74,prey)
	cut.boost=empowered
	_hit(g,prey,(105. if empowered else 72.)*power,COLORS[29],0.,false)

func _begin_field(g,id:int,power:float):
	# A short grace interval keeps the same visual alive during hit stop,
	# when the simulation clock and the effects clock briefly diverge.
	var field:=_cue(g,id,6.1 if id==25 else 5.1)
	field.damage=power*(26. if id==25 else 58.)
	field.time=0.
	field.next=.46 if id==25 else .36
	if id==25:
		field.source=g.hero
		field.remaining=3
		_end_field(orbit)
		orbit=field
	else:
		field.radius=1.6
		_end_field(mine)
		mine=field

func _end_field(field:Dictionary):
	if not field.is_empty():field.life=0.

func _tick_orbit(g,dt:float):
	var stop:=minf(6.,orbit.time+dt)
	orbit.time=stop
	orbit.life=orbit.max-stop
	while not orbit.is_empty() and orbit.next<=stop and orbit.remaining>0:
		var nearby:=_targets(g,g.xz(g.hero.position),6.)
		if nearby.is_empty():
			orbit.next=stop+.1
			break
		var f=nearby[0]
		var comet:=_cue(g,25,.39,f)
		comet["from"]=g.hero.position+Arcana.satellite(orbit.time,3-orbit.remaining)
		comet.shot=true
		orbit.remaining-=1
		orbit.next+=.72
		_hit(g,f,orbit.damage,COLORS[25],0.,false)
		g.sound.play("chime")
	if not orbit.is_empty() and (stop>=6. or orbit.remaining==0):
		_end_field(orbit)
		orbit={}

func _tick_mine(g,dt:float):
	mine.time=minf(5.,mine.time+dt)
	mine.life=mine.max-mine.time
	if mine.time<mine.next and mine.time<5.:return
	mine.next=mine.time+.07
	var center:Vector2=g.xz(mine.foot)
	if not _targets(g,center,mine.radius).is_empty():
		var blast:=_cue(g,28,.68)
		blast.foot=mine.foot
		blast.burst=true
		blast.radius=2.45
		var impact:float=mine.damage
		for f in _targets(g,center,blast.radius):
			if _live(f):_hit(g,f,impact,COLORS[28],1.2,false,center)
		g.elements.ignite(center,blast.radius)
		g.sound.play("heavy")
	elif mine.time<5.:return
	_end_field(mine)
	mine={}

func _tick_fields(g,dt:float):
	if not redoubt.is_empty() and (redoubt.life<=0. or ward<=0.):
		_end_field(redoubt)
		redoubt={}
	if orbit.is_empty() and mine.is_empty():return
	if not g.paths.can_fight():
		_end_field(orbit)
		_end_field(mine)
		orbit={}
		mine={}
		return
	if not orbit.is_empty():_tick_orbit(g,dt)
	if not mine.is_empty():_tick_mine(g,dt)

# Manual drag beats target lock. A lock selects the first victim
# of a chain or sweep, or the centre of a burst. Self and area spells and
# Sentence (lowest health) keep their own targeting rules.
const AIMED=[2,3,4,7,11,15,18,21,22,24,26,27]
const AIM_THRESHOLD:=.898794 # 26 degrees either side of the pointer

func aim_targets(g,id:int,axis:Vector2)->Array:
	var origin:Vector2=g.xz(g.hero.position)
	var candidates:=_targets(g,origin,MOVES[id][4])
	if id not in AIMED:return candidates
	if axis.is_zero_approx():
		var lock:Dictionary=g.assist.current()
		if lock.is_empty():return candidates
		# Never spend mana on the nearest foe when the selected one is out
		# of range. Preserve other targets only for hops and line attacks.
		for i in candidates.size():
			if is_same(candidates[i],lock):
				if id not in [2,22]:return [lock]
				candidates.push_front(candidates.pop_at(i))
				return candidates
		return []
	var dir:=axis.normalized()
	var index:=-1
	var score:=AIM_THRESHOLD
	# Already sorted by distance. When two targets line up, keep the near one.
	for i in candidates.size():
		var bearing:=origin.direction_to(g.xz(candidates[i].node.position))
		var dot:=bearing.dot(dir)
		if dot>score+.00001:
			score=dot
			index=i
	if index<0:return []
	var chosen=candidates.pop_at(index)
	if id not in [2,22]:return [chosen]
	candidates.push_front(chosen)
	return candidates

func use(p,slot:int,axis:=Vector2.ZERO)->bool:
	var g=p.g
	var id:int=p.skill_id(slot)
	var spec:Array=MOVES[id]
	var tint:Color=p.skill_tint(slot)
	var origin:Vector2=g.xz(g.hero.position)
	var targets:=[]
	if spec[4]>0.:
		targets=aim_targets(g,id,axis)
		if targets.is_empty():
			g.note("Нет цели по прицелу" if not axis.is_zero_approx() else "Нет цели в пределах %s м"%str(spec[4]),1.2)
			return false
	# An explicit choice may turn a standing hero. Never rotate the current
	# sword arc, the block sector, a moving character or an ongoing roll.
	var aimed:bool=id in AIMED and (not axis.is_zero_approx() or not g.assist.current().is_empty())
	if aimed and g.state=="idle":
		g.face=origin.direction_to(g.xz(targets[0].node.position))
		g.aim(g.hero,g.face)
	if g.wild.active:g.wild.stop_walk()
	if g.locals.active:g.locals.stop()
	g.destination=null
	g.mana-=p.cost(slot)
	p.cd[slot]=p.delay(slot)
	var power:float=p.power()
	var surge:=false
	g.visual14.emit_cast(id,targets)
	if id<21 and id not in [2,15]:g.ring(origin,minf(4.5,maxf(1.3,spec[4])),tint,.48)
	if id>=21:g.sound.play(SOUNDS[id-21])
	else:g.sound.play("chime" if id==15 else ["heavy","rune","thrust"][g.build.job])
	match id:
		0:
			g.invulnerable=maxf(g.invulnerable,1.4)
			g.cooldown[1]=0.
		1,5,8,13,16,20:
			var base:float={1:55.,5:37.,8:28.,13:30.,16:72.,20:47.}[id]
			var stun:=1.4 if id==1 else (2.4 if id==8 else 0.)
			if id==5:g.powder_cd=0.
			for f in targets:
				if not _live(f):continue
				if id==8:
					var span:=.54 if f.kind=="boss" else stun
					g.effects.append({"type":"hoarfrost","target":f.node,"foot":f.node.position,"life":span,"max":span})
				_hit(g,f,base*power,tint,stun)
				if id==8:g.elements.freeze(f,stun)
				if id==13 and not f.dead and f.kind!="boss":
					f.shove=g.xz(f.node.position).direction_to(origin)*7.
					f.wind=0.
				if id==20 and g.hp>0:g.hp=minf(g.max_hp,g.hp+4.)
			if id==8:g.elements.frost(origin,spec[4])
			if id==16:g.elements.ignite(origin,spec[4])
			if id in [1,5]:g.elements.smash(origin,spec[4])
		2:_chain(g,targets,power,tint,aimed)
		3:
			mark=targets[0]
			exposed=6.
			g.cooldown[3]=0.
			g.ring(g.xz(mark.node.position),1.,tint,.65)
		4:
			_hit(g,targets[0],48.*power,tint)
			if g.hp>0:g.hp=minf(g.max_hp,g.hp+g.max_hp*.15)
		6:regen=6.
		7:
			var f=targets[0]
			_hit(g,f,(120. if f.hp<f.maximum*.4 else 60.)*power,tint)
		9:
			g.mana=minf(g.max_mana,g.mana+g.max_mana*.4)
			fury=5.
		10:
			g.cooldown[2]=0.
			g.counter_time=2.2
		11:
			poison=targets[0]
			poison_steps=5
			poison_wait=.25
			poison_damage=18.*power
			g.ring(g.xz(poison.node.position),.8,tint,.56)
		12:ward=5.
		14:haste=6.
		15:surge=_star(g,targets,power,tint)
		17:
			g.cooldown[3]=0.
			g.invulnerable=maxf(g.invulnerable,2.)
		18:_hit(g,targets[0],(78. if targets[0].stun>0. else 52.)*power,tint)
		19:
			g.invulnerable=maxf(g.invulnerable,1.8)
			g.powder_cd=maxf(0.,g.powder_cd-4.)
		21:_ram(g,targets[0],power)
		22:_cleave(g,targets,power)
		23:_redoubt(g)
		24:_lance(g,targets[0],power)
		25,28:_begin_field(g,id,power)
		26:_nova(g,targets,power)
		27:_hook(g,targets[0],power)
		29:_sentence(g,targets,power)
	for info in g.floating:
		if info.get("technique",false):info.life=minf(info.life,.36)
	g.floating.append({"p":origin,"text":spec[0]+"  +25%" if surge else spec[0],"life":.9,"color":tint,"technique":true})
	return true
