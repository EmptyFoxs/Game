extends RefCounted

const ID:=188
const REGION:=25
const KEY:=752
const TRACE:=753
const SITES:=["unicorn188_pot","unicorn188_rack","unicorn188_gate"]
const STANDS:=["unicorn188_oats","unicorn188_foal","unicorn188_pair"]
const PLACES:=[Vector2(537,-468),Vector2(532,-463),Vector2(544,-468)]
const AFTER:=[
	"Анунах раздал горячий отвар. Возницы снова держат поводья.",
	"Щит принял удар. Лилим узнала твою метку на повороте."
]
const SIGNS:=[
	"Жеребёнок вышел к кормушке. Освободившийся конюх поможет снять котёл.",
	"Кони у кормушки стоят цепочкой. Возницы помогут удержать щит."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[25,"",-1])[2]
static func rider(t:int)->int:return (t-2)%2
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:
		return ["К югу от Белого дозора возьми овёс или свяжи поводья двух коней у восточного загона.",
			"Дай горсть овса жеребёнку на западе от кормушки.",
			"Веди жеребёнка к кормушке. Если отстал, вернись за ним.",
			"Веди обоих цепочкой к кормушке. Чтобы сменить способ, развяжи поводья у конюшни.",
			"Жеребёнок уже на полпути. Привяжи его у кормушки.",
			"Передняя пара прошла полпути. Доведи обоих до кормушки."][stage(s,TRACE)]
	return ["В городе вскипяти отвар или возьми щит для Анунаха.",
		"Сними отвар, когда над котлом поднимется золотой шар.",
		"У единорога раздай отвар возницам.",
		"У единорога встань у западного края золотой полосы. Удержи удар щитом.",
		"Не сходя с полосы, пройди со щитом на восток до второго столба.",
		"Проход прикрыт. Оставь метку Лилим у Анунаха."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if s.tracing or l.kind!="city":return "exit"
	return SITES[[0,0,2,2,2,2][stage(s)]]

static func target(w)->Vector2:
	var t:=stage(w.g.saga,TRACE)
	if t<2:return PLACES[t]
	var j:=rider(t)+1
	if not w.objs.has(STANDS[j]):return PLACES[j] if t<4 else PLACES[0].lerp(PLACES[j],.5)
	var lead:Vector3=w.objs[STANDS[j]].horses[0].position
	var point:Vector2=PLACES[j]+Vector2(lead.x,lead.z)
	if point.distance_to(w.pos())>5.:return point
	return PLACES[0]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for j in 3:
		w.spawn_site(k,{"key":STANDS[j],"kind":"unicorn188","title":"Кони Безумцев","pos":PLACES[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or result(s,TRACE)>=0

static func create(w,item:Dictionary,holder:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,holder,"Post")
	item.horses=[]
	for i in item.job:
		var animal:MeshInstance3D=art.piece(w,holder,"Colt"+str(i))
		animal.mesh=Art.new().horse(i)
		if item.job==1:animal.scale=Vector3.ONE*.71
		item.horses.append(animal)

static func refresh(s,item:Dictionary):
	var j:int=item.job
	var side:=result(s,TRACE)
	var n:=stage(s,TRACE)
	if item.get("mark",[])==[side,n]:return
	var crossing:bool=n>=4 and item.get("mark",[])==[side,n-2]
	item.mark=[side,n]
	item.node.get_node("Post").mesh=Art.new().post(j,side)
	item.title=["Набрать овёс","Накормить","Связать поводья"][j]
	if n>=2 and j==0:item.title="Привязать"
	if n in [3,5] and j==2:item.title="Развязать"
	if side>=0:item.title=["Кормушка","Малый загон","Конюшня"][j]
	if crossing:return
	for i in j:
		var start:Vector2=PLACES[0]-PLACES[j] if side==j-1 else Vector2.ZERO
		var offset:=start+Vector2(-.4+i*1.55,1.)
		if n>=4 and rider(n)==j-1:
			# Rebuild the file at the saved checkpoint, clear of the pine south of the track.
			offset=(PLACES[0]-PLACES[j])*.5+Vector2(i*1.25,0.)
		var at:Vector3=s.g.floor_pos(PLACES[j]+offset)
		item.horses[i].position=at-item.node.global_position
		item.horses[i].rotation.y=PI if j==2 else 0.

static func tick(w,p):
	if not w.active or w.g.page!="" or w.g.hp<=0.:return
	var s=w.g.saga
	if not live(s):return
	if p is float:
		if w.kind!="city" or w.region!=REGION or s.tracing or not w.sites.has_all(SITES):return
		var n:=stage(s)
		if n not in [1,3,4]:return
		var key:String=SITES[0 if n==1 else 2]
		var site:Dictionary=w.sites[key]
		var step:Vector2=w._pos()-site.pos
		if n==1:
			if not w.near(key):site.phase=0.
			else:site.phase+=p
			var heat:=sin(float(site.phase)*2.-PI*.5)
			site.sign.position.y=1.25+heat*.48
			site.lit=heat>(-.36 if result(s,TRACE)==0 else .33)
			site.title="Снять отвар" if site.lit else "Греть"
		else:
			var in_line:=absf(step.y-1.1)<.62 and absf(step.x)<1.62
			if n==3:
				if not in_line or step.x>-.62:site.phase=0.
				else:site.phase+=p
				site.sign.position.y=.94+.17*cos(11.*float(site.phase))
				if site.phase>=(.36 if result(s,TRACE)==1 else .9):
					w.g.sound.play("heavy")
					change(w.g,KEY,4)
			elif not in_line:change(w.g,KEY,3)
			else:
				site.sign.position.x=step.x
				if step.x>=.72:change(w.g,KEY,5)
		return
	var t:=stage(s,TRACE)
	if not s.tracing or t<2 or not w.objs.has(STANDS[rider(t)+1]):return
	var line:Dictionary=w.objs[STANDS[rider(t)+1]]
	var dt:float=clampf(w.travel_time-line.get("time",w.travel_time),0.,.12)
	line.time=w.travel_time
	var goal:Vector2=p-line.pos
	for animal in line.horses:
		var old:=Vector2(animal.position.x,animal.position.z)
		if goal.distance_to(old)>5.:return
		var step:=old.move_toward(goal,minf(4.5*dt,maxf(0.,old.distance_to(goal)-1.18)))
		if step!=old:
			if not w.valid(step+line.pos,.19):return
			animal.rotation.y=-(goal-old).angle()
			animal.position=w.g.floor_pos(line.pos+step)-line.node.global_position
		goal=step
	if t<4 and (goal+line.pos).distance_to(PLACES[0])<line.pos.distance_to(PLACES[0])*.5:
		change(w.g,TRACE,t+2)

static func spot(l,i:int)->Vector2:
	var aim:Vector2=[Vector2(-7.,6.),Vector2(8.,5.),Vector2(-6.,-6.)][i]
	var best:=Vector2.INF
	var score:=INF
	for r:float in [4.,7.,10.,13.,16.,19.,22.]:
		for a in 32:
			var p:Vector2=l.data.start+Vector2.RIGHT.rotated(TAU*a/32.)*r
			if p.distance_squared_to(aim)>=score:continue
			var start:=p+Vector2(-1.,1.1) if i==2 else p
			var end:=p+Vector2(1.,1.1) if i==2 else p
			if not l.valid(p,.79) or not l.clear_path(start,end,.79) or not l.clear_path(p,start,.5):continue
			var clear:=true
			for k in l.sites:
				if k.begins_with("guard") or k.begins_with("citizen") or k.begins_with("neighbor_") or k=="merchant1":continue
				var other:Vector2=l.sites[k].pos
				var nearest:Vector2=Geometry2D.get_closest_point_to_segment(other,start,end) if i==2 else p
				if minf(nearest.distance_to(other),p.distance_to(other))<2.45:
					clear=false
					break
			if not clear or l.nav.plan(l.data.start,p).is_empty():continue
			best=p
			score=p.distance_squared_to(aim)
	return best

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="city":return
	var s=l.g.saga
	var side:=result(s,KEY)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s)
	for j in 3:
		var key:String=SITES[j]
		if not l.sites.has(key):
			var p:=spot(l,j)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			if j==2:l.streets._actor("citizen",p+Vector2.RIGHT*.92,.72).reparent(node)
			var sign:=MeshInstance3D.new()
			node.add_child(sign)
			sign.material_override=node.material_override
			sign.cast_shadow=node.cast_shadow
			sign.mesh=Art.new().marker(j==2)
			l.sites[key]={"node":node,"key":key,"pos":p,"sign":sign}
		var item:Dictionary=l.sites[key]
		if item.get("mark",[])==[n,side]:continue
		item.mark=[n,side]
		item.title=["Вскипятить","Взять щит","Раздать отвар" if n==2 else "Анунах"][j]
		if j==2 and n>=3:item.title=["Прикрыть слева","Идти вправо","Метка Лилим"][n-3]
		if side>=0:item.title=["Котёл","Стойка","Анунах"][j]
		item.phase=0.
		item.lit=false
		item.sign.visible=(j==0 and n==1) or (j==2 and (n>=3 or side==1))
		item.sign.position=Vector3(.92 if n==5 or side==1 else -1.,.84,1.1) if j==2 else Vector3(0.,.85,0.)
		item.node.mesh=Art.new().town(j,n,side)

static func change(g,k:int,n:int,side:int=-1):
	var s=g.saga
	var text:String
	if side<0:
		s.witness.progress[k]=n
		text=hint(s)
	else:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"city" if k==KEY else "field",side]
		text=(AFTER if k==KEY else SIGNS)[side]
		if k==KEY:s.signal_event("meet",REGION,s.speaker())
		else:s.signal_event("gather",REGION,"")
		g.trail.speech.say(g.trail,text,"Анунах")
	if k==KEY:install_local(g.locals)
	else:g.wild.refresh()
	g.note(text,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func use(w,item):
	if not w.active or w.g.hp<=0.:return
	var s=w.g.saga
	if item is String:
		if w.region!=REGION or w.kind!="city" or not w.near(item) or w.danger():return
		if result(s,KEY)>=0:
			w.g.note(AFTER[result(s,KEY)],5.)
			return
		if not live(s) or s.tracing:return
		var j:=SITES.find(item)
		var n:=stage(s)
		if j==0 and n==1 and w.sites[item].lit:change(w.g,KEY,2)
		elif j==0 and n in [0,3,4,5]:change(w.g,KEY,1)
		elif j==1 and n<3:change(w.g,KEY,3)
		elif j==2 and n==2:change(w.g,KEY,0,0)
		elif j==2 and n==5:change(w.g,KEY,0,1)
		else:w.g.note(hint(s),5.)
		return
	if w.pos().distance_to(item.pos)>w.DIST:return
	if result(s,TRACE)>=0:
		w.g.note(SIGNS[result(s,TRACE)],5.)
		return
	if not live(s) or not s.tracing:return
	var t:=stage(s,TRACE)
	if item.job==0 and t>=2 and w.objs.has(STANDS[rider(t)+1]):
		var line:Dictionary=w.objs[STANDS[rider(t)+1]]
		for horse in line.horses:
			if (Vector2(horse.position.x,horse.position.z)+line.pos).distance_to(item.pos)>3.3:
				w.g.note("Вернись за отставшими конями. Дай им догнать тебя.",5.)
				return
		if t>=4:change(w.g,TRACE,0,rider(t))
		else:w.g.note(hint(s),5.)
	elif item.job==0:change(w.g,TRACE,1)
	elif item.job==1 and t==1:change(w.g,TRACE,2)
	elif item.job==2:change(w.g,TRACE,0 if t in [3,5] else 3)
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func marker(shield:bool)->Mesh:
		if shield:
			rod(-Z*.06,Z*.08,.46,BRASS,METAL,10)
			rod(Z*.08,Z*.13,.37,IRON,METAL,10)
			jewel(0.,0.,.15,.15,FIRE)
		else:jewel(0.,0.,0.,.15,FIRE)
		return finish()

	func animal(magic:bool,i:int):
		var c:=IVORY if magic else (OAK if i else Color("bd7c48"))
		stone(U*.82,Vector3(.61,.32,.27),c,CLOTH,9)
		for d:float in S:
			for e:float in S:rod(X*.35*d+Z*.15*e+U*.82,X*.42*d+Z*.17*e,.07,c,CLOTH,6)
		rod(-X*.48+U*.89,-X*.86+U*.35,.09,BEAM,CLOTH,7)
		rod(X*.34+U*.81,X*.56+U*1.32,.17,c,CLOTH,8)
		stone(X*.67+U*1.34,Vector3(.3,.19,.16),c,CLOTH,8)
		for d:float in S:
			rod(X*.53+U*1.4+Z*.1*d,X*.47+U*1.63+Z*.1*d,.047,c,CLOTH,5)
			jewel(.71,1.36,.15*d,.034,IRON)
		if magic:rod(X*.72+U*1.42,X*.92+U*1.93,.048,BRASS,METAL,6)

	func horse(i:int)->Mesh:
		animal(false,i)
		return finish()

	func town(j:int,n:int,side:int)->Mesh:
		if j==0:
			band(0.,0.,0.,.42,.26,FIRE,LIGHT,9)
			band(0.,0.,.26,.56,.46,IRON,METAL,9)
			band(0.,0.,.72,.49,.03,BRASS,WATER,9)
		elif j==1:
			box(0.,.61,0.,.15,1.22,.2,OAK,WOOD)
			if n<3 and side!=1:rod(U*.73,U*.73+Z*.18,.51,BRASS,METAL,10)
		else:
			animal(true,0)
			if n>=3 or side==1:
				box(0.,.04,1.1,2.25,.08,.19,BRASS,METAL)
				for d:float in S:band(1.29*d,1.1,0.,.091,.67,OAK,WOOD,7)
			if side==0:
				for i in 3:band(-.74,.37*i,0.,.16,.38,BRASS,METAL,8)
		return finish()

	func post(j:int,side:int)->Mesh:
		for d:float in S:box(.66*d,.48,0.,.14,.96,.14,OAK,WOOD)
		box(0.,.57,0.,1.44,.21,.14,BEAM,WOOD)
		if j==0:
			box(0.,.41,0.,1.4,.51,.63,OAK,WOOD)
			box(0.,.69,0.,1.31,.08,.58,BRASS,CLOTH)
			if side>=0:flag(.71,1.64,.0,.57,.4,IVORY)
		return finish()
