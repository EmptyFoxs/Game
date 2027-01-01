extends "legacy206.gd"

# DR34 tests are separate from walking through the Citadel.
const BRAZIER:={
	207:[30,"city","city",4,3],
	208:[30,"castle","dungeon",7,4],
	209:[30,"dungeon","city",5,5]
}

func citadel_old(id:int,amount:int,help:bool,trace:=false):
	var k:=4*id
	var data:Array=BRAZIER[id]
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
	cfg.set_value("saga","edition",42)
	cfg.set_value("saga","trace_count" if trace else "count",amount)
	var old=codec.decode(codec.encode(cfg))
	verify(old!=null,"valid previous edition transfer")
	if old==null:return
	s.read_save(old)
	s.open()
	transfers+=1
	var required:=1
	var earned:=amount>=required
	var previous:String="vow" if id==207 else "read"
	for reload in 2:
		var note:=str([id,amount,help,reload])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"retain previous credit "+note)
		verify(not s.witness.history.has(k) and not s.witness.history.has(k+1),"no invented outcome "+note)
		verify(s.witness.progress.get(k+int(trace),0)==(0 if earned else amount) and not s.witness.progress.has(k+int(not trace)),"one migration "+note)
		if earned and not trace:verify(s.encounter()[0]==previous,"keep the earned report "+note)
		if not reload:cycle()

func rescue_oath(side:int):
	var job=s.witness.Oath204
	var stage:=2+2*side
	start_city(204,false)
	s.deeds[195]=side
	s.oath=true
	s.witness.progress[818]=stage
	s.witness.progress[816]=1
	cycle()
	verify(s.oath and job.stage(s)==stage and s.witness.progress.get(816)==1,"both routes stay open")
	s.witness.history[818]=[7,"city",1-side]
	cycle()
	verify(not s.ready() and not s.witness.history.has(818),"a mismatched oath cannot collect")
	s.witness.progress[818]=4-2*side
	cycle()
	verify(not s.witness.progress.has(818) and not s.ready(),"cannot switch old deeds through DR34")
	s.witness.history[818]=[7,"city",side]
	var old:=ConfigFile.new()
	s.write(old)
	old.set_value("saga","edition",42)
	old.set_value("saga","oath_count",1)
	s.read_save(old)
	s.open()
	verify(s.ready() and s.oath and not s.witness.history.has(818) and s.witness.progress.get(816)==1,"prior oath retains credit without a new rescue")
	cycle()
	verify(s.ready() and s.oath and not s.witness.history.has(818),"previously earned promise remains payable")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for side in 2:rescue_oath(side)
	for id:int in BRAZIER:
		var main:=4*id
		var clue:=main+1
		var data:Array=BRAZIER[id]
		for side in 2:
			start_city(id,true)
			s.witness.progress[main]=data[3]
			s.witness.progress[clue]=data[4]
			var pending:Dictionary=s.witness.progress.duplicate()
			cycle()
			verify(not s.ready() and s.witness.progress==pending,"keep both unfinished actions "+str(id))
			s.signal_event("landmark" if id==207 else ("meet" if id==209 else "chest"),30,"Павший" if id==209 else "")
			verify(not s.ready() and not s.trace_count and s.witness.progress==pending,"ordinary visit cannot close a clue "+str(id))
			s.witness.history[clue]=[data[0],data[2],side]
			cycle()
			verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==data[3],"only the physical clue is complete "+str(id))
			s.command("saga_care" if side else "saga_watch")
			verify(not s.tracing and not s.ready() and s.decision==1-side,"testimony is independent "+str(id))
			s.signal_event("meet" if id==207 else ("dungeon" if id==209 else "room"),30,"Серафим" if id==207 else ("0" if id==209 else "castle"))
			verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==data[3],"no credit from unrelated combat or loot "+str(id))
			s.witness.history[main]=[data[0],data[1],side]
			cycle()
			verify(not s.tracing and s.ready() and s.encounter()[0]=="read" and not s.witness.progress.has(main),"restore the action without a second puzzle "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"pay once after restoring both actions "+str(id))
			verify(s.answers.size()>id and s.answers[id]==(side if id==207 else -1),"only the gate resolves a vow "+str(id))
			s.command("saga_pick0")
			cycle()
			verify(game.grants==1 and s.witness.history.get(main)==[data[0],data[1],side] and s.witness.history.get(clue)==[data[0],data[2],side],"no second reward or lost outcome "+str(id))
		for problem in 3:
			start_city(id,false)
			for key in [main,clue]:
				var room:int=key-main+1
				s.witness.history[key]=[35 if problem==0 else data[0],"castle" if id==207 and problem==1 else data[3-room if problem==1 else room],2 if problem==2 else 1]
				s.witness.progress[key]=data[room+2]+1
			cycle()
			for key in [main,clue]:
				verify(not s.witness.history.has(key) and not s.witness.progress.has(key) and not s.ready(),"wrong place, outcome or stage "+str([problem,key]))
		for help in [false,true]:
			for n in 2:citadel_old(id,n,help)
			for n in 2:citadel_old(id,n,help,true)
	print("LEGACY208 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
