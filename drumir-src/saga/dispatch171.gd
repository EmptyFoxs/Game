extends RefCounted

const ID:=171
const REGION:=7
const KEY:=684
const TRACE:=685
const SITES:=["dispatch171_family","dispatch171_relay","dispatch171_post","dispatch171_left","dispatch171_right","dispatch171_book"]
const AFTER:=[
	"Мать с сыном в караульне. В окне сохнет её платок. Дозор ещё ищет место обрыва.",
	"Дозор принял вызов с башни. За семьёй выслали лодку, а связист остался у рупора."
]
const SIGNS:=[
	"В журнале две строки. Мать звала сына, а он отвечал ей с соседней улицы.",
	"В журнал вшили ленту вызовов. Оба голоса пропали у одного и того же пролёта."
]
const WALK:=2
const HOME:=202
const RADIO:=210
const ROOM:=[Vector2(-2.3,1.),Vector2(2.3,1.),Vector2(4.,-5.)]

static func valid(k:int,n:int)->bool:
	if k==TRACE:return n in [0,1,2,3,4,5]
	return k==KEY and (n>=0 and n<=HOME or n>=RADIO and n<=RADIO+3)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

static func begin(l):
	var s=l.g.saga
	if not stage(s):s.witness.progress[KEY]=1
	install(l)
	l.g.panel("")
	l.g.save_game()
	s.open()

static func frequency(s)->int:
	var replied:bool=s.witness.history.get(680)==[7,"city",1]
	var found:bool=s.witness.history.get(TRACE)==[7,"castle",1]
	return RADIO+3-int(replied)-int(found)

static func pace(s)->float:
	var sailors:bool=s.witness.history.get(680)==[7,"city",0]
	var names:bool=s.witness.history.get(TRACE)==[7,"castle",0]
	return 3.3+float(sailors)+float(names)

static func hint(s)->String:
	if s.tracing:
		return [
			"В замке выслушай оба голоса или пусти ленту в журнале.",
			"Мать зовёт сына. Послушай ответ справа.",
			"Мальчик узнал голос. Сверь вызов слева.",
			"Запиши оба имени в журнал Акимова.",
			"Прижми ленту слева при красном флажке.",
			"На ленте виден разрыв. Подшей её к журналу."
		][stage(s,TRACE)]
	var n:=stage(s)
	if not n:return "Поговори с Акимовым на площади Фронтира."
	if n==1:return "Проводи семью с запада или настрой связь на востоке."
	if n==HOME:return "Мать с сыном у поста. Впусти их в караульню."
	if n<RADIO:return "Иди к посту рядом с семьёй. Пройдено %d%%."%((n-WALK)/2)
	if n==frequency(s):return "Слышен дозор! Иди на пост и передай вызов."
	return "Канал %d. Крути рукоять до канала %d."%[n-RADIO+1,frequency(s)-RADIO+1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if s.tracing:
		if l.kind=="city":return "castle"
		if l.kind!="castle":return "exit"
		return SITES[[3,4,3,5,3,5][stage(s,TRACE)]]
	if l.kind!="city":return "exit"
	var n:=stage(s)
	if not n:return ""
	if n==1:return SITES[0]
	return SITES[1 if n>=RADIO and n!=frequency(s) else 2]

static func spot(l,i:int)->Vector2:
	if i>=3:return ROOM[i-3]
	var origin:Vector2=l.data.start
	var desired:Vector2=[Vector2(-10,5),Vector2(10,5),Vector2(-1,-9)][i]
	var best:=Vector2.INF
	var score:=INF
	for radius:float in [4.,7.,10.,13.,16.,19.,22.,25.]:
		for j in 24:
			var p:=origin+Vector2.RIGHT.rotated(TAU*j/24.)*radius
			var d:=p.distance_squared_to(desired)
			if d>=score or not l.valid(p,.76):continue
			var gap:=INF
			for k in l.sites:
				if k.begins_with("guard") or k.begins_with("citizen") or k.begins_with("neighbor_") or k=="merchant1":continue
				gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
			if gap<6.25 or l.nav.plan(origin,p).is_empty():continue
			best=p
			score=d
	return best

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","castle"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="castle" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	var active:bool=live(s) and (s.tracing if k==TRACE else not s.tracing and n>0)
	for j in 3:
		var i:=j+3 if k==TRACE else j
		var key:String=SITES[i]
		if side<0 and not active:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=spot(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"key":key,"pos":p,"node":node,"state":-1,"elapsed":0.}
		var item:Dictionary=l.sites[key]
		var mark:=n+256*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.node.mesh=Art.new().build(i,n,side)
		item.title=["Позвать семью","Настроить связь","Пост дозора","Голос матери","Голос сына","Журнал Акимова"][i]
		if side>=0:item.title=["Платок матери","Рукоять связи","Караульня","Левый рупор","Правый рупор","Журнал Акимова"][i]
		elif i==0 and n>=WALK and n<=HOME:item.title="Вести к посту"
		elif i==3 and n==4:item.title="Ждать разрыва"
		elif i==2 and n>=RADIO:item.title="Вызвать дозор"
		elif i==2 and n>1:item.title="Впустить семью"
		if i==2 and side==1 and not item.has("guard"):
			item.guard=l.streets._actor("guard",item.pos+Vector2(.72,0.))
			item.guard.reparent(item.node)
	if k!=KEY or not l.sites.has_all(SITES.slice(0,3)):return
	var home:Dictionary=l.sites[SITES[0]]
	if not home.has("family"):
		var path:=Curve2D.new()
		path.add_point(home.pos)
		for p in l.nav.plan(home.pos,l.sites[SITES[2]].pos):path.add_point(p)
		home.path=path
		home.family=[]
		for j in 2:
			var npc:Node3D=l.streets._actor("citizen",home.pos,-PI*.5)
			npc.reparent(home.node)
			if j:npc.scale*=.68
			home.family.append(npc)
	home.distance=home.path.get_baked_length()*clampf((n-WALK)/200.,0.,1.) if side==0 or n<=HOME else 0.
	if side==0:home.distance=home.path.get_baked_length()
	pose(home,false)
	if n>WALK and n<HOME and active:l.g.note(hint(s),5.)

static func pose(item:Dictionary,moving:bool):
	var point:Vector2=item.path.sample_baked(item.distance)
	var next:Vector2=item.path.sample_baked(item.distance+.2)
	for j in 2:
		var npc=item.family[j]
		var p:Vector2=point-item.pos
		npc.position=Vector3(p.x+(j-.5)*.69,0.,p.y+.48)
		if next!=point:npc.rotation.y=atan2(next.x-point.x,next.y-point.y)
		npc.walking(moving)

static func tick(l,dt:float):
	if not l.active or l.region!=REGION:return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if stage(s,TRACE)!=4 or not l.sites.has(SITES[3]):return
		var horn:Dictionary=l.sites[SITES[3]]
		horn.elapsed=fmod(horn.elapsed+dt,4.)
		var cut:bool=horn.elapsed>=2.
		if horn.get("cut",false)!=cut:
			horn.cut=cut
			horn.title="Прижать ленту!" if cut else "Ждать разрыва"
			horn.node.mesh=Art.new().build(3,4,-1,cut)
		return
	var n:=stage(s)
	if n<WALK or n>=HOME or not l.sites.has(SITES[0]):return
	var home:Dictionary=l.sites[SITES[0]]
	if not home.has("path"):return
	var length:float=home.path.get_baked_length()
	var point:Vector2=home.path.sample_baked(home.distance)
	var walking:bool=point.distance_to(l._pos())<=7. and (point.distance_to(l._pos())>1. or l.near(SITES[2]))
	if walking:
		home.distance=minf(length,home.distance+pace(s)*dt)
		s.witness.progress[KEY]=WALK+floori(home.distance/length*200.)
		if home.distance>=length:
			walking=false
			l.g.note(hint(s),5.)
			l.g.save_game()
	pose(home,walking)

static func tell(l,msg:String):
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Акимов")

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i>=3 else KEY
	if s.witness.history.has(k):
		l.g.note((SIGNS if k==TRACE else AFTER)[s.witness.history[k][2]],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	var side:=-1
	if k==TRACE:
		if i==5:
			if n==3:side=0
			elif n==5:side=1
			elif not n:n=4
		elif n<3:n|=1<<(i-3)
		elif i==3 and n==4:
			if not l.sites[key].get("cut",false):
				tell(l,"Прижми ленту при красном флажке.")
				return
			n=5
	elif n==1:
		if i==0:n=WALK
		elif i==1:n=RADIO
	elif i==2 and n==HOME:side=0
	elif i==2 and n==frequency(s):side=1
	elif i==1 and n>=RADIO:n=RADIO+(n-RADIO+1)%4
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,l.kind,side]
		if k==KEY:s.signal_event("meet",REGION,s.speaker())
		else:s.signal_event("room",REGION,l.kind)
		install(l)
		tell(l,(SIGNS if k==TRACE else AFTER)[side])
		l.g.save_game()
		if s.ready():s.open()
		return
	if n!=stage(s,k):
		s.witness.progress[k]=n
		install(l)
		l.g.save_game()
	tell(l,hint(s))

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,cut:=false)->Mesh:
		var scarf:=Color("ba4332")
		for x in [-.32,.32]:box(x,.42,0.,.13,.84,.13,BEAM,WOOD)
		box(0.,.85,0.,.94,.09,.63,OAK,WOOD)
		if i==0:
			box(0.,.96,0.,.54,.15,.38,scarf,CLOTH)
			box(0.,1.05,0.,.09,.05,.39,IVORY,CLOTH)
		elif i==5:
			for x in [-.19,.19]:
				box(x,.95,0.,.36,.1,.46,IVORY,CLOTH)
				if side>=0 or n==3:
					for z in [-.12,0.,.12]:box(x,1.01,z,.25,.02,.032,BEAM,WOOD)
		elif i==2:
			box(-.36,1.5,0.,.1,1.52,.1,BEAM,WOOD)
			box(.02,2.08,0.,.69,.43,.06,scarf if side==0 else Color("35749d"),CLOTH)
			if side>=0:box(.02,2.08,.04,.52,.085,.04,IVORY,CLOTH)
		else:
			band(0.,0.,.91,.18,.38,BRASS,METAL,12)
			band(0.,0.,1.28,.28,.1,BRASS,METAL,12)
			band(0.,0.,1.38,.23,.02,BEAM,WOOD,12)
			if i==1:
				for j in 4:box((j-1.5)*.19,.79,.26,.1,.14,.08,scarf if n==RADIO+j else IVORY,CLOTH)
			elif cut:box(.18,1.66,0.,.47,.34,.07,scarf,CLOTH)
		return finish()
