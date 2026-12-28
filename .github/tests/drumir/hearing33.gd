extends "wander28.gd"

var used:={}
const Lens=preload("res://listen33/gate.gd")
const Bank=preload("res://listen33/bank.gd")

func clip(who:String,text:String)->String:
	var file:String=g.trail.speech.recording(text,who)
	verify(file!="" and ResourceLoader.exists(file),"no take "+who+" "+text)
	if file!="":used[file]=true
	return file

func inspect(t):
	var reader=t.speech
	var seen:={}
	for role in Bank.TAKES:
		for line in Bank.TAKES[role]:
			var file:String=reader.recording(line,role)
			verify(not seen.has(file),"duplicate "+file)
			seen[file]=true
			var stream:AudioStreamOggVorbis=load(file)
			verify(stream and not stream.loop and stream.get_length()>1.5 and stream.get_length()<19.,file)
			verify(reader.recording(line+"!","voice").is_empty(),"changed text")
			verify(reader.recording(line,role+"?").is_empty(),"wrong speaker")
	verify(seen.size()==106,"voice count")
	var v=t.voyage
	for cue in v.doors.LINES.values():clip(cue[0],cue[1])
	clip("Мастер",v.doors.NOTE)
	var testimony:Dictionary=t.voices.Text.SCENES[0]
	for key in ["open","tell","no","yes","trick"]:clip(testimony.speaker,testimony[key])
	clip(testimony.speaker,testimony.aside[1])
	for choice in 2:
		var plan:Array=v.Scenes.plan(t,0,choice)
		for district in plan:
			clip(district.speaker,district.line)
			clip(district.speaker,district.answer)
			for i in district.actions.size():
				if district.actions[i]=="question":clip(district.speaker,v.board.Questions.clue(district.names[i],0)[0])
		var w0:Array=v.Crossing.STORIES[0]
		clip(w0[0],w0[1])
		clip(w0[0],w0[2+choice][2])
	for id in Lens.LINES:
		var path33:=clip("guard"," ".join(Lens.LINES[id]))
		var levels:String=Lens.Mouth.LEVELS[id]
		var audio:AudioStreamOggVorbis=load(path33)
		verify(absf(levels.length()/float(Lens.Mouth.RATE)-audio.get_length())<.05,"jaw duration "+id)
		verify(levels.contains("AAA") and levels.contains("M"),"jaw range "+id)
		verify(Lens.Mouth.sample(levels,audio.get_length()+.1)==0.,"jaw release "+id)
	clip("guard"," ".join(t.journal.introduction(t)))
	var town=g.town
	for key in ["guard","merchant","smith","herald","priest","gravekeeper"]:
		town.speaker=key
		for status in 4:
			town.data.courier=status%2
			town.data.patrol=status
			town.data.souls=status%2
			town.data.oath=status>1
			town.data.prayer=status%2
			clip(key," ".join(town.choices().text.slice(0,2)))
	town.fresh()
	for n in 2:
		t.decisions[5]=0
		if n:g.locals.marks["bell29/rescue"]=true
		var e=t.company.embers
		for row in e._lines(a):clip(t.company.name_of(row[0]),row[1])
		for id in [1,2]:
			e.absent=id
			g.hero.position=g.floor_pos(a.POINTS[1 if id==2 else 0])
			var line=e._lines(a)[0]
			if line[0]>=0:clip(t.company.name_of(line[0]),line[1])
			else:verify(false,"companion line")
		e.absent=-1
	t.decisions.clear()
	for sample in 5:
		g.locals.marks.clear()
		if sample==1:g.locals.marks["bell29/rescue"]=true
		if sample==2:g.locals.marks["bell29/spillway"]=true
		t.marsh32.pond=sample>=3
		t.marsh32.clues=7 if sample==4 else 0
		t.company.party=[2] if sample==4 else []
		t.name27.signed_name=sample>=2
		t.name27.charter=sample-1
		for chapter in range(36,48):
			t.index=chapter
			var beats:Array=t.marsh32.beats(t) if chapter<40 else t.forge32.beats(t) if chapter<44 else t.frost32.beats(t)
			verify(beats.size()==2,"beats")
			if chapter==36:
				var clue:String=["очнулся","спасённых","старый канал","очнулся","стропилах"][sample]
				verify(beats[0].speaker=="Лодочник" and beats[0].text.contains(clue),"boatman speaks for himself")
				verify(t.Story.JOURNEYS[chapter].intro[0].contains("я нашла"),"merchant retains her own line")
			reader.align_recordings(beats)
			for cue in beats:
				var take:=clip(cue.speaker,cue.text)
				if not take.is_empty():
					verify(cue.duration>=load(take).get_length(),"truncated "+take)
	for take in seen:verify(used.has(take),"unreachable "+take)

func visible_buttons():
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var h=g.hud
	var bounds=Rect2(Vector2.ZERO,h.size)
	for key in h.zones:
		verify(bounds.encloses(h.zones[key]),"outside screen "+key)
		for other in h.zones:
			if key!=other:verify(not h.zones[key].intersects(h.zones[other]),key+" overlaps "+other)

func walk_to_guard():
	g.town.visit("guard")
	for i in 420:
		if g.page!="":break
		g.step(1./60.)
		if g.page=="":g.update_camera(1./60.)
	verify(g.page=="talk" and g.town.speaker=="guard","walk to guard")

func run():
	path="user://hearing33_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	var r=t.speech
	var scene=g.town.hearing
	g.muted=false
	r.mode=1
	var people:={}
	for passer in g.town.walkers:people[passer.node]=passer.node.visible
	await walk_to_guard()
	verify(scene.active and scene.topic=="guard","intro")
	if not scene.active:
		quit(1)
		return
	var gate_actor=g.town.npcs.guard
	verify(gate_actor.timed_voice,"guard mouth follows recording")
	for sec in [2.05,4.14,5.48,7.12]:
		verify(Lens.Mouth.sample(scene._levels,sec)<.01,"jaw closed in pause "+str(sec))
	var peak:=0.
	for frame in 36:peak=maxf(peak,Lens.Mouth.sample(scene._levels,frame/25.))
	verify(peak>.72,"first sentence")
	var before=scene._old.cam
	var fov=scene._old.fov
	var near=scene._old.near
	var hero=g.hero.position
	var guard=g.town.npcs.guard.position
	verify(is_instance_valid(r.track) and r.track.playing and r.track.stream.resource_path.ends_with("/guard.ogg"),"recordings only")
	await visible_buttons()
	var offer:Rect2=g.hud.zones.trail_offer
	verify(offer.end.y<100 and offer.position.x>g.hud.size.x*.7,"offer clear of prop")
	await press("hear33_lamp")
	verify(r.track.stream.resource_path.ends_with("/lamp.ogg") and g.town.data.gate33==1,"lamp")
	await press("hear33_lesson")
	verify(r.track.stream.resource_path.ends_with("/lesson.ogg") and g.town.data.gate33==1,"lesson")
	g.muted=true
	await press("hear33_pipe")
	for i in 187:g._process(1./60.)
	verify(scene._last==7 and not r.track.playing,"eight muted beats")
	verify(scene._levels==Lens.Mouth.LEVELS.pipe and gate_actor.timed_voice,"changed take in silence")
	verify(is_equal_approx(gate_actor.voice28,Lens.Mouth.sample(scene._levels,scene.age)),"same timing with sound off")
	verify(g.hero.position==hero and g.town.npcs.guard.position==guard,"no teleport")
	verify(g.town.data.gate33==3 and not t.road.agreed,"no forced choice")
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK and cfg.get_value("city","gate33",0)==3,"saved questions")
	var xfer=Transfer.new()
	var copy=xfer.decode(xfer.encode(cfg))
	verify(copy!=null and copy.get_value("city","gate33")==3,"transfer questions")
	if copy:
		copy.set_value("city","gate33",8)
		verify(xfer.decode(xfer.encode(copy))==null,"invalid flag")
	await press("trail_offer")
	verify(not scene.active and g.page=="trail_map" and g.hero.visible,"offer")
	verify(not gate_actor.timed_voice and gate_actor.voice28==0.,"release guard jaw")
	for actor in people:verify(actor.visible==people[actor],"street restored")
	verify(g.camera.transform==before and g.camera.near==near and g.camera.fov==fov,"camera restored")
	g.command("hear33_lamp")
	verify(not scene.active,"stale button")
	g.command("trail_back")
	g.muted=false
	r.mode=2
	await walk_to_guard()
	verify(not r.track.playing,"silent")
	await press("resume")
	verify(not scene.active and g.page=="","resume")
	r.mode=1
	r.say(t,"Неизвестный ответ","guard")
	verify(not r.track.playing and r.queued.is_empty(),"no device when recordings only")
	for choice in [0,1]:
		t.decisions[0]=choice
		t.index=1
		g.town.data.gate33=3
		await walk_to_guard()
		verify(scene.active and scene.topic==("back" if choice==0 else "mole"),"return dialogue")
		verify(g.town.data.gate33==3,"opening is not acknowledgement")
		g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		var paused:float=scene.age
		scene.tick(g,30.)
		verify(scene.age==paused and g.town.data.gate33==3,"background acknowledgement")
		g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		verify(scene.age==0. and g.town.data.gate33==3,"restart unfinished line")
		await visible_buttons()
		await press("resume")
		await walk_to_guard()
		verify(not scene.active and g.town.data.gate33==7,"one time")
		await press("resume")
	t.fresh()
	g.town.fresh()
	verify(g.town.data.gate33==0,"fresh hero")
	t.voices.enter(t)
	verify(t.voices._topic=="Свидетель","no invented memory")
	g.town.data.gate33=2
	t.voices.enter(t)
	verify(t.voices._topic=="Звук в трубе","remember clue")
	t.voices.close()
	g.town.fresh()
	inspect(t)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("HEARING33 ",checks," checks, ",used.size()," unique recordings, failures ",failures)
	quit(int(not failures.is_empty()))
