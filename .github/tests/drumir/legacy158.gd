extends "legacy157.gd"

func setup158():
	setup157()
	s.answers.append(-1)
	s.paid=158
	s._prepare()
	s.open()
	s.tracing=true

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for n in [0,8,9,10,11,12,13]:
		setup158()
		s.witness.progress[633]=n
		cycle()
		verify(s.current()==158 and s.witness.Smith.stage(s)==n and not s.trace_count,"bench stage %d"%n)
		s.signal_event("room",10,"forge")
		verify(not s.trace_count and not game.grants,"entrance alone cannot deliver silver")
	for heat in range(1,8):
		setup158()
		s.witness.progress[633]=heat
		restore23()
		verify(s.witness.Smith.stage(s)==8 and not s.trace_count,"recover unfinished silver %d"%heat)
		cycle()
		verify(s.witness.Smith.stage(s)==8 and not s.trace_count,"keep billet")
	for job in 2:
		for answer in 2:
			setup158()
			s.witness.history[633]=[10,"forge",job]
			restore23()
			verify(s.trace_count==1 and not s.witness.progress.has(633),"keep previous delivery")
			s.command("saga_watch" if answer else "saga_care")
			s.main_count=1
			s.command("saga_pick%d"%answer)
			cycle()
			verify(s.receipt and s.paid==159 and game.grants==1,"pay only once")
			s.command("saga_next")
			cycle()
			verify(s.current()==159 and s.answers[158]==answer and s.witness.history.get(633)==[10,"forge",job],"order independent of vow")
	for entry in [[10,"forge",2],[10,"city",0],[11,"forge",1]]:
		setup158()
		s.witness.history[633]=entry
		s.witness.progress[633]=14
		cycle()
		verify(not s.witness.history.has(633) and not s.witness.progress.has(633) and not s.trace_count,"reject impossible order")
	print("LEGACY158 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,6))
	quit(int(not failures.is_empty()))
