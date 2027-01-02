extends RefCounted

const ID:=96
const REGION:=15
const KEY:=384
const TRACE:=385
const STANDARDS:=["wedge96_standard_east","wedge96_standard_west"]
const COLORS:=[Color("61989a"),Color("985755")]
const TRACE_REPORT:=[
	"Те, кто услышал знак Анунаха, собрались за воротами. Настоящее знамя оставили над проходом.",
	"Поддельное знамя снято. Дежурные знают, какой приказ не исполнять. У стены осталось только древко."
]
const SITES:=["wedge96_run","wedge96_brace"]
const TITLES:=["Тревожный шнур у прохода","Запасная опора ворот"]
const BUTTONS:=["Взять шнур","Взять опору"]
const TUG:=3
const RETURN_CORD:=4
const TUG_AGAIN:=5
const CARRY:=6
const RADIUS:=1.12
const HOLD:=1.25
const REPORT:=["Посланный клин забрал раненых из прохода. У стены лежит свёрнутый тревожный шнур.","Караул закрепил опору у ворот. На брусе осталось меловое клеймо Анунаха."]

static func live(s)->bool:return s.current()==ID and s.active and not s.tracing and not s.receipt and not s.ready()
static func branch(s)->int:return s.traces.get(95,0)
static func record(s)->int:return s.witness.history.get(KEY,[REGION,"city",-1])[2]

static func deploy(battle):
	var l=battle.g.locals
	var s=battle.g.saga
	if not battle.defending or battle.region!=REGION or not live(s):return
	s.witness.progress.erase(KEY)
	var at:Vector2=battle.fort.flag
	var used:Array[Vector2]=[]
	for i in SITES.size():
		var seed:=i*2+branch(s)
		var site:=at+Vector2(-4.+i*8.,1.88+branch(s)*.62)
		if not l.valid(site,.56) or l.nav.plan(l.data.start,site).is_empty():site=s.witness.Palms80.place(l,at,seed,used)
		used.append(site)
		show(l,i,site,battle.fort.material,false)

static func show(l,i:int,at:Vector2,material:Material,saved:bool):
	var node:=MeshInstance3D.new()
	node.name=SITES[i]
	node.mesh=Art.new().build(i,saved)
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(at.x,0.,at.y)
	l.root.add_child(node)
	l.sites[SITES[i]]={"key":SITES[i],"title":TITLES[i],"pos":at,"node":node}

static func usable(battle,key:String)->bool:
	return battle.defending and battle.region==REGION and live(battle.g.saga) and key in SITES and battle.g.locals.sites.has(key) and battle.g.saga.witness.progress.get(KEY,0) not in [1,2]

# These two tools are mutually exclusive only once the crew arrives or
# the beam is seated. The battle owns the moving parts until it unloads.
static func work(battle,key:String):
	var l=battle.g.locals
	if not usable(battle,key) or not l.near(key):return
	var s=battle.g.saga
	var hook:Dictionary=l.sites[SITES[0]]
	var beam:Dictionary=l.sites[SITES[1]]
	if key==SITES[1]:
		if s.witness.progress.get(KEY,0)==CARRY:
			if not l.near(key,RADIUS):l.walk(battle.fort.control)
			battle.g.note("Неси опору в круг у ворот и остановись.",3.)
			return
		s.witness.progress[KEY]=CARRY
		beam.hold_from=-1.
		beam.node.hide()
		beam.home=beam.pos
		beam.pos=battle.fort.control
		grip(battle,beam,true)
		marker(battle,beam,battle.fort.control)
		battle.g.note("Стой с опорой в круге у ворот.",4.)
	else:
		beam.node.show()
		if beam.has("home"):beam.pos=beam.home
		var stage:int=s.witness.progress.get(KEY,0)
		if stage in [TUG,RETURN_CORD,TUG_AGAIN]:
			l.walk(hook.pos if stage==RETURN_CORD else pull(hook))
			return
		stage=TUG
		s.witness.progress[KEY]=stage
		grip(battle,beam,false)
		marker(battle,beam,hook.pos if stage==RETURN_CORD else pull(hook))
		battle.g.note("Дважды дёрни шнур. Иди в отмеченный круг.",4.)

static func pull(hook:Dictionary)->Vector2:
	return hook.pos+Vector2.RIGHT*2.66

static func grip(battle,beam:Dictionary,carry:bool):
	if not beam.has("grip"):
		var node:=MeshInstance3D.new()
		node.material_override=battle.fort.material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		battle.g.locals.root.add_child(node)
		beam.grip=node
	beam.grip.mesh=Art.new().hand(carry)
	beam.grip.scale=Vector3.ONE
	beam.grip.rotation=Vector3.ZERO
	beam.grip.position=battle.g.hero.position+Vector3.UP*1.22

static func marker(battle,beam:Dictionary,at:Vector2):
	if not beam.has("ring"):
		var node:=MeshInstance3D.new()
		node.mesh=Art.new().target()
		node.material_override=battle.fort.material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		battle.g.locals.root.add_child(node)
		beam.ring=node
	beam.ring.position=Vector3(at.x,.075,at.y)
	battle.g.ring(at,RADIUS,battle.AMBER,.55)

static func release(beam:Dictionary):
	beam.ring.queue_free()
	beam.grip.queue_free()
	beam.erase("ring")
	beam.erase("grip")

static func tick(battle):
	var s=battle.g.saga
	var stage:int=s.witness.progress.get(KEY,0)
	if stage==0 or stage==1 or not live(s) or battle.g.page!="":return
	var l=battle.g.locals
	if not l.sites.has_all(SITES):return
	var beam:Dictionary=l.sites[SITES[1]]
	var hook:Dictionary=l.sites[SITES[0]]
	if stage==2:
		# Keep the unused repair in reserve if the gate was intact.
		if battle.phase==0 and battle.gate_hp>0. and beam.get("spare",0.)>0.:
			var patch:=minf(beam.spare,battle.gate_max-battle.gate_hp)
			if patch>0.:
				beam.spare-=patch
				battle.gate_hp+=patch
				battle.fort.hit(battle.gate_hp/battle.gate_max)
		return
	if not beam.has("ring"):return
	var at:Vector2=battle.hero_pos()
	if stage==CARRY:
		beam.grip.position=battle.g.hero.position+Vector3.UP*1.22
		beam.grip.rotation.y=battle.g.hero.rotation.y
		if at.distance_to(battle.fort.control)>RADIUS:
			beam.hold_from=-1.
			beam.ring.scale=Vector3.ONE
			return
		if beam.hold_from<0.:
			beam.hold_from=battle.elapsed
			battle.g.note("Не отходи, пока опора не встанет.",2.)
		var held:float=battle.elapsed-beam.hold_from
		beam.ring.scale=Vector3.ONE*(1.-.52*minf(1.,held/HOLD))
		if held<HOLD:return
		var socket:Vector2=battle.fort.control+Vector2(.91,.42)
		beam.node.position=Vector3(socket.x,0.,socket.y)
		beam.pos=socket
		beam.node.mesh=Art.new().build(1,true)
		beam.node.show()
		if battle.phase==0 and battle.gate_hp>0.:
			beam.spare=battle.gate_max*(.18 if branch(s)==0 else .27)
			battle.g.note("Опора примет удары сапёров.",4.)
		else:
			# A fallen gate must not be resurrected over the open path.
			for ally in battle.squad:
				if not ally.dead:ally.hp=minf(ally.maximum,ally.hp+ally.maximum*.35)
			battle.g.note("За опорой караул перевязал раненых.",4.)
		s.witness.progress[KEY]=2
	else:
		var offset:Vector2=at-hook.pos
		if offset.length()>4.5:
			release(beam)
			s.witness.progress.erase(KEY)
			battle.g.note("Шнур выскользнул. Вернись за ним или возьми опору.",3.)
			return
		beam.grip.position=hook.node.position+Vector3.UP*.89
		beam.grip.rotation.y=-offset.angle()
		beam.grip.scale.x=maxf(.08,offset.length())
		if stage==RETURN_CORD:
			if at.distance_to(hook.pos)>RADIUS:return
			s.witness.progress[KEY]=TUG_AGAIN
			marker(battle,beam,pull(hook))
			battle.g.note("Ещё рывок. Дойди до круга.",3.)
			return
		if at.distance_to(pull(hook))>RADIUS:return
		if stage==TUG:
			s.witness.progress[KEY]=RETURN_CORD
			marker(battle,beam,hook.pos)
			battle.g.note("Вернись к шнуру за вторым рывком.",3.)
			return
		if stage!=TUG_AGAIN:return
		hook.node.mesh=Art.new().build(0,true)
		battle._ally(at+Vector2(-1.28,-.74))
		if branch(s)==0:battle._ally(at+Vector2(.93,-1.12))
		battle.g.note("Два сигнала. К знамени подошли люди Оркуса.",4.)
		s.witness.progress[KEY]=1
	release(beam)
	s.g.save_game()

static func finish(battle,won:bool):
	if battle.region!=REGION or not battle.defending:return
	var s=battle.g.saga
	if not live(s):return
	var used:int=s.witness.progress.get(KEY,0)
	if won and used in [1,2]:s.witness.history[KEY]=[REGION,"city",used-1]
	s.witness.progress.erase(KEY)
	s.g.save_game()

static func after(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	place_standards(l)
	var picked:=record(l.g.saga)
	if picked<0 or l.g.saga.answers.size()<=ID or l.sites.has(SITES[picked]):return
	var used:Array[Vector2]=[]
	var at:Vector2=l.g.saga.witness.Palms80.place(l,l.sites.landmark.pos,1+picked*2,used,SITES)
	show(l,picked,at,l.streets._material._material,true)

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt

static func trace_mask(s)->int:
	return s.witness.progress.get(TRACE,0)

static func trace_site(l)->String:
	for i in STANDARDS.size():
		if l.sites.has(STANDARDS[i]) and not trace_mask(l.g.saga)&(1<<i):return STANDARDS[i]
	return STANDARDS[0]

static func trace_art(l,i:int,outcome:int):
	var node:MeshInstance3D=l.sites[STANDARDS[i]].node
	var true_flag:=i==branch(l.g.saga)
	node.mesh=Art.new().standard(i,outcome==1 and not true_flag,outcome>=0 and true_flag)

static func place_standards(l):
	var s=l.g.saga
	var outcome:int=s.witness.history.get(TRACE,[REGION,"city",-1])[2]
	if not tracing(s) and outcome<0:
		for key in STANDARDS:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.free()
			l.sites.erase(key)
		return
	var used:Array[Vector2]=[]
	for i in STANDARDS.size():
		if not l.sites.has(STANDARDS[i]):
			var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,i*2,used,STANDARDS)
			used.append(at)
			var node:=MeshInstance3D.new()
			node.name=STANDARDS[i]
			node.position=Vector3(at.x,0.,at.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[STANDARDS[i]]={"key":STANDARDS[i],"title":["Штандарт у восточной стены","Штандарт у западной лестницы"][i],"pos":at,"node":node}
		trace_art(l,i,outcome)

static func trace_finish(s):
	s.witness.history[TRACE]=[REGION,"city",s.decision]
	s.witness.progress.erase(TRACE)

static func use_after(l,key:String)->bool:
	if l.kind!="city":return false
	var i:=SITES.find(key)
	if i>=0:
		l.g.note(REPORT[i],5.)
		return true
	i=STANDARDS.find(key)
	if i<0:return false
	var s=l.g.saga
	var outcome:int=s.witness.history.get(TRACE,[REGION,"city",-1])[2]
	if outcome>=0:
		l.g.note(TRACE_REPORT[outcome],5.)
	elif tracing(s):
		var mark:=trace_mask(s)
		var bit:=1<<i
		if not mark&bit:
			s.witness.progress[TRACE]=mark|bit
			s.signal_event("kill",REGION,key)
		var line:="Под полотном две застёжки и отметка караула. Дежурный подтверждает приказ Анунаха." if i==branch(s) else "Полотно пришито поверх старой нашивки. Дежурный слышал приказ снаружи, со стороны осаждавших."
		l.g.note(line,6.)
		l.g.trail.speech.say(l.g.trail,line,"Дежурный")
	return true

static func tabs(battle,h):
	for i in SITES.size():
		if usable(battle,SITES[i]):
			var pos:=Vector2(h.size.x*.5+240.*(i-.5),204.)
			var caption:String=BUTTONS[i]
			var state:int=battle.g.saga.witness.progress.get(KEY,0)
			if i==0 and state in [TUG,RETURN_CORD,TUG_AGAIN]:caption="К шнуру" if state==RETURN_CORD else "Рывок "+("1/2" if state==TUG else "2/2")
			if i==1 and state==CARRY:
				h.button("siege_"+SITES[i],"Стой в круге" if battle.hero_pos().distance_to(battle.fort.control)<=RADIUS else "Нести к воротам",pos,219,false,54)
				continue
			h.button("siege_"+SITES[i],caption,pos,219,battle.g.locals.near(SITES[i]),54)

class Art extends "res://craft24/geometry.gd":
	func hand(carry:bool)->Mesh:
		if carry:
			rod(Vector3(-.82,-.22,.32),Vector3(.69,.32,.32),.096,OAK,WOOD,9)
			for x:float in [-.62,.48]:
				rod(Vector3(x,x*.36+.04,.32),Vector3(x+.13,x*.36+.087,.32),.102,BRASS,METAL,9)
		else:
			rod(Vector3.ZERO,Vector3.RIGHT,.035,IVORY,CLOTH,6)
		return finish()

	func target()->Mesh:
		for k in 12:
			var a:=k*TAU/12.
			rod(polar(0,0,0,RADIUS,a),polar(0,0,0,RADIUS,a+.44),.053,Color("ffcc63"),LIGHT,5)
		return finish()

	func build(i:int,saved:bool)->Mesh:
		rng.seed=960+i
		ashlar(Vector3(0.,.14,.02),Vector3(1.08,.28,.56),.042,STONE_GREY,STONE)
		if i==0:
			for x:float in [-.48,.48]:rod(Vector3(x,.16,0.),Vector3(x,1.17,.07),.058,BEAM,WOOD,10)
			var count:=9 if saved else 5
			for k in count:
				var a:=k*TAU/count
				var b:=(k+1)*TAU/count
				rod(Vector3(.22*cos(a),.83+.22*sin(a),.11),Vector3(.22*cos(b),.83+.22*sin(b),.11),.033,IVORY,CLOTH,7)
			if not saved:flag(-.41,1.19,.075,.47,.249,Color("ad6a52"))
		else:
			rod(Vector3(-.58,.28,.13),Vector3(.39,1.22,.06),.091,OAK,WOOD,12)
			rod(Vector3(.29,.25,-.17),Vector3(.39,1.22,.06),.069,IRON,METAL,10)
			if saved:jewel(.31,.86,.261,.087,IVORY,CLOTH)
		return finish()


	func standard(i:int,down:bool,marked:bool)->Mesh:
		rng.seed=963+i
		ashlar(Vector3(0.,.112,0.),Vector3(.74,.23,.65),.06,STONE_GREY,STONE)
		rod(Vector3(0.,.16,0.),Vector3(0.,1.97,0.),.048,OAK,WOOD,11)
		if not down:
			rod(Vector3(-.38,1.79,.02),Vector3(.39,1.79,.02),.034,IRON,METAL,9)
			flag(-.34,1.77,.10,.68,.55,COLORS[0])
			jewel(.02,1.45,.116,.091,BRASS,METAL)
			if marked:rod(Vector3(-.21,1.29,.13),Vector3(.23,1.29,.13),.035,IVORY,CLOTH,6)
		else:
			ashlar(Vector3(.27,.065,.28),Vector3(.62,.13,.38),.036,COLORS[1],CLOTH)
		return finish()
