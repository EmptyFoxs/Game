extends RefCounted

# A low tide puts the plank within reach. Alternately salvage the broken
# stern and take a charcoal rubbing of the marks underneath it.
const ID:=175
const REGION:=21
const KEY:=700
const TRACE:=701
const SITES:=["crew175_raft","crew175_landing","crew175_stern","crew175_plates","crew175_hide","crew175_cast"]
const AFTER:=[
	"Катя на берегу. На песке остался рисунок варана.",
	"На корме стрелка Андрея. На отмели остались люди."
]
const SIGNS:=[
	"Щитки легли внахлёст. Каюта защищена от зубов.",
	"Клыки разошлись на две пяди. След ведёт к корме."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n in [0,1,2,3,4,5]) or (k==TRACE and n>=0 and n<=4)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY

static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has("chest"):return TRACE
	return -1

static func begin(l):
	var s=l.g.saga
	if not stage(s):s.witness.progress[KEY]=1
	install(l)
	l.g.panel("")
	l.g.save_game()
	s.open()

static func hint(s)->String:
	var l=s.g.locals
	var n:=stage(s,job(s))
	if s.tracing:
		if room(l)!=TRACE or not l.done("chest"):return "Внизу на первом ярусе открой ящик у помоста."
		return ["У щитков укрепи борт или у слепка измерь укус.",
			"На коже разметь нахлёст для второй чешуйки.",
			"Вернись и заклепай щитки на борту.",
			"Разведи ножки циркуля ещё на пядь.",
			"Две пяди. Сверь с проколами на коже."][n]
	return ["Расспроси Катю на Пенном причале.",
		"Спусти сходни с плота или осмотри корму.",
		"У берега жди отлива и закрепи сходни.",
		"Сходни на месте. Дай Кате руку у плота.",
		"На берегу возьми уголь для оттиска.",
		"Прояви углём метку под кормой."][n]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or room(l)!=job(s):return ""
	var n:=stage(s,job(s))
	if s.tracing:
		if not l.done("chest"):return "chest"
		if not l.sites.has(SITES[3]):return ""
		return SITES[[3,4,3,5,4][n]]
	if not n or not l.sites.has(SITES[0]):return ""
	return SITES[[0,0,1,0,1,2][n]]

static func positions(l)->Array[Vector2]:
	# Use the current floor plan, including previous rescue equipment.
	var anchors:=[l.sites.chest.pos,l.data.start,l.sites.exit.pos]
	if l.sites.has("secret"):anchors.append(l.sites.secret.pos)
	for a in anchors:
		for b in anchors:
			if a==b:continue
			for c in anchors:
				if a==c or b==c:continue
				var picks:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[a,b,c],SITES)
				if picks.size()==3:return picks
	return []

static func street(l,i:int)->Vector2:
	var p:=Vector2.INF
	var best:=INF
	var wanted:Vector2=[Vector2(4.,8.),Vector2(4.,-5.),Vector2(-9.,0.)][i]
	var start:Vector2=l.data.start
	for radius in [4.,7.,10.,13.,16.,19.,22.]:
		for j in 24:
			var q:Vector2=start+Vector2.RIGHT.rotated(TAU*j/24.)*radius
			var cost:=q.distance_squared_to(wanted)
			if cost>=best or not l.valid(q,.8):continue
			var gap:=INF
			for k in l.sites:
				if k.begins_with("neighbor_") or k.begins_with("guard") or k.begins_with("citizen") or k=="merchant1":continue
				gap=minf(gap,q.distance_squared_to(l.sites[k].pos))
			if gap<7. or l.nav.plan(start,q).is_empty():continue
			p=q
			best=cost
	return p

static func titles(k:int,n:int,side:int)->Array:
	if k==TRACE:
		if side>=0:return ["Щитки борта","Шкура","Слепок"]
		var caliper:="Взять циркуль"
		if n>=3:caliper="Две пяди" if n==4 else "Развести ножки"
		return ["Заклепать" if n==2 else "Щитки борта","Сверить укус" if n>=3 else "Разметить кожу",caliper]
	if side>=0:return ["Плот","Катя у рифа" if side==0 else "Угли","Метка Андрея" if side else "Корма"]
	return ["Дать руку" if n==3 else "Спустить сходни",
		"Ждать отлива" if n==2 else ("Взять уголь" if n==4 else "Берег"),
		"Снять оттиск" if n==5 else "Осмотреть корму"]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var n:=stage(s,k)
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	if side<0 and (s.current()!=ID or not s.active or (k==KEY and n==0)):return
	var first:=0 if k==KEY else 3
	var keys:=SITES.slice(first,first+3)
	var mark:=n+10*(side+1)
	if l.sites.has_all(keys) and l.sites[keys[0]].state==mark:return
	var spots:Array[Vector2]=[]
	if k==TRACE and not l.sites.has_all(keys):
		spots=positions(l)
		if spots.size()!=3:return
	var labels:=titles(k,n,side)
	for i in 3:
		var key:String=keys[i]
		if not l.sites.has(key):
			var p:=street(l,i) if k==KEY else spots[i]
			if not p.is_finite():continue
			var obj:=MeshInstance3D.new()
			obj.name=key
			obj.position=Vector3(p.x,0.,p.y)
			obj.material_override=l.streets._material._material if k==KEY else l.hollows._material
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(obj)
			l.sites[key]={"node":obj,"pos":p,"key":key}
		var item:Dictionary=l.sites[key]
		item.title=labels[i]
		item.state=mark
		item.elapsed=0.
		item.low=false
		item.node.mesh=Art.new().build(first+i,n,side)
		if k==KEY:
			item.node.position.y=0.
			if i==0 and not item.has("passenger"):
				var katya=l.streets._actor("citizen",item.pos,.6)
				katya.reparent(item.node)
				katya.scale*=.87
				item.passenger=katya
	if k==KEY and l.sites.has_all(keys):
		var raft:Dictionary=l.sites[keys[0]]
		var bank:Dictionary=l.sites[keys[1]]
		var offset:Vector2=bank.pos-raft.pos
		raft.passenger.position=Vector3(offset.x+.83,0.,offset.y) if side==0 else Vector3(.64,.27,-.2)

static func tick(l,dt:float):
	if room(l)!=KEY or not l.sites.has(SITES[1]):return
	var s=l.g.saga
	if not live(s) or s.tracing or stage(s)!=2:return
	var bank:Dictionary=l.sites[SITES[1]]
	bank.elapsed=fmod(bank.elapsed+dt,4.)
	var height:=.5+.5*cos(PI*.5*bank.elapsed)
	bank.node.position.y=height*.35
	var low:=height<(.65 if s.witness.history.get(TRACE)==[21,"dungeon",0] else .28)
	if low!=bank.low:
		bank.low=low
		bank.title="Закрепить сходни" if low else "Ждать отлива"

static func use(l,key:String):
	var i:=SITES.find(key)
	var k:=room(l)
	if i<0 or k<0 or (i>=3)!=(k==TRACE) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var book:Dictionary=s.witness.history
	var results:=AFTER if k==KEY else SIGNS
	if book.has(k):
		l.g.note(results[book[k][2]],6.)
		return
	if not live(s) or job(s)!=k or (k==TRACE and not l.done("chest")):return
	var n:=stage(s,k)
	var side:=-1
	match i:
		0:
			if n==3:side=0
			elif n in [1,4,5]:n=2
		1:
			if n==2 and l.sites[key].low:n=3
			elif n==4:n=5
		2:
			if n==5:side=1
			elif n>0:n=5 if book.get(TRACE)==[21,"dungeon",1] else 4
		3:
			if n==2:side=0
			else:n=1
		4:
			if n==1:n=2
			elif n==4:side=1
		5:n=4 if n==3 else 3
	var msg:=""
	if side>=0:
		s.witness.progress.erase(k)
		book[k]=[REGION,l.kind,side]
		if k==KEY:s.signal_event("meet",REGION,s.speaker())
		else:s.signal_event("chest",REGION,"")
		msg=results[side]
	else:
		if n:s.witness.progress[k]=n
		msg=hint(s)
	install(l)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Катя")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int)->Mesh:
		if i==0:
			for j in 5:
				var x:float=(j-2)*.38
				rod(Vector3(x,.12,-.67),Vector3(x,.12,.67),.16,OAK,WOOD,9)
			for z in [-.43,.43]:box(0.,.32,z,1.96,.07,.12,BEAM,WOOD)
			if n in [2,3] or side==0:
				for x in [-.18,.18]:box(x,.32,.97,.32,.09,1.36,IVORY,WOOD)
		elif i==1:
			for x in [-.49,.49]:box(x,.49,0.,.15,.98,.15,BEAM,WOOD)
			box(0.,.74,0.,1.22,.14,.57,OAK,WOOD)
			if side==0:
				for j in 4:box((j-2)*.16,.83,0.,.12,.05,.23,PINE,CLOTH)
			elif n==2:
				box(0.,.86,0.,.8,.1,.32,BRASS,METAL)
				flag(-.5,1.72,0.,.6,.31,ROSE)
			else:band(0.,0.,.81,.22,.13,SOOT,STONE,8)
		else:
			for x in [-.37,.37]:box(x,.43,0.,.14,.86,.14,BEAM,WOOD)
			for j in 4:box(0.,.79,.17*(j-1.5),1.25,.15,.155,OAK if i!=4 else BRONZE,WOOD)
			if i==2:
				box(0.,1.08,-.31,1.22,.54,.1,BEAM,WOOD)
				if n==5 or side==1:
					for z in [-1.,1.]:rod(Vector3(.42,1.11,-.22),Vector3(-.04,1.11+.17*z,-.22),.045,IVORY,WOOD)
					box(0.,1.11,-.22,.9,.056,.058,IVORY,WOOD)
			elif i==5:
				for d in [-1.,1.]:rod(Vector3(0.,1.46,0.),Vector3(d*(.4 if n==4 else .2),.88,0.),.04,BRASS,METAL,8)
			else:
				for j in 5:
					var x:float=(j-2)*.19
					band(x,0.,.87+.027*j,.15,.04,PINE if i==3 else SOOT,METAL,8)
				if i==3 and side==0:box(0.,1.07,0.,1.14,.06,.06,BRASS,METAL)
		return finish()
