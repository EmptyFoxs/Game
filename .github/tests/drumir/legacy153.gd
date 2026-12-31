extends SceneTree

# Profile fixtures, not a walk through the map. The previous build stored
# a ready vow after speaking to Bagira and one or two gathered materials.
const Desk=preload("story15.gd")
const Transfer=preload("res://profiles/transfer.gd")
const CITY:=612
const MOAT:=613
const ORDERS:=[0,1,3,5,7,9,11]
const SCENTS:=[0,1,2,3,39,126,127,130,131,188,254,255]
var game:=Desk.Reader.new()
var s=game.saga
var codec:=Transfer.new()
var checks:=0
var failures:=[]
var transfers:=0

func verify(ok:bool,reason:String):
	checks+=1
	if not ok:failures.append(reason)

func fixture():
	s.fresh()
	game.grants=0
	for i in 153:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.answers[s.BOND]=1
	s.witness.history[608]=[2,"city",0]
	s.witness.history[609]=[2,"dungeon",1]
	s.active=true
	s.paid=153
	s._prepare()
	s.open()

func cycle(dev55:=false):
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	if dev55:cfg.set_value("saga","edition",20)
	var text:=codec.encode(cfg)
	var decoded:=codec.decode(text)
	verify(text.begins_with("DR34.") and decoded!=null,"valid DR34")
	if decoded==null:return
	transfers+=1
	s.read_save(decoded)
	s.open()
	verify(s.witness.history.get(608)==[2,"city",0] and s.witness.history.get(609)==[2,"dungeon",1],"defence and patrol in 152 survive transfer")

func check_receipt(side:int):
	verify(s.receipt and s.awarded and s.paid==154 and s.answers.size()==154 and s.answers.back()==side and game.grants==1,"one award for the chosen outcome")
	cycle()
	s.command("saga_pick0")
	verify(s.receipt and s.current()==153 and s.answers.back()==side and game.grants==1,"receipt is not payable twice")
	s.command("saga_next")
	cycle()
	verify(s.current()==154 and not s.ready() and s.paid==154 and s.answers[153]==side and game.grants==1,"154 open with the original vow")
	verify(not s.witness.progress.has(CITY) and not s.witness.progress.has(MOAT),"unfinished work cleared on signature")

func former_vow():
	for side in 2:
		fixture()
		s.main_count=1
		s.accounts.told[153]=1-side
		cycle(true)
		verify(s.ready() and s.encounter()[0]=="vow" and s.accounts.told.get(153)==1-side,"DEV55 meeting remains answerable")
		s.command("saga_trace")
		cycle()
		s.command("saga_trace")
		verify(s.ready() and s.encounter()[0]=="vow","switching tasks keeps the old choice")
		s.command("saga_pick"+str(side))
		check_receipt(side)
		verify(not s.witness.history.has(MOAT),"old meeting never invents a scent outcome")

func former_harvest():
	# None, Mira, and a helpful decision within the support window.
	for aid in 3:
		for goods in [0,1,2]:
			for answer in [-1,0,1]:
				var full:bool=goods>=(2 if aid==0 else 1)
				if not full and answer>=0:continue
				fixture()
				if aid==1:s.answers[s.BOND]=0
				if aid==2:s.traces[152]=0
				verify(s._has_help("gather")==bool(aid),"old help condition")
				s.trace_count=goods
				s.decision=answer
				s.tracing=answer<0
				for first in [true,false]:
					cycle(first)
					verify(s.trace_count==int(full) and s.decision==answer and s.tracing==(answer<0),"old gather state "+str([aid,goods,answer,first]))
					verify(not s.witness.history.has(MOAT) and not s.main_count and not game.grants,"gathering is not a physical outcome")
					var wool:=127 if goods==1 and not full else 0
					verify(s.witness.progress.get(MOAT,0)==wool,"old partial gather becomes dry wool exactly once")
				if answer<0:
					s.command("saga_watch")
					verify(s.decision==(1 if full else -1) and s.tracing!=full,"only an earned response can be signed")

func unfinished():
	for city in ORDERS:
		for scent in SCENTS:
			for mode in 4:
				fixture()
				s.active=bool(mode&1)
				s.tracing=bool(mode&2)
				if city:s.accounts.told[153]=mode&1
				s.witness.progress={CITY:city,MOAT:scent}
				cycle()
				verify(s.current()==153 and s.paid==153 and not s.ready() and s.decision==-1,"unpaid assignments")
				verify(s.active==bool(mode&1) and s.tracing==bool(mode&2),"shelf and selected line")
				verify(s.witness.progress.get(CITY,0)==city and s.witness.progress.get(MOAT,0)==scent,"restored orders and scent "+str([city,scent,mode]))
				s.signal_event("meet",2,"Багира")
				s.signal_event("gather",2,"wood")
				s.signal_event("dungeon",2,"0")
				verify(not s.ready() and not s.main_count and not s.trace_count,"meeting or ordinary materials cannot resolve either task")
				verify(not s.witness.history.has(CITY) and not s.witness.history.has(MOAT),"no invented outcomes")

func outcome(city:int,moat:int,answer:int,city_first:bool):
	fixture()
	s.accounts.told[153]=1-city
	s.witness.progress={CITY:3,MOAT:189}
	if city_first:
		s.witness.progress.erase(CITY)
		s.witness.history[CITY]=[2,"city",city]
	s.command("saga_trace")
	cycle()
	verify(s.tracing and not s.ready() and s.main_count==int(city_first) and s.witness.progress.get(MOAT)==189,"independent unfinished lead")
	s.witness.history[MOAT]=[2,"dungeon",moat]
	s.witness.progress.erase(MOAT)
	cycle()
	verify(s.ready() and s.trace_count==1 and not game.grants,"recovered scent report")
	s.command(["saga_trace","saga_care","saga_watch"][answer+1])
	cycle()
	verify(not s.tracing and s.decision==answer and s.ready()==city_first,"testimony cannot decide the city outcome")
	if not city_first:
		verify(s.witness.progress.get(CITY)==3,"unfinished city work preserved")
		s.witness.progress.erase(CITY)
		s.witness.history[CITY]=[2,"city",city]
	cycle()
	verify(s.ready() and s.encounter()==["read","Сообщить Багире",s.witness.Paw.AFTER[city]] and s.main_count==1,"physical result only needs a report")
	s.command("saga_pick1")
	verify(not s.receipt and not game.grants,"no second answer button")
	s.command("saga_pick0")
	check_receipt(city)
	verify(s.traces.get(153,-1)==answer and s.accounts.told.get(153)==1-city,"testimony and lead remain independent")
	verify(s.witness.history.get(CITY)==[2,"city",city] and s.witness.history.get(MOAT)==[2,"dungeon",moat],"silence or contrary answer does not rewrite either outcome")
	verify(s.echo(154)==s.witness.Paw.AFTER[city]+" "+s.witness.Scent.AFTER[moat],"154 recalls both physical outcomes")

func invalid_records():
	for bad in [-1,2,4,6,8,10,12,13,15,32,127,255,256]:
		fixture()
		s.witness.progress={CITY:bad,MOAT:128+(bad&1)}
		s.witness.history[CITY]=[2,"dungeon",0]
		s.witness.history[MOAT]=[2,"city",1]
		cycle()
		verify(not s.witness.history.has(CITY) and not s.witness.history.has(MOAT),"wrong venue")
		verify(not s.witness.progress.has(CITY) and not s.witness.progress.has(MOAT),"bad order or impossible damp state")
		verify(not s.main_count and not s.trace_count and not s.ready(),"corrupted profile gives no credit")

func _initialize():
	game.locals.setup(game)
	s.setup(game)
	former_vow()
	former_harvest()
	unfinished()
	for city in 2:
		for moat in 2:
			for answer in [-1,0,1]:
				for city_first in [false,true]:outcome(city,moat,answer,city_first)
	invalid_records()
	s.g=null
	print("LEGACY153 ",checks," checks ",transfers," DR34 ",failures.size()," failures ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
