extends "../../tests/drumir/wander28.gd"
var out:=OS.get_environment("CAMP_SHOTS")

func snap(label:String):
	for i in 4:
		g.hud.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	verify(shot.save_webp(out+"/"+label+".webp",false,.94)==OK,"save frame")
	print(label," ",shot.get_size())

func run():
	path="user://fire30_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.quality=3
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(5)
	await approach(0)
	await press("wander28_back")
	await approach(1)
	await press("wander28_back")
	g.trail.index=12
	g.trail.decisions[5]=1
	g.trail.company.party=[1,2]
	g.locals.marks["bell29/rescue"]=true
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	await press("wander28_debate")
	var e=g.trail.company.embers
	verify(e.cast.members.size()==2,"two actors around fire")
	for i in 3:
		for frame in 43:e.animate(1./60.)
		await snap(["smith","mel","choice"][i])
		if i<2:await press("wander28_fireline"+str(i))
	await press("wander28_fate1")
	await press("wander28_back")
	await approach(0)
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	await press("wander28_debate")
	verify(e.cast.members.has(1) and e.cast.members.size()==1,"find Mel alone")
	for frame in 47:e.animate(1./60.)
	await snap("return")
	await press("wander28_rejoin")
	await press("wander28_back")
	verify(e.cast.members.is_empty(),"actors dismissed")
	g.trail.company.party=[3,2]
	await approach(1)
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	await press("wander28_mercy")
	verify(e.cast.members.has(3),"priest by the fire")
	for frame in 43:e.animate(1./60.)
	await snap("mercy")
	await press("wander28_mercy_line0")
	await press("wander28_mercy_line1")
	await snap("mercy-choice")
	await press("wander28_back")
	await press("wander28_back")
	var s=g.souls17
	s.view=0
	s.levels[0]=6
	s.sources[0]="boar"
	s.memory.capture(0,"boar")
	g.panel("souls17")
	await press("souls17:memory")
	await press(s.memory.key(0,1))
	await snap("stone")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("CAMP30 SHOTS ",checks," ",failures)
	quit(int(not failures.is_empty()))
