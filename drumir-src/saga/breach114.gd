extends RefCounted

const ID:=114
const FIT:=228
const RECORD:=459 # 458 belongs to the tavern and house alternatives.
const SENSE:=[
	"Сажа легла полосой в сторону западного откоса. Стас просит сверить нижний паз.",
	"На кромке осталась крошка прозрачного стекла. Стас просит проверить верхнее кольцо."
]
const AFTER:=[
	"Нижний паз пуст, а сажа тянется к скобе. Стас отметил на снимке опору у пола.",
	"Верхнее кольцо удержало осколок. Стас зарисовал цепь и отметину на прозрачной створке."
]

const ASH:=457
const MARKS:=["breach114_step","breach114_lintel"]
const LABELS:=["Сажа у края ступени","Ожог на каменной перемычке"]
const SIGN:=[
	"Внизу полоса тянется к выходу. Пепел не сдулся, значит, воздух шёл изнутри.",
	"Сверху разошлись две трещины. Свет видели со стороны двора, но стекло разбилось наружу."
]
const TRACE_AFTER:=[
	"На площади натянута верёвка. Когда пепел осядет, Стас вернётся к безопасному краю.",
	"На перемычке осталась стрелка угломером. Оркус получил точное направление Пробоя."
]

static func side(s)->int:
	return s.witness.history.get(s.witness.Table113.ROOM,[0,"house",0])[2]

static func operate(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"joint":a[1]=1
		"slot","ring":
			if a[1]>0:a[1]=2+int(cmd=="ring")
			else:f.notice="Осмотри срез между засовом и стеной."
		"sketch":
			if a[1]!=2+side(s):f.notice="Здесь Пробой не оставил следа. Сверь кромку."
			else:
				s.witness.history[RECORD]=[0,"dungeon",side(s)]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,AFTER[side(s)],"Стас")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"След Пробоя",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Сравни следы на аварийном затворе. По сорванной петле Стас восстановит направление Пробоя.",o+Vector2(43,77),575,94)
	r._paragraph(h,SENSE[side(s)] if a[1]>0 else "Срез ещё не осмотрен.",o+Vector2(43,180),575,89)
	f.btn(h,m,0,3,"joint","Осмотреть срез",290)
	f.btn(h,m,1,3,"slot","Нижний паз",290)
	f.btn(h,m,2,3,"ring","Верхнее кольцо",290)
	f.btn(h,m,0,1,"sketch","Снять зарисовку",372)
	r._fit(h,f.notice,m.x,m.y+436,582,h.GOLD,h.BODY,18)

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.ready() and not s.receipt

static func seen(s)->int:return s.witness.progress.get(ASH,0)&3

static func place(l):
	if l.kind!="city" or l.region!=0 or not l.sites.has("landmark"):return
	var s=l.g.saga
	var working:=tracing(s)
	var choice:int=s.witness.history.get(ASH,[0,"city",-1])[2]
	var occupied:Array[Vector2]=[]
	for i in 2:
		var key:String=MARKS[i]
		var state:=int(bool(seen(s)&(1<<i))) if working else (2 if i==choice else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			at=old.pos
			if state==old.state:
				occupied.append(at)
				continue
			old.node.free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i+1,occupied,MARKS)
		occupied.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Art.new().ash(i,state)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=l.streets._material._material
		node.position=Vector3(at.x,0.,at.y)
		l.root.add_child(node)
		var title:String=LABELS[i] if state<2 else ["Верёвка у остывшей ступени","Стрелка угломера"][i]
		l.sites[key]={"key":key,"title":title,"node":node,"pos":at,"state":state}

static func look(l,key:String)->bool:
	var i:=MARKS.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:l.g.note(TRACE_AFTER[i],6.)
	elif tracing(s):
		s.witness.progress[ASH]=seen(s)|(1<<i)
		l.g.note(SIGN[i],6.)
		l.g.save_game()
		place(l)
	return true

static func guide(l)->String:
	for key in MARKS:
		if l.sites.has(key) and l.sites[key].state==0:return key
	return "landmark"

static func decide(p,s,cmd:String):
	if cmd not in ["cord","angle"]:return
	if seen(s)!=3:p.problem="Проверь ступень и верхнюю перемычку."
	else:
		var choice:=int(cmd=="angle")
		p.problem=""
		s.witness.history[ASH]=[0,"city",choice]
		s.witness.progress.erase(ASH)
		s.signal_event("landmark",0,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,TRACE_AFTER[choice],"Стас")
	s.g.hud.queue_redraw()

static func draw_ash(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Кольцо ожога",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Два края обуглены по-разному. Можно сразу закрыть опасное место или передать Оркусу направление.",o+Vector2(43,77),575,94)
	for i in 2:r._paragraph(h,SIGN[i] if seen(s)&(1<<i) else LABELS[i]+" · ещё не осмотрено",o+Vector2(43,169+77*i),571,72)
	p.button(h,m,"cord","Оградить проход",-145,374,270,seen(s)==3)
	p.button(h,m,"angle","Отметить направление",145,374,270,seen(s)==3)
	r._fit(h,p.problem,m.x,m.y+435,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func ash(i:int,state:int)->Mesh:
		rng.seed=1145+i
		ashlar(Vector3(0.,.15,0.),Vector3(.69,.17,.41),.045,STONE_GREY,STONE)
		for j in 4:box(-.38+j*.238,.328,.11+.049*j,.115,.012,.21,SOOT,STONE)
		if i==1:
			ashlar(Vector3(-.43,.59,0.),Vector3(.21,.43,.20),.03,STONE_GREY,STONE)
			ashlar(Vector3(-.1,1.01,0.),Vector3(.55,.13,.22),.03,STONE_GREY,STONE)
		if state==2:
			var y:=.42 if i==0 else 1.12
			rod(Vector3(-.40,y,-.13),Vector3(.38,y,.11),.026,Color("a98058") if i==0 else IVORY,WOOD if i==0 else CLOTH,8)
		return finish()

	func gate(mode:int,imprint:bool)->Mesh:
		rng.seed=1142
		ashlar(Vector3(0.,.18,0.),Vector3(.73,.21,.42),.043,STONE_GREY,STONE)
		for x:float in [-.51,.51]:
			ashlar(Vector3(x,.729,0.),Vector3(.13,.64,.14),.027,STONE_GREY,STONE)
		rod(Vector3(-.64,1.41,.05),Vector3(.63,1.38,.037),.084,IRON,METAL,14)
		for j in 4:
			var x:=-.44+.25*j
			rod(Vector3(x,.383,.085),Vector3(x-.17*j/4.,1.32,.057),.045,IRON,METAL,12)
		band(.29,.133,.96,.128,.101,BRASS,METAL,14)
		if imprint:
			var y:=.42 if mode==0 else 1.16
			box(-.19,y,.15,.30,.04,.30,IVORY,CLOTH)
			for i in 3:box(-.22,y+.032,.07+i*.07,.14,.012,.02,SOOT,CLOTH)
		return finish()
