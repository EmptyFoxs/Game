extends "legacy161.gd"

func start162(trace:bool):
	start161(false)
	s.answers.append(-1)
	s.paid=162
	s._prepare()
	s.open()
	s.tracing=trace

func restore27():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",27)
	var decoded:=codec.decode(codec.encode(cfg))
	verify(decoded!=null,"import DEV63")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for victory in 2:
		for pending in [[0,0,0],[1,1,0],[2,3,1]]:
			start162(true)
			s.main_count=victory
			s.fittings.work[325]=pending
			restore27()
			verify(s.current()==162 and s.tracing and not s.ready() and s.main_count==victory,"preserve keeper and unfinished trace")
			verify(not s.fittings.work.has(325) and s.witness.Leash.stage(s)==int(pending!=[0,0,0]),"transfer first tone only")
			s.signal_event("secret",10,"")
			cycle()
			verify(not s.ready() and s.main_count==victory and not game.grants,"ordinary grate is not the cord")
			s.command("saga_trace")
			verify(not s.tracing and s.ready()==bool(victory),"keeper state persists on return to main route")
		start162(true)
		s.main_count=victory
		s.trace_count=1
		s.fittings.archive[325]=2
		restore27()
		verify(s.ready() and s.fittings.archive.get(325)==2 and not s.witness.history.has(649),"preserve solved grate without inventing an echo")
		s.command("saga_watch")
		cycle()
		verify(not s.tracing and s.decision==1 and s.main_count==victory and not game.grants,"legacy journal decision")
	for n in 5:
		start162(true)
		s.main_count=1
		s.witness.progress[649]=n
		cycle()
		verify(not s.ready() and s.witness.Leash.stage(s)==n and s.main_count,"correct stage "+str(n))
	for entry in [[10,"city",0],[9,"dungeon",0],[10,"dungeon",2]]:
		start162(true)
		s.witness.progress[649]=5
		s.witness.history[649]=entry
		cycle()
		verify(not s.witness.history.has(649) and not s.witness.progress.has(649) and not s.ready(),"reject invalid work")
	for side in 2:
		start162(true)
		s.main_count=1
		s.witness.history[649]=[10,"dungeon",side]
		cycle()
		verify(s.ready() and s.echo(163)==s.witness.Leash.AFTER[side],"remember result")
		s.command("saga_watch" if side else "saga_care")
		s.command("saga_pick0")
		cycle()
		verify(s.receipt and s.paid==163 and game.grants==1,"exactly one reward")
	print("LEGACY162 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
