extends SceneTree
const Lamp=preload("res://imprint24/lamp.gd")
var failures:=0
var checks:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	for signum in [-1,1]:
		for start in 12:
			for owner in [1,2,3]:
				var l=Lamp.new()
				l.turn(start)
				check(not l.give(owner),"no premature handoff")
				l.tilt()
				for step in 12:
					l.examine()
					l.turn(signum)
				check(l.found==2,"only boat without alignment")
				l.slide(1)
				for step in 12:
					l.examine()
					l.turn(signum)
				check(l.found==6 and l.options()==[1,2],"chalk and boat")
				check(not l.give(3),"no duplicate without seal")
				l.tilt()
				for step in 12:
					l.examine()
					l.turn(signum)
				check(l.found==7 and l.give(owner),"custody")
				var save=ConfigFile.new()
				l.write(save)
				var b=Lamp.new()
				b.read_save(save)
				check(b.custody==owner and b.slot==start and b.raised and b.fragment==1 and b.returned_ticket==(owner!=1),"roundtrip")
				b.turn(1)
				check(b.examine()==0 and not b.give(2) and b.slot==start,"one decision")
				b.read_save(ConfigFile.new())
				check(b.found==0 and b.custody==0,"old profile")
	print("IMPRINT24 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
