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
const SCENE:="Пластину ковали или обжигали? Осмотри шов и найди осколок. Затем сверяй излом под рельефом Юй-ди."
const SOOT:="Вдавленная кромка осыпалась внутрь. Под налётом сохранились бороздки, как после гончарного круга."
const TEST:="На изломе красная глина. Сверху тонкая плёнка меди. Седой даёт приложить её к шву."
const AFTER:=["Клеймо гончаров у повозки","Щит посольства с глиняной вставкой"]
const WORDS:=[
	"Седой показал шов водоносам. Их гончары обожгли сменную пластину. Уцелевшая старая лежит у повозки.",
	"Расчёт вынул разбитую пластину и вставил сухую. Посольство несёт её знак под своим щитом."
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
			l.sites[REPAIR].node.queue_free()
			l.sites.erase(REPAIR)
		return
	if l.sites.has(REPAIR) and l.sites[REPAIR].archive==archive:return
	if l.sites.has(REPAIR):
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

static func side(s)->int:return s.witness.history.get(s.witness.Rain85.KEY,[REGION,"city",0])[2]
static func ready(s)->int:return s.witness.progress.get(KEY,0)&3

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
		if l.sites.has(key):
			if l.sites[key].state==state:continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,i*2,taken,SITES)
		taken.append(at)
		var item:=MeshInstance3D.new()
		item.name=key
		item.mesh=Art.new().tile(i,state)
		item.material_override=l.streets._material._material
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.position=Vector3(at.x,0.,at.y)
		l.root.add_child(item)
		l.sites[key]={"key":key,"title":AFTER[i] if state==2 else NAMES[i],"pos":at,"node":item,"state":state}

static func use(l,key:String)->bool:
	if key==REPAIR:return repair(l)
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(WORDS[i],5.)
	elif live(s):
		var at:=ready(s)|(1<<i)
		s.witness.progress[KEY]=at
		l.g.note(SOOT if i==0 else TEST,5.)
		l.g.save_game()
		install(l)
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
	if cmd!="mark":return
	if ready(s)!=3:
		p.problem="Сравни шов с настоящим изломом."
		s.g.hud.queue_redraw()
		return
	s.witness.history[KEY]=[REGION,"city",side(s)]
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
	r._paragraph(h,SCENE,at+Vector2(41,74),568,91)
	r._paragraph(h,SOOT if mask&1 else "У панциря ещё можно осмотреть шов.",at+Vector2(41,182),568,78)
	r._paragraph(h,TEST if mask&2 else "Осколок лежит у соседней стены.",at+Vector2(41,260),568,67)
	p.button(h,m,"mark","Приложить осколок",0,363,406,mask==3)
	r._fit(h,p.problem,m.x,m.y+429,585,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func tile(i:int,stage:int)->Mesh:
		rng.seed=860+i
		for x:float in [-.43,.43]:box(x,.34,.05,.138,.68,.39,BEAM,WOOD)
		box(0,.72,.05,1.24,.11,.71,OAK,WOOD)
		var clay:=Color("a4634a")
		if i==0:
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
		if stage==2:flag(.56,1.39,.123,.42,.45,Color("a45f50") if i==0 else Color("547589"))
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
