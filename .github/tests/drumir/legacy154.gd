extends SceneTree

# Exercise DR34 transfers and the journal separately from the walking tests.
const Desk=preload("story15.gd")
const Transfer=preload("res://profiles/transfer.gd")
const FIELD:=616
const LAB:=617
const PRISM:=309
const TRACKS:=[0,1,2,3,7,11]
const SAMPLES:=[0,1,2,3,4,5,6,7,8,9,10,11,22,27]
var game:=Desk.Reader.new()
var s=game.saga
var codec:=Transfer.new()
var checks:=0
var failures:=[]
var transfers:=0

func verify(ok:bool,reason:String):
	checks+=1
	if not ok:failures.append(reason)

func fixture(hunt:=1):
	s.fresh()
	game.grants=0
	for i in 154:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.answers[s.BOND]=1
	s.answers[153]=hunt
	s.witness.history[612]=[2,"city",hunt]
	s.witness.history[613]=[2,"dungeon",0]
	s.active=true
	s.paid=154
	s._prepare()
	s.open()

func cycle(dev56:=false):
	var previous:int=s.answers[153]
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	verify(cfg.get_value("saga","edition")==53,"new edition")
	if dev56:cfg.set_value("saga","edition",21)
	var text:=codec.encode(cfg)
	var decoded:=codec.decode(text)
	verify(text.begins_with("DR34.") and decoded!=null,"valid DR34")
	if decoded==null:return
	transfers+=1
	s.read_save(decoded)
	s.open()
	verify(s.witness.history.get(612)==[2,"city",previous] and s.witness.history.get(613)==[2,"dungeon",0] and s.answers[153]==previous,"hunt and scent survive transfer")

func check_receipt():
	verify(s.receipt and s.awarded and s.paid==155 and s.answers.size()==155 and s.answers.back()==-1 and game.grants==1,"single award with the original answer format")
	cycle()
	s.command("saga_pick0")
	verify(s.receipt and s.current()==154 and s.answers.back()==-1 and game.grants==1,"receipt is not payable twice")
	s.command("saga_next")
	cycle()
	verify(s.current()==155 and not s.ready() and s.paid==155 and s.answers[154]==-1 and game.grants==1,"155 open with original answer")
	verify(not s.witness.progress.has(FIELD) and not s.witness.progress.has(LAB),"unfinished work cleared on signature")

func former_harvest():
	# No help, Mira, a recent trace and the witness at the previous stop.
	for aid in 4:
		for goods in [0,1,2]:
			fixture()
			if aid==1:s.answers[s.BOND]=0
			if aid==2:s.traces[153]=0
			if aid==3:s.accounts.told[153]=0
			verify(s._has_help("gather")==bool(aid),"old help condition")
			var full:bool=goods>=2-int(aid>0)
			s.main_count=goods
			s.state=2 if full else 0
			for old in [true,false]:
				cycle(old)
				verify(s.ready()==full and s.main_count==int(full),"old harvest "+str([aid,goods,old]))
				verify(s.witness.progress.get(FIELD,0)==int(goods==1 and not full),"only half harvest leaves a track")
				verify(not s.witness.history.has(FIELD) and not s.trace_count and not game.grants,"old goods never invent a verdict")
			if not full:continue
			s.command("saga_trace")
			cycle()
			s.command("saga_trace")
			verify(s.ready() and s.encounter()[0]=="runes" and s.state==2,"switching lines keeps the exact rune")
			for i in 4:
				if s.receipt or s.encounter()[0]!="runes":break
				s.command("saga_pick"+str(s.trials.hint(s.encounter(),s.state)))
			check_receipt()
			verify(not s.witness.history.has(FIELD),"old puzzle does not choose a field result")

func former_chest():
	# Pre-DEV57 progress used a separate prism under 2*154+1.
	# Partial goods and a half-turned prism can coexist on one profile.
	for prism in [[1,0,0],[2,0,0],[3,0,0],[3,5,0],[9,0,0]]:
		fixture()
		s.main_count=1
		s.tracing=true
		s.fittings.work[PRISM]=prism
		var credit:int=int(prism[0]<=3)
		cycle(true)
		verify(s.witness.progress.get(FIELD)==1 and s.witness.progress.get(LAB,0)==credit,"only a valid old prism gives one sample")
		verify(s.tracing and not s.ready() and not s.main_count and not s.witness.history.has(LAB),"old mechanism is not a verdict")
		s.witness.progress[LAB]=9
		cycle()
		verify(s.witness.progress.get(LAB)==9 and not s.trace_count and not game.grants,"prism conversion cannot replace subsequent washing")
	for access in 2:
		for answer in [-1,0,1]:
			fixture()
			s.fittings.archive[PRISM]=access
			s.trace_count=1
			s.decision=answer
			s.tracing=answer<0
			for old in [true,false]:
				cycle(old)
				verify(s.trace_count==1 and s.decision==answer and s.tracing==(answer<0),"earned trace and its vote")
				verify(s.fittings.archive.get(PRISM)==access and not s.witness.history.has(LAB),"keep the prism, never invent a wash")
			if answer<0:
				s.command("saga_watch")
				verify(s.decision==1 and not s.tracing,"unsigned old lead remains answerable")

func unfinished():
	for track in TRACKS:
		for sample in SAMPLES:
			for mode in 4:
				fixture(int(sample==27))
				s.active=bool(mode&1)
				s.tracing=bool(mode&2)
				s.witness.progress={FIELD:track,LAB:sample}
				cycle()
				verify(s.current()==154 and s.paid==154 and not s.ready() and s.decision==-1,"unpaid assignment")
				verify(s.active==bool(mode&1) and s.tracing==bool(mode&2),"shelf and selected line")
				verify(s.witness.progress.get(FIELD,0)==track and s.witness.progress.get(LAB,0)==sample,"restored tracks and samples "+str([track,sample,mode]))
				s.signal_event("gather",3,"wood")
				s.signal_event("chest",3,"")
				s.signal_event("dungeon",3,"0")
				verify(not s.ready() and not s.main_count and not s.trace_count,"ordinary loot or entry cannot resolve either task")
				verify(not s.witness.history.has(FIELD) and not s.witness.history.has(LAB),"no invented outcomes")

func outcome(field:int,lab:int,answer:int,field_first:bool):
	fixture()
	s.witness.progress={FIELD:3,LAB:27}
	if field_first:
		s.witness.progress.erase(FIELD)
		s.witness.history[FIELD]=[3,"city",field]
	s.command("saga_trace")
	cycle()
	verify(s.tracing and not s.ready() and s.main_count==int(field_first) and s.witness.progress.get(LAB)==27,"independent unfinished lead")
	s.witness.history[LAB]=[3,"dungeon",lab]
	s.witness.progress.erase(LAB)
	cycle()
	verify(s.ready() and s.trace_count==1 and not game.grants,"recovered lab report")
	s.command(["saga_trace","saga_care","saga_watch"][answer+1])
	cycle()
	verify(not s.tracing and s.decision==answer and s.ready()==field_first,"testimony cannot choose a field outcome")
	if not field_first:
		verify(s.witness.progress.get(FIELD)==3,"unfinished field work preserved")
		s.witness.progress.erase(FIELD)
		s.witness.history[FIELD]=[3,"city",field]
	cycle()
	verify(s.ready() and s.encounter()==["read","Доложить Аналитику",s.witness.Trail154.AFTER[field]] and s.main_count==1,"report replaces the old runes")
	s.command("saga_pick1")
	verify(not s.receipt and not game.grants,"no second answer button")
	s.command("saga_pick0")
	check_receipt()
	verify(s.traces.get(154,-1)==answer and s.witness.history.get(FIELD)==[3,"city",field] and s.witness.history.get(LAB)==[3,"dungeon",lab],"silence or contrary answer does not rewrite either outcome")
	verify(s.echo(155)==s.witness.Trail154.AFTER[field]+" "+s.witness.Sediment.AFTER[lab],"155 recalls both physical outcomes")

func invalid_records():
	for bad in [-1,4,5,6,8,9,10,12,13,15,32,127,255,256]:
		fixture()
		s.witness.progress={FIELD:bad,LAB:16+(bad&3)}
		s.witness.history[FIELD]=[3,"dungeon",0]
		s.witness.history[LAB]=[3,"city",1]
		cycle()
		verify(not s.witness.history.has(FIELD) and not s.witness.history.has(LAB),"wrong venue")
		verify(not s.witness.progress.has(FIELD) and not s.witness.progress.has(LAB),"invalid track or false balance")
		verify(not s.main_count and not s.trace_count and not s.ready(),"corrupted profile gives no credit")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	former_harvest()
	former_chest()
	unfinished()
	for field in 2:
		for lab in 2:
			for answer in [-1,0,1]:
				for field_first in [false,true]:outcome(field,lab,answer,field_first)
	invalid_records()
	s.g=null
	print("LEGACY154 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
