extends "legacy162.gd"

# Isolate the three records from the keeper, the forge and the square.
# Input paths and actual scene changes are exercised by road164.
func start163(trace:bool):
	start162(false)
	s.answers.append(-1)
	s.paid=163
	s._prepare()
	s.open()
	s.tracing=trace
	s.witness.history[649]=[10,"dungeon",1]

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for n in range(1,24):
		start163(n%2==0)
		s.witness.progress[653]=n
		s.witness.progress[652]=[1,2,3,4,5,6,7,9,10,11][n%10]
		var stages:Dictionary=s.witness.progress.duplicate()
		cycle()
		verify(s.current()==163 and s.witness.progress==stages and s.accounts.evidence.has(163),"parallel work "+str(n))
		s.signal_event("room",10,"forge")
		s.signal_event("meet",10,s.speaker())
		verify(not s.ready() and not game.grants and not s.main_count and not s.trace_count,"no door credit")
	for entry in [[10,"dungeon",0],[9,"city",1],[10,"city",2]]:
		start163(true)
		s.witness.progress[653]=24
		s.witness.progress[652]=8
		s.witness.history[653]=entry
		s.witness.history[652]=entry
		cycle()
		verify(not s.witness.history.has(653) and not s.witness.history.has(652) and not s.witness.progress.has(653) and not s.witness.progress.has(652),"invalid sample or pump")
	start163(true)
	s.accounts.evidence[163]=1
	restore27()
	verify(s.witness.Twin.stage(s)==s.witness.Twin.LIMIT and not s.ready(),"old witness gets a cooled sample, not an answer")
	for side in 2:
		start163(true)
		s.main_count=1
		s.witness.history[653]=[10,"city",side]
		s.witness.progress[653]=5
		cycle()
		verify(s.ready() and not s.witness.progress.has(653) and s.echo(164)==s.witness.Twin.AFTER[side],"old forge with new testimony")
		s.command("saga_watch" if not side else "saga_care")
		verify(s.ready() and not s.tracing and not game.grants,"resolve testimony independently")
		s.witness.history[652]=[10,"forge",1-side]
		s.command("saga_pick"+str(side))
		cycle()
		verify(s.receipt and s.paid==164 and game.grants==1 and s.witness.history.get(649)==[10,"dungeon",1],"one payment and unchanged thread")
		verify(s.echo(164)==s.witness.Glass163.AFTER[1-side]+" "+s.witness.Twin.AFTER[side],"two independent memories")
	print("LEGACY163 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
