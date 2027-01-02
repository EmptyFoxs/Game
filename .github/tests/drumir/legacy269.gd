extends "legacy265.gd"

# Transfer compatibility only. Real choices and returns run in cross269.
const GLASS269:={
	266:["city","dungeon","gather","","read"],
	267:["dungeon","temple","chest","","read"],
	268:["house","city","room","house","read"],
	269:["house","city","room","house","vow"]
}

func load62(extra:Dictionary):
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	cfg.set_value("saga","edition",62)
	for field in extra:cfg.set_value("saga",field,extra[field])
	var encoded:String=codec.encode(cfg)
	var old=codec.decode(encoded)
	verify(encoded.begins_with("DR34.") and old!=null,"decode previous edition")
	if old==null:return
	transfers+=1
	s.read_save(old)
	s.open()

func old269(id:int,amount:int,help:bool,trace:bool):
	start_city(id,trace)
	s.answers[s.BOND]=int(help)
	s.accounts.told.clear()
	s.traces.clear()
	var main:=4*id
	var data:Array=GLASS269[id]
	for i in 2:
		s.witness.history[main+i]=[0,data[i],i]
		s.witness.progress[main+i]=4
	var raw:={}
	raw["trace_count" if trace else "count"]=amount
	load62(raw)
	var two:=id==266 and not trace and not help
	var earned:=amount>=(2 if two else 1)
	for j in 2:
		var tag:=str([id,amount,help,trace,j])
		verify(s.current()==id and s.tracing==trace and s.ready()==earned,"restore only earned work "+tag)
		verify(not s.witness.history.has(main) and not s.witness.history.has(main+1),"no invented outcome "+tag)
		verify(not s.witness.progress.has(main+1) and s.witness.progress.get(main,0)==int(two and amount==1),"partial kill supplies the brace "+tag)
		if earned and not trace:verify(s.encounter()[0]==data[4],"earned report "+tag)
		verify(not game.grants and s.paid==id,"no payment on import "+tag)
		if not j:cycle()

func current269(id:int,side:int):
	var main:=4*id
	var clue:=main+1
	var data:Array=GLASS269[id]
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
	verify(s.receipt and s.paid==id+1 and game.grants==1 and s.traces.get(id)==1-side,"single restored payment "+tag)
	verify(s.answers.size()>id and s.answers[id]==(side if id==269 else -1),"only the final channel is a vow "+tag)
	s.command("saga_pick"+str(1-side))
	cycle()
	verify(game.grants==1 and s.witness.history.get(main)==[0,data[0],side] and s.witness.history.get(clue)==[0,data[1],1-side],"receipt frozen "+tag)


func _initialize():
	game.locals.setup(game)
	s.setup(game)
	for id:int in GLASS269:
		for help in [false,true]:
			for n in 3:old269(id,n,help,false)
			for n in 2:old269(id,n,help,true)
		for side in 2:current269(id,side)
		for invalid in 3:
			start_city(id,false)
			for i in 2:
				var k:=id*4+i
				s.witness.history[k]=[33 if invalid==0 else 0,"forge" if invalid==1 else GLASS269[id][i],2 if invalid==2 else 0]
				s.witness.progress[k]=6
			cycle()
			for i in 2:
				var k:=id*4+i
				verify(not s.witness.history.has(k) and not s.witness.progress.has(k) and not s.ready(),"invalid evidence "+str([k,invalid]))
	for side in 2:
		for id in [267,269]:
			start_city(id,false)
			if id==267:s.deeds[264]=side
			else:s.answers[0]=side
			s.oath=true
			var k:int=id*4+2
			s.witness.progress[k]=2+2*(1-side)
			s.witness.history[k]=[0,("inn" if id==269 else "castle") if not side else "house",1-side]
			cycle()
			verify(not s.witness.history.has(k) and not s.witness.progress.has(k) and not s.ready(),"do not invent an oath")
	print("LEGACY269 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,12))
	quit(int(not failures.is_empty()))
