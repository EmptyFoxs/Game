extends SceneTree
const Visit=preload("res://light22/visit.gd")
var failed:=0
var checks:=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)
func _initialize():go.call_deferred()
func go():
	for args in [[],["visit24","../../","0","1","12","0","0","1"],["visit24","city","36","0","12","3","2","0"],["visit24","land","7","0","12","4","2","1"]]:
		check(Visit.options(PackedStringArray(args)).is_empty(),"bad input")
	var i:=0
	for area in ["bridge","land","city","dungeon","forest","square"]:
		var g=load("res://world.tscn").instantiate()
		g.save_path="user://visit-test%d.cfg"%Time.get_ticks_usec()
		root.add_child(g)
		g.set_process(false)
		g.set_physics_process(false)
		# This test repeatedly destroys worlds under the headless audio driver.
		# Keep the preview's visual assertions independent of queued playback.
		g.sound.set_enabled(false)
		var v:=Visit.options(PackedStringArray(["visit24",area,"15",str(i%3),"18",str(i%4),str(i%3),"0"]))
		Visit.start(g,v)
		await process_frame
		await process_frame
		check(g.has_save and g.profiles.base!=g.SAVE and g.save_path!=g.SAVE,"isolated")
		check(g.build.job==i%3 and g.detail_quality()==i%4 and g.display16.shadow_mode==i%3,"hero and settings")
		check(g.camera and g.hero and not g.display16.adaptive,"ready")
		check(g.in_city==(area=="square") and g.wild.active==(area=="land") and g.locals.active==(area in ["city","dungeon"]),"area "+area)
		if g.locals.active:check(g.locals.region==15 and g.locals.kind==area,"local")
		if g.wild.active:check(g.wild.region(g.wild.pos())==15,"region")
		g.queue_free()
		await process_frame
		i+=1
	print("PREVIEW24 ",checks," checks ",failed," errors")
	quit(int(failed>0))
