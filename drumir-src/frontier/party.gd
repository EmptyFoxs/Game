extends RefCounted

const Friend=preload("res://frontier/companions.gd")
const NAMES:=["Искра","Иней","Вереск","Кисточка","Галька","Тиша","Глеб","Яромир","Торен"]
const TYPES:=["Рыжая лисица","Полярный волк","Лесной олень","Степная рысь","Речная черепаха","Лунный филин","Щитоносец","Лекарь","Оружейник"]
const COST:=[0,0,0,0,0,0,24,42,60]
const WAIT:=[5.,5.,9.,4.,8.,6.,7.,10.,5.]
const RANK:=[0,6,16,30,48]
var slots:=[-1,-1]
var xp:=[-1,-1,-1,-1,-1,-1,-1,-1,-1]
var models:=[null,null]
var locks:=[0.,0.]
var g

func _valid(m)->bool:
	return m!=null and is_instance_valid(m.actor) and not m.actor.is_queued_for_deletion()

func _dispose(k:int):
	if _valid(models[k]):
		models[k].actor.hide()
		models[k].actor.queue_free()
	models[k]=null

func reset():
	for k in 2:_dispose(k)
	locks=[0.,0.]
	slots=[-1,-1]
	xp.fill(-1)

func rank(id:int)->int:
	var r:=0
	while r<5 and xp[id]>=RANK[r]:r+=1
	return r

func earn(id:int,points:int):
	if xp[id]<0:return
	var old:=rank(id)
	xp[id]=mini(RANK[-1],xp[id]+points)
	if rank(id)>old and g.page=="":g.note("%s   ·   Ранг %d"%[NAMES[id],rank(id)])

func choose(id:int):
	var k:=int(id>=6)
	_dispose(k)
	slots[k]=-1 if slots[k]==id else id
	# A swap cannot refresh the skill.
	locks[k]=maxf(locks[k],2.2)

func explain(id:int)->String:
	var r:=maxi(1,rank(id))
	match id:
		0:return "Наносит %d ед. урона огнём."%(10+3*r)
		1:return "Снимает %d%% равновесия врага."%(30+6*r)
		2:return "Восстанавливает %d%% здоровья в бою."%(3+r)
		3:return "Урон %d. Вдвое больше, если у цели меньше 40%% здоровья."%(6+2*r)
		4:return "На %.1f с защищает от ударов."%(.4+.1*r)
		5:return "Возвращает %d ед. маны."%(5+2*r)
		6:return "Оглушает на %.1f с. У боссов сбивает равновесие."%(.5+.1*r)
		7:return "Лечит на %d%% при здоровье ниже 65%%."%(8+2*r)
		_:return "Ослабляет цель и ускоряет оба умения на %.1f с."%(.5+.2*r)

func _assist(unit,f:Dictionary,k:int):
	var id:int=unit.id
	var r:=rank(id)
	var target:Vector2=g.xz(f.node.position)
	var at:Vector2=g.xz(unit.actor.position)
	var hero:Vector2=g.xz(g.hero.position)
	if not g.clear_path(at,target,.05):return
	var c:Color=Friend.TINT[id]
	var tag:String=NAMES[id]
	var aid:=false
	match id:
		0,3:
			# Keep the player's one-shot counterattack and guard break.
			if g.counter_time>0 or f.get("breach",0.)>0:return
			var n:=10+r*3 if id==0 else 6+r*2
			if id==3 and f.hp<f.maximum*.4:n*=2
			g.damage_foe(f,float(n),at.direction_to(target))
		1:g.motion.load_guard(f,.3+.06*r)
		2,7:
			if g.hp>=g.max_hp*(.98 if id==2 else .65):return
			var healed:=minf(g.max_hp-g.hp,ceilf(g.max_hp*((3+r) if id==2 else (8+2*r))*.01))
			g.hp+=healed
			tag+="  +%d"%roundi(healed)
			aid=true
		4:
			if g.invulnerable>0. or (f.wind<=0. and g.arrows.is_empty()):return
			g.invulnerable=.4+.1*r
			tag+="  ·  Щит"
			aid=true
		5:
			if g.mana>=g.max_mana-2.:return
			g.mana=minf(g.max_mana,g.mana+5+2*r)
			tag+="  ·  Мана"
			aid=true
		6:
			if f.kind=="boss":g.motion.load_guard(f,.44+r*.08)
			else:
				f.stun=maxf(f.stun,.5+.1*r)
				f.wind=0.
		8:
			g.motion.load_guard(f,.27)
			for i in g.paths.cd.size():
				g.paths.cd[i]=maxf(0.,g.paths.cd[i]-.5-.2*r)
				if g.paths.equipped(i):g.paths.ready_at[g.paths.skill_id(i)]=g.paths.clock+g.paths.cd[i]
			tag+="  ·  Ковка"
			aid=true
	locks[k]=WAIT[id]
	unit.burst=.49
	var end:=hero if aid else target
	var height:float=[.68,.83,1.16,.66,.36,1.57,1.29,1.34,1.15][id]
	unit.aid.show(unit.actor,g.floor_pos(at,height),g.floor_pos(end,1.),c,aid)
	g.ring(at,.56,c,.34)
	g.ring(end,.94,c,.43)
	g.floating.append({"p":end,"text":tag,"life":1.08,"color":c})

func _enemy(at:Vector2)->Dictionary:
	if g.in_city or g.keeper!=null or (g.locals.active and not g.locals.hostile()):return {}
	var best:=7.
	var foe:={}
	for f in g.foes:
		if f.dead or not f.active or f.get("pack",{}).get("returning",false):continue
		var q:Vector2=g.xz(f.node.position)
		var d:=q.distance_to(at)
		if d<best and g.clear_path(at,q,.05):
			best=d
			foe=f
	return foe

func tick(dt:float):
	if slots==[-1,-1]:return
	var hero:Vector2=g.xz(g.hero.position)
	var face:Vector2=g.face.normalized()
	var offstage:bool=g.wild.sail() or (g.locals.active and not g.locals.hostile() and g.locals.kind!="city")
	var foe:Dictionary={} if offstage else _enemy(hero)
	for k in 2:
		var id:int=slots[k]
		if id<0:continue
		locks[k]=maxf(0.,locks[k]-dt)
		var m=models[k]
		if offstage:
			if _valid(m):m.actor.hide()
			continue
		var gap:=1.67 if g.stable.is_mounted() else 1.15
		var side:=1. if k==1 else -1.
		var aim:=hero-face*gap+face.orthogonal()*side*1.07
		var close:bool=id in [1,3,6]
		if not foe.is_empty() and close:
			var q:Vector2=g.xz(foe.node.position)
			var front:=q.direction_to(hero)
			aim=q+(front*.56+front.orthogonal()*side*.81)
		if not _valid(m):
			m=Friend.new()
			m.make(g.units,id,g.shadow_mesh)
			models[k]=m
			m.actor.position=g.hero.position
		var origin:Vector2=g.xz(m.actor.position)
		if not m.actor.visible or origin.distance_to(hero)>7.8:
			origin=hero
			m.actor.show()
		var d:=origin.distance_to(aim)
		var next:=origin
		if d>.108:
			var velocity:=minf(17.,1.+d*5.6)
			var delta:=origin.direction_to(aim)*minf(dt*velocity,d)
			next=g.slide(origin,delta,.19)
			if g.wild.active and id!=5 and not g.wild.data.land(next):next=origin
		m.actor.position=g.floor_pos(next)
		var heading:Vector2=origin.direction_to(next) if next.distance_to(origin)>.003 else face
		if not foe.is_empty() and d<.61:heading=next.direction_to(g.xz(foe.node.position))
		if not heading.is_zero_approx():
			m.actor.rotation.y=lerp_angle(m.actor.rotation.y,atan2(-heading.x,-heading.y)+(PI if k==1 else 0.),1.-exp(-dt*12.))
		m.update(dt,next.distance_to(origin))
		if not foe.is_empty() and not foe.dead and locks[k]<=0. and (not close or next.distance_to(g.xz(foe.node.position))<1.64):
			_assist(m,foe,k)
