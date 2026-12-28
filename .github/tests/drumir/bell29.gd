extends "wander28.gd"

const Works=preload("res://belfry29/saltworks.gd")
var l
var passage:=0
var seen:={}
var report:=""

func tick(n:int):
	for i in n:
		if g.page!="":break
		var point:Vector2=w.pos()
		var area=l.root
		g.step(1./60.)
		steps+=1
		if l.active and l.root==area:verify(point.distance_to(w.pos())<.52,"walk within one floor")
	g.update_camera(1.)

func reload_floor():
	var old:int=l.level
	if seen.has(old):return
	seen[old]=true
	var at:Vector2=l._pos()
	var marks:Dictionary=l.marks.duplicate()
	g.save_game()
	var file:=ConfigFile.new()
	verify(file.load(path)==OK,"save")
	var t=Transfer.new()
	var copy=t.decode(t.encode(file))
	verify(copy!=null and copy.save(path)==OK,"DR28")
	await finish()
	await start()
	l=g.locals
	g.command("continue")
	g.muted=true
	await process_frame
	await process_frame
	verify(l.active and l.kind=="belfry" and l.level==old and l._pos().distance_to(at)<.1 and l.marks==marks,"restore floor "+str(old+1))
	print("RETURN ",old+1," ",at," ",l._pos()," ",l.marks.size())
	await press("guide_open")
	for k in l.sites:verify(g.hud.zones.has("guide_walk:"+k),"floor plan "+k)
	await press("guide_back")

func drive(key:String,choice:=-1):
	if not failures.is_empty():return
	var old:int=l.level
	if not l.sites.has(key):
		verify(false,"bad floor "+str(old)+" expected "+key)
		return
	var point:Vector2=l.sites[key].pos
	var before:Vector2=l._pos()
	g.command("walk:"+key)
	for i in 1200:
		if (not l.active or l.level!=old or g.page!="" or (l.target=="" and l.trail.is_empty())) and i>0:break
		var here:Vector2=l._pos()
		tick(1)
		if l.active and l.level==old:verify(l._pos().distance_to(here)<.48,"no leap "+key)
	if l.active and old==l.level:verify(l._pos().distance_to(point)<=2.18,"reached "+key+" "+str(l._pos())+" from "+str(before)+" -> "+str(point))
	if choice>=0:
		if g.page!="district" or l.guide!="bell29":
			verify(false,"no conversation "+key+" "+g.page+" "+g.notice)
			return
		await press("bell29:"+str(choice))
	print("STEP ",old+1," ",key," ",choice," ",g.notice," ",g.page)
	if l.active and l.level!=old:await reload_floor()

func tour():
	path="user://bell29_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.quality=passage
	g.command("enter")
	g.muted=true
	await press("world_open")
	l=g.locals
	l.marks[Works.OPEN]=true
	w.enter(Works.ORIGIN+Vector2(0,-.45))
	w.use(Works.KEYS[0])
	verify(l.active and l.level==0,"enter")
	await reload_floor()
	await drive("log",0)
	await drive("hatch")
	verify(l.level==0,"flood")
	await drive("rope")
	await drive("gate",0)
	await drive("stairs")
	await drive("wall",0)
	await drive("treasury",0)
	await drive("ladder")
	if passage==0:await drive("gate",0)
	await drive("river")
	if not failures.is_empty():return
	if passage==0:
		await drive("boat")
		for i in 120:
			if l.bell.river.aboard:break
			tick(1)
			if i%15==14:g.command("nearby")
		verify(l.bell.river.aboard,"board")
		await drive("bank")
		verify(not l.bell.river.aboard,"disembark")
	else:
		steer(Vector2(-8.,2.1))
		steer(Vector2(8.,2.1))
		verify(not l.bell.river.aboard,"dry passage")
	await drive("bank",0)
	await drive("keeper" if passage==0 else "crawl",0)
	await drive("lift")
	await drive("trap",0)
	if passage==0:await drive("cells",0)
	await drive("steps")
	await drive("relic",0)
	if passage==0:
		await drive("hymn",0)
		await drive("hymn",1)
	else:await drive("seal")
	await drive("arch")
	await drive("boss" if passage==0 else "outlet",0)
	if not failures.is_empty():return
	verify(l.bell.finished(l) and l.bell.has(l,"paid") and l.bell.has(l,"saved" if passage==0 else "bypass"),"fate")
	verify(l.bell.has(l,"rescue")==bool(passage==0),"rescue")
	verify(seen.size()==8,"all levels")
	report=l.bell.history(l)
	var money:int=g.town.data.silver
	await drive("skiff")
	verify(w.active and w.pos().distance_to(Works.ORIGIN)<1.,"home")
	await transfer_back()
	verify(g.locals.marks.has("bell29/paid") and money==g.town.data.silver and g.trail.progress(1)==0,"persistent, separate story")
	print("OUTCOME ",passage," ",report," money ",money)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for i in 2:
		root.size=[Vector2i(1280,720),Vector2i(2400,1080)][i]
		passage=i
		seen.clear()
		await tour()
		if not failures.is_empty():break
	print("BELL29 ",checks," steps ",steps," failures ",failures)
	quit(int(not failures.is_empty()))
