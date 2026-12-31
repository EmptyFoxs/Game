extends RefCounted

const ID:=152
const KEY:=609
const REGION:=2
const SITES:=["lower152_watch","lower152_stairs","lower152_breach"]
const POST:=["Караул","Лестница","Пролом"]
const AFTER:=[
	"По лестнице вышли оба младших. На перекладинах остались перевязи. Теперь копейщики выводят раненых из рва.",
	"Два копья скрестились в проломе. Когда василиски полезли в тыл Королю Королей, караул удержал свод."
]
const Guard=preload("res://folk/npc.gd")
# The two regulars can be at the watch, the stairs, the breach or with
# the player. Two at the same destination ends the assignment. A muster
# order can be given from an empty post instead of taking someone along.
const ESCORT:=4
const CALL:=3
const GUIDE:=3

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func valid(n:int)->bool:
	return n in [0,1,2,3,4,5,6,8,10,16,17]

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if valid(n) else 0

static func men(n:int,i:int)->int:
	if i:return int(bool(n&i))
	return 2-int(bool(n&1))-int(bool(n&2))-int(bool(n&ESCORT))

static func hint(s)->String:
	var n:=stage(s)
	if n&ESCORT:
		if n&1:return "Один ждёт у лестницы. Веди второго туда же или поставь его в проломе, чтобы изменить план."
		if n&2:return "Один держит пролом. Веди второго к нему или поставь его у лестницы, чтобы изменить план."
		return "Один идёт с тобой. Веди его к лестнице для отхода или в пролом для защиты короля."
	if n>>CALL:return "Пост сбора — %s. Отдай приказ у караула или переведи бойца с другого поста."%POST[n>>CALL]
	if n==3:return "По одному не выстоят. Забери любого копейщика и доведи до напарника."
	if n&3:return "У караула остался один. Веди его к напарнику или смени место сбора на пустом посту."
	return "В Сухом рву собери обоих у лестницы или в проломе. Веди по одному от сундука или сначала отметь пост сбора."

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var s=l.g.saga
	var n:=stage(s)
	var preferred:=1+int(s.witness.history.get(605)==[REGION,"dungeon",0])
	if n&ESCORT:return SITES[(n&3) if n&3 else preferred]
	if n==3:return SITES[3-preferred]
	return SITES[0]

static func orders(n:int,side:int)->Array:
	if side>=0:return [side+1,side+1]
	var posts:=[]
	for i in 3:
		for k in men(n,i):posts.append(i)
	if n&ESCORT:posts.append(GUIDE)
	return posts

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.free()
			l.sites.erase(key)
		return
	var n:=stage(s) if side<0 else 0
	var mark:=n+32*(side+1)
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
			l.sites[key]={"key":key,"node":node,"pos":points[i],"mark":-1}
	var watch:Dictionary=l.sites[SITES[0]]
	if watch.mark==mark:return
	var posts:=orders(n,side)
	var calls:=n>>CALL
	for i in 3:
		var d:Dictionary=l.sites[SITES[i]]
		d.mark=mark
		var num:=posts.count(i)
		var action:="Вести бойца" if num else "Назначить сбор"
		if side>=0:action=["Смена ушла","Перевязи","Заслон"][i] if num or not i else "Пустой пост"
		elif n&ESCORT:action="Вернуть в караул" if not i else ("Собрать пару" if num else "Оставить бойца")
		elif num and calls:action="Отправить к сбору"
		elif not i and not num:action="Пусто"
		elif calls==i:action="Снять приказ"
		d.title="%s · %d · %s"%[POST[i],num,action]
		d.node.mesh=Art.new().build(i,num,calls==i and i>0,side)
	# Assign only the moving guard a new destination. The other one keeps
	# his own path, even when a second order is given before he arrives.
	if not watch.has("squad"):
		watch.squad=[]
		for j in 2:
			var guard:=Guard.new()
			guard.name="Lance"+str(j)
			watch.node.add_child(guard)
			guard.setup("guard")
			guard.scale=Vector3.ONE*.89
			var post:int=posts[j]
			var point:Vector2=station(l,post,j) if post!=GUIDE else l._pos()
			if post==GUIDE:
				for axis in [Vector2.DOWN,Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
					var p:Vector2=point+axis*.82
					if l.clear_path(point,p,.29):
						point=p
						break
			guard.global_position=Vector3(point.x,0.,point.y)
			watch.squad.append({"body":guard,"post":post,"path":PackedVector2Array(),"clock":0.})
	else:
		for unit in watch.squad:
			if posts.has(unit.post):posts.erase(unit.post)
			else:
				unit.post=-1
				unit.path.clear()
				unit.clock=0.
		for unit in watch.squad:
			if unit.post<0:unit.post=posts.pop_back()

static func positions(l)->Array[Vector2]:
	return l.g.saga.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.secret.pos])

static func station(l,post:int,j:int)->Vector2:
	var p:Vector2=l.sites[SITES[post]].pos
	return p+Vector2(-.48 if j==0 else .48,.16)

static func follow(l,dt:float):
	if not l.sites.has(SITES[0]) or not in_room(l):return
	var squad:Array=l.sites[SITES[0]].squad
	for j in 2:
		var unit:Dictionary=squad[j]
		var body=unit.body
		var point:Vector2=l.g.xz(body.global_position)
		var moving:bool=unit.post==GUIDE
		var goal:Vector2=l._pos() if moving else station(l,unit.post,j)
		if point.distance_to(goal)<(.9 if moving else .04) and (not moving or l.clear_path(point,goal,.23)):
			body.walking(false)
			unit.clock=0.
			continue
		unit.clock-=dt
		if unit.clock<=0.:
			unit.path=l.nav.plan(point,goal,.28)
			unit.clock=.21
		while not unit.path.is_empty() and point.distance_to(unit.path[0])<.035:unit.path.remove_at(0)
		if unit.path.is_empty():
			body.walking(false)
			continue
		var next:=point.move_toward(unit.path[0],dt*5.8)
		if not l.clear_path(point,next,.26):
			body.walking(false)
			unit.clock=0.
			continue
		body.walking(true)
		var dir:=next-point
		body.rotation.y=lerp_angle(body.rotation.y,atan2(dir.x,dir.y),minf(1.,dt*10.))
		body.global_position=Vector3(next.x,0.,next.y)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var destination:=-1
	if n&ESCORT:
		n&=~ESCORT
		destination=i
	elif men(n,i):
		destination=n>>CALL
		n=(n&3)&~i
		if not destination:
			n|=ESCORT
			destination=-1
	elif i:
		n=(n&3) if n>>CALL==i else ((n&3)|(i<<CALL))
	else:
		l.g.note(hint(s),6.)
		return
	if destination>0 and n&destination:
		var side:=destination-1
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
		l.g.save_game()
		if s.ready():s.open()
		return
	if destination>0:n|=destination
	s.witness.progress[KEY]=n
	install(l)
	var prompt:=hint(s)
	l.g.note(prompt,7.)
	l.g.trail.speech.say(l.g.trail,prompt,"Лаит")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,num:int,called:bool,side:int)->Mesh:
		rng.seed=1520+i
		if i==0:
			for x:float in S:band(x*.32,-.28,.0,.044,1.05,OAK,WOOD,8)
			box(0,.74,-.28,.91,.129,.13,BEAM,WOOD)
			for j in num:staff(-.14+.28*j,-.35)
		elif i==1:
			for j in 4:
				ashlar(Vector3(0,.087+j*.154,-.07-j*.157),Vector3(.42,.095,.104),.03,STONE_GREY,STONE)
			if side==0:
				for k in 2:box(.31-k*.51,.733,-.55,.14,.09,.34,IVORY,CLOTH)
		else:
			for x:float in S:
				stone(Vector3(x*.24,.16,-.39),Vector3(.21,.26,.17),STONE_GREY,STONE,7)
				if side==1:rod(Vector3(x*.49,.12,-.39),Vector3(-x*.53,1.49,-.39),.045,BRASS,METAL,7)
		if called:
			staff(.0,-.46)
			for k in 4:box(.055+k*.1,1.51-.039*k,-.46+.039*sin(k),.119,.37,.045,ROSE,CLOTH)
		return finish()

	func staff(x:float,z:float):
		band(x,z,.01,.034,1.73,OAK,WOOD,8)
		band(x,z,1.61,.063,.086,BRASS,METAL,8)
		stem([Vector3(x,1.69,z),Vector3(x,1.82,z),Vector3(x,2.03,z)],[.03,.084,.002],IVORY,METAL,6)
