extends "legacy169.gd"

# Recover both lines independently. Only a vow becomes an entry in answers.
func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id in [171,172,173]:
		var k:int=id*4
		var region:=7 if id==171 else 21
		var place:="city" if id==171 else "dungeon"
		var room:String=["castle","forge","dungeon"][id-171]
		for side in 2:
			start_city(id,true)
			s.witness.progress[k]=[211,31,3][id-171]
			s.witness.progress[k+1]=[2,6,5][id-171]
			var before:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==before,"unfinished jobs survive independently")
			s.witness.history[k+1]=[region,room,side]
			cycle()
			verify(s.ready() and not s.witness.progress.has(k+1) and s.witness.progress.has(k),"one physical clue")
			s.command("saga_care" if side else "saga_watch")
			s.witness.history[k]=[region,place,side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(k),"one report")
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"one payment and independent testimony")
			verify(s.answers[id]==(side if id==172 else -1) and s.witness.history.get(k)==[region,place,side],"record an action just once")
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
		cfg.set_value("saga","edition",31)
		cfg.set_value("saga","count",1)
		var old=codec.decode(codec.encode(cfg))
		verify(old!=null,"edition 31 import")
		if old!=null:
			s.read_save(old)
			s.open()
			transfers+=1
			verify(s.ready() and s.encounter()[0]==s.scene(id)[0] and not s.witness.history.has(k) and not s.witness.progress.has(k+1),"keep the old earned report")
			cycle()
			verify(s.ready() and s.encounter()[0]==s.scene(id)[0],"stable after migration")
	print("LEGACY173 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
