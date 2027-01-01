extends "legacy225.gd"

# Saved data only. The routes themselves run via quick226, quick227, quick228.
const MINES:={
	226:[12,"market","forge",5,4,"room","market","room","forge","mind"],
	227:[12,"dungeon","dungeon",5,4,"dungeon","0","secret","","read"],
	228:[12,"dungeon","city",4,4,"chest","","meet","Лаит","ordeal"]
}

func prior_mines(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=MINES[id]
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
	cfg.set_value("saga","edition",48)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid previous edition transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var needed:=2-int(help) if id==227 and not trace else 1
	var earned:=amount>=needed
	var previous:String=data[9]
	for reload in 2:
		var note:=str([id,amount,help,reload])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"retain previous credit "+note)
		verify(not s.witness.history.has(k) and not s.witness.history.has(k+1),"no invented outcome "+note)
		verify(s.witness.progress.get(k+int(trace),0)==(0 if earned else amount) and not s.witness.progress.has(k+int(not trace)),"one migration "+note)
		if earned and not trace:verify(s.encounter()[0]==previous,"keep the earned report "+note)
		if not reload:cycle()

func mining_oath(side:int):
	var job=s.witness.Vow228
	var stage:=4+3*side
	start_city(228,false)
	s.deeds[222]=side
	s.oath=true
	s.witness.progress[914]=stage
	s.witness.progress[912]=1
	s.witness.progress[913]=2
	cycle()
	verify(s.oath and s.promise(228)==side and job.stage(s)==stage and s.witness.progress.get(912)==1 and s.witness.progress.get(913)==2,"promise and both other jobs stay open")
	s.witness.history[914]=[12,"city",1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(914),"the other messenger cannot collect")
	for bad in [5-4*side,8]:
		s.witness.progress[914]=bad
		cycle()
		verify(not s.witness.progress.has(914) and not s.ready(),"wrong registry or stamp stage")
	s.witness.history[914]=[12,"city",side]
	var old:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(old)
	s.write(old)
	old.set_value("saga","edition",48)
	old.set_value("saga","oath_count",1)
	var decoded=codec.decode(codec.encode(old))
	verify(decoded!=null,"valid old oath DR34")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1
	verify(s.ready() and s.oath and not s.witness.history.has(914) and not s.witness.progress.has(912) and not s.witness.progress.has(913),"prior oath retains credit without inventing a messenger")
	cycle()
	verify(s.ready() and s.oath and s.promise(228)==side and not s.witness.history.has(914),"previously earned promise remains payable")
	start_city(228,false)
	s.deeds[222]=side
	s.oath=true
	s.witness.history[914]=[12,"city",side]
	cycle()
	verify(s.oath and s.ready() and s.encounter()[0]=="read" and job.AFTER[side] in s.echo(229),"the named messenger has the right document")
	s.command("saga_pick0")
	cycle()
	verify(s.receipt and s.paid==229 and game.grants==1 and s.promise(228)==side and job.result(s)==side,"messenger payment")
	s.command("saga_pick0")
	cycle()
	verify(game.grants==1 and job.result(s)==side,"no duplicate tribute")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:mining_oath(side)
	for id:int in MINES:
		var main:=4*id
		var clue:=main+1
		var data:Array=MINES[id]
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
			verify(s.answers.size()>id and s.answers[id]==-1,"the actual outcomes belong to the ledger "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[data[0],data[1],side] and s.witness.history.get(clue)==[data[0],data[2],side],"no second reward or lost outcome "+str(id))
		for problem in 3:
			start_city(id,false)
			for key in [main,clue]:
				var room:int=key-main+1
				s.witness.history[key]=[35 if problem==0 else data[0],"inn" if problem==1 else data[room],2 if problem==2 else 1]
				s.witness.progress[key]=data[room+2]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str([problem,key]))
		for help in [false,true]:
			for n in (3 if id==227 else 2):prior_mines(id,n,help)
			for n in 2:prior_mines(id,n,help,true)
	print("LEGACY228 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
