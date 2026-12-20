extends RefCounted

# Title, medallion, mana, recovery, range (zero means self), effect.
# IDs 0..11 belong to a path. Each class contributes three interchangeable moves.
const MOVES=[
	["Отражение",1,9,13.,0.,"Невредимость на 1,4 с. Блок снова готов."],
	["Разлом",0,16,11.,3.8,"55 урона вокруг. Оглушение на 1,4 с."],
	["Цепь молний",6,22,10.,7.,"До 3 целей по 52 урона. Даёт заряд на 3 с."],
	["Печать Тени",3,16,12.,7.,"+40% урона по цели на 6 с. Тень готова."],
	["Укус",7,11,11.,3.6,"48 урона. Верни 15% от запаса здоровья."],
	["Картечь",8,15,12.,4.,"37 урона по кругу. Порох снова готов."],
	["Клятва",4,12,16.,0.,"Восстанови 24% здоровья за 6 с."],
	["Казнь",0,14,9.,4.,"60 урона. Вдвое больше ниже 40% здоровья цели."],
	["Ледостав",6,19,12.,4.7,"28 урона по кругу. Заморозка на 2,4 с."],
	["Перелив",5,0,15.,0.,"Верни 40% маны. +30% урона на 5 с."],
	["Финт",7,10,9.,0.,"Перекат готов. Следующий удар за 2,2 с сильнее на 50%."],
	["Ядовитая игла",3,13,9.,6.,"Пять порций яда по 18 урона за 5 с."],
	["Живая броня",2,10,13.,0.,"Получай на 45% меньше урона в течение 5 с."],
	["Стяжка",8,12,8.,5.,"Притяни обычных врагов. Всем по 30 урона."],
	["Боевой клич",5,18,16.,0.,"Удары быстрее на 30% и сильнее на 20% на 6 с."],
	["Звёздный луч",0,14,6.,8.,"64 урона по одной цели. По цели с зарядом — 80."],
	["Пепел",8,24,13.,5.,"Огненный круг наносит 72 урона всем рядом."],
	["Двойник",2,18,18.,0.,"Тень готова. Невредимость на 2 с."],
	["Выпад",5,8,6.,4.2,"52 урона. По оглушённой цели на 50% больше."],
	["Дымовая завеса",2,13,14.,0.,"Невредимость на 1,8 с. Откат пороха −4 с."],
	["Веер клинков",0,16,12.,5.3,"По 47 урона всем рядом. Лечение по 4 за цель."]
]
const NEED=[1,1,5,9]
const CHARGE=[1,3]
var ward:=0.
var fury:=0.
var haste:=0.
var regen:=0.
var mark={}
var exposed:=0.
var poison={}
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
	return not f.is_empty() and not f.dead and is_instance_valid(f.node) and not f.node.is_queued_for_deletion()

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
	if poison_steps<=0:return
	poison_wait-=dt
	while poison_wait<=0. and poison_steps>0:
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

func _hit(g,f,amount:float,tint:Color,stun:=0.,circle:=true):
	var origin:Vector2=g.xz(g.hero.position)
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

func _beam(g,a:Vector3,b:Vector3,color:Color,size:=.16,life:=.28):
	var axis:=Vector3.UP if absf(a.y-b.y)<.8 else Vector3.RIGHT
	var half:=axis*size*.5
	g.effects.append({"type":"steel","a":PackedVector3Array([a-half,a+half]),
		"b":PackedVector3Array([b-half,b+half]),"life":life,"max":life,"color":color})

func _focus(f)->Vector3:
	return f.node.position+Vector3.UP*(1.42 if f.kind=="boss" else 1.04)

func _chain(g,targets:Array,power:float,tint:Color):
	# Only candidates inside the original seven-metre cast and visible from
	# the caster are eligible. Each hop must also see the next target.
	var from:Vector3=g.hero.cast_origin()
	var prev:Vector2=g.xz(g.hero.position)
	var source=g.hero
	conductors.clear()
	charge_time=CHARGE_SECONDS
	for hop in mini(3,targets.size()):
		var index:=-1
		var best:=INF
		for j in targets.size():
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
		_hit(g,f,52.*power,tint,0.,false)
		if _live(f):conductors[f.node.get_instance_id()]=true
		from=at
		source=f.node
		prev=g.xz(at)
	if conductors.is_empty():charge_time=0.

func _star(g,targets:Array,power:float,tint:Color)->bool:
	var f=targets[0]
	for candidate in targets:
		if charged(candidate):
			f=candidate
			break
	var surge:=charged(f)
	if surge:
		conductors.erase(f.node.get_instance_id())
		if conductors.is_empty():charge_time=0.
		g.sound.play("crystal")
	g.effects.append({"type":"starlight","foot":f.node.position,"to":_focus(f),"charged":surge,
		"target":f.node,"offset":_focus(f)-f.node.position,
		"life":.84,"max":.84})
	_hit(g,f,(80. if surge else 64.)*power,tint,0.,false)
	return surge

func use(p,slot:int)->bool:
	var g=p.g
	var id:int=p.id_for(p.loadout[p.selected][slot])
	var spec:Array=MOVES[id]
	var tint:Color=p.skill_tint(slot)
	var origin:Vector2=g.xz(g.hero.position)
	var targets:=[]
	if spec[4]>0.:
		targets=_targets(g,origin,spec[4])
		if targets.is_empty():
			g.note("Нет цели в пределах %s м"%str(spec[4]),1.2)
			return false
	if g.wild.active:g.wild.stop_walk()
	if g.locals.active:g.locals.stop()
	g.destination=null
	g.mana-=p.cost(slot)
	p.cd[slot]=p.delay(slot)
	var power:float=p.power()
	var surge:=false
	if id not in [2,15]:g.ring(origin,minf(4.5,maxf(1.3,spec[4])),tint,.48)
	g.sound.play("chime" if id==15 else ["heavy","rune","thrust"][g.build.job])
	var start:Vector3=g.hero.position+Vector3.UP*1.17
	if id in [3,4,7,11,18]:
		var end:Vector3=targets[0].node.position+Vector3.UP
		_beam(g,start,end,tint,.15)
	if id in [1,5,13,16,20]:
		for i in 3:
			g.effects.append({"type":"slash","p":origin,"dir":Vector2.UP.rotated(i*TAU/3.),
				"radius":spec[4],"life":.32,"max":.32,"side":1 if id==13 else 0,"color":tint})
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
				if id==13 and not f.dead and f.kind!="boss":
					f.shove=g.xz(f.node.position).direction_to(origin)*7.
					f.wind=0.
				if id==20 and g.hp>0:g.hp=minf(g.max_hp,g.hp+4.)
		2:_chain(g,targets,power,tint)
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
	for info in g.floating:
		if info.get("technique",false):info.life=minf(info.life,.36)
	g.floating.append({"p":origin,"text":spec[0]+"  +25%" if surge else spec[0],"life":.9,"color":tint,"technique":true})
	return true
