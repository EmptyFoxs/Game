extends SceneTree

# A preflight of props and actions. Unlike chain34 this intentionally
# supplies the local position and old floor receipts to exercise all books.
const Saga=preload("res://saga/saga.gd")
const Loc=preload("res://journey/locations.gd")
const Fit=preload("res://saga/fittings34.gd")
const Plan=preload("res://delves/strata.gd")
const Halls=preload("res://delves/hollows.gd")
const Chamber=preload("res://delves/chamber.gd")

class Speech:
	func say(_trail,_words:String,_speaker:String):pass

class Trail:
	var speech:=Speech.new()

class Sound:
	func play(_cue:String):pass

class Game:
	func ring(_pos,_r,_color,_t):pass
	var sound:=Sound.new()
	var castbook=preload("res://portraits/cast.gd").new()
	var hp:=150.
	var trail:=Trail.new()
	var saga=Saga.new()
	var page:="saga"
	var notice:=""
	var locals=Loc.new()
	var hero:={"position":Vector3.ZERO}
	var foes:=[]
	var hud:=Control.new()
	var wild:
		get:return self
	func xz(p:Vector3)->Vector2:return Vector2(p.x,p.z)
	func panel(menu:String):page=menu
	func save_game():pass
	func note(text:String,_duration:=2.1):notice=text

var failed:=[]
var g=Game.new()
var s=g.saga
var l=g.locals
var f=s.fittings
var profiles:={}
var tried:=0
var plans:=0
var nearest:=INF
var farthest:=0
var finished:=0
var rescues:=0
var peals:=0
var tags180:=0
var passes184:=0
var hounds187:=0
var chains189:=0
var slopes198:=0
var locks201:=0
var souls206:=0
var coals208:=0
var vessels214:=0
var eyes215:=0
var picks216:=0
var tickets219:=0
var doors222:=0
var deals224:=0
var samples227:=0
var vents227:=0
var tributes228:=0
var drives229:=0
var slabs230:=0
var pencils230:=0
var sparks252:=0
var pendulums253:=0
var braces255:=0
var plumbs255:=0
var shafts264:=0
var nets266:=0
var nuts267:=0
var gates259:=0
var slots259:=0
var catches243:=0
var jewels246:=0
var wheels248:=0
var channels249:=0
var roots250:=0
var cages240:=0
var bolts239:=0
var clocks233:=0
var reserve237:=0
var crystals194:=0
var styles:={}
var markers:=0
func verify(condition:bool,note:String):
	if not condition:failed.append([s.current(),s.tracing,note])

func actions()->Array:
	match f.key(s):
		Fit.Ratchet131.FIT:return ["listen131"]+Fit.Ratchet131.PATTERNS[Fit.Ratchet131.side(s)]
		Fit.Echo130.FIT:return ["clock130","beat130","signal130"]
		Fit.Wax149.FIT:return ["warm149","warm149","rise149","rise149","freeze149"]
		Fit.Pass143.FIT:return ["turn143","leaf143","press143"]
		Fit.Nest.FIT:return ["west142","drain142","hand142","seal142"]
		Fit.Loom.FIT:return ["out140","out140","release140"]
		Fit.Quiver.FIT:return ["left137","right137","left137","paper137"]
		Fit.Vein128.FIT:return ["vein128_find","vein128_brace"]
		Fit.Dome126.FIT:return ["test126","aid126"]
		Fit.Wall124.FIT:return ["look_lens","road"]
		Fit.Cask123.FIT:return ["look"]+Fit.Cask123.ORDER
		Fit.Ink122.FIT:return ["stroke","wax","gray"]
		Fit.Exit117.FIT:return ["lean","chain" if Fit.Exit117.side(s) else "shore","open"]
		Fit.Seal116.CASE:return ["seam","far" if Fit.Seal116.hinge(s) else "near","lift"]
		Fit.Photo115.LOCK:return ["edge","outer" if Fit.Photo115.orientation(s) else "inner","press"]
		Fit.Breach114.FIT:return ["joint","ring" if Fit.Breach114.side(s) else "slot","sketch"]
		Fit.Tuzik108.LATCH:return ["look","prop" if Fit.Tuzik108.side(s) else "pad","pass"]
		Fit.Nerve106.MASK:return ["inspect","pleat" if Fit.Nerve106.trace_hand(s) else "strap","seat"]
		Fit.Pipes104.CORE:return ["listen","upper" if Fit.Pipes104.side(s) else "lower","seal"]
		Fit.Gates102.VALVE:return ["inspect","wall" if Fit.Gates102.choice(s) else "drain","open"]
		Fit.Scouts101.CORE,Fit.Scouts101.BELLS:return ["inspect","low","free"]
		Fit.Walls97.PLATE:return ["warm","house","engrave"]
		Fit.Orcus95.LATCH:return ["trace","latch" if Fit.Orcus95.district(s) else "strap","release"]
		Fit.Fragment92.CORE:return ["seat","padded" if Fit.Fragment92.sound(s) else "direct","wrap"]
		Fit.Cradle83.CORE:return ["pad","frame" if Fit.Cradle83.support_type(s) else "felt","lift"]
		Fit.Portico87.GRILLE:return ["brush","key%d"%Fit.Portico87.mark(s),"pull"]
		Fit.Gate69.SECOND_WAVE:return ["0","2","check","lift"]
		Fit.Portal70.SHIELD:return ["cover","pin","pull"]
		Fit.Arena71.ID:return ["wedge","chain","open"]
		Fit.Lathe74.SCREW:return ["clean","left","free"]
	var keys:=[]
	match f.family(s):
		Fit.HOUND:keys=["offer","breathe","breathe","pull"]
		Fit.FANG:keys=["turn","dust","turn","turn","bite"]
		Fit.TENSION:
			for n in ceili(f.aim(s)/2.):keys.append("draw")
			if f.aim(s)%2:keys.append("slip")
			keys.append("stop")
		Fit.CURRENT:
			for q in 8:
				var value:=0
				for j in 3:
					if q&(1<<j):value^=[3,6,4][j]
				if value==f.aim(s)+1:
					for j in 3:
						if q&(1<<j):keys.append(str(j))
			keys.append("flush")
		Fit.TAPS:
			for j in 4:keys.append(str(f.stripe(s,j)))
		Fit.THREAD:
			for j in 3:keys.append(str(posmod(f.starts(s)-j,3)))
		Fit.PRISM:
			for j in f.aim(s):keys.append("rotate")
			keys.append("focus")
		Fit.PAPER:keys=["lamp","soot",["a","b","c"][f.starts(s)]]
		Fit.CUSHION:keys=["pad","tie","lift"]
		Fit.KEY:
			for j in f.starts(s)+1:keys.append("wind")
			keys.append("try")
	return keys

func at(label:String):
	var p:Vector2=l.sites[label].pos
	g.hero.position=Vector3(p.x,0.,p.y)
	f.where=label
	f.visiting=f.key(s)

func exercise(detour:bool):
	if f.key(s)==Fit.Wax149.FIT:s.witness.history.erase(Fit.Wax149.RECORD)
	g.page="saga"
	var event:String=s.goal()[0]
	l.marks.clear()
	f.reset()
	s.state=0
	s.count=0
	f.install(l)
	var k:int=f.key(s)
	at(Fit.PLACE)
	s.command("saga_fit_pull")
	verify(f.archive.is_empty() and not s.ready(),"closed")
	s.arrive(event,l.region,event)
	verify(not s.ready(),"passive event ignored")
	if detour:
		at(Fit.PASS)
		s.command("saga_fit_left")
		s.command("saga_fit_wedge")
		verify(not l.done(event) and f.route(l)==Fit.PLACE,"detour")
		g.page="saga"
	else:
		l._mark(event)
		verify(f.route(l)==Fit.PLACE,"old receipt")
	at(Fit.PLACE)
	if k in [Fit.Burrow.SCENT,Fit.Burrow.SHELL]:
		s.command("saga_fit_focus")
		verify(not s.ready(),"the old panel cannot complete a physical trail")
		for place in ([Fit.PLACE,Fit.Burrow.EDGE,Fit.Burrow.HIDE,Fit.PLACE] if k==Fit.Burrow.SCENT else [Fit.Burrow.HIDE,Fit.PLACE,Fit.Burrow.PAW,Fit.PLACE]):
			at(place)
			f.use(l,place)
			var checkpoint=ConfigFile.new()
			f.write(checkpoint)
			var stages=f.work.duplicate(true)
			f.read_save(checkpoint)
			verify(f.work==stages,"persist on the way to "+place)
	var sequence:=[] if k in [Fit.Burrow.SCENT,Fit.Burrow.SHELL] else actions()
	if f.key(s)==Fit.Wax149.FIT and detour:sequence=["warm149","warm149","rise149","rise149","warm149","warm149","pour149"]
	for cmd in sequence:
		s.command("saga_fit_"+cmd)
		var cfg=ConfigFile.new()
		f.write(cfg)
		var before=f.work.duplicate(true)
		f.read_save(cfg)
		verify(before==f.work,"restore "+cmd)
		f.where=Fit.PLACE
		f.visiting=k
	if k==Fit.Cradle83.CORE:
		verify(not s.ready() and f.route(l)==Fit.Cradle83.PORTER,"lift is not delivery")
		if detour:
			at(Fit.Cradle83.WINCH)
			f.use(l,Fit.Cradle83.WINCH)
		at(Fit.Cradle83.PORTER)
		f.use(l,Fit.Cradle83.PORTER)
	verify(s.ready() and f.archive.get(k)==int(detour)*(3 if k==Fit.Cradle83.CORE else 1) and not l.sites.has(Fit.PASS),"resolution "+str(sequence))
	verify(l.sites.has(Fit.PLACE)==(k==42) and s.paid==0 and not s.receipt,"no duplicate award")
	for node in [Fit.PLACE,Fit.PASS,Fit.MARK]:f.drop(l,node)
	finished+=1

func exercise_shoring(side:int,layout:int):
	var m=s.witness.Shoring167
	var k:int=m.TRACE if s.tracing else m.KEY
	var event:="chest" if s.tracing else "secret"
	var steps:Array=[2,0,2,1,0] if side else [1,0,1,0,0]
	if s.tracing:steps=[2,1,0] if side else [1,0,2]
	var stages:Array=[5,6,7,8] if side else [1,2,3,4]
	if s.tracing:stages=[3,4] if side else [1,2]
	s.count=0
	s.witness.history.erase(k)
	s.witness.progress.erase(k)
	l.marks.clear()
	m.install(l)
	var first:String=m.SITES[steps[0]]
	at(first)
	m.use(l,first)
	verify(not s.ready() and not m.stage(s,k) and m.route(l)==event,"clear the floor first")
	l._mark(event)
	s.signal_event(event,l.region,"")
	verify(not s.ready() and not s.witness.history.has(k),"opening the grate or chest alone earns no rescue")
	g.hero.position=Vector3(60,0,60)
	m.use(l,first)
	verify(not m.stage(s,k),"no remote support")
	for index in steps.size():
		var key:String=m.SITES[steps[index]]
		at(key)
		m.use(l,key)
		if index+1<steps.size():
			var stage:int=m.stage(s,k)
			verify(stage==stages[index] and m.valid(k,stage) and not s.ready() and not s.witness.history.has(k),"unfinished support "+str(index))
			var cfg:=ConfigFile.new()
			s.witness.write(cfg)
			s.witness.read_save(cfg)
			verify(m.stage(s,k)==stage and m.route(l)==m.SITES[steps[index+1]],"restore support and destination "+str(index))
	verify(s.ready() and s.witness.history.get(k)==[16,"dungeon",side],"recover a survivor or brace the vault "+str(layout))
	g.notice=""
	at(first)
	m.use(l,first)
	verify(g.notice==(m.SIGNS[side] if s.tracing else m.AFTER[side]),"Ruata recalls the chosen support")
	verify(s.count==1 and s.witness.history.get(k)==[16,"dungeon",side] and not s.witness.progress.has(k),"return cannot change the outcome")
	verify(s.paid==0 and not s.receipt,"chapter reward requires a report")
	s.witness.history.erase(k)
	rescues+=1
	if not layout:finished+=1

func exercise_bell(side:int,layout:int):
	var m=s.witness.Bell169
	var k:int=m.KEY
	var first:String=m.SITES[side]
	var gauge:String=m.SITES[2]
	s.count=0
	s.witness.history.erase(k)
	s.witness.progress.erase(k)
	l.marks.clear()
	m.install(l)
	at(first)
	m.use(l,first)
	verify(not s.ready() and not m.stage(s) and m.route(l)=="secret","lever first")
	l._mark("secret")
	s.signal_event("secret",7,"")
	verify(not s.ready() and not s.witness.history.has(k),"the grille alone earns no report")
	g.hero.position=Vector3(60,0,60)
	m.use(l,first)
	verify(not m.stage(s),"no remote bell or cord")
	at(gauge)
	m.use(l,gauge)
	verify(not m.stage(s),"no knot without the measuring cord")
	at(m.SITES[1])
	m.use(l,m.SITES[1])
	m.use(l,m.SITES[1])
	verify(not m.stage(s) and m.route(l)==m.SITES[0],"put the cord back and choose again")
	# Alternate the first measurement. The order should be immaterial.
	if m.high(l)!=bool(side and layout%2):m.tick(l,m.HALF)
	at(first)
	m.use(l,first)
	if side:
		verify(m.stage(s)==3 and m.route(l)==gauge,"carry the line")
		at(gauge)
		m.use(l,gauge)
	var mark:int=(4 if layout%2 else 5) if side else 1
	verify(m.stage(s)==mark and not s.ready(),"first tide "+str(layout))
	m.use(l,gauge if side else first)
	verify(m.stage(s)==mark and not s.ready(),"same tide cannot count twice")
	var cfg:=ConfigFile.new()
	s.witness.write(cfg)
	s.witness.read_save(cfg)
	verify(m.stage(s)==mark and m.route(l)==(gauge if side else first),"tide save")
	m.tick(l,.5*m.HALF)
	var bob:float=l.sites[gauge].bob.position.y
	verify(absf(bob-l.sites[m.SITES[0]].bob.position.y)<.01 and ((bob>1.) if mark==4 else (bob<.4)),"floats mirror the same water level")
	m.tick(l,.5*m.HALF)
	m.use(l,gauge if side else first)
	verify(m.stage(s)==(6 if side else 2) and not s.ready() and m.route(l)==first,"wait for ebb or compare both knots")
	if not side:m.tick(l,m.HALF)
	at(first)
	m.use(l,first)
	verify(s.ready() and s.witness.history.get(k)==[7,"dungeon",side],"bank or sluice signal "+str(layout))
	verify(not l.sites[gauge].bob.visible and not l.sites[m.SITES[0]].bob.visible,"float stowed after finishing work")
	g.notice=""
	m.use(l,first)
	verify(g.notice==m.AFTER[side] and s.count==1 and not s.witness.progress.has(k),"one warning with a persistent consequence")
	verify(s.paid==0 and not s.receipt,"the report still requires the surface job")
	s.witness.history.erase(k)
	peals+=1
	if not layout:finished+=1

func exercise_leash(side:int):
	var m=s.witness.Leash
	s.count=0
	s.witness.history.erase(m.KEY)
	s.witness.progress.erase(m.KEY)
	l.marks.clear()
	s.witness.history[644]=[10,"dungeon",side]
	s.witness.history[645]=[10,"dungeon",side]
	m.install(l)
	l._mark("secret")
	s.signal_event("secret",10,"")
	verify(not s.ready(),"ordinary grate cannot release the captive")
	var target:int=m.taut(s)
	for j in [2,2,3,3-target]:
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(not s.ready() and not m.stage(s),"overpressure and slack thread permit another attempt")
	for j in ([3,target] if side else [1,1,0]):
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(s.ready() and s.witness.history.get(m.KEY)==[10,"dungeon",side],"resonance or shears")
	verify(not s.witness.progress.has(m.KEY),"the released voice survives")
	s.witness.history.erase(m.KEY)
	finished+=1

func exercise_acid(side:int):
	var m=s.witness.Acid
	s.count=0
	s.witness.history.erase(m.KEY)
	s.witness.progress.erase(m.KEY)
	l.marks.clear()
	s.witness.history[628]=[10,"dungeon",side]
	m.install(l)
	l._mark("chest")
	s.signal_event("chest",10,"")
	verify(not s.ready(),"loot is not a dress sample")
	for j in [3,0,2-side]:
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(not s.ready() and m.stage(s)==m.LINE,"wrong source drops the line")
	for j in ([0,2] if side else [3,1,0,2]):
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(s.ready() and s.witness.history.get(m.KEY)==[10,"dungeon",side],"clay impression or ambush")
	verify(not s.witness.progress.has(m.KEY),"acid evidence is immutable")
	s.witness.history.erase(m.KEY)
	finished+=1

func exercise_winch(side:int):
	var winch=f.Winch
	s.count=0
	s.witness.history.erase(winch.KEY)
	s.witness.progress.erase(winch.KEY)
	l.marks.clear()
	winch.install(l)
	s.signal_event("secret",l.region,"")
	at(winch.SITES[0])
	winch.use(l,winch.SITES[0])
	verify(not s.ready() and winch.stage(s)==0,"closed grate blocks the car")
	s.witness.progress[winch.KEY]=1
	at(winch.SITES[1])
	winch.use(l,winch.SITES[1])
	verify(winch.stage(s)==1 and winch.route(l)=="secret","a migrated brake cannot bypass the grate")
	at(winch.SITES[0])
	winch.use(l,winch.SITES[0])
	verify(not winch.stage(s),"the migrated brake can be released")
	if not side:l._mark("secret")
	for j in ([3,2,3] if side else [0,1,1,1,0]):
		at(winch.SITES[j])
		winch.use(l,winch.SITES[j])
	verify(s.ready() and s.witness.history.get(winch.KEY)==[32,"dungeon",side],"carrier and hook deployment")
	verify(not s.witness.progress.has(winch.KEY) and l.done("secret")==not bool(side),"independent side of the grate")
	s.witness.history.erase(winch.KEY)
	finished+=1

func exercise_sluice(side:int):
	var m=s.witness.Sluice
	s.count=0
	s.witness.history.erase(m.KEY)
	s.witness.progress.erase(m.KEY)
	s.witness.history[624]=[3,"dungeon",side]
	m.install(l)
	s.signal_event("secret",l.region,"")
	for j in [2,3,1-side,1-side,1-side]:
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(not s.ready() and m.stage(s)==(5 if side else 1),"false lever, unbalanced lock and hard stop")
	for j in [side,side,side,2,1]:
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(m.stage(s)==6 and not s.ready(),"pin the split before choosing a route")
	for j in ([0,1] if side else [3]):
		at(m.SITES[j])
		m.use(l,m.SITES[j])
	verify(s.ready() and s.witness.history.get(m.KEY)==[10,"dungeon",side],"wheel and garden choices")
	verify(s.encounter()[0]=="read" and not s.witness.progress.has(m.KEY),"no lanterns after sluice")
	s.witness.history.erase(m.KEY)
	s.witness.history.erase(624)
	finished+=1

func exercise_manifest(side:int):
	var manifest=s.witness.Manifest
	s.count=0
	s.witness.history.erase(manifest.KEY)
	s.witness.progress.erase(manifest.KEY)
	manifest.install(l)
	s.signal_event("chest",l.region,"")
	for wrong in [0,3]:
		at(manifest.SITES[wrong])
		manifest.use(l,manifest.SITES[wrong])
	verify(not s.ready() and not manifest.stage(s),"ordinary loot, premature seal or cart")
	for index in [1+side,2-side,0,3,3,3]:
		var label:String=manifest.SITES[index]
		at(label)
		manifest.use(l,label)
	verify(manifest.stage(s)==15 and not s.ready(),"collected, returned and taken again")
	for index in [1+side,2-side]:
		at(manifest.SITES[index])
		manifest.use(l,manifest.SITES[index])
		verify(s.ready() and s.witness.history.get(manifest.KEY)==[3,"dungeon",side],"one immutable fate for the cargo")
	s.witness.history.erase(manifest.KEY)
	finished+=1

func exercise_lock(side:int):
	var lock=s.witness.Lock148
	s.count=0
	s.witness.history.erase(lock.KEY)
	s.witness.progress.erase(lock.KEY)
	lock.install(l)
	s.signal_event("chest",l.region,"")
	verify(not s.ready(),"ordinary loot")
	for index in [side,1-side,2 if side else 0]:
		var label:String=lock.SITES[index]
		at(label)
		lock.use(l,label)
	verify(s.ready() and s.witness.history.get(lock.KEY)==[18,"dungeon",side],"separate lock outcome")
	s.witness.history.erase(lock.KEY)
	finished+=1

# The old secret in 152 is now a patrol. Test the three staffed posts
# alongside the lock and standard fittings, without giving credit on entry.
func exercise_patrol(side:int):
	var patrol=s.witness.Lower
	s.count=0
	s.witness.history.erase(patrol.KEY)
	s.witness.progress.erase(patrol.KEY)
	patrol.install(l)
	s.arrive("dungeon",l.region,"0")
	s.signal_event("secret",l.region,"")
	verify(not s.ready() and not s.witness.history.has(patrol.KEY),"entry and old lever give no patrol credit")
	for index in [0,1,0,2]:
		var label:String=patrol.SITES[index]
		at(label)
		patrol.use(l,label)
	verify(not s.ready() and patrol.stage(s)==3,"split patrol")
	for index in [2-side,1+side]:
		var label:String=patrol.SITES[index]
		at(label)
		patrol.use(l,label)
	verify(s.ready() and s.witness.history.get(patrol.KEY)==[patrol.REGION,"dungeon",side],"patrol outcome")
	verify(not s.witness.progress.has(patrol.KEY) and s.paid==0 and not s.receipt,"patrol report is not a chapter reward")
	s.witness.history.erase(patrol.KEY)
	finished+=1

# Two sets of samples are possible, depending on the preceding hunt.
# Exercise both, including the scales before any soil has been washed.
func exercise_sediment(hunt:int,side:int):
	var sediment=s.witness.Sediment
	var previous:int=s.answers[153]
	s.answers[153]=hunt
	s.count=0
	s.witness.history.erase(sediment.KEY)
	s.witness.progress.erase(sediment.KEY)
	sediment.install(l)
	s.arrive("dungeon",3,"0")
	s.signal_event("chest",3,"")
	at(sediment.SITES[2])
	sediment.use(l,sediment.SITES[2])
	verify(not s.ready() and not s.witness.history.has(sediment.KEY),"entry, loot and empty scales give no result")
	for index in ([1,0,2,1,0,0] if hunt else [0,1,2,0]):
		var label:String=sediment.SITES[index]
		at(label)
		sediment.use(l,label)
		if index==2:verify(sediment.stage(s)==5 and not s.ready(),"two unequal samples never lock")
	verify(sediment.stage(s)==(11 if hunt else 6) and not s.ready(),"matched but unweighed")
	at(sediment.SITES[2])
	sediment.use(l,sediment.SITES[2])
	verify(sediment.stage(s)==(27 if hunt else 22) and not s.ready(),"weighing leaves both dispositions open")
	at(sediment.SITES[side])
	sediment.use(l,sediment.SITES[side])
	verify(s.ready() and s.witness.history.get(sediment.KEY)==[3,"dungeon",side],"independent sediment report")
	at(sediment.SITES[1-side])
	sediment.use(l,sediment.SITES[1-side])
	verify(s.count==1 and s.witness.history.get(sediment.KEY)==[3,"dungeon",side],"return to opposite sluice does not change the route")
	verify(not s.witness.progress.has(sediment.KEY) and s.paid==0 and not s.receipt,"no chapter reward for a secondary lead")
	s.witness.history.erase(sediment.KEY)
	s.answers[153]=previous
	finished+=1

func mine_step(pos:Vector2,job,dt:float,layout:int):
	verify(l.valid(pos,.345) and l.clear_path(l._pos(),pos,.345),"mine footwork "+str([layout,l._pos(),pos]))
	g.hero.position=Vector3(pos.x,0.,pos.y)
	job.tick_local(l,dt)

func exercise_vein(side:int,layout:int):
	var job=s.witness.Vein227
	var k:int=job.job(s)
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var steps:Array=[side,1-side,2,2]
	if s.tracing:
		steps=[3,3,0,1] if side else [3,3,3]
		at(job.SITES[3])
		job.use(l,job.SITES[3])
		verify(not job.stage(s,k) and job.route(l)=="secret","the grille blocks the air")
		l._mark("secret")
		s.signal_event("secret",12,"")
	else:
		s.signal_event("dungeon",12,"0")
		at(job.SITES[2])
		job.use(l,job.SITES[2])
	verify(not s.ready() and not job.stage(s,k),"no credit for the floor or grille")
	for j in steps.size():
		var tool:String=job.SITES[steps[j]]
		if not l.sites.has(tool):
			verify(false,"absent mine station "+tool)
			return
		at(tool)
		var p:Vector2=l.sites[tool].pos
		if s.tracing:
			if j==1 and side:mine_step(p+Vector2.LEFT*.5,job,.02,layout)
			if j==2 and not side:
				job.use(l,tool)
				verify(not s.ready() and job.stage(s,k)==2,"gate needs pressure")
				mine_step(p+Vector2.DOWN*.5,job,1.8,layout)
				verify(l.sites[tool].ready,"vent lifted")
		elif j==2 and side:mine_step(p+Vector2.UP*.5,job,.02,layout)
		elif j==3:
			job.use(l,tool)
			verify(not s.ready() and job.stage(s,k)==4+side,"no ore from a still sieve or loose clips")
			if side:job.tick_local(l,1.7)
			else:
				for d in [-1,1,-1]:mine_step(p+Vector2.RIGHT*.5*d,job,.02,layout)
			verify(l.sites[tool].ready,"sieve or clips ready")
		job.use(l,tool)
		if j+1==steps.size():break
		if not j and not s.tracing:
			job.use(l,tool)
			verify(job.stage(s,k)==side+1,"the same rock cannot count twice")
		var n:int=job.stage(s,k)
		var cfg:=ConfigFile.new()
		s.witness.write(cfg)
		s.witness.read_save(cfg)
		var next:String=job.route(l)
		verify(n>0 and n==job.stage(s,k) and not s.ready() and not s.witness.history.has(k),"mine progress restored")
		verify(next==job.SITES[steps[j+1]] and l.sites.has(next) and (next==tool or not l.nav.plan(p,l.sites[next].pos).is_empty()),"reachable next mine station "+str([layout,next]))
	var station:String=job.SITES[3 if s.tracing else 2]
	verify(s.ready() and not s.witness.progress.has(k) and s.witness.history.get(k)==[12,"dungeon",side],"mine result "+str([layout,side]))
	at(station)
	job.use(l,station)
	verify(s.count==1 and s.witness.history.get(k)==[12,"dungeon",side],"no repeat mine credit")
	s.witness.history.erase(k)
	if s.tracing:vents227+=1
	else:samples227+=1
	if not layout:finished+=1

func mine_resume(job,stage:int,site:int):
	var k:int=job.job(s)
	var cfg:=ConfigFile.new()
	s.witness.write(cfg)
	s.witness.read_save(cfg)
	verify(job.stage(s,k)==stage and not s.ready() and not s.witness.history.has(k),"no credit after restoring "+str(stage))
	var key:String=job.SITES[site]
	verify(job.route(l)==key and l.sites.has(key),"restore mine destination "+key)
	if l.sites.has(key) and l._pos().distance_to(l.sites[key].pos)>.1:
		verify(not l.nav.plan(l._pos(),l.sites[key].pos).is_empty(),"path to "+key)

func mine_result(job,side:int,layout:int):
	var k:int=job.job(s)
	var line:String=job.SIGNS[side] if s.tracing else job.AFTER[side]
	verify(s.ready() and not s.witness.progress.has(k) and s.witness.history.get(k)==[12,"dungeon",side],"mine outcome "+str([layout,side]))
	var site:String=job.SITES[int(s.tracing)]
	if l.sites.has(site):
		at(site)
		g.notice=""
		job.use(l,site)
		verify(g.notice==line and s.count==1 and job.result(s,k)==side,"permanent mine outcome")
	else:verify(false,"missing outcome "+site)
	s.witness.history.erase(k)
	if not layout:finished+=1

func exercise_power(side:int,layout:int):
	var job=s.witness.Power229
	var rotor:String=job.SITES[0]
	var race:String=job.SITES[1]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	at(rotor)
	job.use(l,rotor)
	verify(not job.stage(s) and job.route(l)=="secret","open the grille before charging")
	l._mark("secret")
	s.signal_event("secret",12,"")
	verify(not s.ready() and not job.stage(s),"opening alone generates no charge")
	job.use(l,rotor)
	mine_resume(job,1,0)
	at(race)
	job.use(l,race)
	at(rotor)
	job.use(l,rotor)
	verify(job.stage(s)==2,"can release the unfinished water supply")
	var key:String=job.SITES[side]
	at(key)
	if side:job.use(l,key)
	mine_resume(job,2+2*side,side)
	job.use(l,key)
	verify(job.stage(s)==2+2*side and not s.ready(),"no coupling without motion or water")
	var p:Vector2=l.sites[key].pos
	if side:
		mine_step(p+job.PLATE,job,1.1,layout)
	else:
		for j in 25:mine_step(p+Vector2.RIGHT.rotated(TAU*j/24.)*.59,job,.04,layout)
	verify(l.sites[key].ready,"usable drive "+str(layout))
	job.use(l,key)
	mine_resume(job,3+2*side,0)
	at(rotor)
	job.use(l,rotor)
	verify(l.done("secret") and not l.sites.has(race),"open grille and a single permanent distributor")
	mine_result(job,side,layout)
	drives229+=1

func exercise_sign(side:int,layout:int):
	var job=s.witness.Sign230
	var a:String=job.SITES[int(s.tracing)]
	var b:String=job.SITES[int(s.tracing and side)]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	at(a)
	if s.tracing:
		job.use(l,a)
		verify(not job.stage(s,job.TRACE) and job.route(l)=="chest","no pencil before the chest")
		l._mark("chest")
		s.signal_event("chest",12,"")
	else:s.signal_event("dungeon",12,"0")
	verify(not s.ready() and not job.stage(s,job.job(s)),"neither arrival nor chest solves the inscription")
	job.use(l,a)
	mine_resume(job,1,0)
	at(b)
	var p:Vector2=l.sites[b].pos
	if not s.tracing:mine_step(p+Vector2.RIGHT*(.5 if side else -.5),job,.04,layout)
	job.use(l,b)
	mine_resume(job,2+side,int(s.tracing and side))
	job.use(l,b)
	verify(not s.ready() and job.stage(s,job.job(s))==2+side,"wait for hand, rope or strokes")
	if side:
		var path:Array=job.SIGN if s.tracing else job.RUB
		for d:Vector2 in path:mine_step(p+d,job,.1,layout)
	elif s.tracing:job.tick_local(l,1.4)
	else:
		at(b)
		var retreat:Vector2=p.direction_to(l.sites.secret.pos)*2.44
		mine_step(p+retreat,job,1.7,layout)
		mine_step(p,job,.1,layout)
	verify(l.sites[b].ready,"usable inscription "+str(layout))
	job.use(l,b)
	mine_result(job,side,layout)
	if s.tracing:pencils230+=1
	else:slabs230+=1

func exercise_reserve(side:int,layout:int):
	var job=s.witness.Reserve237
	var key:int=job.job(s)
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var i:=2 if s.tracing else 1-side
	var target:String=job.SITES[i]
	var p:Vector2=l.sites[target].pos
	if s.tracing:
		at(target)
		job.use(l,target)
		verify(not job.stage(s,key) and job.route(l)=="chest","open the real chest first")
		l._mark("chest")
		s.signal_event("chest",34,"")
		verify(not s.ready() and job.route(l)==target,"the chest alone gives no reserve")
		job.use(l,target)
		mine_resume(job,1,i)
		mine_step(p+Vector2.RIGHT*(.54 if side else -.54),job,.05,layout)
		job.use(l,target)
		mine_resume(job,2+side,i)
		if side:
			for d in [-1,-1,1]:
				mine_step(p+Vector2.RIGHT*(d*.54),job,.1,layout)
				job.use(l,target)
				verify(not s.ready(),"seal the measure at the centre")
			mine_step(p,job,.1,layout)
		else:mine_step(p+p.direction_to(l.sites.exit.pos)*.58,job,.1,layout)
	else:
		s.signal_event("dungeon",34,"0")
		verify(not s.ready(),"entry cannot feed the shield")
		at(job.SITES[side])
		job.use(l,job.SITES[side])
		mine_resume(job,1+side,i)
		at(target)
		job.use(l,target)
		mine_resume(job,3+side,i)
		if side:mine_step(p+job.BALANCE,job,1.5,layout)
		else:
			for d in job.ARC:mine_step(p+d,job,.1,layout)
	verify(l.sites[target].ready,"reserve geometry "+str([layout,key,side]))
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(key)==[34,"dungeon",side] and not s.witness.progress.has(key),"reserve recorded "+str([layout,key,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==(job.SIGNS[side] if s.tracing else job.AFTER[side]),"reserve remembered")
	s.witness.history.erase(key)
	reserve237+=1
	if not layout:finished+=1

func exercise_spark(side:int,layout:int):
	var job=s.witness.Spark252
	var k:int=job.KEY
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var target:String=job.SITES[0]
	var p:Vector2=l.sites[target].pos
	at(target)
	job.use(l,target)
	verify(not job.stage(s,k) and job.route(l)=="chest","cannot open the spare cell before the chest")
	l._mark("chest")
	s.signal_event("chest",34,"")
	verify(not s.ready() and job.route(l)==target,"the old chest cannot grant credit")
	job.use(l,target)
	mine_resume(job,1,0)
	mine_step(p+Vector2.RIGHT*(.55 if side else -.55),job,.05,layout)
	job.use(l,target)
	mine_resume(job,2+side,0)
	mine_step(p,job,.05,layout)
	job.use(l,target)
	verify(job.stage(s,k)==2+side,"wait for the flame or lift the door")
	if side:mine_step(p,job,1.24,layout)
	else:mine_step(p+Vector2.DOWN*.56,job,1.4,layout)
	job.use(l,target)
	mine_resume(job,4+side,0)
	if side:
		var first:=Vector2.RIGHT if layout%2 else Vector2.LEFT
		mine_step(p+first*.56,job,.1,layout)
		mine_step(p,job,.1,layout)
		job.use(l,target)
		verify(not s.ready(),"one pedal cannot disarm the cell")
		mine_step(p-first*.56,job,.1,layout)
		mine_step(p,job,.1,layout)
	else:
		mine_step(p+Vector2.UP*.56,job,.1,layout)
		mine_step(p+Vector2.DOWN*.56,job,.1,layout)
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(k)==[34,"dungeon",side] and not s.witness.progress.has(k),"spare cell outcome "+str([layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.AFTER[side],"spare cell remembered")
	s.witness.history.erase(k)
	sparks252+=1
	if not layout:finished+=1

func exercise_pendulum(side:int,layout:int):
	var job=s.witness.Pendulum253
	var key:String=job.SITES[0]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	job.use(l,key)
	verify(not job.stage(s) and job.route(l)=="secret","clock is behind the grille")
	l._mark("secret")
	s.signal_event("secret",34,"")
	verify(not s.ready() and job.route(l)==key,"lifting the grille cannot stop time")
	job.use(l,key)
	mine_resume(job,1,0)
	mine_step(p+Vector2.RIGHT*(.56 if side else -.56),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,0)
	mine_step(p,job,.05,layout)
	job.use(l,key)
	verify(job.stage(s)==2+side,"wait for the bob or wind the brake")
	if side:
		for point in job.WIND:mine_step(p+point*.56,job,.1,layout)
	else:
		mine_step(p+Vector2.LEFT*.56,job,.25,layout)
		job.use(l,key)
		verify(job.stage(s)==2,"cannot catch the bob too soon")
		mine_step(p+Vector2.LEFT*.56,job,.9,layout)
	job.use(l,key)
	mine_resume(job,4+side,0)
	if not side:mine_step(p+Vector2.LEFT*.56,job,.05,layout)
	mine_step(p,job,.84 if side else .1,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(job.KEY)==[34,"dungeon",side] and not s.witness.progress.has(job.KEY),"stop the clock "+str([layout,side]))
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==job.AFTER[side] and not l.sites[key].has("tool"),"pendulum remains still")
	s.witness.history.erase(job.KEY)
	pendulums253+=1
	if not layout:finished+=1

func exercise_braces(side:int,layout:int):
	var job=s.witness.Braces255
	var site:=int(s.tracing)
	var key:String=job.SITES[site]
	var k:int=job.job(s)
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	if s.tracing:
		job.use(l,key)
		verify(not job.stage(s,k) and job.route(l)=="chest","the plumb must come from the chest")
		l._mark("chest")
		s.signal_event("chest",34,"")
	else:s.signal_event("dungeon",34,"0")
	verify(not s.ready() and job.route(l)==key,"the floor or chest alone cannot earn credit")
	job.use(l,key)
	mine_resume(job,1,site)
	mine_step(p+Vector2.RIGHT*(.56 if side else -.56),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,site)
	mine_step(p,job,.05,layout)
	job.use(l,key)
	verify(job.stage(s,k)==2+side,"first touch cannot finish the repair")
	if s.tracing:
		if side:mine_step(p+Vector2.RIGHT*.56,job,.63,layout)
		else:
			for offset in job.RAIL:mine_step(p+offset,job,.1,layout)
	elif side:
		for offset in job.CROSS:mine_step(p+offset,job,.1,layout)
	else:
		var start:=Vector2.LEFT if layout%2 else Vector2.RIGHT
		mine_step(p+start*.56,job,.46,layout)
		job.use(l,key)
		verify(job.stage(s,k)==2,"one pole cannot support the arch")
		mine_step(p-start*.56,job,.46,layout)
	job.use(l,key)
	mine_resume(job,4+side,site)
	if s.tracing and side:
		for offset in job.SLOPE:mine_step(p+offset,job,.1,layout)
	else:
		var point:=p+(Vector2.UP if s.tracing or side else Vector2.DOWN)*.56
		mine_step(point,job,.27,layout)
		job.use(l,key)
		verify(job.stage(s,k)==4+side,"no early release of the weight or rope")
		mine_step(point,job,1.04,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(k)==[34,"dungeon",side] and not s.witness.progress.has(k),"arch and plumb "+str([layout,side]))
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==(job.SIGNS if s.tracing else job.AFTER)[side],"saved repair")
	s.witness.history.erase(k)
	if s.tracing:
		plumbs255+=1
		if not layout:finished+=1
	else:braces255+=1

func exercise_net(side:int,layout:int):
	var job=s.witness.Net266
	var key:String=job.SITES[1]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	job.use(l,key)
	verify(not job.stage(s,job.TRACE) and job.route(l)=="secret","bars still in place")
	l._mark("secret")
	s.signal_event("secret",0,"")
	verify(not s.ready() and job.route(l)==key,"grille opened without freeing the captive")
	job.use(l,key)
	mine_resume(job,1,1)
	mine_step(p+Vector2.RIGHT*(.56 if side else -.56),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,1)
	if side:
		for d in job.CROSS:mine_step(p+d,job,.1,layout)
	else:
		for d in job.STRANDS:mine_step(p+d,job,.57,layout)
	job.use(l,key)
	mine_resume(job,4+side,1)
	if side:
		mine_step(p+Vector2.UP*.56,job,PI/2.7,layout)
	else:
		mine_step(p,job,1.56,layout)
		mine_step(p+Vector2.DOWN*.56,job,.11,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(job.TRACE)==[0,"dungeon",side] and not s.witness.progress.has(job.TRACE),"net outcome "+str([layout,side]))
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==job.SIGNS[side],"return to the knot")
	s.witness.history.erase(job.TRACE)
	nets266+=1
	if not layout:finished+=1

func exercise_nut(side:int,layout:int):
	var job=s.witness.Nut267
	var key:String=job.SITES[0]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	job.use(l,key)
	verify(not job.stage(s) and job.route(l)=="chest","no tools before opening the chest")
	l._mark("chest")
	s.signal_event("chest",0,"")
	verify(not s.ready() and job.route(l)==key,"supplies alone cannot save the nut")
	job.use(l,key)
	mine_resume(job,1,0)
	mine_step(p+Vector2.RIGHT*(.53 if side else -.53),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,0)
	if side:
		for d in job.CHANNEL:mine_step(p+d,job,.1,layout)
	else:
		job.use(l,key)
		job.use(l,key)
		verify(job.stage(s)==2,"two different pegs")
		mine_step(p+Vector2.RIGHT*.53,job,.1,layout)
	job.use(l,key)
	mine_resume(job,4+side,0)
	if side:
		mine_step(p+Vector2.DOWN*.53,job,1.25,layout)
		mine_step(p,job,.3,layout)
	else:mine_step(p+Vector2.LEFT*.53,job,2.,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(job.KEY)==[0,"dungeon",side] and not s.witness.progress.has(job.KEY),"adamant nut "+str([layout,side]))
	verify(s.encounter()[0]=="read","read the prophecy")
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==job.AFTER[side],"return to the roots")
	s.witness.history.erase(job.KEY)
	nuts267+=1
	if not layout:finished+=1

func exercise_shaft(side:int,layout:int):
	var job=s.witness.Gear264
	var key:String=job.SITES[0]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	job.use(l,key)
	verify(not job.stage(s) and job.route(l)=="secret","closed cover")
	l._mark("secret")
	s.signal_event("secret",0,"")
	verify(not s.ready() and job.route(l)==key,"lever is not a repair")
	job.use(l,key)
	mine_resume(job,1,0)
	mine_step(p+Vector2.RIGHT*(.56 if side else -.56),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,0)
	if side:
		for d in job.LOOP:mine_step(p+d,job,.1,layout)
	else:
		mine_step(p+Vector2.DOWN*.56,job,1.6,layout)
	job.use(l,key)
	mine_resume(job,4+side,0)
	mine_step(p,job,.1,layout)
	if side:
		for d in [1,-1,1,-1]:mine_step(p+Vector2.RIGHT*.56*d,job,.1,layout)
	else:mine_step(p+Vector2.UP*.56,job,1.6,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(job.KEY)==[0,"dungeon",side] and not s.witness.progress.has(job.KEY),"shaft outcome "+str([layout,side]))
	verify(s.encounter()[0]=="read" and l.sites.has_all(s.witness.Coin259.SITES),"coin stations and finished repair")
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==job.AFTER[side],"return to the repair")
	s.witness.history.erase(job.KEY)
	shafts264+=1
	if not layout:finished+=1

func exercise_coin(side:int,layout:int):
	var job=s.witness.Coin259
	var site:=int(s.tracing)
	var key:String=job.SITES[site]
	var k:int=job.job(s)
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var p:Vector2=l.sites[key].pos
	at(key)
	if s.tracing:
		job.use(l,key)
		verify(not job.stage(s,k) and job.route(l)=="secret","lift the grille before the second slot")
		l._mark("secret")
		s.signal_event("secret",0,"")
	else:s.signal_event("dungeon",0,"0")
	verify(not s.ready() and job.route(l)==key,"the coin still needs the gate or slot")
	job.use(l,key)
	mine_resume(job,1,site)
	job.use(l,key)
	verify(job.stage(s,k)==1,"no default choice at the coin")
	mine_step(p+Vector2.RIGHT*(.56 if side else -.56),job,.05,layout)
	job.use(l,key)
	mine_resume(job,2+side,site)
	var a:Dictionary=l.sites[key]
	if s.tracing:
		if side:
			mine_step(p+Vector2.LEFT*.56,job,.1,layout)
			mine_step(p+Vector2.RIGHT*.56,job,.5,layout)
			verify(not a.step and not a.ready,"magnet drops on a jump")
			for i in 5:mine_step(p+Vector2.RIGHT*(i-2)*.28,job,.15,layout)
		else:
			mine_step(p+Vector2.DOWN*.56,job,1.78,layout)
			verify(not a.ready,"let the first drop fall")
			mine_step(p+Vector2.DOWN*.56,job,1.29,layout)
	elif side:
		for point in [Vector2.LEFT,Vector2.ZERO,Vector2.UP]:mine_step(p+point*.56,job,.1,layout)
	else:
		mine_step(p+Vector2.UP*.56,job,.1,layout)
		for turn in 3:
			verify(not a.ready,"incomplete revolution count")
			for point in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:mine_step(p+point*.56,job,.1,layout)
	verify(a.ready,"align coin tool "+str([side,layout]))
	job.use(l,key)
	mine_resume(job,4+side,site)
	if s.tracing:
		if side:
			mine_step(p+Vector2.DOWN*.56,job,1.15,layout)
			verify(not a.ready,"release the fragment in the centre")
			mine_step(p,job,.1,layout)
		else:
			mine_step(p,job,.1,layout)
			mine_step(p+Vector2.UP*.56,job,1.15,layout)
	elif side:
		mine_step(p+Vector2.RIGHT*.56,job,1.5,layout)
		verify(a.step==2 and not a.ready,"the third traveller is still waiting")
		mine_step(p+Vector2.RIGHT*.56,job,.7,layout)
	else:
		mine_step(p,job,.55,layout)
		for pair in 2:
			job.use(l,key)
			job.use(l,key)
			verify(a.step==2*(pair+1) and not s.ready(),"one pair per opening")
			mine_step(p,job,PI/2.8,layout)
			mine_step(p,job,PI/2.8,layout)
	job.use(l,key)
	verify(s.ready() and s.witness.history.get(k)==[0,"dungeon",side] and not s.witness.progress.has(k),"coin outcome "+str([layout,side]))
	g.notice=""
	job.use(l,key)
	verify(s.count==1 and g.notice==(job.SIGNS if s.tracing else job.AFTER)[side] and not a.has("tool"),"saved gate and slot")
	s.witness.history.erase(k)
	if s.tracing:
		slots259+=1
		if not layout:finished+=1
	else:gates259+=1

func exercise_catch(side:int,layout:int):
	var job=s.witness.Shad243
	var k:int=job.TRACE
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var target:String=job.SITES[1]
	var p:Vector2=l.sites[target].pos
	at(target)
	job.use(l,target)
	verify(not job.stage(s,k) and job.route(l)=="secret","a closed cache shields the latch")
	l._mark("secret")
	s.signal_event("secret",34,"")
	verify(not s.ready() and job.route(l)==target,"the cache alone does not release anyone")
	job.use(l,target)
	mine_resume(job,1,1)
	mine_step(p+Vector2.RIGHT*(.55 if side else -.55),job,.05,layout)
	job.use(l,target)
	mine_resume(job,2+side,1)
	mine_step(p,job,.02,layout)
	job.use(l,target)
	verify(job.stage(s,k)==2+side,"wait for a tooth or stand on the footplate")
	if side:
		mine_step(p,job,.99,layout)
		job.use(l,target)
		mine_resume(job,4,1)
		mine_step(p+Vector2.UP*.58,job,.1,layout)
	else:
		mine_step(p+Vector2.DOWN*.6,job,2.2,layout)
		job.use(l,target)
		verify(not s.ready() and job.stage(s,k)==2,"third prisoner still behind the gate")
		mine_step(p+Vector2.DOWN*.6,job,1.,layout)
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(k)==[34,"dungeon",side] and not s.witness.progress.has(k),"latch outcome "+str([layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.SIGNS[side],"latch remembered")
	s.witness.history.erase(k)
	catches243+=1
	if not layout:finished+=1

func exercise_cage(side:int,layout:int):
	var job=s.witness.Cage240
	var k:int=job.TRACE
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var target:String=job.SITES[2]
	var p:Vector2=l.sites[target].pos
	at(target)
	job.use(l,target)
	verify(not job.stage(s,k) and job.route(l)=="chest","the lock needs the spare key")
	l._mark("chest")
	s.signal_event("chest",34,"")
	verify(not s.ready() and job.route(l)==target,"taking the key cannot open the cage")
	job.use(l,target)
	mine_resume(job,1,2)
	var d:=Vector2.RIGHT*(.6 if side else -.6)
	mine_step(p+d,job,.05,layout)
	job.use(l,target)
	mine_resume(job,2+side,2)
	mine_step(p+d,job,.3,layout)
	job.use(l,target)
	verify(job.stage(s,k)==2+side,"a short touch cannot finish heating or lifting")
	mine_step(p+d,job,1.25,layout)
	job.use(l,target)
	if side:
		mine_resume(job,4,2)
		mine_step(p,job,.1,layout)
		job.use(l,target)
	mine_resume(job,5+side,2)
	mine_step(p+(Vector2.LEFT if side else Vector2.DOWN)*.6,job,1.25,layout)
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(k)==[34,"dungeon",side] and not s.witness.progress.has(k),"neighbouring cage "+str([layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.SIGNS[side],"return to the same lock")
	s.witness.history.erase(k)
	cages240+=1
	if not layout:finished+=1

func exercise_bolt(side:int,layout:int):
	var job=s.witness.Last239
	var key:int=job.TRACE
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	var target:String=job.SITES[1]
	var p:Vector2=l.sites[target].pos
	at(target)
	job.use(l,target)
	verify(not job.stage(s,key) and job.route(l)=="secret","bolt is behind the grille")
	l._mark("secret")
	s.signal_event("secret",34,"")
	verify(not s.ready() and job.route(l)==target,"the grille is not the signal")
	job.use(l,target)
	mine_resume(job,1,1)
	mine_step(p+Vector2.RIGHT*(.54 if side else -.54),job,.05,layout)
	job.use(l,target)
	mine_resume(job,2+side,1)
	if side:
		mine_step(p+Vector2.LEFT*.56,job,2.1,layout)
		mine_step(p+Vector2.RIGHT*.56,job,.1,layout)
	else:
		for d in [.59,0.,.59,0.]:mine_step(p+Vector2.DOWN*d,job,.1,layout)
	verify(l.sites[target].ready,"bolt stroke "+str([layout,side]))
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(key)==[34,"dungeon",side] and not s.witness.progress.has(key),"bolt outcome "+str([layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.SIGNS[side],"bolt remembered")
	s.witness.history.erase(key)
	bolts239+=1
	if not layout:finished+=1

func exercise_clock(side:int,layout:int):
	var job=s.witness.Hour233
	var tool:String=job.SITES[2]
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	at(tool)
	job.use(l,tool)
	verify(not job.stage(s,933) and job.route(l)=="secret","clock inaccessible before the grille")
	l._mark("secret")
	s.signal_event("secret",34,"")
	verify(not s.ready() and job.route(l)==tool,"open grille does not repair clock")
	job.use(l,tool)
	mine_resume(job,1,2)
	var p:Vector2=l.sites[tool].pos
	mine_step(p+Vector2.RIGHT*(.54 if side else -.54),job,.05,layout)
	job.use(l,tool)
	mine_resume(job,2+side,2)
	job.use(l,tool)
	verify(not s.ready() and job.result(s,933)<0,"no reading on initial contact")
	mine_step(p,job,.05,layout)
	if side:
		mine_step(p+Vector2.UP*.55,job,.1,layout)
		mine_step(p+Vector2.DOWN*.55,job,.1,layout)
	mine_step(p,job,1.4,layout)
	verify(l.sites[tool].ready,"clock ready "+str([layout,side]))
	job.use(l,tool)
	verify(s.ready() and not s.witness.progress.has(933) and s.witness.history.get(933)==[34,"dungeon",side],"clock inscription "+str([layout,side]))
	g.notice=""
	job.use(l,tool)
	verify(s.count==1 and g.notice==job.SIGNS[side],"clock remembers without a second payment")
	s.witness.history.erase(933)
	clocks233+=1
	if not layout:finished+=1

func exercise_quay(side:int,layout:int):
	var cloak:bool=s.current()==172
	var job=s.witness.Cloak172 if cloak else (s.witness.Crew175 if s.current()==175 else s.witness.Rescue173)
	if s.current()==228:
		job=s.witness.Tribute228
		g.page=""
	elif s.current()==224:
		job=s.witness.Deal224
		g.page=""
	elif s.current()==222:
		job=s.witness.Door222
		g.page=""
	elif s.current()==219:
		job=s.witness.Ticket219
		g.page=""
	elif s.current()==216:
		job=s.witness.Pick216
		g.page=""
	elif s.current()==214:
		job=s.witness.Vessel214
		g.page=""
	elif s.current()==215:
		job=s.witness.Eyes215
		g.page=""
	elif s.current()==208:
		job=s.witness.Ember208
		g.page=""
	elif s.current()==206:
		job=s.witness.Soul206
		g.page=""
	elif s.current()==201:
		job=s.witness.Wing201
		g.page=""
	elif s.current()==198:
		job=s.witness.Order198
		g.page=""
	elif s.current()==194:
		job=s.witness.Crystal194
		g.page=""
	elif s.current()==189:
		job=s.witness.Chain189
		g.page=""
	elif s.current()==187:
		job=s.witness.Hound187
		g.page=""
	elif s.current()==180:
		job=s.witness.Frame180
		g.page=""
	elif s.current()==184:
		job=s.witness.Pass184
		g.page=""
	var k:int=job.KEY if cloak or s.current() in [184,214,216,222,228] else job.TRACE
	var event:="secret" if s.current()==173 else "chest"
	var steps:Array=[2,0,0,1] if side else [0,1,1,2]
	if s.current()==173:steps=[2,2,0] if side else [1,1,0]
	if s.current()==175:steps=[5,5,4] if side else [3,4,3]
	if s.current()==206:
		k=job.job(s)
		event="secret" if s.tracing else "chest"
		steps=([0,0,0,3] if side else [3,1,3]) if s.tracing else ([2,2,0] if side else [0,1,1,0])
	if s.current()==222:
		event="secret"
		steps=[0,2,0] if side else [0,1,0,0]
	if s.current()==224:steps=[3,5,5] if side else [3,4,3,4]
	if s.current()==228:steps=[0,2,2] if side else [0,1,1,0]
	if s.current()==219:steps=[4,6,4,4] if side else [4,5,5]
	if s.current()==216:
		event="secret"
		steps=[0,2,0,2] if side else [0,1,0,0]
	if s.current()==214:steps=[0,5,5,5,0] if side else ([0,1,2,0] if layout%2 else [0,2,1,0])
	if s.current()==215:
		event="secret"
		steps=[3,5,4] if side else [3,4,3,3]
	if s.current()==208:steps=[3,5,4,5] if side else [3,4,4]
	if s.current()==201:steps=[1,1] if side else [0,1,0]
	if s.current()==198:
		event="secret"
		steps=[3,3] if side else [2,3]
	if s.current()==194:
		event="secret"
		k=job.KEY
		steps=[1,2,1,0] if side else [0,0,1]
	if s.current()==189:
		event="secret"
		steps=[4,4] if side else [3,3,3,4,5]
	if s.current()==187:
		k=job.job(s)
		event="chest" if s.tracing else "secret"
		steps=[2,side] if s.tracing else ([0,2,1,0] if side else [1,1,0])
	if s.current()==184:steps=[1,2,1,2] if side else [0,2,2,0]
	if s.current()==180:steps=[4,5,4,5] if side else [3,5,3,5]
	s.count=0
	s.witness.history.erase(k)
	s.witness.progress.erase(k)
	l.marks.clear()
	job.install(l)
	var first:String=job.SITES[steps[0]]
	at(first)
	job.use(l,first)
	verify(not job.stage(s,k) and job.route(l)==event,"no tools before the lock")
	l._mark(event)
	s.signal_event(event,l.region,"")
	verify(not s.ready() and not s.witness.history.has(k),"the lock is only access")
	if s.current() in [214,215,216,219,222,224,228]:
		verify(job.route(l)==first and not job.stage(s,k),"start at the object, not at the open lock "+str(layout))
	g.hero.position=Vector3(60,0,60)
	job.use(l,first)
	verify(not job.stage(s,k),"stay near the tool")
	for j in steps.size():
		var tool:String=job.SITES[steps[j]]
		if s.current()!=215 or side or j!=3:at(tool)
		if s.current()==228 and j==2:
			var p:Vector2=l.sites[tool].pos
			job.tick_local(l,2.)
			job.use(l,tool)
			verify(not s.ready() and job.stage(s,k)==2+2*side,"no gift while blocking the basket or the knife")
			if side:
				var envoy:Vector2=l.sites[job.SITES[0]].pos
				verify(p.distance_to(envoy)>2.1 and not l.nav.plan(p,envoy).is_empty(),"room for the cat "+str(layout))
				at(job.SITES[0])
				job.tick_local(l,2.)
				at(tool)
			else:
				for step in 13:
					var a:=PI*step/12.
					mine_step(p+Vector2(-cos(a),sin(a))*.72,job,.02,layout)
			verify(l.sites[tool].ready,"gift ready "+str([layout,side]))
		if s.current()==224 and j==2:
			if side:
				job.use(l,tool)
				verify(job.stage(s,k)==1 and not s.ready(),"a taut seam breaks")
				job.use(l,tool)
				job.tick_local(l,2.)
				verify(l.sites[tool].ready,"name can be pulled free")
			else:
				job.use(l,job.SITES[4])
				verify(job.stage(s,k)==2 and not s.ready(),"one lock cannot protect the ransom")
		if s.current()==222 and j>=2:
			var before:int=job.stage(s,k)
			job.use(l,tool)
			verify(not s.ready() and job.stage(s,k)==before,"no release at the centre or before the counterweight rises")
			if side:
				job.tick_local(l,2.)
				verify(l.sites[tool].ready,"counterweight reaches the brass mark")
			else:
				var d:=1 if (layout+j)%2 else -1
				var edge:Vector2=l.sites[tool].pos+Vector2.RIGHT*.5*d
				verify(l.valid(edge,.345) and l.clear_path(l.sites[tool].pos,edge,.345),"reach hinge "+str(layout))
				g.hero.position=Vector3(edge.x,0.,edge.y)
				job.tick_local(l,1./60.)
		if s.current()==219 and j==2:
			job.use(l,tool)
			verify(not s.ready() and job.stage(s,k)==(3 if side else 2),"a loose edge cannot count")
			if side:
				for d in [-1,1]:
					var edge:Vector2=l.sites[tool].pos+Vector2.RIGHT*.47*d
					verify(l.valid(edge,.345) and l.clear_path(l.sites[tool].pos,edge,.345),"reach ticket slot "+str(layout))
					g.hero.position=Vector3(edge.x,0.,edge.y)
					job.tick_local(l,1./60.)
				verify(l.sites[tool].edge==3,"both edges under the carbon")
			else:
				job.tick_local(l,1.)
				verify(l.sites[tool].ready,"crease at 90 degrees")
		if s.current()==216 and j==3:
			job.use(l,tool)
			verify(not s.ready() and job.stage(s,k)==(5 if side else 3),"no immediate pull")
			if side:
				var drum:Vector2=l.sites[tool].pos
				var prev:=drum
				for step in 17:
					var pos:=drum+Vector2.from_angle(step*TAU/16.)*.61
					verify(l.valid(pos,.345) and l.clear_path(prev,pos,.345),"space to wind the drum "+str([layout,step]))
					g.hero.position=Vector3(pos.x,0.,pos.y)
					job.tick_local(l,1./60.)
					prev=pos
			else:job.tick_local(l,2.)
			verify(l.sites[tool].ready,"release the pick "+str([layout,side]))
		job.use(l,tool)
		if cloak and not side and j==1:job.tick(l,3.)
		if s.current()==215 and not side and j==2:
			job.use(l,tool)
			verify(job.stage(s,k)==3 and not s.ready(),"step on the lever first")
			var heel:Vector2=l.sites[tool].pos+Vector2(.48,0.)
			verify(l.valid(heel,.345) and l.clear_path(l.sites[tool].pos,heel,.345),"reach the lever heel "+str(layout))
			g.hero.position.x+=.48
			job.tick_local(l,1./60.)
			verify(l.sites[tool].landed,"lever responds to weight")
		if s.current()==214 and side and j in [1,2]:
			if j==1:
				job.use(l,tool)
				verify(job.stage(s,k)==5,"compressed bellows cannot be pumped twice")
			job.tick_local(l,1.3)
		if s.current()==206 and not s.tracing and side and not j:
			var wet:int=job.stage(s,k)
			job.use(l,tool)
			verify(wet>0 and job.stage(s,k)==wet,"hot wax cannot record the mark")
			job.tick(l,1.5)
		if s.current()==201 and side and not j:
			job.use(l,tool)
			verify(job.stage(s,k)==3 and not l.sites[tool].open,"do not extract the spring early")
			job.tick_local(l,1.5)
		if s.current()==198 and side and not j:
			job.use(l,tool)
			verify(job.stage(s,k)==2 and not l.sites[tool].aligned,"wait for the chute")
			job.tick(l,1.8)
		if s.current()==194 and not side and not j:
			job.use(l,tool)
			verify(job.stage(s)==1 and not l.sites[tool].aligned,"do not pin closed crystal")
			job.tick(l,.625)
			verify(l.sites[tool].aligned,"quarter turn opens the frame")
		if s.current()==189:
			if side and j==0:
				job.use(l,tool)
				verify(job.stage(s,k)==4 and not l.sites[tool].open,"cannot tie a taut chain")
				job.tick(l,1.9)
				verify(l.sites[tool].open,"slack after a half turn")
			if not side and j==2:
				at(job.SITES[5])
				job.use(l,job.SITES[5])
				verify(job.stage(s,k)==3 and not s.ready(),"remove one excess link first")
		if s.current()==187 and not s.tracing:
			if not side and not j:
				job.use(l,tool)
				verify(job.stage(s)==1 and not l.sites[tool].aligned,"early clamp fails")
				job.tick(l,1.15)
				verify(l.sites[tool].aligned,"cleaner reached notch")
			if side and j==2:
				var dog:String=job.SITES[0]
				at(dog)
				job.tick(l,.9)
				job.use(l,dog)
				verify(job.stage(s)==5 and l.sites[dog].nose<1.,"dog needs time")
				g.hero.position=Vector3(60,0,60)
				job.tick(l,.1)
				verify(l.sites[dog].nose==0.,"dog stops when alone")
				at(dog)
				job.tick(l,2.6)
		if s.current()==184 and j==1:
			at(job.SITES[1 if side else 2])
			job.use(l,job.SITES[1 if side else 2])
			verify(job.stage(s,k)==(5 if side else 2),"no early lock or peel")
			if side:
				job.tick(l,1.25)
				verify(l.sites[job.SITES[1]].aligned,"align ray")
			else:
				job.tick(l,.8)
				g.hero.position=Vector3(60,0,60)
				job.tick(l,.1)
				verify(l.sites[tool].soak==0.,"dry clay away from the table")
				at(tool)
				job.tick(l,2.)
		if s.current()==180 and side and j==1:
			at(job.SITES[4])
			job.use(l,job.SITES[4])
			verify(job.stage(s,k)==5,"press must not work in the raised position")
			job.tick(l,1.5)
			verify(l.sites[job.SITES[4]].down,"press must reach the tag")
		if j+1<steps.size():
			var n:int=job.stage(s,k)
			verify(n>0 and not s.ready() and not s.witness.history.has(k),"no intermediate credit")
			var cfg:=ConfigFile.new()
			s.witness.write(cfg)
			s.witness.read_save(cfg)
			verify(job.stage(s,k)==n,"resume at the quay")
			if s.current() in [214,215,216,219,222,224,228]:
				var next:String=job.route(l)
				verify(next in job.SITES and l.sites.has(next) and (next==tool or not l.nav.plan(l.sites[tool].pos,l.sites[next].pos).is_empty()),"walk to the next tool "+str([layout,n,next]))
	verify(s.ready() and s.witness.history.get(k)==[l.region,"dungeon",side],"resolve in place "+str(layout))
	job.use(l,job.SITES[steps.back()])
	verify(s.count==1 and not s.witness.progress.has(k) and s.witness.history.get(k)==[l.region,"dungeon",side],"unique result")
	s.witness.history.erase(k)
	if s.current()==180:tags180+=1
	if s.current()==184:passes184+=1
	if s.current()==187:hounds187+=1
	if s.current()==208:coals208+=1
	if s.current()==214:vessels214+=1
	if s.current()==215:eyes215+=1
	if s.current()==216:picks216+=1
	if s.current()==219:tickets219+=1
	if s.current()==224:deals224+=1
	if s.current()==228:tributes228+=1
	if s.current()==222:doors222+=1
	if s.current()==206:souls206+=1
	if s.current()==201:locks201+=1
	if s.current()==198:slopes198+=1
	if s.current()==194:crystals194+=1
	if s.current()==189:chains189+=1
	if not layout:finished+=1

func exercise_watch(side:int,layout:int):
	var bead:bool=s.current()==246
	var job=s.witness.Ruby246 if bead else s.witness.Hunters248
	var k:int=job.TRACE
	var seal:="chest" if bead else "secret"
	var target:String=job.SITES[1]
	var p:Vector2=l.sites[target].pos
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	at(target)
	job.use(l,target)
	verify(not job.stage(s,k) and job.route(l)==seal,"first open "+seal)
	l._mark(seal)
	s.signal_event(seal,35,"")
	verify(not s.ready() and job.route(l)==target,"no credit for "+seal)
	job.use(l,target)
	mine_resume(job,1,1)
	mine_step(p+Vector2.RIGHT*(.55 if side else -.55),job,.05,layout)
	job.use(l,target)
	mine_resume(job,(4 if bead else 3) if side else 2,1)
	mine_step(p,job,.02,layout)
	job.use(l,target)
	verify(not s.ready(),"cannot skip the tool")
	if bead:
		if side:
			for j in [layout%2,1-layout%2,2]:mine_step(p+job.MARKS[j],job,.1,layout)
		else:
			mine_step(p,job,.96,layout)
			job.use(l,target)
			mine_resume(job,3,1)
			mine_step(p,job,1.,layout)
		jewels246+=1
	elif side:
		mine_step(p,job,1.78,layout)
		job.use(l,target)
		mine_resume(job,5,1)
		mine_step(p+Vector2.UP*.56,job,.1,layout)
		mine_step(p+Vector2.LEFT*.56,job,.1,layout)
		wheels248+=1
	else:
		mine_step(p+Vector2.LEFT*.55,job,1.4,layout)
		job.use(l,target)
		mine_resume(job,4,1)
		mine_step(p+Vector2.RIGHT*.55,job,1.4,layout)
		wheels248+=1
	job.use(l,target)
	verify(s.ready() and s.witness.history.get(k)==[35,"dungeon",side] and not s.witness.progress.has(k),"remember "+str([k,layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.SIGNS[side],"one clue only "+target)
	s.witness.history.erase(k)
	if not layout:finished+=1

func exercise_water(side:int,layout:int):
	var fairy:bool=s.current()==249
	var job=s.witness.Fairy249 if fairy else s.witness.Bloom250
	var k:int=job.KEY
	var target:String=job.SITES[0]
	var p:Vector2=l.sites[target].pos
	g.page=""
	s.count=0
	l.marks.clear()
	job.install(l)
	at(target)
	if fairy:
		job.use(l,target)
		verify(not job.stage(s,k) and job.route(l)=="secret","rill behind grille")
		l._mark("secret")
		s.signal_event("secret",35,"")
	else:
		s.signal_event("dungeon",35,"0")
	verify(not s.ready() and job.route(l)==target,"the room alone gives no credit "+target)
	job.use(l,target)
	mine_resume(job,1,0)
	if fairy:
		mine_step(p+Vector2.RIGHT*(.55 if side else -.55),job,.05,layout)
		job.use(l,target)
		mine_resume(job,2+side,0)
		mine_step(p,job,.05,layout)
		job.use(l,target)
		verify(job.stage(s,k)==2+side,"no dry wick or empty sluice")
		if side:
			mine_step(p+Vector2.UP*.55,job,1.,layout)
			mine_step(p,job,.05,layout)
			job.use(l,target)
			verify(job.stage(s,k)==3,"overfilled sluice")
			mine_step(p+Vector2.DOWN*.55,job,.35,layout)
			mine_step(p,job,.05,layout)
		else:mine_step(p+Vector2.DOWN*.55,job,1.4,layout)
		job.use(l,target)
		mine_resume(job,4+side,0)
		if side:mine_step(p+Vector2.DOWN*.55,job,.05,layout)
		else:
			for peg in job.PEGS:mine_step(p+peg,job,.05,layout)
		job.use(l,target)
		channels249+=1
	else:
		var total:=0
		for idx in ([1,1,1] if side else [0,0,2]):
			mine_step(p+job.OFFSETS[idx],job,.05,layout)
			job.use(l,target)
			verify(l.sites[target].cup==job.CUPS[idx] and not s.ready(),"carry cup to root")
			mine_step(p+job.ROOT,job,.05,layout)
			job.use(l,target)
			total+=job.CUPS[idx]
			if total<9:mine_resume(job,total,0)
		roots250+=1
	verify(s.ready() and s.witness.history.get(k)==[35,"dungeon",side] and not s.witness.progress.has(k),"remember "+str([k,layout,side]))
	g.notice=""
	job.use(l,target)
	verify(s.count==1 and g.notice==job.AFTER[side],"only one result "+target)
	s.witness.history.erase(k)
	if not layout:finished+=1

func run_plan(layout:int):
	var id:int=s.goal()[1]
	# Project each replay plan. At layout zero also build the actual
	# gallery for each region, including physical props and the hatch.
	l.root=Node3D.new()
	l.region=id
	l.sites.clear()
	l.marks.clear()
	s.count=0
	var leash:bool=s.witness.Leash.live(s)
	var quay:bool=s.current() in [172,173,175,180,184,187,189,194,198,201,206,208,214,215,216,219,222,224,228]
	var bell:bool=s.witness.Bell169.live(s)
	var shoring:bool=s.witness.Shoring167.live(s)
	l.level=2 if leash else 0
	var code:int=id*13+layout+1000*l.level
	if not profiles.has(code):
		var data:Dictionary=l.hollows.build(l.root,id,l.level,0) if layout==0 else Plan.new(id,l.level,layout).result
		profiles[code]=data
		plans+=1
	l.data=profiles[code]
	l.nav.setup(l.data)
	l.nav.walls.append(l.data.gate)
	for k in l.data.sites:l.sites[k.key]=k
	l.sites.draft={"pos":Chamber.new()._threshold(l)}
	f.reset()
	var acid:bool=s.witness.Acid.live(s)
	var winch:bool=f.Winch.live(s)
	var sluice:bool=s.witness.Sluice.live(s)
	var manifest:bool=s.witness.Manifest.live(s)
	var lock:bool=s.witness.Lock148.live(s)
	var patrol:bool=s.witness.Lower.live(s)
	var sediment:bool=s.witness.Sediment.live(s)
	var labels:Array=[Fit.PASS,Fit.PLACE]
	if s.current() in [266,267]:
		s.witness.history[1036]=[0,"dungeon",layout%2]
		s.witness.history[1037]=[0,"dungeon",1-layout%2]
		s.witness.history[1056]=[0,"dungeon",layout%2]
		s.witness.Coin259.install(l)
		s.witness.Gear264.install(l)
		if s.current()==267:s.witness.history[1065]=[0,"dungeon",1-layout%2]
		s.witness.Net266.install(l)
		if s.current()==267:s.witness.Nut267.install(l)
		labels=[s.witness.Net266.SITES[1] if s.current()==266 else s.witness.Nut267.SITES[0]]
	elif s.current()==264:
		s.witness.history[1036]=[0,"dungeon",layout%2]
		s.witness.history[1037]=[0,"dungeon",1-layout%2]
		s.witness.Coin259.install(l)
		s.witness.Gear264.install(l)
		labels=[s.witness.Gear264.SITES[0]]
	elif s.current()==259:
		s.witness.history[1036]=[0,"dungeon",layout%2]
		s.witness.Coin259.install(l)
		labels=s.witness.Coin259.SITES
	elif s.current() in [228,229,230]:
		s.witness.history[908]=[12,"dungeon",layout%2]
		s.witness.history[909]=[12,"dungeon",1-layout%2]
		s.witness.Vein227.install(l)
		verify(l.sites.has_all(s.witness.Vein227.SITES.slice(2)),"sieve and vent remain "+str(layout))
		if s.current()>228:s.witness.history[912]=[12,"dungeon",layout%2]
		s.witness.Tribute228.install(l)
		labels=s.witness.Tribute228.SITES.slice(0,3)
		if s.current()>228:
			verify(l.sites.has_all(labels),"the tribute remains in the gallery")
			if s.current()==230:s.witness.history[916]=[12,"dungeon",1-layout%2]
			s.witness.Power229.install(l)
			labels=s.witness.Power229.SITES.slice(0,2)
		if s.current()==230:
			verify(l.sites.has(labels[0]) and not l.sites.has(labels[1]),"only the distributor remains")
			# After the opposite objective both tools coexist on this floor.
			s.witness.history[920 if s.tracing else 921]=[12,"dungeon",layout%2]
			s.witness.Sign230.install(l)
			labels=s.witness.Sign230.SITES
	elif s.current()==227:
		# The feather revisits both sample sites after the main outcome.
		if s.tracing:
			s.witness.history[908]=[12,"dungeon",layout%2]
			s.witness.progress[909]=3
		s.witness.Vein227.install(l)
		labels=s.witness.Vein227.SITES.slice(0,4 if s.tracing else 3)
		s.witness.progress.erase(909)
	elif s.current() in [224,233,237,239,240,243,252,253,255]:
		s.witness.history[888]=[34,"dungeon",layout%2]
		s.witness.Door222.install(l)
		verify(l.sites.has_all(s.witness.Door222.SITES.slice(0,3)),"service stair stays in the nave "+str(layout))
		if s.current() in [233,237,239,240,243,252,253,255]:s.witness.history[897]=[34,"dungeon",1-layout%2]
		s.witness.Deal224.install(l)
		labels=s.witness.Deal224.SITES.slice(3)
		if s.current() in [233,237,239,240,243,252,253,255]:
			if s.current() in [237,239,240,243,252,253,255]:s.witness.history[933]=[34,"dungeon",layout%2]
			verify(l.sites.has_all(labels),"ransom beside clock "+str(layout))
			s.witness.Hour233.install(l)
			labels=s.witness.Hour233.SITES.slice(2)
		if s.current() in [237,239,240,243,252,253,255]:
			if s.current() in [239,240,243,252,253,255]:
				s.witness.history[948]=[34,"dungeon",layout%2]
				s.witness.history[949]=[34,"dungeon",1-layout%2]
			verify(l.sites.has_all(labels),"old clock remains beside the circuit")
			s.witness.Reserve237.install(l)
			labels=s.witness.Reserve237.SITES
		if s.current() in [239,240,243,252,253,255]:
			if s.current() in [240,243,252,253,255]:s.witness.history[957]=[34,"dungeon",layout%2]
			verify(l.sites.has_all(labels),"circuit survives beside the bolt")
			s.witness.Last239.install(l)
			labels=s.witness.Last239.SITES.slice(1)
		if s.current() in [240,243,252,253,255]:
			if s.current() in [243,252,253,255]:s.witness.history[961]=[34,"dungeon",1-layout%2]
			verify(l.sites.has_all(labels),"the bolt remains beside the cage")
			s.witness.Cage240.install(l)
			labels=s.witness.Cage240.SITES.slice(2)
		if s.current() in [243,252,253,255]:
			verify(l.sites.has_all(labels),"the cage and the latch share the nave")
			if s.current()>=252:s.witness.history[973]=[34,"dungeon",layout%2]
			s.witness.Shad243.install(l)
			labels=s.witness.Shad243.SITES.slice(1)
			var latch:Vector2=s.witness.Shad243.place(l,true)
			l.nav.walls.erase(l.data.gate)
			l.nav.grids.clear()
			verify(s.witness.Shad243.place(l,true)==latch,"same catch after opening the grate "+str(layout))
			verify(not l.nav.walls.has(l.data.gate) and not l.nav.plan(l.data.start,l.sites.relic.pos).is_empty(),"planning a catch cannot relock the relic")
			l.nav.walls.append(l.data.gate)
			l.nav.grids.clear()
		if s.current()>=252:
			verify(l.sites.has_all(labels),"keep the open latch beside the spare cell")
			if s.current()>252:s.witness.history[1008]=[34,"dungeon",layout%2]
			s.witness.Spark252.install(l)
			labels=s.witness.Spark252.SITES.slice(0,1)
		if s.current()>=253:
			verify(l.sites.has_all(labels),"spare cell survives beside the clock")
			if s.current()==255:s.witness.history[1012]=[34,"dungeon",1-layout%2]
			s.witness.Pendulum253.install(l)
			labels.append(s.witness.Pendulum253.SITES[0])
		if s.current()==255:
			verify(l.sites.has_all(labels),"the cell and clock remain beside the braces")
			s.witness.history[1020]=[34,"dungeon",layout%2]
			s.witness.Braces255.install(l)
			labels=s.witness.Braces255.SITES
	elif s.current()==222:
		s.witness.Door222.install(l)
		labels=s.witness.Door222.SITES.slice(0,3)
	elif s.current()==219:
		s.witness.history[864]=[8,"dungeon",layout%2]
		s.witness.Pick216.install(l)
		verify(l.sites.has_all(s.witness.Pick216.SITES.slice(0,3)),"earlier mining equipment remains "+str(layout))
		s.witness.Ticket219.install(l)
		labels=s.witness.Ticket219.SITES.slice(4)
	elif s.current()==216:
		s.witness.Pick216.install(l)
		labels=s.witness.Pick216.SITES.slice(0,3)
	elif s.current() in [214,215]:
		# Include the old rescue supports and the vessel when finding
		# room for the roots. Match the order used when entering the floor.
		s.witness.history[668]=[16,"dungeon",0]
		s.witness.history[669]=[16,"dungeon",1]
		if s.current()==215:s.witness.history[856]=[16,"dungeon",0]
		s.witness.Vessel214.install(l)
		labels=[]
		for i in s.witness.Vessel214.BELOW:labels.append(s.witness.Vessel214.SITES[i])
		if s.current()==215:
			verify(l.sites.has_all(labels),"vessel survives the return "+str(layout))
			s.witness.Eyes215.install(l)
			labels=s.witness.Eyes215.SITES.slice(3)
		s.witness.Shoring167.install(l)
		verify(l.sites.has_all(s.witness.Shoring167.SITES),"rescue equipment remains "+str(layout))
	elif s.current()==208:
		s.witness.history[824]=[30,"dungeon",0]
		s.witness.history[825]=[30,"dungeon",1]
		s.witness.Soul206.install(l)
		verify(l.sites.has_all(s.witness.Soul206.SITES),"scales remain in the gallery")
		s.witness.Ember208.install(l)
		labels=s.witness.Ember208.SITES.slice(3)
	elif s.current()==206:
		s.witness.Soul206.install(l)
		labels=s.witness.Soul206.SITES
	elif s.current()==201:
		s.witness.Wing201.install(l)
		labels=s.witness.Wing201.SITES
	elif s.current()==198:
		s.witness.Order198.install(l)
		labels=s.witness.Order198.SITES.slice(2)
	elif s.current()==194:
		s.witness.Crystal194.install(l)
		labels=s.witness.Crystal194.SITES
	elif s.current() in [246,248,249,250]:
		s.witness.history[757]=[35,"dungeon",layout%2]
		s.witness.Chain189.install(l)
		verify(l.sites.has_all(s.witness.Chain189.SITES.slice(3)),"old chain remains")
		if s.current()>=248:s.witness.history[985]=[35,"dungeon",1-layout%2]
		if s.current()>=249:s.witness.history[993]=[35,"dungeon",layout%2]
		if s.current()==250:s.witness.history[996]=[35,"dungeon",1-layout%2]
		s.witness.Ruby246.install(l)
		labels=[s.witness.Ruby246.SITES[1]]
		if s.current()>=248:
			s.witness.Hunters248.install(l)
			labels.append(s.witness.Hunters248.SITES[1])
		if s.current()>=249:
			s.witness.Fairy249.install(l)
			labels.append(s.witness.Fairy249.SITES[0])
		if s.current()==250:
			s.witness.Bloom250.install(l)
			labels.append(s.witness.Bloom250.SITES[0])
	elif s.current()==189:
		s.witness.Chain189.install(l)
		labels=s.witness.Chain189.SITES.slice(3)
	elif s.current()==187:
		s.witness.Hound187.install(l)
		labels=s.witness.Hound187.SITES
	elif s.current()==180:
		s.witness.Frame180.install(l)
		labels=s.witness.Frame180.SITES.slice(3)
	elif s.current()==184:
		s.witness.Pass184.install(l)
		labels=s.witness.Pass184.SITES.slice(0,3)
	elif quay:
		if s.current()==175:s.witness.history[692]=[21,"dungeon",1]
		if s.current() in [173,175]:s.witness.history[688]=[21,"dungeon",0]
		s.witness.Cloak172.install(l)
		labels=s.witness.Cloak172.SITES.slice(0,3)
		if s.current() in [173,175]:
			verify(l.sites.has_all(labels),"earlier cloak survives")
			s.witness.Rescue173.install(l)
			labels=s.witness.Rescue173.SITES
		if s.current()==175:
			verify(l.sites.has_all(labels),"the pool remains accessible")
			s.witness.Crew175.install(l)
			labels=s.witness.Crew175.SITES.slice(3)
	elif bell:
		s.witness.Bell169.install(l)
		labels=s.witness.Bell169.SITES
	elif shoring:
		s.witness.Shoring167.install(l)
		labels=s.witness.Shoring167.SITES
	elif leash:
		s.main_count=0
		s.witness.Leash.install(l)
		verify(not l.sites.has(s.witness.Leash.SITES[0]) and s.witness.Leash.route(l)=="boss","keeper before tether")
		s.main_count=1
		s.witness.Leash.install(l)
		labels=s.witness.Leash.SITES
	elif acid:
		# Revisit the kiln with both sets of historical props still present.
		s.witness.history[628]=[10,"dungeon",0]
		s.witness.history[644]=[10,"dungeon",1]
		s.witness.Sluice.install(l)
		s.witness.Pin.install(l)
		s.witness.Acid.install(l)
		verify(l.sites.has_all(s.witness.Pin.SITES) and l.sites.has_all(s.witness.Sluice.SITES),"preserve earlier stations "+str(layout))
		labels=s.witness.Acid.SITES
	elif winch:
		f.Winch.install(l)
		labels=f.Winch.SITES
	elif sluice:
		s.witness.Sluice.install(l)
		labels=s.witness.Sluice.SITES
	elif manifest:
		s.witness.Manifest.install(l)
		labels=s.witness.Manifest.SITES
	elif sediment:
		s.witness.Sediment.install(l)
		labels=s.witness.Sediment.SITES
	elif patrol:
		# Both guards use global transforms when assigned to a post.
		root.add_child(l.root)
		s.witness.Lower.install(l)
		labels=s.witness.Lower.SITES
	elif lock:
		s.witness.Lock148.install(l)
		labels=s.witness.Lock148.SITES
	else:
		f.install(l)
		if f.key(s)==Fit.Cradle83.CORE:labels.append_array([Fit.Cradle83.WINCH,Fit.Cradle83.PORTER])
		if f.key(s) in [Fit.Burrow.SCENT,Fit.Burrow.SHELL]:
			labels.append(Fit.Burrow.HIDE)
			labels.append(Fit.Burrow.EDGE if f.key(s)==Fit.Burrow.SCENT else Fit.Burrow.PAW)
	for label in labels:
		if not l.sites.has(label):
			verify(false,"missing "+label)
			continue
		var p:Vector2=l.sites[label].pos
		var obj:MeshInstance3D=l.sites[label].node
		verify(not obj.cast_shadow and obj.mesh.get_surface_count()==1 and obj.mesh.get_aabb().is_finite(),"model")
		farthest=maxi(farthest,obj.mesh.surface_get_array_index_len(0)/3)
		for other in l.sites:
			if other==label:continue
			var d:=p.distance_to(l.sites[other].pos)
			nearest=minf(nearest,d)
			verify(d>.95,"overlap "+other+" "+str(layout))
		verify(l.valid(p,.345) and not l.nav.plan(l.data.start,p).is_empty(),"reach "+label)
		for x in l.data.traps:verify(p.distance_to(x)>1.23,"trap "+str(layout))
		markers+=1
	verify(l.nav.plan(l.data.start,l.sites.relic.pos).is_empty(),"grille")
	if s.current() in [246,248,249,250]:
		if l.sites.has_all(labels):
			for side in 2:
				if s.current()>=249:exercise_water(side,layout)
				else:exercise_watch(side,layout)
		for k in [757,985,993,996,1000]:s.witness.history.erase(k)
	elif s.current() in [266,267]:
		if l.sites.has_all(labels):
			for side in 2:
				if s.current()==266:exercise_net(side,layout)
				else:exercise_nut(side,layout)
		for k in [1036,1037,1056,1065]:s.witness.history.erase(k)
	elif s.current()==264:
		if l.sites.has_all(labels):
			for side in 2:exercise_shaft(side,layout)
		for k in [1036,1037]:s.witness.history.erase(k)
	elif s.current()==259:
		if l.sites.has_all(labels):
			var gate:Vector2=l.sites[labels[0]].pos
			var slot:Vector2=l.sites[labels[1]].pos
			var coin=s.witness.Coin259
			l.nav.walls.erase(l.data.gate)
			l.nav.grids.clear()
			verify(coin.place(l,coin.KEY)==gate and coin.place(l,coin.TRACE)==slot,"fixed coin tools behind the open grille "+str(layout))
			verify(not l.nav.walls.has(l.data.gate) and not l.nav.plan(l.data.start,l.sites.relic.pos).is_empty(),"the second slot cannot close the relic")
			l.nav.walls.append(l.data.gate)
			l.nav.grids.clear()
			for side in 2:exercise_coin(side,layout)
			s.witness.history.erase(1036)
			s.witness.history[1037]=[0,"dungeon",1-layout%2]
			s.tracing=false
			for side in 2:exercise_coin(side,layout)
			s.tracing=true
			verify(l.sites[labels[0]].pos==gate and l.sites[labels[1]].pos==slot,"gate and slot stay put")
		for k in [1036,1037]:s.witness.history.erase(k)
	elif s.current()==255:
		# The chest is the fitting lead. Also test its companion, the floor
		# objective, on the same map without counting it as another fitting.
		if l.sites.has_all(labels):
			var arch:Vector2=l.sites[labels[0]].pos
			var plumb:Vector2=l.sites[labels[1]].pos
			for side in 2:exercise_braces(side,layout)
			s.witness.history.erase(1020)
			s.witness.history[1021]=[34,"dungeon",1-layout%2]
			s.tracing=false
			for side in 2:exercise_braces(side,layout)
			s.tracing=true
			verify(l.sites[labels[0]].pos==arch and l.sites[labels[1]].pos==plumb,"keep positions across leads")
		for k in [888,897,933,948,949,957,961,973,1008,1012,1020,1021]:s.witness.history.erase(k)
	elif s.current()==253:
		if l.sites.has_all(labels):
			for side in 2:exercise_pendulum(side,layout)
		for k in [888,897,933,948,949,957,961,973,1008]:s.witness.history.erase(k)
	elif s.current()==252:
		if l.sites.has_all(labels):
			for side in 2:exercise_spark(side,layout)
		for k in [888,897,933,948,949,957,961,973]:s.witness.history.erase(k)
	elif s.current()==243:
		if l.sites.has_all(labels):
			for side in 2:exercise_catch(side,layout)
		for k in [888,897,933,948,949,957,961]:s.witness.history.erase(k)
	elif s.current()==240:
		if l.sites.has_all(labels):
			for side in 2:exercise_cage(side,layout)
		for k in [888,897,933,948,949,957]:s.witness.history.erase(k)
	elif s.current()==239:
		if l.sites.has_all(labels):
			for side in 2:exercise_bolt(side,layout)
		for k in [888,897,933,948,949]:s.witness.history.erase(k)
	elif s.current()==237:
		if l.sites.has_all(labels):
			for side in 2:exercise_reserve(side,layout)
		for k in [888,897,933]:s.witness.history.erase(k)
	elif s.current()==233:
		if l.sites.has_all(labels):
			for side in 2:exercise_clock(side,layout)
		for k in [888,897]:s.witness.history.erase(k)
	elif s.current() in [229,230]:
		if l.sites.has_all(labels):
			for side in 2:
				if s.current()==229:exercise_power(side,layout)
				else:exercise_sign(side,layout)
		for k in [908,909,912,916,920,921]:s.witness.history.erase(k)
	elif s.current()==227:
		if l.sites.has_all(labels):
			for side in 2:exercise_vein(side,layout)
		s.witness.history.erase(908)
	elif quay:
		if l.sites.has_all(labels):
			for side in 2:exercise_quay(side,layout)
		s.witness.history.erase(688)
		s.witness.history.erase(692)
		if s.current()==224:s.witness.history.erase(888)
		if s.current()==228:
			for k in [908,909]:s.witness.history.erase(k)
		if s.current()==219:s.witness.history.erase(864)
		if s.current() in [214,215]:
			for k in [668,669,856]:s.witness.history.erase(k)
	elif bell:
		if l.sites.has_all(labels):
			for side in 2:exercise_bell(side,layout)
	elif shoring:
		if l.sites.has_all(labels):
			for side in 2:exercise_shoring(side,layout)
	elif not layout:
		for choice in [false,true]:
			if leash:
				if l.sites.has_all(labels):exercise_leash(int(choice))
			elif acid:
				if l.sites.has_all(labels):exercise_acid(int(choice))
			elif winch:
				if l.sites.has_all(labels):exercise_winch(int(choice))
			elif sluice:
				if l.sites.has_all(labels):exercise_sluice(int(choice))
			elif manifest:
				if l.sites.has_all(labels):exercise_manifest(int(choice))
			elif sediment:
				if l.sites.has_all(labels):
					for hunt in 2:exercise_sediment(hunt,int(choice))
			elif patrol:
				if l.sites.has_all(labels):exercise_patrol(int(choice))
			elif lock:
				if l.sites.has_all(labels):exercise_lock(int(choice))
			else:exercise(choice)
	if leash:
		s.main_count=0
		s.witness.history.erase(644)
		s.witness.history.erase(645)
		l.level=0
	if acid:
		s.witness.history.erase(628)
		s.witness.history.erase(644)
	l.root.free()

func _initialize():run.call_deferred()

func run():
	s.setup(g)
	l.setup(g)
	l.kind="dungeon"
	l.active=true
	l.hollows=Halls.new()
	s.active=true
	s.view="chapter"
	for i in 270:
		s._prepare()
		for t in [false,true]:
			s.tracing=t
			if i in [251,252,253,255]:
				l.region=34
				l.annex=true
				verify(l.saga_site()=="backdoor","return from the side hall")
				l.annex=false
				l.kind="siege"
				verify(l.saga_site()=="battle","finish the siege before entering the district")
				l.kind="dungeon"
			if i==s.witness.Lower.ID and t:
				verify(s.witness.Lower.live(s) and s.goal()==["dungeon",s.witness.Lower.REGION,"0"],"patrol replaces lever")
			if i==154 and t:
				verify(s.witness.Sediment.live(s) and s.goal()==["dungeon",3,"0"],"sediment replaces the chest prism")
			if i==167:verify(s.witness.Shoring167.live(s) and s.goal()[0]==("chest" if t else "secret"),"shoring replaces both fittings")
			if i==169 and t:verify(s.witness.Bell169.live(s) and s.goal()[0]=="secret" and s.goal()[1]==7,"bell replaces hidden fitting")
			if i in [187,206,227,230,237] or (i in [172,184,194,214,216,222,228,229,249,250,252,253,264,267] and not t) or (i in [173,175,180,189,198,201,208,215,219,224,233,239,240,243,246,248,255,259,266] and t) or s.witness.Bell169.live(s) or s.witness.Shoring167.live(s) or s.witness.Leash.live(s) or s.witness.Acid.live(s) or f.Winch.live(s) or s.witness.Sluice.live(s) or s.witness.Manifest.live(s) or s.witness.Lock148.live(s) or s.witness.Lower.live(s) or s.witness.Sediment.live(s):
				verify(not f.enabled(s),"custom encounter replaces the old fitting")
				for j in 13:run_plan(j)
				tried+=1
				continue
			if not f.enabled(s):continue
			verify(not f.cargo(s).is_empty() and (t or Fit.ITEM.has(i)),"catalog")
			var style:int=f.family(s)
			styles[style]=styles.get(style,0)+1
			for j in 13:run_plan(j)
			tried+=1
		s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	g.hud.free()
	# Count the rill with the bead and wheel, then the root with all three.
	# The older chain remains in place but is counted only on its own lead.
	# Both outcomes per lead, with both balance settings for the scales.
	verify(rescues==2*2*13,"both answers to both underground objectives on all layouts")
	verify(samples227==2*13 and vents227==2*13 and tributes228==2*13,"sample, airflow and tribute outcomes on all mine layouts")
	verify(drives229==2*13 and slabs230==2*13 and pencils230==2*13,"both drives, inscriptions and pencil uses on each plan")
	verify(reserve237==4*13,"both reserve leads and both ways on every plan")
	verify(jewels246==26 and wheels248==26,"both bead and wheel results on every plan")
	verify(channels249==26 and roots250==26,"both rill and root outcomes on every plan")
	verify(pendulums253==26 and braces255==26 and plumbs255==26,"clock, arch and plumb on all layouts")
	verify(gates259==26 and slots259==26,"gate and second slot on all layouts")
	verify(sparks252==26,"storekeeper and journal on every plan")
	verify(catches243==2*13,"both latch outcomes on every plan")
	verify(cages240==2*13,"cage and impression on every plan")
	verify(bolts239==2*13,"cord and bolt on every plan")
	verify(clocks233==2*13,"both clock outcomes on every floor plan")
	verify(deals224==2*13,"both fates of the ransom on every floor plan")
	verify(doors222==2*13,"both service stair releases on every layout")
	verify(tickets219==2*13,"both ticket stubs on every mine layout")
	verify(picks216==2*13,"root and winch on every mine layout")
	verify(vessels214==2*13 and eyes215==2*13,"vessel and roots, both branches on every plan")
	verify(coals208==2*13,"both coal impressions on every plan")
	verify(souls206==4*13,"scales, wax, names and capacity on every layout")
	verify(locks201==2*13,"spring and casting on every plan")
	verify(slopes198==2*13,"wedge and chute on every plan")
	verify(crystals194==2*13,"lever and counterweights on every ice plan")
	verify(chains189==2*13,"both chain solutions on all Statue City layouts")
	verify(hounds187==4*13,"hound and cloth outcomes on every ice plan")
	verify(passes184==2*13,"both pass solutions in every South Castle plan")
	verify(tags180==2*13,"both tag outcomes in every Copper Bay plan")
	verify(peals==2*13,"both tides on all layouts")
	verify(shafts264==26,"both shaft tools on all layouts")
	verify(nets266==26 and nuts267==26,"nets and roots on all plans")
	verify(styles.size()==10 and tried==105 and finished==212 and markers==(9+57*2+25*3+14*4)*13,"coverage")
	print("FITTINGMAP34 ",tried," leads ",styles," solutions ",finished," shoring runs ",rescues," bell runs ",peals," copper tags ",tags180," yellow passes ",passes184," vessels ",vessels214," roots ",eyes215," picks ",picks216," samples ",samples227," vents ",vents227," tribute ",tributes228," drives ",drives229," slabs ",slabs230," pencils ",pencils230," reserve ",reserve237," beads ",jewels246," wheels ",wheels248," rills ",channels249," roots250 ",roots250," sparks ",sparks252," pendulums ",pendulums253," braces ",braces255," plumbs ",plumbs255," gates ",gates259," slots ",slots259," catches ",catches243," cages ",cages240," bolts ",bolts239," clocks ",clocks233," ransom ",deals224," stairs ",doors222," stubs ",tickets219," coal ",coals208," souls ",souls206," locks ",locks201," slopes ",slopes198," crystal ",crystals194," chains ",chains189," hounds ",hounds187," plans ",plans," anchors ",markers," min ",nearest," max triangles ",farthest," failed ",failed.size()," ",failed.slice(0,8))
	quit(int(not failed.is_empty()))
