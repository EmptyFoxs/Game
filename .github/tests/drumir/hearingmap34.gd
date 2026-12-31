extends "witness34.gd"

# The fixtures supply earlier books and an entry into a district. Inside,
# the real hero walks to moving witnesses using the touch HUD.
var visited_districts:={}
var proofs:=0
func meeting(i:int,side:int):
	var s=g.saga
	s.fresh()
	for j in i:s.answers.append(side if s.scene(j)[0]=="vow" else -1)
	s.paid=i
	s._prepare()
	s.active=true
	s.tracing=s.trace_goal(i)[0]=="meet"
	var region:int=s.goal()[1]
	l.enter(region,"city")
	var clay=s.plaza.Clay86
	if clay.tracing(s):
		if not ok(l.sites.has(clay.REPAIR) and not s.ready(),"physical clay witness"):return
		await venue(clay.REPAIR)
		await press("saga_plaza_clay_clear")
		if not ok(s.ready() and clay.trace_ready(s),"comparison at the guard"):return
		await press("saga_watch" if side else "saga_care")
		await press("saga_close")
		var cfg:=ConfigFile.new()
		s.write(cfg)
		s.read_save(cfg)
		if not ok(s.witness.history.get(clay.TRACE)==[region,"city",side],"clay testimony restored"):return
		visited_districts[region]=true
		proofs+=1
		return
	if not ok(l.sites.has("companion") and l.visitor==s.speaker() and s.accounts.live(s),"correct district "+str(i)):return
	var key:String=s.accounts.witness(i)
	if not ok(l.sites.has(key),"no witness "+key+" "+str(i)):return
	var name:String=l.sites[key].title
	if not ok(s.accounts.route(l)=="companion" and not s.ready(),"no automatic completion"):return
	if i==110:
		var tally=s.witness.Tally110
		await venue("companion")
		await press("talk34_private")
		if not ok(not s.ready(),"private testimony requires the actual courier"):return
		await press("guide_back")
		await revisit(tally.SITES[2])
		if not ok(s.accounts.evidence.has(i),"courier answer"):return
	elif i==111:
		var tally=s.witness.Tally110
		await revisit(tally.SITES[side])
		await revisit(tally.SITES[1-side])
		if not ok(tally.known(s)==3,"tally and wagons"):return
		if side:
			await venue(key)
			await press("life_back")
	elif side:
		await venue(key)
		if not ok(g.page=="life" and g.life.greeting==s.accounts.TEXT[i][2] and g.life.speaker==name and not s.ready(),"statement "+str(i)):return
		await press("life_back")
	await venue("companion")
	if not ok(l.guide=="companion" and g.page=="district" and not s.ready(),"conversation "+str(i)):return
	await press("talk34_read" if side else "talk34_private")
	if i==153:
		if not ok(g.page=="saga" and not s.ready() and s.accounts.told.get(i)==side and s.witness.progress.get(612)==1,"testimony starts the city search"):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		if not ok(not s.ready() and s.accounts.told.get(i)==side and s.witness.progress.get(612)==1 and not s.witness.history.has(612),"the search remains open after loading"):return
		await press("saga_close")
		visited_districts[region]=true
		proofs+=1
		return
	if not ok(g.page=="saga" and s.ready() and s.accounts.told.get(i)==side,"accepted "+str(i)):return
	var cfg:=ConfigFile.new()
	s.write(cfg)
	s.read_save(cfg)
	if not ok(s.accounts.told.get(i)==side and s.ready(),"save "+str(i)):return
	await press("saga_close")
	visited_districts[region]=true
	proofs+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	save="user://talk_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for key in ["class1","next","next","enter"]:await press(key)
	var covered:=0
	for i in range(24,g.saga.TOTAL):
		if g.saga.BOOK.CHAPTERS[i][3][0]!="meet" and g.saga.trace_goal(i)[0]!="meet":continue
		if not ok(g.saga.accounts.TEXT.has(i),"missing text "+str(i)):break
		covered+=1
		print("HEARINGMAP34 ",i," ",proofs)
		for side in [0,1]:
			await meeting(i,side)
			if not failed.is_empty():break
		if not failed.is_empty():break
	ok(covered==g.saga.accounts.TEXT.size() and proofs==2*covered,"coverage")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("HEARINGMAP34 ",proofs," choices, ",visited_districts.size()," districts ",count," checks ",taps," taps ",local_steps," steps ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
