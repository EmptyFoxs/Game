extends SceneTree
# Exercise all authored paths through the ordinary game dispatcher. Check
# the real HUD hit regions, including direct action without questioning.
var g
var t
var voices
var checks:=0
var failures:=0
var screenshots:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok,note:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<20:printerr("voices23 ",t.index," ",voices.phase," ",note)

func key(action:String)->String:
	return "trail_voice_%d_%s_%s"%[t.index,voices.phase,action]

func choose(action:String):
	var id:=key(action)
	check(voices._options.has(id),"missing "+id)
	g.command(id)
	check(voices.phase==action,"dispatch "+action)

func ui(label:=""):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	for id in ["trail_decide0","trail_decide1","trail_back"]+voices._options.keys():
		check(zones.has(id),"missing "+id)
		if not zones.has(id):continue
		var box:Rect2=zones[id]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(box) and box.size.y>=51.,"clipped "+id)
		for other in zones:
			if other!=id:check(not box.intersects(zones[other]),"overlap "+id+" "+other)
	if not screenshots.is_empty() and label!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(screenshots+"/voices23_"+label+".png")

func inspect_text(s:String):
	var result:Array=voices._wrap(g.hud,s,705.)
	check(result[1].size()<=4 and result[0]>=23,"long speech "+s)
	for row in result[1]:
		check(g.hud.BODY.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,result[0]).x<=706.,"overflow "+row)

func chapter(i:int):
	t.index=i
	t.kind="meet"
	var data:Dictionary=voices.Text.SCENES[i]
	for line in [data.open,data.tell,data.yes,data.no,data.trick,data.aside[1]]:
		inspect_text(line)
	if i>0:
		inspect_text(voices.Text.MEMORY[i][4])
		var m:Array=voices.Text.MEMORY[i]
		t.company.party=[m[1]]
		for j in 2:
			t.decisions[m[0]]=j
			voices.enter(t)
			var memory:Array=voices._options.get(key("memory"),[])
			check(memory.size()==2 and memory[1].ends_with(m[2+j]),"companion memory")
		t.company.party.clear()
		t.living.clues[m[0]]=2
	voices.close()
	g.panel("trail_case")
	await ui("meet_"+str(i))
	check(voices.chapter==i and voices.clue==0,"lazy entry")
	choose("memory")
	var repeat:=key("ask")
	choose("ask")
	await ui("question" if i==0 else "")
	choose("wrong")
	g.command(repeat)
	check(voices.phase=="wrong" and voices.clue==0,"stale touch or unearned proof")
	await ui()
	choose("ask")
	choose("right")
	check(voices.clue==1,"deduction")
	await ui("clue" if i==0 else "")
	choose("aside")
	check(voices.clue==1 and voices._line==data.aside[1],"personal line")
	choose("right")
	check(voices._line==data.yes,"return to clue")
	g.command("trail_back")
	check(g.page=="" and voices.chapter==-1 and voices.portrait.view==null,"close portrait")
	for job in 3:
		g.build.job=job
		voices.enter(t)
		g.panel("trail_case")
		var prompt:Array=voices._options.get(key("trick"),[])
		check(prompt.size()==2 and prompt[1].ends_with(data.tricks[job]),"class prompt")
		choose("trick")
		check(voices.clue==2,"class trick")
		if job==2:await ui()
		choose("aside")
		check(voices.clue==2,"trick retained")
		g.command("trail_back")
	# Headless mode skips the extra render target, so check the rig directly.
	var body=voices.Speaker.new()
	g.add_child(body)
	body.prepare(data.role,i)
	body.respond("trick")
	body._process(.22)
	check(body._rig!=null and body._bones.size()>=13,"portrait rig")
	body.free()

func tap(id:String):
	await process_frame
	await process_frame
	check(g.hud.zones.has(id),"tap "+id)
	if not g.hud.zones.has(id):return
	var point:Vector2=g.hud.zones[id].get_center()
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=point
		event.pressed=down
		g.hud._input(event)

func commit(proof:int):
	t.fresh()
	t.step=t.steps23().find("meet")
	t.begin()
	g.hero.position=g.floor_pos(t.destination)
	t.tick(.05)
	await tap("trail_use")
	if g.page=="trail_film23":g.command("film23_skip")
	check(g.page=="trail_case" and voices.clue==0,"real witness")
	if proof==1:
		await tap(key("ask"))
		await tap(key("right"))
	elif proof==2:await tap(key("trick"))
	check(voices.clue==proof and t.evidence(0)==0 and t.choice(0)==-1,"no commitment yet")
	var decision:=proof%2
	await tap("trail_decide"+str(decision))
	check(g.page=="" and t.choice(0)==decision and t.evidence(0)==proof,"commit only once")
	g.command("trail_decide"+str(1-decision))
	check(t.choice(0)==decision and t.evidence(0)==proof,"ignore old decision")
	var saved:=ConfigFile.new()
	check(saved.load(g.save_path)==OK,"save exists")
	var copy=t.get_script().new()
	copy.read_save(saved)
	check(copy.evidence(0)==proof and copy.choice(0)==decision,"saved evidence and choice")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://voices23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	voices=t.voices
	t.active=true
	await process_frame
	for i in 12:await chapter(i)
	t.index=1
	for lead in 4:
		t.living.lead=lead
		voices.enter(t)
		inspect_text(voices._line)
		check(voices._line.begins_with(voices.Text.SCALE[lead]),"scales and drain")
	voices.close()
	t.active=false
	for proof in 3:await commit(proof)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	# The last case now plays a real Ogg stream. In fixed-FPS QA the
	# SceneTree can finish before the dummy audio driver mixes a buffer.
	voices.close()
	t.speech.stop()
	if is_instance_valid(t.speech.track):
		check(not t.speech.track.playing,"preview stopped on teardown")
		t.speech.track.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	voices=null
	t=null
	g=null
	for i in 8:
		OS.delay_msec(35)
		await process_frame
	print("VOICES23 checks=",checks," failures=",failures)
	quit(1 if failures else 0)
