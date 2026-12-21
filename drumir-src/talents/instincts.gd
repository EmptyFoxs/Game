extends RefCounted

# The first three are shared. The other three choices belong to the hero's class.
# Timers use combat seconds, never the path's accelerated ability recovery clock.
const DATA=[
	["Живучесть","Победа возвращает 7% здоровья.","Не чаще раза в 6 секунд.",1,4,"91e9ac"],
	["Несгибаемость","При здоровье ниже 35% входящий урон","снижается на 20%.",2,1,"ffc785"],
	["Связка","Примени разные умения за 4 с. Первое","восстановится на 2 с быстрее.",4,6,"82dff9"],
	["Щит рассвета","Удачное парирование возвращает 10 маны","и сокращает откат переката на 1 с.",1,1,"ffdb86"],
	["Кузнечный ритм","Третий удар меча сокращает откат обоих","умений на 0,8 с. Один раз за взмах.",3,0,"f8a960"],
	["Слом строя","Меч наносит на 22% больше урона врагу","во время замаха или подготовки выстрела.",7,5,"ff907d"],
	["Третий импульс","Третье попадание заряженным посохом","возвращает 12 маны.",1,6,"8ce3ff"],
	["Проводник Тени","Попадание Тени посохом ускоряет откат","обоих умений на 1 с. Раз в 1,5 с.",3,3,"cea4ff"],
	["Зимнее эхо","Заряд посоха бьёт оглушённую цель","на 30% сильнее. Работает и с заморозкой.",7,6,"a4f1ef"],
	["Ускользание","Уклонение от удара во время переката","возвращает 8 маны и ускоряет порох на 2 с.",1,7,"97eee0"],
	["Дуэль","Третье попадание клинком по одной цели","за 4 с наносит на 40% больше урона.",3,0,"ffa4b1"],
	["Едкая смесь","Клинок наносит на 25% больше урона","отравленной цели.",7,8,"bfe87c"]
]
const UNLOCK=[1,5]
var last_move:=-1
var link_time:=0.
var shots:=0
var duel_id:=0
var cuts:=0
var duel_time:=0.
var locks:={}
var flash:={}
var guard_low:=false

func clear_combo():
	last_move=-1
	link_time=0.
	shots=0
	cuts=0
	duel_time=0.
	duel_id=0
	guard_low=false

func reset():
	clear_combo()
	locks.clear()
	flash.clear()

func tick(dt:float):
	link_time=maxf(0.,link_time-dt)
	duel_time=maxf(0.,duel_time-dt)
	for timers in [locks,flash]:
		for i in timers.keys():
			timers[i]-=dt
			if timers[i]<=0:timers.erase(i)

func show(p,id:int,delay:=0.):
	var g=p.g
	if delay>0.:locks[id]=delay
	if flash.has(id) or g.hp<=0 or not is_instance_valid(g.hero):return
	flash[id]=.94
	var color:=Color(DATA[id][5])
	var pos:Vector2=g.xz(g.hero.position)
	g.ring(pos,1.08,color,.37)
	for line in g.floating:
		if line.get("instinct",false):line.life=minf(line.life,.24)
	g.floating.append({"instinct":true,"p":pos+Vector2(0.,-.85),"text":DATA[id][0],"life":1.1,"color":color})

func cast(p,slot:int):
	if not p.has_trait(2):return
	var id:int=p.skill_id(slot)
	if link_time>0. and last_move!=id and p.ready_at.get(last_move,0.)>p.clock:
		p.ready_at[last_move]=maxf(p.clock,p.ready_at[last_move]-2.)
		p._restore_delays()
		show(p,2)
	last_move=id
	link_time=4.

func kill(p):
	var g=p.g
	if not p.has_trait(0) or locks.has(0) or g.hp<=0. or g.hp>=g.max_hp:return
	g.hp=minf(g.max_hp,g.hp+g.max_hp*.07)
	show(p,0,6.)

func protect(p,amount:float)->float:
	if not p.has_trait(1) or p.g.hp>=p.g.max_hp*.35:
		guard_low=false
		return amount
	if not guard_low:show(p,1)
	guard_low=true
	return amount*.8

func parry(p):
	if not p.has_trait(3):return
	var g=p.g
	g.mana=minf(g.max_mana,g.mana+10.)
	g.cooldown[2]=maxf(0.,g.cooldown[2]-1.)
	show(p,3)

func dodge(p):
	if not p.has_trait(9):return
	var g=p.g
	g.mana=minf(g.max_mana,g.mana+8.)
	g.powder_cd=maxf(0.,g.powder_cd-2.)
	show(p,9)

func blade(p,f,chain:int,amount:float)->float:
	if chain==2 and p.has_trait(4) and not locks.has(4):
		p._recover(.8)
		show(p,4,.35)
	if p.has_trait(5) and f.wind>0.:
		amount*=1.22
		show(p,5)
	if p.has_trait(10):
		var uid:int=f.node.get_instance_id()
		if duel_id!=uid or duel_time<=0.:
			cuts=0
			duel_id=uid
			duel_time=4.
		cuts+=1
		if cuts>=3:
			cuts=0
			duel_time=0.
			amount*=1.4
			show(p,10)
	if p.has_trait(11) and p.arts.poison_steps>0 and p.arts.poison.get("node")==f.node:
		amount*=1.25
		show(p,11)
	return amount

func bolt_power(p,f,value:float,echo:bool,weak:bool)->float:
	if f.stun<=0. or weak or echo or not p.has_trait(8):return value
	show(p,8)
	return value*1.3

func bolt(p,echo:bool,weak:bool):
	if weak:return
	if echo and p.has_trait(7) and not locks.has(7):
		p._recover(1.)
		show(p,7,1.5)
	if not echo and p.has_trait(6):
		shots+=1
		if shots==3:
			shots=0
			p.g.mana=minf(p.g.max_mana,p.g.mana+12.)
			show(p,6)
