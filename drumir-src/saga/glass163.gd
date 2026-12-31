extends RefCounted

# Three measures of water shared by two jackets. Once the cistern is
# empty the pumps draw from one another. The player can instead take
# a rubbing of the twin blade and reverse the negative against the pane.
const ID:=163
const KEY:=652
const REGION:=10
const SITES:=["glass163_pane","glass163_left","glass163_right","glass163_soot"]
const SPOTS:=[Vector2(2.64,4.81),Vector2(-5.53,2.02),Vector2(5.37,-1.43),Vector2(-2.67,5.28)]
const AFTER:=[
	"Стекло остыло. Искры погасли, ученики целы.",
	"Под копотью проступило клеймо Гестии. Два клинка вышли из одного горна."
]
const PAPER:=9
const NEGATIVE:=10
const POSITIVE:=11

static func valid(n:int)->bool:return n>=0 and n<=POSITIVE and n!=8
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="forge" and l.sites.has("forge")

static func target(s)->int:
	# Which pane is hottest depends on what the clasp brought back.
	return 5 if s.witness.history.get(644)==[10,"dungeon",1] else 7

static func clamp_ready(s)->bool:return s.witness.history.get(649)==[10,"dungeon",1]

static func hint(s)->String:
	var n:=stage(s)
	match n:
		PAPER:return "Приложи закопчённую бумагу к стеклу."
		NEGATIVE:return "Знак зеркальный. Переверни лист у сажи."
		POSITIVE:return "Сверь оттиск с клинком за стеклом."
		0:return "Качай воду с двух сторон или возьми бумагу у сажи."
	if n==target(s):return "Риски совпали. Открой оба крана у стекла."
	return "Вода Л/П %d/%d. Нужно %d/%d. Насос забирает избыток."%[n%3,n/3,target(s)%3,target(s)/3]

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n==NEGATIVE or (not n and clamp_ready(s)):return SITES[3]
	if n>=PAPER or n==target(s):return SITES[0]
	return SITES[1 if n%3<target(s)%3 else 2]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Остывшее стекло" if not side else "Клеймо Гестии","Левый насос","Правый насос","Листы с оттисками"][i]
	if i==3:return "Перевернуть лист" if n==NEGATIVE else ("Убрать бумагу" if n>=PAPER else "Закоптить лист")
	if i==0:
		if n==PAPER:return "Прижать лист"
		if n>=NEGATIVE:return "Сверить оттиск"
		return "Открыть краны"
	var level:=0 if n>=PAPER else (n%3 if i==1 else n/3)
	return ("Левый насос · " if i==1 else "Правый насос · ")+str(level)

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"forge",-1])[2]
	var n:=stage(s)
	for i in SITES.size():
		var key:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.position=Vector3(SPOTS[i].x,0.,SPOTS[i].y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":SPOTS[i],"state":-1}
		var item:Dictionary=l.sites[key]
		var mark:=n+16*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side,target(s))

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	var message:=""
	if i==0:
		if n==target(s):side=0
		elif n==PAPER:
			n=POSITIVE if clamp_ready(s) else NEGATIVE
			if n==POSITIVE:message="Обрезок нити удержал лист изнанкой. Сверь клеймо."
		elif n==POSITIVE:side=1
		elif not n:message="Три меры воды. Левый насос %d, правый %d. Или сними оттиск."%[target(s)%3,target(s)/3]
	elif i==3:
		if n==NEGATIVE:n=POSITIVE
		elif n>=PAPER:n=0
		else:n=PAPER
	elif n>=PAPER:
		message="Сначала убери лист у сажи, чтобы он не размок."
	else:
		var left:=n%3
		var right:=n/3
		if i==1 and left<2:
			if left+right==3:right-=1
			left+=1
		elif i==2 and right<2:
			if left+right==3:left-=1
			right+=1
		n=left+right*3
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"forge",side]
		s.signal_event("room",REGION,"forge")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	if message.is_empty():message=AFTER[side] if side>=0 else hint(s)
	l.g.note(message,6.)
	l.g.trail.speech.say(l.g.trail,message,"Ярослав")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,goal:int)->Mesh:
		rng.seed=1630+i
		var cold:=Color("78daf6")
		if i in [1,2]:
			var v:=goal if side==0 else (0 if n>=9 else n)
			var level:=v%3 if i==1 else v/3
			var mark:=goal%3 if i==1 else goal/3
			band(0.,0.,.45,.38,.9,OAK,WOOD,12)
			for y in [.13,.79]:band(0.,0.,y,.4,.07,BRONZE,METAL,12)
			band(0.,0.,.91,.34,.04,WATER_BLUE,WATER,12)
			rod(U*.87,U*1.58,.07,BRASS,METAL,8)
			rod(U*1.38-X*.23,U*1.59+X*.43,.055,IRON,METAL)
			for j in 2:
				box(0.,.33+.23*j,.389,.21,.16,.04,cold if j<level else DARK,GLASS)
				if j+1==mark:box(.18,.33+.23*j,.36,.13,.055,.05,FIRE,LIGHT)
			return finish()
		box(0.,.37,0.,.83,.74,.49,BEAM,WOOD)
		box(0.,.79,0.,1.09,.12,.62,OAK,WOOD)
		if i==3:
			band(-.29,0.,.9,.17,.12,IRON,METAL,9)
			band(-.29,0.,.97,.14,.04,DARK,STONE,9)
			for j in 3:box(.17+.02*j,.88+.035*j,0.,.41,.035,.52,IVORY,CLOTH)
			if n>=9 or side==1:box(.22,.99,0.,.24,.026,.36,DARK,CLOTH)
			return finish()
		for d:float in S:box(.49*d,1.36,0.,.073,1.06,.15,BRASS,METAL)
		box(0.,1.86,0.,1.07,.095,.18,BRASS,METAL)
		box(0.,1.36,0.,.91,.94,.062,cold if side==0 else Color("6d3338"),GLASS)
		for d:float in S:
			var h:=U*1.11+Z*.1+X*.21*d
			rod(h-U*.16,h,.05,OAK,WOOD)
			rod(h-X*.13,h+X*.13,.04,BRASS,METAL)
			rod(h,h+U*.62,.102,cold if side==0 else FIRE,METAL if side==0 else LIGHT,5,.017)
		if n>=10 or side==1:
			var sign_x:=-1. if n==10 else 1.
			box(0.,1.35,.22,.42,.5,.03,IVORY,CLOTH)
			box(0.,1.36,.25,.06,.35,.026,DARK,METAL)
			box(sign_x*.06,1.49,.25,.16,.055,.026,DARK,METAL)
		return finish()
