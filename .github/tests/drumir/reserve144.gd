extends SceneTree

const Reserve=preload("res://saga/reserve144.gd")
var checks:=0
var failures:=0

class Witness:
	var progress:Dictionary={}
	var history:Dictionary={572:[33,"dungeon",0]}

class Trail:
	class Speech:
		func say(_trail,_text,_speaker):pass
	var speech:=Speech.new()

class Saga:
	var active:=true
	var tracing:=false
	var oath:=false
	var scout:=false
	var receipt:=false
	var witness:=Witness.new()
	var opened:=false
	func current()->int:return 144
	func ready()->bool:return false
	func signal_event(_kind,_region,_value):pass
	func open():opened=true

class Game:
	var saga:=Saga.new()
	var trail:=Trail.new()
	var saved:=0
	func save_game():saved+=1
	func note(_text,_seconds):pass

class Locals:
	var active:=true
	var kind:="dungeon"
	var region:=33
	var level:=0
	var vault:=false
	var annex:=false
	var g:=Game.new()
	var sites:Dictionary={}
	func near(_key)->bool:return true

class FakeNode:
	var mesh

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func make_loc()->Locals:
	var l:=Locals.new()
	for key in Reserve.SITES:
		l.sites[key]={"node":FakeNode.new(),"pos":Vector2.ZERO,"state":0}
	return l

func _initialize():
	var l:=make_loc()
	var s=l.g.saga
	check(Reserve.live(s),"chapter 144 should be live")
	check(Reserve.stage(s)==0,"initial stage")
	check(Reserve.route(l)==Reserve.SITES[0],"guard is first station")
	for key in Reserve.SITES.slice(0,3):
		Reserve.use(l,key)
	check(Reserve.stage(s)==3,"three stations retain progress")
	check(Reserve.route(l)==Reserve.SITES[3],"memorial is final station")
	Reserve.use(l,Reserve.SITES[3])
	check(s.witness.history.has(Reserve.RECORD),"seal is recorded")
	check(s.witness.history[Reserve.RECORD]==[33,"dungeon",0],"quiet outcome follows jade token")
	check(l.g.saved>0,"state is saved after every station")
	check(Reserve.route(l)=="","completed chapter has no route")
	print("RESERVE144 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
