extends SceneTree

const Evidence=preload("res://chronicle/marsh32.gd")
const Scales=preload("res://belfry29/saltworks.gd")
var g
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(condition:bool,label:String):
	checks+=1
	if condition:return
	failures+=1
	push_error(label)

func run():
	root.size=Vector2i(640,360)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://marsh32_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	t.index=4
	t.records[0]=t.snapshot()
	t.restore(1)
	t.road.ingress=g.wild.center(9)+t.road.ENTRY[0]
	t.begin()
	await process_frame
	check(t.active and t.index==36 and t.step==0 and t.points.size()==3,"chapter 37 begins on its old route")
	if not t.active or t.points.size()!=3:
		quit(1)
		return
	for i in 3:
		var model=t.points[i].model
		check(model._kind=="marsh32" and model._idx==i and model._joint.get_child_count()==1,"distinct environmental prop %d"%i)
	for frame in 1200:
		if t.step>0:break
		g.destination=t.next_goal()
		g.step(1./60.)
	check(t.step==1 and t.marsh32.clues==7,"follow the physical trail to gather all three clues")
	check(t.choice(36)==-1 and t.progress(0)==4,"old plot and other route progress remain independent")
	check(t.marsh32.witness({}).contains("пришёл снизу"),"collected clues inform the witness scene")
	check(t.marsh32.witness({Evidence.RESCUE:true}).contains("спасённых"),"real prior rescue changes the witness scene")
	check(t.marsh32.witness({Evidence.SPILLWAY:true}).contains("старый канал"),"prior floodgate decision is reflected")
	check(Scales.new().inspect(t).contains("полой гире"),"the belfry scales recognize the roof clue")
	var report:=Evidence.new()
	check(report.inspect(1,true,{}).contains("лунным"),"night observation")
	check(report.inspect(1,false,{}).contains("Белая соль"),"daylight fallback")
	check(report.inspect(2,false,{Evidence.SCALES:true}).contains("коромысле"),"the clue recognizes a visit to the scales")
	var saved:=ConfigFile.new()
	check(saved.load(g.save_path)==OK,"trace progress saves at the next checkpoint")
	var transfer=g.profiles.transfer
	var copied=transfer.decode(transfer.encode(saved))
	check(copied!=null,"DR28 carries the original expedition layout")
	if copied!=null:
		report.read_save(copied)
		check(report.clues==7 and copied.get_value("expedition_1","part",0)==1,"new clues and old ordinal restore together")
		copied.erase_section_key("chronicle",Evidence.KEY)
		report.read_save(copied)
		check(report.clues==0 and copied.get_value("expedition_1","part",0)==1,"old saves invent no evidence and do not rewind")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("MARSH32 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
