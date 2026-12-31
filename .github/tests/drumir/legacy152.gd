extends SceneTree

# Synthetic profiles and physical-result fixtures only. ring152 and lower152
# cover the actual movements, touch inputs and choice of posts in world.tscn.
const Desk=preload("story15.gd")
const Transfer=preload("res://profiles/transfer.gd")
const Ring=preload("res://saga/ring152.gd")
const Lower=preload("res://saga/lower152.gd")
const FLANKS:=[0,1,2,3,6,7,10,11]
const PATROLS:=[0,1,2,3,4,5,6,8,10,16,17]
var game:=Desk.Reader.new()
var s=game.saga
var codec:=Transfer.new()
var checks:=0
var failures:=[]
var transfers:=0

func verify(ok:bool,reason:String):
	checks+=1
	if not ok:failures.append(reason)

func fixture():
	s.fresh()
	game.grants=0
	for i in 152:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.witness.history[600]=[20,"dungeon",0]
	s.witness.history[604]=[2,"city",0]
	s.witness.history[605]=[2,"dungeon",1]
	s.active=true
	s.paid=152
	s._prepare()
	s.open()

func cycle():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	var text:=codec.encode(cfg)
	var decoded:=codec.decode(text)
	verify(text.begins_with("DR34.") and decoded!=null,"DR34 codec")
	if decoded==null:return
	transfers+=1
	s.read_save(decoded)
	s.open()
	verify(s.witness.history.get(604)==[2,"city",0] and s.witness.history.get(605)==[2,"dungeon",1],"old watch and flash remain independent")

func mixed_progress():
	for flank in FLANKS:
		for patrol in PATROLS:
			for mode in 4:
				fixture()
				s.active=bool(mode&1)
				s.tracing=bool(mode&2)
				s.witness.progress={608:flank,609:patrol}
				cycle()
				verify(s.current()==152 and s.paid==152 and not s.ready() and s.decision==-1,"no accidental payment")
				verify(s.active==bool(mode&1) and s.tracing==bool(mode&2),"shelf and selected assignment")
				verify(Ring.stage(s)==flank and Lower.stage(s)==patrol,"both orders restored")
				verify(not s.witness.history.has(608) and not s.witness.history.has(609),"no fabricated decisions")
				s.signal_event("landmark",2,"")
				s.signal_event("secret",2,"")
				s.signal_event("dungeon",2,"0")
				verify(s.main_count==0 and s.trace_count==0 and not s.ready(),"old triggers cannot solve the new orders")
				verify(Ring.stage(s)==flank and Lower.stage(s)==patrol,"no orders lost at a door")

func outcome(flank:int,patrol:int,answer:int,first_main:bool):
	fixture()
	# Exercise signing and payment with real chapter commands but arrange the
	# two physical results directly in both possible completion orders.
	s.witness.progress={608:6+flank,609:5+patrol}
	if first_main:
		s.witness.history[608]=[2,"city",flank]
		s.witness.progress.erase(608)
		s.signal_event("landmark",2,"")
		verify(s.ready() and s.encounter()[0]=="read","siege first")
	s.command("saga_trace")
	cycle()
	verify(s.tracing and not s.ready() and s.main_count==int(first_main) and Lower.stage(s)==5+patrol,"orders remain separate")
	s.witness.history[609]=[2,"dungeon",patrol]
	s.witness.progress.erase(609)
	s.signal_event("dungeon",2,"0")
	s.signal_event("dungeon",2,"0")
	verify(s.ready() and s.trace_count==1 and not game.grants,"single patrol credit")
	cycle()
	s.command(["saga_trace","saga_care","saga_watch"][answer+1])
	cycle()
	verify(not s.tracing and s.decision==answer and s.ready()==first_main,"book answer never pays for a flank")
	if not first_main:
		verify(Ring.stage(s)==6+flank and not s.witness.history.has(608),"unpaid flank unchanged")
		s.witness.history[608]=[2,"city",flank]
		s.witness.progress.erase(608)
		s.signal_event("landmark",2,"")
	s.signal_event("landmark",2,"")
	cycle()
	verify(s.ready() and s.main_count==1 and s.encounter()==["read","Сообщить Лаиту",Ring.AFTER[flank]],"no old ordeal on physical result")
	s.command("saga_pick0")
	verify(s.receipt and s.paid==153 and game.grants==1,"pay once for both")
	cycle()
	s.command("saga_pick0")
	verify(s.receipt and s.awarded and game.grants==1 and s.current()==152,"receipt survives, no second payment")
	s.command("saga_next")
	cycle()
	verify(s.current()==153 and not s.ready() and s.paid==153 and game.grants==1,"153 remains unpaid")
	verify(s.witness.history.get(608)==[2,"city",flank] and s.witness.history.get(609)==[2,"dungeon",patrol],"silence or opposite answer cannot rewrite a posted patrol")
	verify(s.traces.get(152,-1)==answer and s.echo(153)==Ring.AFTER[flank]+" "+Lower.AFTER[patrol],"153 recalls both outcomes separately from testimony")
	verify(not s.witness.progress.has(608) and not s.witness.progress.has(609),"no spent orders")

func former_profiles():
	# DEV54 edition 20: a partial COURT measurement is not a real barricade.
	fixture()
	s.plaza.stages[152]=1
	cycle()
	verify(not s.ready() and Ring.live(s) and Ring.stage(s)==0 and not s.plaza.here(s),"old measuring board gives no credit")
	# The old lever can already have been used and the old puzzle started.
	# Keep earned progress without inventing details of the new patrol.
	for answer in [-1,0,1]:
		fixture()
		s.trace_count=1
		s.decision=answer
		s.tracing=answer<0
		cycle()
		verify(s.trace_count==1 and s.decision==answer and s.tracing==(answer<0) and not s.witness.history.has(609),"earned old lever credit")
		if s.tracing:s.command("saga_trace")
		s.main_count=1
		s.state=s.trials.initial(s.encounter())
		var next:int=s.trials.hint(s.encounter(),s.state)
		verify(s.encounter()[0]=="ordeal" and next>=0,"legacy DEV54 puzzle remains accessible")
		s.command("saga_pick"+str(next))
		var saved:int=s.state
		cycle()
		verify(s.receipt or (s.ready() and saved==s.state),"old move survives load")
		for turn in 50:
			if s.receipt:break
			next=s.trials.hint(s.encounter(),s.state)
			if next<0:break
			s.command("saga_pick"+str(next))
		verify(s.receipt and game.grants==1 and s.paid==153,"can finish pre-update puzzle")
		s.command("saga_next")
		cycle()
		verify(s.current()==153 and s.traces.get(152,-1)==answer and not s.witness.history.has(608) and not s.witness.history.has(609),"old answer retained without inventing a new outcome")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	mixed_progress()
	for flank in 2:
		for patrol in 2:
			for answer in [-1,0,1]:
				for first_main in [false,true]:outcome(flank,patrol,answer,first_main)
	former_profiles()
	for invalid in [-1,9,12,13,14,15,18,20,28,255,256]:
		fixture()
		s.witness.progress={608:invalid,609:invalid}
		s.witness.history[608]=[2,"dungeon",0]
		s.witness.history[609]=[2,"city",1]
		cycle()
		verify(not s.ready() and not s.witness.history.has(608) and not s.witness.history.has(609),"wrong district")
		verify(not s.witness.progress.has(608) and not s.witness.progress.has(609),"invalid orders")
	s.g=null
	print("LEGACY152 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,5))
	quit(int(not failures.is_empty()))
