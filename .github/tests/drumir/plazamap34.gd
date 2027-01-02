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

class Harvest:
	func active()->bool:return false

class Stand extends Expedition:
	var hp:=100.
	var harvest:=Harvest.new()
	var trail:=Trail.new()
	var hero:={"position":Vector3.ZERO}
	var hud
	var effects:=[]
	var sound:
		get:return self
	func play(id:String):effects.append(id)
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
	for child in l.root.get_children():child.free()
	l.sites={"landmark":{"title":"Двор","pos":Vector2.ZERO,"say":"Часы"}}
	l.target=""
	l.region=s.goal()[1]
	var a=s.plaza
	a.decorate(l)
	s.arrive("landmark",l.region,"")
	if i in [224,225,231,233,236,244,245,253,256,261,262,269]:
		check(extra==(i in [225,231,236,245,253,261,269]) and not a.live(s) and not a.here(s),"the object in the square replaces the rubbing")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{i:1})
		a.read_save(cfg)
		s.signal_event("landmark",l.region,"")
		check(not a.stages.has(i) and not s.ready() and not s.witness.history.has(896 if i==224 else 901 if i==225 else 925 if i==231 else 932 if i==233 else 945 if i==236 else 976 if i==244 else 981 if i==245 else 1013 if i==253 else 1024 if i==256 else 1045 if i==261 else 1048 if i==262 else 1077),"no credit for an old rubbing")
		return
	if i in [212,213,217]:
		check(extra==(i!=212) and not a.live(s) and not a.here(s),"use the basin or the woodpile")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{i:1})
		a.read_save(cfg)
		s.signal_event("landmark",l.region,"")
		check(not a.stages.has(i) and not s.ready() and not s.witness.history.has(848 if i==212 else 853 if i==213 else 869),"a rubbing cannot still the water or split wood")
		return
	if i==210:
		check(extra and not a.live(s) and not a.here(s),"use tags or recognise a silhouette")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{210:1})
		a.read_save(cfg)
		s.signal_event("landmark",19,"")
		check(not a.stages.has(i) and not s.ready() and not s.witness.history.has(841),"old rubbing cannot identify a runner")
		return
	if i==207:
		check(extra and not a.live(s) and not a.here(s),"use the spire or quills")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{207:1})
		a.read_save(cfg)
		s.signal_event("landmark",30,"")
		check(not a.stages.has(i) and not s.ready() and not s.witness.history.has(829),"old rubbing cannot signal the seventh wing")
		return
	if i==203:
		check(extra and not a.live(s) and not a.here(s),"use the cord or drum instead of rubbing")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{203:1})
		a.read_save(cfg)
		check(not a.stages.has(i),"old scratches give no stride")
		s.signal_event("landmark",7,"")
		check(not s.ready() and not s.witness.history.has(813),"measure the stride in person")
		return
	if i==198:
		check(not extra and not a.live(s) and not a.here(s),"take control of the crossroads")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{198:1})
		a.read_save(cfg)
		check(not a.stages.has(i),"old rubbing cannot release a cart")
		s.signal_event("landmark",25,"")
		check(not s.ready() and not s.witness.history.has(792),"read sign before directing traffic")
		return
	if i==192:
		check(extra and not a.live(s) and not a.here(s),"inspect the thirteenth statue in person")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{192:1})
		a.read_save(cfg)
		check(not a.stages.has(i),"an old swipe cannot reveal Stas")
		s.signal_event("landmark",35,"")
		check(not s.ready() and not s.witness.history.has(769),"the pedestal is not the footprint")
		return
	if i in [183,185]:
		var job=s.witness.Cart183 if i==183 else s.witness.Refuge185
		var mark:int=732 if i==183 else 741
		check(extra==(i==185) and not a.live(s) and not a.here(s),"new plaza jobs use the actual wagon and shelter")
		var cfg:=ConfigFile.new()
		cfg.set_value("saga","rubbing34",{183:2,185:4})
		a.read_save(cfg)
		check(not a.stages.has(i),"old plaza swipes cannot solve the new job")
		l.sites["exit"]={"pos":Vector2(0.,7.)}
		l.sites["castle"]={"pos":Vector2(-4.,-4.)}
		l.sites["market"]={"pos":Vector2(4.,-4.)}
		job.install(l)
		s.signal_event("landmark",31,"")
		check(not s.ready() and not s.witness.history.has(mark) and job.route(l) in l.sites and l.sites.has_all(job.SITES.slice(0,3) if i==183 else job.SITES.slice(3)),"no credit on arrival")
		return
	if i==179:
		var call=s.witness.Call179
		check(extra and not a.here(s) and l.sites.has_all(call.SITES),"find claw marks on the quay")
		g.hero.position=Vector3.ZERO
		check(call.listen(l) and call.stage(s,717)==1 and not s.ready(),"token is not a completed trace")
		var post:String=call.SITES[2]
		var point:Vector2=l.sites[post].pos
		g.hero.position=Vector3(point.x,0.,point.y)
		for j in call.notch(s):
			call.use(l,post)
			check(not s.ready(),"read tide notches before returning to the jetty")
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK,"measure saved")
		s.witness.read_save(cfg)
		check(call.stage(s,717)==1+call.notch(s) and not call.listen(l),"cannot return a token from the gauge")
		g.hero.position=Vector3.ZERO
		check(call.listen(l) and s.ready() and s.witness.history.get(717)==[21,"city",1],"dangerous water level recorded at the monument")
		return
	if i==174:
		var star=s.witness.Star174
		check(not extra and not a.here(s) and l.sites.has_all(star.SITES),"use the two lines of sight at the quay")
		g.hero.position=Vector3.ZERO
		check(star.listen(l) and not s.ready(),"the map alone cannot locate the flare")
		for step in [1,1,0]:
			var key:String=star.SITES[step]
			var point:Vector2=l.sites[key].pos
			g.hero.position=Vector3(point.x,0.,point.y)
			star.use(l,key)
			check(star.stage(s)==(2 if step else 3) and not s.ready(),"one bearing from each instrument")
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK,"save both bearings")
		s.witness.read_save(cfg)
		check(star.stage(s)==3 and not star.listen(l),"cannot report from the tower")
		g.hero.position=Vector3.ZERO
		check(star.listen(l) and s.ready() and s.witness.history.get(696)==[21,"city",0],"locate the raft on the map")
		check(not star.stage(s) and l.sites.landmark.say==star.AFTER[0],"map shows the rescue point")
		return
	if i==170:
		var salt=s.witness.Strand170
		check(extra and not a.here(s) and l.sites.has_all(salt.SITES),"salt mark uses the shelter and wreck")
		for j in 3:a.step(s,str(a.direction(i,j)))
		check(not a.stages.has(i) and not s.ready(),"legacy swipes cannot settle the registry")
		g.hero.position=Vector3.ZERO
		check(salt.listen(l) and not s.ready(),"no proof at the sign alone")
		for step in [0,1,1]:
			var key:String=salt.SITES[step]
			var point:Vector2=l.sites[key].pos
			g.hero.position=Vector3(point.x,0.,point.y)
			salt.use(l,key)
			check(not s.ready(),"match the tag before reporting")
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK,"save the matched token")
		s.witness.read_save(cfg)
		check(salt.stage(s)==salt.aligned(s) and not salt.listen(l),"the mark is still out of reach")
		g.hero.position=Vector3.ZERO
		check(salt.listen(l) and s.ready() and s.witness.history.get(681)==[7,"city",0],"publish the names at the sign")
		check(not salt.stage(s) and l.sites.landmark.say==salt.AFTER[0],"returning to the square shows the names")
		return
	if i==166:
		var choir=s.witness.Choir166
		check(not a.here(s) and not s.ready() and l.sites.has_all(choir.SITES),"the plate requires an answer from the square")
		var legacy:=ConfigFile.new()
		legacy.set_value("saga","rubbing34",{166:2,170:1,174:1,179:1})
		a.read_save(legacy)
		check(a.stages.is_empty() and not choir.stage(s),"an old beat cannot stand in for an echo")
		for j in a.limit(i):a.step(s,a.beats(i)[j])
		check(not a.stages.has(i) and not s.ready(),"old rhythm buttons cannot rescue the scouts")
		var drum:String=choir.SITES[0]
		g.effects.clear()
		choir.use(l,drum)
		check(not choir.stage(s) and g.effects.is_empty() and choir.listen(l) and not s.ready(),"no distant drum or silent plate credit")
		var p:Vector2=l.sites[drum].pos
		g.hero.position=Vector3(p.x,0.,p.y)
		choir.use(l,drum)
		check(choir.stage(s)==choir.DRUM and g.effects==["heavy"] and not choir.listen(l),"an echo starts at the drum, away from the plate")
		choir.tick(l,choir.DRUM*.1)
		g.hero.position=Vector3.ZERO
		check(choir.listen(l) and not s.ready() and not s.witness.history.has(664),"expired echo cannot rescue the scouts")
		g.hero.position=Vector3(p.x,0.,p.y)
		choir.use(l,drum)
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK,"save the second echo")
		s.witness.read_save(cfg)
		check(choir.stage(s)==choir.DRUM and not s.ready(),"reload before reaching the plate")
		g.hero.position=Vector3.ZERO
		check(choir.listen(l) and s.ready() and s.encounter()[0]=="read" and s.witness.history.get(664)==[16,"city",0],"answer at the plate before the echo fades")
		check(not choir.stage(s) and l.sites.landmark.title==a.CASES[i][1] and l.sites.landmark.say==choir.AFTER[0],"the plate remembers the rescue")
		return
	if i==155:
		check(not a.here(s) and not s.ready(),"no legacy court quiz by the die")
		var wire=s.witness.Copper
		check(wire.begin(l) and wire.stage(s)==1 and l.sites.has_all(wire.SITES),"die opens the square")
		for post in [0,2,1]:
			var k:String=wire.SITES[post]
			var p:Vector2=l.sites[k].pos
			var previous:int=wire.stage(s)
			g.hero.position=Vector3(25,0,25)
			wire.use(l,k)
			check(not s.ready() and wire.stage(s)==previous,"no remote order")
			g.hero.position=Vector3(p.x,0.,p.y)
			wire.use(l,k)
		check(s.ready() and s.tracing and s.witness.history.get(621)==[3,"city",0],"wire clamped in the district")
		a.decorate(l)
		check(l.sites.landmark.say==wire.AFTER[0],"portico remembers the physical outcome")
		g.hero.position=Vector3.ZERO
		return
	if i==152:
		check(not a.here(s) and not s.ready(),"no legacy court quiz by the model")
		var ring=s.witness.Ring
		check(ring.begin(l) and ring.stage(s)==1 and l.sites.has_all(ring.SITES),"model opens the square")
		for post in [1,2,1]:
			var k:String=ring.SITES[post]
			var p:Vector2=l.sites[k].pos
			var previous:int=ring.stage(s)
			g.hero.position=Vector3(25,0,25)
			ring.use(l,k)
			check(not s.ready() and ring.stage(s)==previous,"no remote order")
			g.hero.position=Vector3(p.x,0.,p.y)
			ring.use(l,k)
		check(s.ready() and s.encounter()[0]=="read" and s.witness.history.get(608)==[2,"city",1],"defence completed in the district")
		g.hero.position=Vector3.ZERO
		return
	check(a.here(s) and not s.ready(),"arriving is not enough")
	if i==80 and extra:
		var marble=s.witness.Palms80
		await tap("plaza_cool",true)
		check(not s.ready(),"water without mould")
		for key in marble.TOOLS:
			check(l.sites.has(key),"tool on square "+key)
			if not l.sites.has(key):return
			var at:Vector2=l.sites[key].pos
			g.hero.position=Vector3(at.x,0.,at.y)
			marble.use(l,key)
		check(marble.tools(s)==3,"both materials")
		a.step(s,"imprint")
		check(marble.tools(s)==3,"no remote imprint")
		g.hero.position=Vector3.ZERO
		await tap("plaza_imprint",true)
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK,"save after imprint")
		s.witness.read_save(cfg)
		check(marble.tools(s)==7 and not s.ready(),"loaded imprint")
		await tap("plaza_cool",true)
		check(s.ready() and marble.tools(s)==0,"freed the fragment")
		return
	var bespoke:={
		[81,false]:[a.Formation81,"set"], [86,false]:[a.Clay86,"mark"],
		[87,false]:[a.Portico87,"rank"], [93,false]:[s.witness.Garden93,"garden"],
		[89,true]:[s.witness.Heart89,"line"], [100,true]:[s.witness.Arch100,"arch"],
		[102,false]:[a.Gates102,"drain"], [103,true]:[a.Border103,"border"],
		[114,true]:[s.witness.Breach114,"cord"],
		[150,true]:[s.witness.Yesterday,"rewind150"],
		[136,false]:[s.witness.Edge,"kneel136"],
		[127,true]:[s.witness.Shadow127,"shelter127"],
		[132,true]:[s.witness.Hearth132,"hail132"]
	}
	if bespoke.has([i,extra]):
		var route=bespoke[[i,extra]][0]
		var action:String=bespoke[[i,extra]][1]
		var needles:Array
		var saved:int
		match i:
			89:
				needles=route.CLOTH_SITES
				saved=route.CLOTH_KEY
			100:
				needles=route.VIEWS
				saved=route.REFLECTION
			114:
				needles=route.MARKS
				saved=route.ASH
			127:
				needles=route.POSTS
				saved=route.KEY
			132:
				needles=route.STANDS
				saved=route.COAL
			_:
				needles=route.SITES
				saved=route.KEY
		await tap("plaza_"+action,true)
		check(not s.ready(),"incomplete evidence")
		for key in needles:
			check(l.sites.has(key),"physical clue "+key)
			if not l.sites.has(key):return
			var at:Vector2=l.sites[key].pos
			g.hero.position=Vector3(at.x,0.,at.y)
			if i==89:route.read_cloth(l,key)
			elif i in [100,114]:route.look(l,key)
			elif i==132:route.observe(l,key)
			else:route.use(l,key)
		var cfg:=ConfigFile.new()
		check(cfg.parse(g.logbook)==OK and s.witness.progress.get(saved)==3,"both clues saved")
		s.witness.read_save(cfg)
		check(s.witness.progress.get(saved)==3,"restore clues")
		if i==86:
			check(not s.ready() and route.prepared(s)==-1,"samples need a physical test")
			var press86:Vector2=l.sites[route.SITES[1]].pos
			var page86:String=g.page
			g.page=""
			for stroke in 2:
				for offset86 in range(-6,7):
					g.hero.position=Vector3(press86.x,0.,press86.y+.1*offset86)
					route.tick_local(l,.016)
			route.use(l,route.SITES[1])
			g.page=page86
			check(route.prepared(s)==1,"worked the press")
		a.step(s,action)
		check(not s.ready(),"out of reach")
		g.hero.position=Vector3.ZERO
		await tap("plaza_"+action,true)
		check(s.ready() and (i==100 or not g.trail.speech.heard.is_empty()),"resolved at the physical station")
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
