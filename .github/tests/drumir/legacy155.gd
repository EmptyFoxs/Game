extends SceneTree

# Exercise DR34 transfers and the journal separately from the walking tests.
const Desk=preload("story15.gd")
const Transfer=preload("res://profiles/transfer.gd")
const FIELD:=620
const LAB:=621
const TRACKS:=[0,1,2,3,4,6,12]
const SAMPLES:=[0,1,2,3,4,5]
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
	for i in 155:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.answers[s.BOND]=0
	s.witness.history[600]=[20,"dungeon",0]
	s.witness.history[616]=[3,"city",hunt]
	s.answers[153]=hunt
	s.witness.history[612]=[2,"city",hunt]
	s.witness.history[613]=[2,"dungeon",0]
	s.active=true
	s.paid=155
	s._prepare()
	s.open()

func cycle(dev57:=false):
	var previous:int=s.answers[153]
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	verify(cfg.get_value("saga","edition")==35,"new edition")
	if dev57:cfg.set_value("saga","edition",22)
	var text:=codec.encode(cfg)
	var decoded:=codec.decode(text)
	verify(text.begins_with("DR34.") and decoded!=null,"valid DR34")
	if decoded==null:return
	transfers+=1
	s.read_save(decoded)
	s.open()
	verify(s.witness.history.get(612)==[2,"city",previous] and s.witness.history.get(613)==[2,"dungeon",0] and s.answers[153]==previous,"hunt and scent survive transfer")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for aid in 4:
		for kills in 4:
			fixture()
			if aid==1:s.answers[s.BOND]=1
			if aid==2:s.traces[154]=1
			if aid==3:s.accounts.told[153]=1
			verify(s._has_help("kill")==bool(aid),"former help")
			var earned:=kills>=3-int(aid>0)
			s.main_count=kills
			for old in [true,false]:
				cycle(old)
				verify(s.main_count==int(earned) and s.ready()==earned,"old hunt "+str([aid,kills,old]))
				verify(s.witness.progress.get(FIELD,0)==(2 if kills and not earned else 0),"partial hunt raises gate")
				verify(not s.witness.history.has(FIELD) and not game.grants,"no forced outcome")
			if earned:verify(s.encounter()[0]=="ordeal","earned board retained")
	for field in TRACKS:
		for lab in SAMPLES:
			fixture()
			s.witness.progress={FIELD:field, LAB:lab}
			cycle()
			verify(not s.ready() and s.witness.progress.get(FIELD,0)==field,"snare reload")
			s.command("saga_trace")
			cycle()
			verify(s.tracing and not s.ready() and s.witness.progress.get(LAB,0)==lab,"clamp reload")
			s.signal_event("landmark",3,"")
			s.command("saga_trace")
			s.signal_event("kill",3,"")
			verify(not s.main_count and not s.trace_count,"no automatic credit")
	for field in 2:
		for wire in 2:
			for deed in 2:
				fixture()
				s.witness.history[FIELD]=[3,"city",field]
				s.witness.history[LAB]=[3,"city",wire]
				cycle()
				verify(s.ready() and s.trace_count==1 and s.encounter()[0]=="read","ready on return")
				s.command("saga_pick0")
				cycle()
				verify(s.passed and s.encounter()[0]=="deed","retain pending decision")
				s.command("saga_pick"+str(deed))
				cycle()
				verify(s.receipt and s.paid==156 and s.deeds.get(155)==deed and game.grants==1,"one award")
				s.command("saga_pick0")
				s.command("saga_next")
				cycle()
				verify(s.current()==156 and s.promise(157)==deed and game.grants==1,"future route and payment")
				verify(s.echo(156)==s.witness.Snare.AFTER[field]+" "+s.witness.Copper.AFTER[wire],"independent physical outcomes")
	fixture()
	s.witness.progress={FIELD:5,LAB:6}
	s.witness.history[FIELD]=[3,"cellar",0]
	s.witness.history[LAB]=[3,"city",2]
	cycle()
	verify(not s.ready() and not s.trace_count and not s.witness.progress.has(FIELD) and not s.witness.progress.has(LAB),"reject impossible steps and forged outcomes")
	s.g=null
	print("LEGACY155 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
