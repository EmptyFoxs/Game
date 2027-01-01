extends "legacy169.gd"

# Recover both lines independently. Only a vow becomes an entry in answers.
func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [177,178,179]:
		var k:int=id*4
		var region:=21
		var place:="inn" if id==177 else "city"
		var room:String=["cellar","forge","city"][id-177]
		for side in 2:
			start_city(id,true)
			s.witness.progress[k]=[2,1,2][id-177]
			s.witness.progress[k+1]=[3,1,1][id-177]
			var before:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==before,"unfinished jobs survive independently")
			s.witness.history[k+1]=[region,room,side]
			cycle()
			verify(s.ready() and not s.witness.progress.has(k+1) and s.witness.progress.has(k),"one physical clue")
			s.command("saga_watch" if (side if id==177 else not side) else "saga_care")
			s.witness.history[k]=[region,place,side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(k),"one report")
			s.command("saga_pick0")
			if id==177:s.command("saga_pick"+str(1-side))
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==(side if id==177 else 1-side),"one payment and independent testimony")
			verify(s.answers.size()>id and s.answers[id]==(side if id==179 else -1) and s.witness.history.get(k)==[region,place,side],"record an action just once")
		start_city(id,false)
		for entry in [k,k+1]:
			s.witness.progress[entry]=214
			s.witness.history[entry]=[region,"market",1]
		cycle()
		for entry in [k,k+1]:
			verify(not s.witness.progress.has(entry) and not s.witness.history.has(entry),"wrong room or impossible stage")
		start_city(id,false)
		s.witness.history[k]=[region,place,1]
		s.witness.progress[k+1]=2
		var cfg:=ConfigFile.new()
		var hero:=Transfer.Hero.new()
		hero.preset()
		hero.write(cfg)
		s.write(cfg)
		cfg.set_value("saga","edition",33)
		cfg.set_value("saga","count",2 if id==178 else 1)
		var old=codec.decode(codec.encode(cfg))
		verify(old!=null,"edition 33 import")
		if old!=null:
			s.read_save(old)
			s.open()
			transfers+=1
			var original:String="ordeal" if id==177 else s.scene(id)[0]
			verify(s.ready() and s.encounter()[0]==original and not s.witness.history.has(k) and not s.witness.progress.has(k+1),"keep the old earned report")
			cycle()
			verify(s.ready() and s.encounter()[0]==original,"stable after migration")
	for watch in [false,true]:
		start_city(178,false)
		s.answers[s.BOND]=int(watch)
		s.traces.clear()
		s.accounts.told.clear()
		var old_cfg:=ConfigFile.new()
		var adventurer:=Transfer.Hero.new()
		adventurer.preset()
		adventurer.write(old_cfg)
		s.write(old_cfg)
		old_cfg.set_value("saga","edition",33)
		old_cfg.set_value("saga","count",1)
		old_cfg.set_value("saga","trace_count",0)
		var partial=codec.decode(codec.encode(old_cfg))
		verify(partial!=null,"import old progress")
		if partial==null:continue
		s.read_save(partial)
		s.open()
		transfers+=1
		for reload in 2:
			verify(s.ready()==(not watch) and s.witness.progress.get(712,0)==int(watch),"keep the first shard or a completed signal with gathering help")
			if not reload:cycle()
	print("LEGACY179 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
