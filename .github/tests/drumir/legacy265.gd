extends "legacy262.gd"

# Transfer fixtures only. Walking and contact controls are in quick263–265.
const ASH265:={
	263:["temple","inn","room","temple","read"],
	264:["dungeon","castle","secret","","read"],
	265:["city","inn","meet","Элкил","vow"]
}

func load61(extra:Dictionary):
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",61)
	for field in extra:cfg.set_value("saga",field,extra[field])
	var encoded:String=codec.encode(cfg)
	var old=codec.decode(encoded)
	verify(encoded.begins_with("DR34.") and old!=null,"decode previous edition")
	if old==null:return
	transfers+=1
	s.read_save(old)
	s.open()

func old265(id:int,amount:int,help:bool,trace:bool):
	start_city(id,trace)
	s.answers[s.BOND]=int(not help)
	s.accounts.told.clear()
	s.traces.clear()
	var main:=4*id
	var data:Array=ASH265[id]
	for i in 2:
		s.witness.history[main+i]=[0,data[i],i]
		s.witness.progress[main+i]=4
	var raw:={}
	raw["trace_count" if trace else "count"]=amount
	load61(raw)
	var two:=id==264 and trace and not help
	var earned:=amount>=(2 if two else 1)
	for j in 2:
		var tag:=str([id,amount,help,trace,j])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"restore only earned work "+tag)
		verify(not s.witness.history.has(main) and not s.witness.history.has(main+1),"no invented outcome "+tag)
		verify(not s.witness.progress.has(main) and s.witness.progress.get(main+1,0)==int(two and amount==1),"only a partial gather becomes an inspection "+tag)
		if earned and not trace:verify(s.encounter()[0]==data[4],"earned report "+tag)
		verify(not game.grants and s.paid==id,"no payment on import "+tag)
		if not j:cycle()

func fitting264():
	for job in [[0,0,0],[0,1,0],[3,15,3],[0,16,0],[-1,0,0],[1,1],["1",0,0]]:
		for earned in [false,true]:
			start_city(264,false)
			load61({"fittings34":{528:job,499:[1,2,0]},"count":int(earned)})
			var inspect:bool=not earned and job in [[0,1,0],[3,15,3]]
			for j in 2:
				verify(s.ready()==earned and s.witness.progress.get(1056,0)==int(inspect) and not s.witness.history.has(1056),"import the lever once "+str([job,earned,j]))
				verify(not s.fittings.work.has(528) and s.fittings.work.get(499)==[1,2,0],"consume only the old shaft fitting "+str([job,earned,j]))
				if not j:cycle()
	for field in ["heard34","proof34"]:
		for mark in [0,1,2,"1"]:
			start_city(265,false)
			load61({field:{265:mark}})
			cycle()
			verify(not s.ready() and not s.witness.history.has(1060) and s.witness.progress.get(1060,0)==int(mark is int and mark==1),"Elkil can only offer the key "+str([field,mark]))

func current265(id:int,side:int):
	var main:=4*id
	var clue:=main+1
	var data:Array=ASH265[id]
	var tag:=str([id,side])
	start_city(id,true)
	s.witness.progress[main]=4+side
	s.witness.progress[clue]=5-side
	var pending:Dictionary=s.witness.progress.duplicate()
	cycle()
	s.signal_event("room",0,data[1])
	verify(not s.ready() and not s.trace_count and s.witness.progress==pending,"arrival alone cannot give proof "+tag)
	s.witness.history[clue]=[0,data[1],1-side]
	cycle()
	verify(s.tracing and s.ready() and not s.witness.progress.has(clue) and s.witness.progress.get(main)==4+side,"separate unfinished action "+tag)
	s.command("saga_care" if side else "saga_watch")
	verify(not s.tracing and not s.ready() and s.decision==1-side,"independent testimony "+tag)
	s.signal_event(data[2],0,data[3])
	verify(not s.ready() and not s.main_count and s.witness.progress.get(main)==4+side,"ordinary event cannot settle the job "+tag)
	s.witness.history[main]=[0,data[0],side]
	cycle()
	verify(s.ready() and not s.tracing and not s.witness.progress.has(main) and s.encounter()[0]=="read","return to the report "+tag)
	s.command("saga_pick0")
	cycle()
	if id==264:
		verify(s.passed and not s.receipt and not game.grants and s.encounter()[0]=="deed" and s.promise(267)==-1,"keep the horn undecided")
		s.command("saga_pick"+str(side))
		cycle()
		verify(s.promise(267)==side,"carry the horn into 267")
	verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"single restored payment "+tag)
	verify(s.answers.size()>id and s.answers[id]==(side if id==265 else -1),"only the guest has a vote "+tag)
	s.command("saga_pick"+str(1-side))
	cycle()
	verify(game.grants==1 and s.witness.history.get(main)==[0,data[0],side] and s.witness.history.get(clue)==[0,data[1],1-side],"receipt frozen "+tag)

func path264(side:int):
	var room:String=["house","castle"][side]
	for wrong in [false,true]:
		start_city(264,false)
		s.deeds[20]=side
		s.oath=true
		var mark:int=1-side if wrong else side
		s.witness.progress[1058]=2+2*mark
		cycle()
		verify(s.oath and not s.ready() and s.witness.progress.get(1058,0)==(0 if wrong else 2+2*side),"only the matching record can resume "+str([side,wrong]))
		s.witness.history[1058]=[0,"castle" if mark else "house",mark]
		cycle()
		verify(s.oath and s.ready()!=wrong and not s.main_count and s.witness.history.has(1058)!=wrong,"only the actual promise opens the report "+str([side,wrong]))
		if wrong:continue
		verify(s.encounter()[0]=="read" and s.witness.history[1058]==[0,room,side],"room agrees with promise")
		s.command("saga_pick0")
		cycle()
		verify(s.passed and not s.receipt and not game.grants and s.encounter()[0]=="deed","promise does not select the horn")
		s.command("saga_pick"+str(1-side))
		cycle()
		verify(s.receipt and s.paid==265 and game.grants==1 and s.promise(267)==1-side and s.used_paths.get(264)==side,"keep both independent promises")
	start_city(264,false)
	s.deeds[20]=side
	s.oath=true
	s.witness.history[1058]=[0,"house" if side else "castle",side]
	cycle()
	verify(not s.witness.history.has(1058) and not s.ready(),"wrong address cannot authenticate the record")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	fitting264()
	for side in 2:path264(side)
	for id:int in ASH265:
		for help in [false,true]:
			for n in 2:old265(id,n,help,false)
			for n in 3:old265(id,n,help,true)
		for side in 2:current265(id,side)
		for invalid in 3:
			start_city(id,false)
			for i in 2:
				var k:=id*4+i
				s.witness.history[k]=[33 if invalid==0 else 0,"forge" if invalid==1 else ASH265[id][i],2 if invalid==2 else 0]
				s.witness.progress[k]=6
			cycle()
			for i in 2:
				var k:=id*4+i
				verify(not s.witness.history.has(k) and not s.witness.progress.has(k) and not s.ready(),"invalid evidence "+str([k,invalid]))
	start_city(264,false)
	s.witness.progress[1058]=1
	s.witness.history[1058]=[0,"house",0]
	cycle()
	verify(not s.witness.progress.has(1058) and not s.witness.history.has(1058) and not s.oath_count,"no manufactured promise")
	print("LEGACY265 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,12))
	quit(int(not failures.is_empty()))
