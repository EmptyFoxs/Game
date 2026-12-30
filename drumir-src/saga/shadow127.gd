extends RefCounted

const ID:=127
const REGION:=31
const KEY:=509
const POSTS:=["shadow127_step","shadow127_edge"]
const LABELS:=["След у нижней ступени","Край тени под навесом"]
const CLUES:=[
	"Лаит наступил на угольную крошку. Тень Тавора ещё полшага держится на прежнем месте.",
	"У навеса тень вытянулась после того, как Тавор уже выпрямился. Отсюда это увидят и часовые."
]
const AFTER:=[
	"Лаит прошёл под навесом. Тавор не увидел, как он повторил отставший шаг.",
	"Часовые сверили походку обоих. Лишняя тень выдала того, кто пришёл раньше Лаита."
]
static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.ready() and not s.receipt

static func found(s)->int:
	return s.witness.progress.get(KEY,0)&3

static func place(l):
	if not l.active or l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var result:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var working:=live(s)
	var positions:Array[Vector2]=[]
	for i in POSTS.size():
		var key:=String(POSTS[i])
		var status:=-1 if not working and result!=i else (2 if not working else int(bool(found(s)&(1<<i))))
		var point:=Vector2.INF
		if l.sites.has(key):
			point=l.sites[key].pos
			if l.sites[key].stage==status:
				positions.append(point)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if status<0:continue
		if not point.is_finite():point=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i+1,positions,POSTS)
		positions.append(point)
		var model:=MeshInstance3D.new()
		model.name=key
		model.mesh=Art.new().marker(i,status)
		model.material_override=l.streets._material._material
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.position=Vector3(point.x,0.,point.y)
		l.root.add_child(model)
		l.sites[key]={"key":key,"title":LABELS[i],"pos":point,"node":model,"stage":status}

static func use(l,key:String):
	if not l.near(key):return
	var s=l.g.saga
	var i:=POSTS.find(key)
	if i<0:return
	if l.sites[key].stage==2:l.g.note(AFTER[i],5.)
	elif live(s):
		s.witness.progress[KEY]=found(s)|(1<<i)
		l.g.note(CLUES[i],5.)
		l.g.save_game()
		place(l)

static func act(p,s,cmd:String):
	if cmd not in ["shelter127","meeting127"]:return
	if found(s)!=3:p.problem="Сначала проверь ступень и край тени."
	else:
		var choice:=int(cmd=="meeting127")
		s.witness.history[KEY]=[REGION,"city",choice]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,AFTER[choice],"Лаит")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Чужая тень",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Сравни прежнее положение ног и край тени. Тогда реши, вывести Лаита под навесом или позвать часовых.",o+Vector2(43,71),575,81)
	for i in 2:
		r._paragraph(h,CLUES[i] if found(s)&(1<<i) else LABELS[i]+" ещё не осмотрен.",o+Vector2(43,163+69*i),575,67)
	p.button(h,m,"shelter127","Провести под навесом",-145,385,271,found(s)==3)
	p.button(h,m,"meeting127","Позвать часовых",145,385,271,found(s)==3)
	r._fit(h,p.problem,m.x,m.y+446,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func marker(side:int,stage:int)->Mesh:
		rng.seed=1270+side
		ashlar(Vector3(0.,.12,0.),Vector3(.65,.17,.43),.056,STONE_GREY,STONE)
		for i in 4:
			var x:=-.37+.22*i
			rod(Vector3(x,.145,-.11),Vector3(x+.11,.154,.22),.028,SOOT if stage==0 else IVORY,STONE,7)
		if side:
			for x:float in [-.47,.47]:box(x,.51,-.24,.084,.81,.104,OAK,WOOD)
			box(0.,.94,-.16,1.17,.068,.49,Color("754738"),CLOTH)
		if stage==2:band(.28,.15,.23,.084,.081,BRASS,METAL,9)
		return finish()
