extends "legacy164.gd"

func import29(amount:int,watch:bool):
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.answers[s.BOND]=int(watch)
	s.traces.clear()
	s.accounts.told.clear()
	s.write(cfg)
	cfg.set_value("saga","edition",29)
	cfg.set_value("saga","count",amount)
	var saved=codec.decode(codec.encode(cfg))
	verify(saved!=null,"valid old DR34")
	if saved==null:return
	s.read_save(saved)
	s.open()
	transfers+=1

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [168,169]:
		var primary:int=id*4
		var trace:=primary+1
		for side in 2:
			start_city(id,true)
			s.witness.progress[primary]=[52,143][id-168]
			s.witness.progress[trace]=[87,4][id-168]
			var old:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==old,"independent clocks and tow line")
			s.witness.history[trace]=[16,"cellar",side] if id==168 else [7,"dungeon",side]
			cycle()
			verify(s.ready() and not s.witness.progress.has(trace) and s.witness.progress.has(primary),"preserve parallel work")
			if id==168:
				s.command("saga_care" if side else "saga_watch")
				verify(s.tracing and s.decision<0,"cannot change a physical outlet on the receipt")
			s.command("saga_watch" if side else "saga_care")
			s.witness.history[primary]=[16,"castle",side] if id==168 else [7,"city",side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(primary),"keep one report")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==side,"one payment")
			verify(s.answers[id]==(side if id==168 else -1),"vow records the action")
		start_city(id,false)
		for key in [primary,trace]:
			s.witness.progress[key]=[35,104,121,7][[672,673,676,677].find(key)]
			s.witness.history[key]=[7,"market",0]
		cycle()
		for key in [primary,trace]:
			verify(not s.witness.progress.has(key) and not s.witness.history.has(key),"reject invalid entry "+str(key))
		start_city(id,false)
		s.witness.history[primary]=[16,"castle",0] if id==168 else [7,"city",0]
		s.witness.progress[trace]=1
		import29(1 if id==168 else 2,false)
		verify(s.ready() and s.encounter()[0]==("vow" if id==168 else "ordeal") and not s.witness.history.has(primary) and not s.witness.progress.has(trace),"preserve legacy puzzle")
	for help in [false,true]:
		start_city(169,false)
		import29(1,help)
		verify(s.ready()==help and s.witness.progress.get(676,0)==(0 if help else 130),"convert only partial hunt")
		cycle()
		verify(s.ready()==help and s.witness.progress.get(676,0)==(0 if help else 130),"do not migrate twice")
	print("LEGACY169 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
