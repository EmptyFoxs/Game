extends "legacy239.gd"

# Database constraints only. pledge239 and relay239 cover the actual controls.
func promise_save239(side:int):
	var job=s.witness.Vow239
	start_city(239,false)
	s.answers[230]=side
	s.oath=true
	s.witness.progress[958]=3+3*side
	s.witness.progress[956]=4
	s.witness.progress[957]=1
	cycle()
	verify(s.oath and s.promise(239)==side and job.stage(s)==3+3*side and s.witness.progress.get(956)==4 and s.witness.progress.get(957)==1,"keep relief, visor and hood independently")
	s.witness.history[958]=[34,"city",1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(958),"the other promise cannot earn the chapter")
	for bad in [6-3*side,7]:
		s.witness.progress[958]=bad
		cycle()
		verify(not s.witness.progress.has(958) and not s.ready(),"wrong room or phase for the miners")
	s.witness.history[958]=[34,"city",side]
	var old:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(old)
	s.write(old)
	old.set_value("saga","edition",52)
	old.set_value("saga","oath_count",1)
	var decoded=codec.decode(codec.encode(old))
	verify(decoded!=null,"edition 52 DR34 with an earned promise")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1
	for reload in 2:
		verify(s.ready() and s.oath and s.promise(239)==side and not s.witness.history.has(958) and not s.witness.progress.has(956) and not s.witness.progress.has(957),"keep credit without inventing a delivery")
		if not reload:cycle()
	start_city(239,false)
	s.answers[230]=side
	s.oath=true
	s.witness.history[958]=[34,"city",side]
	cycle()
	verify(s.ready() and s.encounter()[0]=="read" and job.AFTER[side] in s.echo(240),"the relief has arrived")
	s.command("saga_pick0")
	cycle()
	verify(s.passed and not s.receipt and not game.grants and s.encounter()[0]=="deed","restore the pending keeper decision")
	s.command("saga_pick"+str(1-side))
	cycle()
	verify(s.receipt and s.paid==240 and game.grants==1 and s.used_paths.get(239)==side and s.promise(246)==1-side and job.result(s)==side,"deliver once, choose the keeper independently")
	s.command("saga_pick0")
	cycle()
	verify(game.grants==1 and job.result(s)==side,"no duplicate payment")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:promise_save239(side)
	print("LEGACYVOW239 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
