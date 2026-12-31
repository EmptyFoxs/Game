extends SceneTree

# DEV51 reused the same ledger key for the crawl under the rubble. The
# crawl happened before the player chose a vow and was not that choice.
const Saga=preload("res://saga/saga.gd")
const Transfer=preload("res://profiles/transfer.gd")
var codec:=Transfer.new()
var s:=Saga.new()
var checks:=0
var failed:=[]

func check(ok:bool,what:String):
	checks+=1
	if not ok:failed.append(what)

func fixture()->ConfigFile:
	s.fresh()
	for i in 150:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.active=true
	s.paid=150
	s._prepare()
	var cfg:=ConfigFile.new()
	s.write(cfg)
	cfg.set_value("saga","edition",19)
	return cfg

func transfer():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	check(cfg.get_value("saga","edition")==23,"edition 23")
	var decoded:=codec.decode(codec.encode(cfg))
	check(decoded!=null,"profile survives DR34")
	if decoded!=null:s.read_save(decoded)

func _initialize():
	for stage in [1,3]:
		var cfg:=fixture()
		cfg.set_value("saga","work34",{600:stage})
		s.read_save(cfg)
		check(not s.ready() and s.witness.Chrono.stage(s)==0,"jack is not the messenger's seal")
	for side in 2:
		var cfg:=fixture()
		cfg.set_value("saga","ledger34",{600:[20,"dungeon",1-side]})
		cfg.set_value("saga","count",1)
		cfg.set_value("saga","tracing",true)
		cfg.set_value("saga","trace_count",1)
		s.read_save(cfg)
		transfer()
		check(s.tracing and s.ready() and s.decision<0,"old steps still allow a vote")
		s.tracing=false
		check(s.ready() and s.encounter()[0]=="vow" and not s.witness.history.has(600),"old route must leave both choices")
		check(s.paid==150 and s.current()==150,"no early reward")
		var finished:Array=cfg.get_value("saga","answers").duplicate()
		finished.append(side)
		cfg.set_value("saga","answers",finished)
		cfg.set_value("saga","paid",151)
		cfg.set_value("saga","count",0)
		cfg.set_value("saga","tracing",false)
		cfg.set_value("saga","trace_count",0)
		s.read_save(cfg)
		transfer()
		check(s.current()==151 and s.paid==151 and s.answers[150]==side,"old choice survived")
		check(s.witness.history.get(600)==[20,"dungeon",side],"the vow overrides the crawl on return")
		cfg=fixture()
		cfg.set_value("saga","edition",20)
		cfg.set_value("saga","ledger34",{600:[20,"dungeon",side],601:[20,"city",1-side]})
		s.read_save(cfg)
		transfer()
		check(s.ready() and s.encounter()[0]=="read" and s.witness.history.get(600)==[20,"dungeon",side],"letter recovers missing counter")
		s.tracing=true
		check(s.ready() and s.witness.history.get(601)==[20,"city",1-side] and s.decision<0,"inscription recovers independent counter")
	for main in 4:
		for delay in 12:
			if main&2 and delay not in [1,2,3,4]:continue
			for trail in 5:
				var cfg:=fixture()
				cfg.set_value("saga","edition",20)
				cfg.set_value("saga","work34",{600:main|(delay<<2),601:trail})
				cfg.set_value("saga","tracing",bool(trail%2))
				s.read_save(cfg)
				transfer()
				check(s.witness.Chrono.delay(s)==delay and s.witness.Chrono.stage(s)==main and s.witness.Yesterday.stage(s)==trail,"stage reset")
				check(s.current()==150 and not s.ready() and s.tracing==bool(trail%2),"unexpected completion")
	print("LEGACY150 ",checks," checks ",failed)
	quit(int(not failed.is_empty()))
