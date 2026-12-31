extends "legacy156.gd"

func setup157():
	setup156()
	s.answers.append(-1)
	s.paid=157
	s._prepare()
	s.open()

func restore23():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",23)
	var decoded:=codec.decode(codec.encode(cfg))
	verify(decoded!=null,"import DEV59")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for n in 8:
		for t in 5:
			setup157()
			s.witness.progress[628]=n
			s.witness.progress[629]=t
			cycle()
			verify(s.witness.Sluice.stage(s)==n and s.witness.Foam.stage(s)==t and s.current()==157 and not s.ready(),"independent levels %d %d"%[n,t])
			s.signal_event("secret",10,"")
			s.tracing=true
			s.signal_event("gather",10,"")
			verify(not s.main_count and not s.trace_count and not game.grants,"no shortcut")
	for side in 2:
		for lead in 2:
			setup157()
			s.witness.history[628]=[10,"dungeon",side]
			s.witness.history[629]=[10,"city",lead]
			cycle()
			verify(s.ready() and s.trace_count==1,"independent outcomes")
			var echo:String=s.witness.Sluice.AFTER[side]+" "+s.witness.Foam.AFTER[lead]
			verify(s.echo(158)==echo,"combined echo")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==158 and game.grants==1,"pay once")
			s.command("saga_pick0")
			s.command("saga_next")
			cycle()
			verify(s.current()==158 and game.grants==1 and s.echo(158)==echo,"outcomes persist")
	for aid in 2:
		for count in 3:
			setup157()
			s.traces[156]=aid
			s.trace_count=count
			var earned:=count>=2-int(s._has_help("gather"))
			restore23()
			verify(s.trace_count==int(earned),"preserve completed gather %d %d"%[count,aid])
			verify(s.witness.Foam.stage(s)==int(count==1 and not earned),"partial gather to clay")
			cycle()
			verify(s.trace_count==int(earned),"migration only once")
	setup157()
	s.witness.history[628]=[10,"city",1]
	s.witness.history[629]=[10,"city",2]
	s.witness.progress={628:8,629:5}
	cycle()
	verify(not s.ready() and not s.trace_count and not s.witness.history.has(628) and not s.witness.history.has(629) and not s.witness.progress.has(628) and not s.witness.progress.has(629),"reject impossible state")
	print("LEGACY157 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,6))
	quit(int(not failures.is_empty()))
