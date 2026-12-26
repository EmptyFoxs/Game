extends SceneTree
var g
var t
var reader
var checks:=0
var failures:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok,note:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<15:printerr("dub23 ",note)

func ui():
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	for a in zones:
		if not a.begins_with("dub23"):continue
		var box:Rect2=zones[a]
		check(box.size.y>=51. and Rect2(Vector2.ZERO,g.hud.size).encloses(box),"clipped "+a)
		for b in zones:
			if b!=a:check(not box.intersects(zones[b]),"overlap "+a+" "+b)

func run():
	root.disable_3d=true
	g=load("res://world.tscn").instantiate()
	g.save_path="user://dub23test.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.sound.set_enabled(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.panel("pause")
	t=g.trail
	reader=t.speech
	await ui()
	check(g.hud.zones.has("dub23"),"pause entry")
	g.command("dub23")
	await ui()
	check(g.page=="trail_dub23" and g.hud.zones.has("dub23_test"),"preview")
	g.command("dub23_level")
	g.command("dub23_mode")
	g.command("dub23_speed")
	for sample in 4:
		g.command("dub23_test")
		check(is_instance_valid(reader.track) and reader.track.playing,"recorded sample")
		check(reader._caption.begins_with(reader.Lines.CAST[sample]),"cast preview")
		await process_frame
		await process_frame
	reader.focus(false)
	reader.track.stream=null
	for tick in 12:
		await process_frame
		OS.delay_msec(35)
	check(reader.queued.is_empty() and not reader._speaking,"interrupt on lost focus")
	reader.focus(true)
	g.command("trail_back")
	check(g.page=="pause","return to pause")
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"save")
	var other=reader.get_script().new()
	other.read_save(cfg)
	check(other.mode==1 and other.loudness==3 and other.speed==2,"persist controls")
	other.read_save(ConfigFile.new())
	check(other.mode==0 and other.loudness==2 and other.speed==1,"legacy defaults")
	var unique:={}
	var time:=0.
	for i in 12:
		t.index=i
		var a:Array=reader.scene(t)
		check(a.size()==3,"cue count")
		for row in a:
			check(row.duration>=2.5 and row.duration<10. and not row.text.is_empty(),"cue duration")
			check(row.speaker in reader.ROLES and not unique.has(row.key),"speaker or key")
			unique[row.key]=true
			time+=row.duration
	check(reader.Lines.ACTS.size()==15 and unique.size()==36,"three endings and twelve scenes")
	for i in 15:
		for j in 3:
			var file:="res://dub23/v%02d_%d.ogg"%[i,j]
			var clip:AudioStreamOggVorbis=load(file)
			check(clip and not clip.loop and clip.get_length()>1.5 and clip.get_length()<7.,file)
	for role in reader.Lines.CAST:
		check(reader.ROLES.has(role),"role missing")
	g.queue_free()
	await process_frame
	print("DUB23 ",checks," checks, opening dialogue ",snappedf(time,.1)," s, ",failures," failures")
	quit(0 if failures==0 else 1)
