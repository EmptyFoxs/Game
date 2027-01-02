extends "legacy258.gd"

# Saved data only. quick260–262 cover the actual controls in both orders.
const WINDOW262:={
	260:[0,"house","city",5,5,"room","house","meet","Дух Эрлоста","ordeal"],
	261:[0,"city","city",5,5,"meet","Таня","landmark","","vow"],
	262:[0,"city","house",5,5,"landmark","","room","house","runes"]
}

func prior_window(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=WINDOW262[id]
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
	cfg.set_value("saga","edition",60)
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
	for id in [261,262]:
		for mark in [-1,0,1,2,3,"1"]:
			start_city(id,id==261)
			var cfg:=ConfigFile.new()
			s.write(cfg)
			cfg.set_value("saga","edition",60)
			cfg.set_value("saga","rubbing34",{id:mark})
			s.read_save(cfg)
			cycle()
			verify(not s.ready() and s.witness.progress.get(1045 if id==261 else 1048,0)==int(mark in [1,2]) and not s.plaza.stages.has(id),"accept old rubbing as inspection only "+str([id,mark]))
	for id in [260,261]:
		for name in ["heard34","proof34"]:
			for mark in [1,2,"1"]:
				start_city(id,id==260)
				var cfg:=ConfigFile.new()
				s.write(cfg)
				cfg.set_value("saga","edition",60)
				cfg.set_value("saga",name,{id:mark})
				s.read_save(cfg)
				cycle()
				verify(not s.ready() and s.witness.progress.get(1041 if id==260 else 1044,0)==int(mark is int and mark==1),"no forged testimony "+str([id,name,mark]))
	for hour in 2:
		for wrong in [true,false]:
			start_city(260,false)
			s.deeds[255]=hour
			s.oath=true
			var choice:int=1-hour if wrong else hour
			s.witness.progress[1042]=choice*2+1
			cycle()
			verify(s.oath and not s.ready() and s.witness.progress.get(1042,0)==(0 if wrong else 1+hour*2),"no progress under a different watch")
			s.witness.history[1042]=[0,"castle" if choice else "inn",choice]
			cycle()
			verify(s.oath and s.ready()!=wrong and s.witness.history.has(1042)!=wrong and not s.main_count,"only the watch chosen in the Citadel can sign")
			if not wrong:
				verify(s.encounter()[0]=="read","no second signal puzzle")
				s.command("saga_pick0")
				cycle()
				verify(s.receipt and s.used_paths.get(260,-1)==hour and game.grants==1 and s.promise(260)==hour,"keep the hour on the receipt")
	for id:int in WINDOW262:
		var main:=4*id
		var clue:=main+1
		var data:Array=WINDOW262[id]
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
			verify(s.answers.size()>id and s.answers[id]==(side if id==261 else -1),"only Tanya records a vote "+str(id))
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
			for n in 2:prior_window(id,n,help)
			for n in 2:prior_window(id,n,help,true)
	print("LEGACY262 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
