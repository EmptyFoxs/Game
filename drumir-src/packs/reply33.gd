extends RefCounted

## A parry opens a choice. Waiting retains the block, attacking spends it.
## Only an instance ID travels with the actual stroke (or its one missile).
## This prevents an echo, a streamed-in copy or an unrelated hit inheriting it.
const WINDOW:=.75
const TINT:=[Color("ffcf78"),Color("c4b4ff"),Color("8cf0dc")]
const HELP:=["до 14 выносливости","до 8 маны","урон выше на 20%"]
var serial:=0
var _target:={}
var _until:=0.

func clear():
	_target={}
	_until=0.

func open(g,f):
	# Arrows can still bounce off an ordinary late block. Only a precise
	# parry on a vulnerable foe can create or replace a counter target.
	if g.state!="block" or g.phase*g.length_sec>g.Tempo.PARRY_WINDOW:return
	if f==null or f.dead or not is_instance_valid(f.node) or g.arena14.shielded(f):return
	serial+=1
	_target=f
	_until=g.elapsed+WINDOW

func ready(g)->bool:
	if _target.is_empty():return false
	if g.elapsed>=_until or g.hp<=0 or g.state not in ["block","idle","run"] or _target.dead or _target.get("veiled",false):
		return false
	if not is_instance_valid(_target.node) or _target.node.is_queued_for_deletion() or not _target.node.is_visible_in_tree():return false
	for f in g.foes:
		if is_same(f,_target):return not g.arena14.shielded(f)
	return false

func tick(g):
	if not _target.is_empty() and not ready(g):clear()

func remaining(g,f)->float:
	if not is_same(f,_target) or not ready(g):return 0.
	return clampf((_until-g.elapsed)/WINDOW,0.,1.)

func spend(g,pressed:int)->int:
	# A touch begun before the parry must not opt in on drag release.
	if pressed>=0 and pressed!=serial:return 0
	if not ready(g):return 0
	var id:int=_target.node.get_instance_id()
	clear()
	return id

func contact(g,f,id:int,amount:float)->float:
	if id==0 or id!=f.node.get_instance_id() or g.hp<=0. or roundi(amount)<=0:return amount
	var job:int=g.build.job
	var at:Vector2=g.xz(f.node.position)
	var text:="Ответный удар"
	match job:
		0:
			var before:float=g.tempo.stamina
			g.tempo.stamina=minf(g.tempo.CAPACITY,before+14.)
			var gain:=roundi(g.tempo.stamina-before)
			if gain>0:text="+%d выносливости"%gain
		1:
			var before:float=g.mana
			g.mana=minf(g.max_mana,before+8.)
			var gain:=roundi(g.mana-before)
			if gain>0:text="+%d маны"%gain
		2:
			text="Выпад  +20%"
			amount*=1.2
	g.ring(at,1.08,TINT[job],.32)
	g.floating.append({"p":at,"text":text,"life":.87,"color":TINT[job]})
	return amount
