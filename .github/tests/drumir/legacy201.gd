extends "legacy169.gd"

# DR34 tests are separate from walking through the Valley and the Frontier.
const CASES:={
	199:[17,"dungeon","city",4,4],
	200:[17,"city","house",8,4],
	201:[7,"field","dungeon",9,3]
}

func old_route(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=CASES[id]
	start_city(id,trace)
	s.answers[s.BOND]=int(help) if id==200 else int(not help)
	s.traces.clear()
	s.accounts.told.clear()
	# Before edition 40 neither ledger entry could be a genuine outcome.
	s.witness.history[k]=[data[0],data[1],0]
	s.witness.history[k+1]=[data[0],data[2],1]
	s.witness.progress[k]=data[3]
	s.witness.progress[k+1]=data[4]
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",39)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid edition 39 transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var required:=1 if id==199 and not trace else (3 if id==200 else 2)-int(help)
	var earned:=amount>=required
	var previous:String="ordeal" if id==201 else s.scene(id)[0]
	for reload in 2:
		var note:=str([id,amount,help,reload])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"retain previous credit "+note)
		verify(not s.witness.history.has(k) and not s.witness.history.has(k+1),"no invented outcome "+note)
		verify(s.witness.progress.get(k+int(trace),0)==(0 if earned else amount) and not s.witness.progress.has(k+int(not trace)),"one migration "+note)
		if earned and not trace:verify(s.encounter()[0]==previous,"keep the earned report "+note)
		if not reload:cycle()

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id:int in CASES:
		var main:=4*id
		var clue:=main+1
		var data:Array=CASES[id]
		for side in 2:
			start_city(id,true)
			s.witness.progress[main]=data[3]
			s.witness.progress[clue]=data[4]
			var pending:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==pending,"keep both unfinished actions "+str(id))
			s.signal_event(["gather","room","chest"][id-199],data[0],"house" if id==200 else "")
			verify(not s.ready() and not s.trace_count and s.witness.progress==pending,"ordinary visit cannot close a clue "+str(id))
			s.witness.history[clue]=[data[0],data[2],side]
			cycle()
			verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==data[3],"only the physical clue is complete "+str(id))
			s.command("saga_care" if side else "saga_watch")
			verify(not s.tracing and not s.ready() and s.decision==1-side,"testimony is independent "+str(id))
			s.signal_event(["boss","kill","gather"][id-199],data[0],"dungeon" if id==199 else "")
			verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==data[3],"no credit from unrelated combat or loot "+str(id))
			s.witness.history[main]=[data[0],data[1],side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions "+str(id))
			verify(s.answers.size()>id and s.answers[id]==(side if id==200 else -1),"the fence route sets the vow "+str(id))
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
			for n in range(4 if id==200 else 3):old_route(id,n,help,id==199)
	for n in 2:old_route(199,n,false)
	print("LEGACY201 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
