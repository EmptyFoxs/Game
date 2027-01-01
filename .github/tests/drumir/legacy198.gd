extends "legacy169.gd"

# Family and departure records are separate from the journal decision.
func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [197,198]:
		var main:int=4*id
		var clue:=main+1
		var place:="market" if id==197 else "dungeon"
		var last:=[5,4] if id==197 else [7,2]
		for side in 2:
			start_city(id,true)
			s.witness.progress[main]=last[0]
			s.witness.progress[clue]=last[1]
			var pending:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==pending,"keep both unfinished actions "+str(id))
			s.witness.history[clue]=[25,place,side]
			cycle()
			verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==last[0],"only the physical clue is complete")
			s.command("saga_care" if side else "saga_watch")
			verify(not s.tracing and not s.ready() and s.decision==1-side,"testimony is independent")
			s.witness.history[main]=[25,"city",side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions")
			verify(s.answers.size()>id and s.answers[id]==(side if id==197 else -1),"the family route sets the vow")
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[25,"city",side] and s.witness.history.get(clue)==[25,place,side],"no second reward or lost outcome")
		for wrong in [[25,place,1],[35,"city",0],[25,"city",2]]:
			start_city(id,false)
			s.witness.history[main]=wrong
			s.witness.history[clue]=[wrong[0],"city" if wrong[1]==place else place,wrong[2]]
			for key in [main,clue]:s.witness.progress[key]=last[key-main]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str(key))
		start_city(id,false)
		s.witness.history[main]=[25,"city",1]
		s.witness.progress[clue]=1
		var cfg:=ConfigFile.new()
		var hero:=Transfer.Hero.new()
		hero.preset()
		hero.write(cfg)
		s.write(cfg)
		cfg.set_value("saga","edition",38)
		cfg.set_value("saga","count",1)
		var old=codec.decode(codec.encode(cfg))
		verify(old!=null,"valid edition 38 transfer")
		if old==null:continue
		s.read_save(old)
		s.open()
		transfers+=1
		for reload in 2:
			verify(s.ready() and s.encounter()[0]==s.scene(id)[0] and not s.witness.history.has(main) and not s.witness.progress.has(clue),"keep the old earned report "+str(id))
			if not reload:cycle()
	print("LEGACY198 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
