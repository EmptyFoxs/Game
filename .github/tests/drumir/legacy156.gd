extends "legacy155.gd"

# Keep previous chest credit, migrate only unfinished work. Physical proof
# and the market outcome are independent of any journal dialogue choice.
func setup156():
	fixture()
	s.answers.append(-1)
	s.paid=156
	s._prepare()
	s.open()

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	setup156()
	s.fittings.work[312]=[1,1,0]
	cycle()
	verify(s.witness.Manifest.stage(s)==1 and not s.ready(),"started paperwork credits one mark only")
	for n in [0,1,2,3,7,15]:
		for t in 6:
			setup156()
			s.witness.progress[624]=n
			s.witness.progress[625]=t
			cycle()
			verify(s.witness.Manifest.stage(s)==n and s.witness.Trade.stage(s)==t and s.current()==156 and not s.ready(),"independent states %d %d"%[n,t])
			s.signal_event("chest",3,"")
			s.tracing=true
			s.signal_event("room",3,"market")
			verify(s.main_count==0 and s.trace_count==0 and not game.grants,"no free credit")
	setup156()
	s.main_count=1
	s.trace_count=1
	s.fittings.work[312]=[2,0,0]
	cycle()
	verify(s.ready() and s.trace_count==1 and s.encounter()[0]=="mind" and not s.witness.progress.has(624),"legacy earned work preserved")
	for side in 2:
		for lead in 2:
			setup156()
			s.witness.history[624]=[3,"dungeon",side]
			s.witness.history[625]=[3,"market",lead]
			cycle()
			verify(s.ready() and s.trace_count==1 and s.encounter()[0]=="read","independent field work")
			verify(s.echo(157)==s.witness.Manifest.AFTER[side]+" "+s.witness.Trade.AFTER[lead],"both outcomes remembered")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==157 and game.grants==1,"pay once")
			s.command("saga_pick0")
			s.command("saga_next")
			cycle()
			verify(s.current()==157 and game.grants==1 and s.echo(157).contains(s.witness.Trade.AFTER[lead]),"restore the next page")
	setup156()
	s.witness.history[624]=[3,"market",1]
	s.witness.history[625]=[3,"market",2]
	s.witness.progress={624:6,625:8}
	cycle()
	verify(not s.ready() and not s.trace_count and not s.witness.history.has(624) and not s.witness.history.has(625) and not s.witness.progress.has(624) and not s.witness.progress.has(625),"reject invalid cargo and forged address")
	print("LEGACY156 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,6))
	quit(int(not failures.is_empty()))
