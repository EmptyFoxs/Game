extends "legacy252.gd"

# Saved data only. quick253–254 cover the actual controls in both orders.
const CLOCK254:={
	253:[34,"dungeon","city",5,5,"secret","","landmark","","ordeal"],
	254:[34,"city","castle",5,5,"siege","defend","meet","","ordeal"]
}

func prior_clock(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=CLOCK254[id]
	start_city(id,trace)
	s.answers[s.BOND]=int(help)
	s.traces.clear()
	s.accounts.told.clear()
	# Before the corresponding edition neither ledger entry could be a genuine outcome.
	s.witness.history[k]=[data[0],data[1],0]
	s.witness.history[k+1]=[data[0],data[2],1]
	s.witness.progress[k]=data[3]
	s.witness.progress[k+1]=data[4]
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",58)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid previous edition transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var earned:=amount>=1
	var previous:String=data[9]
	for reload in 2:
		var note:=str([id,amount,help,trace,reload])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"retain previous credit "+note)
		verify(not s.witness.history.has(k) and not s.witness.history.has(k+1),"no invented outcome "+note)
		verify(s.witness.progress.get(k+int(trace),0)==(0 if earned else amount) and not s.witness.progress.has(k+int(not trace)),"one migration "+note)
		if earned and not trace:verify(s.encounter()[0]==previous,"keep the earned report "+note)
		if not reload:cycle()

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for pending in [[0,0,0],[3,0,0],[0,1,0],[3,3,1]]:
		start_city(253,true)
		s.fittings.work[506]=pending
		var cfg:=ConfigFile.new()
		var hero:=Transfer.Hero.new()
		hero.preset()
		hero.write(cfg)
		s.write(cfg)
		cfg.set_value("saga","edition",58)
		var old=codec.decode(codec.encode(cfg))
		verify(old!=null,"import old clock grille")
		if old==null:continue
		s.read_save(old)
		s.open()
		transfers+=1
		cycle()
		verify(s.tracing and not s.ready() and not s.main_count and not s.witness.history.has(1012),"no forged decision on the other path")
		verify(not s.fittings.work.has(506) and s.witness.Pendulum253.stage(s)==int(pending!=[0,0,0]),"retain initial inspection across two loads")
	for mark in [-1,0,1,11,12,"1"]:
		start_city(253,true)
		var cfg:=ConfigFile.new()
		s.write(cfg)
		cfg.set_value("saga","edition",58)
		cfg.set_value("saga","rubbing34",{253:mark})
		s.read_save(cfg)
		cycle()
		verify(not s.ready() and s.witness.Pendulum253.stage(s,1013)==int(mark in [1,11]),"partial dial without credit "+str(mark))
	for side in 2:
		start_city(253,false)
		s.deeds[246]=side
		s.witness.history[1014]=[34,"house" if side else "forge",1-side]
		s.witness.progress[1014]=1 if side else 3
		cycle()
		verify(not s.witness.history.has(1014) and not s.witness.progress.has(1014) and not s.oath_count,"reject the other keeper")
	for id:int in CLOCK254:
		var main:=4*id
		var clue:=main+1
		var data:Array=CLOCK254[id]
		for side in 2:
			start_city(id,true)
			s.witness.progress[main]=data[3]
			s.witness.progress[clue]=data[4]
			var pending:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==pending,"keep both unfinished actions "+str(id))
			s.signal_event(data[7],data[0],data[8])
			verify(not s.ready() and not s.trace_count and s.witness.progress==pending,"ordinary visit cannot close a clue "+str(id))
			s.witness.history[clue]=[data[0],data[2],side]
			cycle()
			verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==data[3],"only the physical clue is complete "+str(id))
			s.command("saga_care" if side else "saga_watch")
			verify(not s.tracing and not s.ready() and s.decision==1-side,"testimony is independent "+str(id))
			s.signal_event(data[5],data[0],data[6])
			verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==data[3],"no credit from the old interaction "+str(id))
			s.witness.history[main]=[data[0],data[1],side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions "+str(id))
			verify(s.answers.size()>id and s.answers[id]==-1,"no vote from a mechanical choice "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[data[0],data[1],side] and s.witness.history.get(clue)==[data[0],data[2],side],"no second reward or lost outcome "+str(id))
		for problem in 3:
			start_city(id,false)
			for key in [main,clue]:
				var room:int=key-main+1
				s.witness.history[key]=[32 if problem==0 else data[0],"inn" if problem==1 else data[room],2 if problem==2 else 1]
				s.witness.progress[key]=data[room+2]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str([problem,key]))
		for help in [false,true]:
			for n in 2:prior_clock(id,n,help)
			for n in 2:prior_clock(id,n,help,true)
	print("LEGACY254 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
