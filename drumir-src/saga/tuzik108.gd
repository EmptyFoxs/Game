extends RefCounted

const ID:=108
const REGION:=30
const KEY:=432
const LATCH:=217
const SITES:=["tuzik108_stretcher","tuzik108_marker"]
const BUTTONS:=["Провести лекарей","Передать сигнал"]
const RETURNS:=["Носилки лекарей","Сигнальная планка «Кимхэ»"]
const AFTER:=[
	"Тузик вывел лекарей из строя к проходу у стены. На месте остались сложенные носилки.",
	"Тузик отвёл щиты от сигнала. У стены оставлена планка с отметкой «Кимхэ»."
]
const FIT:=[
	"За щитами слышно дыхание раненого. Прикрой край лаза мягкой подкладкой.",
	"За щитами слышен общий сигнал. Подопрись нижней скобой и отведи тягу вдоль стены."
]

static func active(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.receipt and not s.ready()

static func side(s)->int:
	return s.witness.history.get(s.witness.Pact107.KEY,[REGION,"castle",0])[2]

static func available(b,key:String)->bool:
	var s=b.g.saga
	return b.region==REGION and not b.defending and active(s) and b.g.locals.sites.has(key) and not s.witness.progress.has(KEY)

static func deploy(b):
	var l=b.g.locals
	var s=b.g.saga
	if b.region!=REGION or b.defending or not active(s):return
	s.witness.progress.erase(KEY)
	var taken:Array[Vector2]=[]
	for i in SITES.size():
		var at:Vector2=b.hero_pos()+Vector2(-4.5+9.*i,.7)
		if not l.valid(at,.52) or l.nav.plan(l.data.start,at).is_empty():
			at=s.witness.Palms80.place(l,b.hero_pos(),i*2,taken,SITES)
		taken.append(at)
		show(l,i,at,b.fort.material,false)

static func show(l,i:int,where:Vector2,material:Material,finished:bool):
	var prop:=MeshInstance3D.new()
	prop.name=SITES[i]
	prop.mesh=Art.new().signal_prop(i,finished)
	prop.material_override=material
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop.position=Vector3(where.x,0.,where.y)
	l.root.add_child(prop)
	l.sites[SITES[i]]={"key":SITES[i],"title":RETURNS[i] if finished else BUTTONS[i],"pos":where,"node":prop}

static func use(b,key:String):
	var i:=SITES.find(key)
	if i<0 or not available(b,key):return
	var s=b.g.saga
	s.witness.progress[KEY]=i+1
	b.g.locals.sites[key].node.mesh=Art.new().signal_prop(i,true)
	var at:Vector2=b.hero_pos()
	if i==0:
		b._ally(at+Vector2(-1.07,.68))
		if side(s)==0:b._ally(at+Vector2(.99,.94))
	else:
		b.ram_wait=0.
		b.gate_hp=maxf(1.,b.gate_hp-b.gate_max*(.20 if side(s)==1 else .11))
		b.fort.hit(b.gate_hp/b.gate_max)
	b.g.note(AFTER[i],5.)
	b.g.save_game()

static func finish(b,won:bool):
	var s=b.g.saga
	if b.region!=REGION or b.defending or not active(s):return
	var picked:int=s.witness.progress.get(KEY,0)-1
	if won and picked in [0,1]:s.witness.history[KEY]=[REGION,"city",picked]
	s.witness.progress.erase(KEY)

static func place(l):
	if l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var i:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	if i<0 or l.sites.has(SITES[i]):return
	var occupied:Array[Vector2]=[]
	var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,1+2*i,occupied,SITES)
	show(l,i,at,l.streets._material._material,true)

static func revisit(l,key:String)->bool:
	var i:=SITES.find(key)
	if l.kind!="city" or i<0:return false
	l.g.note(AFTER[i],6.)
	return true

static func tabs(b,h):
	for i in SITES.size():
		if available(b,SITES[i]):h.button("siege_"+SITES[i],BUTTONS[i],Vector2(h.size.x*.5+240.*(i-.5),204.),219,b.g.locals.near(SITES[i]),54)

static func fit(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"look":a[1]=1
		"pad","prop":
			if a[1]>0:a[1]=2+int(cmd=="prop")
			else:f.notice="Сначала загляни под щиты."
		"pass":
			if a[1]==2+side(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Лаз всё ещё зажат."
		_:return
	f.work[LATCH]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Ниже щитов",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Тузик оставил лаз под сомкнутыми щитами. Передай ему знак, который Андрею удалось закрепить в договоре.",o+Vector2(43,78),575,96)
	r._paragraph(h,FIT[side(s)] if a[1]>0 else "Под щитами ещё не осмотрено.",o+Vector2(43,177),575,79)
	f.btn(h,m,0,3,"look","Осмотреть кромку")
	f.btn(h,m,1,3,"pad","Положить подкладку")
	f.btn(h,m,2,3,"prop","Поставить скобу")
	f.btn(h,m,0,1,"pass","Открыть лаз",365)
	r._fit(h,f.notice,m.x,m.y+427,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func signal_prop(i:int,done:bool)->Mesh:
		rng.seed=1080+i
		if i==0:
			for z:float in [-.26,.26]:
				rod(Vector3(-.67,.20,z),Vector3(.69,.39,z),.046,OAK,WOOD,9)
			box(0.,.327,0.,1.05,.068,.53,Color("6b8879") if done else Color("8b7b63"),CLOTH)
		else:
			ashlar(Vector3(0.,.18,.026),Vector3(.86,.37,.55),.035,STONE_GREY,STONE)
			box(0.,.76,.02,.152,1.11,.13,BEAM,WOOD)
			box(.04,1.07,.104,.73,.36,.078,Color("a38a5f"),WOOD)
			if done:rod(Vector3(-.219,1.19,.163),Vector3(.27,.934,.16),.016,IVORY,CLOTH,7)
		return finish()
