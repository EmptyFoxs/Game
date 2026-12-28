extends RefCounted

const AUTO=0
const COVER=1
const COMBINE=2
const ORDERS=["Свободно","Прикрытие","Связка"]
const HINTS=[
	"Спутники выбирают момент для своей обычной помощи.",
	"Ближний спутник примет часть удара. Раненому нужно время.",
	"После помощи второй готовый спутник добавит свой приём."]
const CAPTIONS=["Страховка","Верный угол","Удар в обух","Перевязка","Сигнал сбора"]
const WOUND_TIME=8.
const LINK_DELAY=9.

var order:=AUTO
var recovery:=[0.,0.,0.,0.,0.]
var cooldown:=0.

func clear():
	recovery.fill(0.)
	cooldown=0.

func fresh():
	clear()
	order=AUTO

func write(cfg:ConfigFile):
	cfg.set_value("chronicle","orders30",order)

func read_save(cfg:ConfigFile):
	fresh()
	var value=cfg.get_value("chronicle","orders30",AUTO)
	if value is int and value in [AUTO,COVER,COMBINE]:order=value

func tick(dt:float):
	cooldown=maxf(0.,cooldown-dt)
	for i in recovery.size():recovery[i]=maxf(0.,recovery[i]-dt)

func draw(h,centre:Vector2):
	h.words("Приказ",centre-Vector2(285,0),20,h.GOLD)
	for i in ORDERS.size():
		h.button("company23_order"+str(i),ORDERS[i],centre+Vector2(-102.+i*172.,0),162,i==order,56.)

func _ready(t,i:int,maximum:float)->bool:
	var c=t.company
	if recovery[i]>0. or c.delay[i]>0. or not c.march.members.has(i):return false
	var m:Dictionary=c.march.members[i]
	return m.act<=0. and t.g.xz(t.g.hero.position).distance_squared_to(t.g.xz(m.node.position))<=maximum*maximum

func _engaged(t)->bool:
	return t.active and not t.done and t.g.page=="" and (t.kind!="infiltrate" or t.g.watch.alert())

func cover(t,amount:float,source,smash:bool)->float:
	if order!=COVER or source==null or not _engaged(t):return amount
	var c=t.company
	var g=t.g
	var at:Vector2=g.xz(g.hero.position)
	for i in c.party:
		if not _ready(t,i,2.8):continue
		var absorbed:=floorf(amount*(.34 if smash else .48))
		if absorbed<1.:return amount
		recovery[i]=WOUND_TIME*(1. if smash else .7)*(.7 if c.vows.spare(i) else 1.)
		c._help(t,i,at,"Ранен при защите",false)
		for peer in c.party:
			if peer==i or not _ready(t,peer,5.):continue
			if peer==3:
				recovery[i]=minf(recovery[i],2.)
				c._help(t,peer,at,"Перевязал рану",false)
			elif _follow(t,peer,at,source):
				var point:Vector2=g.xz(source.node.position) if peer==2 else at
				c._help(t,peer,point,CAPTIONS[peer],false)
			break
		return amount-absorbed
	return amount

func combine(t,lead:int,at:Vector2):
	var c=t.company
	if order!=COMBINE or cooldown>0. or c.party.size()!=2 or not _engaged(t):return
	var peer:int=c.party[1] if c.party[0]==lead else c.party[0]
	if not _ready(t,peer,5.):return
	var target:Dictionary={}
	var nearest:=4.8*4.8
	var here:Vector2=t.g.xz(t.g.hero.position)
	var threatened:=false
	for f in t.g.foes:
		if f.dead or not f.active:continue
		var pos:Vector2=t.g.xz(f.node.position)
		threatened=threatened or here.distance_squared_to(pos)<64.
		var d:=at.distance_squared_to(pos)
		if f.kind!="boss" and d<nearest:
			target=f
			nearest=d
	if not threatened:return
	if not _follow(t,peer,at,target if not target.is_empty() else null):return
	cooldown=LINK_DELAY
	var point:Vector2=t.g.xz(target.node.position) if peer==2 else at
	c._help(t,peer,point,CAPTIONS[peer],false)

func _follow(t,i:int,at:Vector2,foe)->bool:
	var g=t.g
	match i:
		0:
			g.invulnerable=maxf(g.invulnerable,.65)
			g.ring(at,1.9,Color("90ceb3"),.75)
		1:
			g.counter_time=maxf(g.counter_time,1.8)
		2:
			if foe==null or foe.dead or foe.kind=="boss":return false
			foe.stun=maxf(foe.stun,1.05)
			foe.wind=0.
		3:
			if g.hp>=g.max_hp:return false
			g.hp=minf(g.hp+roundf(g.max_hp*.11),g.max_hp)
		4:
			g.mana=minf(g.max_mana,g.mana+14.)
			g.tempo.stamina=minf(g.tempo.CAPACITY,g.tempo.stamina+16.)
	return true
