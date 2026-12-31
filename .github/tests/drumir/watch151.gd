extends SceneTree

# Save fixtures for mixed orders. Actual taps belong to relief151/flash151.
const Saga=preload("res://saga/saga.gd")
const Transfer=preload("res://profiles/transfer.gd")
var s:=Saga.new()
var codec:=Transfer.new()
var failures:=[]
var checks:=0

func verify(ok:bool,reason:String):
	checks+=1
	if not ok:failures.append(reason)

func cycle():
	var cfg:=ConfigFile.new()
	var hero:=Transfer.Hero.new()
	hero.preset()
	hero.write(cfg)
	s.write(cfg)
	var decoded:=codec.decode(codec.encode(cfg))
	verify(decoded!=null,"transfer of a mixed profile")
	if decoded!=null:s.read_save(decoded)

func fixture():
	s.fresh()
	for i in 151:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s.witness.history[600]=[20,"dungeon",0]
	s.active=true
	s.paid=151
	s._prepare()

func _initialize():
	# Every legal joint position can be left on the shelf, with either
	# order active. Neither a saved route nor a room counts as a release.
	for station in [0,1,3,5,7,9,11,21,25]:
		for instrument in 9:
			for mode in 3:
				fixture()
				s.active=mode!=0
				s.tracing=mode==2
				s.witness.progress={604:station,605:instrument}
				cycle()
				verify(s.current()==151 and s.paid==151 and not s.ready() and s.decision==-1,"no early payment")
				verify(s.active==(mode!=0) and s.tracing==(mode==2),"shelf or active order")
				verify(s.witness.Relief.stage(s)==station and s.witness.Flash.stage(s)==instrument,"both mechanisms unchanged")
				verify(not s.witness.history.has(604) and not s.witness.history.has(605),"no imaginary witness")
	for watch in 2:
		for signal_side in 2:
			for answer in [-1,0,1]:
				fixture()
				s.witness.history[605]=[2,"dungeon",signal_side]
				s.witness.progress[604]=11
				s.trace_count=1
				s.decision=answer
				cycle()
				verify(not s.ready() and s.witness.Relief.stage(s)==11 and s.decision==answer,"flash does not pay for the watch")
				s.witness.history[604]=[2,"city",watch]
				s.witness.progress.erase(604)
				cycle()
				verify(s.ready() and s.encounter()[0]=="read","physical watch bypasses old arithmetic")
				s.witness.sign(s)
				s.answers.append(-1)
				s.paid=152
				s._prepare()
				cycle()
				verify(s.current()==152 and not s.ready(),"next order still pending")
				verify(s.witness.history.get(604)==[2,"city",watch] and s.witness.history.get(605)==[2,"dungeon",signal_side],"neither answer nor silence rewrites the signal")
				verify(s.echo(152).contains(s.witness.Relief.AFTER[watch]) and s.echo(152).contains(s.witness.Flash.AFTER[signal_side]),"both memories in the next chapter")
	for invalid in [-1,2,4,6,8,12,13,15,17,19,23,27,29,256]:
		fixture()
		s.witness.progress={604:invalid,605:9}
		s.witness.history[604]=[2,"dungeon",1]
		s.witness.history[605]=[2,"city",0]
		cycle()
		verify(not s.ready() and not s.witness.history.has(604) and not s.witness.history.has(605),"reject wrong building")
		verify(not s.witness.progress.has(604) and not s.witness.progress.has(605),"reject illegal states")
	print("WATCH151 ",checks," checks ",failures.size()," failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
