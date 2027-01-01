extends "legacy248.gd"

# Database constraints only. path246 and passage246 cover the actual controls.
func promise_save246(side:int):
	var job=s.witness.Vow246
	start_city(246,false)
	s.deeds[239]=side
	s.oath=true
	s.witness.progress[986]=2+2*side
	s.witness.progress[984]=4
	s.witness.progress[985]=1
	cycle()
	verify(s.oath and s.promise(246)==side and job.stage(s)==2+2*side and s.witness.progress.get(984)==4 and s.witness.progress.get(985)==1,"keep watch, forge and bead independently")
	s.witness.history[986]=[35,job.ROOMS[1-side],1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(986),"the other promise cannot earn the chapter")
	for bad in [4-2*side,5]:
		s.witness.progress[986]=bad
		cycle()
		verify(not s.witness.progress.has(986) and not s.ready(),"wrong room or phase for the keeper")
	s.witness.history[986]=[35,job.ROOMS[side],side]
	var old:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(old)
	s.write(old)
	old.set_value("saga","edition",55)
	old.set_value("saga","oath_count",1)
	var decoded=codec.decode(codec.encode(old))
	verify(decoded!=null,"edition 55 DR34 with an earned promise")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1
	for reload in 2:
		verify(s.ready() and s.oath and s.promise(246)==side and not s.witness.history.has(986) and not s.witness.progress.has(984) and not s.witness.progress.has(985),"keep credit without inventing a signal")
		if not reload:cycle()
	start_city(246,false)
	s.deeds[239]=side
	s.oath=true
	s.witness.history[986]=[35,job.ROOMS[side],side]
	cycle()
	verify(s.ready() and s.encounter()[0]=="read" and job.AFTER[side] in s.echo(247),"the whisper reached the watch")
	s.command("saga_pick0")
	cycle()
	verify(s.passed and not s.receipt and s.encounter()[0]=="deed","keep the choice after hearing the whisper")
	s.command("saga_pick"+str(1-side))
	cycle()
	verify(s.promise(253)==1-side and s.receipt and s.paid==247 and game.grants==1 and s.used_paths.get(246)==side and job.result(s)==side,"pay the watch only once")
	s.command("saga_pick0")
	cycle()
	verify(game.grants==1 and job.result(s)==side,"no duplicate payment")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:promise_save246(side)
	print("LEGACYVOW246 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
