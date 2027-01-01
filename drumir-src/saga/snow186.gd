extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=186
const REGION:=25
const KEY:=744
const TRACE:=745
const STANDS:=["snow186_west","snow186_east","snow186_umka"]
const SITES:=["snow186_stove","snow186_jar","snow186_door"]
const PLACES:=[Vector2(538,-497),Vector2(547,-497),Vector2(542,-490)]
const BENCHES:=[Vector2(-3.94,1.84),Vector2(5.68,-2.73),Vector2(0.,3.37)]
const AFTER:=[
	"Умка сверил слепки. На пятке глина, на носке белая шерсть.",
	"Белка запомнила запах обеих проб. Рыжий след огибает казарму."
]
const SIGNS:=[
	"Оба путника греются у печи. В тёплых рукавицах слепок отходит быстрее.",
	"У Белки есть образец с порога. Теперь она найдёт вторую лунку даже в обход."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=6) or (k==TRACE and n>=0 and n<=4)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

static func help_side(s)->int:return s.witness.history.get(TRACE,[25,"house",-1])[2]
static func hint(s)->String:
	if s.tracing:
		return ["В доме нагрей рукавицы у печи или возьми банку с окна.",
			"Приложи рукавицы к инею на пороге.",
			"Подойди к порогу с другой стороны и отогрей второй комок.",
			"Набери снег с порога, пока он не растаял.",
			"На холодном окне запечатай пробу для Белки."][stage(s,TRACE)]
	return ["К северу от ворот отогрей следы на месте или возьми у Умки поводок.",
		"Восточная лунка ещё под снегом. Согрей её и сними слепок.",
		"На западе остался след. Согрей его и сними слепок.",
		"Покажи два слепка Умке к югу от следов.",
		"Дай Белке понюхать глину у любой из двух лунок.",
		"Веди Белку к восточной лунке по отпечаткам.",
		"Веди Белку к западной лунке по отпечаткам."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if not s.tracing:return "exit"
	if l.kind=="city":return "house"
	if l.kind!="house" or not l.sites.has_all(SITES):return "exit"
	return SITES[[0,2,2,2,1][stage(s,TRACE)]]

static func target(w)->Vector2:
	return PLACES[[0,1,0,2,0,1,0][stage(w.g.saga)]]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for j in STANDS.size():
		w.spawn_site(k,{"key":STANDS[j],"kind":"snow186","title":"Снег на носу","pos":PLACES[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,item:Dictionary,holder:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,holder,"Snow")

static func refresh(s,item:Dictionary):
	var n:int=7+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var j:int=item.job
	if item.get("step",-1)==n:return
	item.step=n
	item.node.get_node("Snow").mesh=Art.new().make(j,n)
	item.heat=0.
	if j==2:
		item.title=["Взять поводок","Умка","Умка","Сличить слепки","Вернуть поводок","Отозвать Белку","Отозвать Белку","Умка и слепки","Умка и Белка"][n]
		if not item.has("dog"):
			item.dog=Figure.new()
			item.node.add_child(item.dog)
			item.dog.make("Белка")
			item.dog.scale=Vector3.ONE*.76
			item.umka=Figure.new()
			item.node.add_child(item.umka)
			item.umka.make("Умка")
			item.umka.position=Vector3(-1.21,-.27,-.65)
			item.umka.scale=Vector3.ONE*.96
		if n>=4 and n<7:
			var pos:Vector2=s.g.wild.pos()-PLACES[2]
			item.dog.position=Vector3(pos.x+.67,0.,pos.y+.61)
		else:item.dog.position=Vector3(1.18,0.,.12)
		item.dog.rotation.y=-.28
		item.dog.visible=n!=7
	else:
		item.title="Согреть след" if n<3 and not (n&(1<<j)) else "Рыжая лунка"
		if n==4:item.title="Дать понюхать"
		if n==6-j:item.title="Взять вторую пробу"

static func tick(w,p):
	if not p is Vector2:return
	var s=w.g.saga
	if not w.objs.has_all(STANDS) or not live(s) or s.tracing or w.g.page!="":return
	var n:=stage(s)
	var camp:Dictionary=w.objs[STANDS[2]]
	if not camp.has("dog"):return
	var elapsed:float=clampf(w.travel_time-camp.get("time",w.travel_time),0.,.12)
	camp.time=w.travel_time
	if p.distance_squared_to(camp.pos)<625.:
		camp.umka.animate(elapsed)
		camp.dog.animate(elapsed)
	if n>=4:
		var dog=w.objs[STANDS[2]].dog
		var delta:Vector2=p-PLACES[2]
		var offset:Vector3=Vector3(delta.x+.67,0.,delta.y+.61)-dog.position
		if offset.length_squared()>.003:
			dog.rotation.y=atan2(offset.x,offset.z)
			dog.position+=offset.limit_length(elapsed*10.)
		if n>=5 and help_side(s)!=1 and absf(p.y-PLACES[0].y)>2.85:
			advance_job(w.g,KEY,4)
			w.g.note("Белка потеряла запах. Вернись к любой лунке и держись отпечатков.",5.)
		return
	for j in 2:
		if n&(1<<j):continue
		var hole:Dictionary=w.objs[STANDS[j]]
		if p.distance_to(hole.pos)>w.DIST:
			hole.heat=0.
			hole.title="Согреть след"
			continue
		var dt:float=clampf(w.travel_time-hole.get("time",w.travel_time),0.,.12)
		hole.time=w.travel_time
		if hole.heat>=1.:continue
		hole.heat+=dt*(2. if help_side(s)==0 else .65)
		hole.title="Греется %d%%"%int(hole.heat*100.)
		if hole.heat>=1.:
			hole.title="Снять слепок"
			w.g.ring(hole.pos,.82,Color("ed8847"),.6)
			w.g.note("Под снегом рыжая глина! Сними слепок.",3.)

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="house":return
	var s=l.g.saga
	var side:=help_side(s)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,TRACE) if side<0 else 5+side
	var labels:=["Нагреть рукавицы","Взять банку","Иней на пороге"]
	if n==1:labels[2]="Отогреть слева"
	if n==2:labels[2]="Отогреть справа"
	if n==3:labels[2]="Набрать снег"
	if n==4:labels[1]="Запечатать пробу"
	if n>=5:labels=["Путники" if side==0 else "Печь","Образец" if side==1 else "Окно","Порог"]
	for j in 3:
		var key:String=SITES[j]
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.position=Vector3(BENCHES[j].x,0.,BENCHES[j].y)
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(part)
			l.sites[key]={"node":part,"key":key,"pos":BENCHES[j]}
		var item:Dictionary=l.sites[key]
		if item.get("state",-1)==n:continue
		item.state=n
		item.title=labels[j]
		item.node.mesh=Art.new().make(3+j,n)

static func advance_job(g,k:int,n:int,side:int=-1):
	var s=g.saga
	var text:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"field" if k==KEY else "house",side]
		text=(AFTER if k==KEY else SIGNS)[side]
		if k==KEY:s.signal_event("gather",REGION,"")
		else:s.signal_event("room",REGION,"house")
		g.trail.speech.say(g.trail,text,"Умка")
	else:
		s.witness.progress[k]=n
		text=hint(s)
	if k==KEY:g.wild.refresh()
	else:install_local(g.locals)
	g.note(text,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func use_local(l,key:String):
	if not l.active or l.region!=REGION or l.kind!="house" or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if help_side(s)>=0:
		l.g.note(SIGNS[help_side(s)],5.)
		return
	if not live(s) or not s.tracing:return
	var j:=SITES.find(key)
	var n:=stage(s,TRACE)
	if j==1 and n==4:advance_job(l.g,TRACE,0,1)
	elif j==2 and n==3:advance_job(l.g,TRACE,4)
	elif j==2 and n in [1,2]:
		var dx:float=l._pos().x-BENCHES[2].x
		if n==1 and dx<-.25:advance_job(l.g,TRACE,2)
		elif n==2 and dx>.25:advance_job(l.g,TRACE,0,0)
		else:l.g.note("Встань слева от порога." if n==1 else "Теперь встань справа от порога.",4.)
	elif j==0 and n not in [1,2]:advance_job(l.g,TRACE,1)
	elif j==1 and n!=3:advance_job(l.g,TRACE,3)
	else:l.g.note(hint(s),4.)

static func use(w,item):
	if item is String:
		use_local(w,item)
		return
	if not w.active or w.g.hp<=0. or w.pos().distance_to(item.pos)>w.DIST:return
	var s=w.g.saga
	if s.witness.history.has(KEY):
		w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s) or s.tracing:return
	var n:=stage(s)
	var j:int=item.job
	if j==2 and n==3:advance_job(w.g,KEY,0,0)
	elif j==2 and n==0:advance_job(w.g,KEY,4)
	elif j==2 and n>=4:advance_job(w.g,KEY,0)
	elif j<2 and n<3 and not (n&(1<<j)):
		if item.heat>=1.:advance_job(w.g,KEY,n|(1<<j))
		else:w.g.note("Не отходи от лунки, дождись рыжего круга.",3.)
	elif j<2 and n==4:advance_job(w.g,KEY,5+j)
	elif j<2 and n==6-j:advance_job(w.g,KEY,0,1)
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func make(j:int,n:int)->Mesh:
		rng.seed=1860+j
		var clay:=Color("b64a25")
		if j<2:
			ring(0.,0.,.0,.95,.19,.65,SNOW,CLOTH,12)
			band(0.,0.,.19,.65,.01,SNOW,CLOTH)
			band(0.,0.,.20,.44,.02,clay,CLOTH)
			if j==0:
				for i in range(1,10):
					var z:=.22 if i%2 else -.22
					for line in 2:
						var r:=.14 if line==0 else .1
						var shade:=clay if not line else Color("35435d")
						band(.9*i,z-line,.032,r,.035,shade,CLOTH,7)
						band(.9*i-.21,z-line,.032,r*.68,.031,shade,CLOTH,6)
			if (n<4 and n&(1<<j)) or n==7:
				rod(X*.76,X*.76+U*1.1,.045,OAK)
				flag(.76,1.1,0.,.5,.36,ROSE)
		elif j==2:
			stone(Vector3(-1.21,.09,-.65),Vector3(1.13,.52,.94),SNOW,CLOTH,10)
			if n==7:
				for d:float in S:band(-1.21+d*.25,-.06,.49,.16,.09,clay)
		elif j==3:
			box(0.,.48,0.,.94,.96,.72,STONE_GREY)
			box(0.,.4,.37,.58,.43,.05,Color("ff923c"))
			band(0.,0.,.96,.21,.54,IRON)
			if n==5:
				for d:float in S:
					band(d*.72,0.,0.,.21,.78,OAK,CLOTH)
					band(d*.72,0.,.77,.17,.31,IVORY)
		elif j==4:
			box(0.,.71,0.,1.12,.14,.51,OAK)
			for d:float in S:box(d*.43,.35,0.,.09,.7,.38,BEAM)
			if n not in [3,4]:
				band(0.,0.,.78,.17,.34,clay if n==6 else SNOW)
				band(0.,0.,1.12,.18,.05,BRASS)
		else:
			box(0.,.11,0.,1.64,.22,.46,BEAM)
			for d:float in S:
				if n<4 and (n!=2 or d>0.):stone(Vector3(.52*d,.32,0.),Vector3(.28,.27,.22),SNOW,CLOTH,8)
		return finish()
