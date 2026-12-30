extends RefCounted

const ID:=136
const REGION:=12
const KEY:=544
const RACK:=545
const SITES:=["edge136_leather","edge136_wax"]
const LABELS:=["Пустые ножны Кремня","Воск у коленопреклонной скамьи"]
const CLUES:=[
	"Петля на ножнах лопнула. Можно перевязать её и провести Кремня как посла.",
	"Тонкий порез на воске со стороны колен. Кремень обратил лезвие к себе и просит службы."
]
const AFTER:=[
	"Кремень преклонил колено. «Дозволь мне пойти первым. Руату ждут в засаде».",
	"Кремень застегнул перевязь. «Тогда говорю от имени клана. Наши видели стрелков на дороге Руаты»."
]
const RETURN:=[
	"На стойке две пустые петли. Бывшие пленники сами отнесли мечи за черту Круга.",
	"На седьмых ножнах нашли шёлк Руаты. Часовой поклялся, что получил их уже с нитью."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.ready() and not s.receipt

static func found(s)->int:
	return s.witness.progress.get(KEY,0)&3

static func place(l):
	if not l.active or l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var result:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var working:=live(s)
	var positions:Array[Vector2]=[]
	for i in SITES.size():
		var key:=String(SITES[i])
		var status:=-1 if not working and result!=1-i else (2 if not working else int(bool(found(s)&(1<<i))))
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
		if not point.is_finite():point=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i+1,positions,SITES)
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
	var i:=SITES.find(key)
	if i<0:return
	if l.sites[key].stage==2:l.g.note(AFTER[1-i],5.)
	elif live(s):
		s.witness.progress[KEY]=found(s)|(1<<i)
		l.g.note(CLUES[i],5.)
		l.g.save_game()
		place(l)

static func act(p,s,cmd:String):
	if cmd not in ["kneel136","envoy136"]:return
	var choice:=int(cmd=="envoy136")
	# Each station enables a different answer. The player may visit both.
	if not (found(s)&(2-choice)):
		p.problem="Проверь порез у скамьи." if not choice else "Поищи ножны на площади."
	else:
		s.witness.history[KEY]=[REGION,"city",choice]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,AFTER[choice],"Кремень")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Меч у колен",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"В Круг нельзя внести голый клинок. Ты можешь принять клятву за чертой или впустить посла.",o+Vector2(43,71),575,81)
	for i in 2:
		r._paragraph(h,CLUES[i] if found(s)&(1<<i) else "На площади · "+LABELS[i],o+Vector2(43,163+74*i),575,73)
	p.button(h,m,"kneel136","Принять клятву",-145,373,271,bool(found(s)&2))
	p.button(h,m,"envoy136","Зашить петлю",145,373,271,bool(found(s)&1))
	r._fit(h,p.problem,m.x,m.y+440,575,h.GOLD,h.BODY,18)

# Seven notches on the rack. Paired scabbards obscure a short knife.
# Separate the pair before hanging them, without crossing the ritual line.
static func work(w,s,cmd:String):
	var n:int=w.progress.get(RACK,0)
	w.notice=""
	match cmd:
		"hang136":
			if n<2:n+=1
			elif n==2:w.notice="Две рукояти стучат друг о друга. Остановись."
			elif n==3:n=4
			else:w.notice="Все петли заняты."
		"untie136":
			if n==2:n=3
			else:w.notice="На этой перевязи один клинок."
		"admit136":
			if n==4:
				w.Night.close(w,s,0)
				return
			w.notice="У черты ещё слышен звон стали."
		_:return
	w.progress[RACK]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func rack(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var n:int=w.progress.get(RACK,0)
	r._fit(h,"Семь петель Круга",m.x,m.y+42,570,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Глава клана оставил меч. Обезоружь пятерых. Если кто-то принёс два клинка на одной перевязи, раздели их.",o+Vector2(46,77),566,107)
	r._fit(h,["1 из 7 · двое у входа","3 из 7 · ещё двое","5 из 7 · скрестились рукояти","6 из 7 · под ножнами нож","7 из 7 · проход свободен"][n],m.x,m.y+213,566,h.IVORY,h.TITLE,23)
	w.button(h,m,"hang136","На стойку",-145,274,274)
	w.button(h,m,"untie136","Развязать",145,274,274)
	w.button(h,m,"admit136","Впустить в Круг",0,358,470)
	r._fit(h,w.notice,m.x,m.y+432,585,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func marker(side:int,stage:int)->Mesh:
		rng.seed=1360+side
		box(0,.34,0,1.04,.14,.52,OAK,WOOD)
		for x in [-.4,.4]:box(x,.15,0,.14,.3,.39,BEAM,WOOD)
		box(0,.44,0,.89,.055,.21,IVORY if side else SOOT,STONE if side else WOOD)
		if side:box(0,.48,.074,.69,.017,.02,ROSE,CLOTH)
		else:box(.27,.48,0,.06,.035,.24,BRASS,METAL)
		if stage==2:
			rod(Vector3(-.4,.54,0),Vector3(.34,.54,0),.051,IRON if not side else BEAM,METAL,7)
			box(.33,.54,0,.06,.05,.43,BRASS,METAL)
		return finish()

	func stand(outcome:int)->Mesh:
		rng.seed=1367
		for x in [-.55,.55]:
			box(x,.55,0,.08,1.1,.1,OAK,WOOD)
			box(x,.07,0,.12,.1,.54,BEAM,WOOD)
		box(0,.91,0,1.22,.11,.12,OAK,WOOD)
		for j in 7:
			var x:float=(j-3)*.15
			band(x,.1,.94,.046,.09,BRASS,METAL,8)
			if j==0 or (outcome>=0 and (outcome==1 or j<5)):
				box(x,.62,.16,.075,.78,.075,SOOT,WOOD)
				box(x,.97,.16,.135,.05,.085,BRASS,METAL)
				if outcome==1 and j==6:box(x,1.03,.16,.1,.08,.1,ROSE,CLOTH)
		return finish()
