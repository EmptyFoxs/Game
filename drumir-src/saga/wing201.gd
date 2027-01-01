extends RefCounted

const ID:=201
const REGION:=7
const KEY:=804
const TRACE:=805
const STANDS:=["wing201_feather","wing201_spar","wing201_hatch"]
const SITES:=["wing201_cast","wing201_lock"]
const PLACES:=[Vector2(-5,298),Vector2(3,298),Vector2(-1,304)]
const AFTER:=[
	"Умка закрепляет люк на обеих скобах. На ремне остался лоскут, следы уходят на восток.",
	"Крыло держит люк на весу. Под обшивкой Умка находит обрывок ткани. Следы сапог ведут на восток."
]
const SIGNS:=[
	"В форме виден оттиск ручки. С запасной ручкой хватит одной скобы.",
	"Из замка вынута пружина. С ней противовес поднимается на одно деление раньше."
]
# 1 and 2 are independent salvage bits. 4/5 hold one installed hinge.
# 6..9 track the three catches on the counterweight rope.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=9) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if not room(l) or not l.done("chest"):return "Под Фронтиром на первом ярусе открой аварийный ларь."
		return ["Сними слепок ручки у формы или взведи пружину замка.",
			"Прижми мягкий слепок к замку, чтобы скопировать бороздки.",
			"Вернись к форме. Отлей запасную ручку.",
			"Когда золотая пружина сожмётся, вынь её из замка."][stage(s,TRACE)]
	return ["К югу от ворот найди две скобы или возьми трос у люка.",
		"Забери вторую скобу у восточного лонжерона.",
		"Сними оставшуюся скобу с пера на западе.",
		"Подойди сбоку к люку и посади скобу на петлю.",
		"Левая петля на месте. Закрепи правую с востока.",
		"Правая петля на месте. Закрепи левую с запада.",
		"Тяни трос на север до первой латунной метки.",
		"Тяни трос по прямой к следующей метке. Не уходи вбок.",
		"Ещё одно деление! Оттяни трос до красной метки.",
		"Люк поднят. Вернись к люку и подведи упор."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if not s.tracing:return "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("chest"):return "chest"
	return SITES[[0,1,0,1][stage(s,TRACE)]]

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	if n<3:return PLACES[1 if n==1 else 0]
	if n in [4,5]:return PLACES[2]+Vector2(1.18 if n==4 else -1.18,0.)
	if n in [6,7,8]:return PLACES[2]+Vector2(0.,-(n-5)*1.8)
	return PLACES[2]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for i in STANDS.size():
		w.spawn_site(k,{"key":STANDS[i],"kind":"wing201","title":"Крыло ладьи","pos":PLACES[i],"job":i})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,it:Dictionary,node:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,node,"Wreck")
	if it.job!=2:return
	it.lid=art.piece(w,node,"Hatch")
	it.lid.mesh=Art.new().hatch()
	it.lid.position=Vector3(0.,.44,.72)
	it.line=art.piece(w,node,"Line")
	it.line.mesh=Art.new().rope()
	it.line.position=Vector3(0.,.45,-.53)

static func refresh(s,it:Dictionary):
	var n:=stage(s)
	var side:=result(s,KEY)
	var mark:=n+10*(side+1)
	if it.get("mark",-1)==mark:return
	it.mark=mark
	var j:int=it.job
	it.node.get_node("Wreck").mesh=Art.new().field(j,n,side)
	if j!=2:
		var empty:=side==0 or (n<3 and (n&(1<<j))>0) or n in [3,4,5]
		it.title=("Перо" if j==0 else "Лонжерон") if empty or side>=0 else "Снять скобу"
		return
	it.lid.rotation.x=1.38 if side>=0 else (.31*(n-6) if n>=6 else .04)
	it.line.visible=n>=6 or side==1
	it.line.scale.z=5.4 if side==1 else maxf(.3,1.8*(n-6))
	it.title="Каюта" if side>=0 else ("Подвести упор" if n==9 else ("Отпустить трос" if n>=6 else ("Взять трос" if n<3 else "Поставить скобу")))

static func install_local(l):
	if not room(l):return
	var s=l.g.saga
	var side:=result(s,TRACE)
	if side<0 and (not s.active or not applies(s)):return
	var points:Array=[]
	if not l.sites.has_all(SITES):
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start],SITES)
		if points.size()!=2:return
	var n:=stage(s,TRACE)
	for i in 2:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var spring:=MeshInstance3D.new()
			spring.material_override=node.material_override
			spring.cast_shadow=node.cast_shadow
			spring.mesh=Art.new().coil()
			spring.position.y=1.
			node.add_child(spring)
			l.sites[key]={"key":key,"node":node,"pos":p,"spring":spring}
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.get("mark",-1)==mark:continue
		item.mark=mark
		item.title=["Форма","Замок"][i] if side>=0 else [["Снять слепок","Слепок","Отлить ручку","Снять слепок"][n],["Взвести","Прижать","Замок","Дождаться"][n]][i]
		item.node.mesh=Art.new().workbench(i,n,side)
		item.phase=0.
		item.open=false
		item.spring.visible=i==1 and side!=1
		item.spring.scale.y=1.

static func change(g,k:int,n:int,side:=-1):
	var s=g.saga
	var line:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"field" if k==KEY else "dungeon",side]
		line=(AFTER if k==KEY else SIGNS)[side]
		s.signal_event("gather" if k==KEY else "chest",REGION,"")
		g.trail.speech.say(g.trail,line,"Умка")
	else:
		if n:s.witness.progress[k]=n
		else:s.witness.progress.erase(k)
		line=hint(s)
	if k==KEY:g.wild.refresh()
	else:install_local(g.locals)
	g.note(line,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func tick_local(l,dt:float):
	if not room(l) or l.g.page!="" or l.g.hp<=0. or not l.sites.has(SITES[1]):return
	var s=l.g.saga
	if not live(s) or not s.tracing or stage(s,TRACE)!=3:return
	var item:Dictionary=l.sites[SITES[1]]
	item.phase=fmod(item.phase+dt,3.)
	var force:=.5+.5*cos(TAU*item.phase/3.)
	item.spring.scale.y=.23+.77*force
	item.open=force<.19
	item.title="Вынуть!" if item.open else "Ждать сжатия"

static func tick(w,p):
	if not p is Vector2 or not w.active or w.g.page!="" or w.g.hp<=0.:return
	var s=w.g.saga
	if not live(s) or s.tracing or not w.objs.has(STANDS[2]):return
	var n:=stage(s)
	if n<6 or n>=9:return
	var offset:Vector2=p-PLACES[2]
	if absf(offset.x)>1.16 or offset.y>1.4 or offset.y< -6.3:
		change(w.g,KEY,0)
		w.g.note("Трос соскользнул. Подними его у люка.",4.)
		return
	var reach:float=clampf(-offset.y,.3,1.8*(n-5))
	var it:Dictionary=w.objs[STANDS[2]]
	it.line.scale.z=reach
	it.lid.rotation.x=reach*.17
	if reach>=1.8*(n-5)-.27:
		w.g.ring(p,.54,Color("e6a54d"),.48)
		change(w.g,KEY,9 if n==7 and result(s,TRACE)==1 else n+1)

static func use(w,it):
	if not w.active or w.g.hp<=0.:return
	var s=w.g.saga
	if it is String:
		if not room(w) or not w.near(it) or w.danger():return
		if result(s,TRACE)>=0:
			w.g.note(SIGNS[result(s,TRACE)],5.)
			return
		if not live(s) or not s.tracing:return
		if not w.done("chest"):
			w.g.note(hint(s),5.)
			return
		var t:=stage(s,TRACE)
		if it==SITES[0]:
			if t==2:change(w.g,TRACE,0,0)
			else:change(w.g,TRACE,1)
		elif t==1:change(w.g,TRACE,2)
		elif t==3 and w.sites[it].open:change(w.g,TRACE,0,1)
		elif not t:change(w.g,TRACE,3)
		else:w.g.note(hint(s),5.)
		return
	if w.pos().distance_to(it.pos)>w.DIST:return
	if result(s,KEY)>=0:
		w.g.note(AFTER[result(s,KEY)],5.)
		return
	if not live(s) or s.tracing:return
	var n:=stage(s)
	if it.job<2:
		if n<3:change(w.g,KEY,n | (1<<int(it.job)))
		else:w.g.note(hint(s),5.)
	elif n==9:change(w.g,KEY,0,1)
	elif n>=6:change(w.g,KEY,0)
	elif n<3:
		var offset:Vector2=w.pos()-it.pos
		if absf(offset.x)>1.16 or absf(offset.y)>1.4:
			w.g.note("Встань у середины люка и возьмись за трос.",5.)
			return
		change(w.g,KEY,6)
	else:
		var dx:float=w.pos().x-it.pos.x
		if absf(dx)<.48:
			w.g.note("Не наступай на крышку. Зайди к петле сбоку.",5.)
			return
		var hinge:=4 if dx<0 else 5
		if n==hinge:w.g.note(hint(s),5.)
		elif n==3 and result(s,TRACE)!=0:change(w.g,KEY,hinge)
		else:change(w.g,KEY,0,0)

class Art extends "res://craft24/geometry.gd":
	func hatch()->Mesh:
		for j in 7:box((j-3)*.255,.06,-.72,.246,.12,1.45,OAK,WOOD)
		for d:float in S:box(d*.68,.14,-.72,.15,.064,1.49,BRONZE,METAL)
		rod(Vector3(-.28,.2,-1.2),Vector3(.28,.2,-1.2),.072,BRASS,METAL)
		return finish()

	func rope()->Mesh:
		rod(Vector3.ZERO,-Z-U*.04,.042,BRASS,METAL,7)
		return finish()

	func field(j:int,n:int,side:int)->Mesh:
		if j!=2:
			for f in 5:
				var a:=Vector3((f-2)*.46,.12,0.)
				var b:=a+Vector3(.33,.55+f*.24,-1.1)
				rod(a,b,.16,IVORY if not j else WATER_BLUE,CLOTH,6,.039)
			rod(-X*1.24+U*.26,X*1.24+U*.26,.16,BEAM,WOOD)
			if side!=0 and (n>=6 or (n<3 and (n&(1<<j))==0)):
				for d:float in S:box(.24*d,.52,0.,.14,.54,.16,BRASS,METAL)
				box(0.,.77,0.,.62,.14,.16,BRASS,METAL)
			return finish()
		box(0.,.16,0.,2.1,.3,1.78,SOOT,WOOD)
		for d:float in S:
			box(d,.28,0.,.2,.54,1.86,BEAM,WOOD)
			box(d*.95,.49,.7,.3,.16,.32,BRASS if n==(4 if d<0 else 5) or side==0 else IRON,METAL)
			rod(X*d+U*.22+Z*.79,X*d*2.7+U*1.65+Z*1.25,.12,BEAM,WOOD)
			for j2 in 5:
				var a:=Vector3(d*(1.09+.32*j2),.37+.26*j2,.83+.09*j2)
				rod(a,a+Vector3(d*.48,.24,1.25-j2*.1),.18,IVORY,CLOTH,6,.04)
		if side>=0:
			flag(.86,1.64,.6,.59,.48,ROSE)
			for f in 5:box(1.47+f*.51,.095,.29*(f%2),.29,.087,.17,SOOT,STONE)
			if side==1:rod(X*.77+U*.37-Z*.62,X*.77+U*1.61+Z*.37,.095,OAK,WOOD)
		elif n>=6:
			for j2 in 3:
				band(0.,-1.8*(j2+1),.06,.43,.055,ROSE if j2==2 else BRASS,METAL,10)
		return finish()

	func coil()->Mesh:
		var p:=Vector3(.23,0.,0.)
		for i in range(1,31):
			var q:=Vector3(.23*cos(i*TAU/10.),i*.026,.23*sin(i*TAU/10.))
			rod(p,q,.043,BRASS,METAL,6)
			p=q
		return finish()

	func workbench(i:int,n:int,side:int)->Mesh:
		for d:float in S:box(d*.36,.43,0.,.17,.86,.54,BEAM,WOOD)
		box(0.,.91,0.,1.17,.17,.85,OAK,WOOD)
		if i:box(0.,1.04,0.,.73,.14,.68,IRON,METAL)
		else:
			box(0.,1.05,0.,.86,.1,.64,IVORY,STONE)
			box(0.,1.13,0.,.55,.065,.23,BRASS if side==0 or n==2 else SOOT,METAL)
			for d:float in S:box(d*.24,1.19,0.,.09,.15,.23,BRASS if side==0 or n==2 else SOOT,METAL)
		return finish()
