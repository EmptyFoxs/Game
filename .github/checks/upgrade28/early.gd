extends SceneTree
# First pre-pier saves in the new generation. Use a disposable user folder
# shared across three processes, including two cold launches of the new code.
var fail:=0

func check(ok:bool,s:String):
	if not ok:
		printerr("FAIL "+s)
		fail+=1

func _initialize():
	OS.unset_environment("ECHO_QA")
	call_deferred("run")

func run():
	var temp:=OS.get_environment("DRUMIR_TEST_DIR")
	var args:=OS.get_cmdline_user_args()
	if temp.is_empty() or not OS.get_user_data_dir().begins_with(temp+"/") or not FileAccess.file_exists(temp+"/.early-saves"):
		quit(2)
		return
	if args.size()!=2 or args[0] not in ["create","reload","restart"] or args[1] not in ["3","4"]:
		quit(2)
		return
	var phase:=args[0]
	var version:=int(args[1])
	var build:=str(ProjectSettings.get_setting("application/config/version"))
	if phase=="create":
		if build!="0.28.0-dev"+args[1] or FileAccess.file_exists("user://trail28.cfg"):
			quit(3)
			return
	elif not FileAccess.file_exists("user://trail28.cfg"):
		quit(3)
		return
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	var t=g.trail
	var a=g.wild.wander
	var team:=[1,0] if version==3 else [0,1]
	var name:="Кира" if version==3 else "Тим"
	if phase=="create":
		check(g.page=="create" and not g.has_save,"start")
		g.draft.preset()
		g.draft.hero_name=name
		g.command("enter")
		g.command("world_open")
		t.decisions[0]=0
		t.decisions[5]=1
		t.company.party=team
		t.company.requests=[2,4,0,0,0]
		g.muted=true
		a.result=1
		a.grotto.opened=true
		a.grotto.choice=version-2
		if version==4:
			a.village.evidence=3
			a.village.day=1
			a.village.ending=2
			a.village.promised=2
			a.village.paid=true
	else:
		check(g.has_save and g.page=="title","resume")
		g.command("continue")
	await process_frame
	check(g.save_path=="user://trail28.cfg" and g.wild.active,"active")
	check(g.build.hero_name==name and g.muted,"profile")
	check(t.company.party==team and t.company.requests==[2,4,0,0,0],"party")
	check(a.result==1 and a.grotto.opened and a.grotto.choice==version-2,"village spring")
	if version==4:check(a.village.evidence==3 and a.village.ending==2 and a.village.promised==2 and a.village.paid,"workshop")
	print("EARLY ",version," ",phase," ",build," ",t.company.party," ",t.company.requests," failures ",fail)
	if fail==0:g.save_game()
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if fail==0 else 1)
