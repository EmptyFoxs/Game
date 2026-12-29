extends "profiles.gd"

class Disk:
	var data:={}
	var slot:=0
	var full:=false
	func readSlot(i):return data.get(i,"")
	func current():return slot
	func writeSlot(i,v):
		if full:return false
		data[i]=v
		return true
	func selectSlot(i):
		slot=i
		return true

func test():
	root.size=Vector2i(844,390)
	await spawn()
	var disk:=Disk.new()
	g.profiles.pocket.store=disk
	for key in ["class0","next","next","enter"]:await tap(key)
	check(g.in_city and disk.data.has(0),"first hero saved")
	g.town.data.silver=78
	g.save_game()
	g.command("pause")
	g.command("title")
	for key in ["confirm","new","class2","next","next","enter"]:await tap(key)
	check(g.in_city and disk.slot==1 and disk.data.has(1),"second hero active")
	var previous:String=disk.data[1]
	disk.full=true
	g.town.data.silver=19
	g.save_game()
	check(g.profiles.pocket.warned and disk.data[1]==previous,"failed write keeps previous save")
	disk.full=false
	disk.data[2]="DR34.bad.bad"
	disk.data[3]="DR28."+previous.substr(5)
	var first:=path
	path+=".restart"
	await restart()
	var roster=g.profiles
	roster.pocket.store=disk
	roster.pocket.restore(roster)
	check(roster.selected==1 and roster._valid(1) and roster._valid(0),"restore two isolated saves")
	check(not roster._valid(2) and not roster._valid(3),"skip invalid or previous formats")
	check(roster._activate(1) and g.build.job==2 and g.town.data.silver!=19,"last good duelist")
	check(roster._activate(0) and disk.slot==0 and g.build.job==0 and g.town.data.silver==78,"switch pointer")
	var fixed:=FileAccess.get_sha256(roster.path(0))
	disk.data[0]=previous
	roster.pocket.restore(roster)
	check(FileAccess.get_sha256(roster.path(0))==fixed,"do not overwrite a local save")
	g.queue_free()
	await frames()
	for base in [first,path]:
		for suffix in ["",".hero2.cfg",".profiles"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base+suffix))
	print("POCKET34 ",checks," checks, failures ",failures)
	quit(int(failures!=0))
