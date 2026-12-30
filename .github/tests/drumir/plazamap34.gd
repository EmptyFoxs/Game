extends "saga.gd"

# Deliberately staged objectives, real chapter HUD and pointer events.
# clock34 is the independent walking route for the sundial and the cellar.
class Speech:
	var heard:=""
	func say(_trail,message:String,_speaker:String):heard=message

class Trail:
	var speech:=Speech.new()
	func ending()->int:return -1
	func choice(_chapter:int)->int:return -1

class Stand extends Expedition:
	var trail:=Trail.new()
	var hero:={"position":Vector3.ZERO}
	var hud
	func xz(p:Vector3)->Vector2:return Vector2(p.x,p.z)

class Stone:
	var _material:={"_material":null}

var swipes:=0
func swipe(key:int,undo:bool):
	await draw_frame()
	var at:Vector2=s.plaza.track_area.get_center()
	var motion:Vector2=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][key]*67.
	var down:=InputEventScreenTouch.new()
	down.index=7
	down.pressed=true
	down.position=at
	h._input(down)
	var event:=InputEventScreenDrag.new()
	event.index=7
	event.position=at+motion
	h._input(event)
	check(s.plaza.pointer==7 and s.plaza.rubbing and s.plaza.working==s.current(),"plaza owns track touch, including 066 scales fallback")
	down.pressed=false
	down.position=event.position
	down.canceled=undo
	h._input(down)
	swipes+=1
	check(s.plaza.pointer==-20 and not s.plaza.rubbing,"release")

func trial(i:int,extra:bool):
	s.fresh()
	for j in i:s.answers.append(0 if s.scene(j)[0]=="vow" else -1)
	s._prepare()
	s.active=true
	s.view="chapter"
	s.tracing=extra
	var l=g.locals
	l.region=s.goal()[1]
	var a=s.plaza
	a.decorate(l)
	s.arrive("landmark",l.region,"")
	check(a.here(s) and not s.ready(),"arriving is not enough")
	var bespoke:={81:[a.Formation81,"set"],86:[a.Clay86,"mark"],87:[a.Portico87,"rank"],93:[s.witness.Garden93,"garden"]}
	if (not extra and bespoke.has(i)) or (extra and i==89):
		var cloth:=extra and i==89
		var route=s.witness.Heart89 if cloth else bespoke[i][0]
		var action:String="line" if cloth else bespoke[i][1]
		var needles:Array=route.CLOTH_SITES if cloth else route.SITES
		var saved:int=route.CLOTH_KEY if cloth else route.KEY
		await tap("plaza_"+action,true)
		check(not s.ready(),"incomplete evidence")
		for key in needles:
			check(l.sites.has(key),"physical clue "+key)
			if not l.sites.has(key):return
			var at:Vector2=l.sites[key].pos
			g.hero.position=Vector3(at.x,0.,at.y)
			if cloth:route.read_cloth(l,key)
			else:route.use(l,key)
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK and s.witness.progress.get(saved)==3,"both clues saved")
		s.witness.read_save(cfg)
		check(s.witness.progress.get(saved)==3,"restore clues")
		a.step(s,action)
		check(not s.ready(),"out of reach")
		g.hero.position=Vector3.ZERO
		await tap("plaza_"+action,true)
		check(s.ready() and not g.trail.speech.heard.is_empty(),"resolved with spoken reply")
		g.trail.speech.heard=""
		return
	var inputs:=[]
	var mode:int=a.CASES[i][0]
	match mode:
		a.HOURS:
			inputs=["mark"]
			for j in a.hour(i):inputs.append("sun")
			for j in (2*a.hour(i))%12:inputs.append("hand")
			inputs.append("mark")
		a.BEAT:
			for j in a.limit(i):inputs.append(a.beats(i)[j])
		a.HAND:
			for j in 3:inputs.append(str((i+j+1)%3))
		a.TRACK:
			for j in 3:inputs.append(a.direction(i,j))
			await swipe(inputs[0],true)
			check(not a.stages.has(i),"cancel gesture")
		a.ORDER:
			check(a.LISTS.has(i),"order in registry")
			for j in 3:inputs.append(str((j+i%2+1)%3))
		a.PRINT,a.MIRROR:
			inputs=["set","reflect"]
			for j in (a.offset(i)+1)%8:inputs.append("turn")
			inputs.append("set")
		a.COURT:inputs=[str(i%3),"rank",str(i%3)]
	g.hero.position.x=5.
	a.step(s,str(inputs[0]))
	check(not a.stages.has(i),"out of reach")
	g.hero.position.x=0.
	for j in inputs.size():
		if not s.plaza.here(s):
			check(false,"early")
			return
		if mode==a.TRACK:await swipe(inputs[j],false)
		else:await tap("plaza_"+inputs[j],true)
		if j==0:
			var state:Dictionary=a.stages.duplicate()
			var cfg:=ConfigFile.new()
			check(cfg.parse(g.logbook)==OK and state.has(i),"save")
			a.read_save(cfg)
			check(a.stages==state,"restore")
	check(s.ready() and not a.stages.has(i),"resolved")

func begin():
	root.disable_3d=true
	g=Stand.new()
	h=TouchPanel.new()
	h.game=g
	g.hud=h
	s=g.saga
	s.open()
	root.add_child(h)
	h.size=Vector2(1280,720)
	var l=g.locals
	l.active=true
	l.kind="city"
	l.nav.bounds=Rect2(-10,-10,20,20)
	l.data={"start":Vector2(0.,4.)}
	l.streets=Stone.new()
	l.sites={"landmark":{"title":"Двор","pos":Vector2.ZERO,"say":"Часы"}}
	l.root=Node3D.new()
	root.add_child(l.root)
	var total:=0
	var styles:={}
	for i in range(19,s.TOTAL):
		for extra in [true,false]:
			if (s.trace_goal(i) if extra else BOOK.CHAPTERS[i][3])[0]!="landmark":continue
			check(s.plaza.CASES.has(i),"missing "+str(i))
			if not s.plaza.CASES.has(i):continue
			await trial(i,extra)
			styles[s.plaza.CASES[i][0]]=true
			total+=1
	check(total==s.plaza.CASES.size() and styles.size()==8,"registry")
	print("PLAZAMAP34 ",total," objectives ",styles.size()," methods ",checks," checks ",taps," taps ",swipes," swipes ",failures," failures")
	quit(int(failures!=0))
