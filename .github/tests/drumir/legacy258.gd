extends "legacy255.gd"

# Saved data only. quick256–259 cover the actual controls in both orders.
const ERLOST258:={
	256:[34,"city","market",5,5,"landmark","","gather","0","runes"],
	257:[19,"city","temple",5,5,"meet","Лаит","room","temple","vow"],
	258:[19,"house","market",5,5,"room","house","room","market","read"],
	259:[0,"dungeon","dungeon",5,5,"dungeon","0","secret","","mind"]
}

func prior_shard(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=ERLOST258[id]
	start_city(id,trace)
	s.answers[s.BOND]=int(not help)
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
	cfg.set_value("saga","edition",59)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid previous edition transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var earned:=amount>=(2-int(help) if id==256 and trace else 1)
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
	for mark in [-1,0,1,2,3,"1"]:
		start_city(256,false)
		var cfg:=ConfigFile.new()
		s.write(cfg)
		cfg.set_value("saga","edition",59)
		cfg.set_value("saga","rubbing34",{256:mark})
		s.read_save(cfg)
		cycle()
		verify(not s.ready() and s.witness.Map256.stage(s)==int(mark in [1,2]) and not s.plaza.stages.has(256),"remember the old rubbing only as inspection "+str(mark))
	for pending in [[3,0,0],[0,1,0],[0,0,0]]:
		for earned in [false,true]:
			start_city(259,true)
			s.fittings.work[519]=pending
			s.trace_count=int(earned)
			var cfg:=ConfigFile.new()
			s.write(cfg)
			cfg.set_value("saga","edition",59)
			s.read_save(cfg)
			cycle()
			verify(not s.fittings.work.has(519) and s.ready()==earned and s.witness.Coin259.stage(s,1037)==int(not earned and pending!=[0,0,0]),"keep the inspection without inventing a second token")
	for id:int in ERLOST258:
		var main:=4*id
		var clue:=main+1
		var data:Array=ERLOST258[id]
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
			verify(s.answers.size()>id and s.answers[id]==(side if id==257 else -1),"only Lait records a vote "+str(id))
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
			for n in 2:prior_shard(id,n,help)
			for n in (3 if id==256 else 2):prior_shard(id,n,help,true)
	print("LEGACY258 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
