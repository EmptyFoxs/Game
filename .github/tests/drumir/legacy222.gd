extends "legacy220.gd"

const OFFICE:={
	221:[34,"city","castle",6,4,"meet","Жан","room","castle","vow"],
	222:[34,"dungeon","city",5,4,"secret","","meet","Сиреневый","ordeal"]
}

func prior_office(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=OFFICE[id]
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
	cfg.set_value("saga","edition",46)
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
		var note:=str([id,amount,help,reload])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"retain previous credit "+note)
		verify(not s.witness.history.has(k) and not s.witness.history.has(k+1),"no invented outcome "+note)
		verify(s.witness.progress.get(k+int(trace),0)==(0 if earned else amount) and not s.witness.progress.has(k+int(not trace)),"one migration "+note)
		if earned and not trace:verify(s.encounter()[0]==previous,"keep the earned report "+note)
		if not reload:cycle()

func shadow_oath(side:int):
	var job=s.witness.Vow222
	var stage:=1+2*side
	start_city(222,false)
	s.deeds[212]=side
	s.oath=true
	s.witness.progress[890]=stage
	s.witness.progress[888]=1
	cycle()
	verify(s.oath and job.stage(s)==stage and s.witness.progress.get(888)==1,"both routes stay open")
	s.witness.history[890]=[34,"city",1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(890),"a mismatched oath cannot collect")
	s.witness.progress[890]=3-2*side
	cycle()
	verify(not s.witness.progress.has(890) and not s.ready(),"cannot switch old bargains through DR34")
	s.witness.history[890]=[34,"city",side]
	var old:=ConfigFile.new()
	s.write(old)
	old.set_value("saga","edition",46)
	old.set_value("saga","oath_count",1)
	s.read_save(old)
	s.open()
	verify(s.ready() and s.oath and not s.witness.history.has(890) and not s.witness.progress.has(888),"prior oath retains credit without inventing a delivery")
	cycle()
	verify(s.ready() and s.oath and not s.witness.history.has(890),"previously earned promise remains payable")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:shadow_oath(side)
	for id:int in OFFICE:
		var main:=4*id
		var clue:=main+1
		var data:Array=OFFICE[id]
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
			verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==data[3],"no credit from unrelated combat or loot "+str(id))
			s.witness.history[main]=[data[0],data[1],side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle "+str(id))
			s.command("saga_pick0")
			cycle()
			if id==222:
				verify(s.passed and not s.receipt and s.encounter()[0]=="deed","couriers still need the decision")
				s.command("saga_pick"+str(1-side))
				cycle()
				verify(s.promise(228)==1-side,"the next promise survives")
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions "+str(id))
			verify(s.answers.size()>id and s.answers[id]==(side if id==221 else -1),"only the actual deal is a vow "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[data[0],data[1],side] and s.witness.history.get(clue)==[data[0],data[2],side],"no second reward or lost outcome "+str(id))
		for problem in 3:
			start_city(id,false)
			for key in [main,clue]:
				var room:int=key-main+1
				s.witness.history[key]=[35 if problem==0 else data[0],data[3-room if problem==1 else room],2 if problem==2 else 1]
				s.witness.progress[key]=data[room+2]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str([problem,key]))
		for help in [false,true]:
			for n in 2:prior_office(id,n,help)
			for n in 2:prior_office(id,n,help,true)
	print("LEGACY222 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
