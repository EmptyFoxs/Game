extends "legacy158.gd"

func request(id:int):
	setup158()
	s.answers.append(0)
	if id==160:s.answers.append(-1)
	s.paid=id
	s._prepare()
	s.open()
	s.tracing=id==159

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [159,160]:
		var key:int=637 if id==159 else 640
		var kind:String="dungeon" if id==159 else "city"
		var event:String="secret" if id==159 else kind
		var limit:int=6 if id==159 else 7
		for n in range(limit+1):
			request(id)
			s.witness.progress[key]=n
			cycle()
			verify(s.current()==id and s.witness.progress.get(key,0)==n,"stage %d/%d"%[id,n])
			s.signal_event(event,32,"")
			verify(not s.ready() and not game.grants,"no payment on arrival")
		for side in 2:
			request(id)
			s.witness.history[key]=[32,kind,side]
			cycle()
			verify(s.ready() and s.witness.history.get(key)==[32,kind,side],"recover completed mechanism")
			verify(s.echo(id+1)==(s.witness.Winch.AFTER[side] if id==159 else s.witness.Cradle160.AFTER[side]),"consequence")
			cycle()
			verify(s.ready() and not game.grants,"return without double credit")
		for entry in [[31,kind,1],[32,"forge",1],[32,kind,2]]:
			request(id)
			s.witness.history[key]=entry
			s.witness.progress[key]=limit+1
			cycle()
			verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"reject bad record %d"%id)
	request(160)
	s.witness.progress[640]=3
	restore23()
	verify(not s.ready() and s.witness.progress.get(640)==1,"directions do not finish transport")
	request(159)
	s.fittings.work[319]=[1,1,0]
	restore23()
	verify(not s.ready() and s.witness.progress.get(637)==1 and not s.fittings.work.has(319),"recover brake only")
	print("LEGACY159 ",checks," checks ",transfers," transfers ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
