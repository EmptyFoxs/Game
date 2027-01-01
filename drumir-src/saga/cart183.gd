extends RefCounted

const ID:=183
const REGION:=31
const KEY:=732
const TRACE:=733
const SITES:=["cart183_cab","cart183_pump","cart183_lever","cart183_box","cart183_dial","cart183_latch"]
const ROOM:=[Vector2(-2.3,1.),Vector2(2.3,1.),Vector2(4.,-5.)]
const PEDAL:=Vector2(0.,3.35)
const AFTER:=[
	"Обод отмыт. Эрик бережёт жёлтый осколок для Стаса.",
	"В поддоне слепок. Жёлтый осколок у Эрика для Стаса."
]
const SIGNS:=[
	"По оси стучала застёжка перевязи из аптечки.",
	"На ленте два удара рамы. Колёса при этом стоят."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=4) or (k==TRACE and n>=0 and n<=3)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func hint(s)->String:
	if s.tracing:
		return [
			"В замке стяни аптечку или заведи циферблат рамы.",
			"Крышка стянута. Отпусти зажим справа у колонны.",
			"Пружина свободна. Открой аптечку.",
			"Нажми на циферблат, когда стрелка пройдёт по золоту."
		][stage(s,TRACE)]
	return [
		"Накачай бурдюк у насоса или подведи под ось рычаг.",
		"Бурдюк полон. Ещё один ход насоса даст напор.",
		"Хватит качать! Смой глину с колеса кибитки.",
		"Встань на красную педаль и жди щелчка.",
		"Ось поднялась! Проверь поддон у кибитки."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "castle"
		if l.kind!="castle":return "exit"
		return SITES[[3,5,3,4][stage(s,TRACE)]]
	if l.kind!="city":return "exit"
	return SITES[[1,1,0,2,0][stage(s)]]

static func place(l,i:int)->Vector2:
	if i>=3:return ROOM[i-3]
	if i==2:return l.sites[SITES[0]].pos+PEDAL if l.sites.has(SITES[0]) else Vector2.INF
	var anchor:Vector2=l.sites["castle" if i==0 else "market"].pos
	for radius in [4.,6.,8.,10.,12.,14.,16.]:
		for j in 24:
			var p:Vector2=anchor+Vector2.from_angle(TAU*j/24.)*radius
			var end:=p+PEDAL if i==0 else p
			if not l.clear_path(p,end,1.22):continue
			var clear:=true
			for key in l.sites:
				if key.begins_with("citizen") or key.begins_with("guard") or key.begins_with("neighbor_") or key=="merchant1":continue
				var other:Vector2=l.sites[key].pos
				if other.distance_to(p if i else Geometry2D.get_closest_point_to_segment(other,p,end))<2.65:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Осколок найден" if side>=0 else ("Смыть глину" if n==2 else ("Осмотреть поддон" if n==4 else "Кибитка Эрика"))
		1:return "Насос" if side>=0 else ("Дать напор" if n==1 else "Накачать бурдюк")
		2:return "Ось поднята" if n==4 or side==1 else ("Встать на педаль" if n==3 else "Подвести рычаг")
		3:return "Перевязь" if side==0 else ("Открыть аптечку" if n==2 else "Стянуть крышку")
		4:return "Ритм рамы" if side==1 else ("Поймать стрелку" if n==3 else "Завести циферблат")
		_:return "Отпустить пружину" if n==1 else "Зажим"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","castle"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="castle" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	for i in (range(3,6) if k==TRACE else range(3)):
		var key:String=SITES[i]
		if side<0 and (job(s)!=k or not live(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":[]}
			if i in [2,4]:
				var part:=MeshInstance3D.new()
				part.name="Moving"
				part.mesh=Art.new().moving(i)
				part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				part.material_override=node.material_override
				node.add_child(part)
		var item:Dictionary=l.sites[key]
		var state:=[side,n]
		if item.state==state:continue
		item.state=state
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i==2:item.node.get_node("Moving").position.y=.09 if side==1 or n==4 else .23
		if i==4:item.node.get_node("Moving").rotation.y=0. if side==1 else PI

static func change(l,n:int,msg:=""):
	var s=l.g.saga
	if n:s.witness.progress[job(s)]=n
	else:s.witness.progress.erase(job(s))
	install(l)
	l.g.note(hint(s) if msg.is_empty() else msg,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==TRACE:s.signal_event("room",REGION,"castle")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var text:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(text,6.)
	l.g.trail.speech.say(l.g.trail,text,"Эрик")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s) or stage(s,job(s))!=3:return
	if s.tracing:
		if l.kind=="castle" and l.sites.has(SITES[4]):
			var clock:Dictionary=l.sites[SITES[4]]
			var hand:Node3D=clock.node.get_node("Moving")
			hand.rotate_y(-dt*1.65)
			var label:="Нажми сейчас!" if absf(hand.rotation.y)<.65 else "Поймать стрелку"
			if clock.title!=label:
				clock.title=label
				l.g.hud.queue_redraw()
	elif l.kind=="city" and l.sites.has(SITES[2]):
		var pedal:Dictionary=l.sites[SITES[2]]
		var foot:Node3D=pedal.node.get_node("Moving")
		var held:bool=l._pos().distance_to(pedal.pos)<.66
		foot.position.y=move_toward(foot.position.y,.09 if held else .23,dt*(.19 if held else .52))
		if foot.position.y<=.091:change(l,4)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0.:return
	if l.kind!=("castle" if i>=3 else "city"):return
	var k:=TRACE if i>=3 else KEY
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	match i:
		0:
			if n in [2,4]:finish_job(l,int(n==4))
			else:l.g.note(hint(s),5.)
		1:
			if n==4:l.g.note(hint(s),5.)
			elif n==2:change(l,0,"Шов потёк. Попробуй снова, двух ходов хватит.")
			elif n==1 or s.witness.history.get(TRACE)==[REGION,"castle",0]:change(l,2)
			else:change(l,1)
		2:
			if n<3:change(l,3)
			else:l.g.note(hint(s),5.)
		3:
			if n==2:finish_job(l,0)
			elif n!=1:change(l,1)
			else:l.g.note(hint(s),5.)
		4:
			if n!=3:change(l,3)
			elif absf(l.sites[key].node.get_node("Moving").rotation.y)<.65:finish_job(l,1)
			else:l.g.note("Мимо. Лови золотую метку на следующем обороте.",5.)
		5:
			if n==1:change(l,2)
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		if i==2:
			box(0.,0.,0.,1.19,.1,1.19,ROSE,METAL)
			for j in 4:box(0.,.06,-.4+j*.26,.87,.03,.056,BRASS,METAL)
		else:
			box(0.,1.04,.31,.09,.05,.63,SNOW,LIGHT)
			jewel(0.,1.08,.57,.105,FIRE,LIGHT)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1830+i
		var raised:=n==4 or side==1
		if i==0:
			var up:=.26 if raised else 0.
			box(0.,.59+up,0.,1.53,.27,1.97,BEAM,WOOD)
			for a in S:
				for b in S:
					var pos:=Vector3(.8*a,.4+up,.67*b)
					frame=Transform3D(Basis(X,PI*.5),pos)
					band(0.,0.,-.09,.4,.18,IRON,METAL,14)
					band(0.,0.,-.11,.295,.22,BRONZE,METAL,14)
					band(0.,0.,-.13,.116,.26,BRASS,METAL)
					frame=Transform3D.IDENTITY
					if side<0 and not raised and b>0:
						stone(pos+Z*.14,Vector3(.26,.2,.095),Color("bc5829"),STONE,7)
					box(.61*a,1.09+up,.77*b,.09,.88,.09,BRASS,METAL)
				box(.61*a,.89+up,0.,.11,.38,1.66,OAK,WOOD)
			for j in 7:
				var angle:float=(j-3)*.41
				frame=Transform3D(Basis(Z,angle),Vector3(-.74*sin(angle),1.21+.74*cos(angle)+up,0.))
				box(0.,0.,0.,.33,.07,1.93,ROSE if j%2 else IVORY,CLOTH)
				frame=Transform3D.IDENTITY
			if raised:
				box(0.,.35,.64,.69,.7,.48,OAK,WOOD)
				box(.79,.08,1.,.84,.12,.72,IRON,METAL)
				stone(Vector3(.79,.17,1.),Vector3(.29,.16,.28),Color("bc5829"),STONE,7)
				jewel(.76,.32,1.,.11,BRASS if side<0 else DARK)
			elif side==0:band(.72,1.,.011,.45,.023,WATER_BLUE,WATER)
		elif i==1:
			barrel(0.,0.,0.,1.)
			band(0.,0.,.65,.1,.78,IRON,METAL)
			rod(Vector3(-.23,1.38,0.),Vector3(.64,1.54,0.),.055,BRASS,METAL)
			stone(Vector3(.44,.4,.32),Vector3(.25,.24+.1*mini(n,2),.24),OAK,WOOD,9)
			if n==2:band(.44,.32,.74,.11,.14,WATER_BLUE,WATER)
		elif i==2:
			box(0.,.08,0.,1.37,.11,1.37,IRON,METAL)
			rod(U*.16,U*(.62 if raised else .38)-Z*2.82,.084,BRASS,METAL)
			box(0.,.22,-1.74,.49,.44,.47,BEAM,WOOD)
		elif i==3:
			box(0.,.52,0.,1.29,.98,.77,IVORY,WOOD)
			box(0.,.55,.4,.65,.17,.03,ROSE,CLOTH)
			box(0.,.55,.41,.18,.63,.03,ROSE,CLOTH)
			if side!=0:box(0.,1.03,0.,1.36,.1,.84,BRONZE,METAL)
			if n in [1,2] or side==0:
				for a in S:box(.48*a,.71,0.,.1,.79,.88,WATER_BLUE,CLOTH)
			if side==0:
				for a in S:band(.24*a,0.,1.,.19,.31,SNOW,CLOTH)
		elif i==4:
			band(0.,0.,0.,.46,.91,BEAM,WOOD)
			band(0.,0.,.9,.83,.1,DARK,METAL,24)
			for j in range(-8,8):
				var t:=j*PI/8.
				band(.67*sin(t),.67*cos(t),1.,.102,.038,BRASS if abs(j)<2 else IRON,LIGHT if abs(j)<2 else METAL)
			if side==1:box(0.,.61,.48,.53,.8,.04,IVORY,CLOTH)
		else:
			box(0.,.45,0.,.84,.9,.76,BEAM,WOOD)
			for j in 6:band(0.,0.,.92+j*(.14 if n==2 or side==0 else .064),.215,.05,BRASS,METAL)
		return finish()
