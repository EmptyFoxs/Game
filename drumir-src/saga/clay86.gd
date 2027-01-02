extends RefCounted

const ID:=86
const REGION:=10
const KEY:=344
const TRACE:=345
const REPAIR:="clay86_guard"
const REPAIR_AFTER:=["Страж со скреплённым швом","Выведенный из строя панцирь"]
const REPAIR_WORDS:=[
	"Седой укрепил шов и остался с гончаром. Страж может снова поднять щит.",
	"Седой показал шарнир запястья. Метка на выбитой пластине указывает, как лишить стража оружия."
]
const SITES:=["clay86_plate","clay86_shard"]
const NAMES:=["Панцирь передового стража","Обожжённый осколок"]
const SCENE:="На площади осмотри панцирь и подбери осколок. Выбери, как снять пробу шва, и отнеси её к рельефу Юй-ди."
const TOOLS:=["Гончарный круг","Рычажный пресс"]
const TAKE:=["Снять слепок","Снять обойму"]
const CARRY:=["Слепок со шва","Медная обойма"]
const HELP:=["Водоносы уже смочили глину. Хватит полуоборота.","Расчёт уже обжал один край. Остался один нажим."]
const SOOT:="Вдавленная кромка осыпалась внутрь. Под налётом сохранились бороздки, как после гончарного круга."
const TEST:="На изломе красная глина. Сверху тонкая плёнка меди. Седой даёт приложить её к шву."
const AFTER:=["Клеймо гончаров","Щит с обоймой"]
const WORDS:=[
	"По слепку гончары обожгли сменную пластину. Возле повозки на ней виден тот же шов, что и у стража.",
	"Медная обойма удержала осколок. На щите посольства видна красная глина под тонкой медью."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and not s.ready()

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt and not s.ready()

static func trace_ready(s)->bool:return s.witness.progress.has(TRACE)

static func trace_scene(s)->String:
	return "У стража Юй-ди на площади прочисти шов и проверь броню у запястья." if not trace_ready(s) else "Шов проверен. Выбери, укрепить его или показать Седому слабое место."

static func trace_place(l):
	var s=l.g.saga
	var open:=tracing(s)
	var archive:int=s.witness.history.get(TRACE,[REGION,"city",-1])[2] if s.answers.size()>ID else -1
	if not open and archive<0:
		if l.sites.has(REPAIR):
			if l.target==REPAIR:l.stop()
			l.sites[REPAIR].node.queue_free()
			l.sites.erase(REPAIR)
		return
	if l.sites.has(REPAIR) and l.sites[REPAIR].archive==archive:return
	if l.sites.has(REPAIR):
		if l.target==REPAIR:l.stop()
		l.sites[REPAIR].node.queue_free()
		l.sites.erase(REPAIR)
	var taken:Array[Vector2]=[]
	var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,3,taken)
	var item:=MeshInstance3D.new()
	item.name=REPAIR
	item.mesh=Art.new().guard(archive)
	item.material_override=l.streets._material._material
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.position=Vector3(at.x,0.,at.y)
	l.root.add_child(item)
	l.sites[REPAIR]={"key":REPAIR,"title":"Страж Юй-ди у портика" if archive<0 else REPAIR_AFTER[archive],"pos":at,"node":item,"archive":archive}

static func repair(l)->bool:
	var s=l.g.saga
	if l.sites[REPAIR].archive>=0:
		l.g.note(REPAIR_WORDS[l.sites[REPAIR].archive],5.)
		return true
	if tracing(s):
		s.open()
	return true

static func finish_trace(s):
	if not trace_ready(s):return
	s.witness.history[TRACE]=[REGION,"city",s.decision]
	s.witness.progress.erase(TRACE)
	s.g.save_game()

# The low two bits still hold the old specimen mask. Two bits per tool
# store completed half-turns or pulls. A three marks the one sample in hand.
static func ready(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	# The two tools cannot both be in hand. Old saves contain just 0..3.
	return n&3 if n in [0,1,2,3] or (3<n and n<63 and (n&3)==3) else 0

static func steps(s,i:int)->int:
	if ready(s)!=3:return 0
	var n:=(int(s.witness.progress[KEY])>>(2+i*2))&3
	return maxi(n,int(s.witness.Rain85.outcome(s)==i))

static func prepared(s)->int:
	for i in 2:
		if steps(s,i)==3:return i
	return -1

static func route(l)->String:
	var s=l.g.saga
	for i in 2:
		if not (ready(s)&(1<<i)):return SITES[i]
	if prepared(s)>=0:return "landmark"
	var ally:int=s.witness.Rain85.outcome(s)
	for i in 2:
		if steps(s,i)==2:return SITES[i]
	return SITES[maxi(0,ally)]

static func hint(s)->String:
	if ready(s)!=3:return SCENE
	var held:=prepared(s)
	if held>=0:return CARRY[held]+" у тебя. Сверь излом у рельефа Юй-ди. До сверки можно сменить пробу."
	var ally:int=s.witness.Rain85.outcome(s)
	return "Обойди гончарный круг или потяни рычаг пресса сверху вниз. Сними пробу со станка."+(" "+HELP[ally] if ally>=0 else "")

static func install(l):
	if not l.active or l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	trace_place(l)
	var opened:=live(s)
	var record:int=s.witness.history.get(KEY,[REGION,"city",-1])[2] if s.answers.size()>ID else -1
	var taken:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=int(bool(ready(s)&(1<<i))) if opened else (2 if record==i else -1)
		if opened and ready(s)==3:state=3+steps(s,i)
		var at:=Vector2.ZERO
		if l.sites.has(key):
			at=l.sites[key].pos
			taken.append(at)
			if l.sites[key].state==state:continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		elif state>=0:
			at=s.witness.Palms80.place(l,l.sites.landmark.pos,i*2,taken,SITES)
			taken.append(at)
		if state<0:continue
		var item:=MeshInstance3D.new()
		item.name=key
		item.mesh=Art.new().tile(i,state)
		item.material_override=l.streets._material._material
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.position=Vector3(at.x,0.,at.y)
		l.root.add_child(item)
		var site:={"key":key,"title":AFTER[i] if state==2 else NAMES[i],"pos":at,"node":item,"state":state}
		if state>=3:
			site.title=[TOOLS[i],TOOLS[i],TAKE[i],CARRY[i]][state-3]
			site.tool=s.witness.Evac238.part(item,Art.new().handle(i))
			site.tool.position=Vector3(0.,1.49,-.19) if i else Vector3(0.,.87,0.)
			site.last=Vector2.ZERO
			site.angle=0.
			site.grip=false
		l.sites[key]=site

static func advance(l,i:int,n:int):
	var s=l.g.saga
	var other:=mini(steps(s,1-i),2) if n==3 else steps(s,1-i)
	s.witness.progress[KEY]=3|(n<<(2+2*i))|(other<<(4-2*i))
	s.plaza.problem=""
	install(l)
	l.g.save_game()

static func tick_local(l,_dt:float):
	var s=l.g.saga
	if not live(s) or ready(s)!=3 or l.g.page!="" or l.g.hp<=0. or l.target!="":return
	for i in 2:
		var a:Dictionary=l.sites.get(SITES[i],{})
		if a.is_empty() or a.state not in [3,4]:continue
		var d:Vector2=l._pos()-a.pos
		var n:=steps(s,i)
		var done:=false
		if d.length()>1.43:
			a.last=Vector2.ZERO
			a.angle=0.
			a.grip=false
			a.tool.rotation=Vector3.ZERO
			a.title=TOOLS[i]
			continue
		if i==0:
			# Count signed travel around the rim. Rocking back and forth
			# or cutting across the hub must never spin the wheel.
			if d.length()<.26:
				a.last=Vector2.ZERO
				a.angle=0.
			else:
				if a.last!=Vector2.ZERO and d.distance_to(a.last)<.49:a.angle+=a.last.angle_to(d)
				a.last=d
			a.tool.rotation.y=-a.angle
			done=absf(a.angle)>=PI-.06
			a.title="Ещё полкруга" if n else "Обойди круг"
		else:
			if absf(d.x)>.54:a.grip=false
			elif d.y<-.38:a.grip=true
			a.tool.rotation.x=clampf(d.y+.38,0.,.8)*.91 if a.grip else 0.
			done=a.grip and d.y>.38
			a.title="Потяни вниз" if a.grip else "К рычагу ↑"
		if done:
			advance(l,i,n+1)
			l.g.note(TAKE[i] if n else ("Глина поддалась. Ещё полкруга." if not i else "Один край зажат. Потяни рычаг ещё раз."),4.)
			return

static func use(l,key:String)->bool:
	if key!=REPAIR and key not in SITES:return false
	if not l.active or l.kind!="city" or l.region!=REGION or not l.near(key):return true
	if key==REPAIR:return repair(l)
	var i:=SITES.find(key)
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(WORDS[i],5.)
	elif live(s):
		if ready(s)!=3:
			s.witness.progress[KEY]=ready(s)|(1<<i)
			s.plaza.problem=""
			l.g.note(hint(s) if ready(s)==3 else (SOOT if i==0 else TEST),6.)
			install(l)
			l.g.save_game()
		elif steps(s,i)>=2:
			if steps(s,i)==2:advance(l,i,3)
			l.g.note(hint(s),6.)
		else:
			var help:String=HELP[i] if s.witness.Rain85.outcome(s)==i else ("Нужны два нажима." if i else "Нужен полный оборот.")
			if steps(s,i) and s.witness.Rain85.outcome(s)!=i:help="Остался один нажим." if i else "Осталось полкруга."
			var move:="Обойди круг по краю, не срезая через середину." if not i else "Зайди за пресс и шагни вниз вдоль рычага."
			l.g.note(move+" "+help,6.)
	return true

static func trace_act(p,s,cmd:String):
	var l=s.g.locals
	if cmd!="clear" or not tracing(s) or not l.active or l.kind!="city" or l.region!=REGION or not l.near(REPAIR):return
	s.witness.progress[TRACE]=1
	s.signal_event("meet",REGION,s.speaker())
	p.problem=""
	s.g.trail.speech.say(s.g.trail,"Если проведёшь по шву, пластина снимется. Сам реши, кому это знать.","Седой")
	s.g.hud.queue_redraw()

static func trace_draw(p,h,s,at:Vector2):
	var m:=at+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Обожжённая глина",m.x,m.y+40,590,h.GOLD,h.TITLE,31)
	r._paragraph(h,trace_scene(s),at+Vector2(42,96),565,136)
	p.button(h,m,"clay_clear","Очистить шов",0,322,389.)

static func act(p,s,cmd:String):
	if cmd!="mark" or not live(s) or not p.here(s):return
	if prepared(s)<0:
		p.problem="Сначала сними пробу у станка." if ready(s)==3 else "Сравни шов с настоящим изломом."
		s.g.hud.queue_redraw()
		return
	s.witness.history[KEY]=[REGION,"city",prepared(s)]
	s.witness.progress.erase(KEY)
	s.signal_event("landmark",REGION,"")
	p.decorate(s.g.locals)
	s.g.trail.speech.say(s.g.trail,"Ладонь чувствует глину даже тогда, когда глаз видит металл.","Седой")
	s.g.hud.queue_redraw()

static func draw(p,h,s,at:Vector2):
	var m:=at+Vector2(329,0)
	var mask:=ready(s)
	var r=s.reader
	r._fit(h,"Чья охрана",m.x,m.y+41,590,h.GOLD,h.TITLE,32)
	r._paragraph(h,hint(s),at+Vector2(41,74),568,103)
	r._paragraph(h,SOOT if mask&1 else "У панциря ещё можно осмотреть шов.",at+Vector2(41,182),568,78)
	r._paragraph(h,TEST if mask&2 else "Осколок лежит у соседней стены.",at+Vector2(41,260),568,67)
	p.button(h,m,"mark","Приложить пробу",0,363,406,prepared(s)>=0)
	r._fit(h,p.problem,m.x,m.y+429,585,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func handle(i:int)->Mesh:
		if i:
			rod(Vector3.ZERO,Vector3(.0,.26,.86),.06,BRONZE,METAL,9)
			rod(Vector3(-.27,.26,.86),Vector3(.27,.26,.86),.077,OAK,WOOD,11)
			for x:float in [-.27,.27]:jewel(x,.26,.86,.084,BRASS)
		else:
			rod(Vector3.DOWN*.07,Vector3.UP*.02,.42,BRONZE,METAL,20)
			rod(Vector3.UP*.02,Vector3.UP*.108,.29,Color("bf704b"),STONE,17)
			rod(Vector3(.08,.114,.0),Vector3(.49,.114,.0),.036,IVORY,STONE,9)
			for j in 3:
				rod(Vector3(-.19+j*.10,.117,-.14),Vector3(-.04+j*.10,.117,.14),.014,IVORY,STONE,8)
			jewel(.48,.11,.0,.081,BRASS)
		return finish()

	func tile(i:int,stage:int)->Mesh:
		rng.seed=860+i
		for x:float in [-.43,.43]:box(x,.34,.05,.138,.68,.39,BEAM,WOOD)
		box(0,.72,.05,1.24,.11,.71,OAK,WOOD)
		var clay:=Color("a4634a")
		if i==0 and stage>=3:
			rod(Vector3(0.,.12,.0),Vector3(0.,.86,.0),.11,BEAM,WOOD,11)
			rod(Vector3(0.,.1,.0),Vector3(0.,.21,.0),.32,OAK,WOOD,15)
			for j in mini(2,stage-3):box(-.24+.48*j,.713,.42,.21,.062,.048,BRASS,METAL)
		elif i==0:
			ashlar(Vector3(0,1.028,.043),Vector3(.41,.273,.146),.061,Color("78848a"),METAL)
			for j in 4:
				var y:=.882+j*.098
				rod(Vector3(-.33,y,.19),Vector3(.32,y,.19),.017,BRONZE,METAL,9)
			if stage>0:
				rod(Vector3(-.11,.813,.20),Vector3(.026,1.192,.20),.022,clay,STONE,8)
				jewel(.025,1.081,.211,.057,clay,STONE)
		else:
			for j in 3:
				var p:=Vector3((j-1)*.22,.839,.11-.09*(j%2))
				stone(p,Vector3(.113,.085,.167),clay.darkened(.083*j),STONE,10,.052)
				if stage>0:rod(p+Vector3(-.07,.052,.11),p+Vector3(.064,.05,.094),.018,BRASS,METAL,8)
		if stage==2:
			rod(Vector3(.55,.69,-.14),Vector3(.55,1.95,-.14),.044,OAK,WOOD,9)
			flag(.55,1.88,-.09,.49,.61,Color("a45f50") if i==0 else Color("547589"))
			if i:
				ashlar(Vector3(0.,1.18,.15),Vector3(.37,.38,.072),.057,IRON,METAL)
				rod(Vector3(.0,1.18,.21),Vector3(.0,1.18,.27),.207,BRASS,METAL,8)
				stone(Vector3(.0,1.18,.28),Vector3(.144,.152,.049),clay,STONE,9,.045)
			else:
				ashlar(Vector3(.0,1.21,.225),Vector3(.32,.32,.063),.053,clay,STONE)
				for j in 3:
					rod(Vector3(-.24+j*.09,.98,.286),Vector3(.02+j*.09,1.42,.286),.021,IVORY,STONE,8)
		elif stage>=3 and i:
			for x:float in [-.43,.43]:
				box(x,1.14,-.19,.138,.79,.15,BEAM,WOOD)
			rod(Vector3(-.54,1.49,-.19),Vector3(.54,1.49,-.19),.08,BRASS,METAL,10)
			for j in mini(2,stage-3):box(.18-.36*j,.938,.129,.083,.061,.39,BRASS,METAL)
		return finish()

	func guard(archive:int)->Mesh:
		rng.seed=865
		var clay:=Color("ac6952")
		ashlar(Vector3(0,.197,0.),Vector3(.51,.216,.43),.083,Color("6c717a"),STONE)
		for x:float in [-.158,.158]:
			rod(Vector3(x,.40,0.),Vector3(x,.93,.0),.114,clay,STONE,12,.093)
			box(x,.45,.114,.24,.095,.34,clay.darkened(.11),STONE)
		stone(Vector3(0,1.224,.0),Vector3(.314,.353,.173),clay,STONE,12,.039)
		stone(Vector3(0,1.868,.048),Vector3(.188,.213,.155),clay.lightened(.13),STONE,14,.035)
		for side in [-1.,1.]:
			rod(Vector3(side*.26,1.48,.026),Vector3(side*.383,1.14,.088),.118,clay,STONE,9)
			rod(Vector3(side*.383,1.14,.088),Vector3(side*.328,.91,.197),.093,clay,STONE,9)
			for j in 3:
				rod(Vector3(0.,1.04+j*.13,.17),Vector3(side*.244,1.03+j*.14,.104),.019,BRONZE,METAL,7)
		if archive!=1:
			rod(Vector3(.39,.47,.139),Vector3(.39,2.45,.139),.038,OAK,WOOD,9)
			rod(Vector3(.39,2.25,.139),Vector3(.39,2.56,.139),.106,IRON,METAL,9,.005)
		if archive==0:rod(Vector3(-.27,1.04,.11),Vector3(-.22,1.43,.13),.034,IVORY,CLOTH,8)
		if archive==1:ashlar(Vector3(.4,.454,.26),Vector3(.157,.092,.132),.029,clay,STONE)
		return finish()
