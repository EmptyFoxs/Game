extends "legacy169.gd"

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for help in [false,true]:
		start_city(170,false)
		s.witness.history[680]=[7,"city",0]
		s.witness.progress[681]=4
		import29(1,not help)
		verify(s.ready()==help and not s.witness.history.has(680) and not s.witness.progress.has(681),"legacy help and untrusted ledger")
		verify(s.witness.progress.get(680,0)==int(not help),"one loose flag when the old objective was half done")
		cycle()
		verify(s.ready()==help and s.witness.progress.get(680,0)==int(not help),"no second flag on reload")
	for flags in 4:
		for steps in [8,16,32]:
			start_city(170,true)
			s.witness.progress[680]=steps|(flags<<6)
			s.witness.progress[681]=10
			cycle()
			verify(not s.ready() and s.witness.Tide170.stage(s)==steps and s.witness.Tide170._kept(s)==flags and s.witness.progress.get(681)==10,"winch preserves flags and a partial scale")
	for n in [33,65,193,255]:
		start_city(170,false)
		s.witness.progress[680]=n
		s.witness.progress[681]=12
		s.witness.history[681]=[7,"house",1]
		cycle()
		verify(not s.witness.progress.has(680) and not s.witness.progress.has(681) and not s.witness.history.has(681),"reject an impossible line or mark")
	print("LEGACY170 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
