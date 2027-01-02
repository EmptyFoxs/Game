extends "legacy254.gd"

# Journal and transfer assertions only. quick255 and cross255 exercise the world.
const ARCH255:=1020
const PLUMB255:=1021
const FIT255:=511

func import58():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",58)
	var encoded:String=codec.encode(cfg)
	var old=codec.decode(encoded)
	verify(encoded.begins_with("DR34.") and old!=null,"decode edition 58")
	if old==null:return
	transfers+=1
	s.read_save(old)
	s.open()

func fitting255(pending:Array,trace:bool,earned:bool):
	start_city(255,trace)
	s.fittings.work[FIT255]=pending
	s.fittings.work[499]=[1,2,0]
	s.trace_count=int(earned)
	if earned and not trace:s.decision=1
	# A pre-migration save cannot have a recorded brace or plumb outcome.
	for k in [ARCH255,PLUMB255]:
		s.witness.progress[k]=5
		s.witness.history[k]=[34,"dungeon",1]
	import58()
	var inspected:=not earned and pending in [[3,0,0],[0,1,0],[3,3,1]]
	for reload in 2:
		var tag:=str([pending,trace,earned,reload])
		verify(s.current()==255 and s.tracing==trace and s.ready()==(trace and earned) and not s.main_count,"retain the active route "+tag)
		verify(s.trace_count==int(earned) and s.decision==(1 if earned and not trace else -1),"retain testimony "+tag)
		verify(not s.fittings.work.has(FIT255) and s.fittings.work.get(499)==[1,2,0],"consume only fitting 511 "+tag)
		verify(not s.witness.progress.has(ARCH255) and s.witness.progress.get(PLUMB255,0)==int(inspected),"one inspection at most "+tag)
		verify(not s.witness.history.has(ARCH255) and not s.witness.history.has(PLUMB255) and not game.grants,"no invented work or reward "+tag)
		if not reload:cycle()

func pay255(hour:int,trace:int):
	verify(s.passed and not s.receipt and s.encounter()[0]=="deed" and s.paid==255 and not game.grants,"stop at the choice of hour")
	cycle()
	verify(s.passed and s.encounter()[0]=="deed" and s.promise(260)==-1 and not game.grants,"leave the hour undecided until confirmation")
	s.command("saga_pick"+str(hour))
	cycle()
	verify(s.receipt and s.current()==255 and s.paid==256 and game.grants==1 and s.answers.size()==256 and s.answers[255]==-1,"pay exactly once without adding a vote")
	verify(s.traces.get(255,-1)==trace and s.deeds.get(255)==hour and s.promise(260)==hour,"distinguish the survey from the chosen hour")
	s.command("saga_pick"+str(1-hour))
	cycle()
	verify(s.receipt and s.promise(260)==hour and game.grants==1 and s.paid==256,"a reopened receipt cannot pay again or change the hour")
	s.command("saga_next")
	cycle()
	verify(s.current()==256 and s.promise(260)==hour and game.grants==1,"restore after closing the receipt")

func old_hour255(hour:int):
	start_city(255,false)
	s.main_count=1
	s.trace_count=1
	s.decision=1-hour
	s.fittings.work[FIT255]=[3,3,1]
	# Preserve a saved, already earned puzzle in edition 58.
	var board:Array=s.encounter()
	var move:int=s.trials.hint(board,s.state)
	s.command("saga_pick"+str(move))
	var prior:int=s.state
	import58()
	cycle()
	verify(s.ready() and s.encounter()==board and s.state==prior and s.decision==1-hour,"retain the unfinished legacy puzzle and testimony")
	verify(not s.witness.progress.has(PLUMB255) and not s.witness.history.has(ARCH255) and not s.fittings.work.has(FIT255),"no repeat inspection on an earned clue")
	for j in 20:
		if s.passed:break
		var turn:int=s.trials.hint(s.encounter(),s.state)
		if turn<0:break
		s.command("saga_pick"+str(turn))
	verify(s.passed and not game.grants,"edition 58 puzzle reaches the choice")
	import58()
	pay255(hour,1-hour)
	verify(not s.witness.history.has(ARCH255) and not s.witness.history.has(PLUMB255),"a past decision creates no new physical record")

func through260(hour:int):
	# Seed only the intervening chapters. This checks the promise in its
	# destination journal without claiming a traversal of chapters 256–259.
	while s.answers.size()<260:
		s.answers.append(0 if s.scene(s.answers.size())[0]=="vow" else -1)
	s.paid=260
	s._prepare()
	cycle()
	var room:="castle" if hour else "inn"
	verify(s.current()==260 and not s.ready() and s.promise(260)==hour and s.path(260)[0]==room,"the chosen hour opens the matching route")
	s.command("saga_oath")
	cycle()
	verify(s.oath and not s.ready() and s.goal()==["room",0,room] and s.deeds.get(255)==hour and game.grants==1,"restore the pinned route at 260 without payment "+str([s.goal(),s.deeds]))

func braces255(side:int,hour:int):
	start_city(255,true)
	var clue:=1-side
	s.witness.progress[ARCH255]=4+side
	s.witness.progress[PLUMB255]=4+clue
	cycle()
	s.signal_event("chest",34,"")
	verify(not s.ready() and not s.trace_count and s.witness.progress.get(PLUMB255)==4+clue,"the chest cannot replace the plumb")
	s.witness.history[PLUMB255]=[34,"dungeon",clue]
	cycle()
	verify(s.ready() and s.tracing and not s.witness.progress.has(PLUMB255) and s.witness.progress.get(ARCH255)==4+side,"retain the unfinished arch after the survey")
	s.command("saga_watch" if side else "saga_care")
	s.signal_event("dungeon",34,"0")
	verify(not s.ready() and not s.main_count and s.decision==side,"the staircase cannot secure the arch")
	s.witness.history[ARCH255]=[34,"dungeon",side]
	cycle()
	verify(s.ready() and not s.tracing and s.encounter()[0]=="read" and not s.witness.progress.has(ARCH255),"skip the old trial after bracing")
	s.command("saga_pick0")
	pay255(hour,side)
	through260(hour)
	verify(s.traces.get(255)==side and s.witness.history.get(ARCH255)==[34,"dungeon",side] and s.witness.history.get(PLUMB255)==[34,"dungeon",clue],"both outcomes survive the later promise")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for pending in [[0,0,0],[3,0,0],[0,1,0],[3,3,1],[4,0,0],[1,16,1],[0,1,4],[1,0],["1",0,0]]:
		for trace in [true,false]:
			for earned in [true,false]:fitting255(pending,trace,earned)
	for bad in [[35,"dungeon",1],[34,"castle",0],[34,"dungeon",2]]:
		start_city(255,true)
		for k in [ARCH255,PLUMB255]:
			s.witness.history[k]=bad
			s.witness.progress[k]=6
		cycle()
		for k in [ARCH255,PLUMB255]:
			verify(not s.witness.history.has(k) and not s.witness.progress.has(k) and not s.trace_count and not s.main_count,"reject wrong region, room, outcome or stage")
	for hour in 2:
		old_hour255(hour)
		through260(hour)
		for side in 2:braces255(side,hour)
	print("LEGACY255 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,10))
	quit(int(not failures.is_empty()))
