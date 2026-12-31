extends "legacy159.gd"

func start161(trace:bool):
	request(160)
	s.answers.append(-1)
	s.paid=161
	s._prepare()
	s.open()
	s.tracing=trace

func restore26():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",26)
	var decoded:=codec.decode(codec.encode(cfg))
	verify(decoded!=null,"import DEV62")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for key in [644,645]:
		var limit:=7 if key==644 else 6
		for n in range(limit+1):
			start161(key==645)
			s.witness.progress[key]=n
			cycle()
			verify(s.current()==161 and s.witness.progress.get(key,0)==n,"stage %d/%d"%[key,n])
			s.signal_event("dungeon",10,"0")
			s.signal_event("chest",10,"")
			verify(not s.ready() and not game.grants,"entrance and chest do not solve the case")
		for entry in [[11,"dungeon",1],[10,"city",0],[10,"dungeon",2]]:
			start161(key==645)
			s.witness.history[key]=entry
			s.witness.progress[key]=limit+1
			cycle()
			verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"reject invalid work %d"%key)
	for method in 2:
		for evidence in 2:
			start161(true)
			s.witness.history[645]=[10,"dungeon",evidence]
			cycle()
			verify(s.ready() and not s.main_count and s.decision<0,"unpaid independent evidence")
			s.tracing=false
			s.witness.history[644]=[10,"dungeon",method]
			cycle()
			verify(s.ready() and s.encounter()[0]=="read" and not game.grants,"ready without duplicate payment")
			verify(s.echo(162)==s.witness.Pin.AFTER[method]+" "+s.witness.Acid.AFTER[evidence],"two persistent outcomes")
	start161(false)
	s.witness.history[644]=[10,"dungeon",1]
	s.witness.progress[644]=3
	restore26()
	verify(not s.ready() and not s.witness.history.has(644) and not s.witness.progress.has(644),"sketch cannot repair clasp")
	start161(true)
	s.fittings.work[323]=[1,1,0]
	restore26()
	verify(not s.ready() and s.witness.progress.get(645)==1 and not s.fittings.work.has(323),"recover cloth only")
	start161(false)
	s.main_count=1
	restore26()
	verify(s.ready() and s.encounter()[0]=="runes" and not game.grants,"legacy journal remains accessible")
	print("LEGACY161 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
