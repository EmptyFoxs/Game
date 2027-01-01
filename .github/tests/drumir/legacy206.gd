extends "legacy203.gd"

# DR34 tests are separate from walking through the Frontier and the Citadel.
const HARBOUR:={
	204:[7,"city","field",7,5],
	205:[7,"dungeon","temple",7,5],
	206:[30,"dungeon","dungeon",6,5]
}

func quay_old(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=HARBOUR[id]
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
	cfg.set_value("saga","edition",41)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid previous edition transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var required:=2-int(help) if id==204 and trace else 1
	var earned:=amount>=required
	var previous:String="ordeal" if id in [204,205] else "runes"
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
	for id:int in HARBOUR:
		var main:=4*id
		var clue:=main+1
		var data:Array=HARBOUR[id]
		for side in 2:
			start_city(id,true)
			s.witness.progress[main]=data[3]
			s.witness.progress[clue]=data[4]
			var pending:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==pending,"keep both unfinished actions "+str(id))
			s.signal_event(["kill","room","secret"][id-204],data[0],"temple" if id==205 else "")
			verify(not s.ready() and not s.trace_count and s.witness.progress==pending,"ordinary visit cannot close a clue "+str(id))
			s.witness.history[clue]=[data[0],data[2],side]
			cycle()
			verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==data[3],"only the physical clue is complete "+str(id))
			s.command("saga_care" if side else "saga_watch")
			verify(not s.tracing and not s.ready() and s.decision==1-side,"testimony is independent "+str(id))
			s.signal_event(["siege","dungeon","chest"][id-204],data[0],["defend","0",""][id-204])
			verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==data[3],"no credit from unrelated combat or loot "+str(id))
			s.witness.history[main]=[data[0],data[1],side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle "+str(id))
			s.command("saga_pick0")
			if id==205:
				s.command("saga_pick"+str(side))
				verify(s.deeds.get(id)==side and s.promise(212)==side,"spirit promise")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions "+str(id))
			verify(s.answers.size()>id and s.answers[id]==-1,"physical actions do not decide the vow "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[data[0],data[1],side] and s.witness.history.get(clue)==[data[0],data[2],side],"no second reward or lost outcome "+str(id))
		for problem in 3:
			start_city(id,false)
			for key in [main,clue]:
				var room:int=key-main+1
				s.witness.history[key]=[35 if problem==0 else data[0],"city" if id==206 and problem==1 else data[3-room if problem==1 else room],2 if problem==2 else 1]
				s.witness.progress[key]=data[room+2]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str([problem,key]))
		for help in [false,true]:
			for n in 2:quay_old(id,n,help)
			for n in range(3 if id==204 else 2):quay_old(id,n,help,true)
	print("LEGACY206 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
