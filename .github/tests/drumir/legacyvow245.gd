extends "legacy245.gd"

# Database constraints only. path245 and passage245 cover the actual controls.
func promise_save245(side:int):
	var job=s.witness.Vow245
	start_city(245,false)
	s.answers[240]=side
	s.oath=true
	s.witness.progress[982]=3+3*side
	s.witness.progress[980]=4
	s.witness.progress[981]=1
	cycle()
	verify(s.oath and s.promise(245)==side and job.stage(s)==3+3*side and s.witness.progress.get(980)==4 and s.witness.progress.get(981)==1,"keep delivery, reflection and letter independently")
	s.witness.history[982]=[35,"city",1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(982),"the other promise cannot earn the chapter")
	for bad in [6-3*side,7]:
		s.witness.progress[982]=bad
		cycle()
		verify(not s.witness.progress.has(982) and not s.ready(),"wrong room or phase for the letter")
	s.witness.history[982]=[35,"city",side]
	var old:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(old)
	s.write(old)
	old.set_value("saga","edition",54)
	old.set_value("saga","oath_count",1)
	var decoded=codec.decode(codec.encode(old))
	verify(decoded!=null,"edition 54 DR34 with an earned promise")
	if decoded==null:return
	s.read_save(decoded)
	s.open()
	transfers+=1
	for reload in 2:
		verify(s.ready() and s.oath and s.promise(245)==side and not s.witness.history.has(982) and not s.witness.progress.has(980) and not s.witness.progress.has(981),"keep credit without inventing a delivery")
		if not reload:cycle()
	start_city(245,false)
	s.answers[240]=side
	s.oath=true
	s.witness.history[982]=[35,"city",side]
	cycle()
	verify(s.ready() and s.encounter()[0]=="read" and job.AFTER[side] in s.echo(246),"the post has arrived")
	s.command("saga_pick0")
	cycle()
	verify(s.receipt and s.paid==246 and game.grants==1 and s.used_paths.get(245)==side and job.result(s)==side,"deliver the original only once")
	s.command("saga_pick0")
	cycle()
	verify(game.grants==1 and job.result(s)==side,"no duplicate payment")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:promise_save245(side)
	print("LEGACYVOW245 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
