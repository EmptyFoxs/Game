extends SceneTree
## At the doors of the throne room, reload the hero through the actual
## transfer format. Include old saves and unopened mail as distinct states.
var failures:=0
var checks:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool, label:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<10:printerr("FAIL ",label)
func run():
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://inherit23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	var codec=g.profiles.transfer
	var histories:={}
	for watch in [-1,0,1,2]:
		for post in range(-1,16):
			for companion in [false,true]:
				t.fresh()
				t.index=12
				if watch>=0:
					for i in 12:t.decisions[i]=i%2
					t.living.oath=1 if watch==2 else 2
					t.decisions[10]=1 if watch==2 else 0
					t.decisions[11]=0 if watch==0 else 1
				if post>=0:
					t.letters.status.fill(3)
					for i in 4:t.letters.status[[2,5,8,9][i]]=3+((post>>i)&1)
				if companion:
					t.company.party.append(1)
					t.company.requests[1]=6
				g.save_game()
				var cfg:=ConfigFile.new()
				check(cfg.load(g.save_path)==OK,"saved")
				var restored=codec.decode(codec.encode(cfg))
				check(restored!=null,"valid hero")
				if restored==null:continue
				var copy=t.get_script().new()
				copy.read_save(restored)
				check(copy.index==12 and copy.step==0 and copy.choice(12)<0,"untouched chapter 13")
				check(copy.living.ending(copy)==watch,"guard")
				check(copy.letters.status==t.letters.status,"letters")
				check(copy.company.has(1)==companion and copy.company.trust(copy,1)==t.company.trust(t,1),"companion and trust")
				var fate="unresolved" if post<0 else copy.letters._result()[0]
				check(post<0 or fate==t.letters._result()[0],"ending")
				histories[[copy.living.ending(copy),fate,copy.company.has(1)]]=true
	check(histories.size()==40,"4 guard states x 5 mail outcomes x 2 parties")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("INHERIT23 ",checks," checks, ",histories.size()," conditional histories, ",failures," failures")
	quit(1 if failures else 0)
