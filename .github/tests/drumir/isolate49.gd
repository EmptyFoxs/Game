extends "profiles.gd"

# Run only in a disposable XDG_DATA_HOME. The old roster is a pair of
# populated fixtures in the real pre-0.34 namespace, not a release build.
const OLD_PATH:="user://trail28.cfg"
const NEW_PATH:="user://trail34.cfg"
const SUFFIXES:=["",".hero2.cfg",".profiles"]

func test():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or OS.get_environment("ECHO_QA")!="1":
		quit(2)
		return
	for base in [OLD_PATH,NEW_PATH,"user://names19.cfg"]:
		for suffix in SUFFIXES:
			if FileAccess.file_exists(base+suffix):
				quit(2)
				return
	root.size=Vector2i(844,390)
	path=OLD_PATH
	await spawn()
	for key in ["class1","next","next","enter"]:await tap(key)
	g.town.data.silver=455
	g.save_game()
	for key in ["pause","title","confirm","new","class2","next","next","enter"]:await tap(key)
	g.town.data.silver=803
	g.save_game()
	check(g.profiles.selected==1,"two populated fixtures")
	await tap("pause")
	await tap("title")
	g.queue_free()
	await frames()
	var old:={}
	for suffix in SUFFIXES:
		old[suffix]=FileAccess.get_sha256(OLD_PATH+suffix)
		if old[suffix]=="":quit(3);return
	path=NEW_PATH
	await spawn()
	check(g.SAVE==NEW_PATH and g.page=="create" and not g.has_save and g.profiles.selected==0,"fresh start despite old active pointer")
	for key in ["class0","next","next","enter"]:await tap(key)
	check(g.build.job==0 and g.town.data.silver==g.town.DEFAULTS.silver and g.saga.answers.is_empty(),"fresh campaign and balance")
	g.town.data.silver=51
	g.save_game()
	for key in ["pause","title","confirm","new","class1","next","next","enter"]:await tap(key)
	g.town.data.silver=82
	g.save_game()
	await tap("pause")
	await tap("title")
	await restart()
	check(g.page=="title" and g.profiles.selected==1,"restored new selection")
	await tap("continue")
	check(g.build.job==1 and g.town.data.silver==82,"second hero")
	var code:String=g.profiles.export_hero(0)
	check(code.begins_with("DR34.") and not g.profiles.import_hero("DR28."+code.substr(5)),"old code cannot overwrite")
	check(g.profiles._activate(0) and g.town.data.silver==51 and g.build.job==0,"first hero intact")
	g.queue_free()
	await frames()
	for suffix in SUFFIXES:
		check(FileAccess.get_sha256(OLD_PATH+suffix)==old[suffix],"unchanged old file "+suffix)
	print("ISOLATE49 ",checks," checks ",failures," failures")
	quit(int(failures!=0))
