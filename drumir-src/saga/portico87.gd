extends RefCounted

const ID:=87
const KEY:=348
const GRILLE:=175
const BLOCK:="fit34_portico_block"
const WEIGHT:="fit34_portico_weight"
const RIG:=[BLOCK,WEIGHT]
const HAUL:=[
	"Канат на кольце. Заведи свободный конец за поворотный блок у сундука.",
	"Блок держит канат. У входа сними стопор противовеса."
]
const TRACK:="Каменный груз теперь держит засов. Часовой может управлять им у входа. "
const REGION:=3
const SITES:=["portico87_poles","portico87_steps"]
const NAMES:=["Колья под носилки","След у узких ступеней"]
const SEEN:=["Колья можно положить поперёк осыпи. Носилки пройдут вдоль стены.","Белая нить осталась на третьей ступени. Здесь пройдут разведчики."]
const AFTER:=["Носилки под портиком","Белая нить у портика"]
const RETURN:=[
	"Лекари оставили носилки у колонн. Через укреплённый проход донесли раненого из первой армии.",
	"Разведчики отметили цепь ступеней белой нитью. Отметки выводят к храму мимо обвала."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and not s.ready()

static func mark(s)->int:
	return s.witness.history.get(s.witness.Clay86.KEY,[10,"city",0])[2]

static func found(s)->int:return s.witness.progress.get(KEY,0)&3

static func hint(s)->String:
	return "Осмотри колья и ступени. Седой ждёт у портика." if found(s)!=3 else "Сверь оба пути у портика. Решение можно принять после проверки засовов."

static func install(l):
	if not l.active or l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var opened:=live(s)
	var side:int=s.answers[ID] if s.answers.size()>ID else -1
	var taken:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=int(bool(found(s)&(1<<i))) if opened else (2 if side==i else -1)
		var at:=Vector2.ZERO
		if state>=0:
			at=s.witness.Palms80.place(l,l.sites.landmark.pos,i*2+mark(s),taken,SITES)
			taken.append(at)
		if l.sites.has(key):
			if state==l.sites[key].state and at.is_equal_approx(l.sites[key].pos):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		var n:=MeshInstance3D.new()
		n.name=key
		n.mesh=Model.new().site(i,state)
		n.material_override=l.streets._material._material
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position=Vector3(at.x,0.,at.y)
		l.root.add_child(n)
		l.sites[key]={"key":key,"title":AFTER[i] if state==2 else NAMES[i],"node":n,"pos":at,"state":state}

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(RETURN[i],5.)
	elif live(s):
		s.witness.progress[KEY]=found(s)|(1<<i)
		s.plaza.problem=""
		l.g.note(SEEN[i],5.)
		l.g.save_game()
		install(l)
	return true

static func act(p,s,cmd:String):
	if cmd!="rank":return
	if found(s)!=3:
		p.problem="Осмотри оба подхода." if not found(s) else "На плане пока только один подход. Осмотри второй."
		s.g.hud.queue_redraw()
		return
	s.signal_event("landmark",REGION,"")
	p.decorate(s.g.locals)
	s.g.trail.speech.say(s.g.trail,"Пока тихо, проверь засовы под портиком. У остова моста три разных знака.","Седой")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:=found(s)
	r._fit(h,"Сломанный портик",m.x,m.y+40,590,h.GOLD,h.TITLE,31)
	r._paragraph(h,hint(s),o+Vector2(42,74),565,98)
	for i in SITES.size():
		r._paragraph(h,SEEN[i] if state&(1<<i) else NAMES[i]+" · ещё не осмотрено",o+Vector2(42,177+76*i),565,74)
	p.button(h,m,"rank","Нанести на план",0,365,421,state==3)
	r._fit(h,p.problem,m.x,m.y+430,585,h.GOLD,h.BODY,19)

# The first two slots are the old entrance and ring. Hauling is optional
# and independent of both the seal and the eventual beneficiaries.
static func stage(s,a:Array)->int:
	return a[2] if a[1]==2+mark(s) and a[2] in [1,2] else 0

static func clear(f,l):
	for label in RIG:
		if l.target==label:l.stop()
		f.drop(l,label)

static func tools(f,l):
	var n:=stage(l.g.saga,f.bundle(l.g.saga))
	if n==0:
		clear(f,l)
		return
	for label in RIG:
		var block:bool=label==BLOCK
		var title:=("Канат на блоке" if n==2 else "Поворотный блок") if block else "Стопор противовеса"
		if l.sites.has(label):
			var tool:Dictionary=l.sites[label]
			if tool.result!=n:
				tool.result=n
				tool.title=title
				tool.node.mesh=Model.new().rig(block,n==2)
			continue
		var anchor:Vector2=l.sites.chest.pos if block else l.data.start
		f.place(l,label,title,f.position_at(l,anchor),GRILLE,-1,n)

static func haul(f,l,label:String):
	var s=l.g.saga
	var a:Array=f.bundle(s)
	var n:=stage(s,a)
	if not n or not f.access(s,l) or l.danger():return
	if n==1 and label==BLOCK:
		a[2]=2
		f.work[GRILLE]=a
		tools(f,l)
		l.g.save_game()
	elif n==2 and label==WEIGHT:
		f.finish(s,l,a)
		if s.ready():s.open()
		return
	l.g.note(HAUL[a[2]-1],6.)

static func fit(f,s,a:Array,cmd:String):
	var want:=2+mark(s)
	f.notice=""
	if cmd=="line" and a[1]==want:
		if not stage(s,a):a[2]=1
		f.work[GRILLE]=a
		f.where=""
		tools(f,s.g.locals)
		s.g.panel("")
		s.g.note(HAUL[a[2]-1],6.)
		s.g.save_game()
		return
	elif cmd=="brush":
		a[1]=1
	elif cmd.begins_with("key") and a[1]>0:
		a[1]=2+int(cmd.ends_with("1"))
		f.notice="Кольцо ложится в паз." if a[1]==want else "Кольцо ходит свободно. Засов не сдвинется."
	elif cmd=="pull" and a[1]==want:
		a[2]=0
		f.finish(s,s.g.locals,a)
		return
	else:
		f.notice="Засов тяжёлый. Сначала расчисти метки, затем возьмись за нужное кольцо."
	if not stage(s,a):
		a[2]=0
		clear(f,s.g.locals)
	f.work[GRILLE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func fit_draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Под портиком",m.x,m.y+40,591,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Найди кольцо с печатью стража. Тяни сам или веди канат через блок к противовесу. Тогда часовой сможет двигать засов от входа.",p+Vector2(42,75),570,104)
	r._fit(h,("Клеймо гончаров на левом кольце" if mark(s)==0 else "Знак щита на правом кольце") if a[1]>0 else "Кольца скрыты под пылью",m.x,m.y+216,579,h.IVORY,h.BODY,23)
	f.btn(h,m,0,3,"brush","Смахнуть пыль")
	f.btn(h,m,1,3,"key0","Левое кольцо")
	f.btn(h,m,2,3,"key1","Правое кольцо")
	f.btn(h,m,0,2,"pull","Тянуть вручную",360)
	f.btn(h,m,1,2,"line","К канату" if stage(s,a) else "Привязать канат",360)
	r._fit(h,f.notice,m.x,m.y+419,586,h.GOLD,h.BODY,20)

class Model extends "res://craft24/geometry.gd":
	func site(i:int,phase:int)->Mesh:
		rng.seed=871+i
		if i==0:
			for z:float in [-.3,.3]:rod(Vector3(-.72,.274,z),Vector3(.72,.33,z),.056,OAK,WOOD,10)
			for x:float in [-.49,.49]:
				for z:float in [-.239,.239]:box(x,.139,z,.101,.258,.127,BEAM,WOOD)
			if phase>0:box(0.,.345,0.,1.07,.067,.573,Color("6e8a80"),CLOTH)
			if phase==2:flag(.66,1.23,.08,.34,.38,Color("a86d54"))
		else:
			for n in 3:
				ashlar(Vector3((n-1)*.22,.097+.095*n,(n-1)*.23),Vector3(.43,.092+.091*n,.119),.051,Color("888287"),STONE)
			if phase>0:
				for n in 3:rod(Vector3(.11*n,.20+.161*n,.21*n-.3),Vector3(.10+.15*n,.222+.153*n,.22*n-.139),.024,IVORY,CLOTH,6)
			if phase==2:flag(-.67,1.21,.08,.34,.38,Color("716585"))
		return finish()
	func rig(block:bool,ready:bool)->Mesh:
		rng.seed=874
		ashlar(Vector3(0.,.13,0.),Vector3(.57,.14,.39),.052,STONE_GREY,STONE)
		for x:float in [-.41,.41]:
			box(x,.84,0.,.13,1.27,.17,BEAM,WOOD)
		box(0.,1.45,0.,1.13,.14,.22,OAK,WOOD)
		if block:
			rod(Vector3(0.,.99,-.12),Vector3(0.,.99,.14),.30,IRON,METAL,18)
			rod(Vector3(0.,.99,.14),Vector3(0.,.99,.20),.10,BRASS,METAL,12)
			if ready:
				for x:float in [-.31,.31]:
					rod(Vector3(x,.99,.03),Vector3(x,.25,.39),.031,IVORY,CLOTH,8)
					rod(Vector3(x,.99,.03),Vector3(x*.64,1.26,.03),.031,IVORY,CLOTH,8)
				rod(Vector3(-.20,1.26,.03),Vector3(.2,1.26,.03),.031,IVORY,CLOTH,8)
		else:
			rod(Vector3(0.,.91,0.),Vector3(0.,1.51,0.),.045,IVORY,CLOTH,8)
			ashlar(Vector3(0.,.91,0.),Vector3(.282,.30,.23),.057,STONE_GREY,STONE)
			box(0.,.91,0.,.095,.64,.48,IRON,METAL)
			rod(Vector3(-.46,.58,.04),Vector3(.50,.58,.28),.043,BRASS,METAL,9)
			jewel(.50,.58,.28,.084,IVORY if ready else BRONZE,CLOTH)
		return finish()
	func beam(status:int,weighted:=false)->Mesh:
		rng.seed=873
		for x:float in [-.64,.64]:ashlar(Vector3(x,.709,0.),Vector3(.139,.703,.193),.052,STONE_GREY,STONE)
		box(0.,1.042,.07,1.37,.272,.226,BEAM,WOOD)
		if weighted:
			rod(Vector3(0.,1.03,.23),Vector3(0.,.47,.23),.038,IVORY,CLOTH,8)
			ashlar(Vector3(0.,.27,.23),Vector3(.19,.25,.17),.038,STONE_GREY,STONE)
			box(0.,.27,.23,.08,.54,.38,IRON,METAL)
		for i in 2:
			var x:=-.38+.76*i
			stone(Vector3(x,.949,.202),Vector3(.125,.099,.034),BRASS if status!=i else Color("678b7c"),METAL,12,.005)
			jewel(x,.933,.25,.045,IVORY,CLOTH)
		return finish()
