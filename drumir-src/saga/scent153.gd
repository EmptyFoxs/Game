extends RefCounted

const ID:=153
const KEY:=613
const REGION:=2
const SITES:=["scent153_briar","scent153_medic","scent153_lances"]
const AFTER:=[
	"Саблезуб узнал запах Багиры на руках лекаря. У тёрна осталась снятая повязка. Лапа больше не кровит.",
	"Дозор натёр древки шерстью Багиры и прошёл мимо зверя. В стойке остались только кожаные петли."
]
const Medic=preload("res://folk/npc.gd")
const Figure=preload("res://portraits/figure.gd")
# Zero = bare hands, one = damp dressing. Store the remaining length
# of the scent trail in half-metres, never a wall clock or a scene timer.
const DAMP:=128
const MASK:=127

static func valid(n:int)->bool:
	return n>=0 and n<=255 and n not in [128,129]

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if valid(n) else 0

static func hint(s)->String:
	var n:=stage(s)
	if n==0:return "В сухом рву возьми у лекаря мокрую повязку или неси сухую шерсть с тёрна прямо к копьям."
	if n==1:return "Проведи мокрой повязкой по шерсти Багиры на тёрне. Зверь узнает запах на руках лекаря."
	var left:=((n&MASK)-1)*.5
	if n&DAMP:return "Отнеси повязку лекарю. Запаха хватит на %.1f м. У тёрна можно взять сухую шерсть взамен."%left
	return "Натри копья шерстью. Запаха хватит на %.1f м. Для лечения смочи повязку у лекаря и вернись к тёрну."%left

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var n:=stage(l.g.saga)
	if n<=1:return SITES[0]
	return SITES[1 if n&DAMP else 2]

static func positions(l)->Array[Vector2]:
	# A closed gate and both saved patrols can crowd the entrance.
	# Try the occupied neighbourhoods in different orders, then use
	# the alcoves of the old patrol as anchors without moving the patrol.
	var anchors:=[l.data.start,l.sites.secret.pos,l.sites.chest.pos]
	for key in ["lower152_watch","lower152_breach","lower152_stairs","flash151_shutter","flash151_release","flash151_mirror"]:
		if l.sites.has(key):anchors.append(l.sites[key].pos)
	for i in anchors.size():
		var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors.slice(0,3))
		if points.size()==3:return points
		anchors.append(anchors.pop_front())
	return []

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for k in SITES:
			if not l.sites.has(k):continue
			if l.target==k:l.stop()
			l.sites[k].node.free()
			l.sites.erase(k)
		return
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=3:return
		for i in 3:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
		var medic:=Medic.new()
		medic.name="FieldMedic"
		l.sites[SITES[1]].node.add_child(medic)
		medic.setup("priest")
		medic.position=Vector3(.0,.0,-.52)
		medic.scale=Vector3.ONE*.89
		var beast:=Figure.new()
		l.sites[SITES[0]].node.add_child(beast)
		beast.make("Саблезуб")
		beast.position=Vector3(.36,0.,-.16)
		beast.scale=Vector3.ONE*.72
		l.sites[SITES[0]].beast=beast
		l.sites[SITES[0]].last=l._pos()
		l.sites[SITES[0]].walked=0.
	var n:=stage(s)
	var mark:=4+side if side>=0 else (n if n<=1 else (3 if n&DAMP else 2))
	var labels:=["Тёрн · взять шерсть","Смочить повязку","Копья дозора"]
	if mark==1:labels[0]="Пропитать ткань"
	if mark==2:labels[2]="Натереть древки"
	if mark==3:labels[1]="Передать лекарю"
	if side==0:labels=["Перевязанная лапа","Пустая чаша","Копья дозора"]
	if side==1:labels=["Тихий тёрн","Чаша лекаря","Пустая стойка"]
	for i in 3:
		var d:Dictionary=l.sites[SITES[i]]
		if d.state==mark:continue
		d.title=labels[i]
		d.node.mesh=Art.new().build(i,mark)
		d.state=mark

static func follow(l,dt:float):
	if not in_room(l) or not l.sites.has(SITES[0]):return
	var b:Dictionary=l.sites[SITES[0]]
	b.beast.animate(dt)
	var s=l.g.saga
	var n:=stage(s)
	var p:Vector2=l._pos()
	var walked:float=p.distance_to(b.last)
	b.last=p
	if n<=1 or not live(s):return
	b.walked+=walked
	if b.walked<.5:return
	var units:=floori(b.walked*2.)
	b.walked-=units*.5
	if (n&MASK)>units+1:
		s.witness.progress[KEY]=n-units
		return
	s.witness.progress[KEY]=1 if n&DAMP else 0
	install(l)
	l.g.note("Запах выветрился. Снова подойди к тёрну, там осталась шерсть.",5.)
	l.g.save_game()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	if i==0:
		# The route budget follows the current floor, even when the gate
		# is shut. Take the longer path into account in winding galleries.
		var damp:=n==1
		var at:Vector2=l._pos()
		var distance:=0.
		for step:Vector2 in l.nav.plan(at,l.sites[SITES[1 if damp else 2]].pos):
			distance+=at.distance_to(step)
			at=step
		n=clampi(ceili((distance+6.)*2.),28,127)|(DAMP if damp else 0)
		l.sites[key].walked=0.
		l.sites[key].last=l._pos()
	elif i==1 and (n&DAMP)==0:n=1
	elif (i==1 and n&DAMP) or (i==2 and n>1 and (n&DAMP)==0):
		var side:=i-1
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
		l.g.save_game()
		if s.ready():s.open()
		return
	else:
		l.g.note(hint(s),6.)
		return
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),7.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Лаит")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,mark:int)->Mesh:
		rng.seed=1530+i
		if i==0:
			for s:float in S:
				stem([Vector3(-.4,0.,0.),Vector3(-.42,.68,.05),Vector3(-.38+s*.31,1.23,.04)],[.082,.056,.018],BEAM,WOOD,6)
				rod(Vector3(-.4+s*.15,.92,.04),Vector3(-.38+s*.41,1.,.18),.037,OAK,WOOD,6,.002)
			if mark==4:
				band(.203,.176,.112,.096,.114,IVORY,CLOTH,9)
				box(-.36,.061,.29,.46,.07,.18,ROSE,CLOTH)
			elif mark!=5:
				for j in 4:stone(Vector3(-.55+.05*j,1.13-.04*j,.11),Vector3(.091,.144,.063),SOOT,CLOTH,6)
		elif i==1:
			for x:float in S:box(x*.38,.29,0.,.115,.58,.4,BEAM,WOOD)
			box(.0,.63,.0,1.03,.114,.53,OAK,WOOD)
			ring(-.15,0.,.69,.14,.90,.27,BRASS,METAL,10)
			if mark!=4:band(-.15,0.,.86,.236,.021,WATER_BLUE,WATER,10)
			if mark in [0,2,5]:box(.3,.766,.0,.237,.151,.36,IVORY,CLOTH)
		else:
			for x:float in S:band(x*.41,.0,.0,.044,.97,OAK,WOOD,7)
			box(0.,.77,0.,.94,.102,.113,BEAM,WOOD)
			for x:float in [-.24,0.,.24]:
				band(x,.121,.72,.076,.092,BRONZE,METAL,7)
				if mark==5:continue
				band(x,.121,.0,.031,1.42,OAK,WOOD,7)
				stem([Vector3(x,1.42,.121),Vector3(x,1.58,.121),Vector3(x,1.85,.121)],[.037,.078,.003],IVORY,METAL,6)
		return finish()
