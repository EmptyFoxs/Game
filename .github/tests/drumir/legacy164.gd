extends "legacy163.gd"

const RECORDS:={656:"house",657:"house",660:"temple",661:"market",664:"city",665:"cellar"}

func start_city(id:int,trace:bool):
	start163(false)
	while s.answers.size()<id:s.answers.append(0 if s.scene(s.answers.size())[0]=="vow" else -1)
	s.paid=id
	s._prepare()
	s.open()
	s.tracing=trace

func import28(amount:int):
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",28)
	cfg.set_value("saga","trace_count",amount)
	var copy=codec.decode(codec.encode(cfg))
	verify(copy!=null,"import edition 28")
	if copy!=null:
		s.read_save(copy)
		s.open()
		transfers+=1

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [164,165,166]:
		var primary:int=4*id
		var extra:=primary+1
		for side in 2:
			start_city(id,true)
			s.witness.progress[primary]=[6,45,111][id-164]
			s.witness.progress[extra]=5
			var old:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==old,"two independent saves "+str(id))
			s.signal_event("room",16,RECORDS[extra])
			verify(not s.ready(),"no credit for door")
			s.witness.history[extra]=[16,RECORDS[extra],side]
			cycle()
			verify(s.ready() and not s.witness.progress.has(extra) and not s.main_count,"resolve only trace")
			s.command("saga_watch" if side else "saga_care")
			s.signal_event(s.goal()[0],16,s.speaker() if id==164 else s.detail())
			verify(not s.tracing and not s.ready() and s.witness.progress.get(primary,-1)==old.get(primary,-2),"premature visit")
			s.witness.history[primary]=[16,RECORDS[primary],1-side]
			cycle()
			verify(s.ready() and not s.witness.progress.has(primary) and s.encounter()[0]=="read","no second trial")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1,"single payment")
			start_city(id,false)
			s.main_count=1
			s.witness.history[primary]=[16,RECORDS[primary],side]
			s.witness.progress[extra]=3
			import28(0)
			verify(s.ready() and s.encounter()[0]==("ordeal" if id==164 else s.scene(id)[0]) and not s.witness.history.has(primary) and not s.witness.progress.has(extra),"keep old journal and reject false memories")
		if id==164:continue
		for amount in [1,2]:
			start_city(id,true)
			s.answers[s.BOND]=int(id==165)
			s.traces.clear()
			s.accounts.told.clear()
			import28(amount)
			verify(s.ready()==(amount==2) and s.witness.progress.get(extra,0)==int(amount==1),"only convert partial gathering or combat "+str(id))
	print("LEGACY164 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
